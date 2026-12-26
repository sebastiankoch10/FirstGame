extends SceneTree
## Measurements for the balancing of the abilities (tests/tools/godot/balance.py starts it, several at once):
##   Godot_v4.8-stable_win64_console.exe --headless --path godot -s res://tests/bench.gd -- mode=bench jobs=101:1,101:9
##
## mode=bench  One ability alone on a rank against the horde of its minute and a target that never dies (the scene of
##             the GameMaker bench of 16.12.2026: forest, level 1, real inflow without elites, bosses and pickups; she
##             walks a fixed circle and her weapon strikes as always). jobs=id:rank,... ; id 0 is the weapon alone,
##             id -1 the weapon alone on the target (she stands before it, no horde); id+id+id:rank is a whole build.
##             Options: warm=12 span=45 seed=3 roll=0 (seconds between two rolls; the abilities of the roll get 2.5 by
##             themselves) talents=1 klass=samurai minute=4 hlevel=12 (another point of the run than the rank's own)
##             scale=0.5 (all damage of abilities times this: finding the level) boss (the target counts as a boss)
##             bot: the bot plays instead of the circle, no target, she can fall (counted, she stands up again):
##             how hard the horde presses ("reach": share of the fallen enemies that came up to her, "falls").
##             pot: nobody of the horde dies (a thousand times the life) and her weapon rests, so the size of a hit
##             is read whole ("hit": the share of a warrior's life that the hits take which deal half the damage).
## mode=heal   What an ability that protects her heals (user 26.12.2026: each of them, half as much as the pure heals): the
##             bot plays with three attacking abilities of the same rank, the attacks land, her life is kept between a
##             quarter and nine tenths so a heal always finds room. jobs=id:rank,... ; boss=behemoth fights that boss
##             (it does not die) instead of the horde of the rank's minute. Line HEAL {json}: life a second, how many
##             deeds, what the blows took from her a second.
## mode=run    The bot plays a whole run; a line every five minutes says how much of the horde still reaches her, what
##             her weapon and her abilities dealt, what healed her and how long the elites stood. Options: level=0
##             seed=2 min=30 talents=1 weapon (abilities off).
## mode=boss   The bot fights one boss: jobs=key:stage:level:build,... ; hurt: the attacks land and are counted (hits, life
##             taken, deaths, by source), so two versions of a fight can be compared.
## Every result is one line "BENCH {json}" or "RUN {json}".

# rank -> [minute of the run, her level]: where the bot's runs of the Godot version have these ranks (rank 1 in the
# first minutes, rank 5 around minute 9, rank 9 from minute 12 to the end; 5 and 6 lie on both sides of the big step)
const POINTS := {1: [2.0, 6], 2: [4.0, 14], 5: [9.0, 30], 6: [10.0, 33], 9: [20.0, 55]}
const CIRCLE_R := 150.0
const DUMMY_HP := 1.0e9

func _init() -> void:
	var opt := {}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = String(a).split("=")
		opt[kv[0]] = kv[1] if kv.size() > 1 else ""
	if String(opt.get("mode", "bench")) == "run":
		whole_run(opt)
	elif String(opt.get("mode", "bench")) == "heal":
		for job in String(opt.get("jobs", "752:5")).split(","):
			var p: PackedStringArray = String(job).split(":")
			heal_worth(int(p[0]), int(p[1]), opt)
	elif String(opt.get("mode", "bench")) == "boss":
		for job in String(opt.get("jobs", "behemoth:1:0:3")).split(","):
			var p: PackedStringArray = String(job).split(":")
			boss_fight(p[0], int(p[1]), int(p[2]), int(p[3]), opt)
	else:
		for job in String(opt.get("jobs", "0:1")).split(","):
			var p: PackedStringArray = String(job).split(":")
			var parts: Array = Array(String(p[0]).split("+")).map(func(v): return int(v))
			bench(int(parts[0]), int(p[1]) if p.size() > 1 else 1, opt, parts if parts.size() > 1 else [])
	quit()

