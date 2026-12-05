// Light of the 3D world (scripts/world3d w3_present): position, normal, tint and texture coordinate per vertex.
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;

varying vec4 v_col;
varying vec3 v_n;
varying vec3 v_w;
varying vec2 v_uv;

void main() {
    vec4 w = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    v_w = w.xyz;
    v_n = normalize((gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz);
    v_col = in_Colour;
    v_uv = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}
