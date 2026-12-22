extends SceneTree
## Lists what happens in the self-playing run (options after "--"): step, event, place relative to the hero in world
## units. Used to find the moments worth a picture; the same options as the game start the run there.
##   Godot --headless --path godot -s res://tests/demo_events.gd -- seed=1 time=300 level=10 build=all rank=6 steps=1200
##   only=ab_burst,heavy_swing names the events to list (default: the big moments)

const BIG := ["ab_burst", "ab_chain", "ab_nova", "ab_spark", "ab_perch", "ab_shield_break", "heavy_swing", "elite_land", "foe_slam", "hz_on", "shots_wave", "level_up", "life_lost", "pickup"]

func _init() -> void:
	var opt := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		opt[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var s := Sim.new(Campaign.clamp_index(int(opt.get("campaign", str(Campaign.DEFAULT + 1))) - 1), int(opt.get("seed", "1")))
	s.test_no_death = true
	s.time = float(opt.get("time", "0"))
	var level := int(opt.get("level", "1"))
	if level > 1:
		s.progress.level = level
		s.hero.apply_level(level)
	s.abilities.start_with(s, opt.get("build", "101"), int(opt.get("rank", "1")))
	var only: Array = Array(String(opt["only"]).split(",")) if opt.has("only") else BIG
	var bot := Bot.new()
	for i in int(opt.get("steps", "1200")):
		s.step(bot.input(s))
		for e in s.take_events():
			if e["t"] in only:
				var ex: float = e.get("x", s.hero.x)
				var ey: float = e.get("y", s.hero.y)
				print("%d %s dx=%d dy=%d %s count=%d%s" % [s.tick, e["t"], int(ex - s.hero.x), int(ey - s.hero.y),
					("dry" if s.map.is_dry(ex, ey) else "wet"), s.horde.count, (" len=%d" % e["points"].size()) if e.has("points") else ""])
	print("kills=%d hp=%d level=%d" % [s.kills, int(s.hero.hp), s.progress.level])
	quit(0)
