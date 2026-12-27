extends CanvasLayer
class_name LumoraUI

signal puzzle_solved
signal pieces_fitted
signal play_again_requested
signal reflection_answered(answer_index: int)

var dialogue_label: Label
var hint_label: Label
var piece_counter: Label
var collectible_counter: Label
var puzzle_panel: PanelContainer
var puzzle_question: Label
var puzzle_status: Label
var answer_buttons: Array[Button] = []
var ending_overlay: Control
var correct_answer := 0
var fitting_pieces := false
var fitted_count := 0
var reflection_mode := false
var prompt_open := false

var questions: Array[String] = [
	"Which thought is negative?",
	"What evidence challenges 'I always fail'?",
	"Choose a kinder, realistic thought."
]
var answers: Array[Array] = [
	["I can grow with practice.", "I always fail.", "I asked for help."],
	["I finished hard tasks before.", "One mistake proves it.", "Nothing can change."],
	["I can learn, even when it is hard.", "I never make mistakes.", "I cannot improve."]
]
var correct_answers: Array[int] = [1, 0, 0]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var heading := Label.new()
	heading.text = "LUMORA  /  THE BROKEN MIRROR WORLD"
	heading.position = Vector2(28, 20)
	heading.add_theme_font_size_override("font_size", 16)
	heading.add_theme_color_override("font_color", Color("e8d8ff"))
	add_child(heading)
	var dialogue_panel := PanelContainer.new()
	dialogue_panel.position = Vector2(28, 438)
	dialogue_panel.size = Vector2(904, 76)
	var dialogue_style := StyleBoxFlat.new()
	dialogue_style.bg_color = Color(0.09, 0.055, 0.16, 0.9)
	dialogue_style.border_color = Color("8f72bb")
	dialogue_style.set_border_width_all(1)
	dialogue_style.set_corner_radius_all(12)
	dialogue_style.content_margin_left = 18
	dialogue_style.content_margin_right = 18
	dialogue_style.content_margin_top = 10
	dialogue_style.content_margin_bottom = 10
	dialogue_panel.add_theme_stylebox_override("panel", dialogue_style)
	add_child(dialogue_panel)
	dialogue_label = Label.new()
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_font_size_override("font_size", 16)
	dialogue_label.add_theme_color_override("font_color", Color("fff4ff"))
	dialogue_panel.add_child(dialogue_label)
	hint_label = Label.new()
	hint_label.position = Vector2(550, 395)
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color("fff0b5"))
	add_child(hint_label)
	piece_counter = Label.new()
	piece_counter.position = Vector2(735, 20)
	piece_counter.add_theme_font_size_override("font_size", 15)
	piece_counter.add_theme_color_override("font_color", Color("f4d8ff"))
	add_child(piece_counter)
	collectible_counter = Label.new()
	collectible_counter.position = Vector2(735, 44)
	collectible_counter.add_theme_font_size_override("font_size", 13)
	collectible_counter.add_theme_color_override("font_color", Color("d8edcf"))
	add_child(collectible_counter)
	_build_puzzle()
	_build_ending()
	set_piece_count(0)

func _build_ending() -> void:
	ending_overlay = Control.new()
	ending_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ending_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ending_overlay)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.045, 0.025, 0.1, 0.82)
	ending_overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ending_overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(660, 350)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.075, 0.22, 0.98)
	style.border_color = Color("e8c875")
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 16)
	panel.add_child(content)
	_add_ending_label(content, "GAME COMPLETED!", 34, Color("f5dd9b"))
	_add_ending_label(content, "You restored the Broken Mirror World!", 20, Color("f1e5ff"))
	_add_ending_label(content, "You learned to challenge negative thoughts and believe in yourself.", 16, Color("d8c8f0"))
	_add_ending_label(content, "Lumi: Your light was there all along. I am so proud of you!", 16, Color("bdf2dc"))
	var ending_buttons := HBoxContainer.new()
	ending_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	ending_buttons.add_theme_constant_override("separation", 18)
	content.add_child(ending_buttons)
	var again := Button.new()
	again.text = "Play Again"
	again.custom_minimum_size = Vector2(190, 48)
	_style_ending_button(again)
	again.pressed.connect(_request_play_again)
	ending_buttons.add_child(again)
	var exit := Button.new()
	exit.text = "Exit Game"
	exit.custom_minimum_size = Vector2(190, 48)
	_style_ending_button(exit)
	exit.pressed.connect(_exit_game)
	ending_buttons.add_child(exit)
	ending_overlay.hide()

func _style_ending_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("382454")
	normal.border_color = Color("a887d1")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color("65488a")
	hover.border_color = Color("f0d58c")
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(10)
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color("2b1b43")
	pressed.border_color = Color("d6b8ff")
	pressed.set_border_width_all(2)
	pressed.set_corner_radius_all(10)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color("f4eaff"))
	button.add_theme_color_override("font_hover_color", Color("fff3c4"))
	button.add_theme_color_override("font_pressed_color", Color("e4d5ff"))

func _add_ending_label(parent: VBoxContainer, text: String, font_size: int, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)

