class_name RarityMark
extends Control

@export var rarity: EquipmentDefinition.Rarity = EquipmentDefinition.Rarity.COMMON:
	set(value):
		rarity = value
		queue_redraw()
@export var mark_color := Color(0.12, 0.12, 0.12, 1.0):
	set(value):
		mark_color = value
		queue_redraw()
@export_range(1.0, 4.0, 0.5) var line_width := 2.0:
	set(value):
		line_width = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := maxf(minf(size.x, size.y) * 0.28, 3.0)
	match rarity:
		EquipmentDefinition.Rarity.COMMON:
			draw_rect(Rect2(center - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), mark_color, true)
		EquipmentDefinition.Rarity.UNCOMMON:
			var diamond := PackedVector2Array([
				center + Vector2(0.0, -radius),
				center + Vector2(radius, 0.0),
				center + Vector2(0.0, radius),
				center + Vector2(-radius, 0.0),
			])
			draw_colored_polygon(diamond, mark_color)
		EquipmentDefinition.Rarity.RARE:
			draw_arc(center, radius, 0.0, TAU, 32, mark_color, line_width, true)
		EquipmentDefinition.Rarity.ANCIENT:
			var star := PackedVector2Array([
				center + Vector2(0.0, -radius),
				center + Vector2(radius * 0.28, -radius * 0.28),
				center + Vector2(radius, 0.0),
				center + Vector2(radius * 0.28, radius * 0.28),
				center + Vector2(0.0, radius),
				center + Vector2(-radius * 0.28, radius * 0.28),
				center + Vector2(-radius, 0.0),
				center + Vector2(-radius * 0.28, -radius * 0.28),
			])
			draw_colored_polygon(star, mark_color)
		EquipmentDefinition.Rarity.ETHEREAL:
			draw_arc(center, radius, 0.25, 2.45, 16, mark_color, line_width, true)
			draw_arc(center, radius, 3.0, 5.55, 18, mark_color, line_width, true)