# ---------------------------------------------------------------- one ability alone

func point(rank: int) -> Array:
	if POINTS.has(rank):
		return POINTS[rank]
	var m := lerpf(2.0, 20.0, (rank - 1) / 8.0)
	return [m, int(roundf(lerpf(6.0, 55.0, (rank - 1) / 8.0)))]

## The life of a warrior at this minute in the level: the measure of a hit.
static func warrior_life(s: Sim) -> float:
	return float(Horde.BASE[Horde.K_WARRIOR][0]) * s.hp_mult

func bench(id: int, rank: int, opt: Dictionary, build: Array = []) -> void:
	var warm := float(opt.get("warm", "12"))
	var span := float(opt.get("span", "45"))
	var roll_every := float(opt.get("roll", "0"))
	if id > 0 and AbilityData.form_key(id) == "schritt" and roll_every <= 0.0:
		roll_every = 2.5
	var pt := point(rank)
	if opt.has("minute"):
		pt = [float(opt["minute"]), int(opt.get("hlevel", str(pt[1])))]
	var s := Sim.new(int(opt.get("level", "0")), int(opt.get("seed", "3")))
	s.test_no_death = true
	s.bosses.on = false
	s.foe_packs.on = false
	for k in s.pickups.last:
		s.pickups.last[k] = 1.0e12
	if opt.has("klass"):
		s.set_class(String(opt["klass"]))
	s.time = float(pt[0]) * 60.0
	s.set_multipliers()
	s.progress.level = int(pt[1])
	s.progress.xp_needed = float(Progress.cost(s.progress.level))
	s.hero.apply_level(s.progress.level)
	var tp := int(opt.get("talents", "1"))
	if tp > 0:
		s.talents.preset(s, tp)
	if opt.has("node"):                  # one node of the net alone, for measuring its worth
		s.talents.learned[String(opt["node"])] = true
		s.talents.rebuild(s)
	s.progress.next_level_time = 1.0e12
	s.hero.hp = s.hero.max_hp * 0.7
	Form.bench_scale = float(opt.get("scale", "1"))
	var ids: Array = build if not build.is_empty() else ([id] if id > 0 else [])
	for b in ids:
		s.abilities.give(s, int(b), rank)
		if AbilityData.form_key(int(b)) == "schritt" and roll_every <= 0.0:
			roll_every = 2.5
	var single := id == -1
	if single:
		s.population.on = false
	s.take_events()
	var cx: float = s.hero.x
	var cy: float = s.hero.y
	s.hero.x = cx + CIRCLE_R
	var H := s.horde
	var dummy := 0
	var d_at := Vector2(cx + CIRCLE_R + 34.0, cy) if single else Vector2(cx, cy)
	var wl := warrior_life(s)
	var pot := opt.has("pot")
	if pot:
		s.level_hp *= 1000.0
		s.set_multipliers()
		s.heavy.enabled = false
		s.arcane.enabled = false
	var boss_target := opt.has("boss")
	var losses := PackedFloat32Array()   # pot: what single enemies lost in one step
	var hp_before := {}
	var around_sum := 0
	var t_end := s.time + warm + span
	var t_from := s.time + warm
	var measuring := false
	var base := {}
	var base_kills := 0
	var base_casts := 0
	var elite := 0.0
	var big_n := 0
	var big_sum := 0.0
	var big_max := 0.0
	var taken := 0.0
	var prev_hp := s.hero.hp
	var near_sum := 0
	var slowed_sum := 0
	var held_sum := 0
	var samples := 0
	var radius_err := 0.0
	var next_roll := s.time + 1.0
	var topups := 0
	var guard := 0
	var botmode := opt.has("bot")
	var bot: Bot = Bot.new() if botmode else null
	var reached := {}
	var base_falls := 0
	while s.time < t_end and guard < 60 * 400:
		guard += 1
		var di := H.index_of(dummy) if dummy > 0 else -1
		if botmode:
			di = -1
		elif di < 0:                      # the target that never dies stands in the middle of her circle
			di = H.spawn_kind(s, d_at.x, d_at.y, Horde.K_GUARD)
			dummy = H.ids[di]
			H.max_hp[di] = DUMMY_HP
			if boss_target:
				H.flags[di] = Horde.F_BOSS | Horde.F_DUMMY
		if di >= 0:
			H.hp[di] = DUMMY_HP
			H.x[di] = d_at.x
			H.y[di] = d_at.y
			H.vx[di] = 0.0
			H.vy[di] = 0.0
			H.attack_time[di] = -1.0
		var inp := {}
		if botmode:
			inp = bot.input(s)
		elif not single:
			var ang := atan2(s.hero.y - cy, s.hero.x - cx) + 0.35
			var gx := cx + cos(ang) * CIRCLE_R - s.hero.x
			var gy := cy + sin(ang) * CIRCLE_R - s.hero.y
			var gl := maxf(0.001, sqrt(gx * gx + gy * gy))
			inp = {"mx": gx / gl, "my": gy / gl}
			if roll_every > 0.0 and s.time >= next_roll:
				inp["dodge"] = true
				next_roll = s.time + roll_every
		if pot and measuring:
			hp_before.clear()
			for i in H.count:
				if H.ids[i] != dummy:
					hp_before[H.ids[i]] = H.hp[i]
		s.step(inp)
		s.events.clear()
		if pot and measuring:
			for i in H.count:
				var was: float = hp_before.get(H.ids[i], -1.0)
				if was > 0.0 and H.hp[i] < was - 0.5:
					losses.append(was - H.hp[i])
		if not measuring and s.time >= t_from:
			measuring = true
			base = _snapshot(s)
			base_kills = s.kills
			base_falls = s.test_deaths
			var fb: Form = s.abilities.find(id) if id > 0 else null
			base_casts = 0 if fb == null else fb.casts
			prev_hp = s.hero.hp
		di = H.index_of(dummy)
		if di >= 0 and measuring:
			var lost: float = DUMMY_HP - H.hp[di]
			if lost > 0.0:
				elite += lost
				if lost >= wl * 0.03:
					big_n += 1
					big_sum += lost
					big_max = maxf(big_max, lost)
		var hero := s.hero
		if measuring and hero.hp < prev_hp:
			taken += prev_hp - hero.hp
		if botmode:
			pass
		elif hero.hp < hero.max_hp * 0.4:   # she never falls, and a heal always finds room
			hero.hp = hero.max_hp * 0.7
			topups += 1
		elif hero.hp > hero.max_hp * 0.7:
			hero.hp = hero.max_hp * 0.7
		prev_hp = hero.hp
		if measuring and s.tick % 6 == 0:
			var near := 0
			var slowed := 0
			var held := 0
			for i in H.count:
				if H.ids[i] == dummy or H.hp[i] <= 0.0:
					continue
				var dx: float = H.x[i] - hero.x
				var dy: float = H.y[i] - hero.y
				var d2 := dx * dx + dy * dy
				if d2 < 60.0 * 60.0:
					near += 1
					if d2 < 48.0 * 48.0 and not reached.has(H.ids[i]):
						reached[H.ids[i]] = true
				if d2 < 420.0 * 420.0:
					around_sum += 1
					if H.hit_stun[i] > 0.2 or H.frozen[i] > 0.0:
						held += 1
					elif H.slow_time[i] > 0.0 or H.shock_time[i] > 0.0:
						slowed += 1
			near_sum += near
			slowed_sum += slowed
			held_sum += held
			samples += 1
			radius_err += absf(sqrt((hero.x - cx) * (hero.x - cx) + (hero.y - cy) * (hero.y - cy)) - CIRCLE_R)
	var now := _snapshot(s)
	var n := maxf(1.0, samples)
	var own := {"damage": 0.0, "healing": 0.0, "blocked": 0.0, "hits": 0.0}
	var weapon := 0.0
	var other := 0.0
	for k in now:
		var a: Dictionary = now[k]
		var b: Dictionary = base.get(k, {"damage": 0.0, "healing": 0.0, "blocked": 0.0, "hits": 0.0})
		if k == RunStats.WEAPON:
			weapon += a["damage"] - b["damage"]
		elif k == id:
			for f in own:
				own[f] += a[f] - b[f]
		elif build.is_empty() or k <= 0:
			other += a["damage"] - b["damage"]
	var hit_half := 0.0                   # the hit size at which half of the damage is dealt
	if losses.size() > 0:
		losses.sort()
		var total := 0.0
		for v in losses:
			total += v
		var run := 0.0
		for v in losses:
			run += v
			if run >= total * 0.5:
				hit_half = v
				break
	var all_own := 0.0
	for k in now:
		if k > 0:
			all_own += now[k]["damage"] - (base.get(k, {"damage": 0.0}) as Dictionary)["damage"]
	if not build.is_empty():
		own["damage"] = all_own
	var f0: Form = s.abilities.find(id) if id > 0 else null
	var mine: float = own["damage"] if id > 0 else weapon
	var casts: int = 0 if f0 == null else f0.casts - base_casts
	var out := {
		"id": id, "rank": rank, "title": "Waffe" if id <= 0 else AbilityData.title(id), "form": "" if id <= 0 else AbilityData.form_key(id),
		"el": -1 if id <= 0 else AbilityData.element_of(id), "active": id > 0 and AbilityData.is_active(id), "minute": pt[0], "level": pt[1],
		"warrior": wl, "horde": maxf(0.0, mine - elite) / span, "elite": elite / span, "weapon": weapon / span, "other": other / span,
		"kills": (s.kills - base_kills) * 60.0 / span, "heal": own["healing"] / span, "blocked": own["blocked"] / span,
		"hits": own["hits"] / span, "casts": casts, "per_cast": own["hits"] / maxf(1.0, casts), "pot": pot,
		"own_hit": own["damage"] / maxf(1.0, own["hits"]) / wl, "hit_half": hit_half / wl, "around": around_sum / n, "build": build,
		"scale": Form.bench_scale, "boss": boss_target, "taken": taken * 60.0 / span, "near": near_sum / n,
		"slowed": slowed_sum / n, "held": held_sum / n, "hit": 0.0 if big_n == 0 else big_sum / big_n / wl, "hit_max": big_max / wl,
		"off_circle": radius_err / n, "topups": topups, "falls": (s.test_deaths - base_falls) * 60.0 / span, "bot": botmode,
		"reach": float(reached.size()) / maxf(1.0, s.kills - base_kills), "max_hp": s.hero.max_hp,
	}
	print("BENCH " + JSON.stringify(out))
	Form.bench_scale = 1.0

