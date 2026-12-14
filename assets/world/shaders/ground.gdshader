shader_type spatial;
render_mode specular_disabled;

// Boden des Tals: Wiese, Weg, Uferkies, Trittplätze und Fels aus Lage, Steilheit und Abstandskarte.

// R: Abstand zum Weg, G: zum Wasser, B: zu Bauplätzen, je 0..4 m.
uniform sampler2D field_map : filter_linear, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 map_rect;
uniform vec2 spring_pos;
uniform float spring_scale = 1.0;
// Farbiger Lichtschein am Boden (leuchtende Pflanzen, Laternen).
uniform sampler2D pool_map : source_color, filter_linear, repeat_disable, hint_default_black;
uniform vec3 haze_deep : source_color = vec3(0.30, 0.28, 0.45);
uniform vec3 rune_color : source_color = vec3(0.35, 0.95, 0.82);
// 1: flache Felsplatten brechen die Wiese auf, 1: kräftige Gesteinsschichten.
uniform float slabs = 0.0;
// In diesem Rechteck (x, z, Breite, Tiefe), dem Spielfeld, bleibt die Wiese ruhig.
uniform vec4 calm_rect = vec4(0.0);
uniform float strata = 0.0;
uniform float cloud_shade = 1.0;

uniform vec3 grass_light : source_color = vec3(0.56, 0.75, 0.35);
uniform vec3 grass_dark : source_color = vec3(0.37, 0.60, 0.30);
uniform vec3 grass_warm : source_color = vec3(0.70, 0.76, 0.36);
uniform vec3 path_color : source_color = vec3(0.85, 0.76, 0.58);
uniform vec3 path_edge : source_color = vec3(0.72, 0.60, 0.43);
uniform vec3 verge : source_color = vec3(0.62, 0.66, 0.33);
uniform vec3 shore : source_color = vec3(0.70, 0.63, 0.49);
uniform vec3 wet : source_color = vec3(0.24, 0.40, 0.40);
uniform vec3 rock_light : source_color = vec3(0.66, 0.62, 0.59);
uniform vec3 rock_shade : source_color = vec3(0.49, 0.45, 0.53);

