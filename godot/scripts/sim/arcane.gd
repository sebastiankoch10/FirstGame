class_name Arcane
extends RefCounted
## The Arkanistin's staff: her nine automatic spells as in GameMaker (class_weapon_auto_step, class_move_release,
## class_effects_step, the wand bolt of spell_projectile_step, weapon_seq_advance, weapon_seq_break). A spell aims at
## the nearest target in reach (a boss first, combat_nearest), raises the staff, releases on the release step of its
## timeline and finishes the pose; the place and direction it aims at are those of its start. An area strikes by its
## own clock: the sickle 0.09 s after the release, the glyph after 0.3 s, a star 1 s after it leaves the staff.
##   1 Sternenbolzen  a bolt at the target           6 Supernova     a star that pulls the horde together, two blasts
##   2 Sternensichel  a sickle of 120 degrees         7 Sternenlanze  a longer sickle, cut the other way round
##   3 Glyphenkreis   a circle under the target       8 Doppelnova    a nova on the target and one on a second group
##   4 Sternenorb     a star falls on the target      9 Kometenfall   a large star from high above
##   5 Sternenfaecher three bolts in a fan
## Until the talent net stands, spells 4-6 open at hero level 5 and spells 7-9 at level 10, as the Samurai's combos
## (DECISIONS 21.12.2026); without talents GameMaker has only spell 1. With six spells damage sets the sequence back to
## spell 1. Her fox (Fox) only shows: it has no body and deals no damage.

const WEAPON_DAMAGE := 56.0       # weapon_definition Mage "Sternenstab" with weapon_balance
const POWER_SCALE := 1.0
const WEAPON_COOLDOWN := 72.0     # steps
const RANGE := 480.0
const BOLT_SPEED := 10.0          # world units per step
const BOLT_RADIUS := 10.0         # damage radius at its nose
const BOLT_NOSE := 26.0           # the nose lies a quarter of its 104 px picture ahead (spell_projectile_step)
const BOLT_OFF := 23.0            # it leaves the staff this far ahead of her, 20 above her feet
const BOLT_FAN := 14.0            # Sternenfaecher: degrees between the bolts
const FLOW_LEVEL := 5             # hero level that opens spells 4-6
const FINALE_LEVEL := 10          # hero level that opens spells 7-9
## damage factor, bolts, radius of the nine spells (weapon_move_numbers Mage)
const NUMBERS := [[1.0, 1, 0.0], [1.4, 1, 155.0], [1.8, 1, 130.0], [3.5, 1, 170.0], [0.9, 3, 0.0], [3.5, 1, 190.0],
	[2.2, 1, 210.0], [2.5, 1, 160.0], [5.0, 1, 230.0]]
const NAMES := ["Sternenbolzen", "Sternensichel", "Glyphenkreis", "Sternenorb", "Sternenfaecher", "Supernova", "Sternenlanze",
	"Doppelnova", "Kometenfall"]
## steps of the pose and step of the release of each spell (attack_timeline mage_1..mage_4 as class_move_timeline picks them)
const TIMELINE := [[30, 12], [30, 12], [30, 12], [44, 22], [30, 12], [44, 22], [30, 12], [44, 22], [44, 22]]
const CONTACT := 3                # the picture of the release in each pose of eight (alt_contact)
const ARC_HALF := 60.0            # the sickle cuts a sector of 120 degrees (telegraph "sector")
const ARC_AT := 0.09
const ARC_DUR := 0.42
const CIRCLE_AT := 0.3
const CIRCLE_DUR := 0.65
const STAR_AT := 1.0              # a star lands
const STAR_DUR := 1.25
const STAR_FLY := 0.85            # its flight on an arc from the staff (class_effects_draw)
const STAR_ARC := 180.0           # height of that arc (art pixels)
const NOVA_DUR := 1.55
const NOVA_DUR_FIRST := 1.3       # the first nova of the Doppelnova ends before its second blast (as in GameMaker)
const NOVA_PULL := 240.0          # world units per second toward its heart between the two blasts (not bosses)
const NOVA_PULL_R := 1.4
const NOVA_SECOND := 1.32
const NOVA_SECOND_R := 0.85
const NOVA_SECOND_DMG := 0.5
const SECOND_REACH := 420.0       # Doppelnova: the second target (spell_second_target)

