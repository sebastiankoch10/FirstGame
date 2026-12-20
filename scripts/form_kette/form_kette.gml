/// K62, form Kette (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Kette", concept board 04_kette.png): something
/// links several enemies or jumps from one to the next. Seven abilities of their own share the budget of the form
/// (catalog: damage D to the first enemy and to each of the next ones, three jumps, one more at rank 4 and 7, many more
/// and farther from rank 6) and spend it differently:
///   Sprungklinge (404, steel)    a blade flies to the nearest enemy and bounces on from enemy to enemy
///   Lunte (630, fire)            a fuse creeps over the ground from enemy to enemy; at its end all it linked go up one after the other
///   Kaeltebruecke (631, ice)     frost grows as a comb of crystals from enemy to enemy; the comb stays as a wall of ice and keeps the horde out
///   Boeenwurf (633, wind)        a gust throws the first enemy against the second, that one flies against the third: skittles
///   Prellstein (634, earth)      a rock bounces heavily from enemy to enemy and grows with every impact; the last one shakes all round it
///   Sternzeichen (635, light)    lines of light link the struck into a sign; then the whole field between them flares and strikes all in it
///   Schicksalsband (636, dark)   a dark band links the souls of five enemies: what strikes one of them strikes the others too
/// Blitz is the Kettenblitz (scripts/spell). First values, untested (fm_kette_cfg). Bosses are never thrown, pushed or
/// staggered. Each hit marks the element (rx_mark through apply_attack_damage); the shared element extras of the forms
/// (fm_el_hit) are not added. Look: technique "Kern mit Schwarm" (scripts/forms): fuse, frost track, links and the lit
/// field flat on the ground under the figures; blade, rock, crystals and flashes upright.
function fm_kette_cfg() {
    static c={
        blade_speed:520,
        fuse_speed:300,fuse_gap:.12,fuse_part:1,fuse_r:34,fuse_splash:.4,fuse_burn_s:2,fuse_burn_part:.08,
        ice_speed:420,ice_part:.7,ice_wall_s:4,ice_w:9,ice_push:120,ice_chill:.6,ice_chill_boss:.85,ice_chill_s:1.5,ice_cap:8,
        gust_speed:560,gust_fly:.18,gust_part:.5,gust_last:80,
        rock_fly:.3,rock_part:.6,rock_grow:.15,rock_r0:7,rock_r_grow:2,rock_end_r:60,rock_end_part:.7,rock_stun:.4,
        sign_speed:520,sign_part:.3,sign_wait:.35,sign_field:.7,sign_line_w:12,sign_alone_r:30,
        band_n:5,band_part:.3,band_s:5,band_total:.6};
    return c;
}
/// The nearest living enemy within _range of (_x,_y) whose id is not in _taken (monsters and bosses), or noone.
function fm_kt_next(_x,_y,_range,_taken) {
    var best=noone,bd=_range;
    with(ObjectMonster)if(hp>0 && !array_contains(_taken,id)){var dd=point_distance(x,y,_x,_y);if(dd<bd){bd=dd;best=id;}}
    with(ObjectBossMonster)if(hp>0 && !array_contains(_taken,id)){var db=point_distance(x,y,_x,_y);if(db<bd){bd=db;best=id;}}
    return best;
}
/// A chain of up to _count enemies: _first, then each time the nearest one not yet in it within _range of the last.
function fm_kt_chain(_first,_count,_range) {
    var L=[],taken=[],cur=_first;
    while(instance_exists(cur) && array_length(L)<_count){array_push(L,cur);array_push(taken,cur.id);cur=fm_kt_next(cur.x,cur.y,_range,taken);}
    return L;
}
/// Casts the Kette of ability _sid from the hero (_x,_y) at _target (fm_cast). _el: element of the entry (-1 steel),
/// _n: the number of jumps of the form (so _n+1 enemies), _v.chain_range: how far a jump reaches. Returns the sound cue.
function fm_kette_cast(_sid,_el,_x,_y,_target,_v,_lv,_n) {
    var C=fm_kette_cfg(),mode=fm_own(_sid) ? _el : -1,D=_v.damage,cue="magic_projectile",cnt=_n+1; // the form with a foreign element (tests, older states) stays the Sprungklinge in that colour
    var f=fm_fx_add({kind:"kette",mode:mode,x:_x,y:_y,sx:_x,sy:_y,dmg:D,sid:_sid,lv:_lv,dur:6,el:_el,range:_v.chain_range,left:cnt,t:0,st:0,k:0,pulse:9,taken:[],pts:[[_x,_y]],pops:[],tgt:_target,dir:point_direction(_x,_y,_target.x,_target.y)});
    switch(mode) {
        case 0:f.chain=fm_kt_chain(_target,cnt,_v.chain_range);f.linked=[];f.next=0;cue="fireball";break;
        case 1:f.chain=fm_kt_chain(_target,min(cnt,C.ice_cap+1),_v.chain_range);f.walls=[];cue="ice";break;
        case 3:f.ball=noone;f.fx0=_x;f.fy0=_y;f.ft=0;cue="nova_cast";break;
        case 4:f.hops=0;f.h=0;f.fx0=_x;f.fy0=_y;f.ft=0;f.r=C.rock_r0;f.ex=_x;f.ey=_y;cue="heavy_ring";break;
        case 5:f.chain=fm_kt_chain(_target,cnt,_v.chain_range);f.hull=[];cue="skill_113";break;
        case 6:{var L=fm_kt_chain(_target,max(C.band_n,cnt),_v.chain_range);f.links=[];f.dur=C.band_s+.3;
            for(var i=0;i<array_length(L);i++){var e=L[i];if(spell_v2_hit(e,max(1,D*C.band_part),_sid,_lv) && instance_exists(e) && e.hp>0)array_push(f.links,{e:e,hp:e.hp,x:e.x,y:e.y,flash:9});}
            cue="skill_114";break;}
    }
    return cue;
}
/// One simulation step of a chain (fm_fx_step). t: its own time, pulse: the time since its last event, for the pictures.
function fm_kette_step(_f,_dt) {
    var C=fm_kette_cfg(),pl=ObjectPlayer;if(!instance_exists(pl))return;
    _f.pulse+=_dt;_f.t+=_dt;
    for(var i=array_length(_f.pops)-1;i>=0;i--){_f.pops[i].age+=_dt;if(_f.pops[i].age>.3)array_delete(_f.pops,i,1);}
    switch(_f.mode) {
        case 0:fm_kt_fuse(_f,_dt,C);break;
        case 1:fm_kt_ice(_f,_dt,C);break;
        case 3:fm_kt_gust(_f,_dt,C);break;
        case 4:fm_kt_rock(_f,_dt,C);break;
        case 5:fm_kt_sign(_f,_dt,C);break;
        case 6:fm_kt_band(_f,_dt,C,pl);break;
        default:fm_kt_blade(_f,_dt,C);break;
    }
}
/// Ends a chain: nothing more happens, the picture fades.
function fm_kt_end(_f,_fade=.3) {_f.st=9;_f.dur=min(_f.dur,_f.age+_fade);}
/// Moves the head of a chain towards (_gx,_gy) with _spd; true when it has arrived.
function fm_kt_move(_f,_gx,_gy,_spd,_dt) {
    var dd=point_distance(_f.x,_f.y,_gx,_gy),stp=_spd*_dt;
    if(dd<=stp+6){_f.x=_gx;_f.y=_gy;return true;}
    _f.dir=point_direction(_f.x,_f.y,_gx,_gy);_f.x+=lengthdir_x(stp,_f.dir);_f.y+=lengthdir_y(stp,_f.dir);return false;
}
/// Sprungklinge: flies to its target, strikes it and turns to the nearest enemy it has not struck yet, as long as it
/// has jumps left. A target that died on the way is replaced.
function fm_kt_blade(_f,_dt,_C) {
    if(_f.st!=0)return;
    if(!instance_exists(_f.tgt) || _f.tgt.hp<=0){_f.tgt=fm_kt_next(_f.x,_f.y,_f.range,_f.taken);if(!instance_exists(_f.tgt)){fm_kt_end(_f);return;}}
    var tg=_f.tgt;if(!fm_kt_move(_f,tg.x,tg.y,_C.blade_speed,_dt))return;
    array_push(_f.taken,tg.id);array_push(_f.pts,[tg.x,tg.y]);array_push(_f.pops,{x:tg.x,y:tg.y,age:0});_f.pulse=0;_f.left--;
    spell_v2_hit(tg,_f.dmg,_f.sid,_f.lv);
    _f.tgt=_f.left>0 ? fm_kt_next(_f.x,_f.y,_f.range,_f.taken) : noone;
    if(!instance_exists(_f.tgt))fm_kt_end(_f);
}
/// Lunte: the spark creeps from the hero to the first enemy of its chain and on to the next ones (st 0); every enemy it
/// reaches is linked. At the end all linked go up one after the other (st 1): each takes the blast, those beside it a
/// part of it, and all of them burn.
function fm_kt_fuse(_f,_dt,_C) {
    if(_f.st==0){
        while(_f.k<array_length(_f.chain) && (!instance_exists(_f.chain[_f.k]) || _f.chain[_f.k].hp<=0))_f.k++;
        if(_f.k>=array_length(_f.chain)){if(array_length(_f.linked)==0){fm_kt_end(_f);return;}_f.st=1;_f.k=0;_f.next=_C.fuse_gap;return;}
        var e=_f.chain[_f.k];if(!fm_kt_move(_f,e.x,e.y,_C.fuse_speed,_dt))return;
        array_push(_f.linked,e);array_push(_f.pts,[e.x,e.y]);_f.k++;_f.pulse=0;return;}
    if(_f.st!=1)return;
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.fuse_gap;
    var e=_f.linked[_f.k],px=_f.pts[_f.k+1][0],py=_f.pts[_f.k+1][1],me=noone;_f.k++;
    if(instance_exists(e) && e.hp>0){px=e.x;py=e.y;me=e.id;fm_kt_burn(e,_f.dmg*_C.fuse_part,_f,_C);}
    var T=spell_targets(px,py-10,_C.fuse_r);for(var i=0;i<array_length(T);i++)if(T[i].id!=me)fm_kt_burn(T[i],_f.dmg*_C.fuse_splash,_f,_C);
    array_push(_f.pops,{x:px,y:py,age:0});_f.pulse=0;fg_sfx("e_fire_big");s3d_hit(_f.sid,px,py,_C.fuse_r);light_own(px,py,_C.fuse_r*1.8,fm_col(0,1),.8,.2);
    if(_f.k>=array_length(_f.linked))fm_kt_end(_f,.45);
}
function fm_kt_burn(_e,_dmg,_f,_C) {
    if(spell_v2_hit(_e,max(1,_dmg),_f.sid,_f.lv) && instance_exists(_e)){_e.burn_time=max(_e.burn_time,round(_C.fuse_burn_s*room_speed));_e.burn_dps=max(_e.burn_dps,_f.dmg*_C.fuse_burn_part);_e.burn_spell_id=_f.sid;_e.burn_quiet=true;}
}
function fm_kt_chill(_e,_C) {
    _e.slow_factor=min(_e.slow_time>0 ? _e.slow_factor : 1,boss_is_actor(_e) ? _C.ice_chill_boss : _C.ice_chill);_e.slow_time=max(_e.slow_time,round(_C.ice_chill_s*room_speed));
}
/// Kaeltebruecke: the frost grows from the hero to the first enemy and on from enemy to enemy (st 0): each is struck
/// and slowed, and between two of them a wall of ice stands up. Then the walls stay (st 1): a normal enemy that
/// touches one is pushed back from it and slowed.
function fm_kt_ice(_f,_dt,_C) {
    if(_f.st==0){
        while(_f.k<array_length(_f.chain) && (!instance_exists(_f.chain[_f.k]) || _f.chain[_f.k].hp<=0))_f.k++;
        if(_f.k>=array_length(_f.chain)){if(array_length(_f.walls)==0){fm_kt_end(_f,.4);return;}_f.st=1;_f.t=0;_f.dur=_f.age+_C.ice_wall_s+.4;return;}
        var e=_f.chain[_f.k];if(!fm_kt_move(_f,e.x,e.y,_C.ice_speed,_dt))return;
        var n=array_length(_f.pts);if(n>1)array_push(_f.walls,[_f.pts[n-1][0],_f.pts[n-1][1],e.x,e.y,0]);
        array_push(_f.pts,[e.x,e.y]);array_push(_f.pops,{x:e.x,y:e.y,age:0});_f.k++;_f.pulse=0;
        if(spell_v2_hit(e,max(1,_f.dmg*_C.ice_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0)fm_kt_chill(e,_C);}
    for(var w=0;w<array_length(_f.walls);w++){var s=_f.walls[w];s[4]+=_dt;
        if(_f.st==1 && _f.t>_C.ice_wall_s)continue;
        var T=fm_st_seg(s[0],s[1],s[2],s[3],_C.ice_w);
        for(var i=0;i<array_length(T);i++){var e=T[i];if(boss_is_actor(e))continue;
            fm_kt_chill(e,_C);
            if(variable_instance_exists(e,"troom_dummy") && e.troom_dummy)continue;
            var dx=s[2]-s[0],dy=s[3]-s[1],side=sign((e.x-s[0])*dy-(e.y-s[1])*dx),wlen=max(1,point_distance(0,0,dx,dy));if(side==0)side=1;
            e.knock_vx=side*dy/wlen*_C.ice_push;e.knock_vy=-side*dx/wlen*_C.ice_push;}}
}
/// Boeenwurf: the gust flies to its first enemy and strikes it (st 0). A normal enemy it struck becomes its ball: it
/// is thrown at the nearest enemy not yet struck (st 1); as it lands there, both are struck, and that one is thrown
/// on. A boss is only struck; the gust then flies on alone. The last ball is thrown a short way on.
function fm_kt_gust(_f,_dt,_C) {
    if(_f.st>1)return;
    if(_f.st==1){var b=_f.ball;
        if(!instance_exists(b) || b.hp<=0){_f.ball=noone;_f.st=0;}
        else {_f.ft+=_dt;var u=min(1,_f.ft/_C.gust_fly),tg=_f.tgt,gx=_f.gx,gy=_f.gy;
            if(instance_exists(tg) && tg.hp>0){gx=tg.x-lengthdir_x(10,_f.dir);gy=tg.y-lengthdir_y(10,_f.dir);_f.gx=gx;_f.gy=gy;}
            b.x=lerp(_f.fx0,gx,u);b.y=lerp(_f.fy0,gy,u);b.hit_stun=max(b.hit_stun,.2);b.fm_lift=sin(u*pi)*18;b.fm_lift_until=global.round_seconds+.1;_f.x=b.x;_f.y=b.y;
            if(u<1)return;
            b.fm_lift=0;_f.pulse=0;array_push(_f.pops,{x:gx,y:gy,age:0});
            spell_v2_hit(b,max(1,_f.dmg*_C.gust_part),_f.sid,_f.lv);
            if(!instance_exists(tg) || tg.hp<=0){fm_kt_end(_f);return;}
            _f.ball=noone;_f.st=0;}} // the one it landed at is struck below, as the gust reaches it
    if(!instance_exists(_f.tgt) || _f.tgt.hp<=0){_f.tgt=fm_kt_next(_f.x,_f.y,_f.range,_f.taken);if(!instance_exists(_f.tgt)){fm_kt_end(_f);return;}}
    var tg=_f.tgt;if(!fm_kt_move(_f,tg.x,tg.y,_C.gust_speed,_dt))return;
    array_push(_f.taken,tg.id);array_push(_f.pts,[tg.x,tg.y]);array_push(_f.pops,{x:tg.x,y:tg.y,age:0});_f.pulse=0;_f.left--;
    var ok=spell_v2_hit(tg,max(1,_f.dmg*_C.gust_part),_f.sid,_f.lv) && instance_exists(tg) && tg.hp>0,can=ok && !boss_is_actor(tg) && !(variable_instance_exists(tg,"troom_dummy") && tg.troom_dummy);
    var nx=_f.left>0 ? fm_kt_next(tg.x,tg.y,_f.range,_f.taken) : noone;
    if(can){_f.ball=tg;_f.fx0=tg.x;_f.fy0=tg.y;_f.ft=0;_f.st=1;_f.tgt=nx;
        if(instance_exists(nx))_f.dir=point_direction(tg.x,tg.y,nx.x,nx.y);
        _f.gx=tg.x+lengthdir_x(_C.gust_last,_f.dir);_f.gy=tg.y+lengthdir_y(_C.gust_last,_f.dir);
        if(!instance_exists(nx) && scenery_point_blocked(_f.gx,_f.gy,12)){_f.gx=tg.x;_f.gy=tg.y;} // the last one is thrown on a short way, but never into a wall
        return;}
    _f.tgt=nx;if(!instance_exists(nx))fm_kt_end(_f);
}
/// Prellstein: the rock flies in a high arc to its target (every hop takes the same time), strikes it, grows and hops
/// on to the nearest enemy it has not struck yet. Its last impact shakes all round it: everyone is struck, normal
/// enemies stagger.
function fm_kt_rock(_f,_dt,_C) {
    if(_f.st!=0)return;
    if(!instance_exists(_f.tgt) || _f.tgt.hp<=0){_f.tgt=fm_kt_next(_f.x,_f.y,_f.range,_f.taken);
        if(!instance_exists(_f.tgt)){fm_kt_rock_end(_f,_C);return;}
        _f.fx0=_f.x;_f.fy0=_f.y;_f.ft=0;}
    var tg=_f.tgt;_f.ft+=_dt;var u=min(1,_f.ft/_C.rock_fly);
    _f.x=lerp(_f.fx0,tg.x,u);_f.y=lerp(_f.fy0,tg.y,u);_f.h=sin(u*pi)*(30+_f.hops*4);
    if(u<1)return;
    _f.h=0;array_push(_f.taken,tg.id);array_push(_f.pts,[tg.x,tg.y]);array_push(_f.pops,{x:tg.x,y:tg.y,age:0});_f.pulse=0;_f.left--;
    spell_v2_hit(tg,max(1,_f.dmg*(_C.rock_part+_C.rock_grow*_f.hops)),_f.sid,_f.lv);
    _f.hops++;_f.r=_C.rock_r0+_C.rock_r_grow*_f.hops;fg_sfx("e_earth_hit");
    _f.tgt=_f.left>0 ? fm_kt_next(_f.x,_f.y,_f.range,_f.taken) : noone;
    if(!instance_exists(_f.tgt)){fm_kt_rock_end(_f,_C);return;}
    _f.fx0=_f.x;_f.fy0=_f.y;_f.ft=0;
}
function fm_kt_rock_end(_f,_C) {
    _f.ex=_f.x;_f.ey=_f.y;_f.st=1;_f.pulse=0;_f.dur=_f.age+.5;
    if(_f.hops==0)return; // it never struck: no quake
    fg_sfx("e_earth_big");light_own(_f.x,_f.y,_C.rock_end_r*2,fm_col(4,1),.7,.2);
    var T=spell_targets(_f.x,_f.y-10,_C.rock_end_r);
    for(var i=0;i<array_length(T);i++){var e=T[i];if(spell_v2_hit(e,max(1,_f.dmg*_C.rock_end_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e))e.hit_stun=max(e.hit_stun,_C.rock_stun);}
}
/// The convex hull of the points _P [[x, y], ...], counter-clockwise (monotone chain).
function fm_kt_hull(_P) {
    var Q=[];for(var i=0;i<array_length(_P);i++)array_push(Q,[_P[i][0],_P[i][1]]);
    array_sort(Q,function(_a,_b){return _a[0]!=_b[0] ? _a[0]-_b[0] : _a[1]-_b[1];});
    var n=array_length(Q);if(n<3)return Q;
    var H=[];
    for(var i=0;i<n;i++){while(array_length(H)>=2){var a=H[array_length(H)-2],b=H[array_length(H)-1];if((b[0]-a[0])*(Q[i][1]-a[1])-(b[1]-a[1])*(Q[i][0]-a[0])<=0)array_pop(H);else break;}array_push(H,Q[i]);}
    var lo=array_length(H)+1;
    for(var i=n-2;i>=0;i--){while(array_length(H)>=lo){var a=H[array_length(H)-2],b=H[array_length(H)-1];if((b[0]-a[0])*(Q[i][1]-a[1])-(b[1]-a[1])*(Q[i][0]-a[0])<=0)array_pop(H);else break;}array_push(H,Q[i]);}
    array_pop(H);return H;
}
/// True when (_x,_y) lies inside the convex hull _H or within _pad of its rim.
function fm_kt_inside(_H,_x,_y,_pad) {
    var n=array_length(_H);if(n==0)return false;
    if(n==1)return point_distance(_x,_y,_H[0][0],_H[0][1])<=_pad;
    var ins=n>=3;
    for(var i=0;i<n;i++){var a=_H[i],b=_H[(i+1) mod n];
        if(boss_point_segment_distance(_x,_y,a[0],a[1],b[0],b[1])<=_pad)return true;
        if(ins && (b[0]-a[0])*(_y-a[1])-(b[1]-a[1])*(_x-a[0])<0)ins=false;}
    return ins;
}
/// Sternzeichen: the line of light runs from the hero to the first enemy and on from enemy to enemy (st 0): each is
/// struck lightly and becomes a star of the sign. When the sign is whole it waits a blink (st 1), then the field
/// between its stars flares (st 2): everyone in it or on its lines is struck.
function fm_kt_sign(_f,_dt,_C) {
    if(_f.st==0){
        while(_f.k<array_length(_f.chain) && (!instance_exists(_f.chain[_f.k]) || _f.chain[_f.k].hp<=0))_f.k++;
        if(_f.k>=array_length(_f.chain)){if(array_length(_f.pts)<2){fm_kt_end(_f);return;}
            var P=[];for(var i=1;i<array_length(_f.pts);i++)array_push(P,_f.pts[i]);
            _f.hull=fm_kt_hull(P);_f.st=1;_f.t=0;return;}
        var e=_f.chain[_f.k];if(!fm_kt_move(_f,e.x,e.y,_C.sign_speed,_dt))return;
        array_push(_f.pts,[e.x,e.y]);array_push(_f.pops,{x:e.x,y:e.y,age:0});_f.k++;_f.pulse=0;
        spell_v2_hit(e,max(1,_f.dmg*_C.sign_part),_f.sid,_f.lv);return;}
    if(_f.st!=1 || _f.t<_C.sign_wait)return;
    _f.st=2;_f.pulse=0;_f.dur=_f.age+.5;fg_sfx("e_light_big");
    var cx=0,cy=0,n=array_length(_f.hull),far=0;for(var i=0;i<n;i++){cx+=_f.hull[i][0]/n;cy+=_f.hull[i][1]/n;}
    for(var i=0;i<n;i++)far=max(far,point_distance(cx,cy,_f.hull[i][0],_f.hull[i][1]));
    _f.cx=cx;_f.cy=cy;light_own(cx,cy,far+90,fm_col(5,1),.9,.25);
    var pad=n==1 ? _C.sign_alone_r : _C.sign_line_w,T=spell_targets(cx,cy-10,far+pad+20);
    for(var i=0;i<array_length(T);i++){var e=T[i];if(fm_kt_inside(_f.hull,e.x,e.y,pad+e.contact_radius))spell_v2_hit(e,max(1,_f.dmg*_C.sign_field),_f.sid,_f.lv);}
}
/// Schicksalsband: as long as it lasts, a fixed part of the life a linked enemy has lost since the step before is
/// spread evenly over the other linked ones (more links reach farther, they do not multiply the damage). hp: the life
/// of each as it was counted last; what the band itself takes is not passed on again.
function fm_kt_band(_f,_dt,_C,_pl) {
    if(_f.st!=0)return;
    for(var i=array_length(_f.links)-1;i>=0;i--){var q=_f.links[i];q.flash+=_dt;if(!instance_exists(q.e))array_delete(_f.links,i,1);else {q.x=q.e.x;q.y=q.e.y;}}
    if(_f.t>=_C.band_s || array_length(_f.links)<2){fm_kt_end(_f,.3);return;}
    var n=array_length(_f.links),loss=array_create(n,0),any=false;
    for(var i=0;i<n;i++){var q=_f.links[i],now=max(0,q.e.hp);if(now<q.hp){loss[i]=q.hp-now;any=true;}q.hp=now;}
    if(!any)return;
    for(var i=0;i<n;i++){var sum=0;for(var j=0;j<n;j++)if(j!=i)sum+=loss[j];
        var q=_f.links[i];if(sum<=0 || !instance_exists(q.e) || q.e.hp<=0)continue;
        apply_attack_damage(q.e,sum*_C.band_total/(n-1),_pl,_f.sid);q.flash=0;
        if(instance_exists(q.e))q.hp=max(0,q.e.hp);}
    _f.pulse=0;
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_kette_text(_sid,_v) {
    var C=fm_kette_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,n=d.chain_base+floor((_v.level-1)/3)+round(d.final.chain*spell_final_share(d,_v.level)),out="";
    if(el!=6)out+="\nGegner in der Kette: "+string(el==1 ? min(n+1,C.ice_cap+1) : n+1)+" | Sprungweite: "+string(round(_v.chain_range));
    switch(el) {
        case 0:out+="\nJede Explosion: "+string(max(1,round(D*C.fuse_part)))+" | Daneben: "+string(max(1,round(D*C.fuse_splash)))+" | Brand "+string(C.fuse_burn_s)+" Sekunden";break;
        case 1:out+="\nTreffer: "+string(max(1,round(D*C.ice_part)))+" | Die Eiswand steht "+string(C.ice_wall_s)+" Sekunden";break;
        case 3:out+="\nJeder Aufprall: "+string(max(1,round(D*C.gust_part)))+" fuer beide";break;
        case 4:out+="\nErster Aufprall: "+string(max(1,round(D*C.rock_part)))+", jeder weitere staerker | Letzter Einschlag ringsum: "+string(max(1,round(D*C.rock_end_part)));break;
        case 5:out+="\nJeder Stern: "+string(max(1,round(D*C.sign_part)))+" | Das Feld dazwischen: "+string(max(1,round(D*C.sign_field)));break;
        case 6:out+="\nBindet "+string(max(C.band_n,n+1))+" Gegner fuer "+string(C.band_s)+" Sekunden | Von jedem Treffer gehen "+string(round(C.band_total*100))+" % auf die anderen ueber";break;
        default:out+="\nJeder Treffer: "+string(round(D));break;
    }
    return out;
}

// ---------------- pictures ----------------
/// Draws one chain (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_kette_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 0:fm_kt_draw_fuse(_f,_t,_w3,g,up);break;
        case 1:fm_kt_draw_ice(_f,_t,_w3,g,up);break;
        case 3:fm_kt_draw_gust(_f,_t,_w3,g,up);break;
        case 4:fm_kt_draw_rock(_f,_t,_w3,g,up);break;
        case 5:fm_kt_draw_sign(_f,_t,_w3,g,up);break;
        case 6:fm_kt_draw_band(_f,_t,_w3,g,up);break;
        default:fm_kt_draw_blade(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// The way of a chain so far as a thin line on the ground from point to point and on to its head (inside fm_pb/fm_pe).
function fm_kt_track(_f,_c,_a,_head=true) {
    var n=array_length(_f.pts);
    for(var i=1;i<n;i++)fm_line(_f.pts[i-1][0],_f.pts[i-1][1],_f.pts[i][0],_f.pts[i][1],_c,_a);
    if(_head && _f.st==0)fm_line(_f.pts[n-1][0],_f.pts[n-1][1],_f.x,_f.y,_c,_a);
}
/// The small stars where a chain struck (upright).
function fm_kt_pops(_f,_R,_w3,_h=14) {
    for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i];if(_w3)w3_up(p.x,p.y);fm_glow(p.x,p.y-_h,14,_R[1],.5*(1-p.age/.3));fm_pb();fm_gs_star(p.x,p.y-_h,_R,p.age/.3);fm_pe();}
}
/// Sprungklinge: its way as a thin line on the ground with a ring where it struck; the blade in the air, turning as
/// it flies; a star at every hit.
function fm_kt_draw_blade(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(_f.el),a=fm_fade(_f,.02,.25);
    if(_g){fm_pb();fm_kt_track(_f,R[2],.55*a);
        for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i],u=p.age/.3;fm_ring(p.x,p.y,5+u*10,R[1],(1-u)*.8);}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_glow(_f.x,_f.y-10,9,R[1],.5*a);fm_pb();fm_nv_blade(_f.x,_f.y-9,_f.dir+_t*900,R,a);fm_pe();}
    fm_kt_pops(_f,R,_w3);
}
/// Lunte: the fuse as a dark cord on the ground with a glowing core that creeps along it, a small flame over every
/// enemy it has linked; then the blasts: a ring that runs out, a ball of fire and sparks.
function fm_kt_draw_fuse(_f,_t,_w3,_g,_up) {
    if(S3D_BODIES){s3d_draw(_f,_w3,_g,_up);return;}
    var C=fm_kette_cfg(),R=fm_ramp(0),sd=_f.seed,a=fm_fade(_f,.02,.3),n=array_length(_f.pts);
    if(_g){fm_pb();fm_kt_track(_f,c_black,.6*a);
        for(var i=1;i<n;i++){var ax=_f.pts[i-1][0],ay=_f.pts[i-1][1],bx=_f.pts[i][0],by=_f.pts[i][1],m=max(2,round(point_distance(ax,ay,bx,by)/5));
            for(var k=0;k<m;k++){var u=frac(k/m+_t*.7);fm_q(lerp(ax,bx,u),lerp(ay,by,u)+1,R[fm_h(k+i*40,sd+floor(_t*10)*.01)<.4 ? 1 : 2],.7*a);}}
        if(_f.st==0){for(var k=0;k<6;k++)fm_q(_f.x-lengthdir_x(k*2,_f.dir),_f.y-lengthdir_y(k*2,_f.dir),R[k<2 ? 0 : 1],1-k/6);}
        for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i],u=p.age/.3;fm_ring(p.x,p.y,8+u*(C.fuse_r-8),R[0],1-u);fm_ring(p.x,p.y,9+u*(C.fuse_r-8),R[2],.7*(1-u));}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_glow(_f.x,_f.y-3,9,R[1],.6);fm_pb();fm_fl_flame(_f.x,_f.y,7,R,_t,sd,1);
        for(var k=0;k<4;k++){var hh=fm_h(k,sd+floor(_t*14)*.01);fm_q(_f.x+(hh-.5)*10,_f.y-4-fm_h(k+5,sd+floor(_t*14)*.01)*9,R[0],.9);}
        fm_pe();}
    if(_f.st<=1)for(var i=(_f.st==1 ? _f.k : 0);i<array_length(_f.linked);i++){var e=_f.linked[i];if(!instance_exists(e))continue;
        if(_w3)w3_up(e.x,e.y);fm_pb();fm_fl_flame(e.x,fm_head_y(e)+6,8+sin(_t*9+i)*2,R,_t,sd+i,a);fm_pe();}
    for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i],u=p.age/.3;if(_w3)w3_up(p.x,p.y);fm_glow(p.x,p.y-14,C.fuse_r*(.5+u*.6),R[1],.7*(1-u));fm_pb();
        fm_disc(p.x,p.y-14,max(1,(1-u)*12),R[u<.3 ? 0 : 1],1-u);
        for(var k=0;k<12;k++){var ang=k*30+fm_h(k,sd+i)*20,rr=6+u*(C.fuse_r*.9)*(.6+.4*fm_h(k+3,sd+i));fm_q(p.x+lengthdir_x(rr,ang),p.y-14+lengthdir_y(rr,ang)*.8,R[k mod 3==0 ? 0 : 2],1-u);}
        fm_pe();}
}
/// Kaeltebruecke: a frosted track on the ground; on every wall a row of crystals that grow up one after the other and
/// stand, tall in the middle of the wall; they sink as the wall goes.
function fm_kt_draw_ice(_f,_t,_w3,_g,_up) {
    var C=fm_kette_cfg(),R=fm_ramp(1),sd=_f.seed,a=fm_fade(_f,.02,.4);
    if(_g){fm_pb();fm_kt_track(_f,R[2],.5*a);
        for(var w=0;w<array_length(_f.walls);w++){var s=_f.walls[w],wlen=point_distance(s[0],s[1],s[2],s[3]),gr=clamp(s[4]/.25,0,1),nx=(s[3]-s[1])/max(1,wlen),ny=-(s[2]-s[0])/max(1,wlen);
            for(var o=-1;o<=1;o++)fm_line(s[0]+nx*o*C.ice_w*.6,s[1]+ny*o*C.ice_w*.6,lerp(s[0],s[2],gr)+nx*o*C.ice_w*.6,lerp(s[1],s[3],gr)+ny*o*C.ice_w*.6,R[o==0 ? 1 : 3],(o==0 ? .7 : .45)*a);
            for(var i=0;i<round(wlen*.3*gr);i++){var u=fm_h(i+w*90,sd)*gr;fm_q(lerp(s[0],s[2],u)+nx*(fm_h(i+w*90+5,sd)-.5)*C.ice_w*2.4,lerp(s[1],s[3],u)+ny*(fm_h(i+w*90+5,sd)-.5)*C.ice_w*2.4,R[1],.6*a);}}
        fm_pe();}
    if(!_up)return;
    var L=[];
    for(var w=0;w<array_length(_f.walls);w++){var s=_f.walls[w],wlen=point_distance(s[0],s[1],s[2],s[3]),m=max(2,round(wlen/9));
        for(var i=0;i<=m;i++){var u=i/m,gr=clamp((s[4]-u*.2)/.15,0,1);if(gr<=0)continue;
            array_push(L,[lerp(s[0],s[2],u)+(fm_h(i+w*50,sd)-.5)*4,lerp(s[1],s[3],u)+(fm_h(i+w*50+9,sd)-.5)*4,(12+sin(u*pi)*10+fm_h(i+w*50+3,sd)*6)*gr,i+w*50]);}}
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<array_length(L);i++){var q=L[i];if(_w3)w3_up(q[0],q[1]);fm_pb();fm_fl_shard(q[0],q[1],q[2]*a,R,q[3]+sd,a);fm_pe();}
    if(_f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_shot_draw(_f.x,_f.y-8,_f.dir,14,1,1,_t,sd);}
    fm_kt_pops(_f,R,_w3);
}
/// Boeenwurf: streaks of wind on the ground along its way; the gust as a bright curl that flies ahead or wraps the
/// enemy it throws; a ring and a star at every impact.
function fm_kt_draw_gust(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(3),sd=_f.seed,a=fm_fade(_f,.02,.25);
    if(_g){fm_pb();fm_kt_track(_f,R[2],.4*a);
        var n=array_length(_f.pts);
        for(var i=1;i<n;i++){var ax=_f.pts[i-1][0],ay=_f.pts[i-1][1],bx=_f.pts[i][0],by=_f.pts[i][1],dir=point_direction(ax,ay,bx,by);
            for(var k=0;k<5;k++){var u=frac(fm_h(k+i*9,sd)+_t*1.4),off=(fm_h(k+i*9+4,sd)-.5)*14,px=lerp(ax,bx,u)+lengthdir_x(off,dir+90),py=lerp(ay,by,u)+lengthdir_y(off,dir+90);fm_line(px,py,px+lengthdir_x(7,dir),py+lengthdir_y(7,dir),R[1],.5*a);}}
        for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i],u=p.age/.3;fm_wash(p.x,p.y,9+u*13,R[1],(1-u)*.3);}
        fm_pe();}
    if(!_up)return;
    if(_f.st<=1){var hy=_f.y-12-((_f.st==1 && instance_exists(_f.ball)) ? _f.ball.fm_lift : 0);if(_w3)w3_up(_f.x,_f.y);fm_pb();
        for(var k=0;k<26;k++){var u=k/26,ang=_t*900+u*400,rr=3+u*(_f.st==1 ? 15 : 9);fm_q(_f.x+lengthdir_x(rr,ang),hy+lengthdir_y(rr,ang)*.7,R[u<.3 ? 0 : (u<.7 ? 1 : 2)],(1-u*.5)*a);}
        fm_pe();}
    fm_kt_pops(_f,R,_w3);
}
/// Prellstein: its hops as short dark dents on the ground and its shadow; the rock in the air, bigger after every
/// impact; its last impact: rings that run out, rock teeth round the place and dust.
function fm_kt_draw_rock(_f,_t,_w3,_g,_up) {
    var C=fm_kette_cfg(),R=fm_ramp(4),sd=_f.seed,a=fm_fade(_f,.02,.3);
    if(_g){fm_pb();
        for(var i=1;i<array_length(_f.pts);i++){var p=_f.pts[i];fm_disc(p[0],p[1],4+i,c_black,.35*a);fm_ring(p[0],p[1],5+i,R[3],.6*a);}
        if(_f.st==0)fm_disc(_f.x,_f.y,max(2,_f.r*(1-_f.h/90)),c_black,.3*a);
        for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i],u=p.age/.3;fm_ring(p.x,p.y,6+u*14,R[1],(1-u)*.8);}
        if(_f.st==1 && _f.hops>0 && _f.pulse<.45){var u=_f.pulse/.45;fm_ring(_f.ex,_f.ey,10+u*(C.rock_end_r-10),R[0],1-u);fm_ring(_f.ex,_f.ey,11+u*(C.rock_end_r-10),R[2],1-u);fm_ring(_f.ex,_f.ey,(10+u*(C.rock_end_r-10))*.6,R[3],.6*(1-u));}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_pb();fm_gs_boulder(_f.x,_f.y-_f.r-_f.h,_f.r,R,_t*8,a);fm_pe();}
    else if(_f.hops>0 && _f.pulse<.45){var p=_f.pulse,th=p<.07 ? p/.07 : max(0,1-(p-.07)/.38),L=[];
        for(var i=0;i<12;i++){var ang=i*30+fm_h(i,sd)*20,rr=C.rock_end_r*(.35+.6*fm_h(i+12,sd));array_push(L,[_f.ex+lengthdir_x(rr,ang),_f.ey+lengthdir_y(rr,ang),fm_h(i+24,sd)]);}
        array_sort(L,function(_p,_q){return _p[1]-_q[1];});
        for(var i=0;i<12;i++){var q=L[i];if(_w3)w3_up(q[0],q[1]);fm_pb();fm_nv_rock(q[0],q[1],(9+q[2]*10)*th,R,a);fm_pe();}
        if(_w3)w3_up(_f.ex,_f.ey);fm_pb();fm_gs_boulder(_f.ex,_f.ey-_f.r*(1-p/.45),_f.r,R,0,a*(1-p/.45));fm_pe();}
    fm_kt_pops(_f,R,_w3);
}
/// Sternzeichen: the lines of the sign bright on the ground from star to star, a small star over each of its points;
/// as the field flares, its whole inside lights up for a moment, with a bright rim.
function fm_kt_draw_sign(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(5),sd=_f.seed,a=fm_fade(_f,.02,.4),n=array_length(_f.pts),fl=_f.st==2 ? clamp(1-_f.pulse/.45,0,1) : 0;
    if(_g){fm_pb();
        for(var i=2;i<n;i++){fm_line(_f.pts[i-1][0],_f.pts[i-1][1],_f.pts[i][0],_f.pts[i][1],R[1],.9*a);fm_line(_f.pts[i-1][0],_f.pts[i-1][1]+1,_f.pts[i][0],_f.pts[i][1]+1,R[2],.6*a);}
        if(_f.st==0)fm_line(_f.pts[n-1][0],_f.pts[n-1][1],_f.x,_f.y,R[n==1 ? 2 : 1],(n==1 ? .5 : .9)*a);
        var H=_f.hull,hn=array_length(H);
        if(hn>=2 && _f.st>=1){for(var i=0;i<hn;i++){var p=H[i],q=H[(i+1) mod hn];fm_line(p[0],p[1],q[0],q[1],R[fl>0 ? 0 : 2],(fl>0 ? fl : .45+.35*clamp(_f.t/.35,0,1))*a);}}
        if(fl>0 && hn>=3){var y0=H[0][1],y1=H[0][1];for(var i=1;i<hn;i++){y0=min(y0,H[i][1]);y1=max(y1,H[i][1]);}
            for(var yy=floor(y0);yy<=y1;yy+=2){var xa=1000000,xb=-1000000;
                for(var i=0;i<hn;i++){var p=H[i],q=H[(i+1) mod hn];if((p[1]<=yy)!=(q[1]<=yy)){var xx=p[0]+(yy-p[1])/(q[1]-p[1])*(q[0]-p[0]);xa=min(xa,xx);xb=max(xb,xx);}}
                if(xb>xa)fm_run(xa,xb,yy,R[1],.4*fl);}}
        fm_pe();}
    if(!_up)return;
    for(var i=1;i<n;i++){var p=_f.pts[i],tw=.7+.3*sin(_t*7+i*2),s=3+(fl>0 ? 2 : 0);if(_w3)w3_up(p[0],p[1]);fm_glow(p[0],p[1]-14,8+fl*10,R[1],.45*tw*a);fm_pb();
        fm_q(p[0],p[1]-14,R[0],a);for(var k=1;k<=s;k++){var al=tw*(1-k/(s+1)*.5)*a;fm_q(p[0]+k,p[1]-14,R[k<2 ? 0 : 1],al);fm_q(p[0]-k,p[1]-14,R[k<2 ? 0 : 1],al);fm_q(p[0],p[1]-14+k,R[k<2 ? 0 : 1],al);fm_q(p[0],p[1]-14-k,R[k<2 ? 0 : 1],al);}
        fm_pe();}
    if(_f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_shot_draw(_f.x,_f.y-12,_f.dir,14,5,1,_t,sd);}
}
/// Schicksalsband: a dark band on the ground from linked enemy to linked enemy, with pixels that wander along it; a
/// small dark sign over each of them; when one is struck, the band flashes bright towards the others.
function fm_kt_draw_band(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(6),sd=_f.seed,a=fm_fade(_f,.05,.3),n=array_length(_f.links),hot=_f.pulse<.2 ? 1-_f.pulse/.2 : 0;
    if(_g){fm_pb();
        for(var i=1;i<n;i++){var p=_f.links[i-1],q=_f.links[i];fm_line(p.x,p.y+1,q.x,q.y+1,c_black,.5*a);fm_line(p.x,p.y,q.x,q.y,hot>0 ? R[1] : R[2],(.6+.4*hot)*a);
            var m=max(2,round(point_distance(p.x,p.y,q.x,q.y)/9));for(var k=0;k<m;k++){var u=frac(k/m+_t*.5);fm_q(lerp(p.x,q.x,u)+(fm_h(k+i*30,sd)-.5)*5,lerp(p.y,q.y,u)+(fm_h(k+i*30+7,sd)-.5)*5,R[hot>0 ? 0 : 1],.8*a);}}
        for(var i=0;i<n;i++){var q=_f.links[i];fm_wash(q.x,q.y,15,c_black,.39*a,.64);if(q.flash<.25)fm_wash(q.x,q.y,19,R[0],.35*(1-q.flash/.25));}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<n;i++){var q=_f.links[i];if(!instance_exists(q.e))continue;if(_w3)w3_up(q.x,q.y);fm_pb();fm_ws_diamond(q.x,fm_head_y(q.e)+round(sin(_t*4+i)*2),R,a);fm_pe();}
}
