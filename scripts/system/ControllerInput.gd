extends Node

var _navigation_entry: WeakRef
var _navigation_focus_revealed := false
var _dash_suppressed_until_frame := -1

func _ready() -> void:
	# Les menus mettent l'arbre en pause : ce routeur doit néanmoins recevoir
	# la première direction qui révèle et active leur focus manette.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bind_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_bind_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_bind_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_bind_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	_bind_button("dash", JOY_BUTTON_A)
	_bind_button("interact", JOY_BUTTON_B)
	_bind_button("explore", JOY_BUTTON_X)
	_bind_button("toggle_inventory", JOY_BUTTON_Y)
	_bind_button("pause_menu", JOY_BUTTON_START)
	_bind_button("toggle_log", JOY_BUTTON_BACK)
	_bind_axis("super_attack", JOY_AXIS_TRIGGER_RIGHT, 1.0)
	# Est/B confirme l'option ayant le focus. Sud/A est réservé au retour,
	# conformément aux commandes en jeu (Dash / fermer une fenêtre).
	_bind_button("ui_accept", JOY_BUTTON_B)
	_bind_button("ui_cancel", JOY_BUTTON_A)
	_bind_button("ui_left", JOY_BUTTON_DPAD_LEFT)
	_bind_button("ui_right", JOY_BUTTON_DPAD_RIGHT)
	_bind_button("ui_up", JOY_BUTTON_DPAD_UP)
	_bind_button("ui_down", JOY_BUTTON_DPAD_DOWN)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _has_open_modal():
		# Sud/A ferme la frame, mais il est aussi mappé au Dash hors menu. La
		# frame se rouvre avant le prochain _physics_process : on bloque donc
		# cette même pression (et la frame suivante) côté gameplay.
		_dash_suppressed_until_frame = Engine.get_process_frames() + 1
	# Le focus est un repère de navigation manette/clavier. Sur tactile, il
	# ressemble à un état sélectionné parasite après chaque tap : on l'efface
	# après le routage UI, pour tous les boutons et slots sans cas particuliers.
	if event is InputEventScreenTouch:
		# On laisse le bouton traiter l'appui complet. Effacer le focus dès le
		# press peut interrompre son activation dans une modal en pause.
		if not event.pressed:
			call_deferred("_clear_touch_focus")
		return
	if _is_navigation_event(event):
		if _activate_navigation_focus():
			# Cette première direction sert seulement à révéler la cible initiale.
			# Sans consommation, Godot la réutilise aussitôt et saute au bouton
			# suivant (par exemple « Charger » après « Nouvelle partie »).
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	# Certains CanvasLayer modaux consomment les événements directionnels avant
	# leur propagation. Le polling garantit que la première direction révèle
	# tout de même le focus préparé, y compris lorsque l'arbre est en pause.
	if (
		Input.is_action_just_pressed("ui_up")
		or Input.is_action_just_pressed("ui_down")
		or Input.is_action_just_pressed("ui_left")
		or Input.is_action_just_pressed("ui_right")
	):
		_activate_navigation_focus()


func register_navigation_entry(control: Control) -> void:
	if control == null:
		return
	_navigation_entry = weakref(control)
	_navigation_focus_revealed = false
	_clear_touch_focus()


func _is_navigation_event(event: InputEvent) -> bool:
	if event is InputEventJoypadMotion:
		return absf((event as InputEventJoypadMotion).axis_value) >= 0.5
	if event is InputEventJoypadButton:
		var button_event := event as InputEventJoypadButton
		return button_event.pressed and button_event.button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
	return event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")


func _activate_navigation_focus() -> bool:
	if _navigation_focus_revealed or _navigation_entry == null:
		return false
	var entry := _navigation_entry.get_ref() as Control
	if entry != null and entry.is_visible_in_tree() and entry.focus_mode != Control.FOCUS_NONE:
		entry.grab_focus()
		_navigation_focus_revealed = true
		return true
	return false


func _clear_touch_focus() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()


func should_suppress_dash() -> bool:
	return Engine.get_process_frames() <= _dash_suppressed_until_frame


func _has_open_modal() -> bool:
	for layer in get_tree().root.find_children("*", "CanvasLayer", true, false):
		var dimmer := layer.get_node_or_null("Dimmer") as Control
		if dimmer != null and dimmer.is_visible_in_tree():
			return true
	return false


func _bind_button(action: StringName, button: JoyButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)


func _bind_axis(action: StringName, axis: JoyAxis, value: float) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	InputMap.action_add_event(action, event)
