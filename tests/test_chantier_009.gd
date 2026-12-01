extends SceneTree

const ROOM_SCENE := preload("res://scenes/world/test_room/TestRoom.tscn")
const WORLD_FRAGMENT := preload("res://resources/world/fragments/PrototypeFragment.tres")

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
	var fragment := WORLD_FRAGMENT as WorldFragmentDefinition
	var region := fragment.get_region(0)
	check(fragment.fragment_id == &"prototype_fragment", "the expedition starts from an explicit Fragment")
	check(region != null and region.region_id == &"crypt_ruins", "the Fragment exposes its first Region")

	var first_request := ZoneRequest.from_world(fragment, region, 1)
	var repeated_request := ZoneRequest.from_world(fragment, region, 1)
	check(first_request.zone_index == 1 and first_request.strate == 1, "Zone 1 belongs to Strate 1")
	check(first_request.seed == repeated_request.seed and first_request.seed == 2147, "a Zone address always produces the same seed")
	check(first_request.region_name == "RUINES DE LA CRYPTE", "the Zone request carries its Region identity")
	var first_plan := ZoneGenerator.generate(first_request)
	var repeated_plan := ZoneGenerator.generate(repeated_request)
	check(first_plan.get_signature() == repeated_plan.get_signature(), "the same Zone request produces the same abstract plan")
	var ground_tiles := first_plan.tiles.filter(
		func(tile: Dictionary) -> bool: return tile.kind == ZonePlan.TileKind.GROUND
	)
	check(first_request.size == Vector2i(40, 24), "the Region defines a forty-by-twenty-four tile grid")
	check(ground_tiles.size() == 40 * 24, "the abstract plan covers every ground cell")
	check(first_plan.count_spawns(ZonePlan.SpawnKind.ENEMY) == 6, "Strate 1 starts with six normal enemies")
	check(first_plan.spawns.filter(func(spawn: Dictionary) -> bool: return spawn.kind == ZonePlan.SpawnKind.ENEMY).all(func(spawn: Dictionary) -> bool: return spawn.health == 1), "Strate 1 normal enemies have one health point")
	check(first_plan.count_enemy_spawns() == 6, "the first difficulty tier counts every planned enemy")
	check(first_plan.count_spawns(ZonePlan.SpawnKind.MEMORY_PEARL) == 5, "Zone 1 plans its Memory Pearl placements")
	check(first_plan.count_spawns(ZonePlan.SpawnKind.EXIT) == 1, "the abstract plan reserves one Zone exit")

	var state := ExpeditionState.new()
	state.starting_fragment = fragment
	state.start_expedition(0)
	var fourth_request: ZoneRequest
	for index in 3:
		fourth_request = state.advance_to_next_zone()
	check(fourth_request.zone_index == 4 and fourth_request.strate == 2, "three Zones form one Strate in the prototype Region")
	check(fourth_request.seed == 2147 + 3 * 9973, "deeper Zones receive a stable derived seed")
	var second_strate_plan := ZoneGenerator.generate(fourth_request)
	var second_strate_normals := second_strate_plan.spawns.filter(
		func(spawn: Dictionary) -> bool: return spawn.kind == ZonePlan.SpawnKind.ENEMY
	)
	check(second_strate_normals.size() == 7 and second_strate_normals.all(func(spawn: Dictionary) -> bool: return spawn.health == 1), "Strate 2 keeps seven one-health normal enemies")
	check(second_strate_plan.count_spawns(ZonePlan.SpawnKind.ENEMY_RANGED) == 1 and second_strate_plan.count_enemy_spawns() == 8, "Strate 2 introduces one ranged enemy")
	var third_strate_request := ZoneRequest.from_world(fragment, region, 7)
	var third_strate_plan := ZoneGenerator.generate(third_strate_request)
	var third_strate_normals := third_strate_plan.spawns.filter(
		func(spawn: Dictionary) -> bool: return spawn.kind == ZonePlan.SpawnKind.ENEMY
	)
	check(third_strate_normals.size() == 8 and third_strate_normals.all(func(spawn: Dictionary) -> bool: return spawn.health == 2), "Strate 3 strengthens eight normal enemies to two health")
	check(third_strate_plan.count_spawns(ZonePlan.SpawnKind.ENEMY_RANGED) == 1 and third_strate_plan.count_spawns(ZonePlan.SpawnKind.ENEMY_TANK) == 1, "Strate 3 combines normal, ranged and tank enemies")
	state.finish_expedition(true, 0, 0)
	check(state.last_run_zone_index == 4 and state.last_run_strate == 2, "the completed run remembers its exact Zone and Strate")
	state.queue_free()

	var room := ROOM_SCENE.instantiate() as TestRoom
	root.add_child(room)
	await process_frame
	room.enemy_spawner.stop_and_clear()
	room.begin_exploration()
	check(room.hud.location_label.text == "RUINES DE LA CRYPTE", "the HUD reads the Region from expedition data")
	check(room.hud.zone_label.text == "ZONE 1 — STRATE 1", "the HUD reads Zone and Strate from expedition data")
	var location_material := room.hud.location_label.material as ShaderMaterial
	check(location_material != null and location_material.shader.code.contains("hint_screen_texture"), "the location title adapts between black and white from the world behind it")
	check(room.hud.location_label.get_theme_constant("outline_size") == 0 and room.hud.zone_label.get_theme_constant("outline_size") == 0, "location text uses no outline")
	check(room.current_zone_plan.get_signature() == first_plan.get_signature(), "the room renders the plan owned by the expedition runtime")
	check(room.zone_renderer.ground_layer.tile_set.tile_size == Vector2i(16, 16), "the renderer uses the sixteen-pixel source TileSet")
	check(room.zone_renderer.ground_layer.scale == Vector2(2, 2), "tiles render at a clean integer scale")
	check(room.zone_renderer.ground_layer.get_used_cells().size() == 40 * 24, "the TileMapLayer renders the complete generated grid")
	check(room.zone_renderer.ground_layer.z_index < room.player.z_index, "the generated ground always renders behind the player")
	check(not room.zone_renderer.boundary_top.disabled, "the generated Zone enables its impassable boundary")
	check(room.hub_boundary.collision_layer == 0 and not room.hub_border_visuals.visible, "the small Hub boundary does not obstruct an expedition")
	check(room.current_zone_plan.bounds.size == Vector2(1280, 768), "the rendered Zone restores the larger exploration area")
	var dark_void := room.get_node("DarkVoid") as Polygon2D
	check(dark_void.z_index < room.zone_renderer.ground_layer.z_index and dark_void.color.r < 0.1, "dark void remains visible beyond the generated ground")
	check(get_nodes_in_group("enemies").size() == room.zone_renderer.initial_enemy_wave, "the Zone opens on a first wave instead of a full board")
	check(room.zone_renderer.get_pending_enemy_count() == 6 - room.zone_renderer.initial_enemy_wave, "the rest of the encounter waits to surface")
	room.zone_renderer.release_all_pending_enemies()
	await physics_frame
	check(get_nodes_in_group("enemies").size() == 6, "the placeholder renderer creates the harder first encounter")
	check(get_nodes_in_group("enemies").all(func(enemy: EnemyBasic) -> bool: return enemy.max_health == 1 and enemy.current_health == 1), "rendered Strate 1 enemies have one health point")
	check(room.player.expedition_state.required_enemy_defeats == 6, "Zone completion counts the complete encounter")
	check(not room.hud.continue_button.visible, "CONTINUER stays hidden while enemies remain")
	for index in room.player.expedition_state.required_enemy_defeats:
		room.player.expedition_state.register_enemy_defeat()
	check(room.hud.continue_button.visible, "cleaning the Zone reveals CONTINUER without removing EXTRAIRE")
	var first_signature := room.current_zone_plan.get_signature()
	room.hud.continue_button.pressed.emit()
	check(room.hud.zone_label.text == "ZONE 2 — STRATE 1", "CONTINUER advances the expedition location")
	check(room.current_zone_plan.get_signature() != first_signature, "the next Zone replaces the active plan")
	room.zone_renderer.release_all_pending_enemies()
	await physics_frame
	check(get_nodes_in_group("enemies").size() == 6, "Zone 2 remains in the harder first Strate tier")
	check(not room.hud.continue_button.visible, "the next Zone must be cleaned independently")

	room.zone_renderer.render_zone(second_strate_plan)
	room.zone_renderer.release_all_pending_enemies()
	await physics_frame
	var ranged_enemies := get_nodes_in_group("enemies").filter(func(enemy: Node) -> bool: return enemy is EnemyRanged)
	check(ranged_enemies.size() == 1 and (ranged_enemies[0] as EnemyRanged).max_health == 2, "the renderer creates the two-health ranged enemy")
	var ranged_enemy := ranged_enemies[0] as EnemyRanged
	ranged_enemy.global_position = room.player.global_position + Vector2(200.0, 0.0)
	ranged_enemy.target = room.player
	ranged_enemy.set("_shot_time_remaining", 0.0)
	await physics_frame
	var projectiles := room.zone_renderer.runtime_objects.get_children().filter(func(child: Node) -> bool: return child is EnemyProjectile)
	check(projectiles.size() == 1, "the ranged enemy fires a real projectile toward the player")
	for enemy in get_nodes_in_group("enemies"):
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	room.player.restore_full_health()
	for frame in 60:
		await physics_frame
	check(room.player.current_health == room.player.max_health - 1 and not is_instance_valid(projectiles[0]), "the ranged projectile reaches and damages the player")

	room.zone_renderer.render_zone(third_strate_plan)
	room.zone_renderer.release_all_pending_enemies()
	await physics_frame
	var tanks := room.zone_renderer.runtime_objects.get_children().filter(func(child: Node) -> bool: return child.name == "EnemyTank")
	check(tanks.size() == 1 and (tanks[0] as EnemyBasic).max_health == 5, "the renderer creates the slow five-health tank")
	room.queue_free()
	await process_frame

	if failures.is_empty():
		print("CHANTIER 009 WORLD STRUCTURE VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 009 WORLD STRUCTURE VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
