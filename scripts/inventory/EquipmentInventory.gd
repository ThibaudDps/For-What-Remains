class_name EquipmentInventory
extends Node

signal inventory_changed(message: String)
signal loadout_changed

const SLOT_ORDER: Array[StringName] = [
	&"main_hand", &"off_hand", &"armor", &"relic_left", &"relic_right", &"echo",
]

@export_range(1, 30, 1) var bag_capacity := 18
@export_range(1, 30, 1) var chest_capacity := 24
@export_range(1, 120, 1) var resonance_capacity := 2
@export var identification_catalog: Array[EquipmentDefinition] = []
@export var resonance_upgrade_capacities: Array[int] = [4, 8, 14, 24, 40, 60, 80, 100]
@export var resonance_upgrade_costs: Array[int] = [50, 200, 450, 800, 1300, 2000, 3200, 5000]

var bag: Array[EquipmentDefinition] = []
var chest: Array[EquipmentDefinition] = []
var artifact_chest: Array[UnidentifiedArtifact] = []
var equipped: Dictionary = {}
var identification_count := 0


func get_current_resonance() -> int:
	var total := 0
	for slot in SLOT_ORDER:
		var item := get_equipped(slot)
		if item != null:
			total += item.resonance_cost
	return total


func get_equipped(slot: StringName) -> EquipmentDefinition:
	return equipped.get(slot) as EquipmentDefinition


func get_compatible_slots(item: EquipmentDefinition) -> Array[StringName]:
	if item == null:
		return []
	match item.slot_family:
		EquipmentDefinition.SlotFamily.WEAPON:
			return [&"main_hand", &"off_hand"]
		EquipmentDefinition.SlotFamily.ARMOR:
			return [&"armor"]
		EquipmentDefinition.SlotFamily.RELIC:
			return [&"relic_left", &"relic_right"]
		EquipmentDefinition.SlotFamily.ECHO:
			return [&"echo"]
	return []


func try_equip_from_bag(index: int, requested_slot: StringName = &"") -> bool:
	if index < 0 or index >= bag.size():
		return false
	var item := bag[index]
	var compatible := get_compatible_slots(item)
	var target := requested_slot
	if target.is_empty():
		target = compatible[0]
		for candidate in compatible:
			if get_equipped(candidate) == null:
				target = candidate
				break
	if target not in compatible:
		return _reject("Emplacement incompatible")
	var displaced := get_equipped(target)
	var projected := get_current_resonance() - (displaced.resonance_cost if displaced != null else 0) + item.resonance_cost
	if projected > resonance_capacity:
		return _reject("Résonance insuffisante : %d/%d" % [projected, resonance_capacity])
	bag.remove_at(index)
	equipped[target] = item
	if displaced != null:
		bag.append(displaced)
	_emit_change("%s équipé" % item.display_name, true)
	return true


func try_equip_from_chest(index: int, requested_slot: StringName = &"") -> bool:
	if index < 0 or index >= chest.size():
		return false
	var item := chest[index]
	var compatible := get_compatible_slots(item)
	var target := requested_slot
	if target.is_empty():
		target = compatible[0]
		for candidate in compatible:
			if get_equipped(candidate) == null:
				target = candidate
				break
	if target not in compatible:
		return _reject("Emplacement incompatible")
	var displaced := get_equipped(target)
	var projected := get_current_resonance() - (displaced.resonance_cost if displaced != null else 0) + item.resonance_cost
	if projected > resonance_capacity:
		return _reject("Résonance insuffisante : %d/%d" % [projected, resonance_capacity])
	chest.remove_at(index)
	equipped[target] = item
	if displaced != null:
		chest.append(displaced)
	_emit_change("%s équipé depuis le Coffre" % item.display_name, true)
	return true


func try_unequip(slot: StringName) -> bool:
	var item := get_equipped(slot)
	if item == null or bag.size() >= bag_capacity:
		return false
	equipped.erase(slot)
	bag.append(item)
	_emit_change("%s retiré" % item.display_name, true)
	return true


func try_move_equipped(source_slot: StringName, target_slot: StringName) -> bool:
	if source_slot == target_slot:
		return false
	var item := get_equipped(source_slot)
	if item == null or target_slot not in get_compatible_slots(item):
		return _reject("Emplacement incompatible")
	var displaced := get_equipped(target_slot)
	if displaced != null and source_slot not in get_compatible_slots(displaced):
		return _reject("Les équipements ne peuvent pas être échangés")
	equipped[target_slot] = item
	if displaced == null:
		equipped.erase(source_slot)
	else:
		equipped[source_slot] = displaced
	_emit_change("%s déplacé" % item.display_name, true)
	return true


