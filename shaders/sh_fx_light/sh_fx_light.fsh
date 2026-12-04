// Light map onto the world (atmosphere_draw, rule 8.5 of the style rule set): the map is stored at half strength
// (LIGHT_STORE) and doubled here with a soft knee, so stacked lights ease toward the maximum instead of clipping into
// a flat disc with an edge. Below the knee the light is exactly as before.
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
void main() {
    vec3 l = texture2D(gm_BaseTexture, v_vTexcoord).rgb * 2.0;
    vec3 k = 0.7 + 0.3 * (1.0 - exp(-(l - 0.7) / 0.3));
    gl_FragColor = vec4(mix(l, k, step(0.7, l)), 1.0);
}
