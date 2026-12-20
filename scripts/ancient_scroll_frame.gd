class_name AncientScrollFrame
extends Control

signal unroll_finished
signal roll_toggled(is_open: bool)

const SCROLL_W := 500.0
const ROLLER_H := 32.0
const FULL_BODY_H := 740.0
const TOTAL_H := ROLLER_H + FULL_BODY_H + ROLLER_H

var is_open: bool = true
var _unroll_progress: float = 1.0
var _unroll_tween: Tween

var _top_roller: Control
var _bottom_roller: Control
var _scroll_clip: Control
var _scroll_canvas: Control
var _stage_host: Control
var _toggle_btn: Button

func _init() -> void:
	custom_minimum_size = Vector2(SCROLL_W, TOTAL_H)
	size = Vector2(SCROLL_W, TOTAL_H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	_build_scroll_ui()
	set_unroll_progress(1.0)

func _build_scroll_ui() -> void:
	# 1. 中間展開剪裁區（從 0 到 FULL_BODY_H）
	_scroll_clip = Control.new()
	_scroll_clip.position = Vector2(0, ROLLER_H - 4.0)
	_scroll_clip.size = Vector2(SCROLL_W, FULL_BODY_H + 8.0)
	_scroll_clip.clip_contents = true
	_scroll_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scroll_clip)

	# 固定尺寸畫布，展開時不擠壓內部排版
	_scroll_canvas = Control.new()
	_scroll_canvas.position = Vector2.ZERO
	_scroll_canvas.size = Vector2(SCROLL_W, FULL_BODY_H + 8.0)
	_scroll_canvas.custom_minimum_size = Vector2(SCROLL_W, FULL_BODY_H + 8.0)
	_scroll_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_clip.add_child(_scroll_canvas)

	# 外層綾裱錦緞邊框（古畫卷軸雙層裝裱）
	var silk_outer := Panel.new()
	silk_outer.set_anchors_preset(Control.PRESET_FULL_RECT)
	silk_outer.offset_left = 18.0
	silk_outer.offset_right = -18.0
	silk_outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var silk_sb := StyleBoxFlat.new()
	silk_sb.bg_color = Color(0.76, 0.67, 0.51, 0.94) # 淡金綾裱
	silk_sb.border_color = Color(0.56, 0.42, 0.24, 0.90)
	silk_sb.border_width_left = 2
	silk_sb.border_width_right = 2
	silk_sb.shadow_color = Color(0, 0, 0, 0.48)
	silk_sb.shadow_size = 16
	silk_outer.add_theme_stylebox_override("panel", silk_sb)
	_scroll_canvas.add_child(silk_outer)

	# 內層古宣紙卷心（帶金絲界欄）
	var paper_inner := Panel.new()
	paper_inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	paper_inner.offset_left = 30.0
	paper_inner.offset_right = -30.0
	paper_inner.offset_top = 4.0
	paper_inner.offset_bottom = -4.0
	paper_inner.mouse_filter = Control.MOUSE_FILTER_STOP
	var paper_sb := StyleBoxFlat.new()
	paper_sb.bg_color = Color(0.925, 0.875, 0.775, 0.94)
	paper_sb.border_color = Color(0.83, 0.69, 0.22, 0.55)
	paper_sb.border_width_left = 1
	paper_sb.border_width_right = 1
	paper_inner.add_theme_stylebox_override("panel", paper_sb)
	_scroll_canvas.add_child(paper_inner)

	# 古宣紙紋理與歲月暗角疊層
	var paper_fx := ColorRect.new()
	paper_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	paper_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p_sh := load("res://shaders/parchment_vignette.gdshader") as Shader
	if p_sh:
		var p_mat := ShaderMaterial.new()
		p_mat.shader = p_sh
		paper_fx.material = p_mat
	paper_inner.add_child(paper_fx)

	# 內容安全區（讓各關卡自動垂直置中與安全邊距）
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	margin.mouse_filter = Control.MOUSE_FILTER_PASS
	paper_inner.add_child(margin)

	_stage_host = Control.new()
	_stage_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage_host.mouse_filter = Control.MOUSE_FILTER_PASS
	margin.add_child(_stage_host)

	# 2. 頂部紫檀鎏金軸桿
	_top_roller = _make_roller(true)
	_top_roller.position = Vector2(0, 0)
	add_child(_top_roller)

	# 3. 底部紫檀鎏金軸桿（隨展開進度上下滑動）
	_bottom_roller = _make_roller(false)
	_bottom_roller.position = Vector2(0, ROLLER_H + FULL_BODY_H)
	add_child(_bottom_roller)

	# 底部軸桿上的「收卷 / 展卷」小鈕
	_toggle_btn = Button.new()
	_toggle_btn.text = "▲ 收卷"
	_toggle_btn.custom_minimum_size = Vector2(74, 24)
	_toggle_btn.position = Vector2(SCROLL_W * 0.5 - 37.0, 4.0)
	_toggle_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_toggle_btn.add_theme_font_override("font", UITheme.get_kai_font())
	_toggle_btn.add_theme_font_size_override("font_size", 12)
	_toggle_btn.add_theme_color_override("font_color", Color("#f5ebd6"))
	_toggle_btn.add_theme_color_override("font_hover_color", UITheme.COL_GOLD)
	var tb_sb := StyleBoxFlat.new()
	tb_sb.bg_color = Color(0.18, 0.09, 0.06, 0.85)
	tb_sb.border_color = Color(0.83, 0.69, 0.22, 0.70)
	tb_sb.set_border_width_all(1)
	tb_sb.set_corner_radius_all(12)
	_toggle_btn.add_theme_stylebox_override("normal", tb_sb)
	_toggle_btn.add_theme_stylebox_override("hover", tb_sb)
	_toggle_btn.add_theme_stylebox_override("pressed", tb_sb)
	_toggle_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_toggle_btn.pressed.connect(func():
		if is_open:
			roll_up()
		else:
			unroll(0.55)
	)
	_bottom_roller.add_child(_toggle_btn)

