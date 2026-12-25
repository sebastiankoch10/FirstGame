// The pale shape of the Samurai where something hides her (figure_ghost.gdshader), with the picture LivingHero shows.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, blend_mix, depth_draw_never, depth_test_disabled, shadows_disabled;

#define LIVING
#include "res://shaders/figure_ghost.gdshaderinc"
