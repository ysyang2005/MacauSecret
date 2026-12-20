shader_type canvas_item;

// M2.1 水墨暈染顯現 Shader（適用於 Label / RichTextLabel / TextureRect / 印章匾額）
uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform float edge_width : hint_range(0.02, 0.45) = 0.16;
uniform float noise_scale : hint_range(1.0, 32.0) = 9.0;
uniform float direction_bias : hint_range(0.0, 1.0) = 0.55;
uniform float vertical_sweep : hint_range(0.0, 1.0) = 0.0;
uniform float sweep_span : hint_range(40.0, 1200.0) = 460.0;
uniform float edge_glow : hint_range(0.0, 1.0) = 0.28;
uniform vec4 ink_edge_color : source_color = vec4(0.16, 0.07, 0.04, 1.0);
uniform vec4 glow_color : source_color = vec4(0.83, 0.58, 0.20, 1.0);

varying vec2 v_local_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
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
		p *= 2.05;
		amp *= 0.5;
	}
	return v;
}

void vertex() {
	// 記錄局部頂點像素座標，避免字體圖集 UV 造成筆勢與噪聲斷裂
	v_local_pos = VERTEX;
}

void fragment() {
	vec4 base_col = texture(TEXTURE, UV) * COLOR;

	if (progress >= 0.999) {
		COLOR = base_col;
	} else if (progress <= 0.001) {
		COLOR = vec4(base_col.rgb, 0.0);
	} else {
		float n = fbm(v_local_pos * 0.012 * noise_scale);
		float dir_val = mix(
			clamp(v_local_pos.x / sweep_span, 0.0, 1.0),
			clamp(v_local_pos.y / sweep_span, 0.0, 1.0),
			vertical_sweep
		);
		float field = mix(n, dir_val * 0.65 + n * 0.35, direction_bias);

		float threshold = mix(-edge_width, 1.0 + edge_width, progress);
		float mask = 1.0 - smoothstep(threshold - edge_width, threshold, field);

		// 墨水暈染濕潤邊緣帶與微光
		float edge_band = smoothstep(threshold - edge_width * 1.15, threshold - edge_width * 0.35, field)
			* (1.0 - smoothstep(threshold - edge_width * 0.35, threshold + 0.02, field));

		vec3 mixed_rgb = mix(base_col.rgb, ink_edge_color.rgb, clamp(edge_band * 0.75, 0.0, 1.0));
		mixed_rgb = mix(mixed_rgb, glow_color.rgb, clamp(edge_band * edge_glow, 0.0, 1.0));

		COLOR = vec4(mixed_rgb, base_col.a * mask);
	}
}
