class_name StageGallery
extends Control

signal finished

var _img_frame: PanelContainer
var _img_rect: TextureRect
var _title_lbl: Label
var _caption_lbl: Label
var _hint_lbl: Label
var _token: int = 0
var _cam_tween: Tween

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)

	var bg := ColorRect.new()
	bg.color = Color("#120d0a")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 66)
	margin.add_theme_constant_override("margin_bottom", 24)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vb)

	# 圖片上方：橫向展館標題與年代標題
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 4)
	top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(top_box)

	var sub_lbl := UITheme.make_label("❖ 媽閣廟百年歷史影像展 ❖", 13, Color(0.83, 0.69, 0.22, 0.85), true, HORIZONTAL_ALIGNMENT_CENTER)
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_box.add_child(sub_lbl)

	_title_lbl = UITheme.make_label("", 26, UITheme.COL_GOLD, true, HORIZONTAL_ALIGNMENT_CENTER)
	_title_lbl.modulate.a = 0.0
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_box.add_child(_title_lbl)

	# 圖片中央：金邊展框（完整顯示橫/直幅歷史照片，不裁切）
	_img_frame = PanelContainer.new()
	_img_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_img_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_img_frame.clip_contents = true
	_img_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var f_sb := StyleBoxFlat.new()
	f_sb.bg_color = Color("#0b0806")
	f_sb.border_color = UITheme.COL_GOLD
	f_sb.set_border_width_all(2)
	f_sb.set_corner_radius_all(6)
	f_sb.set_content_margin_all(6)
	_img_frame.add_theme_stylebox_override("panel", f_sb)
	vb.add_child(_img_frame)

	var clip_wrap := Control.new()
	clip_wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	clip_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip_wrap.clip_contents = true
	clip_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_img_frame.add_child(clip_wrap)

	_img_rect = TextureRect.new()
	_img_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_img_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_img_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_img_rect.modulate.a = 0.0
	_img_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_wrap.add_child(_img_rect)

	# 圖片下方：橫向歷史介紹文字與返回提示
	var bottom_box := VBoxContainer.new()
	bottom_box.add_theme_constant_override("separation", 10)
	bottom_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(bottom_box)

	var cap_panel := PanelContainer.new()
	cap_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color(0.16, 0.11, 0.08, 0.88)
	c_sb.border_color = Color(0.83, 0.69, 0.22, 0.45)
	c_sb.set_border_width_all(1)
	c_sb.set_corner_radius_all(6)
	c_sb.set_content_margin_all(12)
	cap_panel.add_theme_stylebox_override("panel", c_sb)
	bottom_box.add_child(cap_panel)

	_caption_lbl = UITheme.make_label("", 16, Color("#f5ead4"), false, HORIZONTAL_ALIGNMENT_CENTER)
	_caption_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_panel.add_child(_caption_lbl)

	_hint_lbl = UITheme.make_label("輕觸畫面可返回通關文牒", 13, Color(0.95, 0.90, 0.78, 0.68), false, HORIZONTAL_ALIGNMENT_CENTER)
	_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_box.add_child(_hint_lbl)

func start_slideshow() -> void:
	_token += 1
	var my_token := _token
	_play_slide(0, my_token)

func _on_gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
		_token += 1
		if _cam_tween and _cam_tween.is_valid():
			_cam_tween.kill()
		finished.emit()

func _resolve_gallery_texture(item: Dictionary) -> Texture2D:
	var primary: String = item.get("path", "")
	if primary != "":
		var tex := ResourceLoader.load(primary)
		if tex is Texture2D:
			return tex as Texture2D
		var png_alt := primary.replace(".jpg", ".png")
		var tex_alt := ResourceLoader.load(png_alt)
		if tex_alt is Texture2D:
			return tex_alt as Texture2D
	var fallback: String = item.get("fallback", "")
	if fallback != "":
		var tex_fb := ResourceLoader.load(fallback)
		if tex_fb is Texture2D:
			return tex_fb as Texture2D
	return null

func _play_slide(idx: int, my_token: int) -> void:
	if not is_inside_tree() or _token != my_token:
		return
	var item: Dictionary = GameData.GALLERY_ITEMS[idx]
	_img_rect.texture = _resolve_gallery_texture(item)
	_img_rect.pivot_offset = _img_rect.size * 0.5
	_img_rect.modulate.a = 0.0
	var tw_img := create_tween()
	tw_img.tween_property(_img_rect, "modulate:a", 1.0, 0.85)

	if _cam_tween and _cam_tween.is_valid():
		_cam_tween.kill()
	_cam_tween = create_tween()
	if idx % 2 == 0:
		_img_rect.scale = Vector2.ONE
		_cam_tween.tween_property(_img_rect, "scale", Vector2(1.05, 1.05), 3.8).set_trans(Tween.TRANS_SINE)
	else:
		_img_rect.scale = Vector2(1.05, 1.05)
		_cam_tween.tween_property(_img_rect, "scale", Vector2.ONE, 3.8).set_trans(Tween.TRANS_SINE)

	_title_lbl.text = item.get("title", "")
	_title_lbl.modulate.a = 1.0
	InkFX.reveal(_title_lbl, 0.85, 0.15, {"edge_glow": 0.35, "sweep_span": 320.0})

	_caption_lbl.text = item.get("caption", "")
	_caption_lbl.modulate.a = 0.0
	var tw_cap := create_tween()
	tw_cap.tween_interval(0.25)
	tw_cap.tween_property(_caption_lbl, "modulate:a", 1.0, 0.5)

	_hint_lbl.text = "第 %d / %d 幅 · 輕觸畫面可返回通關文牒" % [idx + 1, GameData.GALLERY_ITEMS.size()]

	get_tree().create_timer(3.8).timeout.connect(func():
		if not is_inside_tree() or _token != my_token:
			return
		var next_idx := (idx + 1) % GameData.GALLERY_ITEMS.size()
		_play_slide(next_idx, my_token)
	)
