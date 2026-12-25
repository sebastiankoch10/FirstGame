class_name Abilities
extends RefCounted
## The build of a run: up to three active and three passive abilities with their ranks (learn_spell, spell_slot_limit),
## the offer of a level-up (spell_choices_v2) and the step that lets the active ones cast by themselves as soon as
## they are ready and find a target (auto_spells_step). A run starts without abilities, as in GameMaker.
## The offer draws from the sixteen forms of the catalog (field pool, K54). Unlike GameMaker (user 24.12.2026) a new
## ability comes as a finished one: the Fassung of its form with any of the seven elements, or the neutral form (_dress;
## all 128 in every level, user 25.12.2026); an element orb only reforges a held ability into another Fassung (give_element).
## SAMPLES are the six sample abilities of Teil 1 (build=all of recordings and tests).

const SAMPLES: Array[int] = [101, 103, 104, 720, 702, 302]   # Feuerball, Kettenblitz, Frostnova, Glutmotte, Elmsfeuer, Splitterschild
const RNG_MOD := 2147483647
const INFO := -1                  # the card of a complete build ("Build vollstaendig")
const HEAL_FORM := 301                                                      # the neutral Heilung: Erneuerung
const ABSORB_ORDER: Array[String] = ["begleiter", "schild", "wall", "heilung"]     # the fairy's shield of light first (spell_variant_absorb)
const ECHO_MAX := 12              # fmc_echo_add: at most so many echoes wait
## K85 "Kugeln und Hits" (user 24.12.2026): the hits of her weapon release the active abilities. A ready ability
## waits for the next hit; the hit releases all that are ready, one after the other in the order of the places. The
## time it waited is taken off its next cooldown, so on average every ability casts as often as its cooldown says
## (one that is a whole cooldown behind casts twice). While her weapon finds no one the abilities cast by themselves.
const HIT_GAP := 6.0              # steps between the abilities one hit releases
const HIT_AGAIN := 8.0            # steps to the second cast of an ability a whole cooldown behind
const SELF_WAIT := 20.0           # steps without a blow and without an enemy in reach of her weapon: then they cast by themselves
const HIT_WAIT_MAX := 240.0       # safety: an ability never waits longer than this for a hit
## The sockets (K85): an active ability has two, a passive one has one. The orb in the first makes it the Fassung of
## its form (a card with an element brings that orb along). The second of an active one: an orb of another element lets
## its hits set the reaction of the two off themselves (Reactions.hit, the rule of the states), an orb of the same
## element makes its hits stronger. An orb stays where it is; a new one may take its place, the old one is gone.
const SAME_MORE := 1.25           # two orbs of one element in an ability: its hits x1.25 (user 24.12.2026, as the gift)

var active: Array = []            # Form, in the order they were learned (the places of the HUD)
var passive: Array = []
var enabled := true               # off: nothing casts and no passive acts (shots in flight still fly)
var rng := 1                      # the offers have a random sequence of their own (spell_choice_random)
var echoes: Array = []            # f_echo: [seconds waited, form, values at half damage]
var picks := {}                   # choice ranks (global.spell_variant): variant key -> {3/6/9: "a" or "b"}
var counter_until := 0.0          # Geisterschritt, Konter: until when everything she deals is 30 % stronger
var mix: Packs                    # prototype of the test room: the second orb colours the Ladungshieb (null: the game as it is)
var rx: Reactions                 # the reactions and fusions of the run (Sim sets it): the partners of the fusions cast too
var on_hits := true               # K85: off, the abilities cast on their own clocks as before (measuring, tests of the forms)
var idle := SELF_WAIT             # steps her weapon has had no blow under way and no enemy in reach (SELF_WAIT); a weapon that rests counts as that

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
	for f in _fused():
		if f.id == id:
			return f
	return null

## A hit of her weapon goes off (Heavy: the first cut of a blow starts; Arcane: the staff lets go; K85): every active
## ability that is ready is released, one after the other in the order of the places. `dir` is the direction of the hit.
func weapon_hit(sim, dir: float) -> void:
	idle = 0.0
	if not enabled or not on_hits:
		return
	var els: Array = []
	for f in active:
		if f.cooldown > 0.0 or f.due > 0.0:
			continue
		f.due = els.size() * HIT_GAP + 1.0     # this step counts: the first one casts in the step of the hit
		els.append(f.el)
	if not els.is_empty():
		sim.emit({"t": "ab_release", "x": sim.hero.x, "y": sim.hero.y, "dir": dir, "el": els[0], "els": els, "gap": HIT_GAP})

