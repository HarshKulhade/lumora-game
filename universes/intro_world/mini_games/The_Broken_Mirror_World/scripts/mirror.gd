extends Node2D
class_name LumoraMirror

signal dialogue_requested(message: String)
signal puzzle_requested(puzzle_index: int)
signal reward_earned(piece_index: int)
signal restored

var puzzles_completed := 0
var puzzle_solved := false
var fully_restored := false
var elapsed := 0.0
var restore_amount := 0.0:
	set(value):
		restore_amount = value
		queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func interact() -> void:
	if fully_restored:
		dialogue_requested.emit("Lumi: The mirror is whole again. Look how bright the world has become!")
	elif puzzles_completed < 3:
		dialogue_requested.emit("Lumi: Mirror thought %d of 3. Let's arrange its shards." % (puzzles_completed + 1))
		puzzle_requested.emit(puzzles_completed)
	else:
		dialogue_requested.emit("Lumi: Fit the three glowing pieces into the mirror.")

func solve_puzzle() -> void:
	if puzzles_completed >= 3:
		return
	var piece_index := puzzles_completed
	puzzles_completed += 1
	puzzle_solved = puzzles_completed == 3
	dialogue_requested.emit("Lumi: You found unique mirror piece %d of 3!" % puzzles_completed)
	reward_earned.emit(piece_index)
	var tween := create_tween()
	var target_light := float(puzzles_completed) * 0.22
	tween.tween_property(self, "restore_amount", target_light, 2.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func restore_main() -> void:
	if puzzles_completed < 3 or fully_restored:
		return
	fully_restored = true
	dialogue_requested.emit("Lumi: All three pieces are together! The Broken Mirror World can shine again.")
	var tween := create_tween()
	tween.tween_property(self, "restore_amount", 1.0, 2.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.finished.connect(_finish_restoration)

func _finish_restoration() -> void:
	restored.emit()

func _draw() -> void:
	_draw_glow()
	_draw_frame()
	if restore_amount >= 0.99:
		_draw_restored_glass()
	else:
		_draw_glass()
		_draw_fragments()
	_draw_sparkles()

func _draw_restored_glass() -> void:
	var pane := PackedVector2Array([Vector2(-73, 68), Vector2(-73, -68), Vector2(-54, -91), Vector2(0, -106), Vector2(54, -91), Vector2(73, -68), Vector2(73, 68)])
	draw_colored_polygon(pane, Color("8669d6"))
	draw_colored_polygon(PackedVector2Array([Vector2(-65, 25), Vector2(-47, -68), Vector2(-20, -84), Vector2(8, 57), Vector2(-20, 67)]), Color(0.75, 0.88, 1.0, 0.42))
	draw_colored_polygon(PackedVector2Array([Vector2(-39, 58), Vector2(5, -76), Vector2(47, -65), Vector2(64, 19), Vector2(25, 62)]), Color(0.95, 0.79, 1.0, 0.34))
	draw_circle(Vector2(0, -5), 39.0, Color(0.87, 0.75, 1.0, 0.28))
	draw_arc(Vector2(0, -7), 47.0, PI * 1.1, PI * 1.9, 32, Color("f9eaff"), 2.0, true)

func _draw_sparkles() -> void:
	for i in range(20):
		var angle: float = float(i) * TAU / 20.0 + elapsed * 0.28
		var radius := 120.0 + sin(elapsed * 1.5 + float(i)) * 7.0
		var sparkle := Vector2(cos(angle) * radius, sin(angle) * radius * 0.78)
		var alpha := 0.35 + 0.45 * (0.5 + 0.5 * sin(elapsed * 2.0 + float(i)))
		draw_circle(sparkle, 1.5 + restore_amount, Color(1.0, 0.88, 1.0, alpha))

func _draw_glow() -> void:
	var pulse := 0.5 + 0.5 * sin(elapsed * 1.8)
	var alpha := 0.18 + restore_amount * 0.28 + pulse * 0.08
	draw_circle(Vector2.ZERO, 164.0 + pulse * 8.0, Color(0.58, 0.36, 1.0, alpha * 0.22))
	draw_circle(Vector2.ZERO, 132.0 + pulse * 5.0, Color(0.75, 0.53, 1.0, alpha * 0.24))

func _draw_frame() -> void:
	var frame := PackedVector2Array([Vector2(-103, 87), Vector2(-103, -66), Vector2(-91, -96), Vector2(-63, -118), Vector2(-28, -132), Vector2(0, -137), Vector2(28, -132), Vector2(63, -118), Vector2(91, -96), Vector2(103, -66), Vector2(103, 87), Vector2(77, 107), Vector2(-77, 107)])
	draw_colored_polygon(frame, Color("241932"))
	draw_polyline(frame, Color("e8c875"), 5.0, true)
	draw_polyline(PackedVector2Array([Vector2(-94, 83), Vector2(-94, -63), Vector2(-82, -90), Vector2(-59, -108), Vector2(-25, -122), Vector2(0, -127), Vector2(25, -122), Vector2(59, -108), Vector2(82, -90), Vector2(94, -63), Vector2(94, 83)]), Color("9d7842"), 8.0, true)
	for side in [-1, 1]:
		var side_sign: float = float(side)
		var x: float = side_sign * 95.0
		for y in [-54.0, -12.0, 31.0, 70.0]:
			var joint_y: float = float(y)
			draw_line(Vector2(x - side_sign * 5.0, joint_y), Vector2(x + side_sign * 2.0, joint_y + 5.0), Color("342648"), 3.0)
	for i in range(3):
		var y := 114.0 + float(i) * 9.0
		draw_line(Vector2(-75.0 + i * 4.0, y), Vector2(75.0 - i * 4.0, y), Color("c29a54"), 3.0)
	draw_circle(Vector2(0, -128), 17.0, Color(0.73, 0.49, 1.0, 0.35))
	_draw_crystal(Vector2(0, -130), 15.0)
	_draw_crystal(Vector2(-94, -13), 11.0)
	_draw_crystal(Vector2(94, -13), 11.0)
	_draw_crystal(Vector2(0, 96), 9.0)

func _draw_crystal(center: Vector2, size: float) -> void:
	var crystal := PackedVector2Array([center + Vector2(0, -size), center + Vector2(size * 0.55, -size * 0.15), center + Vector2(size * 0.35, size * 0.65), center + Vector2(0, size), center + Vector2(-size * 0.35, size * 0.65), center + Vector2(-size * 0.55, -size * 0.15)])
	draw_colored_polygon(crystal, Color("b78bff").lerp(Color("f5dcff"), restore_amount * 0.65))
	draw_polyline(PackedVector2Array([crystal[0], crystal[1], crystal[2], crystal[3], crystal[4], crystal[5], crystal[0]]), Color("f8e7ff"), 1.7, true)

func _draw_glass() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-73, 68), Vector2(-73, -68), Vector2(-54, -91), Vector2(0, -106), Vector2(54, -91), Vector2(73, -68), Vector2(73, 68)]), Color(0.075, 0.045, 0.16, 0.97))
	var facets: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-66, -65), Vector2(-49, -85), Vector2(-14, -94), Vector2(-9, -52), Vector2(-37, -30)]),
		PackedVector2Array([Vector2(-4, -96), Vector2(30, -89), Vector2(43, -54), Vector2(12, -39), Vector2(-9, -52)]),
		PackedVector2Array([Vector2(48, -84), Vector2(66, -64), Vector2(67, -27), Vector2(43, -54)]),
		PackedVector2Array([Vector2(-67, -22), Vector2(-37, -30), Vector2(-24, 7), Vector2(-49, 42), Vector2(-67, 31)]),
		PackedVector2Array([Vector2(-37, -30), Vector2(-9, -52), Vector2(12, -39), Vector2(4, -7), Vector2(23, 20), Vector2(-24, 7)]),
		PackedVector2Array([Vector2(12, -39), Vector2(43, -54), Vector2(67, -27), Vector2(66, 17), Vector2(35, 31), Vector2(23, 20), Vector2(4, -7)]),
		PackedVector2Array([Vector2(-49, 42), Vector2(-24, 7), Vector2(23, 20), Vector2(35, 31), Vector2(26, 66), Vector2(-45, 65)])
	]
	var colors: Array[Color] = [Color("563a83"), Color("7956b0"), Color("4e347b"), Color("442d6c"), Color("9066ce"), Color("614392"), Color("7655a5")]
	for i in range(facets.size()):
		var color: Color = colors[i].lerp(Color("d7aaff"), restore_amount * 0.55)
		draw_colored_polygon(facets[i], color)
		var edge: PackedVector2Array = facets[i].duplicate()
		edge.append(edge[0])
		draw_polyline(edge, Color(0.9, 0.76, 1.0, 0.65 - restore_amount * 0.45), 2.0, true)
	var cracks: Array[PackedVector2Array] = [PackedVector2Array([Vector2(-9, -52), Vector2(-2, -28), Vector2(-24, 7), Vector2(-5, 36), Vector2(-12, 62)]), PackedVector2Array([Vector2(-2, -28), Vector2(24, -13), Vector2(43, -54)]), PackedVector2Array([Vector2(24, -13), Vector2(35, 31), Vector2(59, 44)]), PackedVector2Array([Vector2(-24, 7), Vector2(-49, 42)]), PackedVector2Array([Vector2(-5, 36), Vector2(26, 66)])]
	for crack in cracks:
		draw_polyline(crack, Color(0.83, 0.63, 1.0, 0.25 * (1.0 - restore_amount)), 6.0, true)
		draw_polyline(crack, Color(0.96, 0.84, 1.0, 1.0 - restore_amount * 0.9), 1.8, true)

