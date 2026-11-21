class_name LastEnemyIndicator
extends Node2D

@export var radius := 34.0

@onready var player := get_parent() as Player


func _ready() -> void:
	# Ne jamais afficher le dessin résiduel de la scène avant le premier process.
	visible = false


func _process(_delta: float) -> void:
	var target := _get_last_enemy()
	visible = target != null
	if target != null:
		rotation = player.global_position.angle_to_point(target.global_position)
	queue_redraw()


func _get_last_enemy() -> Node2D:
	if player == null or player.expedition_state == null:
		return null
	if not player.expedition_state.expedition_active or player.expedition_state.is_zone_cleared():
		return null
	# À l'arrivée, l'unique ennemi éventuel est techniquement déjà « le dernier ».
	# L'indicateur sert à retrouver la dernière cible après avoir nettoyé la zone,
	# pas à guider le joueur dès son apparition.
	if player.expedition_state.enemy_defeat_count <= 0:
		return null
	if player.expedition_state.required_enemy_defeats - player.expedition_state.enemy_defeat_count != 1:
		return null
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is Node2D and is_instance_valid(enemy):
			return enemy as Node2D
	return null


func _draw() -> void:
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(0.12, 0.12, 0.12, 0.9), 1.5)
	draw_colored_polygon(PackedVector2Array([
		Vector2(radius + 8.0, 0.0), Vector2(radius - 3.0, -6.0), Vector2(radius - 3.0, 6.0),
	]), Color(0.12, 0.12, 0.12, 1.0))
