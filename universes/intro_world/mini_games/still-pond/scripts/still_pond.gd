extends Node2D

@export var quiet_minutes := 30.0
@export var test_speed := 120.0

const NIGHT := Color(0.76, 0.7, 0.94)
const DAY := Color(0.93, 0.91, 0.98)
const BOX := preload("res://universes/intro_world/mini_games/still-pond/assets/props/quiet_box.png")
const BOX_PHONE := preload("res://universes/intro_world/mini_games/still-pond/assets/props/quiet_box_phone.png")
const CALM_LINES := [
	"Thank you. Phones need rest too. Let's just listen to the pond.",
	"Breathe in slowly... and let it all out.",
	"Listen... the ripples are getting softer.",
	"You don't have to do anything right now.",
	"Let your shoulders drop a little.",
	"Almost there... my flame feels warm again.",
]
enum { EXPLORE, QUIET, DONE }

var state := EXPLORE
var elapsed := 0.0
var line := -1
var asked := false
var away := false

@onready var player := $World/Player
@onready var lumi := $World/Lumi
@onready var box: Sprite2D = $World/QuietBox
@onready var ui := $UI


func _ready() -> void:
	for n in get_tree().get_nodes_in_group("bob"):
		var t: Tween = n.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		t.tween_property(n, "position:y", n.position.y - 3.0, 1.4 + randf())
		t.tween_property(n, "position:y", n.position.y, 1.4 + randf())
	for r in $Water/Ripples.get_children():
		r.create_tween().set_loops().tween_method(_ripple.bind(r, r.position.x), 0.0, 1.0, 5.0 + randf() * 2.0)
	$Ambient.finished.connect($Ambient.play)
	ui.rest_pressed.connect(_rest_phone)
	ui.take_back_pressed.connect(_take_back)
	ui.exit_pressed.connect(_exit_game)
	ui.set_goal(quiet_minutes)
	elapsed = float(Game.data.quiet_elapsed)
	if elapsed > 0.0 or float(Game.data.away_since) > 0.0:
		player.position.x = 700.0
		lumi.position = player.position + lumi.follow_offset
		_start_quiet()
		away = true
		_come_back()
	else:
		ui.say("The pond feels restless today... and so does my little flame.")
	_set_calm(elapsed / _total())


func _process(delta: float) -> void:
	if state == EXPLORE:
		ui.place_prompt(get_canvas_transform() * (box.position + Vector2(0, -104)))
		ui.show_prompt(_near_box())
		if _near_box() and not asked:
			asked = true
			ui.say("Will you rest your phone in the Quiet Box with me?")
	elif state == QUIET and not away:
		elapsed = minf(elapsed + delta * test_speed, _total())
		_set_calm(elapsed / _total())
		var i := mini(int(elapsed / _total() * CALM_LINES.size()), CALM_LINES.size() - 1)
		if i != line:
			line = i
			ui.say(CALM_LINES[i])
		if elapsed >= _total():
			_complete()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_rest_phone()


func _notification(what: int) -> void:
	if state != QUIET:
		return
	var desktop := not OS.has_feature("mobile")
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST] \
			or (desktop and what == NOTIFICATION_APPLICATION_FOCUS_OUT):
		_leave(_screen_is_off())
	elif what == NOTIFICATION_APPLICATION_RESUMED or (desktop and what == NOTIFICATION_APPLICATION_FOCUS_IN):
		_come_back()


func _leave(screen_off: bool) -> void:
	if away:
		return
	away = true
	Game.data.merge({"quiet_elapsed": elapsed, "away_since": Time.get_unix_time_from_system(), "screen_off": screen_off}, true)
	Game.save()
	if not screen_off:
		ui.show_pause(true)


func _come_back() -> void:
	if not away:
		return
	if Game.data.screen_off:
		var rested := Time.get_unix_time_from_system() - float(Game.data.away_since)
		elapsed = minf(elapsed + rested * test_speed, _total())
		ui.say("Welcome back. Your phone rested the whole time.")
	else:
		ui.say("Welcome back. Your quiet time waited for you.")
		await get_tree().create_timer(1.5).timeout
		ui.show_pause(false)
	Game.data.away_since = 0.0
	away = false


func _screen_is_off() -> bool:
	if not Engine.has_singleton("AndroidRuntime"):
		return false
	var power = Engine.get_singleton("AndroidRuntime").getActivity().getSystemService("power")
	return power != null and not power.isInteractive()