## The partners of the fusions: they left the bar and go on casting (rx.fused).
func _fused() -> Array:
	return [] if rx == null else rx.fused

## Prototype: the second versions the Ladungshieb mixes in (Packs.twins). They are no abilities of the build: nothing
## finds, learns or offers them.
func twins() -> Array:
	return [] if mix == null else mix.twins.values()

## Is f still at work: on its place, in a fusion, or the second version of one that is?
func works(f: Form) -> bool:
	return active.has(f) or _fused().has(f) or twins().has(f)

## Every place is taken and every ability stands on rank 9: only now the ranks of the fusions are offered (user
## 22.12.2026).
func full() -> bool:
	if active.size() < AbilityData.slots(true) or passive.size() < AbilityData.slots(false):
		return false
	return (active + passive).all(func(f: Form) -> bool: return f.rank >= AbilityData.MAX_RANK)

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

## The learned ability of a form ("geschoss", "schild", ...), null without one; the partner of a fusion counts, so its
## form is never offered again (fm_entry_of_form).
func of_form(key: String) -> Form:
	for f in active:
		if f.key == key:
			return f
	for f in passive:
		if f.key == key:
			return f
	for f in _fused():
		if f.key == key:
			return f
	return null

## The ability in place `slot` of the bar: 0-2 the active ones, 3-5 the passive ones; null for an empty place.
func at_slot(slot: int) -> Form:
	var na := AbilityData.slots(true)
	if slot >= 0 and slot < na:
		return active[slot] if slot < active.size() else null
	var k := slot - na
	if k >= 0 and k < passive.size():
		return passive[k]
	return null

## The Fassung of the form of ability `id` with element `el` (fm_fassung): the ability it becomes.
static func fassung(id: int, el: int) -> int:
	var form := AbilityData.form_of(id)
	var list = AbilityData.entry(form).get("fassung")
	if list == null or el < 0 or el >= (list as Array).size():
		return -1
	return int(list[el])

## Can ability f take element el? Every ability of a form, unless it carries exactly this element (fm_can_take, one
## element per ability).
func can_take(f: Form, el: int, socket: int = -1) -> bool:
	if socket < 0:
		return socket_for(f, el) >= 0
	if f == null or el < 0 or el >= Elements.COUNT:
		return false
	if socket == 0:
		return fassung(f.id, el) > 0 and f.el != el
	return socket == 1 and f.active and f.el >= 0 and f.el2 != el

## How many sockets ability f has (K85).
static func sockets(f: Form) -> int:
	return 2 if f != null and f.active else 1

## The socket an orb of element el goes into by itself (K85), -1 when f cannot take it: the first while f carries no
## element; then the second of an active ability, also when it is filled (the first when the second holds el already).
## A passive ability has the first only.
func socket_for(f: Form, el: int) -> int:
	if f == null or el < 0 or el >= Elements.COUNT:
		return -1
	if f.el >= 0 and f.active and f.el2 != el:
		return 1
	return 0 if f.el != el and fassung(f.id, el) > 0 else -1

## What f becomes with element el (fm_preview): the new ability and the element it loses (-1 none). In the second
## socket (K85) the ability stays what it is: "react" names the reaction it sets off, "same" the stronger hits.
func preview(f: Form, el: int, socket: int = -1) -> Dictionary:
	if socket < 0:
		socket = socket_for(f, el)
	var form := AbilityData.title(AbilityData.form_of(f.id))
	if socket == 1:
		var p := Reactions.pair(f.el, el)
		var same := el == f.el
		var txt := "Zwei Kugeln %s: Seine Treffer richten %d %% mehr Schaden an." % [AbilityData.element_name(el), int(roundf((SAME_MORE - 1.0) * 100.0))]
		if not same:
			txt = "Seine Treffer zuenden die Reaktion %s selbst, bei jedem Gegner hoechstens alle %s s.\n%s" % [p.get("name", ""), String.num(Reactions.time_of("spell_gap"), 1).replace(".", ","), p.get("text", "")]
			if mix != null:
				txt = "Die Hiebe werfen weiter %s. Der Ladungshieb mischt %s dazu, im Finale fliegt %s." % [f.title(), AbilityData.title(fassung(f.id, el)), AbilityData.title(fassung(f.id, el))]
		return {"id": f.id, "title": f.title(), "text": txt, "old": f.el2, "form": form, "socket": 1, "mix": mix != null and not same, "same": same, "react": "" if same else String(p.get("name", ""))}
	var to := fassung(f.id, el)
	return {"id": to, "title": AbilityData.title(to), "text": AbilityData.text(to), "old": f.el, "form": form, "socket": 0, "same": false, "react": ""}

