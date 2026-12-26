class_name Abilities
extends RefCounted
## The build of a run: up to four active abilities and one that protects her, with their ranks and runes (Runes has the
## places, the sockets and what a level-up offers), and the step that lets them act. A run starts without abilities.
## A new ability comes as a finished one (user 24.12.2026): the Fassung of its form with any of the seven elements, or
## the neutral form (dress; all 128 in every level, user 25.12.2026).
## The hits of her weapon throw the active abilities, one per hit (Blows); none has a clock of its own. Only without her
## weapon (tests, measuring) they cast by themselves as soon as they are ready and find a target.
## SAMPLES are the six sample abilities of Teil 1 (build=all of recordings and tests).

const SAMPLES: Array[int] = [101, 103, 104, 720, 702, 302]   # Feuerball, Kettenblitz, Frostnova, Glutmotte, Elmsfeuer, Splitterschild
const RNG_MOD := 2147483647
const INFO := -1                  # the card of a complete build ("Build vollstaendig")
const ABSORB_ORDER: Array[String] = ["begleiter", "schild", "wall", "heilung"]

var active: Array = []            # Form, in the order they were learned (the places of the HUD)
var passive: Array = []
var enabled := true               # off: nothing casts and no passive acts (shots in flight still fly)
var rng := 1                      # the offers have a random sequence of their own (spell_choice_random)
var rx: Reactions                 # the reactions of the run (Sim sets it): their gift is a card of the level-up
var runes: Runes                  # places, sockets and runes (Sim sets it)
var on_hits := true               # off, the abilities cast on their own clocks (measuring, tests of the forms)

func setup(seed_value: int) -> void:
	rng = 1 + (absi(seed_value) * 7919) % (RNG_MOD - 1)

static func make(id: int) -> Form:
	var f: Form
	match AbilityData.form_key(id):
		"geschoss":
			f = FormGeschoss.new()
		"faecher":
			f = FormFaecher.new()
		"strahl":
			f = FormStrahl.new()
		"kette":
			f = FormKette.new()
		"nova":
			f = FormNova.new()
		"regen":
			f = FormRegen.new()
		"flaeche":
			f = FormFlaeche.new()
		"wirbel":
			f = FormWirbel.new()
		"welle":
			f = FormWelle.new()
		"beschwoerung":
			f = FormBeschwoerung.new()
		"aura":
			f = FormAura.new()
		"schild":
			f = FormSchild.new()
		"begleiter":
			f = FormBegleiter.new()
		"schritt":
			f = FormSchritt.new()
		"wall":
			f = FormWall.new()
		"heilung":
			f = FormHeilung.new()
		_:
			f = Form.new()
	f.setup(id)
	return f

func find(id: int) -> Form:
	for f in active:
		if f.id == id:
			return f
	for f in passive:
		if f.id == id:
			return f
	return null

## What the runes of the abilities left in the world (FormRune). They are no abilities of the build: nothing finds, learns
## or offers them.
func leavings() -> Array:
	return [] if runes == null else runes.work.parts.values()

## Is f still at work: on its place, or what the runes of one that is left?
func works(f: Form) -> bool:
	return active.has(f) or passive.has(f) or leavings().has(f)

func rank_of(id: int) -> int:
	var f := find(id)
	return 0 if f == null else f.rank

## The neutral forms of the offer in the order of the catalog (spell_in_pool).
static func pool() -> Array[int]:
	var out: Array[int] = []
	for k in AbilityData.data()["catalog"]:
		if AbilityData.entry(int(k)).get("pool", false):
			out.append(int(k))
	out.sort()
	return out

## The learned ability of a form ("geschoss", "schild", ...), null without one
## (fm_entry_of_form).
func of_form(key: String) -> Form:
	for f in active:
		if f.key == key:
			return f
	for f in passive:
		if f.key == key:
			return f
	return null

## The Fassung of the form of ability `id` with element `el` (fm_fassung): the ability it becomes.
static func fassung(id: int, el: int) -> int:
	var form := AbilityData.form_of(id)
	var list = AbilityData.entry(form).get("fassung")
	if list == null or el < 0 or el >= (list as Array).size():
		return -1
	return int(list[el])

