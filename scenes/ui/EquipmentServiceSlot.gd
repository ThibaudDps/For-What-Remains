class_name EquipmentServiceSlot
extends Button

const SLOT_ITEM_PRESENTER = preload("res://scripts/ui/SlotItemPresenter.gd")
const CONTROLLER_DRAG_META := &"equipment_service_controller_drag"
const DOUBLE_ACCEPT_WINDOW_MS := 350

signal drop_received(source_context: StringName, source_index: int, target_context: StringName, target_index: int)
signal artifact_drop_received(source_context: StringName, source_index: int, target_context: StringName)
signal item_selected(item: EquipmentDefinition)
signal artifact_selected(artifact: UnidentifiedArtifact)
signal quick_transfer_requested(source_context: StringName, source_index: int)

var context: StringName = &""
var slot_index := -1
var item: EquipmentDefinition
var artifact: UnidentifiedArtifact
var _last_controller_accept_ms := -DOUBLE_ACCEPT_WINDOW_MS

@onready var item_visual: Control = $ItemVisual
@onready var count_label: Label = $ItemVisual/Count


func _ready() -> void:
	count_label.text = ""
	pressed.connect(_on_pressed)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_clear_controller_drag_preview)


func configure(new_context: StringName, new_index: int, new_item: EquipmentDefinition) -> void:
	context = new_context
	slot_index = new_index
	item = new_item
	artifact = null
	item_visual.visible = item != null
	count_label.text = ""
	tooltip_text = item.display_name if item != null else ""
	if item != null:
		SLOT_ITEM_PRESENTER.show_equipment(item_visual, item)
	else:
		SLOT_ITEM_PRESENTER.clear(item_visual)


func configure_artifact(
	new_context: StringName,
	new_index: int,
	new_artifact: UnidentifiedArtifact
) -> void:
	context = new_context
	slot_index = new_index
	item = null
	artifact = new_artifact
	item_visual.visible = artifact != null
	tooltip_text = "Artéfact non identifié" if artifact != null else ""
	if artifact != null:
		SLOT_ITEM_PRESENTER.show_unidentified(item_visual)
	else:
		SLOT_ITEM_PRESENTER.clear(item_visual)


func configure_artifact_stack(
	new_context: StringName,
	new_artifact: UnidentifiedArtifact,
	count: int
) -> void:
	configure_artifact(new_context, 0, new_artifact)
	count_label.text = str(count) if count > 0 else ""


func _get_drag_data(_position: Vector2) -> Variant:
	if context == &"identification" or (item == null and artifact == null):
		return null
	if artifact != null:
		var preview := SLOT_ITEM_PRESENTER.create_unidentified_preview()
		set_drag_preview(preview)
		return {"context": context, "index": slot_index, "artifact": artifact}
	var preview := SLOT_ITEM_PRESENTER.create_equipment_preview(item)
	set_drag_preview(preview)
	return {"context": context, "index": slot_index, "item": item}


func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("context") and data.has("index") and StringName(data["context"]) != context


func _drop_data(_position: Vector2, data: Variant) -> void:
	if data.has("artifact"):
		artifact_drop_received.emit(StringName(data["context"]), int(data["index"]), context)
	else:
		drop_received.emit(StringName(data["context"]), int(data["index"]), context, slot_index)


func _on_pressed() -> void:
	if item != null:
		item_selected.emit(item)
	elif artifact != null:
		artifact_selected.emit(artifact)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B:
		_handle_controller_validation(event as InputEventJoypadButton)
		return
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.double_click
		and item != null
	):
		quick_transfer_requested.emit(context, slot_index)
		accept_event()


func _handle_controller_validation(event: InputEventJoypadButton) -> void:
	var tree := get_tree()
	if event.pressed:
		if item != null or artifact != null:
			var now := Time.get_ticks_msec()
			if now - _last_controller_accept_ms <= DOUBLE_ACCEPT_WINDOW_MS:
				var drag_source := tree.get_meta(CONTROLLER_DRAG_META) as EquipmentServiceSlot
				if drag_source != null and is_instance_valid(drag_source):
					drag_source._set_controller_drag_source_visual(false)
				tree.remove_meta(CONTROLLER_DRAG_META)
				quick_transfer_requested.emit(context, slot_index)
				_last_controller_accept_ms = -DOUBLE_ACCEPT_WINDOW_MS
				accept_event()
				return
			_last_controller_accept_ms = now
			tree.set_meta(CONTROLLER_DRAG_META, self)
			_set_controller_drag_source_visual(true)
		return

	if not tree.has_meta(CONTROLLER_DRAG_META):
		return
	var source := tree.get_meta(CONTROLLER_DRAG_META) as EquipmentServiceSlot
	tree.remove_meta(CONTROLLER_DRAG_META)
	if source != null and is_instance_valid(source):
		source._set_controller_drag_source_visual(false)
	_clear_controller_drag_preview()
	if source == null or not is_instance_valid(source) or source == self:
		return
	if source.artifact != null:
		artifact_drop_received.emit(source.context, source.slot_index, context)
	else:
		drop_received.emit(source.context, source.slot_index, context, slot_index)
	accept_event()


func _on_focus_entered() -> void:
	if item != null:
		item_selected.emit(item)
	elif artifact != null:
		artifact_selected.emit(artifact)
	var tree := get_tree()
	if not tree.has_meta(CONTROLLER_DRAG_META):
		return
	var source := tree.get_meta(CONTROLLER_DRAG_META) as EquipmentServiceSlot
	if source == null or not is_instance_valid(source) or source == self:
		return
	_show_controller_drag_preview(source)


func _show_controller_drag_preview(source: EquipmentServiceSlot) -> void:
	var preview := get_node_or_null("ControllerDragPreview") as Control
	if preview == null:
		preview = SLOT_ITEM_PRESENTER.create_visual()
		preview.name = "ControllerDragPreview"
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(preview)
	if source.artifact != null:
		SLOT_ITEM_PRESENTER.show_unidentified(preview, source.count_label.text)
	else:
		SLOT_ITEM_PRESENTER.show_equipment(preview, source.item)
	preview.show()


func _clear_controller_drag_preview() -> void:
	var preview := get_node_or_null("ControllerDragPreview") as Control
	if preview != null:
		preview.hide()


func _set_controller_drag_source_visual(is_dragged: bool) -> void:
	item_visual.visible = not is_dragged and (item != null or artifact != null)
