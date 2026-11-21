class_name EnemySpawner
extends Node2D

@export var enemy_scene: PackedScene
@export_range(1, 10, 1) var max_active_enemies: int = 3
@export_range(0.1, 10.0, 0.1) var respawn_delay: float = 1.2
@export var initial_enemy_path: NodePath
@export var spawning_enabled := true

var _active_enemies: Array[EnemyBasic] = []
var _next_spawn_point := 0


func _ready() -> void:
	call_deferred("start_spawning")


func start_spawning() -> void:
	if not spawning_enabled:
		return

	var initial_enemy := get_node_or_null(initial_enemy_path) as EnemyBasic
	if initial_enemy != null:
		register_enemy(initial_enemy)
		_next_spawn_point = 1

	fill_available_slots()


func fill_available_slots() -> void:
	while spawning_enabled and _active_enemies.size() < max_active_enemies:
		spawn_enemy()


func stop_and_clear() -> void:
	spawning_enabled = false
	var initial_enemy := get_node_or_null(initial_enemy_path) as EnemyBasic
	if initial_enemy != null and initial_enemy not in _active_enemies:
		initial_enemy.queue_free()
	for enemy in _active_enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_active_enemies.clear()


func restart_spawning() -> void:
	spawning_enabled = true
	fill_available_slots()


func spawn_enemy() -> EnemyBasic:
	if enemy_scene == null or get_child_count() == 0:
		return null

	var spawn_point := get_child(_next_spawn_point % get_child_count()) as Marker2D
	_next_spawn_point += 1
	if spawn_point == null:
		return null

	var enemy := enemy_scene.instantiate() as EnemyBasic
	get_parent().add_child(enemy)
	enemy.global_position = spawn_point.global_position
	register_enemy(enemy)
	return enemy


func register_enemy(enemy: EnemyBasic) -> void:
	if enemy == null or enemy in _active_enemies:
		return

	_active_enemies.append(enemy)
	enemy.defeated.connect(on_enemy_defeated.bind(enemy), CONNECT_ONE_SHOT)


func on_enemy_defeated(enemy: EnemyBasic) -> void:
	_active_enemies.erase(enemy)
	if not spawning_enabled:
		return

	await get_tree().create_timer(respawn_delay).timeout
	if is_inside_tree() and spawning_enabled and _active_enemies.size() < max_active_enemies:
		spawn_enemy()
