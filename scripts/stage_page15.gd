class_name StagePage15
extends Control

signal completed
signal back_requested

var _bucket_zone: VBoxContainer
var _bucket_holder: Control
var _bucket_rig: Control
var _bucket_panel: PanelContainer
var _sticks: Array[ColorRect] = []
var _shake_particles: CPUParticles2D
var _interact_area: VBoxContainer
var _couplet_l: Label
var _couplet_r: Label
var _poem_lbl: Label
var _goddess_box: VBoxContainer
var _input_box: VBoxContainer
var _cipher_slots: Array[PanelContainer] = []
var _cipher_input: LineEdit
var _sub_btn: Button
var _poem_card: PanelContainer
var _success_overlay: ColorRect
var _success_panel: PanelContainer
var _success_title: Label
var _is_shaken: bool = false
var _anim_token: int = 0
var _poem_tween: Tween
var _last_tick_char: int = 0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	reset_stage()

func reset_stage() -> void:
	_anim_token += 1
	_is_shaken = false
	if _poem_tween and _poem_tween.is_valid():
		_poem_tween.kill()
	if _bucket_zone:
		_bucket_zone.visible = true
	if _bucket_rig:
		_bucket_rig.rotation_degrees = 0.0
		_bucket_rig.scale = Vector2.ONE
	if _bucket_panel:
		_bucket_panel.rotation_degrees = 0.0
		_bucket_panel.scale = Vector2.ONE
		if _bucket_panel.material is ShaderMaterial:
			(_bucket_panel.material as ShaderMaterial).set_shader_parameter("boost", 0.0)
	for i in range(_sticks.size()):
		var st := _sticks[i]
		st.position = Vector2(45.0 + float(i) * 18.0, 14.0)
		st.rotation_degrees = -6.0 + float(i) * 6.0
		st.modulate.a = 1.0
	if _interact_area:
		_interact_area.visible = false
	if _success_overlay:
		_success_overlay.visible = false
	if _cipher_input:
		_cipher_input.editable = true
		_cipher_input.text = ""
		_on_cipher_changed("")
	if _sub_btn:
		_sub_btn.disabled = false
	if _couplet_l:
		_couplet_l.modulate.a = 0.0
		_couplet_r.modulate.a = 0.0
	if _goddess_box:
		_goddess_box.modulate.a = 0.0
	if _input_box:
		_input_box.modulate.a = 0.0

