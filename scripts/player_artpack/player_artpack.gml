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

/// Player figures (designs of Codex, 2026-11; import: tests/tools/characters/import_character_models.py).
/// Sprites spr_fg_<actor>_<state>_<direction> exist for the five drawn directions down, down_left, left, up_left and
/// up; right, down_right and up_right are the left-hand views mirrored at draw time. The weapon is part of the drawing.
function player_actor(_class) {return _class=="Mage" ? "mage" : (_class=="Ranger" ? "ranger" : (_class=="Samurai" ? "samurai" : "swordsman"));}
function player_actions(_actor) {
    var a=["idle","turn","walk","run","attack1","attack2","attack3","jump","fall","dive","landing","slide","dodge","hurt","death"];
    if(_actor=="mage")array_push(a,"attack4");
    return a;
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

/// Call in the player instance, both on Create and round reset.
function player_initialize_artpack() {
    visual_actor = player_actor(global.selected_character);
    var _actions=player_actions(visual_actor),_directions=["down","down_left","left","up_left","up"];
    for (var _a = 0; _a < array_length(_actions); _a++) {
        for (var _d = 0; _d < array_length(_directions); _d++) {
            player_artpack_sprite("spr_fg_" + visual_actor + "_" + _actions[_a] + "_" + _directions[_d]);
        }
    }

    // Stable collision mask; attack poses and class changes cannot resize it.
    mask_index = combat_mask();
    collision_half_width = 11;
    collision_half_height = 12;
    visual_animation_key = "spr_fg_" + visual_actor + "_idle_down";
    visual_sprite_index = player_artpack_sprite(visual_animation_key);
    visual_mirror=1; visual_size=1;
    visual_frame_index = 0;
    visual_land_timer=0;
    visual_facing_angle=facing_direction;visual_move_time=0;
    sprite_index = visual_sprite_index;
    image_index = 0;
    image_speed = 0;
}

/// Select authored pose sequences; visual scale never changes the physical mask.
function player_visual_asset(_actor,_action,_direction,_stage=1) {
    if(_action=="attack")_action="attack"+string(clamp(_stage,1,_actor=="mage" ? 4 : 3));
    var d=player_drawn_direction(_direction);
    return {sprite:player_artpack_sprite("spr_fg_"+_actor+"_"+_action+"_"+d.dir),mirror:d.mirror,size:1};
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