var enabled := false              # her class is the Arkanistin (Sim.set_class); tests turn it off
var on := false                   # a pose of a spell runs
var k := 0                        # the spell under way
var seq := 0
var seq_broken_at := -10.0        # when damage last set the sequence back (HUD)
var charge := 0                   # she has no charges (HUD)
var counter_until := -10.0        # nor a counter (HUD)
var level := 1
var area := 1.0                   # spell_area: talents and equipment widen her areas (later parts of package 4)
var pending := 0                  # steps until the release of the spell under way (0: released)
var dur := 0                      # steps of its pose
var release := 0                  # step of its release in the pose
var target_id := 0                # the enemy it aims at (class_target)
var tx := 0.0                     # where it was when the spell began (class_target_x; ty 10 above its feet)
var ty := 0.0
var bolts: Array = []             # {id, x, y, dir, life, dmg, k}: x, y 20 above the floor, as in GameMaker
var areas: Array = []             # {kind, id, k, x, y, sx, sy, sh, dmg, r, dur, age, ticks, dir}
var next_id := 1
var fox := Fox.new()

func unlocked() -> int:
	return 9 if level >= FINALE_LEVEL else (6 if level >= FLOW_LEVEL else 3)

func has_charge() -> bool:
	return false

func step(sim) -> void:
	if not enabled:
		return
	var hero: Hero = sim.hero
	level = sim.progress.level
	_fly_all(sim)
	_areas(sim)
	fox.step(sim, self)
	if sim.over or hero.hp <= 0.0:
		return
	hero.weapon_cooldown = maxf(0.0, hero.weapon_cooldown - 1.0)
	if hero.attack_timer > 0:
		hero.attack_timer -= 1
	on = hero.attack_timer > 0
	if pending > 0:
		pending -= 1
		if pending <= 0:
			_release(sim)
		return
	# no spell starts in a jump (weapon_auto_step); one under way is released
	if hero.weapon_cooldown > 0.0 or hero.motion == Hero.RISING or hero.motion == Hero.FALLING:
		return
	var t := target(sim, RANGE)
	if t >= 0:
		_start(sim, t)

## The nearest living enemy in the picture within reach; a boss within the same reach always comes first
## (combat_nearest). -1 without one.
func target(sim, reach: float) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var best := reach + 0.001
	var t := -1
	var boss_best := reach + 0.001
	var boss := -1
	for i in H.count:
		if H.hp[i] <= 0.0 or not H.visible(i):
			continue
		var d := H.body_distance(i, hero.x, hero.y)
		if H.flags[i] & Horde.F_BOSS != 0 and d < boss_best:
			boss_best = d
			boss = i
		if d < best:
			best = d
			t = i
	return boss if boss >= 0 else t

## Next spell of the sequence (weapon_seq_advance): past the last unlocked one it loops 7-8-9, 4-5-6 or 1-2-3. The
## last unlocked spell finishes the combo (spell_event_combo: the abilities that listen to it count Heavy.finishes).
func _seq_next(sim) -> int:
	var n := unlocked()
	var p := seq + 1
	if p > n:
		p = 7 if n >= 9 else (4 if n >= 6 else 1)
	seq = p
	if p == n:
		sim.heavy.finishes += 1
	return p

## Damage on her starts the sequence again at spell 1 once six spells are open (weapon_seq_break, node "flow").
func seq_break(now: float) -> void:
	if not enabled or unlocked() < 6 or seq <= 0:
		return
	if seq > 3:
		seq_broken_at = now
	seq = 0

