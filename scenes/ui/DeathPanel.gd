class_name DeathPanel
extends CanvasLayer

const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")

signal screen_obscured
signal message_presented

@export_range(0.1, 3.0, 0.05) var fade_duration := 2

@onready var dimmer: Control = $Dimmer
@onready var message_panel: Control = $Dimmer/SharedLayout/MessagePanel
@onready var white_fade: ColorRect = $WhiteFade
@onready var return_button: Button = $Dimmer/SharedLayout/MessagePanel/Padding/Layout/ReturnButton

var _sequence_running := false


func _ready() -> void:
	dimmer.hide()
	white_fade.hide()
	white_fade.modulate.a = 0.0
	return_button.pressed.connect(_on_return_button_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if dimmer.visible and MODAL_INPUT.is_escape_press(event):
		_on_return_button_pressed()
		get_viewport().set_input_as_handled()


func open() -> void:
	if _sequence_running:
		return
	_sequence_running = true
	dimmer.show()
	message_panel.show()
	white_fade.modulate.a = 0.0
	white_fade.hide()
	return_button.disabled = false
	message_presented.emit()
	MODAL_INPUT.defer_navigation_focus(return_button)


func _on_return_button_pressed() -> void:
	if not _sequence_running:
		return
	return_button.disabled = true
	message_panel.hide()
	white_fade.show()
	var tween := create_tween()
	tween.tween_property(white_fade, "modulate:a", 1.0, fade_duration)
	await tween.finished
	screen_obscured.emit()


func reveal_hub() -> void:
	var tween := create_tween()
	tween.tween_property(white_fade, "modulate:a", 0.0, fade_duration)
	await tween.finished
	white_fade.hide()
	dimmer.hide()
	return_button.disabled = false
	_sequence_running = false
