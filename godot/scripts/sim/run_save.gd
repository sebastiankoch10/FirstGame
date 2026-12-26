class_name RunSave
extends RefCounted
## A saved run (run_resume of the GameMaker version, K74): a run that is left (back to the title, Beenden, the window
## closed) is kept in its save game and goes on from the title with "Spiel fortsetzen"; it counts on the account once
## it ends. Saved, as there: class, level, time, seed and stage of the map, the hero level and experience, the
## abilities with their ranks and runes, the row of her hits, the reactions, the
## lives, the bosses of the schedule, the places with their goals, the arenas and wave circles, kills, the run totals,
## the damage meter, the experience of the account in this run and the share of her life. Not saved: the horde, what
## lies on the ground (also what a main boss left; its portal stands again), a fight under way (a boss or an arena starts again), the choice of a chest; an open level-up
## comes again at once. The generators of the run go on where they were, so finds do not repeat. Equipment, talents and
## the element account belong to the save game anyway (Saves). One file per heroine of a save game (Saves.run_file), written every
## 20 s while the run goes on (main.gd) and when it is left; a death, a victory, a restart and a new game remove it.
## A won level with a Zwischenlevel behind it leaves its run there ("inter", before_inter): it goes on in that place, at
## the beginning of its fight, however often she leaves it; only the lives go on counting.

const V := 2                      # 2: runs with runes; those of before cannot go on (user 26.12.2026)
const INTERVAL := 20.0            # savegame_config().save_interval
const NOTE_COL := Color8(238, 207, 133)

## The run as plain data for the file (run_resume_write).
static func capture(sim) -> Dictionary:
	if sim.inter != null and not sim.inter.saved.is_empty():
		return sim.inter.snapshot(sim)
	var P: Progress = sim.progress
	# a level-up choice that is open: the level is taken back, so the choice comes again at once after the resume
	var lv: int = P.level
	var xp: float = P.xp
	var need: float = P.xp_needed
	var nxt: float = P.next_level_time
	if not P.choice.is_empty() and P.choice_source == "levelup" and lv > 1:
		lv -= 1
		need = float(Progress.cost(lv))
		xp += need
		nxt = sim.time
	# the boss of the schedule that is fighting now comes again (its slot opens); an arena guardian too (its arena idle)
	var B: Bosses = sim.bosses
	var slot: int = B.next_slot
	for b in B.list:
		var s: int = b["slot"]
		if s >= 0 and not b.get("arena", false):
			slot = mini(slot, s)
	var A: Abilities = sim.abilities
	var act: Array = []
	for f in A.active:
		act.append(_form(f))
	var pas: Array = []
	for f in A.passive:
		pas.append(_form(f))
	var R: Reactions = sim.reactions
	var M: MapEvents = sim.mev
	var ev: Array = []
	for e in M.list:
		ev.append([e["found"], e["state"] == "done"])
	var PL: Places = sim.places
	var pois: Array = []
	for o in PL.list:
		pois.append({"kind": o["kind"], "x": o["x"], "y": o["y"], "found": o["found"], "done": o["done"], "t": o["t"]})
	var st := {}
	for src in sim.stats.by:
		st[str(src)] = (sim.stats.by[src] as Dictionary).duplicate()
	var po: Population = sim.population
	var pk: Pickups = sim.pickups
	var h: Hero = sim.hero
	# a lost life whose window is open is paid already: she goes on with her next life
	var share: float = 1.0 if sim.life_lost else clampf(h.hp / maxf(1.0, h.max_hp), 0.0, 1.0)
	return {"v": V, "stamp": Saves.stamp(), "cls": h.klass, "lvl": sim.level_index, "seconds": sim.time, "held": sim.held, "won": sim.course.slot if sim.course.phase in ["won", "away"] else -1,
		"seed": sim.run_seed, "clock": sim.course.clock, "pclock": PL.clock, "stage": sim.stage, "gen": sim.gen_on, "rng": sim.rng.state,
		"level": lv, "xp": xp, "need": need, "next": nxt, "xp_earned": P.xp_earned, "reroll": P.reroll_left, "levelups": P.levelups,
		"ab": {"rng": A.rng, "active": act, "passive": pas},
		"rx": {"seen": R.seen.duplicate(), "fired": R.fired},
		"bank": {"run": Array(sim.bank.run), "rng": sim.bank.rng}, "gear": {"seed": sim.gear.seed, "found": sim.gear.found},
		"blows": sim.blows.snapshot(), "runes": sim.runes.snapshot(sim), "lives": sim.lives, "bosses": {"slot": slot, "final": B.final_down},
		"totals": {"kills": sim.kills, "elite_kills": sim.elite_kills, "dealt": sim.damage_dealt, "weapon_dealt": sim.weapon_dealt,
			"weapon_hits": sim.weapon_hits, "healed": sim.healed, "hits_taken": sim.hits_taken, "dodges": sim.perfect_dodges, "cut": sim.shots_cut},
		"stats": st,
		"places": {"placed": PL.placed, "seeded": PL.seeded, "rng": PL.rng, "pois": pois, "goals": PL.goals.duplicate(true),
			"cols": PL.cols, "rows": PL.rows, "explored": Array(PL.explored), "bless": PL.bless_until},
		"ev": {"mini_i": M.mini_i, "arenas": M.arenas, "waves": M.waves, "list": ev},
		"pop": {"event_t": po.event_t, "event_n": po.event_n, "swarm_t": po.swarm_t, "events": po.events_fired, "swarms": po.swarms_fired},
		"pick": {"last": pk.last.duplicate(), "dropped": pk.dropped.duplicate(), "taken": pk.taken.duplicate(), "rng": pk.rng_state, "bombs": pk.bomb_hits},
		"acct": {"xp": sim.account.run_xp, "level": sim.account.run_level},
		"hp": share, "last_stand": h.last_stand_used, "story": sim.story.run_state()}

