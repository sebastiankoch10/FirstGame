class_name Reactions
extends RefCounted
## Reactions of two elements and the fusions (scripts/reactions and the fusions of scripts/form_choices in GameMaker,
## K58 and K72). Elements: 0 fire, 1 ice, 2 lightning, 3 wind, 4 earth, 5 light, 6 dark.
## - An ability reacts only with itself (user 25.12.2026: "nur die Attacke reagiert mit dem Element"): with orbs of two
##   elements in its sockets every hit sets the reaction of the two off with the damage of the hit, on one enemy at most
##   every 1.5 s and only while fewer than 40 reactions wait. What lies on the enemy never matters and is never used up:
##   it burns on when ice of another ability or of her weapon strikes it. All 21 pairs react (names and card lines in
##   abilities.json "reactions", from rx_pair). H.rx_el only colours the figure after the element that struck it last.
## - Everyone a throw hits reacts, but reactions do not pile up (user 25.12.2026, "Ueberall, ohne Stapeln"): an enemy
##   takes the damage of one reaction at a time, its own before those of its neighbours (_takes). Before, ten in a heap
##   each took ten clouds. What a reaction does beside its damage works on everyone it reaches, as ever.
## - The ignition flashes on the body at once (rx_trigger_fx); 0.18 s later the reaction begins (rx_react), five of them
##   wait for the damage frame of their form, then it goes off (rx_fire): damage, fields, control, healing.
## - A fusion: two actives on rank 9 whose elements react are offered as one card (one card of a level-up). Taking it
##   frees the place of the second. Unlike GameMaker (user 22.12.2026) the two cast as one ability (joint_step): one
##   cooldown, the middle of both; the first casts as ever, the second unfolds where the first one's first hit fell,
##   each at its full damage. What works round the hero (around) stays with her: it is always the first, and two of
##   them start together. Every hit of either sets their pair off, on one enemy at most every 1.5 s, at half the
##   damage of the hit. Ranks 2-9 of a fusion come as cards once the build is full (Abilities.full; +8 % each); ranks
##   3, 6 and 9 are choices (fmc_fusion_defs: fields, bursts and strikes get different ones).
## - Her weapon sets nothing off. Under the wings of light its hits leave a mark of light (weapon_hit, H.mark_until: 15 %
##   more damage, the mark of the Sonnenurteil).
## - A gift ("Gabe", `duo`, at most one a run): a card of the level-up for the pair of an ability with orbs of two
##   elements; the reactions of that pair then do a quarter more (rx_offers, x1.25).
## Bosses are never pushed, stunned, thrown, frightened or eaten (Form.boss); elites are not controlled either.
## Numbers are those of GameMaker, their damage times STRENGTH. Ground points: the fields lie at the feet; GameMaker's y0 is 10 above (gy - 10).

const FUSION := -5                # card id of a new fusion (rx_offers)
const GIFT := -6                  # card id of a gift (rx_offers "duo")
const STRENGTH := 0.5             # all damage of the reactions, also of a fusion (user 25.12.2026: "halb so stark"); control and healing stay
const HOLD := 0.65                # a reaction keeps an enemy so long after each of its blows (the slowest, the knight of ice, strikes every 0.6 s)
const GIFT_MORE := 1.25           # a gift: the reactions of its pair x1.25 (x1.5 until 03.12.2026, user: weaker)
const STATE_TIME := 4.0           # seconds the colour of the last element, and the mark of the wings, stay on an enemy
const PENDING_MAX := 48           # rx_ignite drops the oldest waiting reaction beyond this
const FIELDS_MAX := 96            # spell_field_add
const FX_MAX := 24                # echoes and jumps of the fusions that may wait (fmc_fus_after)
const JUMPS_MAX := 24
const SPARKS_MAX := 16
const PILLARS_MAX := 18
const ID0 := 300000               # picture ids lie above those of the abilities

var pending: Array = []           # waiting reactions: {kind 0 ignition / 1 damage frame / 2 bolt, a, b, eid, x, y, base, age, due}
var fields: Array = []            # what a reaction leaves: steam, shards, twists, the storm cloud, magma, the sand twister ...
var pillars: Array = []           # ice pillars of the Gletscher: walls for 5 s (spell_pillars_add)
var jumps: Array = []             # soul flames that fly to the neighbours of a fallen soul burner
var sparks: Array = []            # the heal of the Sonnenfeuer on its way to her
var fx: Array = []                # echoes and jumps of the fusions (global.fmc_fx)
var fused: Array = []             # the partners of the fusions (Form): they left the bar and still cast
var joint: Array = []             # casts of the fusions under way: {a, b, vb, at (first hit of a), t, more_a, more_b, done}
## Which of two forms goes first in a fusion: what flies or runs to the enemies, before what unfolds at a place.
const ORDER: Array[String] = ["geschoss", "kette", "strahl", "welle", "faecher", "regen", "flaeche", "nova", "wirbel", "beschwoerung"]
## Abilities that fly round the hero or work round her, beside every Nova: Klingenwirbel, Dynamo, Sturmwolke, and the
## creatures that stay with her: Lavakroete, Sturmfalke, Lichtkranich.
const AROUND: Array[int] = [119, 672, 652, 690, 693, 695]
const JOINT_WAIT := 1.3           # seconds the second waits for a hit of the first (only Treibsand, Winterkreis and Neumond need longer); then it comes where the first is at work, else from the hero
const JOINT_GAP := 0.2            # seconds between two casts of the faster one
const JOINT_BACK := 30.0          # a form with a direction starts this far before the enemy, seen from the hero
const JOINT_NEAR := 140.0         # so far round the first hit the second looks for the densest group
static var apart := false         # measuring only: the two cast on their own clocks as in GameMaker
var duo := {}                     # gifts ("Gabe"): pair key -> true (one a run)
var seen := {}                    # pair key -> how many went off (rx.seen)
var fired := 0
var wings_until := 0.0            # Lichtschwingen: she is faster, her blade marks
var goal_until := 0.0             # Spuk and Bergkristall steer normal enemies until then
var next_id := 1
var _rid := 0                     # the reaction whose damage falls right now: its number, and the enemy it was set off on
var _eid := 0
var _rids := 0

static var _d := {}

static func _data() -> Dictionary:
	if _d.is_empty():
		_d = AbilityData.data()["reactions"]
	return _d

static func time_of(k: String) -> float:
	return float(_data()["times"][k])

static func key(a: int, b: int) -> String:
	return "%d_%d" % [mini(a, b), maxi(a, b)]

## Name and card line of the reaction of two elements ({} without one: the same element).
static func pair(a: int, b: int) -> Dictionary:
	if a < 0 or b < 0 or a == b:
		return {}
	return _data()["pairs"].get(key(a, b), {})

## Seconds from the start of a one-shot form to its damage frame (tech_fx_lead: its third of four columns).
static func lead(seconds: float) -> float:
	return seconds * 0.25

# ---------------------------------------------------------------- hits

## A hit of ability f reached enemy i with `amount` after its factors: its two orbs react, and so does its fusion.
func hit(sim, i: int, f: Form, amount: float) -> void:
	for j in joint:
		if j["a"] == f and j["at"] == Vector2.INF:
			j["at"] = Vector2(sim.horde.x[i], sim.horde.y[i])
			if f.key == "flaeche":            # a field strikes anywhere in it, the Windkaefig only at its wall: its middle counts
				for t in f.things:
					if t.has("x") and not t.get("pic", false):
						j["at"] = Vector2(t["x"], t["y"])
			break
	if amount <= 0.0:
		return
	var H: Horde = sim.horde
	if f.el >= 0:
		H.rx_el[i] = f.el                # the picture only: it takes the colour of what struck it
		H.rx_until[i] = sim.time + STATE_TIME
		if reacts(f) and H.rx_spell_t[i] <= sim.time and pending.size() < int(time_of("spell_queue")):
			H.rx_spell_t[i] = sim.time + time_of("spell_gap")
			ignite(sim, f.el2, f.el, i, amount)
	if not fused.is_empty():
		_fused_hit(sim, H, i, f.id, amount)

