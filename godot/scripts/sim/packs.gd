class_name Packs
extends RefCounted
## Prototype of the test room (user 25.12.2026, docs/Design/Progression & Builds.md "Probe: ein Zauber je Hieb"): the
## hit is the clock of the abilities. Every hit of the Samurai throws exactly one of them, hit 1 the one on place 1,
## hit 2 that on place 2, hit 3 that on place 3; none has a cooldown of its own any more. How long a hit takes follows
## from the weight of its ability, and that time is the wind-up. Three hits that land make a strike of its own, the
## Ladungshieb: it throws the ability of its package in the pattern (Muster) of the package, three side by side, again
## and again, or all around her. The third package ends with the finale: all three abilities at once.
## With nobody in reach of the blade she strikes into the air at whom the ability reaches; that gives no charge.
## The second orb of an ability colours the Ladungshieb (user 25.12.2026, "Ladungshieb faerben"): the hits go on throwing
## the ability itself, the Ladungshieb throws it and its version in the element of that orb by turns (Feuerball,
## Eisblume, Feuerball), and in the finale that version flies. It throws no more than without the orb, and the orb sets
## nothing off by itself here (Reactions.hit).
## Nothing of this runs unless Heavy.packs is set (option hiebe, key H of the test room): the game itself is unchanged.

const MUSTER: Array[String] = ["faecher", "echo", "rundum"]
const MUSTER_NAMES := {"faecher": "Faecher", "echo": "Echo", "rundum": "Rundum"}
const NEED := 3                   # hits that landed until the Ladungshieb
## The three hits of each package and its last strike as rows of Heavy.TABLE (pose sheet, arc, hit-stop).
const HITS := [[1, 2, 3], [4, 5, 3], [7, 8, 3]]
const LAST: Array[int] = [6, 6, 9]
## First values, open until the user has played them: the steps a hit takes by the weight of its ability. The weight
## is the cooldown the ability has in the game (steps).
const LIGHT := 48.0
const MEDIUM := 72.0
const HEAVY := 108.0
const LIGHT_UNTIL := 90.0
const MEDIUM_UNTIL := 150.0
const BARE := 60.0                # a hit without any ability
const FINALE := 150.0
const SHORTEST := 30.0
const WHIRL := 240.0              # the Klingenwirbel turns on by itself: one throw lasts four seconds
const ECHO_GAP := 18              # steps between the three casts of the Echo
const ECHO_MORE := 2
const AHEAD := 160.0              # nobody left to aim at: the Ladungshieb goes off this far ahead of her
const FAN := {"geschoss": 22.0, "strahl": 20.0, "faecher": 38.0, "welle": 46.0}     # degrees between the three
const ROUND := {"geschoss": 8, "strahl": 8, "faecher": 6, "welle": 5, "kette": 6, "nova": 6, "beschwoerung": 4}
const ROUND_ELSE := 6
const SUMMON_GAP := 60.0

var pack := 0                     # the package that comes next or runs: 0-2
var step := 0                     # its next hit: 0-2
var points := 0                   # hits of it that landed
var muster: Array[String] = ["faecher", "rundum"]   # of package 1 and 2; package 3 has the finale
## The running strike: pack, hit (0-2, 3 the Ladungshieb or the finale), forms (what it throws), k (row of the table),
## steps, reach (how far it looks for its target), landed.
var now := {}
var gather := 0.0
var later: Array = []             # the Echo: [steps left, form, values]
var twins := {}                   # ability with a second orb of another element -> its version in that element
var orbs_were := PackedInt32Array()     # the containers before the test room filled them

static func put(sim, on: bool) -> void:
	var old: Packs = sim.heavy.packs
	sim.heavy.packs = Packs.new() if on else null
	sim.abilities.mix = sim.heavy.packs
	if old != null and not old.orbs_were.is_empty():
		sim.elements.orbs = old.orbs_were
	if on:
		sim.heavy.packs.refresh(sim)

## Keeps the second versions with their abilities (same rank, same choices). In the test room no container runs dry.
func refresh(sim) -> void:
	var A: Array = sim.abilities.active
	for f: Form in twins.keys():
		if not A.has(f) or (twins[f] as Form).el != f.el2:
			twins.erase(f)
	for f: Form in A:
		if f.el2 < 0 or f.el2 == f.el:
			continue
		if not twins.has(f):
			var t := Abilities.make(Abilities.fassung(f.id, f.el2))
			t.mixed_in = true
			t.picks = sim.abilities.picks_of(t.id)
			twins[f] = t
		(twins[f] as Form).rank = f.rank
	if sim.room != null:
		if orbs_were.is_empty():       # the title switches the prototype on before there is a room
			orbs_were = sim.elements.orbs.duplicate()
		for el in Elements.COUNT:
			sim.elements.orbs[el] = maxi(1, sim.elements.orbs[el])

