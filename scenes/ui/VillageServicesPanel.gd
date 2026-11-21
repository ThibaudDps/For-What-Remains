class_name VillageServicesPanel
extends CanvasLayer

const UI_BUTTON_STYLES = preload("res://scripts/shared/UiButtonStyles.gd")
const MODAL_INPUT = preload("res://scripts/ui/ModalInput.gd")

@onready var dimmer: Control = $Dimmer
@onready var responsive_root: ResponsiveUiRoot = $Dimmer

var panel: Control
var title_label: Label
var service_description: Label
var close_button: Button
var pearl_count: Label
var status_label: Label
var archivist_page: Control
var chest_page: Control
var reliquary_page: Control
var unidentified_slot: EquipmentServiceSlot
var identify_button: Button
var identify_all_button: Button
var identify_button_text: Label
var identify_cost_label: Label
var identify_cost_icon: TextureRect
var identify_all_button_text: Label
var identify_all_cost_label: Label
var identify_all_cost_icon: TextureRect
var identification_content: Control
var resonance_content: Control
var resonance_label: Label
var next_upgrade_label: Label
var resonance_cost_label: Label
var upgrade_button: Button
var upgrade_button_text: Label
var upgrade_cost_icon: TextureRect
var chest_bag_grid: GridContainer
var chest_storage_grid: GridContainer
var chest_equipped_grid: GridContainer
var reliquary_bag_grid: GridContainer
var reliquary_chest_grid: GridContainer
var equipped_grid: Control
var equipped_divider: Control
var sale_basket_grid: GridContainer
var basket_label: Label
var confirm_sale_button: Button
var bag_source_button: Button
var chest_source_button: Button

var player: Player
var inventory: EquipmentInventory
var rewards: ArtifactRewardTracker
var _sale_basket: Array[Dictionary] = []
var _sale_source: StringName = &"bag"
var _active_service_kind := VillageServiceStation.ServiceKind.ARCHIVIST
var _panel_fit_queued := false


func _ready() -> void:
	dimmer.hide()
	dimmer.gui_input.connect(_on_dimmer_gui_input)
	responsive_root.layout_changed.connect(_on_layout_changed)
	get_viewport().gui_focus_changed.connect(_on_gui_focus_changed)
	bind_layout()
	call_deferred("bind_player")
	call_deferred("_prepare_initial_layout")


func _prepare_initial_layout() -> void:
	# Le premier layout de la scène peut arriver avant que le viewport et les
	# containers aient leur taille finale. On le stabilise avant toute ouverture.
	_normalize_active_layout_anchors()
	responsive_root.refresh_layout()
	await get_tree().process_frame
	_fit_panel_to_content()


func _normalize_active_layout_anchors() -> void:
	# ResponsiveUiRoot positionne cette maquette avec des coordonnées absolues.
	# Des anchors centrées sur SharedLayout lui ajoutent une seconde translation
	# au premier affichage, particulièrement visible sur le Reliquaire desktop.
	var layout := responsive_root.active_layout
	if layout == null:
		return
	layout.anchor_left = 0.0
	layout.anchor_top = 0.0
	layout.anchor_right = 0.0
	layout.anchor_bottom = 0.0


