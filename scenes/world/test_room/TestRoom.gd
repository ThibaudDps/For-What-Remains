class_name TestRoom
extends Node2D

@onready var player: Player = $Player
@onready var enemy_spawner: EnemySpawner = $EnemySpawner
@onready var artifact_inventory: ArtifactInventoryPanel = $ArtifactInventory
@onready var loot_indicator: MemoryPearlIndicator = $MemoryPearlIndicator
@onready var hud: ExpeditionHud = $ExpeditionHud
@onready var exit_choice: ExitChoicePanel = $ExitChoice
@onready var explore_choice: ExploreChoicePanel = $ExploreChoice
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var expedition_log: ExpeditionLogPanel = $ExpeditionLog
@onready var village_services: VillageServicesPanel = $VillageServices
@onready var death_panel: DeathPanel = $DeathPanel
@onready var village_stations: Node2D = $VillageStations
@onready var hub_spawn: Marker2D = $Spawns/HubSpawn
@onready var zone_renderer: ZonePlaceholderRenderer = $ExpeditionZone
@onready var floor_visual: Polygon2D = $Floor
@onready var floor_accent: Polygon2D = $FloorAccent
@onready var hub_boundary: StaticBody2D = $HubBoundary
@onready var hub_border_visuals: Node2D = $HubBorderVisuals
@onready var touch_controls = $TouchControls

@export_range(0.0, 5.0, 0.05) var death_popup_delay := 0.55

var log_placeholder_requests := 0
var current_zone_plan: ZonePlan
var _death_transition_active := false


func _ready() -> void:
	hud.log_requested.connect(on_log_requested)
	hud.bag_requested.connect(on_bag_requested)
	hud.extraction_requested.connect(on_extraction_requested)
	hud.explore_requested.connect(on_explore_requested)
	hud.continue_requested.connect(continue_exploration)
	hud.pause_requested.connect(pause_menu.open_pause_from_touch)
	pause_menu.opened.connect(touch_controls.cancel_active_input)
	touch_controls.movement_changed.connect(player.set_touch_movement_intent)
	touch_controls.dash_requested.connect(player.request_touch_dash)
	touch_controls.super_charge_changed.connect(player.set_touch_super_charge)
	touch_controls.super_hold_candidate_changed.connect(player.set_touch_super_hold_pending)
	touch_controls.world_tap_requested.connect(on_touch_world_tap_requested)
	touch_controls.input_cancelled.connect(player.cancel_touch_input)
	touch_controls.controls_enabled_changed.connect(hud.set_mobile_controls_visible)
	hud.set_mobile_controls_visible(touch_controls.controls_enabled)
	exit_choice.extraction_completed.connect(enter_hub)
	explore_choice.exploration_confirmed.connect(begin_exploration)
	player.died.connect(_on_player_died)
	death_panel.screen_obscured.connect(_complete_death_return)
	hud.bind_expedition_state(player.expedition_state)
	for station in village_stations.get_children():
		if station is VillageServiceStation:
			(station as VillageServiceStation).service_requested.connect(on_service_station_requested)
	setup_hub()


func on_log_requested() -> void:
	touch_controls.cancel_active_input()
	log_placeholder_requests += 1
	artifact_inventory.close_inventory()
	expedition_log.open_log(hud.current_context == ExpeditionHud.Context.HUB, player.expedition_state)


func on_bag_requested() -> void:
	touch_controls.cancel_active_input()
	artifact_inventory.toggle_inventory()