varying vec3 wpos;
varying vec3 wnormal;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnormal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec2 p = wpos.xz;
	vec4 dist = texture(field_map, (p - map_rect.xy) / map_rect.zw) * 4.0;
	float n_big = texture(noise_tex, p * 0.021).r;
	float n_mid = texture(noise_tex, p * 0.085 + vec2(0.37, 0.11)).r;
	float n_fine = texture(noise_tex, p * 0.29 + vec2(0.71, 0.53)).r;

	// Wiese in weichen, klar begrenzten Farbflecken wie gemalt.
	vec3 col = mix(grass_dark, grass_light, smoothstep(0.40, 0.60, n_big * 0.65 + n_mid * 0.35));
	col = mix(col, grass_warm, smoothstep(0.62, 0.70, n_mid * 0.55 + n_big * 0.45) * 0.55);
	col *= 0.95 + 0.10 * smoothstep(0.42, 0.58, n_fine);
	// Jede Facette bekommt einen eigenen Ton (Eckfarbe).
	col *= COLOR.r * 2.0;

	float ragged = (n_fine - 0.5) * 0.55 + (n_mid - 0.5) * 0.25;

	// Felsplatten, die aus dem Moos schauen (abseits von Weg und Bauplätzen).
	float plate = texture(noise_tex, p * 0.085 + vec2(0.13, 0.67)).r + (n_fine - 0.5) * 0.04;
	vec2 rel = (p - calm_rect.xy) / max(calm_rect.zw, vec2(0.001));
	float inside = step(0.0, rel.x) * step(rel.x, 1.0) * step(0.0, rel.y) * step(rel.y, 1.0);
	float cut = 0.645 + 0.4 * inside;
	float slab = smoothstep(cut, cut + 0.012, plate) * slabs * smoothstep(1.3, 1.9, dist.r) * smoothstep(1.3, 1.8, dist.b);
	// Gestein mit Schattenkante.
	vec3 slab_col = mix(rock_shade, rock_light, 0.8) * (0.94 + 0.12 * smoothstep(0.45, 0.55, n_fine));
	slab_col = mix(slab_col, rock_shade, smoothstep(cut + 0.026, cut + 0.014, plate) * 0.75);
	col = mix(col, slab_col * (COLOR.r * 2.0), slab);

	// Trittplätze unter den Steinkreisen.
	float camp = 1.0 - smoothstep(0.98, 1.22, dist.b + ragged * 0.8);
	col = mix(col, verge, camp * 0.85);

	// Weg mit dunklerer Kante und trockenem Saum.
	float pd = dist.r + ragged * 0.45;
	col = mix(col, verge, (1.0 - smoothstep(1.02, 1.38, pd)) * 0.85);
	vec3 dirt = path_color * (0.95 + 0.11 * smoothstep(0.38, 0.62, n_mid));
	dirt = mix(dirt, path_edge, smoothstep(0.54, 0.74, pd));
	dirt *= 1.0 + 0.07 * smoothstep(0.60, 0.68, n_fine) - 0.08 * smoothstep(0.30, 0.38, 1.0 - n_fine) * step(0.5, n_mid);
	col = mix(col, dirt, 1.0 - smoothstep(0.88, 0.96, pd));

	// Uferkies und nasser Grund.
	float wd = dist.g + ragged * 0.7;
	col = mix(col, shore * (0.92 + 0.16 * n_fine), 1.0 - smoothstep(1.08, 1.34, wd));
	col = mix(col, wet, 1.0 - smoothstep(0.62, 0.90, wd));

	// Fels an steilen Flanken, mit waagerechten Bändern.
	float steep = 1.0 - wnormal.y;
	float rock = smoothstep(0.20, 0.30, steep + (n_fine - 0.5) * 0.10);
	float layers = texture(noise_tex, vec2((p.x + p.y) * mix(0.018, 0.085, strata), wpos.y * mix(0.23, 0.09, strata) + n_mid * 0.08)).r;
	vec3 stone = mix(rock_shade, rock_light, 0.2 + 0.6 * smoothstep(0.3, 0.7, layers));
	float seam = abs(fract(wpos.y * 0.75 + n_mid * 0.6) - 0.5) * 2.0;
	stone *= 1.0 - strata * 0.13 * smoothstep(0.86, 0.96, seam);
	stone = mix(stone, stone * vec3(1.14, 1.04, 0.94), strata * smoothstep(0.54, 0.60, texture(noise_tex, p * 0.09 + vec2(wpos.y * 0.05)).r));
	stone *= 0.90 + 0.20 * smoothstep(0.3, 0.7, n_fine);
	stone = mix(stone, rock_light * 1.08, smoothstep(0.45, 0.60, wnormal.x * -0.5 + 0.5) * 0.35);
	col = mix(col, stone * (COLOR.r * 2.0), rock);
	// Moos auf Felsabsätzen.
	col = mix(col, grass_dark * 0.92, smoothstep(0.56, 0.66, n_mid) * rock * smoothstep(0.55, 0.80, wnormal.y));

	// Unten in der Tiefe wird es dunstig blau.
	col = mix(col, haze_deep, smoothstep(-1.5, -9.0, wpos.y));

	// Ziehende Wolkenschatten.
	float cloud = texture(noise_tex, p * 0.011 + TIME * vec2(0.0045, 0.0022)).r;
	col *= mix(1.0 - 0.07 * cloud_shade, 1.0 + 0.03 * cloud_shade, smoothstep(0.38, 0.66, cloud));

	// Rund um die Quelle wächst es satter und ein Runenkreis atmet im Gras.
	vec2 q = p - spring_pos;
	float sr = length(q) / spring_scale;
	float near_spring = 1.0 - smoothstep(2.2, 5.5, sr + (n_mid - 0.5) * 1.6);
	col = mix(col, vec3(0.16, 0.52, 0.38), near_spring * 0.45 * (1.0 - rock));
	float turn = atan(q.y, q.x) / 6.2832 * 22.0 + TIME * 0.12;
	float runes = smoothstep(0.07, 0.03, abs(sr - 2.95)) * smoothstep(0.18, 0.28, fract(turn)) * smoothstep(0.82, 0.72, fract(turn));
	runes += smoothstep(0.045, 0.02, abs(sr - 3.22)) * 0.6;
	runes *= step(0.95, pd) * step(1.0, wd);
	EMISSION = rune_color * (runes * (0.55 + 0.25 * sin(TIME * 1.4 - sr * 2.0)) + near_spring * 0.025);
	vec3 pool = texture(pool_map, (p - map_rect.xy) / map_rect.zw).rgb;
	EMISSION += pool * (0.82 + 0.18 * sin(TIME * 1.3 + p.x * 0.7 + p.y)) * (0.35 + col);

	ALBEDO = col;
	ROUGHNESS = 1.0;
}
