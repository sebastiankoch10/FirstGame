// The soft rim of a big painted figure moved by its named points, the second pass (figure_morph.gdshaderinc).
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled, blend_mix, depth_draw_never;

#define EDGE
#include "res://shaders/figure_morph.gdshaderinc"
