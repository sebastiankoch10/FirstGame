/// Attacks and arena of the hydra (Boss-Design E4, part 2, 07.12.2026). The fight closes the hall: once the hero stands
/// in the half circle in front of the pool, deep water rises round it (the flood, scripts/hydra_fx), its touch hurts and
/// holds the hero. Eight mechanics after the patterns of FF14 and the weight of PoE2; every one is a body in the world
/// (hydra_fx) and announces itself through the heads, the water and the element, never through a marking on the floor
/// (Boss-Design B2/B3). Hits run as bv2 hazards on the boss's clock (kinds "hydra_*": no look of their own in
/// hazard_looks, no particles), the heavy bite checks its line itself (perfect dodge and counter like the heavy strike of
/// the enemies, scripts/foe_heavy). Part 3 (08.12.2026): the written fight (hydra_timeline, run by scripts/dragon_ultimate
/// like the dragon's): phases at 70 and 35 %, a head falls and two grow, combinations, the storm flood (dived, out of
/// reach), the shrinking arena and the enrage; the hall closes at the first hit, a hero outside the arena does no damage.
/// All times, sizes and damages are first values of the agent (damage after the dragon's measure), not played by a person.

/// The abilities in the catalog (boss_v2_catalog) and the test mode: damage before the boss scaling.
function hydra_abilities() {
    static A=[
        {id:1,key:"row",name:"Kopfreihe",mechanic:"row",warning:1.8,active:.22,damage:38,radius:78,implemented:true},         // like the dragon's meteor
        {id:2,key:"wave",name:"Ringwelle",mechanic:"wave",warning:1.9,active:1.15,damage:42,radius:115,implemented:true},    // like his slam ring
        {id:3,key:"geyser",name:"Geysir",mechanic:"geyser",warning:2.0,active:.45,damage:42,radius:150,implemented:true},
        {id:4,key:"cross",name:"Kreuzatem",mechanic:"cross",warning:1.7,active:.8,damage:36,radius:70,implemented:true},      // like his beam
        {id:5,key:"checker",name:"Schachbrett der Tiefe",mechanic:"checker",warning:1.7,active:.3,damage:38,radius:120,implemented:true},
        {id:6,key:"bite",name:"Schwerer Biss",mechanic:"bite",warning:1.45,active:.12,damage:64,radius:46,implemented:true},  // like his stomp
        {id:7,key:"mist",name:"Nebel der Dunkelheit",mechanic:"mist",warning:1.3,active:1.6,damage:14,radius:45,implemented:true}, // like his wind, per tick
        {id:8,key:"flood",name:"Steigende Flut",mechanic:"flood",warning:1.4,active:4.1,damage:14,radius:120,implemented:true}];   // per touch of the water
    return A;
}
function hydra_damage(_b,_key) {var A=hydra_abilities();for(var i=0;i<array_length(A);i++)if(A[i].key==_key)return A[i].damage*_b.v2_scaling.damage;return 0;}

/// Arena state (hydra_init): the half circle south of the pool and the flood round it; events and bodies of the attacks.
function hydra_arena_init(_H) {
    var c=hydra_config();
    // base: radius of the arena now (shrinks in the last phase: shrink); keys: how far the rising flood presses in
    _H.arena={cx:_H.bx,cy:_H.by+c.arena_dy,r:c.arena_r,base:c.arena_r,base0:c.arena_r,on:false,rise:0,surge:0,keys:[],skeys:[],next_hit:0,shrink:undefined,drown:false};
    _H.atk=undefined;_H.fx=[];_H.ev=[];_H.perfect_n=0;_H.dive=0;
}
/// Middle of the arena (a little south of the centroid of the half circle): where geyser, cross and checkerboard meet.
function hydra_mid(_H) {var A=_H.arena;return [A.cx,A.cy+A.base*.45];}
function hydra_alive(_H) {var o=[];for(var i=0;i<array_length(_H.necks);i++)if(_H.necks[i].alive)array_push(o,i);return o;}
function hydra_pick_el(_H,_el) {var al=hydra_alive(_H);for(var i=0;i<array_length(al);i++)if(_H.necks[al[i]].elk==_el)return al[i];return al[0];}
function hydra_pick_free(_H,_x,_y,_not) {var al=hydra_alive(_H),best=-1;for(var i=0;i<array_length(al);i++)if(!array_contains(_not,al[i]) && (best<0 || point_distance(_H.necks[al[i]].rx,_H.necks[al[i]].ry,_x,_y)<point_distance(_H.necks[best].rx,_H.necks[best].ry,_x,_y)))best=al[i];return best;}
function hydra_pick_near(_H,_x,_y) {var al=hydra_alive(_H),best=al[0];for(var i=1;i<array_length(al);i++)if(point_distance(_H.necks[al[i]].rx,_H.necks[al[i]].ry,_x,_y)<point_distance(_H.necks[best].rx,_H.necks[best].ry,_x,_y))best=al[i];return best;}
/// Value of [time, value] keys at time _t (linear between them), _def outside.
function hydra_keys_at(_K,_t,_def) {
    var n=array_length(_K);if(n==0 || _t<_K[0][0] || _t>_K[n-1][0])return _def;
    for(var i=0;i<n-1;i++)if(_t<=_K[i+1][0])return lerp(_K[i][1],_K[i+1][1],clamp((_t-_K[i][0])/max(.001,_K[i+1][0]-_K[i][0]),0,1));
    return _K[n-1][1];
}
/// Distance of a point to a segment.
function hydra_seg_dist(_px,_py,_ax,_ay,_bx,_by) {
    var dx=_bx-_ax,dy=_by-_ay,l=dx*dx+dy*dy,t=l>0 ? clamp(((_px-_ax)*dx+(_py-_ay)*dy)/l,0,1) : 0;
    return point_distance(_px,_py,_ax+dx*t,_ay+dy*t);
}

