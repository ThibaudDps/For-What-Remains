class_name Player
extends CharacterBody2D

signal health_changed(current_health: int, max_health: int)
signal super_charge_changed(current_charge: int, max_charge: int)
signal memory_pearl_count_changed(current_count: int)
signal died

## Vitesse de course, atteinte avec Maj au clavier ou en poussant le joystick à fond.
@export_range(0.0, 1000.0, 1.0) var move_speed: float = 240.0
## Vitesse de marche : l'allure posée du Village, d'où part toute accélération.
@export_range(0.0, 1000.0, 1.0) var walk_speed: float = 158.0
## En expédition le personnage court toujours : on n'y flâne pas, on y charge.
## La marche reste réservée au Village.
var always_run := false
## Au toucher, pousser le joystick au-delà de ce seuil déclenche la course.
@export_range(0.3, 1.0, 0.05) var touch_run_threshold: float = 0.82
## Accélération au démarrage, plus basse : le personnage se met en marche, il ne jaillit pas.
@export_range(0.0, 10000.0, 10.0) var start_acceleration: float = 620.0
## Très court temps de mise en marche, à chaque départ depuis l'arrêt. Le corps s'ébranle
## avant d'avancer. Au-delà de ~0,15 s la commande paraît molle : garder cela discret.
@export_range(0.0, 0.3, 0.01) var movement_startup_delay: float = 0.09
## Part de la vitesse conservée pendant la mise en marche : un filet d'avance, pas un blocage.
@export_range(0.0, 0.5, 0.01) var movement_startup_speed_ratio: float = 0.12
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
## La nature de chaque coup est tirée au sort : aucun enchaînement fixe, donc aucun rythme
## mécanique qui s'installe. Part des coups qui partent en estoc plutôt qu'en taille.
## Perles lâchées par un ennemi abattu, créditées aussitôt : pas de ramassage à faire,
## le butin suit le combat au lieu de l'interrompre.
@export_range(0, 10) var pearls_per_kill: int = 1
## Part des ennemis qui en lâchent une de plus.
@export_range(0.0, 1.0, 0.05) var bonus_pearl_chance: float = 0.3
@export_range(0.0, 1.0, 0.05) var pierce_chance: float = 0.35
## Nombre maximal de coups identiques d'affilée. Le tirage est corrigé au-delà,
## sinon le hasard produit lui-même des séries répétitives.
@export_range(1, 5) var max_same_form_streak: int = 2
## Allonge du coup d'estoc par rapport à la portée de base.
@export_range(1.0, 2.0, 0.05) var pierce_range_multiplier: float = 1.25
@export_range(1, 10, 1) var max_super_charge: int = 5
@export_range(1, 20, 1) var super_damage: int = 3
@export_range(40.0, 400.0, 5.0) var super_radius: float = 180.0
@export_range(0.1, 3.0, 0.05) var super_charge_duration: float = 0.75
@export_range(0.1, 1.0, 0.05) var super_release_duration: float = 0.3
@export_range(0.0, 2.0, 0.05) var super_stun_duration: float = 0.8
@export_range(0.0, 1.0, 0.05) var super_charge_move_multiplier: float = 0.5
@export_range(0.0, 500.0, 5.0) var attack_recoil_force: float = 130.0
## Recul encaissé par le joueur lui-même à chaque coup porté : le bras part, le corps suit.
## Purement visuel. Déplacer le corps ferait sortir le joueur de sa propre portée d'attaque
## à force de frapper, et la cible finirait par lui échapper.
@export_range(0.0, 40.0, 0.5) var attack_self_kickback: float = 7.0
@export_range(0.05, 0.6, 0.01) var self_kickback_duration: float = 0.12
@export_range(0.0, 500.0, 5.0) var dash_recoil_force: float = 220.0
@export_range(0.0, 800.0, 5.0) var super_recoil_force: float = 380.0
@export_range(0.0, 1.0, 0.01) var critical_recoil_chance: float = 0.18
@export_range(1.0, 6.0, 0.1) var critical_recoil_multiplier: float = 3.2
@export_range(0.1, 3.0, 0.05) var death_animation_duration := 0.85

@onready var attack_visual: AttackSlashVisual = $AttackVisual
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
var _kickback_offset := Vector2.ZERO
var _kickback_time_remaining := 0.0
var _kickback_visuals: Array[Node2D] = []
var _kickback_base_positions: Array[Vector2] = []
var _movement_is_touch := false
var _startup_time_remaining := 0.0
## Le coup tiré est mémorisé jusqu'à ce qu'il parte : la portée de ciblage et le geste
## doivent parler du même coup, sinon on viserait avec une allonge qu'on n'utilise pas.
var _pending_form := -1
var _last_form := -1
var _same_form_streak := 0
var _had_movement_intent := false
var _touch_movement_intent := Vector2.ZERO
var _touch_super_pressed := false
var _touch_super_pending := false


