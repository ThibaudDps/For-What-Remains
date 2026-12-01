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
	await process_frame
	room.begin_exploration()
	room.zone_renderer.clear_zone()

	var player := room.get_node_or_null("Player") as Player
	var enemy := preload("res://scenes/enemies/EnemyBasic.tscn").instantiate() as EnemyBasic
	enemy.process_mode = Node.PROCESS_MODE_DISABLED
	enemy.global_position = Vector2(60.0, 0.0)
	room.add_child(enemy)
	await process_frame

	var rewards := player.get_node_or_null("ArtifactRewards") as ArtifactRewardTracker if player != null else null
	var inventory := room.get_node_or_null("ArtifactInventory") as ArtifactInventoryPanel
	var loot_indicator := room.get_node_or_null("MemoryPearlIndicator") as MemoryPearlIndicator
	check(player != null and enemy != null, "player and enemy load for Artifact reward test")
	check(rewards != null, "Artifact rewards use a dedicated player component")
	check(rewards != null and is_equal_approx(rewards.artifact_drop_chance, 0.20), "Artifact drop chance is tuned to one in five")
	check(inventory != null and InputMap.has_action("toggle_inventory"), "Artifact inventory exposes its Tab shortcut action")
	check(inventory != null and inventory.get_node_or_null("ToggleButton") == null, "no Artifact counter or button is visible during gameplay")
	check(not ResourceLoader.exists("res://scenes/pickups/ArtifactPickup.tscn"), "no Artifact ground pickup exists")

	if player != null and enemy != null and rewards != null and inventory != null:
		var granted_event: Array = []
		rewards.artifact_granted.connect(
			func(artifact_id: StringName, total_count: int) -> void:
				granted_event.assign([artifact_id, total_count])
		)
		check(not rewards.try_grant_artifact(&"missed_artifact", 0.99), "failed random roll grants no Artifact")
		check(rewards.get_artifact_count() == 0, "failed reward roll leaves inventory unchanged")
		rewards.artifact_drop_chance = 1.0
		var reward_id := enemy.artifact_reward_id
		player.damage_enemy(enemy, enemy.max_health)
		await process_frame

		check(not is_instance_valid(enemy), "enemy can die before granting its reward")
		check(rewards.get_artifact_count() == 1, "enemy death grants one placeholder Artifact")
		check(rewards.get_artifact_stack(reward_id) == 1, "granted Artifact is stored in its inventory stack")
		check(granted_event == [reward_id, 1], "Artifact reward is observable through a signal")
		check(inventory.slots.get_child_count() == 18, "inventory presents a complete eighteen-slot bag grid")
		check(inventory.slots.get_child(0) is Button, "obtained Artifact occupies one selectable inventory slot")
		check(loot_indicator.notification.visible, "Artifact loot displays the ephemeral loot indicator")
		check(loot_indicator.artifact_row.visible and loot_indicator.artifact_row.get_index() > loot_indicator.pearl_row.get_index(), "Artifact loot appears on its own row below the Pearl position")
		check(loot_indicator.artifact_count_label.text == "1", "Artifact loot indicator displays its total below Pearls")
		rewards.grant_artifact(reward_id)
		check(rewards.get_artifact_count() == 2, "additional copies increase the total Artifact count")
		check(rewards.get_unique_artifact_count() == 1, "identical Artifact identities remain grouped in tracker totals")
		var second_slot := inventory.slots.get_child(1) as Button
		check(
			int(second_slot.get_meta("artifact_index", -1)) == -1
			and int(second_slot.get_meta("equipment_index", -1)) == -1,
			"unidentified Artifacts share one inventory stack while empty slots remain hoverable"
		)
		var first_slot := inventory.slots.get_child(0) as Button
		var item_visual := first_slot.get_node_or_null("ItemVisual") as Control
		var item_count := item_visual.get_node_or_null("Count") as Label if item_visual != null else null
		var rarity_mark := item_visual.get_node_or_null("RarityMark") as RarityMark if item_visual != null else null
		check(first_slot.text.is_empty(), "the slot itself stays visually separate from its object")
		check(item_visual != null and item_visual.visible and rarity_mark != null and not rarity_mark.visible, "the Artifact hides its rarity shape before identification")
		check(item_count != null and item_count.text == "2", "the unidentified Artifact stack displays its quantity")
		check(
			first_slot.tooltip_text == "Artéfact non identifié",
			"the Artifact tooltip reveals neither rarity nor nature"
		)
		check(not inventory.inventory_panel.visible, "Artifact inventory starts closed")
		check(not inventory.interaction_enabled, "Artifact inventory is locked during exploration")
		inventory.set_interaction_enabled(true)
		inventory.toggle_inventory()
		check(inventory.inventory_panel.visible, "Artifact inventory opens from its toggle when the hub enables it")
		check(inventory.pearl_count_label.text == str(player.memory_pearl_count), "the inventory Pearl counter displays only its amount")
		(inventory.slots.get_child(0) as Button).pressed.emit()
		check("Artéfact non identifié" in inventory.details_label.text, "Details display the translated unidentified Artifact name")
		check("Rendez-vous chez l’Archiviste" in inventory.details_label.text, "Details direct identification to the Archivist")
		check(
			"Signature" not in inventory.details_label.text
			and "Identification :" not in inventory.details_label.text
			and "Type" not in inventory.details_label.text
			and not ["Commun", "Inhabituel", "Rare", "Ancien", "Éthéré"].any(
				func(rarity_name: String) -> bool: return inventory.details_label.text.contains(rarity_name)
			),
			"Details hide type, signature, cost and rarity"
		)
		inventory.close_inventory()
		paused = false

	room.queue_free()
	await process_frame
	if failures.is_empty():
		print("CHANTIER 006 AUTOMATED VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 006 VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
