class_name TouchControls
extends CanvasLayer

const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")

signal movement_changed(intent: Vector2)
signal dash_requested(direction: Vector2)
signal super_charge_changed(is_pressed: bool)
signal super_hold_candidate_changed(is_pending: bool)
signal world_tap_requested(screen_position: Vector2)
signal input_cancelled
signal controls_enabled_changed(is_enabled: bool)

@export var force_enabled := false
@export_range(0.01, 0.2, 0.001) var dead_zone_screen_ratio := 0.022
@export_range(0.05, 0.45, 0.001) var full_speed_screen_ratio := 0.095
@export_range(0.03, 0.2, 0.001) var held_full_speed_screen_ratio := 0.064
@export_range(0.05, 1.0, 0.01) var held_comfort_delay := 0.22
@export_range(0.05, 1.0, 0.01) var held_comfort_blend_duration := 0.28
@export_range(1.0, 40.0, 0.5) var anchor_follow_sharpness := 28.0
@export_range(0.0, 0.35, 0.005) var swipe_min_duration := 0.025
@export_range(0.04, 0.35, 0.005) var swipe_max_duration := 0.16
@export_range(0.06, 0.45, 0.005) var swipe_distance_screen_ratio := 0.17
@export_range(0.8, 5.0, 0.05) var swipe_speed_screen_ratio := 1.35
@export_range(0.04, 0.35, 0.005) var held_swipe_reset_duration := 0.18
@export_range(0.02, 0.5, 0.01) var dash_gesture_cooldown := 0.1
@export_range(0.2, 1.5, 0.05) var super_hold_duration := 0.5
@export_range(0.02, 0.18, 0.005) var super_max_move_screen_ratio := 0.08
@export_range(0.05, 0.35, 0.01) var tap_max_duration := 0.22
@export_range(0.02, 0.18, 0.005) var tap_max_move_screen_ratio := 0.08

var controls_enabled := false
var touch_index := -1
var touch_position := Vector2.ZERO
var touch_origin := Vector2.ZERO
var joystick_anchor := Vector2.ZERO
var dash_gesture_start := Vector2.ZERO
var touch_start_time := 0.0
var dash_gesture_start_time := 0.0
var dash_cooldown_until := 0.0
var last_event_time := 0.0
var movement_intent := Vector2.ZERO
var super_hold_possible := false
var _super_candidate_announced := false
var _super_is_pressed := false


func _ready() -> void:
	set_controls_enabled(force_enabled or DisplayServer.is_touchscreen_available())


func _process(_delta: float) -> void:
	if not controls_enabled:
		return
	if get_tree().paused or MODAL_INPUT.has_open_modal():
		cancel_active_input()
		return
	if touch_index < 0:
		return
	var now := _now_seconds()
	try_start_super_hold(now)
	if now - dash_gesture_start_time > held_swipe_reset_duration:
		reset_dash_gesture(touch_position, now)
	refresh_movement(now)


func _input(event: InputEvent) -> void:
	if get_viewport().is_input_handled():
		return
	if not controls_enabled or get_tree().paused or MODAL_INPUT.has_open_modal():
		cancel_active_input()
		return
	if event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if touch_event.pressed and touch_index < 0 and is_position_over_button(touch_event.position):
			return
		handle_screen_touch(touch_event)
	elif event is InputEventScreenDrag:
		handle_screen_drag(event as InputEventScreenDrag)


func is_position_over_button(position: Vector2) -> bool:
	for node in get_tree().root.find_children("*", "BaseButton", true, false):
		var button := node as BaseButton
		if button != null and button.is_visible_in_tree() and button.get_global_rect().has_point(position):
			return true
	return false


func handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if touch_index >= 0:
			return
		var now := _now_seconds()
		touch_index = event.index
		touch_position = event.position
		touch_origin = event.position
		joystick_anchor = event.position
		touch_start_time = now
		last_event_time = now
		super_hold_possible = true
		set_super_hold_candidate(true)
		reset_dash_gesture(event.position, now)
		refresh_movement(now)
	elif event.index == touch_index:
		finish_touch()


func handle_screen_drag(event: InputEventScreenDrag) -> void:
	if event.index != touch_index:
		return
	var now := _now_seconds()
	touch_position = event.position
	update_super_hold_eligibility()
	try_dash_gesture(now)
	refresh_movement(now)
	last_event_time = now


