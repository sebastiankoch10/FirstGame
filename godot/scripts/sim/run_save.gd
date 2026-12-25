class_name RunSave
extends RefCounted
## A saved run (run_resume of the GameMaker version, K74): a run that is left (back to the title, Beenden, the window
## closed) is kept in its save game and goes on from the title with "Spiel fortsetzen"; it counts on the account once
## it ends. Saved, as there: class, level, time, seed and stage of the map, the hero level and experience, the
## abilities with their ranks and choices, the reactions, the elements of the run with their orbs, the
## lives, the bosses of the schedule, the places with their goals, the arenas and wave circles, kills, the run totals,
## the damage meter, the experience of the account in this run and the share of her life. Not saved: the horde, what
## lies on the ground, a fight under way (a boss or an arena starts again), the choice of a chest; an open level-up
## comes again at once. The generators of the run go on where they were, so finds do not repeat. Equipment, talents and
## the element account belong to the save game anyway (Saves). One file per save game (Saves.RUN), written every
## 20 s while the run goes on (main.gd) and when it is left; a death, a victory, a restart and a new game remove it.

const V := 1
const INTERVAL := 20.0            # savegame_config().save_interval
const NOTE_COL := Color8(238, 207, 133)

## The run as plain data for the file (run_resume_write).
static func capture(sim) -> Dictionary:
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
	var hall_mini: bool = B.hall["mini"]
	for b in B.list:
		var s: int = b["slot"]
		if s >= 0 and not b.get("arena", false):
			slot = mini(slot, s)
			if s == 4 and b.get("hall", false):
				hall_mini = false
	var A: Abilities = sim.abilities
	var act: Array = []
	for f in A.active:
		act.append(_form(f))
	var pas: Array = []
	for f in A.passive:
		pas.append(_form(f))
	var R: Reactions = sim.reactions
	var E: Elements = sim.elements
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
	var out := {"v": V, "stamp": Saves.stamp(), "cls": h.klass, "lvl": sim.level_index, "seconds": sim.time,
		"seed": sim.run_seed, "clock": sim.course.clock, "pclock": PL.clock, "stage": sim.stage, "gen": sim.gen_on, "rng": sim.rng.state,
		"level": lv, "xp": xp, "need": need, "next": nxt, "xp_earned": P.xp_earned, "reroll": P.reroll_left, "levelups": P.levelups,
		"ab": {"rng": A.rng, "picks": A.picks.duplicate(true), "active": act, "passive": pas},
		"rx": {"duo": R.duo.duplicate(), "seen": R.seen.duplicate(), "fired": R.fired},
		"el": {"orbs": Array(E.orbs), "drain": Array(E.drain), "granted": E.granted, "spent": E.spent, "rng": E.rng, "next": E.next_orb, "weapon": E.weapon_el},
		"bank": {"run": Array(sim.bank.run), "rng": sim.bank.rng}, "gear": {"seed": sim.gear.seed, "found": sim.gear.found},
		"packs": sim.packs.snapshot(), "lives": sim.lives, "bosses": {"slot": slot, "final": B.final_down, "hall_mini": hall_mini},
		"totals": {"kills": sim.kills, "elite_kills": sim.elite_kills, "dealt": sim.damage_dealt, "weapon_dealt": sim.weapon_dealt,
			"weapon_hits": sim.weapon_hits, "healed": sim.healed, "hits_taken": sim.hits_taken, "dodges": sim.perfect_dodges, "cut": sim.shots_cut},
		"stats": st,
		"places": {"placed": PL.placed, "seeded": PL.seeded, "rng": PL.rng, "pois": pois, "goals": PL.goals.duplicate(true),
			"cols": PL.cols, "rows": PL.rows, "explored": Array(PL.explored), "bless": PL.bless_until},
		"ev": {"mini_i": M.mini_i, "arenas": M.arenas, "waves": M.waves, "portal": not M.portal.is_empty() and M.portal["found"], "list": ev},
		"pop": {"event_t": po.event_t, "event_n": po.event_n, "swarm_t": po.swarm_t, "events": po.events_fired, "swarms": po.swarms_fired},
		"pick": {"last": pk.last.duplicate(), "dropped": pk.dropped.duplicate(), "taken": pk.taken.duplicate(), "rng": pk.rng_state, "bombs": pk.bomb_hits},
		"acct": {"xp": sim.account.run_xp, "level": sim.account.run_level},
		"hp": share, "last_stand": h.last_stand_used, "story": sim.story.run_state()}
	if not P.choice.is_empty() and P.choice_source == "element":
		out["echoice"] = int(P.choice[0]["el"])
	return out