## Does f carry orbs of two elements? Only then its hits react.
static func reacts(f: Form) -> bool:
	return f != null and f.el >= 0 and f.el2 >= 0 and f.el2 != f.el and not pair(f.el, f.el2).is_empty()

## A blow of her weapon under the wings of light leaves a mark of light: 15 % more damage while it lasts.
func weapon_hit(sim, i: int) -> void:
	if wings_until > sim.time:
		sim.horde.mark_until[i] = maxf(sim.horde.mark_until[i], sim.time + STATE_TIME)

## Elements a and b react on enemy i (rx_ignite): the ignition at once, the reaction after half of it.
func ignite(sim, a: int, b: int, i: int, base: float, fusion: bool = false) -> void:
	var H: Horde = sim.horde
	if pending.size() >= PENDING_MAX:
		pending.remove_at(0)
	pending.append({"kind": 0, "a": a, "b": b, "eid": H.ids[i], "x": H.x[i], "y": H.y[i], "base": base, "age": 0.0,
		"due": time_of("ignite_dur") * 0.5, "fusion": fusion})
	sim.emit({"t": "rx_ignite", "x": H.x[i], "y": H.y[i], "el": b, "a": a, "big": Form.boss(H, i)})

# ---------------------------------------------------------------- fusions

## The partner that went into fusion f, null without one.
func partner(f: Form) -> Form:
	if f == null or f.fused <= 0:
		return null
	for p in fused:
		if p.id == f.fused:
			return p
	return null

func _fused_hit(sim, H: Horde, i: int, sid: int, amount: float) -> void:
	for f in sim.abilities.active:
		if f.fused > 0 and (f.id == sid or f.fused == sid):
			if H.rx_fuse_t[i] > sim.time:             # most hits: its pause runs
				return
			var p := partner(f)
			if p == null or pair(f.el, p.el).is_empty():
				return
			var k := key(f.el, p.el)
			H.rx_fuse_t[i] = sim.time + fus_gap(sim, k)
			ignite(sim, f.el, p.el, i, amount * 0.5, true)
			return

## The keeper of the fusion of pair k (fmc_fusion_entry), null without one.
func entry(sim, k: String) -> Form:
	for f in sim.abilities.active:
		var p := partner(f)
		if p != null and f.el >= 0 and p.el >= 0 and key(f.el, p.el) == k:
			return f
	return null

func fusion_rank(sim, k: String) -> int:
	if fused.is_empty():
		return 0
	var e := entry(sim, k)
	return 0 if e == null else maxi(1, e.frank)

## Is change ch of the fusion of pair k in force (fmc_fus_on)? Its rank is reached and it was picked, or it is the first
## without a pick. The picks lie under "x<pair>" beside those of the abilities.
func fus_on(sim, k: String, ch: String) -> bool:
	var rk := fusion_rank(sim, k)
	if rk < 3:
		return false
	var rows: Array = _data()["fusion"][k]["rows"]
	var P: Dictionary = sim.abilities.picks.get("x" + k, {})
	for r in 3:
		var row: Array = rows[r]
		if row[0] != ch and row[3] != ch:
			continue
		if rk < (r + 1) * 3:
			continue
		if (row[3] == ch) if P.get((r + 1) * 3, "") == "b" else (row[0] == ch):
			return true
	return false

## Damage factor of a reaction of pair k from its fusion: 8 % per rank above 1, and "x_dmg" (fmc_fus_factor).
func fus_factor(sim, k: String) -> float:
	var rk := fusion_rank(sim, k)
	if rk <= 0:
		return 1.0
	var C := AbilityData.choice_cfg()
	return (1.0 + C["fus_rank"] * (rk - 1)) * (C["fus_dmg"] if fus_on(sim, k, "x_dmg") else 1.0)

func fus_size(sim, k: String) -> float:
	return AbilityData.choice_cfg()["fus_big"] if fus_on(sim, k, "x_big") else 1.0

func fus_gap(sim, k: String) -> float:
	return AbilityData.choice_cfg()["fus_gap"] if fus_on(sim, k, "x_gap") else time_of("spell_gap")

## The fusions the level-up may offer (rx_offers): two actives on rank 9 with elements that react, neither fused yet.
func offers(ab: Abilities) -> Array:
	var out: Array = []
	var A: Array = ab.active
	for i in A.size():
		for j in range(i + 1, A.size()):
			var a: Form = A[i]
			var b: Form = A[j]
			if a.rank < AbilityData.MAX_RANK or b.rank < AbilityData.MAX_RANK or a.fused > 0 or b.fused > 0 or pair(a.el, b.el).is_empty():
				continue
			out.append({"type": "fusion", "id": FUSION, "level": AbilityData.MAX_RANK, "active": true, "fa": a.id, "fb": b.id, "key": key(a.el, b.el)})
	# a gift ("Gabe"): the pair of an ability with orbs of two elements; one a run
	if not duo.is_empty():
		return out
	var seen_k := {}
	for f: Form in ab.active:
		if not reacts(f) or seen_k.has(key(f.el, f.el2)):
			continue
		seen_k[key(f.el, f.el2)] = true
		out.append({"type": "duo", "id": GIFT, "level": 0, "active": false, "key": key(f.el, f.el2), "el": f.el, "el2": f.el2, "of": f.id})
	return out

## The name of a fusion wherever it is shown (user 22.12.2026): its two abilities, not its reaction, which also goes off
## without a fusion ("Feuerball + Hagelschlag").
static func fusion_name(id: int, partner_id: int) -> String:
	var o := order(id, partner_id)
	return "%s + %s" % [AbilityData.title(o[0]), AbilityData.title(o[1])]

## Does this ability work round the hero? In a fusion it never leaves her (user 22.12.2026).
static func around(id: int) -> bool:
	return AbilityData.form_key(id) == "nova" or AROUND.has(id)

## The ids of a fusion in the order they cast: what works round the hero, then by the forms (ORDER).
static func order(a: int, b: int) -> Array:
	if around(a) != around(b):
		return [a, b] if around(a) else [b, a]
	return [a, b] if ORDER.find(AbilityData.form_key(a)) <= ORDER.find(AbilityData.form_key(b)) else [b, a]

## A hit of her weapon throws a fusion (Packs): the first one now, the second where its first hit falls (_joint_run).
## False when neither finds anyone.
func joint_throw(sim, f: Form, vf: Dictionary, vp: Dictionary) -> bool:
	var p := partner(f)
	var first := f if order(f.id, p.id)[0] == f.id else p
	var second := p if first == f else f
	var va := vf if first == f else vp
	var vb := vp if first == f else vf
	if not first.cast(sim, va):
		if not second.cast(sim, vb):
			return false
		f.casts += 1
		return true
	f.casts += 1
	if first.chose("f_echo"):
		sim.abilities.echo_add(first, va)
	joint = joint.filter(func(j): return sim.abilities.active.has(j["keep"]))
	var near := around(first.id)
	joint.append({"keep": f, "a": first, "b": second, "va": va, "vb": vb, "at": Vector2.INF, "near": near, "both": near and around(second.id), "t": 0.0, "ta": JOINT_GAP, "tb": 0.0,
		"more_a": 0, "more_b": 1})
	return true

## Every step (Abilities.step): the second halves of the fusions thrown so.
func joint_go(sim) -> void:
	for k in range(joint.size() - 1, -1, -1):
		if not sim.abilities.active.has(joint[k]["keep"]) or _joint_run(sim, joint[k]):
			joint.remove_at(k)

## The common cooldown of a fusion in steps: the middle of both.
func joint_cooldown(sim, f: Form, p: Form) -> float:
	return (float(f.values(sim)["cooldown"]) + float(p.values(sim)["cooldown"])) * 0.5

