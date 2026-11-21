class_name Player
extends CharacterBody2D

signal health_changed(current_health: int, max_health: int)
signal super_charge_changed(current_charge: int, max_charge: int)
signal memory_pearl_count_changed(current_count: int)
signal died

@export_range(0.0, 1000.0, 1.0) var move_speed: float = 240.0
@export_range(0.0, 10000.0, 10.0) var acceleration: float = 1800.0
@export_range(0.0, 10000.0, 10.0) var deceleration: float = 2200.0
@export_range(0.0, 2000.0, 1.0) var dash_speed: float = 600.0
@export_range(0.01, 1.0, 0.01) var dash_duration: float = 0.14
@export_range(2.0, 3.0, 0.1) var dash_cooldown: float = 2.5
@export_range(0.01, 1.0, 0.01) var invincibility_duration: float = 0.25
@export_range(0.1, 1.0, 0.05) var dash_opacity: float = 0.1
@export_range(1, 10, 1) var dash_impact_damage: int = 1
@export_range(0.0, 2.0, 0.05) var dash_stun_duration: float = 0.6
@export_range(20.0, 100.0, 1.0) var dash_impact_range: float = 40.0
@export_range(1, 20, 1) var max_health: int = 3
@export_range(1, 10, 1) var attack_damage: int = 1
@export_range(20.0, 200.0, 1.0) var attack_range: float = 90.0
@export_range(0.0, 1.0, 0.01) var attack_stun_duration: float = 0.1
@export_range(0.01, 1.0, 0.01) var attack_duration: float = 0.12
@export_range(0.1, 2.0, 0.05) var attack_cooldown: float = 0.35
@export_range(1, 10, 1) var max_super_charge: int = 5
@export_range(1, 20, 1) var super_damage: int = 3
@export_range(40.0, 400.0, 5.0) var super_radius: float = 180.0
@export_range(0.1, 3.0, 0.05) var super_charge_duration: float = 0.75
@export_range(0.1, 1.0, 0.05) var super_release_duration: float = 0.3
@export_range(0.0, 2.0, 0.05) var super_stun_duration: float = 0.8
@export_range(0.0, 1.0, 0.05) var super_charge_move_multiplier: float = 0.5
@export_range(0.0, 500.0, 5.0) var attack_recoil_force: float = 130.0
@export_range(0.0, 500.0, 5.0) var dash_recoil_force: float = 220.0
@export_range(0.0, 800.0, 5.0) var super_recoil_force: float = 380.0
@export_range(0.0, 1.0, 0.01) var critical_recoil_chance: float = 0.18
@export_range(1.0, 4.0, 0.1) var critical_recoil_multiplier: float = 2.0
@export_range(0.1, 3.0, 0.05) var death_animation_duration := 0.85

@onready var attack_visual: Node2D = $AttackVisual
@onready var super_attack_visual: SuperAttackVisual = $SuperAttackVisual
@onready var super_glow_visual: SuperGlowVisual = $SuperGlowVisual
@onready var camera_shake: CameraShake = $Camera2D
@onready var artifact_rewards: ArtifactRewardTracker = $ArtifactRewards
@onready var equipment_inventory: EquipmentInventory = $EquipmentInventory
@onready var expedition_state: ExpeditionState = $ExpeditionState
@onready var health_bar: Node2D = $HealthBar
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var current_health: int
var current_super_charge: int = 0
var memory_pearl_count: int = 0

var _last_move_direction := Vector2.DOWN
var _dash_direction := Vector2.ZERO
var _dash_time_remaining := 0.0
var _dash_cooldown_remaining := 0.0
var _invincibility_time_remaining := 0.0
var _attack_time_remaining := 0.0
var _attack_cooldown_remaining := 0.0
var _dash_hit_targets: Array[int] = []
var _base_modulate := Color.WHITE
var _is_super_charging := false
var _super_charge_time := 0.0
var _super_release_time_remaining := 0.0
var last_attack_had_critical_recoil := false
var _base_attack_damage := 1
var _base_attack_cooldown := 0.35
var _base_max_health := 3
var _is_defeated := false
var _touch_movement_intent := Vector2.ZERO
var _touch_super_pressed := false
var _touch_super_pending := false


