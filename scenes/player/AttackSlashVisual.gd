class_name AttackSlashVisual
extends Node2D
## Visuel d'attaque généré par code. Il n'est jamais deux fois le même :
## le sens alterne à chaque coup, la nature du geste change au fil de l'enchaînement,
## et la forme dépend de ce que le coup a produit.

## Nature du geste. La taille balaie un arc ; l'estoc part droit devant.
enum Form { SLASH, PIERCE }

## Rayon de la tranche au repos, avant les variations.
@export_range(10.0, 120.0, 1.0) var base_radius := 44.0
## Ouverture angulaire de l'arc, en radians.
@export_range(0.5, 3.5, 0.05) var base_span := 1.85
## Épaisseur du ruban en son milieu.
@export_range(2.0, 40.0, 0.5) var base_thickness := 13.0

var _age := 0.0
var _duration := 0.12
var _radius := 44.0
var _span := 1.85
var _thickness := 13.0
var _opacity := 1.0
## Alterne entre 1 et -1 : deux coups de suite ne partent pas du même côté.
var _swing := 1.0
var _tilt := 0.0
var _form := Form.SLASH


func _ready() -> void:
	hide()


## Joue une tranche. `landed` : le coup a touché. `critical` : recul critique.
## `lethal` : la cible est morte sur ce coup.
func play(duration: float, landed: bool, critical: bool, lethal: bool, form := Form.SLASH) -> void:
	_form = form
	_swing = -_swing
	_duration = maxf(duration, 0.02)
	_age = 0.0

	var reach := 1.0
	var width := 1.0
	var span := 1.0
	_opacity = 1.0
	if not landed:
		# Un coup dans le vide : plus court, plus fin, plus discret.
		reach = 0.82
		width = 0.6
		span = 0.78
		_opacity = 0.5
	if critical:
		reach = 1.22
		width = 1.65
		span = 1.3
	if lethal:
		# L'accompagnement d'une mise à mort va au bout du geste.
		reach = maxf(reach, 1.3)
		width = maxf(width, 1.5)
		span = maxf(span, 1.45)

	# Variation légère pour qu'aucune tranche ne soit la copie de la précédente.
	_radius = base_radius * reach * randf_range(0.95, 1.07)
	_thickness = base_thickness * width * randf_range(0.92, 1.1)
	_span = clampf(base_span * span * randf_range(0.94, 1.08), 0.4, TAU * 0.45)
	_tilt = randf_range(-0.12, 0.12)
	if _form == Form.PIERCE:
		# L'estoc est long et resserré : toute la matière part vers l'avant.
		_radius *= 1.45
		_span = clampf(_span * 0.32, 0.12, 0.7)
		_thickness *= 1.25
	show()
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	_age += delta
	if _age >= _duration:
		hide()
		return
	queue_redraw()


## Épaisseur le long de l'arc : effilée aux deux bouts, pleine au milieu.
func _taper(ratio: float) -> float:
	return sin(clampf(ratio, 0.0, 1.0) * PI)


func _build_ribbon(progress: float, grow: float) -> PackedVector2Array:
	var start_angle := -_span * 0.5 + _tilt
	var swept := _span * progress
	var steps := 18
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in steps:
		var ratio := float(i) / float(steps - 1)
		var angle := (start_angle + swept * ratio) * _swing
		var half := (_thickness * 0.5 + grow) * _taper(ratio)
		var direction := Vector2(cos(angle), sin(angle))
		outer.append(direction * (_radius + half))
		inner.append(direction * (_radius - half))
	inner.reverse()
	var ribbon := outer
	ribbon.append_array(inner)
	return ribbon


## Pointe d'estoc : un fuseau étiré le long de l'axe de frappe, qui jaillit puis se rétracte.
func _build_spike(progress: float, grow: float) -> PackedVector2Array:
	var tip := _radius * (0.55 + 0.75 * progress)
	var back := _radius * 0.1
	var half := (_thickness * 0.5 + grow) * (1.0 - 0.35 * progress)
	var axis := Vector2(cos(_tilt * _swing), sin(_tilt * _swing))
	var side := axis.orthogonal()
	return PackedVector2Array([
		axis * tip,
		axis * (tip * 0.55) + side * half,
		axis * back + side * half * 0.45,
		axis * (back - _radius * 0.25),
		axis * back - side * half * 0.45,
		axis * (tip * 0.55) - side * half,
	])


func _build_shape(progress: float, grow: float) -> PackedVector2Array:
	return _build_spike(progress, grow) if _form == Form.PIERCE else _build_ribbon(progress, grow)


func _draw() -> void:
	var progress := clampf(_age / _duration, 0.0, 1.0)
	# Départ vif puis fin qui traîne : le geste part fort et s'achève.
	var swept := 1.0 - pow(1.0 - progress, 2.2)
	if swept <= 0.02:
		return
	# La tranche s'efface sur sa dernière moitié.
	var fade := 1.0 - clampf((progress - 0.5) / 0.5, 0.0, 1.0)
	var alpha := _opacity * fade
	draw_colored_polygon(_build_shape(swept, 2.0), Color(0.06, 0.06, 0.06, alpha * 0.9))
	draw_colored_polygon(_build_shape(swept, 0.0), Color(0.98, 0.98, 0.98, alpha))
