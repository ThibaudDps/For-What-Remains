class_name ZoneRequest
extends RefCounted

var fragment_id: StringName
var fragment_name: String
var region_id: StringName
var region_name: String
var zone_index: int
var strate: int
var seed: int
var size: Vector2i


static func from_world(
	fragment: WorldFragmentDefinition,
	region: WorldRegionDefinition,
	requested_zone_index: int
) -> ZoneRequest:
	var request := ZoneRequest.new()
	var safe_zone_index := maxi(requested_zone_index, 1)
	request.fragment_id = fragment.fragment_id if fragment != null else &"unknown_fragment"
	request.fragment_name = fragment.display_name if fragment != null else "FRAGMENT SANS NOM"
	request.region_id = region.region_id if region != null else &"unknown_region"
	request.region_name = region.display_name if region != null else "RÉGION INCONNUE"
	request.zone_index = safe_zone_index
	request.strate = region.get_strate_for_zone(safe_zone_index) if region != null else 1
	request.seed = region.get_seed_for_zone(safe_zone_index) if region != null else 0
	request.size = region.zone_size if region != null else Vector2i(40, 24)
	return request


func get_detail() -> String:
	return "ZONE %d — STRATE %d" % [zone_index, strate]
