// Schildkuppel um ein Wesen: heller Saum und ziehende Bänder, dünner, je weniger Schild bleibt.
shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;

instance uniform float strength = 1.0;

varying float height;

void vertex() {
	height = VERTEX.y;
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float band = smoothstep(0.82, 1.0, sin(height * 13.0 - TIME * 2.6));
	ALBEDO = mix(vec3(0.16, 0.45, 1.0), vec3(0.75, 0.95, 1.0), rim);
	ALPHA = clamp((0.06 + rim * 0.85 + band * 0.2) * (0.4 + 0.6 * strength), 0.0, 1.0);
}
