class_name StagePage16
extends Control

signal completed
signal back_requested

var _stage1_box: VBoxContainer
var _stage2_box: VBoxContainer
var _action_btn: Button
var _success_overlay: ColorRect
var _success_panel: PanelContainer
var _success_title: Label
var _muyu_particles: CPUParticles2D

var _selected_name_btn: Button = null
var _selected_art_btn: Button = null
var _name_btns: Array[Button] = []
var _art_btns: Array[Button] = []
var _matched_count: int = 0
var _current_phase: int = 1

var _selected_god: String = ""
var _slot_gods := {"left": "", "center": "", "right": ""}
var _slot_btns := {}
var _pool_btns := {}
var _ritual_token: int = 0

const GOD_LABELS := {
	"mazu": "媽祖娘娘",
	"weituo": "韋馱菩薩",
	"dizang": "地藏王菩薩"
}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	reset_stage()

func reset_stage() -> void:
	_ritual_token += 1
	_current_phase = 1
	_matched_count = 0
	_selected_name_btn = null
	_selected_art_btn = null
	_selected_god = ""
	_slot_gods = {"left": "", "center": "", "right": ""}
	if _stage1_box:
		_stage1_box.visible = true
		_stage1_box.modulate.a = 1.0
	if _stage2_box:
		_stage2_box.visible = false
		_stage2_box.modulate.a = 1.0
	if _action_btn:
		_action_btn.text = "確認配對"
		_action_btn.disabled = false
	if _success_overlay:
		_success_overlay.visible = false
	for b in _name_btns:
		b.disabled = false
		b.scale = Vector2.ONE
		b.material = null
		_style_match_btn(b, false, false)
	for b in _art_btns:
		b.disabled = false
		b.scale = Vector2.ONE
		b.material = null
		_style_match_btn(b, false, false)
	_refresh_altar_ui()

