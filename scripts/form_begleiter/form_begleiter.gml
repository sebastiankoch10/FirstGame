/// K62, package Begleiter (docs/Design/Formen & Elemente.md 4 and 7): the passive form Begleiter (503) and its
/// abilities of their own. Without an element the Eisenhund (503 itself); fire Glutmotte (720), ice Schneehermelin
/// (721), lightning Blitzwiesel (722), darkness Schattenkatze (726). Wind stays the Hirschgeist (305), earth the
/// Moosgolem (311), light the Lichtfee (306). Frame of the form (fm_pv_values(503)): `every` seconds between two deeds
/// of the companion, its damage D and how far it goes. First values, untested. Bosses are never held, slowed or frozen.
/// The figures are drawn by the agent (scripts/wesen, tone maps in scripts/wesen_figuren); the state lives in
/// fm_state().bg.
function fm_begleiter_cfg() {
    static c={
        side:24,                                                                          // where a companion walks beside the hero
        hund_near:120,hund_speed:300,hund_part:1.2,hund_hold:1.6,hund_tick:.4,hund_tick_part:.3,hund_rest:1.5,hund_leash:260, // Eisenhund
        motte_range:240,motte_speed:210,motte_s:4,motte_tick:.5,motte_part:.3,motte_touch:26,motte_burn_s:2,motte_burn_part:.2,motte_rest:.8, // Glutmotte
        herm_range:220,herm_speed:340,herm_part:.8,herm_slow:.7,herm_slow_s:2,herm_bites:3,herm_keep:6,herm_freeze_s:1.5,herm_lock:5, // Schneehermelin
        wiesel_reach:520,wiesel_part:1.5,wiesel_stun:1.2,wiesel_show:.5,                    // Blitzwiesel
        katze_orbit:34,katze_turn:70,katze_range:160,katze_speed:360,katze_part:1,katze_curse_s:4,katze_heal:.01,katze_every:1.3 // Schattenkatze
    };
    return c;
}
function fm_bg_state() {
    var S=fm_state();
    if(!variable_struct_exists(S,"bg"))S.bg={mode:-9,x:0,y:0,face:1,st:0,cd:0,tg:noone,hold:0,tick:0,run:0,show:0,hz:0,ang:0,sx:0,sy:0,zx:0,zy:0,mv:false};
    return S.bg;
}
/// Moves companion _B towards (_x,_y) with speed _spd; true when it is there.
function fm_bg_go(_B,_x,_y,_spd,_dt) {
    var d=point_distance(_B.x,_B.y,_x,_y),stp=_spd*_dt;
    if(abs(_x-_B.x)>1)_B.face=_x>_B.x ? 1 : -1;
    if(d<=stp || d<.01){_B.x=_x;_B.y=_y;return true;}
    _B.x+=(_x-_B.x)/d*stp;_B.y+=(_y-_B.y)/d*stp;return false;
}
/// Every step (fm_pv_step): the companion of the element the hero carries.
function fm_begleiter_step(_pl,_dt) {
    var B=fm_bg_state(),A=fm_pv_on(503);
    if(is_undefined(A)){B.mode=-9;B.tg=noone;return;}
    var C=fm_begleiter_cfg(),v=fm_pv_values(503,A[2]),k=fm_hero_k(),gx=_pl.x+(lengthdir_x(1,_pl.facing_direction)>=0 ? -1 : 1)*C.side*k,gy=_pl.y+5;
    if(B.mode!=A[0]){B.mode=A[0];B.x=gx;B.y=gy;B.st=0;B.cd=.4;B.tg=noone;B.hold=0;B.show=0;B.hz=0;B.ang=0;B.mv=false;}
    B.cd=max(0,B.cd-_dt);B.run+=_dt;B.show=max(0,B.show-_dt);
    if(B.st!=0 && (!instance_exists(B.tg) || B.tg.hp<=0)){B.st=0;B.tg=noone;B.cd=max(B.cd,.3);} // its enemy is gone
    switch(B.mode) {
        case 0:fm_bg_moth(B,_pl,_dt,C,v,A,gx,gy);break;
        case 1:fm_bg_stoat(B,_pl,_dt,C,v,A,gx,gy);break;
        case 2:B.x=_pl.x;B.y=_pl.y;break; // the Blitzwiesel waits unseen: fm_begleiter_hurt
        case 6:fm_bg_cat(B,_pl,_dt,C,v,A);break;
        default:fm_bg_hound(B,_pl,_dt,C,v,A,gx,gy);
    }
}
/// Eisenhund: at heel (st 0); it runs at the enemy that comes nearest to the hero (st 1), bites and holds it (st 2):
/// a normal enemy cannot move while the dog hangs on it and is bitten again and again. Then the dog rests.
function fm_bg_hound(_B,_pl,_dt,_C,_v,_A,_gx,_gy) {
    var D=_v.damage;
    switch(_B.st) {
        case 0:
            _B.mv=!fm_bg_go(_B,_gx,_gy,_C.hund_speed,_dt);
            if(_B.cd<=0){var t0=fm_kt_next(_pl.x,_pl.y,_C.hund_near,[]);if(instance_exists(t0)){_B.tg=t0;_B.st=1;}}
            break;
        case 1:{var tg=_B.tg,sx=tg.x>=_B.x ? -1 : 1;_B.mv=true;
            if(point_distance(_B.x,_B.y,_pl.x,_pl.y)>_C.hund_leash){_B.st=0;_B.tg=noone;_B.cd=.5;break;} // never far from its master
            if(!fm_bg_go(_B,tg.x+sx*14,tg.y+1,_C.hund_speed,_dt))break;
            _B.face=-sx;run_stats_cast(_A[1]);fg_sfx("b_dog");
            var held=spell_v2_hit(tg,max(1,D*_C.hund_part),_A[1],_A[2]) && instance_exists(tg) && tg.hp>0 && !boss_is_actor(tg);
            if(held){_B.st=2;_B.hold=_C.hund_hold;_B.tick=_C.hund_tick;tg.hit_stun=max(tg.hit_stun,_C.hund_hold);}
            else {_B.st=0;_B.tg=noone;_B.cd=_v.every*_C.hund_rest;}
            break;}
        case 2:{var tg=_B.tg;_B.mv=false;_B.x=tg.x-_B.face*14;_B.y=tg.y+1;_B.hold-=_dt;_B.tick-=_dt;
            if(_B.tick<=0 && _B.hold>0){_B.tick=_C.hund_tick;
                if(spell_v2_hit(tg,max(1,D*_C.hund_tick_part),_A[1],_A[2]) && instance_exists(tg) && tg.hp>0)tg.hit_stun=max(tg.hit_stun,_B.hold);}
            if(_B.hold<=0 || !instance_exists(tg) || tg.hp<=0){_B.st=0;_B.tg=noone;_B.cd=_v.every*_C.hund_rest;}
            break;}
    }
}
function fm_bg_burn(_e,_D,_A,_C) {
    _e.burn_time=max(_e.burn_time,round(_C.motte_burn_s*room_speed));_e.burn_dps=max(_e.burn_dps,_D*_C.motte_burn_part);_e.burn_spell_id=_A[1];_e.burn_quiet=true;
}
/// Glutmotte: it flutters at the hero's shoulder (st 0), flies to an enemy (st 1) and sits on it (st 2): the enemy is
/// a torch, struck again and again; it burns, and so does everyone who touches it. After some seconds, or when the
/// torch is dead, the moth looks for the next one.
function fm_bg_moth(_B,_pl,_dt,_C,_v,_A,_gx,_gy) {
    var D=_v.damage;_B.mv=true;
    switch(_B.st) {
        case 0:
            fm_bg_go(_B,_gx,_gy,_C.motte_speed,_dt);_B.hz=lerp(_B.hz,30,min(1,_dt*6));
            if(_B.cd<=0){var t0=fm_kt_next(_pl.x,_pl.y,_C.motte_range,[]);if(instance_exists(t0)){_B.tg=t0;_B.st=1;}}
            break;
        case 1:{var tg=_B.tg;_B.hz=lerp(_B.hz,34,min(1,_dt*6));
            if(point_distance(tg.x,tg.y,_pl.x,_pl.y)>_C.motte_range*1.6){_B.st=0;_B.tg=noone;_B.cd=.5;break;}
            if(fm_bg_go(_B,tg.x,tg.y+1,_C.motte_speed,_dt)){_B.st=2;_B.hold=_C.motte_s;_B.tick=0;run_stats_cast(_A[1]);fg_sfx("b_moth+e_fire_cast");}
            break;}
        case 2:{var tg=_B.tg;_B.x=tg.x;_B.y=tg.y+1;_B.hz=lerp(_B.hz,34,min(1,_dt*6));_B.hold-=_dt;_B.tick-=_dt;
            if(_B.tick<=0){_B.tick=_C.motte_tick;
                var T=spell_targets(tg.x,tg.y-10,_C.motte_touch); // who touches the torch catches fire
                for(var i=0;i<array_length(T);i++)if(T[i].id!=tg.id)fm_bg_burn(T[i],D,_A,_C);
                if(spell_v2_hit(tg,max(1,D*_C.motte_part),_A[1],_A[2]) && instance_exists(tg) && tg.hp>0)fm_bg_burn(tg,D,_A,_C);}
            if(_B.hold<=0 || !instance_exists(tg) || tg.hp<=0){_B.st=0;_B.tg=noone;_B.cd=_v.every*_C.motte_rest;}
            break;}
    }
}
/// Schneehermelin: it darts from the hero to the nearest enemy and bites: struck and slowed. The third bite on the
/// same enemy freezes it (normal enemies; an enemy that was frozen is safe from the ice for some seconds).
function fm_bg_stoat(_B,_pl,_dt,_C,_v,_A,_gx,_gy) {
    var D=_v.damage,now=global.round_seconds;
    if(_B.st==0){_B.mv=!fm_bg_go(_B,_gx,_gy,_C.herm_speed*.7,_dt);
        if(_B.cd<=0){var t0=fm_kt_next(_pl.x,_pl.y,_C.herm_range,[]);if(instance_exists(t0)){_B.tg=t0;_B.st=1;}}
        return;}
    var tg=_B.tg,sx=tg.x>=_B.x ? -1 : 1;_B.mv=true;
    if(!fm_bg_go(_B,tg.x+sx*12,tg.y+1,_C.herm_speed,_dt))return;
    _B.face=-sx;_B.st=0;_B.tg=noone;_B.cd=_v.every;_B.show=.2;run_stats_cast(_A[1]);fg_sfx("e_ice_cast");
    if(!spell_v2_hit(tg,max(1,D*_C.herm_part),_A[1],_A[2]) || !instance_exists(tg) || tg.hp<=0 || boss_is_actor(tg))return;
    tg.slow_factor=min(tg.slow_time>0 ? tg.slow_factor : 1,_C.herm_slow);tg.slow_time=max(tg.slow_time,round(_C.herm_slow_s*room_speed));
    if(!variable_instance_exists(tg,"fm_herm_t") || tg.fm_herm_t<now)tg.fm_herm_n=0; // its bites are forgotten after some seconds
    tg.fm_herm_n++;tg.fm_herm_t=now+_C.herm_keep;
    if(tg.fm_herm_n>=_C.herm_bites && !(variable_instance_exists(tg,"elem_freeze_lock") && tg.elem_freeze_lock>now)){tg.fm_herm_n=0;
        tg.elem_frozen_until=now+_C.herm_freeze_s;tg.elem_freeze_lock=now+_C.herm_lock;tg.hit_stun=max(tg.hit_stun,_C.herm_freeze_s);fg_sfx("e_ice_hit");}
}
/// Schattenkatze: it prowls round the hero (st 0) and leaps at the nearest enemy (st 1): struck and cursed (a cursed
/// enemy takes more damage, spell_mark_factor), and every leap gives the hero a little life.
function fm_bg_cat(_B,_pl,_dt,_C,_v,_A) {
    var D=_v.damage,now=global.round_seconds,k=fm_hero_k();_B.mv=true;
    if(_B.st==0){_B.ang=(_B.ang+_C.katze_turn*_dt) mod 360;_B.hz=0;
        fm_bg_go(_B,_pl.x+lengthdir_x(_C.katze_orbit*k,_B.ang),_pl.y+lengthdir_y(_C.katze_orbit*k*.6,_B.ang),_C.katze_speed*.5,_dt);
        if(_B.cd<=0){var t0=fm_kt_next(_pl.x,_pl.y,_C.katze_range,[]);if(instance_exists(t0)){_B.tg=t0;_B.st=1;_B.sx=_B.x;_B.sy=_B.y;}}
        return;}
    var tg=_B.tg,d0=max(1,point_distance(_B.sx,_B.sy,tg.x,tg.y)),p=1-clamp(point_distance(_B.x,_B.y,tg.x,tg.y)/d0,0,1);
    _B.hz=4*18*p*(1-p); // the leap
    if(!fm_bg_go(_B,tg.x,tg.y+1,_C.katze_speed,_dt))return;
    _B.st=0;_B.tg=noone;_B.cd=_v.every*_C.katze_every;_B.hz=0;_B.show=.25;run_stats_cast(_A[1]);fg_sfx("b_cat+e_dark_hit");
    if(!spell_v2_hit(tg,max(1,D*_C.katze_part),_A[1],_A[2]))return;
    if(instance_exists(tg) && tg.hp>0 && !boss_is_actor(tg))tg.curse_until=max(variable_instance_exists(tg,"curse_until") ? tg.curse_until : 0,now+_C.katze_curse_s);
    var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+max(1,round(_pl.max_hp*_C.katze_heal)));run_stats_heal(_A[1],_pl.hp-b);
}
/// The hero is struck (fm_absorb). Blitzwiesel: it appears at the enemy that struck him (fm_hitter: touch, heavy blow
/// or shot, however far away within its reach), strikes and stuns it; then it is unseen again for `every` seconds.
function fm_begleiter_hurt(_pl) {
    var A=fm_pv_on(503);if(is_undefined(A) || A[0]!=2)return;
    var B=fm_bg_state(),C=fm_begleiter_cfg(),by=fm_hitter();
    if(B.mode!=2 || B.cd>0 || !instance_exists(by) || by.hp<=0 || point_distance(by.x,by.y,_pl.x,_pl.y)>C.wiesel_reach)return;
    var v=fm_pv_values(503,A[2]),sx=by.x>=_pl.x ? -1 : 1;
    B.zx=by.x+sx*12;B.zy=by.y+1;B.face=-sx;B.show=C.wiesel_show;B.cd=v.every;run_stats_cast(A[1]);fg_sfx("e_bolt_hit");light_own(by.x,by.y,70,fm_col(2,1),.8,.15);
    if(spell_v2_hit(by,max(1,v.damage*C.wiesel_part),A[1],A[2]) && instance_exists(by) && by.hp>0){
        by.shock_time=max(by.shock_time,round(C.wiesel_stun*room_speed));if(!boss_is_actor(by))by.hit_stun=max(by.hit_stun,C.wiesel_stun);}
}
/// Lines of the card (fm_pv_key_text).
function fm_begleiter_text(_sid,_lv) {
    var C=fm_begleiter_cfg(),v=fm_pv_values(503,_lv),D=v.damage,el=fm_own(_sid) ? GetSpellData(_sid).form_el : -1,ev=string_format(v.every,0,2);
    switch(el) {
        case 0:return "Sitzt "+string(C.motte_s)+" Sekunden auf einem Gegner\nAlle "+string_format(C.motte_tick,0,1)+" s: "+string(max(1,round(D*C.motte_part)))+" Schaden; er brennt, und wer ihn beruehrt, auch";
        case 1:return "Biss alle "+ev+" s: "+string(max(1,round(D*C.herm_part)))+" Schaden, der Gegner wird langsamer\nDer dritte Biss friert ihn "+string_format(C.herm_freeze_s,0,1)+" Sekunden ein";
        case 2:return "Wer dich trifft: "+string(max(1,round(D*C.wiesel_part)))+" Schaden und "+string_format(C.wiesel_stun,0,1)+" Sekunden betaeubt\nHoechstens alle "+ev+" s";
        case 6:return "Sprung alle "+string_format(v.every*C.katze_every,0,2)+" s: "+string(max(1,round(D*C.katze_part)))+" Schaden und Fluch ("+string(C.katze_curse_s)+" Sekunden)\nJeder Sprung heilt dich ein wenig";
    }
    return "Biss: "+string(max(1,round(D*C.hund_part)))+" Schaden, haelt den Gegner "+string_format(C.hund_hold,0,1)+" Sekunden fest\nDanach "+string_format(v.every*C.hund_rest,0,2)+" s Pause";
}

