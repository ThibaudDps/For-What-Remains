extends SceneTree

const PLAYER_SCENE := preload("res://scenes/player/Player.tscn")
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
	check(EquipmentDefinition.Rarity.size() == 5, "equipment exposes the five validated rarity ranks")
	var expected_costs := [5, 5, 5, 5, 5]
	var expected_sell_values := [3, 8, 18, 150, 350]
	var expected_resonance_costs := [2, 4, 8, 12, 20]
	for rarity_index in expected_costs.size():
		check(
			EquipmentDefinition.identification_cost(rarity_index as EquipmentDefinition.Rarity) == expected_costs[rarity_index],
			"rarity %d owns its validated identification cost" % rarity_index
		)
		check(
			EquipmentDefinition.rarity_sell_value(rarity_index as EquipmentDefinition.Rarity) == expected_sell_values[rarity_index],
			"rarity %d owns its validated sell value" % rarity_index
		)
		var equipment := EquipmentDefinition.new()
		equipment.apply_identified_rarity(rarity_index as EquipmentDefinition.Rarity)
		check(equipment.sell_value == expected_sell_values[rarity_index], "identified rarity %d applies its sell value" % rarity_index)
		check(
			equipment.resonance_cost == expected_resonance_costs[rarity_index],
			"identified rarity %d applies its stricter Resonance cost" % rarity_index
		)

	var tracker := ArtifactRewardTracker.new()
	root.add_child(tracker)
	check(is_equal_approx(tracker.artifact_drop_chance, 0.20), "Artifact drops are stricter after early balancing")
	var shallow_weights := tracker.get_rarity_weights(1)
	var deep_weights := tracker.get_rarity_weights(6)
	check(deep_weights[EquipmentDefinition.Rarity.COMMON] < shallow_weights[EquipmentDefinition.Rarity.COMMON], "Common loot becomes less dominant in deeper Strates")
	check(deep_weights[EquipmentDefinition.Rarity.ANCIENT] > shallow_weights[EquipmentDefinition.Rarity.ANCIENT], "Ancient loot becomes more plausible in deeper Strates")
	check(
		shallow_weights[EquipmentDefinition.Rarity.RARE] <= 1.0
		and shallow_weights[EquipmentDefinition.Rarity.ANCIENT] == 0.0
		and shallow_weights[EquipmentDefinition.Rarity.ETHEREAL] == 0.0,
		"early Strates keep high rarities heavily restricted"
	)
	check(
		tracker.roll_rarity(1, 0.999) == EquipmentDefinition.Rarity.RARE
		and tracker.roll_rarity(6, 0.999) == EquipmentDefinition.Rarity.ETHEREAL,
		"the same high rarity roll improves with Strate depth"
	)
	tracker.queue_free()

	var player := PLAYER_SCENE.instantiate() as Player
	root.add_child(player)
	await process_frame
	player.add_memory_pearls(200)
	for rarity_index in expected_costs.size():
		player.artifact_rewards.grant_artifact(
			&"artifact_placeholder",
			rarity_index as EquipmentDefinition.Rarity,
			rarity_index + 1
		)
	check(player.equipment_inventory.get_total_identification_cost(player.artifact_rewards) == 25, "batch identification uses the fixed Artifact cost")
	check(player.equipment_inventory.try_identify(player.artifact_rewards, player), "unit identification consumes only the next Artifact")
	check(player.artifact_rewards.get_artifact_count() == 4 and player.memory_pearl_count == 195, "unit identification spends only the Common cost")
	check(player.equipment_inventory.bag[0].rarity == EquipmentDefinition.Rarity.COMMON, "identified equipment inherits the Artifact rarity")
	player.queue_free()
	await process_frame

	var room := ROOM_SCENE.instantiate() as TestRoom
	root.add_child(room)
	await process_frame
	await process_frame
	room.player.add_memory_pearls(20)
	room.player.artifact_rewards.grant_artifact(&"artifact_placeholder", EquipmentDefinition.Rarity.COMMON, 1)
	room.player.artifact_rewards.grant_artifact(&"artifact_placeholder", EquipmentDefinition.Rarity.UNCOMMON, 2)
	room.village_services.open_service(VillageServiceStation.ServiceKind.ARCHIVIST)
	check(
		room.village_services.identify_button.get_parent() == room.village_services.identify_all_button.get_parent(),
		"Identify and Identify All share one editable horizontal container"
	)
	check(
		room.village_services.unidentified_slot.count_label.text == "2",
		"every owned unidentified Artifact is consolidated in the identification slot"
	)
	check(
		not (room.village_services.unidentified_slot.item_visual.get_node("RarityMark") as RarityMark).visible,
		"the identification slot hides rarity before discovery"
	)
	check(
		room.village_services.find_child("IdentifiedInventoryTitle", true, false) == null,
		"the redundant identified-items title is removed"
	)
	check(
		room.village_services.unidentified_slot.custom_minimum_size
		== room.artifact_inventory.bag_slots[0].custom_minimum_size,
		"the identification slot matches the inventory slot size"
	)
	room.village_services.identify_button.pressed.emit()
	check(room.player.artifact_rewards.get_artifact_count() == 1, "Identify handles one Artifact")
	room.artifact_inventory.refresh_inventory()
	var first_identified_visual := room.artifact_inventory.bag_slots[1].get_node("ItemVisual") as Control
	check(
		(first_identified_visual.get_node("RarityMark") as RarityMark).visible,
		"identification reveals the equipment rarity shape"
	)
	room.village_services.identify_all_button.pressed.emit()
	check(room.player.artifact_rewards.get_artifact_count() == 0, "Identify All handles every affordable Artifact")
	room.village_services.close_services()

	room.player.artifact_rewards.grant_artifact(&"artifact_placeholder", EquipmentDefinition.Rarity.RARE, 3)
	room.player.artifact_rewards.grant_artifact(&"artifact_placeholder", EquipmentDefinition.Rarity.RARE, 3)
	room.village_services.open_service(VillageServiceStation.ServiceKind.CHEST)
	room.village_services._on_artifact_slot_drop(&"artifact_bag", 0, &"chest")
	check(
		room.player.artifact_rewards.get_artifact_count() == 0
		and room.player.equipment_inventory.artifact_chest.size() == 2,
		"the unidentified Artifact stack can move from the Bag to the Chest"
	)
	check(
		room.player.equipment_inventory.artifact_chest[0].rarity == EquipmentDefinition.Rarity.RARE,
		"the Chest preserves the Artifact rarity and identification data"
	)
	var stored_artifact_slot := room.village_services.chest_storage_grid.get_node("Slot01") as EquipmentServiceSlot
	check(
		stored_artifact_slot.artifact != null and stored_artifact_slot.count_label.text == "2",
		"the Chest displays stored Artifacts as one stack"
	)
	room.village_services._on_artifact_slot_drop(&"artifact_chest", 0, &"bag")
	check(
		room.player.artifact_rewards.get_artifact_count() == 2
		and room.player.equipment_inventory.artifact_chest.is_empty(),
		"the stored Artifact stack can return to the Bag"
	)
	room.village_services._on_artifact_slot_drop(&"artifact_bag", 0, &"chest")
	room.village_services.close_services()
	room.village_services.open_service(VillageServiceStation.ServiceKind.ARCHIVIST)
	check(
		room.village_services.unidentified_slot.count_label.text == "2",
		"the Archivist consolidates Artifacts kept in the Chest"
	)
	room.player.add_memory_pearls(40)
	room.village_services.identify_all_button.pressed.emit()
	check(
		room.player.equipment_inventory.artifact_chest.is_empty(),
		"Identify All also identifies Artifacts stored in the Chest"
	)
	room.village_services.close_services()

	var interact_events := InputMap.action_get_events("interact")
	var inventory_events := InputMap.action_get_events("toggle_inventory")
	var super_events := InputMap.action_get_events("super_attack")
	var attack_events := InputMap.action_get_events("attack")
	check(
		interact_events.any(func(event: InputEvent) -> bool: return event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_E),
		"E is the dedicated interaction key"
	)
	check(
		inventory_events.any(func(event: InputEvent) -> bool: return event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_TAB)
		and not inventory_events.any(func(event: InputEvent) -> bool: return event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_I),
		"Tab replaces I as the inventory shortcut"
	)
	check(
		super_events.any(func(event: InputEvent) -> bool: return event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_F),
		"F triggers the super charge"
	)
	check(
		not attack_events.any(func(event: InputEvent) -> bool: return event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_F),
		"F is not shared with the normal attack"
	)
	check(not ResourceLoader.exists("res://scenes/pickups/ArtifactPickup.tscn"), "Artifacts remain enemy rewards rather than ground pickups")
	room.queue_free()
	await process_frame

	if failures.is_empty():
		print("CHANTIER 011 RARITY AND IDENTIFICATION VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 011 FAILED: ", failures.size(), " failure(s)")
		quit(1)
