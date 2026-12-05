// Water surface of the 3D world (scripts/world3d w3_present): a flat sheet at the height of the water.
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;

varying vec3 v_w;

void main() {
    v_w = (gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0)).xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}
