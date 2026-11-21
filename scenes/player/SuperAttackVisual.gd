class_name SuperAttackVisual
extends Node2D

var wave_radius := 0.0
var wave_alpha := 0.0

const WAVE_COLOR := Color(0.03, 0.03, 0.03, 1.0)


func begin_charge(max_radius: float) -> void:
	visible = true
	wave_radius = max_radius
	wave_alpha = 0.45
	queue_redraw()


func update_charge(progress: float, max_radius: float) -> void:
	wave_radius = lerpf(max_radius, 32.0, clampf(progress, 0.0, 1.0))
	wave_alpha = lerpf(0.35, 0.9, clampf(progress, 0.0, 1.0))
	queue_redraw()


func begin_release() -> void:
	visible = true
	wave_radius = 32.0
	wave_alpha = 0.95
	queue_redraw()


func update_release(progress: float, max_radius: float) -> void:
	wave_radius = lerpf(32.0, max_radius, clampf(progress, 0.0, 1.0))
	wave_alpha = lerpf(0.95, 0.0, clampf(progress, 0.0, 1.0))
	queue_redraw()


func hide_wave() -> void:
	visible = false
	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	draw_circle(Vector2.ZERO, wave_radius, Color(WAVE_COLOR.r, WAVE_COLOR.g, WAVE_COLOR.b, wave_alpha * 0.08))
	draw_arc(Vector2.ZERO, wave_radius, 0.0, TAU, 72, Color(WAVE_COLOR.r, WAVE_COLOR.g, WAVE_COLOR.b, wave_alpha), 8.0, true)
	draw_arc(Vector2.ZERO, maxf(wave_radius - 10.0, 1.0), 0.0, TAU, 72, Color(0.3, 0.3, 0.3, wave_alpha * 0.9), 3.0, true)
