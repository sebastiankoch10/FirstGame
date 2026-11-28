if(global.game_paused || coin_collected || burst_time>0) exit;
coin_collected=true;
if (variable_instance_exists(id, "coin_value")) {
    global.coins += coin_value;
} else {
    global.coins += 1;
}
global.coin_xp_earned+=coin_value;
if(magnet_generation>0) {global.magnet_metrics.collected++;global.magnet_metrics.xp+=coin_value;}
fg_sfx("coin");
element_collect(id); // permanent stock of the element (scripts/elements)
fx_coin_pickup(x,y,element_vfx(element));
instance_destroy();