func _collect_kickback_visuals() -> void:
	for child in get_children():
		if child is Polygon2D:
			_kickback_visuals.append(child)
			_kickback_base_positions.append((child as Node2D).position)


func _ready() -> void:
	_collect_kickback_visuals()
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
	_update_movement_startup(movement_intent, delta)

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
		var target_velocity := movement_intent * get_current_move_speed() * movement_multiplier
		if is_starting_to_move():
			target_velocity *= movement_startup_speed_ratio
		var velocity_change := get_acceleration_for_speed() if not movement_intent.is_zero_approx() else deceleration
		velocity = velocity.move_toward(target_velocity, velocity_change * delta)

	_advance_self_kickback(delta)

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
	_movement_is_touch = _touch_movement_intent.length_squared() > desktop_intent.length_squared()
	return _touch_movement_intent if _movement_is_touch else desktop_intent


## Le temps de mise en marche ne se déclenche qu'au départ depuis un vrai arrêt :
## relâcher puis reprendre la direction en plein mouvement ne doit rien coller.
func _update_movement_startup(movement_intent: Vector2, delta: float) -> void:
	var has_intent := not movement_intent.is_zero_approx()
	if has_intent and not _had_movement_intent and velocity.length() < walk_speed * 0.2:
		_startup_time_remaining = movement_startup_delay
	if not has_intent or is_dashing():
		_startup_time_remaining = 0.0
	else:
		_startup_time_remaining = maxf(_startup_time_remaining - delta, 0.0)
	_had_movement_intent = has_intent


func is_starting_to_move() -> bool:
	return _startup_time_remaining > 0.0


## Marche par défaut. On court avec Maj au clavier, ou en poussant le joystick à fond :
## au doigt, l'amplitude du geste décide de l'allure.
func wants_to_run() -> bool:
	if always_run:
		return true
	if _movement_is_touch:
		return _touch_movement_intent.length() > touch_run_threshold
	return Input.is_action_pressed("sprint")


func get_current_move_speed() -> float:
	return move_speed if wants_to_run() else walk_speed


## Le démarrage est plus mou que la relance : on sent le corps se mettre en route.
func get_acceleration_for_speed() -> float:
	var ratio := clampf(velocity.length() / maxf(walk_speed, 1.0), 0.0, 1.0)
	return lerpf(start_acceleration, acceleration, ratio)


## Secousse de recul du joueur, opposée au coup porté. Appliquée aux visuels seuls.
func apply_self_kickback(direction: Vector2, force: float) -> void:
	if force <= 0.0 or direction.is_zero_approx():
		return
	_kickback_offset = -direction.normalized() * force
	_kickback_time_remaining = self_kickback_duration
	_apply_kickback_offset(1.0)


func _advance_self_kickback(delta: float) -> void:
	if _kickback_time_remaining <= 0.0:
		return
	_kickback_time_remaining = maxf(_kickback_time_remaining - delta, 0.0)
	_apply_kickback_offset(_kickback_time_remaining / maxf(self_kickback_duration, 0.001))


func _apply_kickback_offset(ratio: float) -> void:
	for index in _kickback_visuals.size():
		_kickback_visuals[index].position = _kickback_base_positions[index] + _kickback_offset * ratio


func is_kicking_back() -> bool:
	return _kickback_time_remaining > 0.0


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


## Nature du prochain coup, tirée au sort puis conservée jusqu'à ce qu'il parte.
func get_next_attack_form() -> AttackSlashVisual.Form:
	if _pending_form < 0:
		_pending_form = _draw_attack_form()
	return _pending_form as AttackSlashVisual.Form


func _draw_attack_form() -> int:
	var form := (
		AttackSlashVisual.Form.PIERCE
		if randf() < pierce_chance
		else AttackSlashVisual.Form.SLASH
	)
	if form == _last_form and _same_form_streak >= max_same_form_streak:
		form = (
			AttackSlashVisual.Form.SLASH
			if form == AttackSlashVisual.Form.PIERCE
			else AttackSlashVisual.Form.PIERCE
		)
	return form


func _consume_attack_form(form: int) -> void:
	_same_form_streak = _same_form_streak + 1 if form == _last_form else 1
	_last_form = form
	_pending_form = -1


## L'estoc va chercher plus loin : la portée doit suivre le geste, sinon le coup
## se déclenche sur une cible que le visuel dépasse largement.
func get_attack_range_for_form(form: AttackSlashVisual.Form) -> float:
	return attack_range * (pierce_range_multiplier if form == AttackSlashVisual.Form.PIERCE else 1.0)