## The run as it goes into the Zwischenlevel: all of it, full of life; what it brought the account has counted.
static func before_inter(sim) -> Dictionary:
	var S := capture(sim)
	S["inter"] = true
	S["seconds"] = maxf(Sim.RUN_SECONDS, sim.time)
	S["won"] = -1
	S["hp"] = 1.0
	S["acct"] = {"xp": 0.0, "level": sim.account.level()}
	return S

static func _form(f: Form) -> Array:
	return [f.id, f.rank, f.casts, f.cooldown, f.runes.duplicate()]

## A saved run can be read: the version of this file and a class, level and time.
static func valid(S: Dictionary) -> bool:
	return int(S.get("v", 0)) == V and S.has("cls") and S.has("lvl") and S.has("seconds")

## Before the map is built (run_resume_early): the seeds that make the same map and the same gate.
static func early(sim, S: Dictionary) -> void:
	sim.course.clock = int(S.get("clock", 0))
	sim.places.clock = int(S.get("pclock", 0))

## After the save game is loaded (run_resume_apply): everything else of the saved run.
static func restore(sim, S: Dictionary) -> void:
	sim.time = float(S["seconds"])
	sim.held = float(S.get("held", 0.0))
	sim.set_multipliers()
	if S.has("rng"):
		sim.rng.state = int(S["rng"])
	var P: Progress = sim.progress
	P.level = maxi(1, int(S.get("level", 1)))
	P.xp = float(S.get("xp", 0.0))
	P.xp_needed = float(S.get("need", Progress.cost(P.level)))
	P.next_level_time = float(S.get("next", 0.0))
	P.xp_earned = float(S.get("xp_earned", 0.0))
	P.reroll_left = int(S.get("reroll", P.reroll_left))
	P.levelups = int(S.get("levelups", 0))
	sim.hero.apply_level(P.level)
	var A: Abilities = sim.abilities
	var ab: Dictionary = S.get("ab", {})
	A.rng = int(ab.get("rng", A.rng))
	A.active.clear()
	A.passive.clear()
	for row in ab.get("active", []):
		var f := _make(sim, row)
		if f != null and f.active and A.active.size() < Runes.SPELLS:
			A.active.append(f)
	for row in ab.get("passive", []):
		var f := _make(sim, row)
		if f != null and not f.active and A.passive.size() < Runes.GUARDS:
			A.passive.append(f)
	var R: Reactions = sim.reactions
	var rx: Dictionary = S.get("rx", {})
	R.seen = {}
	var seen: Dictionary = rx.get("seen", {})
	for k in seen:
		R.seen[String(k)] = int(seen[k])
	R.fired = int(rx.get("fired", 0))
	# the row of her hits and the runes; a window that was open comes again
	sim.blows.load_from(S.get("blows", {}))
	sim.runes.load_from(sim, S.get("runes", {}))
	var bk: Dictionary = S.get("bank", {})
	sim.bank.run = _floats(sim.bank.run, bk.get("run", []))
	sim.bank.rng = int(bk.get("rng", sim.bank.rng))
	var gr: Dictionary = S.get("gear", {})
	sim.gear.seed = int(gr.get("seed", sim.gear.seed))
	sim.gear.found = int(gr.get("found", sim.gear.found))
	sim.lives = clampi(int(S.get("lives", Sim.LIVES)), 1, Sim.LIVES)
	var bs: Dictionary = S.get("bosses", {})
	sim.bosses.next_slot = clampi(int(bs.get("slot", 0)), 0, Bosses.SLOTS.size())
	sim.bosses.final_down = bool(bs.get("final", false))
	if not sim.bosses.final_down:
		# saves from before 26.12.2026 counted the bosses of minutes 25 and 30 before they had appeared (hall_mini)
		sim.bosses.next_slot = mini(sim.bosses.next_slot, 5 if bool(bs.get("hall_mini", true)) else 4)
	var T: Dictionary = S.get("totals", {})
	sim.kills = int(T.get("kills", 0))
	sim.elite_kills = int(T.get("elite_kills", 0))
	sim.damage_dealt = float(T.get("dealt", 0.0))
	sim.weapon_dealt = float(T.get("weapon_dealt", 0.0))
	sim.weapon_hits = int(T.get("weapon_hits", 0))
	sim.healed = float(T.get("healed", 0.0))
	sim.hits_taken = int(T.get("hits_taken", 0))
	sim.perfect_dodges = int(T.get("dodges", 0))
	sim.shots_cut = int(T.get("cut", 0))
	sim.stats.reset()
	var st: Dictionary = S.get("stats", {})
	for k in st:
		var o: Dictionary = sim.stats.of(int(k))
		var src: Dictionary = st[k]
		o["damage"] = float(src.get("damage", 0.0))
		o["healing"] = float(src.get("healing", 0.0))
		o["blocked"] = float(src.get("blocked", 0.0))
		o["hits"] = int(src.get("hits", 0))
		o["t0"] = float(src.get("t0", 0.0))
	if sim.inter == null:                # a Zwischenlevel has nothing of the map of the level
		sim.mev.resume(S.get("ev", {}))
		sim.places.resume(sim, S.get("places", {}))
	var po: Dictionary = S.get("pop", {})
	var pop: Population = sim.population
	pop.event_t = float(po.get("event_t", pop.event_t))
	pop.event_n = int(po.get("event_n", 0))
	pop.swarm_t = float(po.get("swarm_t", pop.swarm_t))
	pop.events_fired = int(po.get("events", 0))
	pop.swarms_fired = int(po.get("swarms", 0))
	var pi: Dictionary = S.get("pick", {})
	var pck: Pickups = sim.pickups
	for key in ["last", "dropped", "taken"]:
		var into: Dictionary = pck.get(key)
		var from: Dictionary = pi.get(key, {})
		for k in into:
			if from.has(k):
				into[k] = float(from[k]) if key == "last" else int(from[k])
	pck.rng_state = int(pi.get("rng", pck.rng_state))
	pck.bomb_hits = int(pi.get("bombs", 0))
	# the end screen shows the whole run: what it brought the account so far is on it already
	var ac: Dictionary = S.get("acct", {})
	var acc: Account = sim.account
	acc.run_xp = maxf(0.0, float(ac.get("xp", 0.0)))
	acc.run_level = int(ac.get("level", acc.run_level))
	acc.run_xp0 = maxf(0.0, acc.xp - acc.run_xp)
	var h: Hero = sim.hero
	h.last_stand_used = bool(S.get("last_stand", false))
	sim.refresh_stats()
	h.hp = clampf(roundf(float(S.get("hp", 1.0)) * h.max_hp), 1.0, h.max_hp)
	h.hp_trail = h.hp
	if sim.inter == null:
		if int(S.get("won", -1)) > 0:     # she had beaten the boss and not gone on yet: beside its portal
			sim.course.back_after(sim, int(S["won"]))
		sim.emit({"t": "run_resumed", "text": "Lauf fortgesetzt: Minute %d" % int(sim.clock() / 60.0), "col": NOTE_COL})

