extends Control

var _cover_layer: Control
var _scroll_frame: AncientScrollFrame
var _stage_host: Control
var _skip_btn: Button
var _stages := {}
var _current_stage: String = "cover"
var _full_version_unlocked: bool = false

var _page14: StagePage14
var _page15: StagePage15
var _page16: StagePage16
var _gallery: StageGallery

var _rw_date_lbl: Label
var _leaf_seal_overlay: Control
var _hint_dialog: AcceptDialog
var _dialogue_box: VNDialogueBox
var _vn_stage: VNStageManager
var _vn_runner: VNScriptRunner
var _cover_bg_tex: TextureRect
var _cover_seal_badge: PanelContainer
var _cover_title_lbl: Label
var _cover_sub_lbl: Label
var _cover_start_btn: Button
var _cover_bg_tween: Tween
var _cover_btn_tween: Tween
var _puzzle_poem_lines: Array = []
var _puzzle_input_wrap: Control
var _puzzle_hint_active: bool = false
var _reveal_frame: PanelContainer
var _reveal_body_lbl: Label
var _compass_rose: CompassRose
var _stone_slots: Array = []
var _temple_story_frame: PanelContainer
var _temple_story_body_lbl: Label
var _gate_seal_badge: PanelContainer
var _gate_seal_lbl: Label
var _ts2_frame: PanelContainer
var _ts2_paras: Array = []
var _ts2_next_btn: Button
var _hr_poem_lines: Array = []
var _hr_stele_panel: PanelContainer
var _hr_stele_lbl: Label
var _hr_hint_box: PanelContainer
var _hr_hint_stage_lbl: Label
var _hr_hint_lbl: Label
var _hr_hint_btn: Button
var _hr_hint_timer: Timer
var _hr_hint_step: int = 0
var _he_plaque: PanelContainer
var _he_notes: Array = []
var _he_next_btn: Button
var _oracle_plaque: PanelContainer
var _oracle_narr_lbl: Label
var _oracle_whisper_lbl: Label
var _oracle_trigger_btn: Button
var _oracle_aura_tween: Tween
var _oracle_whisper_tween: Tween
var _oracle_last_tick_char: int = 0
var _leaf_seal_card: PanelContainer
var _leaf_seal_text_lbl: Label
var _leaf_seal_go_btn: Button
var _mute_btn: Button
var _rw_cert: PanelContainer
var _rw_stamp: PanelContainer
var _gift_qr_overlay: Control
var _gift_qr_card: PanelContainer
var _gift_qr_box: VBoxContainer
var _gift_success_box: VBoxContainer
var _gift_success_stamp: PanelContainer
var _gift_success_title: Label
var _gift_success_date_lbl: Label
var _stage_ink_targets := {}
var _atmosphere: AtmosphereLayer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_root_layout()
	_build_all_stages()
	_show_stage("cover")
	_enter_debug_stage()

# 預覽用：Web 版可用 ?stage=reward / ?stage=gallery / ?stage=page16 直接跳到指定頁面
func _enter_debug_stage() -> void:
	if not OS.has_feature("web"):
		return
	var query: Variant = JavaScriptBridge.eval("window.location.search", true)
	if query == null:
		return
	var q := str(query)
	if not q.contains("stage="):
		return
	var raw := q.get_slice("stage=", 1).get_slice("&", 0)
	var target := raw.uri_decode()
	if target == "cover" or target == "gallery" or _stages.has(target):
		_show_stage(target)
		_snap_debug_stage_visuals(target)

# 預覽跳頁時直接補上動畫最終狀態，避免嵌入瀏覽器 rAF 節流時停在半透明中途
func _snap_debug_stage_visuals(target: String) -> void:
	if _scroll_frame:
		_scroll_frame.set_unroll_progress(1.0)
	if target == "reward":
		if _rw_cert:
			_rw_cert.modulate.a = 1.0
			_rw_cert.scale = Vector2.ONE
		if _rw_stamp:
			_rw_stamp.modulate.a = 1.0
			_rw_stamp.scale = Vector2.ONE
	if _stage_ink_targets.has(target):
		for ctrl in (_stage_ink_targets[target] as Array):
			if ctrl is CanvasItem and ctrl.material is ShaderMaterial:
				(ctrl.material as ShaderMaterial).set_shader_parameter("progress", 1.0)

func _build_root_layout() -> void:
	var bg := ColorRect.new()
	bg.color = UITheme.COL_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Visual Novel Stage & Portrait Layer (M1.2)
	_vn_stage = VNStageManager.new()
	add_child(_vn_stage)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 48
	center.offset_bottom = -8
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_scroll_frame = AncientScrollFrame.new()
	center.add_child(_scroll_frame)
	_stage_host = _scroll_frame.get_stage_host()

	# Cover layer (fullscreen)
	_cover_layer = _build_cover_stage()
	add_child(_cover_layer)

	# Gallery layer (fullscreen)
	_gallery = StageGallery.new()
	_gallery.visible = false
	_gallery.finished.connect(func(): _show_stage("reward"))
	add_child(_gallery)

	# Atmosphere Layer: Incense Mist & Golden Dust (M2.2)
	_atmosphere = AtmosphereLayer.new()
	add_child(_atmosphere)

	# Visual Novel Dialogue Box & Script Runner (M1.1 + M1.3)
	_dialogue_box = VNDialogueBox.new()
	add_child(_dialogue_box)
	_vn_runner = VNScriptRunner.new()
	_vn_runner.setup(_vn_stage, _dialogue_box)
	add_child(_vn_runner)

	# Top-right Skip button
	_skip_btn = UITheme.make_ancient_button("Skip", Color(0.98, 0.96, 0.89, 0.92), UITheme.COL_BORDER, 20)
	_skip_btn.custom_minimum_size = Vector2(78, 34)
	_skip_btn.add_theme_font_size_override("font_size", 13)
	_skip_btn.position = Vector2(440, 18)
	_skip_btn.visible = false
	_skip_btn.pressed.connect(func(): _show_stage("gate"))
	add_child(_skip_btn)

	# Top-left Audio Mute toggle button (M6)
	_mute_btn = UITheme.make_ancient_button("❖ 音效", Color(0.98, 0.96, 0.89, 0.92), UITheme.COL_BORDER, 20)
	_mute_btn.custom_minimum_size = Vector2(88, 34)
	_mute_btn.add_theme_font_size_override("font_size", 12)
	_mute_btn.position = Vector2(18, 18)
	_mute_btn.pressed.connect(func():
		AudioManager.is_muted = not AudioManager.is_muted
		_mute_btn.text = "○ 靜音" if AudioManager.is_muted else "❖ 音效"
		if not AudioManager.is_muted:
			AudioManager.play_chime()
	)
	add_child(_mute_btn)

	_hint_dialog = AcceptDialog.new()
	_hint_dialog.title = "提示線索"
	_hint_dialog.dialog_text = "1. 到殿門下抬頭向上看，會看到明代的修建年份。\n2. 若萬曆十五年是1587年，那麼萬曆三十三年是？"
	add_child(_hint_dialog)

func _build_all_stages() -> void:
	_stages["puzzle"] = _build_puzzle_stage()
	_stages["reveal"] = _build_reveal_stage()
	_stages["temple_map"] = _build_temple_map_stage()
	_stages["stone_code"] = _build_stone_code_stage()
	_stages["temple_story"] = _build_temple_story_stage()
	_stages["gate"] = _build_gate_stage()
	_stages["temple_story_2"] = _build_temple_story_2_stage()
	_stages["hongren_riddle"] = _build_hongren_riddle_stage()
	_stages["hongren_explain"] = _build_hongren_explain_stage()
	_stages["oracle"] = _build_oracle_stage()
	_stages["reward"] = _build_reward_stage()
	_stages["gift"] = _build_gift_stage()
	_stages["redeemed"] = _build_redeemed_stage()

	_page14 = StagePage14.new()
	_page14.completed.connect(func(): _play_cutscene_then("before_page15", "page15"))
	_page14.back_requested.connect(func(): _show_stage("hongren_explain"))
	_page14.level_changed.connect(func(_idx: int, bg_path: String):
		if _current_stage == "page14":
			_vn_stage.set_background(bg_path, 0.75, "zoom_in_slow")
			_vn_stage.set_veil(0.38, 0.4)
	)
	_stages["page14"] = _page14

	_page15 = StagePage15.new()
	_page15.completed.connect(func(): _play_cutscene_then("before_page16", "page16"))
	_page15.back_requested.connect(func(): _show_stage("page14"))
	_stages["page15"] = _page15

	_page16 = StagePage16.new()
	_page16.completed.connect(func(): _play_cutscene_then("ending_reward", "reward"))
	_page16.back_requested.connect(func(): _show_stage("page15"))
	_stages["page16"] = _page16

	for k in _stages.keys():
		var ctrl: Control = _stages[k]
		ctrl.visible = false
		_stage_host.add_child(ctrl)

func _show_stage(stage_name: String) -> void:
	_current_stage = stage_name

	_cover_layer.visible = (stage_name == "cover")
	_gallery.visible = (stage_name == "gallery")
	var show_scroll := (stage_name != "cover" and stage_name != "gallery")
	_scroll_frame.visible = show_scroll
	if show_scroll:
		_scroll_frame.unroll(0.62)

	for k in _stages.keys():
		_stages[k].visible = (k == stage_name)

	var early_stages := ["puzzle", "reveal", "temple_map", "stone_code", "temple_story", "temple_story_2", "hongren_riddle", "hongren_explain", "oracle"]
	_skip_btn.visible = (stage_name in early_stages) and (not _full_version_unlocked)

	if stage_name == "oracle" and _leaf_seal_overlay:
		_leaf_seal_overlay.visible = false
	elif stage_name == "gift" and _gift_qr_overlay:
		_gift_qr_overlay.visible = false
	elif stage_name == "page14":
		_page14.reset_stage()
	elif stage_name == "page15":
		_page15.reset_stage()
	elif stage_name == "page16":
		_page16.reset_stage()
	elif stage_name == "reward" and _rw_date_lbl:
		_rw_date_lbl.text = GameData.format_chinese_date(Time.get_date_dict_from_system())
	elif stage_name == "gallery":
		_gallery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_gallery.size = get_viewport().get_visible_rect().size
		_gallery.start_slideshow()

	if stage_name == "cover" or stage_name == "gallery":
		_vn_stage.clear_all_portraits()
	elif stage_name != "page14":
		_vn_stage.set_background("res://assets/images/mg_bg.jpg", 0.5, "none")
		_vn_stage.set_veil(0.76, 0.35)

	if stage_name == "cover":
		_atmosphere.set_mood("cover")
		_play_cover_ink_reveal()
	else:
		if stage_name == "gallery":
			_atmosphere.set_mood("gallery")
		elif stage_name in ["oracle", "page15", "page16"]:
			_atmosphere.set_mood("oracle")
		else:
			_atmosphere.set_mood("reading")
		if stage_name == "puzzle":
			_play_puzzle_intro_anim()
		elif stage_name == "reveal":
			_play_reveal_intro_anim()
		elif stage_name == "temple_story":
			_play_temple_story_intro_anim()
		elif stage_name == "gate":
			_play_gate_intro_anim()
		elif stage_name == "temple_story_2":
			_play_ts2_intro_anim()
		elif stage_name == "hongren_riddle":
			_play_hr_intro_anim()
		elif stage_name == "hongren_explain":
			_play_he_intro_anim()
		elif stage_name == "oracle":
			_play_oracle_intro_anim()
		elif stage_name == "reward":
			_play_reward_intro_anim()
		elif stage_name == "redeemed":
			_play_redeemed_intro_anim()
		# 捲軸展開已自帶漸顯，無須重複整頁淡入
	if stage_name != "hongren_riddle" and _hr_hint_timer:
		_hr_hint_timer.stop()
	if stage_name != "oracle":
		if _oracle_aura_tween and _oracle_aura_tween.is_valid():
			_oracle_aura_tween.kill()
		if _oracle_whisper_tween and _oracle_whisper_tween.is_valid():
			_oracle_whisper_tween.kill()
		if _stage_ink_targets.has(stage_name):
			var targets: Array = _stage_ink_targets[stage_name]
			for i in range(targets.size()):
				var ctrl: CanvasItem = targets[i]
				InkFX.reveal(ctrl, 1.0, float(i) * 0.16, {"edge_glow": 0.32})

