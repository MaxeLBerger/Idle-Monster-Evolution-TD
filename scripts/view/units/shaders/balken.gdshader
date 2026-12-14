// Lebensbalken: immer zur Kamera gedreht, immer obenauf.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled;

instance uniform float fill = 1.0;
instance uniform float ghost = 1.0;
// Restschild als heller Streifen über dem Leben, 0 heißt kein Schild.
instance uniform float shield = 0.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 size = vec2(1.0, 0.17);
	vec2 p = (UV - 0.5) * size;
	float r = 0.085;
	vec2 q = abs(p) - size * 0.5 + vec2(r);
	float d = length(max(q, 0.0)) - r;
	float inner = d + 0.03;
	vec3 color = vec3(0.17, 0.11, 0.08);
	float x = (UV.x - 0.03) / 0.94;
	if (inner < 0.0) {
		color = vec3(0.08, 0.06, 0.09);
		if (x < ghost) {
			color = vec3(0.95, 0.9, 0.75);
		}
		if (x < fill) {
			color = mix(vec3(0.86, 0.2, 0.22), vec3(0.5, 0.82, 0.25), smoothstep(0.2, 0.75, fill));
			color *= 1.15 - 0.35 * UV.y;
		}
		if (x < shield && UV.y < 0.48) {
			color = mix(vec3(0.82, 0.96, 1.0), vec3(0.3, 0.66, 1.0), smoothstep(0.2, 0.48, UV.y));
		}
	}
	ALBEDO = pow(color, vec3(2.2));
	ALPHA = 1.0 - smoothstep(-0.005, 0.005, d);
}