func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 12)
	scroll.add_child(vb)

	vb.add_child(UITheme.make_label("CHAPTER 16", 12, UITheme.COL_BORDER, true))
	vb.add_child(UITheme.make_label("正覺因果 · 諸神歸位", 22, UITheme.COL_HIGHLIGHT, true))

	vb.add_child(UITheme.make_label(
		"陽世古船已利涉大川，靈魂則在「正覺禪林」中尋覓清淨。步入殿內，香煙繚繞。案前留有一份古老僧人的功德委託：\n「法器物歸原主，神座各歸其位，方能點亮正覺佛光。」\n請你仔細端詳正覺禪林主殿神龕中的尊尊神像與現場標示，替他們理清因果。",
		14, UITheme.COL_INK, false, HORIZONTAL_ALIGNMENT_FILL
	))

	# Phase 1: Matching
	_stage1_box = VBoxContainer.new()
	_stage1_box.add_theme_constant_override("separation", 12)
	vb.add_child(_stage1_box)

	_stage1_box.add_child(UITheme.make_label("【第一階段】\n請在現場尋找標示，點擊左側「神明」與右側對應的「法器與形象」進行配對：", 13, UITheme.COL_HIGHLIGHT))

	var match_row := HBoxContainer.new()
	match_row.alignment = BoxContainer.ALIGNMENT_CENTER
	match_row.add_theme_constant_override("separation", 14)
	_stage1_box.add_child(match_row)

	var left_col := VBoxContainer.new()
	left_col.add_theme_constant_override("separation", 10)
	match_row.add_child(left_col)

	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 10)
	match_row.add_child(right_col)

	var names := [["mazu", "媽祖娘娘"], ["weituo", "韋馱菩薩"], ["dizang", "地藏王菩薩"]]
	for item in names:
		var btn := Button.new()
		btn.text = item[1]
		btn.set_meta("val", item[0])
		btn.custom_minimum_size = Vector2(130, 44)
		btn.pivot_offset = Vector2(65, 22)
		btn.add_theme_font_override("font", UITheme.get_kai_font())
		btn.add_theme_font_size_override("font_size", 15)
		_style_match_btn(btn, false, false)
		btn.pressed.connect(func(): _on_name_clicked(btn))
		left_col.add_child(btn)
		_name_btns.append(btn)

	var arts := [["weituo", "手持降魔金剛杵"], ["dizang", "手持錫杖與寶珠"], ["mazu", "鳳冠霞帔慈悲居中"]]
	for item in arts:
		var btn := Button.new()
		btn.text = item[1]
		btn.set_meta("val", item[0])
		btn.custom_minimum_size = Vector2(180, 44)
		btn.pivot_offset = Vector2(90, 22)
		btn.add_theme_font_override("font", UITheme.get_kai_font())
		btn.add_theme_font_size_override("font_size", 15)
		_style_match_btn(btn, false, false)
		btn.pressed.connect(func(): _on_art_clicked(btn))
		right_col.add_child(btn)
		_art_btns.append(btn)

	# Phase 2: Altar placement
	_stage2_box = VBoxContainer.new()
	_stage2_box.visible = false
	_stage2_box.add_theme_constant_override("separation", 14)
	vb.add_child(_stage2_box)

	_stage2_box.add_child(UITheme.make_label("【第二階段】\n法器已歸位！請點擊下方神明卡片，再點擊對應的蓮花座使其歸位：", 13, UITheme.COL_HIGHLIGHT))

	var slots_row := HBoxContainer.new()
	slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slots_row.add_theme_constant_override("separation", 10)
	_stage2_box.add_child(slots_row)

	var slot_defs := [["left", "【左側護法】"], ["center", "【天后主尊】"], ["right", "【右側菩薩】"]]
	for sd in slot_defs:
		var slot_id: String = sd[0]
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(125, 110)
		slot_btn.pivot_offset = Vector2(62, 55)
		slot_btn.text = sd[1] + "\n\n(空座)"
		slot_btn.add_theme_font_override("font", UITheme.get_serif_font())
		slot_btn.add_theme_font_size_override("font_size", 13)
		slot_btn.pressed.connect(func(): _on_slot_clicked(slot_id))
		slots_row.add_child(slot_btn)
		_slot_btns[slot_id] = slot_btn

	var pool_row := HBoxContainer.new()
	pool_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pool_row.add_theme_constant_override("separation", 10)
	_stage2_box.add_child(pool_row)

	for gid in ["weituo", "mazu", "dizang"]:
		var g_btn := Button.new()
		g_btn.text = GOD_LABELS[gid]
		g_btn.custom_minimum_size = Vector2(115, 48)
		g_btn.pivot_offset = Vector2(57, 24)
		g_btn.add_theme_font_override("font", UITheme.get_serif_font())
		g_btn.add_theme_font_size_override("font_size", 14)
		g_btn.pressed.connect(func(): _on_pool_god_clicked(gid))
		pool_row.add_child(g_btn)
		_pool_btns[gid] = g_btn

	_action_btn = UITheme.make_ancient_button("確認配對", UITheme.COL_HIGHLIGHT, UITheme.COL_PAPER, 4)
	_action_btn.pivot_offset = Vector2(100, 23)
	_action_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_action_btn.pressed.connect(_on_action_pressed)
	vb.add_child(_action_btn)

	var back_btn := UITheme.make_ancient_button("← 返回上一頁", Color(0.36, 0.25, 0.21, 0.55), UITheme.COL_PAPER, 18)
	back_btn.custom_minimum_size = Vector2(150, 36)
	back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_btn.pressed.connect(func(): back_requested.emit())
	vb.add_child(back_btn)

	# 木魚禪光粒子（放置神像與歸位儀式時於按鈕處噴發）
	_muyu_particles = CPUParticles2D.new()
	_muyu_particles.emitting = false
	_muyu_particles.one_shot = true
	_muyu_particles.amount = 16
	_muyu_particles.lifetime = 0.72
	_muyu_particles.explosiveness = 0.85
	_muyu_particles.direction = Vector2(0, -1)
	_muyu_particles.spread = 180.0
	_muyu_particles.gravity = Vector2(0, 28)
	_muyu_particles.initial_velocity_min = 32.0
	_muyu_particles.initial_velocity_max = 88.0
	_muyu_particles.scale_amount_min = 0.30
	_muyu_particles.scale_amount_max = 0.72
	var p_grad := Gradient.new()
	p_grad.set_color(0, Color(1.0, 0.94, 0.72, 1.0))
	p_grad.set_color(p_grad.get_point_count() - 1, Color(0.95, 0.76, 0.30, 0.0))
	var p_tex := GradientTexture2D.new()
	p_tex.width = 16
	p_tex.height = 16
	p_tex.fill = GradientTexture2D.FILL_RADIAL
	p_tex.fill_from = Vector2(0.5, 0.5)
	p_tex.fill_to = Vector2(0.95, 0.5)
	p_tex.gradient = p_grad
	_muyu_particles.texture = p_tex
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_muyu_particles.material = add_mat
	add_child(_muyu_particles)

	# Success overlay
	_success_overlay = ColorRect.new()
	_success_overlay.color = Color(0.07, 0.04, 0.03, 0.96)
	_success_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_success_overlay.visible = false
	add_child(_success_overlay)

	var s_center := CenterContainer.new()
	s_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_success_overlay.add_child(s_center)

	_success_panel = PanelContainer.new()
	_success_panel.custom_minimum_size = Vector2(360, 0)
	_success_panel.pivot_offset = Vector2(180, 140)
	var s_sb := StyleBoxFlat.new()
	s_sb.bg_color = Color(0.11, 0.06, 0.04, 0.94)
	s_sb.border_color = UITheme.COL_GOLD
	s_sb.set_border_width_all(2)
	s_sb.set_corner_radius_all(8)
	s_sb.set_content_margin_all(26)
	_success_panel.add_theme_stylebox_override("panel", s_sb)
	var s_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if s_sh:
		var s_mat := ShaderMaterial.new()
		s_mat.shader = s_sh
		s_mat.set_shader_parameter("glow_intensity", 0.16)
		s_mat.set_shader_parameter("sheen_strength", 0.34)
		_success_panel.material = s_mat
	s_center.add_child(_success_panel)

	var s_vb := VBoxContainer.new()
	s_vb.add_theme_constant_override("separation", 16)
	_success_panel.add_child(s_vb)

	_success_title = UITheme.make_label("❖ 神佛同證 ❖", 24, UITheme.COL_GOLD, true)
	s_vb.add_child(_success_title)
	s_vb.add_child(UITheme.make_label(
		"功德圓滿！你依照正覺禪林的真實格局，將天后媽祖與韋馱菩薩、地藏王菩薩完美歸位。佛道一體，神光共鳴，清脆的磬聲在天井迴盪。",
		15, UITheme.COL_PAPER, false, HORIZONTAL_ALIGNMENT_FILL
	))

	var reward_btn := UITheme.make_ancient_button("領取獎勵 ↗", UITheme.COL_GOLD, UITheme.COL_PLAQUE, 20)
	reward_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	reward_btn.pressed.connect(func(): completed.emit())
	s_vb.add_child(reward_btn)

