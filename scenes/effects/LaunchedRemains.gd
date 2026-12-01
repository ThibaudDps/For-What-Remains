class_name LaunchedRemains
extends Node2D
## Mise à mort par projection : la silhouette reste entière et part dans le décor,
## en tournant, jusqu'à disparaître. Variante de la découpe, pour que la mort surprenne.

const LIFETIME := 1.3

var _shapes: Array[Dictionary] = []
var _velocity := Vector2.ZERO
var _spin := 0.0
var _age := 0.0


## `source` : l'ennemi projeté. `direction` : l'axe du coup qui l'envoie.
func setup(source: Node2D, direction: Vector2, power: float) -> void:
	var axis := direction.normalized()
	if axis.is_zero_approx():
		axis = Vector2.RIGHT
	# Légère déviation : deux projections identiques se verraient tout de suite.
	axis = axis.rotated(randf_range(-0.35, 0.35))
	_velocity = axis * randf_range(620.0, 880.0) * power
	_spin = randf_range(7.0, 13.0) * (1.0 if randf() < 0.5 else -1.0)
	for child in source.get_children():
		if child is not Polygon2D:
			continue
		var shape := child as Polygon2D
		var points := PackedVector2Array()
		for point in shape.polygon:
			points.append(point + shape.position)
		_shapes.append({"polygon": points, "color": shape.color})


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()
		return
	position += _velocity * delta
	# Décélération douce : le corps doit vraiment traverser l'écran avant de s'éteindre.
	_velocity *= pow(0.42, delta)
	rotation += _spin * delta
	queue_redraw()


func _draw() -> void:
	var progress := _age / LIFETIME
	# La silhouette se réduit en fuyant, comme emportée au loin.
	var shrink := lerpf(1.0, 0.55, progress)
	var fade := 1.0 - clampf((progress - 0.45) / 0.55, 0.0, 1.0)
	for shape in _shapes:
		var scaled := PackedVector2Array()
		for point in (shape["polygon"] as PackedVector2Array):
			scaled.append(point * shrink)
		var color: Color = shape["color"]
		color.a = fade
		draw_colored_polygon(scaled, color)
