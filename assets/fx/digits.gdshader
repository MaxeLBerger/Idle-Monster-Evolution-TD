shader_type spatial;
// Schadenszahlen: ein Zeichenaufruf für alle Ziffern. INSTANCE_CUSTOM.x wählt die Ziffer.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_mix, fog_disabled;

uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
uniform float cells = 12.0;
uniform vec3 outline_color : source_color = vec3(0.17, 0.11, 0.08);

varying flat float cell;

void vertex() {
	cell = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec4 t = texture(atlas, vec2((UV.x + cell) / cells, UV.y));
	vec3 fill = pow(COLOR.rgb, vec3(2.2));
	// Oben heller, damit die Zahl wie aus Messing geprägt wirkt.
	fill = mix(fill, vec3(1.0), clamp(0.75 - UV.y * 1.3, 0.0, 0.5));
	ALBEDO = mix(outline_color, fill, t.r);
	ALPHA = t.a * COLOR.a;
}
