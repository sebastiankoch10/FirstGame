/// Heavy hits of the Samurai (user 06./07.12.2026, three combos since 08.12.2026; docs/Design/Klassen.md 3 "Samurai",
/// Kampf & Begegnungen 9). One automatic attack is ONE heavy hit: a wind-up whose last pose is held, a very short blow
/// and a follow-through (the poses of Codex, spr_fg_samurai_hit1..9). The cut is a band the game builds from the real
/// hit area (shader sh_heavy_band, the "Druckkamm" of Codex): its outer edge is the edge of the hit, its head runs with
/// the blade, and an enemy is struck when the head passes it. Weight: hit-stop of the blow and of the struck enemies on
/// contact, enemies stagger in place (nothing knocks back since 07.12.2026), a sword sound in three layers (swing,
/// bite, ring; recorded since 14.12.2026, K63: Audio/Sources/recorded_picks.py w_heavy_*).
/// Three combos (user 08.12.2026, Bugs & Ideen 33): combo 1 (hits 1-3) repeats, and every Combo-Hit that lands gives a
/// charge. With two charges and the second large node comes combo 2 (hits 4-6): three cuts all around her in half a
/// second, also while she runs; its Combo-Hit gives a charge as well. With three charges and the fourth large node comes
/// the finale (hits 7-9): two quick blows, two seconds of charging with a glowing blade, a cut all around her, then five
/// seconds of sword circles around her. The finale spends the charges. Damage on the hero sets only the running combo
/// back to its first hit; the finale is protected. Hits 3, 6 and 9 are Combo-Hits: when they land they set the marks
/// of spells off (reactions). A perfect dodge of a heavy enemy strike (scripts/foe_heavy) makes the next hit a
/// counter: it comes at once with half the wind-up and lands as a Combo-Hit, x1.5. Elements of the large nodes lie on
/// the band as a mantle (fire tongues, frost crystals, lightning arcs), not as other sprites.
#macro HEAVY_H 10         // blade height over the feet in the 2D level: the hit test measures from y-10
#macro HEAVY_H3 14        // blade height over the floor in the 3D level (world units)
#macro HEAVY_COUNTER_MULT 1.5   // first value (07.12.2026, agent): damage of a counter
#macro HEAVY_COUNTER_WINDOW 2   // seconds a perfect dodge keeps the counter ready
// the three combos (values approved by the user 08.12.2026; SAM_QUICK_MULT is the agent's first value)
#macro SAM_C2_MULT .6     // combo 2: damage of each of the three cuts
#macro SAM_C2_R 120       // combo 2: radius of the cuts around her
#macro SAM_QUICK_MULT 1   // finale: damage of each of the two quick blows
#macro SAM_FIN_MULT 4     // finale: damage of the cut all around her
#macro SAM_FIN_R 170      // finale: its radius
#macro SAM_FIN_CHARGE 120 // finale: frames of charging with the glowing blade (2 s)
#macro SAM_RING_MULT 1.5  // sword circles: damage of each circle
#macro SAM_RING_R 400     // sword circles: radius they run out to
#macro SAM_RING_EVERY 30  // sword circles: one every half second (frames)
#macro SAM_RING_COUNT 3   // sword circles: three in about a second and a half (17.12.2026, user: too strong; before 10 in five seconds)
#macro SAM_RING_DUR 36    // sword circles: frames one needs to run out
#macro SAM_RING_CLEAR 110 // sword circles: no picture closer to her centre than this (her body, visual-qa 09.12.2026)

