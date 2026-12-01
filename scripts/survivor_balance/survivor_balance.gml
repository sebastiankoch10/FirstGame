/// Population goals, visible targeting and XP are shared by runtime and local fixtures.
function combat_view_rect(_inset=0) {
    var cam=view_camera[0],xx=camera_get_view_x(cam),yy=camera_get_view_y(cam);
    return {left:xx+_inset,top:yy+_inset,right:xx+camera_get_view_width(cam)-_inset,bottom:yy+camera_get_view_height(cam)-_inset};
}
function combat_target_visible(_target) {
    if(!instance_exists(_target)) return false;
    var r=combat_view_rect(22);
    if(_target.object_index==ObjectBossMonster) return _target.bbox_right>=r.left && _target.bbox_left<=r.right && _target.bbox_bottom>=r.top && _target.bbox_top<=r.bottom;
    return point_in_rectangle(_target.x,_target.y-10,r.left,r.top,r.right,r.bottom);
}
/// Since 28.11. (user decision "fewer, bigger level-ups"): the full build needs 59 choices instead of 113 (3 + 3 slots).
/// One level now costs what progression_stretch() old levels cost together, so experience over time is unchanged and the
/// build still completes near minute 30. Legacy mode keeps the old curve.
function progression_stretch() {return spell_legacy() ? 1 : 113/59;}
function progression_cost(_level) {
    if(progression_stretch()<=1)return progression_cost_base(_level);
    return progression_early_cost(max(1,floor(_level)),progression_cost_normal(_level));
}
/// The curve of 28.11. (59 instead of 113 choices) times the K4 scale, without the quick first levels.
function progression_cost_normal(_level) {
    var k=progression_stretch(),lvn=max(1,floor(_level)),lo=floor((lvn-1)*k+.0001),hi=max(lo+1,floor(lvn*k+.0001)),total=0; // epsilon: 59 * (113/59) must floor to 113
    for(var o=lo+1;o<=hi;o++)total+=progression_cost_base(o);
    return max(1,round(total*progression_config().scale)); // K4 (1.12.2026): levels about twice as fast, target level 60-90 by minute 30 in act 1 level 1
}
/// Quick first levels (user order 01.12.2026 after the first own playtest: "the start is boring, level up quickly like
/// in Vampire Survivors"). The first six level-ups cost early_costs (111 particles together instead of 275, which came
/// around minute 4-5) and fill the six places within about two minutes; the next `bridge` levels ease into the usual
/// curve. Never more than the usual curve. First values.
function progression_early_cost(_level,_normal) {
    var c=progression_config(),e=c.early_costs,n=array_length(e);
    if(_level<=n)return min(_normal,e[_level-1]);
    if(_level>n+c.bridge)return _normal;
    var ramp=e[n-1]+c.bridge_step*(_level-n),t=(_level-n)/c.bridge;
    return min(_normal,round(ramp+(_normal-ramp)*t));
}
function progression_cost_base(_level) {
    var lv=max(1,floor(_level));
    var cfg=progression_config();
    if(lv<=3)return cfg.first[lv-1];
    if(lv<=cfg.early_end)return ceil(cfg.early_base+cfg.early_step*(lv-4));
    var n=lv-cfg.early_end-1;return ceil(cfg.late_base+cfg.late_step*n+cfg.late_curve*n*n);
}
function population_profile(_seconds) {
    var times=[0,60,180,300,600,1200,1800],counts=[18,24,40,60,80,110,150];
    var wanted=150;
    for(var i=0;i<6;i++) if(_seconds<times[i+1]) {
        wanted=lerp(counts[i],counts[i+1],clamp((_seconds-times[i])/(times[i+1]-times[i]),0,1));break;
    }
    return {minimum:round(wanted),visible_floor:floor(wanted*0.6),technical_max:180};
}
function population_counts() {
    var near_rect=combat_view_rect(-150),visible_rect=combat_view_rect(0),nearby=0,visible_count=0,alive=0;
    for(var i=0;i<instance_number(ObjectMonster);i++) {
        var e=instance_find(ObjectMonster,i);if(e.hp<=0) continue;alive++;
        if(point_in_rectangle(e.x,e.y,near_rect.left,near_rect.top,near_rect.right,near_rect.bottom)) nearby++;
        if(point_in_rectangle(e.x,e.y-10,visible_rect.left,visible_rect.top,visible_rect.right,visible_rect.bottom)) visible_count++;
    }
    return {alive:alive,nearby:nearby,visible:visible_count};
}
function population_spawn_point(_side,_offset) {
    var r=combat_view_rect(),margin=random_range(24,42),xx=0,yy=0;
    switch(_side) {
        case 0:xx=lerp(r.left,r.right,_offset);yy=r.top-margin;break;
        case 1:xx=r.right+margin;yy=lerp(r.top,r.bottom,_offset);break;
        case 2:xx=lerp(r.left,r.right,_offset);yy=r.bottom+margin;break;
        case 3:xx=r.left-margin;yy=lerp(r.top,r.bottom,_offset);break;
    }
    if(xx<18 || yy<18 || xx>room_width-18 || yy>room_height-18) return undefined;
    if(!instance_exists(ObjectPlayer) || point_distance(xx,yy,ObjectPlayer.x,ObjectPlayer.y)<190) return undefined;
    if(scenery_point_blocked(xx,yy-6,12))return undefined;
    return {x:xx,y:yy};
}
function population_spawn_enemy(_x,_y,_role="") {
    var e=population_spawn_enemy_base(_x,_y,_role);
    elite_try_make(e);
    horde_early_apply(e); // weaker skeletons in the first minutes (user order 01.12.2026)
    return e;
}
/// _role "scout" forces a scout (pack of a horde event); "" rolls the usual mix.
function population_spawn_enemy_base(_x,_y,_role="") {
    // Generated worlds use their own authored enemy pools on the unchanged population curve.
    var e=instance_create_layer(_x,_y,"Instances",ObjectMonster),elapsed=global.round_seconds;
    var roll=irandom(99),runner=_role=="scout" || (_role=="" && elapsed>=20 && roll<min(30,12+elapsed/15)),tank=_role=="" && elapsed>=90 && roll>=88;
    // The forest's pool is the authored skeleton set (guard, scout, warrior). The mixed pool of the first prototype
    // (slimes, bats, boars ...) went with the fallback rooms on 28.11.2026.
    e.monster_species="master_skeleton";e.master_skeleton=true;
    e.max_hp=(tank ? 165 : (runner ? 50 : 78))*global.monster_hp_multiplier;
    e.damage=(tank ? 15 : (runner ? 8 : 11))*global.monster_damage_multiplier;
    e.base_move_speed=tank ? 0.82 : (runner ? 1.55 : 1.12);
    e.monster_scale=tank ? 1.65 : (runner ? 1.25 : 1.4);
    e.skeleton_role=tank ? "guard" : (runner ? "scout" : "warrior");
    e.hp=e.max_hp;
    // fairy, snake and wisp (scripts/forest_enemies, 29.11.2026): rare, from minute 2.5 / 4 / 5.5 on; not in the legacy suites
    if(_role=="" && !spell_legacy() && room==Room1){var fr=forest_enemy_roll(elapsed);if(fr!="")forest_enemy_setup(e,fr);}
    return e;
}
function population_step(_spawner,_dt) {
    if(global.game_paused || global.game_over || !instance_exists(ObjectPlayer)) return;
    // The spawner owns elite hazards (bv2 needs an owner clock that outlives the elite).
    if(!variable_instance_exists(_spawner,"v2_clock"))_spawner.v2_clock=0;
    _spawner.v2_clock+=_dt;
    _spawner.population_timer-=_dt;
    // Track actual frame cadence; sustained slow frames lower the ceiling, not HP/XP.
    _spawner.frame_ms=lerp(_spawner.frame_ms,min(100,_dt*1000),0.04);
    if(_spawner.frame_ms>25) _spawner.slow_seconds+=_dt;else _spawner.slow_seconds=max(0,_spawner.slow_seconds-_dt);
    if(_spawner.slow_seconds>2) {_spawner.runtime_cap=max(80,_spawner.runtime_cap-10);_spawner.slow_seconds=0;}
    if(_spawner.frame_ms<19) _spawner.recover_seconds+=_dt;else _spawner.recover_seconds=0;
    if(_spawner.recover_seconds>8) {_spawner.runtime_cap=min(180,_spawner.runtime_cap+10);_spawner.recover_seconds=0;}
    if(_spawner.population_timer>0) return;
    _spawner.population_timer=0.20;
    var started=get_timer(),profile=population_profile(global.round_seconds),r=combat_view_rect(-650);
    // Far-away stragglers are despawned without drops, never teleported into the visible field.
    var recycled=0;
    for(var i=instance_number(ObjectMonster)-1;i>=0 && recycled<8;i--) {
        var e=instance_find(ObjectMonster,i);
        if(!point_in_rectangle(e.x,e.y,r.left,r.top,r.right,r.bottom)) {with(e) instance_destroy();recycled++;}
    }
    var c=population_counts(),extra=min(ceil(profile.minimum*0.25),max(0,profile.visible_floor-c.visible));
    var wanted=min(_spawner.runtime_cap,profile.minimum+extra);
    var budget=min(6,max(0,wanted-c.nearby),max(0,_spawner.runtime_cap-c.alive));
    var side=irandom(3),anchor=random_range(0.12,0.88);
    // An encounter of the level (temple court of the forest) replaces the steady refill by capped waves.
    var enc=population_encounter();
    if(is_struct(enc)){budget=0;population_wave_step(_spawner,profile,enc);}
    else budget=horde_inflow(_spawner,profile,c,budget); // steady inflow on top of the refill (user order 01.12.2026)
    repeat(budget) {
        var point=undefined;
        repeat(12) {
            point=population_spawn_point(side,clamp(anchor+random_range(-0.10,0.10),0.03,0.97));
            if(is_struct(point)) break;
            side=(side+1) mod 4;
        }
        if(is_struct(point)) population_spawn_enemy(point.x,point.y);
        if(irandom(2)==0) {side=(side+1+irandom(1)) mod 4;anchor=random_range(0.1,0.9);}
    }
    if(!is_struct(enc))horde_event_step(_spawner);
    var minute=global.round_seconds/60;
    global.monster_hp_multiplier=global.base_monster_hp_multiplier*(1+minute*0.07);
    global.monster_damage_multiplier=global.base_monster_damage_multiplier*(1+minute*0.06);
    global.population_metrics=population_counts();
    global.population_metrics.minimum=profile.minimum;global.population_metrics.cap=_spawner.runtime_cap;
    global.population_metrics.refill_ms=(get_timer()-started)/1000;
}

