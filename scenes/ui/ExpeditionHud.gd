class_name ExpeditionHud
extends CanvasLayer

const UI_BUTTON_STYLES = preload("res://scripts/shared/UiButtonStyles.gd")
const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")
signal log_requested
signal bag_requested
signal extraction_requested
signal explore_requested
signal continue_requested
signal pause_requested

enum Context { EXPLORATION, HUB }

@onready var responsive_root: ResponsiveUiRoot = $ResponsiveRoot
@onready var location_hide_timer: Timer = $LocationHideTimer

var location_container: Control
var location_label: Label
var zone_label: Label
var log_button: Button
var bag_button: Button
var continue_button: Button
var primary_button: Button
var pause_button: Button
var bottom_actions: Control

var current_context := Context.EXPLORATION
var expedition_state: ExpeditionState
var mobile_controls_visible := false
var _location_fade: Tween


func _ready() -> void:
	responsive_root.layout_changed.connect(_on_layout_changed)
	location_hide_timer.timeout.connect(_on_location_hide_timer_timeout)
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
	bind_layout()
	set_context(current_context)


func bind_layout() -> void:
	location_container = responsive_root.get_active_node(&"Location") as Control
	location_label = responsive_root.get_active_node(&"LocationName") as Label
	zone_label = responsive_root.get_active_node(&"ZoneName") as Label
	log_button = responsive_root.get_active_node(&"LogButton") as Button
	bag_button = responsive_root.get_active_node(&"BagButton") as Button
	continue_button = responsive_root.get_active_node(&"ContinueButton") as Button
	primary_button = responsive_root.get_active_node(&"PrimaryButton") as Button
	pause_button = responsive_root.get_active_node(&"PauseButton") as Button
	bottom_actions = responsive_root.get_active_node(&"BottomActions") as Control
	for button in [log_button, bag_button, continue_button, primary_button]:
		UI_BUTTON_STYLES.apply(button)
		# Un bouton tactile du HUD ne garde pas le focus clavier : Espace (dash) ne doit pas le réactiver.
		button.focus_mode = Control.FOCUS_NONE
	_apply_menu_button_style()
	var log_action := _on_log_pressed as Callable
	var bag_action := _on_bag_pressed as Callable
	if not log_button.pressed.is_connected(log_action):
		log_button.pressed.connect(log_action)
	if not bag_button.pressed.is_connected(bag_action):
		bag_button.pressed.connect(bag_action)
	if not continue_button.pressed.is_connected(_on_continue_pressed):
		continue_button.pressed.connect(_on_continue_pressed)
	if not primary_button.pressed.is_connected(on_primary_pressed):
		primary_button.pressed.connect(on_primary_pressed)
	if not pause_button.pressed.is_connected(_on_pause_pressed):
		pause_button.pressed.connect(_on_pause_pressed)
	refresh_mobile_controls_visibility()


func _apply_menu_button_style() -> void:
	pause_button.flat = true
	pause_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	pause_button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	pause_button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	pause_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	pause_button.add_theme_color_override("font_color", Color.WHITE)
	pause_button.add_theme_color_override("font_hover_color", Color.WHITE)
	pause_button.add_theme_color_override("font_pressed_color", Color.WHITE)
	# Le menu reste discret à la souris, mais est atteignable au D-pad/manette.
	pause_button.focus_mode = Control.FOCUS_ALL


func _on_layout_changed(_is_mobile: bool, _design_size: Vector2) -> void:
	bind_layout()
	set_context(current_context)


func set_mobile_controls_visible(is_visible: bool) -> void:
	mobile_controls_visible = is_visible
	refresh_mobile_controls_visibility()


func refresh_mobile_controls_visibility() -> void:
	# Les actions HUD et le burger sont réservés au tactile. En paysage, une
	# manette (ou le clavier sur desktop, où le tactile est désactivé) laisse une
	# image de jeu propre et utilise uniquement les commandes dédiées.
	var viewport_size := get_viewport().get_visible_rect().size
	var is_landscape := viewport_size.x > viewport_size.y
	var touch_controls_visible := mobile_controls_visible and (
		not is_landscape or Input.get_connected_joypads().is_empty()
	)
	# À la fin d'une zone, les deux choix restent accessibles à toutes les
	# configurations, même si le HUD tactile habituel est masqué en paysage.
	var zone_choice_visible := expedition_state != null and expedition_state.is_zone_cleared()
	var controls_visible := touch_controls_visible or zone_choice_visible
	if bottom_actions != null:
		bottom_actions.visible = controls_visible
	if pause_button != null:
		pause_button.visible = controls_visible


