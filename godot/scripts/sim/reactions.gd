class_name Reactions
extends RefCounted
## Reactions of two elements (scripts/reactions in GameMaker, K58). Elements: 0 fire, 1 ice, 2 lightning, 3 wind, 4 earth, 5 light, 6 dark.
## - Every ability leaves its element on the enemy it hits, for 4 s (rx_mark). A hit of an ability with another element on
##   it sets the reaction of the two off with the damage of the hit and uses it up, with the burning, the slowing and the
##   ice it brought (rx_spend): all abilities react with each other, all 21 pairs (user 25.12.2026, "Zwischen allen
##   Elementen"; with the fusions gone, "nur die Attacke reagiert mit dem Element" of the same day left too little).
##   One enemy reacts at most every 1.5 s and only while fewer than 40 reactions wait. Names and card lines in
##   abilities.json "reactions", from rx_pair. H.rx_el also colours the figure.
## - Everyone a throw hits reacts, but reactions do not pile up (user 25.12.2026, "Ueberall, ohne Stapeln"): an enemy
##   takes the damage of one reaction at a time, its own before those of its neighbours (_takes). Before, ten in a heap
##   each took ten clouds. What a reaction does beside its damage works on everyone it reaches, as ever.
## - The ignition flashes on the body at once (rx_trigger_fx); 0.18 s later the reaction begins (rx_react), five of them
##   wait for the damage frame of their form, then it goes off (rx_fire): damage, fields, control, healing.
## - Abilities never fuse (user 25.12.2026): on rank 9 each stays what it is, on its own place.
## - Her weapon sets nothing off. Under the wings of light its hits leave a mark of light (weapon_hit, H.mark_until: 15 %
##   more damage, the mark of the Sonnenurteil).
## - A gift ("Gabe", `duo`, at most one a run): a card of the level-up for a pair of elements her active
##   abilities carry; the reactions of that pair then do a quarter more (rx_offers, x1.25).
## Bosses are never pushed, stunned, thrown, frightened or eaten (Form.boss); elites are not controlled either.
## Numbers are those of GameMaker, their damage times STRENGTH. Ground points: the fields lie at the feet; GameMaker's y0 is 10 above (gy - 10).

const GIFT := -6                  # card id of a gift (rx_offers "duo")
const STRENGTH := 0.5             # all damage of the reactions (user 25.12.2026: "halb so stark"); control and healing stay
const HOLD := 0.65                # a reaction keeps an enemy so long after each of its blows (the slowest, the knight of ice, strikes every 0.6 s)
const GIFT_MORE := 1.25           # a gift: the reactions of its pair x1.25 (x1.5 until 03.12.2026, user: weaker)
const STATE_TIME := 4.0           # seconds the colour of the last element, and the mark of the wings, stay on an enemy
const PENDING_MAX := 48           # rx_ignite drops the oldest waiting reaction beyond this
const FIELDS_MAX := 96            # spell_field_add
const JUMPS_MAX := 24
const SPARKS_MAX := 16
const PILLARS_MAX := 18
const ID0 := 300000               # picture ids lie above those of the abilities

var pending: Array = []           # waiting reactions: {kind 0 ignition / 1 damage frame / 2 bolt, a, b, eid, x, y, base, age, due}
var fields: Array = []            # what a reaction leaves: steam, shards, twists, the storm cloud, magma, the sand twister ...
var pillars: Array = []           # ice pillars of the Gletscher: walls for 5 s (spell_pillars_add)
var jumps: Array = []             # soul flames that fly to the neighbours of a fallen soul burner
var sparks: Array = []            # the heal of the Sonnenfeuer on its way to her
## Abilities that fly round the hero or work round her, beside every Nova: Klingenwirbel, Dynamo, Sturmwolke, and the
## creatures that stay with her: Lavakroete, Sturmfalke, Lichtkranich.
const AROUND: Array[int] = [119, 672, 652, 690, 693, 695]
var duo := {}                     # gifts ("Gabe"): pair key -> true (one a run)
var seen := {}                    # pair key -> how many went off (rx.seen)
var fired := 0
var wings_until := 0.0            # Lichtschwingen: she is faster, her blade marks
var goal_until := 0.0             # Spuk and Bergkristall steer normal enemies until then
var next_id := 1
var _rid := 0                     # the reaction whose damage falls right now: its number, and the enemy it was set off on
var _eid := 0
var _rids := 0

static var _d := {}

static func _data() -> Dictionary:
	if _d.is_empty():
		_d = AbilityData.data()["reactions"]
	return _d

static func time_of(k: String) -> float:
	return float(_data()["times"][k])

static func key(a: int, b: int) -> String:
	return "%d_%d" % [mini(a, b), maxi(a, b)]

## Name and card line of the reaction of two elements ({} without one: the same element).
static func pair(a: int, b: int) -> Dictionary:
	if a < 0 or b < 0 or a == b:
		return {}
	return _data()["pairs"].get(key(a, b), {})

## Seconds from the start of a one-shot form to its damage frame (tech_fx_lead: its third of four columns).
static func lead(seconds: float) -> float:
	return seconds * 0.25

# ---------------------------------------------------------------- hits

