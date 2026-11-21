class_name AttackSlashVisual
extends Node2D

func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	var slash := PackedVector2Array([
		Vector2(-44.0, -22.0),
		Vector2(-15.0, -22.0),
		Vector2(12.0, -17.0),
		Vector2(34.0, -5.0),
		Vector2(46.0, 12.0),
		Vector2(46.0, 26.0),
		Vector2(36.0, 34.0),
		Vector2(22.0, 35.0),
		Vector2(8.0, 31.0),
		Vector2(16.0, 26.0),
		Vector2(20.0, 18.0),
		Vector2(17.0, 8.0),
		Vector2(7.0, -2.0),
		Vector2(-10.0, -11.0),
		Vector2(-27.0, -18.0),
	])

	var shadow := PackedVector2Array()
	for point in slash:
		shadow.append(point + Vector2(2.0, 2.0))
	draw_colored_polygon(shadow, Color(0.72, 0.72, 0.72, 0.55))
	draw_colored_polygon(slash, Color(0.86, 0.86, 0.86, 0.96))
