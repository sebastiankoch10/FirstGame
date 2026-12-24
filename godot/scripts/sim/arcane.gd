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
## What she has comes from the class tree of the talents (weapon_hits_unlocked): spell 1 alone, spells 2 and 3 with
## "Sternenfolge", 4-6 with "Sternensturm", 7-9 with the last stage. With six spells damage sets the sequence back to
## spell 1. "Ladung" gives a charge at every combo finish, three discharge as the Arkane Welle; the last stage gives a
## flawless charge at every spell 9 while untouched, three discharge as the Sternenstrahl, a hit on her clears them
## (scripts/combo_charges; the element of the stage comes with the element account). Her fox (Fox) only shows: it has
## no body and deals no damage.

const WEAPON_DAMAGE := 56.0       # weapon_definition Mage "Sternenstab" with weapon_balance
const POWER_SCALE := 1.0
const WEAPON_COOLDOWN := 72.0     # steps
const RANGE := 480.0
const BOLT_SPEED := 10.0          # world units per step
const BOLT_RADIUS := 10.0         # damage radius at its nose
const BOLT_NOSE := 26.0           # the nose lies a quarter of its 104 px picture ahead (spell_projectile_step)
const BOLT_OFF := 23.0            # it leaves the staff this far ahead of her, 20 above her feet
const BOLT_FAN := 14.0            # Sternenfaecher: degrees between the bolts
const WAVE_R := 240.0             # Arkane Welle: a ring runs out to this radius in WAVE_DUR, hits every enemy once
const WAVE_DUR := 0.7
const WAVE_MULT := 2.4
const BEAM_LEN := 460.0           # Sternenstrahl: a beam from her for BEAM_DUR, a blow every BEAM_EVERY
const BEAM_W := 16.0
const BEAM_DUR := 6.0
const BEAM_EVERY := 0.15
const BEAM_MULT := 1.1
const BEAM_TURN := 90.0           # degrees per second toward the strongest enemy within BEAM_SEEK
const BEAM_SEEK := 420.0
# the element of a discharge changes it (combo_discharge, combo_field_step; numbers unchanged): the wave of fire leaves
# burning ground, of ice it staggers, of lightning a ball lightning circles her; the flawless one becomes the
# Drachenatem (fire), the Frostsphaere (ice), the Gewitterkrone (lightning), else the Sternenstrahl
const BURN_R := 0.6               # cx_burn: radius share of the wave, damage share, seconds, a blow every half second
const BURN_PART := 0.15
const BURN_DUR := 3.0
const ORBIT_PART := 0.3           # cx_orbit: a ball lightning 70 x 50 around her at 240 degrees a second, radius 40
const ORBIT_DUR := 3.0
const BREATH_W := 22.0            # Drachenatem: wider, weaker, longer, it sweeps through the densest group
const BREATH_MULT := 0.9
const BREATH_DUR := 10.0
const SPHERE_R := 260.0           # Frostsphaere: everything near stands 3 s in ice, then it shatters with x4
const SPHERE_MULT := 4.0
const SPHERE_AT := 3.0
const CROWN_MULT := 1.5           # Gewitterkrone: 8 s a bolt every 0.18 s on what is in the picture, in turn
const CROWN_DUR := 8.0
const CROWN_EVERY := 0.18
const FLAWLESS_NAMES := ["Drachenatem", "Frostsphaere", "Gewitterkrone", "Sternenstrahl"]
const CHARGE_COL := Color8(170, 210, 255)
const FLAWLESS_COL := Color8(255, 214, 120)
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
var charge := 0                   # charges of "Ladung" (combo_charges)
var flawless := 0                 # flawless charges of the last stage
var charge_flash := 0.0
var lost := 0.0                   # a hit just cleared the flawless charges (HUD)
var counter_until := -10.0        # she has no counter (HUD)
var talents: Talents              # her talents (Sim): what is open, charges and flawless charges
var waves: Array = []             # Arkane Welle: {id, x, y, age, r, dmg, hits, el}
var beams: Array = []             # Sternenstrahl and Drachenatem: {id, x, y, age, next, angle, dmg, w, dur, sweep, el}
var fields: Array = []            # what an element leaves: burning ground, the ball lightning, the Frostsphaere, the crown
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

## Spells of her sequence the talents open (weapon_hits_unlocked).
func unlocked() -> int:
	return talents.hits() if talents != null else 1

## "Ladung": charges at every combo finish (combo_has_charge: combo_charge).
func has_charge() -> bool:
	return talents != null and talents.stat("combo_charge") > 0.0

