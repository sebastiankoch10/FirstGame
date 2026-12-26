class_name Runes
extends RefCounted
## The runes in her abilities (user 26.12.2026, docs/Design/Progression & Builds.md "Runen in den Zaubern"): places,
## sockets, what a level-up offers, the windows and where runes come from. What they do is RuneWork.
## A run has one place for an active ability at its start, the second from minute 3, the third and fourth after the main
## bosses of minute 10 and 20; one ability protects her (the Schutzplatz). An ability has a socket for a rune at ranks 1,
## 3, 5, 7 and 9. A rune goes into any ability it fits, once each; it stays where it is and can only be written over.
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
const SPELLS := 4                 # active abilities at the end of a run
const GUARDS := 1                 # abilities that protect her
const SECOND_AT := 180.0          # second of the run the second place opens
const ELITE_GAP := 180.0          # an elite leaves a rune at most this often (seconds; user 26.12.2026: runes rarer)
const EVERY_LEVEL := 10           # every tenth level-up brings a rune
const DROP_NEAR := 70.0           # the rune of a boss falls this far from her

var work := RuneWork.new()        # what they do
var opened := 1                   # so many places have shown their window
var elite_at := -1000.0           # when an elite last left a rune
var set_n := 0                    # runes set so far
var found := ""                   # the rune from the ground whose window is open ("?" one of three): a saved run lays it down again
var back_to: Array = []           # the cards the window of the sockets came from, empty for a rune found on the ground

# ---------------------------------------------------------------- places and sockets

## The second of the run; in the test room that of its minute.
static func _now(sim) -> float:
	return sim.room.minute * 60.0 if sim.room != null else sim.time

## Places for active (passive) abilities now.
func places(sim, active: bool) -> int:
	if not active:
		return GUARDS
	return mini(SPELLS, sim.blows.got + (1 if _now(sim) >= SECOND_AT else 0))

## What brings place k (0..3) of the active abilities, for the HUD: "" when it is hers.
func waits(sim, k: int) -> String:
	if k < places(sim, true):
		return ""
	return "3:00" if k == 1 and _now(sim) < SECOND_AT else "BOSS %d:00" % Blows.minute_of(clampi(k - 1, 1, 2))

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

func step(sim) -> void:
	_place_window(sim)
	work.step(sim)

# ---------------------------------------------------------------- where runes and abilities come from

## A new place opens its window by itself: three attacks to choose from. Not in the test room, where a list gives them.
func _place_window(sim) -> void:
	var n := places(sim, true)
	opened = maxi(opened, sim.abilities.active.size())       # pictures and tests give her abilities at once
	if n <= opened or sim.room != null or sim.paused() or sim.abilities.active.is_empty():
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
## rune}. A level-up offers ranks of what she has and, while a place is empty, a new ability; every tenth three runes.
func offers(sim, level: int, source: String) -> Array:
	var A: Abilities = sim.abilities
	var stones := offerable(sim)
	if source == "place" or A.active.is_empty():
		return _new(sim, true)
	if A.passive.is_empty() and source != "rune":
		return _new(sim, false)               # the second level-up: the one that protects her
	var ups: Array = []
	for f: Form in _all(sim):
		if f.rank < AbilityData.MAX_RANK:
			ups.append({"id": f.id, "level": f.rank, "active": f.active})
	if not stones.is_empty() and (source == "rune" or ups.is_empty() or (source == "levelup" and level % EVERY_LEVEL == 0)):
		return _stones(sim, stones, 3)
	var out: Array = []
	if A.active.size() < places(sim, true):
		out.append(_new(sim, true)[0])
	while out.size() < 3 and not ups.is_empty():
		out.append(A.draw(ups))
	var gifts: Array = [] if A.rx == null or level < 5 else A.rx.offers(A)
	if not gifts.is_empty() and not out.is_empty() and A.random(8) == 0:       # a gift ("Gabe") is rare
		out[out.size() - 1] = gifts[A.random(gifts.size())]
	if out.is_empty():
		return [{"id": Abilities.INFO, "level": AbilityData.MAX_RANK, "active": false}]
	for i in range(out.size() - 1, 0, -1):
		var j := A.random(i + 1)
		var o = out[i]
		out[i] = out[j]
		out[j] = o
	return out