## A hit of ability f reached enemy i with `amount` after its factors: its element reacts with the one another ability
## left there; otherwise it leaves its own.
func hit(sim, i: int, f: Form, amount: float) -> void:
	if amount <= 0.0 or f.el < 0:
		return
	var H: Horde = sim.horde
	var now: float = sim.time
	if H.rx_spell_t[i] <= now and pending.size() < int(time_of("spell_queue")):
		var on := state_of(sim, i)
		if not pair(f.el, on).is_empty():
			H.rx_spell_t[i] = now + time_of("spell_gap")
			_spend(H, i)
			ignite(sim, f.el, on, i, amount)
			return
	H.rx_el[i] = f.el
	H.rx_until[i] = now + STATE_TIME

## The reaction of two abilities eats the element on the body and what came with it: burning, slowing, shock, ice (rx_spend).
func _spend(H: Horde, i: int) -> void:
	if H.frozen[i] > 0.0 or H.rx_el[i] == 1:
		H.hit_stun[i] = minf(H.hit_stun[i], 0.1)
	H.rx_until[i] = 0.0
	H.burn_time[i] = 0.0
	H.slow_time[i] = 0.0
	H.slow_factor[i] = 1.0
	H.shock_time[i] = 0.0
	H.frozen[i] = 0.0

## Does f ever strike an enemy, so that its element comes to lie there? Heals and four that only guard never do:
## Lebensschild, Frosthauch, Geisterschritt, Bollwerk.
static func strikes(f: Form) -> bool:
	return f.key != "heilung" and not [303, 304, 307, 310].has(f.id)

## A blow of her weapon under the wings of light leaves a mark of light: 15 % more damage while it lasts.
func weapon_hit(sim, i: int) -> void:
	if wings_until > sim.time:
		sim.horde.mark_until[i] = maxf(sim.horde.mark_until[i], sim.time + STATE_TIME)

## Elements a and b react on enemy i (rx_ignite): the ignition at once, the reaction after half of it.
func ignite(sim, a: int, b: int, i: int, base: float) -> void:
	var H: Horde = sim.horde
	if pending.size() >= PENDING_MAX:
		pending.remove_at(0)
	pending.append({"kind": 0, "a": a, "b": b, "eid": H.ids[i], "x": H.x[i], "y": H.y[i], "base": base, "age": 0.0,
		"due": time_of("ignite_dur") * 0.5})
	sim.emit({"t": "rx_ignite", "x": H.x[i], "y": H.y[i], "el": b, "a": a, "big": Form.boss(H, i)})

# ---------------------------------------------------------------- the gift

## The pairs of elements [a, b] her active abilities can set off: between all of them.
static func pairs_of(ab: Abilities) -> Array:
	var els: Array = []
	for f: Form in ab.active:
		if f.el >= 0 and not els.has(f.el):
			els.append(f.el)
	els.sort()
	var out: Array = []
	for i in els.size():
		for k in range(i + 1, els.size()):
			if not pair(els[i], els[k]).is_empty():
				out.append([els[i], els[k]])
	return out

## The gifts ("Gabe") the level-up may offer (rx_offers): a pair her abilities can set off; one a run.
func offers(ab: Abilities) -> Array:
	var out: Array = []
	if not duo.is_empty():
		return out
	for q in pairs_of(ab):
		out.append({"type": "duo", "id": GIFT, "level": 0, "active": false, "key": key(q[0], q[1]), "el": q[0], "el2": q[1]})
	return out

## Does this ability work round the hero (RuneWork.kind_of)?
static func around(id: int) -> bool:
	return AbilityData.form_key(id) == "nova" or AROUND.has(id)

## The card of a gift (spell_choice_card "duo").
func card(_sim, o: Dictionary) -> Dictionary:
	var Pg := pair(int(o["el"]), int(o["el2"]))
	return {"id": GIFT, "type": "duo", "key": o["key"], "title": "Gabe: " + String(Pg.get("name", "")), "kind": "Gabe", "gift": true,
		"element": "%s + %s" % [AbilityData.element_name(int(o["el"])), AbilityData.element_name(int(o["el2"]))], "el": int(o["el"]), "el2": int(o["el2"]),
		"form": "", "active": false, "rank": 1, "new": true, "rows": [], "rname": Pg.get("name", ""),
		"text": "%s\n\nDiese Reaktion wird um 25 %% staerker. Deine Zauber tragen beide Elemente." % Pg.get("text", "")}

## A gift was taken (rx_take "duo"): the reactions of its pair do a quarter more for the rest of the run.
func take_gift(sim, c: Dictionary) -> void:
	duo[c["key"]] = true
	sim.emit({"t": "rx_gift", "title": c.get("rname", ""), "el": c.get("el", -1), "el2": c.get("el2", -1)})

# ---------------------------------------------------------------- every step

func step(sim) -> void:
	var i := pending.size() - 1
	while i >= 0:
		var p: Dictionary = pending[i]
		p["age"] += U.DT
		if p["age"] >= p["due"]:
			pending.remove_at(i)
			_run(sim, p)
		i -= 1
	_deaths(sim)
	_jumps(sim)
	_sparks(sim)
	_fields(sim)
	_pillars(sim)

