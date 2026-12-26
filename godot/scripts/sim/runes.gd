class_name Runes
extends RefCounted
## The trial of the runes (user 26.12.2026: "Erst eine spielbare Probe", docs/Design/Progression & Builds.md
## "Runen"): a way of play of its own, switched on by `on` (main.gd option "runes", the test mode "Runen-Probe" of the
## title). Off, nothing here acts and the game is the one without runes.
## On: every hit of her weapon throws the next active ability, always with all of its runes; there are no packages, no
## Ladungshieb, no window of a form, no element orbs and no choice ranks. A run has one place for an active ability at
## its start, the second from minute 3, the third and fourth after the main bosses of minute 10 and 20; one passive
## ability (the Schutzplatz). An ability has a socket for a rune at ranks 1, 3, 5, 7 and 9. A rune fits into every
## active ability, once each; it stays where it is and can only be written over.
## The six runes: Faecher (three side by side), Echo (what flew comes back to her, what struck a place strikes it
## again), Salve (three times shortly after another), Rundum (all around her), Splitter (whoever is hit bursts into
## three small shots), Spur (its way burns on in its element). They work together: Faecher and Echo fly out in three
## directions and come back.
## Runes come with the level-ups, from elites (one lies on the ground) and from every boss (one of three).

const ALL: Array[String] = ["faecher", "echo", "salve", "rundum", "splitter", "spur"]
const NAMES := {"faecher": "Faecher", "echo": "Echo", "salve": "Salve", "rundum": "Rundum", "splitter": "Splitter", "spur": "Spur"}
const TEXT := {"faecher": "Der Zauber geht in drei Richtungen zugleich.",
	"echo": "Der Zauber kehrt zu dir zurueck. Was nicht fliegt, schlaegt noch einmal ein.",
	"salve": "Der Zauber kommt dreimal kurz nacheinander.",
	"rundum": "Der Zauber geht in alle Richtungen um dich.",
	"splitter": "Wen der Zauber trifft, der zerspringt: drei kleine Splitter fliegen weiter.",
	"spur": "Der Zauber laesst eine Spur seines Elements am Boden, die weiter verletzt."}
const SOCKET_RANKS: Array[int] = [1, 3, 5, 7, 9]
const SPELLS := 4                 # active abilities at the end of a run
const GUARDS := 1                 # passive abilities
const SECOND_AT := 180.0          # second of the run the second place opens
const ELITE_GAP := 120.0          # an elite leaves a rune at most this often (seconds)
## First values (user 26.12.2026: allowed for the runes). The throw at her target keeps its whole damage with a Faecher or
## a Rundum, what they add deals this part of it: a rune never makes the blow on a single boss weaker.
const ADDS := {"faecher": 0.4, "rundum": 0.28}
const EACH := 0.5                 # each of the three of a Salve
const BACK := 0.5                 # the way back, the second strike
const SPLIT := 0.45               # one small shot of a hit
const BURN := 0.3                 # a strike of the track, every half second
const WHIRL_MORE := 0.35          # the Klingenwirbel runs round her in any case: a rune of direction makes it stronger
const SALVE_GAP := 14             # steps between the three of a Salve
const SALVE_MORE := 2
const ECHO_WAIT := 26             # steps until what does not fly strikes again
const SPLIT_MAX := 6              # so many enemies burst per throw
const TRACK_STEP := 52.0          # a flight leaves a spot of its track this often
const TRACK_S := 2.6              # seconds a spot lasts
const AHEAD := 200.0
const SIDE := {"geschoss": 22.0, "strahl": 20.0, "faecher": 38.0, "welle": 46.0}     # degrees between the three of the Faecher
const FEWER := 0.6                # Rundum with Salve: each of the three throws fewer, turned against the last
enum { FLY, LINE, GROUND, AROUND, CHAIN }

var on := false
var turn := 0                     # the active ability of the next hit
var opened := 1                   # so many places have shown their window
var elite_at := -1000.0           # when an elite last left a rune
var set_n := 0                    # runes set so far
var parts := {}                   # ability -> FormRune: its small shots and its track
var back_to: Array = []           # the cards the window of the sockets came from, empty for a rune found on the ground
var _late: Array = []             # {n (steps left), f, v, what ("volley", "back"), ...}
var _air: Array = []              # flights watched for Echo and Spur: {f, v, shot, id, x, y, lx, ly, back, track, still}
var _split := {}                  # ability -> {left, seen}: who burst since its last throw

