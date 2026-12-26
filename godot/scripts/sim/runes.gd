class_name Runes
extends RefCounted
## The runes in her abilities (user 26.12.2026, docs/Design/Progression & Builds.md "Runen in den Zaubern"): sockets,
## what a level-up offers, the windows and where runes come from. What they do is RuneWork.
## She has three places for active abilities and one for what protects her, all open from the start. Every card of a
## level-up is drawn from all 112 abilities, her own more often than a new one; with every place taken only her own ones
## come (user 26.12.2026). An ability has a socket for a rune at ranks 1, 3, 5, 7 and 9. A rune goes into any ability it fits, once each; one that finds no socket
## writes over another, and in the pause she moves them from one ability to another as she likes (user 26.12.2026).
## Runes are found: every boss, every arena and every circle of waves leaves one of three to choose, an elite one that
## lies on the ground, at most every three minutes. A level-up brings abilities and ranks, every tenth one of three runes.

const ALL: Array[String] = ["faecher", "echo", "salve", "rundum", "splitter", "spur", "sprung", "sog", "zuender", "riese", "ausweichen", "vergeltung", "blut", "schutz"]
## Those that fit into the ability that protects her too; the others give a direction and need an attack.
const GUARDING: Array[String] = ["echo", "sog", "zuender", "riese", "ausweichen", "vergeltung", "blut", "schutz"]
const NAMES := {"faecher": "Faecher", "echo": "Echo", "salve": "Salve", "rundum": "Rundum", "splitter": "Splitter", "spur": "Spur", "sprung": "Sprung", "sog": "Sog",
	"zuender": "Zuender", "riese": "Riese", "ausweichen": "Ausweichen", "vergeltung": "Vergeltung", "blut": "Blutrune", "schutz": "Schutzrune"}
const TEXT := {"faecher": "Der Zauber geht in drei Richtungen zugleich.",
	"echo": "Der Zauber kehrt zu dir zurueck. Was nicht fliegt, schlaegt noch einmal ein.",
	"salve": "Der Zauber kommt dreimal kurz nacheinander.",
	"rundum": "Der Zauber geht in alle Richtungen um dich.",
	"splitter": "Wen der Zauber trifft, der zerspringt: drei kleine Splitter fliegen weiter.",
	"spur": "Der Zauber laesst eine Spur seines Elements am Boden, die weiter verletzt.",
	"sprung": "Vom Getroffenen springt der Zauber auf weitere Gegner.",
	"sog": "Wo der Zauber trifft, zieht er die Gegner zusammen.",
	"zuender": "Wer an dem Zauber stirbt, explodiert.",
	"riese": "Der Zauber wird groesser und schwerer.",
	"ausweichen": "Weichst du perfekt aus, wirkt der Zauber zusaetzlich.",
	"vergeltung": "Wirst du getroffen, wirkt der Zauber zusaetzlich.",
	"blut": "Treffer des Zaubers heilen dich ein wenig.",
	"schutz": "Treffer des Zaubers geben dir kurz einen kleinen Schild."}
## What they do on the ability that protects her, where it differs.
const GUARD_TEXT := {"echo": "Was der Schutzzauber tut, kommt halb so stark noch einmal.", "sog": "Wo der Schutzzauber wirkt, zieht er die Gegner zusammen.",
	"zuender": "Wer nahe bei dir faellt, explodiert.", "riese": "Der Schutzzauber wird groesser und staerker.",
	"ausweichen": "Weichst du perfekt aus, wirkt der Schutzzauber sofort.", "vergeltung": "Wirst du getroffen, wirkt der Schutzzauber sofort.",
	"blut": "Trifft oder schuetzt er, heilt er dich ein wenig.", "schutz": "Trifft, heilt oder schuetzt er, bekommst du kurz einen kleinen Schild."}
