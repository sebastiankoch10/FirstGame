// The halo of the light in the helmet of a figure put together out of cut pieces (figure_pieces.gdshaderinc).
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, blend_add, depth_draw_never, shadows_disabled;

#define GLOW
#include "res://shaders/figure_pieces.gdshaderinc"
