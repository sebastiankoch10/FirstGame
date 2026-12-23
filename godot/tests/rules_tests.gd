extends RefCounted
## Tests of the counters the measurement of the five rules reads (K81 package 7, Teil 3; tests/tools/godot/rules.py,
## option events_log): a shake is counted also when the setting shakes nothing (the measurement runs with shake:0),
## a sound also when the game is muted, but only a cue that has a sound; the probe "others" knows her events from the
## others'. The measurement itself needs a window.

var T

func run_all(runner) -> void:
	T = runner
	test_kicks()
	test_calls()
	test_own()
	test_calm()

func test_kicks() -> void:
	var rig := CameraRig.new()
	Settings.reset()
	Settings.set_from("shake:0")
	rig.add_trauma(0.3)
	rig.add_trauma(0.2)
	T.check("rules: a shake asked for is counted also when the setting shakes nothing", rig.kicks == 2 and rig.trauma == 0.0,
		"%d %s" % [rig.kicks, rig.trauma])
	rig.free()
	Settings.reset()

func test_calls() -> void:
	var s := Sfx.new()
	s.slots = {"hit": [AudioStreamWAV.new()], "none": []}
	s.muted = true
	s.play("hit")
	s.play("none")
	s.play("missing")
	T.check("rules: a sound is counted also when muted, a cue without a sound is not", s.calls == 1, str(s.calls))
	s.free()

func test_own() -> void:
	var hers := ["ab_burst", "ab_cast", "rx_ignite", "heavy_hit", "heavy_swing", "ar_bolt_hit", "wel_blast", "sword_circle", "enemy_swept", "circle_hit"]
	var theirs := ["enemy_death", "enemy_swing", "foe_slam", "elite_land", "boss_strike", "shot_hit", "hero_hit", "xp", "pickup", "level_up"]
	var ok := true
	for t in hers:
		ok = ok and Fx.own(t)
	for t in theirs:
		ok = ok and not Fx.own(t)
	T.check("rules: the probe others leaves out her weapon, her abilities and reactions, not the enemies, deaths and pickups", ok)

## Her abilities, reactions and their bodies never shake the picture (user 23.12.2026): their scripts do not ask for it.
func test_calm() -> void:
	var loud: Array = []
	for f in ["fx_abilities", "fx_bodies", "fx_shapes", "fx_kit"]:
		if FileAccess.get_file_as_string("res://scripts/fx/%s.gd" % f).contains("add_trauma"):
			loud.append(f)
	T.check("rules: no ability, passive or reaction shakes the picture", loud.is_empty(), str(loud))