func _emit_muyu_sparks(ctrl: Control) -> void:
	if not _muyu_particles or ctrl == null:
		return
	_muyu_particles.global_position = ctrl.get_global_rect().get_center()
	_muyu_particles.restart()
	_muyu_particles.emitting = true

func _apply_gold_glow(ctrl: Control, intensity: float = 0.12) -> void:
	var sh := load("res://shaders/seal_glow.gdshader") as Shader
	if sh == null:
		return
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("glow_intensity", intensity)
	mat.set_shader_parameter("sheen_strength", 0.24)
	ctrl.material = mat

func _style_match_btn(btn: Button, selected: bool, matched: bool) -> void:
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(4)
	sb.set_border_width_all(1)
	if matched:
		sb.bg_color = Color("#e8dcc4")
		sb.border_color = UITheme.COL_GOLD
		btn.add_theme_color_override("font_color", Color("#6d4c41"))
	elif selected:
		sb.bg_color = UITheme.COL_HIGHLIGHT
		sb.border_color = UITheme.COL_HIGHLIGHT
		btn.add_theme_color_override("font_color", UITheme.COL_PAPER)
	else:
		sb.bg_color = Color("#f4ebd9")
		sb.border_color = UITheme.COL_BORDER
		btn.add_theme_color_override("font_color", UITheme.COL_INK)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("disabled", sb)

func _on_name_clicked(btn: Button) -> void:
	AudioManager.play_muyu()
	_selected_name_btn = btn
	for b in _name_btns:
		if not b.disabled:
			_style_match_btn(b, b == btn, false)
	_try_match()

func _on_art_clicked(btn: Button) -> void:
	AudioManager.play_muyu()
	_selected_art_btn = btn
	for b in _art_btns:
		if not b.disabled:
			_style_match_btn(b, b == btn, false)
	_try_match()

func _try_match() -> void:
	if _selected_name_btn == null or _selected_art_btn == null:
		return
	if _selected_name_btn.get_meta("val") == _selected_art_btn.get_meta("val"):
		var nb := _selected_name_btn
		var ab := _selected_art_btn
		nb.disabled = true
		ab.disabled = true
		_style_match_btn(nb, false, true)
		_style_match_btn(ab, false, true)
		_apply_gold_glow(nb, 0.09)
		_apply_gold_glow(ab, 0.09)
		_emit_muyu_sparks(ab)
		for b in [nb, ab]:
			var tw := create_tween()
			tw.tween_property(b, "scale", Vector2(1.08, 1.08), 0.12).set_trans(Tween.TRANS_BACK)
			tw.tween_property(b, "scale", Vector2.ONE, 0.12)
		_matched_count += 1
		_selected_name_btn = null
		_selected_art_btn = null
		if _matched_count == 3:
			AudioManager.play_chime()
			_action_btn.text = "進入下一步"
			var atw := create_tween()
			atw.tween_property(_action_btn, "scale", Vector2(1.10, 1.10), 0.14).set_trans(Tween.TRANS_BACK)
			atw.tween_property(_action_btn, "scale", Vector2.ONE, 0.14)
	else:
		var nb := _selected_name_btn
		var ab := _selected_art_btn
		_selected_name_btn = null
		_selected_art_btn = null
		get_tree().create_timer(0.35).timeout.connect(func():
			if is_inside_tree():
				_style_match_btn(nb, false, false)
				_style_match_btn(ab, false, false)
		)

