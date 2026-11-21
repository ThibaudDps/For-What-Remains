class_name EnemyBasic
extends CharacterBody2D

signal health_changed(current_health: int, max_health: int)
signal defeated

const IMPACT_BURST_SCENE := preload("res://scenes/effects/ImpactBurst.tscn")
const SHEARED_REMAINS_SCENE := preload("res://scenes/effects/ShearedRemains.tscn")

@export_range(0.0, 500.0, 1.0) var move_speed: float = 110.0
@export_range(1, 10, 1) var contact_damage: int = 1
@export_range(0.1, 5.0, 0.1) var contact_damage_cooldown: float = 0.8
## Recul encaissé par l'ennemi quand il touche le joueur : sans lui, il reste collé
## et le joueur subit une série de coups sans pouvoir se dégager.
@export_range(0.0, 600.0, 10.0) var contact_recoil_force: float = 260.0
@export_range(0.0, 0.6, 0.01) var contact_recoil_duration: float = 0.16
@export_range(1, 20, 1) var max_health: int = 3
## Durée du flash blanc quand l'ennemi encaisse. Il remplace l'ancienne translucidité,
## qui se lisait comme un effacement et non comme un coup reçu.
@export_range(0.02, 0.4, 0.01) var hit_flash_duration: float = 0.09
## Multiplicateur de `modulate` pendant le flash : au-dessus de 1, la silhouette sature en blanc.
@export_range(1.0, 12.0, 0.5) var hit_flash_strength: float = 6.0
## Écrasement du visuel à l'impact (le collider n'est jamais touché).
@export_range(0.0, 0.8, 0.05) var hit_squash: float = 0.3
@export_range(0.05, 0.6, 0.01) var hit_squash_duration: float = 0.18
## Part des mises à mort où l'ennemi est tranché en deux et projeté dans le décor.
## Rare par choix : c'est la récompense qui doit rester remarquable.
@export_range(0.0, 1.0, 0.01) var shear_chance: float = 0.18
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
var _flash_time_remaining := 0.0
var _squash_time_remaining := 0.0
## Visuels seuls : jamais les collisions, qui doivent rester stables pendant l'écrasement.
var _visuals: Array[Node2D] = []
var _visual_base_scales: Array[Vector2] = []
var _last_hit_direction := Vector2.RIGHT
## Lu par le joueur juste après le coup fatal, pour renforcer secousse et arrêt sur image.
var last_death_was_brutal := false


func _ready() -> void:
	_base_modulate = modulate
	current_health = max_health
	for child in get_children():
		if child is Polygon2D or child is Sprite2D:
			_visuals.append(child)
			_visual_base_scales.append((child as Node2D).scale)
	detection_area.body_entered.connect(on_detection_body_entered)
	detection_area.body_exited.connect(on_detection_body_exited)

	for body in detection_area.get_overlapping_bodies():
		on_detection_body_entered(body)


func _physics_process(delta: float) -> void:
	var scaled_delta := delta * get_effective_time_scale()
	_contact_damage_time_remaining = maxf(_contact_damage_time_remaining - scaled_delta, 0.0)
	_stun_time_remaining = maxf(_stun_time_remaining - scaled_delta, 0.0)
	_recoil_time_remaining = maxf(_recoil_time_remaining - scaled_delta, 0.0)
	_advance_hit_feedback(delta)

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


## Flash et écrasement avancent sur le temps non ralenti de l'ennemi : un ennemi gelé
## par le dash doit quand même clignoter quand il est touché.
func _advance_hit_feedback(delta: float) -> void:
	if _flash_time_remaining > 0.0:
		_flash_time_remaining = maxf(_flash_time_remaining - delta, 0.0)
		if _flash_time_remaining <= 0.0:
			modulate = _base_modulate
	if _squash_time_remaining > 0.0:
		_squash_time_remaining = maxf(_squash_time_remaining - delta, 0.0)
		var k := _squash_time_remaining / hit_squash_duration
		_apply_squash(k)


func _apply_squash(k: float) -> void:
	for index in _visuals.size():
		var base: Vector2 = _visual_base_scales[index]
		_visuals[index].scale = Vector2(base.x * (1.0 + hit_squash * k), base.y * (1.0 - hit_squash * 0.75 * k))


## Retour visuel d'un coup encaissé : silhouette saturée en blanc puis écrasement.
func play_hit_feedback(direction := Vector2.ZERO) -> void:
	if not direction.is_zero_approx():
		_last_hit_direction = direction.normalized()
	_flash_time_remaining = hit_flash_duration
	modulate = Color(
		_base_modulate.r * hit_flash_strength,
		_base_modulate.g * hit_flash_strength,
		_base_modulate.b * hit_flash_strength,
		_base_modulate.a
	)
	if hit_squash > 0.0:
		_squash_time_remaining = hit_squash_duration
		_apply_squash(1.0)


## Oriente l'éclat avant que le coup ne soit appliqué.
func set_hit_direction(direction: Vector2) -> void:
	if not direction.is_zero_approx():
		_last_hit_direction = direction.normalized()


func is_flashing() -> bool:
	return _flash_time_remaining > 0.0


## L'éclat vit dans le parent, pas dans l'ennemi : il doit survivre à sa disparition.
func spawn_impact_burst(power: float) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var burst := IMPACT_BURST_SCENE.instantiate() as ImpactBurst
	parent.add_child(burst)
	# Premier enfant : il est dessiné avant les personnages, donc derrière eux.
	# Le coup semble ainsi traverser l'ennemi au lieu de s'arrêter sur lui.
	parent.move_child(burst, 0)
	# La position se pose une fois le nœud dans l'arbre : avant, `global_position` n'a pas de repère.
	burst.global_position = global_position
	burst.setup(_last_hit_direction, power, int(global_position.x) * 7919 + int(global_position.y))


## Deux moitiés de la silhouette, projetées de part et d'autre du coup.
func spawn_sheared_remains() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var remains := SHEARED_REMAINS_SCENE.instantiate() as ShearedRemains
	parent.add_child(remains)
	remains.global_position = global_position
	remains.setup(self, _last_hit_direction, 1.0)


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
			# L'ennemi est repoussé en s'écartant du joueur, jamais vers lui.
			var away := (body as Node2D).global_position.direction_to(global_position)
			apply_recoil(away, contact_recoil_force, contact_recoil_duration)
			return


func take_damage(amount: int) -> bool:
	if amount <= 0 or current_health <= 0:
		return false

	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		last_death_was_brutal = randf() < shear_chance
		spawn_impact_burst(3.0 if last_death_was_brutal else 2.0)
		if last_death_was_brutal:
			spawn_sheared_remains()
		defeated.emit()
		queue_free()
	else:
		play_hit_feedback()
		spawn_impact_burst(1.0)
	return true


func apply_stun(duration: float) -> void:
	if duration <= 0.0 or current_health <= 0:
		return

	_stun_time_remaining = maxf(_stun_time_remaining, duration)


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
