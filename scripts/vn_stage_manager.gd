class_name VNStageManager
extends Control

var _shake_root: Control
var _bg_cam: Control
var _bg_a: TextureRect
var _bg_b: TextureRect
var _active_bg_is_a: bool = true
var _veil: ColorRect

var _portrait_left: Control
var _portrait_right: Control
var _left_tex: TextureRect
var _right_tex: TextureRect
var _left_placeholder: PanelContainer
var _right_placeholder: PanelContainer
var _left_ph_lbl: Label
var _right_ph_lbl: Label

var _cam_tween: Tween
var _shake_tween: Tween
var _breath_tween_l: Tween
var _breath_tween_r: Tween
var _current_bg_path: String = ""

func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size = Vector2(540, 960)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

func _build_ui() -> void:
	_shake_root = Control.new()
	_shake_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shake_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shake_root)

	_bg_cam = Control.new()
	_bg_cam.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_cam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shake_root.add_child(_bg_cam)

	_bg_a = _make_bg_rect()
	_bg_b = _make_bg_rect()
	_bg_b.modulate.a = 0.0
	_bg_cam.add_child(_bg_a)
	_bg_cam.add_child(_bg_b)

	_veil = ColorRect.new()
	_veil.color = Color(0.06, 0.04, 0.03, 0.45)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shake_root.add_child(_veil)

	# Left & Right Portrait Containers
	var portrait_layer := Control.new()
	portrait_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shake_root.add_child(portrait_layer)

	_portrait_left = _make_portrait_slot(true)
	_portrait_right = _make_portrait_slot(false)
	portrait_layer.add_child(_portrait_left)
	portrait_layer.add_child(_portrait_right)

func _make_bg_rect() -> TextureRect:
	var tex_rect := TextureRect.new()
	tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tex_rect

func _make_portrait_slot(is_left: bool) -> Control:
	var slot := Control.new()
	slot.custom_minimum_size = Vector2(240, 420)
	slot.size = Vector2(240, 420)
	if is_left:
		slot.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		slot.offset_left = 10
		slot.offset_right = 250
	else:
		slot.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		slot.offset_left = -250
		slot.offset_right = -10
	slot.offset_top = -610
	slot.offset_bottom = -190
	slot.pivot_offset = Vector2(120, 420)
	slot.visible = false
	slot.modulate.a = 0.0
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var tex := TextureRect.new()
	tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(tex)

	# Placeholder card when portrait PNG is not yet exported
	var ph := PanelContainer.new()
	ph.set_anchors_preset(Control.PRESET_CENTER)
	ph.custom_minimum_size = Vector2(160, 220)
	ph.offset_left = -80
	ph.offset_right = 80
	ph.offset_top = -110
	ph.offset_bottom = 110
	ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.10, 0.08, 0.78)
	sb.border_color = UITheme.COL_GOLD
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	ph.add_theme_stylebox_override("panel", sb)
	slot.add_child(ph)

	var ph_lbl := UITheme.make_label("", 15, UITheme.COL_PAPER, true)
	ph_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ph.add_child(ph_lbl)

	if is_left:
		_left_tex = tex
		_left_placeholder = ph
		_left_ph_lbl = ph_lbl
	else:
		_right_tex = tex
		_right_placeholder = ph
		_right_ph_lbl = ph_lbl

	return slot

func set_background(tex_path: String, fade_duration: float = 0.65, camera_mode: String = "zoom_in_slow") -> void:
	if tex_path == "":
		return
	visible = true
	if tex_path != _current_bg_path:
		var is_first_bg := (_current_bg_path == "")
		_current_bg_path = tex_path
		var tex := load(tex_path) as Texture2D
		var incoming := _bg_b if _active_bg_is_a else _bg_a
		var outgoing := _bg_a if _active_bg_is_a else _bg_b
		_active_bg_is_a = not _active_bg_is_a

		incoming.texture = tex
		if is_first_bg or fade_duration <= 0.01:
			incoming.modulate.a = 1.0
			outgoing.modulate.a = 0.0
		else:
			incoming.modulate.a = 0.0
			var tw := create_tween()
			tw.parallel().tween_property(incoming, "modulate:a", 1.0, fade_duration)
			tw.parallel().tween_property(outgoing, "modulate:a", 0.0, fade_duration)

	apply_camera_motion(camera_mode)

