shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

// Weiche Nebel- und Gischtschwaden, immer zur Kamera gedreht.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(0.75, 0.72, 0.92, 0.5);
uniform float drift = 0.45;
uniform float speed = 0.35;

varying float v_seed;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	v_seed = fract(sin(dot(origin.xz, vec2(12.9898, 78.233))) * 43758.5453);
	float t = TIME * speed + v_seed * 6.283;
	vec3 move = vec3(sin(t) * drift, sin(t * 1.37) * drift * 0.3, cos(t * 0.81) * drift * 0.6);
	float grow = 1.0 + 0.12 * sin(t * 1.9);
	mat4 facing = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(origin + move, 1.0));
	facing[0] *= length(MODEL_MATRIX[0].xyz) * grow;
	facing[1] *= length(MODEL_MATRIX[1].xyz) * grow;
	MODELVIEW_MATRIX = VIEW_MATRIX * facing;
}

void fragment() {
	vec2 c = UV - vec2(0.5);
	float n = texture(noise_tex, UV * 0.55 + vec2(v_seed, v_seed * 0.37) + TIME * vec2(0.025, -0.018)).r;
	float soft = 1.0 - smoothstep(0.12, 0.50, length(c) + (n - 0.5) * 0.38);
	ALBEDO = tint.rgb;
	ALPHA = soft * tint.a;
}