/// hydra_step: the flood rises once the hero is in the half circle and drains at the death; its radius follows the keys
/// of the rising flood; the water holds the hero (a step into it at most) and its touch hurts.
function hydra_arena_step(_b,_dt) {
    var H=_b.hyd,A=H.arena,c=hydra_config(),t=H.clock,pl=instance_exists(ObjectPlayer) ? ObjectPlayer.id : noone,dying=_b.v2_dying;
    if(!A.on && !dying && instance_exists(pl) && pl.y>=A.cy && point_distance(A.cx,A.cy,pl.x,pl.y)<=A.base){A.on=true;fg_sfx("hydra_flood");}
    if(dying)A.on=false;
    A.rise=clamp(A.rise+(A.on ? _dt/2.2 : -_dt/2),0,1);
    if(is_struct(A.shrink))A.base=lerp(A.shrink.r0,A.shrink.r1,clamp((t-A.shrink.t0)/max(.01,A.shrink.dur),0,1)); // last phase, enrage
    A.r=max(0,A.base-hydra_keys_at(A.keys,t,0));A.surge=hydra_keys_at(A.skeys,t,0);
    if(array_length(A.keys)>0 && t>A.keys[array_length(A.keys)-1][0])A.keys=[];
    if(array_length(A.skeys)>0 && t>A.skeys[array_length(A.skeys)-1][0])A.skeys=[];
    if(!A.on || !instance_exists(pl) || pl.hp<=0)return;
    var L=w3_on() ? w3_level().arena : [0,0,room_width,room_height];
    if(pl.x<L[0] || pl.y<L[1] || pl.x>L[2] || pl.y>L[3])return; // outside the hall the flood does not reach (hydra_shielded: no damage from there)
    var dx=pl.x-A.cx,dy=pl.y-A.cy,d=point_distance(0,0,dx,dy),lim=A.r+c.wade;
    // a hero far out in the hall (the first hit closed it from outside, hydra_shielded): the current carries him in
    if(d>lim+30 || dy<-c.wade-30) {
        var a=point_direction(pl.x,pl.y,A.cx,A.cy+min(A.r*.5,60)),sp=min(520*_dt,max(2,d-lim));
        pl.x+=lengthdir_x(sp,a);pl.y+=lengthdir_y(sp,a);pl.xprevious=pl.x;pl.yprevious=pl.y;
    } else if(A.rise>=.6) {
        if(dy<-c.wade){dy=-c.wade;pl.y=A.cy+dy;}
        d=point_distance(0,0,dx,dy);
        if(d>lim){pl.x=A.cx+dx/d*lim;pl.y=A.cy+dy/d*lim;d=lim;}
    }
    if(A.rise>=.6 && (dy<-4 || d>A.r+4) && t>=A.next_hit) {
        A.next_hit=t+c.contact_tick;
        // the enrage drowns the arena: a touch then costs a third of the life, like the closing wall of the dragon (dult)
        var dmg=A.drown ? max(4,pl.max_hp*.34) : hydra_damage(_b,"flood");
        if(player_receive_damage(pl,dmg,"all",0,"Hydra"))hydra_fx_splash(_b,pl.x,pl.y,8,120,5);
    }
}
/// The arena shrinks to _to over _dur seconds (the last phase); from its radius now.
function hydra_arena_shrink(_b,_to,_dur) {var H=_b.hyd,A=H.arena;A.shrink={t0:H.clock,r0:A.base,r1:_to,dur:_dur};}
/// Enrage (dult_step, the last phase after DULT_ENRAGE seconds): the flood fills the arena in 9 s, each touch a third.
function hydra_enrage(_b) {
    var H=_b.hyd,A=H.arena;dult_say("Ertrinkender Saal",true);fg_sfx("hydra_roar");fg_sfx("hydra_flood");
    A.shrink={t0:H.clock,r0:A.base,r1:0,dur:9};A.drown=true;A.keys=[];
}
/// The enrage clock of the last phase runs from the shrinking arena on (after the storm flood).
function hydra_enrage_clock_on(_b) {return _b.boss_phase>=3 && is_struct(_b.hyd.arena.shrink) && !_b.hyd.arena.drown;}
/// The arena is closed and the flood stands: the hydra attacks.
function hydra_ready(_b) {return _b.hyd.arena.on && _b.hyd.arena.rise>=.9;}
/// apply_attack_damage (through dult_untargetable): a hero outside the arena does no damage to the hydra; the first hit,
/// from wherever, closes the hall (the flood rises and carries the hero in, hydra_arena_step).
function hydra_shielded(_b) {
    if(!variable_instance_exists(_b,"hyd") || _b.v2_dying || !instance_exists(ObjectPlayer))return false;
    var A=_b.hyd.arena,pl=ObjectPlayer,c=hydra_config();
    if(!A.on){A.on=true;fg_sfx("hydra_flood");}
    return point_distance(A.cx,A.cy,pl.x,pl.y)>A.r+c.wade+12 || pl.y<A.cy-c.wade-12;
}
/// Heads that live after this step of the fight (hydra_timeline "heads"): the others fall (the neck goes limp and sinks),
/// the missing ones grow out of the water once the fallen have sunk.
function hydra_heads(_b,_keep) {
    var H=_b.hyd,fell=false;
    for(var i=0;i<array_length(H.necks);i++){var k=H.necks[i];
        if(k.alive && !array_contains(_keep,i) && k.fall<0){k.fall=H.clock;k.fall_at=[k.hx,k.hy,k.yaw];k.act=undefined;fell=true;} // fall_at: where it begins to sink (hydra_step)
        else if(k.alive && array_contains(_keep,i) && k.fall>=0)k.fall=-1;}
    for(var i=0;i<array_length(H.necks);i++){var k=H.necks[i];
        if(!k.alive && array_contains(_keep,i)){k.alive=true;k.fall=-1;k.act=undefined;k.hx=k.rx;k.hy=k.ry+30;k.hh=-90;k.vx=0;k.vy=0;k.vh=0;k.wet=true;k.grow=H.clock+(fell ? 1.6 : .2);
            hydra_ev(H,k.grow,"sfx",{s:"hydra_rise"});}}
    if(fell)fg_sfx("hydra_roar");
}
/// After a lost life the fight starts over (run_lives): three heads, the full arena, nothing scheduled.
function hydra_reset(_b) {
    var H=_b.hyd,A=H.arena,c=hydra_config();hydra_attack_clear(_b);H.fx=[];H.dive=0;
    A.shrink=undefined;A.base=A.base0;A.r=A.base;A.drown=false;
    for(var i=0;i<array_length(H.necks);i++){var k=H.necks[i];k.fall=-1;k.grow=-1;
        if(i<c.heads && !k.alive){k.alive=true;k.hh=-90;k.hx=k.rx;k.hy=k.ry+30;k.vx=0;k.vy=0;k.vh=0;k.wet=true;}
        else if(i>=c.heads)k.alive=false;}
}

