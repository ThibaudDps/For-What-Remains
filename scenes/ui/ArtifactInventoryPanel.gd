class_name ArtifactInventoryPanel
extends CanvasLayer

const UI_BUTTON_STYLES = preload("res://scripts/shared/UiButtonStyles.gd")
const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")
const SLOT_ITEM_PRESENTER = preload("res://scripts/ui/SlotItemPresenter.gd")
const CONTROLLER_DRAG_META := &"artifact_inventory_controller_drag"

@onready var dimmer: Control = $Dimmer
@onready var responsive_root: ResponsiveUiRoot = $Dimmer/ResponsiveRoot

var bag_slots: Array[Button] = []
var inventory_panel: Control
var inventory_window: Control
var slots: GridContainer
var equipment_slots: GridContainer
var equipment_title: Label
var resonance_capacity_label: Label
var bonus_label: RichTextLabel
var bonus_text: RichTextLabel
var details_label: RichTextLabel
var pearl_count_label: Label
var close_button: Button

var rewards: ArtifactRewardTracker
var equipment_inventory: EquipmentInventory
var player: Player
var interaction_enabled := true
var selected_artifact_id: StringName = &""
var selected_artifact_index := -1
var selected_equipment_index := -1
var selected_equipped_slot: StringName = &""
var feedback_message := ""
var equipment_slot_nodes: Dictionary = {}


func _ready() -> void:
	dimmer.hide()
	dimmer.gui_input.connect(_on_dimmer_gui_input)
	responsive_root.layout_changed.connect(_on_layout_changed)
	bind_layout()
	call_deferred("bind_to_rewards")


func bind_layout() -> void:
	inventory_panel = dimmer
	inventory_window = responsive_root.get_active_node(&"InventoryPanel") as Control
	slots = responsive_root.get_active_node(&"Slots") as GridContainer
	equipment_slots = responsive_root.get_active_node(&"EquipmentSlots") as GridContainer
	equipment_title = responsive_root.get_active_node(&"EquipmentTitle") as Label
	resonance_capacity_label = responsive_root.get_active_node(&"ResonanceCapacity") as Label
	bonus_label = responsive_root.get_active_node(&"BonusLabel") as RichTextLabel
	bonus_text = responsive_root.get_active_node(&"Bonustext") as RichTextLabel
	details_label = responsive_root.get_active_node(&"DetailsLabel") as RichTextLabel
	pearl_count_label = responsive_root.get_active_node(&"PearlCount") as Label
	close_button = responsive_root.get_active_node(&"CloseButton") as Button
	bag_slots.clear()
	for child in slots.get_children():
		if child is Button:
			var slot := child as Button
			bag_slots.append(slot)
			ensure_slot_item(slot)
	UI_BUTTON_STYLES.apply(close_button)
	if not close_button.pressed.is_connected(close_inventory):
		close_button.pressed.connect(close_inventory)
	for slot in bag_slots:
		if not slot.pressed.is_connected(_on_slot_pressed.bind(slot)):
			slot.pressed.connect(_on_slot_pressed.bind(slot))
		if not slot.focus_entered.is_connected(_on_bag_slot_focused.bind(slot)):
			slot.focus_entered.connect(_on_bag_slot_focused.bind(slot))
		if not slot.gui_input.is_connected(_on_bag_slot_gui_input.bind(slot)):
			slot.gui_input.connect(_on_bag_slot_gui_input.bind(slot))
		slot.set_drag_forwarding(
			_get_bag_drag_data.bind(slot),
			_can_drop_on_bag.bind(slot),
			_drop_on_bag.bind(slot)
		)
	bind_equipment_slots()