func on_touch_world_tap_requested(_screen_position: Vector2) -> void:
	var nearest_station: VillageServiceStation
	var nearest_distance := INF
	for station in village_stations.get_children():
		if not station is VillageServiceStation:
			continue
		var service_station := station as VillageServiceStation
		if not service_station.player_nearby or not service_station.visible:
			continue
		var distance := player.global_position.distance_squared_to(service_station.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_station = service_station
	if nearest_station != null:
		nearest_station.request_service()


func on_service_station_requested(service_kind: VillageServiceStation.ServiceKind) -> void:
	touch_controls.cancel_active_input()
	artifact_inventory.close_inventory()
	expedition_log.close_log()
	village_services.open_service(service_kind)


func on_extraction_requested() -> void:
	touch_controls.cancel_active_input()
	artifact_inventory.close_inventory()
	exit_choice.open_extraction(player.expedition_state, player.artifact_rewards)


func enter_hub(was_safe: bool) -> void:
	artifact_inventory.close_inventory()
	player.expedition_state.finish_expedition(
		was_safe,
		player.memory_pearl_count,
		player.artifact_rewards.get_artifact_count()
	)
	setup_hub()


func setup_hub() -> void:
	HitStop.reset()
	# Au Village on marche, et la caméra se resserre sur le personnage.
	player.always_run = false
	player.camera_shake.enter_hub_view()
	set_world_post_enabled(false)
	player.cancel_touch_input()
	village_services.close_services()
	artifact_inventory.close_inventory()
	zone_renderer.clear_zone()
	current_zone_plan = null
	floor_visual.show()
	floor_accent.show()
	hub_boundary.collision_layer = 1
	hub_border_visuals.show()
	set_village_stations_enabled(true)
	enemy_spawner.stop_and_clear()
	set_ground_pearls_enabled(false)
	player.restore_full_health()
	player.health_bar.hide()
	artifact_inventory.set_interaction_enabled(true)
	player.global_position = hub_spawn.global_position
	player.reset_physics_interpolation()
	player.velocity = Vector2.ZERO
	player.snap_camera_to_player()
	hud.set_context(ExpeditionHud.Context.HUB)
	loot_indicator.set_hub_mode(true)


func _on_player_died() -> void:
	if _death_transition_active or not player.expedition_state.expedition_active:
		return
	_death_transition_active = true
	artifact_inventory.close_inventory()
	expedition_log.close_log()
	village_services.close_services()
	enemy_spawner.stop_and_clear()
	set_ground_pearls_enabled(false)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is Node:
			(enemy as Node).set_physics_process(false)
	await player.play_death_animation()
	await get_tree().create_timer(death_popup_delay).timeout
	death_panel.open()


func _complete_death_return() -> void:
	player.artifact_rewards.clear_artifacts()
	enter_hub(false)
	death_panel.reveal_hub()
	_death_transition_active = false


## Toucher le mur du Village propose de partir : le bord de la zone devient la sortie,
## au lieu d'une barrière muette. Le déclenchement est espacé par un délai, sinon longer
## le mur rouvrirait la modale en boucle.
@export var wall_departure_enabled := true
@export_range(0.2, 5.0, 0.1) var wall_departure_cooldown := 1.2
## Durée d'appui contre le mur avant que la modale s'ouvre. Un simple contact ne suffit pas :
## sans ce délai, un dash ou une esquive dans le mur déclencherait un départ non voulu.
@export_range(0.0, 2.0, 0.05) var wall_departure_hold := 0.4

var _wall_departure_time_remaining := 0.0
var _wall_contact_time := 0.0


func _physics_process(delta: float) -> void:
	_wall_departure_time_remaining = maxf(_wall_departure_time_remaining - delta, 0.0)
	if not wall_departure_enabled or not is_player_pressing_hub_boundary():
		_wall_contact_time = 0.0
		return
	_wall_contact_time += delta
	if _wall_contact_time < wall_departure_hold or _wall_departure_time_remaining > 0.0:
		return
	_wall_contact_time = 0.0
	_wall_departure_time_remaining = wall_departure_cooldown
	on_explore_requested()


## Le joueur s'appuie contre le mur du Village, en marchant et sans modale ouverte.
func is_player_pressing_hub_boundary() -> bool:
	if hud.current_context != ExpeditionHud.Context.HUB:
		return false
	if explore_choice.dimmer.visible or ModalInput.has_open_modal():
		return false
	if not is_instance_valid(player) or player.is_dashing():
		return false
	return is_player_touching_hub_boundary()


func is_player_touching_hub_boundary() -> bool:
	if not is_instance_valid(player) or not is_instance_valid(hub_boundary):
		return false
	for index in player.get_slide_collision_count():
		if player.get_slide_collision(index).get_collider() == hub_boundary:
			return true
	return false


## Le post-traitement n'habille que l'expédition : au Village on veut lire les étiquettes
## et les menus sans grain ni flou par-dessus.
func set_world_post_enabled(is_enabled: bool) -> void:
	for node in get_tree().get_nodes_in_group(&"world_post"):
		(node as WorldPost).enabled = is_enabled


func on_explore_requested() -> void:
	touch_controls.cancel_active_input()
	artifact_inventory.close_inventory()
	explore_choice.open_confirmation()


func begin_exploration() -> void:
	# Garde-fou : un arrêt sur image en cours ne doit jamais survivre à un changement de contexte,
	# sinon tout le jeu resterait au ralenti.
	HitStop.reset()
	player.cancel_touch_input()
	village_services.close_services()
	artifact_inventory.close_inventory()
	artifact_inventory.set_interaction_enabled(false)
	# En expédition on court en permanence, et l'arrivée se fait de très loin.
	player.always_run = true
	player.camera_shake.play_expedition_intro()
	set_world_post_enabled(true)
	player.expedition_state.start_expedition(player.memory_pearl_count)
	player.health_bar.show()
	hud.set_context(ExpeditionHud.Context.EXPLORATION)
	loot_indicator.set_hub_mode(false)
	load_current_zone()


func continue_exploration() -> void:
	if not player.expedition_state.is_zone_cleared():
		return
	player.expedition_state.advance_to_next_zone()
	load_current_zone()


func load_current_zone() -> void:
	player.cancel_touch_input()
	enemy_spawner.stop_and_clear()
	set_ground_pearls_enabled(false)
	floor_visual.hide()
	floor_accent.hide()
	hub_boundary.collision_layer = 0
	hub_border_visuals.hide()
	set_village_stations_enabled(false)
	current_zone_plan = ZoneGenerator.generate(player.expedition_state.get_current_zone_request())
	player.expedition_state.configure_zone(current_zone_plan.count_enemy_spawns())
	zone_renderer.render_zone(current_zone_plan)
	player.global_position = current_zone_plan.player_spawn
	player.reset_physics_interpolation()
	player.velocity = Vector2.ZERO
	player.snap_camera_to_player()


func set_ground_pearls_enabled(is_enabled: bool) -> void:
	for node in get_tree().get_nodes_in_group("memory_pearl_pickups"):
		if node is MemoryPearlPickup and is_ancestor_of(node):
			var pickup := node as MemoryPearlPickup
			pickup.visible = is_enabled
			pickup.monitoring = is_enabled


func set_village_stations_enabled(is_enabled: bool) -> void:
	for station in village_stations.get_children():
		if station is VillageServiceStation:
			(station as VillageServiceStation).set_station_enabled(is_enabled)