## How often f casts in this cast of its fusion: once, and once more whenever it has fallen a whole cast behind its own
## cooldown. So the faster one comes as often as it did alone and the slower one more often: no fusion loses casts.
static func joint_times(f: Form, own: float, common: float) -> int:
	f.joint_bank += maxf(0.0, common / maxf(1.0, own) - 1.0)
	var more := floori(f.joint_bank + 0.001)
	f.joint_bank -= more
	return 1 + more

## A step of a fused ability after its cooldown fell (Abilities.step); returns its cooldown. The keeper of the place
## runs the cast of both, its partner only waits. Without her weapon only (tests, measuring); in the game joint_throw.
func joint_step(sim, f: Form, enabled: bool) -> float:
	if f.fused == 0 or apart:
		if not apart:
			return 0.0
		if enabled and f.cooldown <= 0.0:
			var w := f.values(sim)
			if f.cast(sim, w):
				f.casts += 1
				return w["cooldown"]
		return f.cooldown
	var p := partner(f)
	if p == null or not enabled:
		return f.cooldown
	var cd := f.cooldown
	if cd <= 0.0:
		var common := joint_cooldown(sim, f, p)
		var first := f if order(f.id, p.id)[0] == f.id else p
		var second := p if first == f else f
		var va := first.values(sim).duplicate()
		var vb := second.values(sim).duplicate()
		var oa: float = va["cooldown"]
		var ob: float = vb["cooldown"]
		va["cooldown"] = common
		vb["cooldown"] = common
		var near := around(first.id)
		if first.cast(sim, va):
			f.joint_wait = 0.0
			cd = common
			f.casts += 1
			if first.chose("f_echo"):
				sim.abilities.echo_add(first, va)
			joint = joint.filter(func(j): return sim.abilities.active.has(j["keep"]))    # an orb made a new ability of it
			joint.append({"keep": f, "a": first, "b": second, "va": va, "vb": vb, "at": Vector2.INF, "near": near, "both": near and around(second.id), "t": 0.0, "ta": JOINT_GAP, "tb": 0.0,
				"more_a": joint_times(first, oa, common) - 1, "more_b": joint_times(second, ob, common)})
		elif near:
			# nobody close enough for it: after a moment the other comes from her alone
			f.joint_wait += U.DT
			if f.joint_wait >= JOINT_WAIT and second.cast(sim, vb):
				f.joint_wait = 0.0
				cd = common
				f.casts += 1
	for k in range(joint.size() - 1, -1, -1):
		if joint[k]["keep"] == f and _joint_run(sim, joint[k]):
			joint.remove_at(k)
	return cd

## A cast of a fusion goes on: more casts of a faster first one, then the second at the place of the first hit; true
## when it is over.
func _joint_run(sim, j: Dictionary) -> bool:
	j["t"] += U.DT
	if j["more_a"] > 0 and j["t"] >= j["ta"]:
		j["more_a"] -= 1
		j["ta"] += JOINT_GAP
		(j["a"] as Form).cast(sim, j["va"])
	if j["more_b"] <= 0:
		return j["more_a"] <= 0
	if j["t"] < j["tb"]:
		return false
	var at: Vector2 = j["at"]
	if j["both"]:
		at = Vector2.INF
	var over: bool = j["both"] or j["t"] >= JOINT_WAIT or (j["t"] >= 0.3 and (j["a"] as Form).things.is_empty() and j["more_a"] <= 0)
	if at == Vector2.INF and not over:
		return false
	if at == Vector2.INF and not j["near"]:
		for t in (j["a"] as Form).things:
			if t.has("x") and not t.get("pic", false) and U.pdist(t["x"], t["y"], sim.hero.x, sim.hero.y) > JOINT_BACK:
				at = Vector2(t["x"], t["y"])
	var b: Form = j["b"]
	b.goal_id = 0
	if at != Vector2.INF and b.key in ["kette", "strahl", "welle", "faecher"]:
		# through the struck enemy on into the densest group round it; where it stands in that group, away from the hero
		var H: Horde = sim.horde
		var a := U.pdir(sim.hero.x, sim.hero.y, at.x, at.y)
		var e := Form.dense(H, at.x, at.y, j["vb"]["range"], 80.0) if b.key != "kette" else -1
		if e >= 0 and U.pdist(H.x[e], H.y[e], at.x, at.y) > 60.0:
			a = U.pdir(at.x, at.y, H.x[e], H.y[e])
			b.goal_id = H.ids[e]
		at -= Vector2(U.ldx(JOINT_BACK, a), U.ldy(JOINT_BACK, a))
	elif at != Vector2.INF:
		# in the middle of the densest group round the hit
		var e := Form.dense(sim.horde, at.x, at.y, JOINT_NEAR, 80.0)
		if e >= 0:
			at = Vector2(sim.horde.x[e], sim.horde.y[e])
	var ok := Abilities.cast_at(sim, b, j["vb"], at) or (at != Vector2.INF and b.cast(sim, j["vb"]))
	b.goal_id = 0
	if ok:
		if b.chose("f_echo"):
			sim.abilities.echo_add(b, j["vb"], at)
		j["more_b"] -= 1
		j["tb"] = j["t"] + JOINT_GAP
		return j["more_b"] <= 0 and j["more_a"] <= 0
	return j["t"] >= JOINT_WAIT + 1.5        # nobody left for it

static func name_of(f: Form) -> String:
	return f.title() if f.fused == 0 else fusion_name(f.id, f.fused)

## What a fusion brings (joint_step, take, hit): both cast as one, the second where the first struck, the second place
## free, and every hit of either sets the reaction off without a state left before.
func fusion_text(sim, k: String, a: int, b: int) -> String:
	var o := order(a, b)
	var how := "erst %s, am ersten Treffer dann %s"
	if around(o[0]):
		how = "%s und %s gleichzeitig um dich" if around(o[1]) else "erst %s um dich, am ersten Treffer dann %s"
	return "Ein Auto-Hit wirft beide: %s. Der zweite Platz wird frei.\nIhre Treffer zuenden die Reaktion sofort, hoechstens alle %s s je Gegner." % [
		how % [AbilityData.title(o[0]), AbilityData.title(o[1])], ("%.1f" % fus_gap(sim, k)).replace(".", ",")]

## How long the hit takes that throws both, as a row of a card or the pause.
func cooldown_row(sim, f: Form, p: Form) -> Array:
	var s := Form.secs(Packs.joint_steps(sim, f, p) / 60.0)
	return [Form.TIME_ROW, s, s]

## What the ranks of a fusion raise, as rows [label, at rank a, at rank b]: the damage of its reaction (fus_factor).
func fusion_rows(sim, k: String, a: int, b: int) -> Array:
	var C := AbilityData.choice_cfg()
	var more: float = C["fus_dmg"] if fus_on(sim, k, "x_dmg") else 1.0
	var at := func(rk: int) -> String: return "+%d %%" % roundi(((1.0 + C["fus_rank"] * (maxi(1, rk) - 1)) * more - 1.0) * 100.0)
	return [["Schaden der Reaktion", at.call(a), at.call(b)]]

## The changes of its choice ranks up to rank rk: ["Rang 3: Ausbreitung", ...].
func fusion_picks(sim, k: String, rk: int) -> Array:
	var out: Array = []
	var picks: Dictionary = sim.abilities.picks.get("x" + k, {})
	for r in [3, 6, 9]:
		if rk >= r:
			var row: Array = _data()["fusion"][k]["rows"][int(r / 3.0) - 1]
			out.append("Rang %d: %s" % [r, row[4] if picks.get(r, "") == "b" else row[1]])
	return out

## The next rank of each fusion as a card (fmc_fusion_offers); it counts as an upgrade. Only once every other ability is
## full (user 22.12.2026).
func rank_offers(ab: Abilities) -> Array:
	var out: Array = []
	if not ab.full():
		return out
	for f in ab.active:
		var p := partner(f)
		if p == null or pair(f.el, p.el).is_empty() or f.frank >= AbilityData.MAX_RANK:
			continue
		out.append({"type": "fusionrank", "id": f.id, "level": maxi(1, f.frank), "active": true, "fa": f.id, "fb": p.id, "key": key(f.el, p.el)})
	return out

