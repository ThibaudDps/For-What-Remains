extends SceneTree
## Post-traitement du monde : bascule et tramage fin.
## Deux exigences : l'interface ne doit jamais être traitée, et le motif de tramage
## ne doit jamais être figé, sous peine de s'imprimer dans l'image.

const MAIN_SCENE := preload("res://scenes/main/Main.tscn")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("run_tests")


func check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures.append(message)
		push_error("FAIL: " + message)


func run_tests() -> void:
	var main := MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame

	var post := main.get_node_or_null("WorldPost") as WorldPost
	check(post != null, "le post-traitement est présent dans la scène principale")
	check(post.layer == WorldPost.WORLD_LAYER, "il occupe le calque prévu")
	check(post.rect != null and post.rect.material is ShaderMaterial, "il applique bien un shader plein écran")
	check(
		post.rect.mouse_filter == Control.MOUSE_FILTER_IGNORE,
		"il laisse passer les clics : il ne doit rien intercepter"
	)

	# L'interface doit rester au-dessus, donc jamais floutée ni tramée.
	var ui_layers: Array[int] = []
	for node in main.find_children("*", "CanvasLayer", true, false):
		if node == post:
			continue
		ui_layers.append((node as CanvasLayer).layer)
	for layer in ui_layers:
		check(
			layer > post.layer,
			"l'interface reste au-dessus du post-traitement (calque %d)" % layer
		)

	# Le tramage de base, et la corruption qui le pousse au-delà.
	post.corruption = 0.0
	post.dither_scale = 0.0
	check(post.levels == WorldPost.MAX_LEVELS, "à zéro, l'image garde tous ses niveaux de gris")
	check(is_zero_approx(post.dither_amount), "à zéro, aucun motif n'est appliqué")
	post.dither_scale = 1.0
	check(post.levels == WorldPost.MIN_LEVELS, "au maximum, le tramage est le plus marqué")
	post.dither_scale = 0.45

	var calm_levels := post.levels
	post.corruption = 1.0
	check(post.levels < calm_levels, "la corruption durcit le tramage au-delà du réglage de base")
	check(post.levels == WorldPost.MIN_LEVELS, "au bout de la descente, le lieu devient presque illisible")
	post.corruption = 2.0
	check(post.corruption == 1.0, "la corruption reste bornée")
	post.corruption = 0.0
	check(post.levels == calm_levels, "revenir en surface rend sa lisibilité au lieu")

	# Le motif est ancré au monde : c'est ce qui le rend fixe sans l'animer.
	check(post.world_cell > 0.0, "la trame a une taille de cellule exprimée en unités de monde")
	var material := post.rect.material as ShaderMaterial
	check(material.get_shader_parameter("world_cell") == post.world_cell, "les réglages atteignent le shader")
	post.blur_strength = 3.0
	check(material.get_shader_parameter("blur_strength") == 3.0, "modifier un réglage le répercute aussitôt")

	post.enabled = false
	check(not post.visible, "on peut désactiver le post-traitement d'un seul réglage")
	post.enabled = true
	check(post.visible, "et le réactiver")

	if failures.is_empty():
		print("WORLD POST VALIDATION PASSED")
		quit(0)
	else:
		print("WORLD POST FAILED: %d failure(s)" % failures.size())
		quit(1)
