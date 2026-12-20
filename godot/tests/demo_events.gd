extends SceneTree
## Lists what happens in the self-playing run (seed and count as arguments after "--"): step, event, place relative to
## the hero in world units. Used to find the moments worth a picture.
##   Godot --headless --path godot -s res://tests/demo_events.gd -- seed=1 enemies=30 steps=1200

func _init() -> void:
	var opt := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		opt[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var s := Sim.new("res://assets/world/schrein/stage.json", int(opt.get("seed", "1")))
	s.horde.target_count = int(opt.get("enemies", "30"))
	for i in int(opt.get("steps", "1200")):
		s.step(Demo.input(s))
		for e in s.take_events():
			if e["t"] in ["fireball_explode", "heavy_swing"]:
				print("%d %s dx=%d dy=%d %s count=%d" % [s.tick, e["t"], int(e["x"] - s.hero.x), int(e["y"] - s.hero.y),
					("dry" if e.get("dry", s.map.is_dry(e["x"], e["y"])) else "wet"), s.horde.count])
	print("kills=%d hp=%d" % [s.kills, int(s.hero.hp)])
	quit(0)
