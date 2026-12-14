// Leuchtende Augen der Nebelwesen.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;

instance uniform float flash = 0.0;

varying vec3 tint;

void vertex() {
	tint = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + vec3(0.055)) / 1.055, vec3(2.4)), step(vec3(0.04045), COLOR.rgb));
}

void fragment() {
	ALBEDO = tint * (1.0 + UV.x * (1.4 + 0.25 * sin(TIME * 4.0))) + vec3(flash);
}