func refresh_movement(now: float) -> void:
	if touch_index < 0:
		set_movement_intent(Vector2.ZERO)
		return
	var short_side := get_short_side()
	var dead_zone := short_side * dead_zone_screen_ratio
	var base_distance := short_side * full_speed_screen_ratio
	var held_distance := short_side * minf(full_speed_screen_ratio, held_full_speed_screen_ratio)
	var comfort := clampf(
		(now - touch_start_time - held_comfort_delay) / maxf(held_comfort_blend_duration, 0.001),
		0.0,
		1.0
	)
	var full_speed_distance := maxf(dead_zone + 1.0, lerpf(base_distance, held_distance, comfort))
	var delta := touch_position - joystick_anchor
	if delta.length() > full_speed_distance:
		var target_anchor := touch_position - delta.normalized() * full_speed_distance
		var event_delta := clampf(now - last_event_time, 0.0, 0.1)
		var follow := 1.0 - exp(-anchor_follow_sharpness * event_delta)
		joystick_anchor = joystick_anchor.lerp(target_anchor, follow)
		delta = touch_position - joystick_anchor
	var intent := Vector2.ZERO
	if delta.length() > dead_zone:
		var strength := inverse_lerp(dead_zone, full_speed_distance, minf(delta.length(), full_speed_distance))
		intent = delta.normalized() * strength
	set_movement_intent(intent)


func try_dash_gesture(now: float) -> void:
	if now < dash_cooldown_until or _super_is_pressed:
		return
	var duration := now - dash_gesture_start_time
	var delta := touch_position - dash_gesture_start
	var short_side := get_short_side()
	if (
		duration >= swipe_min_duration
		and duration <= swipe_max_duration
		and delta.length() >= short_side * swipe_distance_screen_ratio
		and delta.length() / maxf(duration, 0.001) >= short_side * swipe_speed_screen_ratio
	):
		cancel_super_hold_candidate()
		dash_requested.emit(delta.normalized())
		dash_cooldown_until = now + dash_gesture_cooldown
		joystick_anchor = touch_position
		reset_dash_gesture(touch_position, now)
		set_movement_intent(Vector2.ZERO)


func update_super_hold_eligibility() -> void:
	if touch_position.distance_to(touch_origin) > get_short_side() * super_max_move_screen_ratio:
		cancel_super_hold_candidate()


func try_start_super_hold(now: float) -> void:
	update_super_hold_eligibility()
	if super_hold_possible and not _super_is_pressed and now - touch_start_time >= super_hold_duration:
		set_super_hold_candidate(false)
		_super_is_pressed = true
		super_charge_changed.emit(true)


func finish_touch() -> void:
	var duration := _now_seconds() - touch_start_time
	var is_world_tap := (
		not _super_is_pressed
		and duration <= tap_max_duration
		and touch_position.distance_to(touch_origin) <= get_short_side() * tap_max_move_screen_ratio
	)
	set_super_hold_candidate(false)
	if _super_is_pressed:
		_super_is_pressed = false
		super_charge_changed.emit(false)
	elif is_world_tap:
		world_tap_requested.emit(touch_position)
	cancel_movement_touch()


func reset_dash_gesture(position: Vector2, now: float = -1.0) -> void:
	dash_gesture_start = position
	dash_gesture_start_time = _now_seconds() if now < 0.0 else now


func set_movement_intent(intent: Vector2) -> void:
	movement_intent = intent.limit_length(1.0)
	movement_changed.emit(movement_intent)


func cancel_movement_touch() -> void:
	touch_index = -1
	touch_position = Vector2.ZERO
	touch_origin = Vector2.ZERO
	joystick_anchor = Vector2.ZERO
	dash_gesture_start = Vector2.ZERO
	touch_start_time = 0.0
	dash_gesture_start_time = 0.0
	last_event_time = 0.0
	super_hold_possible = false
	set_movement_intent(Vector2.ZERO)


func cancel_active_input() -> void:
	var had_input := touch_index >= 0 or _super_is_pressed or not movement_intent.is_zero_approx()
	_super_is_pressed = false
	set_super_hold_candidate(false)
	cancel_movement_touch()
	if had_input:
		input_cancelled.emit()


func set_controls_enabled(is_enabled: bool) -> void:
	if controls_enabled == is_enabled:
		return
	controls_enabled = is_enabled
	if not controls_enabled:
		cancel_active_input()
	controls_enabled_changed.emit(controls_enabled)


func get_short_side() -> float:
	var viewport_size := get_viewport().get_visible_rect().size
	return minf(viewport_size.x, viewport_size.y)


func cancel_super_hold_candidate() -> void:
	super_hold_possible = false
	set_super_hold_candidate(false)


func set_super_hold_candidate(is_pending: bool) -> void:
	if _super_candidate_announced == is_pending:
		return
	_super_candidate_announced = is_pending
	super_hold_candidate_changed.emit(is_pending)


func _now_seconds() -> float:
	return Time.get_ticks_msec() / 1000.0