func _run(sim, p: Dictionary) -> void:
	match int(p["kind"]):
		0:
			var l := _react(sim, p)
			if l <= 0.0:
				fire(sim, p["a"], p["b"], p["eid"], p["base"], p)
			else:
				p["kind"] = 1
				p["age"] = 0.0
				p["due"] = l
				pending.append(p)
		1:
			fire(sim, p["a"], p["b"], p["eid"], p["base"], p)
		2:
			var H: Horde = sim.horde
			var e := Form.alive(H, p["eid"])
			_rid = p["rid"]
			_eid = p["own"]
			if e >= 0 and _takes(sim, H, e):
				H.damage(sim, e, p["dmg"] * _strength(sim), 3, 270.0, false, true, RunStats.REACTION)
				sim.emit({"t": "rx_bolt_hit", "x": H.x[e], "y": H.y[e], "el": 2})

## The ignition frame (rx_react): the place follows the enemy; five reactions wait for the damage frame of their form.
func _react(sim, p: Dictionary) -> float:
	var H: Horde = sim.horde
	var i := Form.alive(H, p["eid"])
	var big := false
	if i >= 0:
		p["x"] = H.x[i]
		p["y"] = H.y[i]
		big = Form.boss(H, i)
	var k := key(p["a"], p["b"])
	sim.emit({"t": "rx_react", "x": p["x"], "y": p["y"], "el": p["b"], "big": big, "key": k})
	match k:
		"0_2":
			return lead(0.6)
		"1_2":
			return lead(0.64)
		"1_5":
			return lead(0.5)
		"2_5":
			p["targets"] = _verdict(sim, i)
			return lead(0.56)
		"2_6":
			return lead(0.8)
	return 0.0

## Who the Richtspruch strikes: the marked enemies in view and the one that set it off.
func _verdict(sim, t: int) -> Array:
	var H: Horde = sim.horde
	var view := U.view_rect(sim.hero.x, sim.hero.y, 0.0)
	var out: Array = []
	for i in H.count:
		if H.hp[i] > 0.0 and view.has_point(Vector2(H.x[i], H.y[i])) and (H.mark_until[i] > sim.time or i == t):
			out.append(H.ids[i])
	return out

## What the numbers of the reactions are multiplied with: half, more with equipment and talents.
static func _strength(sim) -> float:
	return STRENGTH * (1.0 + sim.gear.stat("rx_pct") + sim.talents.stat("rx_pct"))

## Does enemy e take the damage of the reaction under way (_rid)? It belongs to one at a time: for 1.5 s, the pause of a
## reaction on one enemy, and as long as that one goes on striking it. Only a newer one set off on itself takes over, and
## who reacted itself within that pause takes none of its neighbours.
func _takes(sim, H: Horde, e: int) -> bool:
	var now: float = sim.time
	if H.rx_by[e] == _rid:
		H.rx_by_t[e] = maxf(H.rx_by_t[e], now + HOLD)
		return true
	if _eid != H.ids[e]:
		if maxf(H.rx_by_t[e], H.rx_spell_t[e]) > now:
			return false
	elif H.rx_by_t[e] > now and _rid < H.rx_by[e]:
		return false
	H.rx_by[e] = _rid
	H.rx_by_t[e] = now + time_of("spell_gap")
	return true

func _new_rid(eid: int) -> void:
	_rids += 1
	_rid = _rids
	_eid = eid

## A blow of a reaction (source -4: no element of its own, no choices of an ability); the equipment adds rx_pct
## (equipment_hit_bonus).
func _hit(sim, e: int, amount: float, kd: int, x0: float, y0: float, whole: bool = false) -> void:
	var H: Horde = sim.horde
	if e >= 0 and H.hp[e] > 0.0 and (whole or _takes(sim, H, e)):
		H.damage(sim, e, amount * _strength(sim), kd, U.pdir(x0, y0, H.x[e], H.y[e] - 10.0), false, true, RunStats.REACTION)

## Heals her; the equipment heals heal_pct more, within her life (run_stats_heal).
func _heal(sim, amount: float) -> void:
	var hero: Hero = sim.hero
	var h := clampf(amount, 0.0, hero.max_hp - hero.hp)
	if h > 0.0 and hero.hp > 0.0:
		h += clampf(h * sim.gear.stat("heal_pct"), 0.0, hero.max_hp - hero.hp - h)
		h *= hero.heal_mult
		hero.hp += h
		sim.healed += h
		sim.stats.heal(RunStats.REACTION, h, sim.time)
		sim.emit({"t": "rx_heal", "x": hero.x, "y": hero.y, "amount": h, "el": 5})

func _field(kind: String, x: float, y: float, r: float, dmg: float, dur: float, more: Dictionary = {}) -> Dictionary:
	if fields.size() >= FIELDS_MAX:
		return {}
	var f := {"kind": kind, "x": x, "y": y, "r": r, "dmg": dmg, "dur": dur, "age": 0.0, "next": 0.0, "hit": [], "id": ID0 + next_id, "rid": _rid, "own": _eid}
	next_id += 1
	f.merge(more, true)
	fields.append(f)
	return f

