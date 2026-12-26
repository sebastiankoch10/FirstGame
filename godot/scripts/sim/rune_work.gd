class_name RuneWork
extends RefCounted
## What the runes do (Runes has their names, sockets and windows). They work together: Faecher and Echo fly out in three
## directions and come back, Riese makes all of it larger.
## On an attack: Faecher (three side by side), Echo (what flew comes back, what struck a place strikes it again), Salve
## (three times shortly after another), Rundum (all around her), Splitter (whoever is hit bursts into three small shots),
## Spur (its way burns on), Sprung (from whoever is hit it leaps on), Sog (whoever stands near a hit is drawn together),
## Zuender (who dies of it bursts), Riese (larger and harder), Ausweichen and Vergeltung (thrown once more when she
## dodges perfectly, when she is struck), Blut (hits heal a little), Schutz (hits give a small shell).
## On the ability that protects her eight of them: Echo (what it does comes again at half strength), Sog, Zuender (who
## falls near her bursts), Riese, Ausweichen and Vergeltung (it works at once, Form.act), Blut, Schutz.

## First values (user 26.12.2026: allowed for the runes). The throw at her target keeps its whole damage with a Faecher or
## a Rundum, what they add deals this part of it: a rune never makes the blow on a single boss weaker.
const ADDS := {"faecher": 0.4, "rundum": 0.28}
const EACH := 0.5                 # each of the three of a Salve
const BACK := 0.5                 # the way back, the second strike, what a protecting ability does again
const SPLIT := 0.45               # one small shot of a hit
const BURN := 0.3                 # a strike of the track, every half second
const HOP := 0.4                  # a hit of the Sprung
const BLAST := 0.7                # the burst of who died, part of the blow that felled it
const GIANT := 1.25               # Riese: damage, life of a shell, heal
const GIANT_R := 1.35             # and its size
const LEECH := 0.004              # Blut: part of her life per enemy hit, at most LEECH_S of it a second
const LEECH_S := 0.012
const SHELL := 0.008              # Schutz: part of her life per enemy hit, at most SHELL_MAX of it at once
const SHELL_MAX := 0.10
const SHELL_S := 3.0              # seconds the shell stays after the last hit
const WHIRL_MORE := 0.35          # the Klingenwirbel runs round her in any case: a rune of direction makes it stronger
const SALVE_GAP := 14             # steps between the three of a Salve
const SALVE_MORE := 2
const ECHO_WAIT := 26             # steps until what does not fly strikes again
const SPLIT_MAX := 6              # so many enemies burst per throw
const HOP_MAX := 3                # so many leaps start per throw, each to so many enemies
const HOPS := 3
const PULL_MAX := 2               # so many places a throw draws together
const PULL_R := 150.0
const PULL_S := 0.4
const PULL_SPEED := 300.0         # units a second, not elites and bosses
const PULL_NEAR := 26.0           # they stand this close at last
const BLAST_MAX := 6              # so many bursts per throw
const BLAST_R := 74.0
const BLAST_WAIT := 6
const NEAR := 150.0               # Zuender on the protecting ability: who falls this near her
const EXTRA := {"ausweichen": 1.0, "vergeltung": 3.0}     # not again within these seconds
const ACT_GAP := 1.2              # what a protecting ability does counts for Sog once in this time
const TRACK_STEP := 52.0          # a flight leaves a spot of its track this often
const TRACK_S := 2.6              # seconds a spot lasts
const AHEAD := 200.0
const SIDE := {"geschoss": 22.0, "strahl": 20.0, "faecher": 38.0, "welle": 46.0}     # degrees between the three of the Faecher
const ROUND := {"geschoss": 8, "strahl": 8, "faecher": 6, "welle": 5, "kette": 6, "nova": 6, "beschwoerung": 4}     # throws of the Rundum
const ROUND_ELSE := 6
const SUMMON_GAP := 60.0
const FEWER := 0.6                # Rundum with Salve: each of the three throws fewer, turned against the last
enum { FLY, LINE, GROUND, AROUND, CHAIN }

