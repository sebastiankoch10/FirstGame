// Sand that falls into the depth of the golden city or rises to the pyramid: the picture of the curtain runs along
// it (speed in pictures a second, down for falling sand), cut out by its alpha, soft at both ends; lit a little from
// within so it still reads in the shade of the depth, more for the rising streams (glow).
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled, shadows_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float speed = 0.22;
uniform float glow = 0.0;

void fragment() {
	vec2 uv = UV + vec2(0.0, -TIME * speed);
	vec4 a = texture(albedo_tex, uv);
	vec4 b = texture(albedo_tex, uv * vec2(1.0, 0.5) + vec2(0.37, -TIME * speed * 0.6));
	float alpha = max(a.a, b.a * 0.6);
	if (alpha < 0.4) {
		discard;
	}
	vec3 c = mix(a.rgb, b.rgb, 0.35);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	EMISSION = c * (0.25 + glow);
}