## The last stage: flawless charges at every spell 9 (combo_has_nine).
func has_nine() -> bool:
	return talents != null and talents.stat("weapon_nine") > 0.0 and talents.stat("weapon_flow") > 0.0

func step(sim) -> void:
	if not enabled:
		return
	var hero: Hero = sim.hero
	charge_flash = maxf(0.0, charge_flash - U.DT)
	lost = maxf(0.0, lost - U.DT)
	_fly_all(sim)
	_areas(sim)
	_discharges(sim)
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
		_finish(sim, p)
	return p

## The combo finish (spell_event_combo, combo_on_finish): Kriegeratem, a charge, at spell 9 a flawless charge.
func _finish(sim, p: int) -> void:
	sim.on_finish()
	if has_charge():
		charge += 1
		charge_flash = 0.35
		sim.emit({"t": "charge", "n": charge})
		if charge >= 3:
			charge = 0
			_discharge(sim, false)
	if has_nine() and p >= 9:
		flawless += 1
		charge_flash = 0.35
		sim.emit({"t": "flawless", "n": flawless})
		if flawless >= 3:
			flawless = 0
			_discharge(sim, true)

## Any hit on her, also one a shield takes, clears the flawless charges (combo_on_hit).
func on_hurt(sim) -> void:
	if flawless > 0:
		flawless = 0
		lost = 0.8
		sim.emit({"t": "flawless_lost"})

## Damage of a discharge (combo_power): her weapon hit with hit_pct, x1.5 with rank 2 of its stage, x0.6.
func power(sim, flawless_one: bool) -> float:
	var hero: Hero = sim.hero
	var w: float = float(U.gm_round(WEAPON_DAMAGE + hero.power * POWER_SCALE)) * (1.0 + sim.talents.stat("hit_pct"))
	var r: int = sim.talents.rank("form3" if flawless_one else "form2")
	return maxf(1.0, float(U.gm_round(w * (1.5 if r >= 2 else 1.0) * 0.6)))

## Three charges discharge (combo_discharge): the Arkane Welle from her, three flawless ones the Sternenstrahl.
func _discharge(sim, flawless_one: bool) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	var pw := power(sim, flawless_one)
	var dir := hero.attack_direction
	var t := target(sim, BEAM_SEEK)
	if t >= 0:
		dir = U.pdir(hero.x, hero.y - 10.0, H.x[t], H.y[t] - 10.0)
	next_id += 1
	var el: int = sim.charge_element(flawless_one)
	var dur := WAVE_DUR
	var r := WAVE_R
	if not flawless_one:
		waves.append({"id": next_id, "x": hero.x, "y": hero.y - 10.0, "age": 0.0, "r": WAVE_R, "dmg": float(U.gm_round(pw * WAVE_MULT)), "hits": {}, "el": el})
	elif el == 1:
		# Frostsphaere: what is near stands in ice, after three seconds it shatters
		dur = SPHERE_AT
		r = SPHERE_R
		for e in H.in_radius(hero.x, hero.y - 10.0, SPHERE_R):
			if not Form.boss(H, e):
				H.hit_stun[e] = maxf(H.hit_stun[e], 3.0)
				H.frozen[e] = maxf(H.frozen[e], 3.0)
		fields.append({"kind": "sphere", "id": next_id, "x": hero.x, "y": hero.y - 10.0, "age": 0.0, "dmg": pw * SPHERE_MULT, "done": false})
	elif el == 2:
		dur = CROWN_DUR
		fields.append({"kind": "crown", "id": next_id, "age": 0.0, "next": 0.0, "n": 0, "dmg": float(U.gm_round(pw * CROWN_MULT))})
	else:
		var breath := el == 0
		dur = BREATH_DUR if breath else BEAM_DUR
		beams.append({"id": next_id, "x": hero.x, "y": hero.y - 14.0, "age": 0.0, "next": 0.0, "angle": dir, "el": el, "sweep": breath,
			"dmg": float(U.gm_round(pw * (BREATH_MULT if breath else BEAM_MULT))), "w": BREATH_W if breath else BEAM_W, "dur": dur})
	var name: String = (FLAWLESS_NAMES[el] if el >= 0 and el <= 2 else FLAWLESS_NAMES[3]) if flawless_one else "Arkane Welle"
	sim.emit({"t": "discharge", "flawless": flawless_one, "name": name, "id": next_id, "el": el,
		"x": hero.x, "y": hero.y, "dir": dir, "r": r, "dur": dur})

