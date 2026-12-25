class_name TestRoom
extends RefCounted
## The test room (test_room.gml, user 02.12. and 16.12.2026; K81 package 6 part 5b): a free scene of one level without
## bosses, places and horde; the strength of the enemies stands at a minute of the run. A training dummy that never dies
## counts the damage it takes; the list of all 120 abilities (TestRoomUi, key L) puts any of them on a place of the bar
## at any rank with its choices; the test menu (key P) calls enemies and bosses, changes her level, talents, equipment,
## the protection and the minute. GameMaker froze the clock of the run at that minute; here the clock goes on (the
## timers of the run count on it) and only the strength of the enemies stays that of the minute.
## The dummy is an entry of the horde with Horde.F_BOSS | F_DUMMY: it never walks, strikes or dies, and like a boss it
## is never pushed, frozen, thrown or eaten (it stands at its post in any case).

const DUMMY_HP := 1000000.0       # GameMaker 1e9; the horde keeps 32-bit floats, so a million (refilled below half)
const DUMMY_DX := 170.0           # it stands this far right of her
const SWAY := 0.25                # seconds a hit sways it
const SPAN := 5.0                 # the damage per second counts the last five seconds
const NOTE_TIME := 2.5
const NOTE_COL := Color8(238, 207, 133)
## The first twenty image numbers of the skill book (troom_book_first; the docs suite of GameMaker checks it against the
## pictures): the rest follows the walk of the book, each form and then its Fassungen fire ... dark.
const BOOK_FIRST: Array[int] = [630, 601, 612, 624, 686, 118, 693, 640, 671, 652, 631, 606, 610, 625, 406, 704, 716, 722, 730, 741]
## What the menu calls (troom_enemy_kinds without the fairy, the snake and the wisp: the horde has the three roles of
## the skeletons only, user 21.12.2026).
const KINDS := [["warrior", "Skelettkrieger"], ["scout", "Skelettspaeher"], ["guard", "Skelettwache"], ["elite", "Elite-Krieger"],
	["fairy", "Waldfee"], ["snake", "Waldschlange"], ["wisp", "Irrwisch"], ["wisp_great", "Grosser Irrwisch"]]

var minute := 10                  # the strength of the enemies (troom_minute): 0-30
var dummy := 0                    # id of the dummy in the horde, 0 without one
var post := Vector2.ZERO          # where it stands
var hit := 0.0                    # its sway after a hit, SWAY -> 0
var clock := 0.0                  # seconds of the meter
var total := 0.0
var first := -1.0                 # clock of the first hit since the reset, -1 none
var maxhit := 0.0
var hist: Array = []              # [clock, damage] of the last SPAN seconds
var last_hp := 0.0
var count := 1                    # how many a click of the menu calls
var note := ""                    # the answer to the last click (troom_note)
var note_t := 0.0
var panel := false                # the test menu [P] is open: the game stands
var show_list := true             # the list of the abilities at the left edge [L]
var sel := Vector2i.ZERO          # the chosen place: group (0 active, 1 passive), place 0-2
var rank := 1                     # the rank the list gives and the slider shows

static var _book: Array[int] = []

# ---------------------------------------------------------------- the room

## The prototype "ein Zauber je Hieb" (Packs) on and off; only the Samurai has it.
func turn_packs(sim) -> void:
	if sim.hero.klass != "samurai":
		say("Die Hiebe in Paketen gibt es nur mit der Samurai")
		return
	Packs.put(sim, sim.heavy.packs == null)
	say("Probe: jeder Hieb wirft einen Zauber, drei Treffer laden den Ladungshieb" if sim.heavy.packs != null else "Hiebe wie im Spiel")

## troom_setup: the minute, the dummy right of her and the line that says what the room is.
func setup(sim, m: int) -> void:
	sim.bosses.on = false
	sim.population.on = false
	sim.places.on = false
	set_minute(sim, m)
	spawn_dummy(sim)
	sim.emit({"t": "test_start", "text": "Testraum: links alle Faehigkeiten (L), P oeffnet das Testmenue", "col": NOTE_COL})