## The reaction of elements a and b at enemy eid (rx_fire); base is the damage it scales from, p the waiting reaction
## (its place, the targets of its form).
func fire(sim, a: int, b: int, eid: int, base: float, p = null) -> void:
	var P := pair(a, b)
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var i := Form.alive(H, eid)
	var alive := i >= 0
	var hasp: bool = p != null
	if P.is_empty() or (not alive and not hasp):
		return
	_new_rid(eid)
	var k := key(a, b)
	var g := GIFT_MORE if duo.has(k) else 1.0          # a gift: x1.25
	var dmg := maxf(4.0, float(U.gm_round((base * 2.0 + hero.power * 2.0) * g)))
	var x0: float = p["x"] if hasp else H.x[i]
	var gy: float = p["y"] if hasp else H.y[i]
	var y0 := gy - 10.0
	var boss := alive and Form.boss(H, i)
	var io := time_of("hold_io")
	var now: float = sim.time
	var kd := b + 1
	seen[k] = int(seen.get(k, 0)) + 1
	fired += 1
	var ev := {"t": "rx_fire", "key": k, "name": P["name"], "a": a, "b": b, "x": x0, "y": gy,
		"r": 0.0, "points": PackedVector2Array()}
	match k:
		"0_1":    # Dampf: a cloud that slows and hurts
			_field("steam", x0, gy, 70.0 * g, maxf(1.0, float(U.gm_round(dmg * 0.25))), 3.0 + io, {"el": 1, "next": io})
			ev["r"] = 70.0 * g
		"0_2":    # Ueberladung: bursts and strikes the neighbours
			for e in Form.around(H, x0, gy, 80.0 * g):
				_hit(sim, e, dmg, kd, x0, y0)
			ev["r"] = 80.0 * g
		"1_2":    # Splitter: shatters, six shards fly
			for e in Form.around(H, x0, gy, 30.0):
				_hit(sim, e, dmg, kd, x0, y0)
			for s in 6:
				_field("shard", x0, gy, 10.0, maxf(1.0, float(U.gm_round(dmg * 0.5))), 0.5, {"el": 1, "angle": s * 60.0})
			ev["r"] = 30.0
		"0_3":    # Feuersturm: a fire twister moves on through them
			_field("twist", x0, gy, 46.0 * g, maxf(1.0, float(U.gm_round(dmg * 0.3))), 3.0, {"el": 0, "angle": U.pdir(hero.x, hero.y, x0, y0)})
		"1_3":    # Blizzard: a snow storm that wanders and slows
			_field("twist", x0, gy, 60.0 * g, maxf(1.0, float(U.gm_round(dmg * 0.2))), 4.0 + io, {"el": 1, "angle": U.pdir(hero.x, hero.y, x0, y0), "next": io})
		"2_3":    # Gewitterwolke: a cloud over her throws bolts
			_field("cloud", hero.x, hero.y, 180.0, maxf(1.0, float(U.gm_round(dmg * 0.5))), 4.0 * g + io, {"el": 2, "next": io})
		"0_4":    # Magma: the ground turns to lava
			_field("magma", x0, gy, 70.0 * g, maxf(1.0, float(U.gm_round(dmg * 0.2))), 4.0 + io, {"el": 0, "next": io})
			ev["r"] = 70.0 * g
		"1_4":    # Gletscher: ice spikes hold them fast, pillars stand as walls
			for e in Form.around(H, x0, gy, 90.0 * g):
				_hit(sim, e, dmg * 0.6, kd, x0, y0)
				if not Form.boss(H, e):
					H.hit_stun[e] = maxf(H.hit_stun[e], 1.5)
			_pillars_add(x0, gy, 60.0 * g)
			ev["r"] = 90.0 * g
		"2_4":    # Erdung: a ring stuns for a moment
			for e in Form.around(H, x0, gy, 120.0 * g):
				_hit(sim, e, dmg * 0.5, kd, x0, y0)
				if not Form.boss(H, e):
					H.hit_stun[e] = maxf(H.hit_stun[e], 1.0)
			ev["r"] = 120.0 * g
		"0_5":    # Sonnenfeuer: the burn heals her
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
			if sparks.size() < SPARKS_MAX:
				sparks.append({"x": x0, "y": gy, "age": 0.0, "dur": 0.45, "heal": maxf(1.0, dmg * 0.15), "done": false, "id": ID0 + next_id})
				next_id += 1
		"1_5":    # Prisma: the light breaks into three beams
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
			var n := 0
			for e in Form.around(H, x0, gy, 260.0):
				if n >= 3.0 * g:
					break
				if e != i:
					_hit(sim, e, dmg * 0.7, kd, x0, y0)
					ev["points"].append(Vector2(H.x[e], H.y[e]))
					n += 1
		"2_5":    # Richtspruch: a bolt on everyone marked
			var L: Array = p["targets"] if hasp and p.has("targets") else _verdict(sim, i)
			for id in L:
				var e := Form.alive(H, id)
				if e >= 0:
					ev["points"].append(Vector2(H.x[e], H.y[e]))
					_hit(sim, e, dmg, kd, x0, y0)
		"0_6":    # Seelenbrand: black flames jump on at death
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
			var t := H.index_of(eid)
			if t >= 0:
				H.soul[t] |= 1
				H.burn_max(t, 180.0, dmg * 0.15 * STRENGTH, RunStats.REACTION)
		"1_6":    # Seelenfrost: the frozen fight for her when they fall
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
				var t := H.index_of(eid)
				if t >= 0:
					H.soul[t] |= 2
					if not boss:
						H.hit_stun[t] = maxf(H.hit_stun[t], 1.5)
		"2_6":    # Leerenblitz: pulls them together
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
			if not boss:
				var r := 160.0
				for e in H.count:
					if H.hp[e] > 0.0 and not Form.boss(H, e) and U.pdist(H.x[e], H.y[e], x0, gy) < r:
						H.push(e, U.pdir(H.x[e], H.y[e], x0, gy), 260.0)
				ev["r"] = r
		"3_4":    # Sandhose: hurls normal enemies into their neighbours
			_field("sandhose", x0, gy, 52.0 * g, maxf(1.0, float(U.gm_round(dmg * 0.2))), 4.0, {"el": 4, "angle": U.pdir(hero.x, hero.y, x0, y0),
				"grab": 0.15, "slam": maxf(1.0, float(U.gm_round(dmg * 0.6))), "hurls": [], "thrown": 0})
		"3_5":    # Lichtschwingen: she is faster, her hits mark
			if alive:
				_hit(sim, i, dmg * 0.6, kd, x0, y0)
			var wd := 4.0 * g
			wings_until = maxf(wings_until, now + wd)
			_field("wings", hero.x, hero.y, 20.0, 0.0, wd, {"el": 5})
		"3_6":    # Spuk: normal enemies near flee
			if alive:
				_hit(sim, i, dmg * 0.6, kd, x0, y0)
			var fr := 150.0 * g
			var fu := now + 3.0
			for e in Form.around(H, x0, gy, fr):
				if e != i:
					_hit(sim, e, dmg * 0.25, kd, x0, y0)
				if H.hp[e] > 0.0 and not Form.boss(H, e) and not H.is_elite(e):
					H.fear_until[e] = fu
					H.fear_x[e] = x0
					H.fear_y[e] = gy
			goal_until = maxf(goal_until, fu)
			_field("spook", x0, gy, fr, 0.0, 3.0, {"el": 6})
			ev["r"] = fr
		"4_5":    # Bergkristall: lures them, shatters in light
			if alive:
				_hit(sim, i, dmg * 0.4, kd, x0, y0)
			var cx := x0
			var cy := gy
			if alive and not boss:
				var ad := U.pdir(hero.x, hero.y, x0, y0)
				cx += U.ldx(26.0, ad)
				cy += U.ldy(26.0, ad)
			_field("crystal", cx, cy, 110.0 * g, maxf(1.0, float(U.gm_round(dmg * 1.2))), 5.0, {"el": 5, "wear": 0.0, "lure": 170.0 * g})
			goal_until = maxf(goal_until, now + 5.0)
		"4_6":    # Erdgrab: swallows the badly hurt
			var gr := 100.0 * g
			var v := Form.around(H, x0, gy, gr)
			for e in v:
				_hit(sim, e, dmg * 0.6, kd, x0, y0)
			for e in v:
				if H.hp[e] > 0.0 and not Form.boss(H, e) and not H.is_elite(e) and H.hp[e] < H.max_hp[e] * 0.3:
					ev["points"].append(Vector2(H.x[e], H.y[e]))
					_hit(sim, e, (H.hp[e] + 1.0) / STRENGTH, kd, x0, y0, true)     # swallowed whole, whatever the strength
			_field("grave", x0, gy, gr, 0.0, 1.3, {"el": 4})
			ev["r"] = gr
		"5_6":    # Finsternis: they take more, she takes less
			if alive:
				_hit(sim, i, dmg * 0.6, kd, x0, y0)
			_field("eclipse", x0, gy, 110.0 * g, 0.0, 4.0, {"el": 6})
			ev["r"] = 110.0 * g
	sim.emit(ev)

