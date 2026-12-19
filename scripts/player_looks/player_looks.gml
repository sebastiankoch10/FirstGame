/// Looks of the player figures (K65, user 14.12.2026: the new looks in every level, selectable per class beside the
/// classic ones). Sprites spr_alt_<actor>_<action>_<direction> (tests/tools/characters/import_alternates.py, Codex
/// delivery of 13.12.2026). The painted looks C of hero, Waldlaeufer and Samurai have 2 image pixels per world unit and
/// are drawn filtered (paint_begin) at ALT_SCALE into the drawing surface of 2 screen pixels per unit (K67), so on Full
/// HD they appear 1:1; since K77 (19.12.2026) the Arkanistin and her fox are imported the same way from the delivery's sources. The choice is kept per class in firstgame_settings.ini
/// [Figuren] (1 new look, 0 classic); the new look is the default.
#macro ALT_SCALE .5
function player_looks() {
    static s=undefined;
    if(is_undefined(s)) {
        s={};var c=["Sword","Mage","Ranger","Samurai"];
        ini_open("firstgame_settings.ini");for(var i=0;i<4;i++)s[$ c[i]]=ini_read_real("Figuren",c[i],1);ini_close();
    }
    return s;
}
function player_look_alt(_class) {var s=player_looks();return variable_struct_exists(s,_class) && s[$ _class]>=1;}
function player_look_set(_class,_alt) {
    var s=player_looks();s[$ _class]=_alt ? 1 : 0;
    ini_open("firstgame_settings.ini");ini_write_real("Figuren",_class,_alt ? 1 : 0);ini_close();
}
function player_look_label(_class,_alt) {
    if(!_alt)return "Klassisch";
    switch(_class){case "Mage":return "Sternengaertnerin";case "Ranger":return "Grenzgaenger";case "Samurai":return "Eisenregen";}
    return "Aschenpilger";
}
/// True for the painted looks (drawn filtered at ALT_SCALE). The Arkanistin A with her fox since K77: exported again from
/// her sources instead of her pixel frames (user 19.12.2026: too pixelated in the game).
function player_look_painted(_actor) {return _actor=="hero" || _actor=="ranger" || _actor=="samurai" || _actor=="arcanist";}
/// The after-image of the ghost step for a painted look (scripts/abilities_v3 ab3_pv_draw draws it for the pixel looks):
/// the figure of the last frame, tinted, where the hero stood (call in the player, between paint_begin and paint_end).
function player_decoy_draw(_pl) {
    var S=ab3_pv_state();
    if(!is_struct(S) || S.decoy.t<=0 || !variable_instance_exists(_pl,"fx_draw") || !is_struct(_pl.fx_draw) || !sprite_exists(_pl.fx_draw.spr))return;
    var d=_pl.fx_draw;w3_up(S.decoy.x,S.decoy.y);
    draw_sprite_ext(d.spr,d.frame,S.decoy.x,S.decoy.y,d.xs,d.ys,0,make_color_rgb(170,200,255),.35*clamp(S.decoy.t/.4,0,1));
}
/// Texture group of a new look (prefetched at the start of a run).
function player_look_group(_actor) {
    switch(_actor){case "ranger":return "Figur_Alt_Waldlaeufer";case "samurai":return "Figur_Alt_Samurai";case "arcanist":return "Figur_Alt_Arkanistin";}
    return "Figur_Alt_Held";
}
function player_alt_actions(_actor) {
    var a=["idle","turn","walk","run","jump","fall","dive","landing","slide","dodge","hurt","death"];
    if(_actor=="hero"){array_push(a,"hit1","hit2","hit3","hit7","hit8","hit9","wirbel","wirbel_run");return a;}
    for(var k=1;k<=9;k++)array_push(a,"hit"+string(k));
    if(_actor=="samurai")array_push(a,"charge","hit4_run","hit5_run","hit6_run");
    return a;
}
function fox_alt_actions() {
    var a=["idle","walk","run","turn","sit","leap","landing","cast","hurt","death"];
    for(var k=1;k<=9;k++)array_push(a,"hit"+string(k));
    return a;
}
/// Sprite of a new look for one action. Every class has its own hits 1-9: the hero plays one spin for hits 4-6
/// (wirbel, wirbel_run while he moves), the Samurai her running cuts for hits 4-6 while she moves and her charging loop
/// in the held pose of the finale (_charge).
function player_alt_asset(_actor,_action,_direction,_stage=1,_hit=0,_moving=false,_charge=false) {
    var hk=0;
    if(_action=="attack") {
        var k=_hit>0 ? _hit : clamp(_stage,1,_actor=="ranger" ? 3 : 4);
        hk=k;_action="hit"+string(k);
        if(_actor=="hero" && k>=4 && k<=6)_action=_moving ? "wirbel_run" : "wirbel";
        else if(_actor=="samurai" && _charge)_action="charge";
        else if(_actor=="samurai" && _moving && k>=4 && k<=6)_action+="_run";
    }
    var d=player_drawn_direction(_direction);
    return {sprite:player_artpack_sprite("spr_alt_"+_actor+"_"+_action+"_"+d.dir),mirror:d.mirror,size:player_look_painted(_actor) ? ALT_SCALE : 1,hit:hk,action:_action,dir:d.dir};
}
/// Portrait of a class in its chosen look for the menus: sprite, scale factor against the classic figure, smooth.
function player_portrait(_class) {
    var a=player_actor(_class),alt=player_look_alt(_class),spr=asset_get_index((alt ? "spr_alt_" : "spr_fg_")+a+"_idle_down");
    if(!sprite_exists(spr)){spr=asset_get_index("spr_fg_"+a+"_idle_down");alt=false;}
    var painted=alt && player_look_painted(a);
    return {spr:spr,k:painted ? ALT_SCALE : 1,smooth:painted};
}