## Element el goes to ability f (fm_give): it turns into the Fassung of its form with that element, in the same
## place; the rank stays and the running cooldown never grows.
func give_element(sim, f: Form, el: int, socket: int = -1) -> Form:
	if socket < 0:
		socket = socket_for(f, el)
	if socket < 0 or not can_take(f, el, socket):
		return null
	if socket == 1:
		# K85: the second socket: the ability stays what it is
		var was := f.el2
		f.el2 = el
		var p := Reactions.pair(f.el, el)
		sim.emit(f.tag("ab_socket", {"title": f.title(), "mix": "" if mix == null or el == f.el else AbilityData.title(fassung(f.id, el)), "el2": el, "old": was, "same": el == f.el, "react": String(p.get("name", "")), "x": sim.hero.x, "y": sim.hero.y}))
		return f
	var to := fassung(f.id, el)
	var list := active if f.active else passive
	var k := list.find(f)
	var nf := make(to)
	nf.rank = f.rank
	nf.casts = f.casts
	nf.picks = picks_of(to)
	list[k] = nf
	nf.ranked(sim, 0)
	if nf.active:
		nf.cooldown = minf(f.cooldown, float(nf.values(sim)["cooldown"]))
	nf.fused = f.fused                 # a fusion stays with its ability
	nf.frank = f.frank
	nf.el2 = f.el2                     # and so does the orb in its second socket (K85)
	nf.due = f.due
	sim.emit(nf.tag("ab_element", {"title": nf.title(), "from": f.id, "old": f.el, "x": sim.hero.x, "y": sim.hero.y}))
	return nf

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
		f.picks = picks_of(id)
		list.append(f)
	f.ranked(sim, old)
	sim.emit(f.tag("ab_learn", {"title": f.title(), "new": old == 0}))
	return true

## The picks of the choice ranks under the key of ability `id`; the form shares the dictionary.
func picks_of(id: int) -> Dictionary:
	var k := AbilityData.variant_key(id)
	if not picks.has(k):
		picks[k] = {}
	return picks[k]

## The pick of choice rank `r` of ability `id` (spell_variant_set).
func set_pick(id: int, r: int, ab: String) -> void:
	picks_of(id)[r] = ab
	var f := find(id)
	if f != null:
		f.pick(r, ab)

## Puts an ability on a rank at once (tests, recordings).
func give(sim, id: int, to_rank: int = 1) -> Form:
	while rank_of(id) < clampi(to_rank, 1, AbilityData.MAX_RANK):
		if not learn(sim, id):
			break
	return find(id)

## The build a recording or a test run starts with: "101:6,103" names abilities and ranks ("101:6+1" with an orb of
## element 1 in the second socket), "all" every one of the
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
		var orb: PackedStringArray = String(part).split("+")      # K85: "101:5+1" puts an orb of ice into its second socket
		var kv: PackedStringArray = String(orb[0]).split(":")
		var f := give(sim, int(kv[0]), int(kv[1]) if kv.size() > 1 else maxi(1, default_rank))
		if f != null and orb.size() > 1 and can_take(f, int(orb[1]), 1):
			f.el2 = int(orb[1])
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
	if rx != null:
		upgrades.append_array(rx.rank_offers(self))   # the next rank of a fusion counts as an upgrade (fmc_fusion_offers)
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
	# a possible fusion always takes a card; a gift ("Gabe") is rare: one in eight level-ups, at most one a run
	# (rx_offers, spell_choices_v2)
	var rxo: Array = [] if rx == null else rx.offers(self)
	var fus: Array = []
	var duo: Array = []
	for o in rxo:
		(fus if o["type"] == "fusion" else duo).append(o)
	var pick: Dictionary = {}
	if fus.size() > 0:
		pick = fus[_random(fus.size())]
	elif duo.size() > 0 and _random(8) == 0:
		pick = duo[_random(duo.size())]
	if not pick.is_empty():
		if options.size() >= 3:
			options[2] = pick
		else:
			options.append(pick)
	# a heal is offered at the first level-up at the latest (user 22.12.2026: a reliable heal from the start)
	if source == "levelup" and level == 2 and of_form("heilung") == null and passive.size() < AbilityData.slots(false) and options.size() > 0 \
			and not options.any(func(o: Dictionary) -> bool: return o.has("id") and AbilityData.form_key(int(o["id"])) == "heilung"):
		var at := options.size() - 1
		for i in options.size():
			if not options[i].get("active", false):
				at = i
				break
		options[at] = {"id": HEAL_FORM, "level": 0, "active": false}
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
	for o in options:
		_dress(o)
	for i in range(options.size() - 1, 0, -1):
		var j := _random(i + 1)
		var tmp = options[i]
		options[i] = options[j]
		options[j] = tmp
	if options.is_empty():
		options.append({"id": INFO, "level": AbilityData.MAX_RANK, "active": false})
	return options

