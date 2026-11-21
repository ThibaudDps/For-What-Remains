class_name SuperGlowVisual
extends Node2D

const AURA_COLOR := Color(0.03, 0.03, 0.03, 1.0)

var charge_ratio := 0.0
var _pulse_time := 0.0
var _flash_time_remaining := 0.0

const KILL_FLASH_DURATION := 0.45


func _process(delta: float) -> void:
	if not visible:
		return
	_pulse_time += delta
	if charge_ratio < 1.0:
		_flash_time_remaining = maxf(_flash_time_remaining - delta, 0.0)
		if _flash_time_remaining <= 0.0:
			visible = false
	queue_redraw()


func set_charge(current_charge: int, max_charge: int) -> void:
	charge_ratio = clampf(float(current_charge) / float(maxi(max_charge, 1)), 0.0, 1.0)
	if charge_ratio >= 1.0:
		visible = true
		_flash_time_remaining = 0.0
	elif current_charge > 0:
		visible = true
		_flash_time_remaining = KILL_FLASH_DURATION
	else:
		visible = false
		_flash_time_remaining = 0.0
	queue_redraw()


func _draw() -> void:
	if charge_ratio <= 0.0:
		return

	var pulse := (sin(_pulse_time * 4.0) + 1.0) * 0.5
	var glow_radius := lerpf(24.0, 34.0, charge_ratio) + pulse * 2.0
	var glow_alpha := lerpf(0.08, 0.24, charge_ratio) + pulse * 0.04
	draw_circle(Vector2.ZERO, glow_radius, Color(AURA_COLOR.r, AURA_COLOR.g, AURA_COLOR.b, glow_alpha))
	draw_arc(Vector2.ZERO, glow_radius - 3.0, 0.0, TAU, 64, Color(AURA_COLOR.r, AURA_COLOR.g, AURA_COLOR.b, glow_alpha * 1.8), 3.0, true)
