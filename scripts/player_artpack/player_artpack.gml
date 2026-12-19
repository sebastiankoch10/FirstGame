/// Resolve only approved ArtPack sprites, and fail before any sprite API sees -1.
function player_artpack_sprite(_name) {
    var _sprite = asset_get_index(_name);
    if (!sprite_exists(_sprite)) {
        show_error("Required player ArtPack sprite is missing: " + _name, true);
        return -1;
    }
    if (sprite_get_number(_sprite) < 1) {
        show_error("Player ArtPack sprite has no frames: " + _name, true);
        return -1;
    }
    return _sprite;
}

/// Player figures. Sprites spr_fg_<actor>_<state>_<direction> exist for the five drawn directions down, down_left, left,
/// up_left and up; right, down_right and up_right are the left-hand views mirrored at draw time. The weapon is part of
/// the drawing. Since 03.12.2026 (user order 02.12.) the Schwertmeister is the hero with the morning star ("hero") and the
/// Arkanistin the design with her fox ("arcanist"), both by Codex (import: tests/tools/characters/import_codex_figures.py);
/// Waldlaeufer and Samurai are the figures of 29.11. (import_character_models.py, import_samurai.py). The old swordsman
/// and mage sprites are removed (mage 10.12., swordsman 17.12.2026).
function player_actor(_class) {return _class=="Mage" ? "arcanist" : (_class=="Ranger" ? "ranger" : (_class=="Samurai" ? "samurai" : "hero"));}
/// True when the figure has its own pose sheet for auto hit _k (1-9): hero, Arkanistin and Samurai (her heavy hits,
/// 07.12.2026) for every hit, Waldlaeufer for 7-9 (his hits 1-6 play the three attack poses by chain stage).
function player_hit_has(_actor,_k) {return _k>=1 && _k<=9 && ((_actor=="hero" || _actor=="arcanist" || _actor=="samurai") || (_actor=="ranger" && _k>=7));}
function player_actions(_actor) {
    var a=["idle","turn","walk","run","jump","fall","dive","landing","slide","dodge","hurt","death"];
    if(_actor=="hero" || _actor=="arcanist" || _actor=="samurai"){for(var k=1;k<=9;k++)array_push(a,"hit"+string(k));return a;}
    array_push(a,"attack1","attack2","attack3");
    if(_actor=="ranger")array_push(a,"hit7","hit8","hit9");
    return a;
}
/// Frame of the blow in the pose sheet of auto hit _k (-1: no own sheet). Set by eye on the contact sheets of the import
/// (import_codex_figures.py, `contact`; its --check compares this table).
function player_hit_contact(_actor,_k) {
    static t={hero:[1,2,2,2,2,3,3,3,3],arcanist:[3,3,3,3,3,4,3,3,3],samurai:[3,3,3,2,3,3,3,2,3],ranger:[-1,-1,-1,-1,-1,-1,4,3,4]};
    return (variable_struct_exists(t,_actor) && _k>=1 && _k<=9) ? t[$ _actor][_k-1] : -1;
}
/// Frame of an _n-frame hit sheet at time _t of the stroke whose blow lands at _tc and whose pose ends at _te: the frames
/// before the contact frame _c share the wind-up, the rest the follow-through, so the blow shows when the hit lands.
function player_hit_frame(_n,_c,_t,_tc,_te) {
    _c=clamp(_c,0,_n-1);
    if(_t<_tc)return _c<=0 ? 0 : clamp(floor(_t/max(1,_tc)*_c),0,_c-1);
    return clamp(_c+floor((_t-_tc)/max(1,_te-_tc)*(_n-_c)),_c,_n-1);
}
/// Start, blow and end of chain stage _stage on the timeline clock (melee classes: windup, hitbox_on, windup + dur).
function atl_stage_window(_tl,_stage) {
    var tw=0,tc=-1,te=-1,ev=_tl.events;
    for(var i=0;i<array_length(ev);i++){var e=ev[i];if(!variable_struct_exists(e,"stage") || e.stage!=_stage)continue;
        if(e.ev=="windup"){tw=e.t;te=e.t+e.dur;}else if(e.ev=="hitbox_on" && tc<0)tc=e.t;}
    if(tc<0)tc=tw;if(te<=tc)te=tc+1;
    return {tw:tw,tc:tc,te:te};
}
/// Frame of the running auto hit of the player (call in ObjectPlayer): melee classes on the chain clock, ranged classes
/// on attack_timer with the release time of their timeline.
function player_attack_frame(_n,_k) {
    if(heavy_active(id))return clamp(heavy_pose_frame(),0,_n-1); // the Samurai's heavy hit: one pose per phase of its clock
    var c=visual_alt ? alt_contact(visual_actor,visual_alt_action) : player_hit_contact(visual_actor,_k);if(c<0)c=_n div 2; // new looks: measured by their importer (scripts/alt_figures)
    if(variable_instance_exists(id,"sword_combo_active") && sword_combo_active) {
        var w=atl_stage_window(atl_get("sword_chain"),attack_stage);
        return player_hit_frame(_n,c,sword_combo_clock-1-w.tw,w.tc-w.tw,w.te-w.tw);
    }
    var rel=variable_instance_exists(id,"attack_release") ? attack_release : attack_duration*.4;
    return player_hit_frame(_n,c,attack_duration-attack_timer,rel,attack_duration);
}
/// Drawn direction and mirror for one of the eight direction names.
function player_drawn_direction(_direction) {
    switch(_direction) {
        case "right": return {dir:"left",mirror:-1};
        case "down_right": return {dir:"down_left",mirror:-1};
        case "up_right": return {dir:"up_left",mirror:-1};
    }
    return {dir:_direction,mirror:1};
}

