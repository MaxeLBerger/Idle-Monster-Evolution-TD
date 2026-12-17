// Monster auf dem Spielfeld: wie figur.gdshader, markiert ihre Fläche für den Umriss.
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;
stencil_mode write, compare_always, 1;

#define FELD
#include "figur.gdshaderinc"
