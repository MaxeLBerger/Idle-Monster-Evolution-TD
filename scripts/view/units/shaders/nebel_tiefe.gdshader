// Erster Durchgang der Nebelwesen: schreibt nur Tiefe, damit beim Durchscheinen
// keine inneren Teile sichtbar werden. Muss dieselbe Verformung wie nebel.gdshader haben.
shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_always, shadows_disabled;

instance uniform float fade = 1.0;

void vertex() {
	float w = UV2.x;
	VERTEX.x += sin(TIME * 3.1 + VERTEX.y * 7.0 + NODE_POSITION_WORLD.x * 1.7) * 0.085 * w;
	VERTEX.z += cos(TIME * 2.6 + VERTEX.x * 6.0 + NODE_POSITION_WORLD.z * 1.3) * 0.07 * w;
}

void fragment() {
	if (fade < 0.6) {
		discard;
	}
	ALPHA = 0.0;
}
