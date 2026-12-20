class_name StagePage14
extends Control

signal completed
signal back_requested
signal level_changed(idx: int, bg_path: String)

const LEVEL_BGS := [
	"res://assets/images/p14_1_yuanmen.png",
	"res://assets/images/p14_2_juelu.png",
	"res://assets/images/p14_3_mingyan.png",
	"res://assets/images/p14_4_haijue.png"
]
const LEVEL_BGS_FALLBACK := [
	"res://assets/images/3.png",
	"res://assets/images/5.jpg",
	"res://assets/images/6.jpg",
	"res://assets/images/7.jpg"
]

const LEVEL_NAMES := [
	"第一景 · 圓月山門",
	"第二景 · 摩崖覺路",
	"第三景 · 名巖題刻",
	"第四景 · 海覺古石"
]

var _level_idx: int = 0
var _dots: Array[Label] = []
var _hint_labels: Array[Label] = []
var _scene_badge_lbl: Label
var _poem_lbl: Label
var _slot_row: HBoxContainer
var _cinnabar_slots: Array[PanelContainer] = []
var _excursus_box: VBoxContainer
var _excursus_title: Label
var _excursus_body: Label
var _compass_wrap: VBoxContainer
var _mini_compass: CompassRose
var _compass_lbl: Label
var _input: LineEdit
var _submit_btn: Button
var _card: PanelContainer
var _victory_overlay: ColorRect
var _victory_box: PanelContainer
var _hint_token: int = 0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	reset_stage()

func reset_stage() -> void:
	_level_idx = 0
	if _victory_overlay:
		_victory_overlay.visible = false
	_render_level(0)

