shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;

// Schmetterlinge als MultiMesh: flattern und ziehen Schleifen. INSTANCE_CUSTOM: Phase, Tempo, Weite.

uniform float wander = 1.0;
uniform float glow = 0.25;

void vertex() {
	float phase = INSTANCE_CUSTOM.x * 6.283;
	float t = TIME * (0.28 + INSTANCE_CUSTOM.y * 0.22) + phase;
	float open = sin(TIME * 15.0 + phase * 5.0) * 0.85 + 0.25;
	float span = VERTEX.x;
	vec3 body = vec3(span * cos(open), abs(span) * sin(open), VERTEX.z);
	float reach = wander * (0.5 + INSTANCE_CUSTOM.z);
	vec3 move = vec3(sin(t) * 1.5 + sin(t * 2.7) * 0.45, 0.22 * sin(t * 3.3) + 0.1 * sin(TIME * 7.0 + phase), cos(t * 0.8) * 1.2) * reach;
	vec2 heading = vec2(cos(t) * 1.5 + cos(t * 2.7) * 1.2, -sin(t * 0.8) * 0.96);
	float yaw = atan(heading.x, heading.y);
	VERTEX = vec3(body.x * cos(yaw) + body.z * sin(yaw), body.y, -body.x * sin(yaw) + body.z * cos(yaw)) + move;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb * glow;
	ROUGHNESS = 1.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
