// The eyes and throats of the hydra: the white of its glow picture in the colour of the element of each head, not lit,
// a little nearer the camera than the head under it, cut at the same water line (figure.gdshaderinc, CUT and GLOW).
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, blend_mix, depth_draw_never, shadows_disabled;

#define PAINTED
#define CUT
#define GLOW
#include "res://shaders/figure.gdshaderinc"
