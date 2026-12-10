// Druckkamm band of the Samurai's heavy hits (scripts/samurai_heavy, delivery of Codex FirstGame_ArtPack/vfx/
// stil_2026-12/schnitt/samurai/c). Every world pixel of the band is built from two strips of the data picture
// spr_heavy_band: the cross profile (column = whole pixels from the outer edge of the hit inwards, from the axis for a
// stab) and the length gradient (column = share of the way from the head of the blade to the end of the tail), one row
// per time picture. Grey and opacity are their products, snapped to the grey staircase and to steps of 1/8; the decay
// mask removes pixels in the last three time pictures. Mode 2 lays the rim tile of Codex (spr_heavy_rim_*) along the
// edge of the reach during the wind-up. Colours: the ramp of the element (cut points of the tech map).
// v_vPos is the position of the pixel before the matrices; minus u_world (the centre of the hit as drawn) it is the
// offset in world pixels.
varying vec2 v_vTexcoord;
varying vec2 v_vPos;
varying vec4 v_vColour;
uniform vec4 u_geo;   // x outer radius (arc, rim) or head distance (stab), y mode 0 arc / 1 stab / 2 rim, z tail length (stab) or scroll (rim),
                      // w profile columns per world pixel (0 or 1: the full 32 px band; 4: a band of 8 px, scripts/hit_bands)
uniform vec4 u_ang;   // x head angle (rad, GameMaker sense: counter-clockwise, y up), y tail extent (rad), z sweep sign, w direction (stab, rad)
uniform vec4 u_sel;   // x time row 0..5, y form, z layer 0..2, w decay level (0, 49, 113, 189 / 255)
uniform vec4 u_uv;    // uv rectangle of the data picture on its texture page
uniform vec4 u_trim;  // trimmed corner (x, y) and size (w, h) of the data picture on the page, in its own pixels
uniform vec4 u_uvz;   // uv rectangle of spr_heavy_decay
uniform vec2 u_world; // position of the centre as drawn (2D: lifted by the band's height); also tiles the decay mask
uniform sampler2D u_decay;
uniform vec3 u_core;
uniform vec3 u_light;
uniform vec3 u_body;
uniform vec3 u_shadow;
uniform sampler2D u_mask; // alpha of the world layer: 1 where a figure (2D: or plant) stands (scripts/samurai_heavy heavy_mask_take)
uniform vec3 u_maskp;     // x 1: leave those pixels out; yz 1 / size of the mask

const float TAU = 6.2831853;

vec4 data_texel(float col, float row) {
    float cx = col - u_trim.x, cy = row - u_trim.y;
    if (cx < 0.0 || cy < 0.0 || cx >= u_trim.z || cy >= u_trim.w) return vec4(0.0);
    return texture2D(gm_BaseTexture, vec2(u_uv.x + (cx + 0.5) / u_trim.z * (u_uv.z - u_uv.x), u_uv.y + (cy + 0.5) / u_trim.w * (u_uv.w - u_uv.y)));
}
float step_grey(float g) {
    float s = 24.0 / 255.0;
    if (g > 36.0 / 255.0) s = 48.0 / 255.0;
    if (g > 64.0 / 255.0) s = 80.0 / 255.0;
    if (g > 96.0 / 255.0) s = 112.0 / 255.0;
    if (g > 132.0 / 255.0) s = 152.0 / 255.0;
    if (g > 170.0 / 255.0) s = 188.0 / 255.0;
    if (g > 206.0 / 255.0) s = 224.0 / 255.0;
    if (g > 240.0 / 255.0) s = 1.0;
    return s;
}
float arc_back(vec2 g) {
    float a = atan(-g.y, g.x);
    return mod((u_ang.x - a) * u_ang.z, TAU);
}
void main() {
    if (u_maskp.x > 0.5 && texture2D(u_mask, gl_FragCoord.xy * u_maskp.yz).a > 0.75) discard;
    vec2 g = floor(v_vPos - u_world) + 0.5;
    float grey, alpha;
    if (u_geo.y > 1.5) {
        // rim: one tile row per whole pixel off the edge (row 4 on it, smaller rows outwards)
        float r = length(g);
        float row = 4.0 - (floor(r) - floor(u_geo.x));
        if (row < 0.0 || row > 7.0) discard;
        float back = arc_back(g);
        if (back > u_ang.y + 0.0001) discard;
        vec4 t = data_texel(mod(floor(back * u_geo.x + u_geo.z), 32.0), row);
        if (t.a < 1.0 / 255.0) discard;
        grey = t.r;
        alpha = t.a;
    } else {
        float col, u;
        if (u_geo.y < 0.5) {
            float r = length(g);
            col = floor((u_geo.x - r) * max(1.0, u_geo.w));
            float back = arc_back(g);
            if (back > u_ang.y + 0.0001) discard;
            u = back / max(0.0001, u_ang.y);
        } else {
            vec2 e = vec2(cos(u_ang.w), -sin(u_ang.w));
            float along = dot(g, e), perp = abs(g.x * e.y - g.y * e.x);
            col = floor(perp * max(1.0, u_geo.w));
            float back = u_geo.x - along;
            if (back < -0.5 || back > u_geo.z) discard;
            u = clamp(back, 0.0, u_geo.z) / max(1.0, u_geo.z);
        }
        if (col < 0.0 || col > 31.0) discard;
        float base = ((u_sel.y * 3.0 + u_sel.z) * 2.0) * 6.0 + u_sel.x;
        vec4 pv = data_texel(col, base + 6.0);
        vec4 lv = data_texel(min(63.0, floor(u * 64.0)), base);
        alpha = pv.g * lv.g;
        if (alpha < 16.0 / 255.0) discard;
        alpha = floor(alpha * 8.0 + 0.5) / 8.0;
        if (u_sel.w > 0.0) {
            vec2 m = mod(floor(u_world + g), 64.0);
            vec4 z = texture2D(u_decay, vec2(u_uvz.x + (m.x + 0.5) / 64.0 * (u_uvz.z - u_uvz.x), u_uvz.y + (m.y + 0.5) / 64.0 * (u_uvz.w - u_uvz.y)));
            if (z.r < u_sel.w) discard;
        }
        grey = pv.r * lv.r;
    }
    float l = step_grey(grey);
    vec3 c;
    if (l < 0.22) c = mix(u_shadow * 0.3, u_shadow, l / 0.22);
    else if (l < 0.5) c = mix(u_shadow, u_body, (l - 0.22) / 0.28);
    else if (l < 0.8) c = mix(u_body, u_light, (l - 0.5) / 0.3);
    else c = mix(u_light, u_core, (l - 0.8) / 0.2);
    gl_FragColor = vec4(c, alpha) * v_vColour;
}