func bind_layout() -> void:
	panel = responsive_root.get_active_node(&"Panel") as Control
	title_label = responsive_root.get_active_node(&"Title") as Label
	service_description = responsive_root.get_active_node(&"ServiceDescription") as Label
	close_button = responsive_root.get_active_node(&"CloseButton") as Button
	pearl_count = responsive_root.get_active_node(&"PearlCount") as Label
	archivist_page = responsive_root.get_active_node(&"ArchivistPage") as Control
	chest_page = responsive_root.get_active_node(&"ChestPage") as Control
	reliquary_page = responsive_root.get_active_node(&"ReliquaryPage") as Control
	_bind_status_label_for_service()
	unidentified_slot = responsive_root.get_active_node(&"UnidentifiedSlot") as EquipmentServiceSlot
	identify_button = responsive_root.get_active_node(&"IdentifyButton") as Button
	identify_all_button = responsive_root.get_active_node(&"IdentifyAllButton") as Button
	identify_button_text = responsive_root.get_active_node(&"IdentifyButtonText") as Label
	identify_cost_label = responsive_root.get_active_node(&"IdentifyCostLabel") as Label
	identify_cost_icon = responsive_root.get_active_node(&"IdentifyCostIcon") as TextureRect
	identify_all_button_text = responsive_root.get_active_node(&"IdentifyAllButtonText") as Label
	identify_all_cost_label = responsive_root.get_active_node(&"IdentifyAllCostLabel") as Label
	identify_all_cost_icon = responsive_root.get_active_node(&"IdentifyAllCostIcon") as TextureRect
	identification_content = responsive_root.get_active_node(&"IdentificationContent") as Control
	resonance_content = responsive_root.get_active_node(&"ResonanceContent") as Control
	resonance_label = responsive_root.get_active_node(&"ResonanceLabel") as Label
	next_upgrade_label = responsive_root.get_active_node(&"NextUpgradeLabel") as Label
	resonance_cost_label = responsive_root.get_active_node(&"ResonanceLabel2") as Label
	upgrade_button = responsive_root.get_active_node(&"UpgradeButton") as Button
	upgrade_button_text = responsive_root.get_active_node(&"UpgradeButtonText") as Label
	upgrade_cost_icon = responsive_root.get_active_node(&"UpgradeCostIcon") as TextureRect
	chest_bag_grid = responsive_root.get_active_node(&"ChestBagGrid") as GridContainer
	chest_storage_grid = responsive_root.get_active_node(&"ChestStorageGrid") as GridContainer
	chest_equipped_grid = responsive_root.get_active_node(&"ChestEquippedGrid") as GridContainer
	reliquary_bag_grid = responsive_root.get_active_node(&"ReliquaryBagGrid") as GridContainer
	reliquary_chest_grid = responsive_root.get_active_node(&"ReliquaryChestGrid") as GridContainer
	equipped_grid = responsive_root.get_active_node(&"EquippedGrid") as Control
	equipped_divider = responsive_root.get_active_node(&"EquippedDivider") as Control
	sale_basket_grid = responsive_root.get_active_node(&"SaleBasketGrid") as GridContainer
	basket_label = responsive_root.get_active_node(&"BasketAmount") as Label
	confirm_sale_button = responsive_root.get_active_node(&"ConfirmSaleButton") as Button
	bag_source_button = responsive_root.get_active_node(&"BagSourceButton") as Button
	chest_source_button = responsive_root.get_active_node(&"ChestSourceButton") as Button
	for button: Button in [close_button, identify_button, identify_all_button, upgrade_button, confirm_sale_button, bag_source_button, chest_source_button]:
		UI_BUTTON_STYLES.apply(button)
	if not close_button.pressed.is_connected(close_services):
		close_button.pressed.connect(close_services)
	if not identify_button.pressed.is_connected(_identify_one):
		identify_button.pressed.connect(_identify_one)
	if not identify_all_button.pressed.is_connected(_identify_all):
		identify_all_button.pressed.connect(_identify_all)
	if not upgrade_button.pressed.is_connected(_upgrade_resonance):
		upgrade_button.pressed.connect(_upgrade_resonance)
	if not confirm_sale_button.pressed.is_connected(_confirm_sale):
		confirm_sale_button.pressed.connect(_confirm_sale)
	if not bag_source_button.pressed.is_connected(_show_bag_source):
		bag_source_button.pressed.connect(_show_bag_source)
	if not chest_source_button.pressed.is_connected(_show_chest_source):
		chest_source_button.pressed.connect(_show_chest_source)
	if unidentified_slot != null and not unidentified_slot.artifact_selected.is_connected(_on_service_artifact_selected):
		unidentified_slot.artifact_selected.connect(_on_service_artifact_selected)
	# Les deux maquettes ne contiennent pas forcément l'emplacement d'artéfact
	# de l'Archiviste. Les grilles, elles, doivent toujours rester reliées afin
	# que le focus d'un slot (notamment du Coffre) mette ses détails à jour.
	_bind_grid(chest_bag_grid)
	_bind_grid(chest_storage_grid)
	_bind_grid(chest_equipped_grid)
	_bind_grid(reliquary_bag_grid)
	_bind_grid(reliquary_chest_grid)
	_bind_grid(equipped_grid as GridContainer)
	_bind_grid(sale_basket_grid)
	_queue_panel_fit()


func _on_layout_changed(_is_mobile: bool, _design_size: Vector2) -> void:
	bind_layout()
	configure_service(_active_service_kind)
	refresh()


