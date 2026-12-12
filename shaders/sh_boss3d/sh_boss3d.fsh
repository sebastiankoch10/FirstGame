// 3D bodies of boss attacks (scripts/boss3d, Boss-Design E2a): lit by the night of the 3D level (moon, ambient) and the
// lights of the 2D light system (u_lm), mist with distance as everywhere. Modes (u_mode.x):
//   0 solid   stone, earth, the rock of a meteor: lit, the rim catches the glow colour (u_glow)
//   1 stream  fire and energy that light themselves: a ramp of four colours (u_r0 core .. u_r3 shadow) over the heat of
//             the body; streaks run with the flow (u_mode.z: 0 along texture u, 1 up texture v, 2 up in the world); the
//             silhouette is soft and the coolest parts fall away, so a stream reads as a dense core in a ragged sheath
//   2 smoke   smoke and dust: lit by the world, drifting noise, soft edges; u_glow lights it (flow 0: all of it, flow 1:
//             embers in its dense spots)
//   3 air     a body of wind: nearly clear, its rim and streaks catch the light
//   4 crust   magma and glowing rock: dark lit crust, cracks in the ramp's hot colours
// u_shape: x share of a tube's length that fades out at its end (negative: share of a wall's height that fades at its
// top; streams and smoke), y heat (stream) or density (smoke), z softness of the
// silhouette, w scale of the streaks (along texture u: a long wall or ring band needs more of them). Two-sided: a normal that faces away is turned to the eye.
varying vec3 v_w;
varying vec3 v_n;
varying vec4 v_col;
varying vec2 v_uv;

uniform vec3 u_cam;
uniform vec3 u_sun;
uniform vec3 u_sun_col;
uniform vec3 u_amb;
uniform vec3 u_fog_col;
uniform vec2 u_fog;
uniform sampler2D u_lm;
uniform vec4 u_lm_rect;   // left, top, 1 / width, 1 / height of the light map; width 0: no map this frame
uniform vec3 u_lm_amb;
uniform vec4 u_mode;      // mode, time, flow, seed
uniform vec4 u_col;       // tint, alpha
uniform vec4 u_glow;      // glow colour, strength
uniform vec4 u_shape;     // fade share, heat or density, softness, streak scale
uniform vec3 u_r0;        // ramp: core (hottest)
uniform vec3 u_r1;        //       light
uniform vec3 u_r2;        //       body
uniform vec3 u_r3;        //       shadow (coolest)
varying vec4 v_clip;
varying vec4 v_hero;      // the hero on screen: xy, radius, aspect (z 0: off)

float hash(vec2 p) {return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);}
float vnoise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec3 ramp(float i) {
    if (i < 0.34) return mix(u_r3, u_r2, i / 0.34);
    if (i < 0.68) return mix(u_r2, u_r1, (i - 0.34) / 0.34);
    return mix(u_r1, u_r0, clamp((i - 0.68) / 0.32, 0.0, 1.0));
}

