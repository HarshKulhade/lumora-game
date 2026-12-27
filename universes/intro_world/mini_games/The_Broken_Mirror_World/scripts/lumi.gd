extends Node2D
class_name LumoraLumi

var target: CharacterBody2D
var elapsed := 0.0
var sprite: Sprite2D

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.name = "LumiSprite"
	sprite.texture = load("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/Lumi_floating.png")
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.scale = Vector2(0.23, 0.23)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

func _process(delta: float) -> void:
	if target == null:
		return
	elapsed += delta
	var target_facing: Vector2 = target.get("facing")
	var follow_offset := Vector2(-43, -15)
	if target_facing.x < -0.15:
		follow_offset.x = 43.0
	position = position.lerp(target.position, clampf(delta * 7.0, 0.0, 1.0))
	sprite.position = follow_offset + Vector2(0, sin(elapsed * 3.0) * 3.0)
	var row := 0
	if absf(target_facing.x) > absf(target_facing.y):
		row = 3 if target_facing.x < 0.0 else 1
	elif target_facing.y < 0.0:
		row = 2
	sprite.frame_coords = Vector2i(int(elapsed * (7.0 if target.velocity.length_squared() > 1.0 else 2.0)) % 4, row)
	z_index = target.z_index + 1
