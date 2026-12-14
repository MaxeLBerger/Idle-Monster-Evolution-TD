shader_type spatial;
render_mode specular_disabled;

// Alles Gewachsene und Gebaute: Eckfarbe, Wind (Alpha) und Eigenleuchten (UV2.x).

uniform float wind = 1.0;
uniform float glow_energy = 2.2;

varying float v_glow;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, step(c, vec3(0.04045)));
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = COLOR.a * wind;
	float gust = 0.6 + 0.4 * sin(TIME * 0.55 + wp.x * 0.12);
	vec3 push = vec3(sin(TIME * 1.6 + wp.x * 0.45 + wp.z * 0.3) + 0.4 * sin(TIME * 3.1 + wp.x * 1.7 + wp.y),
			0.0, 0.6 * cos(TIME * 1.25 + wp.z * 0.6 + wp.y * 0.8)) * w * 0.085 * gust;
	VERTEX += (push * mat3(MODEL_MATRIX)) / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 0.001);
	v_glow = UV2.x;
}

void fragment() {
	vec3 col = to_linear(clamp(COLOR.rgb, vec3(0.0), vec3(1.0)));
	ALBEDO = col;
	ROUGHNESS = 1.0;
	// Leuchtsteine atmen.
	EMISSION = col * v_glow * glow_energy * (0.85 + 0.15 * sin(TIME * 1.8 + NODE_POSITION_WORLD.x));
}
