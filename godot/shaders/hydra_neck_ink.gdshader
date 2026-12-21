// The outline of the hydra's necks: the tube pushed out along its normals and away from the camera, writing no depth, so
// it shows only round the neck over what lies behind it (hydra_neck.gdshaderinc, INK).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
#define INK
#include "res://shaders/hydra_neck.gdshaderinc"
