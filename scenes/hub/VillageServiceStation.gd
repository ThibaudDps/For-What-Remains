class_name VillageServiceStation
extends Area2D

signal service_requested(service_kind: ServiceKind)

enum ServiceKind { ARCHIVIST, CHEST, RELIQUARY }

@export var service_kind := ServiceKind.ARCHIVIST
@export var display_name := "ARCHIVISTE"
@export var station_color := Color(0.2, 0.2, 0.2, 1.0)

@onready var visual: Polygon2D = $Visual
@onready var title: Label = $Title
@onready var prompt: Label = $Prompt

var player_nearby := false
var nearby_player: Player


func _ready() -> void:
	visual.color = station_color
	title.text = display_name
	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	input_event.connect(_on_input_event)


func _unhandled_input(event: InputEvent) -> void:
	if player_nearby and event.is_action_pressed("interact"):
		request_service()
		get_viewport().set_input_as_handled()


func request_service() -> void:
	if player_nearby:
		prompt.hide()
		service_requested.emit(service_kind)


func set_station_enabled(is_enabled: bool) -> void:
	visible = is_enabled
	monitoring = is_enabled
	input_pickable = is_enabled
	if not is_enabled:
		player_nearby = false
		_reset_prompt()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player_nearby = true
		nearby_player = body as Player
		prompt.reparent(nearby_player)
		prompt.position = Vector2(-70.0, 26.0)
		prompt.show()


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player_nearby = false
		_reset_prompt()


func _reset_prompt() -> void:
	prompt.hide()
	if prompt.get_parent() != self:
		prompt.reparent(self)
	prompt.position = Vector2(-70.0, 30.0)
	nearby_player = null


func _on_input_event(_viewport: Node, event: InputEvent, _shape_index: int) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			request_service()
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		request_service()
