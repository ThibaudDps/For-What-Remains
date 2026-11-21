class_name SaveGame
extends Node

signal saved(is_manual: bool)

const SAVE_VERSION := 1
const DEFAULT_RESONANCE_CAPACITY := 2

@export var save_path := "user://fwr_save_v1.json"


func save_player(player: Player, is_manual := false) -> bool:
	if player == null:
		return false
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_error("Unable to open save file: %s" % save_path)
		return false
	file.store_string(JSON.stringify(_build_save_data(player)))
	file.close()
	saved.emit(is_manual)
	return true


func load_player(player: Player) -> bool:
	if player == null or not FileAccess.file_exists(save_path):
		return false
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return false
	var data := parsed as Dictionary
	if int(data.get("version", -1)) != SAVE_VERSION:
		return false
	_apply_save_data(player, data)
	return true


func erase_save() -> void:
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)


func reset_player_progress(player: Player) -> void:
	if player == null:
		return
	var inventory := player.equipment_inventory
	player.memory_pearl_count = 0
	inventory.bag.clear()
	inventory.chest.clear()
	inventory.artifact_chest.clear()
	inventory.equipped.clear()
	inventory.resonance_capacity = DEFAULT_RESONANCE_CAPACITY
	inventory.identification_count = 0
	player.artifact_rewards.clear_artifacts()
	player.memory_pearl_count_changed.emit(player.memory_pearl_count)
	inventory.loadout_changed.emit()
	inventory.inventory_changed.emit("Nouvelle partie")


func _build_save_data(player: Player) -> Dictionary:
	var inventory := player.equipment_inventory
	var expedition_active := player.expedition_state.expedition_active
	return {
		"version": SAVE_VERSION,
		"memory_pearls": player.memory_pearl_count,
		"bag": _serialize_equipment_list(inventory.bag),
		"chest": _serialize_equipment_list(inventory.chest),
		"equipped": _serialize_equipped(inventory.equipped),
		"artifact_chest": _serialize_artifact_list(inventory.artifact_chest),
		"carried_artifacts": [] if expedition_active else _serialize_artifact_list(player.artifact_rewards.get_artifacts()),
		"resonance_capacity": inventory.resonance_capacity,
		"identification_count": inventory.identification_count,
	}


func _apply_save_data(player: Player, data: Dictionary) -> void:
	var inventory := player.equipment_inventory
	player.memory_pearl_count = maxi(int(data.get("memory_pearls", 0)), 0)
	inventory.bag = _deserialize_equipment_list(data.get("bag", []), inventory.identification_catalog)
	inventory.chest = _deserialize_equipment_list(data.get("chest", []), inventory.identification_catalog)
	inventory.equipped = _deserialize_equipped(data.get("equipped", {}), inventory.identification_catalog)
	inventory.artifact_chest = _deserialize_artifact_list(data.get("artifact_chest", []))
	inventory.resonance_capacity = maxi(int(data.get("resonance_capacity", inventory.resonance_capacity)), 1)
	inventory.identification_count = maxi(int(data.get("identification_count", 0)), 0)
	player.artifact_rewards.clear_artifacts()
	player.artifact_rewards.restore_carried_artifacts(_deserialize_artifact_list(data.get("carried_artifacts", [])))
	player.memory_pearl_count_changed.emit(player.memory_pearl_count)
	inventory.loadout_changed.emit()
	inventory.inventory_changed.emit("Progression restaurée")


func _serialize_equipment_list(items: Array[EquipmentDefinition]) -> Array[Dictionary]:
	var serialized: Array[Dictionary] = []
	for item in items:
		if item != null:
			serialized.append(_serialize_equipment(item))
	return serialized


func _serialize_equipped(equipped: Dictionary) -> Dictionary:
	var serialized := {}
	for slot in EquipmentInventory.SLOT_ORDER:
		var item := equipped.get(slot) as EquipmentDefinition
		if item != null:
			serialized[String(slot)] = _serialize_equipment(item)
	return serialized


func _serialize_equipment(item: EquipmentDefinition) -> Dictionary:
	return {
		"item_id": String(item.item_id),
		"display_name": item.display_name,
		"description": item.description,
		"slot_family": int(item.slot_family),
		"rarity": int(item.rarity),
		"resonance_cost": item.resonance_cost,
		"power": item.power,
		"vitality": item.vitality,
		"haste": item.haste,
		"sell_value": item.sell_value,
	}


func _deserialize_equipment_list(raw_items: Variant, catalog: Array[EquipmentDefinition]) -> Array[EquipmentDefinition]:
	var restored: Array[EquipmentDefinition] = []
	if not raw_items is Array:
		return restored
	for raw_item in raw_items as Array:
		if raw_item is Dictionary:
			var item := _deserialize_equipment(raw_item as Dictionary, catalog)
			if item != null:
				restored.append(item)
	return restored


func _deserialize_equipped(raw_equipped: Variant, catalog: Array[EquipmentDefinition]) -> Dictionary:
	var restored := {}
	if not raw_equipped is Dictionary:
		return restored
	for slot in EquipmentInventory.SLOT_ORDER:
		var raw_item: Variant = (raw_equipped as Dictionary).get(String(slot))
		if raw_item is Dictionary:
			var item := _deserialize_equipment(raw_item as Dictionary, catalog)
			if item != null:
				restored[slot] = item
	return restored


func _deserialize_equipment(data: Dictionary, catalog: Array[EquipmentDefinition]) -> EquipmentDefinition:
	var item_id := StringName(data.get("item_id", ""))
	var source: EquipmentDefinition
	for candidate in catalog:
		if candidate != null and candidate.item_id == item_id:
			source = candidate
			break
	if source == null:
		return null
	var item := source.duplicate(true) as EquipmentDefinition
	item.display_name = String(data.get("display_name", item.display_name))
	item.description = String(data.get("description", item.description))
	item.slot_family = int(data.get("slot_family", item.slot_family)) as EquipmentDefinition.SlotFamily
	item.rarity = int(data.get("rarity", item.rarity)) as EquipmentDefinition.Rarity
	item.resonance_cost = maxi(int(data.get("resonance_cost", item.resonance_cost)), 1)
	item.power = maxi(int(data.get("power", item.power)), 0)
	item.vitality = maxi(int(data.get("vitality", item.vitality)), 0)
	item.haste = maxi(int(data.get("haste", item.haste)), 0)
	item.sell_value = maxi(int(data.get("sell_value", item.sell_value)), 1)
	return item


func _serialize_artifact_list(artifacts: Array[UnidentifiedArtifact]) -> Array[Dictionary]:
	var serialized: Array[Dictionary] = []
	for artifact in artifacts:
		if artifact != null:
			serialized.append({
				"artifact_id": String(artifact.artifact_id),
				"rarity": int(artifact.rarity),
				"source_strate": artifact.source_strate,
			})
	return serialized


func _deserialize_artifact_list(raw_artifacts: Variant) -> Array[UnidentifiedArtifact]:
	var restored: Array[UnidentifiedArtifact] = []
	if not raw_artifacts is Array:
		return restored
	for raw_artifact in raw_artifacts as Array:
		if not raw_artifact is Dictionary:
			continue
		var data := raw_artifact as Dictionary
		var artifact_id := StringName(data.get("artifact_id", ""))
		if artifact_id.is_empty():
			continue
		restored.append(UnidentifiedArtifact.create(
			artifact_id,
			int(data.get("rarity", EquipmentDefinition.Rarity.COMMON)) as EquipmentDefinition.Rarity,
			maxi(int(data.get("source_strate", 1)), 1)
		))
	return restored
