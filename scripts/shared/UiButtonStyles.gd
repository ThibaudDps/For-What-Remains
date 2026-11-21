extends RefCounted

const DEFAULT_BACKGROUND := Color(0.9, 0.9, 0.9, 1.0)
const HOVER_BACKGROUND := Color(0.82, 0.82, 0.82, 1.0)
const ACTIVE_BACKGROUND := Color(0.72, 0.72, 0.72, 1.0)
const ACTIVE_HOVER_BACKGROUND := Color(0.66, 0.66, 0.66, 1.0)
const DEFAULT_TEXT := Color(0.08, 0.08, 0.08, 0.86)
const HOVER_TEXT := Color(0.08, 0.08, 0.08, 1.0)
const ACTIVE_TEXT := Color(0.08, 0.08, 0.08, 1.0)
const FOCUS_TEXT := Color(0.0, 0.0, 0.0, 1.0)


static func apply(button: Button) -> void:
	button.theme_type_variation = &"ActionButton"
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override("normal", create_style(DEFAULT_BACKGROUND))
	button.add_theme_stylebox_override("hover", create_style(HOVER_BACKGROUND))
	button.add_theme_stylebox_override("pressed", create_style(ACTIVE_BACKGROUND))
	button.add_theme_stylebox_override("disabled", create_style(Color(0.96, 0.96, 0.96, 1.0)))
	button.add_theme_stylebox_override("focus", create_focus_style())
	button.add_theme_color_override("font_color", DEFAULT_TEXT)
	button.add_theme_color_override("font_focus_color", FOCUS_TEXT)
	button.add_theme_color_override("font_hover_color", HOVER_TEXT)
	button.add_theme_color_override("font_pressed_color", ACTIVE_TEXT)
	button.add_theme_color_override("font_disabled_color", Color(0.08, 0.08, 0.08, 0.28))


static func apply_tab_state(button: Button, is_active: bool) -> void:
	apply(button)
	if not is_active:
		return
	button.add_theme_stylebox_override("normal", create_style(ACTIVE_BACKGROUND))
	button.add_theme_stylebox_override("hover", create_style(ACTIVE_HOVER_BACKGROUND))
	button.add_theme_color_override("font_color", ACTIVE_TEXT)
	button.add_theme_color_override("font_hover_color", ACTIVE_TEXT)


static func create_style(background: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color(0.12, 0.12, 0.12, background.a * 0.35)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 0
	style.corner_radius_top_right = 0
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	style.content_margin_right = 8.0
	style.content_margin_left = 8.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	return style


static func create_focus_style() -> StyleBoxFlat:
	var style := create_style(HOVER_BACKGROUND)
	style.border_color = Color(0.08, 0.08, 0.08, 1.0)
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	return style
