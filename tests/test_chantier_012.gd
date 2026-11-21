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
	check(is_equal_approx(room.player.death_animation_duration, 0.85), "the player disappearance lasts 0.85 seconds")
	check(is_equal_approx(room.death_popup_delay, 0.55), "the death window waits 0.55 seconds after disappearance")
	room.death_panel.fade_duration = 0.01
	room.player.death_animation_duration = 0.01
	room.death_popup_delay = 0.01
	room.begin_exploration()
	await process_frame
	check(room.player.expedition_state.expedition_active, "an exploration is active before defeat")
	room.player.add_memory_pearls(3)
	room.player.artifact_rewards.grant_artifact(&"artifact_placeholder")
	room.player.take_damage(room.player.max_health)
	check(room.player.is_defeated(), "zero health puts the player in the defeated state")
	await room.death_panel.message_presented
	var death_title := room.death_panel.find_child("Title", true, false) as Label
	var death_description := room.death_panel.find_child("Description", true, false) as Label
	check(room.death_panel.dimmer.visible, "defeat opens a blocking death window")
	check(death_title.text == "VOUS AVEZ SUCCOMBÉ", "the death window has the validated title")
	check(
		death_description.text == "Les Artéfacts que vous portiez\nsont retournés à l’Oubli.",
		"the death window explains the loss with the validated copy"
	)
	check(room.death_panel.return_button.text == "RETOUR AU VILLAGE", "the death window exposes its explicit return action")
	check(room.hud.current_context == ExpeditionHud.Context.EXPLORATION, "death waits for the return action")
	room.death_panel.return_button.pressed.emit()
	await create_timer(0.08).timeout
	check(room.hud.current_context == ExpeditionHud.Context.HUB, "death returns the player to the Village")
	check(not room.player.expedition_state.expedition_active, "death ends the current expedition")
	check(not room.player.expedition_state.last_run_was_safe, "death records an unsafe run result")
	check(room.player.artifact_rewards.get_artifact_count() == 0, "death loses carried Artifacts")
	check(room.player.memory_pearl_count == 3, "death preserves collected Memory Pearls")
	check(room.player.current_health == room.player.max_health and not room.player.is_defeated(), "the player is restored at the Village")
	check(room.death_panel.white_fade.modulate.a < 1.0, "the white transition reveals the Village after the return")

	room.queue_free()
	await process_frame
	if failures.is_empty():
		print("CHANTIER 012 DEATH AND RETURN VALIDATION PASSED")
		quit(0)
	else:
		print("CHANTIER 012 FAILED: ", failures.size(), " failure(s)")
		quit(1)