func find_nearest_enemy_in_range() -> EnemyBasic:
	var nearest_enemy: EnemyBasic
	var nearest_distance := get_attack_range_for_form(get_next_attack_form())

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
	var form := get_next_attack_form()
	var reach := get_attack_range_for_form(form)
	var attack_direction := requested_direction.normalized()
	if is_instance_valid(target):
		var offset: Vector2 = target.global_position - global_position
		if offset.length() > reach:
			return
		attack_direction = offset.normalized()
	if attack_direction.is_zero_approx():
		attack_direction = _last_move_direction

	_attack_time_remaining = attack_duration
	_attack_cooldown_remaining = attack_cooldown
	_consume_attack_form(form)
	attack_visual.position = attack_direction * (reach * 0.55)
	attack_visual.rotation = attack_direction.angle()
	last_attack_had_critical_recoil = randf() < critical_recoil_chance
	var hit_landed := damage_enemy(target, attack_damage, attack_direction, last_attack_had_critical_recoil) if is_instance_valid(target) else false
	last_attack_had_critical_recoil = hit_landed and last_attack_had_critical_recoil
	# La tranche est jouée après le coup : sa forme raconte ce qui vient de se passer.
	var was_lethal_hit := hit_landed and (not is_instance_valid(target) or target.current_health == 0)
	attack_visual.play(attack_duration, hit_landed, last_attack_had_critical_recoil, was_lethal_hit, form)
	var is_pierce := form == AttackSlashVisual.Form.PIERCE
	if hit_landed:
		var kickback := attack_self_kickback * (critical_recoil_multiplier * 0.5 if last_attack_had_critical_recoil else 1.0)
		if is_pierce:
			kickback *= 1.4
		apply_self_kickback(attack_direction, kickback)
		var shake_strength := 11.0 if last_attack_had_critical_recoil else 4.0
		var shake_duration := 0.26 if last_attack_had_critical_recoil else 0.12
		if is_pierce:
			shake_strength *= 1.5
			shake_duration += 0.04
		camera_shake.shake(shake_strength, shake_duration)
	if hit_landed and is_instance_valid(target) and target.current_health > 0:
		var recoil_force := attack_recoil_force * (critical_recoil_multiplier if last_attack_had_critical_recoil else 1.0)
		if is_pierce:
			recoil_force *= 1.6
		target.apply_recoil(attack_direction, recoil_force, 0.26 if last_attack_had_critical_recoil else 0.12)
		target.apply_stun(attack_stun_duration * (1.5 if is_pierce else 1.0))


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
		var hit_landed := damage_enemy(enemy, dash_impact_damage, _dash_direction)
		if hit_landed:
			camera_shake.shake(7.0, 0.16)
		if hit_landed and enemy.current_health > 0:
			enemy.apply_recoil(_dash_direction, dash_recoil_force, 0.18)
			enemy.apply_stun(dash_stun_duration)


## Point de passage unique de tous les dégâts infligés : c'est ici que se jouent
## l'arrêt sur image et l'orientation de l'éclat d'impact.
func damage_enemy(enemy: EnemyBasic, damage: int, hit_direction := Vector2.ZERO, critical := false) -> bool:
	if not is_instance_valid(enemy) or enemy.current_health <= 0:
		return false

	var direction := hit_direction
	if direction.is_zero_approx():
		direction = global_position.direction_to(enemy.global_position)
	enemy.set_hit_direction(direction)
	var was_lethal := enemy.current_health <= damage
	var damaged := enemy.take_damage(damage)
	if damaged:
		var freeze_duration := HitStop.LIGHT
		if was_lethal:
			freeze_duration = HitStop.BRUTAL if enemy.last_death_was_brutal else HitStop.HEAVY
		elif critical:
			freeze_duration = HitStop.CRITICAL
		HitStop.freeze(get_tree(), freeze_duration)
		if was_lethal and enemy.last_death_was_brutal:
			camera_shake.shake(18.0, 0.34)
	if damaged and enemy.current_health == 0:
		expedition_state.register_enemy_defeat()
		add_super_charge(1)
		var dropped := pearls_per_kill + (1 if randf() < bonus_pearl_chance else 0)
		if dropped > 0:
			collect_memory_pearls(dropped)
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
	camera_shake.shake(22.0, 0.42)

	for node in get_tree().get_nodes_in_group("enemies"):
		if not node is EnemyBasic:
			continue
		var enemy := node as EnemyBasic
		if global_position.distance_to(enemy.global_position) > super_radius:
			continue
		var hit_landed := damage_enemy(enemy, super_damage, global_position.direction_to(enemy.global_position))
		if hit_landed and enemy.current_health > 0:
			enemy.apply_recoil(global_position.direction_to(enemy.global_position), super_recoil_force, 0.3)
			enemy.apply_stun(super_stun_duration)


func set_dash_visual(active: bool) -> void:
	modulate = _base_modulate
	if active:
		modulate.a = _base_modulate.a * dash_opacity