func _on_action_pressed() -> void:
	if _current_phase == 1:
		if _matched_count < 3:
			return
		_stage1_box.visible = false
		_stage2_box.visible = true
		_stage2_box.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_stage2_box, "modulate:a", 1.0, 0.35)
		_action_btn.text = "使神像歸位"
		_current_phase = 2
		_refresh_altar_ui()
	else:
		if _slot_gods["center"] == "mazu" and _slot_gods["left"] == "weituo" and _slot_gods["right"] == "dizang":
			_play_altar_ritual()
		else:
			var orig_x := _stage2_box.position.x
			var tw := create_tween()
			tw.tween_property(_stage2_box, "position:x", orig_x - 6, 0.06)
			tw.tween_property(_stage2_box, "position:x", orig_x + 6, 0.06)
			tw.tween_property(_stage2_box, "position:x", orig_x, 0.06)

func _play_altar_ritual() -> void:
	_action_btn.disabled = true
	AudioManager.play_qing()
	AudioManager.play_bell()
	var my_token := _ritual_token
	var order := ["left", "center", "right"]
	for i in range(order.size()):
		var slot_id: String = order[i]
		var sbtn: Button = _slot_btns[slot_id]
		get_tree().create_timer(float(i) * 0.18).timeout.connect(func():
			if not is_inside_tree() or _ritual_token != my_token:
				return
			_emit_muyu_sparks(sbtn)
			var tw := create_tween()
			tw.tween_property(sbtn, "scale", Vector2(1.12, 1.12), 0.14).set_trans(Tween.TRANS_BACK)
			tw.tween_property(sbtn, "scale", Vector2.ONE, 0.14)
		)
	get_tree().create_timer(0.75).timeout.connect(func():
		if is_inside_tree() and _ritual_token == my_token:
			_show_success_overlay()
	)

func _show_success_overlay() -> void:
	_success_overlay.visible = true
	_success_overlay.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_success_overlay, "modulate:a", 1.0, 0.35)
	if _success_panel:
		_success_panel.scale = Vector2(0.84, 0.84)
		var ptw := create_tween()
		ptw.tween_property(_success_panel, "scale", Vector2.ONE, 0.48).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _success_title:
		InkFX.reveal(_success_title, 0.85, 0.18, {"edge_glow": 0.45, "sweep_span": 320.0})

func _on_pool_god_clicked(gid: String) -> void:
	AudioManager.play_muyu()
	_selected_god = gid
	if _pool_btns.has(gid):
		_emit_muyu_sparks(_pool_btns[gid])
	_refresh_altar_ui()

func _on_slot_clicked(slot_id: String) -> void:
	AudioManager.play_muyu()
	var sbtn: Button = _slot_btns[slot_id]
	if _selected_god != "":
		for k in _slot_gods.keys():
			if _slot_gods[k] == _selected_god:
				_slot_gods[k] = ""
		_slot_gods[slot_id] = _selected_god
		_selected_god = ""
		_emit_muyu_sparks(sbtn)
		var tw := create_tween()
		tw.tween_property(sbtn, "scale", Vector2(1.08, 1.08), 0.10).set_trans(Tween.TRANS_BACK)
		tw.tween_property(sbtn, "scale", Vector2.ONE, 0.12)
	elif _slot_gods[slot_id] != "":
		_slot_gods[slot_id] = ""
	_refresh_altar_ui()

func _refresh_altar_ui() -> void:
	var titles := {"left": "【左側護法】", "center": "【天后主尊】", "right": "【右側菩薩】"}
	for slot_id in _slot_btns.keys():
		var btn: Button = _slot_btns[slot_id]
		var gid: String = _slot_gods[slot_id]
		btn.text = titles[slot_id] + "\n\n" + (GOD_LABELS[gid] if gid != "" else "(點擊放置)")
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#f4ebd9") if gid != "" else Color(0, 0, 0, 0.04)
		sb.border_color = UITheme.COL_GOLD if gid != "" else Color(0.36, 0.25, 0.21, 0.45)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(8)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_color_override("font_color", UITheme.COL_INK)
		if gid != "":
			_apply_gold_glow(btn, 0.10)
		else:
			btn.material = null

	for gid in _pool_btns.keys():
		var btn: Button = _pool_btns[gid]
		var placed: bool = gid in _slot_gods.values()
		btn.visible = not placed
		var sb := StyleBoxFlat.new()
		sb.bg_color = UITheme.COL_HIGHLIGHT if _selected_god == gid else Color("#e1dbcd")
		sb.border_color = UITheme.COL_BORDER
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_color_override("font_color", UITheme.COL_PAPER if _selected_god == gid else UITheme.COL_INK)
