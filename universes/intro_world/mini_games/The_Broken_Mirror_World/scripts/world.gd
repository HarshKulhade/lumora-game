extends Node2D
class_name LumoraWorld

@onready var player: CharacterBody2D = $Characters/Player
@onready var lumi: LumoraLumi = $Characters/Lumi
@onready var mirror: LumoraMirror = $Interactables/MainMirror
@onready var environment: LumoraEnvironment = $Environment/EnvironmentArt
@onready var ui: LumoraUI = $UI/GameUI

var collected_pieces := 0
var collected_crystals := 0
var collected_butterflies := 0
var reflection_clock := 0.0
var reflection_count := 0

func _ready() -> void:
	_setup_input()
	lumi.target = player
	lumi.position = player.position
	ui.show_dialogue("Lumi: This mirror holds a difficult thought. We can restore it together.")
	ui.set_piece_count(collected_pieces)
	ui.set_collectible_counts(collected_crystals, collected_butterflies)
	ui.puzzle_solved.connect(_on_puzzle_solved)
	ui.pieces_fitted.connect(_on_pieces_fitted)
	ui.play_again_requested.connect(_on_play_again)
	ui.reflection_answered.connect(_on_reflection_answered)
	mirror.dialogue_requested.connect(ui.show_dialogue)
	mirror.puzzle_requested.connect(ui.show_puzzle)
	mirror.reward_earned.connect(_on_piece_earned)
	mirror.restored.connect(environment.restore)
	environment.world_restored.connect(_on_world_restored)

func _setup_input() -> void:
	var actions := [&"move_left", &"move_right", &"move_up", &"move_down"]
	var key_groups := [[KEY_A, KEY_LEFT], [KEY_D, KEY_RIGHT], [KEY_W, KEY_UP], [KEY_S, KEY_DOWN]]
	for i in range(actions.size()):
		var action: StringName = actions[i]
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in key_groups[i]:
			var event := InputEventKey.new()
			event.physical_keycode = int(keycode)
			InputMap.action_add_event(action, event)

func _process(delta: float) -> void:
	var nearby_item := environment.nearby_collectible(player.global_position)
	var close_to_mirror := player.global_position.distance_to(mirror.global_position) < 115.0
	if nearby_item != &"":
		ui.set_hint("[E]  Collect glowing " + String(nearby_item))
	elif close_to_mirror and not mirror.fully_restored:
		ui.set_hint("[E]  Listen to the mirror")
	else:
		ui.set_hint("WASD / Arrow keys to move  |  E to interact")
	if reflection_count < 3 and not ui.prompt_open:
		reflection_clock += delta
		if reflection_clock >= 42.0:
			reflection_clock = 0.0
			reflection_count += 1
			ui.show_reflection()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://universes/intro_world/mini_games/The_Broken_Mirror_World/scenes/title_screen.tscn")
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E:
		if ui.prompt_open:
			return
		var collectible := environment.collect_nearby(player.global_position)
		if collectible != &"":
			if collectible == &"crystal":
				collected_crystals += 1
				ui.show_dialogue("Lumi: That crystal holds a little light. You found %d!" % collected_crystals)
			else:
				collected_butterflies += 1
				ui.show_dialogue("Lumi: A butterfly chose to travel with us. You found %d!" % collected_butterflies)
			ui.set_collectible_counts(collected_crystals, collected_butterflies)
		elif player.global_position.distance_to(mirror.global_position) < 130.0:
			mirror.interact()

func _on_piece_earned(_piece_index: int) -> void:
	collected_pieces += 1
	ui.set_piece_count(collected_pieces)
	environment.grow_after_puzzle(collected_pieces)
	if collected_pieces == 3:
		ui.show_piece_fitting()

func _on_puzzle_solved() -> void:
	ui.hide_puzzle()
	mirror.solve_puzzle()

func _on_pieces_fitted() -> void:
	ui.hide_puzzle()
	mirror.restore_main()

func _on_world_restored() -> void:
	ui.show_ending()
	get_tree().paused = true

func _on_play_again() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://universes/intro_world/mini_games/The_Broken_Mirror_World/scenes/broken_mirror_world.tscn")

func _on_reflection_answered(answer_index: int) -> void:
	var messages: Array[String] = [
		"Lumi: You can be proud of every small step. They all count.",
		"Lumi: That's okay. You don't need every answer at once. We'll keep exploring together.",
		"Lumi: Thank you for sharing honestly. I'm right here beside you."
	]
	ui.show_dialogue(messages[answer_index])