func _shake_parchment() -> void:
	_vn_stage.shake(8.0, 0.28)
	var orig_x := _scroll_frame.position.x
	var tw := create_tween()
	tw.tween_property(_scroll_frame, "position:x", orig_x - 8, 0.05)
	tw.tween_property(_scroll_frame, "position:x", orig_x + 8, 0.05)
	tw.tween_property(_scroll_frame, "position:x", orig_x - 5, 0.05)
	tw.tween_property(_scroll_frame, "position:x", orig_x, 0.05)

# ==================== 1. Cover ====================
func _build_cover_stage() -> Control:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)

	_cover_bg_tex = TextureRect.new()
	_cover_bg_tex.texture = load("res://assets/images/mg_bg.jpg") as Texture2D
	_cover_bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cover_bg_tex.pivot_offset = Vector2(270, 480)
	root.add_child(_cover_bg_tex)

	var veil := ColorRect.new()
	veil.color = Color(0.06, 0.05, 0.03, 0.52)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(veil)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 78)
	margin.add_theme_constant_override("margin_bottom", 72)
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	root.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	margin.add_child(vb)

	# 卷首朱紅小印章
	_cover_seal_badge = PanelContainer.new()
	_cover_seal_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color(0.55, 0.15, 0.21, 0.90)
	b_sb.border_color = UITheme.COL_GOLD
	b_sb.set_border_width_all(1)
	b_sb.set_corner_radius_all(4)
	b_sb.content_margin_left = 14
	b_sb.content_margin_right = 14
	b_sb.content_margin_top = 4
	b_sb.content_margin_bottom = 4
	_cover_seal_badge.add_theme_stylebox_override("panel", b_sb)
	var badge_lbl := UITheme.make_label("澳門 · 媽閣古廟", 12, Color("#fbf4e4"), true)
	badge_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	_cover_seal_badge.add_child(badge_lbl)
	vb.add_child(_cover_seal_badge)

	_cover_title_lbl = UITheme.make_label("媽 閣 廟 尋 蹤", 42, Color("#fbf4e4"), true)
	vb.add_child(_cover_title_lbl)
	_cover_sub_lbl = UITheme.make_label("—— 由 GlobalFun Go 製作 ——", 14, Color(0.98, 0.95, 0.89, 0.88), true)
	vb.add_child(_cover_sub_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	_cover_start_btn = UITheme.make_ancient_button("點擊開始", Color("#f5ebd6"), Color("#4a2a17"), 999)
	_cover_start_btn.custom_minimum_size = Vector2(224, 54)
	_cover_start_btn.pivot_offset = Vector2(112, 27)
	_cover_start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_cover_start_btn.pressed.connect(func():
		AudioManager.play_chime()
		_play_cutscene_then("intro_puzzle", "puzzle")
	)
	vb.add_child(_cover_start_btn)
	return root

func _play_cover_ink_reveal() -> void:
	if _cover_bg_tex:
		if _cover_bg_tween and _cover_bg_tween.is_valid():
			_cover_bg_tween.kill()
		_cover_bg_tex.scale = Vector2.ONE
		_cover_bg_tween = create_tween().set_loops()
		_cover_bg_tween.tween_property(_cover_bg_tex, "scale", Vector2(1.07, 1.07), 11.0).set_trans(Tween.TRANS_SINE)
		_cover_bg_tween.tween_property(_cover_bg_tex, "scale", Vector2.ONE, 11.0).set_trans(Tween.TRANS_SINE)

	if _cover_seal_badge:
		_cover_seal_badge.modulate.a = 0.0
		var stw := create_tween()
		stw.tween_property(_cover_seal_badge, "modulate:a", 1.0, 0.55)

	InkFX.reveal(_cover_title_lbl, 1.35, 0.10, {"edge_width": 0.18, "noise_scale": 8.5, "edge_glow": 0.42, "sweep_span": 480.0})
	InkFX.reveal(_cover_sub_lbl, 0.95, 0.50, {"edge_width": 0.14, "edge_glow": 0.25, "sweep_span": 420.0})

	if _cover_start_btn:
		if _cover_btn_tween and _cover_btn_tween.is_valid():
			_cover_btn_tween.kill()
		_cover_start_btn.modulate.a = 0.0
		_cover_start_btn.scale = Vector2(0.95, 0.95)
		var tw := create_tween()
		tw.tween_interval(0.72)
		tw.parallel().tween_property(_cover_start_btn, "modulate:a", 1.0, 0.55)
		tw.parallel().tween_property(_cover_start_btn, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.finished.connect(func():
			if not _cover_layer.visible:
				return
			_cover_btn_tween = create_tween().set_loops()
			_cover_btn_tween.tween_property(_cover_start_btn, "scale", Vector2(1.03, 1.03), 1.5).set_trans(Tween.TRANS_SINE)
			_cover_btn_tween.tween_property(_cover_start_btn, "scale", Vector2.ONE, 1.5).set_trans(Tween.TRANS_SINE)
		)

func _play_cutscene_then(scene_id: String, target_stage: String) -> void:
	if _cover_bg_tween and _cover_bg_tween.is_valid():
		_cover_bg_tween.kill()
	if _cover_btn_tween and _cover_btn_tween.is_valid():
		_cover_btn_tween.kill()
	_cover_layer.visible = false
	_scroll_frame.visible = false
	_skip_btn.visible = false
	_vn_stage.visible = true
	_atmosphere.set_mood("cutscene")
	_vn_runner.play_scene(scene_id, func(): _show_stage(target_stage))
	print("[VN] Playing cutscene: ", scene_id, " | stage_size=", _vn_stage.size, " | dlg_vis=", _dialogue_box.visible, " | dlg_size=", _dialogue_box.size)

# ==================== 2. Puzzle (字謎之煉) ====================
const PUZZLE_POEM_PLAIN := [
	"左有佳人立",
	"右伴良人行",
	"此女原非凡",
	"馭馬平千浪"
]
const PUZZLE_POEM_HINT := [
	"左有[color=#a8202a]佳人[/color]立",
	"右伴[color=#a8202a]良[/color]人行",
	"此[color=#a8202a]女[/color]原非凡",
	"馭[color=#a8202a]馬[/color]平千浪"
]

func _build_puzzle_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 14)

	vb.add_child(UITheme.make_status_header("◆ 第一卷：字謎之煉 ◆"))

	var poem_box := VBoxContainer.new()
	poem_box.add_theme_constant_override("separation", 8)
	vb.add_child(poem_box)

	_puzzle_poem_lines.clear()
	for line_bb in PUZZLE_POEM_PLAIN:
		var rtl := RichTextLabel.new()
		rtl.bbcode_enabled = true
		rtl.fit_content = true
		rtl.scroll_active = false
		rtl.autowrap_mode = TextServer.AUTOWRAP_OFF
		rtl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rtl.add_theme_font_override("normal_font", UITheme.get_kai_font())
		rtl.add_theme_font_size_override("normal_font_size", 31)
		rtl.add_theme_color_override("default_color", UITheme.COL_INK)
		rtl.text = line_bb
		poem_box.add_child(rtl)
		_puzzle_poem_lines.append(rtl)

	vb.add_child(UITheme.make_label("語出閩南，意指何方神聖？\n請於下方輸入謎底以破卷。", 18, UITheme.COL_INK_SOFT))

	_puzzle_input_wrap = VBoxContainer.new()
	(_puzzle_input_wrap as VBoxContainer).add_theme_constant_override("separation", 12)
	vb.add_child(_puzzle_input_wrap)

	var input := UITheme.make_input("輸入二字謎底（繁簡皆可）", 2)
	_puzzle_input_wrap.add_child(input)

	var msg := UITheme.make_label("", 15, UITheme.COL_HIGHLIGHT)
	var btn := UITheme.make_seal_button("確認\n破局")
	btn.pivot_offset = Vector2(42, 42)

	var verify := func():
		var ans := input.text.strip_edges()
		if ans == "":
			msg.text = "◆ 謎底不可空傳。"
			msg.add_theme_color_override("font_color", UITheme.COL_HIGHLIGHT)
			return
		if ans == "娘媽" or ans == "娘妈":
			msg.text = "◆ 破局成功！時空裂隙開啟..."
			msg.add_theme_color_override("font_color", UITheme.COL_SUCCESS)
			AudioManager.play_chime()
			var ok_tw := create_tween()
			ok_tw.tween_property(btn, "scale", Vector2(1.16, 1.16), 0.16).set_trans(Tween.TRANS_BACK)
			ok_tw.tween_property(btn, "scale", Vector2.ONE, 0.16)
			for i in range(_puzzle_poem_lines.size()):
				var rtl: RichTextLabel = _puzzle_poem_lines[i]
				rtl.text = "[color=#8b2635]%s[/color]" % PUZZLE_POEM_PLAIN[i]
			get_tree().create_timer(0.9).timeout.connect(func(): _play_cutscene_then("after_puzzle", "reveal"))
		else:
			msg.text = "◆ 破局失敗：謎底未符，再思之。"
			msg.add_theme_color_override("font_color", UITheme.COL_HIGHLIGHT)
			_shake_parchment()

	btn.pressed.connect(verify)
	input.text_submitted.connect(func(_t): verify.call())
	_puzzle_input_wrap.add_child(btn)
	_puzzle_input_wrap.add_child(msg)

	var hint_btn := UITheme.make_ancient_button("觀字提示", Color(0, 0, 0, 0), UITheme.COL_MUTED, 4)
	hint_btn.custom_minimum_size = Vector2(120, 34)
	hint_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(hint_btn)
	hint_btn.pressed.connect(func():
		_puzzle_hint_active = not _puzzle_hint_active
		AudioManager.play_tick()
		for i in range(_puzzle_poem_lines.size()):
			var rtl: RichTextLabel = _puzzle_poem_lines[i]
			rtl.text = PUZZLE_POEM_HINT[i] if _puzzle_hint_active else PUZZLE_POEM_PLAIN[i]
	)
	return vb

func _play_puzzle_intro_anim() -> void:
	_puzzle_hint_active = false
	for i in range(_puzzle_poem_lines.size()):
		var rtl: RichTextLabel = _puzzle_poem_lines[i]
		rtl.text = PUZZLE_POEM_PLAIN[i]
		InkFX.reveal(rtl, 0.75, float(i) * 0.24, {"edge_glow": 0.30, "sweep_span": 340.0})
	if _puzzle_input_wrap:
		_puzzle_input_wrap.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(0.95)
		tw.tween_property(_puzzle_input_wrap, "modulate:a", 1.0, 0.45)

# ==================== 3. Reveal (娘媽之秘) ====================
func _build_reveal_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 14)

	vb.add_child(UITheme.make_status_header("◆ 秘卷啟示：娘媽之秘 ◆"))
	var title_lbl := UITheme.make_label("謎底：娘媽\n即護佑鏡海之「媽祖」", 26, UITheme.COL_INK, true)
	vb.add_child(title_lbl)
	_register_ink_target("reveal", title_lbl)

	_reveal_frame = PanelContainer.new()
	_reveal_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_reveal_frame.pivot_offset = Vector2(138, 82)
	var f_sb := StyleBoxFlat.new()
	f_sb.bg_color = Color(0.16, 0.10, 0.08, 0.92)
	f_sb.border_color = UITheme.COL_GOLD
	f_sb.set_border_width_all(2)
	f_sb.set_corner_radius_all(6)
	f_sb.set_content_margin_all(6)
	_reveal_frame.add_theme_stylebox_override("panel", f_sb)
	var s_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if s_sh:
		var s_mat := ShaderMaterial.new()
		s_mat.shader = s_sh
		s_mat.set_shader_parameter("glow_intensity", 0.06)
		s_mat.set_shader_parameter("sheen_strength", 0.18)
		_reveal_frame.material = s_mat
	vb.add_child(_reveal_frame)

	var img := TextureRect.new()
	img.texture = load("res://assets/images/1.jpg") as Texture2D
	img.custom_minimum_size = Vector2(260, 150)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_reveal_frame.add_child(img)

	_reveal_body_lbl = UITheme.make_label(
		"媽祖，又稱天后、娘媽，是澳門與沿海地區最重要的海上守護神。\n\n在澳門的歷史長河中，娘媽信仰深植於鏡海（澳門古稱）的每一寸浪花。她慈悲救難，守望平安，是這段冒險幕後最神聖的「時空信物」。",
		17, UITheme.COL_INK_SOFT, false, HORIZONTAL_ALIGNMENT_FILL
	)
	vb.add_child(_reveal_body_lbl)

	var next_btn := UITheme.make_seal_button("繼續\n探索")
	next_btn.pressed.connect(func(): _play_cutscene_then("before_map", "temple_map"))
	vb.add_child(next_btn)
	vb.add_child(_make_back_button("puzzle"))
	return vb

