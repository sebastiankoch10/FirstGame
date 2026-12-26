// A soft light round the outline of a figure, drawn behind it (DodgeView: the counter of the Samurai is ready).
// COLOR.rgb: its colour, INSTANCE_CUSTOM.z: its strength.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, blend_add, depth_draw_never, shadows_disabled;

#define PAINTED
#define ECHO
#define HALO
#include "res://shaders/figure.gdshaderinc"
