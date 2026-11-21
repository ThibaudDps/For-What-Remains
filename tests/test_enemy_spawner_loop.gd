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
	await process_frame
	await physics_frame

	var spawner := room.get_node_or_null("EnemySpawner") as EnemySpawner
	check(spawner != null, "continuous enemy spawner loads")
	var enemies := get_nodes_in_group("enemies")
	check(enemies.is_empty(), "the village starts without expedition enemies")
	spawner.restart_spawning()
	await process_frame
	enemies = get_nodes_in_group("enemies")
	check(enemies.size() == 3, "the isolated continuous spawner fills its three slots")

	if spawner != null and not enemies.is_empty():
		var defeated_enemy := enemies[0] as EnemyBasic
		defeated_enemy.take_damage(defeated_enemy.max_health)
		await process_frame
		check(get_nodes_in_group("enemies").size() == 2, "defeated enemy leaves an available slot")
		await create_timer(spawner.respawn_delay + 0.2).timeout
		check(get_nodes_in_group("enemies").size() == 3, "a replacement enemy appears after the delay")

	room.queue_free()
	await process_frame
	if failures.is_empty():
		print("ENEMY SPAWNER LOOP VALIDATION PASSED")
		quit(0)
	else:
		print("ENEMY SPAWNER LOOP VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
