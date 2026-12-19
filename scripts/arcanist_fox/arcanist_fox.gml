/// The Arkanistin's fox (Codex, design 3, 03.12.2026; user order 02.12.: "die Arkanistin mit dem Fuchs ... der Fuchs
/// ist Teil der Attacke, nicht nur Begleiter"). A companion drawn beside her; visual only: no collision, no damage, never a
/// target. It follows her with a short lag, runs when she runs, sits when she stands and takes part in every auto hit:
///   hits 2 and 8  it leaps to the target and back (Sternensichel, Doppelnova: the second nova is its own);
///   hit 3         it leaps to the target and draws the glyph with its tail there (Glyphenkreis);
///   hits 6 and 9  a long tail gesture at her side (Supernova: it howls; Kometenfall: it calls the comet);
///   hits 1, 4, 5, 7 a short tail gesture at her side.
/// Sprites spr_fg_fox_<idle|run|leap|cast|hurt>_<direction> (import_codex_figures.py). Codex has not drawn the fox's own
/// poses for the hits yet (fuchs/hit1-9 of the order); leap and gesture stand in for them. State lives in the player (fox_*).
/// The fox of the Arkanistin's new look (K65, spr_alt_fox_*, 8 frames each) has its own pose for every hit and sits down
/// after a while of standing (fox_alt_pose); its movement is the same.
#macro FOX_SIDE 24
function fox_init() {
    fox_x=x+FOX_SIDE;fox_y=y+4;fox_z=0;fox_state="idle";fox_frame=0;fox_face=270;fox_step_phase=0;
    fox_role="";fox_role_t=0;fox_role_dur=0;fox_from_x=fox_x;fox_from_y=fox_y;fox_to_x=fox_x;fox_to_y=fox_y;
    fox_prev_timer=0;fox_hurt=0;fox_prev_flash=0;fox_role_k=0;fox_still=0;
}
/// Role of the fox in auto hit _k: [kind, seconds]. kind "leap" (to the target and back), "glyph" (to the target, gesture
/// there), "cast" (gesture at her side).
function fox_hit_role(_k) {
    if(_k==2 || _k==8)return ["leap",.55];
    if(_k==3)return ["glyph",.75];
    if(_k==6 || _k==9)return ["cast",.7];
    return ["cast",.35];
}
function fox_step() {
    if(!variable_instance_exists(id,"fox_x"))fox_init();
    var dt=clamp(delta_time/1000000,0,.05);
    // a new auto hit starts when the attack timer is set again (class_weapon_auto_step)
    if(hp>0 && attack_timer>fox_prev_timer && attack_hit>0) {
        var r=fox_hit_role(attack_hit);
        fox_role=r[0];fox_role_dur=r[1];fox_role_t=0;fox_from_x=fox_x;fox_from_y=fox_y;fox_role_k=attack_hit;
        var tx=variable_instance_exists(id,"class_target_x") ? class_target_x : x,ty=variable_instance_exists(id,"class_target_y") ? class_target_y+10 : y;
        // land beside the target, not on it
        var a=point_direction(tx,ty,fox_x,fox_y);fox_to_x=tx+lengthdir_x(18,a);fox_to_y=ty+lengthdir_y(12,a);
        fox_face=point_direction(fox_x,fox_y,tx,ty);
    }
    fox_prev_timer=attack_timer;
    if(variable_instance_exists(id,"hud_hit_flash")){if(hud_hit_flash>0 && fox_prev_flash<=0 && hp>0)fox_hurt=.25;fox_prev_flash=hud_hit_flash;}
    fox_hurt=max(0,fox_hurt-dt);
    fox_z=0;
    if(fox_role!="") {
        fox_role_t+=dt;var u=fox_role_t/max(.01,fox_role_dur);
        if(u>=1){fox_role="";}
        else if(fox_role=="leap") { // out in the first 45 %, back in the rest, both as a jump
            var o=u<.45 ? u/.45 : 1-(u-.45)/.55;
            fox_x=lerp(fox_from_x,fox_to_x,o);fox_y=lerp(fox_from_y,fox_to_y,o);fox_z=sin(pi*(u<.45 ? u/.45 : (u-.45)/.55))*16;
            fox_face=u<.45 ? point_direction(fox_from_x,fox_from_y,fox_to_x,fox_to_y) : point_direction(fox_to_x,fox_to_y,fox_from_x,fox_from_y);
            fox_state="leap";fox_frame=clamp(floor((u<.45 ? u/.45 : (u-.45)/.55)*5),0,4);
        } else if(fox_role=="glyph") { // leap out in 40 %, then the tail draws the circle
            if(u<.4){var o2=u/.4;fox_x=lerp(fox_from_x,fox_to_x,o2);fox_y=lerp(fox_from_y,fox_to_y,o2);fox_z=sin(pi*o2)*16;fox_state="leap";fox_frame=clamp(floor(o2*5),0,4);}
            else{fox_x=fox_to_x;fox_y=fox_to_y;fox_state="cast";fox_frame=clamp(floor((u-.4)/.6*4),0,3);}
        } else {
            fox_state="cast";fox_frame=clamp(floor(u*4),0,3);
        }
    }
    if(fox_role=="") {
        // a spot of its own 36-64 px from her that changes while she stands (user 04.12.2026: more distance, it walks
        // about by itself; companion_spot in scripts/spell_variants)
        if(!variable_instance_exists(id,"fox_spot"))fox_spot={};
        var fs=companion_spot(fox_spot,x,y+4,dt,11,36,64),ax=fs[0],ay=fs[1];
        var d=point_distance(fox_x,fox_y,ax,ay),moving=false,m=0;
        if(d>3) {
            var sp=min(460,max(70,d*4))*dt;m=min(d,sp);
            var dir=point_direction(fox_x,fox_y,ax,ay);fox_x+=lengthdir_x(m,dir);fox_y+=lengthdir_y(m,dir);
            moving=d>10;if(moving)fox_face=dir;
        }
        if(!moving && hp>0)fox_face=facing_direction;
        var st=fox_hurt>0 ? "hurt" : (moving ? "run" : "idle");
        if(st!=fox_state){fox_state=st;fox_frame=0;fox_step_phase=0;}
        var rate=st=="run" ? 12 : (st=="hurt" ? 8 : 4),n=st=="run" ? 6 : (st=="hurt" ? 2 : 4);
        // K77: the run advances by the ground covered (scripts/step_sync); one cycle is the stride of the drawn fox
        var fa=variable_instance_exists(id,"visual_alt") && visual_alt,fs=st=="run" ? step_sync_sheet((fa ? "spr_alt_fox_run_" : "spr_fg_fox_run_")+"left") : undefined;
        if(is_struct(fs)){fox_step_phase=frac(fox_step_phase+m/max(1,fs.len*(fa ? ALT_SCALE : 1)));fox_frame=frac(fox_step_phase+fs.p0)*n;}
        else fox_frame=st=="hurt" ? min(n-1,fox_frame+rate*dt) : (fox_frame+rate*dt) mod n;
    }
    fox_still=(fox_role=="" && fox_state=="idle") ? fox_still+dt : 0;
}
/// Pose of the new look's fox [action, frame]: its own pose for the auto hit over the whole role, a slow sit after 2.5 s
/// of standing, otherwise the frame of the classic state stretched over its 8 frames.
function fox_alt_pose() {
    if(fox_role!="" && fox_role_k>=1 && fox_role_k<=9)return ["hit"+string(fox_role_k),clamp(floor(fox_role_t/max(.01,fox_role_dur)*8),0,7)];
    if(fox_state=="idle" && fox_still>2.5)return ["sit",min(7,(fox_still-2.5)*8)];
    var n=fox_state=="run" ? 6 : (fox_state=="hurt" ? 2 : (fox_state=="leap" ? 5 : 4));
    return [fox_state,fox_frame/n*8];
}
/// Draws the fox; ObjectPlayer calls it before or after the figure, whichever stands further back (fox_in_front).
function fox_draw() {
    if(!variable_instance_exists(id,"fox_x"))return;
    var a=player_drawn_direction(player_visual_direction(fox_face)),st=fox_state,fr=fox_frame,alt=variable_instance_exists(id,"visual_alt") && visual_alt;
    if(alt){var q=fox_alt_pose();st=q[0];fr=q[1];}
    var spr=asset_get_index((alt ? "spr_alt_fox_" : "spr_fg_fox_")+st+"_"+a.dir);
    if(!sprite_exists(spr))return;
    if(level_actor_room())fx_char_shadow(fox_x-2,fox_y+2,11-fox_z*.15,4,fox_z>0 ? .18 : .32);
    var fi=clamp(floor(fr),0,sprite_get_number(spr)-1),fs=st=="run" ? step_sync_sheet(sprite_get_name(spr)) : undefined;
    var k=alt ? ALT_SCALE : 1,ox=is_struct(fs) ? fs.ox[fi mod array_length(fs.ox)]*a.mirror*k : 0; // K77: run frames stand on the body
    // the new look's fox is painted like her (K77): half size, filtered; the classic fox stays on whole pixels
    var fx=alt ? fox_x+ox : round(fox_x+ox),fy=alt ? fox_y-fox_z : round(fox_y-fox_z);
    if(alt)paint_begin();
    draw_sprite_ext(spr,fi,fx,fy,a.mirror*k,k,0,c_white,1);
    if(alt)paint_end();
}
function fox_in_front() {return variable_instance_exists(id,"fox_y") && fox_y>=y;}
