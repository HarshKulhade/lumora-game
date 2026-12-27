extends Node2D
class_name LumoraEnvironment

signal world_restored

var sprites: Array[Sprite2D] = []
var ground_surface: Node2D
var growth_tween: Tween
var elapsed := 0.0
var restored := false
var collectible_positions: Array[Vector2] = [Vector2(380, 520), Vector2(1010, 330), Vector2(1210, 875), Vector2(1540, 465), Vector2(330, 820), Vector2(450, 215), Vector2(990, 660), Vector2(1330, 370), Vector2(1640, 800), Vector2(1060, 970)]
var collectible_kinds: Array[StringName] = [&"crystal", &"crystal", &"crystal", &"crystal", &"crystal", &"butterfly", &"butterfly", &"butterfly", &"butterfly", &"butterfly"]
var collected_items: Array[bool] = []
var flower_positions: Array[Vector2] = [Vector2(490, 530), Vector2(680, 475), Vector2(925, 620), Vector2(1120, 700), Vector2(1440, 835), Vector2(980, 820), Vector2(570, 735), Vector2(350, 645)]
var light := 0.0:
	set(value):
		light = value
		queue_redraw()
		if ground_surface != null:
			ground_surface.queue_redraw()
var growth := 0.0:
	set(value):
		growth = value
		queue_redraw()
		if ground_surface != null:
			ground_surface.queue_redraw()

func _ready() -> void:
	_build()
	for _i in range(collectible_positions.size()):
		collected_items.append(false)
	var haze := Atmosphere.new()
	haze.world = self
	haze.z_index = 1
	add_child(haze)

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _add_asset_sprite(path: String, position: Vector2, scale_value: float = 1.0, shade: float = 0.75) -> void:
	if not ResourceLoader.exists(path):
		push_warning("Missing art: " + path)
		return
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = position
	sprite.scale = Vector2.ONE * scale_value
	sprite.modulate = Color(shade * 0.66, shade * 0.62, minf(shade * 0.82, 0.9))
	add_child(sprite)
	sprites.append(sprite)

func _build() -> void:
	var ground := GroundSurface.new()
	ground.world = self
	ground_surface = ground
	add_child(ground)
	var garden := GardenLayout.new()
	garden.world = self
	add_child(garden)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/foliage_bushes/pink flowering bush 1.png", Vector2(100, 300), 0.58, 0.9)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/foliage_bushes/lavender flower tuft 2.png", Vector2(250, 310), 0.62, 0.9)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/foliage_bushes/green bush medium 12.png", Vector2(105, 605), 0.58, 0.86)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/foliage_bushes/pink wildflowers.png", Vector2(270, 635), 0.6, 0.92)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/rocks/mossy boulder cluster large 1.png", Vector2(390, 615), 0.42, 0.8)
	var tree_points: Array[Vector2] = [Vector2(110, 150), Vector2(310, 175), Vector2(490, 140), Vector2(1040, 150), Vector2(1300, 165), Vector2(1580, 145), Vector2(160, 790), Vector2(390, 965), Vector2(890, 980), Vector2(1170, 975), Vector2(1450, 940), Vector2(1640, 970)]
	var trees: Array[String] = ["green oak tree large.png", "green wide tree large.png", "pink tree large.png"]
	for i in range(tree_points.size()):
		_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/trees/" + trees[i % trees.size()], tree_points[i], 0.54 + float(i % 3) * 0.07, 0.78)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/trees/green round tree bush large.png", Vector2(70, 565), 0.56, 0.86)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/trees/green leafy bush large.png", Vector2(1670, 600), 0.5, 0.86)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/ruins_pillars/mossy stone archway 1.png", Vector2(755, 274), 0.64, 0.82)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/ruins_pillars/glowing magic ritual platform.png", Vector2(755, 337), 0.66, 0.88)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/ruins_pillars/mossy stone archway 2.png", Vector2(1300, 480), 0.44, 0.78)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/ruins_pillars/stone ruin fragment 4.png", Vector2(1200, 485), 0.44, 0.8)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/ruins_pillars/stone ruin fragment 13.png", Vector2(1410, 520), 0.42, 0.8)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/props_bridges/hanging lantern 1.png", Vector2(820, 350), 0.42, 1.0)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/props_bridges/hanging lantern 2.png", Vector2(1040, 430), 0.42, 1.0)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/props_bridges/hanging lantern 1.png", Vector2(1245, 480), 0.42, 1.0)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/props_bridges/hanging lantern 2.png", Vector2(1475, 580), 0.42, 1.0)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/rocks/flat stone boulder 2.png", Vector2(425, 295), 0.52, 0.82)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/rocks/mossy boulder cluster large 1.png", Vector2(1460, 330), 0.48, 0.82)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/foliage_bushes/purple crystal rock.png", Vector2(970, 300), 0.58, 0.95)
	_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/foliage_bushes/purple crystal rock.png", Vector2(1390, 690), 0.58, 0.95)
	var plants: Array[String] = ["lavender flower tuft 1.png", "pink wildflowers.png", "tropical fern plant 4.png", "pink flowering bush 2.png"]
	var plant_points: Array[Vector2] = [Vector2(360, 520), Vector2(455, 620), Vector2(620, 520), Vector2(920, 650), Vector2(1050, 680), Vector2(1220, 510), Vector2(1410, 820), Vector2(1510, 650), Vector2(260, 700), Vector2(780, 850)]
	for i in range(plant_points.size()):
		_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/foliage_bushes/" + plants[i % plants.size()], plant_points[i], 0.58, 0.9)
	var border_bushes: Array[Vector2] = [Vector2(250, 360), Vector2(410, 820), Vector2(940, 900), Vector2(1670, 410)]
	for i in range(border_bushes.size()):
		_add_asset_sprite("res://universes/intro_world/mini_games/The_Broken_Mirror_World/assets/trees/green leafy bush large.png", border_bushes[i], 0.46, 0.82)