## The version of f that the last strike of a package mixes in, null without one.
func twin(f: Form) -> Form:
	return twins.get(f)

## Is throw i of a pattern the second version's: the middle one of the Faecher, else every other one?
static func second(i: int, fan: bool) -> bool:
	return i == 0 if fan else i % 2 == 1

## The pattern of package p goes on to the next one (a click on it).
func turn(p: int) -> void:
	if p < muster.size():
		muster[p] = MUSTER[(MUSTER.find(muster[p]) + 1) % MUSTER.size()]

# ---------------------------------------------------------------- what comes next

## The ability of hit s: with fewer than three the places start over (one: every hit; two: 1-2-1).
func spell(sim, s: int) -> Form:
	var A: Array = sim.abilities.active
	return null if A.is_empty() or not sim.abilities.enabled else A[(s % 3) % A.size()]

## What the last strike of package p throws: its own ability, the finale all of them.
func last_forms(sim, p: int) -> Array:
	if p == 2:
		return sim.abilities.active.duplicate() if sim.abilities.enabled else []
	var f := spell(sim, p)
	return [] if f == null else [f]

func charged() -> bool:
	return points >= NEED

## Does the strike that runs, or else the next one, throw f?
func shows(sim, f: Form) -> bool:
	if not now.is_empty():
		return now["forms"].has(f)
	return last_forms(sim, pack).has(f) if charged() else spell(sim, step) == f

## How far f finds its target.
static func reach(f: Form, v: Dictionary) -> float:
	if f.id == 104 or f.id == 405:
		return float(v["radius"]) + AbilityData.rule("nova_wait")
	if f.key == "wirbel" and f.el == 3:
		return FormWirbel.WHIRL_R + 40.0
	return v["range"]

func _reaches(sim, f: Form) -> bool:
	return f != null and sim.horde.nearest(sim.hero.x, sim.hero.y, reach(f, f.values(sim))) >= 0

## Steps from the start of a hit with f to the start of the next one. What shortens cooldowns shortens the wind-up.
static func steps_of(sim, f: Form) -> float:
	if f == null:
		return BARE
	var base := float(AbilityData.entry(f.id)["cooldown"])
	var w := LIGHT if base <= LIGHT_UNTIL else (MEDIUM if base <= MEDIUM_UNTIL else HEAVY)
	return maxf(SHORTEST, w * float(f.values(sim)["cooldown"]) / base / _tick(sim))

static func _tick(sim) -> float:
	return 1.0 + sim.hero.cd_speed + (1.0 if sim.hero.desperate() else 0.0)

## The next strike begins when it finds someone (Heavy.step): first in the reach of the blade, else of the ability.
func start(sim, hv, as_counter: bool) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	var last := charged()
	var forms: Array = []
	if last:
		forms = last_forms(sim, pack)
		last = forms.is_empty() or forms.any(func(f): return _reaches(sim, f))   # else it waits, and the air hits go on
	var s := step
	if not last:
		for j in 3:                # a hit whose ability finds nobody leaves its turn to the next one
			if _reaches(sim, spell(sim, step + j)):
				s = (step + j) % 3
				break
		var f := spell(sim, s)
		forms = [] if f == null else [f]
	var k: int = LAST[pack] if last else HITS[pack][s]
	var far := float(Heavy.SHAPE[k - 1][0]) + 8.0
	var t := H.nearest(hero.x, hero.y, far)
	if t < 0:
		for f in forms:
			far = maxf(far, reach(f, f.values(sim)))
		t = H.nearest(hero.x, hero.y, far)
		if t < 0:
			return
	var n := FINALE * hero.spell_cdr / _tick(sim) if last and pack == 2 else steps_of(sim, forms[0] if not forms.is_empty() else null)
	now = {"pack": pack, "hit": NEED if last else s, "forms": forms, "k": k, "steps": n, "reach": far, "landed": false}
	gather = 0.0
	if last:
		points = 0
		step = 0
		pack = (pack + 1) % 3
	else:
		step = (s + 1) % 3
	hv._start(sim, t, as_counter)

## The lengths of the eight poses: blow and follow-through are short, all the rest is the held wind-up.
func frames(T: Dictionary) -> Array:
	var out: Array = []
	var hold: int = T["hold"]
	var S: Array = T["strokes"]
	var end: int = int(S[S.size() - 1]["pose"]) + 1
	var short: bool = now["steps"] < LIGHT
	var used := 0
	for i in 8:
		var n := (4 if short else 6) if i < hold else (3 if i <= end else 4)
		out.append(n)
		used += n if i != hold else 0
	out[hold] = maxi(4, roundi(now["steps"]) - used)
	return out

