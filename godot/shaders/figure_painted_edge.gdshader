// The soft edge of a painted figure (second pass of figure_painted.gdshader): the solid pass cuts the picture where
// it is half transparent, this pass lays the thin rim outside that cut over whatever stands behind. So the figure
// keeps the smooth edge of its painting and still hides and is hidden like every solid figure.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled, blend_mix, depth_draw_never;

#define PAINTED
#define EDGE
#include "res://shaders/figure.gdshaderinc"