func _play_reveal_intro_anim() -> void:
	if _reveal_frame:
		_reveal_frame.modulate.a = 0.0
		_reveal_frame.scale = Vector2(0.92, 0.92)
		var tw := create_tween()
		tw.tween_interval(0.25)
		tw.parallel().tween_property(_reveal_frame, "modulate:a", 1.0, 0.65)
		tw.parallel().tween_property(_reveal_frame, "scale", Vector2.ONE, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _reveal_body_lbl:
		_reveal_body_lbl.modulate.a = 0.0
		var btw := create_tween()
		btw.tween_interval(0.55)
		btw.tween_property(_reveal_body_lbl, "modulate:a", 1.0, 0.55)

# ==================== 4. Temple Map (澳門媽閣廟輿圖) ====================
func _build_temple_map_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 12)

	vb.add_child(UITheme.make_status_header("◆ 探索進度：第二卷 ◆"))
	var map_title := UITheme.make_label("「澳門媽閣廟」\n開啟解密章程", 23, UITheme.COL_INK, false)
	vb.add_child(map_title)
	_register_ink_target("temple_map", map_title)

	var map_panel := PanelContainer.new()
	map_panel.custom_minimum_size = Vector2(0, 265)
	var m_sb := StyleBoxFlat.new()
	m_sb.bg_color = Color("#d8c39d")
	m_sb.border_color = UITheme.COL_BORDER
	m_sb.set_border_width_all(2)
	m_sb.set_corner_radius_all(6)
	m_sb.set_content_margin_all(12)
	map_panel.add_theme_stylebox_override("panel", m_sb)
	vb.add_child(map_panel)

	var map_vb := VBoxContainer.new()
	map_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	map_vb.add_theme_constant_override("separation", 8)
	map_panel.add_child(map_vb)

	_compass_rose = CompassRose.new()
	map_vb.add_child(_compass_rose)

	map_vb.add_child(UITheme.make_label("◆ 澳門媽閣廟 (22.1863° N, 113.5372° E)", 14, UITheme.COL_HIGHLIGHT, true))
	var nav_btn := UITheme.make_ancient_button("開啟地圖羅盤導引 ↗", Color("#3b2a22"), UITheme.COL_PAPER, 4)
	nav_btn.custom_minimum_size = Vector2(210, 40)
	nav_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	nav_btn.pressed.connect(func():
		_compass_rose.activate_lock()
		AudioManager.play_chime()
		OS.shell_open("https://map.baidu.com/?newmap=1&ie=utf-8&s=s%26wd%3D" + GameData.TEMPLE_NAME.uri_encode())
	)
	map_vb.add_child(nav_btn)

	vb.add_child(UITheme.make_label("觸碰卷中輿圖 啟動羅盤法陣導引\n抵達大門坐標點後 點擊下方印章", 14, UITheme.COL_INK_SOFT))

	var msg := UITheme.make_label("", 14, UITheme.COL_SUCCESS)
	var save_btn := UITheme.make_seal_button("入卷\n存檔")
	save_btn.pivot_offset = Vector2(42, 42)
	save_btn.pressed.connect(func():
		_compass_rose.activate_lock()
		msg.text = "◆ 拓印成功！正在解鎖後續章程..."
		AudioManager.play_chime()
		var tw := create_tween()
		tw.tween_property(save_btn, "scale", Vector2(1.16, 1.16), 0.16).set_trans(Tween.TRANS_BACK)
		tw.tween_property(save_btn, "scale", Vector2.ONE, 0.16)
		get_tree().create_timer(0.85).timeout.connect(func(): _show_stage("stone_code"))
	)
	vb.add_child(save_btn)
	vb.add_child(msg)
	vb.add_child(_make_back_button("reveal"))
	return vb

