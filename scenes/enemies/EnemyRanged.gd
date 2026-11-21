class_name EnemyRanged
extends EnemyBasic

@export var projectile_scene: PackedScene
@export_range(50.0, 800.0, 10.0) var attack_range := 340.0
@export_range(20.0, 500.0, 10.0) var preferred_distance := 230.0
@export_range(20.0, 500.0, 10.0) var retreat_distance := 150.0
@export_range(0.2, 5.0, 0.1) var shot_cooldown := 1.4

var _shot_time_remaining := 0.6


func _physics_process(delta: float) -> void:
	_shot_time_remaining = maxf(_shot_time_remaining - delta * get_effective_time_scale(), 0.0)
	super._physics_process(delta)
	if not is_stunned() and not is_recoiling():
		_try_shoot()


func get_chase_velocity() -> Vector2:
	if not is_instance_valid(target):
		return Vector2.ZERO
	var distance := global_position.distance_to(target.global_position)
	if distance > preferred_distance:
		return global_position.direction_to(target.global_position) * move_speed * get_effective_time_scale()
	if distance < retreat_distance:
		return target.global_position.direction_to(global_position) * move_speed * get_effective_time_scale()
	return Vector2.ZERO


func try_contact_damage() -> void:
	pass


func _try_shoot() -> void:
	if _shot_time_remaining > 0.0 or projectile_scene == null or not is_instance_valid(target):
		return
	if global_position.distance_to(target.global_position) > attack_range:
		return
	var shot_direction := global_position.direction_to(target.global_position)
	var projectile := projectile_scene.instantiate() as EnemyProjectile
	projectile.global_position = global_position + shot_direction * 24.0
	projectile.launch(shot_direction)
	get_parent().add_child(projectile)
	_shot_time_remaining = shot_cooldown