## The blade's share: the quick cuts of combo 2 are slow here and strike like the others, the finale as ever.
func factor(k: int) -> float:
	return Heavy.SHAPE[8][2] if k == 9 else 1.0

# ---------------------------------------------------------------- the strike

## Every step (Heavy.step): the casts of the Echo that are still to come; the running strike gathers its light.
func tick(sim, hv) -> void:
	refresh(sim)
	for i in range(later.size() - 1, -1, -1):
		var L: Array = later[i]
		L[0] -= 1
		if L[0] <= 0:
			later.remove_at(i)
			if sim.abilities.enabled and sim.hero.hp > 0.0 and sim.abilities.works(L[1]):
				_ahead(sim, L[1], L[2], hv.dir)
	if not hv.on:
		now = {}
		return
	if now.is_empty() or (now["forms"] as Array).is_empty() or hv.clock >= hv.strokes[0]["t0"] - 6.0:
		return
	if hv.clock >= gather:
		var q: float = clampf(hv.clock / maxf(1.0, hv.strokes[0]["t0"]), 0.0, 1.0)
		gather = hv.clock + (5.0 if now["hit"] == NEED else lerpf(12.0, 6.0, q))
		var F := colours()
		sim.emit({"t": "ab_pack_gather", "x": sim.hero.x, "y": sim.hero.y, "dir": hv.dir, "el": F[int(hv.clock / 6.0) % F.size()], "q": q, "last": now["hit"] == NEED})

## The elements of what the running strike throws.
func colours() -> Array:
	var out: Array = []
	for f: Form in now["forms"]:
		var t: Form = twin(f) if now["hit"] == NEED else null
		if t == null or now["pack"] < 2:
			out.append(f.el)
		if t != null:
			out.append(t.el)
	return out

## How far she turns after a target while she winds up (Heavy._blow).
func look(radius: float) -> float:
	return maxf(radius + 24.0, float(now.get("reach", 0.0)))

## The blade reached someone: the hit gives its charge, once.
func landed(sim) -> void:
	if now.is_empty() or now["landed"]:
		return
	now["landed"] = true
	if now["hit"] < NEED and points < NEED:
		points += 1
		sim.emit({"t": "charge", "n": points})

## Damage on her sets the running package back to its first hit, as in the game; a full charge stays.
func broken() -> void:
	if points < NEED and (now.is_empty() or now["hit"] < NEED):
		points = 0
		step = 0

## The blow goes off (its first stroke starts): now the abilities leave.
func release(sim, dir: float) -> void:
	if now.is_empty() or not sim.abilities.enabled:
		return
	var els: Array = []
	var last: bool = now["hit"] == NEED
	var pattern: String = muster[now["pack"]] if last and now["pack"] < 2 else ""
	for f: Form in now["forms"]:
		if sim.abilities.find(f.id) != f:
			continue                   # taken off its place while she wound up (list of the test room)
		var t: Form = twin(f) if last else null
		var both: Array = [f]
		if t != null and pattern == "":
			both = [t]                 # the finale: the second version flies
			t = null
		els.append((both[0] as Form).el)
		if t != null:
			els.append(t.el)
		if f.fused != 0 and sim.reactions.partner(f) != null:
			both.append(sim.reactions.partner(f))      # a fusion throws its two together
		for g: Form in both:
			var v := _values(sim, g)
			var m: Form = t if g == f else null
			if _whirls(g):
				if pattern != "":
					v["cooldown"] = WHIRL * (3.0 if m == null else 2.0)     # it runs round her in any case: longer
				_throw(sim, g, v)
				if m != null:
					_ahead(sim, m, _values(sim, m), dir)
			elif pattern == "":
				if not _throw(sim, g, v) and last:
					_ahead(sim, g, v, dir)
			else:
				_pattern(sim, g, v, pattern, dir, m)
	if els.is_empty():
		return
	sim.emit({"t": "ab_release", "x": sim.hero.x, "y": sim.hero.y, "dir": dir, "el": els[0], "els": els, "gap": 0})
	if last:
		sim.emit({"t": "ab_pack_burst", "x": sim.hero.x, "y": sim.hero.y, "dir": dir, "el": els[0], "els": els, "muster": pattern})

## The Klingenwirbel turns round her by itself, wherever it is thrown.
static func _whirls(f: Form) -> bool:
	return f.key == "wirbel" and f.el == 3

