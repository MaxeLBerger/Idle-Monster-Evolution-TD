shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

// Glühwürmchen, Quellfunken und Blütenblätter als MultiMesh. INSTANCE_CUSTOM: Phase, Tempo, Weite, Helligkeit.
// rise > 0 lässt die Funken aufsteigen und von vorn beginnen.

uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.45);
uniform float energy = 3.0;
uniform float rise = 0.0;
uniform float wander = 0.8;

varying float v_fade;

void vertex() {
	float phase = INSTANCE_CUSTOM.x * 6.283;
	float t = TIME * (0.35 + INSTANCE_CUSTOM.y * 0.5) + phase;
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 move = vec3(sin(t * 0.9) + 0.4 * sin(t * 2.3), 0.5 * sin(t * 1.7 + phase), cos(t * 0.7) + 0.4 * cos(t * 1.9)) * wander * INSTANCE_CUSTOM.z;
	float blink = 0.55 + 0.45 * sin(t * 2.6 + phase * 3.0);
	if (rise > 0.0) {
		float life = fract(TIME * (0.10 + INSTANCE_CUSTOM.y * 0.12) + INSTANCE_CUSTOM.x);
		move.y = life * rise;
		move.xz *= 0.35 + life;
		blink = sin(life * 3.14159);
	}
	v_fade = blink * INSTANCE_CUSTOM.w;
	mat4 facing = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(origin + move, 1.0));
	facing[0] *= length(MODEL_MATRIX[0].xyz);
	facing[1] *= length(MODEL_MATRIX[1].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * facing;
}

void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float core = 1.0 - smoothstep(0.12, 0.30, d);
	float halo = pow(max(1.0 - d, 0.0), 2.0) * 0.45;
	ALBEDO = tint * energy;
	ALPHA = (core + halo) * v_fade;
}
