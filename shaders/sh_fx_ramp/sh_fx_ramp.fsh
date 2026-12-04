// Gradient map of a painted board through the ramp of its element (style_ramp_begin, docs/Design/Visuelles Leitbild &
// Animation.md 8.2): brightness picks the tone shadow -> body -> light -> core, alpha stays. One change of the colour
// system reaches every Codex board.
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform vec3 u_core;
uniform vec3 u_light;
uniform vec3 u_body;
uniform vec3 u_shadow;
void main() {
    vec4 t = texture2D(gm_BaseTexture, v_vTexcoord);
    float l = dot(t.rgb, vec3(0.299, 0.587, 0.114));
    vec3 c = l < 0.35 ? mix(u_shadow, u_body, l / 0.35) : (l < 0.7 ? mix(u_body, u_light, (l - 0.35) / 0.35) : mix(u_light, u_core, (l - 0.7) / 0.3));
    gl_FragColor = vec4(c, t.a) * v_vColour;
}
