shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_opaque;

// Fallendes Wasser. UV.x: quer, UV.y: 0 oben bis 1 unten. COLOR.a: Deckkraft je Schleier.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 body : source_color = vec3(0.36, 0.72, 0.80);
uniform vec3 foam : source_color = vec3(0.92, 0.99, 0.97);

void vertex() {
	VERTEX.x += sin(TIME * 5.0 + UV.y * 14.0 + VERTEX.y * 3.0) * 0.025 * UV.y;
}

void fragment() {
	float fall = UV.y * 0.55 - TIME * 0.75;
	float a = texture(noise_tex, vec2(UV.x * 0.9, fall * 0.6)).r;
	float b = texture(noise_tex, vec2(UV.x * 1.9 + 0.4, fall * 1.1)).r;
	float streak = smoothstep(0.50, 0.62, a * 0.6 + b * 0.4);
	float side = abs(UV.x - 0.5) * 2.0;
	float crash = smoothstep(0.76, 1.0, UV.y + (b - 0.5) * 0.3);
	float lip = 1.0 - smoothstep(0.02, 0.12, UV.y);
	vec3 col = mix(body, foam, clamp(streak * 0.85 + crash + lip * 0.6 + smoothstep(0.7, 0.95, side) * 0.5, 0.0, 1.0));
	ALBEDO = col * (1.02 + 0.35 * crash);
	ALPHA = clamp(mix(0.82, 1.0, streak) * COLOR.a * (1.0 - smoothstep(0.82, 1.0, side + (a - 0.5) * 0.6)), 0.0, 1.0);
}
