depth=-y;
if(global.game_paused) exit;
if(current_time<global.gf_freeze_until) { // K76 short stop: the world holds; a roll or jump pressed now waits in the input buffer (scripts/game_feel)
    if(keyboard_check_pressed(vk_space) || pad_pressed("jump"))jump_buffer=movement_config().input_buffer;
    if(keyboard_check_pressed(vk_control) || pad_pressed("dodge"))dodge_buffer=movement_config().input_buffer;
    exit;
}
pickup_prev_x=x;pickup_prev_y=y;
if(menu_input_guard>0) {menu_input_guard--; exit;}
var input_x=(keyboard_check(vk_right)||keyboard_check(ord("D")) ? 1 : 0)-(keyboard_check(vk_left)||keyboard_check(ord("A")) ? 1 : 0);
var input_y=(keyboard_check(vk_down)||keyboard_check(ord("S")) ? 1 : 0)-(keyboard_check(vk_up)||keyboard_check(ord("W")) ? 1 : 0);
var stick=pad_move(); // gamepad: left stick or d-pad, analog (scripts/pad_input)
var mxy=w3_on() ? w3_mouse() : [mouse_x,mouse_y],mx=mxy[0],my=mxy[1]; // 3D level: the ground under the cursor (scripts/world3d)
var mouse_distance=point_distance(x,y,mx,my);
if(!mouse_check_button(mb_left)) mouse_move_armed=true;
if(mouse_check_button_pressed(mb_left) && hud_click_hit()) mouse_move_armed=false; // a click on the minimap, a container or a test button: the hero stays
var keyboard_input=input_x!=0 || input_y!=0;
var stick_input=!keyboard_input && stick.amount>0;
var mouse_input=!keyboard_input && !stick_input && mouse_move_armed && mouse_check_button(mb_left) && mouse_distance>12;
var has_input=keyboard_input || stick_input || mouse_input;
var input_direction=keyboard_input ? point_direction(0,0,input_x,input_y) : (stick_input ? point_direction(0,0,stick.x,stick.y) : point_direction(x,y,mx,my));
var move_amount=mouse_input ? min(moveSpeed,max(0,mouse_distance-12)) : (stick_input ? moveSpeed*stick.amount : moveSpeed);
aim_angle=point_direction(x,y,mx,my);
if(has_input) facing_direction=input_direction;
image_angle=0; image_xscale=1;
var previous_motion=motion_state;
visual_land_timer=max(0,visual_land_timer-1);
movement_step(id,max(0,delta_time/1000000),has_input,input_direction,move_amount,keyboard_check_pressed(vk_space) || pad_pressed("jump"),keyboard_check_pressed(vk_control) || pad_pressed("dodge"));
if(previous_motion!=player_motion_state.grounded && previous_motion!=player_motion_state.sliding && motion_state==player_motion_state.grounded)visual_land_timer=6;
state=has_input ? player_state.running : player_state.idle;
weapon_auto_step();
if(attack_timer>0) facing_direction=attack_direction;
motion_protected=player_is_protected(id);
var visual_actor = player_actor(global.selected_character);

var visual_action = "idle";
var visual_direction_angle = facing_direction;
if (motion_state == player_motion_state.rising) {
    visual_action = "jump";
    visual_direction_angle = jump_direction;
} else if (motion_state == player_motion_state.falling) {
    visual_action = "fall";
    visual_direction_angle = jump_direction;
} else if (motion_state == player_motion_state.diving) {
    visual_action = "dive";
    visual_direction_angle = dive_direction;
} else if (motion_state == player_motion_state.sliding || dodge_timer>0) {
    visual_action = dodge_timer>0 ? "dodge" : "slide";
    visual_direction_angle = dodge_timer>0 ? dodge_direction : slide_direction;
} else if (hud_hit_flash>0) {
    visual_action="hurt";
} else if (visual_land_timer>0) {
    visual_action="landing";
} else if (attack_timer > 0) {
    visual_action = "attack";
    visual_direction_angle = attack_direction;

} else if (state == player_state.running) {
    visual_action = "walk";
}

// K77 (user 19.12.2026), only the classic Samurai and the new Arkanistin (the looks scripts/step_sync knows): the steps
// follow the ground really covered. Walk or run by the speed against the class's base speed (a short way to the cursor
// or a half-tilted stick walks), one phase for all directions and both gaits that starts on a contact pose; the cycle
// advances by distance (player_step_advance). Every other look keeps the old timing: walk 0.45 s, then run.
var step_d=has_input ? min(point_distance(pickup_prev_x,pickup_prev_y,x,y),moveSpeed*3) : 0;
var step_on=is_struct(step_sync_sheet(visual_prefix+visual_actor+"_walk_left"));
visual_move_time=has_input ? visual_move_time+max(0,delta_time/1000000) : 0;
if(!step_on){if(visual_action=="walk" && visual_move_time>.45)visual_action="run";}
else if(visual_action=="walk") {
    var step_r=step_d/max(.1,__base_moveSpeed);
    if(!visual_step_on){visual_step_on=true;visual_step_phase=0;visual_step_ratio=step_r;visual_step_run=step_r>.6;}
    visual_step_ratio=lerp(visual_step_ratio,step_r,.25);
    if(visual_step_run ? visual_step_ratio<.55 : visual_step_ratio>.65)visual_step_run=!visual_step_run;
    if(visual_step_run)visual_action="run";
} else visual_step_on=false;
// Follow the shortest turn through authored octants; hair and cloth retain their preceding pose briefly.
if(visual_action=="idle" || visual_action=="walk" || visual_action=="run") {
    var turn_blend=1-exp(-18*max(0,delta_time/1000000));
    visual_facing_angle-=angle_difference(visual_facing_angle,visual_direction_angle)*turn_blend;
    visual_direction_angle=visual_facing_angle;
} else visual_facing_angle=visual_direction_angle;

