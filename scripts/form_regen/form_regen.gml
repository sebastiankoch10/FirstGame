/// K62, form Regen (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Regen", concept board 06_regen.png): things
/// fall from the sky on a place. Seven abilities of their own share the budget of the form (catalog: N impacts, three
/// at rank 1 and more with the rank, each strikes everyone in a small circle with the damage D) and spend it differently:
///   Klingenregen (406, steel)   blades fall one after the other, each on one enemy round the target
///   Feuerstern (650, fire)      one single big meteor: its shadow grows as a warning, then a huge blast, and the crater burns
///   Hagelschlag (651, ice)      very many small hailstones; where they lie the ground is slick: enemies slip and hardly get on
///   Sturmwolke (652, lightning) the cloud hangs over the hero and goes with him: who comes too near gets a bolt
///   Schraegregen (653, wind)    wind sickles sail down at a slant, touch down and glide on flat through the horde
///   Geroellhalde (654, earth)   rocks fall at the near rim of the place and roll across it: who stands in the way is rolled over
///   Neumond (656, dark)         a black moon sinks slowly over the place and draws the enemies under it; then it strikes
/// Licht is the Sternenfall (scripts/spell_v2). First values, untested (fm_regen_cfg). Bosses are never drawn in,
/// pushed or staggered. Each hit marks the element (rx_mark through apply_attack_damage); the shared element extras of
/// the forms (fm_el_hit) are not added. Look: technique "Kern mit Schwarm" (scripts/forms): shadows, rims and tracks
/// flat on the ground under the figures; what falls, burns and flashes stands upright.
function fm_regen_cfg() {
    static c={
        blade_gap:.14,blade_fall:.28,blade_part:1.6,blade_reach:140,
        star_wait:1.2,star_r:2.2,star_part:.8,star_crater:.7,star_burn_s:3,star_tick:.5,star_tick_part:.12,star_burn_t:2,star_burn_part:.1,
        hail_per:6,hail_s:2.5,hail_area:2.6,hail_r:14,hail_part:.22,hail_fall:.22,hail_ice_s:4,hail_slow:.45,hail_slow_boss:.8,hail_slide:70,hail_slip_every:.7,
        cloud_s:6,cloud_r:2.4,cloud_per:3,cloud_part:.6,cloud_lock:1,cloud_stun:.25,cloud_h:124,
        sickle_gap:.16,sickle_fall:.3,sickle_len:220,sickle_speed:520,sickle_w:13,sickle_part:.7,sickle_push:50,
        scree_gap:.12,scree_fall:.3,scree_r:20,scree_part:.5,scree_roll:2.2,scree_speed:230,scree_w:15,scree_roll_part:.6,scree_stun:.25,scree_push:90,
        moon_s:2.2,moon_r:2,moon_pull_r:3.4,moon_pull0:30,moon_pull1:170,moon_part:.75};
    return c;
}
/// Casts the Regen of ability _sid on the place (_tx,_ty) (fm_cast). (_x,_y): the hero, _aim: his direction to the
/// place, _el: element of the entry (-1 steel). _v.stages impacts, _v.radius the circle of one. Returns the sound cue.
function fm_regen_cast(_sid,_el,_x,_y,_tx,_ty,_aim,_v,_lv) {
    var C=fm_regen_cfg(),mode=fm_own(_sid) ? _el : -1,n=max(1,_v.stages),r=_v.radius,D=_v.damage,cue="skill_113"; // the form with a foreign element (tests, older states) stays the Klingenregen in that colour
    var f=fm_fx_add({kind:"regen",mode:mode,x:_tx,y:_ty,dmg:D,sid:_sid,lv:_lv,el:_el,r:r,n:n,dur:6,t:0,st:0,pulse:9,dir:_aim,pops:[],drops:[]}),sd=f.seed;
    switch(mode) {
        case 0:f.R=r*C.star_r;f.next=C.star_tick;f.dur=C.star_wait+C.star_burn_s+.5;cue="fireball";break;
        case 1:{f.R=r*C.hail_area;var m=n*C.hail_per;
            for(var i=0;i<m;i++){var ang=fm_h(i,sd)*360,rr=f.R*sqrt(fm_h(i+m,sd));
                array_push(f.drops,{x:_tx+lengthdir_x(rr,ang),y:_ty+lengthdir_y(rr,ang),at:(i+fm_h(i+2*m,sd)*.8)/m*C.hail_s,aimed:(i mod 2)==1,set:false,done:false,land:0});}
            f.slip=0;f.dur=C.hail_s+C.hail_fall+C.hail_ice_s+.5;cue="ice";break;}
        case 2:f.R=r*C.cloud_r;f.x=_x;f.y=_y;f.left=n*C.cloud_per;f.gap=C.cloud_s/f.left;f.next=.3;f.lock=[];f.bolts=[];f.dur=C.cloud_s+.5;cue="lightning";break;
        case 3:{for(var i=0;i<n;i++){var off=((i mod 5)-2)*20+(fm_h(i,sd)-.5)*8,back=46+(i div 5)*10,px=_tx-lengthdir_x(back,_aim)+lengthdir_x(off,_aim+90),py=_ty-lengthdir_y(back,_aim)+lengthdir_y(off,_aim+90);
                array_push(f.drops,{x:px,y:py,sx:px,sy:py,dir:_aim+((i mod 5)-2)*3,at:i*C.sickle_gap,way:0,st:0,hit:[]});}
            f.dur=n*C.sickle_gap+C.sickle_fall+C.sickle_len/C.sickle_speed+.4;cue="nova_cast";break;}
        case 4:{f.R=r*C.scree_roll;f.len=f.R*2;
            for(var i=0;i<n;i++){var off=((i mod 5)-2)*f.R*.38+(fm_h(i,sd)-.5)*10,back=f.R+(i div 5)*16,px=_tx-lengthdir_x(back,_aim)+lengthdir_x(off,_aim+90),py=_ty-lengthdir_y(back,_aim)+lengthdir_y(off,_aim+90);
                array_push(f.drops,{x:px,y:py,sx:px,sy:py,at:i*C.scree_gap,way:0,st:0,hit:[],rad:9+round(fm_h(i+9,sd)*5),rest:0});}
            f.dur=n*C.scree_gap+C.scree_fall+f.len/C.scree_speed+.9;cue="heavy_ring";break;}
        case 6:f.R=r*C.moon_r;f.pull=r*C.moon_pull_r;f.dur=C.moon_s+.6;cue="skill_114";break;
        default:{var T=spell_targets(_tx,_ty-10,C.blade_reach),L=[];
            for(var i=0;i<array_length(T);i++)array_push(L,[point_distance(T[i].x,T[i].y,_tx,_ty),T[i]]);
            array_sort(L,function(_p,_q){return _p[0]-_q[0];});
            var m=array_length(L);
            for(var i=0;i<n;i++){var e=m>0 ? L[i mod m][1] : noone;array_push(f.drops,{e:e,x:m>0 ? e.x : _tx+lengthdir_x(24,i*137),y:m>0 ? e.y : _ty+lengthdir_y(16,i*137),at:.1+i*C.blade_gap,st:0,land:0});}
            f.dur=.1+n*C.blade_gap+C.blade_fall+.6;break;}
    }
    return cue;
}
/// One simulation step of a rain (fm_fx_step). t: its own time, pulse: the time since its last event, for the pictures.
function fm_regen_step(_f,_dt) {
    var C=fm_regen_cfg(),pl=ObjectPlayer;if(!instance_exists(pl))return;
    _f.t+=_dt;_f.pulse+=_dt;
    for(var i=array_length(_f.pops)-1;i>=0;i--){_f.pops[i].age+=_dt;if(_f.pops[i].age>.3)array_delete(_f.pops,i,1);}
    switch(_f.mode) {
        case 0:fm_rg_star(_f,_dt,C);break;
        case 1:fm_rg_hail(_f,_dt,C);break;
        case 2:fm_rg_cloud(_f,_dt,C,pl);break;
        case 3:fm_rg_sickles(_f,_dt,C);break;
        case 4:fm_rg_scree(_f,_dt,C);break;
        case 6:fm_rg_moon(_f,_dt,C);break;
        default:fm_rg_blades(_f,_dt,C);break;
    }
}
/// Klingenregen: every blade falls on its enemy and follows it down; if that one is dead when the blade starts, it
/// takes another one round the place. It strikes this one enemy only.
function fm_rg_blades(_f,_dt,_C) {
    for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];if(d.st==2 || _f.t<d.at)continue;
        if(d.st==0){d.st=1;
            if(!instance_exists(d.e) || d.e.hp<=0){var T=spell_targets(_f.x,_f.y-10,_C.blade_reach);d.e=array_length(T)>0 ? T[i mod array_length(T)] : noone;}}
        if(instance_exists(d.e) && d.e.hp>0){d.x=d.e.x;d.y=d.e.y;}
        if(_f.t<d.at+_C.blade_fall)continue;
        d.st=2;d.land=_f.t;array_push(_f.pops,{x:d.x,y:d.y,age:0});fg_sfx("e_wind_hit");
        if(instance_exists(d.e) && d.e.hp>0)spell_v2_hit(d.e,max(1,_f.dmg*_C.blade_part),_f.sid,_f.lv);}
}
function fm_rg_burn(_e,_dmg,_f,_C) {
    if(spell_v2_hit(_e,max(1,_dmg),_f.sid,_f.lv) && instance_exists(_e)){_e.burn_time=max(_e.burn_time,round(_C.star_burn_t*room_speed));_e.burn_dps=max(_e.burn_dps,_f.dmg*_C.star_burn_part);_e.burn_spell_id=_f.sid;_e.burn_quiet=true;}
}
/// Feuerstern: the shadow grows (st 0), then the meteor strikes everyone in its wide circle with the damage of all
/// impacts of the form at once; the crater burns on (st 1) and strikes who stands in it again and again.
function fm_rg_star(_f,_dt,_C) {
    if(_f.st==0){if(_f.t<_C.star_wait)return;
        _f.st=1;_f.pulse=0;fg_sfx("e_fire_big");light_own(_f.x,_f.y,_f.R*2.2,fm_col(0,1),1,.3);
        var T=spell_targets(_f.x,_f.y-10,_f.R);for(var i=0;i<array_length(T);i++)fm_rg_burn(T[i],_f.dmg*_f.n*_C.star_part,_f,_C);
        return;}
    if(_f.st!=1)return;
    if(_f.t>=_C.star_wait+_C.star_burn_s){_f.st=2;_f.dur=min(_f.dur,_f.age+.4);return;}
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.star_tick;
    var T=spell_targets(_f.x,_f.y-10,_f.R*_C.star_crater);for(var i=0;i<array_length(T);i++)fm_rg_burn(T[i],_f.dmg*_C.star_tick_part,_f,_C);
}
/// Hagelschlag: the stones fall one after the other all over the place, every second one at an enemy on it; each
/// strikes who stands where it lands. From the first stone on the ground is slick (st 1): everyone on it is slowed
/// hard, normal enemies slip to and fro.
function fm_rg_hail(_f,_dt,_C) {
    for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];if(d.done || _f.t<d.at)continue;
        if(!d.set){d.set=true;
            if(d.aimed){var T0=spell_targets(_f.x,_f.y-10,_f.R),m=array_length(T0);
                if(m>0){var e0=T0[floor(fm_h(i,_f.seed+3)*m) mod m];d.x=e0.x+(fm_h(i+5,_f.seed)-.5)*12;d.y=e0.y+(fm_h(i+9,_f.seed)-.5)*8;}}}
        if(_f.t<d.at+_C.hail_fall)continue;
        d.done=true;d.land=_f.t;if(_f.st==0)_f.st=1;
        spell_v2_area(d.x,d.y-10,_C.hail_r,max(1,_f.dmg*_C.hail_part),_f.sid,_f.lv);}
    if(_f.st!=1)return;
    if(_f.t>_C.hail_s+_C.hail_fall+_C.hail_ice_s){_f.st=2;_f.dur=min(_f.dur,_f.age+.4);return;}
    _f.slip-=_dt;var shove=_f.slip<=0;if(shove)_f.slip+=_C.hail_slip_every;
    var T=spell_targets(_f.x,_f.y-10,_f.R);
    for(var i=0;i<array_length(T);i++){var e=T[i],boss=boss_is_actor(e);
        e.slow_factor=min(e.slow_time>0 ? e.slow_factor : 1,boss ? _C.hail_slow_boss : _C.hail_slow);e.slow_time=max(e.slow_time,round(.3*room_speed));
        if(shove && !boss && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy)){var a=fm_h(floor(abs(e.x)*7+abs(e.y)*13) mod 997,_f.seed+floor(_f.t*3))*360;e.knock_vx=lengthdir_x(_C.hail_slide,a);e.knock_vy=lengthdir_y(_C.hail_slide,a);}}
}
/// Sturmwolke: stays over the hero. As long as it has bolts left, it strikes the nearest enemy in its circle that it
/// has not struck in the last moment; if nobody is near, the bolt waits. lock: [id, until] of those struck lately.
function fm_rg_cloud(_f,_dt,_C,_pl) {
    _f.x=_pl.x;_f.y=_pl.y;
    for(var i=array_length(_f.bolts)-1;i>=0;i--){_f.bolts[i].age+=_dt;if(_f.bolts[i].age>.22)array_delete(_f.bolts,i,1);}
    for(var i=array_length(_f.lock)-1;i>=0;i--)if(_f.lock[i][1]<=_f.t)array_delete(_f.lock,i,1);
    if(_f.st!=0)return;
    if(_f.t>=_C.cloud_s || _f.left<=0){_f.st=1;_f.dur=min(_f.dur,_f.age+.5);return;}
    _f.next-=_dt;if(_f.next>0)return;
    var T=spell_targets(_f.x,_f.y-10,_f.R),best=noone,bd=1000000;
    for(var i=0;i<array_length(T);i++){var e=T[i],locked=false;
        for(var k=0;k<array_length(_f.lock);k++)if(_f.lock[k][0]==e.id){locked=true;break;}
        if(locked)continue;
        var dd=point_distance(e.x,e.y,_f.x,_f.y);if(dd<bd){bd=dd;best=e;}}
    if(!instance_exists(best)){_f.next=0;return;}
    _f.next=_f.gap;_f.left--;_f.pulse=0;array_push(_f.lock,[best.id,_f.t+_C.cloud_lock]);array_push(_f.bolts,{x:best.x,y:best.y,age:0,s:_f.left});
    fg_sfx("e_bolt_big");light_own(best.x,best.y,70,fm_col(2,1),.8,.15);
    if(spell_v2_hit(best,max(1,_f.dmg*_C.cloud_part),_f.sid,_f.lv) && instance_exists(best) && best.hp>0 && !boss_is_actor(best)){best.hit_stun=max(best.hit_stun,_C.cloud_stun);best.shock_time=max(best.shock_time,round(_C.cloud_stun*room_speed));}
}
/// Schraegregen: every sickle sails down to its place (st 0), then glides flat along its line (st 1) and strikes
/// everyone on its way once; normal enemies are pushed along a little.
function fm_rg_sickles(_f,_dt,_C) {
    var live=false;
    for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];if(d.st==2)continue;
        live=true;if(_f.t<d.at+_C.sickle_fall)continue;
        if(d.st==0){d.st=1;array_push(_f.pops,{x:d.x,y:d.y,age:0});}
        var stp=min(_C.sickle_speed*_dt,_C.sickle_len-d.way),nx=d.x+lengthdir_x(stp,d.dir),ny=d.y+lengthdir_y(stp,d.dir),T=fm_st_seg(d.x,d.y,nx,ny,_C.sickle_w);
        for(var k=0;k<array_length(T);k++){var e=T[k];if(array_contains(d.hit,e.id))continue;
            array_push(d.hit,e.id);
            if(spell_v2_hit(e,max(1,_f.dmg*_C.sickle_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e) && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy)){e.knock_vx=lengthdir_x(_C.sickle_push,d.dir);e.knock_vy=lengthdir_y(_C.sickle_push,d.dir);}}
        d.x=nx;d.y=ny;d.way+=stp;if(d.way>=_C.sickle_len-.01)d.st=2;}
    if(!live && _f.st==0){_f.st=1;_f.dur=min(_f.dur,_f.age+.3);}
}
function fm_rg_crush(_e,_dmg,_f,_C) {
    if(spell_v2_hit(_e,max(1,_dmg),_f.sid,_f.lv) && instance_exists(_e) && _e.hp>0 && !boss_is_actor(_e)){_e.hit_stun=max(_e.hit_stun,_C.scree_stun);if(!(variable_instance_exists(_e,"troom_dummy") && _e.troom_dummy)){_e.knock_vx=lengthdir_x(_C.scree_push,_f.dir);_e.knock_vy=lengthdir_y(_C.scree_push,_f.dir);}}
}
/// Geroellhalde: every rock falls at the near rim (st 0) and strikes who stands there; then it rolls across the place
/// (st 1) and rolls over everyone in its way once: struck, and normal enemies stagger and are pushed along.
function fm_rg_scree(_f,_dt,_C) {
    var live=false;
    for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];if(d.st==2)continue;
        live=true;if(_f.t<d.at+_C.scree_fall)continue;
        if(d.st==0){d.st=1;array_push(_f.pops,{x:d.x,y:d.y,age:0});fg_sfx("e_earth_hit");
            var T0=spell_targets(d.x,d.y-10,_C.scree_r);for(var k=0;k<array_length(T0);k++){array_push(d.hit,T0[k].id);fm_rg_crush(T0[k],_f.dmg*_C.scree_part,_f,_C);}} // who it fell on is not rolled over as well
        var stp=min(_C.scree_speed*_dt,_f.len-d.way),nx=d.x+lengthdir_x(stp,_f.dir),ny=d.y+lengthdir_y(stp,_f.dir),T=fm_st_seg(d.x,d.y,nx,ny,_C.scree_w);
        for(var k=0;k<array_length(T);k++){var e=T[k];if(array_contains(d.hit,e.id))continue;
            array_push(d.hit,e.id);fm_rg_crush(e,_f.dmg*_C.scree_roll_part,_f,_C);}
        d.x=nx;d.y=ny;d.way+=stp;if(d.way>=_f.len-.01){d.st=2;d.rest=_f.t;}}
    if(!live && _f.st==0){_f.st=1;_f.dur=min(_f.dur,_f.age+.8);}
}
/// Neumond: while the moon sinks (st 0) it draws normal enemies round the place under it, the harder the lower it
/// hangs; then it strikes everyone in its circle with the damage of all impacts of the form at once.
function fm_rg_moon(_f,_dt,_C) {
    if(_f.st!=0)return;
    var u=clamp(_f.t/_C.moon_s,0,1);
    if(u>=1){_f.st=1;_f.pulse=0;_f.dur=min(_f.dur,_f.age+.5);fg_sfx("e_dark_big");light_own(_f.x,_f.y,_f.R*2,fm_col(6,1),.8,.25);
        var T0=spell_targets(_f.x,_f.y-10,_f.R);for(var i=0;i<array_length(T0);i++)spell_v2_hit(T0[i],max(1,_f.dmg*_f.n*_C.moon_part),_f.sid,_f.lv);
        return;}
    var pull=lerp(_C.moon_pull0,_C.moon_pull1,u*u)*_dt,T=spell_targets(_f.x,_f.y-10,_f.pull);
    for(var i=0;i<array_length(T);i++){var e=T[i];if(boss_is_actor(e) || (variable_instance_exists(e,"troom_dummy") && e.troom_dummy))continue;
        var dd=point_distance(e.x,e.y,_f.x,_f.y);if(dd<6)continue;
        var stp=min(dd-4,pull),a=point_direction(e.x,e.y,_f.x,_f.y),nx=e.x+lengthdir_x(stp,a),ny=e.y+lengthdir_y(stp,a);
        if(!scenery_point_blocked(nx,ny,e.contact_radius)){e.x=nx;e.y=ny;}}
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_regen_text(_sid,_v) {
    var C=fm_regen_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,n=max(1,_v.stages),out="";
    switch(el) {
        case 0:out+="\nEinschlag: "+string(max(1,round(D*n*C.star_part)))+" im weiten Umkreis | Der Krater brennt "+string(C.star_burn_s)+" Sekunden";break;
        case 1:out+="\nHagelkoerner: "+string(n*C.hail_per)+", je "+string(max(1,round(D*C.hail_part)))+" | Glatter Boden "+string(C.hail_ice_s)+" Sekunden";break;
        case 2:out+="\nBlitze: "+string(n*C.cloud_per)+", je "+string(max(1,round(D*C.cloud_part)))+" | Die Wolke bleibt "+string(C.cloud_s)+" Sekunden ueber dir";break;
        case 3:out+="\nWindsicheln: "+string(n)+", je "+string(max(1,round(D*C.sickle_part)))+" fuer jeden auf ihrer Bahn";break;
        case 4:out+="\nFelsen: "+string(n)+" | Aufschlag: "+string(max(1,round(D*C.scree_part)))+" | Ueberrollt: "+string(max(1,round(D*C.scree_roll_part)));break;
        case 6:out+="\nAufschlag: "+string(max(1,round(D*n*C.moon_part)))+" | Der Mond sinkt "+string_format(C.moon_s,0,1)+" Sekunden und zieht die Gegner unter sich";break;
        default:out+="\nKlingen: "+string(n)+", je "+string(max(1,round(D*C.blade_part)))+" auf einen Gegner";break;
    }
    return out;
}

// ---------------- pictures ----------------
/// A blade falling point first, its point at (_x,_y): bright edge to the left, dark one to the right, guard and grip
/// on top (inside fm_pb/fm_pe).
function fm_rg_blade(_x,_y,_R,_a) {
    for(var k=0;k<20;k++){
        if(k<3){fm_q(_x,_y-k,_R[0],_a);continue;}
        fm_q(_x-1,_y-k,_R[1],_a);fm_q(_x,_y-k,_R[0],_a);fm_q(_x+1,_y-k,_R[3],_a);}
    fm_run(_x-3,_x+3,_y-20,_R[1],_a);fm_run(_x-3,_x+3,_y-21,_R[3],_a);
    for(var k=22;k<26;k++)fm_q(_x,_y-k,_R[2],_a);
}
/// A jagged bolt through the air from the height _h0 over (_x0,_y0) to the height _h1 over (_x1,_y1). Every piece
/// stands at its own place (3D), so it sets its own batches: call it outside fm_pb/fm_pe.
function fm_rg_bolt(_x0,_y0,_h0,_x1,_y1,_h1,_R,_sd,_a,_w3) {
    // K78: a thin line of single pixels with a kink every 18 px or so and a spark here and there (six broad pieces
    // read as a straight beam over a long way)
    var n=clamp(ceil(point_distance(_x0,_y0-_h0,_x1,_y1-_h1)/18),4,16),px=_x0,py=_y0,ph=_h0;
    for(var k=1;k<=n;k++){var u=k/n,j=k<n ? (fm_h(k,_sd)-.5)*16 : 0,jh=k<n ? (fm_h(k+20,_sd)-.5)*10 : 0,qx=lerp(_x0,_x1,u)+j,qy=lerp(_y0,_y1,u),qh=lerp(_h0,_h1,u)+jh;
        if(_w3)w3_up((px+qx)*.5,(py+qy)*.5);fm_pb();fm_line(px,py-ph,qx,qy-qh,_R[0],_a);fm_line(px+1,py-ph,qx+1,qy-qh,_R[1],.6*_a);
        if((k mod 3)==0)fm_q(qx+(fm_h(k+40,_sd)-.5)*10,qy-qh+(fm_h(k+60,_sd)-.5)*8,_R[1],.8*_a);
        fm_pe();px=qx;py=qy;ph=qh;}
}
/// Draws one rain (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_regen_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 0:fm_rg_draw_star(_f,_t,_w3,g,up);break;
        case 1:fm_rg_draw_hail(_f,_t,_w3,g,up);break;
        case 2:fm_rg_draw_cloud(_f,_t,_w3,g,up);break;
        case 3:fm_rg_draw_sickles(_f,_t,_w3,g,up);break;
        case 4:fm_rg_draw_scree(_f,_t,_w3,g,up);break;
        case 6:fm_rg_draw_moon(_f,_t,_w3,g,up);break;
        default:fm_rg_draw_blades(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// Klingenregen: a small ring closes on the ground where a blade will land; the blade falls point first, stands in
/// the ground for a moment and fades; a star and a ring that runs out where it struck.
function fm_rg_draw_blades(_f,_t,_w3,_g,_up) {
    var C=fm_regen_cfg(),R=fm_ramp(_f.el),a=fm_fade(_f,.02,.3);
    if(_g){fm_pb();
        for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];
            if(d.st==1){var p=clamp((_f.t-d.at)/C.blade_fall,0,1);fm_ring(d.x,d.y,12-p*7,R[1],(.3+.6*p)*a);fm_disc(d.x,d.y,2+p*2,c_black,.3*p*a);}
            else if(d.st==2){var u=(_f.t-d.land)/.3;if(u<1){fm_ring(d.x,d.y,5+u*12,R[1],(1-u)*.9);fm_ring(d.x,d.y,6+u*12,R[2],(1-u)*.6);}}}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];
        if(d.st==1){var p=clamp((_f.t-d.at)/C.blade_fall,0,1),hy=d.y-12-(1-p)*150;if(_w3)w3_up(d.x,d.y);fm_glow(d.x,hy-8,10,R[1],.35*a);fm_pb();
            fm_rg_blade(d.x,hy,R,a);for(var k=0;k<5;k++)fm_q(d.x+(k mod 2)*2-1,hy-28-k*5,R[2],(1-k/5)*.7*a);fm_pe();}
        else if(d.st==2){var u=(_f.t-d.land)/.45;if(u<1){if(_w3)w3_up(d.x,d.y);fm_pb();fm_rg_blade(d.x,d.y-6,R,(1-u)*a);fm_pe();}}}
    fm_kt_pops(_f,R,_w3);
}
/// Feuerstern: the rim of its circle lies on the ground from the start, the shadow in it grows; the meteor comes down
/// at a slant with a tail of flames; then the blast: rings that run out and a ball of fire; then the crater: dark
/// ground with a glowing rim, flames standing in it and embers.
function fm_rg_draw_star(_f,_t,_w3,_g,_up) {
    var C=fm_regen_cfg(),R=fm_ramp(0),sd=_f.seed,a=fm_fade(_f,.05,.4),cx=_f.x,cy=_f.y,rr=_f.R,cr=rr*C.star_crater;
    if(_g){
        if(_f.st==0){var u=clamp(_f.t/C.star_wait,0,1);fm_pb();fm_disc(cx,cy,rr*(.15+.75*u),c_black,(.2+.3*u)*a);
            fm_ring(cx,cy,rr,R[2],(.5+.4*u)*a);fm_ring(cx,cy,rr-1,R[3],(.4+.3*u)*a);fm_ring(cx,cy,rr*(.15+.75*u),R[1],.5*u*a);fm_pe();}
        else {var bl=clamp(_f.pulse/.4,0,1);fm_glow(cx,cy,cr*1.2,R[2],(.14+.05*sin(_t*7))*a);fm_pb();fm_disc(cx,cy,cr,c_black,.4*a);
            fm_ring(cx,cy,cr,R[2],.8*a);fm_ring(cx,cy,cr-1,R[3],.7*a);
            // K78: the crater glows, it does not stand full of flames: embers rise out of it and burn out (fine pixels, fire)
            var ne=round(14+cr*.1);
            for(var i=0;i<ne;i++){var sp=_t*(.8+.6*fm_h(i+ne,sd))+fm_h(i,sd),life=frac(sp),gen=floor(sp),ang=fm_h(i+gen*7,sd+1)*360,r2=cr*.95*sqrt(fm_h(i+gen*13,sd+2));
                var ex=cx+lengthdir_x(r2,ang)+sin(_t*7+i)*1.5,ey=cy+lengthdir_y(r2,ang)-life*16;
                fm_q(ex,ey,R[life<.2 ? 0 : (life<.55 ? 1 : (life<.85 ? 2 : 3))],(1-life*life)*a);if(life<.3)fm_q(ex,ey+1,R[1],.7*a);}
            if(bl<1){fm_ring(cx,cy,cr+bl*(rr-cr),R[0],1-bl);fm_ring(cx,cy,cr+bl*(rr-cr)+1,R[1],1-bl);fm_ring(cx,cy,(cr+bl*(rr-cr))*.7,R[2],.6*(1-bl));}
            fm_pe();}}
    if(!_up)return;
    if(_f.st==0){var q=clamp((_f.t-(C.star_wait-.45))/.45,0,1);if(q<=0)return;
        var mx=cx+(1-q)*90,hy=cy-14-(1-q)*230;if(_w3)w3_up(cx,cy);fm_glow(mx,hy,34,R[1],.6*a);fm_pb();
        for(var k=1;k<=6;k++)fm_fl_flame(mx+k*7,hy-k*17+10,16-k*2,R,_t,sd+k,(1-k/7)*a);
        fm_gs_boulder(mx,hy,13,R,_t*9,a);fm_pe();return;}
    if(_f.pulse<.4){var u=_f.pulse/.4;if(_w3)w3_up(cx,cy);fm_glow(cx,cy-16,rr*(.6+u*.5),R[1],.8*(1-u));fm_pb();fm_disc(cx,cy-16,max(1,(1-u)*rr*.4),R[u<.3 ? 0 : 1],1-u);
        for(var k=0;k<24;k++){var ang=k*15+fm_h(k,sd)*12,r2=8+u*rr*(.5+.5*fm_h(k+5,sd));fm_q(cx+lengthdir_x(r2,ang),cy-16+lengthdir_y(r2,ang)*.8,R[k mod 3==0 ? 0 : 2],1-u);}
        fm_pe();}
    if(_f.st>=1){var L=[],n=3; // K78: three small flames at the heart of the crater (before: one for every 8 px of its radius, a carpet of flames)
        for(var i=0;i<n;i++){var ang=i*120+fm_h(i,sd+1)*50,r2=cr*.22*(.6+.4*fm_h(i+n,sd+1));array_push(L,[cx+lengthdir_x(r2,ang),cy+lengthdir_y(r2,ang)*.7,i]);}
        array_sort(L,function(_p,_q){return _p[1]-_q[1];});
        for(var i=0;i<n;i++){var p=L[i];if(_w3)w3_up(p[0],p[1]);fm_pb();fm_fl_flame(p[0],p[1],9+fm_h(p[2],sd+2)*9,R,_t,sd+p[2],a);fm_pe();}}
}
/// Hagelschlag: the slick place as a pale disc with a rim and glints, the stones that lie on it; each stone falls as a
/// short bright streak and bursts into a few splinters.
function fm_rg_draw_hail(_f,_t,_w3,_g,_up) {
    var C=fm_regen_cfg(),R=fm_ramp(1),sd=_f.seed,a=fm_fade(_f,.05,.4),cx=_f.x,cy=_f.y,rr=_f.R;
    if(_g){var ice=_f.st>=1 ? clamp((_f.t-C.hail_fall)/.5,0,1) : 0;fm_glow(cx,cy,rr,R[2],.08*ice*a);fm_pb();
        fm_ring(cx,cy,rr,R[2],(.35+.4*ice)*a);fm_ring(cx,cy,rr-1,R[1],.5*ice*a);fm_ring(cx,cy,rr*.6,R[3],.3*ice*a);
        for(var i=0;i<round(rr*.9);i++){var ang=fm_h(i,sd+4)*360,r2=rr*sqrt(fm_h(i+200,sd+4)),tw=fm_h(i,sd+floor(_t*4)*.01);fm_q(cx+lengthdir_x(r2,ang),cy+lengthdir_y(r2,ang),R[tw<.15 ? 0 : 1],(tw<.15 ? .9 : .35)*ice*a);}
        for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];
            if(!d.done){if(d.set){var p=clamp((_f.t-d.at)/C.hail_fall,0,1);fm_q(d.x,d.y,c_black,.4*p);fm_q(d.x+1,d.y,c_black,.4*p);}continue;}
            var u=(_f.t-d.land)/.25;if(u<1)fm_ring(d.x,d.y,2+u*7,R[0],1-u);
            fm_q(d.x,d.y,R[0],.9*a);fm_q(d.x+1,d.y,R[1],.9*a);fm_q(d.x,d.y+1,R[2],.8*a);}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];if(!d.set)continue;
        if(!d.done){var p=clamp((_f.t-d.at)/C.hail_fall,0,1),hy=d.y-6-(1-p)*150;if(_w3)w3_up(d.x,d.y);fm_pb();
            fm_q(d.x,hy,R[0],1);fm_q(d.x+1,hy,R[0],1);fm_q(d.x,hy-1,R[0],1);fm_q(d.x+1,hy-1,R[1],1);for(var k=2;k<9;k++)fm_q(d.x,hy-k,R[k<5 ? 1 : 2],1-k/9);fm_pe();}
        else {var u=(_f.t-d.land)/.2;if(u>=1)continue;
            if(_w3)w3_up(d.x,d.y);fm_pb();for(var k=0;k<5;k++){var ang=20+k*35;fm_q(d.x+lengthdir_x(2+u*7,ang),d.y-3+lengthdir_y(2+u*7,ang)-sin(u*pi)*3,R[k mod 2],1-u);}fm_pe();}}
}
/// Sturmwolke: the rim of its circle on the ground round the hero; the cloud high over his head, its belly bright when
/// it strikes; the bolt from the cloud down to the struck, a flash and a ring at his feet. K78 (user 09.12. and
/// 20.12.2026): the cloud hangs clearly higher, lets the fight show through and throws no shadow.
/// K78: a cloud of fine pixels in the storm colours (inside fm_pb/fm_pe): Sturmwolke here and the Gewitterwolke of the
/// reactions (rx_fx_draw). _B: its puffs [dx, dy, r] round (_cx,_hy), flattened to .7; _n loose pixels and short dashes
/// roll slowly round their puff, dark in the belly and paler on top, over a faint breath of the whole shape; a glint in
/// the belly now and then; _hot 0..1: the belly lights up when it strikes; _dash 1: longer dashes (a large cloud).
/// The breath is ragged at its ends and fainter towards its upper and lower edge, so it reads as smoke, not as a shape.
function fm_cloud_px(_cx,_hy,_B,_n,_sd,_t,_a,_hot,_dash=0) {
    static M=undefined;if(is_undefined(M)){var m=style_material("storm");M=[m[0],m[1],merge_colour(m[2],m[1],.3),m[2],m[3]];} // fissure, top, body, belly, breath
    var nb=array_length(_B),tk=floor(_t*5),y0=999,y1=-999;
    for(var i=0;i<nb;i++){y0=min(y0,_B[i][1]-_B[i][2]*.7);y1=max(y1,_B[i][1]+_B[i][2]*.7);}
    for(var yy=ceil(y0);yy<=floor(y1);yy++){var lo=999,hi=-999;
        for(var i=0;i<nb;i++){var dy=(yy-_B[i][1])/.7;if(abs(dy)>_B[i][2])continue;var w=sqrt(_B[i][2]*_B[i][2]-dy*dy);lo=min(lo,_B[i][0]-w);hi=max(hi,_B[i][0]+w);}
        if(hi>=lo)fm_run(_cx+lo+fm_h(yy+70,_sd)*4,_cx+hi-fm_h(yy+140,_sd)*4,_hy+yy,M[4],(.09+.15*min(yy-y0,y1-yy)/max(1,(y1-y0)*.5))*_a);}
    for(var i=0;i<_n;i++){var pf=_B[i mod nb],rr=pf[2]*power(fm_h(i,_sd+1),.6),ang=fm_h(i+_n,_sd+1)*360+_t*((i & 1) ? 16 : -12);
        var oy=lengthdir_y(rr,ang),qx=_cx+pf[0]+lengthdir_x(rr,ang),qy=_hy+pf[1]+oy*.7,low=oy>pf[2]*.25,fl=fm_h(i,_sd+tk*.013),len=(i mod 5)<2 ? 0 : ((i mod 5)<4 ? 1 : 2)+_dash;
        if(low && _hot>0 && fl<.6)fm_run(qx,qx+len,qy,M[fl<.3 ? 0 : 1],.95*_hot*_a);
        else fm_run(qx,qx+len,qy,low ? M[3] : (fl<.25 ? M[1] : M[2]),(.65+.3*fl)*_a);}
    var tz=floor(_t*9)*.01;
    for(var i=0;i<max(3,_n div 25);i++){if(fm_h(i,_sd+tz)>=.3)continue;var pf=_B[i mod nb];fm_q(_cx+pf[0]+(fm_h(i+7,_sd+tz)-.5)*pf[2],_hy+pf[1]+pf[2]*.4,M[0],.9*_a);}
}
function fm_rg_draw_cloud(_f,_t,_w3,_g,_up) {
    var C=fm_regen_cfg(),R=fm_ramp(2),sd=_f.seed,a=fm_fade(_f,.3,.5),cx=_f.x,cy=_f.y,hot=_f.pulse<.2 ? 1-_f.pulse/.2 : 0;
    // K78: several clouds of the hero hang at the same place and added up to a dense lump: only the one that shows most
    // draws the cloud and its circle (the same pixels for all, so the change does not show); each keeps its bolts
    var S=fm_state(),lead=true;
    for(var i=0;i<array_length(S.fx);i++){var o=S.fx[i];if(o==_f || o.kind!="regen" || o.mode!=2)continue;
        var oa=fm_fade(o,.3,.5);if(oa>a || (oa==a && o.seed>_f.seed)){lead=false;break;}
        if(o.pulse<.2)hot=max(hot,1-o.pulse/.2);}
    if(_g){fm_pb();if(lead){fm_ring(cx,cy,_f.R,R[2],(.4+.4*hot)*a);fm_ring(cx,cy,_f.R-1,R[3],.35*a);}
        for(var i=0;i<array_length(_f.bolts);i++){var b=_f.bolts[i],u=b.age/.22;fm_ring(b.x,b.y,4+u*14,R[0],1-u);fm_ring(b.x,b.y,5+u*14,R[2],.7*(1-u));}
        fm_pe();}
    if(!_up)return;
    var hy=cy-C.cloud_h+round(sin(_t*1.7)*2);
    // K78: the cloud is the shared cloud of fine pixels (fm_cloud_px); a short glow only while it strikes
    static B=[[-18,2,9],[-7,-4,12],[7,-3,13],[19,2,9],[0,4,11]];
    if(lead){if(_w3)w3_up(cx,cy);if(hot>0)fm_glow(cx,hy+6,22,R[1],.3*hot*a);fm_pb();
        fm_cloud_px(cx,hy,B,90,5,_t,a,hot);
        fm_pe();}
    for(var i=0;i<array_length(_f.bolts);i++){var b=_f.bolts[i],u=b.age/.22,ba=1-u;
        fm_rg_bolt(cx+clamp(b.x-cx,-16,16),cy,C.cloud_h-10,b.x,b.y,10,R,sd+b.s+floor(_t*20)*.1,ba,_w3);
        if(_w3)w3_up(b.x,b.y);fm_glow(b.x,b.y-12,18,R[1],.6*ba);fm_pb();fm_gs_star(b.x,b.y-12,R,u);fm_pe();}
}
/// Schraegregen: every sickle comes down at a slant as a bright crescent with a streak, then glides low over the
/// ground along its line; its track stays for a moment as a thin line.
function fm_rg_draw_sickles(_f,_t,_w3,_g,_up) {
    var C=fm_regen_cfg(),R=fm_ramp(3),a=fm_fade(_f,.02,.3);
    if(_g){fm_pb();
        for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];
            if(d.st==0){var p=clamp((_f.t-d.at)/C.sickle_fall,0,1);if(p>0)fm_disc(d.x,d.y,1+p*3,c_black,.3*p*a);continue;}
            var ta=d.st==1 ? .7 : .7*clamp(1-(_f.t-(d.at+C.sickle_fall+C.sickle_len/C.sickle_speed))/.25,0,1);
            fm_line(d.sx,d.sy,d.x,d.y,R[2],ta*a);fm_line(d.sx,d.sy+1,d.x,d.y+1,R[3],.5*ta*a);}
        for(var i=0;i<array_length(_f.pops);i++){var p2=_f.pops[i],u=p2.age/.3;fm_ring(p2.x,p2.y,4+u*12,R[1],(1-u)*.8);}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];if(d.st==2 || _f.t<d.at)continue;
        if(d.st==0){var p=clamp((_f.t-d.at)/C.sickle_fall,0,1),bx=d.x-lengthdir_x((1-p)*70,d.dir),by=d.y-lengthdir_y((1-p)*70,d.dir),hy=by-9-(1-p)*120;
            if(_w3)w3_up(bx,by);fm_pb();fm_st_crescent(bx,hy,d.dir,9,R,a);for(var k=1;k<6;k++)fm_q(bx-lengthdir_x(k*4,d.dir),hy-k*6,R[2],(1-k/6)*.8*a);fm_pe();}
        else {if(_w3)w3_up(d.x,d.y);fm_glow(d.x,d.y-9,10,R[1],.35*a);fm_pb();fm_st_crescent(d.x,d.y-9,d.dir,9,R,a);fm_pe();}}
}
/// Geroellhalde: the shadow of every rock grows where it will fall; the rock falls, then rolls and leaves a track of
/// dust; at the end the rocks lie still and fade.
function fm_rg_draw_scree(_f,_t,_w3,_g,_up) {
    var C=fm_regen_cfg(),R=fm_ramp(4),sd=_f.seed,a=fm_fade(_f,.02,.5);
    if(_g){fm_pb();
        for(var i=0;i<array_length(_f.drops);i++){var d=_f.drops[i];if(_f.t<d.at)continue;
            if(d.st==0){var p=clamp((_f.t-d.at)/C.scree_fall,0,1);fm_disc(d.x,d.y,2+p*(d.rad-2),c_black,(.15+.3*p)*a);continue;}
            fm_line(d.sx,d.sy,d.x,d.y,R[3],.5*a);fm_line(d.sx,d.sy+2,d.x,d.y+2,c_black,.3*a);
            for(var k=0;k<round(d.way/9);k++){var u=fm_h(k+i*40,sd);fm_q(lerp(d.sx,d.x,u)+(fm_h(k+i*40+3,sd)-.5)*d.rad*2,lerp(d.sy,d.y,u)+(fm_h(k+i*40+6,sd)-.5)*d.rad,R[fm_h(k+i*40+9,sd)<.5 ? 2 : 3],.6*a);}
            fm_disc(d.x,d.y+1,d.rad*.8,c_black,.3*a);}
        for(var i=0;i<array_length(_f.pops);i++){var p2=_f.pops[i],u=p2.age/.3;fm_ring(p2.x,p2.y,6+u*(C.scree_r-6),R[1],(1-u)*.9);fm_ring(p2.x,p2.y,7+u*(C.scree_r-6),R[3],(1-u)*.7);}
        fm_pe();}
    if(!_up)return;
    var L=[];for(var i=0;i<array_length(_f.drops);i++)if(_f.t>=_f.drops[i].at)array_push(L,[i,_f.drops[i].y]);
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<array_length(L);i++){var d=_f.drops[L[i][0]],h=0,ra=a;
        if(d.st==0)h=(1-clamp((_f.t-d.at)/C.scree_fall,0,1))*160;
        if(_w3)w3_up(d.x,d.y);fm_pb();fm_gs_boulder(d.x,d.y-d.rad-h,d.rad,R,d.way/max(4,d.rad),ra);
        if(d.st==1)for(var k=0;k<4;k++)fm_q(d.x-lengthdir_x(d.rad+2+k*3,_f.dir)+(fm_h(k,sd+floor(_t*12)*.01)-.5)*6,d.y-2-fm_h(k+4,sd+floor(_t*12)*.01)*8,R[2],.7*a);
        fm_pe();}
}
/// Neumond: its shadow grows on the ground inside the rim of its circle, loose dark pixels drift inward from far
/// round it; the black moon with a pale rim sinks; then rings run out and dark splinters fly.
function fm_rg_draw_moon(_f,_t,_w3,_g,_up) {
    var C=fm_regen_cfg(),R=fm_ramp(6),sd=_f.seed,a=fm_fade(_f,.1,.4),cx=_f.x,cy=_f.y,rr=_f.R,u=clamp(_f.t/C.moon_s,0,1);
    if(_g){fm_pb();
        if(_f.st==0){fm_disc(cx,cy,rr*(.25+.7*u),c_black,(.2+.35*u)*a);fm_ring(cx,cy,rr,R[2],(.45+.45*u)*a);fm_ring(cx,cy,rr-1,R[3],(.35+.35*u)*a);
            for(var i=0;i<60;i++){var ang=fm_h(i,sd)*360,w=frac(fm_h(i+60,sd)+_t*(.25+.6*u)),r2=lerp(_f.pull,rr*.4,w);fm_q(cx+lengthdir_x(r2,ang),cy+lengthdir_y(r2,ang),R[w>.7 ? 1 : 2],(.25+.6*u)*sin(w*pi)*a);}}
        else {var bl=clamp(_f.pulse/.45,0,1);fm_disc(cx,cy,rr*.9,c_black,.5*(1-bl));fm_ring(cx,cy,rr*(.5+.6*bl),R[0],1-bl);fm_ring(cx,cy,rr*(.5+.6*bl)+1,R[1],1-bl);fm_ring(cx,cy,rr*(.3+.5*bl),R[2],.7*(1-bl));}
        fm_pe();}
    if(!_up)return;
    var mr=round(16+rr*.12);
    if(_f.st==0){var hy=cy-mr-4-(1-u*u)*150;if(_w3)w3_up(cx,cy);fm_glow(cx,hy,mr*1.9,R[2],(.25+.2*u)*a);fm_pb();
        fm_disc(cx,hy,mr,c_black,.96*a);fm_ring(cx,hy,mr,R[1],.9*a);fm_ring(cx,hy,mr+1,R[2],.5*a);fm_ring(cx,hy,mr-1,R[0],.8*a,100,220);fm_ring(cx,hy,mr-2,R[1],.5*a,120,200);
        for(var i=0;i<10;i++){var w=frac(fm_h(i,sd+2)+_t*.9),ang=fm_h(i+10,sd+2)*360;fm_q(cx+lengthdir_x(mr+2+(1-w)*16,ang),hy+lengthdir_y(mr+2+(1-w)*16,ang),R[1],w*.8*a);}
        fm_pe();return;}
    if(_f.pulse<.45){var bl=_f.pulse/.45;if(_w3)w3_up(cx,cy);fm_glow(cx,cy-12,rr*(.5+bl*.6),R[1],.6*(1-bl));fm_pb();fm_disc(cx,cy-mr*(1-bl),max(1,mr*(1-bl)),c_black,.9*(1-bl));
        for(var k=0;k<22;k++){var ang=k*16.4+fm_h(k,sd)*12,r2=8+bl*rr*(.5+.5*fm_h(k+5,sd));fm_q(cx+lengthdir_x(r2,ang),cy-10+lengthdir_y(r2,ang)*.75,R[k mod 3==0 ? 0 : 2],1-bl);}
        fm_pe();}
}
