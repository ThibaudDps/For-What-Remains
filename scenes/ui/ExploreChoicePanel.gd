class_name ExploreChoicePanel
extends CanvasLayer

const UI_BUTTON_STYLES = preload("res://scripts/shared/UiButtonStyles.gd")
const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")

signal exploration_confirmed

@onready var dimmer: Control = $Dimmer
@onready var shared_layout: Control = $Dimmer/SharedLayout

var cancel_button: Button
var explore_button: Button
var choice_panel: Control


func _ready() -> void:
	dimmer.hide()
	dimmer.gui_input.connect(_on_dimmer_gui_input)
	bind_layout()


func bind_layout() -> void:
	choice_panel = shared_layout.find_child("ChoicePanel", true, false) as Control
	cancel_button = shared_layout.find_child("CancelButton", true, false) as Button
	explore_button = shared_layout.find_child("ExploreButton", true, false) as Button
	for button in [cancel_button, explore_button]:
		UI_BUTTON_STYLES.apply(button)
	if not cancel_button.pressed.is_connected(cancel_departure):
		cancel_button.pressed.connect(cancel_departure)
	if not explore_button.pressed.is_connected(confirm_departure):
		explore_button.pressed.connect(confirm_departure)


func _on_dimmer_gui_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_outside(event, dimmer, choice_panel, cancel_departure)


func _unhandled_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_interact(event, dimmer, get_viewport(), cancel_departure)
	if dimmer.visible and event.is_action_pressed("explore"):
		cancel_departure()
		get_viewport().set_input_as_handled()


func open_confirmation() -> void:
	if MODAL_INPUT.has_open_modal(dimmer):
		return
	dimmer.show()
	get_tree().paused = true
	MODAL_INPUT.focus_first(choice_panel)


func cancel_departure() -> void:
	dimmer.hide()
	get_tree().paused = false


func confirm_departure() -> void:
	dimmer.hide()
	get_tree().paused = false
	exploration_confirmed.emit()