/// Call in the player instance, both on Create and round reset. The look chosen for the class (scripts/player_looks):
/// a new look sets the prefix spr_alt_, its texture group is loaded now, a painted one is drawn by the sharp layer.
function player_initialize_artpack() {
    visual_actor = player_actor(global.selected_character);
    visual_alt=player_look_alt(global.selected_character) && sprite_exists(asset_get_index("spr_alt_"+visual_actor+"_idle_down"));
    visual_prefix=visual_alt ? "spr_alt_" : "spr_fg_";visual_alt_action="idle";visual_alt_dir="down";
    var _actions=visual_alt ? player_alt_actions(visual_actor) : player_actions(visual_actor),_directions=["down","down_left","left","up_left","up"];
    for (var _a = 0; _a < array_length(_actions); _a++) {
        for (var _d = 0; _d < array_length(_directions); _d++) {
            player_artpack_sprite(visual_prefix + visual_actor + "_" + _actions[_a] + "_" + _directions[_d]);
        }
    }
    if(visual_alt) {
        if(visual_actor=="arcanist"){var _fa=fox_alt_actions();for(var _a=0;_a<array_length(_fa);_a++)for(var _d=0;_d<array_length(_directions);_d++)player_artpack_sprite("spr_alt_fox_"+_fa[_a]+"_"+_directions[_d]);}
        texture_prefetch(player_look_group(visual_actor));
    }

    // Stable collision mask; attack poses and class changes cannot resize it.
    mask_index = combat_mask();
    collision_half_width = 11;
    collision_half_height = 12;
    visual_animation_key = visual_prefix + visual_actor + "_idle_down";
    visual_sprite_index = player_artpack_sprite(visual_animation_key);
    visual_mirror=1; visual_size=(visual_alt && player_look_painted(visual_actor)) ? ALT_SCALE : 1;
    visual_frame_index = 0;
    visual_land_timer=0;
    visual_action_now="idle";input_moving=false; // set again by every Step, read by player_body_draw
    visual_facing_angle=facing_direction;visual_move_time=0;
    visual_step=undefined;visual_step_phase=0;visual_step_on=false;visual_step_run=true;visual_step_ratio=0; // K77 (scripts/step_sync)
    sprite_index = visual_sprite_index;
    image_index = 0;
    image_speed = 0;
    flail=undefined; // the hero's new look hangs chain and ball from the grip in its first step (scripts/alt_flail)
}

