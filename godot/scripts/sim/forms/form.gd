class_name Form
extends RefCounted
## A learned ability of the run. Its form is the flow (what happens when), its element decides look and status, and
## the rule of its own is the part of the flow only this ability has. The scripts beside this one hold one form
## each; the numbers come from AbilityData. Every form reports what happened as events that carry `id`, `el` and
## `form`, so the picture (fx_abilities.gd) can show any form in any element.

var id := 0
var key := ""                     # the form: "geschoss", "kette", "nova", "aura", "schild", "begleiter"
var el := AbilityData.STEEL
var part_of := false              # what the runes of an ability leave (FormRune): no ability of the build
var active := true
var rank := 1
var cooldown := 0.0               # active, without her weapon (tests, measuring): steps until the next cast; in the game 0, the hits throw it
var casts := 0
## What the picture shows of this ability while it lasts (fx_abilities.gd reads it every frame). Each is a dictionary
## with at least `id`, `x`, `y` (its ground point) and `look`: "shot" (a hot head with light and wake, `h` art pixels
## over the ground, size `s`), "field" (a restless light of the element on the ground, radius `r`, strength `k`),
## "rock" (a ball of the element, radius `r`, turned by `spin`) or "" (nothing to see right now).
var things: Array = []
var next_thing := 1
var area_k := 1.0                 # what her equipment (later the talents) gives on top (tune): area, cooldown, fields,
var cdr_k := 1.0                  # one more of the form
var dur_k := 1.0
var extra := 0
var _more_key := "pj_"            # the value of her equipment that gives it
static var bench_scale := 1.0      # measuring only (godot/tests/bench.gd): all damage of abilities times this
## Thrown as if she stood elsewhere (Throws.there, the patterns of the runes): that ground point while it casts, INF else.
## What it leaves keeps the point ("at") and does not walk with the hero.
var place := Vector2.INF
var runes: Array[String] = []     # the runes in its sockets (Runes)
## How much wider the lines of the ability that acts right now are (seg): the rune Riese. Set round its cast and step.
static var wide := 1.0
var _plain := {}                  # the values without the rune Riese, and with it
var _giant := {}
const THINGS_MAX := 72            # FM_FX_MAX: the oldest goes when more are running
const THINGS_RUNES := 120         # with runes (Runes) an ability throws more at once
const CALM_AT := 12               # so many things of an ability work in every step (turn)

func setup(ability_id: int) -> void:
	id = ability_id
	key = AbilityData.form_key(id)
	_more_key = "pj_" + String(AbilityData.entry(id).get("form_key", ""))
	el = AbilityData.element_of(id)
	active = AbilityData.is_active(id)

func title() -> String:
	return AbilityData.title(id)

## Values at a rank (the own rank by default) and the hero's power of now.
func values(sim, lv: int = -1) -> Dictionary:
	return values_at(sim.hero.power, rank if lv < 0 else lv)

func values_at(power: float, lv: int) -> Dictionary:
	var v := AbilityData.values(id, lv, power, area_k, cdr_k, extra) if active else AbilityData.passive(id, lv, power)
	if not runes.has("riese"):
		return v
	if not is_same(v, _plain):
		_plain = v
		_giant = RuneWork.giant(v)
	return _giant

## How much larger it is: the rune Riese.
func size() -> float:
	return RuneWork.GIANT_R if runes.has("riese") else 1.0

## One step of the ability, one cast: its lines are as wide as its runes make them.
func run(sim) -> void:
	wide = size()
	step(sim)
	wide = 1.0
	if not active:
		_mend_step(sim)

func fire(sim, v: Dictionary) -> bool:
	wide = size()
	var ok := cast(sim, v)
	wide = 1.0
	return ok

## Takes over what her equipment gives this ability (Abilities.step, each step): the area and cooldown of the hero
## (spell_area, spell_cdr), the duration of fields (dur_pct) and one more of its form (pj_<form>; only abilities that
## name a form key of their own, as fm_key).
func tune(sim) -> void:
	area_k = sim.hero.spell_area
	cdr_k = sim.hero.spell_cdr
	dur_k = 1.0 + sim.gear.stat("dur_pct") + sim.talents.stat("dur_pct")
	extra = int(roundf(sim.gear.stat(_more_key)))          # Gear.form_extra

## Kind of damage for the picture of a hit: 0 blade and steel, else element + 1 (1 fire, 2 ice, 3 lightning, ...).
func kind() -> int:
	return el + 1

## What every event of this ability carries.
func tag(t: String, more: Dictionary = {}) -> Dictionary:
	var e := {"t": t, "id": id, "el": el, "form": key, "rank": rank}
	e.merge(more)
	return e

