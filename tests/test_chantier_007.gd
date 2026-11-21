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
	var room := ROOM_SCENE.instantiate() as TestRoom
	root.add_child(room)
	await process_frame

	var player := room.player
	var hud := room.hud
	var choice := room.exit_choice
	var explore_choice := room.explore_choice
	var pause_menu := room.pause_menu
	var inventory := room.artifact_inventory
	var expedition_log := room.expedition_log
	room.enemy_spawner.stop_and_clear()
	await process_frame

	check(hud != null and choice != null and explore_choice != null and pause_menu != null, "the HUD, confirmation modals and pause menu load")
	var interface_font := expedition_log.content_label.get_theme_font("normal_font")
	check(interface_font.resource_path.ends_with("Millennium-Regular_0.ttf"), "Millennium is the global interface font")
	var title_label := expedition_log.find_child("Title", true, false) as Label
	var title_font: Font = title_label.get_theme_font("font")
	check(title_font.resource_path.ends_with("Millennium-Bold.ttf"), "titles and subtitles use Millennium Bold")
	check(choice.description_label.get_theme_font("font") != null, "explanations resolve their shared theme font")
	check(expedition_log.dimmer.theme != null and inventory.dimmer.theme != null, "Millennium theme is assigned directly for editor preview")
	var hud_safe_margin := hud.find_child("SafeMargin", true, false) as Control
	check(hud_safe_margin.theme != null, "HUD preview inherits the explicit Millennium theme")
	var pause_default_style := pause_menu.resume_button.get_theme_stylebox("normal") as StyleBoxFlat
	var extraction_default_style := choice.extract_button.get_theme_stylebox("normal") as StyleBoxFlat
	var hover_style := pause_menu.resume_button.get_theme_stylebox("hover") as StyleBoxFlat
	var pressed_style := pause_menu.resume_button.get_theme_stylebox("pressed") as StyleBoxFlat
	check(pause_default_style.bg_color == extraction_default_style.bg_color, "modal action buttons share one default visual state")
	check(hover_style.bg_color.r < pause_default_style.bg_color.r, "modal button hover remains distinct in the validated light-gray palette")
	check(pressed_style.bg_color.r < pause_default_style.bg_color.r and pressed_style.bg_color.r > 0.6, "modal button active state uses the validated medium-light gray")
	check(hud.current_context == ExpeditionHud.Context.HUB, "the game spawns in the hub context")
	check(hud.pause_button != null and hud.pause_button.text == "☰", "the HUD exposes a dedicated pause menu button")
	check(pause_menu.placeholder_label != null, "the pause menu exposes its feedback label")
	check(hud.bag_button.visible and inventory.interaction_enabled, "the bag is immediately available at the hub spawn")
	check(not player.health_bar.visible and not player.expedition_state.expedition_active, "the hub spawn starts outside an expedition")
	var ground_pearls := get_nodes_in_group("memory_pearl_pickups")
	check(ground_pearls.all(func(pickup: MemoryPearlPickup) -> bool: return not pickup.visible and not pickup.monitoring), "the hub spawn disables expedition pickups")
	hud.pause_button.pressed.emit()
	check(paused and pause_menu.dimmer.visible, "the HUD pause button opens a blocking pause menu")
	pause_menu.resume_button.pressed.emit()
	check(not paused and not pause_menu.dimmer.visible, "the HUD pause button does not leave the game paused after resuming")
	hud.primary_button.pressed.emit()
	check(paused and explore_choice.dimmer.visible, "EXPLORER is available from the initial hub")
	explore_choice.explore_button.pressed.emit()
	check(not paused and hud.current_context == ExpeditionHud.Context.EXPLORATION, "confirming departure starts the first expedition")
	check(hud.log_button.text == "JOURNAL" and not hud.bag_button.visible, "exploration shows the Journal button without the Bag button")
	var expected_hud_button_height := 56.0 if hud.responsive_root.is_mobile else 42.0
	check(
		hud.log_button.custom_minimum_size.y >= expected_hud_button_height,
		"in-game action buttons use the expected portrait or landscape target size"
	)
	check(hud.bag_button.focus_mode == Control.FOCUS_NONE, "the BAG button cannot keep keyboard focus and intercept dash Space")
	check(not inventory.interaction_enabled, "the inventory shortcut is disabled during exploration")
	check(hud.primary_button.text == "EXTRAIRE", "exploration exposes the extraction button")
	check(hud.location_label.text == "RUINES DE LA CRYPTE", "the exploration location is readable at top right")

	hud.log_button.pressed.emit()
	check(room.log_placeholder_requests == 1 and expedition_log.dimmer.visible, "JOURNAL opens the expedition log")
	check(paused and "0/3" in expedition_log.content_label.text, "the current objective follows zone progress")
	check(
		expedition_log.log_panel.size == Vector2(340.0, 340.0)
		and not expedition_log.content_label.scroll_active,
		"the Journal uses a compact square frame without forced empty height"
	)
	check(
		expedition_log.objective_button.theme_type_variation == &"ActionButton"
		and expedition_log.journey_button.theme_type_variation == &"ActionButton",
		"Journal actions expose their final shared style in editor preview"
	)
	var objective_style := expedition_log.objective_button.get_theme_stylebox("normal") as StyleBoxFlat
	var journey_style := expedition_log.journey_button.get_theme_stylebox("normal") as StyleBoxFlat
	check(objective_style.bg_color.r < journey_style.bg_color.r, "OBJECTIF is the darker light-gray active tab by default")
	check(journey_style.bg_color.r >= 0.89, "the inactive JOURNAL tab uses the light default gray")
	expedition_log.journey_button.pressed.emit()
	check("EXPÉDITION EN COURS" in expedition_log.content_label.text, "JOURNAL displays the current run during exploration")
	objective_style = expedition_log.objective_button.get_theme_stylebox("normal") as StyleBoxFlat
	journey_style = expedition_log.journey_button.get_theme_stylebox("normal") as StyleBoxFlat
	check(journey_style.bg_color.r < objective_style.bg_color.r, "JOURNAL becomes the darker light-gray active tab when selected")
	check(objective_style.bg_color.r >= 0.89, "OBJECTIF switches back to the light default gray")
	expedition_log.close_button.pressed.emit()
	check(not paused and not expedition_log.dimmer.visible, "the expedition log can be closed")
	inventory.toggle_inventory()
	check(not inventory.inventory_panel.visible, "the inventory cannot open during exploration")

	pause_menu.open_pause()
	check(paused and pause_menu.dimmer.visible, "the Escape-accessible pause menu still opens")
	check(pause_menu.settings_button.text == "RÉGLAGES" and pause_menu.main_menu_button.text == "MENU PRINCIPAL", "pause placeholders are present")
	pause_menu.resume_button.pressed.emit()
	check(not paused and not pause_menu.dimmer.visible, "resume closes pause and restarts the game")

	player.collect_memory_pearls(2)
	player.artifact_rewards.grant_artifact(&"artifact_placeholder")
	hud.primary_button.pressed.emit()
	check(paused and choice.dimmer.visible, "EXTRAIRE opens a blocking confirmation")
	check("fera perdre" in choice.description_label.text and "artefacts" in choice.description_label.text, "early extraction clearly warns about Artifact loss")
	choice.extract_button.pressed.emit()
	check(not paused and not choice.dimmer.visible, "confirming extraction closes the modal")
	check(player.memory_pearl_count == 2, "Pearls survive early extraction")
	check(player.artifact_rewards.get_artifact_count() == 0, "Artifacts are lost when the zone is not cleared")
	check(hud.current_context == ExpeditionHud.Context.HUB and hud.primary_button.text == "EXPLORER", "extraction reaches the hub UI context")
	check(hud.location_label.text == "VILLAGE" and not hud.zone_label.visible, "the village name has no HUB CENTRAL subtitle")
	check(hud.bag_button.visible and inventory.interaction_enabled, "SAC is available only in the village")
	check(not player.health_bar.visible and player.current_health == player.max_health, "health is restored and hidden in the village")
	hud.log_button.pressed.emit()
	expedition_log.journey_button.pressed.emit()
	check("DERNIÈRE EXPÉDITION" in expedition_log.content_label.text, "the village JOURNAL displays the last completed run")
	check("Extraction anticipée" in expedition_log.content_label.text, "the last run records its extraction status")
	expedition_log.close_button.pressed.emit()
	check(not room.loot_indicator.notification.visible, "loot totals no longer remain on the village HUD")
	hud.bag_button.pressed.emit()
	check(inventory.inventory_panel.visible, "SAC opens the village inventory")
	check(inventory.pearl_count_label.text == "2", "the inventory Pearl counter displays only the amount")
	check(inventory.slots.get_child_count() == 18 and inventory.slots.columns == 6, "the bag follows the six-by-three reference grid")
	var secondary_equipment_slots := inventory.find_child("EquipmentSlots2", true, false) as GridContainer
	check(inventory.equipment_slots.get_child_count() + secondary_equipment_slots.get_child_count() == 6, "the equipment area reserves the six Unity prototype slots")
	player.artifact_rewards.grant_artifact(&"artifact_placeholder")
	inventory.select_artifact(&"artifact_placeholder")
	check(
		"Rendez-vous chez l’Archiviste" in inventory.details_label.text,
		"Artifact details direct the player to the Archivist"
	)
	player.artifact_rewards.clear_artifacts()
	check("BONUS D’ÉQUIPEMENT" in inventory.bonus_label.text, "the equipment area keeps cumulative bonus feedback")
	inventory.close_button.pressed.emit()
	check(not paused and not inventory.inventory_panel.visible, "the full inventory window has an explicit close action")
	check(ground_pearls.all(func(pickup: MemoryPearlPickup) -> bool: return not pickup.visible and not pickup.monitoring), "ground Pearls are hidden and disabled in the hub")

	hud.primary_button.pressed.emit()
	check(paused and explore_choice.dimmer.visible, "EXPLORER asks for confirmation before departure")
	explore_choice.cancel_button.pressed.emit()
	check(not paused and hud.current_context == ExpeditionHud.Context.HUB, "cancelling keeps the player in the hub")
	hud.primary_button.pressed.emit()
	explore_choice.explore_button.pressed.emit()
	check(not paused and hud.current_context == ExpeditionHud.Context.EXPLORATION, "confirming starts a fresh exploration context")
	check(not room.loot_indicator.notification.visible, "persistent hub loot totals leave the HUD during exploration")
	var generated_pearls := get_nodes_in_group("memory_pearl_pickups").filter(
		func(pickup: MemoryPearlPickup) -> bool: return pickup.visible and pickup.monitoring
	)
	check(generated_pearls.size() == 5, "the generated expedition exposes only its five planned Pearls")
	for index in player.expedition_state.required_enemy_defeats:
		player.expedition_state.register_enemy_defeat()
	player.artifact_rewards.grant_artifact(&"artifact_placeholder")
	room.enemy_spawner.stop_and_clear()
	hud.primary_button.pressed.emit()
	check("toute sécurité" in choice.description_label.text, "a cleared zone confirms safe extraction")
	choice.extract_button.pressed.emit()
	check(choice.last_extraction_was_safe, "the cleared extraction is recorded as safe")
	check(player.artifact_rewards.get_artifact_count() == 1, "Artifacts survive a cleared-zone extraction")
	check(player.memory_pearl_count == 2, "Pearls also survive safe extraction")

	paused = false
	room.queue_free()
	await process_frame
	if failures.is_empty():
		print("CHANTIER 007 AUTOMATED VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 007 VALIDATION FAILED: ", failures.size(), " failure(s)")
		quit(1)
