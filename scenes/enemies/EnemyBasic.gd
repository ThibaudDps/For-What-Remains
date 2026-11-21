class_name EnemyBasic
extends CharacterBody2D

signal health_changed(current_health: int, max_health: int)
signal defeated

@export_range(0.0, 500.0, 1.0) var move_speed: float = 110.0
@export_range(1, 10, 1) var contact_damage: int = 1
@export_range(0.1, 5.0, 0.1) var contact_damage_cooldown: float = 0.8
@export_range(1, 20, 1) var max_health: int = 3
@export_range(0.1, 1.0, 0.05) var stun_opacity: float = 0.45
@export_range(0.1, 1.0, 0.05) var dash_time_scale: float = 0.5
@export_range(0.1, 1.0, 0.05) var super_charge_time_scale: float = 0.35
@export var artifact_reward_id: StringName = &"artifact_placeholder"

@onready var detection_area: Area2D = $DetectionArea
@onready var damage_area: Area2D = $DamageArea

var target: Player
var current_health: int
var _contact_damage_time_remaining := 0.0
var _stun_time_remaining := 0.0
var _base_modulate := Color.WHITE
var _recoil_velocity := Vector2.ZERO
var _recoil_time_remaining := 0.0


func _ready() -> void:
	_base_modulate = modulate
	current_health = max_health
	detection_area.body_entered.connect(on_detection_body_entered)
	detection_area.body_exited.connect(on_detection_body_exited)

	for body in detection_area.get_overlapping_bodies():
		on_detection_body_entered(body)


func _physics_process(delta: float) -> void:
	var scaled_delta := delta * get_effective_time_scale()
	_contact_damage_time_remaining = maxf(_contact_damage_time_remaining - scaled_delta, 0.0)
	var was_stunned := is_stunned()
	_stun_time_remaining = maxf(_stun_time_remaining - scaled_delta, 0.0)
	_recoil_time_remaining = maxf(_recoil_time_remaining - scaled_delta, 0.0)
	if was_stunned and not is_stunned():
		modulate = _base_modulate

	if is_recoiling():
		velocity = _recoil_velocity * get_effective_time_scale()
		move_and_slide()
		_recoil_velocity = _recoil_velocity.move_toward(Vector2.ZERO, 900.0 * scaled_delta)
		return

	if is_stunned():
		velocity = Vector2.ZERO
		move_and_slide()
		return

	velocity = get_chase_velocity()

	move_and_slide()
	try_contact_damage()


func get_chase_velocity() -> Vector2:
	if is_instance_valid(target):
		return global_position.direction_to(target.global_position) * move_speed * get_effective_time_scale()
	return Vector2.ZERO


func try_contact_damage() -> void:
	if _contact_damage_time_remaining > 0.0:
		return

	for body in damage_area.get_overlapping_bodies():
		if body is Player and body.take_damage(contact_damage):
			_contact_damage_time_remaining = contact_damage_cooldown
			return


func take_damage(amount: int) -> bool:
	if amount <= 0 or current_health <= 0:
		return false

	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		defeated.emit()
		queue_free()
	return true


func apply_stun(duration: float) -> void:
	if duration <= 0.0 or current_health <= 0:
		return

	_stun_time_remaining = maxf(_stun_time_remaining, duration)
	modulate = _base_modulate
	modulate.a = _base_modulate.a * stun_opacity


func is_stunned() -> bool:
	return _stun_time_remaining > 0.0


func apply_recoil(direction: Vector2, force: float, duration: float) -> void:
	if force <= 0.0 or duration <= 0.0 or current_health <= 0:
		return

	var recoil_direction := direction.normalized()
	if recoil_direction.is_zero_approx():
		recoil_direction = Vector2.RIGHT
	_recoil_velocity = recoil_direction * force
	_recoil_time_remaining = maxf(_recoil_time_remaining, duration)


func is_recoiling() -> bool:
	return _recoil_time_remaining > 0.0


func get_effective_time_scale() -> float:
	if is_instance_valid(target) and target.is_super_charging():
		return super_charge_time_scale
	if is_instance_valid(target) and target.is_dashing():
		return dash_time_scale
	return 1.0


func on_detection_body_entered(body: Node2D) -> void:
	if body is Player:
		target = body


func on_detection_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