const SOCKET_RANKS: Array[int] = [1, 3, 5, 7, 9]
const SPELLS := 3                 # active abilities
const GUARDS := 1                 # abilities that protect her
const OWN := 60                   # so many of 100 cards raise an ability she has, the others bring a new one
const ELITE_GAP := 180.0          # an elite leaves a rune at most this often (seconds; user 26.12.2026: runes rarer)
const EVERY_LEVEL := 10           # every tenth level-up brings a rune
const DROP_NEAR := 70.0           # the rune of a boss falls this far from her

var work := RuneWork.new()        # what they do
var elite_at := -1000.0           # when an elite last left a rune
var set_n := 0                    # runes set so far
var found := ""                   # the rune from the ground whose window is open ("?" one of three): a saved run lays it down again
var back_to: Array = []           # the cards the window of the sockets came from, empty for a rune found on the ground

# ---------------------------------------------------------------- sockets

static func sockets(rank: int) -> int:
	return SOCKET_RANKS.filter(func(r): return rank >= r).size()

static func empty_in(f: Form) -> int:
	return maxi(0, sockets(f.rank) - f.runes.size())

static func _all(sim) -> Array:
	return sim.abilities.active + sim.abilities.passive

## Does rune r do anything in ability f?
static func fits(f: Form, r: String) -> bool:
	return f != null and NAMES.has(r) and (f.active or GUARDING.has(r))

static func may(f: Form, r: String) -> bool:
	return fits(f, r) and not f.runes.has(r)

static func text_in(f: Form, r: String) -> String:
	return TEXT[r] if f == null or f.active else GUARD_TEXT.get(r, TEXT[r])

## The runes at least one of her abilities could take.
func offerable(sim) -> Array:
	return ALL.filter(func(r): return _all(sim).any(func(f: Form): return may(f, r)))

func open_sockets(sim) -> int:
	var n := 0
	for f: Form in _all(sim):
		n += empty_in(f)
	return n

## The abilities with a free socket for rune r.
static func takers(sim, r: String) -> Array:
	return _all(sim).filter(func(f: Form): return may(f, r) and empty_in(f) > 0)

## Sets rune r into ability f, `out` is the one it writes over ("" into a free socket).
func put(sim, f: Form, r: String, out: String = "") -> bool:
	if not may(f, r):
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

## Why rune r of ability `from` cannot go into `to` ("" it can); other: the rune there it changes places with, "" into a
## free socket.
static func bar(from: Form, to: Form, r: String, other: String = "") -> String:
	if from == to or not from.runes.has(r):
		return "Zieh die Rune auf einen anderen Zauber."
	if not fits(to, r):
		return "%s passt nur in angreifende Zauber." % stone(r)
	if to.runes.has(r):
		return "%s traegt diese Rune schon." % to.title()
	if other == "":
		return "" if empty_in(to) > 0 else "Dort ist kein Platz frei. Zieh sie auf eine Rune, dann tauschen beide."
	if not to.runes.has(other):
		return "Dort liegt diese Rune nicht."
	if not fits(from, other):
		return "%s passt nur in angreifende Zauber, ein Tausch geht hier nicht." % stone(other)
	return "%s traegt %s schon." % [from.title(), stone(other)] if from.runes.has(other) else ""

## Moves rune r from one ability into another, or lets it change places with the rune `other` there.
func move(from: Form, to: Form, r: String, other: String = "") -> bool:
	if bar(from, to, r, other) != "":
		return false
	if other == "":
		from.runes.erase(r)
		to.runes.append(r)
	else:
		from.runes[from.runes.find(r)] = other
		to.runes[to.runes.find(other)] = r
	return true

func step(sim) -> void:
	work.step(sim)

# ---------------------------------------------------------------- where runes and abilities come from

## An elite falls: now and then a rune lies where it stood (Pickups.drop); true when it does.
func elite(sim, x: float, y: float) -> bool:
	var R := offerable(sim)
	if R.is_empty() or sim.time - elite_at < ELITE_GAP:
		return false
	elite_at = sim.time
	sim.pickups.place(sim, "rune", x, y, true, {"rune": R[sim.abilities.random(R.size())]}, false)
	return true

