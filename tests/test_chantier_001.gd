extends SceneTree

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
	var main_scene := load("res://scenes/main/Main.tscn") as PackedScene
	check(main_scene != null, "main composition scene loads")

	var room_scene := load("res://scenes/world/test_room/TestRoom.tscn") as PackedScene
	check(room_scene != null, "test room scene loads")
	if room_scene == null:
		finish()
		return

	var room := room_scene.instantiate()
	root.add_child(room)
	var spawner := room.get_node_or_null("EnemySpawner") as EnemySpawner
	if spawner != null:
		spawner.spawning_enabled = false
	await physics_frame

	var player := room.get_node_or_null("Player") as CharacterBody2D
	var walls := room.get_node_or_null("HubBoundary") as StaticBody2D
	var floor_visual := room.get_node_or_null("Floor") as Polygon2D
	var camera := player.get_node_or_null("Camera2D") as Camera2D if player != null else null
	check(player != null, "player appears in the room")
	check(walls != null and walls.get_child_count() == 4, "room has four collision boundaries")
	check(
		camera != null and camera.enabled and camera.get_parent() == player,
		"enabled camera follows as a child of the player"
	)
	check(room.get_node_or_null("Interface") == null, "test labels and control hints are absent")
	check(
		floor_visual != null
		and floor_visual.color.r > 0.9
		and is_equal_approx(floor_visual.color.r, floor_visual.color.g)
		and is_equal_approx(floor_visual.color.g, floor_visual.color.b),
		"room uses a near-white monochrome floor"
	)

	if player != null:
		var player_visual := player.get_node_or_null("PlaceholderVisual") as Polygon2D
		check(
			player_visual != null
			and player_visual.color.r < 0.1
			and is_equal_approx(player_visual.color.r, player_visual.color.g)
			and is_equal_approx(player_visual.color.g, player_visual.color.b),
			"player placeholder is black"
		)
		var start_position := player.position
		Input.action_press("move_right")
		for frame in 30:
			await physics_frame
		Input.action_release("move_right")
		check(player.position.x > start_position.x + 50.0, "player can move")

		await move_for_frames("move_right", 210)
		check(player.position.x <= 258.5, "player cannot cross the compact Hub right boundary")

		player.position = Vector2.ZERO
		player.velocity = Vector2.ZERO
		await physics_frame
		await move_for_frames("move_left", 210)
		check(player.position.x >= -258.5, "player cannot cross the compact Hub left boundary")

		player.position = Vector2.ZERO
		player.velocity = Vector2.ZERO
		await physics_frame
		await move_for_frames("move_up", 210)
		check(player.position.y >= -142.5, "player cannot cross the compact Hub top boundary")

		player.position = Vector2.ZERO
		player.velocity = Vector2.ZERO
		await physics_frame
		await move_for_frames("move_down", 210)
		check(player.position.y <= 142.5, "player cannot cross the compact Hub bottom boundary")

	room.queue_free()
	await process_frame
	finish()


func move_for_frames(action: StringName, frame_count: int) -> void:
	Input.action_press(action)
	for frame in frame_count:
		await physics_frame
	Input.action_release(action)


func finish() -> void:
	if failures.is_empty():
		print("CHANTIER 001 VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 001 VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
