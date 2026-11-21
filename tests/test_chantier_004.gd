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
	await process_frame

	var player := room.get_node_or_null("Player") as Player
	var enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	enemy.global_position = Vector2(300.0, 0.0)
	room.add_child(enemy)
	await physics_frame
	check(player != null and enemy != null, "player and enemy load for attack tests")
	check(spawner != null and spawner.max_active_enemies == 3, "enemy spawner maintains a continuous group of three")
	check(InputMap.has_action("super_attack"), "super attack has its own input action")

	if player != null and enemy != null:
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
		await test_health_bar(player)
		await test_auto_attack_and_enemy_defeat(room, player, enemy)
		await test_dash_impact_and_stun(room, player)
		await test_super_charge_and_attack(room, player)

	room.queue_free()
	await process_frame
	finish()


func test_health_bar(player: Player) -> void:
	var fill := player.get_node_or_null("HealthBar/Fill") as Polygon2D
	var rail := player.get_node_or_null("HealthBar/Rail") as Polygon2D
	check(fill != null and rail != null, "health bar appears above the player")
	check(
		fill != null and fill.color.r < 0.1 and rail != null and rail.color.r > 0.7,
		"health bar uses a black fill on a light gray rail"
	)
	player.take_damage(1)
	await process_frame
	check(fill != null and is_equal_approx(fill.scale.x, 2.0 / 3.0), "health bar follows player health")
	check(player.get_node_or_null("HealthBar/SuperCharge") == null, "super-charge points are removed from below health")


func test_auto_attack_and_enemy_defeat(room: Node, player: Player, enemy: EnemyBasic) -> void:
	check(is_equal_approx(player.attack_range, 90.0), "auto-attack range is set to 90")
	player.global_position = Vector2.ZERO
	enemy.global_position = Vector2(56.0, 0.0)

	var nearest_enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	nearest_enemy.process_mode = Node.PROCESS_MODE_DISABLED
	nearest_enemy.global_position = Vector2(-42.0, 0.0)
	room.add_child(nearest_enemy)
	await physics_frame
	await physics_frame

	check(player.is_attacking(), "attack starts automatically when an enemy enters range")
	check(player.get_node("AttackVisual").visible, "auto-attack has readable placeholder feedback")
	check(player.get_node("AttackVisual") is AttackSlashVisual, "auto-attack uses a tapered white crescent slash")
	check(nearest_enemy.current_health == 2, "auto-attack damages the nearest enemy")
	check(nearest_enemy.is_stunned(), "a normal attack briefly stuns its target")
	check(nearest_enemy.is_recoiling(), "a normal hit pushes its target backward")
	check(player.critical_recoil_chance > 0.0 and player.critical_recoil_multiplier > 1.0, "some normal hits can produce a stronger critical recoil")
	check(player.camera_shake.is_shaking(), "a normal hit creates a subtle camera shake")
	check(is_equal_approx(player.attack_stun_duration, 0.1), "normal attack stun lasts 0.10 seconds")
	check(enemy.current_health == enemy.max_health, "farther enemy is not hit while a closer target exists")
	check(player.get_node("AttackVisual").position.x < 0.0, "auto-attack points toward the nearest enemy")

	while is_instance_valid(nearest_enemy):
		await physics_frame
	check(not is_instance_valid(nearest_enemy), "nearest enemy disappears after automatic attacks")

	while is_instance_valid(enemy):
		await physics_frame
	check(not is_instance_valid(enemy), "auto-attack retargets and defeats the remaining enemy")
	check(player.current_super_charge == 2, "each defeated enemy adds one super-charge point")
	var glow_visual := player.get_node("SuperGlowVisual") as SuperGlowVisual
	check(glow_visual.visible and glow_visual.z_index > 0, "an enemy defeat briefly flashes a black aura around the player")
	await create_timer(SuperGlowVisual.KILL_FLASH_DURATION + 0.1).timeout
	check(not glow_visual.visible, "partial super charge glow disappears after the kill flash")


func test_dash_impact_and_stun(room: Node, player: Player) -> void:
	player.global_position = Vector2.ZERO
	var enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	enemy.move_speed = 0.0
	enemy.global_position = Vector2(38.0, 0.0)
	room.add_child(enemy)

	check(player.dash_impact_damage == player.attack_damage, "dash impact deals the same damage as a normal attack")
	player.start_dash(Vector2.RIGHT)
	await physics_frame
	await physics_frame

	check(enemy.current_health == 2, "dash impact damages an enemy once")
	check(enemy.is_stunned(), "dash impact briefly stuns a surviving enemy")
	check(enemy.is_recoiling(), "dash impact pushes its target backward")
	check(not enemy.velocity.is_zero_approx(), "dash recoil produces visible enemy movement")

	await physics_frame
	await physics_frame
	check(enemy.current_health == 2, "the same enemy is only hit once per dash")
	enemy.queue_free()
	await process_frame


func test_super_charge_and_attack(room: Node, player: Player) -> void:
	while player.is_dashing():
		await physics_frame
	player.add_super_charge(3)
	await process_frame
	check(player.current_super_charge == 5, "super attack becomes ready after five enemy defeats")
	var glow := player.get_node("SuperGlowVisual") as SuperGlowVisual
	check(glow.visible and is_equal_approx(glow.charge_ratio, 1.0), "black aura remains at full intensity when charged")

	var near_enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	near_enemy.process_mode = Node.PROCESS_MODE_DISABLED
	near_enemy.global_position = player.global_position + Vector2(120.0, 0.0)
	room.add_child(near_enemy)
	near_enemy.target = player
	var far_enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	far_enemy.process_mode = Node.PROCESS_MODE_DISABLED
	far_enemy.global_position = player.global_position + Vector2(220.0, 0.0)
	room.add_child(far_enemy)
	far_enemy.target = player

	player.start_super_charge()
	check(player.is_super_charging(), "holding the super input starts the inward charge wave")
	check(player.get_node("SuperAttackVisual").visible, "super charge wave is visible around the player")
	check(SuperAttackVisual.WAVE_COLOR.r < 0.1, "super charge and release wave is black")
	check(is_equal_approx(near_enemy.get_effective_time_scale(), 0.35), "enemy time slows while the super wave is charging")
	player.release_super_attack()
	await process_frame

	check(not is_instance_valid(near_enemy), "releasing the super damages enemies inside its radius")
	check(player.camera_shake.last_shake_strength >= 14.0, "super attack creates a strong camera shake")
	check(is_instance_valid(far_enemy) and far_enemy.current_health == far_enemy.max_health, "super attack does not hit enemies outside its radius")
	check(is_equal_approx(far_enemy.get_effective_time_scale(), 1.0), "enemy time returns to normal when the super is released")
	check(player.current_super_charge == 1, "an enemy defeated by the super starts recharging the next super")
	check(glow.visible and is_equal_approx(glow.charge_ratio, 0.2), "black aura reflects the new charge after release")

	if is_instance_valid(far_enemy):
		far_enemy.queue_free()
	await process_frame


func finish() -> void:
	if failures.is_empty():
		print("CHANTIER 004 AUTOMATED VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 004 VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
