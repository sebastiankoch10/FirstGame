// Light of the 3D world (scripts/world3d w3_present). Up is -z in the game; u_sun points from the light to the scene.
//   night basis: cool sky from above, dark water from below, moonlight
//   moon shadows of walls, pillars and rocks: a map seen from above (w3_shade_build) takes the moonlight from the
//     floor behind them; fire and spells still light a shadow
//   lights of the 2D light system (atmosphere_draw: fire bowls, the hero, spells, flashes): read from its light map
//     on the ground; upright faces take them from the side the light comes from (slope of the map)
//   shallow water: below the surface the stone takes the colour of the water and the net of light of Codex (a loop of
//     pictures; two neighbours are blended)
//   corals and blossoms carry a glow texture of their own; decals are blended over the floor by their alpha
//   mist of the closing level (scripts/world_progression): violet haze beyond the edge of the zone
//   mist with distance; alpha carries the distance to the camera for the depth of field (sh_w3_post)
varying vec4 v_col;
varying vec3 v_n;
varying vec3 v_w;
varying vec2 v_uv;

uniform vec3 u_cam;
uniform vec3 u_sun;
uniform vec3 u_sun_col;
uniform vec3 u_amb_top;
uniform vec3 u_amb_bot;
uniform vec3 u_fog_col;
uniform vec2 u_fog;
uniform sampler2D u_lm;
uniform vec4 u_lm_rect;   // left, top, 1 / width, 1 / height of the map on the ground; width 0: no map this frame
uniform vec3 u_lm_amb;    // what the map holds without any light
uniform sampler2D u_net;  // net of light under the water (tileable): this picture of the loop and the next
uniform sampler2D u_net2;
uniform vec2 u_net_k;     // blend between the two pictures, 1 / size of a tile in units
uniform sampler2D u_glow; // light of its own (corals, blossoms)
uniform vec2 u_part;      // 1: a decal (the alpha of its texture is its cover), strength of the glow texture (0: none)
uniform sampler2D u_shade;
uniform vec4 u_shade_k;   // 1 / width, 1 / height of the level; share of the moonlight and of the sky light a shadow takes
uniform vec4 u_water;     // height of the surface over the floor, time, strength of the net of light, depth tint
uniform vec3 u_water_col;
uniform vec2 u_depth;     // distances that map to alpha 0 and 1
uniform vec4 u_zone;      // mist of the closing level: centre x, y, radius of the clear ground, strength (0: none)
uniform vec3 u_zone_col;

void main() {
    vec3 n = normalize(v_n);
    vec4 tex = texture2D(gm_BaseTexture, v_uv);
    if (u_part.x > 0.5 && tex.a < 0.02) discard;
    vec3 base = v_col.rgb * tex.rgb;
    float d = max(0.0, dot(n, -u_sun));
    float up = clamp(0.5 - 0.5 * n.z, 0.0, 1.0);
    // moon shadow: on the floors only (the map knows no heights; tops of walls and pillars stay lit)
    float sh = texture2D(u_shade, v_w.xy * u_shade_k.xy).r * up * smoothstep(-40.0, -18.0, v_w.z);
    vec3 light = mix(u_amb_bot, u_amb_top, up) * (1.0 - u_shade_k.w * sh) + u_sun_col * d * (1.0 - u_shade_k.z * sh);
    // lights of the 2D system
    vec2 uv = (v_w.xy - u_lm_rect.xy) * u_lm_rect.zw;
    vec3 m = texture2D(u_lm, uv).rgb;
    float gx = texture2D(u_lm, uv + vec2(24.0 * u_lm_rect.z, 0.0)).g - m.g;
    float gy = texture2D(u_lm, uv + vec2(0.0, 24.0 * u_lm_rect.w)).g - m.g;
    float side = 1.0 + clamp((n.x * gx + n.y * gy) * 28.0, -0.6, 0.9);
    vec3 src = max(m - u_lm_amb, 0.0) * 3.2 * side * step(0.000001, u_lm_rect.z);
    // water over the floor
    float wd = clamp((v_w.z + u_water.x) / max(1.0, u_water.x), 0.0, 1.0);
    float t = u_water.y;
    vec2 q = v_w.xy * u_net_k.y;
    float net = mix(texture2D(u_net, q).r, texture2D(u_net2, q).r, u_net_k.x) * wd * up * u_water.z * (1.0 - 0.6 * sh);
    vec3 c = base * (light + src);
    c = mix(c, c * u_water_col * 1.6, wd * u_water.w);
    c += net * (light + src * 0.4) * vec3(0.6, 0.9, 0.95); // the net is moonlight: a fire brightens it only a little
    c += texture2D(u_glow, v_uv).rgb * u_part.y;
    float zk = smoothstep(-70.0, 70.0, distance(v_w.xy, u_zone.xy) - u_zone.z) * u_zone.w;
    c = mix(c, u_zone_col, zk * (0.78 + 0.22 * sin(v_w.x * 0.011 + t * 0.5 + sin(v_w.y * 0.013 - t * 0.35) * 1.6)));
    float dist = length(v_w - u_cam);
    float f = clamp((dist - u_fog.x) / max(1.0, u_fog.y - u_fog.x), 0.0, 1.0);
    float dk = clamp((dist - u_depth.x) / max(1.0, u_depth.y - u_depth.x), 0.0, 1.0);
    gl_FragColor = vec4(mix(c, u_fog_col, f * f), u_part.x > 0.5 ? tex.a : dk);
}