## A new ability is offered as a finished one (user 24.12.2026): the Fassung of its form with one of the seven elements
## or the neutral form, each alike and in every level (user 25.12.2026: everything in the pool).
func _dress(o: Dictionary) -> void:
	if o.has("type") or int(o.get("level", 1)) != 0:
		return
	var n := _random(Elements.COUNT + 1)
	if n >= Elements.COUNT:
		return
	var to := fassung(int(o["id"]), n)
	if to > 0:
		o["id"] = to

## The abilities she holds whose element reacts with element el: [{with (title), name (of the reaction), el}], the
## active ones first. A new card names them, so an element can be chosen for what it sets off.
func mates(el: int) -> Array:
	var out: Array = []
	if el < 0:
		return out
	for g in active + passive:
		if g.el < 0 or g.el == el:
			continue
		var p := Reactions.pair(el, g.el)
		if not p.is_empty():
			out.append({"with": g.title(), "name": p["name"], "el": g.el})
	return out

## The card of an option: what the next rank is and what it changes.
func card(sim, o: Dictionary) -> Dictionary:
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
		"element": AbilityData.element_name(f.el), "el": f.el, "form": f.key, "active": f.active, "rows": f.rows(sim.hero.power, a, b)}
	if AbilityData.choice_rank(b) and not AbilityData.choice_rows(id).is_empty():
		c["variants"] = true      # a choice rank: taking the card shows its two changes (spell_variant_options)
	if held == 0:
		var m := mates(f.el)
		if not m.is_empty():
			c["mates"] = m        # a new ability: which of hers it reacts with
	return c

## The two cards of choice rank `r` of ability `id`: they replace the offer once the ability card was taken.
func variant_cards(id: int, r: int) -> Array:
	var rows := AbilityData.choice_rows(id)
	var row: Array = rows[clampi(int(r / 3.0) - 1, 0, rows.size() - 1)]
	var f := find(id)
	if f == null:
		f = make(id)
	var out: Array = []
	for k in 2:
		out.append({"id": id, "title": row[k * 3 + 1], "rank": r, "new": false, "text": row[k * 3 + 2], "kind": f.key.capitalize(),
			"element": AbilityData.element_name(f.el), "el": f.el, "form": f.key, "active": f.active, "rows": [],
			"variant": "a" if k == 0 else "b", "vkey": row[k * 3], "owner": f.title(), "other": row[(1 - k) * 3 + 1]})
	return out

