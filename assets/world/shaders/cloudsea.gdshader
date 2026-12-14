shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;

// Wolkenmeer unterhalb der Talkante.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 deep : source_color = vec3(0.56, 0.52, 0.76);
uniform vec3 crest : source_color = vec3(1.0, 0.86, 0.80);

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz;
	float a = texture(noise_tex, p * 0.0065 + TIME * vec2(0.0028, 0.0006)).r;
	float b = texture(noise_tex, p * 0.019 - TIME * vec2(0.0035, 0.0011)).r;
	float body = a * 0.68 + b * 0.32;
	vec3 col = mix(deep, mix(deep, crest, 0.5), smoothstep(0.44, 0.50, body));
	col = mix(col, crest, smoothstep(0.56, 0.62, body));
	ALBEDO = col;
}
