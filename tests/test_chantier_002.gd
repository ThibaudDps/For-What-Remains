extends SceneTree

const ROOM_SCENE := preload("res://scenes/world/test_room/TestRoom.tscn")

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
	var room := ROOM_SCENE.instantiate()
	root.add_child(room)
	var spawner := room.get_node_or_null("EnemySpawner") as EnemySpawner
	if spawner != null:
		spawner.spawning_enabled = false
	await physics_frame

	var player := room.get_node_or_null("Player") as Player
	var enemy := room.get_node_or_null("EnemyBasic")
	if enemy != null:
		enemy.queue_free()
		await process_frame
	check(player != null, "player loads for movement feel tests")
	check(InputMap.has_action("dash"), "dash input action exists")
	check(ProjectSettings.get_setting("physics/common/physics_interpolation", false), "rendering interpolates movement between physics ticks")

	if player != null:
		check(player.physics_interpolation_mode == Node.PHYSICS_INTERPOLATION_MODE_ON, "the player explicitly uses physics interpolation")
		check(player.camera_shake.process_callback == Camera2D.CAMERA2D_PROCESS_PHYSICS, "the camera follows the same clock as player movement")
		check(player.camera_shake.get_world_zoom_for_size(Vector2(960, 540)) == Vector2(0.6, 0.6), "desktop pulls the camera back from the authored scale")
		check(player.camera_shake.get_world_zoom_for_size(Vector2(540, 960)) == Vector2(0.85, 0.85), "mobile enlarges only the world camera, and less than before")
		await test_acceleration(player)
		await wait_for_dash_cooldown(player)
		await test_dash_feedback_and_cooldown(player)
		player.dash_cooldown = 0.05
		await test_dash_direction(player, "move_right", Vector2.RIGHT, "right")
		await test_dash_direction(player, "move_left", Vector2.LEFT, "left")
		await test_dash_direction(player, "move_up", Vector2.UP, "up")
		await test_dash_direction(player, "move_down", Vector2.DOWN, "down")
		await test_dash_collision(player)

	room.queue_free()
	await process_frame
	finish()


func test_acceleration(player: Player) -> void:
	reset_player(player)
	Input.action_press("move_right")
	await physics_frame
	await physics_frame
	var initial_speed := player.velocity.x
	for frame in 12:
		await physics_frame
	var accelerated_speed := player.velocity.x
	Input.action_release("move_right")
	check(initial_speed > 0.0 and initial_speed < player.move_speed, "movement accelerates instead of snapping")
	check(accelerated_speed > initial_speed, "movement reaches speed responsively")


func test_dash_feedback_and_cooldown(player: Player) -> void:
	reset_player(player)
	check(
		player.dash_cooldown >= 2.0 and player.dash_cooldown <= 3.0,
		"dash cooldown is between two and three seconds"
	)

	Input.action_press("move_right")
	await physics_frame
	Input.action_press("dash")
	await physics_frame
	Input.action_release("dash")
	await physics_frame

	check(player.is_dashing(), "dash state starts from player input")
	check(player.is_invincible(), "player is briefly invincible after dash starts")
	check(is_equal_approx(player.modulate.a, 0.1), "player opacity drops to ten percent during dash")
	var camera := player.get_node("Camera2D") as CameraShake
	check(camera.is_dash_lag_active() and camera.position_smoothing_speed < 3.0, "camera follows the dash with a slight delay")
	check(not player.can_dash(), "dash cannot restart during cooldown")
	Input.action_release("move_right")

	while player.is_dashing():
		await physics_frame
	await physics_frame
	check(is_equal_approx(player.modulate.a, 1.0), "player opacity returns after dash")
	check(not camera.is_dash_lag_active() and camera.position_smoothing_speed >= 8.0, "camera smoothly returns to normal tracking after dash")

	while player.is_invincible():
		await physics_frame
	check(not player.is_invincible(), "brief invincibility ends automatically")
	check(not player.can_dash(), "cooldown remains active after invincibility ends")

	await wait_for_dash_cooldown(player)
	check(player.can_dash(), "dash becomes available after cooldown")


func test_dash_direction(
	player: Player,
	movement_action: StringName,
	expected_direction: Vector2,
	direction_name: String
) -> void:
	reset_player(player)
	var start_position := player.position
	Input.action_press(movement_action)
	await physics_frame
	Input.action_press("dash")
	await physics_frame
	Input.action_release("dash")
	await physics_frame
	var dash_velocity := player.velocity
	for frame in 6:
		await physics_frame
	Input.action_release(movement_action)

	var displacement := player.position - start_position
	check(
		dash_velocity.dot(expected_direction) > player.move_speed,
		"dash reaches boosted speed to the " + direction_name
	)
	check(
		displacement.dot(expected_direction) > 40.0,
		"dash moves the player to the " + direction_name
	)
	await wait_for_dash_cooldown(player)


func test_dash_collision(player: Player) -> void:
	reset_player(player, Vector2(230.0, 0.0))
	Input.action_press("move_right")
	await physics_frame
	Input.action_press("dash")
	await physics_frame
	Input.action_release("dash")
	for frame in 20:
		await physics_frame
	Input.action_release("move_right")
	check(player.position.x <= 258.5, "dash cannot cross the compact Hub boundary")


func wait_for_dash_cooldown(player: Player) -> void:
	while not player.can_dash():
		await physics_frame


func reset_player(player: Player, position: Vector2 = Vector2.ZERO) -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("move_up")
	Input.action_release("move_down")
	Input.action_release("dash")
	player.position = position
	player.velocity = Vector2.ZERO


func finish() -> void:
	if failures.is_empty():
		print("CHANTIER 002 AUTOMATED VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 002 VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
