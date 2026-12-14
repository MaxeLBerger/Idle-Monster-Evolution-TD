shader_type sky;

// Abendhimmel mit gesenktem Horizont: das Tal liegt hoch, dahinter fällt die Welt ins Dunstmeer ab.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float horizon_deg = -26.5;
uniform vec3 zenith : source_color = vec3(0.36, 0.50, 0.82);
uniform vec3 middle : source_color = vec3(0.60, 0.76, 0.93);
uniform vec3 low : source_color = vec3(1.0, 0.80, 0.64);
uniform vec3 below : source_color = vec3(0.70, 0.64, 0.82);
uniform vec3 cloud_light : source_color = vec3(1.0, 0.92, 0.82);
uniform vec3 cloud_dark : source_color = vec3(0.82, 0.66, 0.78);

void sky() {
	float deg = degrees(asin(clamp(EYEDIR.y, -1.0, 1.0))) - horizon_deg;
	vec3 col = mix(low, middle, smoothstep(0.3, 6.0, deg));
	col = mix(col, zenith, smoothstep(6.0, 42.0, deg));
	col = mix(col, below, smoothstep(0.4, -2.0, deg));
	float az = atan(EYEDIR.x, -EYEDIR.z);
	// Flache Wolkenbänke in zwei Lagen.
	float n = texture(noise_tex, vec2(az * 0.55, deg * 0.035)).r;
	float m = texture(noise_tex, vec2(az * 1.4 + 0.3, deg * 0.085 + 0.2)).r;
	float body = n * 0.65 + m * 0.35;
	float band = smoothstep(1.0, 3.0, deg) * (1.0 - smoothstep(14.0, 30.0, deg));
	float cloud = smoothstep(0.53, 0.60, body) * band;
	vec3 tone = mix(cloud_dark, cloud_light, smoothstep(0.55, 0.70, body));
	col = mix(col, tone, cloud * 0.92);
	// Abendsonne links hinter den Bergen.
	float glow = exp(-pow((az + 0.55) * 2.2, 2.0) - pow(deg * 0.16, 2.0));
	col += vec3(1.0, 0.62, 0.30) * glow * 0.45;
	COLOR = col;
}