function progression_config() {static cfg={first:[1,16,24],early_end:14,early_base:36,early_step:10,late_base:146,late_step:2.3,late_curve:0.012,min_gap:6,scale:.45,
    early_costs:[3,10,16,22,28,34],bridge:6,bridge_step:9,early_offers:6};return cfg;}
/// Rule of a level encounter for the horde, or undefined for the normal population. Every level progression answers
/// here (the forest: dwp_population); further levels and acts add their own rule in the same form:
/// {share of the normal population that may live at once, guard: boss whose approach stays free, court: only inside
/// the arena, pause between waves in seconds, clear: free distance around the line player-boss}.
function population_encounter() {
    if(variable_global_exists("population_encounter_off") && global.population_encounter_off)return undefined; // tests compare with the old refill
    return dwp_population();
}
/// Encounter mode (user order 29.11.2026): no steady refill. At most `cap` enemies live; a new wave only comes when the
/// field has thinned out to a third of the cap and the pause since the last wave is over. Enemies that wait outside
/// the view while the field is over the cap are removed without drops, so the horde of the open forest does not pile up
/// in the court. Spawn points keep away from the line between the player and the boss: the way to it stays open.
function population_wave_step(_spawner,_profile,_enc) {
    if(!variable_instance_exists(_spawner,"wave_pause")){_spawner.wave_pause=0;_spawner.wave_count=0;}
    _spawner.wave_pause=max(0,_spawner.wave_pause-.2);
    var cap=min(_spawner.runtime_cap,round(_profile.minimum*_enc.share)),pl=ObjectPlayer,v=combat_view_rect(-90),alive=0,gone=0;
    for(var i=instance_number(ObjectMonster)-1;i>=0;i--) {
        var e=instance_find(ObjectMonster,i);if(e.hp<=0)continue;
        alive++;
    }
    for(var i=instance_number(ObjectMonster)-1;i>=0 && alive-gone>cap && gone<10;i--) {
        var e=instance_find(ObjectMonster,i);
        if(e.hp>0 && !elite_is(e) && !point_in_rectangle(e.x,e.y,v.left,v.top,v.right,v.bottom)){with(e)instance_destroy();gone++;}
    }
    alive-=gone;
    global.population_wave={cap:cap,alive:alive,waves:_spawner.wave_count,share:_enc.share};
    if(cap<=0 || _spawner.wave_pause>0 || alive>cap*.34)return;
    var side=irandom(3),anchor=random_range(.12,.88),made=0;
    repeat(cap-alive) {
        var point=undefined;
        repeat(16) {
            point=population_spawn_point(side,clamp(anchor+random_range(-.12,.12),.03,.97));
            if(is_struct(point) && _enc.court && !dwp_in_court(point.x,point.y))point=undefined;
            if(is_struct(point) && instance_exists(_enc.guard) && boss_point_segment_distance(point.x,point.y,pl.x,pl.y,_enc.guard.x,_enc.guard.y)<_enc.clear)point=undefined;
            if(is_struct(point))break;
            side=(side+1) mod 4;anchor=random_range(.1,.9);
        }
        if(is_struct(point)){population_spawn_enemy(point.x,point.y);made++;}
        if(irandom(3)==0){side=(side+1+irandom(1)) mod 4;anchor=random_range(.1,.9);}
    }
    if(made>0){_spawner.wave_pause=_enc.pause;_spawner.wave_count++;}
}
function population_spawn_safe(_x,_y) {return !scenery_point_blocked(_x,_y-6,12);}