/// boss_encounter_begin, kind "hydra": attack _index (1-8). The flow waits in its wind-up for as long as the attack runs
/// (v2_warning), then rests. Before the hall is closed the hydra only watches. _clear: a forced attack ends what runs;
/// the written fight keeps it (a combination: the next step starts while the hazards of the last still stand).
/// _opt: the step of the timeline (options of a mechanic, e.g. the geyser at the hero).
function hydra_attack_begin(_b,_index,_clear=true,_opt=undefined) {
    var H=_b.hyd,L=hydra_abilities(),al=hydra_alive(H);
    if(_index<1 || _index>array_length(L) || !instance_exists(ObjectPlayer) || _b.hp<=0 || array_length(al)==0)return false;
    if(!H.arena.on || H.arena.rise<.9){_b.v2_warning=.5;_b.v2_active=.01;_b.v2_attack_age=0;boss_encounter_state(_b,"windup",.5);return false;}
    if(_clear)hydra_attack_clear(_b);
    var key=L[_index-1].key,dur=1;
    switch(key) {
        case "row":dur=hydra_atk_row(_b);break;
        case "wave":dur=hydra_atk_wave(_b);break;
        case "geyser":dur=hydra_atk_geyser(_b,_opt);break;
        case "cross":dur=hydra_atk_cross(_b);break;
        case "checker":dur=hydra_atk_checker(_b);break;
        case "bite":dur=hydra_atk_bite(_b);break;
        case "mist":dur=hydra_atk_mist(_b);break;
        case "flood":dur=hydra_atk_flood(_b);break;
    }
    H.atk={key:key,t0:H.clock,te:H.clock+dur};
    _b.v2_attack=_index;_b.v2_warning=dur;_b.v2_active=.01;_b.v2_attack_age=0;
    boss_encounter_state(_b,"windup",dur);boss_v2_note(_b,_index);
    return true;
}
/// Ends whatever runs: scheduled events, poses of the heads, keys of the flood, the hydra's hazards and every body that
/// still warns of a hit which now never comes (a forced attack, the death); bodies that have struck play out.
function hydra_attack_clear(_b) {
    var H=_b.hyd;H.ev=[];H.atk=undefined;H.arena.keys=[];H.arena.skeys=[];
    for(var i=0;i<array_length(H.necks);i++)H.necks[i].act=undefined;
    for(var i=array_length(H.fx)-1;i>=0;i--)if(H.fx[i].ti>H.clock)array_delete(H.fx,i,1);
    bv2_clear_owner(_b);
}
/// hydra_step: the events of the running attack, in time.
function hydra_attack_step(_b) {
    var H=_b.hyd,t=H.clock;
    for(var i=0;i<array_length(H.ev);i++){var e=H.ev[i];if(t>=e.at){array_delete(H.ev,i,1);i--;hydra_event(_b,e);}}
    if(is_struct(H.atk) && t>=H.atk.te)H.atk=undefined;
}
function hydra_ev(_H,_at,_f,_extra=undefined) {var e=is_struct(_extra) ? _extra : {};e.at=_at;e.f=_f;array_push(_H.ev,e);}
/// Pose keys of a head: from time "at" it springs to (x,y) at height h, looks at "look" (else at the hero), jaws open or
/// shut; rest:true goes back to its resting place.
function hydra_key(_at,_x,_y,_h,_look,_open,_stiff) {return {at:_at,x:_x,y:_y,h:_h,look:_look,open:_open,stiff:_stiff,rest:false};}
function hydra_key_rest(_at,_stiff=6) {return {at:_at,rest:true,stiff:_stiff,open:false};}
function hydra_act(_keys,_end) {return {type:"keys",keys:_keys,te:_end};}
/// Pose of a head with keys at time _t; undefined before the first key. _rest: resting x, y, height and facing.
function hydra_pose_keys(_k,_t,_rest) {
    var K=_k.act.keys,e=undefined;for(var i=0;i<array_length(K);i++)if(K[i].at<=_t)e=K[i];
    if(is_undefined(e))return undefined;
    if(e.rest)return {x:_rest[0],y:_rest[1],h:_rest[2],yaw:_rest[3],open:false,stiff:e.stiff};
    var yaw=is_array(e.look) ? point_direction(_k.hx,_k.hy,e.look[0],e.look[1]) : _rest[3];
    return {x:e.x,y:e.y,h:e.h,yaw:yaw,open:e.open,stiff:e.stiff};
}