func _snapshot(s: Sim) -> Dictionary:
	var out := {}
	for k in s.stats.by:
		out[k] = (s.stats.by[k] as Dictionary).duplicate()
	return out

# ---------------------------------------------------------------- what protects her heals

func heal_worth(id: int, rank: int, opt: Dictionary) -> void:
	var s := Sim.new(int(opt.get("level", "0")), int(opt.get("seed", "3")))
	s.test_no_death = true
	var fight := String(opt.get("boss", ""))
	var pt := point(rank)
	s.time = float(pt[0]) * 60.0
	s.set_multipliers()
	s.progress.level = int(pt[1])
	s.hero.apply_level(s.progress.level)
	s.talents.preset(s, 1)
	s.progress.next_level_time = 1.0e12
	s.progress.xp_needed = 1.0e12
	var bid := 0
	if fight != "":
		s.population.on = false
		s.foe_packs.on = false
		bid = int(s.bosses.start_test(s, fight, clampi(roundi(float(pt[0]) / 10.0) + 1, 1, 3))["hid"])
	s.bosses.on = fight != ""
	for a in [101, 103, 113]:
		s.abilities.give(s, a, rank)
	s.abilities.give(s, id, rank)
	s.take_events()
	var bot := Bot.new()
	var H := s.horde
	var hero := s.hero
	hero.hp = hero.max_hp * 0.6
	var warm := float(opt.get("warm", "8"))
	var span := float(opt.get("span", "50"))
	var from := s.time + warm
	var base := 0.0
	var base_rx := 0.0
	var deeds := 0
	var lit := 0
	var taken := 0.0
	var on := false
	while s.time < from + span:
		var hp := hero.hp
		s.step(bot.input(s))
		if not on and s.time >= from:
			on = true
			base = float((s.stats.by.get(id, {}) as Dictionary).get("healing", 0.0))
			base_rx = float((s.stats.by.get(RunStats.REACTION, {}) as Dictionary).get("healing", 0.0))
		for e in s.take_events():
			if on and e["t"] == "rx_fire" and e["key"] == "0_5":
				lit += 1
			if on and e["t"] == "ab_heal" and int(e.get("id", 0)) == id:
				deeds += 1
		if on and hero.hp < hp:
			taken += hp - hero.hp
		if bid > 0:
			var b := H.index_of(bid)
			if b >= 0:
				H.max_hp[b] = DUMMY_HP
				H.hp[b] = DUMMY_HP
		if hero.hp > hero.max_hp * 0.9:
			hero.hp = hero.max_hp * 0.6
		elif hero.hp < hero.max_hp * 0.25:
			hero.hp = hero.max_hp * 0.6
	var all := 0.0
	for k in s.stats.by:
		all += float((s.stats.by[k] as Dictionary).get("damage", 0.0))
	print("HEAL " + JSON.stringify({"dealt": float((s.stats.by.get(id, {}) as Dictionary).get("damage", 0.0)) / maxf(1.0, all), "id": id, "rank": rank, "boss": fight, "seed": s.run_seed, "title": AbilityData.title(id),
		"heal": (float((s.stats.by.get(id, {}) as Dictionary).get("healing", 0.0)) - base) / span, "deeds": deeds / span,
		"reaction": (float((s.stats.by.get(RunStats.REACTION, {}) as Dictionary).get("healing", 0.0)) - base_rx) / span, "lit": lit / span,
		"taken": taken / span, "max_hp": hero.max_hp, "unit": float(AbilityData.passive(id, rank, hero.power).get("mend", 1.0))}))

