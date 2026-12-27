extends Control

signal breathing_completed

var current_cycle: int = 0
var breathing_state: String = "ready"


func _ready() -> void:
	$Bubble.play("constant_exhaled")
	$CycleCounter.text = "Cycle: 0/3"
	$Instruction.text = "Tap the bubble to begin inhaling"


func _input(event: InputEvent) -> void:

	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			handle_bubble_tap()


func handle_bubble_tap() -> void:

	# Begin inhaling
	if breathing_state == "ready":

		breathing_state = "inhale"
		$Bubble.play("Bubble_inhale")
		$Instruction.text = "Breathe in gently..."

	# Begin exhaling after the 5-second hold
	elif breathing_state == "inhaled":

		breathing_state = "exhale"
		$Bubble.play("Bubble_exhale")
		$Instruction.text = "Breathe out gently..."


func _on_bubble_animation_finished() -> void:

	# INHALE COMPLETED
	if $Bubble.animation == "Bubble_inhale":

		$Bubble.play("constant_inhaled")
		breathing_state = "holding"

		$Instruction.text = "Hold gently... 5 seconds"

		# Wait for 5 seconds
		await get_tree().create_timer(5.0).timeout

		# Enable exhaling after the wait
		if breathing_state == "holding":

			breathing_state = "inhaled"
			$Instruction.text = "Now tap to breathe out gently"


	# EXHALE COMPLETED
	elif $Bubble.animation == "Bubble_exhale":

		$Bubble.play("constant_exhaled")

		current_cycle += 1
		$CycleCounter.text = "Cycle: " + str(current_cycle) + "/3"

		if current_cycle == 3:

			breathing_state = "completed"
			$Instruction.text = "Wonderful! You completed 3 breathing cycles."

			breathing_completed.emit()
			var t := create_tween()
			t.tween_interval(5.0)
			t.tween_callback(_return_to_overworld)


		else:

			breathing_state = "ready"
			$Instruction.text = "Tap the bubble to begin the next cycle"
func _return_to_overworld() -> void:
	if SceneManager.is_transitioning():
		return

	await SceneManager.return_to_hub(
		&"BubbleBreathingReturnSpawn"
	)
