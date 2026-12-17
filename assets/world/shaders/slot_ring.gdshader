shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

// Leuchtring eines Bauplatzes: still (frei wählbar) oder kräftig (unter dem Zeiger).

uniform vec3 tint : source_color = vec3(1.0, 0.85, 0.45);
uniform float strength = 0.0;
uniform float focus = 0.0;

void fragment() {
	vec2 c = (UV - vec2(0.5)) * 2.0;
	float r = length(c);
	float a = atan(c.y, c.x);
	float pulse = 0.5 + 0.5 * sin(TIME * (3.0 + focus * 2.0));
	float ring = smoothstep(0.55, 0.63, r) * (1.0 - smoothstep(0.80, 0.87, r));
	float dashes = smoothstep(0.35, 0.55, 0.5 + 0.5 * sin(a * 8.0 + TIME * 1.4));
	float outer = smoothstep(0.84, 0.88, r) * (1.0 - smoothstep(0.93, 0.97, r)) * dashes;
	float fill = (1.0 - smoothstep(0.1, 0.72, r)) * (0.26 + 0.30 * focus);
	float alpha = (ring * (0.82 + 0.18 * pulse) + outer * min(focus * 2.0, 1.0) + fill) * strength;
	ALBEDO = tint * (1.05 + 0.6 * focus + 0.25 * pulse);
	ALPHA = clamp(alpha, 0.0, 1.0);
}
