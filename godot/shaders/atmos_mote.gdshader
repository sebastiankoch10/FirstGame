// The motes of the air (atmos_fx of the GameMaker version), facing the camera: dust and pollen show where a lamp, a
// fire, a spell or a pool of a shaft falls on them (lit by the lights around them, not by the moon or the sky; a little
// of their colour stays in the dark), fireflies glow on their own (a pale core in a soft halo of their body colour).
// One instance per mote: COLOR its colour and strength, INSTANCE_CUSTOM.rgb the halo colour of a firefly and
// INSTANCE_CUSTOM.a 1 for a firefly; the scale of the instance is its size.
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, ambient_light_disabled, specular_disabled, skip_vertex_transform;
uniform float dark = 0.14;        // what a mote shows without any light near it
uniform float gain = 1.0;         // how strongly the lights pick them out
uniform float fly_hot = 1.5;      // the core of a firefly, bright enough to glow a little
varying vec4 v_col;
varying vec4 v_fly;
void vertex() {
	vec3 centre = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	VERTEX = centre + vec3(VERTEX.xy * length(MODEL_MATRIX[0].xyz), 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
	v_fly = INSTANCE_CUSTOM;
}
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float soft = pow(max(0.0, 1.0 - r), 2.0);
	if (v_fly.a > 0.5) {
		float core = smoothstep(0.3, 0.0, r);
		ALBEDO = vec3(0.0);
		EMISSION = (v_fly.rgb * soft * 0.35 + v_col.rgb * core * fly_hot) * v_col.a;
		ALPHA = 1.0;
	} else {
		ALBEDO = v_col.rgb;
		EMISSION = v_col.rgb * dark;
		ALPHA = soft * v_col.a;
	}
}
void light() {
	if (!LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * gain / PI;
	}
}