func bind_player() -> void:
	if get_parent() == null:
		return
	player = get_parent().get_node_or_null("Player") as Player
	if player == null:
		return
	inventory = player.equipment_inventory
	rewards = player.artifact_rewards
	inventory.inventory_changed.connect(_on_inventory_changed)
	player.memory_pearl_count_changed.connect(func(_count: int) -> void: refresh())
	rewards.artifacts_changed.connect(func(_count: int) -> void: refresh())
	refresh()


func open_service(service_kind: int) -> void:
	if MODAL_INPUT.has_open_modal(dimmer):
		return
	_sale_basket.clear()
	# Recalcule la maquette active avant de mesurer son contenu : sans cela la
	# première interaction peut réutiliser les dimensions temporaires du démarrage.
	_normalize_active_layout_anchors()
	responsive_root.refresh_layout()
	configure_service(service_kind)
	refresh()
	_fit_panel_to_content()
	# Le Reliquaire change fortement la largeur minimale de la frame. Le garder
	# invisible durant les deux tris de containers évite d'afficher sa taille
	# provisoire (notamment son étirement vertical) à la première ouverture.
	panel.modulate.a = 0.0
	dimmer.show()
	get_tree().paused = true
	call_deferred("_settle_open_service")


func _settle_open_service() -> void:
	# Les GridContainer puis les labels avec retour à la ligne se trient sur deux
	# frames. La seconde mesure est celle qui correspond à la frame définitive.
	await get_tree().process_frame
	_fit_panel_to_content()
	await get_tree().process_frame
	_fit_panel_to_content()
	panel.modulate.a = 1.0
	_focus_service_entry()


func _focus_service_entry() -> void:
	var active_page: Control = null
	match _active_service_kind:
		VillageServiceStation.ServiceKind.ARCHIVIST:
			active_page = archivist_page
		VillageServiceStation.ServiceKind.CHEST:
			active_page = chest_page
		VillageServiceStation.ServiceKind.RELIQUARY:
			active_page = reliquary_page
	# Même règle pour chaque service : le premier contrôle réellement visible
	# dans sa page active devient le point d'entrée de la navigation.
	MODAL_INPUT.focus_first(active_page if active_page != null else panel)


func configure_service(service_kind: VillageServiceStation.ServiceKind) -> void:
	_active_service_kind = service_kind
	_bind_status_label_for_service()
	match service_kind:
		VillageServiceStation.ServiceKind.CHEST:
			title_label.text = "COFFRE"
			service_description.text = "Déplacez vos équipements entre le Sac et le stockage."
			status_label.text = "Glissez les objets entre le Sac et le Coffre."
			show_chest()
		VillageServiceStation.ServiceKind.RELIQUARY:
			title_label.text = "RELIQUAIRE"
			service_description.text = "Vendez vos trésors contre des Perles."
			status_label.text = "Choisissez une source, puis préparez les objets à vendre."
			_sale_source = &"bag"
			show_reliquary()
		_:
			title_label.text = "ARCHIVISTE"
			service_description.text = "Identifiez les Artéfacts et augmentez votre capacité de Résonance."
			status_label.text = "Identifiez un Artéfact ou améliorez votre Résonance."
			show_archivist()


func _bind_status_label_for_service() -> void:
	# En desktop, chaque page possède son propre StatusLabel. Une recherche
	# globale retourne toujours le premier (celui du Reliquaire), qui reste
	# caché quand le Coffre est ouvert. On cherche donc d'abord dans la page
	# active ; la maquette mobile conserve, elle, un panneau partagé.
	var page: Control = null
	match _active_service_kind:
		VillageServiceStation.ServiceKind.CHEST:
			page = chest_page
		VillageServiceStation.ServiceKind.RELIQUARY:
			page = reliquary_page
		_:
			page = archivist_page
	status_label = page.find_child("StatusLabel", true, false) as Label if page != null else null
	if status_label == null:
		status_label = responsive_root.get_active_node(&"StatusLabel") as Label


func close_services() -> void:
	dimmer.hide()
	_sale_basket.clear()
	if get_tree().paused:
		get_tree().paused = false


func show_archivist() -> void:
	_set_page(archivist_page)


func show_chest() -> void:
	_set_page(chest_page)


func show_reliquary() -> void:
	_set_page(reliquary_page)


func _set_page(page: Control) -> void:
	archivist_page.visible = page == archivist_page
	chest_page.visible = page == chest_page
	reliquary_page.visible = page == reliquary_page
	refresh()
	_queue_panel_fit()