## The strength of the enemies of minute m (troom_minute: life +7 %, damage +6 % a minute).
func set_minute(sim, m: int) -> void:
	minute = clampi(m, 0, 30)
	_strength(sim)

func _strength(sim) -> void:
	var t: float = sim.time
	sim.time = minute * 60.0
	sim.set_multipliers()
	sim.time = t

func say(text: String) -> void:
	note = text
	note_t = NOTE_TIME

## Every step of the run, after its parts (troom_step, troom_dummy_step): the strength stays that of the minute, the
## dummy stands at its post, counts what it lost and is refilled below half its life.
func step(sim) -> void:
	note_t = maxf(0.0, note_t - U.DT)
	clock += U.DT
	hit = maxf(0.0, hit - U.DT)
	_strength(sim)
	while not hist.is_empty() and float(hist[0][0]) < clock - SPAN:
		hist.pop_front()
	var H: Horde = sim.horde
	var i := H.index_of(dummy) if dummy != 0 else -1
	if i < 0:
		dummy = 0
		return
	H.x[i] = post.x
	H.y[i] = post.y
	H.dmg[i] = 0.0
	var d := maxf(0.0, last_hp - H.hp[i])
	if d > 0.0:
		if first < 0.0:
			first = clock
		total += d
		maxhit = maxf(maxhit, d)
		hist.append([clock, d])
		hit = SWAY
	if H.hp[i] < DUMMY_HP * 0.5:
		H.hp[i] = DUMMY_HP
		H.hp_trail[i] = DUMMY_HP
	last_hp = H.hp[i]

## Damage per second over the last five seconds, or since the first hit when that is shorter (troom_dps).
func dps() -> float:
	if first < 0.0:
		return 0.0
	var s := 0.0
	for h in hist:
		s += float(h[1])
	return s / maxf(0.5, minf(SPAN, clock - first))

func seconds() -> float:
	return 0.0 if first < 0.0 else clock - first

# ---------------------------------------------------------------- the dummy

## troom_dummy_spawn: a straw puppet on a post right of her, with no damage and a million of life.
func spawn_dummy(sim) -> void:
	var H: Horde = sim.horde
	if dummy != 0 and H.index_of(dummy) >= 0:
		return
	var hero: Hero = sim.hero
	post = sim.map.resolve(hero.x + DUMMY_DX, hero.y, Horde.CONTACT_R)
	var i := H._add()
	H.flags[i] = Horde.F_BOSS | Horde.F_DUMMY
	H.kind[i] = Horde.K_WARRIOR
	H.x[i] = post.x
	H.y[i] = post.y
	H.post_x[i] = post.x
	H.post_y[i] = post.y
	H.max_hp[i] = DUMMY_HP
	H.hp[i] = DUMMY_HP
	H.hp_trail[i] = DUMMY_HP
	H.scale[i] = 1.0
	H.facing[i] = 270.0
	dummy = H.ids[i]
	reset_meter(sim)

func remove_dummy(sim) -> void:
	var i: int = sim.horde.index_of(dummy) if dummy != 0 else -1
	if i >= 0:
		sim.horde.drop(i)
	dummy = 0

func dummy_index(sim) -> int:
	return sim.horde.index_of(dummy) if dummy != 0 else -1

func reset_meter(sim) -> void:
	total = 0.0
	first = -1.0
	maxhit = 0.0
	hist.clear()
	var i := dummy_index(sim)
	last_hp = sim.horde.hp[i] if i >= 0 else 0.0

# ---------------------------------------------------------------- her level, talents, equipment

## troom_level: her level by delta, its experience from zero, her life full.
func level(sim, delta: int) -> void:
	var P: Progress = sim.progress
	P.level = maxi(1, P.level + delta)
	P.xp = 0.0
	P.xp_needed = float(Progress.cost(P.level))
	sim.hero.apply_level(P.level)
	heal(sim)

## talent_test_points: points for the talent net on top of those of the account (never saved in a test).
func points(sim, n: int) -> void:
	sim.account.bonus += n

func respec(sim) -> void:
	sim.talents.respec(sim)
	say("Talente zurueckgesetzt")