# ---------------------------------------------------------------- places and sockets

## Places for active (passive) abilities now.
func places(sim, active: bool) -> int:
	if not active:
		return GUARDS
	return mini(SPELLS, 1 + (1 if sim.time >= SECOND_AT else 0) + sim.packs.got - 1)

## What brings place k (0..3) of the active abilities, for the HUD: "" when it is hers.
func waits(sim, k: int) -> String:
	if k < places(sim, true):
		return ""
	return "3:00" if k == 1 and sim.time < SECOND_AT else "BOSS %d:00" % Packs.minute_of(clampi(k - 1, 1, 2))

static func sockets(rank: int) -> int:
	return SOCKET_RANKS.filter(func(r): return rank >= r).size()

static func empty_in(f: Form) -> int:
	return maxi(0, sockets(f.rank) - f.runes.size())

## The runes at least one of her active abilities does not carry yet.
func offerable(sim) -> Array:
	return ALL.filter(func(r): return sim.abilities.active.any(func(f: Form): return not f.runes.has(r)))

func open_sockets(sim) -> int:
	var n := 0
	for f: Form in sim.abilities.active:
		n += empty_in(f)
	return n

## Sets rune r into ability f, `out` is the one it writes over ("" into a free socket).
func put(sim, f: Form, r: String, out: String = "") -> bool:
	if f == null or not f.active or f.runes.has(r) or not NAMES.has(r):
		return false
	if out != "" and f.runes.has(out):
		f.runes[f.runes.find(out)] = r
	elif empty_in(f) > 0:
		f.runes.append(r)
	else:
		return false
	set_n += 1
	sim.emit(f.tag("rune_set", {"rune": r, "out": out, "title": f.title(), "x": sim.hero.x, "y": sim.hero.y}))
	return true

# ---------------------------------------------------------------- the next hit

## The next strike when it finds someone (Packs.start): it throws the next active ability that reaches an enemy. The
## nine blows of her weapon stay as movements, more of them with each main boss.
func start(sim) -> int:
	var P: Packs = sim.packs
	var A: Array = sim.abilities.active if sim.abilities.enabled else []
	var s := turn % maxi(1, A.size())
	for j in A.size():
		if P._reaches(sim, A[(turn + j) % A.size()]):
			s = (turn + j) % A.size()
			break
	var forms: Array = [] if A.is_empty() else [A[s]]
	var k: int = Packs.HITS[P.pack][P.step]
	var F := P.find_target(sim, forms, k)
	if int(F[0]) < 0:
		return -1
	P.now = {"pack": P.pack, "hit": P.step, "forms": forms, "k": k, "steps": Packs.steps_of(sim, null if forms.is_empty() else forms[0]),
		"reach": F[1], "air": F[2], "landed": false}
	P.gather = 0.0
	turn = (s + 1) % maxi(1, A.size())
	P.step = (P.step + 1) % 3
	if P.step == 0:
		P.pack = (P.pack + 1) % P.got
	return F[0]

## Does the strike that runs, or else the next one, throw f?
func shows(sim, f: Form) -> bool:
	if not sim.packs.now.is_empty():
		return sim.packs.now["forms"].has(f)
	var A: Array = sim.abilities.active
	return not A.is_empty() and A[turn % A.size()] == f

## The blow goes off (Packs.release): its ability leaves with all of its runes.
func release(sim, dir: float) -> void:
	if not sim.abilities.enabled:
		return
	for f: Form in sim.packs.now["forms"]:
		if sim.abilities.find(f.id) != f:
			continue
		throw(sim, f, dir)
		sim.emit({"t": "ab_release", "x": sim.hero.x, "y": sim.hero.y, "dir": dir, "el": f.el, "els": [f.el], "gap": 0})

# ---------------------------------------------------------------- what the runes do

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
	if Packs._whirls(f):
		return 1.0 + WHIRL_MORE * f.runes.filter(func(r): return r in ["faecher", "echo", "salve", "rundum"]).size()
	if f.runes.has("salve") and not (f.key == "flaeche" and f.el == 0):     # fires on one spot burn as one
		k *= EACH
	return k

static func _less(v: Dictionary, k: float) -> Dictionary:
	var w := v.duplicate()
	w["damage"] = maxf(1.0, float(v["damage"]) * k)
	return w

