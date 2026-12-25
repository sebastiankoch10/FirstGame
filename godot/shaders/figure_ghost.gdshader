// The hero where something hides her: the same sheet as figure.gdshader (same place, same cell of the atlas), drawn
// after everything solid and only where a nearer figure or wall covers her. She shows as a pale silhouette with a
// bright line round it, so she is found in the densest horde (chosen by the user, 21.12.2026). Where she shows anyway,
// nothing is drawn: this sheet lies a little nearer than her own, so her own depth does not count as cover.
// Cover is judged over a small patch and not by the single pixel: through the ribs of a skeleton, the fringe of a fur
// or the dots of a thinned crown her own colours would otherwise speckle the pale shape.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, blend_mix, depth_draw_never, depth_test_disabled, shadows_disabled;

#include "res://shaders/figure_ghost.gdshaderinc"
