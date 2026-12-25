class_name LoadTest
extends RefCounted
## The load test (K81 package 7, Teil 2; the scenario "horde" of tests/perf_harness.gml in the GameMaker version):
## the horde is held at exactly `target` enemies on a ring around her (each kill is replaced in the same step, no other
## inflow, no bosses), level-ups wait and she cannot be hurt. After a warm-up of WARM pictures the next MEASURE are
## measured without a cap on the picture rate (no V-Sync, no frame limit; frame times by the clock, the delta of the
## engine is smoothed): frame time mean, median, 95th and 99th
## percentile and worst, pictures per second, the work of the processing and physics steps, draw calls, and the mean
## of enemies, shots and particles. The result is one line `PERF_RESULT {json}`, then the game quits.
## With a boss (boss=KEY beside load=0) there is no horde: the pictures of BOSS_SECONDS of its fight are measured.
## Started with the option load=N (main.gd); python tests/tools/godot/run.py perf runs the scenarios and judges them.

const WARM := 120
const MEASURE := 600
const BOSS_SECONDS := 40.0
const BUDGET_MS := 1000.0 / 60.0   # the goal of the Godot version: 60 pictures per second with 150 enemies

var target := 150
var frames := 0
var dts := PackedFloat64Array()
var acc := {"enemies": 0.0, "shots": 0.0, "particles": 0.0, "draws": 0.0, "process_ms": 0.0, "physics_ms": 0.0, "off_target": 0}
var steps := 0
var last_us := 0             # the clock at the last picture: frame times from it, not from the smoothed delta of the engine
var done := false
var boss := false            # a boss fight instead of the horde

func setup(sim, n: int) -> void:
	boss = not sim.bosses.list.is_empty()
	target = 0 if boss else clampi(n, 1, 600)
	sim.population.on = false
	sim.bosses.on = boss
	sim.places.on = false
	sim.test_invulnerable = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0

## Every step of the run, before it: no level-up, and the horde refilled to its count on a ring of 260 to 500 around
## her (pf_controller_tick: a = k * 37 + step degrees, d = 260 + (k mod 5) * 60), only on open ground.
func step(sim) -> void:
	steps += 1
	sim.progress.xp = 0.0
	if boss:
		return
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var k := H.count
	var tries := 0
	while H.count < target and tries < target * 4:
		var a := deg_to_rad(float(k * 37 + steps + tries * 11))
		var d := 260.0 + float((k + tries) % 5) * 60.0
		var px := hero.x + cos(a) * d
		var py := hero.y + sin(a) * d
		tries += 1
		if Form.open(sim, px, py, 18.0):
			H.spawn(sim, px, py)
			k += 1

## Every picture: measured from WARM on for MEASURE pictures; then the result. True when the run is over.
func frame(sim, dt: float) -> bool:
	if done:
		return true
	frames += 1
	var now := Time.get_ticks_usec()
	var ms := (now - last_us) / 1000.0 if last_us > 0 else dt * 1000.0
	last_us = now
	if frames <= WARM:
		return false
	dts.append(ms)
	acc["enemies"] += sim.horde.count
	acc["shots"] += sim.shots.n
	acc["particles"] += sim.progress.n
	acc["draws"] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	acc["process_ms"] += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	acc["physics_ms"] += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	if not boss and sim.horde.count != target:
		acc["off_target"] += 1
	if dts.size() >= MEASURE and (not boss or steps >= int(BOSS_SECONDS / U.DT)):
		done = true
		print("PERF_RESULT " + JSON.stringify(result()))
	return done

func result() -> Dictionary:
	var s := dts.duplicate()
	s.sort()
	var n := maxi(1, s.size())
	var sum := 0.0
	for v in s:
		sum += v
	var mean := sum / n
	var within := 0
	for v in s:
		if v <= BUDGET_MS:
			within += 1
	return {"enemies_target": target, "frames": s.size(), "frame_ms_mean": snappedf(mean, 0.01),
		"frame_ms_p50": snappedf(_pct(s, 0.5), 0.01), "frame_ms_p95": snappedf(_pct(s, 0.95), 0.01),
		"frame_ms_p99": snappedf(_pct(s, 0.99), 0.01), "frame_ms_max": snappedf(s[s.size() - 1] if s.size() > 0 else 0.0, 0.01),
		"fps_mean": snappedf(1000.0 / maxf(mean, 0.001), 0.1), "within_budget": snappedf(float(within) / n, 0.001),
		"enemies": snappedf(acc["enemies"] / n, 0.1), "shots": snappedf(acc["shots"] / n, 0.1),
		"particles": snappedf(acc["particles"] / n, 0.1), "draw_calls": snappedf(acc["draws"] / n, 0.1),
		"process_ms": snappedf(acc["process_ms"] / n, 0.01), "physics_ms": snappedf(acc["physics_ms"] / n, 0.01),
		"frames_off_target": acc["off_target"]}


static func _pct(s: PackedFloat64Array, q: float) -> float:
	if s.is_empty():
		return 0.0
	return s[clampi(int(ceil(q * s.size())) - 1, 0, s.size() - 1)]
