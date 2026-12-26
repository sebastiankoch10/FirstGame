// The painted sky behind the round world: it hangs at the camera, drifts, and shivers when lightning strikes.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform sampler2D sky_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 tone : source_color = vec3(1.0);
uniform vec3 haze : source_color = vec3(0.1, 0.12, 0.16);
uniform float flash = 0.0;
uniform float turn = 0.0;

void fragment() {
	vec2 q = vec2(0.5 + (UV.x - 0.5) * 0.74 + clamp(turn, -0.12, 0.12) + sin(TIME * 0.02) * 0.01, UV.y);
	vec3 c = texture(sky_tex, q).rgb;
	c *= tone;
	c += pow(c, vec3(1.4)) * flash * 3.0;
	ALBEDO = mix(c, haze, smoothstep(0.35, 0.85, UV.y));
}