## Who fell with soul burn or soul frost (rx_on_death): the flames jump to up to three neighbours, a knight of ice rises.
func _deaths(sim) -> void:
	var H: Horde = sim.horde
	for s in H.souls:
		if int(s["soul"]) & 1:
			var n := Form.around(H, s["x"], s["y"], 80.0)
			for k in mini(3, n.size()):
				if jumps.size() < JUMPS_MAX:
					var e := n[k]
					jumps.append({"x": s["x"], "y": s["y"], "eid": H.ids[e], "tx": H.x[e], "ty": H.y[e], "age": 0.0, "dur": 0.42, "dps": s["dps"], "id": ID0 + next_id})
					next_id += 1
		if int(s["soul"]) & 2 and fields.size() < 90:
			_new_rid(0)
			_field("ally", s["x"], s["y"], 60.0, maxf(4.0, float(U.gm_round(Heavy.WEAPON_DAMAGE))), 5.0, {"el": 1, "every": 0.6})

func _jumps(sim) -> void:
	var H: Horde = sim.horde
	var i := jumps.size() - 1
	while i >= 0:
		var j: Dictionary = jumps[i]
		j["age"] += U.DT
		var e := Form.alive(H, j["eid"])
		if e >= 0:
			j["tx"] = H.x[e]
			j["ty"] = H.y[e]
		if j["age"] >= j["dur"]:
			jumps.remove_at(i)
			if e >= 0:
				H.soul[e] |= 1
				H.burn_max(e, 180.0, j["dps"], RunStats.REACTION)
				sim.emit({"t": "rx_soul", "x": H.x[e], "y": H.y[e], "el": 6})
		i -= 1

