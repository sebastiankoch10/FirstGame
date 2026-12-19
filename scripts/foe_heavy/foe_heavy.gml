/// Heavy strike of the enemies (user 07.12.2026: rhythm "wie im Souls": a blow one has to dodge at the last moment, one
/// sees "oh, der macht gleich was ... der Slash", not every auto hit). Elites, the skeleton guards and the guardians of
/// the map places: the enemy stops, draws back and rises with its weapon up, trembles, the blade flashes; its reach shows
/// as the faint dashed rim of Codex (the attack in small, Kampf & Begegnungen 5.0, no danger area) and a warning cue
/// sounds. Then a fast cut of the Druckkamm band in enemy colours (scripts/samurai_heavy draws it); damage when the head
/// of the band passes the hero. A dodge whose protection meets the blow, or a roll started at most FOE_HEAVY_PERFECT s
/// before the end of the cut from inside its area, is a perfect dodge: the enemy staggers, a clear ping sounds, and the
/// Samurai's next hit is a counter. One strike may start every FOE_HEAVY_GAP s in the whole fight: a beat, no barrage.
/// All numbers are first values of the agent (07.12.2026), not played by a person.
#macro FOE_HEAVY_GAP 3
#macro FOE_HEAVY_PERFECT .3
#macro FOE_HEAVY_STAGGER 1.2
#macro FOE_HEAVY_RECOVER .45

