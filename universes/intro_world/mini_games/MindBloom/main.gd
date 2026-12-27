extends Node2D

const BASE_PATH: String = "res://universes/intro_world/mini_games/MindBloom/"

var DATA = [
	[1, "I always fail.", "I can learn from mistakes.", "lavender flower tuft 1.png"],
	[2, "Nobody likes me.", "Some people care about me.", "pink flowering bush 1.png"],
	[3, "This is too hard.", "One small step at a time.", "tropical fern plant 1.png"],
	[4, "Not good enough.", "I am trying my best.", "pink wildflowers.png"],
	[5, "All is ruined.", "I can fix this slowly.", "green bush medium 1.png"],
	[6, "Must be perfect.", "Progress matters more.", "red spotted mushroom cluster.png"],
	[7, "I can't do this.", "I can ask for help.", "lavender flower tuft 2.png"],
	[8, "It's all my fault.", "Some things are out of my control.", "pink flowering bush 2.png"],
	[9, "Nothing will change.", "Small steps add up.", "green bush medium 2.png"],
	[10, "I'm a burden.", "I deserve kindness too.", "tropical fern plant 2.png"]
]
var LANES = [155, 240, 325, 410, 495]
var queue = []; var zombies = []; var sel = null; var sel_btn = null
var hints = 3; var cleared = 0; var spawn_t = 1.0; var playing = true; var time_t = 0.0
var ui = CanvasLayer.new(); var left_deck = VBoxContainer.new(); var bot_deck = HBoxContainer.new()
var msg = Label.new(); var hint_btn = Button.new(); var pause_box = Panel.new(); var end_box = Panel.new()
var player: Sprite2D; var lumi: Sprite2D; var carried: Sprite2D
var target_pos = Vector2(280, 325); var pending_lane = -1; var anim_f = 0.0
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	for i in 5:
		var t = "grass platform tile 1.png" if i % 2 == 0 else "dirt and grass path tile 1.png"
		for x in range(230, 1280, 110): pic(BASE_PATH + "assets/terrain_islands/" + t, Vector2(x + 55, LANES[i]), Vector2(115, 86), Rect2(), 0)
		mk_btn("", Vector2(230, LANES[i] - 40), Vector2(1050, 80), self, func(): _order_place(i)).modulate.a = 0.01
	pic(BASE_PATH + "assets/trees/green oak tree large.png", Vector2(1190, 90), Vector2(130, 130), Rect2(), 1)
	player = pic(BASE_PATH + "Player.png", Vector2(280, 325), Vector2(78, 120), Rect2(0, 0, 340, 740), 3)
	lumi = pic(BASE_PATH + "Lumi_floating.png", Vector2(220, 270), Vector2(70, 70), Rect2(0, 0, 256, 256), 3)
	carried = Sprite2D.new(); carried.position = Vector2(105, 85); carried.visible = false; player.add_child(carried)
	hint_btn = mk_btn("Lumi Hint (3/3)", Vector2(15, 12), Vector2(165, 42), ui, _hint)
	mk_btn("Menu / Pause", Vector2(1015, 12), Vector2(140, 42), ui, func(): toggle_pause(true))
	msg.position = Vector2(195, 20); msg.add_theme_color_override("font_color", Color(1, 0.92, 0.55)); ui.add_child(msg)
	left_deck.position = Vector2(12, 115); left_deck.size = Vector2(205, 420); ui.add_child(left_deck)
	bot_deck.position = Vector2(15, 560); bot_deck.size = Vector2(1145, 85); ui.add_child(bot_deck)
	mk_box(pause_box, "Game Paused", [["Resume", func(): toggle_pause(false)], ["Start Over", reset], ["Exit", _exit_game]])
	mk_box(end_box, "", [["Try Again with Lumi", reset]])
	reset()
	
func _exit_game() -> void:
	if SceneManager.is_transitioning():
		return

	get_tree().paused = false
	await SceneManager.return_to_hub(
		&"MindBloomReturnSpawn"
	)
func pic(path, pos, sz, reg = Rect2(), z = 0):
	var s = Sprite2D.new(); s.texture = load(path); s.position = pos; s.z_index = z
	if reg.size != Vector2.ZERO: s.region_enabled = true; s.region_rect = reg
	if s.texture: s.scale = sz / (reg.size if reg.size.x > 0 else s.texture.get_size())
	add_child(s); return s
func mk_btn(txt, pos, sz, par, fn):
	var b = Button.new(); b.text = txt; b.position = pos; b.size = sz
	b.pressed.connect(fn); par.add_child(b); return b
func mk_box(box, title, btns):
	box.size = Vector2(420, 260); box.position = Vector2(380, 190); box.visible = false
	var l = Label.new(); l.name = "T"; l.text = title; l.position = Vector2(20, 25); l.size = Vector2(380, 75)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.add_theme_font_size_override("font_size", 22); box.add_child(l)
	for i in btns.size(): mk_btn(btns[i][0], Vector2(110, 110 + i * 48), Vector2(200, 38), box, btns[i][1])
	ui.add_child(box)
