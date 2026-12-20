effects_draw();
if(object_index==ObjectPlayer){pv3_aura_draw(id,true);fm_back_draw(id);} // far half of the shells and passive forms behind the figure (scripts/passives_v3, scripts/forms)
if(level_actor_room())fx_char_shadow(x-4,y+3,17-jump_height*.12,6-jump_height*.04,jump_height>0 ? .2 : .4); // soft, leans away from strong light
player_hit_outline_draw(id);
// Draw-Event von ObjectPlayer oder ObjectMonster

if (!variable_instance_exists(id, "jump_height")) jump_height = 0;
var motion_direction = 0;
var trail_length = 0;

if (motion_state == player_motion_state.diving) {
    motion_direction = dive_direction;
    trail_length = 18;
} else if (motion_state == player_motion_state.sliding || dodge_timer>0) {
    motion_direction = dodge_timer>0 ? dodge_direction : slide_direction;
    trail_length = dodge_timer>0 ? 0 : 28; // the dodge roll has its own dash look (fx_dash_draw)
}
var painted=visual_size<1; // a painted look (scripts/player_looks): filtered, its afterimages with the figure
fx_dash_draw(id,painted ? 1 : 0);

if (trail_length > 0) {
    draw_set_alpha(0.45);
    draw_set_color(c_silver);
    draw_line(
        x - lengthdir_x(trail_length, motion_direction),
        y - lengthdir_y(trail_length, motion_direction),
        x,
        y
    );
    draw_set_alpha(1);
    draw_set_color(c_white);
}

if (jump_height > 0 && !level_actor_room()) {
    draw_set_alpha(clamp(0.35 - jump_height / 700, 0.08, 0.35));
    draw_set_color(c_black);
    draw_ellipse(x - 18, y - 5, x + 18, y + 7, false);
    draw_set_alpha(1);
}
// The figure carries its weapon in the drawing; equipment is not drawn on it (Visuelles Leitbild 5.5a). The painted
// looks (scripts/player_looks) are filtered, the pixel looks are not (Visuelles Leitbild 4.5).
var fox_front=visual_actor=="arcanist" && fox_in_front();
if(visual_actor=="arcanist" && !fox_front)fox_draw(); // her fox behind her (scripts/arcanist_fox)
if(painted){paint_begin();player_decoy_draw(id);w3_up(x,y);fx_dash_draw(id,2);if(visual_actor=="hero")alt_flail_draw(false);}
player_body_draw();
if(painted){if(visual_actor=="hero")alt_flail_draw(true);paint_end();}
if(fox_front)fox_draw(); // the fox in front of her

player_health_draw();
