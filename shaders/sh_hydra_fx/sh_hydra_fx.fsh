// 3D bodies of the hydra's attacks: lit by the night of the 3D level (moon, ambient) and the lights of the 2D light
// system (u_lm, as on the stone of sh_w3_world), mist with distance as everywhere. Modes (u_mode.x):
//   0 solid   ice and stone; the rim catches the colour of the element (u_glow)
//   1 water   a wall of water: foam streaks run up the body (texture v = height), sheen of the moon; a closed jet
//             (u_mode.z 1) is a soft volume of aerated water seen from the front only
//   2 energy  beams and bolts, self-lit in the colour of the element, streaks run along the body (texture u)
//   3 mist    the dark breath: drifting noise, thin towards the ends of its sheet (texture u)
//   4 flood   deep, dark water over the floor of the hall; foam where it meets the arena (texture u = distance in units)
// Two-sided: a normal that faces away is turned to the eye.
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
uniform vec4 u_mode;      // mode, time, z (energy: share of a tube's length that fades out; water: 1 = closed jet), seed
uniform vec4 u_col;       // tint, alpha
uniform vec4 u_glow;      // colour of the element, strength

float hash(vec2 p) {return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);}
float vnoise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void main() {
    vec3 n = normalize(v_n);
    vec3 v = normalize(u_cam - v_w);
    if (dot(n, v) < 0.0) n = -n;
    float t = u_mode.y, mode = u_mode.x;
    vec2 uv = (v_w.xy - u_lm_rect.xy) * u_lm_rect.zw;
    vec3 src = max(texture2D(u_lm, uv).rgb - u_lm_amb, 0.0) * 3.2 * step(0.000001, u_lm_rect.z);
    float d = max(0.0, dot(n, -u_sun));
    vec3 light = u_amb + u_sun_col * d + src;
    float fres = pow(1.0 - max(0.0, dot(n, v)), 3.0);
    vec3 base = v_col.rgb * u_col.rgb;
    float a = v_col.a * u_col.a;
    vec3 c;
    if (mode < 0.5) {
        c = base * light + u_glow.rgb * u_glow.a * (0.3 + 0.9 * fres);
    } else if (mode < 1.5) {
        float spec = pow(max(0.0, dot(reflect(u_sun, n), v)), 24.0);
        if (u_mode.z > 0.5) {
            // a closed jet or its foam: aerated water reads as a volume, not as glass. Only the side facing the eye
            // (the back would show its edges through the front like the facets of a crystal), thin towards the outline,
            // streaks shoot up fast, white foam towards the top (texture v = height). The streaks lie in the world, not
            // on the texture: on a tip or a blob seen from above, texture streaks would meet like ribs.
            if (dot(v_n, v) < 0.0) discard;
            vec2 q = vec2(v_w.x * 0.11 + v_w.y * 0.07 + u_mode.w, v_w.z * 0.035 + t * 6.0);
            float st = vnoise(q) * 0.65 + vnoise(q * vec2(2.3, 1.7) + vec2(3.1, t * 2.0)) * 0.35;
            float cr = smoothstep(0.75, 1.05, v_uv.y);
            float wh = clamp(st * 0.8 + cr * 0.5 - 0.2, 0.0, 1.0);
            c = mix(base * (light * 0.9 + 0.05), vec3(0.8, 0.9, 0.94) * (light * 0.75 + 0.22), wh) + u_sun_col * spec * 0.25 + u_glow.rgb * u_glow.a;
            a *= smoothstep(0.05, 0.55, dot(n, v)) * clamp(0.3 + 0.55 * st + 0.2 * cr, 0.0, 1.0);
        } else {
            float fo = vnoise(vec2(v_uv.x * 14.0 + u_mode.w, v_uv.y * 4.0 - t * 3.6)) * 0.7 + vnoise(vec2(v_uv.x * 31.0 - u_mode.w, v_uv.y * 9.0 - t * 5.3)) * 0.3;
            fo = smoothstep(0.6, 0.9, fo * 0.85 + v_uv.y * 0.32); // foam on the crest, streaks below it
            vec3 wc = base * (light * 0.85 + 0.06) + u_sun_col * spec * 0.6;
            c = mix(wc, vec3(0.84, 0.94, 0.98) * (light * 0.8 + 0.3), fo) + vec3(0.16, 0.26, 0.32) * fres + u_glow.rgb * u_glow.a;
            a *= clamp(0.5 + 0.4 * fo + fres * 0.35 + v_uv.y * 0.12, 0.0, 1.0); // clear water, white where it foams
        }
    } else if (mode < 2.5) {
        float s = vnoise(vec2(v_uv.x * 14.0 - t * 9.0 + u_mode.w, v_uv.y * 3.0)) * 0.7 + vnoise(vec2(v_uv.x * 37.0 - t * 15.0, v_uv.y * 7.0 + u_mode.w)) * 0.3;
        float core = 1.0 - fres;
        c = u_glow.rgb * u_glow.a * (0.5 + 0.9 * s) * (0.55 + 0.85 * core) + base * 0.15;
        a *= (0.5 + 0.5 * s) * (u_mode.z > 0.0 ? smoothstep(1.0, 1.0 - u_mode.z, v_uv.x) : 1.0);
    } else if (mode < 3.5) {
        float m = vnoise(v_w.xy * 0.018 + vec2(t * 0.11, -t * 0.07) + u_mode.w) * 0.65 + vnoise(v_w.xy * 0.05 - vec2(t * 0.23, t * 0.05)) * 0.35;
        c = base * (u_amb * 1.3 + src * 0.5) + u_glow.rgb * u_glow.a * m;
        a *= smoothstep(0.22, 0.72, m) * smoothstep(0.0, 0.16, v_uv.x) * smoothstep(1.0, 0.84, v_uv.x);
    } else {
        vec2 p = v_w.xy * 0.035;
        vec2 g = vec2(cos(p.x * 1.7 + t * 0.8 + sin(p.y * 1.3 + t * 0.5) * 1.4), cos(p.y * 1.9 - t * 0.7 + sin(p.x * 1.1 - t * 0.45) * 1.4));
        vec2 r = vec2(cos(p.x * 6.3 - t * 1.9 + g.y * 1.3), cos(p.y * 5.7 + t * 1.6 + g.x * 1.3));
        vec3 wn = normalize(vec3(g * 0.05 + r * 0.03, -1.0));
        float wf = pow(1.0 - max(0.0, dot(wn, v)), 4.0);
        float spec = pow(max(0.0, dot(wn, normalize(v - u_sun))), 60.0);
        // the drowned floor shows through, darkened and tinted; the water line laps against the arena and breaks into
        // foam that thins out over the first half metre
        float lap = 3.0 + 2.5 * sin(t * 2.1 + v_w.x * 0.05 + v_w.y * 0.03) + 1.5 * sin(t * 3.4 - v_w.x * 0.11);
        float line = (1.0 - smoothstep(lap, lap + 3.0, v_uv.x)) * (0.45 + 0.55 * smoothstep(0.3, 0.7, vnoise(v_w.xy * 0.09 + vec2(t * 0.35, t * 0.2))));
        float edge = 1.0 - smoothstep(4.0, 26.0 + 8.0 * (g.x + g.y), v_uv.x);
        float fo = max(line, edge * smoothstep(0.42, 0.72, vnoise(v_w.xy * 0.07 + vec2(t * 0.4, -t * 0.3)) * 0.8 + edge * 0.25));
        vec3 deep = base * (0.88 + 0.12 * (g.x + g.y));
        c = deep * (u_amb * 1.8 + src * 0.5 + 0.08) + vec3(0.12, 0.2, 0.27) * wf + u_sun_col * spec * 0.45 + src * (0.03 + 0.2 * max(0.0, r.x + r.y - 1.0));
        c = mix(c, vec3(0.82, 0.9, 0.93) * (u_amb * 2.0 + src * 0.7 + 0.28), fo * 0.85);
        a *= clamp(0.76 + wf * 0.4 + fo * 0.24, 0.0, 1.0);
    }
    float dist = length(v_w - u_cam);
    float f = clamp((dist - u_fog.x) / max(1.0, u_fog.y - u_fog.x), 0.0, 1.0);
    gl_FragColor = vec4(mix(c, u_fog_col, f * f), a);
}