/// The written fight (Boss-Design E4, part 3, first version of the agent 08.12.2026), steps as in dult_timeline: say,
/// attack (k, say, cut: seconds after its start when the next step may begin while it runs on, a combination), rest,
/// lift / land (the storm flood: dived and out of reach), and two of the hydra: heads (keep: the necks that live after
/// it, t: seconds to watch) and shrink (the arena to "to" over "dur" seconds). Combinations put an attack whose heads only
/// watch (flood, wave, checkerboard, mist, geyser) first, so the second takes over the heads without breaking it.
function hydra_timeline(_phase) {
    static p1={loop:1,steps:[
        {a:"say",text:"Phase 1 - Drei Haeupter",phase:true},
        {a:"attack",k:"row",say:"Kopfreihe"},
        {a:"attack",k:"bite",say:"Schwerer Biss"},
        {a:"attack",k:"geyser",say:"Geysir"},
        {a:"attack",k:"cross",say:"Kreuzatem"},
        {a:"rest",t:1},
        {a:"attack",k:"wave",say:"Ringwelle"},
        {a:"attack",k:"checker",say:"Schachbrett der Tiefe"},
        {a:"attack",k:"mist",say:"Nebel der Dunkelheit"},
        {a:"attack",k:"flood",say:"Steigende Flut"},
        {a:"rest",t:1.2}]};
    static p2={loop:2,steps:[
        {a:"heads",keep:[0,2,3,4],t:2.6,say:"Ein Haupt faellt, zwei wachsen nach"},
        {a:"say",text:"Phase 2 - Brodelnde Tiefe",phase:true},
        {a:"attack",k:"flood",cut:2.8,say:"Flutreihe"},
        {a:"attack",k:"row"},
        {a:"attack",k:"bite",say:"Schwerer Biss"},
        {a:"rest",t:1},
        {a:"attack",k:"wave",cut:1,say:"Kreuzwelle"},
        {a:"attack",k:"cross"},
        {a:"rest",t:1},
        {a:"attack",k:"checker",cut:3,say:"Nebelbrett"}, // the mist thickens only after the second burst: it would hide the bubbles of the board
        {a:"attack",k:"mist"},
        {a:"attack",k:"geyser",cut:1.4,say:"Geysirbiss"},
        {a:"attack",k:"bite"},
        {a:"rest",t:1.2}]};
    static p3={loop:12,steps:[
        {a:"heads",keep:[2,3,4],t:1.8,say:"Ein Haupt faellt"},
        {a:"lift",say:"Sturmflut"},
        {a:"rest",t:1.6},
        {a:"attack",k:"wave",cut:2.4},
        {a:"attack",k:"geyser",at:"hero",r:110,cut:1.4},
        {a:"attack",k:"geyser",at:"hero",r:110,cut:1.4},
        {a:"attack",k:"geyser",at:"hero",r:110},
        {a:"attack",k:"wave"},
        {a:"land"},
        {a:"heads",keep:[0,1,2,3,4],t:2.4,say:"Fuenf Haeupter"},
        {a:"say",text:"Phase 3 - Hydra der Tiefe",phase:true},
        {a:"shrink",to:240,dur:DULT_ENRAGE},
        {a:"attack",k:"geyser",cut:1,say:"Tiefenreihe"},
        {a:"attack",k:"row"},
        {a:"attack",k:"wave",cut:1.2,say:"Brandung"},
        {a:"attack",k:"bite"},
        {a:"rest",t:.8},
        {a:"attack",k:"flood",cut:1.4,say:"Steigendes Brett"},
        {a:"attack",k:"checker"},
        {a:"attack",k:"mist",cut:1.2,say:"Nebelgeysir"},
        {a:"attack",k:"geyser"},
        {a:"attack",k:"flood",cut:1.6,say:"Flutkreuz"},
        {a:"attack",k:"cross"},
        {a:"rest",t:.8}]};
    switch(_phase){case 2:return p2;case 3:return p3;}
    return p1;
}

