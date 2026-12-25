// The glass that stands: waves, spikes, trees and crystals of the desert of glass. Dark in its body, lit at its rim and
// where it is thin (its crest, the tips: v runs from the foot to the thin end), the ember of the ground in its foot,
// the storm on its surface. High pieces thin out round her like the crowns of the forest (fades).
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/clear_round_her.gdshaderinc"
#include "res://shaders/storm_sky.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 body : source_color = vec3(0.10, 0.11, 0.18);
uniform vec3 thin : source_color = vec3(0.30, 0.60, 0.80);     // the light that comes through where it is thin
uniform vec3 foot_col : source_color = vec3(0.10, 0.75, 0.75); // and near the ground
uniform float thin_k = 0.5;
uniform float edges = 0.0;         // sharp edges of the body lie at u 0 and .5 (the ribs of the waves): they shine
uniform float veins = 0.0;         // the lightning that burnt it runs on in it
uniform sampler2D vein_tex : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform float ember = 1.0;
uniform float fades = 0.0;
varying vec4 clip;
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	clip = clear_vp * vec4(wp, 1.0);
}

void fragment() {
	if (fades > 0.5 && thins_out(clip, FRAGCOORD.xy)) {
		discard;
	}
	vec3 t = texture(albedo_tex, UV).rgb;
	float streak = dot(t, vec3(0.34));
	float v = clamp(1.0 - UV.y, 0.0, 1.0);                      // the importer of Godot turns the picture round
	vec3 vdir = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 n = normalize(wn);
	n = dot(n, vdir) > 0.0 ? -n : n;                            // seen from inside or mirrored: it faces the eye
	float face = clamp(abs(dot(vdir, n)), 0.0, 1.0);
	float rim = pow(1.0 - face, 2.2);
	float edge = smoothstep(0.35, 1.0, v);
	float awake = 0.35 + 0.65 * ember_field(wp.xz);
	float foot = exp(-max(wp.y, 0.0) * 1.9) * awake * ember * (1.0 - smoothstep(0.05, 0.6, v));
	vec3 r = reflect(vdir, n);
	r.y = abs(r.y);
	vec3 light = storm_sky(r) * (0.22 + 1.1 * rim);
	// light that comes through: whole facets that look to the bright side of the sky, the thin end, the rim
	vec3 through = mix(foot_col, thin, smoothstep(0.02, 0.45, v));
	float facet = pow(clamp(dot(n, normalize(vec3(0.72, 0.18, 0.60))), 0.0, 1.0), 3.0);
	float flow = pow(clamp(streak * 1.75, 0.0, 1.2), 5.0);     // thin lines that run along the body
	float lit = edge * edge * (0.12 + 0.35 * streak) + rim * 0.30 + facet * (0.15 + 0.5 * streak) + flow * (0.15 + 0.85 * edge);
	if (edges > 0.0) {
		float u = abs(fract(UV.x * 2.0 + 0.5) - 0.5) * 2.0;         // 0 at an edge, 1 in the middle of a face
		lit += edges * (pow(1.0 - clamp(u, 0.0, 1.0), 16.0) * (0.25 + 1.6 * edge));
	}
	float sing = push_ring(wp.xz);                             // the front of an impact runs through it: it lights up
	light += through * lit * thin_k * (1.0 + 2.6 * storm.x + 3.2 * sing) + through * sing * (0.05 + 0.30 * rim);
	if (veins > 0.0) {
		float run = texture(vein_tex, vec2(UV.x * 0.5, UV.y * 0.55) + wp.xz * 0.013).r;
		float flick = 0.55 + 0.45 * sin(TIME * 1.7 + wp.x * 1.3 + v * 9.0);
		light += mix(vec3(0.75, 1.0, 1.0), vec3(0.92, 0.72, 1.0), smoothstep(0.0, 0.5, v)) * smoothstep(0.35, 0.95, run) * veins * (flick + 3.0 * storm.x);
	}
	light += vec3(1.0, 0.30, 0.03) * foot * (0.05 + 0.9 * flow + 0.25 * rim);
	ALBEDO = body * (0.35 + 1.1 * streak);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = 0.13 + 0.2 * streak;
	SPECULAR = 0.8;
	EMISSION = light;
}
