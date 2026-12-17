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
uniform vec3 sun_glow : source_color = vec3(1.0, 0.62, 0.30);
// Nachthimmel: Sterne und Mond (0 aus).
uniform float stars = 0.0;
uniform float moon = 0.0;
uniform vec3 moon_dir = vec3(0.016, -0.404, -0.915);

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
	col += sun_glow * glow * 0.45;
	if (stars > 0.0) {
		vec2 cell = vec2(degrees(az), deg) * 2.2;
		vec2 id = floor(cell);
		float seed = fract(sin(dot(id, vec2(12.9898, 78.233))) * 43758.5453);
		vec2 at = vec2(fract(seed * 7.13), fract(seed * 13.71)) * 0.6 + 0.2;
		float dot_ = smoothstep(0.16, 0.03, length(fract(cell) - at));
		float twinkle = 0.65 + 0.35 * sin(TIME * (0.8 + seed * 2.0) + seed * 40.0);
		col += vec3(0.85, 0.90, 1.0) * dot_ * step(0.86, seed) * twinkle * stars * smoothstep(1.5, 4.0, deg) * (1.0 - cloud);
	}
	if (moon > 0.0) {
		float away = degrees(acos(clamp(dot(EYEDIR, normalize(moon_dir)), -1.0, 1.0)));
		float disc = smoothstep(1.45, 1.36, away);
		float crater = texture(noise_tex, EYEDIR.xy * 7.0).r;
		col = mix(col, vec3(0.93, 0.95, 1.0) * (1.02 + 0.3 * smoothstep(0.62, 0.40, crater)), disc * moon);
		col += vec3(0.40, 0.52, 0.95) * (exp(-away * 0.75) * 0.55 + exp(-away * 0.16) * 0.16) * moon * (1.0 - disc);
	}
	COLOR = col;
}
