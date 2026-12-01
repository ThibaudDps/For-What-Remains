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
	for enemy in get_nodes_in_group("enemies"):
		enemy.queue_free()
	await process_frame
	room.begin_exploration()
	await process_frame
	for enemy in get_nodes_in_group("enemies"):
		enemy.process_mode = Node.PROCESS_MODE_DISABLED

	var player := room.get_node_or_null("Player") as Player
	var pickups := get_nodes_in_group("memory_pearl_pickups").filter(
		func(candidate: MemoryPearlPickup) -> bool: return candidate.visible and candidate.monitoring
	)
	var pickup := pickups[0] as MemoryPearlPickup if not pickups.is_empty() else null
	var indicator := room.get_node_or_null("MemoryPearlIndicator") as MemoryPearlIndicator
	check(player != null, "player loads for Memory Pearl collection")
	check(pickup != null and pickups.size() == 5, "the generated Zone renders its five planned Memory Pearls")
	check(pickup != null and pickup.collision_layer == 8 and pickup.collision_mask == 2, "Memory Pearl detects only the player layer")
	check(pickup != null and pickup.get_node_or_null("PlaceholderVisual/Highlight") != null and pickup.get_node_or_null("PlaceholderVisual/DeepShade") != null, "Memory Pearl uses a replaceable pixel-art placeholder")
	check(pickup != null and pickup.get_node_or_null("PearlSprite") is Sprite2D, "Memory Pearl exposes a Sprite2D slot for the future PNG asset")
	check(pickup != null and (pickup.get_node("PearlSprite") as Sprite2D).texture != null, "Memory Pearl uses the provided PNG asset")
	check(indicator != null, "ephemeral Memory Pearl indicator exists in the UI")
	var adaptive_material := indicator.count_label.material as ShaderMaterial
	check(adaptive_material != null and adaptive_material.shader.code.contains("hint_screen_texture"), "Pearl and Artifact indicators adapt between black and white over the world")
	check(indicator.artifact_count_label.material == indicator.count_label.material, "both loot indicators reuse the same adaptive contrast material")
	var notification := indicator.notification if indicator != null else null
	var count_label := indicator.count_label if indicator != null else null
	var pearl_icon := indicator.find_child("PearlIcon", true, false) as TextureRect if indicator != null else null
	var artifact_icon := indicator.find_child("ArtifactIcon", true, false) as ColorRect if indicator != null else null
	check(notification != null and is_equal_approx(notification.anchor_left, 1.0), "Memory Pearl indicator is anchored in the top-right")
	check(notification != null and not (notification is ColorRect) and notification.get_node_or_null("Accent") == null, "Memory Pearl indicator has no background or accent bar")
	check(count_label != null and count_label.get_theme_font("font").resource_path.ends_with("Millennium-Bold.ttf"), "Memory Pearl count uses a bold font variation")
	check(pearl_icon != null and pearl_icon.size.y <= count_label.size.y, "Pearl icon matches the number height")
	check(pearl_icon.material == null and artifact_icon.material == null, "loot sprites keep their original authored appearance")
	check(not ResourceLoader.exists("res://scenes/pickups/ArtifactPickup.tscn"), "no Artifact ground pickup is created")

	if player != null and pickup != null:
		# Ce bloc teste le ramassage au sol. Les perles lâchées par les ennemis abattus
		# relanceraient l'indicateur en plein test : on les neutralise ici.
		player.pearls_per_kill = 0
		player.bonus_pearl_chance = 0.0
		# Une seule perle doit rester au sol : sinon le déplacement du joueur en attire
		# une seconde et l'indicateur se relance au milieu du test d'effacement.
		for other in pickups:
			if other != pickup:
				(other as Node).queue_free()
		await process_frame
		player.global_position = pickup.global_position + Vector2(pickup.attraction_radius * 0.75, 0.0)
		var distance_before_attraction := pickup.global_position.distance_to(player.global_position)
		pickup._physics_process(0.1)
		check(
			pickup.global_position.distance_to(player.global_position) < distance_before_attraction,
			"Memory Pearls move toward the player inside their attraction radius"
		)
		var emitted_count := [0]
		player.memory_pearl_count_changed.connect(func(count: int) -> void: emitted_count[0] = count)
		player.global_position = pickup.global_position
		for frame in 3:
			await physics_frame
		await process_frame
		check(not is_instance_valid(pickup), "Memory Pearl disappears after collection")
		check(player.memory_pearl_count == 1, "collected Memory Pearl is stored in the session counter")
		check(emitted_count[0] == 1, "Memory Pearl counter change is observable")
		check(indicator.notification.visible, "Pearl count indicator appears after collection")
		check(indicator.pearl_row.visible and not indicator.artifact_row.visible, "Pearl loot appears independently from Artifact loot")
		check(indicator.count_label.text == "1", "Pearl count indicator displays the current total first")
		check((indicator.find_child("PearlIcon", true, false) as TextureRect).texture != null, "Pearl count indicator displays the PNG icon after the number")
		# Le combat est arrêté avant l'attente : chaque ennemi abattu crédite des perles,
		# ce qui relancerait l'indicateur, et chaque coup fige brièvement le jeu,
		# ce qui ralentirait le minuteur. On isole donc l'effacement.
		for node in get_nodes_in_group("enemies"):
			(node as Node).queue_free()
		await process_frame
		HitStop.reset()
		await create_timer(indicator.display_duration + indicator.fade_duration + 0.2, true, false, true).timeout
		check(not indicator.notification.visible, "Pearl count indicator disappears automatically")

	room.queue_free()
	await process_frame
	if failures.is_empty():
		print("CHANTIER 005 AUTOMATED VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 005 VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