// ---------------- The mechanics (each returns how long it runs) ----------------
/// Kopfreihe: the heads rise one after another, each locks onto where the hero stands, and strike in the same order.
/// The rising head and its pale breath to the spot are the warning; each element bursts from the floor where it hits.
function hydra_atk_row(_b) {
    var H=_b.hyd,t=H.clock,o=hydra_alive(H),n=array_length(o);
    for(var i=n-1;i>0;i--){var j=boss_v2_random(i+1),s=o[i];o[i]=o[j];o[j]=s;}
    var rg=.55,sg=.6,ts0=.15+n*rg+.55;
    for(var j=0;j<n;j++)hydra_ev(H,t+.15+j*rg,"row_lock",{n:o[j],ts:t+ts0+j*sg});
    return ts0+n*sg+.9;
}
/// Ringwelle (outside): the heads stretch to the edge and dive, the water swells there, then a wave rolls in and breaks
/// before the middle. Safe in the middle; the wave can be jumped or dodged.
function hydra_atk_wave(_b) {
    var H=_b.hyd,A=H.arena,t=H.clock,al=hydra_alive(H),n=array_length(al),R=A.r,w=1.9,act=1.15;
    // the outer heads dive into the flood at the two ends of the diameter, the others into the pool beside their roots:
    // no neck lies across the floor of the arena
    array_sort(al,method({H:H},function(_p,_q){return H.necks[_p].rx-H.necks[_q].rx;}));
    for(var j=0;j<n;j++) {
        var k=H.necks[al[j]],ex,ey;
        // the outer heads dive just north of the diameter: their necks then lie over water all the way and are not cut
        // by the dry floor of the arena (the clip of sh_hydra_neck)
        if(n>1 && j==0){ex=A.cx+lengthdir_x(R+46,174);ey=A.cy+lengthdir_y(R+46,174);}
        else if(n>1 && j==n-1){ex=A.cx+lengthdir_x(R+46,6);ey=A.cy+lengthdir_y(R+46,6);}
        else {ex=k.rx+sign(k.rx-A.cx)*40;ey=H.by-6;}
        H.necks[al[j]].act=hydra_act([hydra_key(t,lerp(k.rx,ex,.4),lerp(k.ry,ey,.4),150,[A.cx,A.cy+R*.5],true,6),hydra_key(t+.75,ex,ey,-95,undefined,false,7),hydra_key_rest(t+3.1,4)],t+3.7);
    } // the splash where a head breaks the water comes from hydra_step
    hydra_ev(H,t,"sfx",{s:"hydra_roar"});hydra_ev(H,t+.95,"sfx",{s:"hydra_dive"});hydra_ev(H,t+1,"sfx",{s:"hydra_swell"});hydra_ev(H,t+w,"sfx",{s:"hydra_wave"});
    var h=bv2_ring(_b,"hydra_wave",A.cx,A.cy,R+30,R-25,w,act,hydra_damage(_b,"wave"),"ground");
    h.expand_from=R+30;h.expand_to=170;h.ring_width=55;h.hit_once=true;h.plain=true;
    h.gap_angle=90;h.gap_width=180; // the wall is the southern half ring: the wading strip north of the diameter stays dry
    hydra_fx_add(_b,{k:"wall",t0:t+1,ti:t+w,dur:act,r0:R+3,r1:143,te:t+w+act+.4});
    hydra_ev(H,t+w+act,"wave_break");
    return 3.9;
}
/// Geysir (inside): a head rises over the middle and looks down, water bubbles out of the floor there, then a geyser
/// erupts. Safe at the edge. In the storm flood (step option at:"hero", r) it erupts where the hero stands, smaller,
/// one after another: the hero has to keep moving.
function hydra_atk_geyser(_b,_o=undefined) {
    var H=_b.hyd,A=H.arena,t=H.clock,M=hydra_mid(H),ni=hydra_pick_el(H,"lightning"),w=2,R=150;
    if(is_struct(_o) && variable_struct_exists(_o,"at") && instance_exists(ObjectPlayer)) {
        var pl=ObjectPlayer,a=point_direction(A.cx,A.cy,pl.x,pl.y),d=min(point_distance(A.cx,A.cy,pl.x,pl.y),max(0,A.r-_o.r*.4));R=_o.r;
        M=[A.cx+lengthdir_x(d,a),max(A.cy+R*.25,A.cy+lengthdir_y(d,a))];
    }
    var s=R/150;
    H.necks[ni].act=hydra_act([hydra_key(t,M[0],M[1]-70,250,[M[0],M[1]+80],true,5),hydra_key_rest(t+w-.1,8)],t+w+.8);
    var h=bv2_zone(_b,"hydra_geyser",M[0],M[1],R,w,.45,hydra_damage(_b,"geyser"),"all");h.plain=true;
    hydra_fx_add(_b,{k:"bubbles",x:M[0],y:M[1],rx:R-4,ry:R-4,sq:false,n:round(110*s*s),sz:1.5,rim:2,t0:t+.25,ti:t+w,te:t+w}); // half of them on the edge
    // the eruption: a thick jet in the middle and two rings of thinner ones, a little later the further out
    var J=[[0,0,48*s,340*(.55+.45*s),0]];
    for(var j=0;j<6;j++){var a=j*60+15+12*vfx_hash(j,41);array_push(J,[lengthdir_x(72*s,a),lengthdir_y(72*s,a),(26+6*abs(vfx_hash(j,43)))*s,(210+60*abs(vfx_hash(j,47)))*(.55+.45*s),.04+.06*abs(vfx_hash(j,53))]);}
    for(var j=0;j<7;j++){var a=j*51.4+40+10*vfx_hash(j,59);array_push(J,[lengthdir_x(120*s,a),lengthdir_y(120*s,a),(18+6*abs(vfx_hash(j,61)))*s,(120+70*abs(vfx_hash(j,67)))*(.55+.45*s),.1+.1*abs(vfx_hash(j,71))]);}
    hydra_fx_add(_b,{k:"column",x:M[0],y:M[1],jets:J,sq:false,rot:0,ti:t+w,hold:.55,te:t+w+1.3});
    hydra_ev(H,t,"sfx",{s:"hydra_roar"});hydra_ev(H,t+.25,"sfx",{s:"hydra_bubble"});hydra_ev(H,t+w,"geyser",{x:M[0],y:M[1],r:R});
    return 3.2;
}
/// Kreuzatem: two heads breathe across the arena as a cross (one down the middle, one from the west), then they turn
/// and breathe it diagonally. The heads take their places and draw breath; a pale thread shows each line first.
function hydra_atk_cross(_b) {
    var H=_b.hyd,A=H.arena,t=H.clock,M=hydra_mid(H),R=A.r,ta=t+1.7,tb=ta+2.1;
    // the heads of the diagonals stand where their line meets the north edge of the arena: in front of the body, whose
    // picture would otherwise cover the start of the beam (the figure is drawn over the 3D world)
    var dg=(M[1]-(A.cy-10))*sqrt(2);
    var P=[[-1,M[0],A.cy-25,M[0],A.cy+R+60,ta],[-1,A.cx-R-50,M[1],A.cx+R+50,M[1],ta],
        [-1,M[0]+lengthdir_x(dg,135),M[1]+lengthdir_y(dg,135),M[0]+lengthdir_x(R+60,315),M[1]+lengthdir_y(R+60,315),tb],
        [-1,M[0]+lengthdir_x(dg,45),M[1]+lengthdir_y(dg,45),M[0]+lengthdir_x(R+60,225),M[1]+lengthdir_y(R+60,225),tb]];
    // each line from the free head whose root lies nearest its start (no neck reaches across the body); a head breathes
    // one line at a time
    P[0][0]=hydra_pick_free(H,P[0][1],P[0][2],[]);P[1][0]=hydra_pick_free(H,P[1][1],P[1][2],[P[0][0]]);
    P[2][0]=hydra_pick_free(H,P[2][1],P[2][2],[]);P[3][0]=hydra_pick_free(H,P[3][1],P[3][2],[P[2][0]]);
    var keys=array_create(array_length(H.necks),undefined),dmg=hydra_damage(_b,"cross");
    for(var j=0;j<array_length(P);j++) {
        var p=P[j],ni=p[0],ti=p[5];
        if(ni<0)continue; // one head cannot breathe two lines at once
        var k=H.necks[ni];
        if(is_undefined(keys[ni]))keys[ni]=[];
        var from=ti==ta ? t : ta+.8;
        array_push(keys[ni],hydra_key(from,p[1],p[2],80,[p[3],p[4]],false,7),hydra_key(ti-.6,p[1],p[2],80,[p[3],p[4]],true,9),hydra_key_rest(ti+.8,5));
        var h=bv2_line(_b,"hydra_beam",p[1],p[2],p[3],p[4],70,ti-t,.8,dmg,"all");h.hit_once=true;h.plain=true;
        hydra_fx_add(_b,{k:"thread",neck:ni,x:p[3],y:p[4],h:24,t0:ti-1.25,ti:ti,te:ti+.06,el:k.el}); // held until the beam has risen
        hydra_fx_add(_b,{k:"orb",neck:ni,t0:ti-1,ti:ti,te:ti+.8,el:k.el});
        hydra_fx_add(_b,{k:"beam",neck:ni,x1:p[3],y1:p[4],ti:ti,te:ti+.8,el:k.el});
        hydra_ev(H,ti-1.2,"sfx",{s:"hydra_charge"});hydra_ev(H,ti,"beam_end",{x:p[3],y:p[4],el:k.el});
    }
    for(var i=0;i<array_length(keys);i++)if(is_array(keys[i])){array_push(keys[i],hydra_key_rest(tb+.85,5));H.necks[i].act=hydra_act(keys[i],tb+1.5);}
    return tb-t+1.5;
}
/// Schachbrett der Tiefe: water bubbles out of every other cell of a board over the arena and bursts as jets, then the
/// counter pattern. The cells are the floor tiles of the hall (hydra_config board): the joints of the floor are the
/// board, nothing is painted on it. The heads roar and watch.
function hydra_atk_checker(_b) {
    var H=_b.hyd,A=H.arena,t=H.clock,c=hydra_config(),cw=c.board[0],ch=c.board[1],cells=[[],[]],al=hydra_alive(H);
    var first=boss_v2_random(2),t1=t+1.9,t2=t1+1.5,R=A.r;
    // in a combination the flood may still press in: only the cells of the narrowest arena while the board runs (cells
    // under the flood would hide its edge and are no place to stand anyway)
    for(var s=0;s<=6;s++)R=min(R,A.base-hydra_keys_at(A.keys,t+(t2-t)*s/6,0));
    for(var j=0;j<4;j++)for(var i=-3;i<=3;i++){var xx=A.cx+i*cw,yy=A.cy+c.board[2]+j*ch;if(point_distance(A.cx,A.cy,xx,yy)<=R+10)array_push(cells[(i+j+10) mod 2],[xx,yy]);}
    hydra_checker_set(_b,cells[first],t+.2,t1,cw,ch);hydra_checker_set(_b,cells[1-first],t1-.1,t2,cw,ch);
    for(var j=0;j<array_length(al);j++){var k=H.necks[al[j]],r=c.rest[al[j]];
        k.act=hydra_act([hydra_key(t,H.bx+r[0]*.8,H.by+r[1]-40,235,undefined,true,6),hydra_key(t+.9,H.bx+r[0],H.by+r[1],70,undefined,false,5),hydra_key_rest(t2+.3,5)],t2+1);}
    hydra_ev(H,t,"sfx",{s:"hydra_roar"});hydra_ev(H,t+.2,"sfx",{s:"hydra_bubble"});hydra_ev(H,t1-.1,"sfx",{s:"hydra_bubble"});
    hydra_ev(H,t1,"sfx",{s:"hydra_burst"});hydra_ev(H,t2,"sfx",{s:"hydra_burst"});
    return t2-t+1;
}
function hydra_checker_set(_b,_C,_t0,_ti,_cw,_ch) {
    var H=_b.hyd,A=H.arena,t=H.clock,dmg=hydra_damage(_b,"checker"),hw=_cw*.5,hh=_ch*.5,s=_cw/120;
    static P=[[0,0,24,150,0],[-31,-30,19,118,.05],[31,-30,18,104,.08],[-31,30,20,128,.03],[31,30,17,110,.06]]; // jets of a cell of 120: dx, dy, radius, height, delay
    for(var i=0;i<array_length(_C);i++) {
        var xx=_C[i][0],yy=_C[i][1],h=bv2_line(_b,"hydra_cell",xx-hw,yy,xx+hw,yy,_ch,_ti-t,.3,dmg,"all");h.hit_once=true;h.plain=true;
        // dense inside the tile, the joints stay calm: a joint is shared with a calm neighbour, bubbles on it would make
        // both look alive
        hydra_fx_add(_b,{k:"bubbles",x:xx,y:yy,rx:hw-13,ry:hh-13,sq:true,n:34,sz:1.4,rim:0,clip:true,t0:_t0,ti:_ti,te:_ti});
        // the cell bursts as a bundle of jets (scaled to the tile); jets that would stand in the flood are left out (the
        // hazard covers the cell)
        var J=[];for(var j=0;j<array_length(P);j++){var jx=xx+P[j][0]*s,jy=yy+P[j][1]*s;if(jy>=A.cy-16 && point_distance(A.cx,A.cy,jx,jy)<=A.r-10)array_push(J,[P[j][0]*s,P[j][1]*s,P[j][2]*s,P[j][3],P[j][4]]);}
        if(array_length(J)>0)hydra_fx_add(_b,{k:"column",x:xx,y:yy,jets:J,sq:false,rot:0,ti:_ti,hold:.3,te:_ti+.95});
        hydra_ev(H,_ti,"splash",{x:xx,y:yy,n:5,v:190,r:6});
    }
    var M=hydra_mid(H);hydra_ev(H,_ti,"light",{x:M[0],y:M[1],r:300});
}
/// Schwerer Biss: the head nearest to the hero coils back high with its throat glowing and a hiss, aims for two thirds
/// of the wind-up, trembles, then strikes along the floor in a line. A dodge whose protection meets the bite (or a roll
/// started just before it from inside the line) is perfect: the head lies stunned, a clear ping, the Samurai's counter.
function hydra_atk_bite(_b) {
    var H=_b.hyd,t=H.clock,pl=ObjectPlayer,ni=hydra_pick_near(H,pl.x,pl.y),k=H.necks[ni],wind=1.45;
    k.act={type:"bite",t0:t,ts:t+wind,lock:t+wind*.66,tx:pl.x,ty:pl.y,hold:.55,te:t+wind+.12+.55+.7,dir:270,ex:pl.x,ey:pl.y,landed:false,perfect:false};
    hydra_fx_add(_b,{k:"orb",neck:ni,t0:t+.2,ti:t+wind,te:t+wind,el:k.el});
    hydra_ev(H,t,"sfx",{s:"hydra_hiss"});hydra_ev(H,t+wind+.05,"bite_hit",{n:ni});hydra_ev(H,t+wind+.35,"bite_after",{n:ni});
    return wind+.12+.55+.9;
}
/// Pose of the heavy bite (see hydra_atk_bite); undefined once it lies back at rest.
function hydra_pose_heavy(_k,_t,_pl) {
    var a=_k.act,c=hydra_config();
    if(_t<a.lock && instance_exists(_pl)){a.tx=_pl.x;a.ty=_pl.y;}
    var dir=point_direction(_k.rx,_k.ry,a.tx,a.ty),dist=min(c.reach,point_distance(_k.rx,_k.ry,a.tx,a.ty)+20);
    a.dir=dir;a.ex=_k.rx+lengthdir_x(dist,dir);a.ey=_k.ry+lengthdir_y(dist,dir);
    if(_t<a.ts){var e=clamp((_t-a.t0)/(a.ts-a.t0),0,1);e=e*e*(3-2*e);var tr=_t>a.ts-.3 ? 3*sin(_t*70) : 0;
        return {x:_k.rx+lengthdir_x(30-60*e,dir)+tr,y:_k.ry+lengthdir_y(30-60*e,dir),h:160+60*e,yaw:dir,open:e>.5,stiff:7};}
    if(_t<a.ts+.12+(a.perfect ? 1.6 : a.hold))return {x:a.ex,y:a.ey,h:28,yaw:dir,open:_t<a.ts+.25,stiff:22};
    return undefined;
}
/// Nebel der Dunkelheit: the dark head breathes mist into two opposite quarters of the arena, thin and low first, then
/// thick and hurting; three waves, the quarters change each time.
function hydra_atk_mist(_b) {
    var H=_b.hyd,A=H.arena,t=H.clock,ni=hydra_pick_el(H,"dark"),R=A.r,mids=[202.5,247.5,292.5,337.5],waves=[[0,2],[1,3],[0,2]],keys=[],dmg=hydra_damage(_b,"mist");
    for(var w=0;w<3;w++) {
        var tw=t+.4+w*2.6,q0=mids[waves[w][0]],q1=mids[waves[w][1]],lx=A.cx+lengthdir_x(R*.6,(q0+q1)*.5),ly=A.cy+lengthdir_y(R*.6,(q0+q1)*.5);
        array_push(keys,hydra_key(tw,A.cx,A.cy-35,190,[lx,ly],true,5),hydra_key(tw+1.4,A.cx,A.cy-35,170,[lx,ly],false,5));
        for(var j=0;j<2;j++){var q=mids[waves[w][j]],h=bv2_sector(_b,"hydra_mist",A.cx,A.cy,R+40,q,45,tw+1.3-t,1.6,dmg,"all");h.interval=.6;h.plain=true;
            hydra_fx_add(_b,{k:"mist",ang:q,t0:tw,ti:tw+1.3,te:tw+2.9+.4});}
        hydra_ev(H,tw,"sfx",{s:"hydra_mist"});
    }
    array_push(keys,hydra_key_rest(t+.4+2*2.6+2.9,5));
    H.necks[ni].act=hydra_act(keys,t+.4+2*2.6+3.5);
    return .4+2*2.6+2.9+.5;
}
/// Steigende Flut: the heads roar, the water at the edge swells, then the flood creeps 120 units into the arena, stands
/// and drains back. Its touch is the hit (hydra_arena_step).
function hydra_atk_flood(_b) {
    var H=_b.hyd,A=H.arena,t=H.clock,R=A.base,t1=t+1.4,t2=t1+1.6,t3=t2+2.5,t4=t3+1.2,al=hydra_alive(H),c=hydra_config();
    A.keys=[[t1,0],[t2,120],[t3,120],[t4,0]];A.skeys=[[t,0],[t1,7],[t3,7],[t4,0]]; // how far it presses in (the arena may shrink meanwhile)
    for(var j=0;j<array_length(al);j++){var r=c.rest[al[j]];
        H.necks[al[j]].act=hydra_act([hydra_key(t,H.bx+r[0]*.85,H.by+r[1]-30,235,undefined,true,6),hydra_key(t+1.2,H.bx+r[0],H.by+r[1],140,undefined,false,5),hydra_key_rest(t4,5)],t4+.3);}
    hydra_ev(H,t,"sfx",{s:"hydra_roar"});hydra_ev(H,t+1.1,"sfx",{s:"hydra_flood"});
    return t4-t+.4;
}

