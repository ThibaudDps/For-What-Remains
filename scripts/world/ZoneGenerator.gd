class_name ZoneGenerator
extends RefCounted

const TILE_SOURCE_SIZE := 16
const TILE_RENDER_SCALE := 2
const CELL_SIZE := float(TILE_SOURCE_SIZE * TILE_RENDER_SCALE)
const EDGE_MARGIN := 48.0
const MIN_CENTER_DISTANCE := 72.0


static func generate(request: ZoneRequest) -> ZonePlan:
	var world_size := Vector2(request.size) * CELL_SIZE
	var bounds := Rect2(-world_size * 0.5, world_size)
	var plan := ZonePlan.new(request, bounds)
	var random := RandomNumberGenerator.new()
	random.seed = request.seed
	var occupied: Array[Vector2] = [Vector2.ZERO]

	plan.player_spawn = Vector2.ZERO
	plan.add_area(ZonePlan.AreaKind.GROUND, bounds.get_center(), bounds.size)
	_add_ground_tiles(plan, random)
	for index in 3:
		var patch_cell := Vector2i(
			random.randi_range(-request.size.x / 2 + 2, request.size.x / 2 - 3),
			random.randi_range(-request.size.y / 2 + 2, request.size.y / 2 - 3)
		)
		var patch_position := Vector2(patch_cell) * CELL_SIZE
		var patch_size_in_cells := Vector2i(random.randi_range(2, 4), random.randi_range(1, 2))
		var patch_size := Vector2(patch_size_in_cells) * CELL_SIZE
		plan.add_area(ZonePlan.AreaKind.DECOR, patch_position, patch_size, index)
		_add_decor_patch(plan, patch_cell, patch_size_in_cells, index)

	plan.add_spawn(ZonePlan.SpawnKind.PLAYER, plan.player_spawn)
	var normal_count := get_normal_enemy_count(request.strate)
	var normal_health := get_normal_enemy_health(request.strate)
	for index in normal_count:
		plan.add_spawn(
			ZonePlan.SpawnKind.ENEMY,
			_random_point(bounds, random, occupied, 58.0),
			normal_health,
			index
		)
	for index in get_ranged_enemy_count(request.strate):
		plan.add_spawn(
			ZonePlan.SpawnKind.ENEMY_RANGED,
			_random_point(bounds, random, occupied, 90.0),
			2,
			index
		)
	for index in get_tank_enemy_count(request.strate):
		plan.add_spawn(
			ZonePlan.SpawnKind.ENEMY_TANK,
			_random_point(bounds, random, occupied, 110.0),
			5,
			index
		)
	for index in 5:
		plan.add_spawn(
			ZonePlan.SpawnKind.MEMORY_PEARL,
			_random_point(bounds, random, occupied, 40.0),
			0,
			index
		)
	var exit_x := bounds.end.x - EDGE_MARGIN if random.randi_range(0, 1) == 1 else bounds.position.x + EDGE_MARGIN
	var exit_y := random.randf_range(bounds.position.y + EDGE_MARGIN, bounds.end.y - EDGE_MARGIN)
	plan.add_spawn(ZonePlan.SpawnKind.EXIT, Vector2(exit_x, exit_y))
	return plan


static func get_normal_enemy_count(strate: int) -> int:
	return 5 + ceili(float(maxi(strate, 1)) * 0.75)


static func get_normal_enemy_health(strate: int) -> int:
	return 1 + floori(float(maxi(strate, 1) - 1) / 2.0)


static func get_ranged_enemy_count(strate: int) -> int:
	var safe_strate := maxi(strate, 1)
	return 0 if safe_strate < 2 else 1 + (safe_strate - 2) / 3


static func get_tank_enemy_count(strate: int) -> int:
	var safe_strate := maxi(strate, 1)
	return 0 if safe_strate < 3 else 1 + (safe_strate - 3) / 3


static func _add_ground_tiles(plan: ZonePlan, random: RandomNumberGenerator) -> void:
	var half_size := plan.request.size / 2
	for y in range(-half_size.y, plan.request.size.y - half_size.y):
		for x in range(-half_size.x, plan.request.size.x - half_size.x):
			plan.add_tile(ZonePlan.TileKind.GROUND, Vector2i(x, y), _ground_variant(x, y, plan.request.seed))


## Bruit cohérent bon marché : une valeur par nœud de grille, interpolée entre les nœuds.
## Un simple tirage par case donne un grésillement uniforme ; en interpolant, les nuances
## se regroupent en plaques et le sol cesse d'avoir l'air semé au hasard.
static func _value_noise(x: float, y: float, seed_value: int, scale: float) -> float:
	var sx := x / scale
	var sy := y / scale
	var x0 := floori(sx)
	var y0 := floori(sy)
	var fx := sx - float(x0)
	var fy := sy - float(y0)
	# Lissage : les transitions entre plaques deviennent douces au lieu d'être anguleuses.
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var top := lerpf(_hash_cell(x0, y0, seed_value), _hash_cell(x0 + 1, y0, seed_value), fx)
	var bottom := lerpf(_hash_cell(x0, y0 + 1, seed_value), _hash_cell(x0 + 1, y0 + 1, seed_value), fx)
	return lerpf(top, bottom, fy)


static func _hash_cell(x: int, y: int, seed_value: int) -> float:
	var h := (x * 374761393 + y * 668265263 + seed_value * 1442695040888963407) & 0x7FFFFFFF
	h = (h ^ (h >> 13)) * 1274126177
	return float((h ^ (h >> 16)) & 0xFFFF) / 65535.0


## Choix de la dalle de sol. Deux échelles de bruit se superposent : de larges plaques
## de teinte, puis de petites irrégularités, pour un sol qui respire sans bruit de fond.
static func _ground_variant(x: int, y: int, seed_value: int) -> int:
	var broad := _value_noise(float(x), float(y), seed_value, 7.0)
	var fine := _value_noise(float(x), float(y), seed_value + 911, 2.3)
	var blended := broad * 0.72 + fine * 0.28
	if blended > 0.78:
		return 4 + int(fine * 3.0) % 4
	if blended > 0.46:
		return 1 + int(fine * 3.0) % 3
	return 0


static func _add_decor_patch(
	plan: ZonePlan,
	center_cell: Vector2i,
	size_in_cells: Vector2i,
	variant: int
) -> void:
	var start := center_cell - size_in_cells / 2
	for y in size_in_cells.y:
		for x in size_in_cells.x:
			plan.add_tile(ZonePlan.TileKind.DECOR, start + Vector2i(x, y), variant)


static func _random_point(
	bounds: Rect2,
	random: RandomNumberGenerator,
	occupied: Array[Vector2],
	minimum_spacing: float
) -> Vector2:
	for attempt in 32:
		var point := Vector2(
			random.randf_range(bounds.position.x + EDGE_MARGIN, bounds.end.x - EDGE_MARGIN),
			random.randf_range(bounds.position.y + EDGE_MARGIN, bounds.end.y - EDGE_MARGIN)
		).snapped(Vector2(12.0, 12.0))
		if point.length() < MIN_CENTER_DISTANCE:
			continue
		if occupied.all(func(other: Vector2) -> bool: return point.distance_to(other) >= minimum_spacing):
			occupied.append(point)
			return point
	var fallback := Vector2(bounds.end.x - EDGE_MARGIN, bounds.end.y - EDGE_MARGIN)
	occupied.append(fallback)
	return fallback
