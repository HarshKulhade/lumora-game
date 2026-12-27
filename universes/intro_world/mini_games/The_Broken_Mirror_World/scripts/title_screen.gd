extends Control

var start_button: Button
var is_starting := false

func _ready() -> void:
	var reference := TextureRect.new()
	reference.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reference.texture = load("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/LUMORA_Title_Reference.png")
	reference.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	reference.stretch_mode = TextureRect.STRETCH_SCALE
	reference.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reference.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(reference)
	_build_start_button()

func _build_start_button() -> void:
	start_button = Button.new()
	start_button.anchor_left = 0.308
	start_button.anchor_top = 0.741
	start_button.anchor_right = 0.69
	start_button.anchor_bottom = 0.864
	start_button.focus_mode = Control.FOCUS_NONE
	start_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	start_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	start_button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	start_button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	start_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	start_button.pressed.connect(_start_game)
	add_child(start_button)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		_start_game()

func _start_game() -> void:
	if is_starting:
		return
	is_starting = true
	start_button.disabled = true
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.5)
	fade.finished.connect(_open_game)

func _open_game() -> void:
	get_tree().change_scene_to_file("res://universes/intro_world/mini_games/The_Broken_Mirror_World/scenes/broken_mirror_world.tscn")
