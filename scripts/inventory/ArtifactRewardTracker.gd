class_name ArtifactRewardTracker
extends Node

signal artifact_granted(artifact_id: StringName, total_count: int)
signal artifacts_changed(total_count: int)

@export_range(0.0, 1.0, 0.01) var artifact_drop_chance: float = 0.20

var artifacts: Array[UnidentifiedArtifact] = []


func try_grant_artifact(
	artifact_id: StringName,
	roll: float = -1.0,
	strate: int = 1,
	rarity_roll: float = -1.0
) -> bool:
	var resolved_roll := randf() if roll < 0.0 else clampf(roll, 0.0, 1.0)
	if resolved_roll >= artifact_drop_chance:
		return false
	return grant_artifact(artifact_id, roll_rarity(strate, rarity_roll), strate)


func grant_artifact(
	artifact_id: StringName,
	rarity: EquipmentDefinition.Rarity = EquipmentDefinition.Rarity.COMMON,
	strate: int = 1
) -> bool:
	if artifact_id.is_empty():
		return false

	var artifact := UnidentifiedArtifact.create(artifact_id, rarity, strate)
	artifacts.append(artifact)
	artifact_granted.emit(artifact_id, artifacts.size())
	artifacts_changed.emit(artifacts.size())
	return true


func get_artifact_count() -> int:
	return artifacts.size()


func get_unique_artifact_count() -> int:
	var unique_ids: Dictionary = {}
	for artifact in artifacts:
		unique_ids[artifact.artifact_id] = true
	return unique_ids.size()


func get_artifact_stack(artifact_id: StringName) -> int:
	var count := 0
	for artifact in artifacts:
		if artifact.artifact_id == artifact_id:
			count += 1
	return count


func get_artifact_at(index: int) -> UnidentifiedArtifact:
	if index < 0 or index >= artifacts.size():
		return null
	return artifacts[index]


func get_artifacts() -> Array[UnidentifiedArtifact]:
	return artifacts.duplicate()


func get_rarity_stack(rarity: EquipmentDefinition.Rarity) -> Array[UnidentifiedArtifact]:
	var stack: Array[UnidentifiedArtifact] = []
	for artifact in artifacts:
		if artifact.rarity == rarity:
			stack.append(artifact)
	return stack


func consume_artifact(artifact_id: StringName, amount := 1) -> bool:
	var current := get_artifact_stack(artifact_id)
	if amount <= 0 or current < amount:
		return false
	var remaining_to_remove := amount
	for index in range(artifacts.size() - 1, -1, -1):
		if artifacts[index].artifact_id != artifact_id:
			continue
		artifacts.remove_at(index)
		remaining_to_remove -= 1
		if remaining_to_remove == 0:
			break
	artifacts_changed.emit(artifacts.size())
	return true


func consume_artifact_at(index: int) -> bool:
	return take_artifact_at(index) != null


func take_artifact_at(index: int) -> UnidentifiedArtifact:
	var artifact := get_artifact_at(index)
	if artifact == null:
		return null
	artifacts.remove_at(index)
	artifacts_changed.emit(artifacts.size())
	return artifact


func restore_carried_artifact(artifact: UnidentifiedArtifact) -> bool:
	if artifact == null:
		return false
	artifacts.append(artifact)
	artifacts_changed.emit(artifacts.size())
	return true


func take_all_artifacts() -> Array[UnidentifiedArtifact]:
	var taken := artifacts.duplicate()
	artifacts.clear()
	artifacts_changed.emit(0)
	return taken


func restore_carried_artifacts(restored: Array[UnidentifiedArtifact]) -> void:
	for artifact in restored:
		if artifact == null:
			continue
		artifacts.append(artifact)
	artifacts_changed.emit(artifacts.size())


func clear_artifacts() -> void:
	artifacts.clear()
	artifacts_changed.emit(0)


func get_rarity_weights(strate: int) -> Array[float]:
	var depth := maxi(strate, 1) - 1
	return [
		maxf(84.0 - depth * 5.0, 55.0),
		minf(15.0 + depth * 3.5, 34.0),
		minf(1.0 + depth * 1.3, 8.0),
		minf(maxi(depth - 2, 0) * 0.35, 1.5),
		minf(maxi(depth - 4, 0) * 0.12, 0.5),
	]


func roll_rarity(strate: int, roll: float = -1.0) -> EquipmentDefinition.Rarity:
	var weights := get_rarity_weights(strate)
	var total := 0.0
	for weight in weights:
		total += weight
	var resolved_roll := randf() if roll < 0.0 else clampf(roll, 0.0, 0.999999)
	var target := resolved_roll * total
	var cumulative := 0.0
	for index in weights.size():
		cumulative += weights[index]
		if target < cumulative:
			return index as EquipmentDefinition.Rarity
	return EquipmentDefinition.Rarity.ETHEREAL
