extends CharacterBody2D
class_name LumoraPlayer

const SPEED := 185.0
var facing := Vector2.DOWN
var anim_clock := 0.0
var sprite: Sprite2D

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.name = "PlayerSprite"
	sprite.position = Vector2(0, -29)
	sprite.scale = Vector2(0.27, 0.27)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/Player - Copy.png"):
		var sprite_sheet := AtlasTexture.new()
		sprite_sheet.atlas = load("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/Player - Copy.png")
		# The sheet has a large portrait at left; the 4x4 walk cycle begins at x=320.
		sprite_sheet.region = Rect2(320, 0, 656, 960)
		sprite.texture = sprite_sheet
		sprite.hframes = 4
		sprite.vframes = 4
	add_child(sprite)
	var camera := Camera2D.new()
	camera.name = "FollowCamera"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_smoothed = true
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1720
	camera.limit_bottom = 1092
	add_child(camera)
	camera.make_current()

func _physics_process(delta: float) -> void:
	anim_clock += delta
	var direction := Input.get_vector("left", "right", "up", "down")
	velocity = direction * SPEED
	if direction.length_squared() > 0.01:
		facing = direction
	move_and_slide()
	position.x = clampf(position.x, 45.0, 1675.0)
	position.y = clampf(position.y, 45.0, 1047.0)
	if sprite.texture != null:
		var row := 0
		if absf(facing.x) > absf(facing.y):
			row = 3 if facing.x < 0.0 else 1
		elif facing.y < 0.0:
			row = 2
		sprite.frame_coords = Vector2i(int(anim_clock * 8.0) % 4 if direction.length_squared() > 0.01 else 0, row)
		z_index = int(position.y / 8.0)
