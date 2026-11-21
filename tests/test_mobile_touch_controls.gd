extends SceneTree

const ROOM_SCENE := preload("res://scenes/world/test_room/TestRoom.tscn")
const SAVE_INDICATOR_SCENE := preload("res://scenes/ui/SaveIndicator.tscn")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("run_tests")


func check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures.append(message)
		push_error("FAIL: " + message)


func run_tests() -> void:
	var room := ROOM_SCENE.instantiate() as TestRoom
	root.add_child(room)
	var save_indicator := SAVE_INDICATOR_SCENE.instantiate()
	root.add_child(save_indicator)
	await process_frame
	room.enemy_spawner.stop_and_clear()
	var player := room.player
	var touch = room.touch_controls
	touch.set_controls_enabled(true)
	check(touch.controls_enabled, "touch controls can be enabled independently from desktop inputs")
	check(touch.get_child_count() == 0, "touch controller adds no visual or full-screen Control layer")
	check(
		"set_input_as_handled" not in FileAccess.get_file_as_string("res://scenes/ui/TouchControls.gd"),
		"touch gameplay never consumes an event before the HUD"
	)
	var button_touch := InputEventScreenTouch.new()
	button_touch.index = 9
	button_touch.pressed = true
	button_touch.position = room.hud.log_button.get_global_rect().get_center()
	touch._input(button_touch)
	check(touch.touch_index == -1, "touching an interface button does not start the movement joystick")

	var start_position := player.position
	var press := InputEventScreenTouch.new()
	press.index = 2
	press.pressed = true
	press.position = Vector2(100.0, 300.0)
	Input.parse_input_event(press)
	await process_frame
	var drag := InputEventScreenDrag.new()
	drag.index = 2
	drag.position = Vector2(145.0, 300.0)
	Input.parse_input_event(drag)
	for frame in 4:
		await physics_frame
	check(player.position.x > start_position.x, "a dispatched screen drag reaches the invisible floating control and moves the player")

	var release := InputEventScreenTouch.new()
	release.index = 2
	release.pressed = false
	release.position = drag.position
	# Headless Input.parse_input_event does not dispatch ScreenTouch releases;
	# the release path itself remains covered through the controller entry point.
	touch.handle_screen_touch(release)
	check(player.get_movement_intent().is_zero_approx(), "releasing the movement finger clears touch movement")

	press.index = 3
	press.position = Vector2(100.0, 300.0)
	touch.handle_screen_touch(press)
	touch.dash_gesture_start_time = Time.get_ticks_msec() / 1000.0 - 0.05
	drag.index = 3
	drag.position = Vector2(300.0, 300.0)
	check(player.can_dash(), "player dash is available before the touch swipe")
	var dash_requests := [0]
	touch.dash_requested.connect(func(_direction: Vector2) -> void: dash_requests[0] += 1)
	touch.handle_screen_drag(drag)
	check(dash_requests[0] == 1, "touch swipe emits one dash intention")
	check(player.is_dashing(), "a short fast swipe starts the existing player dash")
	release.index = 3
	release.position = drag.position
	touch.handle_screen_touch(release)

	while player.is_dashing():
		await physics_frame
	player.current_super_charge = player.max_super_charge
	player.super_charge_changed.emit(player.current_super_charge, player.max_super_charge)
	press.index = 5
	press.position = Vector2(180.0, 360.0)
	touch.handle_screen_touch(press)
	check(not player.can_attack(), "a valid held touch suspends auto-attack while waiting for the Super threshold")
	touch.touch_start_time = Time.get_ticks_msec() / 1000.0 - touch.super_hold_duration - 0.05
	touch._process(0.0)
	check(player.is_super_charging(), "holding a stationary gameplay touch starts the existing Super charge")
	release.index = 5
	release.position = press.position
	touch.handle_screen_touch(release)
	check(not player.is_super_charging() and player.current_super_charge == 0, "releasing the held touch releases the Super attack")

	var archivist := room.village_stations.get_node("Archivist") as VillageServiceStation
	archivist.player_nearby = true
	var service_touch := InputEventScreenTouch.new()
	service_touch.index = 7
	service_touch.pressed = true
	service_touch.position = Vector2(40.0, 500.0)
	check(not touch.is_position_over_button(service_touch.position), "arbitrary gameplay tap is outside HUD button hitboxes")
	# The headless Input singleton retains the earlier synthetic touch because it
	# does not dispatch its release; exercise the already validated entry point.
	touch.handle_screen_touch(service_touch)
	var world_taps := [0]
	touch.world_tap_requested.connect(func(_position: Vector2) -> void: world_taps[0] += 1)
	service_touch.pressed = false
	touch.handle_screen_touch(service_touch)
	check(world_taps[0] == 1, "the short stationary release emits one world tap")
	check(room.village_services.dimmer.visible, "an arbitrary gameplay tap opens a nearby Village service")
	var dismiss_touch := InputEventScreenTouch.new()
	dismiss_touch.index = 8
	dismiss_touch.pressed = true
	dismiss_touch.position = Vector2(20.0, 20.0)
	touch._input(dismiss_touch)
	room.village_services._on_dimmer_gui_input(dismiss_touch)
	check(room.village_services.dimmer.visible, "the service blocker stays active for the full dismiss gesture")
	dismiss_touch.pressed = false
	touch._input(dismiss_touch)
	room.village_services._on_dimmer_gui_input(dismiss_touch)
	check(not room.village_services.dimmer.visible, "an outside tap closes the service on release")
	check(world_taps[0] == 1, "the dismiss gesture never becomes a second world interaction")
	archivist.player_nearby = false
	touch.cancel_active_input()

	press.index = 4
	press.position = Vector2(120.0, 320.0)
	touch.handle_screen_touch(press)
	drag.index = 4
	drag.position = Vector2(160.0, 320.0)
	touch.handle_screen_drag(drag)
	room.pause_menu.open_pause()
	await process_frame
	check(touch.process_mode == Node.PROCESS_MODE_ALWAYS, "touch controller keeps monitoring input while the game is paused")
	check(touch.touch_index == -1 and player.get_movement_intent().is_zero_approx(), "opening a modal cancels active touch gameplay input")
	room.pause_menu.close_pause()

	paused = false
	save_indicator.queue_free()
	room.queue_free()
	await process_frame
	if failures.is_empty():
		print("MOBILE TOUCH CONTROLS VALIDATION PASSED")
		quit(0)
	else:
		print("MOBILE TOUCH CONTROLS VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