func _queue_panel_fit() -> void:
	if _panel_fit_queued:
		return
	_panel_fit_queued = true
	call_deferred("_fit_panel_to_content")


func _fit_panel_to_content() -> void:
	_panel_fit_queued = false
	if panel == null or responsive_root.active_layout == null:
		return
	var content_size := panel.get_combined_minimum_size()
	if content_size.x <= 0.0 or content_size.y <= 0.0:
		return
	# Les pages restent entièrement éditables dans leurs scènes. Le cadre les
	# enveloppe à leur taille minimale, puis son pivot au centre évite tout
	# décalage, y compris pour la maquette portrait agrandie.
	panel.anchor_left = 0.0
	panel.anchor_top = 0.0
	panel.anchor_right = 0.0
	panel.anchor_bottom = 0.0
	panel.size = content_size
	panel.pivot_offset = content_size * 0.5
	panel.position = (responsive_root.active_layout.size - content_size) * 0.5


func refresh() -> void:
	if player == null or inventory == null or rewards == null:
		return
	pearl_count.text = str(player.memory_pearl_count)
	var owned_artifact_count := inventory.get_owned_artifact_count(rewards)
	var next_artifact := inventory.get_owned_artifact_at(rewards, 0)
	var identification_cost := inventory.get_identification_cost(rewards)
	var total_identification_cost := inventory.get_total_identification_cost(rewards)
	var can_identify := (
		next_artifact != null
		and inventory.bag.size() < inventory.bag_capacity
		and player.memory_pearl_count >= identification_cost
	)
	var can_identify_all := (
		next_artifact != null
		and inventory.bag.size() < inventory.bag_capacity
		and player.memory_pearl_count >= total_identification_cost
	)
	_set_action_enabled(identify_button, can_identify)
	_set_action_enabled(identify_all_button, can_identify_all)
	if unidentified_slot != null:
		unidentified_slot.configure_artifact_stack(&"identification", next_artifact, owned_artifact_count)
		unidentified_slot.disabled = next_artifact == null
	if identify_button_text != null:
		identify_button.text = ""
		identify_button_text.text = "IDENTIFIER"
		identify_cost_label.text = str(identification_cost)
		identify_cost_icon.visible = next_artifact != null
	else:
		identify_button.text = "IDENTIFIER"
	if identify_all_button_text != null:
		identify_all_button.text = ""
		identify_all_button_text.text = "TOUT IDENTIFIER"
		identify_all_cost_label.text = str(total_identification_cost)
		identify_all_cost_icon.visible = owned_artifact_count > 0
	else:
		identify_all_button.text = "TOUT IDENTIFIER"
	var next_upgrade := inventory.get_next_resonance_upgrade()
	resonance_label.text = "Actuelle : %d" % inventory.resonance_capacity
	_set_action_enabled(
		upgrade_button,
		not next_upgrade.is_empty() and player.memory_pearl_count >= int(next_upgrade.get("cost", 0))
	)
	if next_upgrade.is_empty():
		upgrade_button.text = "MAXIMUM ATTEINT"
		if upgrade_button_text != null:
			upgrade_button_text.text = "MAXIMUM ATTEINT"
		if next_upgrade_label != null:
			next_upgrade_label.text = "RÉSONANCE MAXIMALE"
		resonance_cost_label.hide()
		if upgrade_cost_icon != null:
			upgrade_cost_icon.hide()
	else:
		var upgrade_text := "AMÉLIORER À %d" % next_upgrade.capacity
		upgrade_button.text = "" if upgrade_button_text != null else upgrade_text
		if upgrade_button_text != null:
			# Le palier est déjà lisible dans le libellé de gauche. Garder un
			# verbe court évite que le contenu runtime agrandisse le bouton par
			# rapport à sa maquette portrait.
			upgrade_button_text.text = "AMÉLIORER"
		if next_upgrade_label != null:
			next_upgrade_label.text = "PROCHAINE AMÉLIORATION : %d" % next_upgrade.capacity
		resonance_cost_label.text = str(next_upgrade.cost) if upgrade_button_text != null else "Coût : %d" % next_upgrade.cost
		resonance_cost_label.show()
		if upgrade_cost_icon != null:
			upgrade_cost_icon.show()
	_refresh_mixed_grid(
		chest_bag_grid,
		&"bag",
		&"artifact_bag",
		rewards.get_artifacts(),
		inventory.bag,
		inventory.bag_capacity
	)
	_refresh_equipped_grid(chest_equipped_grid)
	_refresh_mixed_grid(
		chest_storage_grid,
		&"chest",
		&"artifact_chest",
		inventory.artifact_chest,
		inventory.chest,
		inventory.chest_capacity
	)
	_refresh_sale_source_grid(reliquary_bag_grid, &"bag", inventory.bag, inventory.bag_capacity)
	_refresh_sale_source_grid(reliquary_chest_grid, &"chest", inventory.chest, inventory.chest_capacity)
	_refresh_equipped_grid()
	_refresh_basket_grid()
	var basket_value := 0
	for entry in _sale_basket:
		var item := entry["item"] as EquipmentDefinition
		basket_value += item.sell_value
	basket_label.text = str(basket_value)
	_set_action_enabled(confirm_sale_button, not _sale_basket.is_empty())
	reliquary_bag_grid.visible = _sale_source == &"bag"
	reliquary_chest_grid.visible = _sale_source == &"chest"
	if equipped_grid != null:
		equipped_grid.visible = true
	if equipped_divider != null:
		equipped_divider.visible = true
	bag_source_button.button_pressed = _sale_source == &"bag"
	chest_source_button.button_pressed = _sale_source == &"chest"


