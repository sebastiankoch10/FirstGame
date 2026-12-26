// The image of the heroine that a blow struck in her place (DodgeView): red silk, cut in two along a slope, burning
// away from the cut. It stands before everyone, else the crowd that struck at her would hide it. INSTANCE_CUSTOM.z: which half (+ the upper, - the lower one) and how far it has gone (0..1).
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, blend_mix, depth_draw_never, depth_test_disabled, shadows_disabled;

#define PAINTED
#define ECHO
#include "res://shaders/figure.gdshaderinc"
