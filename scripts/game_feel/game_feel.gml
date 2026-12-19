/// K76 game feel (user 19.12.2026, Kampf & Begegnungen 9): the short stop of the whole picture, the one screen shake
/// with its cap and its setting, and the fall of a slain enemy. Picture and timing only: no position, damage or other
/// balance value changes here. Fields: global.gf_freeze_until (current_time in ms), global.gf_shake {t, x, y},
/// global.gf_corpses; the setting lives in global.gf_shake_lv (-1 until read from firstgame_settings.ini).
global.gf_freeze_until=0;
global.gf_shake={t:0,x:0,y:0};
global.gf_corpses=[];
global.gf_shake_lv=-1;
global.gf_dmg_lv=-1;
#macro GF_FREEZE_MAX .06   // the short stop of the whole picture never lasts longer than 60 ms
#macro GF_SHAKE_MAX 10     // world units of the shake at full trauma ("Normal"; "Schwach" is half)
#macro GF_SHAKE_DECAY 1.8  // trauma lost per second
#macro GF_CORPSE_TIME .2   // a slain enemy tips over and fades in this time; fx_enemy_death bursts at the same moment
#macro GF_CORPSE_CAP 14

/// A new run starts calm: no stop, no shake, no falling bodies (reset_round).
function gf_reset() {global.gf_freeze_until=0;global.gf_shake.t=0;global.gf_shake.x=0;global.gf_shake.y=0;global.gf_corpses=[];}
/// The whole picture stops for _s seconds, at most GF_FREEZE_MAX: only when an elite or a boss falls and on a heavy hit
/// against the player, never on normal kills. The world steps skip their frames meanwhile (gf_frozen); the HUD stays and
/// the player's roll and jump presses go into the input buffer (ObjectPlayer Step).
function gf_freeze(_s) {global.gf_freeze_until=max(global.gf_freeze_until,current_time+min(GF_FREEZE_MAX,_s)*1000);}
/// True while the short stop holds. Hot steps (ObjectMonster) test current_time<global.gf_freeze_until inline.
function gf_frozen() {return current_time<global.gf_freeze_until;}

/// Setting "Bildschirmwackeln": 0 Aus, 1 Schwach, 2 Normal (firstgame_settings.ini [Anzeige] wackeln, default 2).
function gf_shake_level() {
    if(global.gf_shake_lv<0){ini_open("firstgame_settings.ini");global.gf_shake_lv=clamp(round(ini_read_real("Anzeige","wackeln",2)),0,2);ini_close();}
    return global.gf_shake_lv;
}
function gf_shake_cycle() {global.gf_shake_lv=(gf_shake_level()+2) mod 3;ini_open("firstgame_settings.ini");ini_write_real("Anzeige","wackeln",global.gf_shake_lv);ini_close();} // Normal -> Schwach -> Aus -> Normal
function gf_shake_label() {return ["Aus","Schwach","Normal"][gf_shake_level()];}
/// Damage numbers (K76): 0 all (each hit its own number), 1 summed up (default: the hits of one target add into one
/// number for DMG_SUM s), 2 off. Stored in the ini [Anzeige] "schadenszahlen".
function gf_dmg_mode() {
    if(global.gf_dmg_lv<0){ini_open("firstgame_settings.ini");global.gf_dmg_lv=clamp(round(ini_read_real("Anzeige","schadenszahlen",1)),0,2);ini_close();}
    return global.gf_dmg_lv;
}
function gf_dmg_cycle() {global.gf_dmg_lv=(gf_dmg_mode()+1) mod 3;ini_open("firstgame_settings.ini");ini_write_real("Anzeige","schadenszahlen",global.gf_dmg_lv);ini_close();}
function gf_dmg_label() {return ["Alle","Zusammengefasst","Aus"][gf_dmg_mode()];}
/// One shake for everything: sources add trauma, the sum never passes 1, so the picture never moves more than
/// GF_SHAKE_MAX; the offset grows with trauma squared, so small hits barely move it.
function gf_shake_add(_trauma) {if(gf_shake_level()<=0)return;var S=global.gf_shake;S.t=min(1,S.t+_trauma);}
/// ObjectController (after the short stop): the shake decays, the slain enemies fall on.
function gf_step(_dt) {
    var S=global.gf_shake;
    if(S.t>0) {
        S.t=max(0,S.t-_dt*GF_SHAKE_DECAY);
        var a=GF_SHAKE_MAX*S.t*S.t*(gf_shake_level()==1 ? .5 : 1),tm=current_time/1000;
        S.x=a*(sin(tm*43.1)*.6+sin(tm*71.7+1.3)*.4);S.y=a*(sin(tm*37.9+2.1)*.6+sin(tm*63.3+.4)*.4)*.8;
    } else {S.x=0;S.y=0;}
    var C=global.gf_corpses;
    for(var i=array_length(C)-1;i>=0;i--){C[i].age+=_dt;if(C[i].age>=GF_CORPSE_TIME)array_delete(C,i,1);}
}
/// A slain enemy tips over in the direction of the blow (hit_dir, set by hit_reaction) and flashes white while the
/// pixel burst of fx_enemy_death takes it. Only its picture: the instance is already gone.
function gf_corpse_add(_e) {
    var C=global.gf_corpses;if(array_length(C)>=GF_CORPSE_CAP || !sprite_exists(_e.sprite_index))return;
    var art=_e.art_px>0 ? _e.art_px : (_e.skeleton_baked ? _e.monster_scale : 1),k=_e.monster_scale/art;
    array_push(C,{spr:_e.sprite_index,img:_e.image_index,x:_e.x,y:_e.y,xs:k*_e.image_xscale,ys:k*_e.image_yscale,side:lengthdir_x(1,_e.hit_dir)>=0 ? 1 : -1,paint:_e.art_px>0,age:0});
}
/// World pass (feedback_draw): upright in a 3D level. White for the first third, then the body fades.
function gf_corpses_draw(_w3) {
    var C=global.gf_corpses,n=array_length(C);if(n==0)return;
    for(var i=0;i<n;i++) {
        var c=C[i],f=c.age/GF_CORPSE_TIME,e=1-power(1-min(1,f*1.5),3),a=f<.5 ? 1 : 1-(f-.5)*2,white=f<.3;
        if(_w3)w3_up(c.x,c.y);
        if(c.paint)paint_begin();
        if(white)gpu_set_fog(true,c_white,0,0);
        draw_sprite_ext(c.spr,c.img,c.x,c.y,c.xs,c.ys,-c.side*80*e,c_white,a);
        if(white)gpu_set_fog(false,c_white,0,0);
        if(c.paint)paint_end();
    }
}
