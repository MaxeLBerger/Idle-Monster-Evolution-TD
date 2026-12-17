// Nebelgestalten: halb durchscheinend, heller Saum, wehende Fetzen nach unten.
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_never, shadows_disabled;

instance uniform float fade = 1.0;
instance uniform float flash = 0.0;
instance uniform float rage = 0.0;

varying vec3 tint;
varying float height;

void vertex() {
	tint = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + vec3(0.055)) / 1.055, vec3(2.4)), step(vec3(0.04045), COLOR.rgb));
	float w = UV2.x;
	VERTEX.x += sin(TIME * 3.1 + VERTEX.y * 7.0 + NODE_POSITION_WORLD.x * 1.7) * 0.085 * w;
	VERTEX.z += cos(TIME * 2.6 + VERTEX.x * 6.0 + NODE_POSITION_WORLD.z * 1.3) * 0.07 * w;
	height = VERTEX.y;
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.8);
	// Langsam ziehende Schlieren im Körper.
	float swirl = sin(height * 11.0 - TIME * 1.8 + sin(UV2.x * 3.0 + TIME) * 2.0) * 0.5 + 0.5;
	ALBEDO = mix(tint, tint * vec3(1.5, 0.6, 0.85), rage) * (0.92 + 0.16 * swirl);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	// Saum in hellem Mondblau, damit sich die Gestalten von der warmen Wiese abheben.
	EMISSION = tint * vec3(0.18, 0.2, 0.34)
			+ mix(vec3(0.5, 0.66, 1.0), vec3(1.0, 0.22, 0.42), rage) * rim * 0.55
			+ mix(tint, vec3(0.62, 0.95, 1.0), 0.16) * UV.x * 1.4
			+ vec3(flash * 0.6);
	ALPHA = clamp(COLOR.a * mix(0.90, 1.0, rim) * fade, 0.0, 1.0);
}

void light() {
	float wrap = clamp((dot(NORMAL, LIGHT) + 0.7) / 1.7, 0.0, 1.0);
	DIFFUSE_LIGHT += wrap * ATTENUATION * LIGHT_COLOR / PI;
}
