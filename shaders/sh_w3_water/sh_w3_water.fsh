// Water surface: clear and shallow, so it is mostly a thin veil in the colour of the water. Calm waves (two crossing
// fields) and small ripples tilt its normal a little; the moon lies on it as one soft sheen that the ripples break up,
// the lights of the 2D light system (fire bowls, spells) glint on the crests, and it mirrors a little more of the night
// sky where the eye meets it flat. Mist with distance as on the stone. A world with a water map (temple, forest) has it
// only where the map is white (the map is the base texture; u_mask places it on the room).
varying vec3 v_w;

uniform vec3 u_cam;
uniform vec3 u_sun;
uniform vec3 u_sun_col;
uniform vec3 u_sky_col;
uniform vec3 u_fog_col;
uniform vec2 u_fog;
uniform sampler2D u_lm;
uniform vec4 u_lm_rect;
uniform vec3 u_lm_amb;
uniform vec4 u_water;     // x unused, time, strength of the moon sheen, cover (alpha of the veil)
uniform vec3 u_water_col;
uniform vec4 u_zone;      // mist of the closing level as on the stone (sh_w3_world)
uniform vec3 u_zone_col;
uniform vec4 u_mask;      // map of the water on the room: left u, top v, u and v per unit; 0 per unit: no map

void main() {
    float mask = u_mask.z > 0.0 ? texture2D(gm_BaseTexture, u_mask.xy + v_w.xy * u_mask.zw).r : 1.0;
    if (mask < 0.02) discard;
    vec2 p = v_w.xy * 0.035;
    float t = u_water.y;
    vec2 g = vec2(cos(p.x * 1.7 + t * 0.8 + sin(p.y * 1.3 + t * 0.5) * 1.4), cos(p.y * 1.9 - t * 0.7 + sin(p.x * 1.1 - t * 0.45) * 1.4));
    vec2 r = vec2(cos(p.x * 6.3 - t * 1.9 + g.y * 1.3), cos(p.y * 5.7 + t * 1.6 + g.x * 1.3));
    vec3 n = normalize(vec3(g * 0.035 + r * 0.02, -1.0));
    vec3 v = normalize(u_cam - v_w);
    float fres = pow(1.0 - max(0.0, dot(n, v)), 4.0);
    float spec = pow(max(0.0, dot(n, normalize(v - u_sun))), 60.0);
    vec2 uv = (v_w.xy + g * 5.0 - u_lm_rect.xy) * u_lm_rect.zw;
    vec3 src = max(texture2D(u_lm, uv).rgb - u_lm_amb, 0.0) * 4.0 * step(0.000001, u_lm_rect.z);
    float wave = 0.5 + 0.25 * (g.x + g.y);
    float crest = max(0.0, r.x + r.y - 1.2) * 1.25;
    vec3 c = u_water_col * (0.35 + 0.25 * wave) + u_sky_col * fres * 2.0 + u_sun_col * spec * u_water.z + src * (0.05 + 0.22 * wave * wave + 0.3 * crest);
    float a = clamp(u_water.w + fres * 1.5 + spec * 0.45 + (src.r + src.g) * (0.03 + 0.08 * crest), 0.0, 0.85) * mask;
    float zk = smoothstep(-70.0, 70.0, distance(v_w.xy, u_zone.xy) - u_zone.z) * u_zone.w;
    c = mix(c, u_zone_col, zk * 0.8);
    float dist = length(v_w - u_cam);
    float f = clamp((dist - u_fog.x) / max(1.0, u_fog.y - u_fog.x), 0.0, 1.0);
    gl_FragColor = vec4(mix(c, u_fog_col, f * f), mix(a, mask, f * f));
}