func heal(sim) -> void:
	sim.hero.hp = sim.hero.max_hp
	sim.hero.hp_trail = sim.hero.hp

## troom_gear: one piece of a rarity (1 magic, 2 rare, 3 legendary) on a random place, or (r < 0) all of it off.
func gear(sim, r: int) -> void:
	var g: Gear = sim.gear
	if r < 0:
		for slot in g.worn.keys():
			g.worn[slot] = null
		g.rebuild(sim)
	else:
		g.equip(sim, g.generate(g.random_slot(), r, g.item_level(sim) + r))
	sim.refresh_stats()

# ---------------------------------------------------------------- enemies and bosses

## Next count of a click in steps of ten (troom_count_step, user 05.12.2026): 1 -> 10 -> 20 ... 100; the middle field
## goes on from 100 to 1, plus stays at 100.
static func count_step(n: int, d: int) -> int:
	if d < 0:
		return 1 if n <= 10 else n - 10
	return 10 if n < 10 else ((100 if d > 1 else 1) if n >= 100 else n + 10)

## troom_spawn: n enemies of a kind round her, 240-360 away, with the strength of the minute; an elite is a warrior made
## an elite of the minute (elite_force). Returns how many came.
func spawn(sim, kind: String, n: int) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var play: Rect2 = sim.map.play
	var kd: int = {"scout": Horde.K_SCOUT, "guard": Horde.K_GUARD, "fairy": Horde.K_FAIRY, "snake": Horde.K_SNAKE, "wisp": Horde.K_WISP,
		"wisp_great": Horde.K_WISP_GREAT}.get(kind, Horde.K_WARRIOR)
	var t: float = sim.time
	sim.time = minute * 60.0       # the life and the traits of an elite are those of the minute
	for k in n:
		var a: float = k * 137.5 + sim.rng.randf() * 30.0
		var d: float = 240.0 + sim.rng.randf() * 120.0
		var px := clampf(hero.x + U.ldx(d, a), play.position.x + 40.0, play.end.x - 40.0)
		var py := clampf(hero.y + U.ldy(d, a), play.position.y + 40.0, play.end.y - 40.0)
		var p: Vector2 = sim.map.resolve(px, py, Horde.BODY_R)
		var i := H.spawn_kind(sim, p.x, p.y, kd)
		if kind == "elite":
			H.elite_index += 1
			H.make_elite(sim, i, H.elite_index, null, k == 0)
	sim.time = t
	return n

## troom_clear_enemies: every enemy goes, not the dummy and not a boss.
func clear_enemies(sim) -> void:
	var H: Horde = sim.horde
	for i in range(H.count - 1, -1, -1):
		if H.flags[i] & Horde.F_BOSS == 0:
			H.drop(i)

## The bosses of the menu: the minibosses, then the main bosses (troom_boss list); [key, label].
static func boss_list() -> Array:
	var minis: Array = []
	var mains: Array = []
	for e in TestMenu.bosses():
		if e[0] == "random":
			continue
		var label: String = "Der Chor (Level 3)" if e[0] == "hydra" else String(e[1])
		(mains if e[2] else minis).append([e[0], label])
	return minis + mains

## troom_boss: a boss with all nine abilities and the strength of the minute; the one before goes. The hydra lives in
## the Versunkener Tempel only (its pool).
func boss(sim, key: String) -> bool:
	clear_boss(sim)
	if key == "hydra" and String(sim.level.get("world", "")) != "schrein":
		say("Der Chor lebt im Versunkenen Tempel (Level 3)")
		return false
	if not Bosses.DEFS.has(key):
		say("Dieser Boss laesst sich gerade nicht rufen")
		return false
	sim.bosses.test = {"id": key, "stage": 3, "ability": ""}   # stage 3: all nine abilities (boss_test.unlock = 9)
	var b: Dictionary = sim.bosses.spawn(sim, load(Bosses.DEFS[key]).new(), -1, Vector2.INF, minute * 60.0)
	return not b.is_empty()

func clear_boss(sim) -> void:
	sim.bosses.remove_all(sim)

# ---------------------------------------------------------------- the list of all 120 abilities