# ---------------------------------------------------------------- what a form may answer

## Active: casts when it finds its target; true when it did (the cooldown starts).
func cast(_sim, _v: Dictionary) -> bool:
	return false

## Every step: what the ability keeps running (shots in flight, a companion, a shield, an aura).
func step(_sim) -> void:
	pass

## Passive: it works once more right now (the runes Ausweichen and Vergeltung).
func act(_sim) -> void:
	pass

## Learned or raised: the old rank is 0 when it is new.
func ranked(_sim, _old: int) -> void:
	pass

## A hit on the hero: returns what is left for her life.
func absorb(_sim, amount: float) -> float:
	return amount

## Rows of the level-up card: [label, value at rank a, value at rank b].
func rows(_power: float, _a: int, _b: int) -> Array:
	return []

## The same with what every ability that protects her does besides: less damage from every hit (AbilityData.ward).
func all_rows(power: float, a: int, b: int) -> Array:
	var r := rows(power, a, b)
	if not active:
		var M := AbilityData.mend(id)
		if not M.is_empty() and not AbilityData.bare:
			r.append([M["row"], _mend_says(values_at(power, a)["mend"], id), _mend_says(values_at(power, b)["mend"], id)])
		r.append(["Weniger Schaden", "%d %%" % roundi(AbilityData.ward(a) * 100.0), "%d %%" % roundi(AbilityData.ward(b) * 100.0)])
	return r

## Passive: an enemy touches the hero, every moment of contact (spell_event_touch).
func touch(_sim, _i: int) -> void:
	pass

## Passive: the hero begins a roll (spell_event_roll).
func roll(_sim) -> void:
	pass

## Passive: a blow met the protection of her roll (spell_event_perfect_dodge).
func perfect(_sim) -> void:
	pass

## Passive: an enemy of the horde has fallen at (x, y).
func fallen(_sim, _x: float, _y: float) -> void:
	pass

## Passive: a hit reached her life (pv3_after_damage).
func after_hit(_sim) -> void:
	pass

## Passive: factor on a blow of her weapon (fm_schritt_factor).
func weapon_factor(_sim) -> float:
	return 1.0

## Passive: factor on the damage she takes (ab3_damage_taken).
func taken_factor(_sim) -> float:
	return 1.0

## Passive: a shot of enemy `src` flying with (vx, vy) and `amount` damage reaches her; true when the ability takes it
## (spell_bullet_intercept).
func bullet(_sim, _src: int, _vx: float, _vy: float, _amount: float) -> bool:
	return false

## The pictures of this ability (default: its things).
func pictures() -> Array:
	return things

# ---------------------------------------------------------------- shared steps of the forms

## A new thing of this ability; the oldest goes when too many run (fm_fx_add).
func add_thing(t: Dictionary) -> Dictionary:
	if things.size() >= (THINGS_MAX if runes.is_empty() else THINGS_RUNES):
		things.remove_at(0)
	t["id"] = next_thing
	next_thing += 1
	if not t.has("age"):
		t["age"] = 0.0
	if place != Vector2.INF:
		t["at"] = place
	if t.has("s") and runes.has("riese"):
		t["s"] *= RuneWork.GIANT_R
	things.append(t)
	return t

## Ages every thing by one step, lets `fn` move it and drops it once its time is up (fm_step).
func run_things(sim, fn: Callable) -> void:
	var i := things.size() - 1
	while i >= 0:
		var t: Dictionary = things[i]
		t["age"] += U.DT
		fn.call(sim, t)
		if t["age"] >= t["dur"]:
			things.remove_at(i)
		i -= 1

## Runes put dozens of things of one ability into the level, and what works on everyone near it asks the whole horde each
## step. Beyond CALM_AT of them they take turns: 0 = not in this step, else for how many steps this one counts.
func turn(sim, t: Dictionary) -> int:
	var n := clampi(ceili(things.size() / float(CALM_AT)), 1, 5)
	return n if (sim.tick + int(t["id"])) % n == 0 else 0

## The enemy a form with a direction aims at: the nearest one in reach.
func goal(sim, reach: float) -> int:
	return sim.horde.nearest(sim.hero.x, sim.hero.y, reach)

## What comes from the hero's hand (Glutodem, Blitzschere, Nachtkrallen) walks with her; thrown from
## another place it stands there.
static func follow(sim, f: Dictionary) -> void:
	var at: Vector2 = f.get("at", Vector2(sim.hero.x, sim.hero.y))
	f["x"] = at.x
	f["y"] = at.y