func apply_camera_motion(mode: String) -> void:
	if _cam_tween and _cam_tween.is_valid():
		_cam_tween.kill()
	_bg_cam.pivot_offset = size * 0.5
	_bg_cam.scale = Vector2.ONE
	_bg_cam.position = Vector2.ZERO

	if mode == "none" or mode == "":
		return

	_cam_tween = create_tween()
	if mode == "zoom_in_slow":
		_cam_tween.tween_property(_bg_cam, "scale", Vector2(1.08, 1.08), 10.0).set_trans(Tween.TRANS_SINE)
	elif mode == "zoom_out_slow":
		_bg_cam.scale = Vector2(1.08, 1.08)
		_cam_tween.tween_property(_bg_cam, "scale", Vector2.ONE, 10.0).set_trans(Tween.TRANS_SINE)
	elif mode == "pan_left":
		_bg_cam.scale = Vector2(1.06, 1.06)
		_bg_cam.position.x = 14.0
		_cam_tween.tween_property(_bg_cam, "position:x", -14.0, 9.0).set_trans(Tween.TRANS_SINE)
	elif mode == "pan_right":
		_bg_cam.scale = Vector2(1.06, 1.06)
		_bg_cam.position.x = -14.0
		_cam_tween.tween_property(_bg_cam, "position:x", 14.0, 9.0).set_trans(Tween.TRANS_SINE)

func set_veil(alpha: float, duration: float = 0.4) -> void:
	var tw := create_tween()
	tw.tween_property(_veil, "color:a", clampf(alpha, 0.0, 0.95), duration)

func set_portrait(side: String, display_name: String, tex_path: String = "", expr: String = "", focused: bool = true) -> void:
	var is_left := (side == "left")
	var slot := _portrait_left if is_left else _portrait_right
	var tex_rect := _left_tex if is_left else _right_tex
	var ph := _left_placeholder if is_left else _right_placeholder
	var ph_lbl := _left_ph_lbl if is_left else _right_ph_lbl

	if display_name == "" and tex_path == "":
		clear_portrait(side)
		return

	if tex_path != "" and ResourceLoader.exists(tex_path):
		tex_rect.texture = load(tex_path) as Texture2D
		tex_rect.visible = true
		ph.visible = false
	else:
		tex_rect.visible = false
		ph.visible = true
		ph_lbl.text = display_name + ("\n[%s]" % expr if expr != "" else "")

	var was_visible := slot.visible
	slot.visible = true
	if not was_visible:
		slot.modulate.a = 0.0
		var offset_start := -32.0 if is_left else 32.0
		slot.position.x += offset_start
		var tw := create_tween()
		tw.parallel().tween_property(slot, "modulate:a", 1.0, 0.35)
		tw.parallel().tween_property(slot, "position:x", slot.position.x - offset_start, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_start_breathing(is_left)

	_apply_slot_focus(slot, focused)

func set_focus(side: String) -> void:
	if _portrait_left.visible:
		_apply_slot_focus(_portrait_left, side == "left" or side == "both")
	if _portrait_right.visible:
		_apply_slot_focus(_portrait_right, side == "right" or side == "both")

func _apply_slot_focus(slot: Control, focused: bool) -> void:
	var target_col := Color.WHITE if focused else Color(0.58, 0.54, 0.50, 0.92)
	var target_scale := Vector2(1.03, 1.03) if focused else Vector2(0.96, 0.96)
	var tw := create_tween()
	tw.parallel().tween_property(slot, "modulate", target_col, 0.25)
	tw.parallel().tween_property(slot, "scale", target_scale, 0.25).set_trans(Tween.TRANS_QUAD)

func clear_portrait(side: String) -> void:
	var is_left := (side == "left")
	var slot := _portrait_left if is_left else _portrait_right
	if not slot.visible:
		return
	var tw := create_tween()
	tw.tween_property(slot, "modulate:a", 0.0, 0.25)
	tw.finished.connect(func():
		slot.visible = false
		_stop_breathing(is_left)
	)

func clear_all_portraits() -> void:
	clear_portrait("left")
	clear_portrait("right")

func _start_breathing(is_left: bool) -> void:
	_stop_breathing(is_left)
	var target := _left_tex if is_left else _right_tex
	var tw := create_tween().set_loops()
	tw.tween_property(target, "position:y", -4.0, 1.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(target, "position:y", 0.0, 1.8).set_trans(Tween.TRANS_SINE)
	if is_left:
		_breath_tween_l = tw
	else:
		_breath_tween_r = tw

func _stop_breathing(is_left: bool) -> void:
	if is_left and _breath_tween_l and _breath_tween_l.is_valid():
		_breath_tween_l.kill()
	elif (not is_left) and _breath_tween_r and _breath_tween_r.is_valid():
		_breath_tween_r.kill()

func shake(intensity: float = 10.0, duration: float = 0.35) -> void:
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()
	_shake_tween = create_tween()
	var steps := maxi(int(duration / 0.045), 4)
	for i in range(steps):
		var decay := 1.0 - (float(i) / float(steps))
		var dx := randf_range(-intensity, intensity) * decay
		var dy := randf_range(-intensity * 0.6, intensity * 0.6) * decay
		_shake_tween.tween_property(_shake_root, "position", Vector2(dx, dy), 0.045)
	_shake_tween.tween_property(_shake_root, "position", Vector2.ZERO, 0.045)
