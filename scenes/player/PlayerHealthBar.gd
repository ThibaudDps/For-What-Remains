extends Node2D

@onready var fill: Polygon2D = $Fill


func _ready() -> void:
	call_deferred("bind_to_player")


func bind_to_player() -> void:
	var player := get_parent() as Player
	if player == null:
		return

	player.health_changed.connect(update_health)
	update_health(player.current_health, player.max_health)


func update_health(current_health: int, max_health: int) -> void:
	var health_ratio := float(current_health) / float(maxi(max_health, 1))
	fill.scale.x = clampf(health_ratio, 0.0, 1.0)