func bind_equipment_slots() -> void:
	equipment_slot_nodes = {
		&"main_hand": responsive_root.get_active_node(&"WeaponSlot1"),
		&"off_hand": responsive_root.get_active_node(&"WeaponSlot2"),
		&"armor": responsive_root.get_active_node(&"ArmorSlot"),
		&"relic_left": responsive_root.get_active_node(&"RelicSlot1"),
		&"relic_right": responsive_root.get_active_node(&"RelicSlot2"),
		&"echo": responsive_root.get_active_node(&"EquipmentSlot3"),
	}
	for slot_id in equipment_slot_nodes:
		var slot := equipment_slot_nodes[slot_id] as ColorRect
		ensure_equipment_slot_item(slot)
		var focus_button := _ensure_equipment_focus_button(slot, slot_id)
		slot.set_drag_forwarding(
			_get_equipped_drag_data.bind(slot_id),
			_can_drop_on_equipment.bind(slot_id),
			_drop_on_equipment.bind(slot_id)
		)
		var selection_action := _on_equipped_slot_input.bind(slot_id) as Callable
		if not slot.gui_input.is_connected(selection_action):
			slot.gui_input.connect(selection_action)
		if not focus_button.pressed.is_connected(_on_equipped_slot_pressed.bind(slot_id)):
			focus_button.pressed.connect(_on_equipped_slot_pressed.bind(slot_id))
		if not focus_button.focus_entered.is_connected(_on_equipped_slot_focused.bind(slot_id)):
			focus_button.focus_entered.connect(_on_equipped_slot_focused.bind(slot_id))
		if not focus_button.gui_input.is_connected(_on_equipped_focus_gui_input.bind(slot_id)):
			focus_button.gui_input.connect(_on_equipped_focus_gui_input.bind(slot_id))


func _ensure_equipment_focus_button(slot: ColorRect, slot_id: StringName) -> Button:
	var existing := slot.get_node_or_null("FocusButton") as Button
	if existing != null:
		return existing
	var button := Button.new()
	button.name = "FocusButton"
	button.tooltip_text = get_slot_name(slot_id)
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.layout_mode = 1
	button.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	var focus_style := StyleBoxFlat.new()
	focus_style.bg_color = Color(0.82, 0.82, 0.82, 0.62)
	focus_style.border_color = Color(0.08, 0.08, 0.08, 1.0)
	focus_style.border_width_left = 3
	focus_style.border_width_top = 3
	focus_style.border_width_right = 3
	focus_style.border_width_bottom = 3
	button.add_theme_stylebox_override("focus", focus_style)
	slot.add_child(button)
	return button


func _on_layout_changed(_is_mobile: bool, _design_size: Vector2) -> void:
	bind_layout()
	refresh_inventory()


func _on_dimmer_gui_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_outside(event, dimmer, inventory_window, close_inventory)


func get_primary_press_position(event: InputEvent) -> Variant:
	return MODAL_INPUT.primary_press_position(event)


func _unhandled_input(event: InputEvent) -> void:
	if MODAL_INPUT.dismiss_from_interact(event, dimmer, get_viewport(), close_inventory):
		return
	if interaction_enabled and event.is_action_pressed("toggle_inventory"):
		toggle_inventory()
		get_viewport().set_input_as_handled()


func bind_to_rewards() -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	player = get_parent().get_node_or_null("Player") as Player
	if player == null:
		return
	rewards = player.get_node_or_null("ArtifactRewards") as ArtifactRewardTracker
	equipment_inventory = player.equipment_inventory
	if rewards == null or equipment_inventory == null:
		return
	rewards.artifacts_changed.connect(on_artifacts_changed)
	player.memory_pearl_count_changed.connect(on_memory_pearl_count_changed)
	equipment_inventory.inventory_changed.connect(_on_equipment_inventory_changed)
	equipment_inventory.loadout_changed.connect(_on_loadout_changed)
	refresh_inventory()


func on_artifacts_changed(_total_count: int) -> void:
	refresh_inventory()


func on_memory_pearl_count_changed(current_count: int) -> void:
	pearl_count_label.text = format_pearl_total(current_count)