## n runes of the list, which loses them.
func _stones(sim, stones: Array, n: int) -> Array:
	var out: Array = []
	while out.size() < n and not stones.is_empty():
		var k: int = sim.abilities.random(stones.size())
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
		out.append(A.draw(pool))
	for o in out:
		A.dress(o)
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

## The heroine of minute m as a run might have made her (the test mode): the level of that minute, its places filled, its
## level-ups and runes taken at random.
func grow(sim, m: int) -> void:
	var P: Progress = sim.progress
	var A: Abilities = sim.abilities
	var clock: float = sim.time
	sim.time = maxf(clock, m * 60.0)       # the places of that minute, also when the clock is not there yet
	P.level = maxi(1, int(Bosses.test_preset(m)["level"]))
	P.xp = 0.0
	P.xp_needed = float(Progress.cost(P.level))
	sim.hero.apply_level(P.level)
	sim.blows._have(Blows.count_at(m * 60.0))
	opened = places(sim, true)
	for k in opened - A.active.size():
		A.learn(sim, int(_new(sim, true)[0]["id"]))
	A.learn(sim, int(_new(sim, false)[0]["id"]))
	for k in range(3, P.level + 1):
		var L := offers(sim, k, "levelup").filter(func(o): return o.get("type", "") != "duo")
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
const TEST_BUILD: Array[int] = [101, 103, 118, 104]     # Feuerball, Kettenblitz, Sonnenurteil, Frostnova
const TEST_GUARD := 302                                  # Splitterschild
const TEST_RUNES := [["faecher", "echo", "splitter", "salve", "spur"], ["sprung", "salve", "riese", "echo", "zuender"], ["echo", "riese", "sog", "rundum", "blut"],
	["riese", "echo", "zuender", "spur", "salve"], ["schutz", "blut", "echo", "ausweichen", "vergeltung"]]

## What the balanced heroine of minute m has: her level, attacks, ranks and runes.
static func test_sums(m: float) -> Dictionary:
	var level: int = Bosses.test_preset(m)["level"]
	var n := mini(SPELLS, Blows.count_at(m * 60.0) + (1 if m * 60.0 >= SECOND_AT else 0))
	@warning_ignore("integer_division")
	var gifts := level / EVERY_LEVEL
	var ranks := mini(level - gifts, (n + GUARDS) * AbilityData.MAX_RANK)
	return {"level": level, "spells": n, "ranks": ranks, "runes": mini(gifts + found_by(int(m)), (n + GUARDS) * sockets(int(ceilf(float(ranks) / (n + GUARDS)))))}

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
	var open: bool = not P.choice.is_empty()
	return {"opened": opened - (1 if open and P.choice_source == "place" else 0), "elite_at": elite_at, "set_n": set_n,
		"found": found if open and P.choice_source in ["rune", "found"] else ""}

func load_from(sim, S: Dictionary) -> void:
	opened = clampi(int(S.get("opened", 1)), 1, SPELLS)
	elite_at = float(S.get("elite_at", -1000.0))
	set_n = int(S.get("set_n", 0))
	var r := String(S.get("found", ""))
	if r != "":                           # its window was open: the rune lies at her feet again
		sim.pickups.place(sim, "rune", sim.hero.x, sim.hero.y, true, {"rune": r if NAMES.has(r) else "", "choice": not NAMES.has(r)}, false)

## Numbers that change with every difference (two runs with the same seed must agree).
func state() -> Array:
	return [opened, set_n, work.state()]

## The card the bot takes from the open window: a rune only where a socket is free for it.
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
	return 0
