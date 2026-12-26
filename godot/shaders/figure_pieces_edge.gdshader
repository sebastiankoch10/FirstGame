// The soft rim of a figure put together out of cut pieces, the second pass (figure_pieces.gdshaderinc).
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled, blend_mix, depth_draw_never;

#define EDGE
#include "res://shaders/figure_pieces.gdshaderinc"
