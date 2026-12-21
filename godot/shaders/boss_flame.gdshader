// The matter of a boss attack (K81 package 3): many upright tongues of fire, dust or wind that stand on their foot,
// face the camera, sway and lick each for itself (Boss-Design B2/B3: the attack shows itself, no mark on the ground).
// One instance per tongue: its scale is its size (x wide, y high), COLOR its colour (brighter than white glows) and
// strength, INSTANCE_CUSTOM.x its lean in radians, .y its own seed, .z how much it licks (0 still, 1 a flame).
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
#include "res://shaders/boss_matter.gdshaderinc"
