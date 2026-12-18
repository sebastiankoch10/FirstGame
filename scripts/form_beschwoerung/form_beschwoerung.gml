/// K62, form Beschwoerung (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Beschwoerung", concept board
/// 10_beschwoerung.png): a creature appears at the hero's side, fights for some seconds and goes. Eight abilities of
/// their own share the budget of the form (catalog: damage D, about every 0.6 s for the duration; two creatures from
/// rank 6) and spend it differently:
///   Eisenwaechter (410, steel)  an empty armour stands in the way: normal enemies near it go for it, it deals heavy blows
///   Lavakroete (690, fire)      a toad sits by the hero and spits lava in a high arc into the densest group; the puddles burn on
///   Winterwoelfe (691, ice)     three wolves hunt the strongest enemy, bite, hold it and freeze it
///   Donnerluchs (692, bolt)     a lynx jumps from enemy to enemy; every jump is a bolt, never the same enemy twice in a row
///   Sturmfalke (693, wind)      a falcon circles above, stoops on the strongest enemy, carries it up and lets it fall
///   Sandwurm (694, earth)       a worm bursts from the ground under the densest group: heavy hit, all thrown back, one weak
///                               normal enemy swallowed; then it dives and comes up elsewhere
///   Lichtkranich (695, light)   a crane dances by the hero: its circle heals him, its feathers fly to the enemies and mark them
///   Nachtraben (696, dark)      a flock of ravens pecks and curses; a cursed enemy that dies becomes one more raven
/// First values, untested (fm_wesen_cfg). Bosses are never lured, held, frozen, lifted, thrown or swallowed. Each hit
/// marks the element (rx_mark through apply_attack_damage); the shared element extras of the forms (fm_el_hit) are not
/// added. The figures are drawn by the agent (scripts/wesen, tone maps in scripts/wesen_figuren); look: "Kern mit
/// Schwarm" (scripts/forms): marks on the ground flat under the figures, bodies upright, loose pixels round them.
function fm_wesen_cfg() {
    static c={rise:.35,leave:.4,
        guard_ahead:46,guard_lure:130,guard_every:1.2,guard_wind:.25,guard_part:1.5,guard_reach:58,
        toad_every:1.6,toad_fly:.55,toad_range:230,toad_r:34,toad_s:3,toad_tick:.5,toad_part:.4,toad_burn_s:2,toad_burn_part:.1,toad_leash:120,toad_hop:.4,
        wolf_n:3,wolf_speed:230,wolf_every:.6,wolf_part:.33,wolf_bites:6,wolf_freeze_s:2,wolf_lock:5,
        lynx_every:.6,lynx_range:190,lynx_part:1,lynx_shock:.6,
        falcon_every:2.4,falcon_alt:84,falcon_ring:64,falcon_dive:.3,falcon_grab:2,falcon_fall:2,falcon_h:46,falcon_up:.3,falcon_hold:.2,falcon_drop:.22,falcon_r:40,falcon_splash:.75,
        worm_every:2,worm_warn:.45,worm_up:.9,worm_part:2.5,worm_r:54,worm_push:240,worm_weak:2.5,
        crane_r:70,crane_heal:.5,crane_speed:70,crane_every:.6,crane_part:.8,crane_range:230,crane_fly:420,crane_mark_s:2,
        raven_n:3,raven_cap:8,raven_speed:260,raven_every:.6,raven_part:.33,raven_curse_s:4};
    return c;
}
function fm_ws_bird(_x,_y,_i,_born) {return {x:_x,y:_y,z:22,face:1,fr:_i*.37,e:noone,peck:.2+_i*.1,a:_i*97,born:_born,snap:0};}
/// Casts the Beschwoerung of ability _sid at the hero (_x,_y) (fm_cast). _el: element of the entry (-1 steel), _aim:
/// direction to the target. _v.stages creatures appear (two from rank 6). Returns the sound cue.
function fm_wesen_cast(_sid,_el,_x,_y,_aim,_v,_lv) {
    var C=fm_wesen_cfg(),mode=fm_own(_sid) ? _el : -1,n=max(1,_v.stages),cue="magic_hit",fc=lengthdir_x(1,_aim)>=0 ? 1 : -1; // the form with a foreign element (tests, older states) stays the Eisenwaechter in that colour
    for(var k=0;k<n;k++){var sd=k==0 ? 1 : -1;
        var f=fm_fx_add({kind:"wesen",mode:mode,x:_x-fc*sd*26,y:_y+2+k*4,r:_v.radius,dmg:_v.damage,sid:_sid,lv:_lv,dur:_v.duration,stay:_v.duration,el:_el,idx:k,face:fc,next:.45+k*.3,pulse:9,hz:0});
        switch(mode) {
            case 0:f.blobs=[];f.puds=[];f.hop=-1;f.x0=f.x;f.y0=f.y;f.x1=f.x;f.y1=f.y;cue="fireball";break;
            case 1:f.tgt=noone;f.bites=0;f.seek=0;f.wolves=[];
                for(var i=0;i<C.wolf_n;i++)array_push(f.wolves,{x:_x+lengthdir_x(20,i*120+k*60),y:_y+lengthdir_y(14,i*120+k*60),face:fc,fr:i*.5,bite:i*.2,on:false,a:i*120+k*60,snap:0,run:false});
                cue="ice";break;
            case 2:f.last=[];f.bolts=[];f.jumps=0;f.land=9;cue="lightning";break;
            case 3:f.ang=_aim+k*180;f.st=0;f.t=0;f.prey=noone;f.drop=undefined;f.fz=C.falcon_alt;f.sx=f.x;f.sy=f.y;f.px=f.x;f.py=f.y;f.pk=0;f.next=.8+k*1.2;cue="nova_cast";break;
            case 4:f.st=0;f.t=0;f.bx=f.x;f.by=f.y;f.ox=f.x;f.oy=f.y;f.next=.3+k;f.ate=9;cue="heavy_ring";break;
            case 5:f.heal=0;f.feathers=[];f.marks=[];f.side=-fc*sd;f.walk=false;cue="skill_113";break;
            case 6:f.birds=[];f.cursed=[];f.cap=C.raven_cap;for(var i=0;i<C.raven_n;i++)array_push(f.birds,fm_ws_bird(_x+lengthdir_x(18,i*120+k*60),_y+lengthdir_y(12,i*120+k*60),i+k*3,9));cue="skill_114";break;
            default:f.x=_x+lengthdir_x(C.guard_ahead,_aim+k*180);f.y=_y+lengthdir_y(C.guard_ahead,_aim+k*180);f.swing=-1;f.struck=true;f.next=.5;cue="heavy_ring";break;
        }}
    return cue;
}
/// One simulation step of a creature (fm_fx_step). stay: the time the creature is there; what it left behind (puddles,
/// feathers on their way, a falling enemy) may outlast it. pulse counts the time since its last event, for the pictures.
function fm_wesen_step(_f,_dt) {
    var C=fm_wesen_cfg(),pl=ObjectPlayer,alive=_f.age<_f.stay-C.leave;
    _f.pulse+=_dt;
    switch(_f.mode) {
        case 0:fm_ws_toad(_f,_dt,C,pl,alive);break;
        case 1:fm_ws_wolves(_f,_dt,C,pl,alive);break;
        case 2:fm_ws_lynx(_f,_dt,C,pl,alive);break;
        case 3:fm_ws_falcon(_f,_dt,C,pl,alive);break;
        case 4:fm_ws_worm(_f,_dt,C,pl,alive);break;
        case 5:fm_ws_crane(_f,_dt,C,pl,alive);break;
        case 6:fm_ws_ravens(_f,_dt,C,pl,alive);break;
        default:fm_ws_guard(_f,_dt,C,alive);break;
    }
}
/// Eisenwaechter: stands where it was set and is a goal for the enemies near it (fm_lure_goal); when someone is in
/// reach it draws back and strikes everyone round it.
function fm_ws_guard(_f,_dt,_C,_alive) {
    if(_alive)array_push(fm_state().lures,{x:_f.x,y:_f.y,r:_C.guard_lure});
    if(_f.swing>=0){_f.swing+=_dt;
        if(!_f.struck && _f.swing>=_C.guard_wind){_f.struck=true;_f.pulse=0;spell_v2_area(_f.x,_f.y-10,_C.guard_reach,_f.dmg*_C.guard_part,_f.sid,_f.lv);fg_sfx("w_heavy_hit");light_own(_f.x,_f.y,_C.guard_reach*1.4,fm_col(_f.el,1),.6,.15);}
        if(_f.swing>=_C.guard_wind+.3)_f.swing=-1;
        return;}
    _f.next-=_dt;if(_f.next>0 || !_alive)return;
    var T=spell_targets(_f.x,_f.y-10,_C.guard_reach);if(array_length(T)==0)return;
    _f.next=_C.guard_every-_C.guard_wind-.3;_f.swing=0;_f.struck=false;_f.face=T[0].x>=_f.x ? 1 : -1;
}
/// Enemies near an Eisenwaechter go for it instead of the hero (spell_enemy_goal; elites and bosses do not).
function fm_lure_goal(_e) {
    var L=fm_state().lures;
    for(var i=0;i<array_length(L);i++){var g=L[i];if(point_distance(_e.x,_e.y,g.x,g.y)<g.r)return g;}
    return undefined;
}
function fm_lure_on() {return variable_global_exists("fm") && is_struct(global.fm) && array_length(global.fm.lures)>0;}
/// Lavakroete: hops after the hero when he leaves it behind; spits into the densest group; every puddle harms and
/// ignites all in it for a while.
function fm_ws_toad(_f,_dt,_C,_pl,_alive) {
    if(_f.hop>=0){_f.hop+=_dt/_C.toad_hop;var u=min(1,_f.hop);_f.x=lerp(_f.x0,_f.x1,u);_f.y=lerp(_f.y0,_f.y1,u);_f.hz=sin(u*pi)*16;if(u>=1){_f.hop=-1;_f.hz=0;}}
    else if(_alive && point_distance(_f.x,_f.y,_pl.x,_pl.y)>_C.toad_leash){var ba=point_direction(_pl.x,_pl.y,_f.x,_f.y);
        _f.hop=0;_f.x0=_f.x;_f.y0=_f.y;_f.x1=_pl.x+lengthdir_x(34,ba);_f.y1=_pl.y+lengthdir_y(22,ba);_f.face=_f.x1>=_f.x ? 1 : -1;}
    _f.next-=_dt;
    if(_f.next<=0 && _alive && _f.hop<0){var e=fm_dense(_f.x,_f.y,_C.toad_range,_C.toad_r+10,_f.idx);
        if(instance_exists(e)){_f.next=_C.toad_every;_f.pulse=0;_f.face=e.x>=_f.x ? 1 : -1;array_push(_f.blobs,{x0:_f.x+_f.face*15,y0:_f.y,x1:e.x,y1:e.y,age:0});fg_sfx("e_fire_cast");}
        else _f.next=.3;}
    for(var i=array_length(_f.blobs)-1;i>=0;i--){var b=_f.blobs[i];b.age+=_dt;
        if(b.age>=_C.toad_fly){array_delete(_f.blobs,i,1);array_push(_f.puds,{x:b.x1,y:b.y1,age:0,next:0,seed:_f.seed+_f.age});light_own(b.x1,b.y1,_C.toad_r*2,fm_col(0,1),.7,.2);fg_sfx("e_fire_hit");}}
    for(var i=array_length(_f.puds)-1;i>=0;i--){var p=_f.puds[i];p.age+=_dt;p.next-=_dt;
        if(p.age>=_C.toad_s){array_delete(_f.puds,i,1);continue;}
        if(p.next<=0){p.next+=_C.toad_tick;var T=spell_targets(p.x,p.y-10,_C.toad_r);
            for(var j=0;j<array_length(T);j++){var e=T[j];
                if(spell_v2_hit(e,max(1,_f.dmg*_C.toad_part),_f.sid,_f.lv) && instance_exists(e)){e.burn_time=max(e.burn_time,round(_C.toad_burn_s*room_speed));e.burn_dps=max(e.burn_dps,_f.dmg*_C.toad_burn_part);e.burn_spell_id=_f.sid;e.burn_quiet=true;}}}
        light_own(p.x,p.y,_C.toad_r*1.5,fm_col(0,1),.3,.12);}
    if(array_length(_f.blobs)+array_length(_f.puds)>0)_f.dur=max(_f.dur,_f.age+.2);
}
/// Winterwoelfe: the pack shares one prey, the strongest in reach of the hero. Every wolf runs to it and bites; two
/// that have hold of it keep a normal enemy in place; after some bites it freezes. Then the frost is spent for a while.
function fm_ws_wolves(_f,_dt,_C,_pl,_alive) {
    var now=global.round_seconds;
    if(_alive && (!instance_exists(_f.tgt) || _f.tgt.hp<=0 || point_distance(_f.tgt.x,_f.tgt.y,_pl.x,_pl.y)>_f.r*1.4)){_f.tgt=noone;_f.bites=0;_f.seek-=_dt;
        if(_f.seek<=0){_f.seek=.2;var L=fm_strong(_pl.x,_pl.y,_f.r);if(array_length(L)>0)_f.tgt=L[min(_f.idx,array_length(L)-1)][1];}}
    var tg=_f.tgt,has=_alive && instance_exists(tg),on=0;
    for(var i=0;i<array_length(_f.wolves);i++){var w=_f.wolves[i],gx,gy;
        if(has){var ca=w.a+_f.age*30;gx=tg.x+lengthdir_x(16,ca);gy=tg.y+lengthdir_y(9,ca);}else{gx=_pl.x+lengthdir_x(36,w.a);gy=_pl.y+lengthdir_y(22,w.a);}
        var dd=point_distance(w.x,w.y,gx,gy);
        if(dd>1){var stp=min(dd,_C.wolf_speed*_dt),a=point_direction(w.x,w.y,gx,gy);w.x+=lengthdir_x(stp,a);w.y+=lengthdir_y(stp,a);if(dd>6)w.face=gx>=w.x ? 1 : -1;}
        w.run=dd>6;if(w.run)w.fr+=_dt*9;
        w.snap=max(0,w.snap-_dt);w.on=has && dd<=12;
        if(!w.on)continue;
        on++;w.face=tg.x>=w.x ? 1 : -1;w.bite-=_dt;
        if(w.bite>0)continue;
        w.bite=_C.wolf_every;w.snap=.16;
        if(spell_v2_hit(tg,max(1,_f.dmg*_C.wolf_part),_f.sid,_f.lv))_f.bites++;
        if(!instance_exists(tg) || tg.hp<=0){has=false;_f.tgt=noone;_f.bites=0;continue;}
        if(_f.bites>=_C.wolf_bites && !boss_is_actor(tg) && !(variable_instance_exists(tg,"elem_freeze_lock") && now<tg.elem_freeze_lock)){
            _f.bites=0;_f.pulse=0;tg.elem_frozen_until=now+_C.wolf_freeze_s;tg.elem_freeze_lock=now+_C.wolf_lock;tg.hit_stun=max(tg.hit_stun,_C.wolf_freeze_s);fg_sfx("b_wolf+e_ice_hit");}}
    if(has && on>=2 && !boss_is_actor(tg) && !(variable_instance_exists(tg,"elem_freeze_lock") && now<tg.elem_freeze_lock))tg.hit_stun=max(tg.hit_stun,.12);
}
/// Donnerluchs: every jump lands at another enemy in reach of the lynx (never the one before, the last three only if
/// no other is there) and strikes it; with nobody in reach it jumps back to the hero.
function fm_ws_lynx(_f,_dt,_C,_pl,_alive) {
    _f.land+=_dt;
    for(var i=array_length(_f.bolts)-1;i>=0;i--){_f.bolts[i].age+=_dt;if(_f.bolts[i].age>.22)array_delete(_f.bolts,i,1);}
    _f.next-=_dt;if(_f.next>0 || !_alive)return;
    _f.next=_C.lynx_every;
    var T=spell_targets(_f.x,_f.y-10,_C.lynx_range),best=noone,bd=1000000,nl=array_length(_f.last);
    for(var i=0;i<array_length(T);i++){var e=T[i];if(point_distance(e.x,e.y,_pl.x,_pl.y)>_f.r*1.3)continue;
        var dd=point_distance(e.x,e.y,_f.x,_f.y);
        if(nl>0 && _f.last[nl-1]==e.id)dd+=100000;else if(array_contains(_f.last,e.id))dd+=1000;
        if(dd<bd){bd=dd;best=e;}}
    var ox=_f.x,oy=_f.y;
    if(!instance_exists(best)){if(point_distance(ox,oy,_pl.x,_pl.y)<70)return;
        var ba=point_direction(_pl.x,_pl.y,ox,oy);_f.x=_pl.x+lengthdir_x(30,ba);_f.y=_pl.y+lengthdir_y(18,ba);}
    else {var la=point_direction(ox,oy,best.x,best.y)+(fm_h(_f.jumps,_f.seed)-.5)*140;_f.x=best.x+lengthdir_x(17,la);_f.y=best.y+lengthdir_y(10,la)+2;
        array_push(_f.last,best.id);if(array_length(_f.last)>3)array_delete(_f.last,0,1);
        if(spell_v2_hit(best,_f.dmg*_C.lynx_part,_f.sid,_f.lv) && instance_exists(best))best.shock_time=max(best.shock_time,round(_C.lynx_shock*room_speed));
        light_own(_f.x,_f.y,90,fm_col(2,1),.7,.15);fg_sfx("e_bolt_hit");}
    _f.jumps++;_f.land=0;_f.pulse=0;if(abs(_f.x-ox)>2)_f.face=_f.x>=ox ? 1 : -1;
    array_push(_f.bolts,{x0:ox,y0:oy,x1:_f.x,y1:_f.y,age:0,sd:_f.jumps});
}
/// Sturmfalke: circles above the hero (st 0), stoops on the strongest enemy in reach (st 1), carries a normal one up
/// (st 2) and lets it go; the fall harms it and those it lands beside. x, y: the place under the falcon, fz: its height.
function fm_ws_falcon(_f,_dt,_C,_pl,_alive) {
    var now=global.round_seconds;
    if(is_struct(_f.drop)){var d=_f.drop;d.t+=_dt;
        if(!instance_exists(d.e) || d.e.hp<=0)_f.drop=undefined;
        else {var du=min(1,d.t/_C.falcon_drop);d.e.fm_lift=d.h*(1-du*du);d.e.fm_lift_until=now+.2;d.e.hit_stun=max(d.e.hit_stun,.15);
            if(du>=1){_f.drop=undefined;d.e.fm_lift=0;var ex=d.e.x,ey=d.e.y,me=d.e.id;_f.pulse=0;_f.px=ex;_f.py=ey;_f.pk=1;
                spell_v2_hit(d.e,_f.dmg*_C.falcon_fall,_f.sid,_f.lv);
                var T=spell_targets(ex,ey-10,_C.falcon_r);for(var i=0;i<array_length(T);i++)if(T[i].id!=me)spell_v2_hit(T[i],max(1,_f.dmg*_C.falcon_splash),_f.sid,_f.lv);
                fg_sfx("e_wind_hit");}}}
    var cx=_pl.x,cy=_pl.y-6;
    switch(_f.st) {
        case 0:{
            _f.ang+=150*_dt;var gx=cx+lengthdir_x(_C.falcon_ring,_f.ang),gy=cy+lengthdir_y(_C.falcon_ring,_f.ang),k=min(1,_dt*6);
            _f.x=lerp(_f.x,gx,k);_f.y=lerp(_f.y,gy,k);_f.fz=lerp(_f.fz,_C.falcon_alt,k);_f.face=lengthdir_x(1,_f.ang+90)>=0 ? 1 : -1;
            _f.next-=_dt;
            if(_f.next<=0 && _alive){var L=fm_strong(cx,cy,_f.r);
                if(array_length(L)>0){_f.prey=L[min(_f.idx,array_length(L)-1)][1];_f.st=1;_f.t=0;_f.sx=_f.x;_f.sy=_f.y;_f.next=_C.falcon_every;fg_sfx("b_falcon+e_wind_cast");}else _f.next=.3;}
            break;}
        case 1:{
            if(!instance_exists(_f.prey) || _f.prey.hp<=0){_f.st=0;_f.prey=noone;_f.next=min(_f.next,.4);break;}
            _f.t+=_dt;var u=min(1,_f.t/_C.falcon_dive),e=_f.prey;_f.x=lerp(_f.sx,e.x,u*u);_f.y=lerp(_f.sy,e.y,u*u);_f.fz=lerp(_C.falcon_alt,14,u*u);_f.face=e.x>=_f.sx ? 1 : -1;
            if(u<1)break;
            _f.pulse=0;_f.px=e.x;_f.py=e.y;_f.pk=0;light_own(e.x,e.y,80,fm_col(3,1),.6,.15);
            var lift=!boss_is_actor(e) && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy);
            var struck=spell_v2_hit(e,_f.dmg*(lift ? _C.falcon_grab : _C.falcon_grab+_C.falcon_fall),_f.sid,_f.lv);
            if(struck && lift && instance_exists(e) && e.hp>0){_f.st=2;_f.t=0;}else {_f.st=0;_f.prey=noone;}
            break;}
        case 2:{
            var e=_f.prey;if(!instance_exists(e) || e.hp<=0){_f.st=0;_f.prey=noone;break;}
            _f.t+=_dt;var h=_C.falcon_h*min(1,_f.t/_C.falcon_up);
            e.fm_lift=h;e.fm_lift_until=now+.2;e.hit_stun=max(e.hit_stun,.15);_f.x=e.x;_f.y=e.y;_f.fz=h+18;
            if(_f.t>=_C.falcon_up+_C.falcon_hold){_f.drop={e:e,t:0,h:h};_f.st=0;_f.prey=noone;}
            break;}
    }
    if(_f.st!=0 || is_struct(_f.drop))_f.dur=max(_f.dur,_f.age+.2);
}
/// Sandwurm: waits under the ground (st 0), digs to the densest group in reach of the hero while the ground warns
/// (st 1), bursts out and stands for a moment (st 2), dives again.
function fm_ws_worm(_f,_dt,_C,_pl,_alive) {
    _f.ate+=_dt;
    switch(_f.st) {
        case 0:_f.next-=_dt;
            if(_f.next<=0 && _alive){var e=fm_dense(_pl.x,_pl.y,_f.r,_C.worm_r,_f.idx);
                if(instance_exists(e)){_f.st=1;_f.t=0;_f.ox=_f.x;_f.oy=_f.y;_f.bx=e.x;_f.by=e.y;}else _f.next=.3;}
            break;
        case 1:{_f.t+=_dt;var u=min(1,_f.t/_C.worm_warn);_f.x=lerp(_f.ox,_f.bx,u);_f.y=lerp(_f.oy,_f.by,u);
            if(u>=1){_f.st=2;_f.t=0;_f.pulse=0;fm_ws_worm_burst(_f,_C,_pl);}
            break;}
        case 2:_f.t+=_dt;if(_f.t>=_C.worm_up){_f.st=0;_f.next=max(.1,_C.worm_every-_C.worm_warn-_C.worm_up);}break;
    }
    if(_f.st!=0)_f.dur=max(_f.dur,_f.age+.2);
}
/// The burst: everyone round the place is hit; normal enemies are thrown back; the nearest weak normal one is swallowed.
function fm_ws_worm_burst(_f,_C,_pl) {
    var tx=_f.bx,ty=_f.by,T=spell_targets(tx,ty-10,_C.worm_r),eat=noone,ed=1000000,weak=_f.dmg*_C.worm_weak;
    for(var i=0;i<array_length(T);i++){var e=T[i];
        if(!spell_v2_hit(e,_f.dmg*_C.worm_part,_f.sid,_f.lv) || !instance_exists(e) || e.hp<=0 || boss_is_actor(e))continue;
        var a=point_direction(tx,ty,e.x,e.y),dd=point_distance(tx,ty,e.x,e.y);
        e.knock_vx=lengthdir_x(_C.worm_push,a);e.knock_vy=lengthdir_y(_C.worm_push,a);e.hit_stun=max(e.hit_stun,.3);
        if(e.hp<=weak && dd<ed && !elite_is(e) && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy)){ed=dd;eat=e;}}
    if(instance_exists(eat) && apply_attack_damage(eat,eat.hp*4+1,_pl,_f.sid) && eat.hp<=0){eat.fm_swallowed=true;_f.ate=0;} // swallowed: no body stays behind (ObjectMonster Step)
    light_own(tx,ty,_C.worm_r*1.6,fm_col(4,1),.5,.2);fg_sfx("b_worm+e_earth_big");
}
/// Lichtkranich: walks slowly after the hero and dances beside him. Its circle heals the hero while he stands in it;
/// a feather flies to the nearest enemy that does not carry the light yet, harms it and marks it.
function fm_ws_crane(_f,_dt,_C,_pl,_alive) {
    var now=global.round_seconds,gx=_pl.x+_f.side*44,gy=_pl.y+3,dd=point_distance(_f.x,_f.y,gx,gy);
    _f.walk=dd>14;
    if(_f.walk){var stp=min(dd,_C.crane_speed*_dt),a=point_direction(_f.x,_f.y,gx,gy);_f.x+=lengthdir_x(stp,a);_f.y+=lengthdir_y(stp,a);_f.face=gx>=_f.x ? 1 : -1;}
    if(_alive && point_distance(_pl.x,_pl.y,_f.x,_f.y)<=_C.crane_r){_f.heal+=_C.crane_heal*_dt;
        if(_f.heal>=.5){var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+_f.heal);_f.heal=0;run_stats_heal(_f.sid,_pl.hp-b);if(_pl.hp>b)fx_heal_motes(_pl,_pl.hp-b);}}
    _f.next-=_dt;
    if(_f.next<=0 && _alive){var T=spell_targets(_f.x,_f.y-10,_C.crane_range),best=noone,bd=1000000;
        for(var i=0;i<array_length(T);i++){var e=T[i],d2=point_distance(e.x,e.y,_f.x,_f.y)+((variable_instance_exists(e,"rx_until") && e.rx_el==5 && e.rx_until>now) ? 1000 : 0);if(d2<bd){bd=d2;best=e;}}
        if(instance_exists(best)){_f.next=_C.crane_every;_f.pulse=0;if(!_f.walk)_f.face=best.x>=_f.x ? 1 : -1;array_push(_f.feathers,{x:_f.x+_f.face*6,y:_f.y,e:best,age:0,dir:point_direction(_f.x,_f.y,best.x,best.y)});}
        else _f.next=.2;}
    for(var i=array_length(_f.feathers)-1;i>=0;i--){var q=_f.feathers[i];q.age+=_dt;
        if(!instance_exists(q.e) || q.e.hp<=0 || q.age>1.5){array_delete(_f.feathers,i,1);continue;}
        var d3=point_distance(q.x,q.y,q.e.x,q.e.y),st2=min(d3,_C.crane_fly*_dt);q.dir=point_direction(q.x,q.y,q.e.x,q.e.y);q.x+=lengthdir_x(st2,q.dir);q.y+=lengthdir_y(st2,q.dir);
        if(d3<=8){array_delete(_f.feathers,i,1);
            if(spell_v2_hit(q.e,max(1,_f.dmg*_C.crane_part),_f.sid,_f.lv) && instance_exists(q.e))array_push(_f.marks,{e:q.e,age:0});}}
    for(var i=array_length(_f.marks)-1;i>=0;i--){var m=_f.marks[i];m.age+=_dt;if(m.age>_C.crane_mark_s || !instance_exists(m.e) || m.e.hp<=0)array_delete(_f.marks,i,1);}
    if(array_length(_f.feathers)>0)_f.dur=max(_f.dur,_f.age+.2);
}
/// Nachtraben: every raven picks the nearest enemy in reach of the hero that few others peck at, flies to it, pecks
/// and curses it (fm_wesen_death makes a raven of a cursed enemy that dies).
function fm_ws_ravens(_f,_dt,_C,_pl,_alive) {
    var now=global.round_seconds,T=undefined,nb=array_length(_f.birds);
    for(var i=0;i<nb;i++){var b=_f.birds[i];b.fr+=_dt*9;b.born+=_dt;b.snap=max(0,b.snap-_dt);
        if(_alive && (!instance_exists(b.e) || b.e.hp<=0)){b.e=noone;
            if(is_undefined(T))T=spell_targets(_pl.x,_pl.y-10,_f.r);
            var best=noone,bd=1000000;
            for(var j=0;j<array_length(T);j++){var e=T[j];if(e.hp<=0)continue;var d2=point_distance(e.x,e.y,b.x,b.y);
                for(var q=0;q<nb;q++)if(q!=i && _f.birds[q].e==e.id)d2+=140;
                if(d2<bd){bd=d2;best=e;}}
            b.e=best;}
        var has=_alive && instance_exists(b.e),gx,gy,gz;
        if(has){gx=b.e.x+lengthdir_x(13,b.a+_f.age*120);gy=b.e.y+lengthdir_y(5,b.a+_f.age*120);gz=max(16,b.e.y-fm_head_y(b.e)-24);} // they peck at its head: there they stand clear of its body and of the others
        else {gx=_pl.x+lengthdir_x(40,b.a+_f.age*70);gy=_pl.y+lengthdir_y(24,b.a+_f.age*70);gz=30;}
        var dd=point_distance(b.x,b.y,gx,gy);
        if(dd>1){var stp=min(dd,_C.raven_speed*_dt),a=point_direction(b.x,b.y,gx,gy);b.x+=lengthdir_x(stp,a);b.y+=lengthdir_y(stp,a);if(dd>8)b.face=gx>=b.x ? 1 : -1;}
        b.z=lerp(b.z,gz,min(1,_dt*6));
        if(!has || dd>18)continue;
        b.peck-=_dt;if(b.peck>0)continue;
        b.peck=_C.raven_every;b.snap=.14;var e=b.e;b.face=e.x>=b.x ? 1 : -1;
        if(spell_v2_hit(e,max(1,_f.dmg*_C.raven_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e)){
            e.fm_raven_until=now+_C.raven_curse_s;e.fm_raven_tag=_f.seed;if(!array_contains(_f.cursed,e.id) && array_length(_f.cursed)<24)array_push(_f.cursed,e.id);}}
    for(var i=array_length(_f.cursed)-1;i>=0;i--){var ce=_f.cursed[i];if(!instance_exists(ce) || ce.hp<=0 || ce.fm_raven_until<now)array_delete(_f.cursed,i,1);}
}
/// Nachtraben: a cursed enemy that dies becomes one more raven of the flock that cursed it (fm_on_death).
function fm_wesen_death(_e) {
    if(!variable_instance_exists(_e,"fm_raven_until") || _e.fm_raven_until<global.round_seconds)return;
    _e.fm_raven_until=0;
    var S=fm_state(),C=fm_wesen_cfg(),pick=undefined;
    for(var i=0;i<array_length(S.fx);i++){var f=S.fx[i];if(f.kind!="wesen" || f.mode!=6 || f.age>=f.stay-C.leave || array_length(f.birds)>=f.cap)continue;
        if(is_undefined(pick) || f.seed==_e.fm_raven_tag)pick=f;}
    if(is_undefined(pick))return;
    var b=fm_ws_bird(_e.x,_e.y,array_length(pick.birds),0);b.z=8;array_push(pick.birds,b);pick.pulse=0;
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_wesen_text(_sid,_v) {
    var C=fm_wesen_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,out="",n=max(1,_v.stages);
    switch(el) {
        case 0:out+="\nPfuetze: "+string(max(1,round(D*C.toad_part)))+" je halbe Sekunde, "+string(C.toad_s)+" Sekunden | Brand "+string(max(1,round(D*C.toad_burn_part)))+" je Sekunde";break;
        case 1:out+="\nBiss: "+string(max(1,round(D*C.wolf_part)))+" je Wolf | Nach "+string(C.wolf_bites)+" Bissen: Eis "+string(C.wolf_freeze_s)+" Sekunden";break;
        case 2:out+="\nSprung: "+string(round(D*C.lynx_part))+", alle "+string_format(C.lynx_every,0,1)+" Sekunden";break;
        case 3:out+="\nGriff: "+string(round(D*C.falcon_grab))+" | Sturz: "+string(round(D*C.falcon_fall))+", daneben "+string(max(1,round(D*C.falcon_splash)));break;
        case 4:out+="\nAusbruch: "+string(round(D*C.worm_part))+" | Verschlingt einen normalen Gegner unter "+string(round(D*C.worm_weak))+" Leben";break;
        case 5:out+="\nFeder: "+string(max(1,round(D*C.crane_part)))+" | Heilung im Kreis: "+string_format(C.crane_heal,0,1)+" je Sekunde";break;
        case 6:out+="\nSchnabelhieb: "+string(max(1,round(D*C.raven_part)))+" je Rabe | "+string(C.raven_n)+" Raben, hoechstens "+string(C.raven_cap);break;
        default:out+="\nHieb: "+string(round(D*C.guard_part))+", alle "+string_format(C.guard_every,0,1)+" Sekunden | Lockt normale Gegner an";break;
    }
    return out+"\nDauer: "+string_format(_v.duration,0,1)+" Sekunden"+(n>1 ? " | "+string(n)+" zugleich" : "");
}

// ---------------- pictures ----------------
function fm_ws_a(_f) {var C=fm_wesen_cfg();return clamp(min(_f.age/C.rise,(_f.stay-_f.age)/C.leave),0,1);}
/// Rows of a figure of height _h still under the ground while it appears.
function fm_ws_rise(_f,_h) {return (1-clamp(_f.age/fm_wesen_cfg().rise,0,1))*_h;}
/// A small diamond hovering over an enemy at (_x,_y) (inside fm_pb/fm_pe).
function fm_ws_diamond(_x,_y,_R,_a) {
    for(var q=-2;q<=2;q++)fm_run(_x-(2-abs(q)),_x+(2-abs(q)),_y+q,abs(q)<=0 ? _R[0] : _R[1],_a);
    fm_q(_x,_y-4,_R[1],.6*_a);fm_q(_x,_y+4,_R[1],.6*_a);
}
/// Draws one creature (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_wesen_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 0:fm_ws_draw_toad(_f,_t,_w3,g,up);break;
        case 1:fm_ws_draw_wolves(_f,_t,_w3,g,up);break;
        case 2:fm_ws_draw_lynx(_f,_t,_w3,g,up);break;
        case 3:fm_ws_draw_falcon(_f,_t,_w3,g,up);break;
        case 4:fm_ws_draw_worm(_f,_t,_w3,g,up);break;
        case 5:fm_ws_draw_crane(_f,_t,_w3,g,up);break;
        case 6:fm_ws_draw_ravens(_f,_t,_w3,g,up);break;
        default:fm_ws_draw_guard(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// Eisenwaechter: the armour inside a thin ring that shows how far its blows reach; as it strikes, the ring flashes
/// and a bright arc cuts through the air in front of it.
function fm_ws_draw_guard(_f,_t,_w3,_g,_up) {
    var C=fm_wesen_cfg(),R=fm_ramp(_f.el),a=fm_ws_a(_f),x0=_f.x,y0=_f.y,rr=C.guard_reach,hp=_f.pulse<.3 ? 1-_f.pulse/.3 : 0;
    if(a<=0)return;
    if(_g){fm_pb();wesen_shadow(x0,y0,40,a);
        fm_ring(x0,y0,rr,R[2],(.45+.55*hp)*a);
        if(hp>0){fm_ring(x0,y0,rr-1,R[0],hp*a);fm_ring(x0,y0,rr+1,R[1],hp*a);fm_ring(x0,y0,rr*(1+.25*(1-hp)),R[2],.6*hp*a);}
        fm_pe();}
    if(!_up)return;
    var sw=_f.swing>=0;
    wesen_figure("waechter",sw ? 1 : 0,x0+((sw && _f.swing>=C.guard_wind) ? _f.face*3 : 0),y0,_f.face,_f.el,_t,a,_w3,0,fm_ws_rise(_f,73),1.35);
    if(hp<=0)return;
    fm_glow(x0+_f.face*22,y0-24,28,R[1],.55*hp*a);fm_pb();
    for(var k=0;k<3;k++)for(var i=-9;i<=9;i++){var ang=i*8,rx=26+k*3;fm_q(x0+_f.face*(4+lengthdir_x(rx,ang)),y0-24+lengthdir_y(rx*.8,ang),R[k==1 ? 0 : 1],hp*a*(1-abs(i)/12));}
    fm_pe();
}
/// Lavakroete: the toad; its spit as a bright core on a high arc with a tail; puddles as dark crust with glowing lava
/// in it, blobs that wander, a rim of embers and small flames standing on them.
function fm_ws_draw_toad(_f,_t,_w3,_g,_up) {
    var C=fm_wesen_cfg(),R=fm_ramp(0),a=fm_ws_a(_f),sd=_f.seed,rr=C.toad_r;
    if(_g){
        for(var i=0;i<array_length(_f.puds);i++){var p=_f.puds[i],pa=clamp(min(p.age/.15,(C.toad_s-p.age)/.5),0,1),gr=rr*min(1,.4+p.age/.15*.6);
            fm_glow(p.x,p.y,gr*1.3,R[2],.2*pa);fm_pb();
            fm_disc(p.x,p.y,gr,R[3],.6*pa);fm_disc(p.x,p.y,gr*.74,R[2],.7*pa);
            for(var k=0;k<5;k++){var ba=fm_h(k,p.seed)*360+_t*(20+k*9),br=gr*.5*fm_h(k+5,p.seed);fm_disc(p.x+lengthdir_x(br,ba),p.y+lengthdir_y(br,ba),2+fm_h(k+9,p.seed)*3,R[k<2 ? 0 : 1],.85*pa);}
            fm_ring(p.x,p.y,gr,R[2],.8*pa);fm_swarm(fm_nv_ring_pts(p.x,p.y,gr,26,p.seed,8),p.x,p.y,0,_t,pa,p.seed);fm_pe();}
        fm_pb();if(a>0)wesen_shadow(_f.x,_f.y,26,a*(1-_f.hz/40));
        for(var i=0;i<array_length(_f.blobs);i++){var b=_f.blobs[i],u=b.age/C.toad_fly;fm_run(lerp(b.x0,b.x1,u)-2,lerp(b.x0,b.x1,u)+2,lerp(b.y0,b.y1,u),c_black,.3);
            fm_ring(b.x1,b.y1,rr*u,R[2],.5*u);}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.puds);i++){var p=_f.puds[i],pa=clamp(min(p.age/.15,(C.toad_s-p.age)/.5),0,1),L=[];
        for(var k=0;k<6;k++){var ang=fm_h(k+20,p.seed)*360,br=rr*.8*sqrt(fm_h(k+30,p.seed));array_push(L,[lengthdir_x(br,ang),lengthdir_y(br,ang),fm_h(k+40,p.seed)]);}
        array_sort(L,function(_p,_q){return _p[1]-_q[1];});
        for(var k=0;k<6;k++){var s=L[k],px=p.x+s[0],py=p.y+s[1];if(_w3)w3_up(px,py);fm_pb();fm_fl_flame(px,py,(8+s[2]*9)*pa,R,_t,s[2]+k,pa);fm_pe();}}
    if(a>0)wesen_figure("kroete",_f.pulse<.3 ? 1 : 0,_f.x,_f.y,_f.face,0,_t,a,_w3,_f.hz,fm_ws_rise(_f,27));
    for(var i=0;i<array_length(_f.blobs);i++){var b=_f.blobs[i],u=b.age/C.toad_fly,bx=lerp(b.x0,b.x1,u),by=lerp(b.y0,b.y1,u),bz=10+sin(u*pi)*64;
        if(_w3)w3_up(bx,by);fm_glow(bx,by-bz,12,R[1],.6);fm_pb();
        for(var k=1;k<=6;k++){var u2=max(0,u-k*.035),tx=lerp(b.x0,b.x1,u2)-bx,tz=10+sin(u2*pi)*64;fm_q(bx+tx,by-tz,R[k<3 ? 1 : 2],1-k/7);fm_q(bx+tx,by-tz+1,R[2],.6*(1-k/7));}
        fm_dot(bx,by-bz,R,2,1);fm_pe();}
}
/// Winterwoelfe: three wolves with frost dust behind them as they run; under the prey they have hold of a patch of
/// ice; as it freezes a ring of ice bursts from it.
function fm_ws_draw_wolves(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(1),a=fm_ws_a(_f),sd=_f.seed,tg=_f.tgt,n=array_length(_f.wolves),on=0;
    if(a<=0)return;
    for(var i=0;i<n;i++)if(_f.wolves[i].on)on++;
    if(_g){fm_pb();
        if(on>0 && instance_exists(tg)){fm_disc(tg.x,tg.y,17,R[2],.22*a);fm_ring(tg.x,tg.y,17,R[1],.7*a);fm_ring(tg.x,tg.y,13,R[0],.3*a);
            if(_f.pulse<.4){var u=_f.pulse/.4;fm_ring(tg.x,tg.y,17+u*22,R[0],(1-u)*a);fm_ring(tg.x,tg.y,18+u*22,R[1],(1-u)*a);fm_swarm(fm_nv_ring_pts(tg.x,tg.y,17+u*22,24,sd,6),tg.x,tg.y,1,_t,(1-u)*a,sd);}}
        for(var i=0;i<n;i++){var w=_f.wolves[i];wesen_shadow(w.x,w.y,22,a);
            if(w.run)for(var k=0;k<7;k++){var bk=4+fm_h(k+i*9,sd+floor(_t*10)*.01)*22;fm_q(round((w.x-w.face*bk)/2)*2,round((w.y-1+(fm_h(k+i*9+3,sd)-.5)*8)/2)*2,R[k<2 ? 0 : 1],(1-bk/26)*.8*a);}}
        fm_pe();}
    if(!_up)return;
    var L=[];for(var i=0;i<n;i++)array_push(L,[i,_f.wolves[i].y]);
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<n;i++){var w=_f.wolves[L[i][0]];
        wesen_figure("wolf",w.run ? floor(w.fr) mod 2 : 0,w.x+(w.snap>0 ? w.face*2 : 0),w.y,w.face,1,_t,a,_w3,0,fm_ws_rise(_f,25));
        if(w.snap>0){fm_pb();fm_dot(w.x+w.face*20,w.y-12,R,1,w.snap/.16*a);fm_pe();}}
}
/// Donnerluchs: the lynx leaps and lands crouched; every jump is a jagged bolt from where it was to where it is, and a
/// tall spark stands where it lands.
function fm_ws_draw_lynx(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(2),a=fm_ws_a(_f),sd=_f.seed,tz=floor(_t*20);
    if(_g){fm_pb();if(a>0)wesen_shadow(_f.x,_f.y,26,a);
        for(var i=0;i<array_length(_f.bolts);i++){var b=_f.bolts[i],u=1-b.age/.22,m=max(3,round(point_distance(b.x0,b.y0,b.x1,b.y1)/22)),lx=b.x0,ly=b.y0;
            for(var s=1;s<=m;s++){var jx=lerp(b.x0,b.x1,s/m)+(s<m ? (fm_h(s,b.sd+sd+tz)-.5)*18 : 0),jy=lerp(b.y0,b.y1,s/m)+(s<m ? (fm_h(s+5,b.sd+sd+tz)-.5)*18 : 0);fm_bold(lx,ly,jx,jy,R,u>.5 ? 1 : 0,u);lx=jx;ly=jy;}
            fm_ring(b.x1,b.y1,6+(1-u)*16,R[1],u);}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.bolts);i++){var b=_f.bolts[i],u=1-b.age/.22;if(_w3)w3_up(b.x1,b.y1);fm_glow(b.x1,b.y1-14,26,R[1],.5*u);fm_pb();fm_nv_bolt(b.x1,b.y1,38,R,b.sd+sd+tz,u);fm_pe();}
    if(a>0)wesen_figure("luchs",_f.land<.16 ? 0 : 1,_f.x,_f.y,_f.face,2,_t,a,_w3,_f.land<.16 ? 5 : 0,fm_ws_rise(_f,28));
}
/// Sturmfalke: a faint ring on the ground under its circle and its shadow; the falcon above with beating wings; a
/// streak behind it as it stoops; a flash where it grabs, a ring where its prey lands.
function fm_ws_draw_falcon(_f,_t,_w3,_g,_up) {
    var C=fm_wesen_cfg(),R=fm_ramp(3),a=fm_ws_a(_f),pl=ObjectPlayer,hp=_f.pulse<.3 ? 1-_f.pulse/.3 : 0;
    if(a<=0 && hp<=0)return;
    if(_g){fm_pb();
        if(a>0){fm_ring(pl.x,pl.y-6,C.falcon_ring,R[2],.3*a);wesen_shadow(_f.x,_f.y,clamp(26-_f.fz*.12,10,26),a*.8);}
        if(hp>0){var rr=_f.pk==1 ? C.falcon_r*(1-hp*.6) : 8+(1-hp)*10;fm_ring(_f.px,_f.py,rr,R[0],hp);fm_ring(_f.px,_f.py,rr+1,R[1],hp);if(_f.pk==1)fm_swarm(fm_nv_ring_pts(_f.px,_f.py,rr,22,_f.seed,8),_f.px,_f.py,3,_t,hp,_f.seed);}
        fm_pe();}
    if(!_up || a<=0)return;
    wesen_figure("falke",_f.st==1 ? 2 : floor(_t*7) mod 2,_f.x,_f.y,_f.face,3,_t,a,_w3,_f.fz,0);
    if(_f.st==1){fm_pb();for(var k=1;k<=12;k++)fm_q(_f.x-_f.face*k*2,_f.y-_f.fz-10-k*5,R[k<5 ? 0 : 1],(1-k/13)*a);fm_pe();}
    if(hp>0 && _f.pk==0){if(_w3)w3_up(_f.px,_f.py);fm_glow(_f.px,_f.py-14,22,R[1],.6*hp);fm_pb();fm_dot(_f.px,_f.py-14,R,2,hp);fm_pe();}
}
/// Sandwurm: under the ground a small moving mound; before it bursts a cracked ring shows the place and grows clear;
/// the burst is a dark hole, rings that run outward and stones that fly; the worm stands in it, sways and sinks.
function fm_ws_draw_worm(_f,_t,_w3,_g,_up) {
    var C=fm_wesen_cfg(),R=fm_ramp(4),a=clamp(min(_f.age/.2,(_f.dur-_f.age)/.3),0,1),sd=_f.seed,rr=C.worm_r,bx=_f.bx,by=_f.by;
    if(a<=0)return;
    if(_g){fm_pb();
        if(_f.st!=2){for(var k=0;k<10;k++){var hx=(fm_h(k,sd)-.5)*16,hy=(fm_h(k+7,sd)-.5)*8;fm_run(_f.x+hx-1,_f.x+hx+1,_f.y+hy,R[k<4 ? 1 : 2],.8*a);fm_q(_f.x+hx,_f.y+hy+1,R[3],.7*a);}
            if(_f.st==1)for(var k=0;k<8;k++){var u2=fm_h(k,sd+floor(_t*12)*.01);fm_q(lerp(_f.ox,_f.x,u2)+(fm_h(k+3,sd)-.5)*6,lerp(_f.oy,_f.y,u2)+(fm_h(k+5,sd)-.5)*6,R[2],.6*a);}}
        if(_f.st==1){var u=_f.t/C.worm_warn,al=lerp(.3,.9,u)*a;fm_ring(bx,by,rr,R[2],al);fm_ring(bx,by,rr*.55,R[3],al*.7);
            for(var k=0;k<round(6+u*10);k++){var ang=fm_h(k,sd+9)*360,r0=rr*fm_h(k+20,sd)*.6,r1=min(rr,r0+6+fm_h(k+40,sd)*14);fm_line(bx+lengthdir_x(r0,ang),by+lengthdir_y(r0,ang),bx+lengthdir_x(r1,ang+6),by+lengthdir_y(r1,ang+6),c_black,.55*al);}}
        if(_f.st==2){var u=clamp(_f.t/.35,0,1),ho=clamp((C.worm_up-_f.t)/.25,0,1);
            fm_disc(bx,by,20,c_black,.6*ho*a);fm_ring(bx,by,20,R[3],ho*a);fm_ring(bx,by,21,R[2],.8*ho*a);
            if(u<1){fm_ring(bx,by,rr*(.3+.7*u),R[0],(1-u)*a);fm_ring(bx,by,rr*(.3+.7*u)+1,R[1],(1-u)*a);fm_ring(bx,by,rr*(.2+.6*u),R[2],.6*(1-u)*a);
                fm_swarm(fm_nv_ring_pts(bx,by,rr*(.3+.7*u),30,sd,10),bx,by,4,_t,(1-u)*a,sd);}}
        fm_pe();}
    if(!_up || _f.st!=2)return;
    var up=C.worm_up,wh=wesen_h("wurm"),rise=_f.t<.12 ? (1-_f.t/.12)*wh : (_f.t>up-.3 ? (_f.t-(up-.3))/.3*wh : 0);
    wesen_figure("wurm",floor(_f.t*5) mod 2,bx,by+2,_f.idx==0 ? 1 : -1,4,_t,a,_w3,0,rise);
    if(_f.t<.45){var p=_f.t;if(_w3)w3_up(bx,by);fm_pb();
        for(var k=0;k<12;k++){var hh=fm_h(k,sd+_f.age-_f.t),sx=(hh-.5)*2*(20+p*90),sy=-(p*(120+hh*80)-p*p*300);fm_run(bx+sx,bx+sx+(k mod 3==0 ? 1 : 0),by-6+sy,R[k<4 ? 1 : 2],(1-p/.45)*a);fm_q(bx+sx,by-5+sy,R[3],(1-p/.45)*a);}
        fm_pe();}
}
/// Lichtkranich: a circle of light round the crane that heals; the crane dances in it; feathers fly as short bright
/// strokes; a small diamond hovers over everyone a feather has marked.
function fm_ws_draw_crane(_f,_t,_w3,_g,_up) {
    var C=fm_wesen_cfg(),R=fm_ramp(5),a=fm_ws_a(_f),sd=_f.seed,rr=C.crane_r,pl=ObjectPlayer;
    if(_g && a>0){var inside=point_distance(pl.x,pl.y,_f.x,_f.y)<=rr,pu=inside ? .5+.5*sin(_t*5) : 0;
        fm_glow(_f.x,_f.y,rr,R[2],(.1+.06*pu)*a);fm_pb();wesen_shadow(_f.x,_f.y,24,a);
        fm_ring(_f.x,_f.y,rr-1,R[2],.6*a);fm_ring(_f.x,_f.y,rr,R[inside ? 0 : 1],(.7+.3*pu)*a);
        fm_swarm(fm_nv_ring_pts(_f.x,_f.y,rr,36,sd,10),_f.x,_f.y,5,_t,.8*a,sd);fm_pe();}
    if(!_up)return;
    if(a>0)wesen_figure("kranich",_f.walk ? 0 : floor(_t*3) mod 2,_f.x,_f.y,_f.face,5,_t,a,_w3,0,fm_ws_rise(_f,wesen_h("kranich")));
    for(var i=0;i<array_length(_f.feathers);i++){var q=_f.feathers[i],dx=lengthdir_x(1,q.dir),dy=lengthdir_y(1,q.dir)*.5,hy=q.y-16-sin(min(1,q.age/.4)*pi)*8;
        if(_w3)w3_up(q.x,q.y);fm_glow(q.x,hy,8,R[1],.5);fm_pb();
        for(var k=0;k<7;k++)fm_q(q.x-dx*k*1.5,hy-dy*k*1.5,R[k<2 ? 0 : (k<5 ? 1 : 2)],1-k/8);
        fm_q(q.x-dx*2,hy-dy*2-1,R[1],.8);fm_q(q.x-dx*3,hy-dy*3+1,R[1],.8);fm_pe();}
    for(var i=0;i<array_length(_f.marks);i++){var m=_f.marks[i];if(!instance_exists(m.e))continue;var ma=clamp(min(m.age/.1,(C.crane_mark_s-m.age)/.4),0,1);
        if(_w3)w3_up(m.e.x,m.e.y);fm_pb();fm_ws_diamond(m.e.x,fm_head_y(m.e)+round(sin(_t*6+i)*2),R,ma);
        if(m.age<.2){var u=m.age/.2;for(var k=0;k<8;k++)fm_q(m.e.x+lengthdir_x(4+u*10,k*45),m.e.y-14+lengthdir_y(4+u*10,k*45),R[1],1-u);}
        fm_pe();}
}
/// Nachtraben: the ravens with a violet light, beating their wings; a new raven rises out of a burst of dark pixels
/// where its enemy died; a small dark sign hovers over everyone they have cursed.
function fm_ws_draw_ravens(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(6),a=fm_ws_a(_f),sd=_f.seed,n=array_length(_f.birds);
    if(a<=0)return;
    if(_g){fm_pb();
        for(var i=0;i<n;i++){var b=_f.birds[i];wesen_shadow(b.x,b.y,16,a*.7);
            if(b.born<.35){var u=b.born/.35;fm_ring(b.x,b.y,4+u*14,R[1],(1-u)*a);fm_swarm(fm_nv_ring_pts(b.x,b.y,4+u*14,14,sd+i,6),b.x,b.y,6,_t,(1-u)*a,sd+i);}}
        fm_pe();}
    if(!_up)return;
    var L=[];for(var i=0;i<n;i++)array_push(L,[i,_f.birds[i].y]);
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<n;i++){var b=_f.birds[L[i][0]],ba=a*clamp(b.born/.25,0,1);
        wesen_figure("rabe",floor(b.fr) mod 2,b.x+(b.snap>0 ? b.face*2 : 0),b.y,b.face,6,_t,ba,_w3,b.z-(b.snap>0 ? 3 : 0),0);
        if(b.snap>0){fm_pb();fm_dot(b.x+b.face*22,b.y-b.z-13,R,2,b.snap/.14*ba);fm_pe();}}
    for(var i=0;i<array_length(_f.cursed);i++){var ce=_f.cursed[i];if(!instance_exists(ce))continue;
        if(_w3)w3_up(ce.x,ce.y);fm_pb();var hy=fm_head_y(ce)+round(sin(_t*4+i)*2);
        fm_q(ce.x,hy,R[0],a);fm_q(ce.x-1,hy,R[1],a);fm_q(ce.x+1,hy,R[1],a);fm_q(ce.x,hy-1,R[1],a);fm_q(ce.x,hy+1,R[2],a);fm_q(ce.x,hy+2,R[2],.7*a);fm_q(ce.x,hy+3,R[3],.5*a);fm_pe();}
}