func nearby_collectible(position: Vector2) -> StringName:
	var item_index := _closest_collectible(position)
	return collectible_kinds[item_index] if item_index >= 0 else &""

func collect_nearby(position: Vector2) -> StringName:
	var item_index := _closest_collectible(position)
	if item_index < 0:
		return &""
	collected_items[item_index] = true
	queue_redraw()
	return collectible_kinds[item_index]

func _closest_collectible(position: Vector2) -> int:
	var closest := -1
	var closest_distance := 58.0
	for i in range(collectible_positions.size()):
		if collected_items[i]:
			continue
		var distance := position.distance_to(collectible_positions[i])
		if distance < closest_distance:
			closest = i
			closest_distance = distance
	return closest

func grow_after_puzzle(piece_count: int) -> void:
	var stage := clampi(piece_count, 0, 3)
	if growth_tween != null and growth_tween.is_running():
		growth_tween.kill()
	growth_tween = create_tween()
	growth_tween.set_parallel(true)
	var growth_steps: Array[float] = [0.0, 0.22, 0.44, 0.66]
	var scenery_tints: Array[Color] = [Color(0.55, 0.52, 0.68), Color(0.63, 0.62, 0.75), Color(0.75, 0.76, 0.85), Color(0.86, 0.88, 0.9)]
	var progress: float = growth_steps[stage]
	growth_tween.tween_property(self, "light", progress * 0.9, 2.4)
	growth_tween.tween_property(self, "growth", progress, 2.4)
	for sprite in sprites:
		growth_tween.tween_property(sprite, "modulate", scenery_tints[stage], 2.4)

func restore() -> void:
	if restored:
		return
	restored = true
	if growth_tween != null and growth_tween.is_running():
		growth_tween.kill()
	growth_tween = create_tween()
	growth_tween.set_parallel(true)
	growth_tween.tween_property(self, "light", 1.0, 2.8)
	growth_tween.tween_property(self, "growth", 1.0, 2.8)
	for sprite in sprites:
		growth_tween.tween_property(sprite, "modulate", Color(1.0, 0.96, 0.84), 2.8)
	growth_tween.finished.connect(_finish_world_restore)

func _finish_world_restore() -> void:
	world_restored.emit()

class GroundSurface extends Node2D:
	var world: LumoraEnvironment

	func _draw() -> void:
		var grass := Color(0.11, 0.15, 0.19).lerp(Color(0.31, 0.48, 0.29), world.growth)
		grass = grass.lerp(Color(0.42, 0.54, 0.33), world.light * 0.22)
		draw_rect(Rect2(0, 0, 1720, 1092), grass)
		for i in range(1500):
			var seed := float(i)
			var position := Vector2(fposmod(seed * 137.51 + sin(seed * 7.31) * 57.0, 1720.0), fposmod(seed * 83.17 + cos(seed * 5.27) * 41.0, 1092.0))
			var size := 1.2 + float(posmod(i * 7, 5)) * 0.55
			var alpha := 0.08 + world.growth * 0.1
			var color := Color(0.31, 0.45, 0.28, alpha) if i % 5 != 0 else Color(0.21, 0.19, 0.16, alpha * 0.7)
			draw_circle(position, size, color)

