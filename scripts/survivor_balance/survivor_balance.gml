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
/// build still completes near minute 30.
function progression_stretch() {return 113/59;}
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
/// Quick first levels. Since 03.12.2026 only the first minute is quick (user playtest: 16 ability ranks by minute 3 were
/// too many; target about 6-8 by minute 3, about 20 by minute 10, everything on rank 9 around minute 25-30): the first
/// three level-ups cost early_costs, the next `bridge` levels ease into the usual curve. Never more than the usual
/// curve. Until 03.12.2026: six quick levels (111 particles) and a bridge of six (user order 01.12.2026).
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
/// Stock of the open phase. Order 02.12.2026 ("man braucht viel mehr Monster"): 260 instead of 150 at minute 30, 100
/// instead of 60 at minute 5. Since 03.12.2026 (user playtest: "man killt den Screen und wartet") twice as many up to
/// minute 5 (48 / 72 / 140 / 200); from minute 10 on the measured limit of about 250 enemies at 60 frames (perf suite,
/// FG_PERF_HORDE) caps the doubling (240 instead of 280 at minute 10, then 250 and 260 as before). runtime_cap (at most
/// 300) still lowers the stock on slow machines. First values.
/// 09.12.2026 (user, playtest: too few at the start): one and a half times the stock until minute 3 (was 48, 72), the
/// rest unchanged; the steady inflow follows the stock (horde_inflow).
function population_profile(_seconds) {
    static times=[0,60,180,300,600,1200,1800],counts=[72,108,140,200,240,250,260];
    return population_profile_from(_seconds,times,counts,300);
}
/// The stock of 01.12.2026 for the level encounters (temple waves): those fights keep the numbers they were tuned with.
function population_profile_tuned(_seconds) {
    static times=[0,60,180,300,600,1200,1800],counts=[18,24,40,60,80,110,150];
    return population_profile_from(_seconds,times,counts,180);
}
function population_profile_from(_seconds,_times,_counts,_max) {
    var wanted=_counts[6];
    for(var i=0;i<6;i++) if(_seconds<_times[i+1]) {
        wanted=lerp(_counts[i],_counts[i+1],clamp((_seconds-_times[i])/(_times[i+1]-_times[i]),0,1));break;
    }
    return {minimum:round(wanted),visible_floor:floor(wanted*0.6),technical_max:_max};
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
    // fairy, snake and wisp (scripts/forest_enemies, 29.11.2026): rare, from minute 2.5 / 4 / 5.5 on
    if(_role=="" && level_actor_room()){var fr=forest_enemy_roll(elapsed);if(fr!="")forest_enemy_setup(e,fr);}
    if(e.skeleton_role=="guard")foe_heavy_enable(e); // the guard strikes heavily (07.12.2026, scripts/foe_heavy)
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
    var cap_max=300; // 180 until 02.12.2026
    if(_spawner.recover_seconds>8) {_spawner.runtime_cap=min(cap_max,_spawner.runtime_cap+10);_spawner.recover_seconds=0;}
    _spawner.runtime_cap=min(_spawner.runtime_cap,cap_max);
    if(_spawner.population_timer>0) return;
    _spawner.population_timer=0.20;
    var started=get_timer(),profile=population_profile(global.round_seconds),r=combat_view_rect(-650);
    // Far-away stragglers: since 04.12.2026 (user: "richtig in die Mitte zu mir geschoben", rule of Vampire Survivors) they
    // are moved to the edge of the view ahead of the hero with their life, never into the visible field; boss
    // minions are still despawned without drops.
    var recycled=0,ahead=[1,0,3,2][((round(ObjectPlayer.facing_direction/90) mod 4)+4) mod 4];
    for(var i=instance_number(ObjectMonster)-1;i>=0 && recycled<8;i--) {
        var e=instance_find(ObjectMonster,i);
        if(e.dormant || e.run_guard)continue; // a guard place keeps its group (scripts/guardians)
        if(!point_in_rectangle(e.x,e.y,r.left,r.top,r.right,r.bottom)) {
            var tp=((variable_instance_exists(e,"boss_minion") && e.boss_minion)) ? undefined : population_spawn_point(ahead,random_range(.15,.85));
            if(is_struct(tp)){e.x=tp.x;e.y=tp.y;e.chase_vx=0;e.chase_vy=0;}else with(e) instance_destroy();
            recycled++;}
    }
    // floor on screen (03.12.2026): when the visible field holds fewer than visible_floor, the gap is filled from the edge
    // at once (up to 12 per tick instead of 6); fast killing raises the stock (horde_kill_bonus)
    var c=population_counts(),low=c.visible<profile.visible_floor,extra=max(0,profile.visible_floor-c.visible);
    var wanted=min(_spawner.runtime_cap,profile.minimum+extra+horde_kill_bonus(_spawner,profile));
    var budget=min(low && horde_config().refill_tick, // 12 until 04.12.2026: a cleared screen fills at once
               max(0,wanted-c.nearby),max(0,_spawner.runtime_cap-c.alive));
    var side=irandom(3),anchor=random_range(0.12,0.88);
    // An encounter of the level (temple court of the forest) replaces the steady refill by capped waves.
    var enc=population_encounter();
    if(is_struct(enc)){budget=0;population_wave_step(_spawner,population_profile_tuned(global.round_seconds),enc);}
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
    global.horde_speed_k=horde_config().speed; // enemies 1.1 (03.12.2026), 1.485 since 04.12.2026 (user: +35 %), read in enemy_pursue
    global.monster_damage_multiplier=global.base_monster_damage_multiplier*(1+minute*0.06);
    elite_guards_refresh(); // guarding elites protect their neighbours (scripts/survivor_balance, elite_guard_factor)
    global.population_metrics=population_counts();
    global.population_metrics.minimum=profile.minimum;global.population_metrics.cap=_spawner.runtime_cap;
    global.population_metrics.refill_ms=(get_timer()-started)/1000;
}