func _set_action_enabled(button: Button, is_enabled: bool) -> void:
	button.disabled = not is_enabled
	# Les libellés et icônes imbriqués dans les boutons ne reçoivent pas la
	# couleur disabled du thème. La modulation les grise donc avec le cadre.
	button.modulate = Color.WHITE if is_enabled else Color(1.0, 1.0, 1.0, 0.55)


func _bind_grid(grid: GridContainer) -> void:
	if grid == null:
		return
	for child in grid.get_children():
		if child is EquipmentServiceSlot:
			var slot := child as EquipmentServiceSlot
			if not slot.drop_received.is_connected(_on_slot_drop):
				slot.drop_received.connect(_on_slot_drop)
			if not slot.item_selected.is_connected(_on_service_item_selected):
				slot.item_selected.connect(_on_service_item_selected)
			if not slot.quick_transfer_requested.is_connected(_on_quick_transfer_requested):
				slot.quick_transfer_requested.connect(_on_quick_transfer_requested)
			if not slot.artifact_drop_received.is_connected(_on_artifact_slot_drop):
				slot.artifact_drop_received.connect(_on_artifact_slot_drop)
			if not slot.artifact_selected.is_connected(_on_service_artifact_selected):
				slot.artifact_selected.connect(_on_service_artifact_selected)


func _refresh_mixed_grid(
	grid: GridContainer,
	equipment_context: StringName,
	artifact_context: StringName,
	artifacts: Array[UnidentifiedArtifact],
	items: Array[EquipmentDefinition],
	capacity: int
) -> void:
	var display_index := 0
	var artifact_slot_count := 1 if not artifacts.is_empty() else 0
	for child in grid.get_children():
		if child is not EquipmentServiceSlot:
			continue
		var slot := child as EquipmentServiceSlot
		slot.visible = display_index < capacity
		if display_index == 0 and artifact_slot_count == 1:
			slot.configure_artifact_stack(artifact_context, artifacts[0], artifacts.size())
		elif display_index - artifact_slot_count < items.size():
			var item_index := display_index - artifact_slot_count
			slot.configure(equipment_context, item_index, items[item_index])
		else:
			slot.configure(equipment_context, -1, null)
		display_index += 1


func _refresh_basket_grid() -> void:
	var slot_index := 0
	for child in sale_basket_grid.get_children():
		if child is not EquipmentServiceSlot:
			continue
		var slot := child as EquipmentServiceSlot
		var item: EquipmentDefinition
		if slot_index < _sale_basket.size():
			item = _sale_basket[slot_index]["item"] as EquipmentDefinition
		slot.configure(&"sale", slot_index, item)
		slot_index += 1


func _refresh_sale_source_grid(grid: GridContainer, context: StringName, items: Array[EquipmentDefinition], capacity: int) -> void:
	var slots: Array[EquipmentServiceSlot] = []
	for child in grid.get_children():
		if child is EquipmentServiceSlot:
			slots.append(child as EquipmentServiceSlot)
	var display_index := 0
	for item_index in items.size():
		var item := items[item_index]
		if _is_in_sale_basket(context, item):
			continue
		if display_index >= slots.size():
			break
		slots[display_index].visible = display_index < capacity
		slots[display_index].configure(context, item_index, item)
		display_index += 1
	for slot_index in range(display_index, slots.size()):
		slots[slot_index].visible = slot_index < capacity
		slots[slot_index].configure(context, -1, null)


