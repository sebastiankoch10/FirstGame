extends RefCounted
## Tests of the load test (K81 package 7, Teil 2; LoadTest, the scenario "horde" of tests/perf_harness.gml): the
## horde is held at its count around her without other inflow, no level-up comes, and the result reads the frame
## times right. The measurement itself needs a window: python tests/tools/godot/run.py perf.

var T

func run_all(runner) -> void:
	T = runner
	test_hold()
	test_result()

func test_hold() -> void:
	var s: Sim = T.quiet()
	s.population.on = true
	s.bosses.on = true
	var L := LoadTest.new()
	L.setup(s, 40)
	var held := true
	var near := true
	for k in 240:
		L.step(s)
		s.step({"choose": 0})
		L.step(s)
		held = held and s.horde.count == 40
	for i in s.horde.count:
		near = near and Vector2(s.horde.x[i] - s.hero.x, s.horde.y[i] - s.hero.y).length() < 1200.0
	T.check("load: the horde stays at its count around her, no inflow, no bosses, no level-up, she is protected (pf_controller_tick)",
		held and near and not s.population.on and not s.bosses.on and s.progress.choice.is_empty() and s.test_invulnerable and s.progress.level == 1,
		"%s %s %d %d" % [held, near, s.horde.count, s.progress.level])

func test_result() -> void:
	var L := LoadTest.new()
	for k in 100:
		L.dts.append(10.0 if k < 90 else 20.0)
	var r := L.result()
	var ok: bool = T.near(r["frame_ms_mean"], 11.0) and T.near(r["frame_ms_p50"], 10.0) and T.near(r["frame_ms_p95"], 20.0) \
		and T.near(r["frame_ms_max"], 20.0) and T.near(r["within_budget"], 0.9, 0.0001) and T.near(r["fps_mean"], 90.9, 0.05)
	T.check("load: mean, median, 95th percentile, worst picture and the share within 1/60 s", ok, str(r))