func _draw_fragments() -> void:
	var origins: Array[Vector2] = [Vector2(-112, -44), Vector2(112, -35), Vector2(104, 73), Vector2(-108, 61), Vector2(0, -153), Vector2(0, 141)]
	var targets: Array[Vector2] = [Vector2(-37, -30), Vector2(43, -54), Vector2(35, 31), Vector2(-49, 42), Vector2(0, -128), Vector2(-5, 78)]
	for i in range(origins.size()):
		var orbit: Vector2 = origins[i] + Vector2(sin(elapsed * 1.7 + i) * 7.0, cos(elapsed * 1.3 + i * 2.0) * 5.0) * (1.0 - restore_amount)
		var pos: Vector2 = orbit.lerp(targets[i], restore_amount)
		var turn: float = (1.0 - restore_amount) * sin(elapsed * 1.5 + i) * 0.45
		var shard := PackedVector2Array([pos + Vector2(-7, 12).rotated(turn), pos + Vector2(8, 4).rotated(turn), pos + Vector2(3, -13).rotated(turn)])
		draw_colored_polygon(shard, Color("b58bea").lerp(Color("f5e3ff"), restore_amount * 0.8))
		draw_polyline(PackedVector2Array([shard[0], shard[1], shard[2], shard[0]]), Color("fff0ff"), 1.6, true)
	for i in range(18):
		var angle: float = float(i) * TAU / 18.0 + elapsed * 0.12
		var pos: Vector2 = Vector2(cos(angle) * 125.0, sin(angle) * 145.0)
		draw_circle(pos, 1.8, Color(0.94, 0.8, 1.0, 0.6 + restore_amount * 0.35))