## Bosses are never pushed, frozen, thrown, stunned or eaten (boss_is_actor): an entry of the horde with F_BOSS.
static func boss(H: Horde, i: int) -> bool:
	return H.flags[i] & Horde.F_BOSS != 0

## A second group (twin fireballs, twin wells): the nearest enemy in reach standing clear of the first explosion (spell_second_target).
static func second_target(sim, first: int, radius: float, reach: float) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var best := first
	var bd := reach
	for i in H.count:
		if H.hp[i] <= 0.0 or U.pdist(H.x[i], H.y[i], H.x[first], H.y[first]) <= radius * 1.5 or not H.visible(i):
			continue
		var d := U.pdist(H.x[i], H.y[i], hero.x, hero.y)
		if d < bd:
			bd = d
			best = i
	return best

## A state lies on the enemy: burning, slowed, stunned or marked (spell_status_on).
static func status_on(sim, i: int) -> bool:
	var H: Horde = sim.horde
	return H.burn_time[i] > 0.0 or H.slow_time[i] > 0.0 or H.hit_stun[i] > 0.0 or H.mark_until[i] > sim.time

## The enemy with this id while it lives, else -1.
static func alive(H: Horde, eid: int) -> int:
	if eid <= 0:
		return -1
	var i := H.index_of(eid)
	return i if i >= 0 and H.hp[i] > 0.0 else -1

## A hit of this ability (spell_v2_hit): false when the enemy was dead already.
func hit(sim, i: int, amount: float, dir: float) -> bool:
	var H: Horde = sim.horde
	if i < 0 or H.hp[i] <= 0.0:
		return false
	dmg(sim, i, maxf(1.0, amount), dir)
	return true

## Every blow of this ability on an enemy goes here, then to the horde; the blow leaves its element or sets a reaction off
## (Reactions.hit), and its runes make something of it (RuneWork.hit).
func dmg(sim, i: int, amount: float, dir: float) -> void:
	var H: Horde = sim.horde
	var all: float = amount * sim.ability_factor(el) * bench_scale   # element, spell damage, Machtfluss of talents and equipment (apply_attack_damage)
	H.damage(sim, i, all, kind(), dir, false, true, id)
	sim.reactions.hit(sim, i, self, H.last_actual)
	if not runes.is_empty():
		sim.runes.work.hit(sim, self, i, amount, dir)

## Strikes everyone round a ground point (spell_v2_area); how many it struck.
func area(sim, px: float, py: float, r: float, amount: float) -> int:
	var H: Horde = sim.horde
	var n := 0
	for i in around(H, px, py, r):
		if hit(sim, i, amount, U.pdir(px, py - 10.0, H.x[i], H.y[i] - 10.0)):
			n += 1
	return n

## The enemy that strikes the hero in this very moment (fm_hitter: a touch, a heavy blow, a shot), -1 without one.
static func hitter(sim) -> int:
	return alive(sim.horde, sim.hit_by)

## Who the answer goes to: the hitter, and for a blow of a boss (it carries no sender, Hazards) the nearest boss, so what
## protects her answers and heals in the fight against a boss too (user 26.12.2026).
static func striker(sim) -> int:
	if sim.hit_by != 0 or sim.bosses.list.is_empty():
		return hitter(sim)
	return near_boss(sim, INF)

## Whether an answer leaves enemy i unhurt: a boss that struck without a sender. Before, the answers never reached a boss;
## they give her life now, but its fight stays as long as it was.
static func spared(sim, i: int) -> bool:
	return sim.hit_by == 0 and boss(sim.horde, i)

## The living boss next to her whose body lies within r; -1 without one.
static func near_boss(sim, r: float) -> int:
	if sim.bosses.list.is_empty():
		return -1
	var H: Horde = sim.horde
	var best := -1
	for i in H.count:
		if boss(H, i) and H.hp[i] > 0.0:
			var d := gap(sim, i)
			if d <= r:
				best = i
				r = d
	return best

## From her to the body of a boss, to the middle of every other enemy.
static func gap(sim, i: int) -> float:
	var H: Horde = sim.horde
	return maxf(0.0, U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y) - (H.body_r[i] if boss(H, i) else 0.0))

## Status times count steps: seconds of GameMaker rounded to its 60 steps.
static func frames(sec: float) -> float:
	return float(U.gm_round(sec * U.FPS))

## Enemies whose bodies lie within r of a ground point (spell_targets at y - 10).
static func around(H: Horde, px: float, py: float, r: float) -> PackedInt32Array:
	return H.in_radius(px, py - 10.0, r)

