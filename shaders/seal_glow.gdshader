shader_type canvas_item;

// M2.3 法印與匾額金輝呼吸發光 Shader
uniform vec4 glow_color : source_color = vec4(0.95, 0.76, 0.34, 1.0);
uniform float pulse_speed : hint_range(0.2, 6.0) = 1.6;
uniform float glow_intensity : hint_range(0.0, 0.6) = 0.14;
uniform float sheen_strength : hint_range(0.0, 0.8) = 0.26;
uniform float boost : hint_range(0.0, 1.0) = 0.0;

varying vec2 v_local_pos;

void vertex() {
	v_local_pos = VERTEX;
}

void fragment() {
	vec4 base_col = texture(TEXTURE, UV) * COLOR;
	if (base_col.a <= 0.001) {
		COLOR = base_col;
	} else {
		// 柔和脈動金輝
		float pulse = 0.5 + 0.5 * sin(TIME * pulse_speed);
		float glow = (glow_intensity + boost * 0.22) * (0.45 + 0.55 * pulse);

		// 週期性斜向流光掃過（每 ~4.2 秒掃過一次）
		float diag = (v_local_pos.x + v_local_pos.y) * 0.008;
		float sweep_pos = mod(TIME * 0.55, 3.2) - 0.6;
		float sheen = exp(-pow((diag - sweep_pos) * 4.5, 2.0)) * sheen_strength;

		vec3 final_rgb = base_col.rgb + glow_color.rgb * (glow + sheen);
		COLOR = vec4(final_rgb, base_col.a);
	}
}