func refresh_inventory() -> void:
	if rewards == null or player == null or equipment_inventory == null:
		return
	pearl_count_label.text = format_pearl_total(player.memory_pearl_count)
	var artifacts := rewards.get_artifacts()
	if artifacts.is_empty():
		selected_artifact_index = -1
		selected_artifact_id = &""
	if selected_equipment_index >= equipment_inventory.bag.size():
		selected_equipment_index = -1
	if not selected_equipped_slot.is_empty() and equipment_inventory.get_equipped(selected_equipped_slot) == null:
		selected_equipped_slot = &""
	for index in bag_slots.size():
		var slot := bag_slots[index]
		slot.set_meta("bag_slot_index", index)
		var artifact_slot_count := 1 if not artifacts.is_empty() else 0
		if index == 0 and artifact_slot_count == 1:
			set_artifact_slot(slot, artifacts[0], artifacts.size())
		elif index - artifact_slot_count < equipment_inventory.bag.size():
			set_equipment_bag_slot(slot, index - artifact_slot_count)
		else:
			set_empty_slot(slot)
	refresh_equipment_slots()
	refresh_bonuses()
	refresh_details()


func set_empty_slot(slot: Button) -> void:
	# Un slot vide reste survolable et disponible comme cible de drag-and-drop.
	# Son absence de métadonnées garantit qu'un clic simple ne déclenche rien.
	slot.disabled = false
	slot.button_pressed = false
	slot.text = ""
	slot.tooltip_text = ""
	slot.set_meta("artifact_id", &"")
	slot.set_meta("artifact_index", -1)
	slot.set_meta("equipment_index", -1)
	SLOT_ITEM_PRESENTER.clear(get_slot_item(slot))


func set_artifact_slot(slot: Button, artifact: UnidentifiedArtifact, artifact_count: int) -> void:
	slot.disabled = false
	slot.button_pressed = selected_artifact_index >= 0
	slot.text = ""
	slot.tooltip_text = "Artéfact non identifié"
	slot.set_meta("artifact_id", artifact.artifact_id)
	slot.set_meta("artifact_index", 0)
	slot.set_meta("equipment_index", -1)
	SLOT_ITEM_PRESENTER.show_unidentified(get_slot_item(slot), str(artifact_count))


func set_equipment_bag_slot(slot: Button, equipment_index: int) -> void:
	var item := equipment_inventory.bag[equipment_index]
	slot.disabled = false
	slot.button_pressed = equipment_index == selected_equipment_index and selected_artifact_id.is_empty()
	slot.text = ""
	slot.tooltip_text = item.display_name
	slot.set_meta("artifact_id", &"")
	slot.set_meta("artifact_index", -1)
	slot.set_meta("equipment_index", equipment_index)
	SLOT_ITEM_PRESENTER.show_equipment(get_slot_item(slot), item)


func ensure_slot_item(slot: Button) -> void:
	if slot.get_node_or_null("ItemVisual") == null:
		slot.add_child(SLOT_ITEM_PRESENTER.create_visual())


func get_slot_item(slot: Button) -> Control:
	return slot.get_node("ItemVisual") as Control


func _get_bag_drag_data(_position: Vector2, slot: Button) -> Variant:
	var equipment_index := int(slot.get_meta("equipment_index", -1))
	if equipment_index < 0 or equipment_index >= equipment_inventory.bag.size():
		return null
	var item := equipment_inventory.bag[equipment_index]
	slot.set_drag_preview(_make_drag_preview(item))
	return {"source": &"bag", "index": equipment_index, "item": item}


func _can_drop_on_bag(_position: Vector2, data: Variant, _slot: Button) -> bool:
	if data is not Dictionary or not data.has("source"):
		return false
	return StringName(data["source"]) in [&"bag", &"equipped"]


func _drop_on_bag(_position: Vector2, data: Variant, slot: Button) -> void:
	var source := StringName(data["source"])
	if source == &"equipped":
		equipment_inventory.try_unequip(StringName(data["slot"]))
	elif source == &"bag":
		var artifact_slots := 1 if rewards.get_artifact_count() > 0 else 0
		var target_index := maxi(0, int(slot.get_meta("bag_slot_index", artifact_slots)) - artifact_slots)
		equipment_inventory.try_move_bag_item(int(data["index"]), target_index)


