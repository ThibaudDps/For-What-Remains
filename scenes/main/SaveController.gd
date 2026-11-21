class_name SaveController
extends Node

@onready var room: TestRoom = $"../World/TestRoom"
@onready var save_game: SaveGame = $"../SaveGame"
@onready var save_indicator: SaveIndicator = $"../SaveIndicator"

var _is_loading := false
var _automatic_save_queued := false


func _ready() -> void:
	_is_loading = true
	if save_game.load_player(room.player):
		room.setup_hub()
	_is_loading = false
	room.pause_menu.save_requested.connect(_save_manually)
	# Les manipulations de services au Village sont des changements durables :
	# on les regroupe sur la prochaine frame pour ne pas écrire une sauvegarde
	# pour chacune des étapes d'un même transfert.
	room.player.equipment_inventory.inventory_changed.connect(_save_durable_hub_progress)
	room.player.equipment_inventory.loadout_changed.connect(_save_automatically)
	room.player.expedition_state.expedition_status_changed.connect(_save_automatically)
	room.player.expedition_state.location_changed.connect(_save_automatically)
	room.player.expedition_state.zone_clearance_changed.connect(_save_automatically)
	save_game.saved.connect(_on_saved)


func _save_manually() -> void:
	if not _is_loading:
		save_game.save_player(room.player, true)


func has_saved_game() -> bool:
	return FileAccess.file_exists(save_game.save_path)


func start_new_game() -> void:
	_is_loading = true
	save_game.erase_save()
	save_game.reset_player_progress(room.player)
	room.setup_hub()
	_is_loading = false
	save_game.save_player(room.player, true)


func _save_automatically(_unused: Variant = null, _unused_second: Variant = null) -> void:
	_queue_automatic_save()


func _save_durable_hub_progress(_unused: Variant = null) -> void:
	# Les gains et manipulations de sac pendant une expédition ne sont pas
	# persistés afin de préserver la règle de risque de l'exploration.
	if room.player.expedition_state.expedition_active:
		return
	_queue_automatic_save()


func _queue_automatic_save() -> void:
	if _is_loading or _automatic_save_queued:
		return
	_automatic_save_queued = true
	call_deferred("_flush_automatic_save")


func _flush_automatic_save() -> void:
	_automatic_save_queued = false
	if not _is_loading:
		save_game.save_player(room.player)


func _on_saved(is_manual: bool) -> void:
	save_indicator.show_save(is_manual)
