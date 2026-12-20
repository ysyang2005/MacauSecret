shader_type canvas_item;

// M2.2 香火霧氣 Shader（程序化 fBm 煙霧上升與微風捲動，無需外部貼圖）
uniform vec4 smoke_color : source_color = vec4(0.95, 0.90, 0.80, 1.0);
uniform vec4 amber_tint : source_color = vec4(0.88, 0.65, 0.30, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.24;
uniform float rise_speed : hint_range(0.01, 0.5) = 0.075;
uniform float swirl_strength : hint_range(0.0, 1.5) = 0.45;
uniform float noise_scale : hint_range(1.0, 12.0) = 3.2;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * value_noise(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		amp *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;

	// 緩慢上升與輕微擺動（模擬廟宇香爐青煙）
	float t = TIME * rise_speed;
	float sway = sin(uv.y * 4.5 - TIME * 0.55) * 0.06 * swirl_strength;
	vec2 q_uv = vec2(uv.x + sway, uv.y + t) * noise_scale;

	float warp = fbm(q_uv + vec2(TIME * 0.03, t * 0.6));
	float smoke = fbm(q_uv + vec2(warp * swirl_strength, t * 0.85));

	// 柔化煙霧輪廓，集中於中下層並向頂部消散
	float wisp = smoothstep(0.32, 0.82, smoke);
	float vert_mask = smoothstep(1.0, 0.62, uv.y) * smoothstep(0.02, 0.55, uv.y);
	float center_glow = exp(-pow((uv.x - 0.5) * 2.1, 2.0)) * smoothstep(0.25, 0.95, uv.y);

	vec3 col = mix(smoke_color.rgb, amber_tint.rgb, clamp(center_glow * 0.45, 0.0, 1.0));
	float alpha = clamp(wisp * vert_mask * density, 0.0, 0.85);

	COLOR = vec4(col, alpha);
}