func show_ending() -> void:
	ending_overlay.modulate.a = 0.0
	ending_overlay.show()
	var tween := create_tween()
	tween.tween_property(ending_overlay, "modulate:a", 1.0, 0.8)

func _request_play_again() -> void:
	play_again_requested.emit()

func _exit_game() -> void:
	if SceneManager.is_transitioning():
		return

	get_tree().paused = false
	await SceneManager.return_to_hub(
		&"BrokenMirrorReturnSpawn"
	)

func _build_puzzle() -> void:
	puzzle_panel = PanelContainer.new()
	puzzle_panel.position = Vector2(260, 120)
	puzzle_panel.size = Vector2(440, 300)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.09, 0.05, 0.17, 0.97)
	panel_style.border_color = Color("ad8ade")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(10)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 12
	panel_style.content_margin_bottom = 12
	puzzle_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(puzzle_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	puzzle_panel.add_child(content)
	var title := Label.new()
	title.text = "A kinder way to see it"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	content.add_child(title)
	puzzle_question = Label.new()
	puzzle_question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	puzzle_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	puzzle_question.add_theme_font_size_override("font_size", 14)
	content.add_child(puzzle_question)
	for i in range(3):
		var button := Button.new()
		button.custom_minimum_size = Vector2(390, 42)
		button.pressed.connect(_on_answer_pressed.bind(i))
		content.add_child(button)
		answer_buttons.append(button)
	puzzle_status = Label.new()
	puzzle_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	puzzle_status.add_theme_font_size_override("font_size", 13)
	content.add_child(puzzle_status)
	puzzle_panel.hide()

func show_puzzle(puzzle_index: int) -> void:
	fitting_pieces = false
	reflection_mode = false
	prompt_open = true
	correct_answer = correct_answers[puzzle_index]
	puzzle_question.text = "Puzzle %d of 3: %s" % [puzzle_index + 1, questions[puzzle_index]]
	for i in range(answer_buttons.size()):
		answer_buttons[i].text = answers[puzzle_index][i]
		answer_buttons[i].disabled = false
	puzzle_status.text = "Choose the answer that feels most helpful."
	puzzle_status.add_theme_color_override("font_color", Color("ded0f0"))
	puzzle_panel.show()

func _on_answer_pressed(index: int) -> void:
	if reflection_mode:
		reflection_mode = false
		prompt_open = false
		puzzle_panel.hide()
		reflection_answered.emit(index)
		return
	if fitting_pieces:
		_fit_piece(index)
		return
	if index == correct_answer:
		puzzle_status.text = "That is a thoughtful answer. A mirror piece glows!"
		puzzle_status.add_theme_color_override("font_color", Color("b9f5d1"))
		for button in answer_buttons:
			button.disabled = true
		puzzle_solved.emit()
	else:
		puzzle_status.text = "Try another thought. Look for one that is balanced and kind."
		puzzle_status.add_theme_color_override("font_color", Color("f2b6c8"))

func show_piece_fitting() -> void:
	fitting_pieces = true
	reflection_mode = false
	prompt_open = true
	fitted_count = 0
	puzzle_question.text = "Fit each glowing piece into the mirror."
	puzzle_status.text = "Choose mirror piece 1."
	for i in range(answer_buttons.size()):
		answer_buttons[i].text = "Mirror piece %d" % [i + 1]
		answer_buttons[i].disabled = false
	puzzle_panel.show()

func _fit_piece(index: int) -> void:
	if index != fitted_count:
		puzzle_status.text = "Fit the pieces in the order you found them."
		puzzle_status.add_theme_color_override("font_color", Color("f2b6c8"))
		return
	answer_buttons[index].text = "Fitted!"
	answer_buttons[index].disabled = true
	fitted_count += 1
	if fitted_count == 3:
		puzzle_status.text = "All three pieces fit!"
		puzzle_status.add_theme_color_override("font_color", Color("b9f5d1"))
		pieces_fitted.emit()
	else:
		puzzle_status.text = "Piece fitted. Choose mirror piece %d." % [fitted_count + 1]

func hide_puzzle() -> void:
	prompt_open = false
	puzzle_panel.hide()

func show_reflection() -> void:
	reflection_mode = true
	prompt_open = true
	puzzle_question.text = "Lumi: How do you feel about the steps you've taken?"
	var choices: Array[String] = ["Proud of what I tried", "Still finding my way", "A little unsure"]
	for i in range(answer_buttons.size()):
		answer_buttons[i].text = choices[i]
		answer_buttons[i].disabled = false
	puzzle_status.text = "You can share honestly with Lumi."
	puzzle_status.add_theme_color_override("font_color", Color("ded0f0"))
	puzzle_panel.show()

func set_collectible_counts(crystals: int, butterflies: int) -> void:
	collectible_counter.text = "Crystals: %d   Butterflies: %d" % [crystals, butterflies]

func set_piece_count(count: int) -> void:
	piece_counter.text = "Mirror Pieces: %d/3" % count

func show_dialogue(message: String) -> void:
	dialogue_label.text = message

func set_hint(message: String) -> void:
	hint_label.text = message
