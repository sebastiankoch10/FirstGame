/// K62, form Welle (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Welle", concept board 09_welle.png):
/// a front runs away from the hero and rolls over everything in its way. Eight abilities of their own share the
/// budget of the form (catalog: once the damage D to everyone the front reaches, in an arc of 100 degrees as far as
/// the radius) and spend it differently:
///   Doppelwoge (409, steel)       two fronts close behind each other
///   Flammenwoge (680, fire)       a slow wall of fire; behind it the ground glows and burns who follows
///   Erstarrte Woge (681, ice)     the wave rears up and freezes: who it caught is stuck in the ice until it breaks
///   Donnerschritt (682, bolt)     the front advances in four jumps, a row of bolts strikes at each
///   Mitreisser (683, wind)        the wave lifts normal enemies, carries them along and drops them all on one heap
///   Lawine (684, earth)           a front of rolling rocks that widens as it rolls; the rocks stay lying as rubble
///   Gnadenwoge (685, light)       runs out as damage and comes back as healing, more for every enemy it struck
///   Geisterritt (686, dark)       a row of shadow warriors storms ahead; each runs until it meets an enemy, strikes and fades
/// The Lawine replaces the Bebenschritt (deleted). First values, untested (fm_welle_cfg). Bosses are never frozen,
/// carried, staggered or pushed. Each hit marks the element (rx_mark through apply_attack_damage); the shared element
/// extras of the forms (fm_el_hit) are not added. Look: technique "Kern mit Schwarm" (scripts/forms): the fronts lie
/// flat on the ground under the figures as closed crescents; spray, flames, ice, bolts, rocks and warriors stand upright.
function fm_welle_cfg() {
    static c={span:50,run_s:.45,
        two_part:.55,two_gap:.18,
        fire_speed:110,fire_part:.6,fire_glow_s:2.5,fire_tick:.5,fire_tick_part:.1,fire_burn_s:2,fire_burn_part:.08,
        ice_part:.5,ice_s:2,ice_lock:6,ice_break:.5,ice_chill_boss:.85,ice_chill_s:2,
        step_n:4,step_gap:.22,step_part:1,step_stun:.25,
        gust_speed:380,gust_part:.4,gust_drop:.6,gust_stun:.5,gust_heap:14,gust_lift:16,
        rock_speed:240,rock_span0:14,rock_part:1,rock_stun:.3,rock_push:90,rock_s:3,rock_slow:.6,rock_slow_boss:.85,
        grace_part:.9,grace_back_s:.5,grace_heal:.2,grace_cap:2,
        ride_n:5,ride_more:3,ride_gap:26,ride_speed:300,ride_r:10,ride_part:1.4};
    return c;
}
/// The enemies a front touches on its way from distance _r0 to _r1 of its origin (_f.x,_f.y): inside the arc of _sp
/// degrees to both sides of its direction. Who stands on the place of the hero counts for every direction.
function fm_wl_sweep(_f,_r0,_r1,_sp) {
    var out=[],T=spell_targets(_f.x,_f.y-10,_r1+4);
    for(var i=0;i<array_length(T);i++){var e=T[i],dd=point_distance(_f.x,_f.y,e.x,e.y);
        if(dd>=_r0-e.contact_radius && dd<=_r1+e.contact_radius && (dd<24 || abs(angle_difference(point_direction(_f.x,_f.y,e.x,e.y),_f.dir))<=_sp))array_push(out,e);}
    return out;
}
/// The enemies the front reaches newly on that way: each only once per list _hit.
function fm_wl_new(_f,_r0,_r1,_sp,_hit) {
    var out=[],T=fm_wl_sweep(_f,_r0,_r1,_sp);
    for(var i=0;i<array_length(T);i++)if(!array_contains(_hit,T[i].id)){array_push(_hit,T[i].id);array_push(out,T[i]);}
    return out;
}
/// Casts the Welle of ability _sid from the hero (_x,_y) in the direction _aim (fm_cast). _el: element of the entry
/// (-1 steel), _v.radius: how far the front runs. Returns the sound cue.
function fm_welle_cast(_sid,_el,_x,_y,_aim,_v,_lv) {
    var C=fm_welle_cfg(),mode=fm_own(_sid) ? _el : -1,R=_v.radius,cue="nova_cast"; // the form with a foreign element (tests, older states) stays the Doppelwoge in that colour
    var f=fm_fx_add({kind:"welle",mode:mode,x:_x,y:_y,dir:_aim,r:R,span:C.span,dmg:_v.damage,sid:_sid,lv:_lv,el:_el,hit:[],t:0,st:0,rw:0,pulse:9,pops:[],dur:C.run_s+.3});
    switch(mode) {
        case 0:f.dur=R/C.fire_speed+C.fire_glow_s+.3;f.next=C.fire_tick;cue="fireball";break;
        case 1:f.caught=[];f.dur=C.run_s+C.ice_s+.5;cue="ice";break;
        case 2:f.k=0;f.next=.08;f.rows=[];f.dur=.08+C.step_n*C.step_gap+.4;cue="lightning";break;
        case 3:f.carried=[];f.hx=_x+lengthdir_x(R,_aim);f.hy=_y+lengthdir_y(R,_aim);f.dur=R/C.gust_speed+.5;break;
        case 4:f.next=0;f.dur=R/C.rock_speed+C.rock_s+.3;cue="heavy_ring";break;
        case 5:f.n=0;f.dur=C.run_s+C.grace_back_s+.3;cue="skill_113";break;
        case 6:{var n=C.ride_n+(_lv>=6 ? C.ride_more : 0);f.riders=[];
            for(var i=0;i<n;i++){var off=(i-(n-1)*.5)*C.ride_gap,sx=_x+lengthdir_x(off,_aim+90)+lengthdir_x(10,_aim),sy=_y+lengthdir_y(off,_aim+90)+lengthdir_y(10,_aim);
                array_push(f.riders,{x:sx,y:sy,sx:sx,sy:sy,way:0,st:0,t:0,seed:i});}
            f.dur=R/C.ride_speed+.5;cue="skill_114";break;}
        default:f.r2=0;f.hit2=[];f.dur=C.run_s+C.two_gap+.3;break;
    }
    return cue;
}
/// One simulation step of a wave (fm_fx_step). t: its own time, rw: how far its front has come, pulse: the time
/// since its last hit, for the pictures.
function fm_welle_step(_f,_dt) {
    var C=fm_welle_cfg(),pl=ObjectPlayer;if(!instance_exists(pl))return;
    _f.t+=_dt;_f.pulse+=_dt;
    for(var i=array_length(_f.pops)-1;i>=0;i--){_f.pops[i].age+=_dt;if(_f.pops[i].age>.3)array_delete(_f.pops,i,1);}
    switch(_f.mode) {
        case 0:fm_wl_fire(_f,_dt,C);break;
        case 1:fm_wl_ice(_f,_dt,C);break;
        case 2:fm_wl_thunder(_f,_dt,C);break;
        case 3:fm_wl_gust(_f,_dt,C);break;
        case 4:fm_wl_rocks(_f,_dt,C);break;
        case 5:fm_wl_grace(_f,_dt,C,pl);break;
        case 6:fm_wl_ride(_f,_dt,C);break;
        default:fm_wl_two(_f,_dt,C);break;
    }
}
/// Doppelwoge: the first front runs out; the second follows a moment later and strikes everyone once more.
function fm_wl_two(_f,_dt,_C) {
    var v=_f.r/_C.run_s,r0=_f.rw;
    if(_f.rw<_f.r){_f.rw=min(_f.r,_f.rw+v*_dt);var T=fm_wl_new(_f,r0,_f.rw,_f.span,_f.hit);
        for(var i=0;i<array_length(T);i++){_f.pulse=0;spell_v2_hit(T[i],max(1,_f.dmg*_C.two_part),_f.sid,_f.lv);}}
    if(_f.t<_C.two_gap || _f.r2>=_f.r)return;
    var q0=_f.r2;_f.r2=min(_f.r,_f.r2+v*_dt);var T2=fm_wl_new(_f,q0,_f.r2,_f.span,_f.hit2);
    for(var i=0;i<array_length(T2);i++){_f.pulse=0;spell_v2_hit(T2[i],max(1,_f.dmg*_C.two_part),_f.sid,_f.lv);}
}
function fm_wl_burn(_e,_dmg,_f,_C) {
    if(spell_v2_hit(_e,max(1,_dmg),_f.sid,_f.lv) && instance_exists(_e)){_e.burn_time=max(_e.burn_time,round(_C.fire_burn_s*room_speed));_e.burn_dps=max(_e.burn_dps,_f.dmg*_C.fire_burn_part);_e.burn_spell_id=_f.sid;_e.burn_quiet=true;}
}
/// How far from the origin the ground has stopped glowing: it glows for a while behind the wall.
function fm_wl_glow_in(_f,_C) {return max(0,_C.fire_speed*(_f.t-_C.fire_glow_s));}
/// Flammenwoge: the wall rolls slowly and strikes and sets alight who it reaches; the ground it passed glows on and
/// burns everyone who stands on it. The glow outlives the wall.
function fm_wl_fire(_f,_dt,_C) {
    var r0=_f.rw;
    if(_f.rw<_f.r){_f.rw=min(_f.r,_f.rw+_C.fire_speed*_dt);var T=fm_wl_new(_f,r0,_f.rw,_f.span,_f.hit);
        for(var i=0;i<array_length(T);i++){_f.pulse=0;fm_wl_burn(T[i],_f.dmg*_C.fire_part,_f,_C);}}
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.fire_tick;
    var inner=fm_wl_glow_in(_f,_C);if(inner>=_f.rw-12)return;
    var G=fm_wl_sweep(_f,inner,_f.rw-12,_f.span);for(var i=0;i<array_length(G);i++)fm_wl_burn(G[i],_f.dmg*_C.fire_tick_part,_f,_C);
}
/// Erstarrte Woge: the front runs out (st 0) and strikes; normal enemies it reaches freeze where they stand, a boss
/// is only slowed. It stands frozen (st 1) until the ice breaks (st 2): who was caught is struck once more.
function fm_wl_ice(_f,_dt,_C) {
    var now=global.round_seconds,r0=_f.rw;
    if(_f.st==0){_f.rw=min(_f.r,_f.rw+_f.r/_C.run_s*_dt);var T=fm_wl_new(_f,r0,_f.rw,_f.span,_f.hit);
        for(var i=0;i<array_length(T);i++){var e=T[i];_f.pulse=0;
            if(!spell_v2_hit(e,max(1,_f.dmg*_C.ice_part),_f.sid,_f.lv) || !instance_exists(e) || e.hp<=0)continue;
            if(boss_is_actor(e)){e.slow_factor=min(e.slow_time>0 ? e.slow_factor : 1,_C.ice_chill_boss);e.slow_time=max(e.slow_time,round(_C.ice_chill_s*room_speed));continue;}
            if(variable_instance_exists(e,"elem_freeze_lock") && now<e.elem_freeze_lock)continue; // it was frozen a moment ago
            var hold=_C.ice_s+(_f.r-_f.rw)/(_f.r/_C.run_s);e.elem_frozen_until=now+hold;e.elem_freeze_lock=now+_C.ice_lock;e.hit_stun=max(e.hit_stun,hold);array_push(_f.caught,e);}
        if(_f.rw>=_f.r){_f.st=1;_f.t=0;fg_sfx("e_ice_hit");}
        return;}
    if(_f.st!=1 || _f.t<_C.ice_s)return;
    _f.st=2;_f.pulse=0;_f.dur=_f.age+.4;fg_sfx("e_ice_big");
    for(var i=0;i<array_length(_f.caught);i++){var c=_f.caught[i];if(!instance_exists(c) || c.hp<=0)continue;
        array_push(_f.pops,{x:c.x,y:c.y,age:0});spell_v2_hit(c,max(1,_f.dmg*_C.ice_break),_f.sid,_f.lv);}
}
/// Donnerschritt: the front jumps step_n times, each time one band further out; a row of bolts strikes everyone in
/// that band (rows: the places of the bolts, for the picture). Normal enemies twitch.
function fm_wl_thunder(_f,_dt,_C) {
    for(var i=0;i<array_length(_f.rows);i++)_f.rows[i].age+=_dt;
    if(_f.k>=_C.step_n)return;
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.step_gap;var r0=_f.r*_f.k/_C.step_n;_f.k++;var r1=_f.r*_f.k/_C.step_n,row={r:(r0+r1)*.5,age:0,pts:[]},n=3+_f.k;_f.rw=r1;_f.pulse=0;
    for(var j=0;j<n;j++){var ang=_f.dir+(j/(n-1)-.5)*2*_f.span*.86;array_push(row.pts,[_f.x+lengthdir_x(row.r,ang),_f.y+lengthdir_y(row.r,ang)]);}
    array_push(_f.rows,row);fg_sfx("e_bolt_big");light_own(_f.x+lengthdir_x(row.r,_f.dir),_f.y+lengthdir_y(row.r,_f.dir),_f.r*.5,fm_col(2,1),.8,.2);
    var T=fm_wl_new(_f,r0,r1,_f.span,_f.hit);
    for(var i=0;i<array_length(T);i++){var e=T[i];
        if(spell_v2_hit(e,max(1,_f.dmg*_C.step_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e)){e.hit_stun=max(e.hit_stun,_C.step_stun);e.shock_time=max(e.shock_time,round(_C.step_stun*room_speed));}}
}
function fm_wl_drop(_f,_e,_C) {
    _e.fm_lift=0;array_push(_f.pops,{x:_e.x,y:_e.y,age:0});
    if(spell_v2_hit(_e,max(1,_f.dmg*_C.gust_drop),_f.sid,_f.lv) && instance_exists(_e))_e.hit_stun=max(_e.hit_stun,_C.gust_stun);
}
/// Mitreisser: the front strikes who it reaches; normal enemies ride on it (carried: the enemy, its bearing b, on)
/// and drift towards the middle of its way. Where it ends they fall on one heap (hx,hy) and are struck once more.
/// A wall on the way drops an enemy early.
function fm_wl_gust(_f,_dt,_C) {
    if(_f.st!=0)return;
    var now=global.round_seconds,r0=_f.rw;_f.rw=min(_f.r,_f.rw+_C.gust_speed*_dt);var p=_f.rw/_f.r,T=fm_wl_new(_f,r0,_f.rw,_f.span,_f.hit);
    for(var i=0;i<array_length(T);i++){var e=T[i];_f.pulse=0;
        if(spell_v2_hit(e,max(1,_f.dmg*_C.gust_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e) && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy))
            array_push(_f.carried,{e:e,b:point_direction(_f.x,_f.y,e.x,e.y),on:true});}
    for(var i=0;i<array_length(_f.carried);i++){var c=_f.carried[i];if(!c.on)continue;
        if(!instance_exists(c.e) || c.e.hp<=0){c.on=false;continue;}
        var b=c.b+angle_difference(_f.dir,c.b)*p*p,nx=_f.x+lengthdir_x(_f.rw,b),ny=_f.y+lengthdir_y(_f.rw,b);
        if(nx<12 || ny<12 || nx>room_width-12 || ny>room_height-12 || scenery_point_blocked(nx,ny,4)){c.on=false;fm_wl_drop(_f,c.e,_C);continue;} // a wall: it falls here
        c.e.x=nx;c.e.y=ny;c.e.hit_stun=max(c.e.hit_stun,.15);c.e.fm_lift=4+_C.gust_lift*sin(p*pi);c.e.fm_lift_until=now+.2;}
    if(_f.rw<_f.r)return;
    _f.st=1;_f.dur=_f.age+.4;fg_sfx("e_wind_big");var k=0; // the end of its way: all fall on one heap
    for(var i=0;i<array_length(_f.carried);i++){var c2=_f.carried[i];if(!c2.on || !instance_exists(c2.e))continue;
        var px=_f.hx+lengthdir_x(k==0 ? 0 : _C.gust_heap,k*67),py=_f.hy+lengthdir_y(k==0 ? 0 : _C.gust_heap*.6,k*67);k++;
        if(!scenery_point_blocked(px,py,4)){c2.e.x=px;c2.e.y=py;}
        c2.on=false;fm_wl_drop(_f,c2.e,_C);}
}
/// How wide the Lawine is where its front stands now: narrow at the hero, the full arc at the end of its way.
function fm_wl_rock_span(_f,_C) {return lerp(_C.rock_span0,_f.span,clamp(_f.rw/_f.r,0,1));}
/// Lawine: the rocks roll out (st 0), ever wider; who they roll over is struck, staggers and is pushed on. Then they
/// lie as rubble (st 1): who climbs over it is slow.
function fm_wl_rocks(_f,_dt,_C) {
    if(_f.st==0){var r0=_f.rw;_f.rw=min(_f.r,_f.rw+_C.rock_speed*_dt);var T=fm_wl_new(_f,r0,_f.rw,fm_wl_rock_span(_f,_C),_f.hit);
        for(var i=0;i<array_length(T);i++){var e=T[i];_f.pulse=0;
            if(spell_v2_hit(e,max(1,_f.dmg*_C.rock_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e)){
                var a=point_direction(_f.x,_f.y,e.x,e.y);e.hit_stun=max(e.hit_stun,_C.rock_stun);e.knock_vx=lengthdir_x(_C.rock_push,a);e.knock_vy=lengthdir_y(_C.rock_push,a);}}
        if(_f.rw>=_f.r){_f.st=1;_f.t=0;fg_sfx("e_earth_big");}
        return;}
    if(_f.t>=_C.rock_s)return;
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=.25;var S=fm_wl_sweep(_f,_f.r-10,_f.r+10,_f.span);
    for(var i=0;i<array_length(S);i++){var s=S[i];s.slow_factor=min(s.slow_time>0 ? s.slow_factor : 1,boss_is_actor(s) ? _C.rock_slow_boss : _C.rock_slow);s.slow_time=max(s.slow_time,round(.5*room_speed));}
}
/// Gnadenwoge: runs out and strikes (st 0, n: how many it struck); then it comes home to the hero (st 1) and heals
/// him by what it brings (st 2). A wave that struck nobody brings nothing and ends where it ran out.
function fm_wl_grace(_f,_dt,_C,_pl) {
    if(_f.st==0){var r0=_f.rw;_f.rw=min(_f.r,_f.rw+_f.r/_C.run_s*_dt);var T=fm_wl_new(_f,r0,_f.rw,_f.span,_f.hit);
        for(var i=0;i<array_length(T);i++){var e=T[i];_f.pulse=0;array_push(_f.pops,{x:e.x,y:e.y,age:0});if(spell_v2_hit(e,max(1,_f.dmg*_C.grace_part),_f.sid,_f.lv))_f.n++;}
        if(_f.rw>=_f.r){_f.st=1;_f.t=0;if(_f.n==0)_f.dur=_f.age+.25;}
        return;}
    if(_f.st!=1 || _f.n==0)return;
    _f.rw=_f.r*(1-clamp(_f.t/_C.grace_back_s,0,1));
    if(_f.t<_C.grace_back_s)return;
    _f.st=2;_f.pulse=0;_f.dur=_f.age+.3;var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+min(_C.grace_cap,_C.grace_heal*_f.n));run_stats_heal(_f.sid,_pl.hp-b);if(_pl.hp>b)fx_heal_motes(_pl,_pl.hp-b);fg_sfx("e_light_big");
}
/// Geisterritt: every warrior runs straight on in its lane (st 0) until it meets an enemy no other of them has
/// struck; it strikes (st 1) and fades. At the end of the way or at a wall it fades without a blow (st 2).
function fm_wl_ride(_f,_dt,_C) {
    var live=false,stp=_C.ride_speed*_dt;
    for(var i=0;i<array_length(_f.riders);i++){var q=_f.riders[i];
        if(q.st!=0){q.t+=_dt;continue;}
        live=true;var nx=q.x+lengthdir_x(stp,_f.dir),ny=q.y+lengthdir_y(stp,_f.dir),T=fm_st_seg(q.x,q.y,nx,ny,_C.ride_r),prey=noone,bd=1000000;
        for(var k=0;k<array_length(T);k++){var e=T[k];if(array_contains(_f.hit,e.id))continue;
            var dd=point_distance(q.x,q.y,e.x,e.y);if(dd<bd){bd=dd;prey=e;}}
        if(instance_exists(prey)){array_push(_f.hit,prey.id);q.st=1;q.t=0;q.x=nx;q.y=ny;_f.pulse=0;array_push(_f.pops,{x:prey.x,y:prey.y,age:0});
            spell_v2_hit(prey,max(1,_f.dmg*_C.ride_part),_f.sid,_f.lv);fg_sfx("e_dark_hit");continue;}
        q.x=nx;q.y=ny;q.way+=stp;
        if(q.way>=_f.r || scenery_point_blocked(nx,ny,4)){q.st=2;q.t=0;}}
    if(!live && _f.st==0){_f.st=1;_f.dur=min(_f.dur,_f.age+.35);}
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_welle_text(_sid,_v) {
    var C=fm_welle_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,out="\nReichweite: "+string(round(_v.radius));
    switch(el) {
        case 0:out+="\nFeuerwand: "+string(max(1,round(D*C.fire_part)))+" | Glut dahinter: "+string(max(1,round(D*C.fire_tick_part)))+" je halbe Sekunde, "+string(C.fire_glow_s)+" Sekunden";break;
        case 1:out+="\nWelle: "+string(max(1,round(D*C.ice_part)))+" | Das Eis haelt "+string(C.ice_s)+" Sekunden, beim Zerbrechen "+string(max(1,round(D*C.ice_break)));break;
        case 2:out+="\nVier Spruenge, jeder Blitz: "+string(max(1,round(D*C.step_part)));break;
        case 3:out+="\nErfasst: "+string(max(1,round(D*C.gust_part)))+" | Sturz auf den Haufen: "+string(max(1,round(D*C.gust_drop)));break;
        case 4:out+="\nFelsen: "+string(max(1,round(D*C.rock_part)))+" | Das Geroell bleibt "+string(C.rock_s)+" Sekunden und bremst";break;
        case 5:out+="\nWelle: "+string(max(1,round(D*C.grace_part)))+" | Heilung: "+string_format(C.grace_heal,0,1)+" Leben je Getroffenem, hoechstens "+string(C.grace_cap);break;
        case 6:out+="\n"+string(C.ride_n+(_v.level>=6 ? C.ride_more : 0))+" Krieger, jeder Hieb: "+string(max(1,round(D*C.ride_part)));break;
        default:out+="\nZwei Wogen, jede: "+string(max(1,round(D*C.two_part)));break;
    }
    return out;
}

// ---------------- pictures ----------------
/// A front flat on the ground at distance _r: a closed crescent, bright in the middle (inside fm_pb/fm_pe).
/// _w: 2 heavy, 1 light.
function fm_wl_arc(_f,_r,_sp,_R,_a,_w=2) {
    if(_r<4)return;
    var a0=_f.dir-_sp,a1=_f.dir+_sp;
    fm_ring(_f.x,_f.y,_r+1,_R[1],.9*_a,a0,a1);fm_ring(_f.x,_f.y,_r,_R[0],_a,a0,a1);fm_ring(_f.x,_f.y,_r-1,_R[_w>1 ? 0 : 1],_a,a0,a1);
    if(_w>1){fm_ring(_f.x,_f.y,_r-2,_R[1],_a,a0,a1);fm_ring(_f.x,_f.y,_r-3,_R[2],.8*_a,a0,a1);}
    fm_ring(_f.x,_f.y,_r-2-_w*2,_R[3],.4*_a,a0,a1);
}
/// _n places along a front at distance _r, sorted from far to near: [x, y, index] (what stands upright on it).
function fm_wl_pts(_f,_r,_sp,_n) {
    var L=[];for(var k=0;k<_n;k++){var ang=_f.dir+(_n>1 ? (k/(_n-1)-.5)*2*_sp : 0);array_push(L,[_f.x+lengthdir_x(_r,ang),_f.y+lengthdir_y(_r,ang),k]);}
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    return L;
}
/// The spray of a front: short bright blades along it, each on its own foot point (3D: one upright plane each).
function fm_wl_crest(_f,_r,_sp,_R,_h,_a,_w3,_t,_sd) {
    if(_r<8)return;
    var n=max(3,round(_r*_sp*2*pi/180/22)),L=fm_wl_pts(_f,_r,_sp,n);
    for(var i=0;i<n;i++){var p=L[i],h=round(_h*(.7+.3*fm_h(p[2],_sd+floor(_t*14)*.01)));
        if(_w3)w3_up(p[0],p[1]);fm_pb();
        for(var k=0;k<h;k++)fm_q(p[0],p[1]-k,_R[k<h*.4 ? 1 : 0],(1-k/h*.5)*_a);
        fm_q(p[0]-1,p[1]-1,_R[2],.7*_a);fm_q(p[0]+1,p[1]-1,_R[2],.7*_a);fm_q(p[0]+(fm_h(p[2]+9,_sd)<.5 ? -2 : 2),p[1]-h-2,_R[0],.8*_a);
        fm_pe();}
}
/// Draws one wave (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_welle_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 0:fm_wl_draw_fire(_f,_t,_w3,g,up);break;
        case 1:fm_wl_draw_ice(_f,_t,_w3,g,up);break;
        case 2:fm_wl_draw_thunder(_f,_t,_w3,g,up);break;
        case 3:fm_wl_draw_gust(_f,_t,_w3,g,up);break;
        case 4:fm_wl_draw_rocks(_f,_t,_w3,g,up);break;
        case 5:fm_wl_draw_grace(_f,_t,_w3,g,up);break;
        case 6:fm_wl_draw_ride(_f,_t,_w3,g,up);break;
        default:fm_wl_draw_two(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// Doppelwoge: two crescents of steel one behind the other, the first heavier, both with spray.
function fm_wl_draw_two(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(_f.el),sd=_f.seed,a=fm_fade(_f,.04,.25);
    if(_g){fm_pb();fm_wl_arc(_f,_f.rw,_f.span,R,a,2);if(_f.r2>0)fm_wl_arc(_f,_f.r2,_f.span,R,.9*a,1);fm_pe();}
    if(!_up)return;
    fm_wl_crest(_f,_f.rw,_f.span,R,11,a,_w3,_t,sd);if(_f.r2>0)fm_wl_crest(_f,_f.r2,_f.span,R,7,.9*a,_w3,_t,sd+5);
}
/// Flammenwoge: the wall as a closed row of tall flames on a glowing crescent; behind it embers on the ground and
/// small flames between them, as far back as the ground still burns.
function fm_wl_draw_fire(_f,_t,_w3,_g,_up) {
    var C=fm_welle_cfg(),R=fm_ramp(0),sd=_f.seed,a=fm_fade(_f,.08,.3),inner=fm_wl_glow_in(_f,C),wall=_f.t<_f.r/C.fire_speed+.15,n=min(170,round(_f.r*.55));
    if(_g){fm_pb();
        for(var i=0;i<n;i++){var rr=_f.r*fm_h(i,sd);if(rr<inner || rr>_f.rw-4)continue;
            var ang=_f.dir+(fm_h(i+200,sd)-.5)*2*_f.span,px=_f.x+lengthdir_x(rr,ang),py=_f.y+lengthdir_y(rr,ang),fl=fm_h(i,sd+floor(_t*7)*.01);
            fm_q(px,py,R[3],.6*a);fm_q(px+1,py,R[fl<.3 ? 1 : 2],.8*a);if(fl<.5)fm_q(px,py-1,R[2],.6*a);}
        if(wall)fm_wl_arc(_f,_f.rw,_f.span,R,a,2);
        fm_pe();}
    if(!_up)return;
    var E=[];for(var i=0;i<n;i+=7){var rr2=_f.r*fm_h(i,sd);if(rr2<inner || rr2>_f.rw-8)continue;
        var ang2=_f.dir+(fm_h(i+200,sd)-.5)*2*_f.span;array_push(E,[_f.x+lengthdir_x(rr2,ang2),_f.y+lengthdir_y(rr2,ang2),i]);}
    array_sort(E,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<array_length(E);i++){var p=E[i];if(_w3)w3_up(p[0],p[1]);fm_pb();fm_fl_flame(p[0],p[1],5+fm_h(p[2],sd)*5,R,_t,sd+p[2],.9*a);fm_pe();}
    if(!wall)return;
    var k=max(5,round(_f.rw*_f.span*2*pi/180/13)),L=fm_wl_pts(_f,_f.rw,_f.span,k);
    for(var i=0;i<k;i++){var q=L[i];if(_w3)w3_up(q[0],q[1]);fm_pb();fm_fl_flame(q[0],q[1],18+fm_h(q[2],sd)*9,R,_t,sd+q[2],a);fm_pe();}
    var mx=_f.x+lengthdir_x(_f.rw,_f.dir),my=_f.y+lengthdir_y(_f.rw,_f.dir);if(_w3)w3_up(mx,my);fm_glow(mx,my-12,40,R[1],.3*a);
}
/// Erstarrte Woge: while it runs a crescent with high spray; frozen: a band of ice on the ground and on it a row of
/// tall shards whose tops curl over, caught in their fall; a block of ice round every enemy it holds; stars where it breaks.
function fm_wl_draw_ice(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(1),sd=_f.seed,a=fm_fade(_f,.05,.35),froz=_f.st==1;
    if(_g){fm_pb();
        if(_f.st==0)fm_wl_arc(_f,_f.rw,_f.span,R,a,2);
        else if(froz){var a0=_f.dir-_f.span,a1=_f.dir+_f.span;for(var k=-8;k<=5;k++)fm_ring(_f.x,_f.y,_f.r+k,R[abs(k)<2 ? 1 : (k<0 ? 2 : 3)],(k<0 ? .55 : .8)*a,a0,a1);}
        if(_f.st<2)for(var i=0;i<array_length(_f.caught);i++){var c=_f.caught[i];if(!instance_exists(c))continue;
            fm_disc(c.x,c.y,8,R[3],.35*a);fm_ring(c.x,c.y,9,R[1],.8*a);fm_ring(c.x,c.y,8,R[2],.6*a);}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0)fm_wl_crest(_f,_f.rw,_f.span,R,14+8*(_f.rw/_f.r),a,_w3,_t,sd);
    else if(froz){var n=max(5,round(_f.r*_f.span*2*pi/180/16)),L=fm_wl_pts(_f,_f.r,_f.span,n),ux=lengthdir_x(1,_f.dir);
        for(var i=0;i<n;i++){var p=L[i],h=round(24+fm_h(p[2],sd)*10),lean=ux>=0 ? 1 : -1;if(_w3)w3_up(p[0],p[1]);fm_pb();fm_fl_shard(p[0],p[1],h,R,fm_h(p[2],sd+3),a);
            for(var k=1;k<=5;k++)fm_q(p[0]+lean*k,p[1]-h+round(k*k*.25),R[k<3 ? 0 : 1],a); // the top curls over, frozen in its fall
            fm_q(p[0]+lean*4,p[1]-h+7,R[1],.8*a);fm_q(p[0]+lean*2,p[1]-h+4,R[1],.7*a);fm_pe();}}
    if(_f.st<2)for(var i=0;i<array_length(_f.caught);i++){var c2=_f.caught[i];if(!instance_exists(c2))continue;
        if(_w3)w3_up(c2.x,c2.y+1);fm_pb();fm_fl_shard(c2.x-6,c2.y+1,13,R,.2,.9*a);fm_fl_shard(c2.x+6,c2.y+1,15,R,.8,.9*a);fm_fl_shard(c2.x,c2.y+2,9,R,.4,.9*a);fm_pe();}
    fm_kt_pops(_f,R,_w3);
}
/// Donnerschritt: for every jump a thin crescent on the ground and a ring at the foot of each bolt, fading; the
/// bolts of the newest jump stand upright in a row.
function fm_wl_draw_thunder(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(2),sd=_f.seed,a=fm_fade(_f,.04,.3);
    if(_g){fm_pb();
        for(var i=0;i<array_length(_f.rows);i++){var w=_f.rows[i],u=clamp(w.age/.4,0,1);if(u>=1)continue;
            fm_wl_arc(_f,w.r,_f.span,R,(1-u)*a,1);
            for(var j=0;j<array_length(w.pts);j++){var p=w.pts[j];fm_disc(p[0],p[1],3,R[1],.5*(1-u)*a);fm_ring(p[0],p[1],4+u*7,R[0],(1-u)*a);fm_ring(p[0],p[1],5+u*7,R[2],.7*(1-u)*a);}}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.rows);i++){var w2=_f.rows[i];if(w2.age>=.22)continue;
        for(var j=0;j<array_length(w2.pts);j++){var q=w2.pts[j];if(_w3)w3_up(q[0],q[1]);fm_glow(q[0],q[1]-20,18,R[1],.5*(1-w2.age/.22)*a);fm_pb();fm_nv_bolt(q[0],q[1],64,R,sd+i*7+j+floor(_t*20),a);fm_pe();}}
}
/// Mitreisser: a crescent of wind with streaks behind it and spray on it; a ring on the ground where the carried
/// enemies will fall; stars where they land.
function fm_wl_draw_gust(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(3),sd=_f.seed,a=fm_fade(_f,.04,.3),run=_f.st==0;
    if(_g){fm_pb();
        fm_ring(_f.hx,_f.hy,22,R[1],.7*a);fm_ring(_f.hx,_f.hy,21,R[2],.5*a);
        if(run){fm_wl_arc(_f,_f.rw,_f.span,R,a,2);var a0=_f.dir-_f.span,a1=_f.dir+_f.span;
            for(var k=1;k<=3;k++)if(_f.rw>k*12+4)fm_ring(_f.x,_f.y,_f.rw-k*12,R[2],(.5-k*.13)*a,a0+k*6,a1-k*6);}
        fm_pe();}
    if(!_up)return;
    if(run)fm_wl_crest(_f,_f.rw,_f.span,R,12,a,_w3,_t,sd);
    fm_kt_pops(_f,R,_w3);
}
/// Lawine: a row of rocks that hop and turn as they roll, spreading from a tight pack into a wide front, dust
/// behind them; at the end they lie still as rubble.
function fm_wl_draw_rocks(_f,_t,_w3,_g,_up) {
    var C=fm_welle_cfg(),R=fm_ramp(4),sd=_f.seed,a=fm_fade(_f,.05,.4),sp=fm_wl_rock_span(_f,C),roll=_f.st==0,n=max(5,round(_f.r*_f.span*2*pi/180/24)),L=fm_wl_pts(_f,max(8,_f.rw),sp,n);
    if(_g){fm_pb();
        for(var i=0;i<n;i++)fm_disc(L[i][0],L[i][1]+2,7,c_black,.3*a);
        if(roll)for(var i=0;i<40;i++){var rr=_f.rw-6-fm_h(i,sd+floor(_t*9)*.01)*34,ang=_f.dir+(fm_h(i+40,sd)-.5)*2*sp;if(rr>4)fm_q(_f.x+lengthdir_x(rr,ang),_f.y+lengthdir_y(rr,ang),R[(i mod 2)==0 ? 2 : 3],.5*a);}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<n;i++){var p=L[i],big=7+round(fm_h(p[2],sd)*4),hop=roll ? abs(sin(_t*11+p[2]*1.9))*5 : 0;
        if(_w3)w3_up(p[0],p[1]);fm_pb();fm_gs_boulder(p[0],p[1]-big-hop,big,R,roll ? _t*8+p[2] : p[2]*1.3,a);fm_pe();}
}
/// Gnadenwoge: a crescent of light that runs out, with a star on everyone it strikes; a lighter one that comes home
/// trailing threads of light; a glow on the hero when it arrives.
function fm_wl_draw_grace(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(5),sd=_f.seed,a=fm_fade(_f,.04,.3),pl=ObjectPlayer,home=_f.st==1 && _f.n>0;
    if(_g){fm_pb();
        if(_f.st==0)fm_wl_arc(_f,_f.rw,_f.span,R,a,2);
        else if(home){fm_wl_arc(_f,_f.rw,_f.span,R,.9*a,1);
            for(var k=0;k<5;k++){var ang=_f.dir+(k/4-.5)*2*_f.span*.8;fm_line(_f.x+lengthdir_x(_f.rw,ang),_f.y+lengthdir_y(_f.rw,ang),_f.x+lengthdir_x(_f.rw+18,ang),_f.y+lengthdir_y(_f.rw+18,ang),R[1],.6*a);}}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0)fm_wl_crest(_f,_f.rw,_f.span,R,11,a,_w3,_t,sd);
    else if(home)fm_wl_crest(_f,_f.rw,_f.span,R,7,.8*a,_w3,_t,sd+3);
    else if(_f.st==2 && instance_exists(pl)){var u=clamp(_f.pulse/.3,0,1);if(_w3)w3_up(pl.x,pl.y);fm_glow(pl.x,pl.y-14,26*(1-u*.4),R[1],.6*(1-u));}
    fm_kt_pops(_f,R,_w3);
}
/// A shadow warrior on the foot point (_x,_y), looking along _face (1 right, -1 left): hood, cloak and a raised
/// blade; dark with a light rim so that it shows on dark ground (inside fm_pb/fm_pe).
function fm_wl_rider(_x,_y,_face,_R,_t,_s,_a) {
    static W=[1,2,2,2,1,2,3,3,3,4,4,4,5,5]; // half widths from the hood down to the hem
    var bob=round(sin(_t*22+_s*2)),n=array_length(W);
    for(var j=0;j<n;j++){var yy=_y-n+j+bob,w=W[j],lean=round((n-j)*.25)*_face;
        fm_run(_x-w-1+lean,_x+w+1+lean,yy,_R[1],.55*_a);fm_run(_x-w+lean,_x+w+lean,yy,(j>=5 && (j mod 3)==0) ? _R[2] : _R[3],_a);}
    fm_q(_x+_face+round(n*.25)*_face,_y-n+2+bob,_R[0],_a); // the eye
    for(var k=0;k<7;k++)fm_q(_x+(4+k)*_face,_y-8-k+bob,_R[k<5 ? 0 : 1],_a); // the blade, raised ahead
}
/// Geisterritt: behind every warrior a streak on the ground and its shadow; the warriors themselves upright, fading
/// after their blow; a star on every enemy struck.
function fm_wl_draw_ride(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(6),a=fm_fade(_f,.04,.3),ux=lengthdir_x(1,_f.dir),uy=lengthdir_y(1,_f.dir),face=ux>=0 ? 1 : -1;
    if(_g){fm_pb();
        for(var i=0;i<array_length(_f.riders);i++){var q=_f.riders[i],qa=q.st==0 ? 1 : clamp(1-q.t/.25,0,1);if(qa<=0)continue;
            var len=min(46,point_distance(q.sx,q.sy,q.x,q.y));
            for(var k=0;k<4;k++)fm_line(q.x-ux*len*(k/4),q.y-uy*len*(k/4),q.x-ux*len*((k+1)/4),q.y-uy*len*((k+1)/4),R[k<2 ? 1 : 2],(.7-k*.15)*qa*a);
            fm_disc(q.x,q.y+1,4,c_black,.35*qa*a);}
        fm_pe();}
    if(!_up)return;
    var L=[];for(var i=0;i<array_length(_f.riders);i++)array_push(L,_f.riders[i]);
    array_sort(L,function(_p,_q){return _p.y-_q.y;});
    for(var i=0;i<array_length(L);i++){var q2=L[i],qa2=q2.st==0 ? 1 : clamp(1-q2.t/.25,0,1);if(qa2<=0)continue;
        if(_w3)w3_up(q2.x,q2.y);fm_pb();fm_wl_rider(q2.x,q2.y,face,R,_t,q2.seed,qa2*a);fm_pe();}
    fm_kt_pops(_f,R,_w3);
}
