// The Samurai (LivingHero): a painted figure that breathes, whose hair and cape swing, whose legs run on under a blow
// and on whose form the light falls. Otherwise figure_painted.gdshader.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;

#define PAINTED
#define LIVING
#include "res://shaders/figure.gdshaderinc"
