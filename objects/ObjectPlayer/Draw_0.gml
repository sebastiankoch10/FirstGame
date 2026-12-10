effects_draw();
if(object_index==ObjectPlayer){pv3_aura_draw(id,true);fm_back_draw(id);} // far half of the shells and passive forms behind the figure (scripts/passives_v3, scripts/forms)
if(level_actor_room())fx_char_shadow(x-4,y+3,17-jump_height*.12,6-jump_height*.04,jump_height>0 ? .2 : .4); // soft, leans away from strong light
player_hit_outline_draw(id);
// Draw-Event von ObjectPlayer oder ObjectMonster

if (!variable_instance_exists(id, "jump_height")) jump_height = 0;
var use_artpack_sprite = sprite_exists(visual_sprite_index);
var draw_xscale = player_scale * visual_mirror * visual_size;
var draw_yscale = player_scale * visual_size;
// Idle breath is a small render transform, not additional authored sprite frames.
if((visual_actor=="arcanist" || visual_actor=="ranger") && state==player_state.idle && attack_timer<=0 && motion_state==player_motion_state.grounded && hp>0)draw_yscale*=1+sin(current_time/420)*.008;
var motion_direction = 0;
var trail_length = 0;

if (motion_state == player_motion_state.diving) {
    motion_direction = dive_direction;
    trail_length = 18;
} else if (motion_state == player_motion_state.sliding || dodge_timer>0) {
    motion_direction = dodge_timer>0 ? dodge_direction : slide_direction;
    trail_length = dodge_timer>0 ? 0 : 28; // the dodge roll has its own dash look (fx_dash_draw)
}
fx_dash_draw(id);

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
var player_draw_sprite = use_artpack_sprite ? visual_sprite_index : sprite_index;
var player_draw_frame = use_artpack_sprite ? visual_frame_index : image_index;
if(hp<=0) {
 var death=player_visual_asset(visual_actor,"death",player_visual_direction(facing_direction));
 player_draw_sprite=death.sprite;
 player_draw_frame=min(sprite_get_number(player_draw_sprite)-1,floor((current_time-death_time)/120));
 draw_xscale=player_scale*death.mirror;draw_yscale=player_scale;
}
if (!sprite_exists(player_draw_sprite)) {
    show_error("ObjectPlayer has no valid ArtPack draw sprite", true);
    exit;
}
// The figure carries its weapon in the drawing; equipment is not drawn on it (Visuelles Leitbild 5.5a).
var fox_front=visual_actor=="arcanist" && fox_in_front();
if(visual_actor=="arcanist" && !fox_front)fox_draw(); // her fox behind her (scripts/arcanist_fox)
var life = player_motion_life();
// Graphics overhaul: rim light in the colour of the strongest light and a white hit flash (fx_character)
var fx_char_on = fx_char_begin(id, player_draw_sprite, draw_xscale);
// the Samurai phases through her dodge: the figure turns pale while the afterimages trail her (user order 29.11.2026: a quick phase step instead of a roll)
var phase_alpha = (visual_actor=="samurai" && dodge_timer>0 && hp>0) ? .68 : 1;
draw_sprite_ext(player_draw_sprite, player_draw_frame, x, y - jump_height, draw_xscale * life.sx, draw_yscale * life.sy, life.rot, c_white, phase_alpha);
fx_char_end(fx_char_on);
// red blink after a hit, 0.08 s steps (scripts/gameplay PLAYER_HURT_BLINK): the figure as a flat red silhouette at half
// strength over itself, so it gets lighter and redder instead of darker (visual-qa 09.12.2026). The ground line some
// poses carry in their art turns red with it (Bugs & Ideen: poses without the line are the fix, not a cut here)
if(self.hurt_blink>0 && (floor(self.hurt_blink*12.5) mod 2)==1){gpu_set_fog(true,make_color_rgb(255,72,66),0,0);draw_sprite_ext(player_draw_sprite,player_draw_frame,x,y-jump_height,draw_xscale*life.sx,draw_yscale*life.sy,life.rot,c_white,.55*phase_alpha);gpu_set_fog(false,c_black,0,0);}
if(fox_front)fox_draw(); // the fox in front of her
fx_draw = {spr: player_draw_sprite, frame: player_draw_frame, x: x, y: y - jump_height, xs: draw_xscale * life.sx, ys: draw_yscale * life.sy}; // afterimages of the dodge roll (fx_dash_step)

player_health_draw();
