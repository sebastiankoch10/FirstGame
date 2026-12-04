// HD-2D probe (scripts/render_hd2d): the ramp of sh_fx_ramp for technique sheets drawn at full resolution with bilinear
// filtering. Transparent texels of the sheets are black, so the filtered colour is divided by the filtered alpha (no dark
// fringe), and the alpha is sharpened around one half: the blocky outline of the art pixels becomes a smooth contour.
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform vec3 u_core;
uniform vec3 u_light;
uniform vec3 u_body;
uniform vec3 u_shadow;
uniform vec4 u_cut;
void main() {
    vec4 t = texture2D(gm_BaseTexture, v_vTexcoord);
    if (t.a < 0.004) discard;
    vec3 rgb = min(t.rgb / t.a, vec3(1.0));
    float l = dot(rgb, vec3(0.299, 0.587, 0.114));
    vec3 c;
    if (u_cut.x > 0.0) {
        if (l < u_cut.x) c = mix(u_shadow * u_cut.w, u_shadow, l / u_cut.x);
        else if (l < u_cut.y) c = mix(u_shadow, u_body, (l - u_cut.x) / (u_cut.y - u_cut.x));
        else if (l < u_cut.z) c = mix(u_body, u_light, (l - u_cut.y) / (u_cut.z - u_cut.y));
        else c = mix(u_light, u_core, (l - u_cut.z) / (1.0 - u_cut.z));
    } else {
        c = l < 0.35 ? mix(u_shadow, u_body, l / 0.35) : (l < 0.7 ? mix(u_body, u_light, (l - 0.35) / 0.35) : mix(u_light, u_core, (l - 0.7) / 0.3));
    }
    gl_FragColor = vec4(c, smoothstep(0.15, 0.85, t.a)) * v_vColour;
}
