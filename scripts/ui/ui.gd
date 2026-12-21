class_name Ui
## Shared look: colours, font and a few drawing shortcuts.

enum { LEFT, CENTER, RIGHT }

const BONE := Color("d9cfc0")
const BLOOD := Color("a3262a")

static var _font: Font


static func font() -> Font:
	if _font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Palatino", "Georgia", "serif"])
		_font = f
	return _font


static func width(text: String, size: int) -> float:
	return font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


static func text(on: CanvasItem, at: Vector2, string: String, size: int, color: Color, align := LEFT) -> void:
	if align != LEFT:
		at.x -= width(string, size) * (0.5 if align == CENTER else 1.0)
	on.draw_string_outline(font(), at, string, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(0, 0, 0, color.a * 0.75))
	on.draw_string(font(), at, string, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func bar(on: CanvasItem, rect: Rect2, share: float, color: Color) -> void:
	on.draw_rect(rect.grow(1.5), Color(0, 0, 0, 0.75))
	on.draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(share, 0.0, 1.0), rect.size.y)), color)


static func menu_button(text_value: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text_value
	b.custom_minimum_size = Vector2(420, 54)
	style_button(b, 24)
	b.pressed.connect(action)
	return b


static func style_button(b: Button, font_size: int) -> void:
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", BONE)
	b.add_theme_color_override("font_focus_color", Color("d8b65a"))
	var plain := StyleBoxFlat.new()
	plain.bg_color = Color(0, 0, 0, 0.5)
	plain.set_content_margin_all(10)
	var lit := plain.duplicate() as StyleBoxFlat
	lit.bg_color = Color(0.16, 0.1, 0.2, 0.85)
	lit.border_color = Color("d8b65a")
	lit.border_width_left = 4
	for style: String in ["normal", "pressed", "disabled"]:
		b.add_theme_stylebox_override(style, plain)
	for style: String in ["hover", "focus"]:
		b.add_theme_stylebox_override(style, lit)
	b.mouse_entered.connect(b.grab_focus)