## Learns an ability or raises it by one rank; false when it is at rank 9 or no place is free.
func learn(sim, id: int) -> bool:
	if not AbilityData.has(id):
		return false
	var f := find(id)
	var old := 0
	if f != null:
		if f.rank >= AbilityData.MAX_RANK:
			return false
		old = f.rank
		f.rank += 1
	else:
		var is_active := AbilityData.is_active(id)
		var list := active if is_active else passive
		if list.size() >= runes.places(sim, is_active):
			return false
		f = make(id)
		list.append(f)
	f.ranked(sim, old)
	sim.emit(f.tag("ab_learn", {"title": f.title(), "new": old == 0}))
	return true

## Puts an ability on a rank at once (tests, recordings), on a free place even if she does not have it yet.
func give(sim, id: int, to_rank: int = 1) -> Form:
	if AbilityData.has(id) and find(id) == null:
		var list := active if AbilityData.is_active(id) else passive
		if list.size() < (Runes.SPELLS if list == active else Runes.GUARDS):
			list.append(make(id))
			list[-1].ranked(sim, 0)
			sim.emit(list[-1].tag("ab_learn", {"title": list[-1].title(), "new": true}))
	while rank_of(id) < clampi(to_rank, 1, AbilityData.MAX_RANK):
		if not learn(sim, id):
			break
	return find(id)

## The build a recording or a test run starts with: "101:6,103" names abilities and ranks, "all" the six samples; `default_rank` is the rank of those without one. With a rank alone she starts with the Feuerball at it.
func start_with(sim, text: String, default_rank: int = 0) -> void:
	if text == "" and default_rank > 0:
		text = "101"
	if text == "":
		return
	var parts: Array = []
	if text == "all":
		for id in SAMPLES:
			parts.append(str(id))
	else:
		parts = Array(text.split(","))
	for part in parts:
		var kv: PackedStringArray = String(part).split(":")
		give(sim, int(kv[0]), int(kv[1]) if kv.size() > 1 else maxi(1, default_rank))
	sim.take_events()

## The random sequence of the offers (spell_choice_random).
func random(limit: int) -> int:
	rng = (rng * 16807) % RNG_MOD
	return int(floorf(float(rng) / RNG_MOD * maxi(1, limit)))

func draw(pool: Array) -> Dictionary:
	var n := random(pool.size())
	var o: Dictionary = pool[n]
	pool.remove_at(n)
	return o

## A new ability is offered as a finished one (user 24.12.2026): the Fassung of its form with one of the seven elements
## or the neutral form, each alike and in every level (user 25.12.2026: everything in the pool).
func dress(o: Dictionary) -> void:
	if o.has("type") or int(o.get("level", 1)) != 0:
		return
	var n := random(AbilityData.ELEMENTS + 1)
	if n >= AbilityData.ELEMENTS:
		return
	var to := fassung(int(o["id"]), n)
	if to > 0:
		o["id"] = to

## The abilities she holds whose element reacts with the one of f: [{with (title), name (of the reaction), el}], the
## active ones first. A new card names them, so an element can be chosen for what it sets off.
func mates(f: Form) -> Array:
	var out: Array = []
	if not Reactions.strikes(f):
		return out
	for g: Form in active + passive:
		var p := Reactions.pair(f.el, g.el)
		if not p.is_empty() and Reactions.strikes(g):
			out.append({"with": g.title(), "name": p["name"], "el": g.el})
	return out

## The card of an option: what the next rank is and what it changes.
func card(sim, o: Dictionary) -> Dictionary:
	if o.get("type", "") == "rune":
		return runes.card(o)
	if o.has("type"):
		return rx.card(sim, o)
	var id: int = o["id"]
	if id == INFO:
		return {"id": INFO, "title": "Build vollstaendig", "rank": AbilityData.MAX_RANK, "new": false, "info": true,
			"text": "Alle Plaetze sind belegt und jede Faehigkeit steht auf Rang 9.", "kind": "Maximum", "element": "", "el": AbilityData.STEEL,
			"form": "", "active": false, "rows": []}
	var f := find(id)
	if f == null:
		f = make(id)
	var held: int = o["level"]
	var b := mini(AbilityData.MAX_RANK, held + 1)
	var a := maxi(1, held)
	var c := {"id": id, "title": f.title(), "rank": b, "new": held == 0, "text": AbilityData.text(id), "kind": f.key.capitalize(),
		"element": AbilityData.element_name(f.el), "el": f.el, "form": f.key, "active": f.active, "rows": f.all_rows(sim.hero.power, a, b)}
	if held > 0 and Runes.sockets(b) > Runes.sockets(held):
		c["socket"] = true        # this rank opens a socket for a rune
	if held == 0:
		var m := mates(f)
		if not m.is_empty():
			c["mates"] = m        # a new ability: which of hers it reacts with
	return c

