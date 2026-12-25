// A figure like figure.gdshader that never covers the heroine (the witches fly in front of her): where it would lie
// over her body it is drawn just behind her sheet (hero_front.gdshaderinc, behind_hero).
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;

#define BEHIND
#include "res://shaders/hero_front.gdshaderinc"
#include "res://shaders/figure.gdshaderinc"
