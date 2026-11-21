class_name MemoryPearlPickup
extends Area2D

signal collected(amount: int)

@export_range(1, 100, 1) var amount: int = 1
@export_range(32.0, 320.0, 1.0) var attraction_radius := 128.0
@export_range(40.0, 800.0, 10.0) var attraction_speed := 360.0
@export_range(40.0, 1600.0, 10.0) var attraction_acceleration := 900.0

@onready var placeholder_visual: Node2D = $PlaceholderVisual
@onready var pearl_sprite: Sprite2D = $PearlSprite

var _player: Player
var _current_attraction_speed := 0.0


func _ready() -> void:
	placeholder_visual.visible = pearl_sprite.texture == null
	pearl_sprite.visible = pearl_sprite.texture != null
	body_entered.connect(on_body_entered)
	_player = get_tree().get_first_node_in_group("player") as Player


func _physics_process(delta: float) -> void:
	if not visible or not monitoring:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		return
	var distance := global_position.distance_to(_player.global_position)
	if distance > attraction_radius:
		_current_attraction_speed = 0.0
		return
	_current_attraction_speed = move_toward(
		_current_attraction_speed,
		attraction_speed,
		attraction_acceleration * delta
	)
	global_position = global_position.move_toward(
		_player.global_position,
		minf(_current_attraction_speed * delta, distance)
	)


func on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return

	var player := body as Player
	player.collect_memory_pearls(amount)
	collected.emit(amount)
	queue_free()
