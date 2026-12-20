class_name AtmosphereLayer
extends Control

const MIST_SHADER_PATH := "res://shaders/incense_mist.gdshader"

var _mist_rect: ColorRect
var _mist_mat: ShaderMaterial
var _dust_particles: CPUParticles2D
var _mood_tween: Tween

func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size = Vector2(540, 960)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_mist_layer()
	_build_dust_particles()
	set_mood("cover", 0.0)

func _build_mist_layer() -> void:
	_mist_rect = ColorRect.new()
	_mist_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mist_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sh := load(MIST_SHADER_PATH) as Shader
	_mist_mat = ShaderMaterial.new()
	_mist_mat.shader = sh
	_mist_mat.set_shader_parameter("density", 0.24)
	_mist_rect.material = _mist_mat
	add_child(_mist_rect)

func _build_dust_particles() -> void:
	_dust_particles = CPUParticles2D.new()
	_dust_particles.position = Vector2(270, 480)
	_dust_particles.amount = 28
	_dust_particles.lifetime = 7.5
	_dust_particles.preprocess = 3.5
	_dust_particles.randomness = 0.65

	_dust_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust_particles.emission_rect_extents = Vector2(265, 470)

	_dust_particles.direction = Vector2(0.18, -1.0)
	_dust_particles.spread = 38.0
	_dust_particles.gravity = Vector2(3.5, -6.0)
	_dust_particles.initial_velocity_min = 6.0
	_dust_particles.initial_velocity_max = 18.0
	_dust_particles.scale_amount_min = 0.28
	_dust_particles.scale_amount_max = 0.78

	# 淡金光塵粒子漸變貼圖（無需外部 PNG）
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.94, 0.76, 0.95))
	grad.add_point(0.35, Color(0.95, 0.80, 0.45, 0.55))
	grad.set_color(grad.get_point_count() - 1, Color(0.95, 0.80, 0.45, 0.0))

	var gtex := GradientTexture2D.new()
	gtex.width = 24
	gtex.height = 24
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(0.98, 0.5)
	gtex.gradient = grad
	_dust_particles.texture = gtex

	# 生命週期淡入淡出曲線
	var life_grad := Gradient.new()
	life_grad.set_color(0, Color(1, 1, 1, 0.0))
	life_grad.add_point(0.22, Color(1, 1, 1, 0.72))
	life_grad.add_point(0.75, Color(1, 1, 1, 0.55))
	life_grad.set_color(life_grad.get_point_count() - 1, Color(1, 1, 1, 0.0))
	_dust_particles.color_ramp = life_grad

	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_dust_particles.material = add_mat

	add_child(_dust_particles)

func set_mood(mood: String, duration: float = 0.65) -> void:
	var target_density := 0.20
	var target_dust_alpha := 0.75
	match mood:
		"cover":
			target_density = 0.28
			target_dust_alpha = 0.95
		"cutscene":
			target_density = 0.24
			target_dust_alpha = 0.85
		"oracle":
			target_density = 0.34
			target_dust_alpha = 1.0
		"reading":
			target_density = 0.09
			target_dust_alpha = 0.45
		"gallery":
			target_density = 0.14
			target_dust_alpha = 0.65

	if _mood_tween and _mood_tween.is_valid():
		_mood_tween.kill()

	if duration <= 0.01:
		_mist_mat.set_shader_parameter("density", target_density)
		_dust_particles.modulate.a = target_dust_alpha
		return

	_mood_tween = create_tween()
	_mood_tween.parallel().tween_property(_mist_mat, "shader_parameter/density", target_density, duration)
	_mood_tween.parallel().tween_property(_dust_particles, "modulate:a", target_dust_alpha, duration)