function progression_config() {static cfg={first:[1,16,24],early_end:14,early_base:36,early_step:10,late_base:146,late_step:2.3,late_curve:0.012,min_gap:6,scale:.85,
    early_costs:[3,10,16],bridge:3,bridge_step:20,early_offers:6};return cfg;}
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
global.horde_speed_k=1; // enemy pace factor before the first run (set per run in reset_round and population_step)
/// First own playtest of the user: "there is a fixed stock of monsters and no more come; when I kill the big group,
/// new ones come". Wanted: new enemies all the time, so that too little damage means more and more monsters and a
/// level-up brings relief (like Vampire Survivors). Until then the refill only replaced what died (population_profile
/// is that stock and stays the floor). First values, untested:
/// - inflow_life: the steady inflow per second is the stock of the minute divided by this (18 -> 1.5/s at the start,
///   60 -> 5/s at minute 5, 150 -> 12.5/s at minute 30). It comes on top of the refill, up to the cap (runtime_cap,
///   at most 180). Off while a boss lives (the fights keep the refill they were tuned with) and in level encounters
///   (temple waves, population_encounter).
/// - speed: factor on the pace of every enemy (03.12.2026: 1.1; 04.12.2026: 1.485, user +35 %).
/// - kill_window, kill_share: fast killing raises the stock by the kills of the last kill_window seconds, at most
///   kill_share of the stock (03.12.2026: "mehr Nachschub bei schnellem Toeten"); not while a boss lives.
/// - Removed 03.12.2026 (user: foot soldiers need 2-3 auto hits from the start): early_hp, early_until (the skeletons
///   started at 30 % of their life until minute 5).
/// - events every event_every +- event_jitter seconds from event_first on, outside boss fights: a ring with a gap of
///   ring_gap degrees, a wall from one side in two rows, a pack of scouts; sizes [start, grow_until] in enemies.
function horde_config() {
    // 02.12.2026: events about 1.7 times as big, tick_max 12, swarm waves (a double ring) every 150 s
    static c={inflow_life:12,tick_max:12,speed:1.485,refill_tick:40,rush:1.8,spacing:30,kill_window:6,kill_share:.5,event_first:75,event_every:90,event_jitter:20,
        ring_gap:60,ring:[20,60],wall:[16,48],pack:[12,30],grow_until:1500,swarm_first:150,swarm_every:150,swarm:[40,110],swarm_depth:70};
    return c;
}
/// global.horde_inflow_off switches inflow, events and the weaker start off (tests).
function horde_active() {return !(variable_global_exists("horde_inflow_off") && global.horde_inflow_off);}
/// Extra stock for fast killing: the kill rate (smoothed over about two seconds, from global.run_kills) times
/// kill_window seconds, at most kill_share of the stock; 0 while a boss lives and with the horde off.
function horde_kill_bonus(_spawner,_profile) {
    if(!horde_active())return 0;
    if(!variable_instance_exists(_spawner,"horde_token") || _spawner.horde_token!=global.run_token)horde_reset(_spawner);
    var dk=max(0,global.run_kills-_spawner.kill_seen);_spawner.kill_seen=global.run_kills;
    _spawner.kill_rate=lerp(_spawner.kill_rate,dk/.2,.1);
    if(instance_exists(ObjectBossMonster))return 0;
    var c=horde_config();return round(min(_profile.minimum*c.kill_share,_spawner.kill_rate*c.kill_window));
}
function horde_reset(_spawner) {
    var c=horde_config();
    _spawner.horde_token=global.run_token;_spawner.inflow_acc=0;_spawner.event_timer=c.event_first;_spawner.event_count=0;_spawner.event_kind=global.run_token mod 3;
    _spawner.swarm_timer=c.swarm_first;_spawner.kill_seen=variable_global_exists("run_kills") ? global.run_kills : 0;_spawner.kill_rate=0;
    global.horde_metrics={inflow:0,events:0,last:"",last_n:0,ring:0,wall:0,pack:0,swarm:0};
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
    // swarm wave (order 02.12.2026): a double ring with a gap every swarm_every seconds, on top of the events
    if(!variable_instance_exists(_spawner,"swarm_timer"))_spawner.swarm_timer=horde_config().swarm_first;
    _spawner.swarm_timer-=.2;
    if(_spawner.swarm_timer<=0) {
        var sc=horde_config();_spawner.swarm_timer=sc.swarm_every;
        var sn=min(round(lerp(sc.swarm[0],sc.swarm[1],clamp(global.round_seconds/sc.grow_until,0,1))),max(0,_spawner.runtime_cap-population_counts().alive));
        if(sn>0){var sm=horde_event_spawn("swarm",sn),hm=global.horde_metrics;hm.swarm++;hm.events++;hm.last="swarm";hm.last_n=sm;}
    }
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
    if(_kind=="ring" || _kind=="swarm") {
        // the swarm is a double ring: every other enemy one row further out, same gap
        var rad=36+max(point_distance(pl.x,pl.y,r.left,r.top),point_distance(pl.x,pl.y,r.right,r.top),point_distance(pl.x,pl.y,r.left,r.bottom),point_distance(pl.x,pl.y,r.right,r.bottom));
        var start=random(360);
        for(var i=0;i<_n;i++) {
            var a=start+c.ring_gap+(360-c.ring_gap)*(i+.5)/_n,rr=rad+(_kind=="swarm" && i mod 2==1 ? c.swarm_depth : 0);xx=pl.x+lengthdir_x(rr,a);yy=pl.y+lengthdir_y(rr,a);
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

// ---------------- Elite enemies (user decision 25.11.2026, rhythm and traits 02.12.2026) ----------------
/// Since 02.12.2026 (user: "more elite enemies that are more interesting"): an elite comes in a rhythm, every 55 s at
/// the start of the run down to 40 s at minute 30 (a clock, no RNG: seeded runs stay comparable), from minute 2, and
/// carries one trait, two from minute 15.
/// All numbers are first values (docs/Design/Kampf & Begegnungen.md 7). Abilities and the frost trail use the shared
/// bv2 hazards, so warning, countdown, hit and pause follow the same rules as boss attacks (G1).
/// Toughness of the rare enemies, elites and minibosses (user 04.12.2026 after playing: "Rares brauchen viel mehr Leben, die
/// werden genauso one-shottet"; chosen: five times the life, and life that grows with the hero's level, like the bosses of
/// Vampire Survivors). rare: forest roles (fairy, snake, wisp) x5; elites x5 on top of their old x3; all three +6 % per
/// level above 1 (global.current_level, read when they appear).
function tough_config() {static c={rare_hp:5,per_level:.06};return c;} // elites: elite_life since 07.12.2026
function tough_level_factor() {
    if(!variable_global_exists("current_level"))return 1;
    return 1+tough_config().per_level*max(0,global.current_level-1);
}
function elite_config() {
    static c={from_seconds:120,gap_start:55,gap_end:40,two_from:900,damage_mult:1.25,scale_mult:1.2,drop_chance:.1,
        leap_cooldown:5,leap_min:120,leap_max:360,leap_radius:70,leap_warning:.9,leap_windup:.5,leap_damage_mult:1.6, // leap_warning: the flight
        toxic_radius:85,toxic_warning:.6,toxic_active:3,toxic_damage_mult:.35,
        traits:["fast","shield","caller","frost","guard"],fast_mult:1.6,shield_share:.34,call_every:6,call_n:3,call_max:12,call_range:620,
        frost_every:.55,frost_radius:30,frost_warning:.45,frost_active:2.4,frost_damage_mult:.2,guard_radius:170,guard_factor:.5,
        // life of every elite (elite_life; user 06./07.12.2026: "bis zu 20 Sekunden", "alle etwa 20 s", the curve measured):
        // life_seconds at the reference damage per second on one elite of its minute, [minute, damage per second]: measured
        // with bots (tests/tools/enemies/elite_life_fit.py, QA/data/elite-life-2026-12-07) and scaled to the user's damage
        // (12.9 M by minute 13, the bots 1.31 M: x9.8); the same for every enemy kind under the elite
        life_seconds:20,dps_curve:[[2,650],[5,770],[8,890],[11,1170],[15,1520],[20,3090],[25,4660],[30,5660]]};
    return c;
}
/// Life of an elite made at second _s of the run: life_seconds times the reference damage per second of its minute
/// (elite_config().dps_curve, linear between its minutes) times the enemy life of the level. Its shield counts as life.
function elite_life(_s) {
    var c=elite_config(),P=c.dps_curve,m=_s/60,n=array_length(P),d=P[n-1][1];
    if(m<=P[0][0])d=P[0][1];else for(var i=1;i<n;i++)if(m<=P[i][0]){d=lerp(P[i-1][1],P[i][1],(m-P[i-1][0])/(P[i][0]-P[i-1][0]));break;}
    return c.life_seconds*d*(variable_global_exists("base_monster_hp_multiplier") ? global.base_monster_hp_multiplier : 1);
}
/// Seconds until the next elite at second _s of the run.
function elite_gap(_s) {var c=elite_config();return lerp(c.gap_start,c.gap_end,clamp(_s/1800,0,1));}
function elite_try_make(_e) {
    if(!instance_exists(_e) || !variable_global_exists("round_seconds"))return;
    var c=elite_config();
    if(!variable_global_exists("elite_run") || global.elite_run!=global.run_token){global.elite_run=global.run_token;global.elite_next=c.from_seconds;global.elite_index=0;}
    if(global.round_seconds<global.elite_next)return;
    global.elite_next=global.round_seconds+elite_gap(global.round_seconds);global.elite_index++;
    elite_make(_e,global.elite_index,undefined);
}
/// Traits of the _n-th elite of a run: one, a second from minute 15 (fixed order, every trait comes in turn).
function elite_traits_for(_n) {
    var c=elite_config(),T=c.traits,k=array_length(T),out=[T[_n mod k]];
    if(variable_global_exists("round_seconds") && global.round_seconds>=c.two_from)array_push(out,T[(_n+2) mod k]);
    return out;
}
/// Turns _e into an elite; _traits undefined picks them by the elite number _n, [] gives none.
function elite_make(_e,_n,_traits) {
    var c=elite_config();_e.elite=true;_e.damage*=c.damage_mult;_e.monster_scale*=c.scale_mult; // life: elite_life after the traits (07.12.2026; until then x3, x5 and level, user 04.12.2026)
    _e.elite_ability=_n mod 2==0 ? "leap" : "toxic";
    _e.elite_bp_n=_n;_e.elite_bp_t=2.5; // bullet hell: its patterns start with its number (elite_bp_step)
    _e.elite_timer=c.leap_cooldown*.5;_e.elite_leap=undefined;
    _e.elite_traits=is_array(_traits) ? _traits : elite_traits_for(_n);
    _e.max_hp=elite_life(variable_global_exists("round_seconds") ? global.round_seconds : 0)/(elite_has(_e,"shield") ? 1+c.shield_share : 1);_e.hp=_e.max_hp; // every elite lives about life_seconds
    _e.elite_shield=0;_e.elite_shield_max=0;_e.elite_call_t=c.call_every*.5;_e.elite_called=0;_e.elite_frost_t=c.frost_every;
    if(elite_has(_e,"fast"))_e.base_move_speed*=c.fast_mult;
    if(elite_has(_e,"shield")){_e.elite_shield_max=_e.max_hp*c.shield_share;_e.elite_shield=_e.elite_shield_max;}
    foe_heavy_enable(_e); // every elite has the heavy strike (07.12.2026, scripts/foe_heavy)
}
/// Make _e an elite whatever the clock says (elite guard of the run, scripts/run_progress); _traits as in elite_make.
function elite_force(_e,_traits=undefined) {
    if(!instance_exists(_e))return;
    if(!variable_global_exists("elite_index"))global.elite_index=0;
    global.elite_index++;elite_make(_e,global.elite_index,_traits);_e.elite_ability="leap";
}
function elite_is(_e) {return variable_instance_exists(_e,"elite") && _e.elite;}
function elite_has(_e,_trait) {return elite_is(_e) && variable_instance_exists(_e,"elite_traits") && array_contains(_e.elite_traits,_trait);}
function elite_owner() {return instance_exists(ObjectSpawner) ? instance_find(ObjectSpawner,0) : noone;}
/// Traits that act on their own: the caller calls skeletons, the frost trail leaves announced ice patches.
function elite_traits_step(_e,_dt,_own) {
    var c=elite_config(),pl=ObjectPlayer;
    if(elite_has(_e,"caller") && _e.elite_called<c.call_max) {
        _e.elite_call_t-=_dt;
        if(_e.elite_call_t<=0 && point_distance(_e.x,_e.y,pl.x,pl.y)<c.call_range) {
            _e.elite_call_t=c.call_every;
            for(var i=0;i<c.call_n;i++) {
                var a=i*360/c.call_n+_e.elite_called*29,xx=_e.x+lengthdir_x(34,a),yy=_e.y+lengthdir_y(34,a);
                if(horde_point_ok(xx,yy)){population_spawn_enemy_base(xx,yy,"");_e.elite_called++;}
            }
            spell_vfx_burst(_e.x,_e.y,46,4,1);fg_sfx("dodge");
        }
    }
    if(elite_has(_e,"frost")) {
        _e.elite_frost_t-=_dt;
        if(_e.elite_frost_t<=0) {
            _e.elite_frost_t=c.frost_every;
            var h=bv2_zone(_own,"elite_frost",_e.x,_e.y,c.frost_radius,c.frost_warning,c.frost_active,_e.damage*c.frost_damage_mult,"ground");
            if(is_struct(h) && !h.expired){h.hit_once=false;h.interval=.5;}
        }
    }
}
/// Damage factor of a normal enemy near a guarding elite (list rebuilt every population tick).
function elite_guard_factor(_t) {
    if(!variable_global_exists("elite_guards") || array_length(global.elite_guards)==0 || elite_is(_t) || boss_is_actor(_t))return 1;
    var c=elite_config();
    for(var i=0;i<array_length(global.elite_guards);i++){var g=global.elite_guards[i];if(instance_exists(g) && g.hp>0 && point_distance(g.x,g.y,_t.x,_t.y)<c.guard_radius)return c.guard_factor;}
    return 1;
}
function elite_guards_refresh() {global.elite_guards=[];with(ObjectMonster)if(elite_has(id,"guard"))array_push(global.elite_guards,id);}
/// The shield trait takes damage first; returns what reaches the life.
function elite_shield_take(_t,_amount) {
    if(!variable_instance_exists(_t,"elite_shield") || _t.elite_shield<=0)return _amount;
    var take=min(_t.elite_shield,_amount);_t.elite_shield-=take;
    if(_t.elite_shield<=0)spell_vfx_burst(_t.x,_t.y-14,30,2,1); // the hull breaks
    return _amount-take;
}
/// Trait picture over an elite: shield hull, the guard's circle and bonds, names above the head.
function elite_traits_draw(_e) {
    if(!elite_is(_e) || !variable_instance_exists(_e,"elite_traits") || array_length(_e.elite_traits)==0)return;
    var c=elite_config();
    if(_e.elite_shield>0) {
        var s=_e.elite_shield/max(1,_e.elite_shield_max),r=14+10*_e.monster_scale;
        draw_set_alpha(.18+.22*s);draw_set_color(make_color_rgb(150,210,255));draw_ellipse(_e.x-r,_e.y-r*1.5,_e.x+r,_e.y+r*.35,false);
        draw_set_alpha(.55*s+.2);draw_set_color(make_color_rgb(220,240,255));draw_ellipse(_e.x-r,_e.y-r*1.5,_e.x+r,_e.y+r*.35,true);
    }
    if(elite_has(_e,"guard")) {
        draw_set_alpha(.22+.08*sin(current_time/220));draw_set_color(make_color_rgb(255,206,96));draw_circle(_e.x,_e.y,c.guard_radius,true);
        var n=0;draw_set_alpha(.35);
        with(ObjectMonster)if(n<10 && id!=_e.id && !elite_is(id) && point_distance(x,y,_e.x,_e.y)<c.guard_radius){draw_line(_e.x,_e.y-10,x,y-10);n++;}
    }
    // no text over the elite any more (playtest 09.12.2026: "das muss weg"); its aura names the trait by colour
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Body aura of an elite (Koerperaura of the technique book, second delivery): a quiet loop close to the body, the far
/// layer behind the figure (_back), core and near layer in front of it; the low form for the snake, the upright one for
/// the rest. Colour of its first trait on the enemy side (frost ice, shield steel, fast lightning, caller arcane, guard
/// earth), Stufe 6 with two traits. No Haki and no flash (Codex README); phases offset per elite.
function elite_aura_draw(_e,_back) {
    if(probe_on())return; // pixel sheets of the technique book: off in the probe level (scripts/probe_level)
    if(tech_sprite("aura_aufrecht","f")<0 && tech_sprite("aura_aufrecht","k")<0)return;
    var tr=variable_instance_exists(_e,"elite_traits") && is_array(_e.elite_traits) ? _e.elite_traits : [],t0=array_length(tr)>0 ? tr[0] : "";
    var el=t0=="frost" ? 2 : (t0=="shield" ? 0 : (t0=="fast" ? 3 : (t0=="caller" ? 4 : 5))),low=variable_instance_exists(_e,"forest_role") && _e.forest_role=="snake";
    tech_loop_draw(low ? "aura_niedrig" : "aura_aufrecht",_e.x,_e.y,el,array_length(tr)>=2 ? 1 : 0,current_time/1000+(real(_e.id) mod 13)*.29,.85,1,0,0,7,_back ? ["f"] : ["k","n"]);
}
/// Returns true while the elite performs its leap (normal movement is suspended).
function elite_step(_e,_dt) {
    var c=elite_config(),own=elite_owner();if(!instance_exists(own) || !instance_exists(ObjectPlayer))return false;
    if(variable_instance_exists(_e,"elite_traits"))elite_traits_step(_e,_dt,own);
    if(!is_struct(_e.elite_leap))elite_bp_step(_e,_dt,own);
    if(is_struct(_e.elite_leap)) {
        var L=_e.elite_leap,was=L.t;L.t+=_dt;var p=clamp(L.t/c.leap_warning,0,1); // t below 0: the wind-up, it stands
        if(was<0 && L.t>=0)fg_sfx("dodge"); // the jump
        _e.x=lerp(L.sx,L.tx,p);_e.y=lerp(L.sy,L.ty,p);
        if(p>=1){_e.elite_leap=undefined;_e.elite_timer=c.leap_cooldown;spell_vfx_burst(_e.x,_e.y,40,5,1);}
        return true;
    }
    if(_e.elite_ability!="leap")return false;
    _e.elite_timer-=_dt;
    var pl=ObjectPlayer,d=point_distance(_e.x,_e.y,pl.x,pl.y);
    if(_e.elite_timer<=0 && d>=c.leap_min && d<=c.leap_max && combat_target_visible(_e)) {
        // Target is fixed when the warning appears (Kampf & Begegnungen 5.5); a jump clears the ground wave. Since
        // 08.12.2026 (user: "deutlichere und laengere Ankuendigung, wo der hingeht") it first winds up where it stands:
        // the glint of a heavy blow over its head, a lane from it to the landing place for the wind-up, the landing
        // place as the full warning of the bosses for wind-up and flight together (1.4 s instead of 0.9 s).
        bv2_zone(own,"elite_slam",pl.x,pl.y,c.leap_radius,c.leap_windup+c.leap_warning,.2,_e.damage*c.leap_damage_mult,"ground");
        bv2_line(own,"elite_slam_path",_e.x,_e.y-6,pl.x,pl.y-6,26,c.leap_windup,0,0,"ground"); // a picture only: no active time, no damage
        heavy_fx_add({kind:"glint",x:_e.x,y:_e.y,k:0,dir:point_direction(_e.x,_e.y,pl.x,pl.y),age:0,el:0,side:1,top:foe_heavy_top(_e)},foe_heavy_list());
        _e.elite_leap={sx:_e.x,sy:_e.y,tx:pl.x,ty:pl.y,t:-c.leap_windup};fg_sfx("heavy_warn");
        return true;
    }
    return false;
}
/// Bullet hell (09.12.2026, Kampf & Begegnungen 7): an elite fires the patterns of the library in turn, each followed by
/// its pause (bp_defs rest); only when the hero is in reach and in sight. Values are first design values.
function elite_bp_step(_e,_dt,_own) {
    if(!variable_instance_exists(_e,"elite_bp_t")){_e.elite_bp_t=2.5;_e.elite_bp_n=0;}
    _e.elite_bp_t-=_dt;if(_e.elite_bp_t>0)return;
    var pl=ObjectPlayer;
    if(point_distance(_e.x,_e.y,pl.x,pl.y)>460 || !combat_target_visible(_e)){_e.elite_bp_t=.5;return;}
    static names=["ring_double","spiral","grid","fan_wide","flower","wave"];
    var nm=names[_e.elite_bp_n mod array_length(names)],D=bp_defs()[$ nm];_e.elite_bp_n++;
    bp_fire(_e,_own,nm,_e.damage*.8);_e.elite_bp_t=D.waves*D.gap+D.rest;
}
/// Visual lift of a leaping elite (arc), used by the Draw event.
function elite_lift(_e) {
    if(!elite_is(_e) || !is_struct(_e.elite_leap))return 0;
    return sin(pi*clamp(_e.elite_leap.t/elite_config().leap_warning,0,1))*56;
}
function elite_on_death(_e) {
    var c=elite_config(),own=elite_owner();
    element_elite_drop(_e); // K57: large particles of an element that does not belong to the level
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
