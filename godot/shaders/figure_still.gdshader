// The horde while the clock of the run stands (Horde.halt, WorldView._halted): pale violet and see-through, so nobody
// takes them for the living and the miniboss and its warnings show through them. The stencil lets each pixel take one of
// them only, the foremost first (they are added from the front): a crowd would otherwise pile up to a milky slab.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, blend_mix, depth_draw_never, shadows_disabled;
stencil_mode read, write, compare_not_equal, 1;

#define PAINTED
#define ECHO
#define STILL
#include "res://shaders/figure.gdshaderinc"
