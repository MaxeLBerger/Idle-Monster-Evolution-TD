shader_type spatial;
render_mode unshaded, cull_disabled;

// Tiefe unter den Stegen. Zwei gegeneinander driftende Rauschfelder für
// Gischt, Lava, Wolken und Sternenstaub.
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D pool_map : source_color, filter_linear, repeat_disable, hint_default_black;
uniform vec3 deep : source_color;
uniform vec3 light : source_color;
uniform float flow = 1.0;
uniform int kind = 0;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float t = TIME * flow;
	vec2 p = world;
	float broad = texture(noise_tex, p * 0.006 + vec2(t * 0.004, 0.0)).r;
	float fine = texture(noise_tex, p * 0.021 + vec2(0.0, t * 0.009)).r;
	float n = 0.80 * broad + 0.20 * fine;
	vec3 col = mix(deep, light, smoothstep(0.13, 0.89, n));
	if (kind == 1) {
		col = mix(deep, col, 0.62);
		float waves = sin(p.y * 8.0 + fine * 12.0 + t * 1.2 + sin(p.x * 2.0));
		col += light * smoothstep(0.92, 1.0, waves) * smoothstep(0.47, 0.68, n) * 0.32;
	} else if (kind == 2) {
		float crust = smoothstep(0.09, 0.13, abs(n - 0.47));
		col = mix(col * 1.12, deep * 0.24, crust);
		col += vec3(1.24, 0.33, 0.028) * (1.0 - smoothstep(0.005, 0.033, abs(n - 0.47)));
	} else if (kind == 4) {
		col = mix(deep * 0.19, vec3(0.135, 0.072, 0.124), n);
		col += light * (1.0 - smoothstep(0.0, 0.012, abs(n - 0.47)));
	} else if (kind == 3) {
		float galaxy = exp(-abs(p.y - p.x * 0.52 + broad * 7.0 - 4.0) * 0.24);
		col += vec3(0.13, 0.032, 0.23) * galaxy * (0.25 + 1.8 * fine);
		col += vec3(0.0, 0.16, 0.29) * (1.0 - fine) * smoothstep(0.42, 0.85, broad) * (1.0 - galaxy);
		vec2 cell = floor(p * 1.8);
		float star = fract(sin(dot(cell, vec2(127.1, 311.7))) * 4321.68);
		col += step(0.93, star) * (1.0 - smoothstep(0.0, 0.09, length(fract(p * 1.8) - 0.5))) * (0.8 + 0.4 * sin(t + star * 160.0));
	} else {
		float cloud = texture(noise_tex, p * vec2(0.009, 0.016) + vec2(t * 0.003, t * 0.001)).r;
		col = mix(col, deep, 0.17);
		col += light * (smoothstep(0.47, 0.56, n) * 0.13 + smoothstep(0.52, 0.65, cloud) * 0.19);
	}
	ALBEDO = col + texture(pool_map, (world + vec2(44.0, 34.0)) / vec2(88.0, 58.0)).rgb * 0.5;
}