func throw(sim, f: Form, dir: float) -> void:
	_split[f] = {"left": SPLIT_MAX, "seen": {}}
	var v := _less(Packs._values(sim, f), share(f))
	if Packs._whirls(f):
		sim.packs._throw(sim, f, v)
		if f.runes.has("spur"):
			_spot(sim, f, v, sim.hero.x, sim.hero.y, 70.0)
		return
	_volley(sim, f, v, dir, 0)
	if f.runes.has("salve"):
		for n in SALVE_MORE:
			_late.append({"n": SALVE_GAP * (n + 1), "f": f, "v": v, "what": "volley", "k": n + 1})

## One of the throws of ability f; k: which one of a Salve.
func _volley(sim, f: Form, v: Dictionary, dir: float, k: int) -> void:
	var P: Packs = sim.packs
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var me := Vector2(hero.x, hero.y)
	var fan := f.runes.has("faecher")
	var all := f.runes.has("rundum")
	var kind := kind_of(f)
	var reach := Packs.reach(f, v)
	var t := H.nearest(me.x, me.y, reach)
	if not fan and not all and not f.runes.has("echo") and not f.runes.has("spur"):
		P._ahead(sim, f, v, dir)            # nothing to aim: the ability chooses its enemies itself
		return
	if t >= 0 and kind == GROUND and not fan and not all:
		t = Form.dense(H, me.x, me.y, reach, maxf(40.0, v["radius"]))
	if kind == CHAIN:
		_chains(sim, f, v, t, fan, all, dir)
		return
	var goal := Vector2(H.x[t], H.y[t]) if t >= 0 else me + _way(AHEAD, dir)
	var aim := U.pdir(me.x, me.y, goal.x, goal.y)
	var far := clampf(me.distance_to(goal), 60.0, maxf(60.0, v["range"]))
	var r: float = Packs.SUMMON_GAP if f.key == "beschwoerung" else maxf(30.0, v["radius"])
	if not fan and not all:
		_one(sim, f, v, kind, me if kind == AROUND else goal, aim, kind == AROUND or kind == FLY)
		return
	var hid: int = H.ids[t] if t >= 0 else -1     # the throw at her target holds on to it
	var n := 0
	if all:
		n = int(Packs.ROUND.get(f.key, Packs.ROUND_ELSE))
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
		sim.packs._ahead(sim, f, v, dir)
		return
	var n := (3 if fan else (0 if all else 1)) + (int(Packs.ROUND["kette"]) if all else 0)
	var ids: Array = Form.near_list(H, sim.hero.x, sim.hero.y, v["range"], n, t).map(func(i): return H.ids[i])
	for i in (clampi(ids.size(), 3, n) if n > 1 else 1):
		var e := H.index_of(ids[i % ids.size()])
		if e < 0:
			continue
		var p := Vector2(H.x[e], H.y[e])
		var w := v if i == 0 else _less(v, ADDS["faecher" if fan and i < 3 else "rundum"])
		H.forced = e
		sim.packs._throw(sim, f, w)
		H.forced = -1
		_after(sim, f, w, CHAIN, p, U.pdir(sim.hero.x, sim.hero.y, p.x, p.y))

## A single throw: at point p of the ground, for what unfolds round her: there. own: as she throws it without runes;
## hid: the enemy it is for.
func _one(sim, f: Form, v: Dictionary, kind: int, p: Vector2, a: float, own: bool = false, hid: int = -1) -> void:
	var P: Packs = sim.packs
	var e: int = sim.horde.index_of(hid) if hid >= 0 else -1
	var first := f.next_thing
	var first_shot: int = (f as FormGeschoss).next_shot if f is FormGeschoss else 0
	if own:
		P._ahead(sim, f, v, a)              # round herself; a single shot chooses its enemies itself
	elif kind == AROUND:
		P._throw_from(sim, f, v, p, a)
	elif e >= 0:
		sim.horde.forced = e
		P._throw(sim, f, v)
		sim.horde.forced = -1
	else:
		P._throw_at(sim, f, v, p)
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

## Every step (Sim.step, after the abilities): the rest of a Salve, second strikes, flights, the window of a new place.
func step(sim) -> void:
	if not on:
		return
	_keep_parts(sim)
	if sim.hero.hp > 0.0:
		_run_late(sim)
		_fly(sim)
	_place_window(sim)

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
		if L["what"] == "volley":
			_volley(sim, f, L["v"], sim.hero.attack_direction, L["k"])
			sim.emit({"t": "ab_release", "x": sim.hero.x, "y": sim.hero.y, "dir": sim.hero.attack_direction, "el": f.el, "els": [f.el], "gap": 0, "echo": true})
		else:
			_strike_again(sim, f, L)

