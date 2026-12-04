// HD-2D probe (scripts/render_hd2d): drifting fog and haze at full resolution. Value noise in world space (it stays on
// the ground when the camera moves), two layers drifting at different speeds, thicker towards the top and bottom of the
// picture. Output: fog colour with the density as alpha (drawn over the picture with normal blending).
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform vec2 u_res;     // fog surface size
uniform vec2 u_cam;     // camera position (world)
uniform float u_time;
uniform vec4 u_col;     // fog colour, strength
uniform vec4 u_rect;    // world rectangle in the output (uv)
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) { v += a * noise(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; }
    return v;
}
void main() {
    vec2 uv = v_vTexcoord;
    vec2 w = u_cam + (uv - u_rect.xy) / u_rect.zw * vec2(960.0, 540.0);
    float n1 = fbm(w / 300.0 + vec2(u_time * 0.020, u_time * 0.007));
    float n2 = fbm(w / 130.0 + vec2(-u_time * 0.035, u_time * 0.012) + vec2(5.2, 1.3));
    float dens = smoothstep(0.38, 0.80, n1 * 0.7 + n2 * 0.3);
    float edge = smoothstep(0.18, 0.48, abs(uv.y - 0.5));
    gl_FragColor = vec4(u_col.rgb, u_col.a * dens * (0.3 + 0.7 * edge));
}
