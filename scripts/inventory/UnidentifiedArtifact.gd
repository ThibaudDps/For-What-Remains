class_name UnidentifiedArtifact
extends Resource

@export var artifact_id: StringName = &"artifact_placeholder"
@export var rarity: EquipmentDefinition.Rarity = EquipmentDefinition.Rarity.COMMON
@export_range(1, 99, 1) var source_strate := 1


static func create(
	id: StringName,
	apparent_rarity: EquipmentDefinition.Rarity,
	strate: int
) -> UnidentifiedArtifact:
	var artifact := UnidentifiedArtifact.new()
	artifact.artifact_id = id
	artifact.rarity = apparent_rarity
	artifact.source_strate = maxi(strate, 1)
	return artifact


func get_identification_cost() -> int:
	return EquipmentDefinition.identification_cost(rarity)


func get_rarity_name() -> String:
	return EquipmentDefinition.rarity_name(rarity)