## A boss has fallen: one of three runes falls beside her, in front of her where the ground is free, else to a side.
func drop(sim) -> void:
	var hero: Hero = sim.hero
	var p := Vector2(hero.x, hero.y + 30.0)
	for k in 8:
		var q := Vector2(hero.x + U.ldx(DROP_NEAR, hero.facing + k * 45.0), hero.y + U.ldy(DROP_NEAR, hero.facing + k * 45.0))
		if Form.open(sim, q.x, q.y, 20.0):
			p = q
			break
	drop_at(sim, p.x, p.y)

func drop_at(sim, x: float, y: float) -> void:
	sim.pickups.place(sim, "rune", x, y, true, {"rune": "", "choice": true}, false)

## Can she take a rune from the ground now?
func can_take(sim) -> bool:
	return not sim.abilities.active.is_empty()

func pick_up(sim, p: Dictionary) -> void:
	var r: String = p.get("rune", "")
	if r == "" or not offerable(sim).has(r):
		found = "?"
		sim.progress.open_choice(sim, "rune")
	else:
		found = r
		sim.progress.choice_source = "found"
		back_to = []
		_ask_where(sim, r)
		sim.emit({"t": "choice_open", "source": "found"})

## The options of a window (Sim.offers): {id, level (the rank held, 0 for a new one), active}; a rune is {type "rune",
## rune}. Three cards by chance, each one an ability she has (OWN) or, while a place is free, a new one from all the
## others; every tenth level-up brings three runes, and so does every one that finds nothing else.
func offers(sim, level: int, source: String) -> Array:
	var A: Abilities = sim.abilities
	var stones := offerable(sim)
	var ups: Array = []
	for f: Form in _all(sim):
		if f.rank < AbilityData.MAX_RANK:
			ups.append({"id": f.id, "level": f.rank, "active": f.active})
	var fresh := fresh_for(A)
	if not stones.is_empty() and (source == "rune" or (ups.is_empty() and fresh.is_empty()) or (source == "levelup" and level % EVERY_LEVEL == 0)):
		return _stones(sim, stones, 3)
	var out: Array = []
	while out.size() < 3 and not (ups.is_empty() and fresh.is_empty()):
		var own := not ups.is_empty() and (fresh.is_empty() or A.random(100) < OWN)
		out.append(A.draw(ups if own else fresh))
	if A.active.is_empty() and not out.any(func(o): return o["active"]):      # the first one: something her hits can throw
		out[A.random(out.size())] = A.draw(fresh.filter(func(o): return o["active"]))
	if out.is_empty():
		return [{"id": Abilities.INFO, "level": AbilityData.MAX_RANK, "active": false}]
	return out

## All new abilities she has a free place for.
static func fresh_for(A: Abilities) -> Array:
	var out: Array = []
	for id in Abilities.pool():
		var active := AbilityData.is_active(id)
		if A.has_place(active) and A.find(id) == null:
			out.append({"id": id, "level": 0, "active": active})
	return out

## n runes of the list, which loses them.
func _stones(sim, stones: Array, n: int) -> Array:
	var out: Array = []
	while out.size() < n and not stones.is_empty():
		var k: int = sim.abilities.random(stones.size())
		out.append({"type": "rune", "rune": stones[k], "id": -100 - ALL.find(stones[k]), "level": 0, "active": true})
		stones.remove_at(k)
	return out

# ---------------------------------------------------------------- the windows

func card(o: Dictionary) -> Dictionary:
	var r: String = o["rune"]
	return {"type": "rune", "rune": r, "id": int(o["id"]), "title": stone(r), "text": TEXT[r], "guard": GUARDING.has(r), "rank": 0, "new": true, "rows": []}

## "Faecher-Rune", "Blutrune".
static func stone(r: String) -> String:
	return NAMES[r] if String(NAMES[r]).ends_with("rune") else ("Riesen" if r == "riese" else String(NAMES[r])) + "-Rune"