## Enemies around a ground point, the strongest first: elites, then by life (fm_strong; a boss would lead).
static func strong(H: Horde, px: float, py: float, r: float) -> Array:
	if H.forced >= 0:
		return [H.forced]
	var L: Array = []
	for i in around(H, px, py, r):
		L.append([(1.0e9 if H.is_elite(i) else 0.0) + H.hp[i], i])
	L.sort_custom(func(a, b): return a[0] > b[0] if a[0] != b[0] else a[1] < b[1])
	var out: Array = []
	for p in L:
		out.append(p[1])
	return out

## The enemy in reach with the most others within `near`: the middle of the densest group; k: the k-th best (fm_dense).
static func dense(H: Horde, px: float, py: float, r: float, near: float, k: int = 0) -> int:
	var T := around(H, px, py, r)
	var n := T.size()
	if n == 0:
		return -1
	var L: Array = []
	var stp := maxi(1, ceili(n / 14.0))
	var i := 0
	while i < n:
		var e := T[i]
		var c := 0
		for j in n:
			if U.pdist(H.x[e], H.y[e], H.x[T[j]], H.y[T[j]]) <= near:
				c += 1
		L.append([c, e])
		i += stp
	L.sort_custom(func(a, b): return a[0] > b[0] if a[0] != b[0] else a[1] < b[1])
	return L[mini(k, L.size() - 1)][1]

## Enemies whose bodies touch the segment from (ax, ay) to (bx, by) on the ground, w to each side (fm_st_seg,
## spell_v2_line).
static func seg(H: Horde, ax: float, ay: float, bx: float, by: float, w: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	var a := Vector2(ax, ay)
	var b := Vector2(bx, by)
	w *= wide
	for i in around(H, (ax + bx) * 0.5, (ay + by) * 0.5, a.distance_to(b) * 0.5 + w):
		var p := Vector2(H.x[i], H.y[i])
		if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) <= w + H.body_r[i]:
			out.append(i)
	return out

## How far along the line from (px, py) in direction `aim` the enemy stands (fm_st_way).
static func way(H: Horde, i: int, px: float, py: float, aim: float) -> float:
	return (H.x[i] - px) * U.ldx(1.0, aim) + (H.y[i] - py) * U.ldy(1.0, aim)

## Up to n targets around a point within r, nearest first, the given one first (fm_targets_near).
static func near_list(H: Horde, px: float, py: float, r: float, n: int, first: int) -> Array:
	if H.forced >= 0:
		return [first]
	var out: Array = [first]
	var L: Array = []
	for i in H.count:
		if H.hp[i] <= 0.0 or i == first or absf(H.x[i] - px) > r or absf(H.y[i] - py) > r:
			continue
		var d := U.pdist(px, py, H.x[i], H.y[i])
		if d <= r:
			L.append([d, i])
	L.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	for p in L:
		if out.size() >= n:
			break
		out.append(p[1])
	return out

## Heals the hero; returns what it healed (the picture shows it). The equipment heals heal_pct of it more, within
## her life (run_stats_heal, equipment_heal_bonus).
func heal(sim, amount: float) -> float:
	var h := gain(sim, amount, "ab_heal")
	if not runes.is_empty():
		sim.runes.work.healed(sim, self, h)
	return h

# ---------------------------------------------------------------- every ability that protects her heals

## Each heals by its own deed (user 26.12.2026, AbilityData.mend); the form calls mend() where the deed happens. What
## comes together within MEND_GAP is one heal, so a crowd is one light on her and not thirty, and a deed inside a blow
## heals after it. Against a boss alone there is no crowd: it counts as BOSS_COUNTS enemies.
const BOSS_COUNTS := 4.0
const MEND_GAP := 1.0

var _mend_sum := 0.0
var _mend_wait := 0.0
var _mend_used := 0.0            # deeds that counted already, comes down to nothing within `again` seconds
var _mend_at := Vector2.INF      # where the last deed happened (the light comes from there)

## `times` deeds at `at` (INF: at her): enemies, seconds or life, whatever its formula is made for.
func mend(sim, times: float, at: Vector2 = Vector2.INF) -> void:
	var M := AbilityData.mend(id)
	if M.is_empty() or AbilityData.bare or times <= 0.0:
		return
	var n := minf(times, float(M["most"]) - _mend_used)
	if n <= 0.0:
		return
	_mend_used += n
	_mend_sum += n * float(values(sim)["mend"])
	_mend_at = at

## How much an enemy counts for a heal.
static func counts(H: Horde, i: int) -> float:
	return BOSS_COUNTS if boss(H, i) else 1.0

