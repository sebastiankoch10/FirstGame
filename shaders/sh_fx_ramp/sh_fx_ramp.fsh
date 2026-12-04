// Gradient map of a painted board through the ramp of its element (style_ramp_begin, docs/Design/Visuelles Leitbild &
// Animation.md 8.2): brightness picks the tone shadow -> body -> light -> core, alpha stays. One change of the colour
// system reaches every Codex board.
// u_cut (K46 Block 2, technique sheets of Codex in gray 24..255): x > 0 switches to four steps with a dark foot, so the
// dark gray of the sheets stays dark (depth, outlines) instead of turning into the body tone: [0, x] dark shadow ->
// shadow, [x, y] shadow -> body, [y, z] body -> light, [z, 1] light -> core; w is the brightness of the dark foot.
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform vec3 u_core;
uniform vec3 u_light;
uniform vec3 u_body;
uniform vec3 u_shadow;
uniform vec4 u_cut;
void main() {
    vec4 t = texture2D(gm_BaseTexture, v_vTexcoord);
    float l = dot(t.rgb, vec3(0.299, 0.587, 0.114));
    vec3 c;
    if (u_cut.x > 0.0) {
        if (l < u_cut.x) c = mix(u_shadow * u_cut.w, u_shadow, l / u_cut.x);
        else if (l < u_cut.y) c = mix(u_shadow, u_body, (l - u_cut.x) / (u_cut.y - u_cut.x));
        else if (l < u_cut.z) c = mix(u_body, u_light, (l - u_cut.y) / (u_cut.z - u_cut.y));
        else c = mix(u_light, u_core, (l - u_cut.z) / (1.0 - u_cut.z));
    } else {
        c = l < 0.35 ? mix(u_shadow, u_body, l / 0.35) : (l < 0.7 ? mix(u_body, u_light, (l - 0.35) / 0.35) : mix(u_light, u_core, (l - 0.7) / 0.3));
    }
    gl_FragColor = vec4(c, t.a) * v_vColour;
}
