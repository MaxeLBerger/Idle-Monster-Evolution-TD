shader_type spatial;
render_mode unshaded, depth_prepass_alpha;

void fragment() {
	float edge = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 tint = pow(COLOR.rgb, vec3(2.2));
	ALBEDO = mix(tint, vec3(1.0), 0.21 + 0.23 * (1.0 - edge));
	ALPHA = 0.43 + 0.42 * smoothstep(0.0, 0.85, edge);
}
