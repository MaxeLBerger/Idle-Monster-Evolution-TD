shader_type spatial;
render_mode cull_disabled, specular_disabled;

// Grashalme und Blüten: beidseitig, beleuchtet wie der Boden darunter, im Wind.

uniform float wind = 1.0;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, step(c, vec3(0.04045)));
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = COLOR.a * wind;
	float wave = sin(TIME * 2.1 + wp.x * 0.55 + wp.z * 0.35) + 0.5 * sin(TIME * 3.7 + wp.x * 1.9 + wp.z);
	float swell = 0.55 + 0.45 * sin(TIME * 0.7 - wp.x * 0.16 - wp.z * 0.09);
	vec3 push = vec3(wave, -0.15 * abs(wave), wave * 0.35) * w * 0.10 * swell;
	VERTEX += (push * mat3(MODEL_MATRIX)) / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 0.001);
}

void fragment() {
	ALBEDO = to_linear(clamp(COLOR.rgb, vec3(0.0), vec3(1.0)));
	ROUGHNESS = 1.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
