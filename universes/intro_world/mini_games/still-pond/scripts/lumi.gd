extends Node2D

const DIM := Color(0.55, 0.52, 0.64)
const TEX := {
	"front": preload("res://universes/intro_world/mini_games/still-pond/assets/characters/lumi_front.png"),
	"left": preload("res://universes/intro_world/mini_games/still-pond/assets/characters/lumi_left.png"),
	"right": preload("res://universes/intro_world/mini_games/still-pond/assets/characters/lumi_right.png"),
	"wink": preload("res://universes/intro_world/mini_games/still-pond/assets/characters/lumi_wink.png"),
}
@export var target: Node2D
@export var follow_offset := Vector2(175, -118)
var mood := ""
var glow := 0.0:
	set(v):
		glow = v
		$Glow.modulate.a = 0.15 + 0.85 * v
		$Body.modulate = DIM.lerp(Color.WHITE, v)
var _t := 0.0


func _ready() -> void:
	glow = 0.0


func _process(delta: float) -> void:
	_t += delta
	var goal := target.position + follow_offset
	position = position.lerp(goal, 1.0 - exp(-2.0 * delta))
	var dx := goal.x - position.x
	$Body.texture = TEX[mood if mood else ("right" if dx > 25 else "left" if dx < -25 else "front")]
	$Body.position.y = sin(_t * 2.2) * 6.0
	$Glow.position.y = $Body.position.y
