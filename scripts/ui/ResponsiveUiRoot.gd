class_name ResponsiveUiRoot
extends Control

## Choisit une maquette complète. Il ne redimensionne aucun élément interne.
signal layout_changed(is_mobile: bool, design_size: Vector2)

const DESKTOP_REFERENCE := Vector2(960.0, 540.0)
const MOBILE_REFERENCE := Vector2(540.0, 960.0)

@export var desktop_layout_path: NodePath = ^"DesktopLayout"
@export var mobile_layout_path: NodePath = ^"MobileLayout"
@export var fill_available_frame := false
@export_range(0.5, 2.0, 0.01) var layout_scale := 1.0

@onready var desktop_layout: Control = get_node(desktop_layout_path) as Control
@onready var mobile_layout: Control = get_node(mobile_layout_path) as Control

var is_mobile := false
var active_layout: Control


func _ready() -> void:
	var viewport := get_viewport()
	if not viewport.size_changed.is_connected(refresh_layout):
		viewport.size_changed.connect(refresh_layout)
	refresh_layout()


func refresh_layout() -> void:
	var frame_size := get_viewport_rect().size
	var physical_size := frame_size
	if get_viewport() is Window:
		physical_size = Vector2((get_viewport() as Window).size)
	if physical_size.x <= 0.0 or physical_size.y <= 0.0:
		return

	is_mobile = GameResolutionScaler.is_portrait_size(Vector2i(physical_size))
	active_layout = mobile_layout if is_mobile else desktop_layout
	desktop_layout.visible = not is_mobile
	mobile_layout.visible = is_mobile

	# Le HUD permanent peut couvrir le cadre logique étendu, alors que les
	# panneaux et modales conservent leur maquette fixe centrée.
	var reference := MOBILE_REFERENCE if is_mobile else DESKTOP_REFERENCE
	active_layout.size = reference if not fill_available_frame else frame_size
	active_layout.pivot_offset = active_layout.size * 0.5
	active_layout.scale = Vector2.ONE * layout_scale
	if fill_available_frame:
		active_layout.position = Vector2.ZERO
	else:
		active_layout.position = (frame_size - reference) * 0.5
	layout_changed.emit(is_mobile, reference)


func get_active_layout() -> Control:
	return active_layout


func get_active_node(node_name: StringName) -> Node:
	if active_layout == null:
		return null
	return active_layout.find_child(String(node_name), true, false)
