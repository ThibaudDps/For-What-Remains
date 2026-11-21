extends SceneTree

const PLAYER_SCENE := preload("res://scenes/player/Player.tscn")
const TEST_ROOM_SCENE := preload("res://scenes/world/test_room/TestRoom.tscn")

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
	var player := PLAYER_SCENE.instantiate() as Player
	root.add_child(player)
	await process_frame
	var inventory := player.equipment_inventory
	check(inventory != null and inventory.SLOT_ORDER.size() == 6, "the loadout owns the six Unity equipment slots")
	check(inventory.chest_capacity == 24 and inventory.chest_capacity > inventory.bag_capacity, "the Chest exposes its extended eight-by-three storage")
	check(inventory.resonance_capacity == 2, "the starting Resonance capacity allows only one Common item")

	player.add_memory_pearls(1000)
	for index in 4:
		player.artifact_rewards.grant_artifact(&"artifact_placeholder")
		check(inventory.try_identify(player.artifact_rewards, player), "the Archivist identifies secured Artifact %d" % (index + 1))
	check(inventory.bag.size() == 4 and player.artifact_rewards.get_artifact_count() == 0, "identification converts Artifacts into editable equipment resources")
	check(player.memory_pearl_count == 980, "Common identification spends five Pearls per Artifact")

	check(inventory.try_equip_from_bag(0, &"main_hand"), "a weapon equips in the main hand")
	check(not inventory.try_equip_from_bag(0, &"armor"), "a second Common item is blocked at starting Resonance")
	check(inventory.get_current_resonance() == 2, "equipped items consume stricter Resonance")

	check(inventory.try_upgrade_resonance(player), "the Archivist upgrades Resonance separately")
	check(inventory.resonance_capacity == 4 and player.memory_pearl_count == 930, "the first Resonance tier costs fifty Pearls")
	check(inventory.try_equip_from_bag(0, &"armor"), "the first upgrade accepts a second Common item")
	check(not inventory.try_equip_from_bag(0, &"off_hand"), "a third Common item waits for the second upgrade")

	check(inventory.try_upgrade_resonance(player), "the Archivist unlocks the Rare-ready tier")
	check(inventory.resonance_capacity == 8 and player.memory_pearl_count == 730, "the second Resonance tier costs two hundred Pearls")
	check(inventory.try_equip_from_bag(0, &"off_hand"), "the second upgrade accepts a third Common item")
	check(inventory.get_current_resonance() == 6, "three Common items use six Resonance")
	check(player.attack_damage == 2 and player.max_health == 4 and player.attack_cooldown < 0.35, "Power, Vitality and Haste affect combat")
	check(inventory.try_equip_from_bag(0, &"relic_left"), "the Rare-ready tier accepts one more Common Relic")
	check(player.attack_damage == 3 and player.max_health == 5, "the equipped Relic adds its bonuses")

	check(inventory.try_unequip(&"main_hand"), "equipment can return to the Bag")
	check(inventory.try_store(0), "the Coffre stores a Bag item")
	check(inventory.chest.size() == 1 and inventory.try_retrieve(0), "the Coffre retrieves the stored item")
	check(inventory.try_store(0), "an unwanted item can be prepared for sale from the Chest")
	var pearls_before_chest_sale := player.memory_pearl_count
	check(inventory.try_sell_chest_item(0, player) and player.memory_pearl_count > pearls_before_chest_sale, "the Reliquary sells identified equipment stored in the Chest")
	inventory.try_unequip(&"off_hand")
	var pearls_before_sale := player.memory_pearl_count
	check(inventory.try_sell_bag_item(0, player), "the Reliquaire sells unwanted identified equipment")
	check(player.memory_pearl_count > pearls_before_sale, "a confirmed sale grants Memory Pearls")

	player.queue_free()
	await process_frame

	var room := TEST_ROOM_SCENE.instantiate() as TestRoom
	root.add_child(room)
	await process_frame
	await process_frame
	check(room.village_stations.get_child_count() == 3, "the Village exposes the three spatial stations from the Unity prototype")
	var archivist_station := room.village_stations.get_node("Archivist") as VillageServiceStation
	room.player.global_position = archivist_station.global_position
	for _frame in 5:
		await physics_frame
	check(archivist_station.player_nearby, "approaching a spatial station exposes its interaction")
	check(archivist_station.prompt.get_parent() == room.player and archivist_station.prompt.position.y > 0.0, "the interaction prompt follows below the nearby player")
	var monochrome_stations := true
	for station_node in room.village_stations.get_children():
		var station := station_node as VillageServiceStation
		monochrome_stations = monochrome_stations and is_equal_approx(station.station_color.r, station.station_color.g) and is_equal_approx(station.station_color.g, station.station_color.b)
	check(monochrome_stations, "all Village services use a monochrome placeholder palette")
	archivist_station.request_service()
	check(room.village_services.dimmer.visible and paused and room.village_services.archivist_page.visible, "the Archivist station opens its dedicated service as a modal")
	check(
		room.village_services.service_description.text.begins_with("Identifiez")
		and room.village_services.identify_button.get_parent() == room.village_services.identify_all_button.get_parent(),
		"the Archivist keeps unit and batch identification side by side"
	)
	check(
		room.village_services.find_child("ArchivistEquipmentGrid", true, false) == null,
		"the Archivist keeps only its dedicated identification slot"
	)
	var slot_hover := room.artifact_inventory.bag_slots[0].get_theme_stylebox("hover") as StyleBoxFlat
	check(
		slot_hover != null
		and slot_hover.border_width_left == 1
		and slot_hover.border_width_top == 1,
		"inventory slots use a stable bordered hover without resizing their content"
	)
	check(
		room.village_services.identification_content.visible
		and room.village_services.resonance_content.visible
		and room.village_services.identification_content.get_parent()
		== room.village_services.resonance_content.get_parent(),
		"the Archivist displays Identification and Resonance as two permanent service rows"
	)
	check(
		room.village_services.identification_content.get_index()
		< room.village_services.resonance_content.get_index()
		and room.village_services.find_child("ServiceSeparator", true, false) is HSeparator,
		"Archivist service rows are stacked with a horizontal divider"
	)
	check(
		room.village_services.identification_content.get_global_rect().encloses(
			room.village_services.identify_all_button.get_global_rect()
		),
		"Archivist actions stay inside their authored row"
	)
	var identification_title := room.village_services.find_child("IdentificationTitle", true, false) as Label
	check(
		identification_title.get_theme_color("font_color") == Color(0.08, 0.08, 0.08, 1.0),
		"shared section titles stay readable in black on light panels"
	)
	check(room.village_services.resonance_cost_label != null and room.village_services.resonance_cost_label.text.contains("50"), "the Resonance upgrade view displays its current Pearl cost")
	room.village_services.close_services()
	check(not paused, "closing Village services restores gameplay")
	room.on_service_station_requested(VillageServiceStation.ServiceKind.CHEST)
	check(room.village_services.chest_page.visible and room.village_services.title_label.text == "COFFRE", "the Chest station opens the Chest service directly")
	check(
		room.village_services.chest_storage_grid.columns == 8
		and room.village_services.chest_storage_grid.get_child_count() == 24
		and room.village_services.chest_equipped_grid.get_child_count() == 6,
		"the Chest combines eight-by-three storage with the equipped strip"
	)
	check((room.village_services.get_node("Dimmer/SharedLayout/Panel/Padding/Layout/Header/PearlSprite") as TextureRect).texture != null, "Village service frames keep the monochrome Pearl sprite")
	room.village_services.close_services()
	room.on_service_station_requested(VillageServiceStation.ServiceKind.RELIQUARY)
	check(room.village_services.reliquary_page.visible and room.village_services.title_label.text == "RELIQUAIRE", "the Reliquary station opens the sale service directly")
	check(
		room.village_services.equipped_grid != null
		and room.village_services.equipped_grid.get_child_count() == 6,
		"Reliquary keeps the Sac strip and a three-column sale basket"
	)
	check(
		room.village_services.reliquary_bag_grid.get_theme_constant("h_separation") == 6
		and room.village_services.reliquary_bag_grid.get_theme_constant("v_separation") == 6,
		"Village service grids use the inventory slot spacing"
	)
	var service_slots_are_uniform := true
	for service_grid: GridContainer in [
		room.village_services.chest_bag_grid,
		room.village_services.chest_storage_grid,
		room.village_services.reliquary_bag_grid,
		room.village_services.sale_basket_grid,
	]:
		for slot_node: Node in service_grid.get_children():
			var service_slot := slot_node as EquipmentServiceSlot
			service_slots_are_uniform = (
				service_slots_are_uniform
				and service_slot.custom_minimum_size == Vector2(44.0, 44.0)
				and service_slot.size == Vector2(44.0, 44.0)
			)
	check(service_slots_are_uniform, "all Chest and Reliquary slots use the shared 44 by 44 size")
	check(
		room.village_services.reliquary_bag_grid.get_child_count() == room.player.equipment_inventory.bag_capacity
		and room.village_services.sale_basket_grid.get_child_count() == room.player.equipment_inventory.bag_capacity,
		"the Reliquary keeps complete source and sale grids in the authored layout"
	)
	room.village_services._show_chest_source()
	check(room.village_services.reliquary_chest_grid.visible and not room.village_services.reliquary_bag_grid.visible, "the Reliquary switches its sale source between Bag and Chest")
	room.village_services.close_services()
	room.hud.set_context(ExpeditionHud.Context.EXPLORATION)
	check(is_equal_approx(room.hud.location_hide_timer.wait_time, 3.0) and room.hud.location_container.visible, "Zone titles start visible with a three-second timer")
	room.hud._on_location_hide_timer_timeout()
	await create_timer(1.5).timeout  # fondu de 1,2 s avant masquage
	check(not room.hud.location_container.visible, "Zone titles disappear when their three-second timer ends")
	room.set_village_stations_enabled(false)
	check(not archivist_station.visible and not archivist_station.monitoring, "Village stations stay disabled during an expedition")
	room.hud.set_context(ExpeditionHud.Context.HUB)
	room.set_village_stations_enabled(true)

	room.player.add_memory_pearls(5)
	room.player.artifact_rewards.grant_artifact(&"artifact_placeholder")
	check(room.player.equipment_inventory.try_identify(room.player.artifact_rewards, room.player), "the Village state feeds identified equipment into the existing inventory")
	room.village_services._on_slot_drop(&"bag", 0, &"chest")
	check(room.player.equipment_inventory.bag.is_empty() and room.player.equipment_inventory.chest.size() == 1, "dragging a slot from Bag to Chest stores the equipment")
	room.village_services._on_slot_drop(&"chest", 0, &"bag")
	check(room.player.equipment_inventory.bag.size() == 1 and room.player.equipment_inventory.chest.is_empty(), "dragging a slot from Chest to Bag retrieves the equipment")
	room.village_services._on_slot_drop(&"bag", 0, &"sale")
	check(room.village_services._sale_basket.size() == 1, "dragging a Bag slot to the Reliquary prepares its sale")
	var reliquary_source_slot := room.village_services.reliquary_bag_grid.get_node("Slot01") as EquipmentServiceSlot
	var basket_slot := room.village_services.sale_basket_grid.get_node("Slot01") as EquipmentServiceSlot
	check(reliquary_source_slot.item == null and basket_slot.item != null, "an item moved to the sale basket is not duplicated in its source grid")
	room.village_services._on_slot_drop(&"sale", 0, &"bag")
	check(room.village_services._sale_basket.is_empty(), "dragging a sale slot back cancels it before confirmation")
	room.village_services._on_slot_drop(&"bag", 0, &"chest")
	room.village_services._on_slot_drop(&"chest", 0, &"sale")
	room.village_services._on_slot_drop(&"sale", 0, &"bag")
	check(
		room.player.equipment_inventory.bag.size() == 1
		and room.player.equipment_inventory.chest.is_empty()
		and room.village_services._sale_basket.is_empty(),
		"a Chest sale item can return directly to the Bag"
	)
	room.village_services._show_bag_source()
	room.village_services._on_quick_transfer_requested(&"bag", 0)
	check(room.village_services._sale_basket.size() == 1, "double-clicking a Reliquary source item prepares it for sale")
	room.village_services._on_quick_transfer_requested(&"sale", 0)
	check(room.village_services._sale_basket.is_empty(), "double-clicking a sale item returns it to the active source")
	room.artifact_inventory.open_inventory()
	check(room.artifact_inventory.equipment_slot_nodes.size() == 6, "the inventory binds its six editable scene slots without creating a second layout")
	check(int(room.artifact_inventory.bag_slots[0].get_meta("equipment_index", -1)) == 0, "identified equipment appears in an existing Bag slot")
	var dragged_item := room.player.equipment_inventory.bag[0]
	room.artifact_inventory._drop_on_equipment(Vector2.ZERO, {"source": &"bag", "index": 0, "item": dragged_item}, &"main_hand")
	check(room.player.equipment_inventory.get_equipped(&"main_hand") == dragged_item, "dragging from the main Bag to a compatible equipment slot equips the item")
	room.artifact_inventory._drop_on_bag(Vector2.ZERO, {"source": &"equipped", "slot": &"main_hand", "item": dragged_item}, room.artifact_inventory.bag_slots[0])
	check(room.player.equipment_inventory.get_equipped(&"main_hand") == null and room.player.equipment_inventory.bag.has(dragged_item), "dragging equipped gear back to the Bag unequips it")
	room.artifact_inventory._on_slot_pressed(room.artifact_inventory.bag_slots[0])
	room.artifact_inventory._on_slot_pressed(room.artifact_inventory.bag_slots[0])
	check(room.player.equipment_inventory.get_equipped(&"main_hand") != null, "selecting an equipment twice equips it through the inventory")
	check(
		room.artifact_inventory.equipment_title.text == "Équipement"
		and room.artifact_inventory.resonance_capacity_label.text.begins_with("Rés ")
		and room.artifact_inventory.resonance_capacity_label.text.contains("/"),
		"current Resonance updates its dedicated scene-authored label without changing the Equipment title"
	)
	var equipped_click := InputEventMouseButton.new()
	equipped_click.pressed = true
	equipped_click.button_index = MOUSE_BUTTON_LEFT
	room.artifact_inventory._on_equipped_slot_input(equipped_click, &"main_hand")
	check("Équipé : Main principale" in room.artifact_inventory.details_label.text, "an equipped item keeps its complete details available")
	check(
		"equipped_tshirt.svg" in room.artifact_inventory.details_label.text,
		"equipped-item details display the clothing marker beside rarity"
	)
	var equipped_item := room.player.equipment_inventory.get_equipped(&"main_hand")
	var drag_preview := room.artifact_inventory._make_drag_preview(equipped_item)
	check((drag_preview.get_node("Icon") as TextureRect).visible or (drag_preview.get_node("ObjectSquare") as ColorRect).visible, "dragging equipment displays its image or authored placeholder")
	var object_visual := drag_preview.get_node("ObjectSquare") as ColorRect
	var count_visual := drag_preview.get_node("Count") as Label
	var rarity_mark := drag_preview.get_node("RarityMark") as RarityMark
	check(
		drag_preview.offset_right - drag_preview.offset_left == 40.0,
		"slot indicators stay close to the outer edges"
	)
	check(
		object_visual.offset_right - object_visual.offset_left == 22.0,
		"the object visual stays smaller than its gray inventory slot"
	)
	check(
		rarity_mark.anchor_left == 1.0
		and rarity_mark.anchor_right == 1.0
		and rarity_mark.offset_bottom == 14.0
		and rarity_mark.mark_color == Color(0.12, 0.12, 0.12, 1.0),
		"equipment rarity uses the black compact top-right marker"
	)
	check(
		count_visual.get_theme_color("font_color") == Color(0.12, 0.12, 0.12, 1.0),
		"slot quantities use black text in the bottom-right corner"
	)
	drag_preview.queue_free()
	room.player.add_memory_pearls(5)
	room.player.artifact_rewards.grant_artifact(&"artifact_placeholder")
	room.player.equipment_inventory.try_identify(room.player.artifact_rewards, room.player)
	room.player.equipment_inventory.resonance_capacity = room.player.equipment_inventory.get_current_resonance()
	var blocked_item := room.player.equipment_inventory.bag[0]
	room.artifact_inventory._drop_on_equipment(Vector2.ZERO, {"source": &"bag", "index": 0, "item": blocked_item}, &"armor")
	check("Résonance insuffisante" in room.artifact_inventory.details_label.text, "a rejected equip clearly reports insufficient Resonance")
	room.artifact_inventory.close_inventory()
	room.queue_free()
	await process_frame
	if failures.is_empty():
		print("CHANTIER 010 EQUIPMENT AND VILLAGE SERVICES FOUNDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 010 FAILED: ", failures.size(), " failure(s)")
		quit(1)