// ---------------- Horde of the open phase (user order 01.12.2026) ----------------
/// First own playtest of the user: "there is a fixed stock of monsters and no more come; when I kill the big group,
/// new ones come". Wanted: new enemies all the time, so that too little damage means more and more monsters and a
/// level-up brings relief (like Vampire Survivors). Until then the refill only replaced what died (population_profile
/// is that stock and stays the floor). First values, untested:
/// - inflow_life: the steady inflow per second is the stock of the minute divided by this (18 -> 1.5/s at the start,
///   60 -> 5/s at minute 5, 150 -> 12.5/s at minute 30). It comes on top of the refill, up to the cap (runtime_cap,
///   at most 180). Off while a boss lives (the fights keep the refill they were tuned with) and in level encounters
///   (temple waves, population_encounter).
/// - early_hp, early_until: the skeleton horde starts at 30 % of its life and grows quadratically to the full value at
///   minute 5, so early skeletons fall to one or two hits. Fairy, snake, wisp and elites keep their life.
/// - events every event_every +- event_jitter seconds from event_first on, outside boss fights: a ring with a gap of
///   ring_gap degrees, a wall from one side in two rows, a pack of scouts; sizes [start, grow_until] in enemies.
function horde_config() {
    static c={inflow_life:12,tick_max:8,early_hp:.3,early_until:300,event_first:75,event_every:90,event_jitter:20,
        ring_gap:60,ring:[12,36],wall:[10,30],pack:[8,20],grow_until:1500};
    return c;
}
/// Not in the legacy suites; global.horde_inflow_off switches inflow, events and the weaker start off (tests).
function horde_active() {return !spell_legacy() && !(variable_global_exists("horde_inflow_off") && global.horde_inflow_off);}
/// Life share of a new skeleton at second _s of the run (1 from early_until on).
function horde_early_hp(_s) {var c=horde_config(),k=clamp(_s/c.early_until,0,1);return c.early_hp+(1-c.early_hp)*k*k;}
function horde_early_apply(_e) {
    if(!instance_exists(_e) || !horde_active() || elite_is(_e) || forest_enemy_is(_e) || !variable_global_exists("round_seconds"))return;
    var f=horde_early_hp(global.round_seconds);if(f<1){_e.max_hp*=f;_e.hp=_e.max_hp;}
}
function horde_reset(_spawner) {
    var c=horde_config();
    _spawner.horde_token=global.run_token;_spawner.inflow_acc=0;_spawner.event_timer=c.event_first;_spawner.event_count=0;_spawner.event_kind=global.run_token mod 3;
    global.horde_metrics={inflow:0,events:0,last:"",last_n:0,ring:0,wall:0,pack:0};
}
/// Refill budget of one tick (0.2 s) plus the steady inflow; never above tick_max or the cap.
function horde_inflow(_spawner,_profile,_counts,_budget) {
    if(!horde_active())return _budget;
    if(!variable_instance_exists(_spawner,"horde_token") || _spawner.horde_token!=global.run_token)horde_reset(_spawner);
    if(instance_exists(ObjectBossMonster)){_spawner.inflow_acc=0;return _budget;}
    var c=horde_config();
    _spawner.inflow_acc=min(_spawner.inflow_acc+_profile.minimum/c.inflow_life*.2,c.tick_max);
    var flow=floor(_spawner.inflow_acc);_spawner.inflow_acc-=flow;
    var total=max(_budget,min(c.tick_max,_budget+flow,max(0,_spawner.runtime_cap-_counts.alive)));
    global.horde_metrics.inflow+=total-_budget;
    return total;
}
/// Events of the open phase; called after the refill of a tick (not in level encounters).
function horde_event_step(_spawner) {
    if(!horde_active() || !variable_instance_exists(_spawner,"horde_token") || _spawner.horde_token!=global.run_token)return;
    if(instance_exists(ObjectBossMonster) || !instance_exists(ObjectPlayer))return;
    _spawner.event_timer-=.2;
    if(_spawner.event_timer>0)return;
    var c=horde_config(),kinds=["ring","wall","pack"],kind=kinds[(_spawner.event_kind+_spawner.event_count) mod 3];
    _spawner.event_timer=c.event_every+random_range(-c.event_jitter,c.event_jitter);_spawner.event_count++;
    var size=c[$ kind],n=round(lerp(size[0],size[1],clamp(global.round_seconds/c.grow_until,0,1)));
    n=min(n,max(0,_spawner.runtime_cap-population_counts().alive));
    if(n<=0)return;
    var made=horde_event_spawn(kind,n),m=global.horde_metrics;
    m.events++;m.last=kind;m.last_n=made;variable_struct_set(m,kind,variable_struct_get(m,kind)+1);
}
/// Spawns one event of _n enemies just outside the view and returns how many came; points in scenery or outside the
/// room are skipped. The ring always keeps its gap (Kampf & Begegnungen 6: a way out stays open).
function horde_event_spawn(_kind,_n) {
    var pl=ObjectPlayer,r=combat_view_rect(),c=horde_config(),made=0,side=irandom(3),xx=0,yy=0;
    if(_kind=="ring") {
        var rad=36+max(point_distance(pl.x,pl.y,r.left,r.top),point_distance(pl.x,pl.y,r.right,r.top),point_distance(pl.x,pl.y,r.left,r.bottom),point_distance(pl.x,pl.y,r.right,r.bottom));
        var start=random(360);
        for(var i=0;i<_n;i++) {
            var a=start+c.ring_gap+(360-c.ring_gap)*(i+.5)/_n;xx=pl.x+lengthdir_x(rad,a);yy=pl.y+lengthdir_y(rad,a);
            if(horde_point_ok(xx,yy)){population_spawn_enemy(xx,yy);made++;}
        }
        return made;
    }
    if(_kind=="wall") {
        for(var i=0;i<_n;i++) {
            var t=(i+.5)/_n,out=48+(i mod 2)*36;
            if(side==0){xx=lerp(r.left-40,r.right+40,t);yy=r.top-out;}
            else if(side==1){xx=r.right+out;yy=lerp(r.top-40,r.bottom+40,t);}
            else if(side==2){xx=lerp(r.left-40,r.right+40,t);yy=r.bottom+out;}
            else {xx=r.left-out;yy=lerp(r.top-40,r.bottom+40,t);}
            if(horde_point_ok(xx,yy)){population_spawn_enemy(xx,yy);made++;}
        }
        return made;
    }
    // pack: scouts from one point
    var p=undefined;
    repeat(8){p=population_spawn_point(side,random_range(.3,.7));if(is_struct(p))break;side=(side+1) mod 4;}
    if(!is_struct(p))return 0;
    var dx=side==1 ? 40 : (side==3 ? -40 : 0),dy=side==0 ? -40 : (side==2 ? 40 : 0);
    for(var i=0;i<_n;i++) {
        xx=p.x+dx+random_range(-46,46);yy=p.y+dy+random_range(-46,46);
        if(horde_point_ok(xx,yy)){population_spawn_enemy(xx,yy,"scout");made++;}
    }
    return made;
}
function horde_point_ok(_x,_y) {return _x>24 && _y>24 && _x<room_width-24 && _y<room_height-24 && population_spawn_safe(_x,_y);}

