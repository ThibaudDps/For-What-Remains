class_name WorldRegionDefinition
extends Resource

const DEFAULT_SEED_STEP := 9973

@export var region_id: StringName = &"unknown_region"
@export var display_name := "RÉGION INCONNUE"
@export_range(1, 99, 1) var zones_per_strate := 3
@export var base_seed := 2147
@export var seed_step := DEFAULT_SEED_STEP
@export var zone_size := Vector2i(40, 24)


func get_strate_for_zone(zone_index: int) -> int:
	var safe_zone_index := maxi(zone_index, 1)
	return 1 + (safe_zone_index - 1) / maxi(zones_per_strate, 1)


func get_seed_for_zone(zone_index: int) -> int:
	var safe_zone_index := maxi(zone_index, 1)
	return base_seed + (safe_zone_index - 1) * seed_step
