class_name VNDialogueBox
extends Control

signal line_finished
signal advance_requested

@export var chars_per_second: float = 28.0
@export var tick_interval_chars: int = 3

var _box_panel: PanelContainer
var _speaker_badge: PanelContainer
var _speaker_lbl: Label
var _body_rtl: RichTextLabel
var _cursor_lbl: Label
var _log_btn: Button
var _log_overlay: ColorRect
var _log_rtl: RichTextLabel

var _is_typing: bool = false
var _type_tween: Tween
var _cursor_tween: Tween
var _last_tick_count: int = 0
var _history: Array[Dictionary] = []

func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size = Vector2(540, 960)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_start_cursor_anim()
	visible = false

func _build_ui() -> void:
	# Bottom-anchored wrapper
	var bottom_anchor := Control.new()
	bottom_anchor.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_anchor.offset_top = -268
	bottom_anchor.offset_bottom = -22
	bottom_anchor.offset_left = 20
	bottom_anchor.offset_right = -20
	bottom_anchor.mouse_filter = Control.MOUSE_FILTER_STOP
	bottom_anchor.gui_input.connect(_on_box_gui_input)
	add_child(bottom_anchor)

	# Main parchment dialogue panel
	_box_panel = PanelContainer.new()
	_box_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_box_panel.offset_top = 34
	_box_panel.mouse_filter = Control.MOUSE_FILTER_PASS

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.902, 0.835, 0.722, 0.94) # #e6d5b8
	sb.border_color = UITheme.COL_BORDER
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 14
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	_box_panel.add_theme_stylebox_override("panel", sb)
	bottom_anchor.add_child(_box_panel)

	var inner_vb := VBoxContainer.new()
	inner_vb.add_theme_constant_override("separation", 6)
	inner_vb.mouse_filter = Control.MOUSE_FILTER_PASS
	_box_panel.add_child(inner_vb)

	# Body RichTextLabel
	_body_rtl = RichTextLabel.new()
	_body_rtl.bbcode_enabled = true
	_body_rtl.fit_content = false
	_body_rtl.scroll_following = true
	_body_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_rtl.mouse_filter = Control.MOUSE_FILTER_PASS
	_body_rtl.add_theme_font_override("normal_font", UITheme.get_kai_font())
	_body_rtl.add_theme_font_override("bold_font", UITheme.get_serif_font())
	_body_rtl.add_theme_font_size_override("normal_font_size", 20)
	_body_rtl.add_theme_font_size_override("bold_font_size", 20)
	_body_rtl.add_theme_color_override("default_color", UITheme.COL_INK)
	inner_vb.add_child(_body_rtl)

	# Footer bar (Log button + Continue cursor)
	var footer := HBoxContainer.new()
	footer.mouse_filter = Control.MOUSE_FILTER_PASS
	inner_vb.add_child(footer)

	_log_btn = UITheme.make_ancient_button("卷宗回顧", Color(0.36, 0.25, 0.21, 0.16), UITheme.COL_BORDER, 4)
	_log_btn.custom_minimum_size = Vector2(84, 26)
	_log_btn.add_theme_font_size_override("font_size", 12)
	_log_btn.pressed.connect(_open_log)
	footer.add_child(_log_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_PASS
	footer.add_child(spacer)

	_cursor_lbl = UITheme.make_label("❖", 16, UITheme.COL_HIGHLIGHT, true)
	_cursor_lbl.visible = false
	footer.add_child(_cursor_lbl)

	# Speaker seal badge (overlapping top-left)
	_speaker_badge = PanelContainer.new()
	_speaker_badge.position = Vector2(14, 0)
	_speaker_badge.mouse_filter = Control.MOUSE_FILTER_PASS
	var sp_sb := StyleBoxFlat.new()
	sp_sb.bg_color = UITheme.COL_HIGHLIGHT
	sp_sb.border_color = UITheme.COL_GOLD
	sp_sb.set_border_width_all(1)
	sp_sb.set_corner_radius_all(4)
	sp_sb.content_margin_left = 14
	sp_sb.content_margin_right = 14
	sp_sb.content_margin_top = 5
	sp_sb.content_margin_bottom = 5
	_speaker_badge.add_theme_stylebox_override("panel", sp_sb)
	bottom_anchor.add_child(_speaker_badge)

	_speaker_lbl = UITheme.make_label("", 15, UITheme.COL_PAPER, true)
	_speaker_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	_speaker_badge.add_child(_speaker_lbl)

	# History log overlay
	_build_log_overlay()

func _build_log_overlay() -> void:
	_log_overlay = ColorRect.new()
	_log_overlay.color = Color(0.10, 0.07, 0.05, 0.92)
	_log_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_log_overlay.visible = false
	_log_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_log_overlay)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_bottom", 48)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	_log_overlay.add_child(margin)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UITheme.make_parchment_style())
	margin.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	vb.add_child(UITheme.make_status_header("◆ 尋蹤卷宗 · 對話回顧 ◆"))

	_log_rtl = RichTextLabel.new()
	_log_rtl.bbcode_enabled = true
	_log_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_rtl.add_theme_font_override("normal_font", UITheme.get_kai_font())
	_log_rtl.add_theme_font_override("bold_font", UITheme.get_serif_font())
	_log_rtl.add_theme_font_size_override("normal_font_size", 15)
	_log_rtl.add_theme_font_size_override("bold_font_size", 15)
	_log_rtl.add_theme_color_override("default_color", UITheme.COL_INK)
	vb.add_child(_log_rtl)

	var close_btn := UITheme.make_ancient_button("關閉卷宗", UITheme.COL_HIGHLIGHT, UITheme.COL_PAPER, 6)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func(): _log_overlay.visible = false)
	vb.add_child(close_btn)