/// Select authored pose sequences; visual scale never changes the physical mask.
/// _hit: the auto hit 1-9 that plays (0 = unknown: the chain stage decides). A figure with its own sheet for
/// that hit plays it (field hit > 0); the others play the attack pose of the chain stage. _alt: the new look of the
/// class (player_alt_asset, with _moving and _charge for its running and charging variants).
function player_visual_asset(_actor,_action,_direction,_stage=1,_hit=0,_alt=false,_moving=false,_charge=false) {
    if(_alt)return player_alt_asset(_actor,_action,_direction,_stage,_hit,_moving,_charge);
    var hk=0;
    if(_action=="attack") {
        var k=_hit>0 ? _hit : ((_actor=="hero" || _actor=="arcanist" || _actor=="samurai") ? clamp(_stage,1,4) : 0); // the Samurai has no chain poses since 07.12.2026
        if(player_hit_has(_actor,k)){hk=k;_action="hit"+string(k);}
        else _action="attack"+string(clamp(_stage,1,3));
    }
    var d=player_drawn_direction(_direction);
    return {sprite:player_artpack_sprite("spr_fg_"+_actor+"_"+_action+"_"+d.dir),mirror:d.mirror,size:1,hit:hk,action:_action,dir:d.dir};
}

/// GameMaker angles increase counter-clockwise; each octant has its own authored view.
function player_visual_direction(_angle) {
    var angle=((_angle mod 360)+360) mod 360;
    static dirs=["right","up_right","up","up_left","left","down_left","down","down_right"]; // static: no array per call
    return dirs[floor((angle+22.5)/45) mod 8];
}

/// Procedural life of the player figure (docs/Design/Visuelles Leitbild & Animation.md 5.2): takeoff stretch,
/// landing squash, a short squash on direction flips and a damped lean into speed and acceleration.
/// Render-only: called from the Draw event, changes no gameplay state, adds no input delay.
/// Returns scale factors about the feet and a rotation in degrees (GameMaker: counter-clockwise positive).
function player_motion_life() {
    var dt=clamp(delta_time/1000000,0,.05);
    if(!variable_instance_exists(id,"life_lean")){life_lean=0;life_land=0;life_turn=0;life_prev_x=x;life_vx=0;life_prev_air=false;life_prev_mirror=visual_mirror;}
    var air=motion_state!=player_motion_state.grounded,vx=dt>0 ? (x-life_prev_x)/dt : 0;
    vx=clamp(vx,-600,600);
    if(life_prev_air && !air)life_land=.14;
    if(visual_mirror!=life_prev_mirror && !air)life_turn=.09;
    var ax=dt>0 ? (vx-life_vx)/dt : 0;
    var target=(hp>0 && dodge_timer<=0) ? clamp(vx/260,-1,1)*1.4+clamp(ax/2600,-1,1)*1.4 : 0;
    life_lean+=(target-life_lean)*min(1,dt*10);
    life_land=max(0,life_land-dt);life_turn=max(0,life_turn-dt);
    life_prev_x=x;life_vx=lerp(life_vx,vx,.5);life_prev_air=air;life_prev_mirror=visual_mirror;
    var sx=1,sy=1;
    if(life_land>0){var k=sin(pi*life_land/.14);sx+=.07*k;sy-=.09*k;}
    else if(air && variable_instance_exists(id,"jump_time")){var jp=jump_time/max(.01,movement_config().jump_duration);if(jp<.15){var k=1-jp/.15;sx-=.05*k;sy+=.07*k;}}
    if(life_turn>0)sx*=1-.1*sin(pi*life_turn/.09);
    return {sx:sx,sy:sy,rot:-life_lean};
}
