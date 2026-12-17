shader_type spatial;
render_mode cull_disabled, unshaded;
uniform float flap = 1.0;

void vertex() {
	float phase = TIME * 5.3 + floor(VERTEX.z + 0.36) * 1.7;
	float wing = COLOR.a;
	VERTEX.y += flap * (0.12 * sin(TIME * 1.8) + wing * (0.36 * sin(phase) - 0.29));
}

void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
}
