class_name InkFX
extends RefCounted

const SHADER_PATH := "res://shaders/ink_bleed.gdshader"

static var _cached_shader: Shader = null

static func get_shader() -> Shader:
	if _cached_shader == null:
		_cached_shader = load(SHADER_PATH) as Shader
	return _cached_shader

static func create_material(params: Dictionary = {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = get_shader()
	mat.set_shader_parameter("progress", float(params.get("progress", 1.0)))
	mat.set_shader_parameter("edge_width", float(params.get("edge_width", 0.16)))
	mat.set_shader_parameter("noise_scale", float(params.get("noise_scale", 9.0)))
	mat.set_shader_parameter("direction_bias", float(params.get("direction_bias", 0.55)))
	mat.set_shader_parameter("vertical_sweep", float(params.get("vertical_sweep", 0.0)))
	mat.set_shader_parameter("sweep_span", float(params.get("sweep_span", 460.0)))
	mat.set_shader_parameter("edge_glow", float(params.get("edge_glow", 0.28)))
	if params.has("ink_edge_color"):
		mat.set_shader_parameter("ink_edge_color", params["ink_edge_color"])
	if params.has("glow_color"):
		mat.set_shader_parameter("glow_color", params["glow_color"])
	return mat

static func apply_to(target: CanvasItem, params: Dictionary = {}) -> ShaderMaterial:
	if target == null:
		return null
	var mat: ShaderMaterial
	if target.material is ShaderMaterial and (target.material as ShaderMaterial).shader == get_shader():
		mat = target.material as ShaderMaterial
		for k in params.keys():
			mat.set_shader_parameter(str(k), params[k])
	else:
		mat = create_material(params)
		target.material = mat
	return mat

static func reveal(target: CanvasItem, duration: float = 1.1, delay: float = 0.0, params: Dictionary = {}) -> Tween:
	if target == null or not is_instance_valid(target):
		return null
	var p := params.duplicate()
	p["progress"] = 0.0
	var mat := apply_to(target, p)
	mat.set_shader_parameter("progress", 0.0)

	var tw := target.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(mat, "shader_parameter/progress", 1.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return tw

static func vanish(target: CanvasItem, duration: float = 0.65, params: Dictionary = {}) -> Tween:
	if target == null or not is_instance_valid(target):
		return null
	var mat := apply_to(target, params)
	var tw := target.create_tween()
	tw.tween_property(mat, "shader_parameter/progress", 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	return tw
