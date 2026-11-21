extends SceneTree

const ROOM_SCENE := preload("res://scenes/world/test_room/TestRoom.tscn")
const ENEMY_SCENE := preload("res://scenes/enemies/EnemyBasic.tscn")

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
	await physics_frame

	var player := room.get_node_or_null("Player") as Player
	var enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	enemy.global_position = Vector2(180.0, 0.0)
	room.add_child(enemy)
	await physics_frame
	check(player != null, "player appears in the test room")
	check(enemy != null, "the basic enemy scene can join a generated Zone")

	if player != null and enemy != null:
		check(player.collision_layer == 2 and player.collision_mask == 5, "player uses clear world and enemy collision layers")
		check(enemy.collision_layer == 4 and enemy.collision_mask == 3, "enemy uses clear world and player collision layers")
		var damage_shape := enemy.get_node("DamageArea/CollisionShape2D").shape as CircleShape2D
		check(damage_shape.radius <= 18.0, "enemy damage range is limited to near physical contact")

		var initial_distance := enemy.global_position.distance_to(player.global_position)
		for frame in 45:
			await physics_frame
		var chased_distance := enemy.global_position.distance_to(player.global_position)
		check(chased_distance < initial_distance - 40.0, "enemy detects and approaches the player")

		player.set("_attack_cooldown_remaining", 10.0)
		enemy.global_position = player.global_position + Vector2(30.0, 0.0)
		enemy.velocity = Vector2.ZERO
		var initial_health := player.current_health
		for frame in 10:
			await physics_frame
		check(player.current_health < initial_health, "enemy contact damages the player")

		var health_before_invincible_hit := player.current_health
		player.start_dash(Vector2.LEFT)
		check(is_equal_approx(enemy.get_effective_time_scale(), 0.5), "enemy time visibly slows while the player dashes")
		check(not player.take_damage(1), "dash invincibility blocks damage")
		check(player.current_health == health_before_invincible_hit, "blocked damage does not change player health")

	room.queue_free()
	await process_frame
	finish()


func finish() -> void:
	if failures.is_empty():
		print("CHANTIER 003 AUTOMATED VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 003 VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
