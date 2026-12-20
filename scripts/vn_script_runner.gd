class_name VNScriptRunner
extends Node

signal scene_finished(scene_id: String)

var _stage: VNStageManager
var _dialogue: VNDialogueBox
var _queue: Array = []
var _current_scene_id: String = ""
var _on_done: Callable
var _is_playing: bool = false

func setup(stage: VNStageManager, dialogue: VNDialogueBox) -> void:
	_stage = stage
	_dialogue = dialogue
	if not _dialogue.advance_requested.is_connected(_on_advance):
		_dialogue.advance_requested.connect(_on_advance)

func is_playing() -> bool:
	return _is_playing

func play_scene(scene_id: String, on_done: Callable = Callable()) -> void:
	if not VNStoryData.SCENES.has(scene_id):
		if on_done.is_valid():
			on_done.call()
		return
	var raw: Array = VNStoryData.SCENES[scene_id]
	play_lines(raw, on_done, scene_id)

func play_lines(lines: Array, on_done: Callable = Callable(), scene_id: String = "") -> void:
	_current_scene_id = scene_id
	_queue = lines.duplicate(true)
	_on_done = on_done
	_is_playing = true
	_on_advance()

func stop_scene() -> void:
	_queue.clear()
	_is_playing = false
	if _dialogue:
		_dialogue.hide_box()
	if _stage:
		_stage.clear_all_portraits()

func _on_advance() -> void:
	if not _is_playing:
		return
	if _queue.is_empty():
		_is_playing = false
		_dialogue.hide_box()
		_stage.clear_all_portraits()
		var finished_id := _current_scene_id
		_current_scene_id = ""
		if _on_done.is_valid():
			var cb := _on_done
			_on_done = Callable()
			cb.call()
		scene_finished.emit(finished_id)
		return

	var line: Dictionary = _queue.pop_front()
	_apply_stage_cues(line)
	_dialogue.show_dialogue(str(line.get("speaker", "")), str(line.get("text", "")))

func _apply_stage_cues(line: Dictionary) -> void:
	if line.has("bg"):
		_stage.set_background(str(line["bg"]), 0.65, str(line.get("camera", "zoom_in_slow")))
	elif line.has("camera"):
		_stage.apply_camera_motion(str(line["camera"]))

	if line.has("veil"):
		_stage.set_veil(float(line["veil"]), 0.4)

	if line.has("left"):
		_apply_portrait("left", line["left"])
	if line.has("right"):
		_apply_portrait("right", line["right"])

	if line.has("focus"):
		_stage.set_focus(str(line["focus"]))

	if line.has("shake"):
		_stage.shake(float(line["shake"]), 0.32)

	if line.has("sfx"):
		_play_sfx(str(line["sfx"]))

func _apply_portrait(side: String, data: Variant) -> void:
	if data is String and data == "clear":
		_stage.clear_portrait(side)
		return
	if data is Dictionary:
		var id := str(data.get("id", ""))
		var info: Dictionary = VNStoryData.PORTRAITS.get(id, {})
		var disp := str(data.get("name", info.get("name", id)))
		var path := str(data.get("path", info.get("path", "")))
		var expr := str(data.get("expr", ""))
		_stage.set_portrait(side, disp, path, expr, true)

func _play_sfx(sfx_name: String) -> void:
	match sfx_name:
		"chime":
			AudioManager.play_chime()
		"bell":
			AudioManager.play_bell()
		"muyu":
			AudioManager.play_muyu()
		"qing":
			AudioManager.play_qing()
		"stick":
			AudioManager.play_stick()