func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	scroll.add_child(vb)

	var ch_lbl := UITheme.make_label("CHAPTER 14", 12, UITheme.COL_BORDER, true)
	vb.add_child(ch_lbl)

	var title := UITheme.make_label("洗滌凡心 · 靈山尋蹤", 22, UITheme.COL_HIGHLIGHT, true)
	vb.add_child(title)

	# 4-step dots
	var dots_row := HBoxContainer.new()
	dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dots_row.add_theme_constant_override("separation", 10)
	vb.add_child(dots_row)

	var cn_nums := ["一", "二", "三", "四"]
	for i in range(4):
		var d := UITheme.make_label(cn_nums[i], 13, UITheme.COL_BORDER, true)
		d.custom_minimum_size = Vector2(28, 28)
		d.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var d_sb := StyleBoxFlat.new()
		d_sb.bg_color = Color(0.36, 0.25, 0.21, 0.08)
		d_sb.border_color = UITheme.COL_BORDER
		d_sb.set_border_width_all(1)
		d_sb.set_corner_radius_all(14)
		d.add_theme_stylebox_override("normal", d_sb)
		dots_row.add_child(d)
		_dots.append(d)
		if i < 3:
			var sep := ColorRect.new()
			sep.color = Color(0.36, 0.25, 0.21, 0.3)
			sep.custom_minimum_size = Vector2(18, 1)
			sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			dots_row.add_child(sep)

	# 實景景別徽章
	_scene_badge_lbl = UITheme.make_label("", 12, UITheme.COL_HIGHLIGHT, true)
	vb.add_child(_scene_badge_lbl)

	# Puzzle card
	_card = PanelContainer.new()
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color(1, 1, 1, 0.44)
	c_sb.border_color = Color(0.36, 0.25, 0.21, 0.28)
	c_sb.set_border_width_all(1)
	c_sb.set_corner_radius_all(6)
	c_sb.set_content_margin_all(14)
	_card.add_theme_stylebox_override("panel", c_sb)
	_card.custom_minimum_size = Vector2(0, 260)
	vb.add_child(_card)

	var card_vb := VBoxContainer.new()
	card_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	card_vb.add_theme_constant_override("separation", 8)
	_card.add_child(card_vb)

	for i in range(3):
		var hl := UITheme.make_label("", 13, UITheme.COL_BORDER, true)
		hl.visible = false
		hl.modulate.a = 0.0
		card_vb.add_child(hl)
		_hint_labels.append(hl)

	_poem_lbl = UITheme.make_label("", 21, UITheme.COL_INK, false)
	card_vb.add_child(_poem_lbl)

	# 硃砂填字槽位（二字摩崖石刻補缺）
	_slot_row = HBoxContainer.new()
	_slot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_slot_row.add_theme_constant_override("separation", 14)
	card_vb.add_child(_slot_row)

	for _i in range(2):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(48, 52)
		slot.pivot_offset = Vector2(24, 26)
		var s_sb := StyleBoxFlat.new()
		s_sb.bg_color = Color(0.18, 0.12, 0.10, 0.90)
		s_sb.border_color = UITheme.COL_BORDER
		s_sb.set_border_width_all(2)
		s_sb.set_corner_radius_all(5)
		slot.add_theme_stylebox_override("panel", s_sb)
		var ch := UITheme.make_label("？", 24, Color("#e8c99b"), true)
		ch.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot.add_child(ch)
		_slot_row.add_child(slot)
		_cinnabar_slots.append(slot)

	# 古蹟考捲軸展開容器
	_excursus_box = VBoxContainer.new()
	_excursus_box.visible = false
	_excursus_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_excursus_box.pivot_offset = Vector2(180, 0)
	_excursus_box.add_theme_constant_override("separation", 8)
	card_vb.add_child(_excursus_box)

	_excursus_title = UITheme.make_label("", 18, UITheme.COL_HIGHLIGHT, true)
	_excursus_box.add_child(_excursus_title)

	_excursus_body = UITheme.make_label("", 15, UITheme.COL_INK, false, HORIZONTAL_ALIGNMENT_CENTER)
	_excursus_box.add_child(_excursus_body)

	_compass_wrap = VBoxContainer.new()
	_compass_wrap.visible = false
	_compass_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	_compass_wrap.add_theme_constant_override("separation", 4)
	_excursus_box.add_child(_compass_wrap)

	_mini_compass = CompassRose.new()
	_mini_compass.custom_minimum_size = Vector2(104, 104)
	_compass_wrap.add_child(_mini_compass)

	_compass_lbl = UITheme.make_label("", 13, UITheme.COL_HIGHLIGHT, true)
	_compass_wrap.add_child(_compass_lbl)

	# Input section
	_input = UITheme.make_input("在此奉納所見實景", 8)
	_input.text_changed.connect(_on_input_changed)
	_input.text_submitted.connect(func(_t): _check_answer())
	vb.add_child(_input)

	_submit_btn = UITheme.make_ancient_button("印證", UITheme.COL_HIGHLIGHT, UITheme.COL_PAPER, 4)
	_submit_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_submit_btn.pressed.connect(_check_answer)
	vb.add_child(_submit_btn)

	var back_btn := UITheme.make_ancient_button("← 返回上一頁", Color(0.36, 0.25, 0.21, 0.55), UITheme.COL_PAPER, 18)
	back_btn.custom_minimum_size = Vector2(150, 36)
	back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_btn.pressed.connect(func(): back_requested.emit())
	vb.add_child(back_btn)

	# Victory overlay
	_victory_overlay = ColorRect.new()
	_victory_overlay.color = Color(0.11, 0.06, 0.04, 0.96)
	_victory_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_victory_overlay.visible = false
	add_child(_victory_overlay)

	var v_center := CenterContainer.new()
	v_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_victory_overlay.add_child(v_center)

	_victory_box = PanelContainer.new()
	_victory_box.custom_minimum_size = Vector2(360, 0)
	_victory_box.pivot_offset = Vector2(180, 140)
	var v_sb := StyleBoxFlat.new()
	v_sb.bg_color = Color(0.16, 0.12, 0.10, 0.92)
	v_sb.border_color = UITheme.COL_GOLD
	v_sb.set_border_width_all(2)
	v_sb.corner_radius_top_right = 32
	v_sb.corner_radius_bottom_left = 32
	v_sb.set_content_margin_all(26)
	_victory_box.add_theme_stylebox_override("panel", v_sb)
	var v_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if v_sh:
		var v_mat := ShaderMaterial.new()
		v_mat.shader = v_sh
		v_mat.set_shader_parameter("glow_intensity", 0.12)
		v_mat.set_shader_parameter("sheen_strength", 0.28)
		_victory_box.material = v_mat
	v_center.add_child(_victory_box)

	var v_vb := VBoxContainer.new()
	v_vb.add_theme_constant_override("separation", 18)
	_victory_box.add_child(v_vb)

	v_vb.add_child(UITheme.make_label("❖ 凡心洗盡 ❖", 24, UITheme.COL_GOLD, true))
	v_vb.add_child(UITheme.make_label(
		"四處靈景之謎已被你悉數洞察！宣紙拓片爆發出耀眼的金芒，字跡逐漸隱去，顯現出一條通往最高大士閣的隱密靈光。山門已開，傳承將啟……",
		16, UITheme.COL_PAPER, false, HORIZONTAL_ALIGNMENT_FILL
	))

	var next_btn := UITheme.make_ancient_button("踏入大士山門 ↗", UITheme.COL_GOLD, UITheme.COL_PLAQUE, 20)
	next_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_btn.pressed.connect(func(): completed.emit())
	v_vb.add_child(next_btn)