## All 120 abilities in the order of the image numbers 001-120 (troom_book).
static func book() -> Array[int]:
	if _book.is_empty():
		var walk: Array[int] = []
		for ff in 15:
			var form := 401 + ff if ff < 10 else 491 + ff
			walk.append(form)
			for el in 7:
				var fs := Abilities.fassung(form, el)
				if fs > 0:
					walk.append(fs)
		_book = BOOK_FIRST.duplicate()
		for id in walk:
			if not _book.has(id):
				_book.append(id)
	return _book

## Image number (1-120) of an ability, 0 when it is not in the book; as text with three digits.
static func book_no(id: int) -> int:
	return book().find(id) + 1

static func no_text(n: int) -> String:
	return "%03d" % n

## The ability on the chosen place, null when it is empty (troom_list_entry).
func entry(sim) -> Form:
	var list: Array = sim.abilities.active if sel.x == 0 else sim.abilities.passive
	return list[sel.y] if sel.y < list.size() else null

## The place (0-2) that holds an ability, -1 none (troom_slot_of).
func slot_of(sim, id: int) -> int:
	for list in [sim.abilities.active, sim.abilities.passive]:
		for k in list.size():
			if list[k].id == id:
				return k
	return -1

## A place leaves the bar: the partner of its fusion stops casting (troom_unfuse).
func _unfuse(sim, f: Form) -> void:
	if f == null or f.fused <= 0:
		return
	var F: Array = sim.reactions.fused
	for k in range(F.size() - 1, -1, -1):
		if F[k].id == f.fused:
			F.remove_at(k)

## The pair key of the fusion a place carries, "" without one (troom_fusion_key).
func fusion_key(sim, f: Form) -> String:
	if f == null or f.fused <= 0:
		return ""
	var p: Form = sim.reactions.partner(f)
	if p == null or f.el < 0 or p.el < 0 or f.el == p.el:
		return ""
	var k := Reactions.key(f.el, p.el)
	return k if (Reactions._data()["fusion"] as Dictionary).has(k) else ""

## Puts an ability on place `place` (0-2) of its group at the rank of the list, as the game makes it (troom_list_put):
## the ability there goes; an empty place takes it on the first free one (the bar has no gaps); another place of the
## same form gives its ability up (one Fassung per form). Its choice ranks start at A, the place becomes the chosen one.
## Returns the place it went to, -1 for an unknown ability.
func put(sim, id: int, place: int) -> int:
	if not AbilityData.has(id):
		return -1
	var A: Abilities = sim.abilities
	var act := AbilityData.is_active(id)
	var list: Array = A.active if act else A.passive
	var form := AbilityData.form_of(id)
	var msg := ""
	place = clampi(place, 0, AbilityData.slots(act) - 1)
	for k in range(list.size() - 1, -1, -1):
		var o: int = list[k].id
		if k == place or not (o == id or (form > 0 and AbilityData.form_of(o) == form)):
			continue
		msg = "%s von Platz %d genommen (je Form nur eine Fassung)" % [AbilityData.title(o), k + 1]
		_unfuse(sim, list[k])
		list.remove_at(k)
		if k < place:
			place -= 1
	var f := Abilities.make(id)
	f.rank = rank
	f.picks = A.picks_of(id)
	if place < list.size():
		_unfuse(sim, list[place])
		list[place] = f
	else:
		if place > list.size():
			msg = "Die Leiste hat keine Luecken: %s liegt auf Platz %d" % [AbilityData.title(id), list.size() + 1]
		place = list.size()
		list.append(f)
	if not AbilityData.choice_rows(id).is_empty():
		for r in [3, 6, 9]:
			A.set_pick(id, r, "a")
	f.ranked(sim, 0)
	sel = Vector2i(0 if act else 1, place)
	if msg != "":
		say(msg)
	return place

## Rank r (1-9) of the chosen place, at once; abilities put on a place take it too (troom_list_rank).
func set_rank(sim, r: int) -> void:
	rank = clampi(r, 1, AbilityData.MAX_RANK)
	var f := entry(sim)
	if f == null or f.rank == rank:
		return
	var old := f.rank
	f.rank = rank
	f.ranked(sim, old)
	if f.active:
		f.cooldown = minf(f.cooldown, float(f.values(sim)["cooldown"]))

