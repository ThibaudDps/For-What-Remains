class_name MemoryPearlIndicator
extends CanvasLayer

@export_range(0.1, 5.0, 0.1) var display_duration: float = 1.2
@export_range(0.1, 2.0, 0.1) var fade_duration: float = 0.3

@onready var responsive_root: ResponsiveUiRoot = $ResponsiveRoot

var notification: Control
var pearl_row: Control
var artifact_row: Control
var count_label: Label
var artifact_count_label: Label

var _pearl_fade_tween: Tween
var _artifact_fade_tween: Tween
var _player: Player
var _is_hub_mode := false


func _ready() -> void:
	responsive_root.layout_changed.connect(_on_layout_changed)
	bind_layout()
	call_deferred("bind_to_player")


func bind_layout() -> void:
	notification = responsive_root.get_active_node(&"Notification") as Control
	pearl_row = responsive_root.get_active_node(&"PearlRow") as Control
	artifact_row = responsive_root.get_active_node(&"ArtifactRow") as Control
	count_label = responsive_root.get_active_node(&"Count") as Label
	artifact_count_label = responsive_root.get_active_node(&"ArtifactCount") as Label
	notification.hide()
	pearl_row.hide()
	artifact_row.hide()
	refresh_counts()


func _on_layout_changed(_is_mobile: bool, _design_size: Vector2) -> void:
	kill_fade_tweens()
	bind_layout()


func bind_to_player() -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	_player = get_parent().get_node_or_null("Player") as Player
	if _player == null:
		return
	_player.memory_pearl_count_changed.connect(show_count)
	_player.artifact_rewards.artifacts_changed.connect(show_artifact_count)
	refresh_counts()


func show_count(current_count: int) -> void:
	count_label.text = "%d" % current_count
	if _is_hub_mode:
		return
	show_loot_row(pearl_row, true)


func show_artifact_count(current_count: int) -> void:
	artifact_count_label.text = "%d" % current_count
	if _is_hub_mode:
		return
	show_loot_row(artifact_row, false)


func refresh_counts() -> void:
	if _player == null:
		return
	count_label.text = "%d" % _player.memory_pearl_count
	artifact_count_label.text = "%d" % _player.artifact_rewards.get_artifact_count()


func set_hub_mode(is_hub: bool) -> void:
	_is_hub_mode = is_hub
	refresh_counts()
	kill_fade_tweens()
	pearl_row.hide()
	artifact_row.hide()
	notification.hide()


func show_loot_row(row: Control, is_pearl: bool) -> void:
	if is_pearl:
		if _pearl_fade_tween != null and _pearl_fade_tween.is_valid():
			_pearl_fade_tween.kill()
	else:
		if _artifact_fade_tween != null and _artifact_fade_tween.is_valid():
			_artifact_fade_tween.kill()
	row.modulate = Color.WHITE
	row.show()
	notification.show()
	if _is_hub_mode:
		return
	var tween := create_tween()
	tween.tween_interval(display_duration)
	tween.tween_property(row, "modulate:a", 0.0, fade_duration)
	tween.tween_callback(func() -> void:
		row.hide()
		update_notification_visibility()
	)
	if is_pearl:
		_pearl_fade_tween = tween
	else:
		_artifact_fade_tween = tween


func update_notification_visibility() -> void:
	notification.visible = pearl_row.visible or artifact_row.visible


func kill_fade_tweens() -> void:
	if _pearl_fade_tween != null and _pearl_fade_tween.is_valid():
		_pearl_fade_tween.kill()
	if _artifact_fade_tween != null and _artifact_fade_tween.is_valid():
		_artifact_fade_tween.kill()
