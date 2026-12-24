// The soft edge of a painted figure that is cut at a water line (second pass of figure_cut.gdshader).
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled, blend_mix, depth_draw_never;

#define PAINTED
#define CUT
#define EDGE
#include "res://shaders/figure.gdshaderinc"