/// The nine heavy hits. frames: length of the eight poses in 60 Hz steps (1-3 wind-up, the third held; 4-5 blow;
/// 6-8 follow-through; the two-cut hit 8: 1-2 wind-up, 3-4 and 5-6 the cuts, 7-8 follow-through). sheet: the pose
/// sheet of Codex it shows (spr_fg_samurai_hit<sheet>; combo 2 and the finale borrow poses until Codex draws their
/// own). strokes: form of the Druckkamm (import_samurai_heavy.py), arc or stab, sweep from/to in half angles (span 180
/// from 1 to -1 is once all around), pose of the start, the radius share of an inner cut. cd: share of the weapon's
/// cooldown before the next hit may start (0: as soon as this one ends). stop: hit-stop frames, stagger: seconds.
/// charge: the held pose is the finale's charging.
function heavy_hit_table(_k) {
    static T=[
        {sheet:1,frames:[6,6,14,3,3,8,10,10],hold:2,strokes:[{form:0,stab:false,from:1,to:-1,pose:3}],ground:false,stop:4,stagger:.3,cd:1},                   // 1 Schnitt
        {sheet:2,frames:[6,6,14,3,3,8,10,10],hold:2,strokes:[{form:3,stab:true,pose:3}],ground:false,stop:4,stagger:.3,cd:1},                               // 2 Stich
        {sheet:3,frames:[6,7,14,3,4,8,9,9],hold:2,strokes:[{form:0,stab:false,from:-1,to:1,pose:3}],ground:true,stop:6,stagger:.45,cd:1},                   // 3 Faecher
        {sheet:4,frames:[1,1,1,3,1,1,1,1],hold:2,strokes:[{form:1,stab:false,from:1,to:-1,pose:3}],ground:false,stop:1,stagger:.25,cd:0},                   // 4 Wirbel
        {sheet:8,frames:[1,1,1,3,1,1,1,1],hold:2,strokes:[{form:2,stab:false,from:-1,to:1,pose:3}],ground:false,stop:1,stagger:.25,cd:0},                   // 5 Gegenwirbel
        {sheet:6,frames:[1,1,1,3,1,1,1,1],hold:2,strokes:[{form:8,stab:false,from:1,to:-1,pose:3}],ground:true,stop:2,stagger:.35,cd:.5},                  // 6 Sturmwirbel
        {sheet:7,frames:[2,2,4,2,2,3,3,3],hold:2,strokes:[{form:5,stab:true,pose:3}],ground:false,stop:3,stagger:.3,cd:0},                                  // 7 Blitzhieb
        {sheet:8,frames:[2,4,2,2,2,2,3,4],hold:1,strokes:[{form:6,stab:false,from:1,to:-1,pose:2},{form:7,stab:false,from:-1,to:1,pose:4,inner:.86}],ground:false,stop:3,stagger:.3,cd:0}, // 8 Kreuzhieb
        {sheet:9,frames:[6,6,SAM_FIN_CHARGE,3,4,10,12,12],hold:2,strokes:[{form:8,stab:false,from:-1,to:1,pose:3}],ground:true,stop:8,stagger:.6,cd:0,charge:true} // 9 Mondkreis
    ];
    return T[clamp(_k,1,9)-1];
}
/// Reach, half angle and damage factor of heavy hit _k for the player _pl (or neutral without one). Combo 1 keeps the
/// shapes of the former chain stages (long slash, far thrust, wide fan); combo 2 cuts once all around her; the finale
/// strikes twice quickly and then cuts all around her (user 08.12.2026). Area and reach talents scale them all.
function heavy_shape(_k,_pl=noone) {
    static base=[[136,46,1],[172,15,1],[142,84,1],[SAM_C2_R,180,SAM_C2_MULT],[SAM_C2_R,180,SAM_C2_MULT],[SAM_C2_R,180,SAM_C2_MULT],
        [172,15,SAM_QUICK_MULT],[142,84,SAM_QUICK_MULT],[SAM_FIN_R,180,SAM_FIN_MULT]];
    var k=clamp(_k,1,9),b=base[k-1],area=instance_exists(_pl) ? _pl.spell_area : 1;
    var s={radius:b[0]*area*(1+talent_stat("sword_reach_pct")),span:b[1],mult:b[2],wave:0,wave_mult:0};
    if(k==9 && talent_rank("k_form3")>=2)s.mult*=1.5; // rank 2 of the node "Finale": the cut all around +50%
    return s;
}
/// Damage factor and radius of the finale's sword circles (_pl or neutral): rank 2 of the node "Ladung" +50%.
function heavy_ring_shape(_pl=noone) {
    var area=instance_exists(_pl) ? _pl.spell_area : 1;
    return {radius:SAM_RING_R*area*(1+talent_stat("sword_reach_pct")),mult:SAM_RING_MULT*(talent_rank("k_form2")>=2 ? 1.5 : 1)};
}
/// Hit that follows in the Samurai's sequence (user 08.12.2026): inside a combo its next hit; after combo 1 comes
/// combo 2 with two charges (second large node); after combo 2 the finale with three charges (fourth large node),
/// else combo 2 again with the fourth node or combo 1 without it; after the finale combo 1.
function heavy_seq_peek(_pl) {
    var n=weapon_hits_unlocked(),p=variable_instance_exists(_pl,"weapon_seq") ? _pl.weapon_seq : 0,ch=global.combo.charge;
    if(p mod 3!=0)return p+1<=n ? p+1 : 1;
    if(p==3 && n>=6 && ch>=2)return 4;
    if(p==6 && n>=9)return ch>=3 ? 7 : (ch>=2 ? 4 : 1);
    return 1;
}
/// Starts the next hit of the sequence. The finale spends the charges; without the fourth node leaving combo 2 does.
function heavy_seq_next(_pl) {
    var p=variable_instance_exists(_pl,"weapon_seq") ? _pl.weapon_seq : 0,k=heavy_seq_peek(_pl);
    if(k==7 || (p==6 && k==1))global.combo.charge=0;
    _pl.weapon_seq=k;return k;
}
function heavy_reset(_pl) {
    _pl.heavy={on:false,k:0,clock:0,len:0,dir:0,stop:0,counter:false,strokes:[],starts:[0,0,0,0,0,0,0,0],frames:[],finished:false,r:0,el:-1,vel:0,base:0,glint_t:0};
    _pl.heavy_counter_until=-10;_pl.heavy_rings=undefined;
    global.heavy_fx=[];
}
function heavy_active(_pl) {return instance_exists(_pl) && variable_instance_exists(_pl,"heavy") && is_struct(_pl.heavy) && _pl.heavy.on;}
/// Ramp index (style_colors: 0 steel, 1 fire, 2 ice, 3 lightning, ...) of a talent element (-1 none, 0 fire, 1 ice, ...).
function heavy_ramp_el(_el) {return _el<0 ? 0 : element_vfx(_el);}
/// Auto attack of the Samurai (weapon_auto_step, instead of the chain of the sword): call in the player. No hit starts in
/// a jump (as for every class); a counter may start during the cooldown and cut the follow-through of the last hit short.
function heavy_auto_step(_airborne) {
    if(!variable_instance_exists(id,"heavy") || !is_struct(heavy))heavy_reset(id);
    var H=heavy;
    heavy_fx_step(H.stop>0);
    heavy_rings_step();
    if(H.on)heavy_step();
    var counter=heavy_counter_until>global.round_seconds;
    if(H.on && !(counter && H.clock>=heavy_blow_end(H)))return;
    if(_airborne || (weapon_cooldown>0 && !counter))return;
    var t=combat_nearest(id,heavy_shape(heavy_seq_peek(id),id).radius+8); // a far thrust starts from farther away
    if(instance_exists(t))heavy_start(t,counter);
}
/// End of the last cut (clock units): after it a counter may cancel the follow-through.
function heavy_blow_end(_H) {var e=0;for(var i=0;i<array_length(_H.strokes);i++)e=max(e,_H.strokes[i].t1);return e;}
function heavy_start(_target,_counter) {
    var H=heavy,k=heavy_seq_next(id),T=heavy_hit_table(k),sh=heavy_shape(k,id);
    H.on=true;H.k=k;H.clock=0;H.glint_t=0;H.stop=0;H.counter=_counter;H.finished=false;H.dir=point_direction(x,y,_target.x,_target.y);
    H.r=sh.radius;H.el=rx_hit_element(k);H.vel=heavy_ramp_el(H.el);
    // pose starts; a counter halves the wind-up (all poses up to the held one)
    var fr=[],st=[],acc=0;for(var i=0;i<8;i++){var f=T.frames[i];if(_counter && i<=T.hold)f=max(2,ceil(f*.5));array_push(fr,f);array_push(st,acc);acc+=f;}
    H.len=acc;H.starts=st;H.frames=fr;
    var gear=variable_instance_exists(id,"weapon_damage_mult") ? weapon_damage_mult : 1;
    H.base=round(weapon.damage+player_power*weapon.power_scale)*gear*(1+talent_stat("sword_dmg_pct")); // the sword circles start from it
    var dmg=max(1,round(H.base*sh.mult*(_counter ? HEAVY_COUNTER_MULT : 1)));
    var cuts=0;for(var i=0;i<array_length(T.strokes);i++)if(!variable_struct_exists(T.strokes[i],"wave"))cuts++;
    H.strokes=[];
    for(var i=0;i<array_length(T.strokes);i++) {
        var S=T.strokes[i],w=variable_struct_exists(S,"wave");
        array_push(H.strokes,{form:S.form,wave:w,stab:!w && S.stab,from:w ? 0 : (S.stab ? 0 : S.from),to:w ? 0 : (S.stab ? 0 : S.to),
            t0:st[S.pose],t1:st[S.pose]+fr[S.pose]+(S.pose<7 ? fr[S.pose+1] : 0),r:sh.radius*(variable_struct_exists(S,"inner") ? S.inner : 1),span:sh.span,
            dmg:w ? 0 : max(1,round(dmg/cuts)),hits:[],contact:false,started:false,done:false,x:x,y:y,dir:H.dir,
            finisher:!w && (rx_is_finisher(k) || _counter) && i==0,wave_r:sh.wave*spell_area,wave_dmg:round(dmg*sh.wave_mult)});
    }
    // cooldown share of the hit: combo 1 the weapon's, the cuts of combo 2 and the finale follow at once
    weapon_cooldown=T.cd<=0 ? 0 : max(round(24*T.cd),ceil(weapon.cooldown*T.cd/(1+weapon_haste)));
    if(_counter)heavy_counter_until=-10;
    attack_stage=((T.sheet-1) mod 3)+1;attack_hit=T.sheet;attack_direction=H.dir; // the pose sheet of Codex it borrows
    attack_duration=max(1,ceil(H.len/(1+weapon_haste)));attack_timer=attack_duration;
    global.sword_combo_metrics.chains++; // no rim of the reach: the dashed rim is the warning of the enemies (Kampf & Begegnungen 8)
}
function heavy_step() {
    var H=heavy;
    if(H.stop>0){H.stop--;return;} // hit-stop: the blow and its band stand still, the hero keeps moving
    var dt=1+weapon_haste,c0=H.clock;H.clock+=dt;
    var first=H.strokes[0];
    // wind-up: she turns slowly toward the nearest target; the rim of the hit follows (the blow itself is committed)
    var wind=H.clock<first.t0;
    if(wind) {
        var t=combat_nearest(id,H.r+24);
        if(instance_exists(t)){var want=point_direction(x,y,t.x,t.y);H.dir+=clamp(angle_difference(want,H.dir),-4*dt,4*dt);}
        attack_direction=H.dir;
    }
    // the glint stays on her blade
    for(var i=0;i<array_length(global.heavy_fx);i++){var f=global.heavy_fx[i];if(f.kind=="glint"){f.x=x;f.y=y;}}
    // the blade flashes at the end of the held pose (glanz of Codex at the tip of the blade)
    var T=heavy_hit_table(H.k),gl=H.starts[T.hold+1]-8;
    if(c0<gl && H.clock>=gl)heavy_fx_add({kind:"glint",x:x,y:y,k:T.sheet,dir:H.dir,age:0,el:H.vel});
    // the finale's charging (user 08.12.2026: "aufladen mit leuchtendem Schwert"): the blade flashes faster and faster
    // and its light grows up to the light of the cut all around her (visual-qa 09.12.2026: before barely visible)
    if(variable_struct_exists(T,"charge") && H.clock>=H.starts[T.hold] && H.clock<gl) {
        var q=clamp((H.clock-H.starts[T.hold])/max(1,H.frames[T.hold]),0,1);
        if(H.clock>=H.glint_t){H.glint_t=H.clock+lerp(16,5,q);heavy_fx_add({kind:"glint",x:x,y:y,k:T.sheet,dir:H.dir,age:0,el:H.vel});}
        if(floor(c0/10)!=floor(H.clock/10))light_own(x,y-24,60+180*q,weapon_fx_color(H.el,1),.3+.8*q,.25);
    }
    for(var i=0;i<array_length(H.strokes);i++) {
        var s=H.strokes[i];
        if(!s.started && H.clock>=s.t0) {
            s.started=true;s.x=x;s.y=y;s.dir=H.dir;
            if(variable_struct_exists(T,"charge"))heavy_rings_begin(H); // the sword circles start with the cut all around her
            if(s.wave) {
                var wf=class_fx_add("sword_wave",x,y-10,s.wave_dmg,s.wave_r,.42);if(is_struct(wf))wf.el=H.el; // the damage of the wave; its picture is the band
                heavy_fx_add({kind:"wave",x:x,y:y,dir:H.dir,r0:H.r*.5,r1:max(H.r*.6,s.wave_r),form:s.form,age:0,dur:25,el:H.vel});
                fg_sfx("heavy_ring");
            } else {
                // the band ages in 60 Hz frames, the hit on its clock: with attack speed the band is as fast as the sweep
                s.fx=heavy_fx_add({kind:"band",x:x,y:y,dir:H.dir,span:s.span,r:s.r,from:s.from,to:s.to,stab:s.stab,form:s.form,age:0,dur:max(1,round((s.t1-s.t0)/dt)),el:H.vel,seed:(H.k*131+i*37+round(x)) mod 997});
                global.sword_combo_metrics.swings++;fg_sfx("heavy_swing");
            }
        }
        if(s.started && !s.done && !s.wave) {
            heavy_sweep(s,clamp((H.clock-s.t0)/max(1,s.t1-s.t0),0,1));
            if(H.clock>=s.t1+2*dt)s.done=true;
        }
    }
    attack_direction=H.dir;attack_timer=max(1,ceil((H.len-H.clock)/dt));
    if(H.clock>=H.len){H.on=false;attack_timer=0;}
}
/// Sword circles of the finale (user 08.12.2026: "danach 5 s lang Schwertkreise mit ihr als Zentrum"; since 17.12.2026
/// three, user: "zu stark, weil er sich etwa 10 Sekunden lang immer wieder ausloest"): from a quarter
/// second after the cut all around her, every half second a circle runs out from where she stands to the radius of
/// heavy_ring_shape and strikes every enemy once when its front passes (a Combo-Hit for the marks of spells). They
/// carry the element of the node "Ladung", else the finale's. Their picture is the pressure wave of Codex (form 9).
function heavy_rings_begin(_H) {
    var rs=heavy_ring_shape(id),el=combo_element(false);if(el<0)el=_H.el;
    heavy_rings={t:15,left:SAM_RING_COUNT,r:rs.radius,dmg:max(1,round(_H.base*rs.mult)),el:el,vel:heavy_ramp_el(el)};
}
function heavy_rings_step() {
    var R=variable_instance_exists(id,"heavy_rings") ? heavy_rings : undefined;
    if(is_struct(R) && heavy.stop<=0) { // the hit-stop holds them like the band
        R.t--;
        if(R.t<=0) {
            R.t=SAM_RING_EVERY;R.left--;fg_sfx("heavy_ring");
            heavy_fx_add({kind:"wave",x:x,y:y,dir:attack_direction,r0:24,r1:R.r,form:9,age:0,dur:SAM_RING_DUR,el:R.vel,ring:true,dmg:R.dmg,hit_el:R.el,hits:[]});
            if(R.left<=0)heavy_rings=undefined;
        }
    }
    // the fronts strike: their radius from the age of the picture (heavy_fx_step ages it)
    var L=global.heavy_fx,types=[ObjectMonster,ObjectBossMonster];
    for(var i=0;i<array_length(L);i++) {
        var f=L[i];if(f.kind!="wave" || !variable_struct_exists(f,"dmg") || f.age>=f.dur)continue; // at the radius it only decays; rings of scripts/hit_bands deal no damage
        var rr=lerp(f.r0,f.r1,heavy_ease(f.age/f.dur));
        for(var t=0;t<2;t++)for(var j=0;j<instance_number(types[t]);j++) {
            var e=instance_find(types[t],j);
            if(e.hp<=0 || array_contains(f.hits,e.id) || combat_body_distance(e,f.x,f.y-10)>rr)continue;
            array_push(f.hits,e.id);
            global.rx_hit={ah_k:9,ah_el:f.hit_el};apply_attack_damage(e,f.dmg,id);global.rx_hit=undefined;
            if(instance_exists(e) && !boss_is_actor(e) && !elite_is(e))e.hit_stun=max(e.hit_stun,.25);
        }
    }
}
/// Ease of the blow: fast out of the held pose, slower at the end (stab: the reach of the tip).
function heavy_ease(_p) {return 1-sqr(1-clamp(_p,0,1));}
/// Strikes every enemy the head of cut _s has passed by progress _p (from the place and direction where it started).
function heavy_sweep(_s,_p) {
    var e1=heavy_ease(_p),cx=_s.x,cy=_s.y-10,lo=min(_s.from,lerp(_s.from,_s.to,e1)),hi=max(_s.from,lerp(_s.from,_s.to,e1));
    // the blade cuts hostile shots in the swept part of its arc, a stab along its reach (bullet hell, 09.12.2026)
    if(_s.stab)bp_cut_arc(cx,cy,_s.dir,_s.span,_s.r*e1);else bp_cut_sector(cx,cy,_s.r,_s.dir+lo*_s.span,_s.dir+hi*_s.span);
    var types=[ObjectMonster,ObjectBossMonster];
    for(var t=0;t<2;t++)for(var j=0;j<instance_number(types[t]);j++) {
        var e=instance_find(types[t],j);
        if(e.hp<=0 || array_contains(_s.hits,e.id))continue;
        var d=combat_body_distance(e,cx,cy),rel=angle_difference(point_direction(cx,cy,e.x,e.y-10),_s.dir)/max(1,_s.span);
        if(_s.stab){if(d>_s.r*e1 || abs(rel)>1)continue;}
        else if(d>_s.r || rel<lo-.02 || rel>hi+.02)continue;
        array_push(_s.hits,e.id);heavy_strike(_s,e);
    }
}
function heavy_strike(_s,_e) {
    var H=heavy,first=!_s.contact,boss=boss_is_actor(_e);_s.contact=true;
    global.rx_hit={ah_k:H.counter ? max(3,3*ceil(H.k/3)) : H.k,ah_el:H.el}; // the counter sets marks off like a finisher
    apply_attack_damage(_e,_s.dmg,id);
    global.rx_hit=undefined;
    var stop=heavy_hit_table(H.k).stop+(H.counter ? 2 : 0);
    if(instance_exists(_e)) {
        // stagger in place: the enemy stops and shakes; bosses only shake (they keep their own rhythm)
        if(!boss && !elite_is(_e))_e.hit_stun=max(_e.hit_stun,H.counter ? .8 : heavy_hit_table(H.k).stagger); // elites never stagger (user 08.12.2026; until then half as long)
        _e.hitstop_t=stop/60;_e.hitstop_x=_e.x;_e.hitstop_y=_e.y;_e.hitstop_img=_e.image_index;_e.hitstop_amp=2;
        // cut direction at the enemy: the stab's direction, the tangent of an arc in its sense of sweep
        var cd=_s.stab ? _s.dir : point_direction(_s.x,_s.y-10,_e.x,_e.y-10)+(_s.to>_s.from ? 90 : -90);
        heavy_fx_add({kind:"hit",x:_e.x,y:_e.y,dir:cd,age:0,el:H.vel});
    }
    if(first) {
        H.stop=stop;fg_sfx("heavy_hit");
        if(_s.finisher){fg_sfx("heavy_ring");light_own(_s.x,_s.y-12,240,weapon_fx_color(H.el,1),.85,.3);}
        else light_own(_s.x+lengthdir_x(_s.r*.6,_s.dir),_s.y-12+lengthdir_y(_s.r*.6,_s.dir),130,weapon_fx_color(H.el,1),.45,.18);
        if(_s.finisher && heavy_hit_table(H.k).ground)heavy_fx_add({kind:"ground",x:_s.x,y:_s.y,age:0,el:H.vel});
        if(_s.finisher && !H.finished){H.finished=true;global.sword_combo_metrics.finishers++;spell_event_combo(id);} // the finish lands: charge, flawless charge, combo talents
    }
}

