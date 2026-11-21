class_name ModalInput
extends RefCounted

## Comportements d’entrée communs aux fenêtres modales.
## La mise en page et la décision de fermeture restent dans chaque scène.


static func primary_press_position(event: InputEvent) -> Variant:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			return mouse_event.global_position
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		return (event as InputEventScreenTouch).position
	return null


static func primary_release_position(event: InputEvent) -> Variant:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if not mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			return mouse_event.global_position
	elif event is InputEventScreenTouch and not (event as InputEventScreenTouch).pressed:
		return (event as InputEventScreenTouch).position
	return null


static func dismiss_from_outside(
	event: InputEvent,
	dimmer: Control,
	panel: Control,
	close_action: Callable
) -> bool:
	# Keep the blocker visible for the complete pointer gesture. Hiding it on the
	# press lets the matching release reach gameplay and reopen the service below.
	var release_position: Variant = primary_release_position(event)
	if release_position == null or panel.get_global_rect().has_point(release_position):
		return false
	dimmer.accept_event()
	close_action.call()
	return true


static func dismiss_from_interact(
	event: InputEvent,
	dimmer: Control,
	viewport: Viewport,
	close_action: Callable
) -> bool:
	if not dimmer.visible or (
		not event.is_action_pressed("ui_cancel")
		and not event.is_action_pressed("interact")
		and not is_escape_press(event)
	):
		return false
	close_action.call()
	viewport.set_input_as_handled()
	return true


static func has_open_modal(excluded_dimmer: Control = null) -> bool:
	var scene_tree := Engine.get_main_loop() as SceneTree
	if scene_tree == null:
		return false
	for layer in scene_tree.root.find_children("*", "CanvasLayer", true, false):
		var dimmer := layer.get_node_or_null("Dimmer") as Control
		if dimmer != null and dimmer != excluded_dimmer and dimmer.is_visible_in_tree():
			return true
		if layer is TitleScreen:
			var background := layer.get_node_or_null("Background") as Control
			if background != null and background.is_visible_in_tree():
				return true
	return false


static func is_escape_press(event: InputEvent) -> bool:
	return event is InputEventKey and (event as InputEventKey).pressed and ((event as InputEventKey).physical_keycode == KEY_ESCAPE or (event as InputEventKey).keycode == KEY_ESCAPE)


static func focus_first(panel: Control) -> void:
	if panel == null:
		return
	for node in panel.find_children("*", "Button", true, false):
		var button := node as Button
		# `visible` seul ignore l'état de ses parents : une page cachée peut
		# sinon voler le premier focus d'une frame ouverte.
		if button.is_visible_in_tree() and not button.disabled and button.focus_mode != Control.FOCUS_NONE:
			button.focus_mode = Control.FOCUS_ALL
			defer_navigation_focus(button)
			return


static func defer_navigation_focus(control: Control) -> void:
	if control == null:
		return
	var controller_input := control.get_node_or_null("/root/ControllerInput")
	if controller_input != null and controller_input.has_method("register_navigation_entry"):
		controller_input.call("register_navigation_entry", control)
	else:
		# Les scènes de test isolées n'instancient pas forcément les autoloads.
		control.call_deferred("grab_focus")