// ---------------- Elite enemies (user decision 25.11.2026) ----------------
/// From minute 3 every 60th spawned enemy becomes an elite (deterministic counter, no RNG: seeded runs stay comparable).
/// All numbers are new, untested design values (docs/Design/Kampf & Begegnungen.md 7). Abilities use the shared
/// bv2 hazards, so warning, countdown, hit and pause follow the same rules as boss attacks (G1).
function elite_config() {
    static c={from_seconds:180,every:60,hp_mult:3,damage_mult:1.25,scale_mult:1.2,drop_chance:.1,
        leap_cooldown:5,leap_min:120,leap_max:360,leap_radius:70,leap_warning:.9,leap_damage_mult:1.6,
        toxic_radius:85,toxic_warning:.6,toxic_active:3,toxic_damage_mult:.35};
    return c;
}
function elite_try_make(_e) {
    if(!instance_exists(_e) || !variable_global_exists("round_seconds") || global.round_seconds<elite_config().from_seconds)return;
    if(!variable_global_exists("elite_counter"))global.elite_counter=0;
    global.elite_counter++;
    var c=elite_config();if(global.elite_counter mod c.every!=0)return;
    _e.elite=true;_e.max_hp*=c.hp_mult;_e.hp=_e.max_hp;_e.damage*=c.damage_mult;_e.monster_scale*=c.scale_mult;
    _e.elite_ability=(global.elite_counter div c.every) mod 2==0 ? "leap" : "toxic";
    _e.elite_timer=c.leap_cooldown*.5;_e.elite_leap=undefined;
}
/// Make _e an elite whatever the counter says (elite guard of the run, scripts/run_progress).
function elite_force(_e) {
    if(!instance_exists(_e))return;
    var c=elite_config();_e.elite=true;_e.max_hp*=c.hp_mult;_e.hp=_e.max_hp;_e.damage*=c.damage_mult;_e.monster_scale*=c.scale_mult;
    _e.elite_ability="leap";_e.elite_timer=c.leap_cooldown*.5;_e.elite_leap=undefined;
}
function elite_is(_e) {return variable_instance_exists(_e,"elite") && _e.elite;}
function elite_owner() {return instance_exists(ObjectSpawner) ? instance_find(ObjectSpawner,0) : noone;}
/// Returns true while the elite performs its leap (normal movement is suspended).
function elite_step(_e,_dt) {
    var c=elite_config(),own=elite_owner();if(!instance_exists(own) || !instance_exists(ObjectPlayer))return false;
    if(is_struct(_e.elite_leap)) {
        var L=_e.elite_leap;L.t+=_dt;var p=clamp(L.t/c.leap_warning,0,1);
        _e.x=lerp(L.sx,L.tx,p);_e.y=lerp(L.sy,L.ty,p);
        if(p>=1){_e.elite_leap=undefined;_e.elite_timer=c.leap_cooldown;spell_vfx_burst(_e.x,_e.y,40,5,1);}
        return true;
    }
    if(_e.elite_ability!="leap")return false;
    _e.elite_timer-=_dt;
    var pl=ObjectPlayer,d=point_distance(_e.x,_e.y,pl.x,pl.y);
    if(_e.elite_timer<=0 && d>=c.leap_min && d<=c.leap_max && combat_target_visible(_e)) {
        // Target is fixed when the warning appears (Kampf & Begegnungen 5.5); a jump clears the ground wave.
        bv2_zone(own,"elite_slam",pl.x,pl.y,c.leap_radius,c.leap_warning,.2,_e.damage*c.leap_damage_mult,"ground");
        _e.elite_leap={sx:_e.x,sy:_e.y,tx:pl.x,ty:pl.y,t:0};fg_sfx("dodge");
        return true;
    }
    return false;
}
/// Visual lift of a leaping elite (arc), used by the Draw event.
function elite_lift(_e) {
    if(!elite_is(_e) || !is_struct(_e.elite_leap))return 0;
    return sin(pi*clamp(_e.elite_leap.t/elite_config().leap_warning,0,1))*56;
}
function elite_on_death(_e) {
    var c=elite_config(),own=elite_owner();
    if(_e.elite_ability=="toxic" && instance_exists(own)) {
        var h=bv2_zone(own,"swamp_elite_acid",_e.x,_e.y,c.toxic_radius,c.toxic_warning,c.toxic_active,_e.damage*c.toxic_damage_mult,"all");
        if(is_struct(h) && !h.expired){h.hit_once=false;h.interval=.5;}
    }
    // Better loot than a normal enemy: 10 % chance on gear, at least magic rarity.
    if(variable_global_exists("equipment_drops") && !global.game_over && equipment_rng()<c.drop_chance)
        equipment_drop(_e.x,_e.y,equipment_generate(equipment_random_slot(),equipment_roll_rarity(1),equipment_item_level()));
}
/// Gold outline (flat-colour silhouette via fog) drawn under an elite, pulsing slightly.
function elite_outline_draw(_e,_scale) {
    if(!elite_is(_e))return;
    var a=.55+.25*sin(current_time/180),col=make_color_rgb(255,206,96),sp=_e.sprite_index,fr=_e.image_index;
    var hover=0;
    gpu_set_fog(true,col,0,1);
    var mdx=variable_instance_exists(_e,"motion_dx") ? _e.motion_dx : 0,mdy=variable_instance_exists(_e,"motion_dy") ? _e.motion_dy : 0;
    for(var i=0;i<4;i++)draw_sprite_ext(sp,fr,_e.x+mdx+lengthdir_x(2,i*90),_e.y-hover+mdy+lengthdir_y(2,i*90),_scale/monster_art_div(_e)*_e.image_xscale,_scale/monster_art_div(_e)*_e.image_yscale,0,c_white,a);
    gpu_set_fog(false,c_black,0,0);
}
