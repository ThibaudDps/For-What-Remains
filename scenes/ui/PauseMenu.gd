class_name PauseMenu
extends CanvasLayer

const UI_BUTTON_STYLES = preload("res://scripts/shared/UiButtonStyles.gd")
const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")

signal main_menu_requested
signal save_requested
signal settings_requested
signal opened

@onready var dimmer: Control = $Dimmer
@onready var shared_layout: Control = $Dimmer/SharedLayout

var resume_button: Button
var save_button: Button
var settings_button: Button
var main_menu_button: Button
var placeholder_label: Label
var menu_panel: Control
var main_menu_confirmation: Control
var confirm_main_menu_button: Button
var cancel_main_menu_button: Button
var _placeholder_text := ""
var _ignore_opening_touch_release := false


func _ready() -> void:
	dimmer.hide()
	dimmer.gui_input.connect(_on_dimmer_gui_input)
	bind_layout()


func bind_layout() -> void:
	menu_panel = shared_layout.find_child("MenuPanel", true, false) as Control
	resume_button = shared_layout.find_child("ResumeButton", true, false) as Button
	save_button = shared_layout.find_child("SaveButton", true, false) as Button
	settings_button = shared_layout.find_child("SettingsButton", true, false) as Button
	main_menu_button = shared_layout.find_child("MainMenuButton", true, false) as Button
	placeholder_label = shared_layout.find_child("Placeholder", true, false) as Label
	main_menu_confirmation = shared_layout.find_child("MainMenuConfirmation", true, false) as Control
	confirm_main_menu_button = shared_layout.find_child("ConfirmMainMenuButton", true, false) as Button
	cancel_main_menu_button = shared_layout.find_child("CancelMainMenuButton", true, false) as Button
	if placeholder_label != null:
		placeholder_label.text = _placeholder_text
	for button in [resume_button, save_button, settings_button, main_menu_button, confirm_main_menu_button, cancel_main_menu_button]:
		UI_BUTTON_STYLES.apply(button)
	if not resume_button.pressed.is_connected(close_pause):
		resume_button.pressed.connect(close_pause)
	if not save_button.pressed.is_connected(request_save):
		save_button.pressed.connect(request_save)
	if not settings_button.pressed.is_connected(show_settings_placeholder):
		settings_button.pressed.connect(show_settings_placeholder)
	if not main_menu_button.pressed.is_connected(open_main_menu_confirmation):
		main_menu_button.pressed.connect(open_main_menu_confirmation)
	if not confirm_main_menu_button.pressed.is_connected(confirm_main_menu):
		confirm_main_menu_button.pressed.connect(confirm_main_menu)
	if not cancel_main_menu_button.pressed.is_connected(cancel_main_menu_confirmation):
		cancel_main_menu_button.pressed.connect(cancel_main_menu_confirmation)


func _on_dimmer_gui_input(event: InputEvent) -> void:
	if _ignore_opening_touch_release and MODAL_INPUT.primary_release_position(event) != null:
		_ignore_opening_touch_release = false
		dimmer.accept_event()
		return
	var active_panel := main_menu_confirmation if main_menu_confirmation.visible else menu_panel
	var close_action := cancel_main_menu_confirmation if main_menu_confirmation.visible else close_pause
	MODAL_INPUT.dismiss_from_outside(event, dimmer, active_panel, close_action)


func _unhandled_input(event: InputEvent) -> void:
	if main_menu_confirmation.visible and (event.is_action_pressed("ui_cancel") or MODAL_INPUT.is_escape_press(event)):
		cancel_main_menu_confirmation()
		get_viewport().set_input_as_handled()
		return
	if MODAL_INPUT.dismiss_from_interact(event, dimmer, get_viewport(), close_pause):
		return
	if event.is_action_pressed("pause_menu"):
		if dimmer.visible:
			close_pause()
			get_viewport().set_input_as_handled()
			return
		if not MODAL_INPUT.has_open_modal(dimmer):
			open_pause()
			get_viewport().set_input_as_handled()


func open_pause() -> void:
	if MODAL_INPUT.has_open_modal(dimmer):
		return
	_placeholder_text = ""
	if placeholder_label != null:
		placeholder_label.text = _placeholder_text
	dimmer.show()
	main_menu_confirmation.hide()
	menu_panel.show()
	opened.emit()
	get_tree().paused = true
	MODAL_INPUT.focus_first(menu_panel)


func open_pause_from_touch() -> void:
	# Le tap qui ouvre le burger se termine après l'apparition du Dimmer.
	# Son relâchement ne doit pas être pris pour un tap extérieur de fermeture.
	_ignore_opening_touch_release = true
	open_pause()


func close_pause() -> void:
	dimmer.hide()
	get_tree().paused = false


func show_settings_placeholder() -> void:
	_placeholder_text = "RÉGLAGES — À VENIR"
	if placeholder_label != null:
		placeholder_label.text = _placeholder_text
	settings_requested.emit()


func request_save() -> void:
	save_requested.emit()
	# L'indicateur de sauvegarde prend le relais dans le HUD ; le joueur revient
	# immédiatement au jeu au lieu de rester sur une pause sans action.
	close_pause()


func show_main_menu_placeholder() -> void:
	open_main_menu_confirmation()


func open_main_menu_confirmation() -> void:
	menu_panel.hide()
	main_menu_confirmation.show()
	MODAL_INPUT.focus_first(main_menu_confirmation)


func cancel_main_menu_confirmation() -> void:
	main_menu_confirmation.hide()
	menu_panel.show()
	MODAL_INPUT.focus_first(menu_panel)


func confirm_main_menu() -> void:
	main_menu_requested.emit()
