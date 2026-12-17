shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

// Bach, Teich und Quellbecken. UV.x: quer (0 und 1 sind Ufer), UV.y: Meter in Fließrichtung.
// Bei radial = true ist UV.x der Abstand von der Mitte (0..1) und UV.y der Winkel.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 deep : source_color = vec3(0.16, 0.52, 0.68);
uniform vec3 shallow : source_color = vec3(0.31, 0.72, 0.79);
uniform vec3 foam : source_color = vec3(0.86, 0.98, 0.95);
uniform vec3 shine : source_color = vec3(0.62, 0.94, 0.89);
uniform float flow = 0.9;
uniform float glow = 0.0;
uniform bool radial = false;
uniform float froth = 0.7;
uniform float rings = 0.0;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(TIME * 2.0 + wpos.x * 2.3 + wpos.z * 1.7) * 0.012;
}

void fragment() {
	float edge = radial ? UV.x : abs(UV.x - 0.5) * 2.0;
	vec2 base = radial ? vec2(UV.y * 3.0, UV.x * 2.2 - TIME * flow * 0.35) : vec2(UV.x * 0.9, UV.y * 0.22 - TIME * flow * 0.22);
	float a = texture(noise_tex, base * vec2(1.0, 1.0)).r;
	float b = texture(noise_tex, base * vec2(1.7, 1.3) + vec2(0.31, -TIME * 0.05)).r;
	float streak = smoothstep(0.63, 0.70, a) * smoothstep(0.45, 0.60, b);
	vec3 col = mix(deep, shallow, smoothstep(0.15, 0.85, edge + (b - 0.5) * 0.35));
	col = mix(col, shine, streak * 0.75);
	float rim = smoothstep(0.82, 0.92, edge + (a - 0.5) * 0.22);
	col = mix(col, foam, rim * froth);
	float ripple = smoothstep(0.82, 1.0, sin(edge * 17.0 - TIME * 2.4 + (a - 0.5) * 2.0)) * rings * smoothstep(0.1, 0.4, edge);
	col = mix(col, foam, ripple * 0.55);
	float sparkle = smoothstep(0.84, 0.90, texture(noise_tex, wpos.xz * 0.19 + TIME * vec2(0.03, 0.021)).r
			* texture(noise_tex, wpos.xz * 0.23 - TIME * vec2(0.024, 0.033)).r * 1.9);
	ALBEDO = col;
	ROUGHNESS = 0.18;
	SPECULAR = 0.5;
	EMISSION = col * (glow * (0.75 + 0.25 * sin(TIME * 1.6 - edge * 5.0)) + 0.06) + foam * sparkle * 1.1 + shine * streak * glow + foam * ripple * glow;
	ALPHA = radial ? 0.94 : mix(0.95, 0.82, rim);
}