func _get_equipped_drag_data(_position: Vector2, slot_id: StringName) -> Variant:
	var item := equipment_inventory.get_equipped(slot_id)
	if item == null:
		return null
	(equipment_slot_nodes[slot_id] as Control).set_drag_preview(_make_drag_preview(item))
	return {"source": &"equipped", "slot": slot_id, "item": item}


func _can_drop_on_equipment(_position: Vector2, data: Variant, slot_id: StringName) -> bool:
	if data is not Dictionary or not data.has("source") or not data.has("item"):
		return false
	var item := data["item"] as EquipmentDefinition
	# Laisser tomber sur tout emplacement permet au modèle d’équipement de
	# vérifier compatibilité et Résonance, puis d’en expliquer le refus.
	return item != null


func _drop_on_equipment(_position: Vector2, data: Variant, slot_id: StringName) -> void:
	var source := StringName(data["source"])
	if source == &"bag":
		equipment_inventory.try_equip_from_bag(int(data["index"]), slot_id)
	elif source == &"equipped":
		equipment_inventory.try_move_equipped(StringName(data["slot"]), slot_id)


func _make_drag_preview(item: EquipmentDefinition) -> Control:
	return SLOT_ITEM_PRESENTER.create_equipment_preview(item)


func _on_slot_pressed(slot: Button) -> void:
	feedback_message = ""
	selected_equipped_slot = &""
	var artifact_id := slot.get_meta("artifact_id", &"") as StringName
	if not artifact_id.is_empty():
		select_artifact_at(int(slot.get_meta("artifact_index", -1)))
		return
	var equipment_index := int(slot.get_meta("equipment_index", -1))
	if equipment_index < 0:
		return
	if selected_equipment_index == equipment_index and selected_artifact_id.is_empty():
		equipment_inventory.try_equip_from_bag(equipment_index)
	else:
		selected_artifact_id = &""
		selected_equipment_index = equipment_index
		refresh_inventory()


func _on_bag_slot_focused(slot: Button) -> void:
	if equipment_inventory == null or rewards == null:
		return
	feedback_message = ""
	selected_equipped_slot = &""
	var artifact_id := slot.get_meta("artifact_id", &"") as StringName
	if not artifact_id.is_empty():
		select_artifact_at(int(slot.get_meta("artifact_index", -1)))
		return
	var equipment_index := int(slot.get_meta("equipment_index", -1))
	if equipment_index < 0:
		selected_artifact_id = &""
		selected_artifact_index = -1
		selected_equipment_index = -1
		refresh_details()
		return
	selected_artifact_id = &""
	selected_artifact_index = -1
	selected_equipment_index = equipment_index
	refresh_details()


func select_artifact(artifact_id: StringName) -> void:
	var artifacts := rewards.get_artifacts()
	for index in artifacts.size():
		if artifacts[index].artifact_id == artifact_id:
			select_artifact_at(index)
			return


func select_artifact_at(artifact_index: int) -> void:
	var artifact := rewards.get_artifact_at(artifact_index)
	if artifact == null:
		return
	feedback_message = ""
	selected_artifact_id = artifact.artifact_id
	selected_artifact_index = artifact_index
	selected_equipment_index = -1
	selected_equipped_slot = &""
	for slot in bag_slots:
		slot.button_pressed = int(slot.get_meta("artifact_index", -1)) >= 0
	refresh_details()


func refresh_details() -> void:
	if not feedback_message.is_empty():
		details_label.text = "[b]%s[/b]" % feedback_message
		return
	if not selected_equipped_slot.is_empty():
		var equipped_item := equipment_inventory.get_equipped(selected_equipped_slot)
		if equipped_item != null:
			details_label.text = "[b]%s[/b] · %s [img=14x14]res://assets/ui/equipped_tshirt.svg[/img]\n[i]%s[/i]\n%s · Résonance %d\nÉquipé : %s" % [
				equipped_item.display_name, equipped_item.get_rarity_name(), equipped_item.description, equipped_item.get_bonus_text(),
				equipped_item.resonance_cost, get_slot_name(selected_equipped_slot),
			]
			return
	if selected_equipment_index >= 0 and selected_equipment_index < equipment_inventory.bag.size():
		var item := equipment_inventory.bag[selected_equipment_index]
		details_label.text = "[b]%s[/b] · %s\n[i]%s[/i]\n%s · Résonance %d\nCliquez à nouveau pour équiper." % [
			item.display_name, item.get_rarity_name(), item.description, item.get_bonus_text(), item.resonance_cost,
		]
		return
	var artifact := rewards.get_artifact_at(selected_artifact_index)
	if artifact == null:
		details_label.text = "[i]Sélectionnez un objet pour consulter ses informations.[/i]"
		return
	details_label.text = (
		"[b]Artéfact non identifié[/b]\n"
		+ "[i]Rendez-vous chez l’Archiviste.[/i]"
	)


