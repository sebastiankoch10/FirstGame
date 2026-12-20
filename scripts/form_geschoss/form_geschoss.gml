/// K62, form Geschoss (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Geschoss", concept board 01_geschoss.png):
/// a single thing flies at a target. Seven abilities of their own share the budget of the form (catalog: damage D per
/// shot, one shot more at rank 5 and at rank 9, "Durchschlag" from rank 6) and spend it differently:
///   Spuerklinge (401, steel)    a blade seeks the strongest enemy in reach and flies in curves past the small ones
///   Eisblume (601, ice)         the shot strikes and grows into a flower of ice: it stays, slows all near it and bursts when an enemy walks into it
///   Donnerkeil (602, bolt)      no flight: one bolt from the sky into the strongest enemy, it is stunned; more shots make the one bolt heavier
///   Rammwind (603, wind)        a gust grabs the first normal enemy and hurls it on through the horde: the enemy is the shot
///   Walzstein (604, earth)      a ball of stone rolls slowly straight on and over everyone in its way; at the end it stays as a rock
///   Pilgerlicht (605, light)    the light flies to the enemy, strikes it and comes back to the hero as a healing spark
///   Seelenfresser (606, dark)   a maw of shadow eats its way through a row of enemies; with every bite it grows and the hero gets some life
/// Feuer is the Feuerball (101, scripts/spell). First values, untested (fm_geschoss_cfg). Bosses are never thrown,
/// stunned, frozen or swallowed. Each hit marks the element (rx_mark through apply_attack_damage); the shared element
/// extras of the forms (fm_el_hit) are not added. "Durchschlag" (rank 6) gives each ability what fits it: the blade
/// flies on to a second enemy, the flower bursts wider, the bolt strikes those beside, the thrown enemy flies farther,
/// the stone is bigger, the spark strikes on its way back, the maw may grow further. Look: technique "Kern mit
/// Schwarm" (scripts/forms): tracks and rings flat on the ground under the figures, bodies upright.
function fm_geschoss_cfg() {
    static c={
        seek_speed:340,seek_turn:260,seek_curve:60,seek_dodge:24,seek_swerve:70,seek_life:3,
        bloom_speed:420,bloom_hit:.3,bloom_grow:.5,bloom_s:6,bloom_slow_r:60,bloom_chill:.6,bloom_chill_boss:.85,bloom_core:14,bloom_r:46,bloom_part:.7,bloom_freeze_s:1,bloom_lock:4.5,bloom_pierce:1.3,
        keil_wait:.12,keil_stun:1,keil_splash_r:36,keil_splash:.5,
        ram_speed:520,ram_fly:420,ram_dist:210,ram_r:14,ram_part:.5,ram_bump:.5,ram_last:.5,ram_push:150,ram_pierce:1.4,
        roll_speed:120,roll_r:16,roll_dist:300,roll_fan:16,roll_part:.7,roll_stun:.35,roll_push:140,roll_rock_s:4,roll_pierce:1.3,
        pil_speed:380,pil_back:320,pil_heal:1,pil_pass:.5,
        maw_speed:210,maw_r:11,maw_grow:2.5,maw_part:.6,maw_bonus:.1,maw_cap:8,maw_heal:.15,maw_fan:14,maw_pierce:4};
    return c;
}
/// Casts the Geschoss of ability _sid from the hero (_x,_y) (fm_cast). _el: element of the entry (-1 steel), _aim:
/// direction to the target. _v.stages shots fly (Donnerkeil: one bolt, that much heavier). Returns the sound cue.
function fm_geschoss_cast(_sid,_el,_x,_y,_aim,_target,_v,_lv) {
    var C=fm_geschoss_cfg(),mode=fm_own(_sid) ? _el : -1,n=max(1,_v.stages),cue="magic_projectile"; // the form with a foreign element (tests, older states) stays the Spuerklinge in that colour
    if(mode==2){var L=fm_strong(_x,_y,_v.range),tg=array_length(L)>0 ? L[0][1] : _target;
        fm_fx_add({kind:"geschoss",mode:2,x:tg.x,y:tg.y,hx:_x,hy:_y,dmg:_v.damage*n,sid:_sid,lv:_lv,dur:C.keil_wait+.5,el:_el,idx:0,tgt:tg,st:0,pierce:_v.pierce,pulse:9});
        return "lightning";}
    var T=fm_targets_near(_x,_y,_v.range,n,_target),S0=mode==-1 ? fm_strong(_x,_y,_v.range) : [];
    for(var k=0;k<n;k++){
        var tg=k<array_length(T) ? T[k] : _target;if(array_length(S0)>0)tg=S0[0][1];
        var ta=instance_exists(tg) ? point_direction(_x,_y,tg.x,tg.y) : _aim;
        var f=fm_fx_add({kind:"geschoss",mode:mode,x:_x,y:_y,sx:_x,sy:_y,px:_x,py:_y,dir:ta,range:_v.range,dmg:_v.damage,sid:_sid,lv:_lv,dur:3,el:_el,idx:k,tgt:tg,st:0,t:0,hit:[],pierce:_v.pierce,pulse:9});
        switch(mode) {
            case 1:f.gx=tg.x;f.gy=tg.y;f.next=0;f.br=C.bloom_r;cue="ice";break;
            case 3:f.e=noone;f.left=_v.range;f.gx=_x;f.gy=_y;f.bumps=[];cue="nova_cast";break;
            case 4:f.dir=_aim+(k-(n-1)*.5)*C.roll_fan;f.x=_x+lengthdir_x(14,f.dir);f.y=_y+lengthdir_y(14,f.dir);f.sx=f.x;f.sy=f.y;f.left=C.roll_dist;
                f.rr=C.roll_r*(_v.pierce ? C.roll_pierce : 1);f.spin=0;f.dur=C.roll_dist/C.roll_speed+C.roll_rock_s+1;cue="heavy_ring";break;
            case 5:f.struck=false;cue="skill_113";break;
            case 6:f.dir=_aim+(k-(n-1)*.5)*C.maw_fan;f.left=_v.range;f.bites=0;f.cap=C.maw_cap+(_v.pierce ? C.maw_pierce : 0);f.dur=_v.range/C.maw_speed+.4;cue="skill_114";break;
            default:{var sd=((k mod 2)==0 ? 1 : -1)*(1+(k div 2)*.4);f.dir=ta+sd*C.seek_curve;f.side=sd;f.trail=[];f.more=_v.pierce ? 1 : 0;f.dur=C.seek_life;break;}
        }}
    return cue;
}
/// One simulation step of a shot (fm_fx_step). st: its state, pulse: the time since its last event, for the pictures.
function fm_geschoss_step(_f,_dt) {
    var C=fm_geschoss_cfg(),pl=ObjectPlayer;
    _f.pulse+=_dt;
    switch(_f.mode) {
        case 1:fm_gs_bloom(_f,_dt,C);break;
        case 2:fm_gs_keil(_f,_dt,C);break;
        case 3:fm_gs_ram(_f,_dt,C);break;
        case 4:fm_gs_roll(_f,_dt,C);break;
        case 5:fm_gs_pilgrim(_f,_dt,C,pl);break;
        case 6:fm_gs_maw(_f,_dt,C,pl);break;
        default:fm_gs_seek(_f,_dt,C);break;
    }
}
/// Spuerklinge: steers to its prey (the strongest enemy), swerves round others ahead of it and strikes only the prey.
/// With "Durchschlag" it flies on to the next strongest once. st 1: spent, the trail fades.
function fm_gs_seek(_f,_dt,_C) {
    if(_f.st==1)return;
    if(!instance_exists(_f.tgt) || _f.tgt.hp<=0){_f.tgt=noone;
        var L=fm_strong(_f.x,_f.y,_f.range*.7);
        for(var i=0;i<array_length(L);i++)if(!array_contains(_f.hit,L[i][1].id)){_f.tgt=L[i][1];break;}
        if(!instance_exists(_f.tgt)){_f.st=1;_f.dur=min(_f.dur,_f.age+.25);return;}}
    var tg=_f.tgt,dd=point_distance(_f.x,_f.y,tg.x,tg.y),want=point_direction(_f.x,_f.y,tg.x,tg.y),stp=_C.seek_speed*_dt;
    if(dd>50){var E=spell_targets(_f.x+lengthdir_x(20,_f.dir),_f.y+lengthdir_y(20,_f.dir)-10,_C.seek_dodge); // a small one ahead: round it
        for(var i=0;i<array_length(E);i++){if(E[i].id==tg.id)continue;
            want+=(angle_difference(point_direction(_f.x,_f.y,E[i].x,E[i].y),_f.dir)>=0 ? -1 : 1)*_C.seek_swerve;break;}}
    var turn=dd<50 ? 360 : _C.seek_turn*_dt*(1+_f.age*2); // it turns tighter the longer it flies, so it always arrives
    _f.dir+=clamp(angle_difference(want,_f.dir),-turn,turn);
    if(dd<=stp+8){_f.x=tg.x;_f.y=tg.y;array_push(_f.hit,tg.id);_f.pulse=0;_f.px=tg.x;_f.py=tg.y;
        spell_v2_hit(tg,_f.dmg,_f.sid,_f.lv);light_own(_f.px,_f.py,60,fm_col(_f.el,1),.5,.12);
        if(_f.more>0){_f.more--;_f.tgt=noone;_f.dir+=_f.side*100;}else {_f.st=1;_f.dur=min(_f.dur,_f.age+.3);}}
    else {_f.x+=lengthdir_x(stp,_f.dir);_f.y+=lengthdir_y(stp,_f.dir);}
    array_push(_f.trail,_f.x,_f.y);if(array_length(_f.trail)>40)array_delete(_f.trail,0,2);
}
/// Ice slows: the stronger of two slows stays (as the Winterkreis, scripts/form_flaeche).
function fm_gs_chill(_e,_C) {
    _e.slow_factor=min(_e.slow_time>0 ? _e.slow_factor : 1,boss_is_actor(_e) ? _C.bloom_chill_boss : _C.bloom_chill);
    _e.slow_time=max(_e.slow_time,round(.4*room_speed));
}
/// Eisblume: flies to its target (st 0), strikes and grows (st 1): it slows all near it; once grown, the first enemy
/// in its heart makes it burst (st 2): everyone round it is hit, normal enemies freeze. Nobody came: it melts (st 3).
function fm_gs_bloom(_f,_dt,_C) {
    var now=global.round_seconds;
    switch(_f.st) {
        case 0:{var tg=_f.tgt;if(instance_exists(tg) && tg.hp>0){_f.gx=tg.x;_f.gy=tg.y;}
            var dd=point_distance(_f.x,_f.y,_f.gx,_f.gy),stp=_C.bloom_speed*_dt;if(dd>1)_f.dir=point_direction(_f.x,_f.y,_f.gx,_f.gy);
            if(dd>stp+8){_f.x+=lengthdir_x(stp,_f.dir);_f.y+=lengthdir_y(stp,_f.dir);break;}
            _f.x=_f.gx;_f.y=_f.gy;_f.st=1;_f.t=0;_f.pulse=0;_f.dur=_f.age+_C.bloom_s+.6;
            if(instance_exists(tg))spell_v2_hit(tg,max(1,_f.dmg*_C.bloom_hit),_f.sid,_f.lv);
            fg_sfx("e_ice_hit");light_own(_f.x,_f.y,90,fm_col(1,1),.6,.2);break;}
        case 1:{_f.t+=_dt;_f.next-=_dt;
            if(_f.next<=0){_f.next=.2;var T=spell_targets(_f.x,_f.y-10,_C.bloom_slow_r);for(var i=0;i<array_length(T);i++)fm_gs_chill(T[i],_C);}
            if(_f.t<_C.bloom_grow)break;
            if(_f.t>=_C.bloom_s){_f.st=3;_f.t=0;_f.dur=_f.age+.4;break;}
            if(array_length(spell_targets(_f.x,_f.y-10,_C.bloom_core))==0)break;
            var br=_C.bloom_r*(_f.pierce ? _C.bloom_pierce : 1),B=spell_targets(_f.x,_f.y-10,br);
            for(var i=0;i<array_length(B);i++){var e=B[i];
                if(!spell_v2_hit(e,max(1,_f.dmg*_C.bloom_part),_f.sid,_f.lv) || !instance_exists(e) || e.hp<=0 || boss_is_actor(e))continue;
                if(variable_instance_exists(e,"elem_freeze_lock") && now<e.elem_freeze_lock)continue;
                e.elem_frozen_until=now+_C.bloom_freeze_s;e.elem_freeze_lock=now+_C.bloom_lock;e.hit_stun=max(e.hit_stun,_C.bloom_freeze_s);}
            _f.st=2;_f.t=0;_f.br=br;_f.pulse=0;_f.dur=_f.age+.45;fg_sfx("e_ice_big");s3d_hit(_f.sid,_f.x,_f.y,br);light_own(_f.x,_f.y,br*1.6,fm_col(1,1),.8,.2);break;}
        default:_f.t+=_dt;break;
    }
}
/// Donnerkeil: after a blink the bolt falls on its target (st 1): one heavy hit, a normal enemy is stunned; with
/// "Durchschlag" those beside it are struck too.
function fm_gs_keil(_f,_dt,_C) {
    if(_f.st!=0)return;
    var tg=_f.tgt;if(instance_exists(tg) && tg.hp>0){_f.x=tg.x;_f.y=tg.y;}
    if(_f.age<_C.keil_wait)return;
    _f.st=1;_f.pulse=0;light_own(_f.x,_f.y,150,fm_col(2,1),1,.25);
    if(!instance_exists(tg) || tg.hp<=0){var N=spell_targets(_f.x,_f.y-10,30);if(array_length(N)==0)return;tg=N[0];}
    var me=tg.id;
    if(spell_v2_hit(tg,_f.dmg,_f.sid,_f.lv) && instance_exists(tg) && tg.hp>0 && !boss_is_actor(tg)){tg.hit_stun=max(tg.hit_stun,_C.keil_stun);tg.shock_time=max(tg.shock_time,round(_C.keil_stun*room_speed));}
    if(_f.pierce){var T=spell_targets(_f.x,_f.y-10,_C.keil_splash_r);for(var i=0;i<array_length(T);i++)if(T[i].id!=me)spell_v2_hit(T[i],max(1,_f.dmg*_C.keil_splash),_f.sid,_f.lv);}
}
/// Rammwind: the gust flies straight (st 0); the first enemy it meets is hit, a normal one is grabbed and flies on
/// along the line (st 1), striking and pushing aside everyone it passes; it lands hard (st 2). st 3: the gust is spent.
function fm_gs_ram(_f,_dt,_C) {
    for(var i=array_length(_f.bumps)-1;i>=0;i--){_f.bumps[i].age+=_dt;if(_f.bumps[i].age>.25)array_delete(_f.bumps,i,1);}
    switch(_f.st) {
        case 0:{var stp=_C.ram_speed*_dt;_f.x+=lengthdir_x(stp,_f.dir);_f.y+=lengthdir_y(stp,_f.dir);_f.left-=stp;
            var T=spell_targets(_f.x,_f.y-10,12);
            if(array_length(T)>0){var e=T[0];array_push(_f.hit,e.id);_f.pulse=0;_f.px=e.x;_f.py=e.y;
                var grab=spell_v2_hit(e,max(1,_f.dmg*_C.ram_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e) && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy);
                if(grab){_f.e=e;_f.st=1;_f.left=_C.ram_dist*(_f.pierce ? _C.ram_pierce : 1);_f.gx=e.x;_f.gy=e.y;_f.dur=_f.age+_f.left/_C.ram_fly+.6;}
                else {_f.st=3;_f.dur=_f.age+.3;}
                break;}
            if(_f.left<=0){_f.st=3;_f.dur=_f.age+.25;}
            break;}
        case 1:{var e=_f.e;
            if(!instance_exists(e) || e.hp<=0){_f.st=3;_f.dur=_f.age+.25;break;}
            var stp=min(_f.left,_C.ram_fly*_dt),nx=e.x+lengthdir_x(stp,_f.dir),ny=e.y+lengthdir_y(stp,_f.dir),halt=false;
            if(nx<12 || ny<12 || nx>room_width-12 || ny>room_height-12 || scenery_point_blocked(nx,ny,4))halt=true;
            else {e.x=nx;e.y=ny;_f.left-=stp;}
            e.hit_stun=max(e.hit_stun,.15);_f.x=e.x;_f.y=e.y;
            var T=spell_targets(e.x,e.y-10,_C.ram_r);
            for(var i=0;i<array_length(T);i++){var o=T[i];if(o.id==e.id || array_contains(_f.hit,o.id))continue;
                array_push(_f.hit,o.id);array_push(_f.bumps,{x:o.x,y:o.y,age:0});
                if(boss_is_actor(o))halt=true; // nobody flies through a boss
                if(spell_v2_hit(o,max(1,_f.dmg*_C.ram_bump),_f.sid,_f.lv) && instance_exists(o) && o.hp>0 && !boss_is_actor(o)){
                    var sd=angle_difference(point_direction(_f.gx,_f.gy,o.x,o.y),_f.dir)>=0 ? 90 : -90;
                    o.knock_vx=lengthdir_x(_C.ram_push,_f.dir+sd);o.knock_vy=lengthdir_y(_C.ram_push,_f.dir+sd);o.hit_stun=max(o.hit_stun,.2);}}
            if(halt || _f.left<=0){_f.st=2;_f.pulse=0;_f.px=e.x;_f.py=e.y;_f.dur=_f.age+.35;
                if(spell_v2_hit(e,max(1,_f.dmg*_C.ram_last),_f.sid,_f.lv) && instance_exists(e))e.hit_stun=max(e.hit_stun,.4);
                fg_sfx("e_wind_hit");}
            break;}
    }
}
/// Walzstein: rolls straight on (st 0) and hits everyone it rolls over once; normal enemies stagger aside. Where it
/// stops it lies as a rock (st 1): normal enemies are pushed off it. Then it crumbles (st 2).
function fm_gs_roll(_f,_dt,_C) {
    switch(_f.st) {
        case 0:{var stp=min(_f.left,_C.roll_speed*_dt),nx=_f.x+lengthdir_x(stp,_f.dir),ny=_f.y+lengthdir_y(stp,_f.dir);
            if(nx<16 || ny<16 || nx>room_width-16 || ny>room_height-16 || scenery_point_blocked(nx,ny,6))_f.left=0;
            else {_f.x=nx;_f.y=ny;_f.left-=stp;_f.spin+=stp/_f.rr*(lengthdir_x(1,_f.dir)>=0 ? -1 : 1);}
            var T=spell_targets(_f.x,_f.y-10,_f.rr);
            for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id))continue;array_push(_f.hit,e.id);_f.pulse=0;
                if(spell_v2_hit(e,max(1,_f.dmg*_C.roll_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e)){
                    var sd=angle_difference(point_direction(_f.sx,_f.sy,e.x,e.y),_f.dir)>=0 ? 90 : -90;
                    e.knock_vx=lengthdir_x(_C.roll_push,_f.dir+sd);e.knock_vy=lengthdir_y(_C.roll_push,_f.dir+sd);e.hit_stun=max(e.hit_stun,_C.roll_stun);}}
            if(_f.left<=0){_f.st=1;_f.t=0;_f.dur=_f.age+_C.roll_rock_s+.4;fg_sfx("e_earth_hit");}
            break;}
        case 1:{_f.t+=_dt;
            if(_f.t>=_C.roll_rock_s){_f.st=2;_f.t=0;break;}
            var T=spell_targets(_f.x,_f.y-10,_f.rr);
            for(var i=0;i<array_length(T);i++){var e=T[i];if(boss_is_actor(e))continue;var a=point_direction(_f.x,_f.y,e.x,e.y);e.knock_vx=lengthdir_x(_C.roll_push,a);e.knock_vy=lengthdir_y(_C.roll_push,a);}
            break;}
        default:_f.t+=_dt;break;
    }
}
/// Pilgerlicht: flies to its target (st 0; the nearest other one if it is gone) and strikes; then the spark flies
/// back to the hero (st 1) and heals him. With "Durchschlag" the spark strikes who it passes on its way back.
function fm_gs_pilgrim(_f,_dt,_C,_pl) {
    switch(_f.st) {
        case 0:{var tg=_f.tgt;
            if(!instance_exists(tg) || tg.hp<=0){var N=spell_targets(_f.x,_f.y-10,160),bd=1000000;tg=noone;
                for(var i=0;i<array_length(N);i++){var d2=point_distance(_f.x,_f.y,N[i].x,N[i].y);if(d2<bd){bd=d2;tg=N[i];}}
                _f.tgt=tg;if(!instance_exists(tg)){_f.st=2;_f.dur=_f.age+.2;break;}}
            var dd=point_distance(_f.x,_f.y,tg.x,tg.y),stp=_C.pil_speed*_dt;if(dd>1)_f.dir=point_direction(_f.x,_f.y,tg.x,tg.y);
            if(dd>stp+8){_f.x+=lengthdir_x(stp,_f.dir);_f.y+=lengthdir_y(stp,_f.dir);break;}
            _f.x=tg.x;_f.y=tg.y;_f.px=tg.x;_f.py=tg.y;_f.pulse=0;array_push(_f.hit,tg.id);
            _f.struck=spell_v2_hit(tg,_f.dmg,_f.sid,_f.lv);light_own(_f.x,_f.y,80,fm_col(5,1),.7,.15);
            if(_f.struck){_f.st=1;_f.t=0;_f.dur=_f.age+3;}else {_f.st=2;_f.dur=_f.age+.2;}
            break;}
        case 1:{_f.t+=_dt;var dd=point_distance(_f.x,_f.y,_pl.x,_pl.y),stp=_C.pil_back*(1+_f.t)*_dt;if(dd>1)_f.dir=point_direction(_f.x,_f.y,_pl.x,_pl.y);
            if(_f.pierce){var T=spell_targets(_f.x,_f.y-10,10);for(var i=0;i<array_length(T);i++)if(!array_contains(_f.hit,T[i].id)){array_push(_f.hit,T[i].id);spell_v2_hit(T[i],max(1,_f.dmg*_C.pil_pass),_f.sid,_f.lv);}}
            if(dd>stp+10){_f.x+=lengthdir_x(stp,_f.dir);_f.y+=lengthdir_y(stp,_f.dir);break;}
            var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+_C.pil_heal);run_stats_heal(_f.sid,_pl.hp-b);if(_pl.hp>b)fx_heal_motes(_pl,_pl.hp-b);
            _f.x=_pl.x;_f.y=_pl.y;_f.st=2;_f.dur=_f.age+.2;break;}
    }
}
/// Seelenfresser: flies straight on and bites everyone it reaches once. Every bite makes it bigger and stronger and
/// gives the hero some life; a normal enemy that dies of the bite is eaten (no body stays). st 1: it fades.
function fm_gs_maw(_f,_dt,_C,_pl) {
    if(_f.st!=0)return;
    var stp=_C.maw_speed*_dt;_f.x+=lengthdir_x(stp,_f.dir);_f.y+=lengthdir_y(stp,_f.dir);_f.left-=stp;
    var T=spell_targets(_f.x,_f.y-10,_C.maw_r+_f.bites*_C.maw_grow),ate=0;
    for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id))continue;array_push(_f.hit,e.id);
        if(!spell_v2_hit(e,max(1,_f.dmg*_C.maw_part*(1+_C.maw_bonus*_f.bites)),_f.sid,_f.lv))continue;
        if(instance_exists(e) && e.hp<=0 && !boss_is_actor(e) && !elite_is(e))e.fm_swallowed=true; // eaten: no burst, no body (ObjectMonster Step)
        _f.bites=min(_f.cap,_f.bites+1);ate++;}
    if(ate>0){_f.pulse=0;var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+_C.maw_heal*ate);run_stats_heal(_f.sid,_pl.hp-b);if(_pl.hp>b)fx_heal_motes(_pl,_pl.hp-b);}
    if(_f.left<=0 || _f.x<8 || _f.y<8 || _f.x>room_width-8 || _f.y>room_height-8){_f.st=1;_f.dur=min(_f.dur,_f.age+.3);}
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_geschoss_text(_sid,_v) {
    var C=fm_geschoss_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,n=max(1,_v.stages),out="",many=n>1 ? " | "+string(n)+" zugleich" : "";
    switch(el) {
        case 1:out+="\nEinschlag: "+string(max(1,round(D*C.bloom_hit)))+" | Zerspringen: "+string(max(1,round(D*C.bloom_part)))+", Eis "+string(C.bloom_freeze_s)+" Sekunde | Steht bis zu "+string(C.bloom_s)+" Sekunden"+many;break;
        case 2:out+="\nEin Blitz: "+string(round(D*n))+" | Betaeubung "+string_format(C.keil_stun,0,1)+" Sekunden"+(_v.pierce ? " | Daneben: "+string(max(1,round(D*n*C.keil_splash))) : "");break;
        case 3:out+="\nGriff: "+string(max(1,round(D*C.ram_part)))+", Aufprall: "+string(max(1,round(D*C.ram_last)))+" | Jeder Gestreifte: "+string(max(1,round(D*C.ram_bump)))+many;break;
        case 4:out+="\nJeder Ueberrollte: "+string(max(1,round(D*C.roll_part)))+" | Der Fels liegt "+string(C.roll_rock_s)+" Sekunden"+many;break;
        case 5:out+="\nTreffer: "+string(round(D))+" | Der Funke heilt "+string_format(C.pil_heal,0,1)+" Leben"+(_v.pierce ? " und trifft auf dem Rueckweg mit "+string(max(1,round(D*C.pil_pass))) : "")+many;break;
        case 6:out+="\nBiss: "+string(max(1,round(D*C.maw_part)))+", mit jedem Biss 10 % mehr | Je Biss "+string_format(C.maw_heal,0,2)+" Leben"+many;break;
        default:out+="\nTreffer: "+string(round(D))+" | Sucht den staerksten Gegner"+(_v.pierce ? " und fliegt weiter zum naechsten" : "")+many;break;
    }
    return out;
}

