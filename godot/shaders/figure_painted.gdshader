// Painted figures in the 3D world (the Laubpavian): placed like the pixel figures of figure.gdshader, but the picture
// is filtered, because one image pixel is one screen pixel at 1080 lines and it moves by fractions of a pixel.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;

#define PAINTED
#include "res://shaders/figure.gdshaderinc"
