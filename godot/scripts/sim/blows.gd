class_name Blows
extends RefCounted
## The hits of her weapon (user 26.12.2026, docs/Design/Progression & Builds.md "Runen in den Zaubern"): the hit is the
## clock of her abilities. Every hit throws exactly one active ability, one after the other in the order of their
## places, with all of its runes (RuneWork); none has a cooldown of its own and none goes off without a hit. How long a
## hit takes follows from the weight of its ability, and that time is the wind-up. With nobody in reach of the weapon she
## strikes into the air at whom the ability reaches.
## The hits come in rows of three: 1-3 from the start, 4-6 as well once the boss of minute 10 has fallen, 7-9 once that of
## minute 20 has. Every third hit is the strong one: what talents and equipment give to "every third hit" counts there
## (Sim.finish_factor, Sim.on_finish), the charges of the Arkanistin come from it, and the ninth draws the sword circles.
## Both classes: the Samurai's blows are Heavy, the Arkanistin's spells of the staff Arcane; each asks start() for its
## next strike and calls release() when the blow or the spell goes off.

## Rows of Heavy.TABLE (pose sheet, arc, hit-stop) or spells of the Arkanistin's staff.
const ROWS := [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
const COUNT := 3
const AFTER: Array[int] = [1, 3]          # the bosses of the schedule (Bosses.SLOTS: minute 10, 20) that each bring a row
const GROUPS: Array[String] = ["core", "flow", "form3"]       # the rows of her class tree whose element a row of hits plays
## Steps a hit takes by the weight of its ability (user 25.12.2026: "Ja, ins Spiel" with these times). The weight is the
## cooldown the ability has in its book (steps).
const LIGHT := 48.0
const MEDIUM := 72.0
const HEAVY := 108.0
const LIGHT_UNTIL := 90.0
const MEDIUM_UNTIL := 150.0
const BARE := 60.0                # a hit without any ability
const SHORTEST := 30.0

var got := 1                      # how many rows of hits are hers
var row := 0                      # the row that comes next: 0-2
var step := 0                     # its next hit: 0-2
var turn := 0                     # the place of the active ability the next hit throws
var thirds := 0                   # third hits so far (Klingenwirbel)
## The running strike: row, hit (0-2), third, forms (what it throws), k (row of the table or spell of the staff), steps,
## reach (how far it looks for its target), air (nobody in reach of the weapon), q (how far the wind-up is).
var now := {}
var gather := 0.0

## The rows come with the bosses (Sim.step). In the test room they are those of its minute, up and down.
func clock(sim) -> void:
	var had := got
	_have(count_at(sim.room.minute * 60.0) if sim.room != null else maxi(got, earned(sim)))
	if got > had:
		sim.emit({"t": "blows_open", "row": got - 1})

## How many rows the bosses that fell have brought her: whichever falls first brings the second.
static func earned(sim) -> int:
	return 1 + AFTER.filter(func(slot): return sim.bosses.beaten(sim, slot)).size()

## How many she has at second t of the run when every boss falls at once; at minute 10 its boss still stands (the test
## room, the boss test).
static func count_at(t: float) -> int:
	return 1 + AFTER.filter(func(slot): return t > Bosses.SLOTS[slot]).size()

## The minute of the boss that brings row r (1, 2).
static func minute_of(r: int) -> int:
	return int(Bosses.SLOTS[AFTER[r - 1]] / 60.0)

func _have(n: int) -> void:
	got = n
	if row >= got:
		row = 0
		step = 0

# ---------------------------------------------------------------- what comes next

## The ability of the next strike: the next one in turn that reaches an enemy; its place, 0 without one.
func _spell(sim, A: Array) -> int:
	for j in A.size():
		if Throws.reaches(sim, A[(turn + j) % A.size()]):
			return (turn + j) % A.size()
	return turn % maxi(1, A.size())

## Does the strike that runs, or else the next one, throw f?
func shows(sim, f: Form) -> bool:
	if not now.is_empty():
		return now["forms"].has(f)
	var A: Array = sim.abilities.active
	return not A.is_empty() and A[turn % A.size()] == f

## Steps from the start of a hit with f to the start of the next one. What shortens cooldowns shortens the wind-up.
static func steps_of(sim, f: Form) -> float:
	if f == null:
		return BARE
	return maxf(SHORTEST, wind(f, f.values(sim)["cooldown"]) / _tick(sim))

## The wind-up of an ability whose cooldown stands at cd (its cards show it for a rank).
static func wind(f: Form, cd: float) -> float:
	var base := float(AbilityData.entry(f.id)["cooldown"])
	return (LIGHT if base <= LIGHT_UNTIL else (MEDIUM if base <= MEDIUM_UNTIL else HEAVY)) * cd / base

static func _tick(sim) -> float:
	return 1.0 + sim.hero.cd_speed + (1.0 if sim.hero.desperate() else 0.0)

## The next strike when it finds someone (Heavy.step, Arcane.step): first in the reach of her weapon, else of the
## ability. Returns the index of its target, -1 without one; `now` then says what it is.
func start(sim) -> int:
	var A: Array = sim.abilities.active if sim.abilities.enabled else []
	var s := _spell(sim, A)
	var forms: Array = [] if A.is_empty() else [A[s]]
	var k: int = ROWS[row][step]
	var F := find_target(sim, forms, k)
	if int(F[0]) < 0:
		return -1
	now = {"row": row, "hit": step, "third": step == 2, "forms": forms, "k": k, "steps": steps_of(sim, null if forms.is_empty() else forms[0]), "reach": F[1], "air": F[2]}
	gather = 0.0
	turn = (s + 1) % maxi(1, A.size())
	step = (step + 1) % 3
	if step == 0:
		row = (row + 1) % got
	return F[0]

## Whom blow k (row of the table) that throws `forms` aims at: [index, -1 without one; how far it looks; into the air].
func find_target(sim, forms: Array, k: int) -> Array:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	var staff: bool = hero.klass == "mage"
	var own := Arcane.RANGE if staff else float(Heavy.SHAPE[k - 1][0]) + 8.0
	var wide := own
	var t: int = sim.arcane.target(sim, own) if staff else H.nearest(hero.x, hero.y, own)
	if t < 0:
		for f in forms:
			wide = maxf(wide, Throws.far(sim, f))
		t = H.nearest(hero.x, hero.y, wide)
	return [t, wide, wide > own]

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

## How far she turns after a target while she winds up (Heavy._blow).
func look(radius: float) -> float:
	return maxf(radius + 24.0, float(now.get("reach", 0.0)))

# ---------------------------------------------------------------- the strike

## Every step of her weapon: the running strike gathers the light of what it throws. `q` is how far the wind-up is
## (0..1, from 1 on the strike is out), `on` whether a strike runs, `dir` where she aims.
func tick(sim, on: bool, q: float, dir: float) -> void:
	if not on:
		now = {}
		return
	if now.is_empty():
		return
	now["q"] = q
	if (now["forms"] as Array).is_empty() or q >= 0.92:
		return
	now["t"] = float(now.get("t", 0.0)) + 1.0
	if now["t"] >= gather:
		gather = now["t"] + lerpf(12.0, 6.0, q)
		sim.emit({"t": "ab_gather", "x": sim.hero.x, "y": sim.hero.y, "dir": dir, "el": (now["forms"][0] as Form).el, "q": q})

## The blow goes off (its first stroke starts): now its ability leaves with all of its runes.
func release(sim, dir: float) -> void:
	if now.is_empty():
		return
	if now["third"]:
		thirds += 1
		sim.on_finish()
		var fs: Array = now["forms"]
		sim.emit({"t": "third_hit", "x": sim.hero.x, "y": sim.hero.y, "dir": dir, "el": -1 if fs.is_empty() else (fs[0] as Form).el})
	if not sim.abilities.enabled:
		return
	for f: Form in now["forms"]:
		if sim.abilities.find(f.id) != f:
			continue                   # taken off its place while she wound up (the list of the test room)
		sim.runes.work.throw(sim, f, dir)
		sim.emit({"t": "ab_release", "x": sim.hero.x, "y": sim.hero.y, "dir": dir, "el": f.el, "els": [f.el], "gap": 0})

# ---------------------------------------------------------------- the saved run

func snapshot() -> Dictionary:
	return {"got": got, "row": row, "step": step, "turn": turn}

func load_from(S: Dictionary) -> void:
	got = clampi(int(S.get("got", 1)), 1, COUNT)
	row = clampi(int(S.get("row", 0)), 0, got - 1)
	step = clampi(int(S.get("step", 0)), 0, 2)
	turn = maxi(0, int(S.get("turn", 0)))

func state() -> Array:
	return [got, row, step, turn, thirds]