func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 12)
	scroll.add_child(vb)

	vb.add_child(UITheme.make_label("CHAPTER 15", 12, UITheme.COL_BORDER, true))
	vb.add_child(UITheme.make_label("神光同向 · 守護永恆", 22, UITheme.COL_HIGHLIGHT, true))

	# Bucket zone（含竹籤與金塵粒子）
	_bucket_zone = VBoxContainer.new()
	_bucket_zone.alignment = BoxContainer.ALIGNMENT_CENTER
	_bucket_zone.custom_minimum_size = Vector2(0, 380)
	_bucket_zone.add_theme_constant_override("separation", 18)
	vb.add_child(_bucket_zone)

	_bucket_holder = Control.new()
	_bucket_holder.custom_minimum_size = Vector2(140, 230)
	_bucket_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bucket_zone.add_child(_bucket_holder)

	# 籤筒與竹籤共用旋轉容器，確保搖動時筒身與竹籤同步傾斜
	_bucket_rig = Control.new()
	_bucket_rig.size = Vector2(140, 230)
	_bucket_rig.pivot_offset = Vector2(70, 227)
	_bucket_rig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bucket_holder.add_child(_bucket_rig)

	# 籤筒內探出的三支竹籤
	_sticks.clear()
	for i in range(3):
		var st := ColorRect.new()
		st.custom_minimum_size = Vector2(10, 88)
		st.size = Vector2(10, 88)
		st.position = Vector2(45.0 + float(i) * 18.0, 14.0)
		st.pivot_offset = Vector2(5, 88)
		st.rotation_degrees = -6.0 + float(i) * 6.0
		st.color = Color("#e6c78b") if i != 1 else Color("#f4d06f")
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bucket_rig.add_child(st)
		_sticks.append(st)

	_bucket_panel = PanelContainer.new()
	_bucket_panel.position = Vector2(15, 42)
	_bucket_panel.custom_minimum_size = Vector2(110, 185)
	_bucket_panel.size = Vector2(110, 185)
	_bucket_panel.pivot_offset = Vector2(55, 185)
	_bucket_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color("#4a281a")
	b_sb.border_color = UITheme.COL_GOLD
	b_sb.set_border_width_all(2)
	b_sb.corner_radius_top_left = 8
	b_sb.corner_radius_top_right = 8
	b_sb.corner_radius_bottom_left = 24
	b_sb.corner_radius_bottom_right = 24
	b_sb.shadow_color = Color(0, 0, 0, 0.45)
	b_sb.shadow_size = 12
	_bucket_panel.add_theme_stylebox_override("panel", b_sb)
	var b_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if b_sh:
		var b_mat := ShaderMaterial.new()
		b_mat.shader = b_sh
		b_mat.set_shader_parameter("glow_intensity", 0.08)
		b_mat.set_shader_parameter("sheen_strength", 0.22)
		_bucket_panel.material = b_mat
	_bucket_rig.add_child(_bucket_panel)

	var bucket_btn := Button.new()
	bucket_btn.text = "觀\n音\n靈\n籤"
	bucket_btn.flat = true
	bucket_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bucket_btn.add_theme_font_override("font", UITheme.get_serif_font())
	bucket_btn.add_theme_font_size_override("font_size", 16)
	bucket_btn.add_theme_color_override("font_color", Color("#f5f5f5"))
	bucket_btn.pressed.connect(_trigger_poem_reveal)
	_bucket_panel.add_child(bucket_btn)

	# 搖籤金芒粒子
	_shake_particles = CPUParticles2D.new()
	_shake_particles.position = Vector2(70, 56)
	_shake_particles.emitting = false
	_shake_particles.one_shot = true
	_shake_particles.amount = 24
	_shake_particles.lifetime = 0.85
	_shake_particles.explosiveness = 0.82
	_shake_particles.direction = Vector2(0, -1)
	_shake_particles.spread = 65.0
	_shake_particles.gravity = Vector2(0, 45)
	_shake_particles.initial_velocity_min = 45.0
	_shake_particles.initial_velocity_max = 115.0
	_shake_particles.scale_amount_min = 0.35
	_shake_particles.scale_amount_max = 0.85
	var p_grad := Gradient.new()
	p_grad.set_color(0, Color(1.0, 0.94, 0.72, 1.0))
	p_grad.set_color(p_grad.get_point_count() - 1, Color(0.95, 0.76, 0.30, 0.0))
	var p_tex := GradientTexture2D.new()
	p_tex.width = 18
	p_tex.height = 18
	p_tex.fill = GradientTexture2D.FILL_RADIAL
	p_tex.fill_from = Vector2(0.5, 0.5)
	p_tex.fill_to = Vector2(0.95, 0.5)
	p_tex.gradient = p_grad
	_shake_particles.texture = p_tex
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_shake_particles.material = add_mat
	_bucket_rig.add_child(_shake_particles)

	_bucket_zone.add_child(UITheme.make_label("—— 點擊籤筒 ——\n求取大士靈籤，感應神光指引", 14, UITheme.COL_BORDER))

	# Interaction area
	_interact_area = VBoxContainer.new()
	_interact_area.visible = false
	_interact_area.add_theme_constant_override("separation", 12)
	vb.add_child(_interact_area)

	var shrine_row := HBoxContainer.new()
	shrine_row.alignment = BoxContainer.ALIGNMENT_CENTER
	shrine_row.add_theme_constant_override("separation", 10)
	_interact_area.add_child(shrine_row)

	_couplet_l = UITheme.make_label("大\n士\n法\n無\n雙\n南\n海\n慈\n雲\n長\n護\n被", 13, UITheme.COL_HIGHLIGHT, true)
	_couplet_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	_couplet_l.custom_minimum_size = Vector2(24, 0)
	_couplet_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_couplet_l.add_theme_constant_override("line_spacing", -3)
	_couplet_l.modulate.a = 0.0
	shrine_row.add_child(_couplet_l)

	_poem_card = PanelContainer.new()
	_poem_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_poem_card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var pc_sb := StyleBoxFlat.new()
	pc_sb.bg_color = Color(1, 1, 1, 0.56)
	pc_sb.border_color = UITheme.COL_GOLD
	pc_sb.set_border_width_all(1)
	pc_sb.set_corner_radius_all(6)
	pc_sb.set_content_margin_all(18)
	_poem_card.add_theme_stylebox_override("panel", pc_sb)
	shrine_row.add_child(_poem_card)

	var pc_vb := VBoxContainer.new()
	pc_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pc_vb.add_theme_constant_override("separation", 10)
	_poem_card.add_child(pc_vb)

	pc_vb.add_child(UITheme.make_label("觀音靈籤 · 第十五籤", 16, UITheme.COL_HIGHLIGHT, true))
	_poem_lbl = UITheme.make_label("\n".join(GameData.P15_POEM), 19, UITheme.COL_INK, false)
	pc_vb.add_child(_poem_lbl)

	_couplet_r = UITheme.make_label("靈\n山\n名\n第\n一\n鏡\n海\n波\n臣\n盡\n皈\n依", 13, UITheme.COL_HIGHLIGHT, true)
	_couplet_r.autowrap_mode = TextServer.AUTOWRAP_OFF
	_couplet_r.custom_minimum_size = Vector2(24, 0)
	_couplet_r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_couplet_r.add_theme_constant_override("line_spacing", -3)
	_couplet_r.modulate.a = 0.0
	shrine_row.add_child(_couplet_r)

	# Goddess watch text + hint
	_goddess_box = VBoxContainer.new()
	_goddess_box.modulate.a = 0.0
	_goddess_box.add_theme_constant_override("separation", 10)
	_interact_area.add_child(_goddess_box)

	_goddess_box.add_child(UITheme.make_label(
		"千百年來，山頂的觀音大士與媽祖娘娘，始終以這般慈悲深邃的目光，靜靜看護著這片鏡海萬舟。不論是祈求福運的香客，還是乘風破浪的漁民，都在這雙神性的注視下化險為夷。\n\n雖然距離傳說的故事已經過去了400多年，然而在山腳之下的海濱，那艘帶著菩薩和媽祖佑護的古船依然還在。",
		14, UITheme.COL_INK, false, HORIZONTAL_ALIGNMENT_LEFT
	))

	var hint_panel := PanelContainer.new()
	var h_sb := StyleBoxFlat.new()
	h_sb.bg_color = Color(0.55, 0.15, 0.21, 0.08)
	h_sb.border_color = UITheme.COL_HIGHLIGHT
	h_sb.border_width_left = 3
	h_sb.set_content_margin_all(10)
	hint_panel.add_theme_stylebox_override("panel", h_sb)
	_goddess_box.add_child(hint_panel)
	hint_panel.add_child(UITheme.make_label(
		"提示：順著欄杆上石爐對外的凸起往下望，你會看到巨石的位置，去看看那裡有什麼。找到它，輸入守護的密碼。",
		13, Color("#5c3a21"), false, HORIZONTAL_ALIGNMENT_LEFT
	))

	_input_box = VBoxContainer.new()
	_input_box.modulate.a = 0.0
	_input_box.add_theme_constant_override("separation", 8)
	_interact_area.add_child(_input_box)

	# 四字洋船旗幟印字槽位
	var slot_row := HBoxContainer.new()
	slot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slot_row.add_theme_constant_override("separation", 10)
	_input_box.add_child(slot_row)

	for _i in range(4):
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(44, 48)
		cell.pivot_offset = Vector2(22, 24)
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(0.18, 0.13, 0.10, 0.90)
		csb.border_color = UITheme.COL_BORDER
		csb.set_border_width_all(2)
		csb.set_corner_radius_all(4)
		cell.add_theme_stylebox_override("panel", csb)
		var lbl := UITheme.make_label("·", 21, UITheme.COL_GOLD, true)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cell.add_child(lbl)
		slot_row.add_child(cell)
		_cipher_slots.append(cell)

	_cipher_input = UITheme.make_input("輸入四字守護密碼", 4)
	_cipher_input.text_changed.connect(_on_cipher_changed)
	_cipher_input.text_submitted.connect(func(_t): _verify_cipher())
	_input_box.add_child(_cipher_input)

	_sub_btn = UITheme.make_ancient_button("點亮守護", UITheme.COL_HIGHLIGHT, UITheme.COL_PAPER, 4)
	_sub_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sub_btn.pressed.connect(_verify_cipher)
	_input_box.add_child(_sub_btn)

	var back_btn := UITheme.make_ancient_button("← 返回上一頁", Color(0.36, 0.25, 0.21, 0.55), UITheme.COL_PAPER, 18)
	back_btn.custom_minimum_size = Vector2(150, 36)
	back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_btn.pressed.connect(func(): back_requested.emit())
	vb.add_child(back_btn)

	# Success overlay
	_success_overlay = ColorRect.new()
	_success_overlay.color = Color(0.11, 0.06, 0.04, 0.96)
	_success_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_success_overlay.visible = false
	add_child(_success_overlay)

	var s_center := CenterContainer.new()
	s_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_success_overlay.add_child(s_center)

	_success_panel = PanelContainer.new()
	_success_panel.custom_minimum_size = Vector2(360, 0)
	_success_panel.pivot_offset = Vector2(180, 150)
	var s_sb := StyleBoxFlat.new()
	s_sb.bg_color = Color(0.13, 0.08, 0.06, 0.94)
	s_sb.border_color = UITheme.COL_GOLD
	s_sb.set_border_width_all(2)
	s_sb.set_corner_radius_all(8)
	s_sb.set_content_margin_all(22)
	_success_panel.add_theme_stylebox_override("panel", s_sb)
	var s_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if s_sh:
		var s_mat := ShaderMaterial.new()
		s_mat.shader = s_sh
		s_mat.set_shader_parameter("glow_intensity", 0.14)
		s_mat.set_shader_parameter("sheen_strength", 0.30)
		_success_panel.material = s_mat
	s_center.add_child(_success_panel)

	var s_vb := VBoxContainer.new()
	s_vb.add_theme_constant_override("separation", 12)
	_success_panel.add_child(s_vb)

	_success_title = UITheme.make_label("❖ 利涉大川 ❖", 24, UITheme.COL_GOLD, true)
	s_vb.add_child(_success_title)
	s_vb.add_child(UITheme.make_label("正確！這四個字出自《易經》同人卦及未濟卦等，是中華文化中極具份量的古老箴言。", 14, Color("#f5e6cc"), false, HORIZONTAL_ALIGNMENT_FILL))
	s_vb.add_child(UITheme.make_label("「利涉大川」，意為「利於涉水橫渡大江大河」，象徵著能夠克服險阻、揚帆遠航，迎來順遂與平安。", 14, UITheme.COL_PAPER, false, HORIZONTAL_ALIGNMENT_FILL))
	s_vb.add_child(UITheme.make_label("這正是海濱那塊「洋船石」旗幟上銘刻了四百餘年的古老烙印，默默承載著無數海上旅人對於風平浪靜的渴望與祈願。", 14, Color("#f5e6cc"), false, HORIZONTAL_ALIGNMENT_FILL))

	var next_btn := UITheme.make_ancient_button("繼續 ↗", UITheme.COL_GOLD, UITheme.COL_PLAQUE, 20)
	next_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_btn.pressed.connect(func(): completed.emit())
	s_vb.add_child(next_btn)

