// Shapes of the interface (K75, scripts/ui_kit): one quad, the edge comes from a distance function, so boxes, rings,
// diamonds and discs stay sharp at every window size. All lengths in the units the quad was drawn in.
// u_d[0] centre x, centre y, half width, half height (line: x0, y0, x1, y1)
// u_d[1] corner radius (line: half width), border width, screen pixels per unit, mode (0 box, 1 diamond,
//        2 liquid in a disc, 3 line with round ends, 4 box filled with the bound texture, tinted by colour 0)
// u_d[2] fill colour at 0     u_d[3] fill colour at 1     u_d[4] border colour (liquid: its deep colour)
// u_d[5] gradient (0 down, 1 right, 2 from the centre, 3 diagonal), softness of the edge, arc start, arc sweep
//        (turns, clockwise from the top; sweep 1 = no cut)
// u_d[6] skew (x per y), liquid level (y from the centre), wave phase, wave height
varying vec2 v_p;
varying vec2 v_uv;
varying vec4 v_c;
uniform vec4 u_d[7];

float sd_box(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
// colours carry their own alpha: mix and layer them premultiplied, as CSS does
vec4 pm_mix(vec4 a, vec4 b, float t) {
    vec4 m = mix(vec4(a.rgb * a.a, a.a), vec4(b.rgb * b.a, b.a), t);
    return vec4(m.rgb / max(m.a, 0.0001), m.a);
}
vec4 over(vec4 a, vec4 b) {
    float o = a.a + b.a * (1.0 - a.a);
    return vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / max(o, 0.0001), o);
}

void main() {
    vec2 hb = u_d[0].zw;
    vec2 p = v_p - u_d[0].xy;
    float mode = u_d[1].w;
    float k = u_d[1].z;
    float soft = u_d[5].y;
    float d;
    float t;
    if (mode > 2.5 && mode < 3.5) {
        vec2 ba = u_d[0].zw - u_d[0].xy;
        t = clamp(dot(p, ba) / max(dot(ba, ba), 0.0001), 0.0, 1.0);
        d = length(p - ba * t) - u_d[1].x;
    } else {
        p.x += p.y * u_d[6].x;
        if (mode > 0.5 && mode < 1.5) {
            vec2 q = abs(p) / hb;
            d = (q.x + q.y - 1.0) * min(hb.x, hb.y) * 0.7071;
        } else {
            d = sd_box(p, hb, min(u_d[1].x, min(hb.x, hb.y)));
        }
        float g = u_d[5].x;
        if (g < 0.5) t = p.y / hb.y * 0.5 + 0.5;
        else if (g < 1.5) t = p.x / hb.x * 0.5 + 0.5;
        else if (g < 2.5) t = length(p / hb);
        else t = (p.x / hb.x + p.y / hb.y) * 0.25 + 0.5;
    }
    float cov = soft > 0.0 ? 1.0 - smoothstep(-soft, soft, d) : clamp(0.5 - d * k, 0.0, 1.0);
    vec4 col = pm_mix(u_d[2], u_d[3], clamp(t, 0.0, 1.0));
    if (mode > 3.5) col = texture2D(gm_BaseTexture, v_uv) * u_d[2];
    if (mode > 1.5 && mode < 2.5) {
        float sy = u_d[6].y + sin(p.x * 0.14 + u_d[6].z) * u_d[6].w;
        float tl = clamp((p.y - sy) / max(hb.y - sy, 1.0), 0.0, 1.0);
        vec4 lq = tl < 0.35 ? mix(u_d[2], u_d[3], tl / 0.35) : mix(u_d[3], u_d[4], (tl - 0.35) / 0.65);
        float line = clamp(1.0 - abs(p.y - sy - 1.0) / 1.2, 0.0, 1.0) * 0.5;
        col = vec4(mix(lq.rgb, vec3(1.0), line), lq.a * clamp((p.y - sy) * k + 0.5, 0.0, 1.0));
    } else if (u_d[1].y > 0.0) {
        float inner = soft > 0.0 ? 1.0 - smoothstep(-soft, soft, d + u_d[1].y) : clamp(0.5 - (d + u_d[1].y) * k, 0.0, 1.0);
        col = pm_mix(over(u_d[4], col), col, inner);
    }
    if (u_d[5].w < 0.9995) {
        float a = fract(atan(p.x, -p.y) / 6.2831853 - u_d[5].z + 1.0);
        if (a > u_d[5].w) cov = 0.0;
    }
    gl_FragColor = vec4(col.rgb, col.a * cov) * v_c;
}