var visual_direction = player_visual_direction(visual_direction_angle);

// New looks (scripts/player_looks): the hero's spin and the Samurai's cuts 4-6 have a running variant, the Samurai's
// finale a charging loop in its held pose
var visual_moving=visual_alt && has_input,visual_charge=false;
visual_action_now=visual_action;input_moving=has_input; // for the Draw event (player_body_draw), which cannot see these locals
if(visual_alt && visual_actor=="samurai" && visual_action=="attack" && heavy_active(id)){var vt=heavy_hit_table(heavy.k);visual_charge=variable_struct_exists(vt,"charge") && heavy.clock>=heavy.starts[vt.hold] && heavy.clock<heavy.starts[vt.hold+1];}
var visual_name = visual_prefix + visual_actor + "_" + visual_action + "_" + visual_direction;
var visual_key = visual_name;
if (visual_action == "attack") visual_key += "_" + string(attack_stage) + "_" + string(attack_hit) + (visual_moving ? "_m" : "") + (visual_charge ? "_c" : "");

if (visual_animation_key != visual_key) {
    var visual_asset=player_visual_asset(visual_actor,visual_action,visual_direction,attack_stage,attack_hit,visual_alt,visual_moving,visual_charge);
    visual_sprite_index=visual_asset.sprite; visual_mirror=visual_asset.mirror; visual_size=visual_asset.size; visual_hit=visual_asset.hit;
    visual_alt_action=visual_asset.action; visual_alt_dir=visual_asset.dir;
    visual_animation_key = visual_key;
    visual_frame_index = 0;
    visual_step=step_sync_sheet(sprite_get_name(visual_sprite_index)); // undefined for every sheet but walk and run
}

if (sprite_exists(visual_sprite_index)) {
    sprite_index = visual_sprite_index;
    image_speed = 0;
    var visual_frame_count = sprite_get_number(visual_sprite_index);
    var visual_fps = 8;
    if (visual_action == "idle") visual_fps = 4;
    else if(visual_action=="run")visual_fps=11;
    else if (visual_action == "attack" || visual_action == "jump" || visual_action == "fall" || visual_action == "hurt") visual_fps = 10;
    else if (visual_action == "dive" || visual_action == "slide") visual_fps = 12;

    if (visual_action == "attack") {
        var attack_progress = 1 - clamp(attack_timer / max(1,attack_duration), 0, 1);
        if(visual_charge)visual_frame_index=(visual_frame_index+10/max(1,room_speed)) mod visual_frame_count; // the Samurai charges her blade: a loop
        else if(visual_hit>0)visual_frame_index=player_attack_frame(visual_frame_count,visual_hit); // own sheet of the hit: blow on contact
        else {
            visual_frame_index = clamp(floor(attack_progress * visual_frame_count), 0, visual_frame_count - 1);
            if(visual_actor=="ranger")visual_frame_index=clamp(floor(attack_progress*visual_frame_count*2),0,visual_frame_count-1);
        }
    } else if (visual_action=="dodge") {
        visual_frame_index=min(visual_frame_count-1,floor(dodge_elapsed/movement_config().dodge_duration*visual_frame_count));
    } else if (visual_action=="slide") {
        visual_frame_index=min(visual_frame_count-1,floor(slide_timer/movement_config().slide_duration*visual_frame_count));
    } else if (visual_action=="jump" || visual_action=="fall") {
        var jump_progress=jump_time/movement_config().jump_duration;
        var phase_progress=visual_action=="jump" ? jump_progress*2 : (jump_progress-0.5)*2;
        visual_frame_index=clamp(floor(phase_progress*visual_frame_count),0,visual_frame_count-1);
    } else if ((visual_action=="walk" || visual_action=="run") && is_struct(visual_step)) {
        visual_frame_index=player_step_advance(step_d,visual_frame_count);
    } else if (visual_action == "idle" || visual_action == "walk" || visual_action=="run") {
        visual_frame_index = (visual_frame_index + visual_fps / max(1, room_speed)) mod visual_frame_count;
    } else {
        visual_frame_index = min(visual_frame_count - 1, visual_frame_index + visual_fps / max(1, room_speed));
    }
} else {
    visual_animation_key = visual_key;
}
if(visual_actor=="arcanist")fox_step(); // her fox follows and takes part in the auto hits (scripts/arcanist_fox)
if(visual_alt && visual_actor=="hero")alt_flail_step(); // chain and ball of the hero's new look (scripts/alt_flail)

var camera_x = clamp(x - VIEW_W / 2 + global.gf_shake.x, 0, max(0, room_width - VIEW_W)); // K76: the one screen shake (scripts/game_feel)
var camera_y = clamp(y - VIEW_H / 2 + global.gf_shake.y, 0, max(0, room_height - VIEW_H));
camera_set_view_pos(camera, px_snap(camera_x), px_snap(camera_y)); // whole screen pixels of the drawing surface (K67)
if(w3_on())w3_camera_follow(id,camera); // 3D level: perspective camera; the logical view becomes the visible ground (scripts/world3d)