# ---------------------------------------------------------------- one boss fight

## A boss of the test room fought by the bot (user 22.12.2026: a fight lasts 2 to 3 minutes): jobs=key:stage:level:build,
## build 0 the fixed test build, else random builds of cards and runes with that seed.
## life=x times the life of the boss (finding the factor), hard=x the difficulty. Line BOSS {json}.
func boss_fight(key: String, stage: int, level: int, build: int, opt: Dictionary) -> void:
	var s := Sim.new(level, maxi(1, build) * 7 + 1)
	s.test_no_death = true
	s.test_invulnerable = not opt.has("hurt")         # hurt: the attacks land and are counted (how hard the fight is)
	s.bosses.difficulty = float(opt.get("hard", "1"))
	var b := s.bosses.start_test(s, key, stage)
	s.bosses.test_equip(s, -1.0, build > 0)
	s.talents.preset(s, int(opt.get("talents", str(stage))))
	s.hero.hp = s.hero.max_hp
	s.progress.next_level_time = 1.0e12
	s.progress.xp_needed = 1.0e12
	var H := s.horde
	var i := H.index_of(b["hid"])
	var life: float = H.max_hp[i] * float(opt.get("life", "1"))
	H.max_hp[i] = life
	H.hp[i] = life
	H.hp_trail[i] = life
	var bot := Bot.new()
	var t0 := s.time
	var seen := s.time
	var left := 1.0
	var hits := 0
	var taken := 0.0                      # in lives of hers
	var by_src := {}
	var steps := 0
	while s.time < t0 + 600.0 and steps < 60 * 900:
		steps += 1
		s.step(bot.input(s))
		for e in s.take_events():
			if e["t"] == "hero_hit":
				hits += 1
				taken += float(e["share"])
				by_src[s.last_hurt] = snappedf(float(by_src.get(s.last_hurt, 0.0)) + float(e["share"]), 0.001)
		i = H.index_of(b["hid"])
		if b["dying"] or i < 0:
			left = 0.0
			break
		left = H.hp[i] / life
	var by := {}
	for k in s.stats.by:
		by[str(k)] = int(s.stats.by[k]["damage"])
	var total := 0.0
	for k in s.stats.by:
		total += float(s.stats.by[k]["damage"])
	var ab := []
	for f in s.abilities.active + s.abilities.passive:
		ab.append("%d:%d" % [f.id, f.rank])
	print("BOSS " + JSON.stringify({"key": key, "stage": stage, "level": level, "build": build, "seconds": s.time - t0, "left": left,
		"life": life, "weapon": float(by.get("0", 0)) / maxf(1.0, total), "dps": total / maxf(1.0, s.time - t0), "abilities": ab, "by": by,
		"hits": hits, "taken": taken, "deaths": s.test_deaths, "by_src": by_src}))

