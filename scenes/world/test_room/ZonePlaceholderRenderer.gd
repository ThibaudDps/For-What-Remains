class_name ZonePlaceholderRenderer
extends Node2D

@export var enemy_scene: PackedScene
@export var tank_enemy_scene: PackedScene
@export var ranged_enemy_scene: PackedScene
@export var memory_pearl_scene: PackedScene

@onready var ground_layer: TileMapLayer = $GeneratedGround
@onready var boundary: StaticBody2D = $Boundary
@onready var boundary_top: CollisionShape2D = $Boundary/Top
@onready var boundary_bottom: CollisionShape2D = $Boundary/Bottom
@onready var boundary_left: CollisionShape2D = $Boundary/Left
@onready var boundary_right: CollisionShape2D = $Boundary/Right
@onready var runtime_objects: Node2D = $RuntimeObjects

const TILE_SOURCE_ID := 0
const GROUND_TILES: Array[Vector2i] = [
	Vector2i(0, 0),
	Vector2i(1, 0),
	Vector2i(2, 0),
	Vector2i(3, 0),
]
const DECOR_TILES: Array[Vector2i] = [
	Vector2i(0, 1),
	Vector2i(1, 1),
	Vector2i(2, 1),
	Vector2i(3, 1),
]

var current_plan: ZonePlan


func render_zone(plan: ZonePlan) -> void:
	clear_zone()
	current_plan = plan
	_update_boundary(plan.bounds)
	_set_boundary_enabled(true)
	for tile in plan.tiles:
		_render_tile(tile)
	for spawn in plan.spawns:
		_render_spawn(spawn)


func clear_zone() -> void:
	current_plan = null
	ground_layer.clear()
	_set_boundary_enabled(false)
	for child in runtime_objects.get_children():
		child.free()


func _render_tile(tile: Dictionary) -> void:
	var atlas_tiles := GROUND_TILES if tile.kind == ZonePlan.TileKind.GROUND else DECOR_TILES
	var atlas_coordinates := atlas_tiles[tile.variant % atlas_tiles.size()]
	ground_layer.set_cell(tile.cell, TILE_SOURCE_ID, atlas_coordinates)


func _render_spawn(spawn: Dictionary) -> void:
	match spawn.kind:
		ZonePlan.SpawnKind.ENEMY:
			_spawn_enemy(enemy_scene, spawn)
		ZonePlan.SpawnKind.ENEMY_TANK:
			_spawn_enemy(tank_enemy_scene, spawn)
		ZonePlan.SpawnKind.ENEMY_RANGED:
			_spawn_enemy(ranged_enemy_scene, spawn)
		ZonePlan.SpawnKind.MEMORY_PEARL:
			var pickup := memory_pearl_scene.instantiate() as MemoryPearlPickup
			pickup.position = spawn.position
			runtime_objects.add_child(pickup)
		ZonePlan.SpawnKind.EXIT:
			var marker := Polygon2D.new()
			marker.name = "ZoneExitPlaceholder"
			marker.position = spawn.position
			marker.polygon = PackedVector2Array([-Vector2(14, 14), Vector2(14, -14), Vector2(14, 14), Vector2(-14, 14)])
			marker.color = Color(0.3, 0.3, 0.3, 1.0)
			runtime_objects.add_child(marker)


func _spawn_enemy(scene: PackedScene, spawn: Dictionary) -> void:
	if scene == null:
		push_error("Missing enemy scene for generated spawn")
		return
	var enemy := scene.instantiate() as EnemyBasic
	enemy.max_health = spawn.health
	enemy.position = spawn.position
	runtime_objects.add_child(enemy)


func _update_boundary(bounds: Rect2) -> void:
	var thickness := ZoneGenerator.CELL_SIZE
	_set_boundary_shape(boundary_top, Vector2(bounds.size.x + thickness * 2.0, thickness))
	_set_boundary_shape(boundary_bottom, Vector2(bounds.size.x + thickness * 2.0, thickness))
	_set_boundary_shape(boundary_left, Vector2(thickness, bounds.size.y))
	_set_boundary_shape(boundary_right, Vector2(thickness, bounds.size.y))
	boundary_top.position = Vector2(bounds.get_center().x, bounds.position.y - thickness * 0.5)
	boundary_bottom.position = Vector2(bounds.get_center().x, bounds.end.y + thickness * 0.5)
	boundary_left.position = Vector2(bounds.position.x - thickness * 0.5, bounds.get_center().y)
	boundary_right.position = Vector2(bounds.end.x + thickness * 0.5, bounds.get_center().y)


func _set_boundary_shape(collision: CollisionShape2D, size: Vector2) -> void:
	var rectangle := collision.shape as RectangleShape2D
	rectangle.size = size


func _set_boundary_enabled(is_enabled: bool) -> void:
	boundary_top.disabled = not is_enabled
	boundary_bottom.disabled = not is_enabled
	boundary_left.disabled = not is_enabled
	boundary_right.disabled = not is_enabled
