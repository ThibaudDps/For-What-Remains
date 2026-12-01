class_name WorldPost
extends CanvasLayer
## Post-traitement du monde : bascule et tramage fin.
## Placé entre le monde (calque 0) et l'interface (calques 10 et plus) : le HUD,
## les menus et le texte restent nets, seul le jeu est traité.

const SHADER := preload("res://resources/shaders/WorldPost.gdshader")
## Calque du post-traitement. Doit rester sous celui de toute interface.
const WORLD_LAYER := 5

@export var enabled := true:
	set(value):
		enabled = value
		visible = value
		_push_settings()

## Hauteur de la bande nette, en fraction d'écran (0 en haut, 1 en bas).
@export_range(0.0, 1.0, 0.01) var focus_center := 0.55:
	set(value):
		focus_center = value
		_push_settings()
@export_range(0.05, 1.0, 0.01) var focus_height := 0.36:
	set(value):
		focus_height = value
		_push_settings()
@export_range(0.0, 24.0, 0.5) var blur_strength := 7.0:
	set(value):
		blur_strength = value
		_push_settings()

## Tramage de base, hors corruption. De 0 (aucun) à 1 (très marqué).
@export_range(0.0, 1.0, 0.01) var dither_scale := 0.45:
	set(value):
		dither_scale = clampf(value, 0.0, 1.0)
		_push_settings()

## Corruption de la strate, de 0 à 1. Elle assombrit, referme l'image et durcit le
## tramage : plus on descend, moins on voit. Pilotée par la progression, pas par un réglage.
@export_range(0.0, 1.0, 0.01) var corruption := 0.0:
	set(value):
		corruption = clampf(value, 0.0, 1.0)
		_push_settings()

## Taille d'une cellule de trame en unités de monde. C'est elle qui fixe la grosseur
## du grain, indépendamment de la distance de caméra.
@export_range(0.5, 16.0, 0.5) var world_cell := 3.0:
	set(value):
		world_cell = value
		_push_settings()

## Dérivés de `dither_scale`, exposés pour lecture.
var levels := 12
var dither_amount := 0.9
var rect: ColorRect
var material_instance: ShaderMaterial


func _ready() -> void:
	layer = WORLD_LAYER
	add_to_group(&"world_post")
	rect = ColorRect.new()
	rect.name = "PostRect"
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	material_instance = ShaderMaterial.new()
	material_instance.shader = SHADER
	rect.material = material_instance
	add_child(rect)
	visible = enabled
	_push_settings()


## Bornes du tramage. Au-delà de seize niveaux, les marches sont si fines que le motif
## ne sort jamais.
const MIN_LEVELS := 3
const MAX_LEVELS := 16


func _push_settings() -> void:
	# La corruption pousse le tramage au-delà du réglage de base : c'est elle qui finit
	# par rendre le lieu illisible, strate après strate.
	var effective := clampf(dither_scale + corruption * (1.0 - dither_scale), 0.0, 1.0)
	levels = int(round(lerpf(float(MAX_LEVELS), float(MIN_LEVELS), effective)))
	dither_amount = lerpf(0.0, 1.35, effective)
	if material_instance == null:
		return
	material_instance.set_shader_parameter("enabled", enabled)
	material_instance.set_shader_parameter("focus_center", focus_center)
	material_instance.set_shader_parameter("focus_height", focus_height)
	material_instance.set_shader_parameter("blur_strength", blur_strength)
	material_instance.set_shader_parameter("levels", levels)
	material_instance.set_shader_parameter("dither_amount", dither_amount)
	material_instance.set_shader_parameter("world_cell", world_cell)
	material_instance.set_shader_parameter("corruption", corruption)


## Le motif est ancré au monde : il faut donc lui redonner la caméra à chaque image.
## Sans cela il retomberait en espace écran et se remettrait à glisser sur le décor.
func _process(_delta: float) -> void:
	if material_instance == null or not visible:
		return
	var viewport := get_viewport()
	if viewport == null:
		return
	var camera := viewport.get_camera_2d()
	var size := viewport.get_visible_rect().size
	material_instance.set_shader_parameter("screen_size", size)
	if camera == null:
		return
	material_instance.set_shader_parameter("world_origin", camera.get_screen_center_position())
	material_instance.set_shader_parameter("world_scale", camera.zoom)
