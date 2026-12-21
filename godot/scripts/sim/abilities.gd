class_name Abilities
extends RefCounted
## The build of a run: up to three active and three passive abilities with their ranks (learn_spell, spell_slot_limit),
## the offer of a level-up (spell_choices_v2) and the step that lets the active ones cast by themselves as soon as
## they are ready and find a target (auto_spells_step). A run starts without abilities, as in GameMaker.
## The offer holds the fifteen neutral forms of the catalog (field pool, K54); an element orb turns a held form into
## its Fassung (give_element). SAMPLES are the six sample abilities of Teil 1 (build=all of recordings and tests).

const SAMPLES: Array[int] = [101, 103, 104, 720, 702, 302]   # Feuerball, Kettenblitz, Frostnova, Glutmotte, Elmsfeuer, Splitterschild
const RNG_MOD := 2147483647
const INFO := -1                  # the card of a complete build ("Build vollstaendig")
const ABSORB_ORDER: Array[String] = ["schild", "begleiter", "wall"]

var active: Array = []            # Form, in the order they were learned (the places of the HUD)
var passive: Array = []
var enabled := true               # off: nothing casts and no passive acts (shots in flight still fly)
var rng := 1                      # the offers have a random sequence of their own (spell_choice_random)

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

## The learned ability of a form ("geschoss", "schild", ...), null without one.
func of_form(key: String) -> Form:
	for f in active:
		if f.key == key:
			return f
	for f in passive:
		if f.key == key:
			return f
	return null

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
		if list.size() >= AbilityData.slots(is_active):
			return false
		f = make(id)
		list.append(f)
	f.ranked(sim, old)
	sim.emit(f.tag("ab_learn", {"title": f.title(), "new": old == 0}))
	return true

## Puts an ability on a rank at once (tests, recordings).
func give(sim, id: int, to_rank: int = 1) -> Form:
	while rank_of(id) < clampi(to_rank, 1, AbilityData.MAX_RANK):
		if not learn(sim, id):
			break
	return find(id)

## The build a recording or a test run starts with: "101:6,103" names abilities and ranks, "all" every one of the
## book; `default_rank` is the rank of those without one. With a rank alone she starts with the Feuerball at it.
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

func _random(limit: int) -> int:
	rng = (rng * 16807) % RNG_MOD
	return int(floorf(float(rng) / RNG_MOD * maxi(1, limit)))

func _draw(pool: Array) -> Dictionary:
	var n := _random(pool.size())
	var o: Dictionary = pool[n]
	pool.remove_at(n)
	return o

## Up to three options for the level-up to `level` or a chest (`source` "levelup" or "chest"): {id, level (the rank
## held, 0 for a new one), active}. Every form of the pool is offered as what its entry is now (Geschoss as Feuerball
## once fire took it, fm_entry_of_form). While the first levels run, two of the cards are new abilities, so the places
## fill early; later one upgrade, one new one and a third that favours the upgrade. An empty active build always gets
## an attack to choose from; a complete build gets the information card.
func offers(level: int, source: String = "levelup") -> Array:
	var upgrades: Array = []
	var fresh: Array = []
	for form_id in pool():
		var is_active := AbilityData.is_active(form_id)
		var held := of_form(AbilityData.form_key(form_id))
		var lv := 0 if held == null else held.rank
		if lv >= AbilityData.MAX_RANK or (lv == 0 and (active if is_active else passive).size() >= AbilityData.slots(is_active)):
			continue
		var o := {"id": form_id if held == null else held.id, "level": lv, "active": is_active}
		if lv > 0:
			upgrades.append(o)
		else:
			fresh.append(o)
	var options: Array = []
	if source == "levelup" and level <= int(AbilityData.rule("early_offers")) + 1:
		for k in 2:
			if fresh.size() > 0:
				options.append(_draw(fresh))
	if upgrades.size() > 0:
		options.append(_draw(upgrades))
	if fresh.size() > 0 and options.size() < 3:
		options.append(_draw(fresh))
	while options.size() < 3 and upgrades.size() + fresh.size() > 0:
		var use_upgrade := upgrades.size() > 0 and (fresh.size() == 0 or _random(100) < 65)
		options.append(_draw(upgrades if use_upgrade else fresh))
	if active.is_empty() and options.size() > 0:
		var has_active := false
		for o in options:
			if o["active"]:
				has_active = true
		if not has_active:
			for id in pool():
				if AbilityData.is_active(id):
					options[options.size() - 1] = {"id": id, "level": 0, "active": true}
					break
	for i in range(options.size() - 1, 0, -1):
		var j := _random(i + 1)
		var tmp = options[i]
		options[i] = options[j]
		options[j] = tmp
	if options.is_empty():
		options.append({"id": INFO, "level": AbilityData.MAX_RANK, "active": false})
	return options

## The card of an option: what the next rank is and what it changes.
func card(sim, o: Dictionary) -> Dictionary:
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
	return {"id": id, "title": f.title(), "rank": b, "new": held == 0, "text": AbilityData.text(id), "kind": f.key.capitalize(),
		"element": AbilityData.element_name(f.el), "el": f.el, "form": f.key, "active": f.active, "rows": f.rows(sim.hero.power, a, b)}

func step(sim) -> void:
	for f in active:
		f.cooldown = maxf(0.0, f.cooldown - 1.0)
		if enabled and f.cooldown <= 0.0:
			var v: Dictionary = f.values(sim)
			if f.cast(sim, v):
				f.cooldown = v["cooldown"]
				f.casts += 1
		f.step(sim)
	if enabled:
		for f in passive:
			f.step(sim)

## A hit on the hero after armour: the shell of the form Schild takes first, the Blitzwiesel answers, then the form
## Wall with what is left (pv3_absorb, fm_absorb). Returns what is left for her life.
func absorb(sim, amount: float) -> float:
	for k in ABSORB_ORDER:
		for f in passive:
			if f.key == k:
				amount = f.absorb(sim, amount)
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
			k *= f.taken_factor(sim)
	return k

## A shot of enemy `src` reaches her: true when an ability takes it.
func bullet(sim, src: int, vx: float, vy: float) -> bool:
	if enabled:
		for f in passive:
			if f.bullet(sim, src, vx, vy):
				return true
	return false

## Numbers that change with every difference of the build (two runs with the same seed must agree).
func state() -> Array:
	var out: Array = [rng]
	for f in active:
		out.append([f.id, f.rank, f.cooldown, f.casts])
	for f in passive:
		out.append([f.id, f.rank, f.casts])
	return out