// ---------------------------------------------------------------- effects
/// Adds an effect to the game's list (or to _list: the talent preview keeps its own).
function heavy_fx_add(_f,_list=undefined) {
    if(is_undefined(_list)){if(!variable_global_exists("heavy_fx"))global.heavy_fx=[];_list=global.heavy_fx;}
    if(array_length(_list)>=96)array_delete(_list,0,1); // the other classes schedule rings and falls ahead (scripts/hit_bands)
    array_push(_list,_f);return _f;
}
/// Ages the game's effects by one 60 Hz step; _frozen: the hit-stop holds band, wave and impact marks.
function heavy_fx_step(_frozen) {
    if(!variable_global_exists("heavy_fx"))global.heavy_fx=[];
    heavy_fx_age(global.heavy_fx,1,_frozen,heavy_active(ObjectPlayer));
}
/// Ages the effects of _list by _n frames. _live: a hit is running (its rim stays until the blow).
function heavy_fx_age(_list,_n,_frozen,_live) {
    var seed=[];
    for(var i=array_length(_list)-1;i>=0;i--) {
        var f=_list[i];
        if(_frozen && (f.kind=="band" || f.kind=="hit" || f.kind=="wave"))continue;
        if(variable_struct_exists(f,"wait") && f.wait>0){f.wait-=_n;continue;} // scheduled for its moment (scripts/hit_bands)
        var a0=f.age;f.age+=_n;
        var life=f.kind=="band" ? f.dur+16 : (f.kind=="wave" ? f.dur+(variable_struct_exists(f,"ring") ? 16 : 0) :(f.kind=="hit" ? 16 : (f.kind=="glint" ? 14 : (f.kind=="ground" ? 24 : (f.kind=="frost" ? f.life : 400)))));
        if(f.kind=="rim" && (!_live || f.t>=f.t_end || (variable_struct_exists(f,"owner") && !instance_exists(f.owner))))life=0;
        if(f.kind=="band" && f.el==2 && a0<f.dur && f.age>=f.dur && !variable_struct_exists(f,"up"))array_push(seed,f); // ice: crystals stay on the path of the cut
        if(f.age>=life)array_delete(_list,i,1);
    }
    for(var i=0;i<array_length(seed);i++)heavy_frost_seed(seed[i],_list); // after the loop: adding may drop the oldest entry
}
/// Time picture 0..5 of a band (-1: gone): flash, full, hit during the sweep, then withdraw, decay, rest.
function heavy_band_row(_f) {
    var a=_f.age;
    if(a<_f.dur){var p=a/_f.dur;return p<.34 ? 0 : (p<.67 ? 1 : 2);}
    a-=_f.dur;return a<3 ? 2 : (a<7 ? 3 : (a<11 ? 4 : (a<16 ? 5 : -1)));
}
/// Draw pass (ObjectController Draw End): _near false the far layer before the world light, true core and near layer
/// and the element mantle after it. Impact marks and frost come from the ground pass (heavy_ground_draw), in the 2D level
/// also the far layer of bands and waves; the waves leave out the figures standing on them (heavy_mask_take).
function heavy_draw(_near) {
    if(!variable_global_exists("heavy_fx")){heavy_mask_end();return;}
    global.heavy_dim=foe_heavy_winding() ? .45 : 1; // an enemy winds up: its warning comes first (Kampf & Begegnungen 8)
    draw_set_alpha(global.heavy_dim);heavy_draw_list(global.heavy_fx,_near,true,!w3_on());draw_set_alpha(1);global.heavy_dim=1;
    if(_near)heavy_mask_end();
}
/// Part of the ground pass (ground_fx_draw): impact marks and frost under every figure; in the 2D level also the far
/// layer of bands, pressure waves and sword circles; while a wave runs, the alpha of the world layer is cleared, every
/// figure and plant drawn after it writes it back (heavy_mask_take).
function heavy_ground_draw() {
    if(!variable_global_exists("heavy_fx"))return;
    var L=global.heavy_fx;if(array_length(L)==0)return;
    var w3=w3_on(),wave=false;
    global.heavy_dim=foe_heavy_winding() ? .45 : 1;draw_set_alpha(global.heavy_dim);
    for(var i=0;i<array_length(L);i++) {
        var f=L[i];
        switch(f.kind) {
            case "ground":heavy_sheet_draw("ground",f,[0,1,2],f.x,f.y,min(5,floor(f.age/4)),false);break;
            case "frost":heavy_frost_draw(f);break;
            case "band":if(!w3 && !variable_struct_exists(f,"up"))heavy_band_draw(f,0);break;
            case "wave":if(!w3)heavy_band_draw(f,0);wave=true;break;
        }
    }
    draw_set_alpha(1);global.heavy_dim=1;
    if(!w3 && wave && shader_is_compiled(sh_heavy_band)){heavy_mask_alpha(0);global.heavy_mask=1;}
}
/// ObjectController Draw End, first: copies the alpha of the world layer, 1 where a figure or plant stands (2D level,
/// after the ground pass cleared it) or the coverage of the pixel layer (3D level: figures, their shadows, mist), for
/// sh_heavy_band. Only while a wave or band of the hero runs.
function heavy_mask_take() {
    global.heavy_mask_tex=-1;
    if(!variable_global_exists("heavy_fx") || !surface_exists(application_surface) || !shader_is_compiled(sh_heavy_band))return;
    if(!w3_on() && (!variable_global_exists("heavy_mask") || global.heavy_mask!=1))return;
    var any=false;for(var i=0;i<array_length(global.heavy_fx);i++){var k=global.heavy_fx[i].kind;if(k=="wave" || k=="band"){any=true;break;}}
    if(!any)return;
    var w=surface_get_width(application_surface),h=surface_get_height(application_surface);fx_init();var s=fx_surface("heavy_mask",w,h);if(!surface_exists(s))return;
    var mv=matrix_get(matrix_view),mp=matrix_get(matrix_projection),mw=matrix_get(matrix_world);matrix_set(matrix_world,matrix_build_identity());
    gpu_set_blendenable(false);surface_set_target(s);draw_surface(application_surface,0,0);surface_reset_target();gpu_set_blendenable(true);
    matrix_set(matrix_view,mv);matrix_set(matrix_projection,mp);matrix_set(matrix_world,mw);
    global.heavy_mask_tex=s;
}
/// After the luminous layers: the copy is dropped, the 2D world layer is opaque again (the post chain expects it).
function heavy_mask_end() {
    global.heavy_mask_tex=-1;
    if(!variable_global_exists("heavy_mask") || global.heavy_mask!=1)return;
    heavy_mask_alpha(1);global.heavy_mask=0;
}
/// Writes only the alpha of the world layer in view (2D level).
function heavy_mask_alpha(_a) {
    var r=combat_view_rect();
    gpu_set_blendenable(false);gpu_set_colorwriteenable(false,false,false,true);draw_set_alpha(_a);
    draw_rectangle(r.left-4,r.top-4,r.right+4,r.bottom+4,false);
    draw_set_alpha(1);gpu_set_colorwriteenable(true,true,true,true);gpu_set_blendenable(true);
}
function heavy_dim() {return variable_global_exists("heavy_dim") ? global.heavy_dim : 1;}
/// _skip_ground: the impact marks and frost came from the ground pass (heavy_ground_draw); _skip_far: there also the far
/// layer of bands and waves (2D level).
function heavy_draw_list(_list,_near,_skip_ground=false,_skip_far=false) {
    if(array_length(_list)==0)return;
    var L=_near ? [1,2] : [0];
    for(var i=0;i<array_length(_list);i++) {
        var f=_list[i];
        switch(f.kind) {
            case "band":if(_near || !_skip_far || variable_struct_exists(f,"up"))for(var l=0;l<array_length(L);l++)heavy_band_draw(f,L[l]);if(_near)heavy_mantle_draw(f);break;
            case "wave":if(_near || !_skip_far)for(var l=0;l<array_length(L);l++)heavy_band_draw(f,L[l]);break;
            case "rim":for(var l=0;l<array_length(L);l++)heavy_band_draw(f,L[l]);break;
            case "hit":heavy_sheet_draw("hit",f,L,f.x,f.y-12,heavy_dir_row(f.dir)*6+min(5,2+floor(f.age/4)),true);break;
            case "glint":{var tp=heavy_glint_pos(f);heavy_sheet_draw("glint",f,L,tp[0],tp[1],min(3,floor(f.age/3.5)),true,tp[2]);break;}
            case "ground":if(!_skip_ground)heavy_sheet_draw("ground",f,L,f.x,f.y,min(5,floor(f.age/4)),false);break;
            case "frost":if(_near && !_skip_ground)heavy_frost_draw(f);break;
        }
    }
}
/// Side of an effect's colours: 0 own, 1 enemy (the heavy strike of the enemies, scripts/foe_heavy).
function heavy_side(_f) {return variable_struct_exists(_f,"side") ? _f.side : 0;}
/// Row of the impact sheet for a cut direction (rows: down, down-left, left, up-left, up, up-right, right, down-right).
function heavy_dir_row(_a) {return round((((270-_a) mod 360)+360) mod 360/45) mod 8;}
/// Where the blade flashes: its tip in the held pose (heavy_tips, mirrored for the right side), else before the body.
function heavy_glint_pos(_f) {
    var dn=player_visual_direction(_f.dir),d=player_drawn_direction(dn),idx=["down","down_left","left","up_left","up"],di=0;
    for(var i=0;i<5;i++)if(idx[i]==d.dir)di=i;
    var tp=_f.k>0 ? heavy_tip(_f.k,di) : undefined;
    if(variable_struct_exists(_f,"top"))return [_f.x+lengthdir_x(8,_f.dir),_f.y-_f.top,_f.y]; // an enemy's raised weapon, the hero's ping
    if(is_undefined(tp))return [_f.x+lengthdir_x(14,_f.dir),_f.y-24,_f.y];
    return [_f.x+tp[0]*d.mirror,_f.y+tp[1],_f.y];
}
/// One of the single pictures (impact, glint, ground) in its three layers, recoloured through the ramp of the element.
/// _up: stands upright at its foot _fy (3D level); else it lies on the floor.
function heavy_sheet_draw(_name,_f,_layers,_x,_y,_frame,_up,_fy=undefined) {
    var keys=["f","k","n"],on=style_ramp_begin(max(0,_f.el),heavy_side(_f),true),w3=global.w3_fx;
    if(w3){if(_up)w3_up(_x,is_undefined(_fy) ? _f.y : _fy);else w3_ground(_x,_y);}
    for(var l=0;l<array_length(_layers);l++) {
        var spr=asset_get_index("spr_heavy_"+_name+"_"+keys[_layers[l]]);
        if(sprite_exists(spr))draw_sprite(spr,clamp(_frame,0,sprite_get_number(spr)-1),px_snap(_x),px_snap(_y));
    }
    if(w3)w3_ground();
    style_ramp_end(on);
}

