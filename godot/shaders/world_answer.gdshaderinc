// What a world shows of its change over a run and of its answer to the fight (Weltregel, Visuelles Leitbild 4.3a,
// points 4 and 5). WorldChange sets world_age, WorldAnswer the pushes and her steps, every frame. For the eye only.
#ifndef WORLD_ANSWER_INC
#define WORLD_ANSWER_INC
global uniform vec4 world_age;     // x: share of the run (0..1), y: what begins to glow in this world (0..1), z: how hard its weather blows (0..1)
global uniform vec4 world_push0;   // a push that runs outward over the ground: x, z (metres), seconds since it began, strength (0: none)
global uniform vec4 world_push1;
global uniform vec4 world_push2;
global uniform vec4 world_push3;
global uniform vec4 world_step0;   // her last two steps: x, z (metres), seconds since, strength (0: none)
global uniform vec4 world_step1;

const float PUSH_SPEED = 9.0;      // metres a second
const float PUSH_LIFE = 1.3;       // seconds a push of strength 1 runs

float push_one(vec4 q, vec2 xz) {
	if (q.w <= 0.0) {
		return 0.0;
	}
	float d = length(xz - q.xy);
	float front = q.z * PUSH_SPEED;
	float w = 0.7 + front * 0.14;
	float left = clamp(1.0 - q.z / (PUSH_LIFE * (0.45 + 0.55 * min(q.w, 1.5))), 0.0, 1.0);
	return exp(-(d - front) * (d - front) / (w * w)) * q.w * left * left;
}

// the fronts of the pushes at a point of the ground (x, z in metres): 0 nothing, about 1 a strong one passing
float push_ring(vec2 xz) {
	return push_one(world_push0, xz) + push_one(world_push1, xz) + push_one(world_push2, xz) + push_one(world_push3, xz);
}

vec2 push_one_way(vec4 q, vec2 xz) {
	vec2 d = xz - q.xy;
	return d / max(length(d), 0.2) * push_one(q, xz);
}

// and the way they push there (away from where they began), as long as their front passes
vec2 push_way(vec2 xz) {
	return push_one_way(world_push0, xz) + push_one_way(world_push1, xz) + push_one_way(world_push2, xz) + push_one_way(world_push3, xz);
}

float step_one(vec4 q, vec2 xz) {
	if (q.w <= 0.0) {
		return 0.0;
	}
	float d = length(xz - q.xy);
	float front = 0.12 + q.z * 1.5;
	float left = clamp(1.0 - q.z / 1.1, 0.0, 1.0);
	return (exp(-(d - front) * (d - front) / 0.035) * 0.7 + exp(-d * d / 0.10) * left) * q.w * left;
}

// a small ring and a soft spot where she just stepped
float step_ring(vec2 xz) {
	return step_one(world_step0, xz) + step_one(world_step1, xz);
}
#endif
