shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float rate = 1.0;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME * rate;
	vec2 p = vec2(world.x + world.z * 0.41, world.y + t * 3.4);
	float streak = texture(noise_tex, p * vec2(0.12, 0.015)).r;
	float foam = smoothstep(0.59, 0.87, streak);
	vec3 tint = pow(COLOR.rgb, vec3(2.2));
	ALBEDO = tint * (0.6 + streak * 0.79) + mix(vec3(0.72), tint, 0.65) * foam;
}