func show_dialogue(speaker: String, bbcode_text: String) -> void:
	if not visible:
		visible = true
		modulate.a = 0.0
		var tw_in := create_tween()
		tw_in.tween_property(self, "modulate:a", 1.0, 0.25)

	_speaker_badge.visible = (speaker.strip_edges() != "")
	_speaker_lbl.text = speaker

	_body_rtl.text = bbcode_text
	_body_rtl.visible_characters = 0
	_cursor_lbl.visible = false
	_last_tick_count = 0

	_history.append({"speaker": speaker, "text": bbcode_text})
	if _history.size() > 60:
		_history.pop_front()

	var total_chars := _body_rtl.get_total_character_count()
	if total_chars <= 0:
		_finish_typing()
		return

	_is_typing = true
	if _type_tween and _type_tween.is_valid():
		_type_tween.kill()

	var duration := float(total_chars) / maxf(chars_per_second, 1.0)
	_type_tween = create_tween()
	_type_tween.tween_method(_on_type_step, 0, total_chars, duration)
	_type_tween.finished.connect(_finish_typing)

func _on_type_step(count: int) -> void:
	_body_rtl.visible_characters = count
	if count - _last_tick_count >= tick_interval_chars:
		_last_tick_count = count
		if AudioManager.has_method("play_tick"):
			AudioManager.call("play_tick")

func skip_typing() -> void:
	if not _is_typing:
		return
	if _type_tween and _type_tween.is_valid():
		_type_tween.kill()
	_body_rtl.visible_characters = -1
	_finish_typing()

func _finish_typing() -> void:
	_is_typing = false
	_body_rtl.visible_characters = -1
	_cursor_lbl.visible = true
	line_finished.emit()

func hide_box() -> void:
	if not visible:
		return
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	tw.finished.connect(func(): visible = false)

func clear_history() -> void:
	_history.clear()

func _open_log() -> void:
	var lines: Array[String] = []
	for entry in _history:
		var sp: String = entry["speaker"]
		var txt: String = entry["text"]
		if sp != "":
			lines.append("[color=#8b2635][b]【%s】[/b][/color]\n%s" % [sp, txt])
		else:
			lines.append("[color=#5d4037]%s[/color]" % txt)
	_log_rtl.text = "\n\n".join(lines)
	_log_overlay.visible = true

func _start_cursor_anim() -> void:
	_cursor_tween = create_tween().set_loops()
	_cursor_tween.tween_property(_cursor_lbl, "position:y", -4.0, 0.45).as_relative()
	_cursor_tween.tween_property(_cursor_lbl, "position:y", 4.0, 0.45).as_relative()

func _on_box_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_advance_input()
	elif event is InputEventScreenTouch and event.pressed:
		_handle_advance_input()

func _unhandled_input(event: InputEvent) -> void:
	if not visible or _log_overlay.visible:
		return
	if event.is_action_pressed("ui_accept"):
		_handle_advance_input()
		get_viewport().set_input_as_handled()

func _handle_advance_input() -> void:
	if _is_typing:
		skip_typing()
	else:
		advance_requested.emit()