## The pick of choice rank r of the chosen place: of its fusion when it carries one, else of its ability.
func pick_of(sim, f: Form, r: int) -> String:
	var fk := fusion_key(sim, f)
	if fk != "":
		return String((sim.abilities.picks.get("x" + fk, {}) as Dictionary).get(r, "a"))
	return String(sim.abilities.picks_of(f.id).get(r, "a"))

## Does the chosen place have choice ranks (its ability or its fusion)?
func has_choices(sim, f: Form) -> bool:
	return f != null and (fusion_key(sim, f) != "" or not AbilityData.choice_rows(f.id).is_empty())

## Switches choice rank r (3, 6 or 9) of the chosen place between A and B; the note names the change now in force
## (troom_list_variant). A fused place switches the choices of its fusion (K72).
func variant(sim, r: int) -> void:
	var f := entry(sim)
	if f == null:
		return
	var A: Abilities = sim.abilities
	var n := clampi(int(r / 3.0) - 1, 0, 2)
	var fk := fusion_key(sim, f)
	if fk != "":
		if not A.picks.has("x" + fk):
			A.picks["x" + fk] = {}
		var P: Dictionary = A.picks["x" + fk]
		var fb: bool = P.get(r, "a") != "b"
		P[r] = "b" if fb else "a"
		var frow: Array = Reactions._data()["fusion"][fk]["rows"][n]
		say("Fusion Rang %d %s: %s" % [r, "B" if fb else "A", frow[4] if fb else frow[1]])
		return
	var rows := AbilityData.choice_rows(f.id)
	if rows.is_empty():
		return
	var b: bool = A.picks_of(f.id).get(r, "a") != "b"
	A.set_pick(f.id, r, "b" if b else "a")
	var row: Array = rows[n]
	say("Rang %d %s: %s" % [r, "B" if b else "A", row[4] if b else row[1]])

## Letters of the choice ranks 3, 6, 9 of an ability ("ABA"), empty without choice ranks (troom_list_picks).
func picks_text(sim, id: int) -> String:
	if AbilityData.choice_rows(id).is_empty():
		return ""
	var s := ""
	for r in [3, 6, 9]:
		s += "B" if sim.abilities.picks_of(id).get(r, "a") == "b" else "A"
	return s

## Button Fusion (troom_list_fuse, K72): the chosen active place fuses with the first other active one whose element
## reacts with its own; both stand on rank 9, the fusion on rank 9 with its three choices on A.
func fuse(sim) -> void:
	var f := entry(sim)
	if f == null or sel.x != 0:
		say("Fuer eine Fusion einen aktiven Platz waehlen")
		return
	if f.fused > 0:
		say("Dieser Platz traegt schon eine Fusion")
		return
	var A: Abilities = sim.abilities
	for o in A.active:
		if o == f or o.fused > 0:
			continue
		var P := Reactions.pair(f.el, o.el)
		var k := Reactions.key(f.el, o.el)
		if P.is_empty() or not (Reactions._data()["fusion"] as Dictionary).has(k):
			continue
		for g in [f, o]:
			var old: int = g.rank
			g.rank = AbilityData.MAX_RANK
			g.ranked(sim, old)
		sim.reactions.take(sim, {"fa": f.id, "fb": o.id})
		f.frank = AbilityData.MAX_RANK
		A.picks["x" + k] = {3: "a", 6: "a", 9: "a"}
		sel.y = A.active.find(f)
		say("Fusion: %s (Rang 9, Wahl A/A/A)" % Reactions.name_of(f))
		return
	say("Kein zweiter aktiver Platz mit einem Element, das mit diesem reagiert")

## Empties all six places, with the partners of their fusions and the echoes waiting (troom_list_clear).
func clear_places(sim) -> void:
	var A: Abilities = sim.abilities
	A.active.clear()
	A.passive.clear()
	A.echoes.clear()
	sim.reactions.fused.clear()
	sel = Vector2i.ZERO
	say("Alle Plaetze leer")
