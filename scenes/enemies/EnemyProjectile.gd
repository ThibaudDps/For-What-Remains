class_name EnemyProjectile
extends Area2D

@export_range(50.0, 1000.0, 10.0) var speed := 260.0
@export_range(1, 10, 1) var damage := 1
@export_range(0.1, 10.0, 0.1) var lifetime := 4.0

var direction := Vector2.RIGHT


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += direction.normalized() * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func launch(next_direction: Vector2) -> void:
	direction = next_direction.normalized()
	if direction.is_zero_approx():
		direction = Vector2.RIGHT
	rotation = direction.angle()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		(body as Player).take_damage(damage)
		queue_free()
	elif body is StaticBody2D:
		queue_free()