func format_pearl_total(total: int) -> String:
	return str(total)


func ensure_equipment_slot_item(slot: ColorRect) -> void:
	if slot.get_node_or_null("ItemVisual") == null:
		slot.add_child(SLOT_ITEM_PRESENTER.create_visual())


func refresh_equipment_slots() -> void:
	for slot_id in equipment_slot_nodes:
		var slot := equipment_slot_nodes[slot_id] as ColorRect
		var item_visual := slot.get_node("ItemVisual") as Control
		var item := equipment_inventory.get_equipped(slot_id)
		item_visual.visible = item != null
		slot.tooltip_text = item.display_name if item != null else get_slot_name(slot_id)
		if item != null:
			SLOT_ITEM_PRESENTER.show_equipment(item_visual, item)


func refresh_bonuses() -> void:
	var bonuses := equipment_inventory.get_total_bonuses()
	if resonance_capacity_label != null:
		resonance_capacity_label.text = "Rés %d/%d" % [
			equipment_inventory.get_current_resonance(), equipment_inventory.resonance_capacity,
		]
	var title := "[b]BONUS D’ÉQUIPEMENT[/b]"
	var details := "[i]Pas de bonus actif[/i]"
	if bonuses != Vector3i.ZERO:
		details = "Puissance +%d · Vitalité +%d · Hâte +%d" % [bonuses.x, bonuses.y, bonuses.z]
	if bonus_label != null:
		bonus_label.text = title if bonus_text != null else "%s\n%s" % [title, details]
	if bonus_text == null:
		return
	if bonuses == Vector3i.ZERO:
		bonus_text.text = details
	else:
		bonus_text.text = details


func get_slot_name(slot_id: StringName) -> String:
	var names := {
		&"main_hand": "Main principale",
		&"off_hand": "Main secondaire",
		&"armor": "Armure",
		&"relic_left": "Relique gauche",
		&"relic_right": "Relique droite",
		&"echo": "Écho",
	}
	return names.get(slot_id, "Emplacement")


func _on_equipped_slot_input(event: InputEvent, slot_id: StringName) -> void:
	if get_primary_press_position(event) == null or equipment_inventory.get_equipped(slot_id) == null:
		return
	feedback_message = ""
	selected_artifact_id = &""
	selected_equipment_index = -1
	selected_equipped_slot = slot_id
	refresh_details()


func _on_equipped_slot_pressed(slot_id: StringName) -> void:
	var item := equipment_inventory.get_equipped(slot_id)
	if item == null:
		return
	feedback_message = ""
	if selected_equipped_slot == slot_id:
		equipment_inventory.try_unequip(slot_id)
		return
	selected_artifact_id = &""
	selected_artifact_index = -1
	selected_equipment_index = -1
	selected_equipped_slot = slot_id
	refresh_details()


func _on_equipped_slot_focused(slot_id: StringName) -> void:
	if equipment_inventory == null or equipment_inventory.get_equipped(slot_id) == null:
		return
	feedback_message = ""
	selected_artifact_id = &""
	selected_artifact_index = -1
	selected_equipment_index = -1
	selected_equipped_slot = slot_id
	refresh_details()


func _on_bag_slot_gui_input(event: InputEvent, slot: Button) -> void:
	var slot_index := int(slot.get_meta("equipment_index", -1))
	_handle_controller_drag(
		event,
		{"source": &"bag", "index": slot_index, "visual": get_slot_item(slot)},
		{"target": &"bag", "index": slot_index}
	)