func _ready() -> void:
	_base_modulate = modulate
	_base_attack_damage = attack_damage
	_base_attack_cooldown = attack_cooldown
	_base_max_health = max_health
	current_health = max_health
	equipment_inventory.loadout_changed.connect(apply_equipment_bonuses)
	apply_equipment_bonuses()
	super_glow_visual.set_charge(current_super_charge, max_super_charge)


func _physics_process(delta: float) -> void:
	if _is_defeated:
		velocity = Vector2.ZERO
		return
	var was_dashing := is_dashing()
	_dash_time_remaining = maxf(_dash_time_remaining - delta, 0.0)
	_dash_cooldown_remaining = maxf(_dash_cooldown_remaining - delta, 0.0)
	_invincibility_time_remaining = maxf(_invincibility_time_remaining - delta, 0.0)
	_attack_time_remaining = maxf(_attack_time_remaining - delta, 0.0)
	_attack_cooldown_remaining = maxf(_attack_cooldown_remaining - delta, 0.0)
	update_super_attack(delta)

	if was_dashing and not is_dashing():
		set_dash_visual(false)
		camera_shake.set_dash_lag(false)
	if attack_visual.visible and not is_attacking():
		attack_visual.visible = false

	var movement_intent := get_movement_intent()
	if not movement_intent.is_zero_approx():
		_last_move_direction = movement_intent.normalized()

	if Input.is_action_just_pressed("super_attack") and can_start_super_attack():
		start_super_charge()
	if _is_super_charging and Input.is_action_just_released("super_attack"):
		release_super_attack()
	if Input.is_action_just_pressed("dash") and can_dash() and not _is_dash_suppressed_by_ui():
		start_dash(_last_move_direction)
	if can_attack():
		try_auto_attack()

	if is_dashing():
		velocity = _dash_direction * dash_speed
	else:
		var movement_multiplier := super_charge_move_multiplier if _is_super_charging else 1.0
		var target_velocity := movement_intent * move_speed * movement_multiplier
		var velocity_change := acceleration if not movement_intent.is_zero_approx() else deceleration
		velocity = velocity.move_toward(target_velocity, velocity_change * delta)

	move_and_slide()
	if is_dashing():
		try_dash_impact()


func get_movement_intent() -> Vector2:
	var desktop_intent := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	return _touch_movement_intent if _touch_movement_intent.length_squared() > desktop_intent.length_squared() else desktop_intent


func set_touch_movement_intent(intent: Vector2) -> void:
	_touch_movement_intent = intent.limit_length(1.0)


func snap_camera_to_player() -> void:
	# Les changements de zone téléportent le joueur après l'initialisation de la
	# caméra. Réinitialiser le lissage évite une première image décalée.
	camera_shake.reset_smoothing()
	camera_shake.force_update_scroll()


func request_touch_dash(direction: Vector2) -> void:
	if not direction.is_zero_approx():
		_last_move_direction = direction.normalized()
	start_dash(_last_move_direction)


func set_touch_super_charge(is_pressed: bool) -> void:
	if is_pressed:
		_touch_super_pressed = true
		if can_start_super_attack():
			start_super_charge()
	elif _touch_super_pressed:
		_touch_super_pressed = false
		if _is_super_charging:
			release_super_attack()


func set_touch_super_hold_pending(is_pending: bool) -> void:
	_touch_super_pending = is_pending


func cancel_touch_input() -> void:
	_touch_movement_intent = Vector2.ZERO
	_touch_super_pressed = false
	_touch_super_pending = false
	if _is_super_charging:
		_is_super_charging = false
		_super_charge_time = 0.0
		super_attack_visual.hide_wave()


func can_dash() -> bool:
	return _dash_cooldown_remaining <= 0.0 and not is_dashing() and not _is_super_charging


func _is_dash_suppressed_by_ui() -> bool:
	var controller_input := get_tree().root.get_node_or_null("ControllerInput")
	return controller_input != null and controller_input.has_method("should_suppress_dash") and controller_input.call("should_suppress_dash")


func is_dashing() -> bool:
	return _dash_time_remaining > 0.0


func is_invincible() -> bool:
	return _invincibility_time_remaining > 0.0