## The window "in which ability?": a card for each one the rune fits.
func _ask_where(sim, r: String) -> void:
	var out: Array = []
	for f: Form in _all(sim):
		if not fits(f, r):
			continue
		var had := f.runes.has(r)
		out.append({"type": "socket", "rune": r, "id": f.id, "el": f.el, "title": f.title(), "runes": f.runes.duplicate(), "free": empty_in(f), "sockets": sockets(f.rank), "active": f.active,
			"has": had, "text": "Traegt diese Rune schon." if had else ("" if empty_in(f) > 0 else "Kein Platz frei: Du ueberschreibst eine Rune."), "rank": f.rank, "rows": []})
	sim.progress.choice = out
	sim.progress.choice_age = 0.0

## The window "which rune does it write over?".
func _ask_out(sim, f: Form, r: String) -> void:
	var out: Array = []
	for old in f.runes:
		out.append({"type": "swap", "rune": r, "out": old, "id": f.id, "el": f.el, "title": NAMES[old], "text": text_in(f, old), "runes": f.runes.duplicate(), "rank": f.rank, "rows": []})
	sim.progress.choice = out
	sim.progress.choice_age = 0.0

## The label of the button that takes nothing from the open window, "" without one.
func back_label(sim) -> String:
	var C: Array = sim.progress.choice
	if C.is_empty():
		return ""
	match String(C[0].get("type", "")):
		"socket":
			return "ZURUECK" if not back_to.is_empty() else "NICHT EINSETZEN"
		"swap":
			return "ZURUECK"
	var idle := C.all(func(c): return c.get("type", "") == "rune" and takers(sim, c["rune"]).is_empty())
	return "NICHTS NEHMEN" if idle else ""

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
	found = ""
	sim.progress.close(sim)

# ---------------------------------------------------------------- a run that starts later, pictures

## The heroine of minute m as a run might have made her (the test mode): the level of that minute, its level-ups and
## runes taken at random.
func grow(sim, m: int) -> void:
	var P: Progress = sim.progress
	var A: Abilities = sim.abilities
	var clock: float = sim.time
	sim.time = maxf(clock, m * 60.0)       # the clock of that minute, also when it is not there yet
	P.level = maxi(1, int(Bosses.test_preset(m)["level"]))
	P.xp = 0.0
	P.xp_needed = float(Progress.cost(P.level))
	sim.hero.apply_level(P.level)
	sim.blows._have(Blows.count_at(m * 60.0))
	for k in range(2, P.level + 1):
		var L := offers(sim, k, "levelup")
		if L.is_empty():
			break
		var o: Dictionary = L[A.random(L.size())]
		if o.get("type", "") == "rune":
			_grant(sim, o["rune"])
		else:
			A.learn(sim, int(o["id"]))
	for k in found_by(m):                 # and what elites, bosses and arenas left her
		var S := offerable(sim).filter(func(r): return not takers(sim, r).is_empty())
		if S.is_empty():
			break
		_grant(sim, S[A.random(S.size())])
	sim.time = clock
	sim.hero.hp = sim.hero.max_hp

## The balanced heroine of minute m (the boss test): always the same abilities, their ranks alike, the runes in turn.
const TEST_BUILD: Array[int] = [101, 103, 118]          # Feuerball, Kettenblitz, Sonnenurteil
const TEST_GUARD := 302                                  # Splitterschild
const TEST_RUNES := [["faecher", "echo", "splitter", "salve", "spur"], ["sprung", "salve", "riese", "echo", "zuender"], ["echo", "riese", "sog", "rundum", "blut"],
	["schutz", "blut", "echo", "ausweichen", "vergeltung"]]

