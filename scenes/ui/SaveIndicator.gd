class_name SaveIndicator
extends CanvasLayer

@export_range(0.2, 5.0, 0.1) var display_duration := 1.2

@onready var responsive_root: ResponsiveUiRoot = $ResponsiveRoot

var label: Label
var _message := ""

var _tween: Tween


func _ready() -> void:
	responsive_root.layout_changed.connect(_on_layout_changed)
	bind_layout()


func bind_layout() -> void:
	label = responsive_root.get_active_node(&"Label") as Label
	if label != null:
		label.text = _message
		label.hide()


func _on_layout_changed(_is_mobile: bool, _design_size: Vector2) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	bind_layout()


func show_save(is_manual: bool) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if label == null:
		return
	_message = "SAUVEGARDE MANUELLE" if is_manual else "SAUVEGARDE..."
	label.text = _message
	label.modulate.a = 1.0
	label.show()
	_tween = create_tween()
	_tween.tween_interval(display_duration)
	_tween.tween_property(label, "modulate:a", 0.0, 0.25)
	_tween.tween_callback(label.hide)
