class_name GameResolutionScaler
extends Node

signal orientation_changed(is_portrait: bool, reference_size: Vector2i)

const PORTRAIT_REFERENCE := Vector2i(540, 960)
const LANDSCAPE_REFERENCE := Vector2i(960, 540)

var current_orientation := -1


func _ready() -> void:
	var window := get_window()
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	if not window.size_changed.is_connected(update_resolution):
		window.size_changed.connect(update_resolution)
	if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR)
		if not DisplayServer.orientation_changed.is_connected(_on_device_orientation_changed):
			DisplayServer.orientation_changed.connect(_on_device_orientation_changed)
	update_resolution()


func _exit_tree() -> void:
	if DisplayServer.orientation_changed.is_connected(_on_device_orientation_changed):
		DisplayServer.orientation_changed.disconnect(_on_device_orientation_changed)


func update_resolution() -> void:
	var window := get_window()
	var portrait := is_portrait_size(window.size)
	var next_orientation := DisplayServer.SCREEN_PORTRAIT if portrait else DisplayServer.SCREEN_LANDSCAPE
	var next_reference := get_reference_for_size(window.size)
	if window.content_scale_size != next_reference:
		window.content_scale_size = next_reference
	if current_orientation != next_orientation:
		current_orientation = next_orientation
		orientation_changed.emit(portrait, next_reference)


func is_portrait() -> bool:
	return current_orientation == DisplayServer.SCREEN_PORTRAIT


static func is_portrait_size(frame_size: Vector2i) -> bool:
	return frame_size.y >= frame_size.x


static func get_reference_for_size(frame_size: Vector2i) -> Vector2i:
	return PORTRAIT_REFERENCE if is_portrait_size(frame_size) else LANDSCAPE_REFERENCE


func _on_device_orientation_changed(_orientation: int) -> void:
	# Android et iOS peuvent signaler la rotation avant d’avoir redimensionné
	# leur fenêtre. La lecture différée garantit que le ratio est déjà à jour.
	update_resolution.call_deferred()
