extends Node

# 程序化音效合成器（對應原網頁 Web Audio API 音效：鐘聲、磬聲、木魚、搖籤、提示音）
var is_muted: bool = false
const MIX_RATE: float = 44100.0

func play_bell() -> void:
	_play_synth(120.0, 118.0, 2.8, 0.45, "sine")

func play_chime() -> void:
	_play_synth(880.0, 1200.0, 0.75, 0.25, "triangle")

func play_stick() -> void:
	_play_synth(1100.0, 300.0, 0.08, 0.14, "triangle")

func play_muyu() -> void:
	_play_synth(450.0, 150.0, 0.11, 0.30, "sine")

func play_qing() -> void:
	_play_synth(587.33, 585.0, 2.0, 0.28, "sine")

func play_tick() -> void:
	_play_synth(680.0, 320.0, 0.03, 0.08, "sine")

func _play_synth(freq_start: float, freq_end: float, duration: float, volume: float, wave_type: String) -> void:
	if is_muted:
		return
	var player := AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = max(duration + 0.05, 0.2)
	player.stream = gen
	add_child(player)
	player.play()

	var playback := player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		player.queue_free()
		return

	var total_frames := int(duration * MIX_RATE)
	var frames_available := playback.get_frames_available()
	var count := mini(total_frames, frames_available)
	var phase := 0.0

	for i in range(count):
		var t := float(i) / float(maxi(count, 1))
		var freq := lerpf(freq_start, freq_end, t)
		var env := pow(1.0 - t, 2.2)
		var sample := 0.0
		if wave_type == "triangle":
			sample = 2.0 * absf(2.0 * (phase - floorf(phase + 0.5))) - 1.0
		else:
			sample = sin(phase * TAU)
		var val := sample * env * volume
		playback.push_frame(Vector2(val, val))
		phase += freq / MIX_RATE

	get_tree().create_timer(duration + 0.15).timeout.connect(func():
		if is_instance_valid(player):
			player.queue_free()
	)