func can_attack() -> bool:
	return (
		_attack_cooldown_remaining <= 0.0
		and not is_dashing()
		and not _is_super_charging
		and not (_touch_super_pending and current_super_charge >= max_super_charge)
	)


func is_attacking() -> bool:
	return _attack_time_remaining > 0.0


func is_defeated() -> bool:
	return _is_defeated


func take_damage(amount: int) -> bool:
	if amount <= 0 or is_invincible() or current_health <= 0:
		return false

	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		_is_defeated = true
		velocity = Vector2.ZERO
		collision_shape.set_deferred("disabled", true)
		died.emit()
	return true


func play_death_animation() -> void:
	if not _is_defeated:
		return
	health_bar.hide()
	attack_visual.hide()
	super_glow_visual.hide()
	super_attack_visual.hide_wave()
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(0.65, 0.65), death_animation_duration)
	tween.tween_property(self, "modulate:a", 0.0, death_animation_duration)
	await tween.finished
	hide()


func restore_full_health() -> void:
	_is_defeated = false
	show()
	scale = Vector2.ONE
	modulate = _base_modulate
	collision_shape.set_deferred("disabled", false)
	current_health = max_health
	health_changed.emit(current_health, max_health)


func collect_memory_pearls(amount: int) -> void:
	if amount <= 0:
		return

	memory_pearl_count += amount
	memory_pearl_count_changed.emit(memory_pearl_count)


func add_memory_pearls(amount: int) -> void:
	collect_memory_pearls(amount)


func spend_memory_pearls(amount: int) -> bool:
	if amount < 0 or memory_pearl_count < amount:
		return false
	memory_pearl_count -= amount
	memory_pearl_count_changed.emit(memory_pearl_count)
	return true


func apply_equipment_bonuses() -> void:
	if equipment_inventory == null:
		return
	var bonuses := equipment_inventory.get_total_bonuses()
	var old_max_health := max_health
	attack_damage = _base_attack_damage + bonuses.x
	max_health = _base_max_health + bonuses.y
	attack_cooldown = _base_attack_cooldown * maxf(0.5, 1.0 - bonuses.z * 0.08)
	current_health = clampi(current_health + max_health - old_max_health, 0, max_health)
	health_changed.emit(current_health, max_health)


func try_auto_attack() -> void:
	var nearest_enemy := find_nearest_enemy_in_range()
	if nearest_enemy != null:
		start_attack(nearest_enemy)


func find_nearest_enemy_in_range() -> EnemyBasic:
	var nearest_enemy: EnemyBasic
	var nearest_distance := attack_range

	for node in get_tree().get_nodes_in_group("enemies"):
		if node is EnemyBasic:
			var enemy := node as EnemyBasic
			var distance := global_position.distance_to(enemy.global_position)
			if distance <= nearest_distance:
				nearest_enemy = enemy
				nearest_distance = distance

	return nearest_enemy


func start_attack(target: EnemyBasic = null, requested_direction := Vector2.ZERO) -> void:
	if not can_attack():
		return
	var attack_direction := requested_direction.normalized()
	if is_instance_valid(target):
		var offset: Vector2 = target.global_position - global_position
		if offset.length() > attack_range:
			return
		attack_direction = offset.normalized()
	if attack_direction.is_zero_approx():
		attack_direction = _last_move_direction

	_attack_time_remaining = attack_duration
	_attack_cooldown_remaining = attack_cooldown
	attack_visual.position = attack_direction * (attack_range * 0.55)
	attack_visual.rotation = attack_direction.angle()
	attack_visual.visible = true
	var hit_landed := damage_enemy(target, attack_damage) if is_instance_valid(target) else false
	last_attack_had_critical_recoil = hit_landed and randf() < critical_recoil_chance
	if hit_landed:
		camera_shake.shake(3.5 if last_attack_had_critical_recoil else 2.0, 0.12 if last_attack_had_critical_recoil else 0.1)
	if hit_landed and is_instance_valid(target) and target.current_health > 0:
		var recoil_force := attack_recoil_force * (critical_recoil_multiplier if last_attack_had_critical_recoil else 1.0)
		target.apply_recoil(attack_direction, recoil_force, 0.16 if last_attack_had_critical_recoil else 0.12)
		target.apply_stun(attack_stun_duration)


