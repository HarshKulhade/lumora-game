extends CanvasLayer

signal rest_pressed
signal take_back_pressed
signal exit_pressed

var _prompt_on := false


func _ready() -> void:
	%Prompt.pressed.connect(rest_pressed.emit)
	%TakeBack.pressed.connect(take_back_pressed.emit)
	%ExitButton.pressed.connect(exit_pressed.emit)
	%Continue.pressed.connect(fade.bind(%Rewards, false))
	if OS.has_feature("mobile"):
		%Prompt.text = "Tap to rest phone"


func say(text: String) -> void:
	%Text.text = text
	%Text.visible_ratio = 0.0
	create_tween().tween_property(%Text, "visible_ratio", 1.0, text.length() * 0.03)


func fade(node: CanvasItem, on: bool, time := 0.4) -> void:
	if on and not node.visible:
		node.modulate.a = 0.0
		node.show()
	var t := create_tween()
	t.tween_property(node, "modulate:a", 1.0 if on else 0.0, time)
	if not on:
		t.tween_callback(node.hide)


func set_goal(minutes: float, done := false) -> void:
	%Goal.text = ("✓ " if done else "") + "Rest your phone for %d minutes" % minutes


func set_timer(progress: float, seconds_left: float) -> void:
	%Ring.progress = progress
	var s := ceili(seconds_left)
	%Time.text = "%02d:%02d" % [s / 60, s % 60]


func place_prompt(screen_pos: Vector2) -> void:
	%Prompt.position = screen_pos - %Prompt.size / 2.0


func show_prompt(on: bool) -> void:
	if on != _prompt_on:
		_prompt_on = on
		fade(%Prompt, on, 0.2)


func show_quiet(on: bool) -> void:
	fade(%Ring, on)
	fade(%TakeBack, on)


func show_pause(on: bool) -> void:
	fade(%Pause, on)


func show_done(minutes: float) -> void:
	set_goal(minutes, true)
	%Time.text = "Done"
	%Sub.text = "well done"
	%TakeBack.hide()


func show_rewards(minutes: float, streak: int, chime: AudioStreamPlayer) -> void:
	%RewardSub.text = "You rested your phone for %d minutes" % minutes
	%Streak.text = "Quiet Keeper · Day %d" % streak
	fade(%Rewards, true, 0.5)
	for i in %Rows.get_child_count():
		var row: Control = %Rows.get_child(i)
		row.modulate.a = 0.0
		var t := create_tween()
		t.tween_property(row, "modulate:a", 1.0, 0.4).set_delay(0.5 + i * 0.5)
		t.tween_callback(func(): chime.pitch_scale = 1.2 + 0.25 * i; chime.play())