func _on_cipher_changed(new_text: String) -> void:
	var clean := new_text.strip_edges().replace(" ", "")
	for idx in range(4):
		var cell := _cipher_slots[idx]
		var lbl := cell.get_child(0) as Label
		var sb := (cell.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
		if idx < clean.length():
			var ch := clean.substr(idx, 1)
			if lbl.text != ch:
				lbl.text = ch
				var tw := create_tween()
				tw.tween_property(cell, "scale", Vector2(1.12, 1.12), 0.07).set_trans(Tween.TRANS_BACK)
				tw.tween_property(cell, "scale", Vector2.ONE, 0.09)
			sb.border_color = UITheme.COL_GOLD
		else:
			lbl.text = "·"
			sb.border_color = UITheme.COL_BORDER
		cell.add_theme_stylebox_override("panel", sb)

func _trigger_poem_reveal() -> void:
	if _is_shaken:
		return
	_is_shaken = true
	var my_token := _anim_token

	# 搖籤筒物理晃動 + 籤筒發光
	if _bucket_panel.material is ShaderMaterial:
		var mat := _bucket_panel.material as ShaderMaterial
		mat.set_shader_parameter("boost", 0.85)
	var tw := create_tween().set_loops(3)
	tw.tween_property(_bucket_rig, "rotation_degrees", 14.0, 0.12).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_bucket_rig, "rotation_degrees", -14.0, 0.12).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_bucket_rig, "rotation_degrees", 0.0, 0.09)

	# 竹籤隨著籤筒同步搖擺並在筒內微幅上下晃動
	for i in range(_sticks.size()):
		var st := _sticks[i]
		var stw := create_tween().set_loops(3)
		stw.tween_interval(float(i) * 0.04)
		stw.tween_property(st, "position:y", 8.0, 0.10)
		stw.tween_property(st, "position:y", 14.0, 0.10)

	for i in range(6):
		get_tree().create_timer(float(i) * 0.14).timeout.connect(func():
			if is_inside_tree() and _anim_token == my_token:
				AudioManager.play_stick()
		)

	# 第 15 籤躍出＋金塵粒子爆發
	get_tree().create_timer(0.95).timeout.connect(func():
		if not is_inside_tree() or _anim_token != my_token:
			return
		AudioManager.play_chime()
		_shake_particles.restart()
		_shake_particles.emitting = true
		if _sticks.size() > 1:
			var chosen := _sticks[1]
			var pop_tw := create_tween()
			pop_tw.parallel().tween_property(chosen, "position:y", -36.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			pop_tw.parallel().tween_property(chosen, "rotation_degrees", 4.0, 0.32)
	)

	get_tree().create_timer(1.55).timeout.connect(func():
		if not is_inside_tree() or _anim_token != my_token:
			return
		_bucket_zone.visible = false
		_interact_area.visible = true
		_reveal_elements(my_token)
	)

func _reveal_elements(my_token: int) -> void:
	_couplet_l.position.x -= 14.0
	_couplet_r.position.x += 14.0
	var tw_c := create_tween()
	tw_c.parallel().tween_property(_couplet_l, "modulate:a", 1.0, 0.7)
	tw_c.parallel().tween_property(_couplet_l, "position:x", _couplet_l.position.x + 14.0, 0.7).set_trans(Tween.TRANS_CUBIC)
	tw_c.parallel().tween_property(_couplet_r, "modulate:a", 1.0, 0.7)
	tw_c.parallel().tween_property(_couplet_r, "position:x", _couplet_r.position.x - 14.0, 0.7).set_trans(Tween.TRANS_CUBIC)

	var full_poem := "\n".join(GameData.P15_POEM)
	_poem_lbl.text = full_poem
	var total := _poem_lbl.get_total_character_count()
	_poem_lbl.visible_characters = 0
	_last_tick_char = 0

	if _poem_tween and _poem_tween.is_valid():
		_poem_tween.kill()
	_poem_tween = create_tween()
	_poem_tween.tween_interval(0.35)
	_poem_tween.tween_method(_on_poem_type_step, 0, total, maxf(float(total) / 16.0, 1.4))
	_poem_tween.finished.connect(func():
		if not is_inside_tree() or _anim_token != my_token:
			return
		var tw_g := create_tween()
		tw_g.tween_property(_goddess_box, "modulate:a", 1.0, 0.75)
		tw_g.tween_property(_input_box, "modulate:a", 1.0, 0.55)
	)

func _on_poem_type_step(count: int) -> void:
	_poem_lbl.visible_characters = count
	if count - _last_tick_char >= 4:
		_last_tick_char = count
		AudioManager.play_tick()

func _verify_cipher() -> void:
	if not _cipher_input.editable:
		return
	var val := _cipher_input.text.strip_edges().replace(" ", "")
	if val == "利涉大川":
		_cipher_input.editable = false
		_sub_btn.disabled = true
		AudioManager.play_qing()
		for idx in range(_cipher_slots.size()):
			var cell := _cipher_slots[idx]
			var sb := (cell.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
			sb.bg_color = Color(0.55, 0.14, 0.18, 0.95)
			sb.border_color = UITheme.COL_GOLD
			cell.add_theme_stylebox_override("panel", sb)
			var ctw := create_tween()
			ctw.tween_interval(float(idx) * 0.08)
			ctw.tween_property(cell, "scale", Vector2(1.18, 1.18), 0.14).set_trans(Tween.TRANS_BACK)
			ctw.tween_property(cell, "scale", Vector2.ONE, 0.14)
		var my_token := _anim_token
		get_tree().create_timer(0.85).timeout.connect(func():
			if is_inside_tree() and _anim_token == my_token:
				_show_success_overlay()
		)
	else:
		var orig_x := _poem_card.position.x
		var tw := create_tween()
		tw.tween_property(_poem_card, "position:x", orig_x - 6, 0.06)
		tw.tween_property(_poem_card, "position:x", orig_x + 6, 0.06)
		tw.tween_property(_poem_card, "position:x", orig_x, 0.06)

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
		InkFX.reveal(_success_title, 0.85, 0.18, {"edge_glow": 0.42, "sweep_span": 320.0})