// ---------------- pictures ----------------
/// The companion (fm_pv_draw). _back: the pass behind the figure (nothing here); _L: 0 the ground parts, 1 the upright
/// parts, 2 both. Figures as "Kern mit Schwarm" in the colour of their element; a shadow on the ground.
function fm_begleiter_draw(_pl,_t,_w3,_back,_L) {
    var B=fm_bg_state();if(B.mode==-9 || _back)return;
    s3d_passive(503,B.mode,B,_pl,_t,_w3,_back,_L);
    var C=fm_begleiter_cfg(),g=_L!=1,up=_L!=0,el=B.mode,R=fm_ramp(el),fr=0,name="hund",a=1,sw=22,bx=B.x,by=B.y;
    switch(el) {
        case 0:name="motte";fr=floor(_t*(B.st==2 ? 5 : 11)) mod 2;sw=10;break;
        case 1:name="hermelin";fr=B.mv ? floor(B.run*10) mod 2 : 0;sw=20;break;
        case 2:name="wiesel";fr=B.show>C.wiesel_show-.18 ? 0 : 1;sw=20;a=clamp(B.show/.2,0,1);bx=B.zx;by=B.zy;break;
        case 6:name="katze";fr=B.st==1 ? 1 : 0;sw=20;break;
        default:fr=B.st==2 ? 2 : (B.mv ? floor(B.run*9) mod 2 : 0);
    }
    if(el==2 && B.show<=0) { // unseen: only a few sparks at the hero's feet tell that it is there
        if(up){var P=[];for(var i=0;i<5;i++){var ang=fm_h(i,41)*360+_t*140;array_push(P,_pl.x+lengthdir_x(15,ang),_pl.y-3+lengthdir_y(6,ang)-fm_h(i+5,41)*5);}
            if(_w3)w3_up(_pl.x,_pl.y);fm_pb();fm_swarm(P,_pl.x,_pl.y-4,2,_t,.7,41,0);fm_pe();if(_w3)w3_ground();}
        return;}
    var scale_k=el<0 ? 1.4 : 1.18;
    if(g){if(_w3)w3_ground();fm_pb();wesen_shadow(bx,by,sw*scale_k,a*(1-B.hz/60));fm_pe();}
    if(!up)return;
    if(el==2 && B.show>C.wiesel_show-.2)fm_rg_bolt(bx,by,150,bx,by,8,R,floor(_t*20)+3,clamp((B.show-(C.wiesel_show-.2))/.2,0,1),_w3); // it comes down as a bolt
    if(el==0 && B.st==2){if(_w3)w3_up(bx,by);fm_pb();for(var j=0;j<3;j++)fm_fl_flame(bx+(j-1)*6,by-18-j*2,9+fm_h(j,23)*5,R,_t,23+j,.9);fm_pe();} // the torch burns
    wesen_figure(name,fr,bx,by,B.face,el,_t,a,_w3,B.hz,0,scale_k);
    if(B.show>0 && el!=2){if(_w3)w3_up(bx,by);fm_pb();fm_gs_star(bx+B.face*10,by-8-B.hz,R,1-B.show/.25);fm_pe();} // a bite, a claw
    if(_w3)w3_ground();
}