func _start(sim, t: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	target_id = H.ids[t]
	tx = H.x[t]
	ty = H.y[t] - 10.0
	hero.attack_direction = U.pdir(hero.x, hero.y - 10.0, tx, ty)
	k = _seq_next(sim)
	var tl: Array = TIMELINE[k - 1]
	dur = tl[0]
	release = tl[1]
	pending = release
	on = true
	hero.attack_sheet = k
	hero.attack_timer = dur
	hero.weapon_cooldown = maxf(12.0, ceilf(WEAPON_COOLDOWN / (1.0 + hero.haste)))
	fox.on_spell(k, tx, ty + 10.0)
	sim.emit({"t": "ar_cast", "k": k, "x": hero.x, "y": hero.y, "dir": hero.attack_direction})

## Picture 0..7 of her pose (player_attack_frame): the staff rises in pictures 0-2 until the release, picture 3 is the
## release, 4-7 follow it to the end of the pose.
func pose_frame(hero: Hero) -> int:
	var t := float(dur - hero.attack_timer)
	if t < release:
		return clampi(int(t / maxf(1.0, release) * CONTACT), 0, CONTACT - 1)
	return clampi(CONTACT + int((t - release) / maxf(1.0, dur - release) * (8 - CONTACT)), CONTACT, 7)

## The spell leaves the staff (class_move_release).
func _release(sim) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	var amount := float(U.gm_round(WEAPON_DAMAGE + hero.power * POWER_SCALE))
	var nm: Array = NUMBERS[k - 1]
	var r: float = nm[2] * area
	var dmg: float = amount * nm[0]
	var dir := hero.attack_direction
	var ev := {"t": "ar_release", "k": k, "x": hero.x, "y": hero.y, "dir": dir, "tx": tx, "ty": ty + 10.0, "r": r}
	match k:
		1:
			_bolt(sim, dir, amount)
		5:
			for i in [-1, 0, 1]:
				_bolt(sim, dir + i * BOLT_FAN, float(U.gm_round(dmg)))
		2, 7:
			_area("arc", hero.x, hero.y - 10.0, dmg, r, ARC_DUR, dir)
		3:
			_area("circle", tx, ty, dmg, r, CIRCLE_DUR)
		4, 9:
			var star := _area("star", tx, ty, dmg, r, STAR_DUR)
			_from(star, hero, 60.0 if k == 9 else 28.0)
		6:
			_from(_area("nova", tx, ty, dmg, r, NOVA_DUR), hero, 28.0)
		8:
			_from(_area("nova", tx, ty, dmg, r, NOVA_DUR_FIRST), hero, 28.0)
			var first := H.index_of(target_id)
			var t2 := _second(sim, first, nm[2], SECOND_REACH) if first >= 0 else -1
			if t2 >= 0:
				_from(_area("nova", H.x[t2], H.y[t2] - 10.0, dmg, r, NOVA_DUR), hero, 28.0)
				ev["t2x"] = H.x[t2]
				ev["t2y"] = H.y[t2]
	sim.emit(ev)

## The bolt of the staff (class_weapon_projectile): from 23 ahead of her, 20 above her feet, for the range of the staff.
func _bolt(sim, dir: float, dmg: float) -> void:
	var hero: Hero = sim.hero
	bolts.append({"id": next_id, "x": hero.x + U.ldx(BOLT_OFF, dir), "y": hero.y - 20.0 + U.ldy(BOLT_OFF, dir), "dir": dir,
		"life": int(ceilf(RANGE / BOLT_SPEED)), "dmg": dmg, "k": k})
	next_id += 1

## An area of a spell (class_fx_add); x, y lie 10 above the floor as the targets' bodies.
func _area(kind: String, x: float, y: float, dmg: float, r: float, life: float, dir: float = 0.0) -> Dictionary:
	var f := {"kind": kind, "id": next_id, "k": k, "x": x, "y": y, "dmg": dmg, "r": r, "dur": life, "age": 0.0, "ticks": 0, "dir": dir,
		"sx": x, "sy": y, "sh": 0.0}
	next_id += 1
	areas.append(f)
	return f

## A star leaves her staff, sh art pixels above her feet.
func _from(f: Dictionary, hero: Hero, sh: float) -> void:
	f["sx"] = hero.x
	f["sy"] = hero.y
	f["sh"] = sh

## The nearest enemy to her well away from the first one's group (spell_second_target): the first again without one.
func _second(sim, first: int, radius: float, reach: float) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var best := first
	var bd := reach
	for i in H.count:
		if H.hp[i] <= 0.0 or H.flags[i] & Horde.F_BOSS != 0 or U.pdist(H.x[i], H.y[i], H.x[first], H.y[first]) <= radius * 1.5:
			continue
		var d := U.pdist(H.x[i], H.y[i], hero.x, hero.y)
		if d < bd and H.visible(i):
			bd = d
			best = i
	return best

func _hit(sim, i: int, dmg: float, dir: float, fk: int) -> void:
	sim.horde.damage(sim, i, dmg, 0, dir, true, fk % 3 == 0)

# ---------------------------------------------------------------- bolts and areas

func _fly_all(sim) -> void:
	var i := bolts.size() - 1
	while i >= 0:
		if _fly(sim, bolts[i]):
			bolts.remove_at(i)
		i -= 1

## One step of a bolt; true when it is gone. It strikes the first enemy its nose touches and is gone with it.
func _fly(sim, b: Dictionary) -> bool:
	var H: Horde = sim.horde
	var dir: float = b["dir"]
	var steps := maxi(1, int(ceilf(BOLT_SPEED / 2.0)))
	var near := PackedInt32Array()
	var lim := BOLT_SPEED + BOLT_NOSE + BOLT_RADIUS + H.max_r + 12.0
	for i in H.count:
		if H.hp[i] > 0.0 and absf(H.x[i] - b["x"]) < lim and absf(H.y[i] - 10.0 - b["y"]) < lim:
			near.append(i)
	for n in steps:
		b["x"] += U.ldx(BOLT_SPEED / steps, dir)
		b["y"] += U.ldy(BOLT_SPEED / steps, dir)
		var px: float = b["x"] + U.ldx(BOLT_NOSE, dir)
		var py: float = b["y"] + U.ldy(BOLT_NOSE, dir)
		var hit := -1
		var hd := INF
		for i in near:
			if H.hp[i] <= 0.0:
				continue
			var d := U.pdist(px, py, H.x[i], H.y[i] - 10.0) - H.body_r[i]
			if d <= BOLT_RADIUS and d < hd:
				hd = d
				hit = i
		if hit >= 0:
			_hit(sim, hit, b["dmg"], dir, b["k"])
			sim.emit({"t": "ar_bolt_hit", "x": px, "y": py + 10.0, "dir": dir, "id": b["id"]})
			return true
		if not sim.map.play.grow(120.0).has_point(Vector2(px, py)):
			return true
	b["life"] -= 1
	return b["life"] <= 0

## The areas age and strike when their clock says (class_effects_step).
func _areas(sim) -> void:
	var H: Horde = sim.horde
	var i := areas.size() - 1
	while i >= 0:
		var f: Dictionary = areas[i]
		f["age"] += U.DT
		var age: float = f["age"]
		match f["kind"]:
			"arc":
				if age >= ARC_AT and f["ticks"] == 0:
					f["ticks"] = 1
					var n := 0
					for e in H.in_radius(f["x"], f["y"], f["r"]):
						var ex := H.x[e]
						var ey := H.y[e] - 10.0
						if U.pdist(f["x"], f["y"], ex, ey) <= f["r"] and absf(U.adiff(U.pdir(f["x"], f["y"], ex, ey), f["dir"])) <= ARC_HALF:
							_hit(sim, e, f["dmg"], U.pdir(f["x"], f["y"], ex, ey), f["k"])
							n += 1
					sim.emit({"t": "ar_land", "kind": "arc", "k": f["k"], "x": f["x"], "y": f["y"] + 10.0, "r": f["r"], "hit": n})
			"circle":
				if age >= CIRCLE_AT and f["ticks"] == 0:
					f["ticks"] = 1
					_blast(sim, f, f["r"], f["dmg"], "circle")
			"star":
				if age >= STAR_AT and f["ticks"] == 0:
					f["ticks"] = 1
					_blast(sim, f, f["r"], f["dmg"], "star")
			"nova":
				if age >= STAR_AT and f["ticks"] == 0:
					f["ticks"] = 1
					_blast(sim, f, f["r"], f["dmg"], "nova")
				if f["ticks"] == 1 and age < NOVA_SECOND:
					_pull(sim, f)
				if age >= NOVA_SECOND and f["ticks"] == 1:
					f["ticks"] = 2
					_blast(sim, f, f["r"] * NOVA_SECOND_R, f["dmg"] * NOVA_SECOND_DMG, "nova2")
		if age >= f["dur"]:
			areas.remove_at(i)
		i -= 1

## Every enemy whose body the circle reaches (class_weapon_area).
func _blast(sim, f: Dictionary, r: float, dmg: float, what: String) -> void:
	var H: Horde = sim.horde
	var n := 0
	for e in H.in_radius(f["x"], f["y"], r):
		_hit(sim, e, dmg, U.pdir(f["x"], f["y"], H.x[e], H.y[e] - 10.0), f["k"])
		n += 1
	sim.emit({"t": "ar_land", "kind": what, "k": f["k"], "x": f["x"], "y": f["y"] + 10.0, "r": r, "hit": n, "id": f["id"]})

## Between its blasts the nova pulls every enemy but a boss toward its heart.
func _pull(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	for e in H.in_radius(f["x"], f["y"], f["r"] * NOVA_PULL_R):
		if H.flags[e] & Horde.F_BOSS != 0:
			continue
		var a := U.pdir(H.x[e], H.y[e] - 10.0, f["x"], f["y"])
		var m := minf(NOVA_PULL * U.DT, U.pdist(H.x[e], H.y[e] - 10.0, f["x"], f["y"]))
		var q: Vector2 = sim.map.resolve(H.x[e] + U.ldx(m, a), H.y[e] + U.ldy(m, a), H.body_r[e])
		H.x[e] = q.x
		H.y[e] = q.y

## What her spells hold in the world for the picture (FxAbilities): the bolts in flight and the stars on their arc from
## the staff to the target. x, y: ground point; h: art pixels above it.
func pictures() -> Array:
	var out: Array = []
	for b in bolts:
		out.append({"id": b["id"], "x": b["x"], "y": b["y"] + 20.0, "look": "shot", "h": 20.0, "s": 0.75})
	for f in areas:
		if (f["kind"] == "star" or f["kind"] == "nova") and f["age"] < STAR_FLY and f["sh"] > 0.0:
			var q: float = f["age"] / STAR_FLY
			out.append({"id": f["id"], "x": lerpf(f["sx"], f["x"], q), "y": lerpf(f["sy"], f["y"] + 10.0, q), "look": "shot",
				"h": lerpf(f["sh"], 12.0, q) + sin(PI * q) * STAR_ARC, "s": 1.35 if f["k"] == 9 else 1.0})
	return out