func try_move_bag_item(source_index: int, target_index: int) -> bool:
	if source_index < 0 or source_index >= bag.size():
		return false
	var bounded_target := clampi(target_index, 0, bag.size() - 1)
	if source_index == bounded_target:
		return false
	var item: EquipmentDefinition = bag.pop_at(source_index)
	bag.insert(bounded_target, item)
	_emit_change("%s déplacé dans le Sac" % item.display_name)
	return true


func try_store(index: int) -> bool:
	if index < 0 or index >= bag.size() or get_chest_used_count() >= chest_capacity:
		return false
	var item: EquipmentDefinition = bag.pop_at(index)
	chest.append(item)
	_emit_change("%s déposé dans le Coffre" % item.display_name)
	return true


func try_store_equipped(slot: StringName) -> bool:
	var item := get_equipped(slot)
	if item == null or get_chest_used_count() >= chest_capacity:
		return false
	equipped.erase(slot)
	chest.append(item)
	_emit_change("%s rangé depuis l'équipement" % item.display_name, true)
	return true


func try_retrieve(index: int) -> bool:
	if index < 0 or index >= chest.size() or bag.size() >= bag_capacity:
		return false
	var item: EquipmentDefinition = chest.pop_at(index)
	bag.append(item)
	_emit_change("%s récupéré" % item.display_name)
	return true


func get_chest_used_count() -> int:
	return chest.size() + (1 if not artifact_chest.is_empty() else 0)


func try_store_artifact(rewards: ArtifactRewardTracker, artifact_index: int) -> bool:
	if rewards == null or (artifact_chest.is_empty() and get_chest_used_count() >= chest_capacity):
		return false
	var artifact := rewards.take_artifact_at(artifact_index)
	if artifact == null:
		return false
	artifact_chest.append(artifact)
	_emit_change("Artéfact déposé dans le Coffre")
	return true


func try_retrieve_artifact(rewards: ArtifactRewardTracker, chest_index: int) -> bool:
	if (
		rewards == null
		or chest_index < 0
		or chest_index >= artifact_chest.size()
		or (rewards.get_artifact_count() == 0 and bag.size() >= bag_capacity)
	):
		return false
	var artifact: UnidentifiedArtifact = artifact_chest.pop_at(chest_index)
	if not rewards.restore_carried_artifact(artifact):
		artifact_chest.insert(chest_index, artifact)
		return false
	_emit_change("Artéfact récupéré")
	return true


func try_store_all_artifacts(rewards: ArtifactRewardTracker) -> bool:
	if (
		rewards == null
		or rewards.get_artifact_count() == 0
		or (artifact_chest.is_empty() and get_chest_used_count() >= chest_capacity)
	):
		return false
	artifact_chest.append_array(rewards.take_all_artifacts())
	_emit_change("Artéfacts déposés dans le Coffre")
	return true


func try_retrieve_all_artifacts(rewards: ArtifactRewardTracker) -> bool:
	if (
		rewards == null
		or artifact_chest.is_empty()
		or (rewards.get_artifact_count() == 0 and bag.size() >= bag_capacity)
	):
		return false
	var restored := artifact_chest.duplicate()
	artifact_chest.clear()
	rewards.restore_carried_artifacts(restored)
	_emit_change("Artéfacts récupérés")
	return true


func get_owned_artifact_count(rewards: ArtifactRewardTracker) -> int:
	return (rewards.get_artifact_count() if rewards != null else 0) + artifact_chest.size()


func get_owned_artifact_at(rewards: ArtifactRewardTracker, artifact_index: int) -> UnidentifiedArtifact:
	if rewards == null or artifact_index < 0:
		return null
	if artifact_index < rewards.get_artifact_count():
		return rewards.get_artifact_at(artifact_index)
	var chest_index := artifact_index - rewards.get_artifact_count()
	if chest_index < 0 or chest_index >= artifact_chest.size():
		return null
	return artifact_chest[chest_index]