func _sparks(sim) -> void:
	var i := sparks.size() - 1
	while i >= 0:
		var s: Dictionary = sparks[i]
		s["age"] += U.DT
		if not s["done"] and s["age"] >= s["dur"]:
			s["done"] = true
			_heal(sim, s["heal"])
		if s["age"] >= s["dur"] + 0.12:
			sparks.remove_at(i)
		i -= 1

func _pillars_add(x: float, y: float, r: float) -> void:
	for k in 6:
		var a := k * 60.0 + 15.0
		pillars.append({"x": x + U.ldx(r, a), "y": y + U.ldy(r * 0.8, a), "t": 5.0, "id": ID0 + next_id})
		next_id += 1
	while pillars.size() > PILLARS_MAX:
		pillars.remove_at(0)

func _pillars(sim) -> void:
	var i := pillars.size() - 1
	while i >= 0:
		var p: Dictionary = pillars[i]
		p["t"] -= U.DT
		if p["t"] <= 0.0:
			pillars.remove_at(i)
		else:
			_wall(sim, p)
		i -= 1

## An ice pillar is a wall: an enemy inside one is pushed out (spell_pillars_push).
static func _wall(sim, p: Dictionary) -> void:
	var H: Horde = sim.horde
	var r := 20.0 + Horde.CONTACT_R
	for e in H.in_radius(p["x"], p["y"] - 10.0, r):
		var d := U.pdist(p["x"], p["y"], H.x[e], H.y[e])
		if d < r:
			var a := U.pdir(p["x"], p["y"], H.x[e], H.y[e]) if d > 0.01 else 90.0
			var nx: float = p["x"] + U.ldx(r, a)
			var ny: float = p["y"] + U.ldy(r, a)
			if not sim.map.blocked(nx, ny, Horde.CONTACT_R):
				H.x[e] = nx
				H.y[e] = ny

## The fields of the reactions (rx_field_step, rx_field_step_k72, combo_field_step for magma and the knight).
func _fields(sim) -> void:
	var i := fields.size() - 1
	while i >= 0:
		var f: Dictionary = fields[i]
		f["age"] += U.DT
		_rid = f["rid"]
		_eid = f["own"]
		match f["kind"]:
			"steam":
				_steam(sim, f)
			"shard":
				_shard(sim, f)
			"twist":
				_twist(sim, f)
			"cloud":
				_cloud(sim, f)
			"magma":
				_magma(sim, f)
			"sandhose":
				_sandhose(sim, f)
			"wings":
				f["x"] = sim.hero.x
				f["y"] = sim.hero.y
			"crystal":
				_crystal(sim, f)
			"eclipse":
				_eclipse(sim, f)
			"ally":
				_ally(sim, f)
		if f["age"] >= f["dur"]:
			if f["kind"] == "sandhose":
				for h in f["hurls"]:
					var e := Form.alive(sim.horde, h["eid"])
					if e >= 0:
						sim.horde.lift[e] = 0.0
			fields.remove_at(i)
		i -= 1

func _steam(sim, f: Dictionary) -> void:
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.4
	var H: Horde = sim.horde
	for e in Form.around(H, f["x"], f["y"], f["r"]):
		_hit(sim, e, f["dmg"], 2, f["x"], f["y"] - 10.0)
		Form.slow(H, e, 30.0, 0.9 if Form.boss(H, e) else 0.6)

func _shard(sim, f: Dictionary) -> void:
	f["x"] += U.ldx(340.0 * U.DT, f["angle"])
	f["y"] += U.ldy(340.0 * U.DT, f["angle"])
	var H: Horde = sim.horde
	var hit: Array = f["hit"]
	for e in Form.around(H, f["x"], f["y"], 14.0):
		if not hit.has(H.ids[e]):
			hit.append(H.ids[e])
			_hit(sim, e, f["dmg"], 2, f["x"], f["y"] - 10.0)

func _twist(sim, f: Dictionary) -> void:
	f["x"] += U.ldx(80.0 * U.DT, f["angle"])
	f["y"] += U.ldy(80.0 * U.DT, f["angle"])
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.25
	var H: Horde = sim.horde
	for e in Form.around(H, f["x"], f["y"], f["r"]):
		_hit(sim, e, f["dmg"], int(f["el"]) + 1, f["x"], f["y"] - 10.0)
		if f["el"] == 1:
			Form.slow(H, e, 30.0, 0.5)
		else:
			H.burn_time[e] = maxf(H.burn_time[e], 60.0)

## The storm cloud follows her and throws a bolt at the enemy nearest to her every 0.35 s (rx_strike).
func _cloud(sim, f: Dictionary) -> void:
	var hero: Hero = sim.hero
	f["x"] = lerpf(f["x"], hero.x, 0.1)
	f["y"] = lerpf(f["y"], hero.y, 0.1)
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.35
	var H: Horde = sim.horde
	var t := H.nearest(hero.x, hero.y, f["r"])
	if t < 0:
		return
	if pending.size() >= PENDING_MAX:
		pending.remove_at(0)
	pending.append({"kind": 2, "eid": H.ids[t], "dmg": f["dmg"], "age": 0.0, "due": lead(0.4), "rid": f["rid"], "own": f["own"]})
	f["struck"] = f["age"]
	sim.emit({"t": "rx_bolt", "x": H.x[t], "y": H.y[t], "cx": f["x"] + clampf(H.x[t] - f["x"], -50.0, 50.0), "cy": f["y"], "el": 2, "lead": lead(0.4)})

