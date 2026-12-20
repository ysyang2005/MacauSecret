shader_type canvas_item;

// M2.3 古宣紙紋理與歲月暗角 Shader（疊加於羊皮紙卷軸表面）
uniform vec4 paper_tint : source_color = vec4(0.32, 0.20, 0.11, 1.0);
uniform float grain_strength : hint_range(0.0, 0.25) = 0.055;
uniform float vignette_strength : hint_range(0.0, 0.8) = 0.32;
uniform float vignette_softness : hint_range(0.1, 1.0) = 0.55;
uniform float stain_amount : hint_range(0.0, 0.4) = 0.10;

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

void fragment() {
	vec2 uv = UV;

	// 宣紙纖維細微顆粒與局部陳舊茶漬斑點
	float fine_grain = value_noise(uv * 160.0);
	float fiber_h = value_noise(vec2(uv.x * 48.0, uv.y * 190.0));
	float stain = value_noise(uv * 5.5 + vec2(3.1, 7.4));
	float stain_mask = smoothstep(0.55, 0.92, stain) * stain_amount;

	// 邊緣暗角（保持中央閱讀區乾淨透亮）
	vec2 centered = (uv - vec2(0.5)) * vec2(1.15, 1.0);
	float dist = length(centered);
	float vig = smoothstep(0.28, 0.28 + vignette_softness, dist) * vignette_strength;

	float grain_alpha = ((fine_grain * 0.6 + fiber_h * 0.4) - 0.5) * grain_strength;
	float total_alpha = clamp(vig + stain_mask + max(grain_alpha, 0.0), 0.0, 0.65);

	COLOR = vec4(paper_tint.rgb, total_alpha);
}
