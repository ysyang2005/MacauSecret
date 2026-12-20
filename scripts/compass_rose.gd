class_name CompassRose
extends Control

var _outer_angle: float = 0.0
var _inner_angle: float = 0.0
var _needle_angle: float = 0.0
var _spin_boost: float = 0.0
var _pulse_alpha: float = 0.0
var _pulse_radius: float = 0.0
var _time: float = 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(150, 150)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	_time += delta
	var speed_mult := 1.0 + _spin_boost * 6.0
	_outer_angle += delta * 0.22 * speed_mult
	_inner_angle -= delta * 0.34 * speed_mult
	_needle_angle = sin(_time * 2.1) * 0.07 + _spin_boost * 2.4

	if _spin_boost > 0.0:
		_spin_boost = maxf(0.0, _spin_boost - delta * 1.1)
	if _pulse_alpha > 0.0:
		_pulse_alpha = maxf(0.0, _pulse_alpha - delta * 1.4)
		_pulse_radius += delta * 68.0
	queue_redraw()

func activate_lock() -> void:
	_spin_boost = 1.0
	_pulse_alpha = 0.85
	_pulse_radius = 24.0

func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.45

	# 底層微光圓盤
	draw_circle(c, r, Color(0.84, 0.72, 0.51, 0.28))

	# 外環刻紋
	draw_arc(c, r, 0.0, TAU, 48, Color(0.36, 0.25, 0.21, 0.72), 2.0, true)
	draw_arc(c, r * 0.86, 0.0, TAU, 48, Color(0.83, 0.69, 0.22, 0.65), 1.5, true)

	for i in range(16):
		var a := _outer_angle + float(i) * (TAU / 16.0)
		var is_major := (i % 2 == 0)
		var p1 := c + Vector2(cos(a), sin(a)) * (r * (0.78 if is_major else 0.84))
		var p2 := c + Vector2(cos(a), sin(a)) * r
		var col := Color(0.55, 0.15, 0.21, 0.85) if is_major else Color(0.36, 0.25, 0.21, 0.55)
		draw_line(p1, p2, col, 2.0 if is_major else 1.2, true)

	# 內環八角方位線
	draw_arc(c, r * 0.62, 0.0, TAU, 36, Color(0.36, 0.25, 0.21, 0.55), 1.4, true)
	for j in range(4):
		var b := _inner_angle + float(j) * (TAU / 4.0)
		var pt := c + Vector2(cos(b), sin(b)) * (r * 0.62)
		draw_circle(pt, 3.0, Color(0.83, 0.69, 0.22, 0.85))

	# 中央磁針（北紅南金）
	var n_dir := Vector2(sin(_needle_angle), -cos(_needle_angle))
	var side_dir := Vector2(-n_dir.y, n_dir.x)
	var north_tri := PackedVector2Array([
		c + n_dir * (r * 0.52),
		c + side_dir * 6.0,
		c - side_dir * 6.0
	])
	var south_tri := PackedVector2Array([
		c - n_dir * (r * 0.42),
		c + side_dir * 6.0,
		c - side_dir * 6.0
	])
	draw_colored_polygon(north_tri, Color(0.55, 0.15, 0.21, 0.95))
	draw_colored_polygon(south_tri, Color(0.83, 0.69, 0.22, 0.88))
	draw_circle(c, 5.0, Color(0.23, 0.16, 0.13, 1.0))
	draw_circle(c, 2.5, Color(0.95, 0.86, 0.65, 1.0))

	# 法陣校準擴散光環
	if _pulse_alpha > 0.0:
		draw_arc(c, _pulse_radius, 0.0, TAU, 40, Color(0.83, 0.69, 0.22, _pulse_alpha), 2.2, true)