## The card of a fusion offer (spell_choice_card: "fusion" and "fusionrank") or of a gift ("duo"). Unlike GameMaker a
## fusion is named after its abilities and says what it brings; its reaction stands small below ("reaction").
func card(sim, o: Dictionary) -> Dictionary:
	if o["type"] == "duo":
		var Pg := pair(int(o["el"]), int(o["el2"]))
		return {"id": GIFT, "type": "duo", "key": o["key"], "title": "Gabe: " + String(Pg.get("name", "")), "kind": "Gabe", "gift": true,
			"element": "%s + %s" % [AbilityData.element_name(int(o["el"])), AbilityData.element_name(int(o["el2"]))], "el": int(o["el"]), "el2": int(o["el2"]),
			"form": "", "active": false, "rank": 1, "new": true, "rows": [], "rname": Pg.get("name", ""),
			"text": "%s\n\nDiese Reaktion wird um 25 %% staerker. Sie gehoert zu den zwei Kugeln in %s." % [Pg.get("text", ""), AbilityData.title(int(o["of"])) if o.has("of") else "deiner Faehigkeit"]}
	var ab: Abilities = sim.abilities
	var fa := ab.find(o["fa"])
	var fb := ab.find(o["fb"])
	var ea := fa.el if fa != null else -1
	var eb := fb.el if fb != null else -1
	var P := pair(ea, eb)
	var c := {"id": o["id"], "type": o["type"], "key": o["key"], "fa": o["fa"], "fb": o["fb"], "title": fusion_name(o["fa"], o["fb"]), "kind": "Fusion",
		"reaction": {"name": P.get("name", ""), "text": P.get("text", "")},
		"element": "%s + %s" % [AbilityData.element_name(ea), AbilityData.element_name(eb)], "el": ea, "el2": eb,
		"form": fa.key if fa != null else "", "form2": fb.key if fb != null else "", "active": true, "rows": []}
	if o["type"] == "fusion":
		c["rank"] = 1
		c["new"] = true
		c["text"] = fusion_text(sim, o["key"], o["fa"], o["fb"])
		c["rows"] = [cooldown_row(sim, fa, fb)]
		c["hint"] = "Ihre Raenge folgen, wenn alle anderen Zauber voll sind."
		return c
	var rk: int = o["level"]
	c["rank"] = rk + 1
	c["new"] = false
	c["text"] = "\n".join(["Dieser Rang macht nur die Reaktion staerker. Die beiden Zauber bleiben, wie sie sind."] + fusion_picks(sim, o["key"], rk))
	c["rows"] = fusion_rows(sim, o["key"], rk, rk + 1)
	if AbilityData.choice_rank(rk + 1):
		c["variants"] = true
	return c

## The two cards of the choice rank a rank card of a fusion leads to.
func variant_cards(sim, c: Dictionary) -> Array:
	var r: int = c["rank"]
	var row: Array = _data()["fusion"][c["key"]]["rows"][clampi(int(r / 3.0) - 1, 0, 2)]
	var out: Array = []
	for k in 2:
		var v := c.duplicate()
		v.erase("variants")
		v["title"] = row[k * 3 + 1]
		v["text"] = row[k * 3 + 2]
		v["variant"] = "a" if k == 0 else "b"
		v["vkey"] = row[k * 3]
		v["owner"] = String(c["title"])
		v["rows"] = []
		v["other"] = row[(1 - k) * 3 + 1]
		out.append(v)
	return out

## A fusion card was taken (rx_take): the second ability leaves its place and goes on casting beside the first.
func take(sim, o: Dictionary) -> bool:
	var A: Array = sim.abilities.active
	var keep: Form = null
	var idx := -1
	for i in A.size():
		if A[i].id == o["fa"]:
			keep = A[i]
		if A[i].id == o["fb"]:
			idx = i
	if keep == null or idx < 0:
		return false
	var p: Form = A[idx]
	A.remove_at(idx)
	keep.fused = p.id
	keep.frank = 1
	keep.cooldown = minf(keep.cooldown, joint_cooldown(sim, keep, p))
	p.cooldown = 0.0
	fused.append(p)
	sim.emit({"t": "rx_fusion", "title": name_of(keep), "el": keep.el, "el2": p.el, "rank": 1, "x": sim.hero.x, "y": sim.hero.y})
	return true

## A gift was taken (rx_take "duo"): the reactions of its pair do a quarter more for the rest of the run.
func take_gift(sim, c: Dictionary) -> void:
	duo[c["key"]] = true
	sim.emit({"t": "rx_gift", "title": c.get("rname", ""), "el": c.get("el", -1), "el2": c.get("el2", -1)})

## A rank card of a fusion was taken (fmc_fusion_take): the rank rises, a choice is kept.
func rank_up(sim, c: Dictionary) -> bool:
	var e := entry(sim, c["key"])
	if e == null:
		return false
	e.frank = mini(AbilityData.MAX_RANK, maxi(1, e.frank) + 1)
	if c.has("variant"):
		var k := "x" + String(c["key"])
		if not sim.abilities.picks.has(k):
			sim.abilities.picks[k] = {}
		sim.abilities.picks[k][int(c["rank"])] = c["variant"]
	sim.emit({"t": "rx_fusion", "title": name_of(e), "el": e.el,
		"el2": partner(e).el, "rank": e.frank, "x": sim.hero.x, "y": sim.hero.y})
	return true

# ---------------------------------------------------------------- every step

func step(sim) -> void:
	_fx_step(sim)
	var i := pending.size() - 1
	while i >= 0:
		var p: Dictionary = pending[i]
		p["age"] += U.DT
		if p["age"] >= p["due"]:
			pending.remove_at(i)
			_run(sim, p)
		i -= 1
	_deaths(sim)
	_jumps(sim)
	_sparks(sim)
	_fields(sim)
	_pillars(sim)

func _run(sim, p: Dictionary) -> void:
	match int(p["kind"]):
		0:
			var l := _react(sim, p)
			if l <= 0.0:
				fire(sim, p["a"], p["b"], p["eid"], p["base"], p)
			else:
				p["kind"] = 1
				p["age"] = 0.0
				p["due"] = l
				pending.append(p)
		1:
			fire(sim, p["a"], p["b"], p["eid"], p["base"], p)
		2:
			var H: Horde = sim.horde
			var e := Form.alive(H, p["eid"])
			_rid = p["rid"]
			_eid = p["own"]
			if e >= 0 and _takes(sim, H, e):
				H.damage(sim, e, p["dmg"] * _strength(sim), 3, 270.0, false, true, RunStats.REACTION)
				sim.emit({"t": "rx_bolt_hit", "x": H.x[e], "y": H.y[e], "el": 2})

## The ignition frame (rx_react): the place follows the enemy; five reactions wait for the damage frame of their form.
func _react(sim, p: Dictionary) -> float:
	var H: Horde = sim.horde
	var i := Form.alive(H, p["eid"])
	var big := false
	if i >= 0:
		p["x"] = H.x[i]
		p["y"] = H.y[i]
		big = Form.boss(H, i)
	var k := key(p["a"], p["b"])
	sim.emit({"t": "rx_react", "x": p["x"], "y": p["y"], "el": p["b"], "big": big, "key": k})
	match k:
		"0_2":
			return lead(0.6)
		"1_2":
			return lead(0.64)
		"1_5":
			return lead(0.5)
		"2_5":
			p["targets"] = _verdict(sim, i)
			return lead(0.56)
		"2_6":
			return lead(0.8)
	return 0.0

## Who the Richtspruch strikes: the marked enemies in view and the one that set it off.
func _verdict(sim, t: int) -> Array:
	var H: Horde = sim.horde
	var view := U.view_rect(sim.hero.x, sim.hero.y, 0.0)
	var out: Array = []
	for i in H.count:
		if H.hp[i] > 0.0 and view.has_point(Vector2(H.x[i], H.y[i])) and (H.mark_until[i] > sim.time or i == t):
			out.append(H.ids[i])
	return out