func _strike_again(sim, f: Form, L: Dictionary) -> void:
	var p: Vector2 = L["p"]
	var me := Vector2(sim.hero.x, sim.hero.y)
	sim.emit(f.tag("rune_back", {"x": p.x, "y": p.y, "tx": me.x, "ty": me.y} if int(L["kind"]) == LINE else {"x": p.x, "y": p.y}))
	match int(L["kind"]):
		LINE:
			_send(sim, f, L["v"], p, me)
		CHAIN:
			if Abilities.cast_at(sim, f, L["v"], p):      # from where it struck on to those round it
				f.casts += 1
		AROUND:
			if L["own"]:
				sim.packs._ahead(sim, f, L["v"], L["a"])
			else:
				sim.packs._throw_from(sim, f, L["v"], p, L["a"])
		_:
			sim.packs._throw_at(sim, f, L["v"], p)

## Ability f thrown from one point at another.
func _send(sim, f: Form, v: Dictionary, from: Vector2, to: Vector2) -> void:
	var H: Horde = sim.horde
	H.forced = H.ghost(to.x, to.y)
	if Abilities.cast_at(sim, f, v, from):
		f.casts += 1
	H.forced = -1
	H.unghost()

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
	_send(sim, f, _less(w["v"], BACK), from, to)
	if f is FormGeschoss:                 # the picture: a light in the colour of the rune flies home with them
		for s in (f as FormGeschoss).shots:
			if s["id"] >= first_shot:
				s["home"] = true
	for t in f.things:
		if t["id"] >= first:
			t["home"] = true
	sim.emit(f.tag("rune_back", {"x": from.x, "y": from.y}))
	_watch(sim, f, _less(w["v"], BACK), first, first_shot, false)

## Ability f hit enemy i (Form.dmg) with `amount` before its factors: with the rune Splitter it bursts, each enemy once
## a throw, a few of them only.
func hit(sim, f: Form, i: int, amount: float, dir: float) -> void:
	if f.runes.is_empty() or not f.runes.has("splitter"):
		return
	var S: Dictionary = _split.get(f, {})
	var H: Horde = sim.horde
	if S.is_empty() or S["left"] <= 0 or S["seen"].has(H.ids[i]):
		return
	S["seen"][H.ids[i]] = true
	S["left"] -= 1
	part(sim, f).burst(H.x[i], H.y[i], dir, maxf(1.0, amount * SPLIT), H.ids[i])
	sim.emit(f.tag("rune_split", {"x": H.x[i], "y": H.y[i], "dir": dir}))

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
		if not sim.abilities.active.has(f):
			parts.erase(f)
			_split.erase(f)
		else:
			(parts[f] as FormRune).rank = f.rank

# ---------------------------------------------------------------- where runes and abilities come from

## A new place opens its window by itself: three attacks to choose from.
func _place_window(sim) -> void:
	var n := places(sim, true)
	if n <= opened or sim.paused() or sim.abilities.active.is_empty():
		return
	opened += 1
	if sim.abilities.active.size() < opened:
		sim.progress.open_choice(sim, "place")

## An elite falls: now and then a rune lies where it stood (Pickups.drop); true when it does.
func elite(sim, x: float, y: float) -> bool:
	var R := offerable(sim)
	if R.is_empty() or sim.time - elite_at < ELITE_GAP:
		return false
	elite_at = sim.time
	sim.pickups.place(sim, "rune", x, y, true, {"rune": R[sim.abilities._random(R.size())]}, false)
	return true

## What falls instead of an element orb (Elements.drop_at): a rune, one of three to choose.
func drop_at(sim, x: float, y: float) -> void:
	sim.pickups.place(sim, "rune", x, y, true, {"rune": "", "choice": true}, false)

## Can she take a rune from the ground now?
func can_take(sim) -> bool:
	return not sim.abilities.active.is_empty()

func pick_up(sim, p: Dictionary) -> void:
	var r: String = p.get("rune", "")
	if r == "" or not offerable(sim).has(r):
		sim.progress.open_choice(sim, "rune")
	else:
		sim.progress.choice_source = "found"
		back_to = []
		_ask_where(sim, r)
		sim.emit({"t": "choice_open", "source": "found"})