func _on_input_changed(new_text: String) -> void:
	var clean := new_text.strip_edges().replace(" ", "")
	for idx in range(2):
		var slot := _cinnabar_slots[idx]
		var lbl := slot.get_child(0) as Label
		var sb := (slot.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
		if idx < clean.length():
			var ch := clean.substr(idx, 1)
			if lbl.text != ch:
				lbl.text = ch
				var tw := create_tween()
				tw.tween_property(slot, "scale", Vector2(1.14, 1.14), 0.08).set_trans(Tween.TRANS_BACK)
				tw.tween_property(slot, "scale", Vector2.ONE, 0.10)
			lbl.add_theme_color_override("font_color", Color("#ef5350"))
			sb.border_color = UITheme.COL_HIGHLIGHT
		else:
			lbl.text = "？"
			lbl.add_theme_color_override("font_color", Color("#e8c99b"))
			sb.border_color = UITheme.COL_BORDER
		slot.add_theme_stylebox_override("panel", sb)

func _resolve_level_bg(idx: int) -> String:
	var png_path: String = LEVEL_BGS[idx]
	if ResourceLoader.exists(png_path):
		return png_path
	var jpg_path := png_path.replace(".png", ".jpg")
	if ResourceLoader.exists(jpg_path):
		return jpg_path
	return LEVEL_BGS_FALLBACK[idx]

func _render_level(idx: int) -> void:
	_hint_token += 1
	var my_token := _hint_token
	var lv: Dictionary = GameData.P14_LEVELS[idx]

	if idx < LEVEL_BGS.size():
		level_changed.emit(idx, _resolve_level_bg(idx))
	if idx < LEVEL_NAMES.size() and _scene_badge_lbl:
		_scene_badge_lbl.text = "◆ %s ◆" % LEVEL_NAMES[idx]

	_excursus_box.visible = false
	_compass_wrap.visible = false
	_poem_lbl.visible = true
	_slot_row.visible = true
	_poem_lbl.text = lv["poem"]
	InkFX.reveal(_poem_lbl, 0.75, 0.05, {"edge_glow": 0.30, "sweep_span": 340.0})

	_input.editable = true
	_input.text = ""
	_on_input_changed("")
	var expected_len: int = (lv["valid"][0] as String).length()
	_input.placeholder_text = "輸入 %d 個字解鎖 (簡繁皆可)" % expected_len
	_submit_btn.disabled = false

	for i in range(4):
		var d := _dots[i]
		var sb := d.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
		if i < idx:
			sb.bg_color = UITheme.COL_BORDER
			d.add_theme_color_override("font_color", UITheme.COL_PAPER)
		elif i == idx:
			sb.bg_color = UITheme.COL_HIGHLIGHT
			d.add_theme_color_override("font_color", UITheme.COL_PAPER)
		else:
			sb.bg_color = Color(0.36, 0.25, 0.21, 0.08)
			d.add_theme_color_override("font_color", UITheme.COL_BORDER)
		d.add_theme_stylebox_override("normal", sb)

	for i in range(3):
		_hint_labels[i].text = ""
		_hint_labels[i].visible = false
		_hint_labels[i].modulate.a = 0.0
		var delay := float(i + 1) * 4.0
		get_tree().create_timer(delay).timeout.connect(func():
			if not is_inside_tree() or _hint_token != my_token or _excursus_box.visible:
				return
			_hint_labels[i].visible = true
			_hint_labels[i].text = lv["hints"][i]
			_hint_labels[i].add_theme_color_override("font_color", UITheme.COL_HIGHLIGHT if i == 2 else UITheme.COL_BORDER)
			var tw := create_tween()
			tw.tween_property(_hint_labels[i], "modulate:a", 0.95 if i == 2 else 0.72, 0.5)
		)

func _check_answer() -> void:
	if not _input.editable:
		return
	var ans := _input.text.strip_edges().replace(" ", "")
	var lv: Dictionary = GameData.P14_LEVELS[_level_idx]
	if ans in lv["valid"]:
		if lv["id"] == 2 or lv["id"] == 3:
			AudioManager.play_bell()
		else:
			AudioManager.play_chime()
		_animate_slots_success()
		get_tree().create_timer(0.42).timeout.connect(func():
			if is_inside_tree():
				_show_excursus(lv)
		)
	else:
		_shake_card()

func _animate_slots_success() -> void:
	_input.editable = false
	_submit_btn.disabled = true
	for idx in range(2):
		var slot := _cinnabar_slots[idx]
		var lbl := slot.get_child(0) as Label
		var sb := (slot.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
		sb.bg_color = Color(0.55, 0.14, 0.18, 0.95)
		sb.border_color = UITheme.COL_GOLD
		slot.add_theme_stylebox_override("panel", sb)
		lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		var tw := create_tween()
		tw.tween_interval(float(idx) * 0.09)
		tw.tween_property(slot, "scale", Vector2(1.18, 1.18), 0.14).set_trans(Tween.TRANS_BACK)
		tw.tween_property(slot, "scale", Vector2.ONE, 0.14)

func _show_excursus(lv: Dictionary) -> void:
	_hint_token += 1
	for hl in _hint_labels:
		hl.text = ""
		hl.visible = false
	_poem_lbl.visible = false
	_slot_row.visible = false

	_excursus_box.visible = true
	_excursus_box.modulate.a = 0.0
	_excursus_box.scale = Vector2(1.0, 0.08)
	var utw := create_tween()
	utw.parallel().tween_property(_excursus_box, "modulate:a", 1.0, 0.35)
	utw.parallel().tween_property(_excursus_box, "scale", Vector2.ONE, 0.48).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_excursus_title.text = lv["title"]
	InkFX.reveal(_excursus_title, 0.7, 0.1, {"edge_glow": 0.35, "sweep_span": 340.0})
	_excursus_body.text = lv["content"]
	_excursus_body.modulate.a = 0.0
	var btw := create_tween()
	btw.tween_interval(0.25)
	btw.tween_property(_excursus_body, "modulate:a", 1.0, 0.45)

	if lv["compass"] != "":
		_compass_wrap.visible = true
		_compass_lbl.text = lv["compass"]
		_mini_compass.activate_lock()
	else:
		_compass_wrap.visible = false

	var wait_sec := 6.0 if lv["compass"] != "" else 5.0
	get_tree().create_timer(wait_sec).timeout.connect(func():
		if not is_inside_tree():
			return
		_level_idx += 1
		if _level_idx < GameData.P14_LEVELS.size():
			_render_level(_level_idx)
		else:
			_show_victory_overlay()
	)

func _show_victory_overlay() -> void:
	_victory_overlay.visible = true
	_victory_overlay.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_victory_overlay, "modulate:a", 1.0, 0.35)
	if _victory_box:
		_victory_box.scale = Vector2(0.84, 0.84)
		var btw := create_tween()
		btw.tween_property(_victory_box, "scale", Vector2.ONE, 0.48).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _shake_card() -> void:
	var orig_x := _card.position.x
	var tw := create_tween()
	tw.tween_property(_card, "position:x", orig_x - 8, 0.06)
	tw.tween_property(_card, "position:x", orig_x + 8, 0.06)
	tw.tween_property(_card, "position:x", orig_x - 5, 0.06)
	tw.tween_property(_card, "position:x", orig_x, 0.06)
