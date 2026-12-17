// Output of the 3D world: depth of field (the sharp picture gives way to a blurred copy away from the distance of the
// hero; the distance sits in the alpha of the world picture) and a soft darkening toward the corners. Only the world
// passes here: figures, effects and warnings of the pixel layer stay sharp and bright (Leitbild G5).
// Since 17.12.2026 also shock rings, heat shimmer, chromatic offset and the scene colour shift, with the same values as
// the pixel layer gets in sh_fx_layer (scripts/render_fx fx_post_set), so the ground moves with figures and effects.
varying vec2 v_vTexcoord;

uniform sampler2D u_soft;
uniform vec4 u_dof;    // focus (0..1 as in alpha), sharp band, ramp, strength
uniform vec2 u_vig;    // strength, start radius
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
    vec2 px = v_vTexcoord * u_res;
    vec2 off = vec2(0.0);
    if (u_fx.x > 0.0) {
        float heat = texture2D(u_heat, v_vTexcoord).r;
        if (heat > 0.003) {
            vec2 q = floor(px / 3.0);
            float n1 = noise(q * 0.35 + vec2(0.0, u_time * 2.6));
            float n2 = noise(q * 0.35 + vec2(19.7, u_time * 3.1));
            off += (vec2(n1, n2) - 0.5) * 2.0 * heat * u_fx.x;
        }
    }
    for (int i = 0; i < 4; i++) {
        vec4 sk = u_shock[i];
        if (sk.w > 0.0) {
            vec2 d = px - sk.xy * u_res;
            float r = length(vec2(d.x, d.y / u_shock_w.y));
            float band = 1.0 - clamp(abs(r - sk.z) / u_shock_w.x, 0.0, 1.0);
            if (band > 0.0 && r > 0.5) off += normalize(d) * band * band * sk.w;
        }
    }
    vec2 uv = v_vTexcoord + floor(off + 0.5) / u_res;
    vec4 c = texture2D(gm_BaseTexture, uv);
    if (u_fx.y > 0.0) {
        vec2 dir = floor((v_vTexcoord - 0.5) * u_fx.y * 2.0 + 0.5) / u_res; // whole art pixels: the world is sampled filtered, half pixels would soften it
        c.r = texture2D(gm_BaseTexture, uv + dir).r;
        c.b = texture2D(gm_BaseTexture, uv - dir).b;
    }
    vec3 s = texture2D(u_soft, uv).rgb;
    float k = clamp((abs(c.a - u_dof.x) - u_dof.y) / max(0.0001, u_dof.z), 0.0, 1.0) * u_dof.w;
    vec3 o = mix(c.rgb, s, k);
    vec2 q = (v_vTexcoord - 0.5) * vec2(1.0, 0.82);
    o *= 1.0 - u_vig.x * smoothstep(u_vig.y, 0.78, length(q));
    float l = dot(o, vec3(0.299, 0.587, 0.114));
    o = mix(o, vec3(l) * u_tint.rgb * 1.7, u_tint.a);
    gl_FragColor = vec4(clamp(o, 0.0, 1.0), 1.0);
}