/// The figure itself (call in ObjectPlayer Draw; a painted look between paint_begin and paint_end). The sprite with its procedural life, the rim light, the Samurai's phase step and the red hurt blink; leaves
/// fx_draw for the afterimages and the silhouette behind walls. Runs once per frame (player_motion_life keeps time).
/// K77: advances the walk/run cycle by the ground covered this step (world units) and returns the frame of the current
/// sheet (call in the player). One cycle is the sheet's stride (scripts/step_sync) at the figure's drawn size; the
/// phase is shared by both gaits and all directions and begins on the contact pose (p0).
function player_step_advance(_dist,_n) {
    var st=visual_step,len=max(1,st.len*player_scale*visual_size);
    visual_step_phase=frac(visual_step_phase+_dist/len);
    return floor(frac(visual_step_phase+st.p0)*_n) mod max(1,_n);
}
/// K77: x offset in sprite pixels that keeps the body of a walk or run frame in place (0 for every other frame).
function player_step_ox(_spr,_fr) {
    if(hp<=0 || !is_struct(visual_step) || _spr!=visual_sprite_index || (visual_action_now!="walk" && visual_action_now!="run"))return 0;
    var o=visual_step.ox;return o[floor(_fr) mod array_length(o)];
}
function player_body_draw() {
    var xs=player_scale*visual_mirror*visual_size,ys=player_scale*visual_size;
    // Idle breath is a small render transform, not additional authored sprite frames.
    if((visual_actor=="arcanist" || visual_actor=="ranger") && state==player_state.idle && attack_timer<=0 && motion_state==player_motion_state.grounded && hp>0)ys*=1+sin(current_time/420)*.008;
    var own=sprite_exists(visual_sprite_index),spr=own ? visual_sprite_index : sprite_index,fr=own ? visual_frame_index : image_index;
    if(hp<=0) {
        var death=player_visual_asset(visual_actor,"death",player_visual_direction(facing_direction),1,0,visual_alt);
        spr=death.sprite;fr=min(sprite_get_number(spr)-1,floor((current_time-death_time)/120));
        xs=player_scale*death.mirror*death.size;ys=player_scale*death.size;
    }
    var glow=-1;
    if(hp>0 && !visual_alt && visual_actor=="samurai" && visual_action_now=="attack" && heavy_active(id) && heavy.k>=4){
        var pose=heavy_combo_pose(heavy.k,heavy.starts,heavy.clock,heavy.dir,input_moving);
        spr=pose.spr;fr=pose.fr;glow=pose.glow;xs=player_scale;
    }
    if(!sprite_exists(spr)){show_error("ObjectPlayer has no valid ArtPack draw sprite",true);return;}
    var life=player_motion_life();
    // Graphics overhaul: rim light in the colour of the strongest light and a white hit flash (fx_character)
    var fx_on=fx_char_begin(id,spr,xs,visual_size<1 ? 1/visual_size : 1);
    var bx=x+player_step_ox(spr,fr)*xs*life.sx; // K77: walk and run frames stand on the body, not on the feet
    // the Samurai phases through her dodge: the figure turns pale while the afterimages trail her (user order 29.11.2026: a quick phase step instead of a roll)
    var pa=(visual_actor=="samurai" && dodge_timer>0 && hp>0) ? .68 : 1;
    draw_sprite_ext(spr,fr,bx,y-jump_height,xs*life.sx,ys*life.sy,life.rot,c_white,pa);
    fx_char_end(fx_on);
    if(glow>=0){
        var on=style_ramp_any(heavy.vel,0);
        draw_sprite_ext(spr_heavy_charge,glow,bx,y-jump_height,xs*life.sx,ys*life.sy,life.rot,c_white,pa);
        style_ramp_end(on);
    }
    // red blink after a hit, 0.08 s steps (scripts/gameplay PLAYER_HURT_BLINK): the figure as a flat red silhouette at half
    // strength over itself, so it gets lighter and redder instead of darker (visual-qa 09.12.2026). The ground line some
    // poses carry in their art turns red with it (Bugs & Ideen: poses without the line are the fix, not a cut here)
    if(self.hurt_blink>0 && (floor(self.hurt_blink*12.5) mod 2)==1){gpu_set_fog(true,make_color_rgb(255,72,66),0,0);draw_sprite_ext(spr,fr,bx,y-jump_height,xs*life.sx,ys*life.sy,life.rot,c_white,.55*pa);gpu_set_fog(false,c_black,0,0);}
    fx_draw={spr:spr,frame:fr,x:bx,y:y-jump_height,xs:xs*life.sx,ys:ys*life.sy}; // afterimages of the dodge roll (fx_dash_step)
}