## What the balanced heroine of minute m has: her level, attacks, ranks and runes.
static func test_sums(m: float) -> Dictionary:
	var level: int = Bosses.test_preset(m)["level"]
	var n := TEST_BUILD.size()
	@warning_ignore("integer_division")
	var gifts := level / EVERY_LEVEL
	var ranks := mini(level - gifts, (n + 1) * AbilityData.MAX_RANK)
	return {"level": level, "spells": n, "ranks": ranks, "runes": mini(gifts + found_by(int(m)), (n + 1) * sockets(int(ceilf(float(ranks) / (n + 1)))))}

func equip(sim, m: int) -> void:
	var A: Abilities = sim.abilities
	var S := test_sums(m)
	sim.blows._have(Blows.count_at(m * 60.0))
	var n: int = S["spells"]
	var ids: Array = TEST_BUILD.slice(0, n) + [TEST_GUARD]
	for k in ids.size():
		@warning_ignore("integer_division")
		var rank: int = S["ranks"] / ids.size() + (1 if k < S["ranks"] % ids.size() else 0)
		if rank > 0:
			A.give(sim, ids[k], rank)
	var stones: int = S["runes"]
	for turn in SOCKET_RANKS.size():
		for k in ids.size():
			var f: Form = A.find(ids[k])
			if stones > 0 and f != null and put(sim, f, TEST_RUNES[k if k < n else TEST_RUNES.size() - 1][turn]):
				stones -= 1

func _grant(sim, r: String) -> void:
	var who := takers(sim, r)
	if not who.is_empty():
		put(sim, who[sim.abilities.random(who.size())], r)

## How many runes a run has found on the ground by minute m: one of a boss every five minutes, one of an elite every
## three to four, now and then one of an arena.
static func found_by(m: int) -> int:
	@warning_ignore("integer_division")
	return m / 5 + int(m / 3.5) + m / 7

## "101:faecher+echo,103:salve": these runes in these abilities, whatever their rank (pictures, tests).
func set_text(sim, text: String) -> void:
	for part_text in text.split(",", false):
		var kv := part_text.split(":")
		var f: Form = sim.abilities.find(int(kv[0]))
		if f != null and kv.size() > 1:
			f.runes.assign(Array(kv[1].split("+", false)).filter(func(r): return NAMES.has(r)))

# ---------------------------------------------------------------- the saved run

func snapshot(sim) -> Dictionary:
	var P: Progress = sim.progress
	return {"elite_at": elite_at, "set_n": set_n, "found": found if not P.choice.is_empty() and P.choice_source in ["rune", "found"] else ""}

func load_from(sim, S: Dictionary) -> void:
	elite_at = float(S.get("elite_at", -1000.0))
	set_n = int(S.get("set_n", 0))
	var r := String(S.get("found", ""))
	if r != "":                           # its window was open: the rune lies at her feet again
		sim.pickups.place(sim, "rune", sim.hero.x, sim.hero.y, true, {"rune": r if NAMES.has(r) else "", "choice": not NAMES.has(r)}, false)

## Numbers that change with every difference (two runs with the same seed must agree).
func state() -> Array:
	return [set_n, work.state()]

## The card the bot takes from the open window: a rune only where a socket is free for it; new abilities
## until every place is taken, then the highest rank it can raise.
func bot_card(sim) -> int:
	var C: Array = sim.progress.choice
	if C.is_empty():
		return 0
	match String(C[0].get("type", "")):
		"rune":
			for k in C.size():
				if C[k].get("type", "") == "rune" and not takers(sim, C[k]["rune"]).is_empty():
					return k
			return C.size()
		"socket":
			for k in C.size():
				if not C[k]["has"] and int(C[k]["free"]) > 0:
					return k
			return C.size()
	var A: Abilities = sim.abilities
	var best := 0
	var most := -1.0
	for k in C.size():
		var c: Dictionary = C[k]
		var worth := 0.5
		if c.get("new", false):
			worth = 20.0 if A.active.is_empty() and c["active"] else 10.0
		else:
			worth = float(c.get("rank", 0))
		if worth > most:
			most = worth
			best = k
	return best
