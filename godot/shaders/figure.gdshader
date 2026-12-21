// Pixel figures in the 3D world: a sheet parallel to the picture with its foot on the ground point, every art pixel
// the same size on screen wherever the figure stands (as in the GameMaker version, w3_up). Unfiltered, hard edges.
// Light of the world and of effects falls on the whole figure whatever side it comes from.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;

#include "res://shaders/figure.gdshaderinc"
