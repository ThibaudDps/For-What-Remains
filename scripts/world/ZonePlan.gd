class_name ZonePlan
extends RefCounted

enum AreaKind { GROUND, DECOR }
enum SpawnKind { PLAYER, ENEMY, ENEMY_TANK, ENEMY_RANGED, MEMORY_PEARL, EXIT }
enum TileKind { GROUND, DECOR }

var request: ZoneRequest
var bounds: Rect2
var player_spawn := Vector2.ZERO
var areas: Array[Dictionary] = []
var tiles: Array[Dictionary] = []
var spawns: Array[Dictionary] = []


func _init(zone_request: ZoneRequest, zone_bounds: Rect2) -> void:
	request = zone_request
	bounds = zone_bounds


func add_area(kind: AreaKind, center: Vector2, size: Vector2, variant := 0) -> void:
	areas.append({
		"kind": kind,
		"center": center,
		"size": size,
		"variant": variant,
	})


func add_spawn(kind: SpawnKind, position: Vector2, health := 0, variant := 0) -> void:
	spawns.append({
		"kind": kind,
		"position": position,
		"health": maxi(health, 0),
		"variant": variant,
	})


func add_tile(kind: TileKind, cell: Vector2i, variant := 0) -> void:
	tiles.append({
		"kind": kind,
		"cell": cell,
		"variant": variant,
	})


func count_spawns(kind: SpawnKind) -> int:
	return spawns.filter(func(spawn: Dictionary) -> bool: return spawn.kind == kind).size()


func count_enemy_spawns() -> int:
	return spawns.filter(
		func(spawn: Dictionary) -> bool:
			return spawn.kind in [SpawnKind.ENEMY, SpawnKind.ENEMY_TANK, SpawnKind.ENEMY_RANGED]
	).size()


func get_signature() -> String:
	return JSON.stringify({
		"fragment": request.fragment_id,
		"region": request.region_id,
		"zone": request.zone_index,
		"strate": request.strate,
		"seed": request.seed,
		"areas": areas,
		"tiles": tiles,
		"spawns": spawns,
	})
