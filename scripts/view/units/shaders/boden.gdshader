// Flache Bodenzeichen: weicher Schatten, Reichweitenkreis, Stärkungsring.
shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;

uniform int mode = 0; // 0 Schatten, 1 Reichweite, 2 Stärkung
instance uniform vec4 tint : source_color = vec4(0.1, 0.08, 0.2, 0.4);
instance uniform float radius = 1.0;

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float a = 0.0;
	if (mode == 0) {
		a = 1.0 - smoothstep(0.35, 1.0, d);
	} else if (mode == 1) {
		float meters = d * radius;
		float edge = radius - meters;
		float ring = smoothstep(0.0, 0.03, edge) * (1.0 - smoothstep(0.09, 0.13, edge));
		float dash = step(0.35, fract(atan(UV.y - 0.5, UV.x - 0.5) / 6.28318 * floor(radius * 9.0) + TIME * 0.35));
		float fill = step(0.0, edge) * (0.10 + 0.22 * smoothstep(0.55, 1.0, d));
		a = max(fill, ring * mix(0.55, 1.0, dash) * 1.6);
	} else {
		float ang = atan(UV.y - 0.5, UV.x - 0.5);
		float ring = smoothstep(0.62, 0.78, d) * (1.0 - smoothstep(0.86, 0.98, d));
		float wave = 0.65 + 0.35 * sin(ang * 6.0 + TIME * 3.0);
		a = ring * wave + (1.0 - smoothstep(0.2, 0.9, d)) * 0.18;
	}
	ALBEDO = tint.rgb;
	ALPHA = clamp(a * tint.a, 0.0, 1.0);
}