void main() {
    vec3 n = normalize(v_n);
    vec3 v = normalize(u_cam - v_w);
    float facing = dot(n, v);
    if (facing < 0.0) {n = -n; facing = -facing;}
    float t = u_mode.y, mode = u_mode.x, seed = u_mode.w, sc = max(0.2, u_shape.w);
    vec2 luv = (v_w.xy - u_lm_rect.xy) * u_lm_rect.zw;
    vec3 src = max(texture2D(u_lm, luv).rgb - u_lm_amb, 0.0) * 3.2 * step(0.000001, u_lm_rect.z);
    float d = max(0.0, dot(n, -u_sun));
    vec3 light = u_amb + u_sun_col * d + src;
    float fres = pow(1.0 - facing, 2.0);
    vec3 base = v_col.rgb * u_col.rgb;
    float a = v_col.a * u_col.a;
    float edge = smoothstep(0.0, max(0.01, u_shape.z), facing);
    vec3 c;
    if (mode < 0.5) {
        c = base * light + u_glow.rgb * u_glow.a * (0.3 + 0.9 * fres);
    } else if (mode < 1.5) {
        vec2 q;
        if (u_mode.z < 0.5) q = vec2(v_uv.x * 9.0 * sc - t * 7.0 + seed, v_uv.y * 4.0 + seed * 0.37);
        else if (u_mode.z < 1.5) q = vec2(v_uv.x * 7.0 * sc + seed, v_uv.y * 5.0 - t * 3.2);
        else q = vec2((v_w.x + v_w.y * 0.6) * 0.045 * sc + seed, v_w.z * 0.06 * sc + t * 2.6);
        // three octaves, contrast raised: dense tongues and gaps instead of a smooth glow
        float s = vnoise(q) * 0.5 + vnoise(q * vec2(2.3, 1.9) + vec2(5.2, -t * 1.7)) * 0.3 + vnoise(q * vec2(4.7, 4.1) + vec2(-t * 2.3, 1.3)) * 0.2;
        s = smoothstep(0.22, 0.78, s);
        float heat = u_shape.y * 0.85 * (0.18 + 0.9 * s) * (0.6 + 0.4 * (1.0 - fres));
        if (u_shape.x > 0.0) heat *= smoothstep(1.0, 1.0 - u_shape.x, v_uv.x);       // a tube fades at its end
        else if (u_shape.x < 0.0) heat *= smoothstep(1.0, 1.0 + u_shape.x, v_uv.y);  // a wall licks out at its top
        heat = clamp(heat, 0.0, 1.0);
        c = ramp(heat) * (0.8 + 0.35 * heat);
        a *= smoothstep(0.14, 0.34, heat) * edge;
    } else if (mode < 2.5) {
        vec2 q = v_w.xy * 0.03 * sc + vec2(t * 0.35 + seed, -t * 0.22) + vec2(0.0, v_w.z * 0.04);
        float m = vnoise(q) * 0.6 + vnoise(q * 2.7 - vec2(t * 0.6, 0.0)) * 0.4;
        // u_glow: flow 0 lights the whole body (dust in the night), flow 1 only its dense spots (embers in smoke)
        c = base * (light * 0.9 + 0.06) + u_glow.rgb * u_glow.a * (u_mode.z > 0.5 ? smoothstep(0.55, 0.9, m) : 1.0);
        a *= smoothstep(0.3 - 0.25 * u_shape.y, 0.8 - 0.3 * u_shape.y, m) * edge;
        if (u_shape.x > 0.0) a *= smoothstep(1.0, 1.0 - u_shape.x, v_uv.x);       // a tube of smoke thins at its end
        else if (u_shape.x < 0.0) a *= smoothstep(1.0, 1.0 + u_shape.x, v_uv.y);  // a wall of dust frays at its top (no hard rim)
    } else if (mode < 3.5) {
        vec2 q = vec2(v_uv.x * 8.0 * sc - t * 4.5 + seed, v_uv.y * 3.0);
        float s = vnoise(q) * 0.7 + vnoise(q * 2.4) * 0.3;
        c = base * (light * 0.8 + 0.25) + u_glow.rgb * u_glow.a * s;
        a *= (0.12 + 0.88 * fres) * (0.35 + 0.65 * smoothstep(0.35, 0.8, s));
        if (u_shape.x > 0.0) a *= smoothstep(1.0, 1.0 - u_shape.x, v_uv.x) * smoothstep(0.0, u_shape.x, v_uv.x);
    } else {
        vec2 q = v_w.xy * 0.07 * sc + vec2(seed, seed * 0.7) + vec2(0.0, v_w.z * 0.05);
        float m = vnoise(q) * 0.65 + vnoise(q * 2.6 + vec2(t * 0.2, 0.0)) * 0.35;
        float crack = smoothstep(0.5, 0.56, m) * (1.0 - smoothstep(0.6, 0.68, m));
        float hot = clamp(u_shape.y, 0.0, 1.0);
        c = base * light + ramp(0.3 + 0.38 * hot) * crack * (0.22 + 0.6 * hot) + u_glow.rgb * u_glow.a * fres;
    }
    // fire, smoke and air thin out round the hero on screen, the danger stays readable (rank 1, Kampf & Begegnungen 8)
    if (v_hero.z > 0.0 && mode > 0.5 && mode < 3.5) {
        vec2 q = v_clip.xy / v_clip.w - v_hero.xy;
        a *= mix(0.3, 1.0, smoothstep(0.55, 1.15, length(vec2(q.x * v_hero.w, q.y)) / v_hero.z));
    }
    float dist = length(v_w - u_cam);
    float f = clamp((dist - u_fog.x) / max(1.0, u_fog.y - u_fog.x), 0.0, 1.0);
    gl_FragColor = vec4(mix(c, u_fog_col, f * f), a);
}
