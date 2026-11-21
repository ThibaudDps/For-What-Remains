class_name ExitChoicePanel
extends CanvasLayer

const UI_BUTTON_STYLES = preload("res://scripts/shared/UiButtonStyles.gd")
const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")

signal extraction_completed(was_safe: bool)
signal continue_requested

@onready var dimmer: Control = $Dimmer
@onready var shared_layout: Control = $Dimmer/SharedLayout

var title_label: Label
var description_label: Label
var extract_button: Button
var cancel_button: Button
var choice_panel: Control

var expedition_state: ExpeditionState
var artifact_rewards: ArtifactRewardTracker
var last_extraction_was_safe := false
var _zone_complete_choice := false


func _ready() -> void:
	dimmer.hide()
	dimmer.gui_input.connect(_on_dimmer_gui_input)
	bind_layout()


func bind_layout() -> void:
	choice_panel = shared_layout.find_child("ChoicePanel", true, false) as Control
	title_label = shared_layout.find_child("Title", true, false) as Label
	description_label = shared_layout.find_child("Description", true, false) as Label
	extract_button = shared_layout.find_child("ExtractButton", true, false) as Button
	cancel_button = shared_layout.find_child("CancelButton", true, false) as Button
	for button in [extract_button, cancel_button]:
		UI_BUTTON_STYLES.apply(button)
		button.focus_mode = Control.FOCUS_ALL
	if not extract_button.pressed.is_connected(confirm_extraction):
		extract_button.pressed.connect(confirm_extraction)
	if not cancel_button.pressed.is_connected(_on_left_pressed):
		cancel_button.pressed.connect(_on_left_pressed)


func _on_dimmer_gui_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_outside(event, dimmer, choice_panel, cancel_extraction)


func _unhandled_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_interact(event, dimmer, get_viewport(), cancel_extraction)


func open_extraction(state: ExpeditionState, rewards: ArtifactRewardTracker) -> void:
	if MODAL_INPUT.has_open_modal(dimmer):
		return
	expedition_state = state
	artifact_rewards = rewards
	_zone_complete_choice = false
	refresh_copy()
	dimmer.show()
	get_tree().paused = true
	MODAL_INPUT.focus_first(choice_panel)


func open_zone_complete(state: ExpeditionState, rewards: ArtifactRewardTracker) -> void:
	if MODAL_INPUT.has_open_modal(dimmer):
		return
	expedition_state = state
	artifact_rewards = rewards
	_zone_complete_choice = true
	title_label.text = "ZONE TERMINÉE"
	description_label.text = "La zone est nettoyée.\nContinuer l'expédition ou rentrer au Village ?"
	cancel_button.text = "CONTINUER"
	extract_button.text = "RENTRER"
	dimmer.modulate.a = 0.0
	dimmer.show()
	get_tree().paused = true
	var fade := create_tween()
	fade.tween_property(dimmer, "modulate:a", 1.0, 0.25)
	MODAL_INPUT.defer_navigation_focus(cancel_button)


func refresh_copy() -> void:
	cancel_button.text = "ANNULER"
	extract_button.text = "EXTRAIRE"
	var is_safe := expedition_state != null and expedition_state.is_zone_cleared()
	title_label.text = "EXTRAIRE MAINTENANT ?"
	if is_safe:
		description_label.text = "Zone nettoyée.\nVous pouvez partir en toute sécurité."
	else:
		description_label.text = "Quittez la zone maintenant vous fera perdre\nles artefacts obtenus au cours de cette exploration."


func cancel_extraction() -> void:
	dimmer.hide()
	get_tree().paused = false


func _on_left_pressed() -> void:
	if _zone_complete_choice:
		dimmer.hide()
		get_tree().paused = false
		continue_requested.emit()
	else:
		cancel_extraction()


func confirm_extraction() -> void:
	if expedition_state == null or artifact_rewards == null:
		return
	last_extraction_was_safe = true if _zone_complete_choice else expedition_state.is_zone_cleared()
	if not last_extraction_was_safe:
		artifact_rewards.clear_artifacts()
	dimmer.hide()
	get_tree().paused = false
	extraction_completed.emit(last_extraction_was_safe)
