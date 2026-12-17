// Post effects of the pixel layer in the 3D level (scripts/render_fx fx_post_layer, user 17.12.2026): shock rings,
// heat shimmer, chromatic offset and the scene colour shift of strong attacks. The 3D world gets the same in sh_w3_post,
// so ground, figures and effects move together. Runs only in frames with an active effect and before the readability
// layer: warnings and hazards are drawn afterwards and never distorted or tinted (Leitbild G5, G15).
// The layer holds colours drawn over transparent black (premultiplied), so every lookup moves colour and alpha together.
// Offsets are whole art pixels (u_res is the layer in art pixels), the sharp picture keeps its full resolution.
varying vec2 v_vTexcoord;

uniform sampler2D u_heat;    // heat mask (red channel), half the layer size
uniform vec2 u_res;          // layer size in art pixels (VIEW_W x VIEW_H)
uniform float u_time;
uniform vec4 u_tint;         // scene colour shift: rgb, amount
uniform vec2 u_fx;           // heat amplitude (art px), chromatic offset (art px)
uniform vec4 u_shock[4];     // shock rings: centre (uv), radius (art px), strength (art px)
uniform vec2 u_shock_w;      // ring width (art px), vertical squash of a ring on the ground

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void main() {
    vec2 uv = v_vTexcoord;
    vec2 px = uv * u_res;
    vec2 off = vec2(0.0);
    if (u_fx.x > 0.0) {
        float heat = texture2D(u_heat, uv).r;
        if (heat > 0.003) {
            vec2 q = floor(px / 3.0);
            float n1 = noise(q * 0.35 + vec2(0.0, u_time * 2.6));
            float n2 = noise(q * 0.35 + vec2(19.7, u_time * 3.1));
            off += (vec2(n1, n2) - 0.5) * 2.0 * heat * u_fx.x;
        }
    }
    for (int i = 0; i < 4; i++) {
        vec4 s = u_shock[i];
        if (s.w > 0.0) {
            vec2 d = px - s.xy * u_res;
            float r = length(vec2(d.x, d.y / u_shock_w.y));
            float band = 1.0 - clamp(abs(r - s.z) / u_shock_w.x, 0.0, 1.0);
            if (band > 0.0 && r > 0.5) off += normalize(d) * band * band * s.w;
        }
    }
    vec2 suv = uv + floor(off + 0.5) / u_res;
    vec4 c;
    if (u_fx.y > 0.0) {
        vec2 dir = floor((uv - 0.5) * u_fx.y * 2.0 + 0.5) / u_res; // whole art pixels, no half-pixel softening
        vec4 cr = texture2D(gm_BaseTexture, suv + dir), cg = texture2D(gm_BaseTexture, suv), cb = texture2D(gm_BaseTexture, suv - dir);
        c = vec4(cr.r, cg.g, cb.b, max(cg.a, max(cr.a, cb.a)));
    } else c = texture2D(gm_BaseTexture, suv);
    float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
    c.rgb = min(mix(c.rgb, vec3(l) * u_tint.rgb * 1.7, u_tint.a), vec3(c.a));
    gl_FragColor = c;
}
