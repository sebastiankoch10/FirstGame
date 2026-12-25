// The soft edge of figure_living.gdshader, as figure_painted_edge.gdshader is that of figure_painted.gdshader.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled, blend_mix, depth_draw_never;

#define PAINTED
#define LIVING
#define EDGE
#include "res://shaders/figure.gdshaderinc"