func start_dash(direction: Vector2) -> void:
	if not can_dash():
		return

	_dash_direction = direction.normalized()
	if _dash_direction.is_zero_approx():
		_dash_direction = _last_move_direction
	_dash_time_remaining = dash_duration
	_dash_cooldown_remaining = dash_cooldown
	_invincibility_time_remaining = invincibility_duration
	_dash_hit_targets.clear()
	set_dash_visual(true)
	camera_shake.set_dash_lag(true)


func try_dash_impact() -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		if not node is EnemyBasic:
			continue

		var enemy := node as EnemyBasic
		var enemy_id := enemy.get_instance_id()
		if enemy_id in _dash_hit_targets:
			continue
		if global_position.distance_to(enemy.global_position) > dash_impact_range:
			continue

		_dash_hit_targets.append(enemy_id)
		var hit_landed := damage_enemy(enemy, dash_impact_damage)
		if hit_landed:
			camera_shake.shake(4.0, 0.14)
		if hit_landed and enemy.current_health > 0:
			enemy.apply_recoil(_dash_direction, dash_recoil_force, 0.18)
			enemy.apply_stun(dash_stun_duration)


func damage_enemy(enemy: EnemyBasic, damage: int) -> bool:
	if not is_instance_valid(enemy) or enemy.current_health <= 0:
		return false

	var damaged := enemy.take_damage(damage)
	if damaged and enemy.current_health == 0:
		expedition_state.register_enemy_defeat()
		add_super_charge(1)
		var current_strate := expedition_state.get_current_zone_request().strate
		artifact_rewards.try_grant_artifact(enemy.artifact_reward_id, -1.0, current_strate)
	return damaged


func add_super_charge(amount: int) -> void:
	if amount <= 0:
		return

	current_super_charge = mini(current_super_charge + amount, max_super_charge)
	super_charge_changed.emit(current_super_charge, max_super_charge)
	super_glow_visual.set_charge(current_super_charge, max_super_charge)


func can_start_super_attack() -> bool:
	return current_super_charge >= max_super_charge and not _is_super_charging and not is_dashing()


func is_super_charging() -> bool:
	return _is_super_charging


func start_super_charge() -> void:
	if not can_start_super_attack():
		return

	_is_super_charging = true
	_super_charge_time = 0.0
	super_attack_visual.begin_charge(super_radius)


func update_super_attack(delta: float) -> void:
	if _is_super_charging:
		_super_charge_time = minf(_super_charge_time + delta, super_charge_duration)
		var progress := _super_charge_time / maxf(super_charge_duration, 0.001)
		super_attack_visual.update_charge(progress, super_radius)
	elif _super_release_time_remaining > 0.0:
		_super_release_time_remaining = maxf(_super_release_time_remaining - delta, 0.0)
		var progress := 1.0 - (_super_release_time_remaining / maxf(super_release_duration, 0.001))
		super_attack_visual.update_release(progress, super_radius)
		if _super_release_time_remaining <= 0.0:
			super_attack_visual.hide_wave()


func release_super_attack() -> void:
	if not _is_super_charging:
		return

	_is_super_charging = false
	_super_release_time_remaining = super_release_duration
	current_super_charge = 0
	super_charge_changed.emit(current_super_charge, max_super_charge)
	super_glow_visual.set_charge(current_super_charge, max_super_charge)
	super_attack_visual.begin_release()
	camera_shake.shake(14.0, 0.38)

	for node in get_tree().get_nodes_in_group("enemies"):
		if not node is EnemyBasic:
			continue
		var enemy := node as EnemyBasic
		if global_position.distance_to(enemy.global_position) > super_radius:
			continue
		var hit_landed := damage_enemy(enemy, super_damage)
		if hit_landed and enemy.current_health > 0:
			enemy.apply_recoil(global_position.direction_to(enemy.global_position), super_recoil_force, 0.3)
			enemy.apply_stun(super_stun_duration)


func set_dash_visual(active: bool) -> void:
	modulate = _base_modulate
	if active:
		modulate.a = _base_modulate.a * dash_opacity
