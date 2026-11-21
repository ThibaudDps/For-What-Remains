extends SceneTree

const RESPONSIVE_UI_SCENES: Array[PackedScene] = [
	preload("res://scenes/ui/ExpeditionHud.tscn"),
	preload("res://scenes/ui/ArtifactInventoryPanel.tscn"),
	preload("res://scenes/ui/MemoryPearlIndicator.tscn"),
	preload("res://scenes/ui/SaveIndicator.tscn"),
]

const SHARED_UI_SCENES: Array[PackedScene] = [
	preload("res://scenes/ui/ExitChoicePanel.tscn"),
	preload("res://scenes/ui/ExploreChoicePanel.tscn"),
	preload("res://scenes/ui/ExpeditionLogPanel.tscn"),
	preload("res://scenes/ui/PauseMenu.tscn"),
]
const VILLAGE_SERVICES_SCENE := preload("res://scenes/ui/VillageServicesPanel.tscn")
const VILLAGE_SERVICES_MOBILE_LAYOUT_SCENE := preload("res://scenes/ui/VillageServicesMobileLayout.tscn")

const DESKTOP_SIZE := Vector2i(960, 540)
const MOBILE_SIZE := Vector2i(540, 960)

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
	check(not ResourceLoader.exists("res://scenes/ui/previews/UiPreview.tscn"), "no separate UI preview scene exists")
	check_orientation_detection()
	for index in RESPONSIVE_UI_SCENES.size():
		await check_layout(RESPONSIVE_UI_SCENES[index], DESKTOP_SIZE, false, index)
		await check_layout(RESPONSIVE_UI_SCENES[index], MOBILE_SIZE, true, index)
	for index in SHARED_UI_SCENES.size():
		await check_shared_layout(SHARED_UI_SCENES[index], DESKTOP_SIZE, index)
		await check_shared_layout(SHARED_UI_SCENES[index], MOBILE_SIZE, index)
	await check_inventory_is_editor_authored()
	await check_mobile_service_layout()
	await check_no_local_double_zoom()
	await check_outside_press_dismisses_modals()
	await check_interact_dismisses_open_menus()
	check_controllers_do_not_place_ui()

	if failures.is_empty():
		print("CHANTIER 008 SIMPLE UI VALIDATION PASSED")
		quit(0)
	else:
		push_error("CHANTIER 008 SIMPLE UI VALIDATION FAILED: %d issue(s)" % failures.size())
		quit(1)


func check_orientation_detection() -> void:
	check(
		ProjectSettings.get_setting("display/window/handheld/orientation", -1) == DisplayServer.SCREEN_SENSOR,
		"mobile display allows sensor rotation between portrait and landscape"
	)
	check(GameResolutionScaler.is_portrait_size(MOBILE_SIZE), "portrait orientation is detected from the visible frame")
	check(not GameResolutionScaler.is_portrait_size(DESKTOP_SIZE), "landscape orientation is detected from the visible frame")
	check(
		GameResolutionScaler.get_reference_for_size(MOBILE_SIZE) == MOBILE_SIZE,
		"portrait rotation selects the portrait reference frame"
	)
	check(
		GameResolutionScaler.get_reference_for_size(DESKTOP_SIZE) == DESKTOP_SIZE,
		"landscape rotation selects the landscape reference frame"
	)