## What the numbers of the reactions are multiplied with: half, more with equipment and talents.
static func _strength(sim) -> float:
	return STRENGTH * (1.0 + sim.gear.stat("rx_pct") + sim.talents.stat("rx_pct"))

## Does enemy e take the damage of the reaction under way (_rid)? It belongs to one at a time: for 1.5 s, the pause of a
## reaction on one enemy, and as long as that one goes on striking it. Only a newer one set off on itself takes over, and
## who reacted itself within that pause takes none of its neighbours.
func _takes(sim, H: Horde, e: int) -> bool:
	var now: float = sim.time
	if H.rx_by[e] == _rid:
		H.rx_by_t[e] = maxf(H.rx_by_t[e], now + HOLD)
		return true
	if _eid != H.ids[e]:
		if maxf(H.rx_by_t[e], maxf(H.rx_spell_t[e], H.rx_fuse_t[e])) > now:
			return false
	elif H.rx_by_t[e] > now and _rid < H.rx_by[e]:
		return false
	H.rx_by[e] = _rid
	H.rx_by_t[e] = now + time_of("spell_gap")
	return true

func _new_rid(eid: int) -> void:
	_rids += 1
	_rid = _rids
	_eid = eid

## A blow of a reaction (source -4: no element of its own, no choices of an ability); the equipment adds rx_pct
## (equipment_hit_bonus).
func _hit(sim, e: int, amount: float, kd: int, x0: float, y0: float, whole: bool = false) -> void:
	var H: Horde = sim.horde
	if e >= 0 and H.hp[e] > 0.0 and (whole or _takes(sim, H, e)):
		H.damage(sim, e, amount * _strength(sim), kd, U.pdir(x0, y0, H.x[e], H.y[e] - 10.0), false, true, RunStats.REACTION)

## Heals her; the equipment heals heal_pct more, within her life (run_stats_heal).
func _heal(sim, amount: float) -> void:
	var hero: Hero = sim.hero
	var h := clampf(amount, 0.0, hero.max_hp - hero.hp)
	if h > 0.0 and hero.hp > 0.0:
		h += clampf(h * sim.gear.stat("heal_pct"), 0.0, hero.max_hp - hero.hp - h)
		h *= hero.heal_mult
		hero.hp += h
		sim.healed += h
		sim.stats.heal(RunStats.REACTION, h, sim.time)
		sim.emit({"t": "rx_heal", "x": hero.x, "y": hero.y, "amount": h, "el": 5})

func _field(kind: String, x: float, y: float, r: float, dmg: float, dur: float, more: Dictionary = {}) -> Dictionary:
	if fields.size() >= FIELDS_MAX:
		return {}
	var f := {"kind": kind, "x": x, "y": y, "r": r, "dmg": dmg, "dur": dur, "age": 0.0, "next": 0.0, "hit": [], "id": ID0 + next_id, "rid": _rid, "own": _eid}
	next_id += 1
	f.merge(more, true)
	fields.append(f)
	return f

## The reaction of elements a and b at enemy eid (rx_fire); base is the damage it scales from, p the waiting reaction
## (its place, the targets of its form; an echo of a fusion).
func fire(sim, a: int, b: int, eid: int, base: float, p = null) -> void:
	var P := pair(a, b)
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var i := Form.alive(H, eid)
	var alive := i >= 0
	var hasp: bool = p != null
	if P.is_empty() or (not alive and not hasp):
		return
	if hasp and p.has("rid"):
		_rid = p["rid"]                # the echo of a fusion: the same reaction once more
		_eid = eid
	else:
		_new_rid(eid)
	var k := key(a, b)
	var g := GIFT_MORE if duo.has(k) else 1.0          # a gift: x1.25
	var dmg := maxf(4.0, float(U.gm_round((base * 2.0 + hero.power * 2.0) * g * fus_factor(sim, k))))
	var x0: float = p["x"] if hasp else H.x[i]
	var gy: float = p["y"] if hasp else H.y[i]
	var y0 := gy - 10.0
	var boss := alive and Form.boss(H, i)
	var io := time_of("hold_io")
	var fs := fus_size(sim, k)
	var kz := g * fs
	var echo: bool = hasp and p.get("echo", false)
	var now: float = sim.time
	var kd := b + 1
	seen[k] = int(seen.get(k, 0)) + 1
	fired += 1
	var ev := {"t": "rx_fire", "key": k, "name": P["name"], "a": a, "b": b, "x": x0, "y": gy, "echo": echo, "fusion": hasp and p.get("fusion", false),
		"r": 0.0, "points": PackedVector2Array()}
	match k:
		"0_1":    # Dampf: a cloud that slows and hurts
			_field("steam", x0, gy, 70.0 * kz, maxf(1.0, float(U.gm_round(dmg * 0.25))), 3.0 + io, {"el": 1, "next": io})
			ev["r"] = 70.0 * kz
		"0_2":    # Ueberladung: bursts and strikes the neighbours
			for e in Form.around(H, x0, gy, 80.0 * kz):
				_hit(sim, e, dmg, kd, x0, y0)
			ev["r"] = 80.0 * kz
		"1_2":    # Splitter: shatters, six shards fly
			for e in Form.around(H, x0, gy, 30.0):
				_hit(sim, e, dmg, kd, x0, y0)
			for s in 6:
				_field("shard", x0, gy, 10.0, maxf(1.0, float(U.gm_round(dmg * 0.5))), 0.5, {"el": 1, "angle": s * 60.0})
			ev["r"] = 30.0
		"0_3":    # Feuersturm: a fire twister moves on through them
			_field("twist", x0, gy, 46.0 * kz, maxf(1.0, float(U.gm_round(dmg * 0.3))), 3.0, {"el": 0, "angle": U.pdir(hero.x, hero.y, x0, y0)})
		"1_3":    # Blizzard: a snow storm that wanders and slows
			_field("twist", x0, gy, 60.0 * kz, maxf(1.0, float(U.gm_round(dmg * 0.2))), 4.0 + io, {"el": 1, "angle": U.pdir(hero.x, hero.y, x0, y0), "next": io})
		"2_3":    # Gewitterwolke: a cloud over her throws bolts
			_field("cloud", hero.x, hero.y, 180.0 * fs, maxf(1.0, float(U.gm_round(dmg * 0.5))), 4.0 * g + io, {"el": 2, "next": io})
		"0_4":    # Magma: the ground turns to lava
			_field("magma", x0, gy, 70.0 * kz, maxf(1.0, float(U.gm_round(dmg * 0.2))), 4.0 + io, {"el": 0, "next": io})
			ev["r"] = 70.0 * kz
		"1_4":    # Gletscher: ice spikes hold them fast, pillars stand as walls
			for e in Form.around(H, x0, gy, 90.0 * kz):
				_hit(sim, e, dmg * 0.6, kd, x0, y0)
				if not Form.boss(H, e):
					H.hit_stun[e] = maxf(H.hit_stun[e], 1.5)
			_pillars_add(x0, gy, 60.0 * kz)
			ev["r"] = 90.0 * kz
		"2_4":    # Erdung: a ring stuns for a moment
			for e in Form.around(H, x0, gy, 120.0 * kz):
				_hit(sim, e, dmg * 0.5, kd, x0, y0)
				if not Form.boss(H, e):
					H.hit_stun[e] = maxf(H.hit_stun[e], 1.0)
			ev["r"] = 120.0 * kz
		"0_5":    # Sonnenfeuer: the burn heals her
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
			if sparks.size() < SPARKS_MAX:
				sparks.append({"x": x0, "y": gy, "age": 0.0, "dur": 0.45, "heal": maxf(1.0, dmg * 0.15), "done": false, "id": ID0 + next_id})
				next_id += 1
		"1_5":    # Prisma: the light breaks into three beams
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
			var n := 0
			for e in Form.around(H, x0, gy, 260.0):
				if n >= 3.0 * g:
					break
				if e != i:
					_hit(sim, e, dmg * 0.7, kd, x0, y0)
					ev["points"].append(Vector2(H.x[e], H.y[e]))
					n += 1
		"2_5":    # Richtspruch: a bolt on everyone marked
			var L: Array = p["targets"] if hasp and p.has("targets") else _verdict(sim, i)
			for id in L:
				var e := Form.alive(H, id)
				if e >= 0:
					ev["points"].append(Vector2(H.x[e], H.y[e]))
					_hit(sim, e, dmg, kd, x0, y0)
		"0_6":    # Seelenbrand: black flames jump on at death
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
			var t := H.index_of(eid)
			if t >= 0:
				H.soul[t] |= 1
				H.burn_max(t, 180.0, dmg * 0.15 * STRENGTH, RunStats.REACTION)
		"1_6":    # Seelenfrost: the frozen fight for her when they fall
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
				var t := H.index_of(eid)
				if t >= 0:
					H.soul[t] |= 2
					if not boss:
						H.hit_stun[t] = maxf(H.hit_stun[t], 1.5)
		"2_6":    # Leerenblitz: pulls them together
			if alive:
				_hit(sim, i, dmg, kd, x0, y0)
			if not boss:
				var r := 160.0 * fs
				for e in H.count:
					if H.hp[e] > 0.0 and not Form.boss(H, e) and U.pdist(H.x[e], H.y[e], x0, gy) < r:
						H.push(e, U.pdir(H.x[e], H.y[e], x0, gy), 260.0)
				ev["r"] = r
		"3_4":    # Sandhose: hurls normal enemies into their neighbours
			_field("sandhose", x0, gy, 52.0 * kz, maxf(1.0, float(U.gm_round(dmg * 0.2))), 4.0, {"el": 4, "angle": U.pdir(hero.x, hero.y, x0, y0),
				"grab": 0.15, "slam": maxf(1.0, float(U.gm_round(dmg * 0.6))), "hurls": [], "thrown": 0})
		"3_5":    # Lichtschwingen: she is faster, her hits mark
			if alive:
				_hit(sim, i, dmg * 0.6, kd, x0, y0)
			var wd := 4.0 * kz
			wings_until = maxf(wings_until, now + wd)
			_field("wings", hero.x, hero.y, 20.0, 0.0, wd, {"el": 5})
		"3_6":    # Spuk: normal enemies near flee
			if alive:
				_hit(sim, i, dmg * 0.6, kd, x0, y0)
			var fr := 150.0 * kz
			var fu := now + 3.0
			for e in Form.around(H, x0, gy, fr):
				if e != i:
					_hit(sim, e, dmg * 0.25, kd, x0, y0)
				if H.hp[e] > 0.0 and not Form.boss(H, e) and not H.is_elite(e):
					H.fear_until[e] = fu
					H.fear_x[e] = x0
					H.fear_y[e] = gy
			goal_until = maxf(goal_until, fu)
			_field("spook", x0, gy, fr, 0.0, 3.0, {"el": 6})
			ev["r"] = fr
		"4_5":    # Bergkristall: lures them, shatters in light
			if alive:
				_hit(sim, i, dmg * 0.4, kd, x0, y0)
			var cx := x0
			var cy := gy
			if alive and not boss:
				var ad := U.pdir(hero.x, hero.y, x0, y0)
				cx += U.ldx(26.0, ad)
				cy += U.ldy(26.0, ad)
			_field("crystal", cx, cy, 110.0 * kz, maxf(1.0, float(U.gm_round(dmg * 1.2))), 5.0, {"el": 5, "wear": 0.0, "lure": 170.0 * kz})
			goal_until = maxf(goal_until, now + 5.0)
		"4_6":    # Erdgrab: swallows the badly hurt
			var gr := 100.0 * kz
			var v := Form.around(H, x0, gy, gr)
			for e in v:
				_hit(sim, e, dmg * 0.6, kd, x0, y0)
			for e in v:
				if H.hp[e] > 0.0 and not Form.boss(H, e) and not H.is_elite(e) and H.hp[e] < H.max_hp[e] * 0.3:
					ev["points"].append(Vector2(H.x[e], H.y[e]))
					_hit(sim, e, (H.hp[e] + 1.0) / STRENGTH, kd, x0, y0, true)     # swallowed whole, whatever the strength
			_field("grave", x0, gy, gr, 0.0, 1.3, {"el": 4})
			ev["r"] = gr
		"5_6":    # Finsternis: they take more, she takes less
			if alive:
				_hit(sim, i, dmg * 0.6, kd, x0, y0)
			_field("eclipse", x0, gy, 110.0 * kz, 0.0, 4.0, {"el": 6})
			ev["r"] = 110.0 * kz
	sim.emit(ev)
	_after(sim, k, a, b, eid, base, x0, y0, echo)

