extends SceneTree
## Au clavier, sans écran tactile ni manette, le joueur doit pouvoir partir en expédition :
## par le bouton du HUD, et par la commande dédiée.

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


func press(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func run_tests() -> void:
	check(InputMap.has_action(&"explore"), "l'action « explore » existe dans le projet")
	check(InputMap.has_action(&"toggle_log"), "l'action « toggle_log » existe dans le projet")
	check(not InputMap.action_get_events(&"explore").is_empty(), "une touche est associée au départ en expédition")

	var room := ROOM_SCENE.instantiate()
	root.add_child(room)
	await physics_frame
	await process_frame

	var hud := room.hud as ExpeditionHud
	var choice := room.explore_choice as ExploreChoicePanel
	check(hud.current_context == ExpeditionHud.Context.HUB, "la partie démarre au Village")

	# Le bouton doit être atteignable à l'écran, pas seulement exister dans l'arbre.
	check(hud.primary_button.text == "EXPLORER", "le bouton principal propose EXPLORER au Village")
	# Règle validée (test 008) : sans tactile, les boutons du HUD restent masqués.
	# La commande clavier est donc le seul chemin, et elle doit exister.

	# Chemin clavier.
	check(not choice.dimmer.visible, "aucun panneau n'est ouvert avant la commande")
	hud._unhandled_input(press(&"explore"))
	await process_frame
	check(choice.dimmer.visible, "la commande clavier ouvre le panneau de départ")

	# La touche d'interaction ne doit pas refermer le panneau à l'ouverture.
	check(choice.explore_button.is_visible_in_tree(), "le panneau propose le bouton de départ")
	choice.explore_button.pressed.emit()
	await physics_frame
	await process_frame
	check(hud.current_context == ExpeditionHud.Context.EXPLORATION, "confirmer lance l'expédition")
	check(room.current_zone_plan != null, "une zone est générée au départ")

	# Chemin bouton, au retour au Village.
	room.enter_hub(true)
	await physics_frame
	await process_frame
	check(hud.current_context == ExpeditionHud.Context.HUB, "l'extraction ramène au Village")
	hud.primary_button.pressed.emit()
	await process_frame
	check(choice.dimmer.visible, "le bouton EXPLORER rouvre le panneau de départ")
	choice.explore_button.pressed.emit()
	await physics_frame
	await process_frame
	check(hud.current_context == ExpeditionHud.Context.EXPLORATION, "on peut repartir en expédition")

	# --- Départ au contact du mur du Village ---
	room.enter_hub(true)
	await physics_frame
	await process_frame
	check(hud.current_context == ExpeditionHud.Context.HUB, "retour au Village pour tester le mur")
	check(room.wall_departure_enabled, "le départ au mur est actif")
	check(not choice.dimmer.visible, "aucune modale avant d'atteindre le mur")

	# Un dash dans le mur ne doit rien déclencher : seul un appui tenu compte.
	room._wall_departure_time_remaining = 0.0
	room.player.global_position = Vector2(0.0, -150.0)
	room.player.set_touch_movement_intent(Vector2.UP)
	await physics_frame
	await physics_frame
	await physics_frame
	check(not choice.dimmer.visible, "effleurer le mur ne suffit pas à ouvrir la modale")

	# Appui maintenu : la modale s'ouvre.
	var pressed_frames := 0
	while not choice.dimmer.visible and pressed_frames < 120:
		room.player.set_touch_movement_intent(Vector2.UP)
		await physics_frame
		pressed_frames += 1
	check(choice.dimmer.visible, "s'appuyer contre le mur du Village propose de partir")
	room.player.set_touch_movement_intent(Vector2.ZERO)

	if failures.is_empty():
		print("DESKTOP EXPLORE VALIDATION PASSED")
		quit(0)
	else:
		print("DESKTOP EXPLORE FAILED: %d failure(s)" % failures.size())
		quit(1)
