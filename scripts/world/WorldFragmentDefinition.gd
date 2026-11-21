class_name WorldFragmentDefinition
extends Resource

@export var fragment_id: StringName = &"unknown_fragment"
@export var display_name := "FRAGMENT SANS NOM"
@export var regions: Array[WorldRegionDefinition] = []


func get_region(region_index: int) -> WorldRegionDefinition:
	if regions.is_empty():
		return null
	return regions[clampi(region_index, 0, regions.size() - 1)]