## After a reaction of pair k went off (fmc_fus_after): healing, slowing, the jump and the echo of its fusion.
func _after(sim, k: String, a: int, b: int, eid: int, base: float, x0: float, y0: float, echo: bool) -> void:
	if fusion_rank(sim, k) < 3:
		return
	var C := AbilityData.choice_cfg()
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	if fus_on(sim, k, "x_heal") and hero.hp > 0.0 and hero.hp < hero.max_hp:
		_heal(sim, hero.max_hp * C["fus_heal"])
	if fus_on(sim, k, "x_slow"):
		for e in H.count:
			if H.hp[e] > 0.0 and not Form.boss(H, e) and U.pdist(H.x[e], H.y[e], x0, y0 + 10.0) < C["fus_slow_r"]:
				Form.slow(H, e, C["fus_slow_frames"], C["fus_slow"])
	if echo or fx.size() >= FX_MAX:
		return
	if fus_on(sim, k, "x_echo"):
		fx.append({"a": a, "b": b, "eid": eid, "x": x0, "y": y0, "base": base * C["fus_echo"], "age": 0.0, "due": C["fus_echo_delay"], "rid": _rid})
	if fus_on(sim, k, "x_chain"):
		var n := -1
		var bd: float = C["fus_chain_r"]
		for e in H.count:
			if H.hp[e] > 0.0 and H.ids[e] != eid:
				var d := U.pdist(H.x[e], H.y[e], x0, y0 + 10.0)
				if d < bd:
					bd = d
					n = e
		if n >= 0:
			sim.emit({"t": "rx_link", "x": x0, "y": y0 + 10.0, "bx": H.x[n], "by": H.y[n], "el": b})
			fx.append({"a": a, "b": b, "eid": H.ids[n], "x": H.x[n], "y": H.y[n] - 10.0, "base": base * C["fus_chain"], "age": 0.0, "due": 0.12})

## The echoes and jumps of the fusions (fmc_step): an echo goes off at its enemy, or at the nearest within 140.
func _fx_step(sim) -> void:
	var H: Horde = sim.horde
	var i := fx.size() - 1
	while i >= 0:
		var f: Dictionary = fx[i]
		f["age"] += U.DT
		if f["age"] >= f["due"]:
			fx.remove_at(i)
			var t := Form.alive(H, f["eid"])
			if t < 0:
				var bd := 140.0
				for e in H.count:
					if H.hp[e] > 0.0:
						var d := U.pdist(H.x[e], H.y[e], f["x"], f["y"])
						if d < bd:
							bd = d
							t = e
			if t >= 0:
				var again := {"x": f["x"], "y": f["y"] + 10.0, "echo": true}
				if f.has("rid"):
					again["rid"] = f["rid"]
				fire(sim, f["a"], f["b"], H.ids[t], f["base"], again)
		i -= 1