var parts := {}                   # ability -> FormRune: its small shots, leaps, bursts and its track
var pulls: Array = []             # places that draw enemies together: {x, y, left}
var shell := 0.0                  # Schutz: what the small shell still takes
var shell_t := 0.0
var _late: Array = []             # {n (steps left), f, v, what ("volley", "chain", "back", "hit", "heal", "blast"), ...}
var _air: Array = []              # flights watched for Echo and Spur: {f, v, shot, id, x, y, lx, ly, back, track, still}
var _left := {}                   # ability -> what its last throw may still do: {splitter, sprung, sog, zuender, seen}
var _next := {}                   # "rune:id" -> second before which it does not work again (Ausweichen, Vergeltung, Sog)
var _blood := 0.0                 # Blut: heal gathered, given twice a second; what it may still give this second
var _blood_left := 0.0
var _blood_f: Form = null
var _asked: Array[String] = []    # Ausweichen, Vergeltung: asked for in this step (a blow falls in the middle of the horde's step)
var _echo := false                # what happens right now is the Echo of a protecting ability: it does not come again

# ---------------------------------------------------------------- what the runes do

## The values of an ability with the rune Riese: larger, and what it does is heavier.
static func giant(v: Dictionary) -> Dictionary:
	var w := v.duplicate()
	for k in ["radius", "width", "length", "splash"]:
		if w.has(k):
			w[k] *= GIANT_R
	for k in ["damage", "capacity", "heal", "hp", "slam", "regen", "share", "part", "mend"]:
		if w.has(k):
			w[k] *= GIANT
	if w.has("reduce"):
		w["reduce"] = minf(0.8, w["reduce"] * GIANT)
	return w

## How an ability travels: it flies, goes out from her in a direction, strikes a place, unfolds round her or jumps from
## enemy to enemy.
static func kind_of(f: Form) -> int:
	match f.key:
		"geschoss":
			return GROUND if f.el == 2 else FLY       # the Donnerkeil falls from the sky
		"strahl", "welle", "faecher":
			return LINE
		"kette":
			return CHAIN
		"nova", "beschwoerung":
			return AROUND
	return AROUND if Reactions.around(f.id) else GROUND

## What one throw keeps of the damage with these runes.
static func share(f: Form) -> float:
	var k := 1.0
	if Throws.whirls(f):
		return 1.0 + WHIRL_MORE * f.runes.filter(func(r): return r in ["faecher", "echo", "salve", "rundum"]).size()
	if f.runes.has("salve") and not (f.key == "flaeche" and f.el == 0):     # fires on one spot burn as one
		k *= EACH
	return k

## What ability f is with these runes, in words and numbers: label -> value (the windows put before and after side by side).
## damage: that of one throw of it without a rune.
static func says(f: Form, runes: Array, damage: float) -> Dictionary:
	var big := GIANT if runes.has("riese") else 1.0
	var out := {}
	if f.active:
		var whirl := Throws.whirls(f)
		var turns := runes.filter(func(r): return r in ["faecher", "echo", "salve", "rundum"]).size() if whirl else 0
		var fires := f.key == "flaeche" and f.el == 0
		var each := (1.0 + WHIRL_MORE * turns) * (EACH if runes.has("salve") and not whirl and not fires else 1.0) * big
		out["Schaden"] = ("%d x " % (SALVE_MORE + 1) if runes.has("salve") and not whirl else "") + "%d" % roundi(damage * each)
		if not whirl:
			var all := runes.has("rundum")
			var fan := runes.has("faecher")
			var n := 1
			if all:
				n = int(ROUND.get(f.key, ROUND_ELSE))
				if runes.has("salve") and kind_of(f) != CHAIN:
					n = maxi(3, ceili(n * FEWER))
			if fan:
				n += 2 if not all or kind_of(f) != CHAIN else 3
			var parts_of: Array = []
			if all:
				parts_of.append(roundi(ADDS["rundum"] * 100.0))
			if fan:
				parts_of.append(roundi(ADDS["faecher"] * 100.0))
			out["Ketten" if kind_of(f) == CHAIN else "Richtungen"] = "1" if n == 1 else "%d, weitere je %s %%" % [n, " bis ".join(parts_of)]
			out["Kommt zurueck"] = "mit %d %% Schaden" % roundi(BACK * 100.0) if runes.has("echo") else "nein"
		out["Splitter je Treffer"] = "3, je %d %%" % roundi(SPLIT * 100.0) if runes.has("splitter") else "0"
		out["Spruenge je Treffer"] = "%d, je %d %%" % [HOPS, roundi(HOP * 100.0)] if runes.has("sprung") else "0"
		out["Brennende Spur"] = "%.1f s" % TRACK_S if runes.has("spur") else "keine"
	else:
		out["Wirkung"] = "%d %%" % roundi(big * 100.0)
		out["Wirkt noch einmal"] = "halb so stark" if runes.has("echo") else "nein"
	out["Groesse"] = "%d %%" % roundi((GIANT_R if runes.has("riese") else 1.0) * 100.0)
	out["Zieht zusammen"] = "ja" if runes.has("sog") else "nein"
	out["Explosion beim Tod"] = "%d %% Schaden" % roundi(BLAST * 100.0) if runes.has("zuender") else "keine"
	out["Perfekt ausgewichen"] = "wirkt extra" if runes.has("ausweichen") else "nichts"
	out["Getroffen werden"] = "wirkt extra" if runes.has("vergeltung") else "nichts"
	out["Heilung je Treffer"] = "%.1f %% Leben" % (LEECH * 100.0) if runes.has("blut") else "0"
	out["Schild je Treffer"] = "%.1f %% Leben" % (SHELL * 100.0) if runes.has("schutz") else "0"
	return out

