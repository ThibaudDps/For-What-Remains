extends SceneTree

const PLAYER_SCENE := preload("res://scenes/player/Player.tscn")
const PAUSE_SCENE := preload("res://scenes/ui/PauseMenu.tscn")
const SAVE_INDICATOR_SCENE := preload("res://scenes/ui/SaveIndicator.tscn")
const MAIN_SCENE := preload("res://scenes/main/Main.tscn")

var failures: Array[String] = []
var _pause_save_requested := false


func _initialize() -> void:
	call_deferred("run_tests")


func check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures.append(message)
		push_error("FAIL: " + message)


func run_tests() -> void:
	var save_game := SaveGame.new()
	save_game.save_path = "user://fwr_save_test_v1.json"
	save_game.erase_save()
	root.add_child(save_game)

	var player := PLAYER_SCENE.instantiate() as Player
	root.add_child(player)
	await process_frame
	player.add_memory_pearls(100)
	player.artifact_rewards.grant_artifact(&"artifact_placeholder", EquipmentDefinition.Rarity.UNCOMMON, 2)
	player.artifact_rewards.grant_artifact(&"artifact_placeholder", EquipmentDefinition.Rarity.RARE, 3)
	player.artifact_rewards.grant_artifact(&"artifact_placeholder", EquipmentDefinition.Rarity.ANCIENT, 4)
	check(player.equipment_inventory.try_identify(player.artifact_rewards, player), "a persistent equipment item can be prepared before saving")
	player.equipment_inventory.resonance_capacity = 4
	check(player.equipment_inventory.try_equip_from_bag(0, &"main_hand"), "equipped gear is available before saving")
	check(player.equipment_inventory.try_identify(player.artifact_rewards, player), "a chest item can be prepared before saving")
	check(player.equipment_inventory.try_store(0), "the Chest item is stored before saving")
	check(
		save_game.save_player(player, true) and FileAccess.file_exists(save_game.save_path),
		"manual saving writes the versioned save file"
	)

	var restored_player := PLAYER_SCENE.instantiate() as Player
	root.add_child(restored_player)
	await process_frame
	check(save_game.load_player(restored_player), "a valid versioned save file loads")
	check(restored_player.memory_pearl_count == player.memory_pearl_count, "Memory Pearls persist")
	check(restored_player.equipment_inventory.get_equipped(&"main_hand") != null, "equipped gear persists")
	check(restored_player.equipment_inventory.chest.size() == 1, "Chest contents persist")
	check(restored_player.equipment_inventory.resonance_capacity == 4, "Resonance capacity persists")
	check(restored_player.artifact_rewards.get_artifact_count() == 1, "safe carried Artifacts persist at the Village")
	check(restored_player.artifact_rewards.get_artifact_at(0).rarity == EquipmentDefinition.Rarity.ANCIENT, "hidden Artifact rarity persists")

	player.expedition_state.start_expedition(player.memory_pearl_count)
	player.artifact_rewards.grant_artifact(&"artifact_placeholder", EquipmentDefinition.Rarity.ETHEREAL, 6)
	check(save_game.save_player(player), "automatic saving can write during an expedition")
	var expedition_restore := PLAYER_SCENE.instantiate() as Player
	root.add_child(expedition_restore)
	await process_frame
	check(save_game.load_player(expedition_restore), "the expedition-time save still loads")
	check(expedition_restore.artifact_rewards.get_artifact_count() == 0, "transported expedition Artifacts are excluded from durable saves")

	var pause_menu := PAUSE_SCENE.instantiate() as PauseMenu
	root.add_child(pause_menu)
	await process_frame
	_pause_save_requested = false
	pause_menu.save_requested.connect(_on_pause_save_requested)
	pause_menu.request_save()
	check(
		_pause_save_requested and not pause_menu.dimmer.visible,
		"Pause exposes a manual save action"
	)

	var indicator := SAVE_INDICATOR_SCENE.instantiate() as SaveIndicator
	root.add_child(indicator)
	await process_frame
	indicator.show_save(false)
	check(indicator.label.visible and indicator.label.text == "SAUVEGARDE...", "automatic save feedback is visible at the top-left indicator")
	indicator.show_save(true)
	check(indicator.label.text == "SAUVEGARDE MANUELLE", "manual save feedback is distinct")

	await check_pause_button_saves_through_main()

	paused = false
	save_game.erase_save()
	player.queue_free()
	restored_player.queue_free()
	expedition_restore.queue_free()
	pause_menu.queue_free()
	indicator.queue_free()
	save_game.queue_free()
	await process_frame
	if failures.is_empty():
		print("CHANTIER 013 SAVE SYSTEM VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 013 FAILED: ", failures.size(), " failure(s)")
		quit(1)


func _on_pause_save_requested() -> void:
	_pause_save_requested = true


func check_pause_button_saves_through_main() -> void:
	var main := MAIN_SCENE.instantiate()
	var main_save := main.get_node("SaveGame") as SaveGame
	main_save.save_path = "user://fwr_pause_button_save_test.json"
	main_save.erase_save()
	root.add_child(main)
	await process_frame
	var title_screen := main.get_node("TitleScreen") as TitleScreen
	title_screen.close()
	var room := main.get_node("World/TestRoom") as TestRoom
	var main_indicator := main.get_node("SaveIndicator") as SaveIndicator
	room.pause_menu.open_pause()
	room.pause_menu.save_button.pressed.emit()
	check(
		FileAccess.file_exists(main_save.save_path) and main_indicator.label.text == "SAUVEGARDE MANUELLE",
		"tapping Save in Pause writes the main save and shows its confirmation"
	)
	room.pause_menu.close_pause()
	main_save.erase_save()
	main.queue_free()
	await process_frame