## Who fell with soul burn or soul frost (rx_on_death): the flames jump to up to three neighbours, a knight of ice rises.
func _deaths(sim) -> void:
	var H: Horde = sim.horde
	for s in H.souls:
		if int(s["soul"]) & 1:
			var n := Form.around(H, s["x"], s["y"], 80.0)
			for k in mini(3, n.size()):
				if jumps.size() < JUMPS_MAX:
					var e := n[k]
					jumps.append({"x": s["x"], "y": s["y"], "eid": H.ids[e], "tx": H.x[e], "ty": H.y[e], "age": 0.0, "dur": 0.42, "dps": s["dps"], "id": ID0 + next_id})
					next_id += 1
		if int(s["soul"]) & 2 and fields.size() < 90:
			_new_rid(0)
			_field("ally", s["x"], s["y"], 60.0, maxf(4.0, float(U.gm_round(Heavy.WEAPON_DAMAGE))), 5.0, {"el": 1, "every": 0.6})

func _jumps(sim) -> void:
	var H: Horde = sim.horde
	var i := jumps.size() - 1
	while i >= 0:
		var j: Dictionary = jumps[i]
		j["age"] += U.DT
		var e := Form.alive(H, j["eid"])
		if e >= 0:
			j["tx"] = H.x[e]
			j["ty"] = H.y[e]
		if j["age"] >= j["dur"]:
			jumps.remove_at(i)
			if e >= 0:
				H.soul[e] |= 1
				H.burn_max(e, 180.0, j["dps"], RunStats.REACTION)
				sim.emit({"t": "rx_soul", "x": H.x[e], "y": H.y[e], "el": 6})
		i -= 1

func _sparks(sim) -> void:
	var i := sparks.size() - 1
	while i >= 0:
		var s: Dictionary = sparks[i]
		s["age"] += U.DT
		if not s["done"] and s["age"] >= s["dur"]:
			s["done"] = true
			_heal(sim, s["heal"])
		if s["age"] >= s["dur"] + 0.12:
			sparks.remove_at(i)
		i -= 1

func _pillars_add(x: float, y: float, r: float) -> void:
	for k in 6:
		var a := k * 60.0 + 15.0
		pillars.append({"x": x + U.ldx(r, a), "y": y + U.ldy(r * 0.8, a), "t": 5.0, "id": ID0 + next_id})
		next_id += 1
	while pillars.size() > PILLARS_MAX:
		pillars.remove_at(0)

func _pillars(sim) -> void:
	var i := pillars.size() - 1
	while i >= 0:
		var p: Dictionary = pillars[i]
		p["t"] -= U.DT
		if p["t"] <= 0.0:
			pillars.remove_at(i)
		else:
			Fields._pillar(sim, p)
		i -= 1

## The fields of the reactions (rx_field_step, rx_field_step_k72, combo_field_step for magma and the knight).
func _fields(sim) -> void:
	var i := fields.size() - 1
	while i >= 0:
		var f: Dictionary = fields[i]
		f["age"] += U.DT
		_rid = f["rid"]
		_eid = f["own"]
		match f["kind"]:
			"steam":
				_steam(sim, f)
			"shard":
				_shard(sim, f)
			"twist":
				_twist(sim, f)
			"cloud":
				_cloud(sim, f)
			"magma":
				_magma(sim, f)
			"sandhose":
				_sandhose(sim, f)
			"wings":
				f["x"] = sim.hero.x
				f["y"] = sim.hero.y
			"crystal":
				_crystal(sim, f)
			"eclipse":
				_eclipse(sim, f)
			"ally":
				_ally(sim, f)
		if f["age"] >= f["dur"]:
			if f["kind"] == "sandhose":
				for h in f["hurls"]:
					var e := Form.alive(sim.horde, h["eid"])
					if e >= 0:
						sim.horde.lift[e] = 0.0
			fields.remove_at(i)
		i -= 1

func _steam(sim, f: Dictionary) -> void:
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.4
	var H: Horde = sim.horde
	for e in Form.around(H, f["x"], f["y"], f["r"]):
		_hit(sim, e, f["dmg"], 2, f["x"], f["y"] - 10.0)
		Form.slow(H, e, 30.0, 0.9 if Form.boss(H, e) else 0.6)

func _shard(sim, f: Dictionary) -> void:
	f["x"] += U.ldx(340.0 * U.DT, f["angle"])
	f["y"] += U.ldy(340.0 * U.DT, f["angle"])
	var H: Horde = sim.horde
	var hit: Array = f["hit"]
	for e in Form.around(H, f["x"], f["y"], 14.0):
		if not hit.has(H.ids[e]):
			hit.append(H.ids[e])
			_hit(sim, e, f["dmg"], 2, f["x"], f["y"] - 10.0)

func _twist(sim, f: Dictionary) -> void:
	f["x"] += U.ldx(80.0 * U.DT, f["angle"])
	f["y"] += U.ldy(80.0 * U.DT, f["angle"])
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.25
	var H: Horde = sim.horde
	for e in Form.around(H, f["x"], f["y"], f["r"]):
		_hit(sim, e, f["dmg"], int(f["el"]) + 1, f["x"], f["y"] - 10.0)
		if f["el"] == 1:
			Form.slow(H, e, 30.0, 0.5)
		else:
			H.burn_time[e] = maxf(H.burn_time[e], 60.0)

## The storm cloud follows her and throws a bolt at the enemy nearest to her every 0.35 s (rx_strike).
func _cloud(sim, f: Dictionary) -> void:
	var hero: Hero = sim.hero
	f["x"] = lerpf(f["x"], hero.x, 0.1)
	f["y"] = lerpf(f["y"], hero.y, 0.1)
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.35
	var H: Horde = sim.horde
	var t := H.nearest(hero.x, hero.y, f["r"])
	if t < 0:
		return
	if pending.size() >= PENDING_MAX:
		pending.remove_at(0)
	pending.append({"kind": 2, "eid": H.ids[t], "dmg": f["dmg"], "age": 0.0, "due": lead(0.4), "rid": f["rid"], "own": f["own"]})
	f["struck"] = f["age"]
	sim.emit({"t": "rx_bolt", "x": H.x[t], "y": H.y[t], "cx": f["x"] + clampf(H.x[t] - f["x"], -50.0, 50.0), "cy": f["y"], "el": 2, "lead": lead(0.4)})

## Burning ground (cx_burn): strikes and sets alight every half second.
func _magma(sim, f: Dictionary) -> void:
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.5
	var H: Horde = sim.horde
	for e in Form.around(H, f["x"], f["y"], f["r"]):
		_hit(sim, e, f["dmg"], 1, f["x"], f["y"] - 10.0)
		H.burn_time[e] = maxf(H.burn_time[e], 60.0)
	sim.emit({"t": "rx_tick", "x": f["x"], "y": f["y"], "r": f["r"], "el": 0})

