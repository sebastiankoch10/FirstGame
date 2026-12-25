// The hole a plate of the ground leaves (the second pass of fx_slab.gdshader, the same instances): torn earth that grows
// dark towards its middle and has no hard rim; at its far side the broken rock below shows. It opens and closes with
// its plate.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_disabled, shadows_disabled;
uniform float now = 0.0;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform vec3 dust = vec3(0.5, 0.45, 0.35);
varying vec3 v_world;
varying float v_far;               // 1 at the side of the hole that faces the camera
varying flat float v_open;

void vertex() {
	float age = now - INSTANCE_CUSTOM.x;
	float left = INSTANCE_CUSTOM.y - age;
	float k = clamp(age / 0.13, 0.0, 1.0);
	float close = 1.0 - clamp(left / 0.55, 0.0, 1.0);
	v_open = (1.0 - pow(1.0 - k, 3.0)) * (1.0 - close * close);
	VERTEX.xz *= 0.6 + 1.05 * v_open;
	vec3 off = (MODEL_MATRIX * vec4(VERTEX, 0.0)).xyz;
	v_world = MODEL_MATRIX[3].xyz + off;
	v_far = -off.z / max(0.05, length(MODEL_MATRIX[2].xyz));
	if (COLOR.r < 0.5 || age < 0.0 || left <= 0.0) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	float n = texture(noise_tex, v_world.xz * 0.45).r;
	float r = length(UV * 2.0 - 1.0) + (n - 0.5) * 0.55;
	float deep = smoothstep(0.92, 0.38, r);
	float wall = smoothstep(0.08, 0.36, v_far) * smoothstep(0.30, 0.62, r);
	ALBEDO = dust * mix(0.08, 0.46, wall) * (0.7 + 0.6 * n);
	ROUGHNESS = 1.0;
	ALPHA = deep * v_open * 0.90;
}
