// HD-2D probe (scripts/render_hd2d): the readability layer (drawn into a cleared surface) over the picture. Normal
// blending into a transparent surface keeps the colour premultiplied but squares the coverage of a single translucent
// layer; the square root restores it (exact for one layer, close for overlaps). Blend: one, inverse source alpha.
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
void main() {
    vec4 t = texture2D(gm_BaseTexture, v_vTexcoord);
    gl_FragColor = vec4(t.rgb, sqrt(t.a));
}