func _mend_step(sim) -> void:
	if _mend_used > 0.0:
		var M := AbilityData.mend(id)
		_mend_used = maxf(0.0, _mend_used - float(M["most"]) / float(M["again"]) * U.DT)
	_mend_wait = maxf(0.0, _mend_wait - U.DT)
	if _mend_sum <= 0.0 or _mend_wait > 0.0:
		return
	if sim.hero.hp > 0.0 and heal(sim, _mend_sum) > 0.0:
		_mend_wait = MEND_GAP
		if _mend_at != Vector2.INF:
			sim.emit(tag("ab_mend", {"x": sim.hero.x, "y": sim.hero.y, "from": _mend_at}))
	_mend_sum = 0.0

static func _mend_says(v: float, id_: int) -> String:
	return "%d %%" % roundi(v * 100.0) if AbilityData.mends_part(id_) else "%.1f" % v

## The heal itself, shown by event `t`.
func gain(sim, amount: float, t: String) -> float:
	var hero: Hero = sim.hero
	var h := clampf(amount, 0.0, hero.max_hp - hero.hp)
	if h > 0.0:
		h += clampf(h * sim.gear.stat("heal_pct"), 0.0, hero.max_hp - hero.hp - h)
		h *= hero.heal_mult                # Arkane Hingabe heals less
		hero.hp += h
		sim.healed += h
		sim.stats.heal(id, h, sim.time)
		sim.emit(tag(t, {"x": hero.x, "y": hero.y, "amount": h}))
	return h

## Is the ground point inside the play area and free of walls (a rolling stone, a thrown enemy stop there)?
static func open(sim, px: float, py: float, r: float) -> bool:
	var play: Rect2 = sim.map.play
	return px > play.position.x + r and py > play.position.y + r and px < play.end.x - r and py < play.end.y - r and not sim.map.blocked(px, py, r)

## The nearest living enemy that is not taken yet and whose feet lie within reach of a point (fm_kt_next); -1 without.
static func next_free(H: Horde, px: float, py: float, reach: float, taken: Array) -> int:
	var best := -1
	var bd := reach
	for i in H.count:
		if H.hp[i] <= 0.0 or absf(H.x[i] - px) >= bd or absf(H.y[i] - py) >= bd:
			continue
		var d := U.pdist(px, py, H.x[i], H.y[i])
		if d < bd and not taken.has(H.ids[i]):
			bd = d
			best = i
	return best

## An enemy catches fire from this ability (the stronger flame stays; the damage meter books it to this ability).
func burn(H: Horde, i: int, steps: float, dps: float) -> void:
	H.burn_max(i, steps, dps * bench_scale, id)

## An enemy is slowed (frost): the stronger slow stays while one runs.
static func slow(H: Horde, i: int, steps: float, factor: float) -> void:
	H.slow_factor[i] = minf(H.slow_factor[i] if H.slow_time[i] > 0.0 else 1.0, factor)
	H.slow_time[i] = maxf(H.slow_time[i], steps)

## An enemy is shocked: it twitches and walks slower for these steps.
static func shock(H: Horde, i: int, steps: float) -> void:
	H.shock_time[i] = maxf(H.shock_time[i], steps)

## A normal enemy freezes in place for these seconds.
static func freeze(H: Horde, i: int, seconds: float) -> void:
	if H.hold_free[i] > 0.0:           # it shook a hold off just now (Horde.HOLD_FREE)
		return
	H.hit_stun[i] = maxf(H.hit_stun[i], seconds)
	H.frozen[i] = maxf(H.frozen[i], seconds)

## A fixed pseudo-random number 0..1 for (i, s): places in a rain, the slip of the hail (fm_h).
static func hh(i: float, s: float) -> float:
	return fposmod(absf(sin(i * 12.9898 + s * 78.233)) * 43758.5453, 1.0)

## A thing that only shows something; its form moves it (a crater, a rock of a scree, the ice of a hail).
func add_picture(t: Dictionary) -> Dictionary:
	t["pic"] = true
	return add_thing(t)

static func fmt(v: float) -> String:
	return "%d" % int(roundf(v))

const TIME_ROW := "Dauer des Auto-Hits"

## How long the hit takes that throws it, at two ranks: the row of an active ability on its cards (Blows.wind).
func time_row(va: Dictionary, vb: Dictionary) -> Array:
	return [TIME_ROW, secs(Blows.wind(self, va["cooldown"]) / 60.0), secs(Blows.wind(self, vb["cooldown"]) / 60.0)]

static func secs(v: float) -> String:
	return ("%.2f s" % v) if absf(v * 10.0 - roundf(v * 10.0)) > 0.001 else ("%.1f s" % v)
