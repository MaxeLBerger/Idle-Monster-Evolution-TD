shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

// Wirbelnder Nebel im Tor, kühl und blass, nie gruselig.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 inner : source_color = vec3(0.93, 0.92, 1.0);
uniform vec3 outer : source_color = vec3(0.47, 0.44, 0.74);

void fragment() {
	vec2 c = (UV - vec2(0.5, 0.56)) * vec2(2.0, 1.85);
	float r = length(c);
	float a = atan(c.y, c.x);
	float swirl = a / 6.2832 + r * 0.55 - TIME * 0.085;
	float n = texture(noise_tex, vec2(swirl * 2.0, r * 0.7 - TIME * 0.07)).r;
	float m = texture(noise_tex, vec2(swirl * 1.0 + 0.3, r * 1.3 + TIME * 0.045)).r;
	float body = 1.0 - smoothstep(0.62, 1.05, r + (n - 0.5) * 0.55);
	vec3 col = mix(inner, outer, smoothstep(0.05, 0.85, r + (m - 0.5) * 0.9));
	col += vec3(0.35, 0.38, 0.55) * smoothstep(0.60, 0.72, n) * (1.0 - r);
	ALBEDO = col * 1.12;
	ALPHA = body * (0.80 + 0.20 * m);
}