func _on_equipped_focus_gui_input(event: InputEvent, slot_id: StringName) -> void:
	var slot := equipment_slot_nodes[slot_id] as Control
	_handle_controller_drag(
		event,
		{"source": &"equipped", "slot": slot_id, "visual": slot.get_node("ItemVisual") as Control},
		{"target": &"equipped", "slot": slot_id}
	)


func _handle_controller_drag(event: InputEvent, source: Dictionary, target: Dictionary) -> void:
	if equipment_inventory == null or not event is InputEventJoypadButton:
		return
	var controller_event := event as InputEventJoypadButton
	if controller_event.button_index != JOY_BUTTON_B:
		return
	var tree := get_tree()
	if controller_event.pressed:
		if source["source"] == &"bag" and int(source["index"]) < 0:
			return
		if source["source"] == &"equipped" and equipment_inventory.get_equipped(source["slot"] as StringName) == null:
			return
		tree.set_meta(CONTROLLER_DRAG_META, source)
		_set_controller_drag_source_visual(source, true)
		return
	if not tree.has_meta(CONTROLLER_DRAG_META):
		return
	var drag_source := tree.get_meta(CONTROLLER_DRAG_META) as Dictionary
	tree.remove_meta(CONTROLLER_DRAG_META)
	_set_controller_drag_source_visual(drag_source, false)
	if drag_source == source:
		return
	_apply_controller_drop(drag_source, target)
	get_viewport().set_input_as_handled()


func _set_controller_drag_source_visual(source: Dictionary, is_dragged: bool) -> void:
	var visual := source.get("visual") as Control
	if visual != null and is_instance_valid(visual):
		visual.visible = not is_dragged


func _apply_controller_drop(source: Dictionary, target: Dictionary) -> void:
	var source_kind := source["source"] as StringName
	var target_kind := target["target"] as StringName
	if source_kind == &"bag" and target_kind == &"equipped":
		equipment_inventory.try_equip_from_bag(int(source["index"]), target["slot"] as StringName)
	elif source_kind == &"equipped" and target_kind == &"bag":
		equipment_inventory.try_unequip(source["slot"] as StringName)
	elif source_kind == &"equipped" and target_kind == &"equipped":
		equipment_inventory.try_move_equipped(source["slot"] as StringName, target["slot"] as StringName)
	elif source_kind == &"bag" and target_kind == &"bag" and int(target["index"]) >= 0:
		equipment_inventory.try_move_bag_item(int(source["index"]), int(target["index"]))


func _on_equipment_inventory_changed(message: String) -> void:
	if message.begins_with("Résonance insuffisante") or message in [
		"Emplacement incompatible",
		"Les équipements ne peuvent pas être échangés",
	]:
		feedback_message = message
	else:
		feedback_message = ""
		selected_equipment_index = -1
	refresh_inventory()


func _on_loadout_changed() -> void:
	refresh_inventory()


func toggle_inventory() -> void:
	if not interaction_enabled:
		return
	if dimmer.visible:
		close_inventory()
	elif not MODAL_INPUT.has_open_modal(dimmer):
		open_inventory()


func open_inventory() -> void:
	if not interaction_enabled or MODAL_INPUT.has_open_modal(dimmer):
		return
	refresh_inventory()
	dimmer.show()
	get_tree().paused = true
	_focus_first_inventory_slot()


func _focus_first_inventory_slot() -> void:
	for slot in bag_slots:
		if slot.visible and not slot.disabled:
			slot.focus_mode = Control.FOCUS_ALL
			MODAL_INPUT.defer_navigation_focus(slot)
			return
	MODAL_INPUT.focus_first(inventory_window)


func close_inventory() -> void:
	dimmer.hide()
	if get_tree().paused:
		get_tree().paused = false


func set_interaction_enabled(is_enabled: bool) -> void:
	interaction_enabled = is_enabled
	if not interaction_enabled:
		close_inventory()
