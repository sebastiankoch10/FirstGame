if(global.game_paused || particle_collected || burst_time>0) exit;
particle_collected=true;
if (variable_instance_exists(id, "xp_value")) {
    global.xp += xp_value;
} else {
    global.xp += 1;
}
global.xp_earned+=xp_value;
savegame_xp_add(xp_value); // experience of the account: one talent point per account level (scripts/savegame)
if(magnet_generation>0) {global.magnet_metrics.collected++;global.magnet_metrics.xp+=xp_value;}
fg_sfx("pickup");
element_collect(id); // permanent stock of the element (scripts/elements)
fx_pickup_burst(x,y,element_vfx(element));
instance_destroy();