static func _less(v: Dictionary, k: float) -> Dictionary:
	var w := v.duplicate()
	w["damage"] = maxf(1.0, float(v["damage"]) * k)
	return w

func throw(sim, f: Form, dir: float) -> void:
	_left[f] = {"splitter": SPLIT_MAX, "sprung": HOP_MAX, "sog": PULL_MAX, "zuender": BLAST_MAX, "seen": {}}
	var v := _less(Throws.values(sim, f), share(f))
	if Throws.whirls(f):
		Throws.once(sim, f, v)
		if f.runes.has("spur"):
			_spot(sim, f, v, sim.hero.x, sim.hero.y, 70.0)
		return
	_volley(sim, f, v, dir, 0)
	if f.runes.has("salve"):
		for n in SALVE_MORE:
			_late.append({"n": SALVE_GAP * (n + 1), "f": f, "v": v, "what": "volley", "k": n + 1})

## One of the throws of ability f; k: which one of a Salve.
func _volley(sim, f: Form, v: Dictionary, dir: float, k: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var me := Vector2(hero.x, hero.y)
	var fan := f.runes.has("faecher")
	var all := f.runes.has("rundum")
	var kind := kind_of(f)
	var reach := Throws.reach(f, v)
	var t := H.nearest(me.x, me.y, reach)
	if not fan and not all and not f.runes.has("echo") and not f.runes.has("spur"):
		Throws.ahead(sim, f, v, dir)            # nothing to aim: the ability chooses its enemies itself
		return
	if t >= 0 and kind == GROUND and not fan and not all:
		t = Form.dense(H, me.x, me.y, reach, maxf(40.0, v["radius"]))
	if kind == CHAIN:
		_chains(sim, f, v, t, fan, all, dir)
		return
	var goal := Vector2(H.x[t], H.y[t]) if t >= 0 else me + _way(AHEAD, dir)
	var aim := U.pdir(me.x, me.y, goal.x, goal.y)
	var far := clampf(me.distance_to(goal), 60.0, maxf(60.0, v["range"]))
	var r: float = SUMMON_GAP if f.key == "beschwoerung" else maxf(30.0, v["radius"])
	if not fan and not all:
		_one(sim, f, v, kind, me if kind == AROUND else goal, aim, kind == AROUND or kind == FLY)
		return
	var hid: int = H.ids[t] if t >= 0 else -1     # the throw at her target holds on to it
	var n := 0
	if all:
		n = int(ROUND.get(f.key, ROUND_ELSE))
		if f.runes.has("salve"):
			n = maxi(3, ceili(n * FEWER))
		for i in n:
			var a := aim + (i + (k / 3.0 if i > 0 else 0.0)) * 360.0 / n
			var w := v if i == 0 else _less(v, ADDS["rundum"])
			match kind:
				AROUND:
					_one(sim, f, w, kind, me if i == 0 else me + _way(r, a), a, i == 0)
				GROUND:
					_one(sim, f, w, kind, goal if i == 0 else me + _way(maxf(me.distance_to(goal), r * 1.8), a), a, false, hid if i == 0 else -1)
				_:
					_one(sim, f, w, kind, me + _way(far, a), a, false, hid if i == 0 else -1)
	if fan:
		for side: float in ([-0.5, 0.5] if all else [0.0, -1.0, 1.0]):
			var w := v if side == 0.0 else _less(v, ADDS["faecher"])
			match kind:
				AROUND:
					_one(sim, f, w, kind, me + _way(r * side, aim + 90.0), aim, side == 0.0)
				GROUND:
					_one(sim, f, w, kind, goal + _way(r * 1.7 * side, aim + 90.0), aim, false, hid if side == 0.0 else -1)
				_:
					var a := aim + side * float(SIDE.get(f.key, 24.0))
					_one(sim, f, w, kind, me + _way(far, a), a, false, hid if side == 0.0 else -1)

static func _way(d: float, a: float) -> Vector2:
	return Vector2(U.ldx(d, a), U.ldy(d, a))

## Chains need someone to hold on to: each takes another enemy, with too few of them they share.
func _chains(sim, f: Form, v: Dictionary, t: int, fan: bool, all: bool, dir: float) -> void:
	var H: Horde = sim.horde
	if t < 0:
		Throws.ahead(sim, f, v, dir)
		return
	var n := (3 if fan else (0 if all else 1)) + (int(ROUND["kette"]) if all else 0)
	var ids: Array = Form.near_list(H, sim.hero.x, sim.hero.y, v["range"], n, t).map(func(i): return H.ids[i])
	_chain(sim, f, v, ids[0])
	for i in range(1, clampi(ids.size(), 3, n) if n > 1 else 1):
		# one after the other, a step apart: each looks for up to thirty enemies, all at once the picture would stand still
		_late.append({"n": i, "f": f, "what": "chain", "v": _less(v, ADDS["faecher" if fan and i < 3 else "rundum"]), "eid": ids[i % ids.size()]})

## One chain, begun at enemy eid; who fell in the meantime starts none.
func _chain(sim, f: Form, v: Dictionary, eid: int) -> void:
	var H: Horde = sim.horde
	var e := Form.alive(H, eid)
	if e < 0:
		return
	var p := Vector2(H.x[e], H.y[e])
	H.forced = e
	Throws.once(sim, f, v)
	H.forced = -1
	_after(sim, f, v, CHAIN, p, U.pdir(sim.hero.x, sim.hero.y, p.x, p.y))

## A single throw: at point p of the ground, for what unfolds round her: there. own: as she throws it without runes;
## hid: the enemy it is for.
func _one(sim, f: Form, v: Dictionary, kind: int, p: Vector2, a: float, own: bool = false, hid: int = -1) -> void:
	var e: int = sim.horde.index_of(hid) if hid >= 0 else -1
	var first := f.next_thing
	var first_shot: int = (f as FormGeschoss).next_shot if f is FormGeschoss else 0
	if own:
		Throws.ahead(sim, f, v, a)              # round herself; a single shot chooses its enemies itself
	elif kind == AROUND:
		Throws.from(sim, f, v, p, a)
	elif e >= 0:
		sim.horde.forced = e
		Throws.once(sim, f, v)
		sim.horde.forced = -1
	else:
		Throws.at(sim, f, v, p)
	if kind == FLY:
		_watch(sim, f, v, first, first_shot, f.runes.has("echo"))
	else:
		_after(sim, f, v, kind, p, a, own)

## What follows a throw that does not fly: it strikes once more, its place burns on.
func _after(sim, f: Form, v: Dictionary, kind: int, p: Vector2, a: float, own: bool = false) -> void:
	if f.runes.has("echo"):
		var end := p
		if kind == LINE:                 # it comes back from the end of its way
			end = Vector2(sim.hero.x, sim.hero.y) + _way(clampf(float(v["range"]) * 0.8, 120.0, 320.0), a)
		_late.append({"n": ECHO_WAIT, "f": f, "v": _less(v, BACK), "what": "back", "kind": kind, "p": end, "a": a, "own": own})
	if f.runes.has("spur"):
		if kind == LINE:
			var d := 60.0
			while d <= minf(300.0, v["range"]):
				_spot(sim, f, v, sim.hero.x + U.ldx(d, a), sim.hero.y + U.ldy(d, a))
				d += 80.0
		else:
			_spot(sim, f, v, p.x, p.y, clampf(float(v["radius"]) * 0.7, 40.0, 80.0))

## The shots and things ability f has thrown since are followed for Echo and Spur. Of several that left together the first
## brings the way back: it is a whole throw again.
func _watch(sim, f: Form, v: Dictionary, first: int, first_shot: int, back: bool) -> void:
	var track := f.runes.has("spur")
	if not back and not track:
		return
	if f is FormGeschoss:
		for s in (f as FormGeschoss).shots:
			if s["id"] >= first_shot:
				_air.append(_flight(sim, f, v, true, s, back, track))
				back = false
	for t in f.things:
		if t["id"] >= first and t.get("look", "") in ["shot", "rock"]:
			_air.append(_flight(sim, f, v, false, t, back, track))
			back = false

static func _flight(sim, f: Form, v: Dictionary, shot: bool, s: Dictionary, back: bool, track: bool) -> Dictionary:
	return {"f": f, "v": v, "shot": shot, "id": s["id"], "x": s["x"], "y": s["y"], "lx": sim.hero.x, "ly": sim.hero.y, "back": back, "track": track, "still": 0}

## Every step (Sim.step, after the abilities): the rest of a Salve, second strikes, flights, what draws together, the
## heal and the small shell of the hits.
func step(sim) -> void:
	_keep_parts(sim)
	shell_t = maxf(0.0, shell_t - U.DT)
	if shell_t <= 0.0:
		shell = 0.0
	if sim.hero.hp > 0.0:
		_extras(sim)
		_run_late(sim)
		_fly(sim)
		_pull(sim)
		_bleed(sim)

func _run_late(sim) -> void:
	var due: Array = []
	for i in range(_late.size() - 1, -1, -1):
		_late[i]["n"] -= 1
		if _late[i]["n"] <= 0:
			due.push_front(_late[i])
			_late.remove_at(i)
	for L in due:
		var f: Form = L["f"]
		if not sim.abilities.enabled or not sim.abilities.works(f):
			continue
		match String(L["what"]):
			"volley":
				_volley(sim, f, L["v"], sim.hero.attack_direction, L["k"])
				sim.emit({"t": "ab_release", "x": sim.hero.x, "y": sim.hero.y, "dir": sim.hero.attack_direction, "el": f.el, "els": [f.el], "gap": 0, "echo": true})
			"chain":
				_chain(sim, f, L["v"], L["eid"])
			"back":
				_strike_again(sim, f, L)
			"blast":
				part(sim, f).blast(sim, L["x"], L["y"], BLAST_R * (GIANT_R if f.runes.has("riese") else 1.0), L["d"])
			"hit":                       # the Echo of a protecting ability
				var i := Form.alive(sim.horde, L["eid"])
				if i >= 0:
					_echo = true
					f.dmg(sim, i, L["d"], L["dir"])
					_echo = false
			"heal":
				_echo = true
				f.heal(sim, L["d"])
				_echo = false
			"shell":
				(f as FormSchild).fill(sim, L["d"])

func _strike_again(sim, f: Form, L: Dictionary) -> void:
	var p: Vector2 = L["p"]
	var me := Vector2(sim.hero.x, sim.hero.y)
	sim.emit(f.tag("rune_back", {"x": p.x, "y": p.y, "tx": me.x, "ty": me.y} if int(L["kind"]) == LINE else {"x": p.x, "y": p.y}))
	match int(L["kind"]):
		LINE:
			Throws.send(sim, f, L["v"], p, me)
		CHAIN:
			if Throws.there(sim, f, L["v"], p):      # from where it struck on to those round it
				f.casts += 1
		AROUND:
			if L["own"]:
				Throws.ahead(sim, f, L["v"], L["a"])
			else:
				Throws.from(sim, f, L["v"], p, L["a"])
		_:
			Throws.at(sim, f, L["v"], p)

## Follows what flies: it leaves its track, and where its flight ends the way back begins.
func _fly(sim) -> void:
	if _air.is_empty():
		return
	var live := {}                    # ability -> [shots by id, things by id]
	for w in _air:
		var f: Form = w["f"]
		if live.has(f):
			continue
		var S := {}
		var T := {}
		if f is FormGeschoss:
			for s in (f as FormGeschoss).shots:
				S[s["id"]] = s
		for t in f.things:
			if t.get("look", "") in ["shot", "rock"]:
				T[t["id"]] = t
		live[f] = [S, T]
	var ended: Array = []
	for i in range(_air.size() - 1, -1, -1):
		var w: Dictionary = _air[i]
		var s = live[w["f"]][0 if w["shot"] else 1].get(w["id"])
		if s != null:
			w["still"] = w["still"] + 1 if absf(s["x"] - w["x"]) + absf(s["y"] - w["y"]) < 0.5 else 0
			w["x"] = s["x"]
			w["y"] = s["y"]
			if w["track"] and U.pdist(w["x"], w["y"], w["lx"], w["ly"]) >= TRACK_STEP:
				w["lx"] = w["x"]
				w["ly"] = w["y"]
				_spot(sim, w["f"], w["v"], w["x"], w["y"] + (10.0 if w["shot"] else 0.0))
		if s == null or w["still"] > 8:
			_air.remove_at(i)
			if w["back"]:
				ended.push_front(w)
	for w in ended:
		_return(sim, w)

func _return(sim, w: Dictionary) -> void:
	var f: Form = w["f"]
	if not sim.abilities.enabled or not sim.abilities.works(f):
		return
	var from := Vector2(w["x"], w["y"] + (10.0 if w["shot"] else 0.0))
	var to := Vector2(sim.hero.x, sim.hero.y)
	if from.distance_to(to) < 70.0:       # it ended at her: it flies out once more
		var t: int = sim.horde.nearest(from.x, from.y, w["v"]["range"])
		if t < 0:
			return
		to = Vector2(sim.horde.x[t], sim.horde.y[t])
	var first := f.next_thing
	var first_shot: int = (f as FormGeschoss).next_shot if f is FormGeschoss else 0
	Throws.send(sim, f, _less(w["v"], BACK), from, to)
	if f is FormGeschoss:                 # the picture: a light in the colour of the rune flies home with them
		for s in (f as FormGeschoss).shots:
			if s["id"] >= first_shot:
				s["home"] = true
	for t in f.things:
		if t["id"] >= first:
			t["home"] = true
	sim.emit(f.tag("rune_back", {"x": from.x, "y": from.y}))
	_watch(sim, f, _less(w["v"], BACK), first, first_shot, false)

## Ability f hit enemy i (Form.dmg) with `amount` before its factors. What its runes make of the hit: each enemy counts
## once a throw, and a throw sets off only a few of each.
func hit(sim, f: Form, i: int, amount: float, dir: float) -> void:
	var R := f.runes
	var H: Horde = sim.horde
	if R.has("blut"):
		_blood = minf(_blood + LEECH * sim.hero.max_hp, LEECH_S * sim.hero.max_hp)
		_blood_f = f
	if R.has("schutz"):
		_harden(sim, SHELL)
	if not f.active:
		_acted(sim, f, H.x[i], H.y[i])
		if R.has("echo") and not _echo and H.hp[i] > 0.0:
			_late.append({"n": ECHO_WAIT, "f": f, "what": "hit", "eid": H.ids[i], "d": amount * BACK, "dir": dir})
		return
	var L: Dictionary = _left.get(f, {})
	if L.is_empty():
		return
	if H.hp[i] <= 0.0 and R.has("zuender") and _spend(L, "zuender"):
		_late.append({"n": BLAST_WAIT, "f": f, "what": "blast", "x": H.x[i], "y": H.y[i], "d": maxf(1.0, amount * BLAST)})
	if L["seen"].has(H.ids[i]) or not (R.has("splitter") or R.has("sprung") or R.has("sog")):
		return
	L["seen"][H.ids[i]] = true
	if R.has("splitter") and _spend(L, "splitter"):
		part(sim, f).burst(H.x[i], H.y[i], dir, maxf(1.0, amount * SPLIT), H.ids[i])
		sim.emit(f.tag("rune_split", {"x": H.x[i], "y": H.y[i], "dir": dir}))
	if R.has("sprung") and _spend(L, "sprung"):
		part(sim, f).leap(sim, H.x[i], H.y[i], maxf(1.0, amount * HOP), H.ids[i], HOPS)
	if R.has("sog") and _spend(L, "sog"):
		draw(sim, f, H.x[i], H.y[i])

static func _spend(L: Dictionary, r: String) -> bool:
	if L[r] <= 0:
		return false
	L[r] -= 1
	return true

# ---------------------------------------------------------------- the ability that protects her

## It did something at (x, y): with Sog whoever stands there is drawn together, now and then.
func _acted(sim, f: Form, x: float, y: float) -> void:
	if f.runes.has("sog") and _ready(sim, f, "sog", ACT_GAP):
		draw(sim, f, x, y)

func _ready(sim, f: Form, r: String, gap: float) -> bool:
	var k := "%s:%d" % [r, f.id]
	if float(_next.get(k, -1.0)) > sim.time:
		return false
	_next[k] = sim.time + gap
	return true

## It healed her by `amount` (Form.heal).
func healed(sim, f: Form, amount: float) -> void:
	if f.active or _echo or amount <= 0.0:
		return
	if f.runes.has("echo") and amount >= 1.0:
		_late.append({"n": ECHO_WAIT, "f": f, "what": "heal", "d": amount * BACK})
	if f.runes.has("schutz"):
		_harden(sim, minf(SHELL_MAX * 0.5, amount * 0.5 / maxf(1.0, sim.hero.max_hp)))
	_near(sim, f)

## It took `amount` of a blow (Abilities.absorb).
func guarded(sim, f: Form, amount: float) -> void:
	if amount <= 0.0:
		return
	if f.runes.has("echo") and f is FormSchild:
		_late.append({"n": ECHO_WAIT, "f": f, "what": "shell", "d": amount * BACK})
	if f.runes.has("blut"):
		_blood = minf(_blood + LEECH * 2.0 * sim.hero.max_hp, LEECH_S * sim.hero.max_hp)
		_blood_f = f
	if f.runes.has("schutz"):
		_harden(sim, SHELL * 2.0)
	_near(sim, f)

## Sog of an ability that struck nobody: at the enemy next to her.
func _near(sim, f: Form) -> void:
	if not f.runes.has("sog"):
		return
	var t: int = sim.horde.nearest(sim.hero.x, sim.hero.y, PULL_R * 1.6)
	if t >= 0:
		_acted(sim, f, sim.horde.x[t], sim.horde.y[t])

## An enemy of the horde has fallen at (x, y) (Abilities.fallen): near her it bursts with a Zuender on what protects her.
func fallen(sim, x: float, y: float) -> void:
	for f: Form in sim.abilities.passive:
		if f.runes.has("zuender") and U.pdist(x, y, sim.hero.x, sim.hero.y) <= NEAR and _ready(sim, f, "zuender", 0.35):
			_late.append({"n": BLAST_WAIT, "f": f, "what": "blast", "x": x, "y": y, "d": base(sim, f) * BLAST})

## The damage a protecting ability's bursts are measured by: that of the plain Geschoss at its rank.
static func base(sim, f: Form) -> float:
	return AbilityData.values(101, f.rank, sim.hero.power)["damage"]

# ---------------------------------------------------------------- what works beside the hits of her weapon

## She dodged a blow perfectly ("ausweichen") or was struck ("vergeltung"): whoever carries that rune works once more, in
## the next step (this one may be in the middle of the horde).
func extra(sim, r: String) -> void:
	if not _asked.has(r) and (sim.abilities.active + sim.abilities.passive).any(func(f: Form): return f.runes.has(r)):
		_asked.append(r)

func _extras(sim) -> void:
	if _asked.is_empty():
		return
	var hero: Hero = sim.hero
	for r in _asked:
		for f: Form in sim.abilities.active + sim.abilities.passive:
			if not sim.abilities.enabled or not f.runes.has(r) or not _ready(sim, f, r, EXTRA[r]):
				continue
			sim.emit(f.tag("rune_extra", {"rune": r, "x": hero.x, "y": hero.y}))
			if f.active:
				var t: int = sim.horde.nearest(hero.x, hero.y, Throws.far(sim, f))
				throw(sim, f, hero.attack_direction if t < 0 else U.pdir(hero.x, hero.y, sim.horde.x[t], sim.horde.y[t]))
			else:
				f.act(sim)
	_asked.clear()

## The small shell of the rune Schutz grows by this part of her life.
func _harden(sim, part_of: float) -> void:
	var most: float = SHELL_MAX * sim.hero.max_hp
	if shell <= 0.0:
		sim.emit({"t": "rune_shell", "x": sim.hero.x, "y": sim.hero.y})
	shell = minf(most, shell + part_of * sim.hero.max_hp)
	shell_t = SHELL_S * (1.0 + sim.gear.stat("dur_pct") + sim.talents.stat("dur_pct"))

## It takes a blow first (Abilities.absorb); returns what is left of it.
func absorb(sim, amount: float) -> float:
	if shell <= 0.0 or amount <= 0.0:
		return amount
	var take := minf(shell, amount)
	shell -= take
	sim.emit({"t": "rune_shell_hit", "x": sim.hero.x, "y": sim.hero.y, "left": shell})
	return amount - take

## Blut: what the hits gathered heals her twice a second.
func _bleed(sim) -> void:
	_blood_left = minf(LEECH_S * sim.hero.max_hp, _blood_left + LEECH_S * sim.hero.max_hp * U.DT)
	if _blood <= 0.0 or sim.tick % 30 != 0:
		return
	var part_of := minf(_blood, _blood_left)
	_blood = 0.0
	if sim.hero.hp >= sim.hero.max_hp or part_of <= 0.0 or not sim.abilities.works(_blood_f):
		return
	_blood_left -= part_of
	_blood_f.gain(sim, part_of, "rune_blood")

## Whoever stands near (x, y) is drawn there for a moment.
func draw(sim, f: Form, x: float, y: float) -> void:
	var r := PULL_R * (GIANT_R if f.runes.has("riese") else 1.0)
	pulls.append({"x": x, "y": y, "r": r, "left": PULL_S})
	sim.emit(f.tag("rune_pull", {"x": x, "y": y, "r": r}))

func _pull(sim) -> void:
	var H: Horde = sim.horde
	for k in range(pulls.size() - 1, -1, -1):
		var p: Dictionary = pulls[k]
		p["left"] -= U.DT
		if p["left"] <= 0.0:
			pulls.remove_at(k)
			continue
		for i in Form.around(H, p["x"], p["y"], p["r"]):
			if Form.boss(H, i) or H.is_elite(i):
				continue
			var d := U.pdist(H.x[i], H.y[i], p["x"], p["y"])
			var stp := minf(PULL_SPEED * U.DT, d - PULL_NEAR)
			if stp <= 0.0:
				continue
			var a := U.pdir(H.x[i], H.y[i], p["x"], p["y"])
			var nx := H.x[i] + U.ldx(stp, a)
			var ny := H.y[i] + U.ldy(stp, a)
			if Form.open(sim, nx, ny - 6.0, 4.0):
				H.x[i] = nx
				H.y[i] = ny

# ---------------------------------------------------------------- what they leave

func _spot(sim, f: Form, v: Dictionary, x: float, y: float, r: float = FormRune.TRACK_R) -> void:
	part(sim, f).lay(x, y, r, maxf(1.0, float(v["damage"]) * BURN), TRACK_S)

## The small shots and the track of ability f.
func part(sim, f: Form) -> FormRune:
	if not parts.has(f):
		var p := FormRune.new()
		p.of(f)
		p.tune(sim)
		parts[f] = p
	return parts[f]

func _keep_parts(sim) -> void:
	for f in parts.keys():
		if not (sim.abilities.active + sim.abilities.passive).has(f):
			parts.erase(f)
			_left.erase(f)
		else:
			(parts[f] as FormRune).rank = f.rank

## Numbers that change with every difference (two runs with the same seed must agree).
func state() -> Array:
	return [_late.size(), _air.size(), pulls.size(), snappedf(shell, 0.001), snappedf(_blood, 0.001), parts.values().map(func(p: FormRune): return p.things.size())]
