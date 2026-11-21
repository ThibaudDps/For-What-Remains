class_name SlotItemPresenter
extends RefCounted

const SLOT_ITEM_SCENE := preload("res://scenes/ui/ArtifactSlotItem.tscn")
const MARK_COLOR := Color(0.12, 0.12, 0.12, 1.0)


static func create_visual() -> Control:
	return SLOT_ITEM_SCENE.instantiate() as Control


static func create_equipment_preview(item: EquipmentDefinition) -> Control:
	var preview := create_visual()
	show_equipment(preview, item)
	return preview


static func create_unidentified_preview() -> Control:
	var preview := create_visual()
	show_unidentified(preview)
	return preview


static func clear(item_visual: Control) -> void:
	var icon := item_visual.get_node("Icon") as TextureRect
	icon.texture = null
	icon.hide()
	(item_visual.get_node("ObjectSquare") as ColorRect).hide()
	(item_visual.get_node("RarityMark") as RarityMark).hide()
	(item_visual.get_node("Count") as Label).text = ""
	item_visual.hide()


static func show_equipment(
	item_visual: Control,
	item: EquipmentDefinition,
	count_text := ""
) -> void:
	if item == null:
		clear(item_visual)
		return
	var icon := item_visual.get_node("Icon") as TextureRect
	icon.texture = item.icon
	icon.visible = item.icon != null
	(item_visual.get_node("ObjectSquare") as ColorRect).visible = item.icon == null
	var rarity_mark := item_visual.get_node("RarityMark") as RarityMark
	rarity_mark.show()
	rarity_mark.rarity = item.rarity
	rarity_mark.mark_color = MARK_COLOR
	(item_visual.get_node("Count") as Label).text = count_text
	item_visual.show()


static func show_unidentified(item_visual: Control, count_text := "") -> void:
	var icon := item_visual.get_node("Icon") as TextureRect
	icon.texture = null
	icon.hide()
	(item_visual.get_node("ObjectSquare") as ColorRect).show()
	(item_visual.get_node("RarityMark") as RarityMark).hide()
	(item_visual.get_node("Count") as Label).text = count_text
	item_visual.show()
