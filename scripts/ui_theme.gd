class_name UITheme
extends RefCounted

const COL_BG := Color("#1a1512")
const COL_PAPER := Color("#e6d5b8")
const COL_PAPER_LIGHT := Color("#fdfaf1")
const COL_INK := Color("#2a1f1a")
const COL_INK_SOFT := Color("#4a3b2f")
const COL_HIGHLIGHT := Color("#8b2635")
const COL_HIGHLIGHT_DARK := Color("#6e1d29")
const COL_BORDER := Color("#5d4037")
const COL_GOLD := Color("#d4af37")
const COL_PLAQUE := Color("#1c100b")
const COL_SUCCESS := Color("#2e7d32")
const COL_MUTED := Color("#7a6a5c")

const FONT_PATH := "res://assets/fonts/ma_kai.ttf"

static var _font_serif: Font
static var _font_kai: Font

static func _bundled_font() -> Font:
	if ResourceLoader.exists(FONT_PATH):
		return load(FONT_PATH) as Font
	return null

static func get_serif_font() -> Font:
	if _font_serif == null:
		var bundled := _bundled_font()
		if bundled != null:
			_font_serif = bundled
		else:
			var sf := SystemFont.new()
			sf.font_names = PackedStringArray([
				"Weibei TC", "Xingkai TC", "Baoli TC", "Songti TC", "Kaiti TC", "BiauKai", "Noto Serif TC", "PingFang TC", "serif"
			])
			_font_serif = sf
	return _font_serif

static func get_kai_font() -> Font:
	if _font_kai == null:
		var bundled := _bundled_font()
		if bundled != null:
			_font_kai = bundled
		else:
			var sf := SystemFont.new()
			sf.font_names = PackedStringArray([
				"Xingkai TC", "Kaiti TC", "BiauKai", "STKaiti", "Weibei TC", "Kaiti", "TW-Kai", "PingFang TC", "serif"
			])
			_font_kai = sf
	return _font_kai

static func make_parchment_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COL_PAPER
	sb.border_color = COL_BORDER
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(4)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 18
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 28
	sb.content_margin_bottom = 28
	return sb

static func make_seal_button(text: String, size_px: int = 84) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(size_px, size_px)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", get_serif_font())
	btn.add_theme_font_size_override("font_size", 17)
	btn.add_theme_color_override("font_color", COL_PAPER)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", COL_GOLD)

	var normal := StyleBoxFlat.new()
	normal.bg_color = COL_HIGHLIGHT
	normal.border_color = Color(1, 1, 1, 0.25)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(int(float(size_px) * 0.5))
	normal.shadow_color = Color(0, 0, 0, 0.35)
	normal.shadow_size = 8

	var hover := normal.duplicate()
	hover.bg_color = Color("#a02e3f")

	var pressed := normal.duplicate()
	pressed.bg_color = COL_HIGHLIGHT_DARK

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var sh := load("res://shaders/seal_glow.gdshader") as Shader
	if sh:
		var mat := ShaderMaterial.new()
		mat.shader = sh
		mat.set_shader_parameter("glow_intensity", 0.12)
		mat.set_shader_parameter("sheen_strength", 0.24)
		mat.set_shader_parameter("boost", 0.0)
		btn.material = mat
		btn.mouse_entered.connect(func():
			var cur := float(mat.get_shader_parameter("boost"))
			var tw := btn.create_tween()
			tw.tween_method(func(v: float): mat.set_shader_parameter("boost", v), cur, 0.65, 0.18)
		)
		btn.mouse_exited.connect(func():
			var cur := float(mat.get_shader_parameter("boost"))
			var tw := btn.create_tween()
			tw.tween_method(func(v: float): mat.set_shader_parameter("boost", v), cur, 0.0, 0.22)
		)
	return btn

static func make_ancient_button(text: String, bg: Color = COL_HIGHLIGHT, fg: Color = COL_PAPER, radius: int = 6) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(200, 46)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", get_kai_font())
	btn.add_theme_font_size_override("font_size", 19)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)

	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = COL_BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(radius)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10

	var hover := normal.duplicate()
	hover.bg_color = bg.lightened(0.08)

	var pressed := normal.duplicate()
	pressed.bg_color = bg.darkened(0.12)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return btn

static func make_input(placeholder: String, _max_len: int = 20) -> LineEdit:
	var le := LineEdit.new()
	le.placeholder_text = placeholder
	# Web 匯出時中文輸入法（拼音/注音）需先輸入多個拉丁字母組字，設為 0（不限字數）以免超過 2 碼就卡住
	le.max_length = 0
	le.alignment = HORIZONTAL_ALIGNMENT_CENTER
	le.custom_minimum_size = Vector2(260, 44)
	le.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	le.add_theme_font_override("font", get_kai_font())
	le.add_theme_font_size_override("font_size", 21)
	le.add_theme_color_override("font_color", COL_INK)
	le.add_theme_color_override("font_placeholder_color", Color(0.36, 0.25, 0.21, 0.45))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(1, 1, 1, 0.55)
	normal.border_color = COL_BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 10
	normal.content_margin_right = 10

	var focus := normal.duplicate()
	focus.bg_color = Color.WHITE
	focus.border_color = COL_HIGHLIGHT
	focus.set_border_width_all(2)

	le.add_theme_stylebox_override("normal", normal)
	le.add_theme_stylebox_override("focus", focus)
	return le

static func make_label(text: String, font_size: int = 18, color: Color = COL_INK, use_serif: bool = false, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if align == HORIZONTAL_ALIGNMENT_FILL else align
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_override("font", get_serif_font() if use_serif else get_kai_font())
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	return lbl

static func make_status_header(text: String) -> Control:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	var lbl := make_label(text, 16, COL_HIGHLIGHT, true, HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(lbl)
	var line := ColorRect.new()
	line.color = Color(0.36, 0.25, 0.21, 0.25)
	line.custom_minimum_size = Vector2(0, 1)
	vb.add_child(line)
	return vb
