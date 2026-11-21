class_name TitleScreen
extends CanvasLayer

const UI_BUTTON_STYLES = preload("res://scripts/shared/UiButtonStyles.gd")
const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")

signal new_game_requested
signal load_game_requested
signal return_to_game_requested

@onready var main_actions: Control = $Background/Content/MainActions
@onready var options_content: Control = $Background/Content/OptionsContent
@onready var controls_content: Control = $Background/Content/ControlsContent
@onready var confirmation_content: Control = $Background/Content/ConfirmationContent
@onready var background: ColorRect = $Background
@onready var white_fade: ColorRect = $WhiteFade
@onready var new_game_button: Button = $Background/Content/MainActions/NewGameButton
@onready var load_game_button: Button = $Background/Content/MainActions/LoadGameButton
@onready var options_button: Button = $Background/Content/MainActions/OptionsButton
@onready var controls_button: Button = $Background/Content/OptionsContent/ControlsButton
@onready var confirm_new_game_button: Button = $Background/Content/ConfirmationContent/ConfirmNewGameButton
@onready var cancel_new_game_button: Button = $Background/Content/ConfirmationContent/CancelNewGameButton
@onready var options_back_button: Button = $Background/Content/OptionsContent/BackButton
@onready var controls_back_button: Button = $Background/Content/ControlsContent/ControlsBackButton

var _has_saved_game := false
var _transition_running := false
var _opened_from_game := false


func _ready() -> void:
	for button in [
		new_game_button,
		load_game_button,
		options_button,
		controls_button,
		confirm_new_game_button,
		cancel_new_game_button,
		options_back_button,
		controls_back_button,
	]:
		UI_BUTTON_STYLES.apply(button)
	new_game_button.pressed.connect(_on_new_game_pressed)
	load_game_button.pressed.connect(load_game_requested.emit)
	options_button.pressed.connect(_open_options)
	controls_button.pressed.connect(_open_controls)
	confirm_new_game_button.pressed.connect(new_game_requested.emit)
	cancel_new_game_button.pressed.connect(_open_main_actions)
	options_back_button.pressed.connect(_return_from_options)
	controls_back_button.pressed.connect(_open_options)
	white_fade.hide()
	white_fade.modulate.a = 0.0
	hide()


func open(has_saved_game: bool) -> void:
	_opened_from_game = false
	_has_saved_game = has_saved_game
	load_game_button.disabled = not has_saved_game
	background.show()
	white_fade.hide()
	white_fade.modulate.a = 0.0
	_open_main_actions()
	show()
	get_tree().paused = true
	MODAL_INPUT.focus_first(main_actions)


func open_options(has_saved_game: bool, opened_from_game := false) -> void:
	_opened_from_game = opened_from_game
	_has_saved_game = has_saved_game
	load_game_button.disabled = not has_saved_game
	background.show()
	white_fade.hide()
	white_fade.modulate.a = 0.0
	_open_options()
	show()
	get_tree().paused = true
	MODAL_INPUT.focus_first(options_content)


func close() -> void:
	hide()
	get_tree().paused = false


func close_with_transition() -> void:
	if _transition_running:
		return
	_transition_running = true
	white_fade.modulate.a = 0.0
	white_fade.show()
	var tween := create_tween()
	tween.tween_property(white_fade, "modulate:a", 1.0, 2)
	await tween.finished
	background.hide()
	tween = create_tween()
	tween.tween_property(white_fade, "modulate:a", 0.0, 2)
	await tween.finished
	white_fade.hide()
	hide()
	get_tree().paused = false
	_transition_running = false


func _on_new_game_pressed() -> void:
	if not _has_saved_game:
		new_game_requested.emit()
		return
	main_actions.hide()
	options_content.hide()
	confirmation_content.show()
	MODAL_INPUT.focus_first(confirmation_content)


func _open_options() -> void:
	main_actions.hide()
	confirmation_content.hide()
	controls_content.hide()
	$Background/Content/Title.hide()
	options_content.show()
	MODAL_INPUT.focus_first(options_content)


func _open_controls() -> void:
	options_content.hide()
	$Background/Content/Title.hide()
	controls_content.show()
	MODAL_INPUT.focus_first(controls_content)


func _open_main_actions() -> void:
	$Background/Content/Title.show()
	main_actions.show()
	options_content.hide()
	controls_content.hide()
	confirmation_content.hide()
	MODAL_INPUT.focus_first(main_actions)


func _return_from_options() -> void:
	if _opened_from_game:
		return_to_game_requested.emit()
		return
	_open_main_actions()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or (not MODAL_INPUT.is_escape_press(event) and not event.is_action_pressed("ui_cancel")):
		return
	if confirmation_content.visible:
		_open_main_actions()
	elif controls_content.visible:
		_open_options()
	elif options_content.visible:
		_return_from_options()
	elif _opened_from_game:
		return_to_game_requested.emit()
	else:
		return
	get_viewport().set_input_as_handled()