func step(sim) -> void:
	var casters: Array = active + leavings()
	for f in casters + passive:
		f.tune(sim)
	var hero: Hero = sim.hero
	if on_hits and sim.weapon_enabled():
		for f in casters:                    # the hits throw them (Blows): nothing cools down
			f.cooldown = 0.0
			f.run(sim)
	else:
		_own_clocks(sim, casters, 1.0 + hero.cd_speed + (1.0 if hero.desperate() else 0.0))   # Notwehr (ab3_cooldown_haste), Fliegende Formeln
	if enabled:
		for f in passive:
			f.run(sim)

## Without her weapon (tests, measuring): each casts as soon as it is ready and finds a target (auto_spells_step).
func _own_clocks(sim, casters: Array, tick: float) -> void:
	for f in casters:
		if not f.part_of:
			f.cooldown = maxf(0.0, f.cooldown - tick)
			if enabled and f.cooldown <= 0.0:
				var v: Dictionary = f.values(sim)
				if f.fire(sim, v):
					f.cooldown = v["cooldown"]
					f.casts += 1
		f.run(sim)

## A hit on the hero after armour: the small shell of the rune Schutz takes first, then the shell of the form Schild; the
## Blitzwiesel answers, then the form Wall with what is left (pv3_absorb, fm_absorb). Returns what is left for her life.
func absorb(sim, amount: float) -> float:
	if amount > 0.0 and enabled:
		runes.work.extra(sim, "vergeltung")
	amount = runes.work.absorb(sim, amount)
	for k in ABSORB_ORDER:
		for f in passive:
			if f.key == k:
				var before := amount
				amount = f.absorb(sim, amount)
				sim.stats.block(f.id, before - amount)   # the page Schutz of the damage meter (.blocked)
				runes.work.guarded(sim, f, before - amount)
	return amount

## After the hit reached her life.
func after_hit(sim) -> void:
	for f in passive:
		f.after_hit(sim)

## An enemy touches her (spell_event_touch).
func touch(sim, i: int) -> void:
	if enabled:
		for f in passive:
			f.touch(sim, i)

## An enemy of the horde has fallen at (x, y): the Heilung of light and darkness lives from it.
func fallen(sim, x: float, y: float) -> void:
	if enabled:
		for f in passive:
			f.fallen(sim, x, y)
		runes.work.fallen(sim, x, y)

## She begins a roll (spell_event_roll).
func roll(sim) -> void:
	if enabled:
		for f in passive:
			f.roll(sim)

## A blow met the protection of her roll (spell_event_perfect_dodge).
func perfect(sim) -> void:
	if enabled:
		for f in passive:
			f.perfect(sim)
		runes.work.extra(sim, "ausweichen")

## Factor on a blow of her weapon.
func weapon_factor(sim) -> float:
	var k := 1.0
	if enabled:
		for f in passive:
			k *= f.weapon_factor(sim)
	return k

## Factor on the damage she takes.
func taken_factor(sim) -> float:
	var k := 1.0
	if enabled:
		for f in passive:
			k *= f.taken_factor(sim) * (1.0 - AbilityData.ward(f.rank))
	if rx != null:
		k *= rx.taken(sim)               # Finsternis (rx_damage_taken)
	return k

## A shot of enemy `src` reaches her with `amount` damage: true when an ability takes it.
func bullet(sim, src: int, vx: float, vy: float, amount: float) -> bool:
	if enabled:
		for f in passive:          # the shells first: a shot the Bollwerk stops is not mirrored
			if f.key == "schild" and f.bullet(sim, src, vx, vy, amount):
				return true
		for f in passive:
			if f.key != "schild" and f.bullet(sim, src, vx, vy, amount):
				return true
	return false

## Numbers that change with every difference of the build (two runs with the same seed must agree).
func state() -> Array:
	var out: Array = [rng]
	for f in active:
		out.append([f.id, f.rank, f.cooldown, f.casts, f.runes.duplicate()])
	for f in passive:
		out.append([f.id, f.rank, f.casts, f.runes.duplicate()])
	for f in leavings():
		out.append([f.id, f.rank, f.cooldown, f.casts])
	return out
