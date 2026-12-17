// Dunkler Umriss um Monster auf dem Spielfeld: aufgeblähte Rückseiten, nur außerhalb der Figur.
shader_type spatial;
render_mode unshaded, blend_mix, cull_front, depth_draw_never, shadows_disabled;
stencil_mode read, compare_not_equal, 1;

// Breite in Metern, unabhängig von der Figurengröße.
uniform float width = 0.035;

void vertex() {
	VERTEX += NORMAL * width / max(length(MODEL_MATRIX[0].xyz), 0.001);
}

void fragment() {
	ALBEDO = vec3(0.02, 0.008, 0.02);
	ALPHA = 0.9;
}