## The discharges run (combo_field_step cx_wave, cx_beam).
func _discharges(sim) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var i := waves.size() - 1
	while i >= 0:
		var w: Dictionary = waves[i]
		w["age"] += U.DT
		var rr: float = w["r"] * clampf(w["age"] / WAVE_DUR, 0.0, 1.0)
		var hits: Dictionary = w["hits"]
		var wel: int = w["el"]
		for e in H.in_radius(w["x"], w["y"], rr):
			if not hits.has(H.ids[e]):
				hits[H.ids[e]] = true
				H.damage(sim, e, w["dmg"], 0, U.pdir(w["x"], w["y"], H.x[e], H.y[e] - 10.0), false, true, RunStats.DISCHARGE)
				if wel == 1 and not Form.boss(H, e):
					H.hit_stun[e] = maxf(H.hit_stun[e], 1.5)
		if w["age"] >= WAVE_DUR - 0.05 and not w.has("ended"):
			w["ended"] = true
			next_id += 1
			if wel == 0:
				fields.append({"kind": "burn", "id": next_id, "x": w["x"], "y": w["y"], "r": w["r"] * BURN_R, "age": 0.0, "next": 0.0,
					"dmg": maxf(1.0, float(U.gm_round(w["dmg"] * BURN_PART)))})
				sim.emit({"t": "ar_burn", "id": next_id, "x": w["x"], "y": w["y"] + 10.0, "r": w["r"] * BURN_R, "dur": BURN_DUR})
			elif wel == 2:
				fields.append({"kind": "orbit", "id": next_id, "x": hero.x, "y": hero.y - 10.0, "age": 0.0, "next": 0.0,
					"dmg": maxf(1.0, float(U.gm_round(w["dmg"] * ORBIT_PART)))})
		if w["age"] >= WAVE_DUR:
			waves.remove_at(i)
		i -= 1
	_fields(sim)
	i = beams.size() - 1
	while i >= 0:
		var b: Dictionary = beams[i]
		b["age"] += U.DT
		var t := _densest(sim, BEAM_SEEK) if b["sweep"] else _strongest(sim, BEAM_SEEK)
		b["x"] = hero.x
		b["y"] = hero.y - 14.0
		if t >= 0:
			var want := U.pdir(b["x"], b["y"], H.x[t], H.y[t] - 10.0)
			b["angle"] = b["angle"] + clampf(U.adiff(want, b["angle"]), -BEAM_TURN * U.DT, BEAM_TURN * U.DT)
		if b["age"] >= b["next"]:
			b["next"] = b["age"] + BEAM_EVERY
			var a := Vector2(b["x"], b["y"])
			var z := a + Vector2(U.ldx(BEAM_LEN, b["angle"]), U.ldy(BEAM_LEN, b["angle"]))
			var m := (a + z) * 0.5
			for e in H.in_radius(m.x, m.y, BEAM_LEN * 0.5 + 20.0):
				var p := Vector2(H.x[e], H.y[e] - 10.0)
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, z)) <= b["w"] + H.body_r[e]:
					H.damage(sim, e, b["dmg"], 0, b["angle"], false, true, RunStats.DISCHARGE)
					if b["el"] == 0:
						H.burn_time[e] = maxf(H.burn_time[e], 60.0)
			sim.emit({"t": "beam_tick", "id": b["id"], "x": b["x"], "y": b["y"] + 14.0, "dir": b["angle"], "len": BEAM_LEN, "w": b["w"], "el": b["el"]})
		if b["age"] >= b["dur"]:
			beams.remove_at(i)
		i -= 1

## What an element left of a discharge (combo_field_step cx_burn, cx_orbit, cx_shatter, cx_crown).
func _fields(sim) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var i := fields.size() - 1
	while i >= 0:
		var f: Dictionary = fields[i]
		f["age"] += U.DT
		var end := 0.0
		match f["kind"]:
			"burn":
				end = BURN_DUR
				if f["age"] >= f["next"]:
					f["next"] = f["age"] + 0.5
					for e in H.in_radius(f["x"], f["y"], f["r"]):
						H.damage(sim, e, f["dmg"], 0, 0.0, false, true, RunStats.DISCHARGE)
						H.burn_time[e] = maxf(H.burn_time[e], 60.0)
			"orbit":
				end = ORBIT_DUR
				var a := deg_to_rad(f["age"] * 240.0)
				f["x"] = hero.x + cos(a) * 70.0
				f["y"] = hero.y - 10.0 + sin(a) * 50.0
				if f["age"] >= f["next"]:
					f["next"] = f["age"] + 0.25
					for e in H.in_radius(f["x"], f["y"], 40.0):
						H.damage(sim, e, f["dmg"], 0, 0.0, false, true, RunStats.DISCHARGE)
					sim.emit({"t": "ar_orbit", "id": f["id"], "x": f["x"], "y": f["y"] + 10.0})
			"sphere":
				end = SPHERE_AT + 0.05
				if not f["done"] and f["age"] >= SPHERE_AT:
					f["done"] = true
					for e in H.in_radius(f["x"], f["y"], SPHERE_R):
						H.damage(sim, e, f["dmg"], 0, U.pdir(f["x"], f["y"], H.x[e], H.y[e] - 10.0), false, true, RunStats.DISCHARGE)
					sim.emit({"t": "ar_shatter", "x": f["x"], "y": f["y"] + 10.0, "r": SPHERE_R})
			"crown":
				end = CROWN_DUR
				if f["age"] >= f["next"]:
					f["next"] = f["age"] + CROWN_EVERY
					var list: Array = []
					for e in H.count:
						if H.hp[e] > 0.0 and (H.visible(e) or Form.boss(H, e)):
							list.append(e)
					if not list.is_empty():
						var e: int = list[int(f["n"]) % list.size()]
						f["n"] += 1
						H.damage(sim, e, f["dmg"], 0, 270.0, false, true, RunStats.DISCHARGE)
						sim.emit({"t": "ar_crown", "x": H.x[e], "y": H.y[e]})
		if f["age"] >= end:
			fields.remove_at(i)
		i -= 1

