// The soft rim of the robe of the Chor, after everything solid (chor_robe.gdshaderinc, EDGE).
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled, blend_mix, depth_draw_never;

#define EDGE
#include "res://shaders/chor_robe.gdshaderinc"
