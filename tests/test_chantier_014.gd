extends SceneTree

const TITLE_SCREEN_SCENE := preload("res://scenes/ui/TitleScreen.tscn")
const PLAYER_SCENE := preload("res://scenes/player/Player.tscn")

var failures: Array[String] = []
var new_game_requests := 0
var load_game_requests := 0


func _initialize() -> void:
	call_deferred("run_tests")


func check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures.append(message)
		push_error("FAIL: " + message)


func _on_new_game_requested() -> void:
	new_game_requests += 1


func _on_load_game_requested() -> void:
	load_game_requests += 1


func run_tests() -> void:
	var title_screen := TITLE_SCREEN_SCENE.instantiate() as TitleScreen
	root.add_child(title_screen)
	await process_frame
	title_screen.new_game_requested.connect(_on_new_game_requested)
	title_screen.load_game_requested.connect(_on_load_game_requested)
	title_screen.open(false)
	var title := title_screen.find_child("Title", true, false) as Label
	var background := title_screen.find_child("Background", true, false) as ColorRect
	check(title.text == "FOR WHAT\nREMAINS" and title.get_theme_font_size("font_size") >= 60, "the title screen keeps the prototype title at its largest authored size")
	check(background.color.r >= 0.95 and background.color.g >= 0.95 and background.color.b >= 0.95, "the title screen uses an opaque white background")
	check(title_screen.visible and paused, "the title screen blocks the game until a choice is made")
	check(title_screen.load_game_button.disabled, "Load Game is unavailable without a save")
	title_screen.new_game_button.pressed.emit()
	check(new_game_requests == 1, "New Game starts immediately when no save exists")
	title_screen.close()

	title_screen.open(true)
	check(not title_screen.load_game_button.disabled, "Load Game becomes available with a save")
	title_screen.load_game_button.pressed.emit()
	check(load_game_requests == 1, "Load Game forwards its explicit action")
	title_screen.new_game_button.pressed.emit()
	check(title_screen.confirmation_content.visible and not title_screen.main_actions.visible, "New Game asks for confirmation before replacing a save")
	title_screen.cancel_new_game_button.pressed.emit()
	check(title_screen.main_actions.visible and not title_screen.confirmation_content.visible, "the New Game confirmation can be cancelled")
	title_screen.options_button.pressed.emit()
	check(title_screen.options_content.visible and not title_screen.controls_content.visible, "Options opens its dedicated landing page")
	check(
		title_screen.find_child("AudioPlaceholder", true, false).disabled
		and title_screen.find_child("DisplayPlaceholder", true, false).disabled
		and title_screen.find_child("AccessibilityPlaceholder", true, false).disabled,
		"Options keeps future Audio, Display and Accessibility settings as explicit placeholders"
	)
	title_screen.controls_button.pressed.emit()
	var controls := title_screen.find_child("Controls", true, false) as Label
	check(title_screen.controls_content.visible and controls.text.contains("INTERAGIR — E") and controls.text.contains("SAC — TAB"), "Controls is a dedicated page from Options")
	title_screen.controls_back_button.pressed.emit()
	check(title_screen.options_content.visible, "Controls returns to Options")
	title_screen.options_back_button.pressed.emit()
	check(title_screen.main_actions.visible, "Options returns to the main actions")
	title_screen.options_button.pressed.emit()
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	title_screen._unhandled_input(escape)
	check(title_screen.main_actions.visible, "Escape leaves the active Options modal")
	await title_screen.close_with_transition()
	check(not title_screen.visible and not paused, "the white fade reveals the game after closing the title screen")

	var save_game := SaveGame.new()
	save_game.save_path = "user://fwr_title_reset_test.json"
	root.add_child(save_game)
	var player := PLAYER_SCENE.instantiate() as Player
	root.add_child(player)
	await process_frame
	player.add_memory_pearls(8)
	player.artifact_rewards.grant_artifact(&"artifact_placeholder")
	player.equipment_inventory.resonance_capacity = 6
	save_game.reset_player_progress(player)
	check(player.memory_pearl_count == 0 and player.artifact_rewards.get_artifact_count() == 0, "New Game clears durable currency and carried Artifacts")
	check(player.equipment_inventory.resonance_capacity == SaveGame.DEFAULT_RESONANCE_CAPACITY, "New Game restores the initial Resonance capacity")

	paused = false
	title_screen.queue_free()
	player.queue_free()
	save_game.queue_free()
	await process_frame
	if failures.is_empty():
		print("CHANTIER 014 TITLE SCREEN VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 014 FAILED: ", failures.size(), " failure(s)")
		quit(1)
