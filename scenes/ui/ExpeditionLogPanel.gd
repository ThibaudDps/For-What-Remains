class_name ExpeditionLogPanel
extends CanvasLayer

const UI_BUTTON_STYLES = preload("res://scripts/shared/UiButtonStyles.gd")
const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")

@onready var dimmer: Control = $Dimmer
@onready var shared_layout: Control = $Dimmer/SharedLayout

var objective_button: Button
var journey_button: Button
var close_button: Button
var content_label: RichTextLabel
var log_panel: Control

var expedition_state: ExpeditionState
var _is_hub := false
var _showing_objective := true


func _ready() -> void:
	dimmer.hide()
	dimmer.gui_input.connect(_on_dimmer_gui_input)
	bind_layout()


func bind_layout() -> void:
	log_panel = shared_layout.find_child("Panel", true, false) as Control
	objective_button = shared_layout.find_child("ObjectiveButton", true, false) as Button
	journey_button = shared_layout.find_child("JourneyButton", true, false) as Button
	close_button = shared_layout.find_child("CloseButton", true, false) as Button
	content_label = shared_layout.find_child("ContentLabel", true, false) as RichTextLabel
	for button in [objective_button, journey_button, close_button]:
		UI_BUTTON_STYLES.apply(button)
	if not objective_button.pressed.is_connected(show_objective):
		objective_button.pressed.connect(show_objective)
	if not journey_button.pressed.is_connected(show_journey):
		journey_button.pressed.connect(show_journey)
	if not close_button.pressed.is_connected(close_log):
		close_button.pressed.connect(close_log)


func _on_dimmer_gui_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_outside(event, dimmer, log_panel, close_log)


func _unhandled_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_interact(event, dimmer, get_viewport(), close_log)
	if dimmer.visible and event.is_action_pressed("toggle_log"):
		close_log()
		get_viewport().set_input_as_handled()


func open_log(is_hub: bool, state: ExpeditionState) -> void:
	if MODAL_INPUT.has_open_modal(dimmer):
		return
	_is_hub = is_hub
	expedition_state = state
	_showing_objective = true
	dimmer.show()
	get_tree().paused = true
	refresh_content()
	MODAL_INPUT.focus_first(log_panel)


func close_log() -> void:
	dimmer.hide()
	get_tree().paused = false


func show_objective() -> void:
	_showing_objective = true
	refresh_content()


func show_journey() -> void:
	_showing_objective = false
	refresh_content()


func refresh_content() -> void:
	if expedition_state == null:
		return
	objective_button.disabled = false
	journey_button.disabled = false
	set_tab_visual(objective_button, _showing_objective)
	set_tab_visual(journey_button, not _showing_objective)
	content_label.text = get_objective_text() if _showing_objective else get_journey_text()


func set_tab_visual(button: Button, is_active: bool) -> void:
	UI_BUTTON_STYLES.apply_tab_state(button, is_active)


func get_objective_text() -> String:
	if _is_hub:
		return "[b]OBJECTIF ACTUEL[/b]\n\n[b]Préparer l’expédition[/b]\n[i]Consultez votre Sac, puis lancez une nouvelle exploration.[/i]"
	return "[b]OBJECTIF ACTUEL[/b]\n\n[b]Nettoyer la zone[/b]\nEnnemis éliminés : %d/%d\n\n[i]Une zone nettoyée permet de conserver les Artéfacts lors de l’extraction.[/i]" % [expedition_state.enemy_defeat_count, expedition_state.required_enemy_defeats]


func get_journey_text() -> String:
	if not _is_hub:
		var request := expedition_state.get_current_zone_request()
		return "[b]EXPÉDITION EN COURS[/b]\n\n[i]Région[/i] : %s\n[i]Strate[/i] : %d\n[i]Zone[/i] : %02d\n[i]Statut[/i] : En exploration\n[i]Durée[/i] : %s\n[i]Ennemis vaincus[/i] : %d" % [request.region_name.capitalize(), request.strate, request.zone_index, expedition_state.format_duration(expedition_state.elapsed_seconds), expedition_state.enemy_defeat_count]
	if not expedition_state.last_run_available:
		return "[b]DERNIÈRE EXPÉDITION[/b]\n\n[i]Aucune expédition terminée.[/i]"
	var status := "Extraction sécurisée" if expedition_state.last_run_was_safe else "Extraction anticipée"
	return "[b]DERNIÈRE EXPÉDITION[/b]\n\n[i]Région[/i] : %s\n[i]Strate[/i] : %d\n[i]Zone[/i] : %02d\n[i]Statut[/i] : %s\n[i]Durée[/i] : %s\n[i]Ennemis vaincus[/i] : %d\n[i]Perles récupérées[/i] : %d\n[i]Artéfacts conservés[/i] : %d" % [expedition_state.last_run_region_name.capitalize(), expedition_state.last_run_strate, expedition_state.last_run_zone_index, status, expedition_state.format_duration(expedition_state.last_run_duration_seconds), expedition_state.last_run_enemy_defeats, expedition_state.last_run_pearls_gained, expedition_state.last_run_artifacts_kept]