func _make_roller(is_top: bool) -> Control:
	var r := Control.new()
	r.size = Vector2(SCROLL_W, ROLLER_H)
	r.custom_minimum_size = Vector2(SCROLL_W, ROLLER_H)
	r.mouse_filter = Control.MOUSE_FILTER_PASS

	# 陰影條
	var shadow := ColorRect.new()
	shadow.color = Color(0.04, 0.02, 0.01, 0.42)
	shadow.position = Vector2(18, ROLLER_H - 2 if is_top else -6)
	shadow.size = Vector2(SCROLL_W - 36, 8)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(shadow)

	# 紫檀木軸身
	var wood := Panel.new()
	wood.position = Vector2(14, 4)
	wood.size = Vector2(SCROLL_W - 28, ROLLER_H - 8)
	wood.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w_sb := StyleBoxFlat.new()
	w_sb.bg_color = Color(0.28, 0.13, 0.08, 1.0)
	w_sb.border_color = Color(0.52, 0.30, 0.16, 0.90)
	w_sb.border_width_top = 2
	w_sb.border_width_bottom = 2
	w_sb.set_corner_radius_all(6)
	w_sb.shadow_color = Color(0, 0, 0, 0.45)
	w_sb.shadow_size = 8
	wood.add_theme_stylebox_override("panel", w_sb)
	r.add_child(wood)

	# 軸身金絲高光條
	var sheen := ColorRect.new()
	sheen.color = Color(0.88, 0.72, 0.42, 0.22)
	sheen.position = Vector2(26, 9)
	sheen.size = Vector2(SCROLL_W - 52, 3)
	sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(sheen)

	# 左右鎏金軸頭
	for x_pos in [0.0, SCROLL_W - 22.0]:
		var cap := Panel.new()
		cap.position = Vector2(x_pos, 2)
		cap.size = Vector2(22, ROLLER_H - 4)
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = Color(0.76, 0.60, 0.24, 1.0)
		c_sb.border_color = Color(0.95, 0.84, 0.50, 0.95)
		c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(5)
		cap.add_theme_stylebox_override("panel", c_sb)
		r.add_child(cap)

		# 軸頭玉環
		var knob := Panel.new()
		knob.position = Vector2(-4.0 if x_pos == 0.0 else 18.0, 7)
		knob.size = Vector2(8, ROLLER_H - 14)
		knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var k_sb := StyleBoxFlat.new()
		k_sb.bg_color = Color(0.92, 0.78, 0.40, 1.0)
		k_sb.set_corner_radius_all(4)
		knob.add_theme_stylebox_override("panel", k_sb)
		cap.add_child(knob)

	return r

func get_stage_host() -> Control:
	return _stage_host

func set_unroll_progress(t: float) -> void:
	_unroll_progress = clampf(t, 0.0, 1.0)
	var body_h := FULL_BODY_H * _unroll_progress
	if _scroll_clip:
		_scroll_clip.size.y = body_h + (8.0 if _unroll_progress > 0.01 else 0.0)
	if _bottom_roller:
		_bottom_roller.position.y = ROLLER_H + body_h
	if _stage_host:
		_stage_host.modulate.a = clampf((_unroll_progress - 0.15) / 0.55, 0.0, 1.0)
	if _toggle_btn:
		_toggle_btn.text = "▲ 收卷" if _unroll_progress >= 0.5 else "▼ 展卷"

func unroll(duration: float = 0.65, play_sfx: bool = true) -> void:
	is_open = true
	if _unroll_tween and _unroll_tween.is_valid():
		_unroll_tween.kill()
	set_unroll_progress(0.0)
	if play_sfx and AudioManager.has_method("play_tick"):
		AudioManager.play_tick()
	_unroll_tween = create_tween()
	_unroll_tween.tween_method(set_unroll_progress, 0.0, 1.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_unroll_tween.finished.connect(func():
		unroll_finished.emit()
		roll_toggled.emit(true)
	)

func roll_up(duration: float = 0.42) -> void:
	is_open = false
	if _unroll_tween and _unroll_tween.is_valid():
		_unroll_tween.kill()
	if AudioManager.has_method("play_tick"):
		AudioManager.play_tick()
	_unroll_tween = create_tween()
	_unroll_tween.tween_method(set_unroll_progress, _unroll_progress, 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_unroll_tween.finished.connect(func():
		roll_toggled.emit(false)
	)
