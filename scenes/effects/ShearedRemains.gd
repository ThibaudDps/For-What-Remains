class_name ShearedRemains
extends Node2D
## Mise à mort brutale : la silhouette de l'ennemi est tranchée en deux le long du coup,
## et les deux moitiés partent dans le décor. Découpé par code à partir des polygones réels.

const LIFETIME := 1.15

var _pieces: Array[Dictionary] = []
var _age := 0.0


## `source` : l'ennemi à trancher. `cut_direction` : l'axe du coup.
func setup(source: Node2D, cut_direction: Vector2, power: float) -> void:
	var along := cut_direction.normalized()
	if along.is_zero_approx():
		along = Vector2.RIGHT
	var across := along.orthogonal()
	var reach := 600.0
	var half_a := PackedVector2Array([
		-along * reach, along * reach,
		along * reach + across * reach, -along * reach + across * reach,
	])
	var half_b := PackedVector2Array([
		-along * reach, along * reach,
		along * reach - across * reach, -along * reach - across * reach,
	])
	for child in source.get_children():
		if child is not Polygon2D:
			continue
		var shape := child as Polygon2D
		var points := PackedVector2Array()
		for point in shape.polygon:
			points.append(point + shape.position)
		for side in [[half_a, 1.0], [half_b, -1.0]]:
			for piece in Geometry2D.intersect_polygons(points, side[0] as PackedVector2Array):
				if piece.size() < 3:
					continue
				_pieces.append({
					"polygon": piece,
					"color": shape.color,
					"offset": Vector2.ZERO,
					"velocity": across * (side[1] as float) * 400.0 * power + along * 190.0 * power,
					"spin": (side[1] as float) * 9.0,
					"angle": 0.0,
				})


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()
		return
	for piece in _pieces:
		piece["offset"] = (piece["offset"] as Vector2) + (piece["velocity"] as Vector2) * delta
		# Décélération douce : les moitiés doivent vraiment partir dans le décor.
		piece["velocity"] = (piece["velocity"] as Vector2) * pow(0.55, delta)
		piece["angle"] = (piece["angle"] as float) + (piece["spin"] as float) * delta
	queue_redraw()


func _draw() -> void:
	var fade := 1.0 - _age / LIFETIME
	for piece in _pieces:
		var transformed := PackedVector2Array()
		var angle: float = piece["angle"]
		var offset: Vector2 = piece["offset"]
		for point in (piece["polygon"] as PackedVector2Array):
			transformed.append(point.rotated(angle) + offset)
		var color: Color = piece["color"]
		color.a = fade
		draw_colored_polygon(transformed, color)
