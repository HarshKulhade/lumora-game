extends Node2D

const SPEED := 160.0
const AREA := Rect2(40, 618, 1200, 72)
var locked := false
var target = null
@onready var sprite: AnimatedSprite2D = $Sprite


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and not locked:
		target = get_global_mouse_position().clamp(AREA.position, AREA.end)


func _process(delta: float) -> void:
	var dir: Vector2 = Input.get_vector(
	"left",
	"right",
	"up",
    "down"
)
	if dir:
		target = null
	elif target != null:
		var to: Vector2 = target - position
		dir = to.normalized() if to.length() > 4.0 else Vector2.ZERO
		if not dir:
			target = null
	if locked:
		dir = Vector2.ZERO
	position = (position + dir * SPEED * delta).clamp(AREA.position, AREA.end)
	if dir:
		sprite.play(("right" if dir.x > 0 else "left") if absf(dir.x) > absf(dir.y) else ("down" if dir.y > 0 else "up"))
	else:
		sprite.stop()
		sprite.frame = 0


func face_front() -> void:
	sprite.animation = "down"
	sprite.frame = 0
