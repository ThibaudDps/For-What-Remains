class_name TitleScreenController
extends Node

@onready var title_screen: TitleScreen = $"../TitleScreen"
@onready var save_controller: SaveController = $"../SaveController"
@onready var room: TestRoom = $"../World/TestRoom"


func _ready() -> void:
	title_screen.new_game_requested.connect(_start_new_game)
	title_screen.load_game_requested.connect(_load_game)
	title_screen.return_to_game_requested.connect(_return_to_game)
	room.pause_menu.main_menu_requested.connect(_open_main_menu)
	room.pause_menu.settings_requested.connect(_open_settings)
	title_screen.open(save_controller.has_saved_game())


func _start_new_game() -> void:
	save_controller.start_new_game()
	await title_screen.close_with_transition()


func _load_game() -> void:
	await title_screen.close_with_transition()


func _open_main_menu() -> void:
	room.pause_menu.close_pause()
	title_screen.open(save_controller.has_saved_game())


func _open_settings() -> void:
	room.pause_menu.close_pause()
	title_screen.open_options(save_controller.has_saved_game(), true)


func _return_to_game() -> void:
	title_screen.close()
	# Les réglages ouverts depuis Pause ne doivent jamais reprendre le jeu :
	# le bouton Retour réouvre la frame Pause qui les a lancés.
	room.pause_menu.open_pause()