static func _values(sim, f: Form) -> Dictionary:
	var v := f.values(sim).duplicate()
	if _whirls(f):
		v["cooldown"] = WHIRL
	return v

func _throw(sim, f: Form, v: Dictionary) -> bool:
	if not f.cast(sim, v):
		return false
	f.casts += 1
	if f.chose("f_echo"):
		sim.abilities.echo_add(f, v)
	return true

## Thrown at the nearest enemy, with nobody there straight ahead of her.
func _ahead(sim, f: Form, v: Dictionary, dir: float) -> void:
	if not _throw(sim, f, v):
		_throw_at(sim, f, v, Vector2(sim.hero.x + U.ldx(AHEAD, dir), sim.hero.y + U.ldy(AHEAD, dir)))

## Thrown at a point of the ground: for the length of the cast an enemy without life stands there and is the target.
func _throw_at(sim, f: Form, v: Dictionary, at: Vector2) -> bool:
	var H: Horde = sim.horde
	H.forced = H.ghost(at.x, at.y)
	var ok := _throw(sim, f, v)
	H.forced = -1
	H.unghost()
	return ok

## Thrown as if she stood at `from`: what unfolds round her unfolds there.
func _throw_from(sim, f: Form, v: Dictionary, from: Vector2, dir: float) -> void:
	var H: Horde = sim.horde
	H.forced = H.ghost(from.x + U.ldx(24.0, dir), from.y + U.ldy(24.0, dir))
	if Abilities.cast_at(sim, f, v, from):
		f.casts += 1
		if f.chose("f_echo"):
			sim.abilities.echo_add(f, v, from)
	H.forced = -1
	H.unghost()

# ---------------------------------------------------------------- the patterns

## `m` is the second version of f (null without one): it takes its turns in the pattern (second).
func _pattern(sim, f: Form, v: Dictionary, pattern: String, dir: float, m: Form = null) -> void:
	var mv: Dictionary = v if m == null else _values(sim, m)
	if m == null:
		m = f
	if pattern == "echo":
		_ahead(sim, f, v, dir)
		for i in ECHO_MORE:
			later.append([ECHO_GAP * (i + 1), m, mv] if second(i + 1, false) else [ECHO_GAP * (i + 1), f, v])
		return
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var me := Vector2(hero.x, hero.y)
	var fan := pattern == "faecher"
	var n: int = 3 if fan else int(ROUND.get(f.key, ROUND_ELSE))
	var t := H.nearest(hero.x, hero.y, reach(f, v))
	var goal := Vector2(H.x[t], H.y[t]) if t >= 0 else me + Vector2(U.ldx(AHEAD, dir), U.ldy(AHEAD, dir))
	var aim := U.pdir(me.x, me.y, goal.x, goal.y)
	if f.key == "kette":
		# a chain needs someone to hold on to: each takes another enemy, with too few of them they share
		var T := Form.near_list(H, hero.x, hero.y, v["range"], n, t) if t >= 0 else []
		if T.is_empty():
			return
		var ids: Array = T.map(func(i): return H.ids[i])
		for i in (n if fan else clampi(ids.size(), 3, n)):
			H.forced = H.index_of(ids[i % ids.size()])
			_throw(sim, m if second(i, fan) else f, mv if second(i, fan) else v)
		H.forced = -1
		return
	for i in n:
		var two := second(i, fan)
		var g: Form = m if two else f
		var w: Dictionary = mv if two else v
		var round_her := g.key == "beschwoerung" or Reactions.around(g.id)
		var r: float = SUMMON_GAP if g.key == "beschwoerung" else float(w["radius"])
		var side := 0.0 if i == 0 else (-1.0 if i == 1 else 1.0)       # the fan: the middle, left, right
		var a := aim + (0.0 if fan else i * 360.0 / n)
		if round_her:
			var p := me + (Vector2(U.ldx(r * side, aim + 90.0), U.ldy(r * side, aim + 90.0)) if fan else Vector2(U.ldx(r, a), U.ldy(r, a)))
			_throw_from(sim, g, w, p, a)
		elif FAN.has(g.key):
			var d := clampf(me.distance_to(goal), 60.0, w["range"])
			if fan:
				a += side * float(FAN[g.key])
			_throw_at(sim, g, w, me + Vector2(U.ldx(d, a), U.ldy(d, a)))
		elif fan:
			_throw_at(sim, g, w, goal + Vector2(U.ldx(r * 1.7 * side, aim + 90.0), U.ldy(r * 1.7 * side, aim + 90.0)))
		else:
			var d := maxf(me.distance_to(goal), r * 1.8)
			_throw_at(sim, g, w, me + Vector2(U.ldx(d, a), U.ldy(d, a)))