## Burning ground (cx_burn): strikes and sets alight every half second.
func _magma(sim, f: Dictionary) -> void:
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.5
	var H: Horde = sim.horde
	for e in Form.around(H, f["x"], f["y"], f["r"]):
		_hit(sim, e, f["dmg"], 1, f["x"], f["y"] - 10.0)
		H.burn_time[e] = maxf(H.burn_time[e], 60.0)
	sim.emit({"t": "rx_tick", "x": f["x"], "y": f["y"], "r": f["r"], "el": 0})

## The sand twister wanders, strikes every 0.3 s and every 0.35 s grabs a normal enemy (two in the air, five in all)
## that it hurls 70 out into its neighbours.
func _sandhose(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	var now: float = sim.time
	f["x"] += U.ldx(70.0 * U.DT, f["angle"])
	f["y"] += U.ldy(70.0 * U.DT, f["angle"])
	if f["age"] >= f["next"]:
		f["next"] = f["age"] + 0.3
		for e in Form.around(H, f["x"], f["y"], f["r"]):
			_hit(sim, e, f["dmg"], 5, f["x"], f["y"] - 10.0)
	var hurls: Array = f["hurls"]
	f["grab"] -= U.DT
	if f["grab"] <= 0.0 and hurls.size() < 2 and int(f["thrown"]) < 5 and f["age"] < f["dur"] - 0.6:
		f["grab"] = 0.35
		var best := -1
		var bd: float = f["r"]
		var cy: float = f["y"] - 10.0
		for e in H.count:
			if H.hp[e] > 0.0 and not Form.boss(H, e) and not H.is_elite(e) and H.hurl_until[e] <= now:
				var d := U.pdist(H.x[e], H.y[e], f["x"], cy)
				if d < bd:
					bd = d
					best = e
		if best >= 0:
			var a: float = U.pdir(f["x"], cy, H.x[best], H.y[best]) + sim.rng.randf_range(-30.0, 30.0)
			H.hurl_until[best] = now + 0.7
			f["thrown"] += 1
			hurls.append({"eid": H.ids[best], "t": 0.0, "x0": H.x[best], "y0": H.y[best], "tx": H.x[best] + U.ldx(70.0, a), "ty": H.y[best] + U.ldy(70.0, a) * 0.8})
	for k in range(hurls.size() - 1, -1, -1):
		var h: Dictionary = hurls[k]
		h["t"] += U.DT / 0.55
		var u := minf(1.0, h["t"])
		var e := Form.alive(H, h["eid"])
		if e >= 0:
			H.x[e] = lerpf(h["x0"], h["tx"], u)
			H.y[e] = lerpf(h["y0"], h["ty"], u)
			H.lift[e] = sin(u * PI) * 38.0
			H.hit_stun[e] = maxf(H.hit_stun[e], 0.2)
		if u >= 1.0:
			hurls.remove_at(k)
			if e >= 0:
				H.lift[e] = 0.0
			for v in Form.around(H, h["tx"], h["ty"] + 10.0, 44.0):
				_hit(sim, v, f["slam"], 5, h["tx"], h["ty"])
				if not Form.boss(H, v):
					H.hit_stun[v] = maxf(H.hit_stun[v], 0.4)
			sim.emit({"t": "rx_land", "x": h["tx"], "y": h["ty"], "r": 44.0, "el": 4})

## The mountain crystal lures normal enemies near; each one at it wears it down, it shatters after about six seconds
## of blows or when its time is over, and its light strikes everyone around.
func _crystal(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	H.lures.push_front(Vector3(f["x"], f["y"], f["lure"]))
	var n := 0
	for e in H.count:
		if H.hp[e] > 0.0 and not Form.boss(H, e) and U.pdist(H.x[e], H.y[e], f["x"], f["y"]) < 26.0:
			n += 1
	f["wear"] += mini(3, n) * U.DT
	if f["wear"] >= 6.0 and f["age"] < f["dur"] - 0.05:
		f["dur"] = f["age"] + 0.05
	if f["age"] >= f["dur"] - 0.05 and not f.has("burst"):
		f["burst"] = true
		for e in Form.around(H, f["x"], f["y"] + 10.0, f["r"]):
			_hit(sim, e, f["dmg"], 6, f["x"], f["y"])
		sim.emit({"t": "rx_shatter", "x": f["x"], "y": f["y"], "r": f["r"], "el": 5})

## The darkness: everyone in it takes a fifth more damage while it lasts (curse_until, spell_mark_factor).
func _eclipse(sim, f: Dictionary) -> void:
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.25
	var H: Horde = sim.horde
	for e in H.count:
		if H.hp[e] > 0.0 and U.pdist(H.x[e], H.y[e], f["x"], f["y"]) < f["r"]:
			H.hex_until[e] = maxf(H.hex_until[e], sim.time + 0.4)

## The knight of ice of a soul frost: walks to the enemy nearest to her and strikes it every 0.6 s (cx_ally, "knight").
func _ally(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var t := H.nearest(hero.x, hero.y, 420.0)
	var gx := hero.x
	var gy := hero.y
	if t >= 0:
		gx = H.x[t]
		gy = H.y[t]
	var dd := U.pdist(f["x"], f["y"], gx, gy)
	var a := U.pdir(f["x"], f["y"], gx, gy)
	if dd > 24.0:
		f["x"] += U.ldx(minf(dd - 20.0, 220.0 * U.DT), a)
		f["y"] += U.ldy(minf(dd - 20.0, 220.0 * U.DT), a)
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + f["every"]
	if t >= 0 and U.pdist(f["x"], f["y"], H.x[t], H.y[t]) < 90.0:
		f["strike"] = f["age"]
		var tx := H.x[t]
		var ty := H.y[t]
		for e in Form.around(H, tx, ty, f["r"] * 0.6):
			_hit(sim, e, f["dmg"], 2, f["x"], f["y"] - 10.0)
		sim.emit({"t": "rx_strike", "x": tx, "y": ty, "el": 1})

# ---------------------------------------------------------------- what the rest of the game asks

## Her pace from the reactions (rx_move_factor): the wings of light, 25 % faster.
func move_factor(sim) -> float:
	return 1.25 if wings_until > sim.time else 1.0

## The damage she takes from the reactions (rx_damage_taken): 25 % less inside a Finsternis.
func taken(sim) -> float:
	for f in fields:
		if f["kind"] == "eclipse" and f["age"] < f["dur"] and U.pdist(sim.hero.x, sim.hero.y, f["x"], f["y"]) < f["r"]:
			return 0.75
	return 1.0

## The element an enemy shows on its body (rx_status_el): its state while it holds, -1 none.
func state_of(sim, i: int) -> int:
	var H: Horde = sim.horde
	return H.rx_el[i] if H.rx_until[i] > sim.time else -1

## What the reactions show while they last: {id, x, y, look, el, ...} as Form.pictures (fx_abilities.gd).
func pictures(sim) -> Array:
	var out: Array = []
	for f in fields:
		var age: float = f["age"]
		var k := clampf(minf(age / 0.2, (float(f["dur"]) - age) / 0.3), 0.0, 1.0)
		var el: int = f["el"]
		match f["kind"]:
			"steam":    # thin grey wisps that take the world light, never a glowing field (style_colors steam)
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": f["kind"], "look": "steam", "r": f["r"], "k": k, "el": el})
			"magma", "spook", "grave", "eclipse":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": f["kind"], "look": "field", "r": f["r"], "k": k, "el": el, "core": true})
			"wings":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "wings", "look": "field", "r": 40.0, "k": k, "el": el, "core": true})
			"shard":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "shard", "dir": f["angle"], "look": "shot", "h": 14.0, "s": 0.6, "el": el, "lit": 0.25})
			"twist", "sandhose":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": f["kind"], "k": k, "look": "ring", "arcs": 3 if f["kind"] == "twist" else 4, "arc": 50.0, "rr": f["r"],
					"sq": 0.6, "rot": age * 600.0, "dur": f["dur"], "age": age, "el": el})
			"cloud":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "cloud", "look": "shot", "h": 165.0, "s": 2.6 * k, "lit": 0.6, "el": el})
			"crystal":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "crystal", "k": k, "look": "shot", "h": 22.0, "s": 1.6 * k, "el": el})
				out.append({"id": f["id"] + 50000, "x": f["x"], "y": f["y"], "look": "field", "r": f["r"] * 0.35, "k": k, "el": el, "core": true})
			"ally":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "ally", "k": k, "look": "shot", "h": 24.0, "s": 1.2 * k, "el": el})
	for p in pillars:
		var t: float = p["t"]
		out.append({"id": p["id"], "x": p["x"], "y": p["y"], "rx": "pillar", "look": "rock", "r": 16.0, "k": clampf(minf(t, 5.0 - t) / 0.3, 0.0, 1.0), "el": 1})
	var hero: Hero = sim.hero
	for s in sparks:
		var u := clampf(float(s["age"]) / float(s["dur"]), 0.0, 1.0)
		if u < 1.0:
			out.append({"id": s["id"], "x": lerpf(s["x"], hero.x, u), "y": lerpf(s["y"], hero.y, u), "rx": "spark", "look": "shot", "h": 24.0 + sin(u * PI) * 26.0, "s": 0.7, "el": 5})
	for j in jumps:
		var u := clampf(float(j["age"]) / float(j["dur"]), 0.0, 1.0)
		out.append({"id": j["id"], "x": lerpf(j["x"], j["tx"], u), "y": lerpf(j["y"], j["ty"], u), "rx": "jump", "look": "shot", "h": 20.0 + sin(u * PI) * 40.0, "s": 0.8, "el": 6})
	return out

## Numbers that change with every difference (two runs with the same seed must agree).
func state() -> Array:
	return [fired, pending.size(), fields.size(), pillars.size(), jumps.size(), snappedf(wings_until, 0.001)]
