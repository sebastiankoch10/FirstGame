// A painted figure cut at a water line (the heads of the hydra, which dive into its pool and rise out of it): see
// figure.gdshaderinc, CUT.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;

#define PAINTED
#define CUT
#include "res://shaders/figure.gdshaderinc"