# ---------------------------------------------------------------- a whole run of the bot

const ACT_TALENTS := -1           # talents=-1: the talent points of the act of the level

## What she brings into a later level: a full set of the item level of the level before (act 1 magic, later rare).
func bring_gear(s: Sim) -> void:
	var ilvl := 1 + s.level_index * Gear.ILVL_PER_LEVEL
	for slot in Gear.SLOTS:
		s.gear.worn[slot] = s.gear.generate(slot, 1 if s.level_index < 3 else 2, ilvl)
	s.gear.rebuild(s)

func whole_run(opt: Dictionary) -> void:
	var minutes := float(opt.get("min", "30"))
	var s := Sim.new(int(opt.get("level", "0")), int(opt.get("seed", "2")))
	s.test_no_death = true
	if opt.has("klass"):
		s.set_class(String(opt["klass"]))
	if opt.has("hp"):                  # another starting life of the class (to weigh a number)
		s.hero.base_hp = float(opt["hp"])
		s.hero.max_hp = s.hero.base_hp
		s.hero.hp = s.hero.base_hp
	var tp := int(opt.get("talents", "1"))
	if tp == ACT_TALENTS:
		@warning_ignore("integer_division")
		tp = s.level_index / 3 + 1
	if tp > 0:
		s.talents.preset(s, tp)
	if int(opt.get("gear", "0")) > 0 and s.level_index > 0:
		bring_gear(s)
	if opt.has("weapon"):
		s.abilities.enabled = false
	var bot := Bot.new()
	var H := s.horde
	var reached := {}
	var born := {}
	var lives: Array = []
	var w := {"kills": 0, "hits": 0, "deaths": 0, "reached": 0, "healed": 0.0}
	var src0 := {"weapon": 0.0, "ability": 0.0, "reaction": 0.0, "discharge": 0.0, "heal": 0.0}
	var taken := 0.0
	var near_sum := 0
	var screen_sum := 0
	var samples := 0
	var prev_hp := s.hero.hp
	var next_report := 300.0
	var fight := {}                    # the running fight in a boss place: a line HALL when it is won
	while not s.over and (s.time < minutes * 60.0 or minutes >= 30.0) and s.tick < 60 * 60 * 60:
		s.step(bot.input(s))
		s.events.clear()
		if s.course.phase == "fight" and fight.is_empty():
			fight = {"tick": s.tick, "deaths": s.test_deaths, "hurt": 0.0}
		elif s.course.phase in ["won", "done"] and not fight.is_empty():
			print("HALL " + JSON.stringify({"level_i": s.level_index, "seed": s.run_seed, "minute": int(roundf(s.clock() / 60.0)), "boss": s.course.boss_key,
				"seconds": (s.tick - int(fight["tick"])) / 60.0, "deaths": s.test_deaths - int(fight["deaths"]), "taken": float(fight["hurt"]), "hero_level": s.progress.level}))
			fight = {}
		if s.hero.hp < prev_hp:
			taken += prev_hp - s.hero.hp
			if not fight.is_empty():
				fight["hurt"] += prev_hp - s.hero.hp
		prev_hp = s.hero.hp
		if s.tick % 6 == 0:
			var hx: float = s.hero.x
			var hy: float = s.hero.y
			var near := 0
			var screen := 0
			for i in H.count:
				if H.flags[i] & Horde.F_BOSS:
					continue
				var dx: float = H.x[i] - hx
				var dy: float = H.y[i] - hy
				var d2 := dx * dx + dy * dy
				if d2 < 330.0 * 330.0:
					screen += 1
					if d2 < 60.0 * 60.0:
						near += 1
						if d2 < 48.0 * 48.0 and not reached.has(H.ids[i]):
							reached[H.ids[i]] = true
			near_sum += near
			screen_sum += screen
			samples += 1
			for eid in H.elites:
				if not born.has(eid):
					born[eid] = s.time
			for eid in born.keys():
				if not H.elites.has(eid):
					lives.append(s.time - float(born[eid]))
					born.erase(eid)
		if s.time >= next_report or s.over:
			var src := {"weapon": 0.0, "ability": 0.0, "reaction": 0.0, "discharge": 0.0, "heal": 0.0}
			for k in s.stats.by:
				var d: float = s.stats.by[k]["damage"]
				src["heal"] += s.stats.by[k]["healing"]
				if k == RunStats.WEAPON:
					src["weapon"] += d
				elif k == RunStats.REACTION:
					src["reaction"] += d
				elif k == RunStats.DISCHARGE:
					src["discharge"] += d
				elif k > 0:
					src["ability"] += d
			var kills: int = s.kills - int(w["kills"])
			var rc: int = reached.size() - int(w["reached"])
			var n := maxf(1.0, samples)
			var parts: Array = []
			var ranks := 0
			var stones := 0
			var holes := 0
			for f: Form in s.abilities.active + s.abilities.passive:
				parts.append("%s %d%s" % [f.title(), f.rank, "" if f.runes.is_empty() else " (" + "+".join(f.runes) + ")"])
				ranks += f.rank
				stones += f.runes.size()
				holes += Runes.sockets(f.rank)
			var life_mean := 0.0
			for v in lives:
				life_mean += float(v)
			var out := {
				"level_i": s.level_index, "seed": s.run_seed, "minute": int(roundf(s.time / 60.0)), "hero_level": s.progress.level, "kills": kills,
				"reach": float(rc) / maxf(1.0, kills), "hits": s.hits_taken - int(w["hits"]), "deaths": s.test_deaths - int(w["deaths"]), "taken": taken,
				"healed": s.healed - float(w["healed"]), "ab_heal": src["heal"] - src0["heal"], "near": near_sum / n, "screen": screen_sum / n,
				"weapon": src["weapon"] - src0["weapon"], "ability": src["ability"] - src0["ability"], "reaction": src["reaction"] - src0["reaction"],
				"discharge": src["discharge"] - src0["discharge"], "elites": lives.size(), "elite_life": 0.0 if lives.is_empty() else life_mean / lives.size(),
				"max_hp": s.hero.max_hp, "build": ", ".join(parts), "ranks": ranks, "runes": stones, "sockets": holes,
			}
			print("RUN " + JSON.stringify(out))
			w = {"kills": s.kills, "hits": s.hits_taken, "deaths": s.test_deaths, "reached": reached.size(), "healed": s.healed}
			src0 = src
			taken = 0.0
			near_sum = 0
			screen_sum = 0
			samples = 0
			lives = []
			next_report += 300.0