static func _form(f: Form) -> Array:
	return [f.id, f.rank, f.casts, 0, 0, f.cooldown, f.el2]     # the two zeros: the fusion of older runs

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
	# abilities: the choice ranks first (the forms share their dictionaries), then the places in their order
	var A: Abilities = sim.abilities
	var ab: Dictionary = S.get("ab", {})
	A.rng = int(ab.get("rng", A.rng))
	A.picks = {}
	var pk: Dictionary = ab.get("picks", {})
	for k in pk:
		var d := {}
		for r in pk[k]:
			d[int(r)] = String(pk[k][r])
		A.picks[String(k)] = d
	A.active.clear()
	A.passive.clear()
	for row in ab.get("active", []):
		var f := _make(sim, row)
		if f != null and f.active and A.active.size() < AbilityData.slots(true):
			A.active.append(f)
	for row in ab.get("passive", []):
		var f := _make(sim, row)
		if f != null and not f.active and A.passive.size() < AbilityData.slots(false):
			A.passive.append(f)
	var R: Reactions = sim.reactions
	var rx: Dictionary = S.get("rx", {})
	R.duo = {}
	for k in rx.get("duo", {}):
		R.duo[String(k)] = true
	R.seen = {}
	var seen: Dictionary = rx.get("seen", {})
	for k in seen:
		R.seen[String(k)] = int(seen[k])
	R.fired = int(rx.get("fired", 0))
	# an older run with fusions: nothing fuses any more, the second ability of each goes back to a free place
	for row in rx.get("fused", []):
		_unfuse(A, _make(sim, row))
	# the elements of the run: charges, their drain, the orbs taken; the particles of the run on the account
	var E: Elements = sim.elements
	var el: Dictionary = S.get("el", {})
	E.orbs = _ints(E.orbs, el.get("orbs", []))
	E.drain = _floats(E.drain, el.get("drain", []))
	E.granted = int(el.get("granted", 0))
	E.spent = int(el.get("spent", 0))
	E.rng = int(el.get("rng", E.rng))
	E.next_orb = float(el.get("next", -1.0))
	E.weapon_el = clampi(int(el.get("weapon", -1)), -1, Elements.COUNT - 1)
	# the packages and their forms; a window that was open comes again, for an older run without them one after the other
	sim.packs.load_from(S.get("packs", {}))
	var bk: Dictionary = S.get("bank", {})
	sim.bank.run = _floats(sim.bank.run, bk.get("run", []))
	sim.bank.rng = int(bk.get("rng", sim.bank.rng))
	# an element choice that was open (an event of the map): its orb lies before her again, so the choice comes back
	if S.has("echoice"):
		sim.pickups.place(sim, "orb", sim.hero.x, sim.hero.y, true, {"el": int(S["echoice"]), "choice": true})
	var gr: Dictionary = S.get("gear", {})
	sim.gear.seed = int(gr.get("seed", sim.gear.seed))
	sim.gear.found = int(gr.get("found", sim.gear.found))
	sim.lives = clampi(int(S.get("lives", Sim.LIVES)), 1, Sim.LIVES)
	var bs: Dictionary = S.get("bosses", {})
	sim.bosses.next_slot = clampi(int(bs.get("slot", 0)), 0, Bosses.SLOTS.size())
	sim.bosses.final_down = bool(bs.get("final", false))
	sim.bosses.hall["mini"] = bool(bs.get("hall_mini", false))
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
	sim.emit({"t": "run_resumed", "text": "Lauf fortgesetzt: Minute %d" % int(sim.time / 60.0), "col": NOTE_COL})

## The second ability of an old fusion: on a free place, else on that of the lowest rank below its own (the run may have
## learned another one on the place the fusion left). With neither it is gone.
static func _unfuse(A: Abilities, f: Form) -> void:
	if f == null or not f.active:
		return
	if A.active.size() < AbilityData.slots(true):
		A.active.append(f)
		return
	var low := 0
	for k in A.active.size():
		if A.active[k].rank < A.active[low].rank:
			low = k
	if A.active[low].rank < f.rank:
		A.active[low] = f

## An ability of the file: its id, rank, casts and cooldown; null for an id the book does not know.
static func _make(sim, row) -> Form:
	if not row is Array or (row as Array).size() < 2 or not AbilityData.has(int(row[0])):
		return null
	var id := int(row[0])
	var f := Abilities.make(id)
	f.rank = clampi(int(row[1]), 1, AbilityData.MAX_RANK)
	f.casts = int(row[2]) if row.size() > 2 else 0
	f.el2 = clampi(int(row[6]), -1, Elements.COUNT - 1) if row.size() > 6 else -1     # K85: the orb in its second socket
	f.picks = sim.abilities.picks_of(id)
	f.ranked(sim, 0)
	if f.active and row.size() > 5:
		f.cooldown = maxf(0.0, float(row[5]))
	return f

## A packed row of the same length with the values of the file where it has them.
static func _ints(old: PackedInt32Array, from: Array) -> PackedInt32Array:
	var out := old.duplicate()
	for i in mini(out.size(), from.size()):
		out[i] = int(from[i])
	return out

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
	var t := "%s - %s - Minute %d" % ["Arkanistin" if cls == "mage" else "Samurai", Campaign.level(Campaign.clamp_index(int(S["lvl"])))["label"], int(float(S["seconds"]) / 60.0)]
	if int(S.get("stage", 1)) > 1:
		t += " - Etage %d" % int(S["stage"])
	return t
