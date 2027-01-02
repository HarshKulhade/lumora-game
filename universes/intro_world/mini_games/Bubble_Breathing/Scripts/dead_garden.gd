extends Node2D

const BUBBLE_SCENE = preload("res://universes/intro_world/mini_games/Bubble_Breathing/Scene/bubble_breathing.tscn")

const FLOWER_SHEET = preload("res://universes/intro_world/mini_games/Bubble_Breathing/Assets/Garden/Flower/Flower.png")
const BLOOMED_SHEET = preload("res://universes/intro_world/mini_games/Bubble_Breathing/Assets/Garden/Flower/Bloomed_flower.png")

const DEAD_REGION = Rect2(13.5, 622.125, 238.5, 236.25)
const BUD_REGION = Rect2(227.25, 614.612, 265.055, 238.138)
const PARTIAL_REGION = Rect2(447.75, 625.862, 265.055, 238.138)
const FULL_REGION = Rect2(40.5, 18.362, 470.5, 468.763)

var player_near_flower: bool = false
var interaction_started: bool = false
var flower_stage: int = 0

var breathing_game: Control = null

@onready var flower_sprite: Sprite2D = $FlowerInteraction/FlowerSprite
@onready var flower_glow: AnimatedSprite2D = $FlowerInteraction/FlowerGlow

@onready var interaction_panel: Panel = $CanvasLayer/InteractionPanel
@onready var interaction_label: Label = $CanvasLayer/InteractionPanel/InteractionLabel

@onready var exit_confirmation: Panel = $CanvasLayer/ExitConfirmation
@onready var completion_popup: Control = $CanvasLayer/CompletionPopup

@onready var welcome_popup: Control = $CanvasLayer/WelcomePopup
@onready var welcome_animation: AnimationPlayer = $CanvasLayer/WelcomePopup/WelcomeAnimation
@onready var start_button: Button = $CanvasLayer/WelcomePopup/WelcomePanel/MainLayout/StartButton


func _ready() -> void:

	flower_sprite.texture = FLOWER_SHEET
	flower_sprite.region_enabled = true
	flower_sprite.region_rect = DEAD_REGION
	flower_sprite.scale = Vector2(1, 1)

	flower_sprite.show()
	flower_glow.hide()

	interaction_panel.hide()
	exit_confirmation.hide()
	completion_popup.hide()

	# Show welcome popup with fade-in animation
	welcome_popup.modulate = Color(1, 1, 1, 0)
	welcome_popup.show()
	welcome_animation.play("welcome_fade")

	start_button.pressed.connect(_on_start_button_pressed)

	print("Dead Garden Started!")


func _on_start_button_pressed() -> void:

	welcome_popup.hide()

	if player_near_flower and flower_stage < 3:
		show_current_flower_message()

	print("Welcome popup closed. Garden restoration begins!")


func show_current_flower_message() -> void:

	if flower_stage == 0:
		show_flower_message("🌱 A LITTLE LIFE AWAITS!\nPress E to begin restoring this flower.")

	elif flower_stage == 1:
		show_flower_message("🌸 NEW BEGINNINGS!\nYour flower is growing!\nPress E to help it bloom further.")

	elif flower_stage == 2:
		show_flower_message("✨ ALMOST THERE!\nYour flower is blossoming beautifully.\nPress E for its final transformation.")


func show_flower_message(message: String) -> void:

	interaction_label.text = message
	interaction_panel.show()


func _on_flower_interaction_body_entered(body: Node2D) -> void:

	if body.name == "Player":
		player_near_flower = true

		if welcome_popup.visible or interaction_started:
			return

		if flower_stage < 3:
			show_current_flower_message()


func _on_flower_interaction_body_exited(body: Node2D) -> void:

	if body.name == "Player":
		player_near_flower = false
		interaction_panel.hide()


func _unhandled_key_input(event: InputEvent) -> void:

	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_E:

			if player_near_flower and not interaction_started and flower_stage < 3 and not welcome_popup.visible:
				interaction_started = true
				interaction_panel.hide()
				start_bubble_breathing()


func start_bubble_breathing() -> void:

	breathing_game = BUBBLE_SCENE.instantiate()
	$CanvasLayer.add_child(breathing_game)

	breathing_game.breathing_completed.connect(_on_breathing_completed)


func _on_breathing_completed() -> void:

	flower_stage += 1

	if flower_stage == 1:
		flower_sprite.show()
		flower_sprite.texture = FLOWER_SHEET
		flower_sprite.region_rect = BUD_REGION
		flower_sprite.scale = Vector2(1, 1)

	elif flower_stage == 2:
		flower_sprite.show()
		flower_sprite.texture = FLOWER_SHEET
		flower_sprite.region_rect = PARTIAL_REGION
		flower_sprite.scale = Vector2(1, 1)

	elif flower_stage == 3:
		flower_sprite.hide()
		flower_glow.show()
		flower_glow.play("default")

	await get_tree().create_timer(2.0).timeout

	if breathing_game != null:
		breathing_game.queue_free()
		breathing_game = null

	interaction_started = false

	if flower_stage == 1:
		show_flower_message("🌱 LOOK AT THAT GROWTH!\nYour flower has grown its first buds!\nPress E to continue nurturing it.")

	elif flower_stage == 2:
		show_flower_message("🌸 BEAUTIFUL PROGRESS!\nYour flower is blooming!\nPress E to help it reach its full beauty.")

	elif flower_stage == 3:
		interaction_panel.hide()
		await get_tree().create_timer(5.0).timeout
		completion_popup.show()

	if flower_stage < 3:
		if player_near_flower:
			interaction_panel.show()
		else:
			interaction_panel.hide()

	print("Flower restoration activity completed!")


func _on_continue_garden_button_pressed() -> void:

	completion_popup.hide()
	print("Continuing garden exploration!")


func _on_return_lumora_button_pressed() -> void:

	print("Returning to Lumora!")


func _on_exit_button_pressed() -> void:

	print("Portal clicked!")
	exit_confirmation.show()


func _on_stay_button_pressed() -> void:

	exit_confirmation.hide()


func _on_confirm_exit_button_pressed() -> void:

	if SceneManager.is_transitioning():
		return

	
	await SceneManager.return_to_hub(
		&"BrokenMirrorReturnSpawn"
	)