## An ability of the file: its id, rank, casts, cooldown and runes; null for an id the book does not know.
static func _make(sim, row) -> Form:
	if not row is Array or (row as Array).size() < 2 or not AbilityData.has(int(row[0])):
		return null
	var id := int(row[0])
	var f := Abilities.make(id)
	f.rank = clampi(int(row[1]), 1, AbilityData.MAX_RANK)
	f.casts = int(row[2]) if row.size() > 2 else 0
	if row.size() > 4 and row[4] is Array:
		for r in row[4]:
			if Runes.may(f, String(r)) and Runes.empty_in(f) > 0:
				f.runes.append(String(r))
	f.ranked(sim, 0)
	if f.active and row.size() > 3:
		f.cooldown = maxf(0.0, float(row[3]))
	return f

## A packed row of the same length with the values of the file where it has them.
static func _floats(old: PackedFloat32Array, from: Array) -> PackedFloat32Array:
	var out := old.duplicate()
	for i in mini(out.size(), from.size()):
		out[i] = float(from[i])
	return out

## "Arkanistin - Verlorener Wald - Minute 12" for the title (run_resume_info).
static func info(S: Dictionary) -> String:
	if not valid(S):
		return ""
	var cls := String(S["cls"])
	var where := Campaign.clamp_index(int(S["lvl"]))
	if bool(S.get("inter", false)):
		return "%s - %s" % ["Arkanistin" if cls == "mage" else "Samurai", Campaign.inter(where).get("name", "Zwischenlevel")]
	var t := "%s - %s - Minute %d" % ["Arkanistin" if cls == "mage" else "Samurai", Campaign.level(where)["label"], int((float(S["seconds"]) - float(S.get("held", 0.0))) / 60.0)]
	if int(S.get("stage", 1)) > 1:
		t += " - Etage %d" % int(S["stage"])
	return t