func toggle_pause(s): get_tree().paused = s; pause_box.visible = s
func reset():
	toggle_pause(false); end_box.visible = false
	for z in zombies: z[0].queue_free()
	for c in left_deck.get_children(): c.queue_free()
	for c in bot_deck.get_children(): c.queue_free()
	zombies.clear(); queue = DATA.duplicate(); queue.shuffle()
	hints = 3; cleared = 0; sel = null; sel_btn = null; pending_lane = -1; spawn_t = 0.8; playing = true
	player.position = Vector2(280, 325); target_pos = player.position; carried.visible = false
	hint_btn.text = "Lumi Hint (3/3)"; msg.text = "Lumi: Pick a thought on the left or bottom!"
	for i in DATA.size():
		var d = DATA[i]; var is_left = i < 5
		var b = Button.new(); b.text = d[2]; b.icon = load(BASE_PATH + "assets/foliage_bushes/" + d[3])
		b.expand_icon = true; b.autowrap_mode = TextServer.AUTOWRAP_WORD
		b.add_theme_font_size_override("font_size", 11)
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL if is_left else Control.SIZE_FILL
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			sel = d; sel_btn = b; pending_lane = -1
			player.flip_h = is_left
			carried.position.x = -105 if is_left else 105
			carried.texture = b.icon; carried.scale = Vector2(150, 150) / carried.texture.get_size(); carried.visible = true
			msg.text = "Lumi: Got it! Click the lane with the matching thought!")
		(left_deck if is_left else bot_deck).add_child(b)
func _process(delta):
	if not playing or get_tree().paused: return
	time_t += delta; spawn_t -= delta
	var diff = target_pos - player.position
	if diff.length() > 8:
		player.position += diff.normalized() * 340.0 * delta
		anim_f += delta * 10.0; player.rotation = sin(anim_f) * 0.08
		player.flip_h = diff.x < 0
		carried.position.x = -105 if player.flip_h else 105
	else:
		player.rotation = 0
		if pending_lane != -1: _resolve_lane(pending_lane); pending_lane = -1
	lumi.position = lumi.position.lerp(player.position + Vector2(-55, -35 + sin(time_t * 4.0) * 8.0), delta * 4.0)
	if queue.size() > 0 and spawn_t <= 0 and zombies.size() < 3:
		var d = queue.pop_front(); var l = randi() % 5; var n = Node2D.new()
		n.position = Vector2(1140, LANES[l]); n.z_index = 2
		var s = Sprite2D.new(); s.texture = load(BASE_PATH + "zombie.png")
		s.scale = Vector2(68, 78) / s.texture.get_size(); n.add_child(s)
		var lbl = Label.new(); lbl.text = d[1]; lbl.position = Vector2(-65, -62)
		lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		lbl.add_theme_constant_override("outline_size", 4)
		n.add_child(lbl)
		add_child(n); zombies.append([n, d, l, 22.0 if randf() < 0.5 else 38.0, s]); spawn_t = 4.0
	for z in zombies:
		z[0].position.x -= z[3] * delta
		z[4].rotation = sin(time_t * (z[3] * 0.14)) * 0.12
		z[4].position.y = -abs(sin(time_t * (z[3] * 0.14))) * 6.0
		if z[0].position.x < 225:
			show_end("The garden got a little overwhelmed.\nTake a breath—want to try again?"); return
func _order_place(lane):
	if not playing or get_tree().paused or sel == null: return
	pending_lane = lane
	var tx = 360.0
	for z in zombies:
		if z[2] == lane: tx = max(290.0, z[0].position.x - 75.0); break
	target_pos = Vector2(tx, LANES[lane])
func _resolve_lane(lane):
	if sel == null: return
	for z in zombies:
		if z[2] == lane and z[1][0] == sel[0]:
			z[0].queue_free(); zombies.erase(z); sel_btn.disabled = true; sel = null; carried.visible = false; cleared += 1
			msg.text = "Lumi: Nice! That negative thought faded away."
			if cleared >= DATA.size(): show_end("The garden is calm and clear!\nLumi is proud of you.")
			return
	msg.text = "Lumi: Not quite that lane—check the thought carefully!"
func _hint():
	if not playing or get_tree().paused or hints <= 0 or zombies.size() == 0: return
	var z = zombies[0]
	for item in zombies: if item[0].position.x < z[0].position.x: z = item
	hints -= 1; hint_btn.text = "Lumi Hint (" + str(hints) + "/3)"
	msg.text = "Lumi Hint: Use '" + z[1][2] + "' on Lane " + str(z[2] + 1) + "!"
func show_end(txt): playing = false; end_box.get_node("T").text = txt; end_box.visible = true