## The options of a window (Sim.offers), as Abilities.offers gives them; a rune is {type "rune", rune}.
func offers(sim, level: int, source: String) -> Array:
	var A: Abilities = sim.abilities
	var stones := offerable(sim)
	match source:
		"place":
			return _new(sim, true)
		"rune":
			return _stones(sim, stones, 3)
	if A.active.is_empty():
		return _new(sim, true)
	if A.passive.is_empty():
		return _new(sim, false)               # the second level-up: the one that protects her
	var ups: Array = []
	for f: Form in A.active + A.passive:
		if f.rank < AbilityData.MAX_RANK:
			ups.append({"id": f.id, "level": f.rank, "active": f.active})
	var fresh: Array = _new(sim, true) if A.active.size() < places(sim, true) else []
	var open := open_sockets(sim)
	var out: Array = []
	if not fresh.is_empty():
		out.append(fresh[0])
	if not ups.is_empty():
		out.append(A._draw(ups))
	if not stones.is_empty() and out.size() < 3 and (open > 0 or A._random(100) < 35):
		out.append_array(_stones(sim, stones, 1))
	while out.size() < 3 and not (ups.is_empty() and stones.is_empty()):
		if not stones.is_empty() and (ups.is_empty() or A._random(100) < (50 if open > 0 else 12)):
			out.append_array(_stones(sim, stones, 1))
		else:
			out.append(A._draw(ups))
	var gifts: Array = [] if A.rx == null or level < 5 else A.rx.offers(A)
	if not gifts.is_empty() and A._random(8) == 0:
		out[out.size() - 1] = gifts[A._random(gifts.size())]
	if out.is_empty():
		return [{"id": Abilities.INFO, "level": AbilityData.MAX_RANK, "active": false}]
	for i in range(out.size() - 1, 0, -1):
		var j := A._random(i + 1)
		var o = out[i]
		out[i] = out[j]
		out[j] = o
	return out

## n runes of the list, which loses them.
func _stones(sim, stones: Array, n: int) -> Array:
	var out: Array = []
	while out.size() < n and not stones.is_empty():
		var k: int = sim.abilities._random(stones.size())
		out.append({"type": "rune", "rune": stones[k], "id": -100 - ALL.find(stones[k]), "level": 0, "active": true})
		stones.remove_at(k)
	return out

## Three new abilities of one kind in any element; among those that protect the Heilung always.
func _new(sim, active: bool) -> Array:
	var A: Abilities = sim.abilities
	var pool: Array = []
	for id in Abilities.pool():
		if AbilityData.is_active(id) == active and A.of_form(AbilityData.form_key(id)) == null:
			pool.append({"id": id, "level": 0, "active": active})
	var out: Array = []
	if not active:
		for o in pool:
			if AbilityData.form_key(int(o["id"])) == "heilung":
				out.append(o)
				pool.erase(o)
				break
	while out.size() < 3 and not pool.is_empty():
		out.append(A._draw(pool))
	for o in out:
		A._dress(o)
	return out

# ---------------------------------------------------------------- the windows

func card(o: Dictionary) -> Dictionary:
	var r: String = o["rune"]
	return {"type": "rune", "rune": r, "id": int(o["id"]), "title": NAMES[r] + "-Rune", "text": TEXT[r], "rank": 0, "new": true, "rows": []}

## The window "in which ability?": a card for each active one that does not carry the rune yet.
func _ask_where(sim, r: String) -> void:
	var out: Array = []
	for f: Form in sim.abilities.active:
		var had := f.runes.has(r)
		out.append({"type": "socket", "rune": r, "id": f.id, "el": f.el, "title": f.title(), "runes": f.runes.duplicate(), "free": empty_in(f), "sockets": sockets(f.rank),
			"has": had, "text": "Traegt diese Rune schon." if had else ("" if empty_in(f) > 0 else "Kein Platz frei: Du ueberschreibst eine Rune."), "rank": f.rank, "rows": []})
	sim.progress.choice = out
	sim.progress.choice_age = 0.0

## The window "which rune does it write over?".
func _ask_out(sim, f: Form, r: String) -> void:
	var out: Array = []
	for old in f.runes:
		out.append({"type": "swap", "rune": r, "out": old, "id": f.id, "el": f.el, "title": NAMES[old], "text": TEXT[old], "runes": f.runes.duplicate(), "rank": f.rank, "rows": []})
	sim.progress.choice = out
	sim.progress.choice_age = 0.0