func _refresh_equipped_grid(grid: Control = equipped_grid) -> void:
	if grid == null:
		return
	var slot_index := 0
	for slot_name in EquipmentInventory.SLOT_ORDER:
		if slot_index >= grid.get_child_count():
			break
		var slot := grid.get_child(slot_index) as EquipmentServiceSlot
		if slot != null:
			var item := inventory.get_equipped(slot_name)
			if grid == equipped_grid and _is_in_sale_basket(&"equipped", item):
				item = null
			slot.configure(&"equipped", slot_index, item)
		slot_index += 1


func _is_in_sale_basket(context: StringName, item: EquipmentDefinition) -> bool:
	for entry in _sale_basket:
		if entry["storage"] == context and entry["item"] == item:
			return true
	return false


func _identify_one() -> void:
	inventory.try_identify(rewards, player)


func _identify_all() -> void:
	while inventory.get_owned_artifact_count(rewards) > 0 and inventory.bag.size() < inventory.bag_capacity:
		var next_cost := inventory.get_identification_cost(rewards)
		if next_cost <= 0 or player.memory_pearl_count < next_cost:
			break
		var previous_count := inventory.get_owned_artifact_count(rewards)
		if (
			not inventory.try_identify(rewards, player)
			or inventory.get_owned_artifact_count(rewards) >= previous_count
		):
			break


func _upgrade_resonance() -> void:
	inventory.try_upgrade_resonance(player)


func _show_bag_source() -> void:
	_sale_source = &"bag"
	refresh()


func _show_chest_source() -> void:
	_sale_source = &"chest"
	refresh()


func _on_slot_drop(
	source_context: StringName,
	source_index: int,
	target_context: StringName,
	target_index := -1
) -> void:
	if source_context == &"bag" and target_context == &"chest":
		inventory.try_store(source_index)
	elif source_context == &"equipped" and target_context == &"chest" and source_index >= 0 and source_index < EquipmentInventory.SLOT_ORDER.size():
		inventory.try_store_equipped(EquipmentInventory.SLOT_ORDER[source_index])
	elif source_context == &"equipped" and target_context == &"bag" and source_index >= 0 and source_index < EquipmentInventory.SLOT_ORDER.size():
		inventory.try_unequip(EquipmentInventory.SLOT_ORDER[source_index])
	elif target_context == &"equipped" and target_index >= 0 and target_index < EquipmentInventory.SLOT_ORDER.size():
		var target_slot := EquipmentInventory.SLOT_ORDER[target_index]
		if source_context == &"bag":
			inventory.try_equip_from_bag(source_index, target_slot)
		elif source_context == &"chest":
			inventory.try_equip_from_chest(source_index, target_slot)
	elif source_context == &"chest" and target_context == &"bag":
		var artifact_slot_count := 1 if rewards.get_artifact_count() > 0 else 0
		if inventory.bag.size() + artifact_slot_count < inventory.bag_capacity:
			inventory.try_retrieve(source_index)
	elif target_context == &"sale" and source_context in [&"bag", &"chest", &"equipped"]:
		_add_to_basket(source_context, source_index)
	elif source_context == &"sale" and target_context in [&"bag", &"chest"]:
		_return_sale_item(source_index, target_context)
	elif source_context == &"sale" and target_context == &"equipped":
		_return_sale_item(source_index, target_context)


func _on_quick_transfer_requested(source_context: StringName, source_index: int) -> void:
	match _active_service_kind:
		VillageServiceStation.ServiceKind.CHEST:
			if source_context == &"bag":
				_on_slot_drop(&"bag", source_index, &"chest")
			elif source_context == &"chest":
				_on_slot_drop(&"chest", source_index, &"bag")
			elif source_context == &"equipped" and source_index >= 0 and source_index < EquipmentInventory.SLOT_ORDER.size():
				inventory.try_store_equipped(EquipmentInventory.SLOT_ORDER[source_index])
		VillageServiceStation.ServiceKind.RELIQUARY:
			if source_context in [&"bag", &"chest", &"equipped"]:
				_add_to_basket(source_context, source_index)
			elif source_context == &"sale":
				var entry := _sale_basket[source_index] if source_index >= 0 and source_index < _sale_basket.size() else {}
				var target_context := entry.get("storage", _sale_source) as StringName
				_on_slot_drop(&"sale", source_index, target_context)