/// Reach, half angle, wind-up (s), cooldown (s) and damage factor (of the enemy's damage) of _e's strike.
function foe_heavy_config(_e) {
    if(variable_instance_exists(_e,"run_guard") && _e.run_guard)return {r:120,span:70,wind:1.0,cd:5,mult:1.8,stagger:.6}; // guardian of a map place
    if(elite_is(_e))return {r:96,span:65,wind:.9,cd:6,mult:1.6,stagger:FOE_HEAVY_STAGGER};
    return {r:78,span:60,wind:.8,cd:7,mult:1.6,stagger:FOE_HEAVY_STAGGER};
}
/// Gives _e the heavy strike (elite_make, the skeleton guards of population_spawn_enemy_base, the guardians).
function foe_heavy_enable(_e) {_e.foe_heavy_on=true;_e.fh_state=undefined;_e.fh_cd=2+(real(_e.id) mod 5)*.6;}
function foe_heavy_list() {if(!variable_global_exists("foe_heavy_fx"))global.foe_heavy_fx=[];return global.foe_heavy_fx;}
function foe_heavy_metrics() {
    if(!variable_global_exists("foe_heavy_m") || !is_struct(global.foe_heavy_m) || global.foe_heavy_m.run!=global.run_token)global.foe_heavy_m={run:global.run_token,strikes:0,hits:0,perfect:0,next:0};
    return global.foe_heavy_m;
}
/// Height of the glint over the feet: just above the head, the classic tell of a blow. The top of the figure is measured
/// once per sprite (first opaque row of frame 0, of frames 0-3 in an eight-frame strip, whose wind-up raises arm or
/// shield over the head): the imported sheets carry full-cell boxes, so sprite_get_bbox_top lies far above the head.
function foe_heavy_top(_e) {var s=_e.sprite_index;return sprite_exists(s) ? (sprite_get_yoffset(s)-foe_heavy_sprite_top(s))*_e.monster_scale/monster_art_div(_e)+3 : 30;}
function foe_heavy_sprite_top(_s) {
    static cache={};
    var key=string(_s);if(variable_struct_exists(cache,key))return cache[$ key];
    var w=sprite_get_width(_s),h=sprite_get_height(_s),sf=surface_create(w,h),top=0,b=buffer_create(w*h*4,buffer_fixed,1);
    surface_set_target(sf);draw_clear_alpha(c_black,0);for(var f=0;f<(sprite_get_number(_s)>=8 ? 4 : 1);f++)draw_sprite(_s,f,sprite_get_xoffset(_s),sprite_get_yoffset(_s));surface_reset_target();
    buffer_get_surface(b,sf,0);
    for(var yy=0;yy<h;yy++){var hit=false;for(var xx=0;xx<w;xx++)if(buffer_peek(b,(yy*w+xx)*4+3,buffer_u8)>8){hit=true;break;}if(hit){top=yy;break;}}
    buffer_delete(b);surface_free(sf);cache[$ key]=top;return top;
}
/// An enemy winds up right now (the hero's own heavy hits dim meanwhile, scripts/samurai_heavy heavy_draw).
function foe_heavy_winding() {return variable_global_exists("foe_heavy_wind_t") && global.foe_heavy_wind_t>=global.round_seconds-.05;}
/// One step of _e (ObjectMonster Step). Returns true while a strike runs: the caller skips its own movement and pose.
function foe_heavy_step(_e,_dt) {
    if(!instance_exists(ObjectPlayer))return false;
    var pl=ObjectPlayer,S=_e.fh_state,M=foe_heavy_metrics();
    if(!is_struct(S)) {
        _e.fh_cd-=_dt;
        if(_e.fh_cd>0 || _e.hit_stun>0 || pl.hp<=0 || global.round_seconds<M.next)return false;
        if(elite_is(_e) && is_struct(_e.elite_leap))return false;
        var C=foe_heavy_config(_e);
        if(point_distance(_e.x,_e.y,pl.x,pl.y)>C.r*.85 || !combat_target_visible(_e))return false;
        M.next=global.round_seconds+FOE_HEAVY_GAP;M.strikes++;
        if(variable_instance_exists(_e,"skeleton_attacking"))_e.skeleton_attacking=false; // the plain blow it may have begun is dropped
        S={t:0,C:C,stage:0,dir:point_direction(_e.x,_e.y,pl.x,pl.y),x:_e.x,y:_e.y,done:false,glint:false,sense:(M.strikes mod 2==0) ? 1 : -1};
        S.rim=heavy_fx_add({kind:"rim",x:_e.x,y:_e.y,dir:S.dir,r:C.r,span:C.span,stab:false,t:0,t_end:1,age:0,el:0,side:1,owner:_e.id},foe_heavy_list());
        _e.fh_state=S;fg_sfx("heavy_warn");
    }
    var C=S.C;S.t+=_dt;
    _e.x=S.x;_e.y=S.y; // it stands (enemy_pursue moved it this frame)
    if(S.stage==0) {
        // a freeze or a long hold (Frostnova, prison) breaks the wind-up; the short stagger of a hit does not (armour of
        // the heavy blow, so the Samurai's own hits cannot cancel every strike)
        if(rx_frozen(_e) || _e.hit_stun>.75){S.rim.t=2;_e.fh_state=undefined;_e.fh_cd=C.cd;if(variable_instance_exists(_e,"skeleton_sprite_key_a"))_e.skeleton_sprite_key_a="";return false;}
        global.foe_heavy_wind_t=global.round_seconds;
        // it aims at the hero for two thirds of the wind-up, then the blow is committed
        if(S.t<C.wind*.66){var want=point_direction(_e.x,_e.y,pl.x,pl.y);S.dir+=clamp(angle_difference(want,S.dir),-200*_dt,200*_dt);}
        S.rim.dir=S.dir;S.rim.t=S.t/C.wind;
        if(!S.glint && S.t>=C.wind-.25){S.glint=true;heavy_fx_add({kind:"glint",x:_e.x,y:_e.y,k:0,dir:S.dir,age:0,el:0,side:1,top:foe_heavy_top(_e)},foe_heavy_list());}
        if(S.t>=C.wind) {
            S.stage=1;S.t=0;S.rim.t=2;
            S.band=heavy_fx_add({kind:"band",x:_e.x,y:_e.y,dir:S.dir,span:C.span,r:C.r,from:S.sense,to:-S.sense,stab:false,form:0,age:0,dur:6,el:0,side:1,seed:(M.strikes*53) mod 997},foe_heavy_list());
            fg_sfx("heavy_swing");
        }
    } else if(S.stage==1) { // the cut, 0.1 s
        var p=clamp(S.t/.1,0,1),e1=heavy_ease(p),a=lerp(S.sense,-S.sense,e1),lo=min(S.sense,a),hi=max(S.sense,a);
        if(!S.done) {
            var d=point_distance(_e.x,_e.y-10,pl.x,pl.y-10),rel=angle_difference(point_direction(_e.x,_e.y-10,pl.x,pl.y-10),S.dir)/C.span;
            if(d<=C.r+PLAYER_BODY_R && rel>=lo-.02 && rel<=hi+.02) {
                S.done=true;fm_hit_by(_e); // the shield abilities answer who strikes (scripts/form_schild)
                global.hc_hit_from=[_e.x,_e.y,current_time]; // where the hit comes from (K76, hc_hurt_add)
                if(player_protected_from(pl)){spell_event_perfect_dodge(pl);foe_heavy_perfect(_e,S);} // the roll's protection meets the blow
                else if(player_receive_damage(pl,max(1,round(_e.damage*C.mult)),"all",elite_is(_e) ? hurt_config().heavy : 0,elite_is(_e) ? "Schwerer Hieb einer Elite" : "Schwerer Hieb"))M.hits++; // an elite at least 25 % (09.12.2026)
            }
        }
        if(p>=1) {
            if(!S.done){S.done=true;if(foe_heavy_rolled_out(pl,_e,S))foe_heavy_perfect(_e,S);}
            fg_sfx("heavy_slam");light_pulse(_e.x+lengthdir_x(C.r*.5,S.dir),_e.y-8+lengthdir_y(C.r*.5,S.dir),C.r*1.4,style_ramp(0,1)[1],.5,.2);
            S.stage=2;S.t=0;
        }
    } else if(S.t>=FOE_HEAVY_RECOVER) { // it stands a moment after the blow, then walks again
        _e.fh_state=undefined;_e.fh_cd=C.cd;
        if(variable_instance_exists(_e,"skeleton_sprite_key_a"))_e.skeleton_sprite_key_a=""; // its own step picks its pose again
        return false;
    }
    foe_heavy_pose(_e,S);
    return true;
}
/// The hero left the area with a roll started in the last FOE_HEAVY_PERFECT s from inside it.
function foe_heavy_rolled_out(_pl,_e,_S) {
    if(!variable_instance_exists(_pl,"fh_roll_t") || global.round_seconds-_pl.fh_roll_t>FOE_HEAVY_PERFECT+.1)return false;
    var d=point_distance(_e.x,_e.y-10,_pl.fh_roll_x,_pl.fh_roll_y-10),rel=angle_difference(point_direction(_e.x,_e.y-10,_pl.fh_roll_x,_pl.fh_roll_y-10),_S.dir)/_S.C.span;
    return d<=_S.C.r+PLAYER_BODY_R && abs(rel)<=1;
}
/// Start of a roll (spell_event_roll): where and when, for the perfect dodge of a heavy strike.
function foe_heavy_on_roll(_pl) {_pl.fh_roll_t=global.round_seconds;_pl.fh_roll_x=_pl.x;_pl.fh_roll_y=_pl.y;}
/// Reward of a perfect dodge: the enemy staggers open, a clear ping and a glint at the hero; the Samurai's next heavy hit
/// comes at once as a counter (scripts/samurai_heavy). The sequence of hits is kept (only damage resets it).
/// Elites stagger here too: the opening rewards the dodge, it is no hit reaction (hits never stagger elites, 08.12.2026).
function foe_heavy_perfect(_e,_S) {
    var pl=ObjectPlayer;foe_heavy_metrics().perfect++;
    _e.hit_stun=max(_e.hit_stun,_S.C.stagger);_e.hitstop_t=.15;_e.hitstop_x=_e.x;_e.hitstop_y=_e.y;_e.hitstop_img=_e.image_index;_e.hitstop_amp=2;
    fg_sfx("heavy_counter");light_own(pl.x,pl.y-14,110,style_ramp(0,0)[1],.7,.25);
    heavy_fx_add({kind:"glint",x:pl.x,y:pl.y,k:0,dir:_S.dir,age:0,el:0,side:0,top:30},foe_heavy_list());
    if(talent_class_key()=="Samurai")pl.heavy_counter_until=global.round_seconds+HEAVY_COUNTER_WINDOW;
}
/// Pose of the striking enemy: a skeleton raises its weapon (first attack pose) and strikes (second), facing the blow;
/// a guardian (eight frames) winds up with frames 1-4 over the wind-up, hits with 5 and follows through with 6-8.
function foe_heavy_pose(_e,_S) {
    if(!(variable_instance_exists(_e,"master_skeleton") && _e.master_skeleton) || _e.forest_role!="")return;
    var dn=player_visual_direction(_S.dir),spr=asset_get_index(master_skeleton_prefix(_e)+"attack_"+dn);
    if(!sprite_exists(spr))return;
    _e.sprite_index=spr;_e.image_speed=0;_e.image_xscale=1;_e.image_yscale=1;_e.skeleton_direction=dn;
    var n=sprite_get_number(spr);
    if(n>=8){_e.image_index=_S.stage==0 ? min(3,floor(_S.t/_S.C.wind*4)) : (_S.stage==1 ? 4 : min(7,5+floor(_S.t/FOE_HEAVY_RECOVER*3)));return;}
    _e.image_index=_S.stage==0 ? 0 : min(n-1,1);
}
/// Body of the wind-up (ObjectMonster Draw, visual only): it draws back, trembles in the last fifth, lunges into the blow
/// and settles; whole pixels only, never a stretched sprite (Leitbild pixel grid). Returns what foe_heavy_pose_end restores.
function foe_heavy_pose_begin() {
    var S=fh_state;if(!is_struct(S))return undefined;
    var keep={x:x,y:y,xs:image_xscale,ys:image_yscale},C=S.C,lean=0;
    if(S.stage==0){var q=clamp(S.t/C.wind,0,1);lean=-4*q;if(q>.8)x+=((current_time div 40) mod 2==0) ? 1 : -1;}
    else if(S.stage==1)lean=6;
    else lean=6*(1-clamp(S.t/FOE_HEAVY_RECOVER,0,1));
    x+=round(lengthdir_x(lean,S.dir));y+=round(lengthdir_y(lean,S.dir)*.6);
    return keep;
}
function foe_heavy_pose_end(_k) {if(is_struct(_k)){x=_k.x;y=_k.y;image_xscale=_k.xs;image_yscale=_k.ys;}}
/// Ages the pictures of the strikes (boss_world_step, round time).
function foe_heavy_world_step(_dt) {
    var L=foe_heavy_list();if(array_length(L)==0)return;
    heavy_fx_age(L,_dt*60,false,true);
}
/// Readability layer (ObjectController Draw End, enemy colours): rim, glint and band of every strike.
function foe_heavy_draw() {
    if(!variable_global_exists("foe_heavy_fx") || array_length(global.foe_heavy_fx)==0)return;
    heavy_draw_list(global.foe_heavy_fx,false);heavy_draw_list(global.foe_heavy_fx,true);
}
