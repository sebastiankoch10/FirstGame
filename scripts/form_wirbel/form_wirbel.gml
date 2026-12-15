/// K62, form Wirbel (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Wirbel", concept board 08_wirbel.png):
/// something turns and strikes many times. Six abilities of their own share the budget of the form (catalog: for the
/// duration, every 0.25 s the damage D to everyone in the circle) and spend it differently:
///   Klingenkreisel (408, steel)   a top of blades dances at the target, drifts to the nearest enemy and strikes all near it
///   Feuerteufel (670, fire)       a narrow column of fire wanders by itself from enemy to enemy and drags a burning trail
///   Splitterrose (671, ice)       a rose of crystal turns at the target; every turn it shoots splinters out in curved arms, far beyond itself
///   Dynamo (672, lightning)       two poles circle the hero, a bar of lightning between them goes right through him and sweeps like a propeller
///   Felsenmonde (674, earth)      three rocks circle the strongest enemy, hammer on it and grind all that stands near it
///   Sternenreigen (675, light)    five stars circle high over the group; one after the other leaves the round and stoops on an enemy
/// Wind is the Klingenwirbel, Dunkelheit the Gravitationsbrunnen (scripts/abilities_v3, scripts/spell_v2). First
/// values, untested (fm_wirbel_cfg). Bosses are never staggered. Each hit marks the element (rx_mark through
/// apply_attack_damage); the shared element extras of the forms (fm_el_hit) are not added. Look: technique "Kern mit
/// Schwarm" (scripts/forms): rims, tracks and shadows flat on the ground under the figures; what turns stands upright.
function fm_wirbel_cfg() {
    static c={tick:.25,
        top_r:.7,top_part:1.3,top_speed:50,
        devil_r:.35,devil_speed:120,devil_part:1,devil_seek:260,devil_trail_s:2,devil_trail_w:10,devil_trail_tick:.5,devil_trail_part:.3,devil_burn_s:2,devil_burn_part:.1,
        rose_turn:.75,rose_arms:5,rose_step:27,rose_range:2.2,rose_max:230,rose_speed:260,rose_curl:70,rose_w:8,rose_part:2,rose_near:.4,rose_near_part:2.5,rose_chill:.6,rose_chill_boss:.85,rose_chill_s:1.5,
        dyn_spin:320,dyn_w:8,dyn_part:2.2,dyn_lock:.5,dyn_stun:.15,
        moon_n:3,moon_orbit:30,moon_spin:300,moon_part:1,moon_near:.6,moon_near_part:.6,moon_seek:220,
        reel_n:5,reel_orbit:40,reel_h:92,reel_first:.5,reel_fall:.25,reel_r:.5,reel_part:2.4,reel_reach:1.6};
    return c;
}
/// Casts the Wirbel of ability _sid at the place (_tx,_ty) of _target (fm_cast). (_x,_y): the hero, _el: element of
/// the entry (-1 steel). _v.duration: how long it turns, _v.radius: its circle. Returns the sound cue.
function fm_wirbel_cast(_sid,_el,_x,_y,_tx,_ty,_target,_v,_lv) {
    var C=fm_wirbel_cfg(),mode=fm_own(_sid) ? _el : -1,r=_v.radius,D=_v.damage,life=_v.duration,cue="skill_114"; // the form with a foreign element (tests, older states) stays the Klingenkreisel in that colour
    var f=fm_fx_add({kind:"wirbel",mode:mode,x:_tx,y:_ty,dmg:D,sid:_sid,lv:_lv,el:_el,r:r,life:life,dur:life+.35,t:0,st:0,pulse:9,next:.1,rot:0,pops:[]});
    switch(mode) {
        case 0:f.rr=max(14,r*C.devil_r);f.trail=[];f.goal=_target;f.seen=[];f.tnext=C.devil_trail_tick;f.lx=_tx;f.ly=_ty;f.dur=life+C.devil_trail_s+.35;cue="fireball";break;
        case 1:f.shards=[];f.turn=.15;f.turns=0;f.rot0=point_direction(_x,_y,_tx,_ty);f.reach=min(r*C.rose_range,C.rose_max);f.dur=life+f.reach/C.rose_speed+.35;cue="ice";break; // one arm of the first turn points straight away from the hero
        case 2:f.x=_x;f.y=_y;f.lock=[];f.rot=point_direction(_x,_y,_tx,_ty);cue="lightning";break;
        case 4:{var S=fm_strong(_tx,_ty,C.moon_seek);f.e=array_length(S)>0 ? S[0][1] : _target;f.x=f.e.x;f.y=f.e.y;cue="heavy_ring";break;}
        case 5:{f.stars=[];for(var i=0;i<C.reel_n;i++)array_push(f.stars,{a:i*360/C.reel_n,st:0,t:0,x:_tx,y:_ty,sx:_tx,sy:_ty,gx:_tx,gy:_ty,land:0});
            f.k=0;f.gap=max(.1,(life-C.reel_first-C.reel_fall)/max(1,C.reel_n-1));f.nextstar=C.reel_first;f.struck=[];f.dur=life+.6;cue="skill_113";break;}
    }
    return cue;
}
/// One simulation step of a whirl (fm_fx_step). t: its own time, pulse: the time since its last hit, for the pictures.
function fm_wirbel_step(_f,_dt) {
    var C=fm_wirbel_cfg(),pl=ObjectPlayer;if(!instance_exists(pl))return;
    _f.t+=_dt;_f.pulse+=_dt;
    for(var i=array_length(_f.pops)-1;i>=0;i--){_f.pops[i].age+=_dt;if(_f.pops[i].age>.3)array_delete(_f.pops,i,1);}
    switch(_f.mode) {
        case 0:fm_wb_devil(_f,_dt,C);break;
        case 1:fm_wb_rose(_f,_dt,C);break;
        case 2:fm_wb_dynamo(_f,_dt,C,pl);break;
        case 4:fm_wb_moons(_f,_dt,C);break;
        case 5:fm_wb_reel(_f,_dt,C);break;
        default:fm_wb_top(_f,_dt,C);break;
    }
    if(_f.pulse==0)light_own(_f.x,_f.y,_f.r*1.2,fm_col(_f.el,1),.5,.2); // a flash of light with every hit
}
/// Klingenkreisel: drifts to the nearest enemy round it and strikes everyone in its circle every tick.
function fm_wb_top(_f,_dt,_C) {
    if(_f.t>=_f.life){_f.st=1;return;}
    var T=spell_targets(_f.x,_f.y-10,_f.r*2),best=noone,bd=1000000;
    for(var i=0;i<array_length(T);i++){var dd=point_distance(T[i].x,T[i].y,_f.x,_f.y);if(dd<bd){bd=dd;best=T[i];}}
    if(instance_exists(best) && bd>4){var stp=min(bd,_C.top_speed*_dt),a=point_direction(_f.x,_f.y,best.x,best.y);_f.x+=lengthdir_x(stp,a);_f.y+=lengthdir_y(stp,a);}
    _f.rot+=900*_dt;
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.tick;_f.pulse=0;spell_v2_area(_f.x,_f.y-10,_f.r*_C.top_r,max(1,_f.dmg*_C.top_part),_f.sid,_f.lv);
}
function fm_wb_burn(_e,_dmg,_f,_C) {
    if(spell_v2_hit(_e,max(1,_dmg),_f.sid,_f.lv) && instance_exists(_e)){_e.burn_time=max(_e.burn_time,round(_C.devil_burn_s*room_speed));_e.burn_dps=max(_e.burn_dps,_f.dmg*_C.devil_burn_part);_e.burn_spell_id=_f.sid;_e.burn_quiet=true;}
}
function fm_wb_chill(_e,_C) {
    _e.slow_factor=min(_e.slow_time>0 ? _e.slow_factor : 1,boss_is_actor(_e) ? _C.rose_chill_boss : _C.rose_chill);_e.slow_time=max(_e.slow_time,round(_C.rose_chill_s*room_speed));
}
/// Feuerteufel: wanders to the nearest enemy it has not been at lately, then to the next; who it touches is struck
/// every tick and burns. Behind it lies its trail (pieces [x0, y0, x1, y1, age]): it burns on for a while and strikes
/// who stands on it. The trail outlives the devil.
function fm_wb_devil(_f,_dt,_C) {
    for(var i=array_length(_f.trail)-1;i>=0;i--){_f.trail[i][4]+=_dt;if(_f.trail[i][4]>_C.devil_trail_s)array_delete(_f.trail,i,1);}
    _f.tnext-=_dt;
    if(_f.tnext<=0){_f.tnext+=_C.devil_trail_tick;var hit=[];
        for(var i=0;i<array_length(_f.trail);i++){var s=_f.trail[i],T=fm_st_seg(s[0],s[1],s[2],s[3],_C.devil_trail_w);
            for(var k=0;k<array_length(T);k++){var e=T[k];if(array_contains(hit,e.id))continue;
                array_push(hit,e.id);fm_wb_burn(e,_f.dmg*_C.devil_trail_part,_f,_C);}}}
    if(_f.t>=_f.life){_f.st=1;if(array_length(_f.trail)==0)_f.dur=min(_f.dur,_f.age+.3);return;}
    if(!instance_exists(_f.goal) || _f.goal.hp<=0 || point_distance(_f.x,_f.y,_f.goal.x,_f.goal.y)<8){
        if(instance_exists(_f.goal)){array_push(_f.seen,_f.goal.id);if(array_length(_f.seen)>3)array_delete(_f.seen,0,1);}
        _f.goal=fm_kt_next(_f.x,_f.y,_C.devil_seek,_f.seen);
        if(!instance_exists(_f.goal) && array_length(_f.seen)>0){_f.seen=[];_f.goal=fm_kt_next(_f.x,_f.y,_C.devil_seek,_f.seen);}}
    if(instance_exists(_f.goal)){var dd=point_distance(_f.x,_f.y,_f.goal.x,_f.goal.y),stp=min(dd,_C.devil_speed*_dt),a=point_direction(_f.x,_f.y,_f.goal.x,_f.goal.y);_f.x+=lengthdir_x(stp,a);_f.y+=lengthdir_y(stp,a);}
    if(point_distance(_f.x,_f.y,_f.lx,_f.ly)>=12){array_push(_f.trail,[_f.lx,_f.ly,_f.x,_f.y,0]);_f.lx=_f.x;_f.ly=_f.y;}
    _f.rot+=700*_dt;
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.tick;_f.pulse=0;var T2=spell_targets(_f.x,_f.y-10,_f.rr);for(var i=0;i<array_length(T2);i++)fm_wb_burn(T2[i],_f.dmg*_C.devil_part,_f,_C);
}
/// Splitterrose: turns at its place; every turn it strikes and slows who stands at it and shoots one splinter per arm
/// from its rim. A splinter flies out in a curve, far beyond the rose, and strikes and slows everyone on its way once.
/// The splinters outlive the rose.
function fm_wb_rose(_f,_dt,_C) {
    for(var i=array_length(_f.shards)-1;i>=0;i--){var s=_f.shards[i],stp=_C.rose_speed*_dt;s.dir+=_C.rose_curl*_dt;
        var nx=s.x+lengthdir_x(stp,s.dir),ny=s.y+lengthdir_y(stp,s.dir),T=fm_st_seg(s.x,s.y,nx,ny,_C.rose_w);
        for(var k=0;k<array_length(T);k++){var e=T[k];if(array_contains(s.hit,e.id))continue;
            array_push(s.hit,e.id);
            if(spell_v2_hit(e,max(1,_f.dmg*_C.rose_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0)fm_wb_chill(e,_C);}
        s.x=nx;s.y=ny;s.way+=stp;if(s.way>=_f.reach)array_delete(_f.shards,i,1);}
    if(_f.t>=_f.life){_f.st=1;if(array_length(_f.shards)==0)_f.dur=min(_f.dur,_f.age+.3);return;}
    _f.rot+=360/_C.rose_turn*_dt;
    _f.turn-=_dt;if(_f.turn>0)return;
    var base=_f.rot0+_f.turns*_C.rose_step; // every turn the arms stand a little further round: no place stays spared
    _f.turn+=_C.rose_turn;_f.turns++;_f.pulse=0;fg_sfx("e_ice_hit");
    var rim=_f.r*_C.rose_near,skip=[],T0=spell_targets(_f.x,_f.y-10,rim);
    for(var i=0;i<array_length(T0);i++){var e0=T0[i];array_push(skip,e0.id); // who stands at the rose takes its turn, not every splinter as well
        if(spell_v2_hit(e0,max(1,_f.dmg*_C.rose_near_part),_f.sid,_f.lv) && instance_exists(e0) && e0.hp>0)fm_wb_chill(e0,_C);}
    for(var k=0;k<_C.rose_arms;k++){var a=base+k*360/_C.rose_arms,h=[];array_copy(h,0,skip,0,array_length(skip));
        array_push(_f.shards,{x:_f.x+lengthdir_x(rim,a),y:_f.y+lengthdir_y(rim,a),dir:a,way:rim,hit:h});}
}
/// Dynamo: stays on the hero and turns. Who the bar between its poles sweeps over is struck, the same enemy again
/// only after a moment (lock: [id, until]); normal enemies twitch.
function fm_wb_dynamo(_f,_dt,_C,_pl) {
    _f.x=_pl.x;_f.y=_pl.y;
    for(var i=array_length(_f.lock)-1;i>=0;i--)if(_f.lock[i][1]<=_f.t)array_delete(_f.lock,i,1);
    if(_f.t>=_f.life){_f.st=1;return;}
    _f.rot+=_C.dyn_spin*_dt;
    var dx=lengthdir_x(_f.r,_f.rot),dy=lengthdir_y(_f.r,_f.rot),T=fm_st_seg(_f.x+dx,_f.y+dy,_f.x-dx,_f.y-dy,_C.dyn_w);
    for(var i=0;i<array_length(T);i++){var e=T[i],locked=false;
        for(var k=0;k<array_length(_f.lock);k++)if(_f.lock[k][0]==e.id){locked=true;break;}
        if(locked)continue;
        array_push(_f.lock,[e.id,_f.t+_C.dyn_lock]);_f.pulse=0;array_push(_f.pops,{x:e.x,y:e.y,age:0});
        if(spell_v2_hit(e,max(1,_f.dmg*_C.dyn_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e)){e.hit_stun=max(e.hit_stun,_C.dyn_stun);e.shock_time=max(e.shock_time,round(_C.dyn_stun*room_speed));}}
}
/// Felsenmonde: stay on the strongest enemy round the place and follow it; when it dies they fly to the next
/// strongest. Every tick they hammer on it and grind everyone else near it.
function fm_wb_moons(_f,_dt,_C) {
    if(_f.t>=_f.life){_f.st=1;return;}
    if(!instance_exists(_f.e) || _f.e.hp<=0){var S=fm_strong(_f.x,_f.y,_C.moon_seek);_f.e=array_length(S)>0 ? S[0][1] : noone;}
    if(instance_exists(_f.e)){var dd=point_distance(_f.x,_f.y,_f.e.x,_f.e.y),stp=min(dd,max(dd*8,300)*_dt),a=point_direction(_f.x,_f.y,_f.e.x,_f.e.y);_f.x+=lengthdir_x(stp,a);_f.y+=lengthdir_y(stp,a);}
    _f.rot+=_C.moon_spin*_dt;
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.tick;_f.pulse=0;
    var me=noone;if(instance_exists(_f.e) && point_distance(_f.x,_f.y,_f.e.x,_f.e.y)<30){me=_f.e.id;spell_v2_hit(_f.e,max(1,_f.dmg*_C.moon_part),_f.sid,_f.lv);}
    var T=spell_targets(_f.x,_f.y-10,_f.r*_C.moon_near);for(var i=0;i<array_length(T);i++)if(T[i].id!=me)spell_v2_hit(T[i],max(1,_f.dmg*_C.moon_near_part),_f.sid,_f.lv);
}
/// Sternenreigen: the stars circle (st 0); in even steps the next one leaves the round (st 1) for the enemy nearest
/// to the middle that no star of this round has struck yet, and strikes everyone where it lands (st 2).
function fm_wb_reel(_f,_dt,_C) {
    _f.rot+=90*_dt;
    var live=false;
    for(var i=0;i<array_length(_f.stars);i++){var s=_f.stars[i];if(s.st==2)continue;
        live=true;
        if(s.st==0){s.x=_f.x+lengthdir_x(_C.reel_orbit,s.a+_f.rot);s.y=_f.y+lengthdir_y(_C.reel_orbit*.5,s.a+_f.rot);continue;}
        s.t+=_dt;if(s.t<_C.reel_fall)continue;
        s.st=2;s.land=_f.t;_f.pulse=0;array_push(_f.pops,{x:s.gx,y:s.gy,age:0});fg_sfx("e_light_hit");light_own(s.gx,s.gy,_f.r,fm_col(5,1),.8,.2);
        spell_v2_area(s.gx,s.gy-10,_f.r*_C.reel_r,max(1,_f.dmg*_C.reel_part),_f.sid,_f.lv);}
    if(!live){if(_f.st==0){_f.st=1;_f.dur=min(_f.dur,_f.age+.4);}return;}
    if(_f.k>=array_length(_f.stars))return;
    _f.nextstar-=_dt;if(_f.nextstar>0)return;
    _f.nextstar+=_f.gap;
    var T=spell_targets(_f.x,_f.y-10,_f.r*_C.reel_reach),best=noone,bd=1000000,any=noone,ad=1000000;
    for(var i=0;i<array_length(T);i++){var e=T[i],dd=point_distance(e.x,e.y,_f.x,_f.y);
        if(dd<ad){ad=dd;any=e;}
        if(!array_contains(_f.struck,e.id) && dd<bd){bd=dd;best=e;}}
    if(!instance_exists(best) && instance_exists(any)){best=any;_f.struck=[];} // everyone was struck once: the round starts anew
    var q=_f.stars[_f.k];_f.k++;q.st=1;q.t=0;q.sx=q.x;q.sy=q.y;
    if(instance_exists(best)){q.gx=best.x;q.gy=best.y;array_push(_f.struck,best.id);}
    else {q.gx=_f.x+lengthdir_x(20,q.a);q.gy=_f.y+lengthdir_y(14,q.a);}
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_wirbel_text(_sid,_v) {
    var C=fm_wirbel_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,out="\nWirkdauer: "+string_format(_v.duration,0,1)+" Sekunden";
    switch(el) {
        case 0:out+="\nFeuersaeule: "+string(max(1,round(D*C.devil_part)))+" alle "+string(C.tick)+" Sekunden | Spur: "+string(max(1,round(D*C.devil_trail_part)))+" je halbe Sekunde, brennt "+string(C.devil_trail_s)+" Sekunden";break;
        case 1:out+="\nSplitter: "+string(max(1,round(D*C.rose_part)))+" fuer jeden auf seiner Bahn, "+string(C.rose_arms)+" je Umdrehung | An der Rose: "+string(max(1,round(D*C.rose_near_part)));break;
        case 2:out+="\nJeder Durchgang des Balkens: "+string(max(1,round(D*C.dyn_part)));break;
        case 4:out+="\nDer Staerkste: "+string(max(1,round(D*C.moon_part)))+" alle "+string(C.tick)+" Sekunden | Ringsum: "+string(max(1,round(D*C.moon_near_part)));break;
        case 5:out+="\n"+string(C.reel_n)+" Sterne, je "+string(max(1,round(D*C.reel_part)));break;
        default:out+="\nTreffer: "+string(max(1,round(D*C.top_part)))+" alle "+string(C.tick)+" Sekunden";break;
    }
    return out;
}

// ---------------- pictures ----------------
/// Draws one whirl (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_wirbel_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 0:fm_wb_draw_devil(_f,_t,_w3,g,up);break;
        case 1:fm_wb_draw_rose(_f,_t,_w3,g,up);break;
        case 2:fm_wb_draw_dynamo(_f,_t,_w3,g,up);break;
        case 4:fm_wb_draw_moons(_f,_t,_w3,g,up);break;
        case 5:fm_wb_draw_reel(_f,_t,_w3,g,up);break;
        default:fm_wb_draw_top(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// Klingenkreisel: the rim of its circle and short scratches that run round on the ground; the top itself: a bright
/// spindle with four blades that turn round it.
function fm_wb_draw_top(_f,_t,_w3,_g,_up) {
    var C=fm_wirbel_cfg(),R=fm_ramp(_f.el),a=fm_fade(_f,.1,.3),cx=_f.x,cy=_f.y,rr=_f.r*C.top_r,hot=_f.pulse<.12 ? 1-_f.pulse/.12 : 0;
    if(_g){fm_pb();fm_ring(cx,cy,rr,R[2],(.4+.4*hot)*a);fm_ring(cx,cy,rr-1,R[3],.3*a);
        for(var k=0;k<3;k++){var a0=_f.rot*.6+k*120;fm_ring(cx,cy,rr*.62,R[1],.55*a,a0,a0+50);fm_ring(cx,cy,rr*.32,R[2],.45*a,a0+60,a0+110);}
        for(var yy=-2;yy<=2;yy++){var hw=round(9*sqrt(1-sqr(yy/3)));fm_run(cx-hw,cx+hw,cy+yy,c_black,.3*a);}
        fm_pe();}
    if(!_up)return;
    var wx=cx+round(sin(_t*5)*2),L=[];
    for(var k=0;k<4;k++){var ang=_f.rot+k*90;array_push(L,[wx+lengthdir_x(11,ang),lengthdir_y(4,ang),ang]);}
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    if(_w3)w3_up(cx,cy);fm_glow(wx,cy-12,16,R[1],.3*a);fm_pb();
    for(var k=0;k<2;k++)fm_nv_blade(L[k][0],cy-11+L[k][1],L[k][2],R,a);
    for(var k=0;k<20;k++)fm_q(wx,cy-2-k,R[k<14 ? 0 : 1],a);
    fm_q(wx-1,cy-12,R[1],a);fm_q(wx+1,cy-12,R[1],a);fm_q(wx-1,cy-11,R[2],a);fm_q(wx+1,cy-11,R[2],a);fm_q(wx,cy-1,R[0],a);fm_q(wx,cy,R[2],a);
    for(var k=2;k<4;k++)fm_nv_blade(L[k][0],cy-11+L[k][1],L[k][2],R,a);
    fm_pe();
}
/// Feuerteufel: its trail glows on the ground and flames stand on it; the devil itself is a narrow tall column of
/// flames with sparks that wind up round it.
function fm_wb_draw_devil(_f,_t,_w3,_g,_up) {
    var C=fm_wirbel_cfg(),R=fm_ramp(0),sd=_f.seed,a=fm_fade(_f,.1,.3),alive=_f.st==0,n=array_length(_f.trail);
    if(_g){fm_pb();
        for(var i=0;i<n;i++){var s=_f.trail[i],ta=clamp((C.devil_trail_s-s[4])/.4,0,1)*a;
            fm_line(s[0],s[1]+1,s[2],s[3]+1,c_black,.4*ta);fm_line(s[0],s[1],s[2],s[3],R[2],.8*ta);fm_line(s[0],s[1]-1,s[2],s[3]-1,R[3],.6*ta);
            for(var k=0;k<3;k++){var u=fm_h(k+i*7,sd+floor(_t*8)*.01);fm_q(lerp(s[0],s[2],u)+(fm_h(k+i*7+3,sd)-.5)*8,lerp(s[1],s[3],u)+(fm_h(k+i*7+5,sd)-.5)*6,R[1],.8*ta);}}
        if(alive){fm_ring(_f.x,_f.y,_f.rr,R[2],.5*a);fm_disc(_f.x,_f.y,_f.rr*.5,c_black,.25*a);}
        fm_pe();}
    if(!_up)return;
    var L=[];for(var i=0;i<n;i+=max(1,ceil(n/26)))array_push(L,[(_f.trail[i][0]+_f.trail[i][2])*.5,(_f.trail[i][1]+_f.trail[i][3])*.5,i,clamp((C.devil_trail_s-_f.trail[i][4])/.4,0,1)]);
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<array_length(L);i++){var p=L[i];if(_w3)w3_up(p[0],p[1]);fm_pb();fm_fl_flame(p[0],p[1],7+fm_h(p[2],sd)*6,R,_t,sd+p[2],p[3]*a);fm_pe();}
    if(!alive)return;
    if(_w3)w3_up(_f.x,_f.y);fm_glow(_f.x,_f.y-22,26,R[1],.45*a);fm_pb();
    for(var k=0;k<4;k++)fm_fl_flame(_f.x+round(sin(_t*9+k*1.7)*(4-k)),_f.y-k*11,22-k*3,R,_t,sd+k,a);
    for(var k=0;k<30;k++){var u=frac(k/30+_t*.9),ang=_f.rot+k*47,w=(1-u)*(_f.rr*.6)+2;fm_q(_f.x+lengthdir_x(w,ang),_f.y-4-u*52+lengthdir_y(w,ang)*.3,R[u<.4 ? 0 : (u<.75 ? 1 : 2)],(1-u*.6)*a);}
    fm_pe();
}
/// Splitterrose: a pale ring on the ground at its rim and the short tracks of the splinters; the rose: a tall crystal
/// with a turning wreath of petals; every splinter a small bright sliver that flies low over the ground.
function fm_wb_draw_rose(_f,_t,_w3,_g,_up) {
    var C=fm_wirbel_cfg(),R=fm_ramp(1),sd=_f.seed,a=fm_fade(_f,.1,.3),alive=_f.st==0,cx=_f.x,cy=_f.y,rim=_f.r*C.rose_near,hot=_f.pulse<.15 ? 1-_f.pulse/.15 : 0;
    if(_g){fm_pb();
        if(alive){fm_ring(cx,cy,rim,R[2],(.45+.4*hot)*a);fm_ring(cx,cy,rim-1,R[3],.3*a);
            for(var i=0;i<16;i++){var ang=fm_h(i,sd)*360,r2=rim*sqrt(fm_h(i+16,sd));fm_q(cx+lengthdir_x(r2,ang),cy+lengthdir_y(r2,ang),R[fm_h(i,sd+floor(_t*5)*.01)<.2 ? 0 : 1],.5*a);}}
        for(var i=0;i<array_length(_f.shards);i++){var s=_f.shards[i];for(var k=1;k<7;k++)fm_q(s.x-lengthdir_x(k*2,s.dir),s.y-lengthdir_y(k*2,s.dir),R[k<3 ? 1 : 2],(1-k/7)*.6);}
        fm_pe();}
    if(!_up)return;
    if(alive){var L=[];for(var k=0;k<6;k++){var ang=_f.rot+k*60;array_push(L,[cx+lengthdir_x(9,ang),cy+lengthdir_y(4,ang),k]);}
        array_sort(L,function(_p,_q){return _p[1]-_q[1];});
        if(_w3)w3_up(cx,cy);fm_glow(cx,cy-12,20,R[1],(.25+.35*hot)*a);fm_pb();
        for(var k=0;k<3;k++)fm_fl_shard(L[k][0],L[k][1],11+fm_h(L[k][2],sd)*4,R,sd+L[k][2],a);
        fm_fl_shard(cx,cy,24,R,sd+9,a);
        for(var k=3;k<6;k++)fm_fl_shard(L[k][0],L[k][1],11+fm_h(L[k][2],sd)*4,R,sd+L[k][2],a);
        fm_pe();}
    for(var i=0;i<array_length(_f.shards);i++){var s=_f.shards[i],dx=lengthdir_x(1,s.dir),dy=lengthdir_y(1,s.dir)*.6;
        if(_w3)w3_up(s.x,s.y);fm_pb();for(var k=0;k<6;k++)fm_q(s.x-dx*k,s.y-9-dy*k,R[k<2 ? 0 : (k<4 ? 1 : 2)],1-k/8);fm_q(s.x-dx,s.y-10-dy,R[1],.9);fm_pe();}
}
/// Dynamo: the rim of its circle and the shadow of the bar on the ground; the two poles as bright balls, the bar as a
/// jagged bolt between them; a star where it strikes.
function fm_wb_draw_dynamo(_f,_t,_w3,_g,_up) {
    var C=fm_wirbel_cfg(),R=fm_ramp(2),sd=_f.seed,a=fm_fade(_f,.1,.3),cx=_f.x,cy=_f.y,dx=lengthdir_x(_f.r,_f.rot),dy=lengthdir_y(_f.r,_f.rot),hot=_f.pulse<.15 ? 1-_f.pulse/.15 : 0;
    if(_g){fm_pb();fm_ring(cx,cy,_f.r,R[2],(.35+.3*hot)*a);fm_ring(cx,cy,_f.r-1,R[3],.25*a);
        fm_line(cx+dx,cy+dy,cx-dx,cy-dy,R[3],.45*a);fm_line(cx+dx,cy+dy+1,cx-dx,cy-dy+1,c_black,.25*a);
        fm_disc(cx+dx,cy+dy,3,c_black,.3*a);fm_disc(cx-dx,cy-dy,3,c_black,.3*a);
        for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i],u=p.age/.3;fm_ring(p.x,p.y,4+u*12,R[0],(1-u)*.9);}
        fm_pe();}
    if(!_up || _f.st!=0)return;
    fm_st_zag(cx+dx,cy+dy,cx-dx,cy-dy,R,1,14,sd,floor(_t*18),a,_w3);
    for(var k=-1;k<=1;k+=2){var px=cx+dx*k,py=cy+dy*k;if(_w3)w3_up(px,py);fm_glow(px,py-14,12,R[1],.6*a);fm_pb();fm_dot(px,py-14,R,3,a);
        for(var i=0;i<4;i++){var tw=fm_h(i+k,sd+floor(_t*12)*.01);fm_q(px+(tw-.5)*12,py-14+(fm_h(i+k+4,sd+floor(_t*12)*.01)-.5)*12,R[0],.8*a);}
        fm_pe();}
    fm_kt_pops(_f,R,_w3);
}
/// Felsenmonde: the rim of what they grind and the shadows of the rocks on the ground, dust round the place; three
/// rocks that circle their enemy and close in on it with every blow.
function fm_wb_draw_moons(_f,_t,_w3,_g,_up) {
    var C=fm_wirbel_cfg(),R=fm_ramp(4),sd=_f.seed,a=fm_fade(_f,.1,.3),cx=_f.x,cy=_f.y,hot=_f.pulse<.12 ? 1-_f.pulse/.12 : 0,orb=C.moon_orbit*(1-.45*hot),near=_f.r*C.moon_near;
    if(_g){fm_pb();fm_ring(cx,cy,near,R[2],(.35+.35*hot)*a);fm_ring(cx,cy,near-1,R[3],.3*a);
        for(var i=0;i<80;i++){var ang=i*4.5;fm_q(cx+lengthdir_x(C.moon_orbit,ang),cy+lengthdir_y(C.moon_orbit*.5,ang),R[1],.55*a);} // the path of the moons, a solid line as on the concept image
        for(var k=0;k<C.moon_n;k++){var ang=_f.rot+k*360/C.moon_n;fm_disc(cx+lengthdir_x(orb,ang),cy+lengthdir_y(orb*.5,ang),5,c_black,.3*a);}
        for(var i=0;i<24;i++){var ang=fm_h(i,sd+floor(_t*6)*.01)*360,r2=near*sqrt(fm_h(i+24,sd+floor(_t*6)*.01));fm_q(cx+lengthdir_x(r2,ang),cy+lengthdir_y(r2,ang),R[i mod 2 ? 2 : 3],.5*a);}
        fm_pe();}
    if(!_up || _f.st!=0)return;
    var L=[];for(var k=0;k<C.moon_n;k++){var ang=_f.rot+k*360/C.moon_n;array_push(L,[cx+lengthdir_x(orb,ang),cy+lengthdir_y(orb*.5,ang),k]);}
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var k=0;k<array_length(L);k++){var p=L[k];if(_w3)w3_up(p[0],p[1]);fm_pb();fm_gs_boulder(p[0],p[1]-20-sin(_t*6+p[2]*2)*3,8,R,_t*7+p[2],a);fm_pe();}
    if(hot>0){if(_w3)w3_up(cx,cy);fm_pb();for(var i=0;i<8;i++){var ang=i*45+fm_h(i,sd)*20;fm_q(cx+lengthdir_x(8+(1-hot)*14,ang),cy-16+lengthdir_y(8+(1-hot)*14,ang)*.7,R[i mod 2],hot);}fm_pe();}
}
/// One star of the Sternenreigen with its middle at (_x,_y): a bright core with four rays (inside fm_pb/fm_pe).
function fm_wb_star(_x,_y,_R,_s,_a) {
    fm_q(_x,_y,_R[0],_a);
    for(var k=1;k<=_s;k++){var c=_R[k<2 ? 0 : 1],al=(1-k/(_s+1)*.6)*_a;fm_q(_x+k,_y,c,al);fm_q(_x-k,_y,c,al);fm_q(_x,_y+k,c,al);fm_q(_x,_y-k,c,al);}
    fm_q(_x+1,_y+1,_R[1],.7*_a);fm_q(_x-1,_y+1,_R[1],.7*_a);fm_q(_x+1,_y-1,_R[1],.7*_a);fm_q(_x-1,_y-1,_R[1],.7*_a);
}
/// Sternenreigen: a faint round on the ground under the stars and a ring that closes where the next one will land;
/// the stars circle high up; one after the other shoots down with a bright tail; a flash and a ring where it lands.
function fm_wb_draw_reel(_f,_t,_w3,_g,_up) {
    var C=fm_wirbel_cfg(),R=fm_ramp(5),sd=_f.seed,a=fm_fade(_f,.15,.3),cx=_f.x,cy=_f.y,hit=_f.r*C.reel_r;
    if(_g){fm_pb();if(_f.st==0)fm_ring(cx,cy,C.reel_orbit,R[2],.3*a);
        for(var i=0;i<array_length(_f.stars);i++){var s=_f.stars[i];
            if(s.st==1){var u=clamp(s.t/C.reel_fall,0,1);fm_ring(s.gx,s.gy,hit*(1.3-.3*u),R[1],(.3+.6*u)*a);}
            else if(s.st==2){var v=(_f.t-s.land)/.35;if(v<1){fm_ring(s.gx,s.gy,hit*(.4+.6*v),R[0],1-v);fm_ring(s.gx,s.gy,hit*(.4+.6*v)+1,R[2],.7*(1-v));fm_disc(s.gx,s.gy,hit*.5*(1-v),R[1],.25*(1-v));}}}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.stars);i++){var s=_f.stars[i];
        if(s.st==0){var tw=.75+.25*sin(_t*6+i*2);if(_w3)w3_up(s.x,s.y);fm_glow(s.x,s.y-C.reel_h,9,R[1],.4*tw*a);fm_pb();fm_wb_star(s.x,s.y-C.reel_h,R,3,tw*a);fm_pe();}
        else if(s.st==1){var u=clamp(s.t/C.reel_fall,0,1),px=lerp(s.sx,s.gx,u),py=lerp(s.sy,s.gy,u),hh=(1-u*u)*C.reel_h+10;
            if(_w3)w3_up(px,py);fm_glow(px,py-hh,12,R[1],.6*a);fm_pb();fm_wb_star(px,py-hh,R,4,a);
            for(var k=1;k<8;k++)fm_q(lerp(px,s.sx,k*.035),py-hh-k*5,R[k<3 ? 0 : (k<6 ? 1 : 2)],(1-k/8)*a);
            fm_pe();}}
    fm_kt_pops(_f,R,_w3);
}
