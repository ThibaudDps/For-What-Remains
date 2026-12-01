class_name CameraShake
extends Camera2D

@export_range(0.5, 20.0, 0.1) var dash_smoothing_speed := 2.0
## Zoom du monde. En dessous de 1 la caméra recule : on voit plus loin, les silhouettes
## rapetissent et les secousses d'impact portent davantage.
@export_range(0.4, 3.0, 0.05) var mobile_world_zoom := 0.85
@export_range(0.4, 3.0, 0.05) var desktop_world_zoom := 0.6
## Au Village la caméra se rapproche : le lieu est petit et on y lit des étiquettes.
## Au-dessus de 1, la caméra se rapproche du zoom de base.
@export_range(0.5, 4.0, 0.05) var hub_zoom_multiplier := 1.75
## Durée du rapprochement en entrant au Village.
@export_range(0.0, 4.0, 0.05) var hub_zoom_duration := 0.7
## Ouverture d'expédition : on arrive collé au personnage, puis la caméra recule
## et découvre la zone autour de lui.
@export_range(0.5, 6.0, 0.05) var expedition_intro_zoom_multiplier := 2.6
@export_range(0.1, 6.0, 0.1) var expedition_intro_duration := 1.7

## Multiplicateur appliqué par-dessus le zoom de base, piloté par le contexte.
var zoom_multiplier := 1.0:
	set(value):
		zoom_multiplier = value
		refresh_world_zoom()

var _zoom_tween: Tween

var last_shake_strength := 0.0
var _shake_strength := 0.0
var _shake_duration := 0.0
var _shake_time_remaining := 0.0
var _normal_smoothing_speed := 8.0
var _dash_lag_active := false


func _ready() -> void:
	_normal_smoothing_speed = position_smoothing_speed
	var viewport := get_viewport()
	if not viewport.size_changed.is_connected(refresh_world_zoom):
		viewport.size_changed.connect(refresh_world_zoom)
	refresh_world_zoom()


func refresh_world_zoom() -> void:
	var viewport := get_viewport()
	var frame_size := get_viewport_rect().size
	if viewport is Window:
		frame_size = Vector2((viewport as Window).size)
	zoom = get_world_zoom_for_size(frame_size) * zoom_multiplier


func get_world_zoom_for_size(frame_size: Vector2) -> Vector2:
	var scale_factor := mobile_world_zoom if GameResolutionScaler.is_portrait_size(Vector2i(frame_size)) else desktop_world_zoom
	return Vector2.ONE * scale_factor


## Rapproche ou éloigne la caméra, en douceur ou d'un coup.
func set_zoom_multiplier(value: float, duration := 0.0) -> void:
	if _zoom_tween != null and _zoom_tween.is_valid():
		_zoom_tween.kill()
	if duration <= 0.0:
		zoom_multiplier = value
		return
	_zoom_tween = create_tween()
	_zoom_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_property(self, "zoom_multiplier", value, duration)


## Vue du Village : resserrée sur le personnage.
func enter_hub_view(instant := false) -> void:
	set_zoom_multiplier(hub_zoom_multiplier, 0.0 if instant else hub_zoom_duration)


## Ouverture d'expédition : on arrive sur le personnage, puis la caméra recule pour
## découvrir la zone. Le mouvement est lent et continu, la main reste au joueur.
func play_expedition_intro() -> void:
	set_zoom_multiplier(expedition_intro_zoom_multiplier, 0.0)
	set_zoom_multiplier(1.0, expedition_intro_duration)


func is_zoom_moving() -> bool:
	return _zoom_tween != null and _zoom_tween.is_valid() and _zoom_tween.is_running()


func _process(delta: float) -> void:
	if _shake_time_remaining <= 0.0:
		offset = Vector2.ZERO
		_shake_strength = 0.0
		_shake_duration = 0.0
		return

	_shake_time_remaining = maxf(_shake_time_remaining - delta, 0.0)
	var elapsed := _shake_duration - _shake_time_remaining
	var falloff := _shake_time_remaining / maxf(_shake_duration, 0.001)
	offset = Vector2(
		sin(elapsed * 91.0),
		cos(elapsed * 73.0)
	) * _shake_strength * falloff
	if _shake_time_remaining <= 0.0:
		offset = Vector2.ZERO
		_shake_strength = 0.0
		_shake_duration = 0.0


func shake(strength: float, duration: float) -> void:
	if strength <= 0.0 or duration <= 0.0:
		return

	last_shake_strength = strength
	_shake_strength = maxf(_shake_strength, strength)
	_shake_duration = maxf(_shake_duration, duration)
	_shake_time_remaining = maxf(_shake_time_remaining, duration)


func is_shaking() -> bool:
	return _shake_time_remaining > 0.0


func set_dash_lag(active: bool) -> void:
	_dash_lag_active = active
	position_smoothing_speed = dash_smoothing_speed if active else _normal_smoothing_speed


func is_dash_lag_active() -> bool:
	return _dash_lag_active
