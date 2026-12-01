extends SceneTree
## Chantier « moment de l'impact » : arrêt sur image, flash blanc, écrasement, éclat.

const ROOM_SCENE := preload("res://scenes/world/test_room/TestRoom.tscn")
const ENEMY_SCENE := preload("res://scenes/enemies/EnemyBasic.tscn")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("run_tests")


func check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures.append(message)
		push_error("FAIL: " + message)


func count_bursts(parent: Node) -> int:
	var total := 0
	for child in parent.get_children():
		if child is ImpactBurst:
			total += 1
	return total


func run_tests() -> void:
	# --- Arrêt sur image, isolé de toute scène ---
	HitStop.reset()
	check(not HitStop.is_frozen(), "le jeu ne commence pas figé")
	check(HitStop.HEAVY > HitStop.LIGHT, "un coup fatal fige plus longtemps qu'un coup normal")

	HitStop.freeze(self, HitStop.LIGHT)
	check(HitStop.is_frozen(), "toucher un ennemi fige le jeu")
	check(Engine.time_scale < 1.0, "l'échelle de temps chute pendant le gel")

	# Un gel court ne doit pas raccourcir un gel long déjà en cours.
	HitStop.freeze(self, HitStop.HEAVY)
	var long_freeze_active := HitStop.is_frozen()
	HitStop.freeze(self, 0.01)
	check(long_freeze_active and HitStop.is_frozen(), "un petit coup n'écourte pas un gel plus long en cours")

	# `ignore_time_scale` : le minuteur de sortie n'est pas ralenti par le gel lui-même.
	await create_timer(HitStop.HEAVY + 0.25, true, false, true).timeout
	check(not HitStop.is_frozen(), "le gel se lève tout seul")
	check(is_equal_approx(Engine.time_scale, 1.0), "l'échelle de temps revient à la normale")

	# --- Retours visuels sur l'ennemi ---
	var room := ROOM_SCENE.instantiate()
	root.add_child(room)
	var spawner := room.get_node_or_null("EnemySpawner") as EnemySpawner
	if spawner != null:
		spawner.spawning_enabled = false
	await physics_frame
	await process_frame

	var enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	enemy.max_health = 3
	enemy.global_position = Vector2(400.0, 0.0)
	room.add_child(enemy)
	await physics_frame
	check(enemy != null and enemy.current_health == 3, "l'ennemi de test a trois points de vie")

	var visual := enemy.get_node_or_null("PlaceholderVisual") as Polygon2D
	var collider := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var base_visual_scale := visual.scale
	var base_collider_scale := collider.scale
	var bursts_before := count_bursts(room)

	enemy.set_hit_direction(Vector2.RIGHT)
	enemy.take_damage(1)
	await process_frame

	check(enemy.is_flashing(), "un coup encaissé déclenche un flash")
	check(enemy.modulate.r > 1.0, "le flash sature la silhouette en blanc")
	check(is_equal_approx(enemy.modulate.a, 1.0), "l'ennemi touché ne devient jamais translucide")
	check(visual.scale != base_visual_scale, "le visuel s'écrase à l'impact")
	check(collider.scale.is_equal_approx(base_collider_scale), "la collision n'est jamais déformée par l'écrasement")
	check(count_bursts(room) == bursts_before + 1, "un éclat part à chaque coup encaissé")
	var spawned_burst: ImpactBurst = null
	for child in room.get_children():
		if child is ImpactBurst:
			spawned_burst = child
	check(
		spawned_burst != null and spawned_burst.global_position.distance_to(enemy.global_position) < 1.0,
		"l'éclat part bien du point de contact et non de l'origine de la salle"
	)

	# Le flash retombe de lui-même.
	await create_timer(enemy.hit_flash_duration + 0.3, true, false, true).timeout
	await process_frame
	check(not enemy.is_flashing(), "le flash retombe")
	check(enemy.modulate.is_equal_approx(Color.WHITE), "la silhouette retrouve sa teinte d'origine")
	check(visual.scale.is_equal_approx(base_visual_scale), "le visuel retrouve son échelle d'origine")

	# --- Mort ---
	var bursts_before_death := count_bursts(room)
	enemy.take_damage(enemy.current_health)
	await process_frame
	check(not is_instance_valid(enemy), "l'ennemi vaincu disparaît comme avant")
	check(count_bursts(room) > bursts_before_death, "la mort projette son propre éclat")

	# L'éclat vit dans la salle, pas dans l'ennemi : il doit lui survivre.
	var death_bursts := count_bursts(room)
	check(death_bursts > 0, "l'éclat de mort survit à la disparition de l'ennemi")
	await create_timer(ImpactBurst.LIFETIME + 0.4, true, false, true).timeout
	await process_frame
	check(count_bursts(room) == 0, "les éclats se libèrent tout seuls")

	# --- Recul au contact et coup critique ---
	check(HitStop.CRITICAL > HitStop.LIGHT and HitStop.CRITICAL < HitStop.HEAVY,
		"un critique fige plus qu'un coup normal, moins qu'une mise à mort")

	var player := room.get_node_or_null("Player") as Player
	check(player != null, "le joueur est présent pour le test de contact")
	var contact_enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	contact_enemy.max_health = 10
	room.add_child(contact_enemy)
	await physics_frame
	check(contact_enemy.contact_recoil_force > 0.0, "l'ennemi a un recul au contact")
	check(not contact_enemy.is_recoiling(), "l'ennemi posé loin du joueur ne recule pas")

	# Le joueur auto-attaque tout ennemi du groupe « enemies » à portée : on en sort
	# celui-ci pour isoler le recul du contact de celui de l'attaque.
	contact_enemy.remove_from_group(&"enemies")
	var player_health_before := player.current_health
	var contact_start := player.global_position
	contact_enemy.global_position = player.global_position
	# Les chevauchements d'Area2D ne sont connus qu'après un pas de physique.
	await physics_frame
	await physics_frame
	check(player.current_health < player_health_before, "l'ennemi au contact blesse le joueur")
	check(contact_enemy.is_recoiling(), "toucher le joueur repousse l'ennemi, il ne reste pas collé")
	await physics_frame
	await physics_frame
	check(
		contact_enemy.global_position.distance_to(contact_start) > 4.0,
		"le recul au contact écarte réellement l'ennemi du joueur"
	)

	# Le multiplicateur critique doit être réellement supérieur au coup normal.
	check(player.critical_recoil_multiplier > 1.0, "un critique repousse plus fort qu'un coup normal")

	# --- Marche, course et recul du joueur ---
	check(player.walk_speed < player.move_speed, "la marche est plus lente que la course")
	check(player.start_acceleration < player.acceleration, "le démarrage est plus progressif que la relance")
	player.always_run = false
	check(is_equal_approx(player.get_current_move_speed(), player.walk_speed),
		"au Village, sans commande de course, le joueur marche")

	# En expédition on ne marche plus : on charge.
	player.always_run = true
	check(player.wants_to_run(), "en expédition le personnage court en permanence")
	check(is_equal_approx(player.get_current_move_speed(), player.move_speed),
		"la marche n'existe pas en expédition")
	player.always_run = false
	check(InputMap.has_action(&"sprint"), "une touche dédiée déclenche la course")

	# Mise en marche : un très court temps mort au départ depuis l'arrêt.
	check(player.movement_startup_delay > 0.0, "un temps de mise en marche est prévu")
	check(player.movement_startup_delay <= 0.15, "le temps de mise en marche reste discret")
	player.velocity = Vector2.ZERO
	player.set_touch_movement_intent(Vector2.ZERO)
	await physics_frame
	player.set_touch_movement_intent(Vector2.RIGHT)
	await physics_frame
	check(player.is_starting_to_move(), "partir de l'arrêt déclenche la mise en marche")
	var startup_speed := player.velocity.length()
	check(startup_speed < player.walk_speed * 0.5, "le personnage s'ébranle avant d'avancer vraiment")
	await create_timer(player.movement_startup_delay + 0.25, true, false, true).timeout
	await physics_frame
	check(not player.is_starting_to_move(), "la mise en marche se termine d'elle-même")
	check(player.velocity.length() > startup_speed, "une fois lancé, le personnage accélère")

	# Relâcher puis reprendre en plein mouvement ne doit pas recoller le personnage.
	player.set_touch_movement_intent(Vector2.ZERO)
	await physics_frame
	player.set_touch_movement_intent(Vector2.RIGHT)
	await physics_frame
	check(not player.is_starting_to_move(), "reprendre en plein mouvement ne rejoue pas la mise en marche")
	player.set_touch_movement_intent(Vector2.ZERO)
	player.velocity = Vector2.ZERO

	var player_visual := room.get_node_or_null("Player/PlaceholderVisual") as Polygon2D
	var visual_rest := player_visual.position
	var body_rest := player.global_position
	player.apply_self_kickback(Vector2.RIGHT, 8.0)
	check(player.is_kicking_back(), "porter un coup secoue le joueur en arrière")
	check(player_visual.position != visual_rest, "le recul du joueur se voit sur son visuel")
	check(player.global_position.is_equal_approx(body_rest),
		"le recul ne déplace pas le corps : le joueur ne sort pas de sa propre portée")

	# --- Mise à mort brutale ---
	var brutal := ENEMY_SCENE.instantiate() as EnemyBasic
	brutal.max_health = 1
	brutal.shear_chance = 1.0
	brutal.remove_from_group(&"enemies")
	room.add_child(brutal)
	await physics_frame
	brutal.set_hit_direction(Vector2.RIGHT)
	brutal.take_damage(1)
	await process_frame
	var sheared := 0
	for child in room.get_children():
		if child is ShearedRemains:
			sheared += 1
	check(sheared == 1, "une mise à mort brutale tranche la silhouette en deux")

	# Variante : l'ennemi part entier dans le décor.
	var flung := ENEMY_SCENE.instantiate() as EnemyBasic
	flung.max_health = 1
	flung.shear_chance = 0.0
	flung.launch_chance = 1.0
	flung.remove_from_group(&"enemies")
	room.add_child(flung)
	await physics_frame
	flung.set_hit_direction(Vector2.RIGHT)
	flung.take_damage(1)
	await process_frame
	var launched := 0
	var still_sheared := 0
	for child in room.get_children():
		if child is LaunchedRemains:
			launched += 1
		elif child is ShearedRemains:
			still_sheared += 1
	check(launched == 1, "une mise à mort par projection envoie l'ennemi entier dans le décor")
	check(still_sheared == 1, "projection et découpe ne surviennent jamais sur le même coup")
	check(HitStop.BRUTAL > HitStop.HEAVY, "une mise à mort brutale suspend le temps plus longtemps")
	var normal_enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	check(normal_enemy.shear_chance > 0.0 and normal_enemy.shear_chance < 0.5,
		"le cisaillement reste rare")
	normal_enemy.queue_free()

	# --- Variété de la tranche d'attaque ---
	var slash := room.get_node_or_null("Player/AttackVisual") as AttackSlashVisual
	check(slash != null, "la tranche d'attaque est générée par code")
	slash.play(0.12, true, false, false)
	var first_swing: float = slash._swing
	var normal_radius: float = slash._radius
	var normal_thickness: float = slash._thickness
	slash.play(0.12, true, false, false)
	check(slash._swing != first_swing, "deux coups de suite partent de côtés opposés")

	slash.play(0.12, true, true, false)
	check(slash._thickness > normal_thickness, "un critique trace une tranche plus épaisse")
	check(slash._radius > normal_radius, "un critique porte plus loin")

	slash.play(0.12, false, false, false)
	check(slash._radius < normal_radius, "un coup dans le vide trace une tranche plus courte")
	check(slash._opacity < 1.0, "un coup dans le vide trace une tranche plus discrète")

	slash.play(0.12, true, false, true)
	check(slash._radius > normal_radius, "une mise à mort va au bout du geste")
	slash.hide()

	# --- Nature des coups : tirage aléatoire, sans série répétitive ---
	check(
		player.get_attack_range_for_form(AttackSlashVisual.Form.PIERCE)
		> player.get_attack_range_for_form(AttackSlashVisual.Form.SLASH),
		"l'estoc va chercher plus loin que la taille"
	)
	# Le coup tiré doit rester le même tant qu'il n'est pas parti, sinon on viserait
	# avec une allonge qui ne correspond pas au geste joué.
	var pending := player.get_next_attack_form()
	check(player.get_next_attack_form() == pending, "le coup à venir ne change pas entre deux lectures")

	var seen := {}
	var longest_streak := 0
	var current_streak := 0
	var previous := -1
	for i in 400:
		var form := player.get_next_attack_form()
		seen[form] = true
		current_streak = current_streak + 1 if form == previous else 1
		longest_streak = maxi(longest_streak, current_streak)
		previous = form
		player._consume_attack_form(form)
	check(seen.size() == 2, "les deux natures de coup sortent au hasard")
	check(longest_streak > 1, "le hasard laisse passer de courtes répétitions")
	check(
		longest_streak <= player.max_same_form_streak,
		"aucune série ne dépasse la limite : pas d'enchaînement mécanique"
	)

	# La pointe d'estoc est plus longue et plus resserrée que la taille.
	slash.play(0.12, true, false, false, AttackSlashVisual.Form.SLASH)
	var slash_span: float = slash._span
	var slash_reach: float = slash._radius
	slash.play(0.12, true, false, false, AttackSlashVisual.Form.PIERCE)
	check(slash._span < slash_span, "l'estoc est bien plus resserré que la taille")
	check(slash._radius > slash_reach, "l'estoc porte plus loin que la taille")
	slash.hide()

	# --- Caméra : resserrée au Village, ouverture lointaine en expédition ---
	var camera := player.camera_shake
	check(camera.hub_zoom_multiplier > 1.0, "la caméra se rapproche au Village")
	check(
		camera.expedition_intro_zoom_multiplier > 1.0,
		"l'expédition s'ouvre collée au personnage, plus près que la vue de jeu"
	)
	check(camera.expedition_intro_duration > 0.5, "le recul d'ouverture prend son temps")

	camera.set_zoom_multiplier(1.0, 0.0)
	var base_zoom := camera.zoom
	camera.enter_hub_view(true)
	check(camera.zoom > base_zoom, "la vue du Village est plus rapprochée que la vue de jeu")

	camera.play_expedition_intro()
	await process_frame
	check(camera.zoom > base_zoom, "l'expédition démarre au plus près du personnage")
	check(camera.is_zoom_moving(), "la caméra recule d'elle-même après l'ouverture")
	await create_timer(camera.expedition_intro_duration + 0.4, true, false, true).timeout
	check(
		camera.zoom.is_equal_approx(base_zoom),
		"le mouvement d'ouverture s'achève sur la vue de jeu normale"
	)

	# --- Butin : les ennemis abattus lâchent des perles, créditées aussitôt ---
	check(player.pearls_per_kill > 0, "un ennemi abattu lâche au moins une perle")
	var loot_enemy := ENEMY_SCENE.instantiate() as EnemyBasic
	loot_enemy.max_health = 1
	loot_enemy.shear_chance = 0.0
	loot_enemy.launch_chance = 0.0
	loot_enemy.remove_from_group(&"enemies")
	room.add_child(loot_enemy)
	await physics_frame
	loot_enemy.global_position = player.global_position + Vector2(30.0, 0.0)
	var pearls_before := player.memory_pearl_count
	player.damage_enemy(loot_enemy, 5, Vector2.RIGHT)
	check(
		player.memory_pearl_count >= pearls_before + player.pearls_per_kill,
		"les perles sont créditées sans ramassage"
	)

	# --- Surgissement : l'ennemi sort du sol avant d'être actif ---
	var rising := ENEMY_SCENE.instantiate() as EnemyBasic
	rising.max_health = 3
	rising.remove_from_group(&"enemies")
	room.add_child(rising)
	rising.global_position = player.global_position + Vector2(200.0, 0.0)
	rising.begin_emergence()
	check(rising.is_emerging(), "un ennemi qui apparaît commence par surgir du sol")
	check(not rising.take_damage(1), "un ennemi qui surgit ne peut pas encore être frappé")
	check(rising.current_health == 3, "et n'a donc rien encaissé")
	await create_timer(rising.emergence_duration + 0.3, true, false, true).timeout
	await physics_frame
	check(not rising.is_emerging(), "le surgissement se termine de lui-même")
	check(rising.take_damage(1), "une fois sorti, l'ennemi encaisse normalement")
	rising.queue_free()

	HitStop.reset()
	if failures.is_empty():
		print("IMPACT VALIDATION PASSED")
		quit(0)
	else:
		print("IMPACT FAILED: %d failure(s)" % failures.size())
		quit(1)
