// Element clouds: the painted light point as it is (drawn additive, scripts/elements element_clouds_draw).
varying vec2 v_vTexcoord;

void main() {
    gl_FragColor = texture2D(gm_BaseTexture, v_vTexcoord);
}