func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	refresh_mobile_controls_visibility()


func bind_expedition_state(state: ExpeditionState) -> void:
	if expedition_state != null and expedition_state.location_changed.is_connected(_on_location_changed):
		expedition_state.location_changed.disconnect(_on_location_changed)
	if expedition_state != null and expedition_state.zone_clearance_changed.is_connected(_on_zone_clearance_changed):
		expedition_state.zone_clearance_changed.disconnect(_on_zone_clearance_changed)
	expedition_state = state
	if expedition_state != null and not expedition_state.location_changed.is_connected(_on_location_changed):
		expedition_state.location_changed.connect(_on_location_changed)
	if expedition_state != null and not expedition_state.zone_clearance_changed.is_connected(_on_zone_clearance_changed):
		expedition_state.zone_clearance_changed.connect(_on_zone_clearance_changed)
	refresh_location()
	refresh_zone_actions()
	if current_context == Context.EXPLORATION:
		show_location_temporarily()


func _on_location_changed(_zone_request: ZoneRequest) -> void:
	refresh_location()
	refresh_zone_actions()
	show_location_temporarily()


func _on_zone_clearance_changed(_is_cleared: bool) -> void:
	refresh_zone_actions()


func set_context(context: Context) -> void:
	current_context = context
	if current_context == Context.HUB:
		location_hide_timer.stop()
		location_container.show()
		location_label.text = "VILLAGE"
		zone_label.text = ""
		zone_label.hide()
		bag_button.show()
		continue_button.hide()
		primary_button.text = "EXPLORER"
	else:
		refresh_location()
		zone_label.show()
		show_location_temporarily()
		bag_button.hide()
		primary_button.text = "EXTRAIRE"
		refresh_zone_actions()


func refresh_location() -> void:
	if expedition_state == null or location_label == null or zone_label == null:
		return
	var request := expedition_state.get_current_zone_request()
	location_label.text = request.region_name
	zone_label.text = request.get_detail()


func refresh_zone_actions() -> void:
	if continue_button == null:
		return
	continue_button.visible = (
		current_context == Context.EXPLORATION
		and expedition_state != null
		and expedition_state.is_zone_cleared()
	)
	refresh_mobile_controls_visibility()
	if continue_button.visible:
		MODAL_INPUT.defer_navigation_focus(continue_button)


func show_location_temporarily() -> void:
	if current_context != Context.EXPLORATION or location_container == null:
		return
	location_container.show()
	location_container.modulate.a = 1.0
	if _location_fade != null:
		_location_fade.kill()
	location_hide_timer.start()


func _on_location_hide_timer_timeout() -> void:
	if current_context == Context.EXPLORATION and location_container != null:
		_location_fade = create_tween()
		_location_fade.tween_property(location_container, "modulate:a", 0.0, 1.2)
		_location_fade.tween_callback(location_container.hide)


func _on_log_pressed() -> void:
	log_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if (
		current_context == Context.HUB
		and event.is_action_pressed("explore")
		and not MODAL_INPUT.has_open_modal()
	):
		explore_requested.emit()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_log") and not MODAL_INPUT.has_open_modal():
		log_requested.emit()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	# Les CanvasLayer ne reçoivent pas le tap au même moment sur toutes les
	# plateformes. On route donc explicitement les boutons HUD avant que le
	# joystick tactile ne puisse transformer le tap en déplacement du joueur.
	if event is not InputEventScreenTouch or not event.pressed or MODAL_INPUT.has_open_modal():
		return
	var tapped_button := _get_tapped_hud_button((event as InputEventScreenTouch).position)
	if tapped_button == null:
		return
	tapped_button.pressed.emit()
	get_viewport().set_input_as_handled()


func _get_tapped_hud_button(position: Vector2) -> Button:
	for button in [pause_button, log_button, bag_button, continue_button, primary_button]:
		if button != null and button.visible and not button.disabled and button.get_global_rect().has_point(position):
			return button
	return null


func _on_bag_pressed() -> void:
	bag_requested.emit()


func _on_continue_pressed() -> void:
	continue_requested.emit()


func _on_pause_pressed() -> void:
	pause_requested.emit()
	get_viewport().set_input_as_handled()


func on_primary_pressed() -> void:
	if current_context == Context.HUB:
		explore_requested.emit()
	else:
		extraction_requested.emit()
