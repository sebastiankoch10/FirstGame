// Crowns, overhangs and high glass thin out round the heroine, so she is never hidden under them (w3_fade_point and
// sh_w3_world of the GameMaker version: a clearing of 0.46 half heights of the picture round her middle, strength 0.92,
// dithered). The clearing is measured in the picture of the game's camera (clear_vp) in every pass, so the shadow of
// what thins out goes with it. WorldView.clear_round_hero sets the three every frame.
global uniform vec4 hero_clear;    // x, y: her middle in the picture (-1..1), z: radius in half heights, w: strength
global uniform mat4 clear_vp;      // projection and view of the game's camera
global uniform float clear_aspect; // width / height of the picture
global uniform vec2 clear_foot;    // height of the ground under her (metres), her distance along the view

float bayer2(vec2 a) {
	a = floor(a);
	return fract(dot(a, vec2(0.5, a.y * 0.75)));
}

float bayer4(vec2 a) {
	return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

// Only what can hide her thins out: never the planks she walks on, and what is no higher than a rail only in front of
// her. high: height of the fragment in the world.
bool may_hide(vec4 clip, float high) {
	float over = high - clear_foot.x;
	return over > 1.6 || (over > 0.45 && clip.w < clear_foot.y);
}

// clip: the place of the fragment in the picture of the game (clear_vp * world position)
bool thins_out(vec4 clip, vec2 pixel) {
	if (hero_clear.w <= 0.0 || clip.w <= 0.0) {
		return false;
	}
	vec2 d = (clip.xy / clip.w - hero_clear.xy) * vec2(clear_aspect, 1.0);
	float k = (1.0 - smoothstep(0.45 * hero_clear.z, hero_clear.z, length(d))) * hero_clear.w;
	return bayer4(pixel) < k;
}