## The sand twister wanders, strikes every 0.3 s and every 0.35 s grabs a normal enemy (two in the air, five in all)
## that it hurls 70 out into its neighbours.
func _sandhose(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	var now: float = sim.time
	f["x"] += U.ldx(70.0 * U.DT, f["angle"])
	f["y"] += U.ldy(70.0 * U.DT, f["angle"])
	if f["age"] >= f["next"]:
		f["next"] = f["age"] + 0.3
		for e in Form.around(H, f["x"], f["y"], f["r"]):
			_hit(sim, e, f["dmg"], 5, f["x"], f["y"] - 10.0)
	var hurls: Array = f["hurls"]
	f["grab"] -= U.DT
	if f["grab"] <= 0.0 and hurls.size() < 2 and int(f["thrown"]) < 5 and f["age"] < f["dur"] - 0.6:
		f["grab"] = 0.35
		var best := -1
		var bd: float = f["r"]
		var cy: float = f["y"] - 10.0
		for e in H.count:
			if H.hp[e] > 0.0 and not Form.boss(H, e) and not H.is_elite(e) and H.hurl_until[e] <= now:
				var d := U.pdist(H.x[e], H.y[e], f["x"], cy)
				if d < bd:
					bd = d
					best = e
		if best >= 0:
			var a: float = U.pdir(f["x"], cy, H.x[best], H.y[best]) + sim.rng.randf_range(-30.0, 30.0)
			H.hurl_until[best] = now + 0.7
			f["thrown"] += 1
			hurls.append({"eid": H.ids[best], "t": 0.0, "x0": H.x[best], "y0": H.y[best], "tx": H.x[best] + U.ldx(70.0, a), "ty": H.y[best] + U.ldy(70.0, a) * 0.8})
	for k in range(hurls.size() - 1, -1, -1):
		var h: Dictionary = hurls[k]
		h["t"] += U.DT / 0.55
		var u := minf(1.0, h["t"])
		var e := Form.alive(H, h["eid"])
		if e >= 0:
			H.x[e] = lerpf(h["x0"], h["tx"], u)
			H.y[e] = lerpf(h["y0"], h["ty"], u)
			H.lift[e] = sin(u * PI) * 38.0
			H.hit_stun[e] = maxf(H.hit_stun[e], 0.2)
		if u >= 1.0:
			hurls.remove_at(k)
			if e >= 0:
				H.lift[e] = 0.0
			for v in Form.around(H, h["tx"], h["ty"] + 10.0, 44.0):
				_hit(sim, v, f["slam"], 5, h["tx"], h["ty"])
				if not Form.boss(H, v):
					H.hit_stun[v] = maxf(H.hit_stun[v], 0.4)
			sim.emit({"t": "rx_land", "x": h["tx"], "y": h["ty"], "r": 44.0, "el": 4})

## The mountain crystal lures normal enemies near; each one at it wears it down, it shatters after about six seconds
## of blows or when its time is over, and its light strikes everyone around.
func _crystal(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	H.lures.push_front(Vector3(f["x"], f["y"], f["lure"]))
	var n := 0
	for e in H.count:
		if H.hp[e] > 0.0 and not Form.boss(H, e) and U.pdist(H.x[e], H.y[e], f["x"], f["y"]) < 26.0:
			n += 1
	f["wear"] += mini(3, n) * U.DT
	if f["wear"] >= 6.0 and f["age"] < f["dur"] - 0.05:
		f["dur"] = f["age"] + 0.05
	if f["age"] >= f["dur"] - 0.05 and not f.has("burst"):
		f["burst"] = true
		for e in Form.around(H, f["x"], f["y"] + 10.0, f["r"]):
			_hit(sim, e, f["dmg"], 6, f["x"], f["y"])
		sim.emit({"t": "rx_shatter", "x": f["x"], "y": f["y"], "r": f["r"], "el": 5})

## The darkness: everyone in it takes a fifth more damage while it lasts (curse_until, spell_mark_factor).
func _eclipse(sim, f: Dictionary) -> void:
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + 0.25
	var H: Horde = sim.horde
	for e in H.count:
		if H.hp[e] > 0.0 and U.pdist(H.x[e], H.y[e], f["x"], f["y"]) < f["r"]:
			H.hex_until[e] = maxf(H.hex_until[e], sim.time + 0.4)

## The knight of ice of a soul frost: walks to the enemy nearest to her and strikes it every 0.6 s (cx_ally, "knight").
func _ally(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var t := H.nearest(hero.x, hero.y, 420.0)
	var gx := hero.x
	var gy := hero.y
	if t >= 0:
		gx = H.x[t]
		gy = H.y[t]
	var dd := U.pdist(f["x"], f["y"], gx, gy)
	var a := U.pdir(f["x"], f["y"], gx, gy)
	if dd > 24.0:
		f["x"] += U.ldx(minf(dd - 20.0, 220.0 * U.DT), a)
		f["y"] += U.ldy(minf(dd - 20.0, 220.0 * U.DT), a)
	if f["age"] < f["next"]:
		return
	f["next"] = f["age"] + f["every"]
	if t >= 0 and U.pdist(f["x"], f["y"], H.x[t], H.y[t]) < 90.0:
		f["strike"] = f["age"]
		var tx := H.x[t]
		var ty := H.y[t]
		for e in Form.around(H, tx, ty, f["r"] * 0.6):
			_hit(sim, e, f["dmg"], 2, f["x"], f["y"] - 10.0)
		sim.emit({"t": "rx_strike", "x": tx, "y": ty, "el": 1})

# ---------------------------------------------------------------- what the rest of the game asks

## Her pace from the reactions (rx_move_factor): the wings of light, 25 % faster.
func move_factor(sim) -> float:
	return 1.25 if wings_until > sim.time else 1.0

## The damage she takes from the reactions (rx_damage_taken): 25 % less inside a Finsternis.
func taken(sim) -> float:
	for f in fields:
		if f["kind"] == "eclipse" and f["age"] < f["dur"] and U.pdist(sim.hero.x, sim.hero.y, f["x"], f["y"]) < f["r"]:
			return 0.75
	return 1.0

## The element an enemy shows on its body (rx_status_el): its state while it holds, -1 none.
func state_of(sim, i: int) -> int:
	var H: Horde = sim.horde
	return H.rx_el[i] if H.rx_until[i] > sim.time else -1

## What the reactions show while they last: {id, x, y, look, el, ...} as Form.pictures (fx_abilities.gd).
func pictures(sim) -> Array:
	var out: Array = []
	for f in fields:
		var age: float = f["age"]
		var k := clampf(minf(age / 0.2, (float(f["dur"]) - age) / 0.3), 0.0, 1.0)
		var el: int = f["el"]
		match f["kind"]:
			"steam":    # thin grey wisps that take the world light, never a glowing field (style_colors steam)
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": f["kind"], "look": "steam", "r": f["r"], "k": k, "el": el})
			"magma", "spook", "grave", "eclipse":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": f["kind"], "look": "field", "r": f["r"], "k": k, "el": el, "core": true})
			"wings":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "wings", "look": "field", "r": 40.0, "k": k, "el": el, "core": true})
			"shard":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "shard", "dir": f["angle"], "look": "shot", "h": 14.0, "s": 0.6, "el": el, "lit": 0.25})
			"twist", "sandhose":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": f["kind"], "k": k, "look": "ring", "arcs": 3 if f["kind"] == "twist" else 4, "arc": 50.0, "rr": f["r"],
					"sq": 0.6, "rot": age * 600.0, "dur": f["dur"], "age": age, "el": el})
			"cloud":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "cloud", "look": "shot", "h": 165.0, "s": 2.6 * k, "lit": 0.6, "el": el})
			"crystal":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "crystal", "k": k, "look": "shot", "h": 22.0, "s": 1.6 * k, "el": el})
				out.append({"id": f["id"] + 50000, "x": f["x"], "y": f["y"], "look": "field", "r": f["r"] * 0.35, "k": k, "el": el, "core": true})
			"ally":
				out.append({"id": f["id"], "x": f["x"], "y": f["y"], "rx": "ally", "k": k, "look": "shot", "h": 24.0, "s": 1.2 * k, "el": el})
	for p in pillars:
		var t: float = p["t"]
		out.append({"id": p["id"], "x": p["x"], "y": p["y"], "rx": "pillar", "look": "rock", "r": 16.0, "k": clampf(minf(t, 5.0 - t) / 0.3, 0.0, 1.0), "el": 1})
	var hero: Hero = sim.hero
	for s in sparks:
		var u := clampf(float(s["age"]) / float(s["dur"]), 0.0, 1.0)
		if u < 1.0:
			out.append({"id": s["id"], "x": lerpf(s["x"], hero.x, u), "y": lerpf(s["y"], hero.y, u), "rx": "spark", "look": "shot", "h": 24.0 + sin(u * PI) * 26.0, "s": 0.7, "el": 5})
	for j in jumps:
		var u := clampf(float(j["age"]) / float(j["dur"]), 0.0, 1.0)
		out.append({"id": j["id"], "x": lerpf(j["x"], j["tx"], u), "y": lerpf(j["y"], j["ty"], u), "rx": "jump", "look": "shot", "h": 20.0 + sin(u * PI) * 40.0, "s": 0.8, "el": 6})
	return out

## Numbers that change with every difference (two runs with the same seed must agree).
func state() -> Array:
	return [fired, pending.size(), fields.size(), pillars.size(), jumps.size(), fx.size(), fused.size(), snappedf(wings_until, 0.001)]
