// The soft rim of the necks of the Chor, after everything solid (chor_neck.gdshaderinc, EDGE).
shader_type spatial;
render_mode cull_disabled, specular_disabled, blend_mix, depth_draw_never;

#define EDGE
#include "res://shaders/chor_neck.gdshaderinc"