## The enemy with the most others within 70 within reach (the sweep of the Drachenatem, cx_beam sweep).
func _densest(sim, reach: float) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var best := -1
	var bn := -1
	for e in H.in_radius(hero.x, hero.y, reach):
		if H.hp[e] <= 0.0:
			continue
		var n := H.in_radius(H.x[e], H.y[e], 70.0).size()
		if n > bn:
			bn = n
			best = e
	return best

## The enemy with the most life within reach; a boss always first (spell_strongest).
func _strongest(sim, reach: float) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var best := -1
	var bh := -1.0
	for e in H.count:
		if H.hp[e] <= 0.0 or not H.visible(e):
			continue
		var boss := H.flags[e] & Horde.F_BOSS != 0
		if U.pdist(H.x[e], H.y[e], hero.x, hero.y) > reach + (H.body_r[e] if boss else 0.0):
			continue
		var v := 1e9 if boss else H.max_hp[e]
		if v > bh:
			bh = v
			best = e
	return best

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
	var el: int = sim.hit_element(k)
	hero.weapon_cooldown = maxf(12.0, ceilf(WEAPON_COOLDOWN / (1.0 + hero.haste + WeaponElements.haste(el))))   # Glutkern slower, Sturmkern faster
	fox.on_spell(k, tx, ty + 10.0)
	sim.emit({"t": "ar_cast", "k": k, "x": hero.x, "y": hero.y, "dir": hero.attack_direction, "el": el})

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
	var el: int = sim.hit_element(k)
	var amount: float = float(U.gm_round(WEAPON_DAMAGE + hero.power * POWER_SCALE)) * sim.weapon_factor(true) * WeaponElements.dmg_factor(el)   # hit_pct, mage_dmg_pct, element
	var nm: Array = NUMBERS[k - 1]
	var r: float = nm[2] * hero.spell_area
	var dmg: float = amount * nm[0]
	var dir := hero.attack_direction
	sim.abilities.weapon_hit(sim, dir)     # K85: the hit releases the abilities that are ready
	var ev := {"t": "ar_release", "k": k, "x": hero.x, "y": hero.y, "dir": dir, "tx": tx, "ty": ty + 10.0, "r": r, "el": el}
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
	var dealt: float = sim.horde.damage(sim, i, dmg * sim.finish_factor(fk), 0, dir, true, fk % 3 == 0)   # spells 3, 6, 9: equipment and Klingenecho
	sim.weapon_landed(i, dealt, fk, sim.hit_element(fk))   # the element of the stage of that spell (rx_hit_stamp: its number)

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
			sim.emit({"t": "ar_bolt_hit", "x": px, "y": py + 10.0, "dir": dir, "id": b["id"], "k": b["k"]})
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
		out.append({"id": b["id"], "x": b["x"], "y": b["y"] + 20.0, "look": "shot", "ar": "bolt", "h": 20.0, "s": 0.75})
	for f in areas:
		if (f["kind"] == "star" or f["kind"] == "nova") and f["age"] < STAR_FLY and f["sh"] > 0.0:
			var q: float = f["age"] / STAR_FLY
			out.append({"id": f["id"], "x": lerpf(f["sx"], f["x"], q), "y": lerpf(f["sy"], f["y"] + 10.0, q), "look": "shot",
				"ar": "star", "h": lerpf(f["sh"], 12.0, q) + sin(PI * q) * STAR_ARC, "s": 1.35 if f["k"] == 9 else 1.0})
	return out