// ---------------- pictures ----------------
/// A flash where something struck: a bright dot with eight rays that run out (upright; inside fm_pb/fm_pe).
function fm_gs_star(_x,_y,_R,_u) {
    fm_dot(_x,_y,_R,2,1-_u);
    for(var k=0;k<8;k++)for(var s=3;s<=5+round(_u*6);s++)fm_q(_x+lengthdir_x(s,k*45),_y+lengthdir_y(s,k*45),_R[s<5 ? 0 : 1],1-_u);
}
/// A ball of stone with its middle at (_x,_y): light from the upper left, shade to the lower right; dents that turn
/// with _spin (radians) show it rolling. Inside fm_pb/fm_pe.
function fm_gs_boulder(_x,_y,_r,_R,_spin,_a) {
    var r=round(_r);
    for(var yy=-r;yy<=r;yy++){var w=floor(sqrt(max(0,r*r-yy*yy))),py=_y+yy;
        fm_run(_x-w,_x+w,py,_R[2],_a);
        if(yy<r*.2)fm_run(_x-w,_x-w+max(1,round(w*(.35-yy/r*.2))),py,_R[1],_a);
        if(yy>-r*.3)fm_run(_x+w-max(1,round(w*(.3+yy/r*.4))),_x+w,py,_R[3],_a);
        if(yy>r*.6)fm_run(_x-w,_x+w,py,_R[3],.7*_a);}
    fm_q(_x-r*.45,_y-r*.5,_R[0],_a);fm_q(_x-r*.45+1,_y-r*.5,_R[0],.8*_a);fm_q(_x-r*.45,_y-r*.5+1,_R[0],.8*_a);
    for(var k=0;k<6;k++){var ang=radtodeg(_spin)+k*60+fm_h(k,3)*20,rad=r*(.3+fm_h(k,5)*.45),cx=_x+lengthdir_x(rad,ang),cy=_y+lengthdir_y(rad,ang);
        fm_q(cx,cy,c_black,.55*_a);fm_q(cx+1,cy,c_black,.4*_a);if((k mod 2)==0)fm_q(cx,cy+1,c_black,.4*_a);}
}
/// Draws one shot (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_geschoss_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 1:fm_gs_draw_bloom(_f,_t,_w3,g,up);break;
        case 2:fm_gs_draw_keil(_f,_t,_w3,g,up);break;
        case 3:fm_gs_draw_ram(_f,_t,_w3,g,up);break;
        case 4:fm_gs_draw_roll(_f,_t,_w3,g,up);break;
        case 5:fm_gs_draw_pilgrim(_f,_t,_w3,g,up);break;
        case 6:fm_gs_draw_maw(_f,_t,_w3,g,up);break;
        default:fm_gs_draw_seek(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// Spuerklinge: its curved way as a thin line on the ground, a ring under its prey, the blade itself in the air; a
/// flash where it strikes.
function fm_gs_draw_seek(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(_f.el),a=fm_fade(_f,.03,.25),n=array_length(_f.trail) div 2,fl=_f.pulse<.25 ? 1-_f.pulse/.25 : 0,tg=_f.tgt;
    if(_g){fm_pb();
        for(var i=1;i<n;i++){var u=i/n;fm_line(_f.trail[i*2-2],_f.trail[i*2-1],_f.trail[i*2],_f.trail[i*2+1],R[u>.7 ? 1 : 2],u*.75*a);}
        if(_f.st==0 && instance_exists(tg)){fm_ring(tg.x,tg.y,15,R[1],.75*a);fm_ring(tg.x,tg.y,16,R[2],.4*a);}
        if(fl>0){fm_ring(_f.px,_f.py,8+(1-fl)*16,R[0],fl);fm_ring(_f.px,_f.py,9+(1-fl)*16,R[1],fl);}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_glow(_f.x,_f.y-10,9,R[1],.5*a);fm_pb();fm_nv_blade(_f.x,_f.y-4,_f.dir,R,a);fm_pe();}
    if(fl>0){if(_w3)w3_up(_f.px,_f.py);fm_glow(_f.px,_f.py-12,20,R[1],.6*fl);fm_pb();fm_gs_star(_f.px,_f.py-12,R,1-fl);fm_pe();}
}
/// Eisblume: the shot as a core of ice with its tail; the flower: a frosted sheet with a rim that shows how far it
/// slows, a small ring round its heart, crystals growing out of the ground. As it bursts a ring runs out and shards fly.
function fm_gs_draw_bloom(_f,_t,_w3,_g,_up) {
    if(S3D_BODIES){s3d_draw(_f,_w3,_g,_up);return;}
    var C=fm_geschoss_cfg(),R=fm_ramp(1),sd=_f.seed,x0=_f.x,y0=_f.y;
    if(_f.st==0){if(!_up)return;if(_w3)w3_up(x0,y0);fm_shot_draw(x0,y0-10,_f.dir,min(24,point_distance(_f.sx,_f.sy,x0,y0)),1,2,_t,sd);return;}
    var gr=_f.st==1 ? clamp(_f.t/C.bloom_grow,0,1) : 1,a=_f.st==3 ? clamp(1-_f.t/.4,0,1) : 1,rs=C.bloom_slow_r;
    if(_g){
        if(_f.st!=2){fm_glow(x0,y0,rs*.8,R[2],.12*a*gr);fm_pb();
            fm_disc(x0,y0,rs*gr,R[3],.22*a);fm_ring(x0,y0,rs*gr,R[1],.7*a);fm_ring(x0,y0,rs*gr-2,R[2],.35*a);fm_ring(x0,y0,C.bloom_core,R[0],.45*a*gr);
            fm_swarm(fm_nv_ring_pts(x0,y0,rs*gr,26,sd,14),x0,y0,1,_t,.8*a,sd);fm_pe();}
        else {var u=clamp(_f.t/.3,0,1),br=_f.br;fm_pb();
            fm_ring(x0,y0,br*(.3+.7*u),R[0],1-u);fm_ring(x0,y0,br*(.3+.7*u)+1,R[1],1-u);fm_ring(x0,y0,br*(.2+.6*u),R[2],.6*(1-u));
            fm_swarm(fm_nv_ring_pts(x0,y0,br*(.3+.7*u),30,sd,10),x0,y0,1,_t,1-u,sd);fm_pe();}}
    if(!_up)return;
    if(_w3)w3_up(x0,y0);
    if(_f.st==2){var u=clamp(_f.t/.45,0,1);fm_glow(x0,y0-10,30*(1-u)+4,R[1],.7*(1-u));fm_pb();
        for(var k=0;k<18;k++){var ang=fm_h(k,sd)*360,d=u*(_f.br*.9)*(.5+fm_h(k+20,sd)*.6),hz=10+sin(u*pi)*(8+fm_h(k+40,sd)*14),px=x0+lengthdir_x(d,ang),py=y0+lengthdir_y(d,ang)*.6-hz;
            fm_q(px,py,R[(k mod 3)==0 ? 0 : 1],1-u);fm_q(px,py+1,R[2],.8*(1-u));if((k mod 2)==0)fm_q(px+1,py,R[1],.8*(1-u));}
        fm_pe();return;}
    var L=[[0,0,26,.2]];for(var k=0;k<6;k++)array_push(L,[lengthdir_x(9,k*60+20),lengthdir_y(6,k*60+20),11+fm_h(k,sd)*8,fm_h(k+9,sd)]);
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    fm_glow(x0,y0-12,24*gr+2,R[2],.35*a);fm_pb();
    for(var k=0;k<array_length(L);k++){var s=L[k];fm_fl_shard(x0+s[0],y0+s[1],s[2]*gr,R,s[3],a);}
    fm_pe();
}
/// Donnerkeil: a blink in the hero's hand and a ring that closes on the target; then the bolt from the sky, rings on
/// the ground and a scorched spot.
function fm_gs_draw_keil(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(2),sd=_f.seed,x0=_f.x,y0=_f.y;
    if(_f.st==0){var w=clamp(_f.age/fm_geschoss_cfg().keil_wait,0,1);
        if(_g){fm_pb();fm_ring(x0,y0,26-w*12,R[1],.5+.5*w);fm_pe();}
        if(_up){if(_w3)w3_up(_f.hx,_f.hy);fm_glow(_f.hx,_f.hy-16,10,R[1],.6);fm_pb();fm_dot(_f.hx,_f.hy-16,R,2,1);fm_pe();}
        return;}
    var u=clamp(_f.pulse/.4,0,1),a=1-u,tz=floor(_t*30);
    if(_g){fm_pb();fm_disc(x0,y0,10,c_black,.35*a);
        fm_ring(x0,y0,14+u*8,R[0],a);fm_ring(x0,y0,15+u*8,R[1],a);fm_ring(x0,y0,26+u*14,R[1],.7*a);fm_ring(x0,y0,27+u*14,R[2],.5*a);
        fm_swarm(fm_nv_ring_pts(x0,y0,20+u*10,24,sd,12),x0,y0,2,_t,a,sd);fm_pe();}
    if(!_up)return;
    if(_w3)w3_up(x0,y0);
    for(var k=0;k<4;k++)fm_glow(x0,y0-20-k*42,30,R[1],.4*a);
    fm_pb();
    if(u<.6){fm_nv_bolt(x0,y0,190,R,sd+tz,a);fm_nv_bolt(x0+(fm_h(tz,sd)-.5)*6,y0,190,R,sd+tz+3,.6*a);
        var by=y0-60-fm_h(tz,sd+1)*60,bx=x0+(fm_h(3,sd+tz)-.5)*8;fm_line(bx,by,bx+(fm_h(tz,sd+2)<.5 ? -16 : 16),by+10,R[1],a);}
    fm_gs_star(x0,y0-10,R,u);fm_pe();
}
/// Rammwind: the gust as a crescent of air with streaks behind it; the thrown enemy draws a bright line over the
/// ground from where it was grabbed, streaks fly behind it, a small flash on everyone it strikes; a ring where it lands.
function fm_gs_draw_ram(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(3),sd=_f.seed,a=fm_fade(_f,.03,.25),fl=_f.pulse<.3 ? 1-_f.pulse/.3 : 0,dx=lengthdir_x(1,_f.dir),dy=lengthdir_y(1,_f.dir);
    if(_g){fm_pb();
        if(_f.st==1 || _f.st==2){var ex=_f.st==1 ? _f.x : _f.px,ey=_f.st==1 ? _f.y : _f.py;
            for(var s=0;s<4;s++)fm_bold(lerp(_f.gx,ex,s/4),lerp(_f.gy,ey,s/4),lerp(_f.gx,ex,(s+1)/4),lerp(_f.gy,ey,(s+1)/4),R,0,(.25+.2*s)*a);
            if(_f.st==2 && fl>0){fm_ring(_f.px,_f.py,10+(1-fl)*22,R[0],fl);fm_ring(_f.px,_f.py,11+(1-fl)*22,R[1],fl);fm_swarm(fm_nv_ring_pts(_f.px,_f.py,10+(1-fl)*22,20,sd,8),_f.px,_f.py,3,_t,fl,sd);}}
        for(var i=0;i<array_length(_f.bumps);i++){var b=_f.bumps[i],u=b.age/.25;fm_ring(b.x,b.y,5+u*10,R[1],1-u);}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_glow(_f.x,_f.y-12,10,R[1],.4*a);fm_pb();
        for(var i=-5;i<=5;i++){var ang=_f.dir+i*13,px=_f.x-dx*6+lengthdir_x(9,ang),py=_f.y-12-dy*4+lengthdir_y(9,ang)*.6;fm_q(px,py,R[abs(i)<3 ? 0 : 1],a);fm_q(px-dx,py-dy*.6,R[1],.7*a);}
        for(var k=0;k<8;k++){var bk=6+fm_h(k,sd+floor(_t*20)*.01)*26,off=(fm_h(k+5,sd)-.5)*10;fm_q(_f.x-dx*bk-dy*off,_f.y-12-dy*bk*.6+dx*off*.6,R[1],(1-bk/34)*a);}
        fm_pe();return;}
    if(_f.st==1 && instance_exists(_f.e)){var e=_f.e;if(_w3)w3_up(e.x,e.y);fm_pb();
        for(var k=0;k<14;k++){var bk=8+fm_h(k,sd+floor(_t*24)*.01)*30,off=(fm_h(k+5,sd)-.5)*22;fm_q(e.x-dx*bk,e.y-14+off-dy*bk*.6,R[k<5 ? 0 : 1],(1-bk/40)*a);}
        fm_pe();}
    for(var i=0;i<array_length(_f.bumps);i++){var b=_f.bumps[i],u=b.age/.25;if(_w3)w3_up(b.x,b.y);fm_glow(b.x,b.y-12,12,R[1],.5*(1-u));fm_pb();fm_gs_star(b.x,b.y-12,R,u);fm_pe();}
    if(_f.st==3 && fl>0){if(_w3)w3_up(_f.px,_f.py);fm_pb();fm_gs_star(_f.px,_f.py-12,R,1-fl);fm_pe();}
}
/// Walzstein: a pressed track on the ground behind the ball and dust at its back; the ball of stone rolling; where it
/// stops it sinks a little and lies in rubble; it crumbles at the end.
function fm_gs_draw_roll(_f,_t,_w3,_g,_up) {
    var C=fm_geschoss_cfg(),R=fm_ramp(4),sd=_f.seed,rr=_f.rr,a=_f.st==2 ? clamp(1-_f.t/.4,0,1) : min(1,_f.age/.1),x0=_f.x,y0=_f.y,dx=lengthdir_x(1,_f.dir),dy=lengthdir_y(1,_f.dir);
    if(_g){fm_pb();
        var m=max(1,floor(point_distance(_f.sx,_f.sy,x0,y0)/8)),ta=(_f.st==0 ? .16 : .16*clamp(1-_f.t/C.roll_rock_s,0,1))*a;
        for(var i=0;i<m;i++)fm_disc(lerp(_f.sx,x0,i/m),lerp(_f.sy,y0,i/m),rr*.55,c_black,ta);
        fm_disc(x0,y0+2,rr*.9,c_black,.3*a);
        if(_f.st==0)for(var k=0;k<10;k++){var bk=fm_h(k,sd+floor(_t*14)*.01)*26,off=(fm_h(k+3,sd)-.5)*rr*1.6;fm_q(x0-dx*(rr*.6+bk)-dy*off,y0-dy*(rr*.6+bk)+dx*off,R[k<4 ? 1 : 2],(1-bk/28)*a);}
        if(_f.st==1 && _f.t<.3){var u=_f.t/.3;fm_ring(x0,y0,rr+u*14,R[1],1-u);fm_ring(x0,y0,rr+1+u*14,R[2],1-u);}
        fm_pe();}
    if(!_up)return;
    if(_w3)w3_up(x0,y0);fm_pb();
    var hop=_f.st==0 ? abs(sin(_f.spin*1.5))*1.5 : 0,sink=_f.st==0 ? 0 : 3;
    fm_gs_boulder(x0,y0-rr+3+sink-hop,rr,R,_f.spin,a);
    if(_f.st!=0)for(var k=0;k<7;k++){var ox=(fm_h(k,sd)-.5)*rr*2.4,oy=fm_h(k+4,sd)*4;fm_run(x0+ox-1,x0+ox+1,y0+2+oy,R[2],a);fm_q(x0+ox,y0+1+oy,R[1],a);fm_q(x0+ox+1,y0+3+oy,R[3],a);}
    if(_f.st==2){var u=_f.t/.4;for(var k=0;k<12;k++){var ox=(fm_h(k,sd+2)-.5)*rr*2,oy=-fm_h(k+7,sd)*rr*1.6;fm_q(x0+ox*(1+u),y0+oy+u*u*20,R[k<5 ? 1 : 2],1-u);}}
    fm_pe();
}
/// Pilgerlicht: the light as a golden core with its tail; a star where it strikes; the spark that comes back is
/// smaller and carries a small cross.
function fm_gs_draw_pilgrim(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(5),sd=_f.seed,fl=_f.pulse<.25 ? 1-_f.pulse/.25 : 0;
    if(_g && fl>0){fm_pb();fm_ring(_f.px,_f.py,6+(1-fl)*14,R[0],fl);fm_ring(_f.px,_f.py,7+(1-fl)*14,R[1],fl);fm_pe();}
    if(!_up)return;
    if(_f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_shot_draw(_f.x,_f.y-10,_f.dir,min(26,point_distance(_f.sx,_f.sy,_f.x,_f.y)),5,2,_t,sd);}
    if(_f.st==1){if(_w3)w3_up(_f.x,_f.y);fm_shot_draw(_f.x,_f.y-10,_f.dir,16,5,1,_t,sd);
        fm_pb();for(var s=2;s<=4;s++){var al=.95-s*.15;fm_q(_f.x-s,_f.y-10,R[1],al);fm_q(_f.x+s,_f.y-10,R[1],al);fm_q(_f.x,_f.y-10-s,R[1],al);fm_q(_f.x,_f.y-10+s,R[1],al);}fm_pe();}
    if(fl>0){if(_w3)w3_up(_f.px,_f.py);fm_glow(_f.px,_f.py-12,22,R[1],.6*fl);fm_pb();fm_gs_star(_f.px,_f.py-12,R,1-fl);fm_pe();}
}
/// Seelenfresser: a violet track on the ground; the maw: two jaws with fangs, hinged at the back, that open and shut
/// in the direction of its flight; darkness and smoke at the hinge. It grows with every bite and flashes as it bites.
function fm_gs_draw_maw(_f,_t,_w3,_g,_up) {
    var C=fm_geschoss_cfg(),R=fm_ramp(6),sd=_f.seed,a=fm_fade(_f,.05,.3),rr=round(C.maw_r+_f.bites*C.maw_grow),x0=_f.x,y0=_f.y,fl=_f.pulse<.2 ? 1-_f.pulse/.2 : 0;
    if(_g){fm_pb();
        for(var s=0;s<4;s++)fm_bold(lerp(_f.sx,x0,s/4),lerp(_f.sy,y0,s/4),lerp(_f.sx,x0,(s+1)/4),lerp(_f.sy,y0,(s+1)/4),R,0,(.15+.17*s)*a);
        fm_disc(x0,y0+2,rr*.8,c_black,.3*a);
        if(fl>0){fm_ring(x0,y0,rr+4+(1-fl)*8,R[1],fl*a);}
        fm_pe();}
    if(!_up)return;
    var cy=y0-max(12,round(rr*.7)),gape=_f.pulse<.12 ? 7 : 22+22*abs(sin(_t*13+sd)),ux=lengthdir_x(1,_f.dir),uy=lengthdir_y(1,_f.dir); // the jaws snap shut on every bite
    var bx=x0-ux*rr*.8,by=cy-uy*rr*.8,n=ceil(rr*2.4); // the hinge at its back
    if(_w3)w3_up(x0,y0);fm_glow(x0,cy,rr*1.6,R[1],(.3+.3*fl)*a);fm_pb();
    fm_disc(bx+ux*rr*.35,by+uy*rr*.35,rr*.42,R[3],.85*a); // the gullet: darkness at the hinge, smoke behind it
    fm_swarm(fm_nv_ring_pts(bx,by,rr*.55,14,sd,7),bx,by,6,_t,.8*a,sd);
    for(var j=-1;j<=1;j+=2){var nx=lengthdir_x(1,_f.dir+j*90),ny=lengthdir_y(1,_f.dir+j*90),tx=x0+lengthdir_x(rr*1.15,_f.dir+j*gape),ty=cy+lengthdir_y(rr*1.15,_f.dir+j*gape),mx=x0+lengthdir_x(rr*.95,_f.dir+j*(gape+75)),my=cy+lengthdir_y(rr*.95,_f.dir+j*(gape+75));
        for(var i=0;i<=n;i++){var u=i/n,v=1-u,px=v*v*bx+2*v*u*mx+u*u*tx,py=v*v*by+2*v*u*my+u*u*ty,th=1+round(2*sin(u*pi));
            for(var k=0;k<=th;k++)fm_q(px+nx*k,py+ny*k,k==th ? R[1] : (k==0 ? R[3] : R[2]),a); // a jaw: dark, with a light back
            if(u>.25 && (i mod max(3,round(n/6)))==2){var L=round(rr*(.2+.3*u)); // a fang, longer towards the tip
                for(var k=1;k<=L;k++){fm_q(px-nx*k,py-ny*k,k>L-2 ? R[0] : R[1],a);if(k<L*.6)fm_q(px-nx*k+ux,py-ny*k+uy,R[1],a);}}}}
    fm_pe();
}