func check_layout(scene: PackedScene, size: Vector2i, expects_mobile: bool, index: int) -> void:
	var viewport := SubViewport.new()
	viewport.size = size
	root.add_child(viewport)
	var instance := scene.instantiate()
	viewport.add_child(instance)
	await process_frame
	var switcher := instance.find_child("ResponsiveRoot", true, false) as ResponsiveUiRoot
	check(switcher != null, "UI scene %d has one layout switcher" % index)
	check(switcher.desktop_layout != null and switcher.mobile_layout != null, "UI scene %d exposes DesktopLayout and MobileLayout" % index)
	check(switcher.is_mobile == expects_mobile, "UI scene %d chooses the expected layout" % index)
	check(switcher.mobile_layout.visible == expects_mobile, "UI scene %d toggles only layout visibility" % index)
	check(switcher.desktop_layout.visible != expects_mobile, "UI scene %d keeps the other layout hidden" % index)
	if index == 2 or index == 3:
		var passive_controls := instance.find_children("*", "Control", true, false)
		check(
			passive_controls.all(func(node: Node) -> bool: return (node as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE),
			"passive indicator %d cannot intercept HUD or world touches" % index
		)
	if index == 0:
		var hud := instance as ExpeditionHud
		check(switcher.active_layout.size == Vector2(size), "HUD %s fills its visible frame without centered dead space" % ("mobile" if expects_mobile else "desktop"))
		check(switcher.active_layout.pivot_offset == switcher.active_layout.size * 0.5, "HUD %s keeps a centered scale pivot" % ("mobile" if expects_mobile else "desktop"))
		check(hud.pause_button != null and hud.pause_button.mouse_filter == Control.MOUSE_FILTER_STOP, "HUD %s pause button consumes tap input before the world" % ("mobile" if expects_mobile else "desktop"))
		var safe_margin := switcher.get_active_node(&"SafeMargin") as Control
		var hud_area := switcher.get_active_node(&"HudArea") as Control
		check(
			safe_margin.mouse_filter == Control.MOUSE_FILTER_PASS and hud_area.mouse_filter == Control.MOUSE_FILTER_PASS,
			"HUD %s lets touches outside buttons reach the game" % ("mobile" if expects_mobile else "desktop")
		)
		if expects_mobile:
			check(hud.log_button.custom_minimum_size.y >= 56.0, "mobile HUD action buttons use a thumb-sized height")
		check(not hud.pause_button.visible and not hud.bottom_actions.visible, "HUD buttons stay hidden when touch controls are disabled")
		hud.set_mobile_controls_visible(true)
		check(hud.pause_button.visible and hud.bottom_actions.visible, "HUD buttons remain available to touch devices in either orientation")
	viewport.queue_free()
	await process_frame


func check_shared_layout(scene: PackedScene, size: Vector2i, index: int) -> void:
	var viewport := SubViewport.new()
	viewport.size = size
	root.add_child(viewport)
	var instance := scene.instantiate()
	viewport.add_child(instance)
	await process_frame
	var shared := instance.find_child("SharedLayout", true, false) as Control
	check(instance.find_child("ResponsiveRoot", true, false) == null, "shared modal %d has no responsive switcher" % index)
	check(shared != null, "shared modal %d exposes one editable SharedLayout" % index)
	check(shared.anchor_right == 1.0 and shared.anchor_bottom == 1.0, "shared modal %d fills desktop and mobile frames" % index)
	viewport.queue_free()
	await process_frame


func check_inventory_is_editor_authored() -> void:
	var viewport := SubViewport.new()
	viewport.size = MOBILE_SIZE
	root.add_child(viewport)
	var inventory := RESPONSIVE_UI_SCENES[1].instantiate() as ArtifactInventoryPanel
	viewport.add_child(inventory)
	await process_frame
	var switcher := inventory.responsive_root
	var panel := switcher.mobile_layout.find_child("InventoryPanel", true, false) as PanelContainer
	var equipment := switcher.mobile_layout.find_child("EquipmentSection", true, false) as Control
	var bag := switcher.mobile_layout.find_child("BagSection", true, false) as Control
	var slots := switcher.mobile_layout.find_child("Slots", true, false) as GridContainer
	var equipment_slot := switcher.mobile_layout.find_child("ArmorSlot", true, false) as ColorRect
	var bag_slot := slots.get_child(0) as Button
	var bag_style := bag_slot.get_theme_stylebox("disabled") as StyleBoxFlat
	var bag_hover_style := bag_slot.get_theme_stylebox("hover") as StyleBoxFlat
	check(panel.size.x < MOBILE_SIZE.x and panel.size.y < MOBILE_SIZE.y, "mobile inventory keeps its authored non-fullscreen frame")
	check(bag.get_parent() is VBoxContainer and equipment.get_parent() == bag.get_parent(), "mobile inventory has its own vertical composition")
	check(slots.get_child_count() == 18, "all 18 bag slots are editable nodes in the scene")
	check(bag_style.bg_color == equipment_slot.color, "bag and equipment slots use the same background color")
	check(
		not bag_slot.disabled
		and bag_hover_style.bg_color != bag_style.bg_color
		and bag_hover_style.border_width_left == 1,
		"empty inventory slots keep a visible hover without becoming gameplay actions"
	)
	check(bag_style.corner_radius_top_left == 0 and bag_style.corner_radius_top_right == 0 and bag_style.corner_radius_bottom_left == 0 and bag_style.corner_radius_bottom_right == 0, "bag slots have square corners")
	check(inventory.find_child("BodyScroll", true, false) == null, "inventory needs no scroll container")
	viewport.queue_free()
	await process_frame


func check_mobile_service_layout() -> void:
	var viewport := SubViewport.new()
	viewport.size = MOBILE_SIZE
	root.add_child(viewport)
	var services := VILLAGE_SERVICES_SCENE.instantiate() as VillageServicesPanel
	viewport.add_child(services)
	await process_frame
	var mobile_layout := services.responsive_root.mobile_layout
	var panel := mobile_layout.find_child("Panel", true, false) as PanelContainer
	var storage_columns := mobile_layout.find_child("StorageColumns", true, false) as Control
	check(services.responsive_root.is_mobile and services.responsive_root.active_layout == mobile_layout, "Village services select their portrait canvas")
	check(VILLAGE_SERVICES_MOBILE_LAYOUT_SCENE != null, "Village services expose a separate editable portrait scene")
	check(panel.size.x < MOBILE_SIZE.x and panel.size.y < MOBILE_SIZE.y, "portrait service frame keeps authored breathing room")
	check(panel.position + panel.size * 0.5 == mobile_layout.size * 0.5, "portrait service frame stays centered around its content")
	check(storage_columns is VBoxContainer, "portrait Chest stacks Bag and storage vertically")
	check(
		mobile_layout.find_child("ArchivistPage", true, false) != null
		and mobile_layout.find_child("ChestPage", true, false) != null
		and mobile_layout.find_child("ReliquaryPage", true, false) != null,
		"portrait canvas duplicates all three Village services"
	)
	check(services.close_button.custom_minimum_size.y >= 48.0, "portrait services expose a thumb-sized close action")
	check(
		mobile_layout.find_child("NextUpgradeLabel", true, false) is Label,
		"portrait Archivist exposes the next Resonance improvement label"
	)
	check(
		mobile_layout.find_child("UpgradeCostIcon", true, false) is TextureRect,
		"portrait Resonance upgrade button contains its Pearl cost icon"
	)
	check(
		(services.chest_bag_grid.get_theme_constant("h_separation") == 6)
		and (services.chest_bag_grid.get_theme_constant("v_separation") == 6)
		and (services.chest_bag_grid.get_child(0) as Control).custom_minimum_size == Vector2(44, 44),
		"mobile service grids use the shared inventory slot format"
	)
	services.configure_service(VillageServiceStation.ServiceKind.CHEST)
	check(services.chest_page.visible and services.title_label.text == "COFFRE", "portrait service bindings drive the active service page")
	viewport.size = DESKTOP_SIZE
	await process_frame
	check(
		not services.responsive_root.is_mobile
		and services.chest_page.visible
		and services.title_label.text == "COFFRE",
		"rotating an open service preserves its active page"
	)
	viewport.queue_free()
	await process_frame


func check_no_local_double_zoom() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(800, 450)
	root.add_child(viewport)
	var hud := RESPONSIVE_UI_SCENES[0].instantiate()
	viewport.add_child(hud)
	await process_frame
	var switcher := hud.find_child("ResponsiveRoot", true, false) as ResponsiveUiRoot
	check(switcher.desktop_layout.scale == Vector2.ONE, "UI adds no second zoom over the global game scaler")
	viewport.queue_free()
	await process_frame


func check_outside_press_dismisses_modals() -> void:
	var modal_scenes: Array[PackedScene] = [
		RESPONSIVE_UI_SCENES[1],
		SHARED_UI_SCENES[0],
		SHARED_UI_SCENES[1],
		SHARED_UI_SCENES[2],
		SHARED_UI_SCENES[3],
	]
	for index in modal_scenes.size():
		var viewport := SubViewport.new()
		viewport.size = DESKTOP_SIZE
		root.add_child(viewport)
		var instance := modal_scenes[index].instantiate()
		viewport.add_child(instance)
		await process_frame
		var dimmer := instance.get_node("Dimmer") as Control
		dimmer.show()
		var outside_press := InputEventMouseButton.new()
		outside_press.button_index = MOUSE_BUTTON_LEFT
		outside_press.pressed = true
		outside_press.position = Vector2.ZERO
		outside_press.global_position = Vector2.ZERO
		instance.call("_on_dimmer_gui_input", outside_press)
		check(dimmer.visible, "modal %d keeps blocking gameplay until the outside click is released" % index)
		var outside_release := InputEventMouseButton.new()
		outside_release.button_index = MOUSE_BUTTON_LEFT
		outside_release.pressed = false
		outside_release.position = Vector2.ZERO
		outside_release.global_position = Vector2.ZERO
		instance.call("_on_dimmer_gui_input", outside_release)
		check(not dimmer.visible, "modal %d closes after a complete click outside its window" % index)
		viewport.queue_free()
		await process_frame

	var touch_viewport := SubViewport.new()
	touch_viewport.size = DESKTOP_SIZE
	root.add_child(touch_viewport)
	var pause_menu := SHARED_UI_SCENES[3].instantiate()
	touch_viewport.add_child(pause_menu)
	await process_frame
	var pause_dimmer := pause_menu.get_node("Dimmer") as Control
	pause_dimmer.show()
	var outside_touch := InputEventScreenTouch.new()
	outside_touch.pressed = true
	outside_touch.position = Vector2.ZERO
	pause_menu.call("_on_dimmer_gui_input", outside_touch)
	check(pause_dimmer.visible, "an outside touch keeps the modal blocker active while held")
	var outside_touch_release := InputEventScreenTouch.new()
	outside_touch_release.pressed = false
	outside_touch_release.position = Vector2.ZERO
	pause_menu.call("_on_dimmer_gui_input", outside_touch_release)
	check(not pause_dimmer.visible, "releasing an outside touch closes the modal")
	touch_viewport.queue_free()
	await process_frame


func check_interact_dismisses_open_menus() -> void:
	var menu_scenes: Array[PackedScene] = [
		RESPONSIVE_UI_SCENES[1],
		SHARED_UI_SCENES[0],
		SHARED_UI_SCENES[1],
		SHARED_UI_SCENES[2],
		SHARED_UI_SCENES[3],
		VILLAGE_SERVICES_SCENE,
	]
	for index in menu_scenes.size():
		var instance := menu_scenes[index].instantiate()
		root.add_child(instance)
		await process_frame
		var dimmer := instance.get_node("Dimmer") as Control
		dimmer.show()
		var interact_press := InputEventAction.new()
		interact_press.action = &"interact"
		interact_press.pressed = true
		instance.call("_unhandled_input", interact_press)
		check(not dimmer.visible, "pressing E closes open menu %d" % index)
		instance.queue_free()
		await process_frame


func check_controllers_do_not_place_ui() -> void:
	for path in ["res://scenes/ui/ArtifactInventoryPanel.gd", "res://scenes/ui/ExpeditionHud.gd"]:
		var source := FileAccess.get_file_as_string(path)
		check("offset_left =" not in source and "custom_minimum_size =" not in source, "%s does not resize scene nodes" % path.get_file())