class Atmosphere extends Node2D:
	var world: LumoraEnvironment
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		if world == null:
			return
		var tint: Color = Color(0.1, 0.07, 0.25, 0.38).lerp(Color(0.96, 0.82, 0.52, 0.08), world.light)
		draw_rect(Rect2(0, 0, 1720, 1092), tint)
		_draw_moon_fog()
		_draw_fireflies()
		for i in range(5):
			var angle: float = world.elapsed * (0.18 if i % 2 == 0 else -0.16) + float(i) * TAU / 5.0
			var anchors: Array[Vector2] = [Vector2(240, 222), Vector2(1120, 202), Vector2(1310, 835), Vector2(884, 385), Vector2(1515, 555)]
			var anchor: Vector2 = anchors[i]
			var pos: Vector2 = anchor + Vector2(cos(angle) * 5.0, sin(angle * 1.3) * 4.0)
			var shard := PackedVector2Array([pos + Vector2(0, -8), pos + Vector2(5, 1), pos + Vector2(-4, 8)])
			var shard_color := Color(0.62, 0.5, 0.83, 0.26 + world.growth * 0.52)
			draw_colored_polygon(shard, shard_color)
			draw_polyline(PackedVector2Array([shard[0], shard[1], shard[2], shard[0]]), Color(0.94, 0.86, 1.0, shard_color.a), 1.2, true)
		_draw_collectibles()
		_draw_growing_flowers()

	func _draw_collectibles() -> void:
		for i in range(world.collectible_positions.size()):
			if world.collected_items[i]:
				continue
			var pos: Vector2 = world.collectible_positions[i] + Vector2(0, sin(world.elapsed * 2.0 + float(i)) * 4.0)
			var visibility := 0.38 + world.growth * 0.62
			if world.collectible_kinds[i] == &"crystal":
				draw_circle(pos, 15.0, Color(0.55, 0.38, 0.8, 0.16 * visibility))
				var gem := PackedVector2Array([pos + Vector2(0, -12), pos + Vector2(8, -2), pos + Vector2(5, 10), pos + Vector2(-5, 10), pos + Vector2(-8, -2)])
				var gem_color := Color(0.56, 0.48, 0.72, visibility).lerp(Color("efd8ff"), world.growth)
				draw_colored_polygon(gem, gem_color)
				draw_polyline(PackedVector2Array([gem[0], gem[1], gem[2], gem[3], gem[4], gem[0]]), Color(1.0, 0.94, 1.0, visibility), 1.5, true)
			else:
				draw_circle(pos + Vector2(-5, 0), 5.0, Color(0.72, 0.52, 0.78, visibility))
				draw_circle(pos + Vector2(5, 0), 5.0, Color(0.5, 0.68, 0.8, visibility))
				draw_line(pos + Vector2(0, -4), pos + Vector2(0, 5), Color(1.0, 0.92, 0.68, visibility), 2.0)
				draw_circle(pos + Vector2(0, -6), 2.0, Color(1.0, 0.92, 0.68, visibility))

	func _draw_moon_fog() -> void:
		var fog_alpha := (1.0 - world.growth) * 0.13
		for i in range(10):
			var seed := float(i)
			var center := Vector2(fposmod(seed * 283.0 + sin(world.elapsed * 0.18 + seed) * 35.0, 1720.0), fposmod(seed * 157.0 + cos(world.elapsed * 0.14 + seed) * 24.0, 1092.0))
			draw_set_transform(center, 0.0, Vector2(1.8, 0.55))
			for layer in range(4):
				var radius := 34.0 + float(layer) * 13.0
				draw_circle(Vector2.ZERO, radius, Color(0.64, 0.7, 0.88, fog_alpha * 0.1))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var moonlight := 0.04 + world.growth * 0.12
		draw_circle(Vector2(1430, 185), 245.0, Color(1.0, 0.83, 0.48, world.growth * 0.07))
		draw_circle(Vector2(1430, 185), 160.0, Color(1.0, 0.83, 0.48, moonlight * 0.35))

	func _draw_fireflies() -> void:
		for i in range(22):
			var x := fposmod(float(i * 197 + 83) + sin(world.elapsed + float(i)) * 16.0, 1720.0)
			var y := fposmod(float(i * 113 + 61) + cos(world.elapsed * 0.8 + float(i)) * 12.0, 1092.0)
			var glow := (0.22 + world.growth * 0.78) * (0.35 + 0.55 * (0.5 + 0.5 * sin(world.elapsed * 2.2 + float(i))))
			draw_circle(Vector2(x, y), 2.0, Color(1.0, 0.83, 0.55, glow))
			draw_circle(Vector2(x, y), 6.0, Color(1.0, 0.77, 0.43, glow * 0.15))

	func _draw_growing_flowers() -> void:
		if world.growth <= 0.01:
			return
		for i in range(world.flower_positions.size()):
			var pos: Vector2 = world.flower_positions[i]
			var flower_size: float = world.growth * (12.0 + float(i % 3))
			var flower_color := Color("f2a9df") if i % 2 == 0 else Color("d9b6ff")
			draw_circle(pos, flower_size * 2.4, Color(0.93, 0.76, 1.0, world.growth * 0.08))
			draw_line(pos + Vector2(0, 10), pos, Color(0.55, 0.85, 0.55, world.growth), 2.0)
			for petal in range(5):
				var angle: float = float(petal) * TAU / 5.0
				var petal_pos: Vector2 = pos + Vector2(cos(angle), sin(angle)) * flower_size
				draw_circle(petal_pos, flower_size * 0.6, Color(flower_color, world.growth))
			draw_circle(pos, flower_size * 0.45, Color("ffe9a3", world.growth))