/// One scheduled event of an attack.
function hydra_event(_b,_e) {
    var H=_b.hyd,t=H.clock,pl=instance_exists(ObjectPlayer) ? ObjectPlayer.id : noone;
    switch(_e.f) {
        case "sfx":fg_sfx(_e.s);break;
        case "splash":hydra_fx_splash(_b,_e.x,_e.y,_e.n,_e.v,_e.r);break;
        case "light":light_pulse(_e.x,_e.y,_e.r,make_color_rgb(150,210,225),.7,.3);break;
        case "row_lock": { // the head rises and locks onto the hero
            var k=H.necks[_e.n];if(!k.alive || !instance_exists(pl))break;
            var c=hydra_config(),dir=point_direction(k.rx,k.ry,pl.x,pl.y),dist=min(c.reach-40,point_distance(k.rx,k.ry,pl.x,pl.y)),tx=k.rx+lengthdir_x(dist,dir),ty=k.ry+lengthdir_y(dist,dir);
            k.act=hydra_act([hydra_key(t,k.rx+(tx-k.rx)*.28,k.ry+(ty-k.ry)*.28-20,235,[tx,ty],false,7),hydra_key(_e.ts-.17,tx,ty,26,[tx+lengthdir_x(40,dir),ty+lengthdir_y(40,dir)],true,24),hydra_key_rest(_e.ts+.32,6)],_e.ts+.8);
            var h=bv2_zone(_b,"hydra_row",tx,ty-10,78,_e.ts-t,.22,hydra_damage(_b,"row"),"all");h.plain=true;
            hydra_fx_add(_b,{k:"thread",neck:_e.n,x:tx,y:ty-10,h:0,t0:t+.15,ti:_e.ts-.17,te:_e.ts,el:k.el});
            hydra_fx_add(_b,{k:"orb",neck:_e.n,t0:t,ti:_e.ts-.2,te:_e.ts-.1,el:k.el});
            // the area of the strike: motes of the element rise from the floor in its circle, densest on the edge
            hydra_fx_add(_b,{k:"bubbles",x:tx,y:ty-10,rx:78,ry:78,sq:false,n:48,sz:1.7,rim:2,el:k.el,t0:t+.3,ti:_e.ts,te:_e.ts});
            fg_sfx("hydra_rise");hydra_ev(H,_e.ts,"row_hit",{n:_e.n,x:tx,y:ty});
            break;
        }
        case "row_hit": { // the head strikes: its element bursts from the floor
            var k=H.necks[_e.n],px=_e.x,py=_e.y-10;fg_sfx("hydra_slam");hydra_fx_splash(_b,px,py,10,170,6);fx_shock(px,py,150,2,.2); // the middle of the struck circle (row_lock)
            switch(k.elk) {
                // ice: a big crystal in the middle, six round it and a ring of eleven smaller ones out to the edge of the hit circle (78);
                // world circles, the camera foreshortens them itself
                case "ice": {var sp=[];for(var j=0;j<18;j++){var o=j>=7,a=o ? (j-7)*32.7+vfx_hash(j,H.clock*10)*10 : j*51+vfx_hash(j,H.clock*10)*20,r=j==0 ? 0 : (o ? 58+10*abs(vfx_hash(j,7)) : 22+24*abs(vfx_hash(j,7))),lean=o ? .38 : .25;
                        array_push(sp,[lengthdir_x(r,a),lengthdir_y(r,a),(j==0 ? 110 : (o ? 30+26*abs(vfx_hash(j,9)) : 55+40*abs(vfx_hash(j,9)))),(j==0 ? 17 : (o ? 7+3*abs(vfx_hash(j,11)) : 9+6*abs(vfx_hash(j,11)))),lengthdir_x(lean,a)*(j>0),lengthdir_y(lean,a)*(j>0)]);}
                    hydra_fx_add(_b,{k:"spikes",x:px,y:py,ti:t,hold:.75,te:t+1.1,sp:sp});fg_sfx("hydra_ice");break;}
                case "lightning":hydra_fx_add(_b,{k:"bolt",x:px,y:py,ti:t,te:t+.45});hydra_fx_splash(_b,px,py,12,220,4,true,k.el);fg_sfx("hydra_bolt");light_flash(px,py,300,element_color(k.el,1),1.2,.3,.25);break;
                default:hydra_fx_add(_b,{k:"dark",x:px,y:py,r:80,ti:t,te:t+.95});fg_sfx("hydra_dark");break;
            }
            if(k.elk!="dark")light_pulse(px,py,220,element_color(k.el,1),.9,.3); // darkness gives no light
            break;
        }
        case "wave_break": { // the wave breaks before the middle
            var A=H.arena;for(var j=0;j<7;j++){var a=180+j*30;hydra_fx_splash(_b,A.cx+lengthdir_x(150,a),A.cy+lengthdir_y(150,a),5,200,6);}
            break;
        }
        case "geyser": {
            var gs=_e.r/150;fg_sfx("hydra_geyser");hydra_fx_splash(_b,_e.x,_e.y,round(26*gs),280,9);hydra_fx_splash(_b,_e.x,_e.y,round(18*gs),200,7,false,0,.5);
            fx_shock(_e.x,_e.y,260*gs,3,.3);light_pulse(_e.x,_e.y,300*gs,make_color_rgb(150,210,225),.8,.35);
            break;
        }
        case "beam_end":hydra_fx_splash(_b,_e.x,_e.y,10,160,4,true,_e.el);fg_sfx("hydra_beam");light_pulse(_e.x,_e.y,260,element_color(_e.el,1),.9,.6);break;
        case "bite_hit": { // the bite lands: the line from the root to the head
            var k=H.necks[_e.n],a=k.act;if(!k.alive || !is_struct(a) || a.type!="bite")break;
            fg_sfx("hydra_bite");fx_shock(a.ex,a.ey,180,3,.25);hydra_fx_splash(_b,a.ex,a.ey,10,170,6);
            var D=[];for(var j=0;j<8;j++){var ang=a.dir+vfx_hash(j,_e.n+3)*70;array_push(D,[lengthdir_x(90+60*abs(vfx_hash(j,5)),ang),lengthdir_y(90+60*abs(vfx_hash(j,5)),ang)*.8,170+90*abs(vfx_hash(j,6)),5+4*abs(vfx_hash(j,8))]);}
            hydra_fx_add(_b,{k:"shards",x:a.ex,y:a.ey,ti:t,te:t+1,drops:D});
            if(!instance_exists(pl))break;
            var d=hydra_seg_dist(pl.x,pl.y-10,k.rx+lengthdir_x(40,a.dir),k.ry+lengthdir_y(40,a.dir),a.ex,a.ey);
            var AB=hydra_abilities();
            if(d<=AB[5].radius+PLAYER_BODY_R*.5) {
                if(player_protected_from(pl)){spell_event_perfect_dodge(pl);hydra_bite_perfect(_b,_e.n);}
                else if(player_receive_damage(pl,hydra_damage(_b,"bite"),"all",0,"Biss der Hydra"))a.landed=true;
            }
            break;
        }
        case "bite_after": { // a roll started just before the bite from inside its line counts as perfect too
            var k=H.necks[_e.n],a=k.act;if(!k.alive || !is_struct(a) || a.type!="bite" || a.landed || a.perfect || !instance_exists(pl))break;
            if(!variable_instance_exists(pl,"fh_roll_t") || global.round_seconds-pl.fh_roll_t>FOE_HEAVY_PERFECT+.4)break;
            var AB=hydra_abilities();
            if(hydra_seg_dist(pl.fh_roll_x,pl.fh_roll_y-10,k.rx+lengthdir_x(40,a.dir),k.ry+lengthdir_y(40,a.dir),a.ex,a.ey)<=AB[5].radius+PLAYER_BODY_R)hydra_bite_perfect(_b,_e.n);
            break;
        }
    }
}
/// Reward of a perfect dodge of the bite: the head lies stunned on the floor, a clear ping and a glint at the hero, and
/// the Samurai's next heavy hit comes as a counter (scripts/samurai_heavy).
function hydra_bite_perfect(_b,_n) {
    var H=_b.hyd,k=H.necks[_n],a=k.act,pl=ObjectPlayer;if(a.perfect)return;
    a.perfect=true;a.te=max(a.te,a.ts+.12+1.6+.7);H.perfect_n++;
    fg_sfx("heavy_counter");light_own(pl.x,pl.y-14,110,style_ramp(0,0)[1],.7,.25);
    heavy_fx_add({kind:"glint",x:pl.x,y:pl.y,k:0,dir:a.dir,age:0,el:0,side:0,top:30},foe_heavy_list());
    if(talent_class_key()=="Samurai")pl.heavy_counter_until=global.round_seconds+HEAVY_COUNTER_WINDOW;
}
/// boss_v2_die: the chest and the drops fall on the floor of the arena, not into the pool (hydra_step puts the boss
/// back into its pool in the next step).
function hydra_reward_spot(_b) {var M=hydra_mid(_b.hyd);_b.x=M[0];_b.y=M[1]+30;}