func take_owned_artifact_at(rewards: ArtifactRewardTracker, artifact_index: int) -> UnidentifiedArtifact:
	if rewards == null or artifact_index < 0:
		return null
	if artifact_index < rewards.get_artifact_count():
		return rewards.take_artifact_at(artifact_index)
	var chest_index := artifact_index - rewards.get_artifact_count()
	if chest_index < 0 or chest_index >= artifact_chest.size():
		return null
	return artifact_chest.pop_at(chest_index)


func get_identification_cost(rewards: ArtifactRewardTracker, artifact_index := 0) -> int:
	var artifact := get_owned_artifact_at(rewards, artifact_index)
	return artifact.get_identification_cost() if artifact != null else 0


func get_total_identification_cost(rewards: ArtifactRewardTracker) -> int:
	if rewards == null:
		return 0
	var total := 0
	var artifacts := rewards.get_artifacts()
	artifacts.append_array(artifact_chest)
	for artifact in artifacts:
		total += artifact.get_identification_cost()
	return total


func try_identify(rewards: ArtifactRewardTracker, player: Player, artifact_index := 0) -> bool:
	if rewards == null or player == null or get_owned_artifact_count(rewards) <= 0:
		return _reject("Aucun Artéfact à identifier")
	var artifact := get_owned_artifact_at(rewards, artifact_index)
	if artifact == null:
		return _reject("Artéfact introuvable")
	if bag.size() >= bag_capacity:
		return _reject("Sac plein")
	var cost := artifact.get_identification_cost()
	if not player.spend_memory_pearls(cost):
		return _reject("Il faut %d Perles" % cost)
	if identification_catalog.is_empty():
		player.add_memory_pearls(cost)
		return _reject("Catalogue vide")
	if take_owned_artifact_at(rewards, artifact_index) == null:
		player.add_memory_pearls(cost)
		return _reject("Identification interrompue")
	var item := identification_catalog[identification_count % identification_catalog.size()].duplicate(true) as EquipmentDefinition
	item.apply_identified_rarity(artifact.rarity)
	identification_count += 1
	bag.append(item)
	_emit_change("Artéfact identifié : %s · %s" % [item.display_name, item.get_rarity_name()])
	return true


func try_sell_bag_item(index: int, player: Player) -> bool:
	if index < 0 or index >= bag.size() or player == null:
		return false
	var item: EquipmentDefinition = bag.pop_at(index)
	player.add_memory_pearls(item.sell_value)
	_emit_change("%s vendu : +%d Perles" % [item.display_name, item.sell_value])
	return true


func try_sell_chest_item(index: int, player: Player) -> bool:
	if index < 0 or index >= chest.size() or player == null:
		return false
	var item: EquipmentDefinition = chest.pop_at(index)
	player.add_memory_pearls(item.sell_value)
	_emit_change("%s vendu depuis le Coffre : +%d Perles" % [item.display_name, item.sell_value])
	return true


func try_sell_equipped(slot: StringName, player: Player) -> bool:
	var item := get_equipped(slot)
	if item == null or player == null:
		return false
	equipped.erase(slot)
	player.add_memory_pearls(item.sell_value)
	_emit_change("%s vendu : +%d Perles" % [item.display_name, item.sell_value], true)
	return true


func get_next_resonance_upgrade() -> Dictionary:
	for index in mini(resonance_upgrade_capacities.size(), resonance_upgrade_costs.size()):
		if resonance_upgrade_capacities[index] > resonance_capacity:
			return {"capacity": resonance_upgrade_capacities[index], "cost": resonance_upgrade_costs[index]}
	return {}


func try_upgrade_resonance(player: Player) -> bool:
	var upgrade := get_next_resonance_upgrade()
	if upgrade.is_empty():
		return _reject("Résonance maximale")
	if player == null or not player.spend_memory_pearls(upgrade.cost):
		return _reject("Il faut %d Perles" % upgrade.cost)
	resonance_capacity = upgrade.capacity
	_emit_change("Capacité de Résonance : %d" % resonance_capacity)
	return true


func get_total_bonuses() -> Vector3i:
	var totals := Vector3i.ZERO
	for slot in SLOT_ORDER:
		var item := get_equipped(slot)
		if item != null:
			totals += Vector3i(item.power, item.vitality, item.haste)
	return totals


func _emit_change(message: String, affects_loadout := false) -> void:
	inventory_changed.emit(message)
	if affects_loadout:
		loadout_changed.emit()


func _reject(message: String) -> bool:
	inventory_changed.emit(message)
	return false
