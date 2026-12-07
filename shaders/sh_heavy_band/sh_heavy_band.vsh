// Pass-through vertex shader of sh_heavy_band. The position before the matrices goes to the fragment shader: the
// runner does not hand texture coordinates through unchanged (values above 40 never arrived, measured 07.12.2026), so the
// offset of a pixel from the centre of the hit is taken from the position.
attribute vec3 in_Position;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;

varying vec2 v_vTexcoord;
varying vec4 v_vColour;
varying vec2 v_vPos;

void main() {
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position.xyz, 1.0);
    v_vColour = in_Colour;
    v_vTexcoord = in_TextureCoord;
    v_vPos = in_Position.xy;
}