# ==================== 5. Stone Code (石樑密碼) ====================
func _build_stone_code_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 10)

	vb.add_child(UITheme.make_status_header("◆ 第三卷：石樑密碼 ◆"))
	var sc_title := UITheme.make_label("石樑密碼", 27, UITheme.COL_INK, false)
	vb.add_child(sc_title)
	_register_ink_target("stone_code", sc_title)
	vb.add_child(UITheme.make_label("媽閣廟「神山第一」殿", 16, UITheme.COL_HIGHLIGHT, true))

	vb.add_child(UITheme.make_label(
		"暮色浸潤媽閣山，海風裹著香火氣。\n你站在「神山第一」殿前，手中泛黃的信紙透著歲月痕跡：\n「媽閣石語，藏澳門之根。這殿的誕生之年，是開啟中西交融往事的第一把鑰匙。\n廟門石樑底部，刻著它的年歲，將其轉化為公元記數，便是第一道封印的密碼。」",
		16, UITheme.COL_INK, false, HORIZONTAL_ALIGNMENT_FILL
	))

	# 四位石刻年歲槽位
	var slot_row := HBoxContainer.new()
	slot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slot_row.add_theme_constant_override("separation", 10)
	vb.add_child(slot_row)

	_stone_slots.clear()
	for _i in range(4):
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(46, 52)
		cell.pivot_offset = Vector2(23, 26)
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(0.18, 0.13, 0.10, 0.90)
		csb.border_color = UITheme.COL_BORDER
		csb.set_border_width_all(2)
		csb.set_corner_radius_all(4)
		cell.add_theme_stylebox_override("panel", csb)
		var num_lbl := UITheme.make_label("·", 24, UITheme.COL_GOLD, true)
		num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cell.add_child(num_lbl)
		slot_row.add_child(cell)
		_stone_slots.append(cell)

	var input := UITheme.make_input("0000", 4)
	vb.add_child(input)
	input.text_changed.connect(func(new_text: String):
		for idx in range(4):
			var cell: PanelContainer = _stone_slots[idx]
			var lbl: Label = cell.get_child(0)
			var sb := (cell.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
			if idx < new_text.length():
				lbl.text = new_text.substr(idx, 1)
				sb.border_color = UITheme.COL_GOLD
			else:
				lbl.text = "·"
				sb.border_color = UITheme.COL_BORDER
			cell.add_theme_stylebox_override("panel", sb)
	)

	var msg := UITheme.make_label("", 14, UITheme.COL_HIGHLIGHT)
	var btn := UITheme.make_seal_button("確認\n密碼")
	btn.pivot_offset = Vector2(42, 42)
	var verify := func():
		var code := input.text.strip_edges()
		if code == "1605":
			msg.text = "◆ 封印解除！石樑機關已然重啟..."
			msg.add_theme_color_override("font_color", UITheme.COL_SUCCESS)
			AudioManager.play_chime()
			var btw := create_tween()
			btw.tween_property(btn, "scale", Vector2(1.16, 1.16), 0.16).set_trans(Tween.TRANS_BACK)
			btw.tween_property(btn, "scale", Vector2.ONE, 0.16)
			for idx in range(4):
				var cell: PanelContainer = _stone_slots[idx]
				var sb := (cell.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
				sb.border_color = Color("#66bb6a")
				cell.add_theme_stylebox_override("panel", sb)
				var ctw := create_tween()
				ctw.tween_interval(float(idx) * 0.08)
				ctw.tween_property(cell, "scale", Vector2(1.15, 1.15), 0.12).set_trans(Tween.TRANS_BACK)
				ctw.tween_property(cell, "scale", Vector2.ONE, 0.12)
			get_tree().create_timer(0.95).timeout.connect(func(): _show_stage("temple_story"))
		else:
			msg.text = "◆ 封印未動，再試一次..."
			msg.add_theme_color_override("font_color", UITheme.COL_HIGHLIGHT)
			_shake_parchment()

	btn.pressed.connect(verify)
	input.text_submitted.connect(func(_t): verify.call())
	vb.add_child(btn)
	vb.add_child(msg)

	var hint_btn := UITheme.make_ancient_button("需要線索？", Color(0, 0, 0, 0), UITheme.COL_MUTED, 4)
	hint_btn.custom_minimum_size = Vector2(120, 30)
	hint_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hint_btn.pressed.connect(func(): _hint_dialog.popup_centered())
	vb.add_child(hint_btn)

	vb.add_child(_make_back_button("temple_map"))
	return vb

# ==================== 6. Temple Story (神山第一殿) ====================
func _build_temple_story_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 14)

	vb.add_child(UITheme.make_status_header("★ 恭喜回答正確！"))
	var ts_title := UITheme.make_label("神山第一殿", 27, UITheme.COL_INK, false)
	vb.add_child(ts_title)
	_register_ink_target("temple_story", ts_title)

	_temple_story_frame = PanelContainer.new()
	_temple_story_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var f_sb := StyleBoxFlat.new()
	f_sb.bg_color = Color(0.16, 0.10, 0.08, 0.92)
	f_sb.border_color = UITheme.COL_GOLD
	f_sb.set_border_width_all(2)
	f_sb.set_corner_radius_all(6)
	f_sb.set_content_margin_all(4)
	_temple_story_frame.add_theme_stylebox_override("panel", f_sb)
	var s_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if s_sh:
		var s_mat := ShaderMaterial.new()
		s_mat.shader = s_sh
		s_mat.set_shader_parameter("glow_intensity", 0.06)
		s_mat.set_shader_parameter("sheen_strength", 0.18)
		_temple_story_frame.material = s_mat
	vb.add_child(_temple_story_frame)

	var img := TextureRect.new()
	var tex := load("res://assets/images/3.png") as Texture2D
	img.texture = tex
	var img_w := 340.0
	var img_h := 260.0
	if tex and tex.get_width() > 0 and tex.get_height() > 0:
		var ratio := float(tex.get_width()) / float(tex.get_height())
		img_h = minf(img_w / ratio, 280.0)
		img_w = img_h * ratio
	img.custom_minimum_size = Vector2(img_w, img_h)
	_temple_story_frame.pivot_offset = Vector2(img_w * 0.5 + 4.0, img_h * 0.5 + 4.0)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_temple_story_frame.add_child(img)

	var text_gap := Control.new()
	text_gap.custom_minimum_size = Vector2(0, 12)
	vb.add_child(text_gap)

	_temple_story_body_lbl = UITheme.make_label(
		"此殿建於明萬曆三十三年（1605年）為廟群首進主殿。歷史上，該建築獨具嶺南罕見的「全石作」耐火歇山頂特色，堅固異常。殿前高懸「神山第一」巨匾，因地處神山山前首座殿宇得名。",
		17, UITheme.COL_INK_SOFT, false, HORIZONTAL_ALIGNMENT_FILL
	)
	vb.add_child(_temple_story_body_lbl)

	var next_btn := UITheme.make_seal_button("賡續\n篇章")
	next_btn.pressed.connect(func():
		if _full_version_unlocked:
			_play_cutscene_then("linmo_story", "hongren_riddle")
		else:
			_show_stage("gate")
	)
	vb.add_child(next_btn)
	vb.add_child(_make_back_button("stone_code"))
	return vb

func _play_temple_story_intro_anim() -> void:
	if _temple_story_frame:
		_temple_story_frame.modulate.a = 0.0
		_temple_story_frame.scale = Vector2(0.93, 0.93)
		var tw := create_tween()
		tw.tween_interval(0.2)
		tw.parallel().tween_property(_temple_story_frame, "modulate:a", 1.0, 0.65)
		tw.parallel().tween_property(_temple_story_frame, "scale", Vector2.ONE, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _temple_story_body_lbl:
		_temple_story_body_lbl.modulate.a = 0.0
		var btw := create_tween()
		btw.tween_interval(0.5)
		btw.tween_property(_temple_story_body_lbl, "modulate:a", 1.0, 0.55)

# ==================== 7. Gate (體驗版驗證頁) ====================
func _build_gate_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 12)

	vb.add_child(UITheme.make_status_header("◆ 體驗版・至此一卷 ◆"))
	var gate_title := UITheme.make_label("賡續篇章", 24, UITheme.COL_INK, false)
	vb.add_child(gate_title)
	_register_ink_target("gate", gate_title)

	# 時空法印徽章
	_gate_seal_badge = PanelContainer.new()
	_gate_seal_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_gate_seal_badge.pivot_offset = Vector2(90, 20)
	var g_sb := StyleBoxFlat.new()
	g_sb.bg_color = Color(0.18, 0.12, 0.09, 0.92)
	g_sb.border_color = UITheme.COL_GOLD
	g_sb.set_border_width_all(2)
	g_sb.set_corner_radius_all(20)
	g_sb.content_margin_left = 18
	g_sb.content_margin_right = 18
	g_sb.content_margin_top = 6
	g_sb.content_margin_bottom = 6
	_gate_seal_badge.add_theme_stylebox_override("panel", g_sb)
	var g_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if g_sh:
		var g_mat := ShaderMaterial.new()
		g_mat.shader = g_sh
		g_mat.set_shader_parameter("glow_intensity", 0.12)
		g_mat.set_shader_parameter("sheen_strength", 0.25)
		_gate_seal_badge.material = g_mat
	_gate_seal_lbl = UITheme.make_label("❖ 時空法印 · 未啟 ❖", 14, UITheme.COL_GOLD, true)
	_gate_seal_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	_gate_seal_badge.add_child(_gate_seal_lbl)
	vb.add_child(_gate_seal_badge)

	vb.add_child(UITheme.make_label("體驗版至此，你已走完字謎之煉、石樑密碼、神山第一殿。", 13, UITheme.COL_HIGHLIGHT))
	vb.add_child(UITheme.make_label(
		"前方尚有「媽祖的故事」「石殿秘語」「洗滌凡心」等十餘卷，皆藏在廟宇石階與摩崖題刻之間。\n\n欲暢遊全部內容，請至小紅書購買正式版；取得激活碼後於下方輸入，即可續行。",
		14, UITheme.COL_INK, false, HORIZONTAL_ALIGNMENT_FILL
	))

	var input := UITheme.make_input("請輸入正式版激活碼", 16)
	vb.add_child(input)

	var msg := UITheme.make_label("", 14, UITheme.COL_HIGHLIGHT)
	var btn := UITheme.make_seal_button("驗證\n法印")
	btn.pivot_offset = Vector2(42, 42)
	var verify := func():
		var val := input.text.strip_edges().to_upper()
		if val in GameData.FULL_VERSION_CODES:
			_full_version_unlocked = true
			msg.text = "❖ 法印已合，時空續行..."
			msg.add_theme_color_override("font_color", UITheme.COL_SUCCESS)
			AudioManager.play_chime()
			if _gate_seal_lbl:
				_gate_seal_lbl.text = "❖ 法印已合 · 啟封 ❖"
				_gate_seal_lbl.add_theme_color_override("font_color", Color("#a5d6a7"))
			var stw := create_tween()
			stw.tween_property(_gate_seal_badge, "scale", Vector2(1.14, 1.14), 0.16).set_trans(Tween.TRANS_BACK)
			stw.tween_property(_gate_seal_badge, "scale", Vector2.ONE, 0.16)
			var btw := create_tween()
			btw.tween_property(btn, "scale", Vector2(1.16, 1.16), 0.16).set_trans(Tween.TRANS_BACK)
			btw.tween_property(btn, "scale", Vector2.ONE, 0.16)
			get_tree().create_timer(0.85).timeout.connect(func(): _play_cutscene_then("linmo_story", "hongren_riddle"))
		else:
			msg.text = "◆ 法印未合：請核對激活碼，或購買正式版。"
			msg.add_theme_color_override("font_color", UITheme.COL_HIGHLIGHT)
			_shake_parchment()

	btn.pressed.connect(verify)
	input.text_submitted.connect(func(_t): verify.call())
	vb.add_child(btn)
	vb.add_child(msg)

	var buy_btn := UITheme.make_ancient_button("小紅書 · 購買正式版", Color("#c2352c"), Color("#fff6ee"), 999)
	buy_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buy_btn.pressed.connect(func(): OS.shell_open(GameData.PURCHASE_URL))
	vb.add_child(buy_btn)
	return vb

func _play_gate_intro_anim() -> void:
	if _gate_seal_badge:
		_gate_seal_badge.modulate.a = 0.0
		_gate_seal_badge.scale = Vector2(0.88, 0.88)
		var tw := create_tween()
		tw.tween_interval(0.2)
		tw.parallel().tween_property(_gate_seal_badge, "modulate:a", 1.0, 0.45)
		tw.parallel().tween_property(_gate_seal_badge, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ==================== 8. Temple Story 2 (林默的故事) ====================
func _build_temple_story_2_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 11)

	vb.add_child(UITheme.make_status_header("◆ 媽閣尋蹤：媽祖的故事 ◆"))
	var ts2_title := UITheme.make_label("林默的故事", 24, UITheme.COL_INK, false)
	vb.add_child(ts2_title)
	_register_ink_target("temple_story_2", ts2_title)

	_ts2_frame = PanelContainer.new()
	_ts2_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ts2_frame.pivot_offset = Vector2(146, 68)
	var f_sb := StyleBoxFlat.new()
	f_sb.bg_color = Color(0.16, 0.10, 0.08, 0.92)
	f_sb.border_color = UITheme.COL_GOLD
	f_sb.set_border_width_all(2)
	f_sb.set_corner_radius_all(6)
	f_sb.set_content_margin_all(5)
	_ts2_frame.add_theme_stylebox_override("panel", f_sb)
	var s_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if s_sh:
		var s_mat := ShaderMaterial.new()
		s_mat.shader = s_sh
		s_mat.set_shader_parameter("glow_intensity", 0.06)
		s_mat.set_shader_parameter("sheen_strength", 0.18)
		_ts2_frame.material = s_mat
	vb.add_child(_ts2_frame)

	var img := TextureRect.new()
	img.texture = load("res://assets/images/4.jpg") as Texture2D
	img.custom_minimum_size = Vector2(280, 126)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_ts2_frame.add_child(img)

	_ts2_paras.clear()
	var para_texts := [
		"我本名林默，是唐代「九牧林氏」的後裔。從出生到滿月，我從未啼哭，父母便為我取名「默」，小名「默娘」。",
		"我自幼能預知天象風暴，提前警醒鄉親避禍；亦精通草藥，常為沿海漁民免費診治。當地人感念慈恩，視我為護佑海疆之神祗。",
		"後來，皇帝聽聞我的事蹟，親賜封號……如今，這二字就刻在其中一座廟宇的匾額上。找到它，便能觸及歷史中的真相。"
	]
	for pt in para_texts:
		var p_lbl := UITheme.make_label(pt, 14, UITheme.COL_INK, false, HORIZONTAL_ALIGNMENT_FILL)
		vb.add_child(p_lbl)
		_ts2_paras.append(p_lbl)

	_ts2_next_btn = UITheme.make_ancient_button("關於這座廟宇的故事，點擊了解更多 ↗", UITheme.COL_HIGHLIGHT, UITheme.COL_PAPER, 6)
	_ts2_next_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ts2_next_btn.pressed.connect(func(): _play_cutscene_then("before_hongren_riddle", "hongren_riddle"))
	vb.add_child(_ts2_next_btn)
	vb.add_child(_make_back_button("temple_story"))
	return vb

func _play_ts2_intro_anim() -> void:
	if _ts2_frame:
		_ts2_frame.modulate.a = 0.0
		_ts2_frame.scale = Vector2(0.94, 0.94)
		var tw := create_tween()
		tw.tween_interval(0.18)
		tw.parallel().tween_property(_ts2_frame, "modulate:a", 1.0, 0.6)
		tw.parallel().tween_property(_ts2_frame, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for i in range(_ts2_paras.size()):
		var lbl: Label = _ts2_paras[i]
		lbl.modulate.a = 0.0
		var ptw := create_tween()
		ptw.tween_interval(0.38 + float(i) * 0.22)
		ptw.tween_property(lbl, "modulate:a", 1.0, 0.45)
	if _ts2_next_btn:
		_ts2_next_btn.modulate.a = 0.0
		var ntw := create_tween()
		ntw.tween_interval(1.05)
		ntw.tween_property(_ts2_next_btn, "modulate:a", 1.0, 0.4)

# ==================== 9. Hongren Riddle (石殿秘語) ====================
const HR_HINTS := [
	"①【初窺】：從神山第一殿右側石階向上行，殿外置有鎮風寶瓶。",
	"②【漸晰】：殿中供奉慈容海神，左右立有千里眼、順風耳與侍女。",
	"③【明示】：殿額二字乃明永樂帝御賜封號——『〇仁』殿。"
]

func _build_hongren_riddle_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 13)

	vb.add_child(UITheme.make_status_header("◆ 媽閣尋蹤：第四卷 ◆"))
	var hr_title := UITheme.make_label("石殿秘語", 27, UITheme.COL_INK, false)
	vb.add_child(hr_title)
	_register_ink_target("hongren_riddle", hr_title)

	var poem_box := VBoxContainer.new()
	poem_box.add_theme_constant_override("separation", 6)
	vb.add_child(poem_box)

	_hr_poem_lines.clear()
	for pline in ["古廟第一立濠江，", "殿外寶瓶鎮四方。", "中坐海神慈容莊，", "仙女分持卷與章。", "一眼執斧觀滄海，", "一耳揚旗聽浪長。"]:
		var plbl := UITheme.make_label(pline, 20, UITheme.COL_INK, false)
		poem_box.add_child(plbl)
		_hr_poem_lines.append(plbl)

	# 花崗岩石碑題字預覽框
	_hr_stele_panel = PanelContainer.new()
	_hr_stele_panel.custom_minimum_size = Vector2(256, 44)
	_hr_stele_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hr_stele_panel.pivot_offset = Vector2(128, 22)
	var st_sb := StyleBoxFlat.new()
	st_sb.bg_color = Color(0.18, 0.16, 0.14, 0.94)
	st_sb.border_color = UITheme.COL_BORDER
	st_sb.set_border_width_all(2)
	st_sb.set_corner_radius_all(4)
	st_sb.set_content_margin_all(4)
	_hr_stele_panel.add_theme_stylebox_override("panel", st_sb)
	_hr_stele_lbl = UITheme.make_label("刻石：『   』", 20, UITheme.COL_PAPER, true)
	_hr_stele_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hr_stele_panel.add_child(_hr_stele_lbl)
	vb.add_child(_hr_stele_panel)

	var input := UITheme.make_input("於石碑刻下殿名", 10)
	vb.add_child(input)
	input.text_changed.connect(func(new_text: String):
		var clean := new_text.strip_edges()
		var sb := (_hr_stele_panel.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
		if clean == "":
			_hr_stele_lbl.text = "刻石：『   』"
			_hr_stele_lbl.add_theme_color_override("font_color", UITheme.COL_PAPER)
			sb.border_color = UITheme.COL_BORDER
		else:
			_hr_stele_lbl.text = "刻石：『%s』" % clean
			_hr_stele_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
			sb.border_color = UITheme.COL_GOLD
		_hr_stele_panel.add_theme_stylebox_override("panel", sb)
	)

	var msg := UITheme.make_label("", 15, UITheme.COL_HIGHLIGHT)
	var btn := UITheme.make_seal_button("開啟\n石門", 80)
	btn.pivot_offset = Vector2(40, 40)
	var verify := func():
		var val := input.text.strip_edges()
		if "弘仁" in val or "hongren" in val.to_lower():
			if _hr_hint_timer:
				_hr_hint_timer.stop()
			msg.text = "◆ 殿門震顫，往事浮現..."
			msg.add_theme_color_override("font_color", UITheme.COL_SUCCESS)
			AudioManager.play_bell()
			_vn_stage.shake(5.0, 0.25)
			var sb := (_hr_stele_panel.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
			sb.border_color = Color("#66bb6a")
			_hr_stele_panel.add_theme_stylebox_override("panel", sb)
			_hr_stele_lbl.add_theme_color_override("font_color", Color("#a5d6a7"))
			var stw := create_tween()
			stw.tween_property(_hr_stele_panel, "scale", Vector2(1.10, 1.10), 0.16).set_trans(Tween.TRANS_BACK)
			stw.tween_property(_hr_stele_panel, "scale", Vector2.ONE, 0.16)
			var btw := create_tween()
			btw.tween_property(btn, "scale", Vector2(1.16, 1.16), 0.16).set_trans(Tween.TRANS_BACK)
			btw.tween_property(btn, "scale", Vector2.ONE, 0.16)
			get_tree().create_timer(0.95).timeout.connect(func(): _show_stage("hongren_explain"))
		else:
			msg.text = "◆ 名不副實，石門依舊緊鎖。"
			msg.add_theme_color_override("font_color", UITheme.COL_HIGHLIGHT)
			_shake_parchment()

	btn.pressed.connect(verify)
	input.text_submitted.connect(func(_t): verify.call())
	vb.add_child(btn)
	vb.add_child(msg)

	# 三階段定時靈光提示框（深木金字高對比）
	_hr_hint_box = PanelContainer.new()
	_hr_hint_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h_sb := StyleBoxFlat.new()
	h_sb.bg_color = Color(0.18, 0.12, 0.09, 0.94)
	h_sb.border_color = UITheme.COL_GOLD
	h_sb.set_border_width_all(2)
	h_sb.set_corner_radius_all(6)
	h_sb.set_content_margin_all(12)
	_hr_hint_box.add_theme_stylebox_override("panel", h_sb)
	var h_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if h_sh:
		var h_mat := ShaderMaterial.new()
		h_mat.shader = h_sh
		h_mat.set_shader_parameter("glow_intensity", 0.05)
		h_mat.set_shader_parameter("sheen_strength", 0.08)
		_hr_hint_box.material = h_mat
	vb.add_child(_hr_hint_box)

	var h_vb := VBoxContainer.new()
	h_vb.add_theme_constant_override("separation", 6)
	_hr_hint_box.add_child(h_vb)

	var h_top := HBoxContainer.new()
	h_vb.add_child(h_top)
	_hr_hint_stage_lbl = UITheme.make_label("❖ 靈光感應中…", 15, UITheme.COL_GOLD, true, HORIZONTAL_ALIGNMENT_LEFT)
	_hr_hint_stage_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_top.add_child(_hr_hint_stage_lbl)

	_hr_hint_btn = UITheme.make_ancient_button("再窺靈光", UITheme.COL_HIGHLIGHT, Color("#fbf2df"), 4)
	_hr_hint_btn.custom_minimum_size = Vector2(96, 30)
	_hr_hint_btn.add_theme_font_size_override("font_size", 14)
	_hr_hint_btn.pressed.connect(func(): _advance_hr_hint())
	h_top.add_child(_hr_hint_btn)

	_hr_hint_lbl = UITheme.make_label("靜候片刻，或點擊「再窺靈光」感應三階線索。", 16, Color("#fbf2df"), false, HORIZONTAL_ALIGNMENT_LEFT)
	h_vb.add_child(_hr_hint_lbl)

	_hr_hint_timer = Timer.new()
	_hr_hint_timer.wait_time = 7.0
	_hr_hint_timer.one_shot = false
	_hr_hint_timer.timeout.connect(_advance_hr_hint)
	vb.add_child(_hr_hint_timer)

	vb.add_child(_make_back_button("temple_story"))
	return vb

func _advance_hr_hint() -> void:
	if _hr_hint_step >= HR_HINTS.size():
		if _hr_hint_timer:
			_hr_hint_timer.stop()
		return
	_hr_hint_step += 1
	if _hr_hint_stage_lbl:
		_hr_hint_stage_lbl.text = "❖ 靈光提示 · 第 %d / 3 階 ❖" % _hr_hint_step
	if _hr_hint_lbl:
		_hr_hint_lbl.text = HR_HINTS[_hr_hint_step - 1]
		InkFX.reveal(_hr_hint_lbl, 0.75, 0.0, {"edge_glow": 0.35, "sweep_span": 360.0})
	if _hr_hint_box and _hr_hint_box.material is ShaderMaterial:
		var mat := _hr_hint_box.material as ShaderMaterial
		mat.set_shader_parameter("boost", 0.75)
		var tw := create_tween()
		tw.tween_method(func(v: float): mat.set_shader_parameter("boost", v), 0.75, 0.0, 0.9)
	AudioManager.play_chime()
	if _hr_hint_step >= HR_HINTS.size():
		if _hr_hint_timer:
			_hr_hint_timer.stop()
		if _hr_hint_btn:
			_hr_hint_btn.disabled = true
			_hr_hint_btn.text = "靈光已盡"

func _play_hr_intro_anim() -> void:
	_hr_hint_step = 0
	if _hr_hint_stage_lbl:
		_hr_hint_stage_lbl.text = "❖ 靈光感應中…"
	if _hr_hint_lbl:
		_hr_hint_lbl.text = "靜候片刻，或點擊「再窺靈光」感應三階線索。"
	if _hr_hint_btn:
		_hr_hint_btn.disabled = false
		_hr_hint_btn.text = "再窺靈光"
	if _hr_hint_timer:
		_hr_hint_timer.start()
	for i in range(_hr_poem_lines.size()):
		var lbl: Label = _hr_poem_lines[i]
		InkFX.reveal(lbl, 0.65, 0.12 + float(i) * 0.16, {"edge_glow": 0.30, "sweep_span": 340.0})
	if _hr_stele_panel:
		_hr_stele_panel.modulate.a = 0.0
		_hr_stele_panel.scale = Vector2(0.92, 0.92)
		var tw := create_tween()
		tw.tween_interval(0.55)
		tw.parallel().tween_property(_hr_stele_panel, "modulate:a", 1.0, 0.45)
		tw.parallel().tween_property(_hr_stele_panel, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ==================== 10. Hongren Explain (弘仁解密) ====================
func _build_hongren_explain_stage() -> Control:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 20)

	vb.add_child(UITheme.make_status_header("◆ 媽閣尋蹤：第五卷 ◆"))
	var title_lbl := UITheme.make_label("弘仁解密：神明之德", 27, UITheme.COL_INK, false)
	vb.add_child(title_lbl)
	_he_plaque = _make_plaque("弘  仁", true) as PanelContainer
	_he_plaque.custom_minimum_size = Vector2(276, 92)
	_he_plaque.pivot_offset = Vector2(138, 46)
	vb.add_child(_he_plaque)
	_register_ink_target("hongren_explain", title_lbl)
	_register_ink_target("hongren_explain", _he_plaque.get_child(0))

	var notes_box := VBoxContainer.new()
	notes_box.add_theme_constant_override("separation", 16)
	vb.add_child(notes_box)

	_he_notes.clear()
	var note_texts := [
		"【註】據《昭應錄》記載，明永樂七年（1409 年），媽祖因「屢有護助功」，獲朝廷加封為「護國庇民妙靈昭應弘仁普濟天妃」，此為「弘仁」封號之始。",
		"【註】弘，弘揚，有遍及四方、廣施、光大之意；仁，仁德，指神明救苦救難、護佑百姓的慈悲大德。二者連在一起，即指媽祖護佑海疆萬民平安之意。"
	]
	for nt in note_texts:
		var n_lbl := UITheme.make_label(nt, 18, UITheme.COL_INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
		notes_box.add_child(n_lbl)
		_he_notes.append(n_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	_he_next_btn = UITheme.make_seal_button("賡續\n前行")
	_he_next_btn.pressed.connect(func(): _play_cutscene_then("before_page14", "page14"))
	vb.add_child(_he_next_btn)
	vb.add_child(_make_back_button("hongren_riddle"))
	return vb

func _play_he_intro_anim() -> void:
	if _he_plaque:
		_he_plaque.modulate.a = 0.0
		_he_plaque.scale = Vector2(0.84, 0.84)
		var tw := create_tween()
		tw.tween_interval(0.18)
		tw.parallel().tween_property(_he_plaque, "modulate:a", 1.0, 0.55)
		tw.parallel().tween_property(_he_plaque, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if _he_plaque.material is ShaderMaterial:
			var mat := _he_plaque.material as ShaderMaterial
			mat.set_shader_parameter("boost", 0.85)
			var gtw := create_tween()
			gtw.tween_interval(0.25)
			gtw.tween_method(func(v: float): mat.set_shader_parameter("boost", v), 0.85, 0.0, 1.1).set_trans(Tween.TRANS_SINE)
	for i in range(_he_notes.size()):
		var lbl: Label = _he_notes[i]
		lbl.modulate.a = 0.0
		var ntw := create_tween()
		ntw.tween_interval(0.55 + float(i) * 0.25)
		ntw.tween_property(lbl, "modulate:a", 1.0, 0.45)
	if _he_next_btn:
		_he_next_btn.modulate.a = 0.0
		var btw := create_tween()
		btw.tween_interval(1.0)
		btw.tween_property(_he_next_btn, "modulate:a", 1.0, 0.4)

# ==================== 11. Oracle (承接神諭) ====================
func _build_oracle_stage() -> Control:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)

	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 18)
	root.add_child(vb)

	vb.add_child(UITheme.make_status_header("◆ 媽閣謎題 ◆"))
	var o_title := UITheme.make_label("弘仁殿", 27, UITheme.COL_HIGHLIGHT, true)
	vb.add_child(o_title)
	_register_ink_target("oracle", o_title)

	_oracle_plaque = _make_plaque("弘  仁", true) as PanelContainer
	_oracle_plaque.custom_minimum_size = Vector2(276, 92)
	_oracle_plaque.pivot_offset = Vector2(138, 46)
	vb.add_child(_oracle_plaque)
	_register_ink_target("oracle", _oracle_plaque.get_child(0))

	var text_box := VBoxContainer.new()
	text_box.add_theme_constant_override("separation", 16)
	vb.add_child(text_box)

	_oracle_narr_lbl = UITheme.make_label(
		"塵封的匾額泛起微光，你輕聲唸出「弘仁」二字，剎那間，周遭的香煙彷彿凝結。你隱約聽見一聲輕嘆，那是林默娘的聲音，卻又顯得比往常更深邃、更悠遠。",
		18, Color("#231814"), false, HORIZONTAL_ALIGNMENT_LEFT
	)
	text_box.add_child(_oracle_narr_lbl)

	_oracle_whisper_lbl = UITheme.make_label(
		"「仁者，人也；覺者，佛也。海上的守護只是起點，若要尋得這座靈山的真正造化，你得穿過那道隱形的門，踏上一段洗滌凡心的路。去吧，往高處去，去尋找那位教我慈悲、予我神力的『大士』……」",
		18, Color("#6e1c28"), false, HORIZONTAL_ALIGNMENT_LEFT
	)
	text_box.add_child(_oracle_whisper_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	_oracle_trigger_btn = UITheme.make_ancient_button("承接神諭", UITheme.COL_HIGHLIGHT, UITheme.COL_PAPER, 6)
	_oracle_trigger_btn.custom_minimum_size = Vector2(220, 48)
	_oracle_trigger_btn.pivot_offset = Vector2(110, 24)
	_oracle_trigger_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_oracle_trigger_btn.pressed.connect(func(): _open_leaf_seal_overlay())
	vb.add_child(_oracle_trigger_btn)
	vb.add_child(_make_back_button("hongren_explain"))

	# Leaf Seal Overlay（葉型神諭印章彈出與展開容器）
	_leaf_seal_overlay = Control.new()
	_leaf_seal_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_leaf_seal_overlay.visible = false
	root.add_child(_leaf_seal_overlay)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.05, 0.03, 0.02, 0.60)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_leaf_seal_overlay.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_leaf_seal_overlay.add_child(center)

	_leaf_seal_card = PanelContainer.new()
	_leaf_seal_card.custom_minimum_size = Vector2(360, 0)
	_leaf_seal_card.pivot_offset = Vector2(180, 105)
	var l_sb := StyleBoxFlat.new()
	l_sb.bg_color = Color("#e8d9be")
	l_sb.border_color = UITheme.COL_HIGHLIGHT
	l_sb.set_border_width_all(2)
	l_sb.corner_radius_top_right = 36
	l_sb.corner_radius_bottom_left = 36
	l_sb.shadow_color = Color(0, 0, 0, 0.55)
	l_sb.shadow_size = 22
	l_sb.set_content_margin_all(26)
	_leaf_seal_card.add_theme_stylebox_override("panel", l_sb)
	var l_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if l_sh:
		var l_mat := ShaderMaterial.new()
		l_mat.shader = l_sh
		l_mat.set_shader_parameter("glow_intensity", 0.10)
		l_mat.set_shader_parameter("sheen_strength", 0.22)
		l_mat.set_shader_parameter("boost", 0.0)
		_leaf_seal_card.material = l_mat
	center.add_child(_leaf_seal_card)

	var l_vb := VBoxContainer.new()
	l_vb.add_theme_constant_override("separation", 18)
	_leaf_seal_card.add_child(l_vb)

	_leaf_seal_text_lbl = UITheme.make_label(
		"「靈山引路，殘詩藏真。沿壁而上，唯見硃砂寒紅。將沿途所見之實景，補齊殘片上的缺漏，大士的山門方為你敞開。」",
		18, Color("#6e1c28"), false, HORIZONTAL_ALIGNMENT_LEFT
	)
	l_vb.add_child(_leaf_seal_text_lbl)

	_leaf_seal_go_btn = UITheme.make_ancient_button("踏上尋路之旅 ↗", UITheme.COL_HIGHLIGHT, UITheme.COL_PAPER, 18)
	_leaf_seal_go_btn.pivot_offset = Vector2(100, 23)
	_leaf_seal_go_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_leaf_seal_go_btn.pressed.connect(func(): _play_cutscene_then("before_page14", "page14"))
	l_vb.add_child(_leaf_seal_go_btn)
	return root

func _play_oracle_intro_anim() -> void:
	if _oracle_aura_tween and _oracle_aura_tween.is_valid():
		_oracle_aura_tween.kill()
	if _oracle_whisper_tween and _oracle_whisper_tween.is_valid():
		_oracle_whisper_tween.kill()

	if _oracle_plaque:
		_oracle_plaque.modulate.a = 0.0
		_oracle_plaque.scale = Vector2(0.88, 0.88)
		var ptw := create_tween()
		ptw.tween_interval(0.12)
		ptw.parallel().tween_property(_oracle_plaque, "modulate:a", 1.0, 0.55)
		ptw.parallel().tween_property(_oracle_plaque, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if _oracle_plaque.material is ShaderMaterial:
			var mat := _oracle_plaque.material as ShaderMaterial
			mat.set_shader_parameter("boost", 0.12)
			_oracle_aura_tween = create_tween().set_loops()
			_oracle_aura_tween.tween_method(func(v: float): mat.set_shader_parameter("boost", v), 0.12, 0.55, 1.6).set_trans(Tween.TRANS_SINE)
			_oracle_aura_tween.tween_method(func(v: float): mat.set_shader_parameter("boost", v), 0.55, 0.12, 1.6).set_trans(Tween.TRANS_SINE)

	if _oracle_narr_lbl:
		_oracle_narr_lbl.modulate.a = 0.0
		var ntw := create_tween()
		ntw.tween_interval(0.38)
		ntw.tween_property(_oracle_narr_lbl, "modulate:a", 1.0, 0.55)

	if _oracle_whisper_lbl:
		var total := _oracle_whisper_lbl.get_total_character_count()
		_oracle_whisper_lbl.visible_characters = 0
		_oracle_last_tick_char = 0
		if _oracle_trigger_btn:
			_oracle_trigger_btn.modulate.a = 0.0
		_oracle_whisper_tween = create_tween()
		_oracle_whisper_tween.tween_interval(0.95)
		_oracle_whisper_tween.tween_callback(func(): AudioManager.play_qing())
		_oracle_whisper_tween.tween_method(_on_oracle_whisper_step, 0, total, maxf(float(total) / 22.0, 1.8))
		if _oracle_trigger_btn:
			_oracle_whisper_tween.tween_property(_oracle_trigger_btn, "modulate:a", 1.0, 0.45)

func _on_oracle_whisper_step(count: int) -> void:
	if _oracle_whisper_lbl:
		_oracle_whisper_lbl.visible_characters = count
	if count - _oracle_last_tick_char >= 4:
		_oracle_last_tick_char = count
		AudioManager.play_tick()

func _open_leaf_seal_overlay() -> void:
	if not _leaf_seal_overlay:
		return
	AudioManager.play_bell()
	_vn_stage.shake(4.0, 0.22)
	_leaf_seal_overlay.visible = true
	_leaf_seal_overlay.modulate.a = 0.0
	var otw := create_tween()
	otw.tween_property(_leaf_seal_overlay, "modulate:a", 1.0, 0.25)

	if _leaf_seal_card:
		_leaf_seal_card.modulate.a = 0.0
		_leaf_seal_card.scale = Vector2(0.72, 0.18)
		var ctw := create_tween()
		ctw.parallel().tween_property(_leaf_seal_card, "modulate:a", 1.0, 0.35)
		ctw.parallel().tween_property(_leaf_seal_card, "scale", Vector2.ONE, 0.52).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if _leaf_seal_card.material is ShaderMaterial:
			var mat := _leaf_seal_card.material as ShaderMaterial
			mat.set_shader_parameter("boost", 0.90)
			var gtw := create_tween()
			gtw.tween_method(func(v: float): mat.set_shader_parameter("boost", v), 0.90, 0.10, 1.0).set_trans(Tween.TRANS_SINE)

	if _leaf_seal_text_lbl:
		InkFX.reveal(_leaf_seal_text_lbl, 0.85, 0.22, {"edge_glow": 0.35, "sweep_span": 360.0})

	if _leaf_seal_go_btn:
		_leaf_seal_go_btn.modulate.a = 0.0
		_leaf_seal_go_btn.scale = Vector2(0.88, 0.88)
		var btw := create_tween()
		btw.tween_interval(0.55)
		btw.parallel().tween_property(_leaf_seal_go_btn, "modulate:a", 1.0, 0.35)
		btw.parallel().tween_property(_leaf_seal_go_btn, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ==================== 15. Reward (通關獎勵頁) ====================
func _build_reward_stage() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 12)
	scroll.add_child(vb)

	vb.add_child(UITheme.make_label("CHAPTER FINALE · 終 卷", 11, UITheme.COL_MUTED, true))
	var finale_lbl := UITheme.make_label("圓 滿", 34, UITheme.COL_HIGHLIGHT, true)
	vb.add_child(finale_lbl)
	vb.add_child(UITheme.make_label("媽閣尋蹤 · 十六卷功德俱足", 13, Color("#6d5648")))
	_register_ink_target("reward", finale_lbl)

	_rw_cert = PanelContainer.new()
	_rw_cert.pivot_offset = Vector2(204, 105)
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color("#fffcf3")
	c_sb.border_color = UITheme.COL_GOLD
	c_sb.set_border_width_all(2)
	c_sb.set_corner_radius_all(6)
	c_sb.set_content_margin_all(18)
	_rw_cert.add_theme_stylebox_override("panel", c_sb)
	var c_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if c_sh:
		var c_mat := ShaderMaterial.new()
		c_mat.shader = c_sh
		c_mat.set_shader_parameter("glow_intensity", 0.09)
		c_mat.set_shader_parameter("sheen_strength", 0.22)
		_rw_cert.material = c_mat
	vb.add_child(_rw_cert)

	var c_vb := VBoxContainer.new()
	c_vb.add_theme_constant_override("separation", 8)
	_rw_cert.add_child(c_vb)
	c_vb.add_child(UITheme.make_label("通 關 文 牒", 20, UITheme.COL_INK, true))
	c_vb.add_child(UITheme.make_label("茲證明尋蹤者已踏遍媽閣石階、摩崖題刻與正覺禪林，\n依現場實景完成全部十六卷因果。", 14, UITheme.COL_INK))
	c_vb.add_child(UITheme.make_label("媽 閣 尋 蹤 · 圓 滿", 17, UITheme.COL_HIGHLIGHT, true))
	_rw_date_lbl = UITheme.make_label("", 12, UITheme.COL_MUTED, true)
	c_vb.add_child(_rw_date_lbl)

	# 朱紅「媽閣圓滿」方印
	_rw_stamp = PanelContainer.new()
	_rw_stamp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_rw_stamp.custom_minimum_size = Vector2(68, 68)
	_rw_stamp.pivot_offset = Vector2(34, 34)
	_rw_stamp.rotation_degrees = -8.0
	var st_sb := StyleBoxFlat.new()
	st_sb.bg_color = Color(0.72, 0.16, 0.20, 0.92)
	st_sb.border_color = Color("#f5d08a")
	st_sb.set_border_width_all(2)
	st_sb.set_corner_radius_all(6)
	st_sb.set_content_margin_all(6)
	_rw_stamp.add_theme_stylebox_override("panel", st_sb)
	var st_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if st_sh:
		var st_mat := ShaderMaterial.new()
		st_mat.shader = st_sh
		st_mat.set_shader_parameter("glow_intensity", 0.12)
		st_mat.set_shader_parameter("sheen_strength", 0.26)
		_rw_stamp.material = st_mat
	var st_lbl := UITheme.make_label("媽閣\n圓滿", 15, Color("#fff7e8"), true)
	st_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rw_stamp.add_child(st_lbl)
	c_vb.add_child(_rw_stamp)

	vb.add_child(UITheme.make_label(
		"❖ 通關獎勵\n• 通關文牒：截圖收藏，留作此行紀念\n• 相冊：媽閣廟百年歷史影像展\n• 紀念品領取",
		13, UITheme.COL_INK, false, HORIZONTAL_ALIGNMENT_LEFT
	))

	var gift_btn := UITheme.make_ancient_button("領取紀念品", Color("#b8860b"), Color("#fffcf3"), 999)
	gift_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	gift_btn.pressed.connect(func():
		AudioManager.play_chime()
		_show_stage("gift")
	)
	vb.add_child(gift_btn)

	var gal_btn := UITheme.make_ancient_button("查看相冊", UITheme.COL_HIGHLIGHT, Color("#fff4e6"), 999)
	gal_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	gal_btn.pressed.connect(func(): _show_stage("gallery"))
	vb.add_child(gal_btn)

	var cover_btn := UITheme.make_ancient_button("回到開端", Color(0, 0, 0, 0), Color("#6d5648"), 4)
	cover_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cover_btn.pressed.connect(func(): _show_stage("cover"))
	vb.add_child(cover_btn)
	return scroll

func _play_reward_intro_anim() -> void:
	if _rw_cert:
		_rw_cert.modulate.a = 0.0
		_rw_cert.scale = Vector2(0.94, 0.94)
		var ctw := create_tween()
		ctw.tween_interval(0.18)
		ctw.parallel().tween_property(_rw_cert, "modulate:a", 1.0, 0.5)
		ctw.parallel().tween_property(_rw_cert, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _rw_stamp:
		_rw_stamp.modulate.a = 0.0
		_rw_stamp.scale = Vector2(1.85, 1.85)
		var stw := create_tween()
		stw.tween_interval(0.55)
		stw.parallel().tween_property(_rw_stamp, "modulate:a", 1.0, 0.22)
		stw.parallel().tween_property(_rw_stamp, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		stw.tween_callback(func():
			AudioManager.play_qing()
			_vn_stage.shake(4.0, 0.18)
		)

# ==================== 16. Gift (紀念品領取頁) ====================
func _build_gift_stage() -> Control:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 14)
	scroll.add_child(vb)

	vb.add_child(UITheme.make_status_header("◆ 終卷 · 紀念品領取 ◆"))
	var gift_title := UITheme.make_label("紀念品領取", 28, UITheme.COL_HIGHLIGHT, true)
	vb.add_child(gift_title)
	_register_ink_target("gift", gift_title)

	# 2D 美術圖展示框（預留給豆包生成的無字 2D 素材，Godot Shader/貼花可疊加於此）
	var art_frame := PanelContainer.new()
	art_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var a_sb := StyleBoxFlat.new()
	a_sb.bg_color = Color(0.16, 0.10, 0.08, 0.92)
	a_sb.border_color = UITheme.COL_GOLD
	a_sb.set_border_width_all(2)
	a_sb.set_corner_radius_all(6)
	a_sb.set_content_margin_all(6)
	art_frame.add_theme_stylebox_override("panel", a_sb)
	var a_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if a_sh:
		var a_mat := ShaderMaterial.new()
		a_mat.shader = a_sh
		a_mat.set_shader_parameter("glow_intensity", 0.08)
		a_mat.set_shader_parameter("sheen_strength", 0.20)
		art_frame.material = a_mat
	vb.add_child(art_frame)

	var art_path := "res://assets/images/gift_guli_cafe.png"
	if ResourceLoader.exists(art_path):
		var tex := ResourceLoader.load(art_path) as Texture2D
		var img := TextureRect.new()
		img.texture = tex
		img.custom_minimum_size = Vector2(260, 175)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art_frame.add_child(img)
	else:
		var ph := UITheme.make_label("❖ guli 咖啡 · 紀念品 ❖", 16, UITheme.COL_GOLD, true)
		ph.custom_minimum_size = Vector2(260, 120)
		ph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		art_frame.add_child(ph)

	# 咖啡店資訊卡
	var card := PanelContainer.new()
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color("#fffcf3")
	c_sb.border_color = UITheme.COL_GOLD
	c_sb.set_border_width_all(2)
	c_sb.set_corner_radius_all(6)
	c_sb.set_content_margin_all(16)
	card.add_theme_stylebox_override("panel", c_sb)
	vb.add_child(card)

	var c_vb := VBoxContainer.new()
	c_vb.add_theme_constant_override("separation", 10)
	card.add_child(c_vb)

	c_vb.add_child(UITheme.make_label("guli 咖啡（故里咖啡）", 22, UITheme.COL_HIGHLIGHT, true))

	var div := ColorRect.new()
	div.color = Color(0.83, 0.69, 0.22, 0.38)
	div.custom_minimum_size = Vector2(0, 1)
	c_vb.add_child(div)

	c_vb.add_child(UITheme.make_label("開店時間：週一至週六 07:30 - 18:00", 15, UITheme.COL_INK, false))
	c_vb.add_child(UITheme.make_label("憑本頁或通關文牒可到店領取紀念品", 13, UITheme.COL_INK_SOFT, false))

	var addr_btn := UITheme.make_ancient_button("◆ 地址：澳門大關斜巷23號地下B ↗", Color("#f2e5c9"), UITheme.COL_INK, 6)
	addr_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	addr_btn.custom_minimum_size = Vector2(320, 48)
	addr_btn.add_theme_font_size_override("font_size", 15)
	addr_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	addr_btn.pressed.connect(func():
		AudioManager.play_chime()
		OS.shell_open("https://www.google.com/maps/search/?api=1&query=" + "澳門大關斜巷23號 guli 咖啡".uri_encode())
	)
	c_vb.add_child(addr_btn)
	c_vb.add_child(UITheme.make_label("點擊上方地址即可開啟地圖導航", 12, UITheme.COL_MUTED, false))

	vb.add_child(_make_back_button("reward"))

	# 返回上一頁下方的「點擊兑換」按鈕（以字庫收錄的「兑」避免 Web 版出現方框）
	var redeem_btn := UITheme.make_ancient_button("點擊兑換", Color("#b8860b"), Color("#fffcf3"), 999)
	redeem_btn.custom_minimum_size = Vector2(180, 44)
	redeem_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	redeem_btn.pressed.connect(func(): _open_gift_qr_overlay())
	vb.add_child(redeem_btn)

	# 二維碼彈窗覆蓋層（含「請向店员出示」與核销後的「兑換成功」美術效果）
	_gift_qr_overlay = Control.new()
	_gift_qr_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gift_qr_overlay.visible = false
	root.add_child(_gift_qr_overlay)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.05, 0.03, 0.02, 0.68)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gift_qr_overlay.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gift_qr_overlay.add_child(center)

	_gift_qr_card = PanelContainer.new()
	_gift_qr_card.custom_minimum_size = Vector2(316, 0)
	_gift_qr_card.pivot_offset = Vector2(158, 200)
	var q_sb := StyleBoxFlat.new()
	q_sb.bg_color = Color("#fffcf3")
	q_sb.border_color = UITheme.COL_GOLD
	q_sb.set_border_width_all(3)
	q_sb.set_corner_radius_all(12)
	q_sb.shadow_color = Color(0, 0, 0, 0.55)
	q_sb.shadow_size = 24
	q_sb.set_content_margin_all(22)
	_gift_qr_card.add_theme_stylebox_override("panel", q_sb)
	var q_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if q_sh:
		var q_mat := ShaderMaterial.new()
		q_mat.shader = q_sh
		q_mat.set_shader_parameter("glow_intensity", 0.06)
		q_mat.set_shader_parameter("sheen_strength", 0.16)
		_gift_qr_card.material = q_mat
	center.add_child(_gift_qr_card)

	var card_root := VBoxContainer.new()
	card_root.add_theme_constant_override("separation", 10)
	_gift_qr_card.add_child(card_root)

	# 狀態一：二維碼展示區
	_gift_qr_box = VBoxContainer.new()
	_gift_qr_box.add_theme_constant_override("separation", 10)
	card_root.add_child(_gift_qr_box)

	_gift_qr_box.add_child(UITheme.make_label("❖ 紀念品兑換碼 ❖", 20, UITheme.COL_HIGHLIGHT, true))

	var qr_path := "res://assets/images/gift_redeem_qr.png"
	var qr_img := TextureRect.new()
	qr_img.custom_minimum_size = Vector2(210, 210)
	qr_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	qr_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	qr_img.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if ResourceLoader.exists(qr_path):
		qr_img.texture = ResourceLoader.load(qr_path) as Texture2D
	_gift_qr_box.add_child(qr_img)

	_gift_qr_box.add_child(UITheme.make_label("請向店员出示", 16, UITheme.COL_INK, true))
	_gift_qr_box.add_child(UITheme.make_label("MGM-GULI-2026", 12, UITheme.COL_MUTED, true))

	var confirm_btn := UITheme.make_ancient_button("確認核销", UITheme.COL_HIGHLIGHT, Color("#fffcf3"), 999)
	confirm_btn.custom_minimum_size = Vector2(160, 40)
	confirm_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	confirm_btn.pressed.connect(func(): _trigger_gift_redeem_success())
	_gift_qr_box.add_child(confirm_btn)

	# 狀態二：二維碼消失後的「兑換成功」美術效果
	_gift_success_box = VBoxContainer.new()
	_gift_success_box.add_theme_constant_override("separation", 12)
	_gift_success_box.visible = false
	card_root.add_child(_gift_success_box)

	_gift_success_stamp = PanelContainer.new()
	_gift_success_stamp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_gift_success_stamp.custom_minimum_size = Vector2(88, 88)
	_gift_success_stamp.pivot_offset = Vector2(44, 44)
	_gift_success_stamp.rotation_degrees = -8.0
	var ss_sb := StyleBoxFlat.new()
	ss_sb.bg_color = Color(0.72, 0.16, 0.20, 0.94)
	ss_sb.border_color = Color("#f5d08a")
	ss_sb.set_border_width_all(3)
	ss_sb.set_corner_radius_all(8)
	ss_sb.shadow_color = Color(0.83, 0.69, 0.22, 0.45)
	ss_sb.shadow_size = 16
	ss_sb.set_content_margin_all(8)
	_gift_success_stamp.add_theme_stylebox_override("panel", ss_sb)
	var ss_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if ss_sh:
		var ss_mat := ShaderMaterial.new()
		ss_mat.shader = ss_sh
		ss_mat.set_shader_parameter("glow_intensity", 0.16)
		ss_mat.set_shader_parameter("sheen_strength", 0.32)
		_gift_success_stamp.material = ss_mat
	var ss_lbl := UITheme.make_label("已兑\n換", 19, Color("#fff7e8"), true)
	ss_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gift_success_stamp.add_child(ss_lbl)
	_gift_success_box.add_child(_gift_success_stamp)

	_gift_success_title = UITheme.make_label("兑 換 成 功", 28, UITheme.COL_HIGHLIGHT, true)
	_gift_success_box.add_child(_gift_success_title)

	var s_div := ColorRect.new()
	s_div.color = Color(0.83, 0.69, 0.22, 0.48)
	s_div.custom_minimum_size = Vector2(0, 1)
	_gift_success_box.add_child(s_div)

	_gift_success_box.add_child(UITheme.make_label("❖ guli 咖啡 · 紀念品 ❖", 15, UITheme.COL_INK, true))
	_gift_success_date_lbl = UITheme.make_label("", 12, UITheme.COL_MUTED, true)
	_gift_success_box.add_child(_gift_success_date_lbl)
	_gift_success_box.add_child(UITheme.make_label("MGM-GULI-2026", 12, UITheme.COL_MUTED, true))

	var close_btn := UITheme.make_ancient_button("關閉", Color(0.36, 0.25, 0.21, 0.82), Color("#fffcf3"), 999)
	close_btn.custom_minimum_size = Vector2(120, 36)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func():
		AudioManager.play_tick()
		_gift_qr_overlay.visible = false
	)
	card_root.add_child(close_btn)

	return root

func _open_gift_qr_overlay() -> void:
	if not _gift_qr_overlay:
		return
	AudioManager.play_chime()
	if _gift_qr_box:
		_gift_qr_box.visible = true
		_gift_qr_box.modulate.a = 1.0
	if _gift_success_box:
		_gift_success_box.visible = false
		_gift_success_box.modulate.a = 0.0
	if _gift_qr_card and _gift_qr_card.material is ShaderMaterial:
		(_gift_qr_card.material as ShaderMaterial).set_shader_parameter("boost", 0.0)
	_gift_qr_overlay.visible = true
	_gift_qr_overlay.modulate.a = 0.0
	var otw := create_tween()
	otw.tween_property(_gift_qr_overlay, "modulate:a", 1.0, 0.20)
	if _gift_qr_card:
		_gift_qr_card.scale = Vector2(0.86, 0.86)
		var ctw := create_tween()
		ctw.tween_property(_gift_qr_card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _trigger_gift_redeem_success() -> void:
	if _gift_qr_overlay:
		_gift_qr_overlay.visible = false
	AudioManager.play_chime()
	_show_stage("redeemed")

# ==================== 17. Redeemed (兑換成功頁) ====================
var _redeemed_stamp: PanelContainer
var _redeemed_title: Label
var _redeemed_card: PanelContainer
var _redeemed_date_lbl: Label

func _build_redeemed_stage() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 18)
	scroll.add_child(vb)

	vb.add_child(UITheme.make_status_header("◆ 終卷 · 紀念品領取 ◆"))

	_redeemed_title = UITheme.make_label("兑 換 成 功", 34, UITheme.COL_HIGHLIGHT, true)
	vb.add_child(_redeemed_title)
	_register_ink_target("redeemed", _redeemed_title)

	_redeemed_card = PanelContainer.new()
	_redeemed_card.pivot_offset = Vector2(204, 130)
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color("#fffcf3")
	c_sb.border_color = UITheme.COL_GOLD
	c_sb.set_border_width_all(3)
	c_sb.set_corner_radius_all(10)
	c_sb.shadow_color = Color(0.83, 0.69, 0.22, 0.35)
	c_sb.shadow_size = 18
	c_sb.set_content_margin_all(22)
	_redeemed_card.add_theme_stylebox_override("panel", c_sb)
	var c_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if c_sh:
		var c_mat := ShaderMaterial.new()
		c_mat.shader = c_sh
		c_mat.set_shader_parameter("glow_intensity", 0.10)
		c_mat.set_shader_parameter("sheen_strength", 0.24)
		_redeemed_card.material = c_mat
	vb.add_child(_redeemed_card)

	var c_vb := VBoxContainer.new()
	c_vb.add_theme_constant_override("separation", 12)
	_redeemed_card.add_child(c_vb)

	# 朱紅金邊方印「已兑換」
	_redeemed_stamp = PanelContainer.new()
	_redeemed_stamp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_redeemed_stamp.custom_minimum_size = Vector2(96, 96)
	_redeemed_stamp.pivot_offset = Vector2(48, 48)
	_redeemed_stamp.rotation_degrees = -8.0
	var ss_sb := StyleBoxFlat.new()
	ss_sb.bg_color = Color(0.72, 0.16, 0.20, 0.94)
	ss_sb.border_color = Color("#f5d08a")
	ss_sb.set_border_width_all(3)
	ss_sb.set_corner_radius_all(8)
	ss_sb.shadow_color = Color(0.83, 0.69, 0.22, 0.45)
	ss_sb.shadow_size = 16
	ss_sb.set_content_margin_all(8)
	_redeemed_stamp.add_theme_stylebox_override("panel", ss_sb)
	var ss_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if ss_sh:
		var ss_mat := ShaderMaterial.new()
		ss_mat.shader = ss_sh
		ss_mat.set_shader_parameter("glow_intensity", 0.16)
		ss_mat.set_shader_parameter("sheen_strength", 0.34)
		_redeemed_stamp.material = ss_mat
	var ss_lbl := UITheme.make_label("已兑\n換", 22, Color("#fff7e8"), true)
	ss_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_redeemed_stamp.add_child(ss_lbl)
	c_vb.add_child(_redeemed_stamp)

	var div := ColorRect.new()
	div.color = Color(0.83, 0.69, 0.22, 0.48)
	div.custom_minimum_size = Vector2(0, 1)
	c_vb.add_child(div)

	c_vb.add_child(UITheme.make_label("❖ guli 咖啡 · 紀念品 ❖", 18, UITheme.COL_INK, true))
	c_vb.add_child(UITheme.make_label("請向店员出示此畫面領取紀念品", 15, UITheme.COL_INK_SOFT, false))
	_redeemed_date_lbl = UITheme.make_label("", 13, UITheme.COL_MUTED, true)
	c_vb.add_child(_redeemed_date_lbl)
	c_vb.add_child(UITheme.make_label("MGM-GULI-2026", 13, UITheme.COL_MUTED, true))

	var back_reward_btn := UITheme.make_ancient_button("← 返回結算頁", Color(0.36, 0.25, 0.21, 0.55), UITheme.COL_PAPER, 18)
	back_reward_btn.custom_minimum_size = Vector2(150, 36)
	back_reward_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_reward_btn.pressed.connect(func(): _show_stage("reward"))
	vb.add_child(back_reward_btn)

	var cover_btn := UITheme.make_ancient_button("回到開端", Color(0, 0, 0, 0), Color("#6d5648"), 4)
	cover_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cover_btn.pressed.connect(func(): _show_stage("cover"))
	vb.add_child(cover_btn)
	return scroll

func _play_redeemed_intro_anim() -> void:
	if _redeemed_date_lbl:
		_redeemed_date_lbl.text = GameData.format_chinese_date(Time.get_date_dict_from_system())
	if _redeemed_title:
		InkFX.reveal(_redeemed_title, 0.85, 0.10, {"edge_glow": 0.45, "sweep_span": 320.0})
	if _redeemed_card:
		_redeemed_card.modulate.a = 0.0
		_redeemed_card.scale = Vector2(0.92, 0.92)
		var ctw := create_tween()
		ctw.tween_interval(0.15)
		ctw.parallel().tween_property(_redeemed_card, "modulate:a", 1.0, 0.45)
		ctw.parallel().tween_property(_redeemed_card, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if _redeemed_card.material is ShaderMaterial:
			var mat := _redeemed_card.material as ShaderMaterial
			mat.set_shader_parameter("boost", 0.80)
			var gtw := create_tween()
			gtw.tween_interval(0.25)
			gtw.tween_method(func(v: float): mat.set_shader_parameter("boost", v), 0.80, 0.08, 1.1).set_trans(Tween.TRANS_SINE)
	if _redeemed_stamp:
		_redeemed_stamp.modulate.a = 0.0
		_redeemed_stamp.scale = Vector2(1.95, 1.95)
		var stw := create_tween()
		stw.tween_interval(0.45)
		stw.parallel().tween_property(_redeemed_stamp, "modulate:a", 1.0, 0.22)
		stw.parallel().tween_property(_redeemed_stamp, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		stw.tween_callback(func():
			AudioManager.play_qing()
			_vn_stage.shake(5.0, 0.22)
		)

# ==================== Helpers ====================
func _make_plaque(title_text: String, gold_aura: bool = false) -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(250, 86)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = UITheme.COL_PLAQUE
	sb.border_color = UITheme.COL_GOLD if gold_aura else UITheme.COL_BORDER
	sb.set_border_width_all(4)
	if gold_aura:
		sb.shadow_color = Color(0.83, 0.69, 0.22, 0.48)
		sb.shadow_size = 14
	sb.set_content_margin_all(10)
	p.add_theme_stylebox_override("panel", sb)
	var s_sh := load("res://shaders/seal_glow.gdshader") as Shader
	if s_sh:
		var s_mat := ShaderMaterial.new()
		s_mat.shader = s_sh
		s_mat.set_shader_parameter("glow_intensity", 0.16 if gold_aura else 0.08)
		s_mat.set_shader_parameter("sheen_strength", 0.34 if gold_aura else 0.22)
		s_mat.set_shader_parameter("pulse_speed", 1.45 if gold_aura else 1.1)
		p.material = s_mat
	p.add_child(UITheme.make_label(title_text, 34, UITheme.COL_GOLD, true))
	return p

func _make_back_button(target_stage: String) -> Button:
	var btn := UITheme.make_ancient_button("← 返回上一頁", Color(0.36, 0.25, 0.21, 0.55), UITheme.COL_PAPER, 18)
	btn.custom_minimum_size = Vector2(150, 36)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(func(): _show_stage(target_stage))
	return btn

func _register_ink_target(stage_name: String, ctrl: CanvasItem) -> void:
	if not _stage_ink_targets.has(stage_name):
		_stage_ink_targets[stage_name] = []
	(_stage_ink_targets[stage_name] as Array).append(ctrl)