func _total() -> float:
	return quiet_minutes * 60.0


func _near_box() -> bool:
	return absf(player.position.x - box.position.x) < 120.0


func _set_calm(p: float) -> void:
	$Tint.color = NIGHT.lerp(DAY, p)
	lumi.glow = p
	ui.set_timer(p, _total() - elapsed)


func _ripple(k: float, r: Sprite2D, x0: float) -> void:
	r.position.x = x0 + 30.0 * k
	r.modulate.a = sin(k * PI) * 0.9


func _rest_phone() -> void:
	if state != EXPLORE or not _near_box():
		return
	state = QUIET
	player.locked = true
	player.face_front()
	ui.show_prompt(false)
	var phone: Sprite2D = $Phone
	var a: Vector2 = player.position + Vector2(0, -130)
	var b: Vector2 = box.position + Vector2(0, -50)
	phone.scale = Vector2.ONE * 2.0
	phone.show()
	var t := create_tween()
	t.tween_method(func(k: float): phone.position = a.lerp(b, k) + Vector2(0, -90.0 * sin(k * PI)), 0.0, 1.0, 1.0)
	t.parallel().tween_property(phone, "scale", Vector2.ONE * 1.3, 1.0)
	t.tween_callback(phone.hide)
	t.tween_callback($Chime.play)
	t.tween_callback(_start_quiet)


func _start_quiet() -> void:
	state = QUIET
	line = int(elapsed / _total() * CALM_LINES.size()) if elapsed > 0.0 else -1
	player.locked = true
	player.face_front()
	box.texture = BOX_PHONE
	ui.show_quiet(true)


func _take_back() -> void:
	if state != QUIET:
		return
	state = EXPLORE
	elapsed = 0.0
	Game.data.merge({"quiet_elapsed": 0.0, "away_since": 0.0}, true)
	Game.save()
	box.texture = BOX
	player.locked = false
	ui.show_quiet(false)
	ui.say("That's okay. The pond will be here when you're ready.")
	create_tween().tween_method(_set_calm, lumi.glow, 0.0, 1.5)


func _complete() -> void:
	state = DONE
	player.locked = false
	GameStateManager.mark_activity_completed(&"still_pond")
	var streak := Game.finish_quiet_time()
	ui.show_done(quiet_minutes)
	ui.say("We did it! The pond is still... and so are you.")
	lumi.mood = "wink"
	Input.vibrate_handheld(300)
	$Rune.play()
	$Burst.restart()
	var ring: Sprite2D = $FlashRing
	ring.show()
	var t := create_tween()
	t.tween_property($Tint, "color", Color.WHITE, 1.0)
	t.parallel().tween_property($World/Obelisk/Lit, "modulate:a", 1.0, 0.9)
	t.parallel().tween_property(ring, "scale", Vector2.ONE * 8.0, 1.4).from(Vector2.ONE * 0.4)
	t.parallel().tween_property(ring, "modulate:a", 0.0, 1.4).from(1.0)
	t.tween_callback(ui.show_quiet.bind(false))
	t.tween_property(box, "modulate", Color(1.7, 1.6, 2.0), 0.4)
	t.tween_callback(_raise_lotus)
	t.tween_property(box, "modulate", Color.WHITE, 0.8)
	t.tween_callback(ui.show_rewards.bind(quiet_minutes, streak, $Chime))
	t.tween_interval(3.0)
	t.tween_callback(ui.say.bind("The pond gave you a Moonlit Lotus! Let's plant it at the Sky Sanctuary."))
	t.tween_interval(5.0)
	t.tween_callback(_return_to_overworld)


func _raise_lotus() -> void:
	var l: Sprite2D = $Lotus
	l.position = box.position + Vector2(0, -40)
	l.modulate.a = 0.0
	l.show()
	var t := create_tween()
	t.tween_property(l, "modulate:a", 1.0, 0.4)
	t.parallel().tween_property(l, "position:y", l.position.y - 110.0, 1.1).set_trans(Tween.TRANS_SINE)
	t.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.5)

func _exit_game() -> void:
	if SceneManager.is_transitioning():
		return

	if state == QUIET:
		_take_back()

	await SceneManager.return_to_hub(
		&"StillPondReturnSpawn"
	)
	
func _return_to_overworld() -> void:
	if SceneManager.is_transitioning():
		return

	await SceneManager.return_to_hub(
		&"StillPondReturnSpawn"
	)