func step(sim) -> void:
	var casters: Array = active if rx == null or rx.fused.is_empty() else active + rx.fused
	if mix != null:
		casters = casters + twins()
	for f in casters + passive:
		f.tune(sim)
	var hero: Hero = sim.hero
	var tick := 1.0 + hero.cd_speed + (1.0 if hero.desperate() else 0.0)   # Notwehr (ab3_cooldown_haste), Fliegende Formeln
	idle = SELF_WAIT if not on_hits or not sim.weapon_enabled() else (0.0 if sim.weapon_engaged() else idle + 1.0)
	var free: bool = idle >= SELF_WAIT         # her weapon finds no one: nothing waits for a hit
	for f in casters:
		if sim.heavy.packs != null:                 # prototype: the hits throw them (Packs), nothing cools down
			f.cooldown = 0.0
			f.due = -1.0
			f.step(sim)
			continue
		if rx != null and rx.fused.has(f) and not Reactions.apart:
			f.cooldown = rx.joint_step(sim, f, enabled, false)     # the partner of a fusion only waits
			f.step(sim)
			continue
		f.cooldown -= tick
		if not enabled:
			f.cooldown = maxf(0.0, f.cooldown)
			f.due = -1.0
		elif f.due > 0.0:
			f.due -= 1.0
		elif f.due == 0.0 and not free and f.cooldown > -HIT_WAIT_MAX:
			f.due = -1.0             # it found no target on its own and her weapon is at work again: it waits for the hit
		elif f.due < 0.0 and f.cooldown <= 0.0 and (free or f.cooldown <= -HIT_WAIT_MAX):
			f.due = 0.0
			if f.cooldown > -tick:
				f.cooldown = 0.0      # ready in this very step: there is no wait to count
		var go: bool = enabled and f.due == 0.0 and f.cooldown <= 0.0
		var waited: float = f.cooldown
		var before: int = f.casts
		if rx != null and not rx.fused.is_empty() and (f.fused != 0 or rx.fused.has(f)):
			f.cooldown = rx.joint_step(sim, f, enabled, go)     # the two of a fusion cast as one
		elif go:
			var v: Dictionary = f.values(sim)
			if f.cast(sim, v):
				f.cooldown = v["cooldown"]
				f.casts += 1
				if f.chose("f_echo"):
					echo_add(f, v)
		if f.casts > before:
			# the time it waited for the hit counts: a whole cooldown at most, and then it casts once more at once
			f.cooldown += maxf(waited, -f.cooldown)
			f.due = HIT_AGAIN if f.cooldown <= 0.0 else -1.0
		elif go:
			f.cooldown = 0.0        # nobody in its reach: it stays released, and that wait does not count
		f.step(sim)
	if enabled:
		for f in passive:
			f.step(sim)
	for f in casters + passive:
		if not f.fields.is_empty():
			Fields.step(sim, f)
		if not f.shards.is_empty():
			Fields.shatter(sim, f)
	_echo_step(sim)

## The choice "Nachhall" (fmc_echo_add): the cast comes again echo_delay later at half damage; at most 12 wait.
func echo_add(f: Form, v: Dictionary, at: Vector2 = Vector2.INF) -> void:
	if echoes.size() >= ECHO_MAX:
		return
	var e := v.duplicate()
	e["damage"] = maxf(1.0, float(U.gm_round(float(v["damage"]) * float(AbilityData.choice_cfg()["echo_damage"]))))
	echoes.append([0.0, f, e, at])

## Ability f casts as if the hero stood at the ground point `at` (INF: from the hero): the second half of a fusion.
static func cast_at(sim, f: Form, v: Dictionary, at: Vector2) -> bool:
	if at == Vector2.INF:
		return f.cast(sim, v)
	var hero: Hero = sim.hero
	var own := Vector2(hero.x, hero.y)
	hero.x = at.x
	hero.y = at.y
	f.place = at
	var ok := f.cast(sim, v)
	f.place = Vector2.INF
	hero.x = own.x
	hero.y = own.y
	return ok

## Queued echoes (fmc_step): an echo is no cast of its own, it leaves cooldown and count alone and does not echo.
func _echo_step(sim) -> void:
	if echoes.is_empty():
		return
	var delay: float = AbilityData.choice_cfg()["echo_delay"]
	for k in range(echoes.size() - 1, -1, -1):
		var e: Array = echoes[k]
		e[0] += U.DT
		if e[0] < delay:
			continue
		echoes.remove_at(k)
		var f: Form = e[1]
		if enabled and sim.hero.hp > 0.0 and works(f):
			cast_at(sim, f, e[2], e[3])

## A hit on the hero after armour: the shell of the form Schild takes first, the Blitzwiesel answers, then the form
## Wall with what is left (pv3_absorb, fm_absorb). Returns what is left for her life.
func absorb(sim, amount: float) -> float:
	for k in ABSORB_ORDER:
		for f in passive:
			if f.key == k:
				var before := amount
				amount = f.absorb(sim, amount)
				sim.stats.block(f.id, before - amount)   # the page Schutz of the damage meter (.blocked)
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
		out.append([f.id, f.rank, f.cooldown, f.casts, f.el2])
	for f in passive:
		out.append([f.id, f.rank, f.casts])
	for f in _fused() + twins():
		out.append([f.id, f.rank, f.cooldown, f.casts])
	out.append(picks.duplicate(true))
	out.append(echoes.size())
	return out