func _on_artifact_slot_drop(
	source_context: StringName,
	_source_index: int,
	target_context: StringName
) -> void:
	if source_context == &"artifact_bag" and target_context == &"chest":
		inventory.try_store_all_artifacts(rewards)
	elif source_context == &"artifact_chest" and target_context == &"bag":
		inventory.try_retrieve_all_artifacts(rewards)


func _add_to_basket(source_context: StringName, source_index: int) -> void:
	var entry: Dictionary
	if source_context == &"equipped":
		if source_index < 0 or source_index >= EquipmentInventory.SLOT_ORDER.size():
			return
		var slot_name := EquipmentInventory.SLOT_ORDER[source_index]
		var equipped_item := inventory.get_equipped(slot_name)
		if equipped_item == null:
			return
		entry = {"storage": source_context, "slot": slot_name, "item": equipped_item}
	else:
		var source: Array[EquipmentDefinition] = inventory.bag if source_context == &"bag" else inventory.chest
		if source_index < 0 or source_index >= source.size():
			return
		entry = {"storage": source_context, "item": source[source_index]}
	var already_added := false
	for basket_entry in _sale_basket:
		if basket_entry["storage"] == entry["storage"] and basket_entry["item"] == entry["item"]:
			already_added = true
			break
	if not already_added:
		_sale_basket.append(entry)
	refresh()


func _return_sale_item(basket_index: int, target_context: StringName) -> void:
	if basket_index < 0 or basket_index >= _sale_basket.size():
		return
	var entry := _sale_basket[basket_index]
	var source_context := entry["storage"] as StringName
	var item := entry["item"] as EquipmentDefinition
	var returned := source_context == target_context
	if source_context == &"equipped":
		returned = target_context == &"equipped"
	if source_context == &"chest" and target_context == &"bag":
		var chest_index := inventory.chest.find(item)
		returned = chest_index >= 0 and inventory.try_retrieve(chest_index)
	elif source_context == &"bag" and target_context == &"chest":
		var bag_index := inventory.bag.find(item)
		returned = bag_index >= 0 and inventory.try_store(bag_index)
	if returned:
		_sale_basket.remove_at(basket_index)
		refresh()


func _confirm_sale() -> void:
	for entry in _sale_basket.duplicate():
		var item := entry["item"] as EquipmentDefinition
		if entry["storage"] == &"chest":
			var chest_index := inventory.chest.find(item)
			if chest_index >= 0:
				inventory.try_sell_chest_item(chest_index, player)
		elif entry["storage"] == &"equipped":
			var slot_name := entry.get("slot", &"") as StringName
			if not slot_name.is_empty() and inventory.get_equipped(slot_name) == item:
				inventory.try_sell_equipped(slot_name, player)
		else:
			var bag_index := inventory.bag.find(item)
			if bag_index >= 0:
				inventory.try_sell_bag_item(bag_index, player)
	_sale_basket.clear()
	refresh()


func _on_inventory_changed(message: String) -> void:
	status_label.text = message
	refresh()


func _on_service_item_selected(item: EquipmentDefinition) -> void:
	status_label.text = "%s · %s\n%s · Résonance %d" % [
		item.display_name, item.get_rarity_name(), item.get_bonus_text(), item.resonance_cost,
	]


func _on_service_artifact_selected(_artifact: UnidentifiedArtifact) -> void:
	status_label.text = "Artéfact non identifié\nRendez-vous chez l’Archiviste."


func _on_gui_focus_changed(focused_control: Control) -> void:
	# Filet de sécurité pour les slots du Coffre : le focus peut être attribué
	# avant la liaison des signaux lors d'un changement de maquette responsive.
	# En écoutant le focus du viewport, le détail suit toujours le slot actif.
	if not dimmer.visible or focused_control is not EquipmentServiceSlot:
		return
	var slot := focused_control as EquipmentServiceSlot
	if slot.item != null:
		_on_service_item_selected(slot.item)
	elif slot.artifact != null:
		_on_service_artifact_selected(slot.artifact)


func _on_dimmer_gui_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_outside(event, dimmer, panel, close_services)


func _unhandled_input(event: InputEvent) -> void:
	MODAL_INPUT.dismiss_from_interact(event, dimmer, get_viewport(), close_services)