## The label of the button that takes nothing from the open window, "" without one.
func back_label(sim) -> String:
	var C: Array = sim.progress.choice
	if not on or C.is_empty():
		return ""
	match String(C[0].get("type", "")):
		"socket":
			return "ZURUECK" if not back_to.is_empty() else "NICHT EINSETZEN"
		"swap":
			return "ZURUECK"
	return "NICHTS NEHMEN" if C.all(func(c): return c.get("type", "") == "rune") and open_sockets(sim) == 0 else ""

## Card k of the open window (Progress.choose); one past the last is the button below. True when it was one of the
## windows of the runes.
func choose(sim, k: int) -> bool:
	var P: Progress = sim.progress
	var C: Array = P.choice
	if k == C.size():
		if back_label(sim) == "":
			return false
		_back(sim)
		return true
	var c: Dictionary = C[k]
	var f: Form = sim.abilities.find(int(c.get("id", -1)))
	match String(c.get("type", "")):
		"rune":
			back_to = C
			_ask_where(sim, c["rune"])
			sim.emit({"t": "choice_variant", "title": c["title"], "rank": 0})
		"socket":
			if c["has"]:
				return true                    # the window stays
			if int(c["free"]) > 0:
				put(sim, f, c["rune"])
				_done(sim)
			else:
				_ask_out(sim, f, c["rune"])
				sim.emit({"t": "choice_variant", "title": c["title"], "rank": 0})
		"swap":
			put(sim, f, c["rune"], c["out"])
			_done(sim)
		_:
			return false
	return true

func _back(sim) -> void:
	var P: Progress = sim.progress
	match String(P.choice[0].get("type", "")):
		"swap":
			_ask_where(sim, P.choice[0]["rune"])
		"socket":
			if back_to.is_empty():
				_done(sim)
			else:
				P.choice = back_to
				P.choice_age = 0.0
		_:
			_done(sim)

func _done(sim) -> void:
	back_to = []
	sim.progress.close(sim)

# ---------------------------------------------------------------- a run that starts later, pictures

## The heroine of minute m of such a run (the test mode): the level of that minute, its places filled, its level-ups
## and runes taken at random.
func grow(sim, m: int) -> void:
	var P: Progress = sim.progress
	var A: Abilities = sim.abilities
	P.level = maxi(1, int(Bosses.test_preset(m)["level"]))
	P.xp = 0.0
	P.xp_needed = float(Progress.cost(P.level))
	sim.hero.apply_level(P.level)
	sim.packs._have(1 + Packs.AFTER.filter(func(slot): return m * 60.0 > Bosses.SLOTS[slot]).size())
	opened = places(sim, true)
	for k in opened:
		A.learn(sim, int(_new(sim, true)[0]["id"]))
	A.learn(sim, int(_new(sim, false)[0]["id"]))
	@warning_ignore("integer_division")
	for k in P.level - 2 + m / 2:                 # and what elites and bosses left her
		var L := offers(sim, P.level, "levelup").filter(func(o): return o.get("type", "") != "duo")
		if L.is_empty():
			break
		var o: Dictionary = L[A._random(L.size())]
		if o.get("type", "") == "rune":
			var who: Array = A.active.filter(func(f: Form): return empty_in(f) > 0 and not f.runes.has(o["rune"]))
			if not who.is_empty():
				put(sim, who[A._random(who.size())], o["rune"])
		else:
			A.learn(sim, int(o["id"]))
	sim.hero.hp = sim.hero.max_hp

## "101:faecher+echo,103:salve": these runes in these abilities, whatever their rank (pictures, tests).
func set_text(sim, text: String) -> void:
	for part_text in text.split(",", false):
		var kv := part_text.split(":")
		var f: Form = sim.abilities.find(int(kv[0]))
		if f != null and kv.size() > 1:
			f.runes.assign(Array(kv[1].split("+", false)).filter(func(r): return NAMES.has(r)))

## Numbers that change with every difference (two runs with the same seed must agree).
func state() -> Array:
	return [turn, opened, set_n, _late.size(), _air.size(), parts.values().map(func(p: FormRune): return p.things.size())] if on else []

## The card the bot takes from the open window.
func bot_card(sim) -> int:
	var C: Array = sim.progress.choice
	if C.is_empty() or C[0].get("type", "") != "socket":
		return 0
	var may := range(C.size()).filter(func(k): return not C[k]["has"])
	var open := may.filter(func(k): return int(C[k]["free"]) > 0)
	return open[0] if not open.is_empty() else (may[0] if not may.is_empty() else C.size())
