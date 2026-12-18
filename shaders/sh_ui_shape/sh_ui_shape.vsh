// Shapes of the interface (K75, scripts/ui_kit): the fragment shader gets the position the quad was drawn at.
attribute vec3 in_Position;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;

varying vec2 v_p;
varying vec2 v_uv;
varying vec4 v_c;

void main() {
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position.xyz, 1.0);
    v_p = in_Position.xy;
    v_uv = in_TextureCoord;
    v_c = in_Colour;
}
