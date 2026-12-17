shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;

// Ferne Gipfel: flach schattiert, nach unten im Dunst verloren. Alpha der Eckfarbe: Nähe (1 nah, 0 fern).

uniform vec3 haze : source_color = vec3(0.70, 0.63, 0.84);
uniform vec3 tint : source_color = vec3(1.0);
uniform float fade_from = -34.0;
uniform float fade_to = -19.0;

varying vec3 wpos;
varying vec3 wnormal;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, step(c, vec3(0.04045)));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnormal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	float sun = clamp(dot(wnormal, normalize(vec3(-0.65, 0.45, 0.35))), 0.0, 1.0);
	vec3 col = to_linear(COLOR.rgb);
	col *= mix(vec3(0.66, 0.66, 0.92), vec3(1.20, 1.02, 0.90), smoothstep(0.15, 0.55, sun));
	col *= tint;
	float near = COLOR.a;
	col = mix(haze, col, mix(0.5, 0.97, near));
	col = mix(haze, col, smoothstep(fade_from, fade_to, wpos.y));
	ALBEDO = col;
}