class GardenLayout extends Node2D:
	var world: LumoraEnvironment

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		_draw_path_and_fences()

	func _draw_path_and_fences() -> void:
		var left_edge := PackedVector2Array()
		var right_edge := PackedVector2Array()
		var inner_left := PackedVector2Array()
		var inner_right := PackedVector2Array()
		var left_rail := PackedVector2Array()
		var right_rail := PackedVector2Array()
		var centers: Array[Vector2] = []
		var normals: Array[Vector2] = []
		for i in range(41):
			var progress: float = float(i) / 40.0
			var center := _path_point(progress)
			var normal := _path_normal(progress)
			centers.append(center)
			normals.append(normal)
			left_edge.append(center - normal * 75.0)
			right_edge.append(center + normal * 75.0)
			inner_left.append(center - normal * 68.0)
			inner_right.append(center + normal * 68.0)
			left_rail.append(center - normal * 112.0)
			right_rail.append(center + normal * 112.0)
		var path: PackedVector2Array = left_edge.duplicate()
		for i in range(right_edge.size() - 1, -1, -1):
			path.append(right_edge[i])
		draw_colored_polygon(path, Color(0.12, 0.15, 0.23, 0.96))
		var stoneway: PackedVector2Array = inner_left.duplicate()
		for i in range(inner_right.size() - 1, -1, -1):
			stoneway.append(inner_right[i])
		draw_colored_polygon(stoneway, Color(0.27, 0.31, 0.42).lerp(Color(0.58, 0.63, 0.67), world.growth * 0.65))
		draw_polyline(left_edge, Color(0.43, 0.48, 0.62, 0.9), 2.0, true)
		draw_polyline(right_edge, Color(0.43, 0.48, 0.62, 0.9), 2.0, true)
		for i in range(1, centers.size()):
			draw_line(inner_left[i], inner_right[i], Color(0.12, 0.16, 0.25, 0.75), 1.5)
		draw_polyline(left_rail, Color("252b42"), 4.0, true)
		draw_polyline(right_rail, Color("252b42"), 4.0, true)
		draw_polyline(left_rail, Color(0.57, 0.62, 0.75, 0.8), 1.2, true)
		draw_polyline(right_rail, Color(0.57, 0.62, 0.75, 0.8), 1.2, true)
		for i in range(0, centers.size(), 4):
			draw_line(centers[i] - normals[i] * 93.0, centers[i] - normals[i] * 116.0, Color("343a53"), 4.0)
			draw_line(centers[i] + normals[i] * 93.0, centers[i] + normals[i] * 116.0, Color("343a53"), 4.0)

	func _path_point(progress: float) -> Vector2:
		if progress < 0.36:
			return _bezier(Vector2(50, 440), Vector2(105, 440), Vector2(250, 440), Vector2(600, 325), progress / 0.36)
		return _bezier(Vector2(600, 325), Vector2(950, 325), Vector2(1200, 900), Vector2(1660, 800), (progress - 0.36) / 0.64)

	func _bezier(start: Vector2, first_control: Vector2, second_control: Vector2, finish: Vector2, progress: float) -> Vector2:
		var inverse := 1.0 - progress
		return inverse * inverse * inverse * start + 3.0 * inverse * inverse * progress * first_control + 3.0 * inverse * progress * progress * second_control + progress * progress * progress * finish

	func _path_normal(progress: float) -> Vector2:
		var before := _path_point(maxf(progress - 0.01, 0.0))
		var after := _path_point(minf(progress + 0.01, 1.0))
		var tangent := (after - before).normalized()
		return Vector2(-tangent.y, tangent.x)