// ---------------------------------------------------------------- the band (sh_heavy_band)
/// Sets the plane of a band: in the 3D level the floor under (_x,_y) lifted by _h (up = -z) and returns 0; in the 2D
/// level nothing and returns the screen lift (_h px up).
function heavy_plane(_x,_y,_h) {
    if(!global.w3_draw)return _h;
    // z of the vertices is the layer depth: flattened (g[10] 0) like w3_ground, else the band lies far under the floor
    var g=array_create(16,0);g[0]=1;g[5]=1;g[15]=1;g[14]=w3_floor_z(_x,_y)-.6-(_h>0 ? HEAVY_H3 : 0);
    w3_camera_set();matrix_set(matrix_world,g);return 0;
}
/// Uniforms of sh_heavy_band (also for the trails of scripts/hit_bands).
function heavy_band_u() {
    static U=undefined;var sh=sh_heavy_band;
    if(is_undefined(U))U={geo:shader_get_uniform(sh,"u_geo"),ang:shader_get_uniform(sh,"u_ang"),sel:shader_get_uniform(sh,"u_sel"),uv:shader_get_uniform(sh,"u_uv"),
        uvz:shader_get_uniform(sh,"u_uvz"),world:shader_get_uniform(sh,"u_world"),trim:shader_get_uniform(sh,"u_trim"),decay:shader_get_sampler_index(sh,"u_decay"),
        core:shader_get_uniform(sh,"u_core"),light:shader_get_uniform(sh,"u_light"),body:shader_get_uniform(sh,"u_body"),shadow:shader_get_uniform(sh,"u_shadow"),
        mask:shader_get_sampler_index(sh,"u_mask"),maskp:shader_get_uniform(sh,"u_maskp")};
    return U;
}
/// One layer of a band, wave or rim. The bands of the other classes (scripts/hit_bands) carry their width (w, cpp), may
/// wait for their moment and may stand upright (up).
function heavy_band_draw(_f,_layer) {
    var sh=sh_heavy_band;if(!shader_is_compiled(sh) || !sprite_exists(spr_heavy_band))return;
    if(variable_struct_exists(_f,"wait") && _f.wait>0)return;
    var U=heavy_band_u(),win=variable_struct_exists(_f,"w") ? _f.w+1 : 34;
    var cx=round(_f.x),cy=round(_f.y),h=variable_struct_exists(_f,"h") ? _f.h : HEAVY_H,row=0,mode=0,R=0,head=0,ext=0,sgn=1,form=0,tex=sprite_get_texture(spr_heavy_band,0),uv=sprite_get_uvs(spr_heavy_band,0),trim=[0,0,64,360];
    var a0=0,a1=0,r0=0,r1=0,stab_len=0;
    switch(_f.kind) {
        case "band":
            row=heavy_band_row(_f);if(row<0)return;form=_f.form;
            var p=heavy_ease(_f.age/_f.dur);
            if(variable_struct_exists(_f,"up")) { // upright (scripts/hit_bands): from the origin _f.z0 over its foot point up or down
                var L=max(1,_f.r*p),e=_f.dir,oy=cy-_f.z0,wd=ceil(_f.w*.5)+1,on=w3_fx_up(cx,cy);
                heavy_band_set(sh,U,_f,cx,oy,row,form,_layer,1,L,e,0,1,min(L,_f.tail),tex,uv,trim);
                draw_primitive_begin_texture(pr_trianglestrip,tex);
                var px=lengthdir_x(1,e+90),py=lengthdir_y(1,e+90),ex=lengthdir_x(1,e),ey=lengthdir_y(1,e),pts=[[-2,-wd],[-2,wd],[L+2,-wd],[L+2,wd]];
                for(var i=0;i<4;i++){var gx=ex*pts[i][0]+px*pts[i][1],gy=ey*pts[i][0]+py*pts[i][1];draw_vertex_texture(cx+gx,oy+gy,gx,gy);}
                draw_primitive_end();shader_reset();
                if(_layer==2 && _f.head=="arrow" && _f.age<_f.dur)vfx_arrow_shot(cx+ex*L,oy+ey*L,16,e,1); // the arrow it carries
                w3_fx_end(on);
                return;
            }
            if(_f.stab){mode=1;R=_f.r*p;stab_len=R;head=_f.dir;}
            else {R=_f.r;sgn=_f.to>_f.from ? 1 : -1;head=_f.dir+_f.span*lerp(_f.from,_f.to,p);ext=abs(_f.to-_f.from)*_f.span*p;a0=head-sgn*(ext+1);a1=head+sgn;}
            break;
        case "wave": { // the pressure wave of hits 6 and 9 runs out on the ground: two halves from the front to the back
            var p=clamp(_f.age/_f.dur,0,1);row=min(5,floor(p*6));form=_f.form;h=0;R=lerp(_f.r0,_f.r1,heavy_ease(p));head=_f.dir;ext=179.5;
            if(variable_struct_exists(_f,"ring")) { // a sword circle (visual-qa 09.12.2026): the full head of the wave all
                // around her, one piece without seams (a huge tail keeps the length profile at its head), full while its
                // front strikes, decaying only at the radius; before, its back faded and it crumbled into a dotted ring
                // like the warning of an enemy. Nothing of it closer to her than SAM_RING_CLEAR: it lies on the floor but
                // is drawn over the figures, and its back would cross her body
                row=_f.age<_f.dur ? 1 : heavy_band_row(_f);win=min(win,R-(variable_struct_exists(_f,"clear") ? _f.clear : SAM_RING_CLEAR));if(row<0 || win<=0)return;
                heavy_band_mesh(sh,U,_f,cx,cy,0,row,form,_layer,0,R,head,5760,1,head-180,head+180,tex,uv,trim,0,win);
                return;
            }
            heavy_band_mesh(sh,U,_f,cx,cy,0,row,form,_layer,0,R,head,ext,-1,head-.5,head+180,tex,uv,trim,0,win);
            heavy_band_mesh(sh,U,_f,cx,cy,0,row,form,_layer,0,R,head,ext,1,head-180,head+.5,tex,uv,trim,0,win);
            return;
        }
        case "rim": { // an enemy's reach on the ground during its wind-up (rim of Codex; scripts/foe_heavy)
            var q=clamp(_f.t/max(1,_f.t_end),0,1),foe=heavy_side(_f)==1;if(q<(foe ? .06 : .25))return;
            var spr=asset_get_index("spr_heavy_rim_"+string_char_at("fkn",_layer+1));if(!sprite_exists(spr))return;
            var fr=floor(_f.age/7) mod sprite_get_number(spr);tex=sprite_get_texture(spr,fr);uv=sprite_get_uvs(spr,fr);
            trim=[uv[4],uv[5],32*uv[6],8*uv[7]];R=_f.r+4;
            var sp=_f.stab ? max(_f.span,10) : _f.span;
            draw_set_alpha(foe ? .75+.25*q : .35+.65*(q-.25)/.75); // an enemy's warning is clear from the first moment
            heavy_band_mesh(sh,U,_f,cx,cy,0,0,0,_layer,2,R,_f.dir+sp,2*sp,1,_f.dir-sp-1,_f.dir+sp+1,tex,uv,trim,_f.age*.5,5,8);
            draw_set_alpha(1);return;
        }
    }
    if(mode==1) {
        var lift=heavy_plane(cx,cy,h),e=_f.dir,len=R+2,wd=variable_struct_exists(_f,"w") ? ceil(_f.w*.5)+1 : 33;
        heavy_band_set(sh,U,_f,cx,cy-lift,row,form,_layer,mode,R,head,0,1,stab_len,tex,uv,trim);
        draw_primitive_begin_texture(pr_trianglestrip,tex);
        var px=lengthdir_x(1,e+90),py=lengthdir_y(1,e+90),ex=lengthdir_x(1,e),ey=lengthdir_y(1,e);
        var pts=[[-2,-wd],[-2,wd],[len,-wd],[len,wd]];
        for(var i=0;i<4;i++){var gx=ex*pts[i][0]+px*pts[i][1],gy=ey*pts[i][0]+py*pts[i][1];draw_vertex_texture(cx+gx,cy-lift+gy,gx,gy);}
        draw_primitive_end();shader_reset();
        if(global.w3_draw)w3_ground();
        return;
    }
    heavy_band_mesh(sh,U,_f,cx,cy,h,row,form,_layer,mode,R,head,ext,sgn,min(a0,a1),max(a0,a1),tex,uv,trim,0,win);
}
function heavy_band_set(_sh,_U,_f,_cx,_cy,_row,_form,_layer,_mode,_R,_head,_ext,_sgn,_len,_tex,_uv,_trim) {
    shader_set(_sh);draw_set_color(c_white); // the vertices carry the draw colour: white, the ramp colours the band
    shader_set_uniform_f(_U.geo,_R,_mode,_len,variable_struct_exists(_f,"cpp") ? _f.cpp : 0); // narrow bands of scripts/hit_bands
    shader_set_uniform_f(_U.ang,degtorad(_head),degtorad(_ext),_sgn,degtorad(_f.dir));
    static decay=[0,0,0,49,113,189]; // decay level of the time pictures (3-5 eat the band away)
    shader_set_uniform_f(_U.sel,_row,_form,_layer,decay[clamp(_row,0,5)]/255);
    shader_set_uniform_f(_U.uv,_uv[0],_uv[1],_uv[2],_uv[3]);
    shader_set_uniform_f(_U.trim,_trim[0],_trim[1],_trim[2],_trim[3]);
    var zv=sprite_get_uvs(spr_heavy_decay,0);shader_set_uniform_f(_U.uvz,zv[0],zv[1],zv[2],zv[3]);
    shader_set_uniform_f(_U.world,_cx,_cy);
    texture_set_stage(_U.decay,sprite_get_texture(spr_heavy_decay,0));gpu_set_tex_filter_ext(_U.decay,false);
    var r=style_ramp(max(0,_f.el),heavy_side(_f)),u=[_U.core,_U.light,_U.body,_U.shadow];
    for(var i=0;i<4;i++)shader_set_uniform_f(u[i],color_get_red(r[i])/255,color_get_green(r[i])/255,color_get_blue(r[i])/255);
    // what stands on the floor hides the waves and the dark trail of the bands (heavy_mask_take); the bright edge and the
    // sparks of a band stay over the bodies it cuts. Coverage over .75: a figure, not its shadow (3D .68)
    var mk=(_f.kind=="wave" || (_f.kind=="band" && _layer==0 && !variable_struct_exists(_f,"up"))) && heavy_side(_f)==0 && variable_global_exists("heavy_mask_tex") && surface_exists(global.heavy_mask_tex);
    if(mk){var ms=global.heavy_mask_tex;texture_set_stage(_U.mask,surface_get_texture(ms));gpu_set_tex_filter_ext(_U.mask,false);shader_set_uniform_f(_U.maskp,1,1/surface_get_width(ms),1/surface_get_height(ms));}
    else shader_set_uniform_f(_U.maskp,0,0,0);
}
/// Ring sector between the angles _a0 and _a1 (degrees) around (_cx,_cy) from _R-_win to _R+_wout (the band: the 32
/// columns of the profile inside the outer edge). _len: tail length (stab) or scroll of the rim tile.
function heavy_band_mesh(_sh,_U,_f,_cx,_cy,_h,_row,_form,_layer,_mode,_R,_head,_ext,_sgn,_a0,_a1,_tex,_uv,_trim,_len=0,_win=34,_wout=2) {
    var lift=heavy_plane(_cx,_cy,_h),ri=max(0,_R-_win),ro=_R+_wout,n=max(2,ceil((_a1-_a0)/4));
    heavy_band_set(_sh,_U,_f,_cx,_cy-lift,_row,_form,_layer,_mode,_R,_head,_ext,_sgn,_len,_tex,_uv,_trim);
    draw_primitive_begin_texture(pr_trianglestrip,_tex);
    for(var i=0;i<=n;i++) {
        var a=lerp(_a0,_a1,i/n),ix=lengthdir_x(ri,a),iy=lengthdir_y(ri,a),ox=lengthdir_x(ro,a),oy=lengthdir_y(ro,a);
        draw_vertex_texture(_cx+ix,_cy-lift+iy,ix,iy);draw_vertex_texture(_cx+ox,_cy-lift+oy,ox,oy);
    }
    draw_primitive_end();shader_reset();
    if(global.w3_draw)w3_ground();
}

