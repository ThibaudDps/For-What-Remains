class_name ExpeditionState
extends Node

signal enemy_defeat_count_changed(current_count: int, required_count: int)
signal zone_clearance_changed(is_cleared: bool)
signal expedition_status_changed
signal location_changed(zone_request: ZoneRequest)

@export_range(1, 100, 1) var required_enemy_defeats: int = 1
@export var starting_fragment: WorldFragmentDefinition
@export_range(0, 20, 1) var starting_region_index := 0

var enemy_defeat_count: int = 0
var expedition_active := false
var elapsed_seconds := 0.0
var current_zone_index := 1
var last_run_available := false
var last_run_was_safe := false
var last_run_duration_seconds := 0.0
var last_run_enemy_defeats := 0
var last_run_pearls_gained := 0
var last_run_artifacts_kept := 0
var last_run_region_name := "RÉGION INCONNUE"
var last_run_zone_index := 1
var last_run_strate := 1
var _starting_pearl_count := 0


func _process(delta: float) -> void:
	if expedition_active:
		elapsed_seconds += delta


func register_enemy_defeat() -> void:
	var was_cleared := is_zone_cleared()
	enemy_defeat_count += 1
	enemy_defeat_count_changed.emit(enemy_defeat_count, required_enemy_defeats)
	if not was_cleared and is_zone_cleared():
		zone_clearance_changed.emit(true)


func reset_zone() -> void:
	var was_cleared := is_zone_cleared()
	enemy_defeat_count = 0
	enemy_defeat_count_changed.emit(enemy_defeat_count, required_enemy_defeats)
	if was_cleared:
		zone_clearance_changed.emit(false)


func configure_zone(required_defeats: int) -> void:
	required_enemy_defeats = maxi(required_defeats, 1)
	reset_zone()


func start_expedition(starting_pearl_count: int) -> void:
	current_zone_index = 1
	reset_zone()
	expedition_active = true
	elapsed_seconds = 0.0
	_starting_pearl_count = starting_pearl_count
	location_changed.emit(get_current_zone_request())
	expedition_status_changed.emit()


func advance_to_next_zone() -> ZoneRequest:
	current_zone_index += 1
	reset_zone()
	var request := get_current_zone_request()
	location_changed.emit(request)
	return request


func finish_expedition(was_safe: bool, current_pearl_count: int, artifacts_kept: int) -> void:
	expedition_active = false
	last_run_available = true
	last_run_was_safe = was_safe
	last_run_duration_seconds = elapsed_seconds
	last_run_enemy_defeats = enemy_defeat_count
	last_run_pearls_gained = maxi(current_pearl_count - _starting_pearl_count, 0)
	last_run_artifacts_kept = artifacts_kept
	var request := get_current_zone_request()
	last_run_region_name = request.region_name
	last_run_zone_index = request.zone_index
	last_run_strate = request.strate
	expedition_status_changed.emit()


func is_zone_cleared() -> bool:
	return enemy_defeat_count >= required_enemy_defeats


func get_current_fragment() -> WorldFragmentDefinition:
	return starting_fragment


func get_current_region() -> WorldRegionDefinition:
	if starting_fragment == null:
		return null
	return starting_fragment.get_region(starting_region_index)


func get_current_zone_request() -> ZoneRequest:
	return ZoneRequest.from_world(get_current_fragment(), get_current_region(), current_zone_index)


func format_duration(seconds: float) -> String:
	var total_seconds := maxi(int(seconds), 0)
	return "%02d:%02d" % [total_seconds / 60, total_seconds % 60]
