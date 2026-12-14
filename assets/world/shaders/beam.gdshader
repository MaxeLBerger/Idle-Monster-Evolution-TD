shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

// Lichtsäule über der Quelle und über wählbaren Bauplätzen. UV.y: 0 oben, 1 unten.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.62, 0.94, 0.89);
uniform float strength = 0.35;

void fragment() {
	float n = texture(noise_tex, vec2(UV.x * 3.0, UV.y * 0.35 + TIME * 0.09)).r;
	float fade = pow(clamp(UV.y, 0.0, 1.0), 1.8);
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = tint;
	ALPHA = fade * smoothstep(0.0, 0.8, facing) * (0.55 + 0.9 * n) * strength;
}