// ---------------------------------------------------------------- element mantle (07.12.2026, agent; user: "eine
// Ummantelung mit Feuer ... oder mit Blitz", no other sprites per element). Pixel clusters in the ramp of the element
// along the outer edge of the band, while the band is full; drawn upright at their place (3D: w3_up).
/// Points along the outer edge of a band that the head has passed (every _step px): [x, y] on the floor.
function heavy_edge_points(_f,_step) {
    var out=[],p=heavy_ease(_f.age/_f.dur);
    if(_f.stab){var L=_f.r*p;for(var d=8;d<=L;d+=_step)array_push(out,[_f.x+lengthdir_x(d,_f.dir),_f.y+lengthdir_y(d,_f.dir)]);return out;}
    var a0=_f.dir+_f.span*_f.from,a1=_f.dir+_f.span*lerp(_f.from,_f.to,p),n=floor(abs(a1-a0)*pi/180*_f.r/_step);
    for(var i=0;i<=n;i++){var a=lerp(a1,a0,i/max(1,n));array_push(out,[_f.x+lengthdir_x(_f.r-2,a),_f.y+lengthdir_y(_f.r-2,a)]);}
    return out;
}
function heavy_hash(_a,_b) {return ((_a*73856093) ^ (_b*19349663)) & 1023;}
function heavy_mantle_draw(_f) {
    var row=heavy_band_row(_f);if(_f.el<1 || _f.el>3 || row<1 || row>4 || variable_struct_exists(_f,"up"))return;
    var r=style_ramp(_f.el,0),pts=heavy_edge_points(_f,_f.el==3 ? 10 : 6),w3=global.w3_fx,fr=floor(_f.age/2),fade=row>=4 ? .55 : 1;
    if(_f.el==3) { // lightning: a jagged arc jumps along the edge, new every two frames, sparks at the head
        draw_set_alpha(heavy_dim()*fade);
        for(var i=0;i<array_length(pts)-1;i++) {
            if(heavy_hash(i+_f.seed,fr) mod 3==0)continue;
            var a=pts[i],b=pts[i+1],j1=(heavy_hash(i,fr) mod 7)-3,j2=(heavy_hash(i+1,fr) mod 7)-3;
            if(w3)w3_up(a[0],a[1]);var lift=w3 ? HEAVY_H3 : HEAVY_H;
            draw_set_color(i==0 ? r[0] : r[1]);
            draw_line(round(a[0]),round(a[1]-lift+j1),round(b[0]),round(b[1]-lift+j2));
        }
        if(array_length(pts)>0){var hp=pts[0];if(w3)w3_up(hp[0],hp[1]);var lift=w3 ? HEAVY_H3 : HEAVY_H;draw_set_color(r[0]);for(var s=0;s<3;s++){var sx=(heavy_hash(s,fr) mod 9)-4,sy=(heavy_hash(s+7,fr) mod 9)-4;draw_point(round(hp[0])+sx,round(hp[1]-lift)+sy);}}
    } else if(_f.el==1) { // fire: tongues lick up from the edge, flickering
        for(var i=0;i<array_length(pts);i++) {
            var a=pts[i],hgt=2+heavy_hash(i+_f.seed,fr) mod 5;
            if(w3)w3_up(a[0],a[1]);var lift=w3 ? HEAVY_H3 : HEAVY_H,x0=round(a[0]),y0=round(a[1]-lift);
            for(var yy=0;yy<hgt;yy++){var k=yy/hgt;draw_set_alpha(heavy_dim()*fade*(1-k*.5));draw_set_color(k<.34 ? r[1] : (k<.67 ? r[2] : r[3]));draw_point(x0+((heavy_hash(i,yy+fr) mod 3==0) ? 1 : 0),y0-yy);}
            if(heavy_hash(i,fr+3) mod 4==0){draw_set_color(r[0]);draw_point(x0,y0-hgt-1-(fr mod 3));}
        }
    } else { // ice: rime glitters on the edge; the crystals themselves stay after the band (heavy_frost_seed)
        for(var i=0;i<array_length(pts);i++) if(heavy_hash(i+_f.seed,fr) mod 3==0) {
            var a=pts[i];if(w3)w3_up(a[0],a[1]);var lift=w3 ? HEAVY_H3 : HEAVY_H;
            draw_set_alpha(heavy_dim()*fade);draw_set_color(r[0]);draw_point(round(a[0]),round(a[1]-lift-1));
        }
    }
    if(w3)w3_ground();
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Ice: small crystals stay on the path of the cut for half a second and then fall apart.
function heavy_frost_seed(_f,_list) {
    var pts=heavy_edge_points(_f,11);
    for(var i=0;i<min(24,array_length(pts));i++)heavy_fx_add({kind:"frost",x:pts[i][0],y:pts[i][1],age:0,life:30+heavy_hash(i,_f.seed) mod 12,size:1+heavy_hash(i+3,_f.seed) mod 2,el:2},_list);
}
function heavy_frost_draw(_f) {
    var r=style_ramp(2,0),w3=global.w3_fx,k=_f.age/_f.life,lift=w3 ? HEAVY_H3 : HEAVY_H,fall=k>.7 ? round((k-.7)*10) : 0;
    if(w3)w3_up(_f.x,_f.y);
    var x0=round(_f.x),y0=round(_f.y-lift)+fall;
    draw_set_alpha(heavy_dim()*(k>.7 ? 1-(k-.7)/.3 : 1));
    if(k<=.7){draw_set_color(r[1]);for(var d=-_f.size;d<=_f.size;d++){draw_point(x0+d,y0);draw_point(x0,y0+d);}draw_set_color(r[0]);draw_point(x0,y0);}
    else {draw_set_color(r[1]);draw_point(x0-1-fall,y0);draw_point(x0+1+fall,y0+1);}
    if(w3)w3_ground();
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Frame of the heavy hit's pose sheet (8 poses) at the hit's clock (player_attack_frame).
function heavy_pose_frame() {return heavy_pose_at(heavy.starts,heavy.clock);}
function heavy_pose_at(_starts,_clock) {for(var i=7;i>=0;i--)if(_clock>=_starts[i])return i;return 0;}
/// Pose starts of heavy hit _k without attack speed (the talent preview).
function heavy_pose_starts(_k) {var fr=heavy_hit_table(_k).frames,st=[],acc=0;for(var i=0;i<8;i++){array_push(st,acc);acc+=fr[i];}array_push(st,acc);return st;}
