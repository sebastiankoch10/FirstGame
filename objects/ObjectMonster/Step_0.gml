depth = -y;
if (global.game_paused || current_time<global.gf_freeze_until) exit; // K76: also during the short stop (scripts/game_feel)
if(self.boss_twin){if(!instance_exists(boss_owner)){instance_destroy();exit;}hp=boss_owner.hp;max_hp=boss_owner.max_hp;exit;}
if(self.boss_minion){bv2_minion_step(id,min(.05,max(0,delta_time/1000000)));exit;}

var player_distance = 1000000000;
var moving_to_player = false;
if(instance_exists(ObjectPlayer)) {
    player_distance=point_distance(x,y,ObjectPlayer.x,ObjectPlayer.y);
    moving_to_player=true;
}
var cr=global.enemy_cull,step_k=(x>cr.left && x<cr.right && y>cr.top && y<cr.bottom+cull_extra) ? 1 : enemy_step_k(); // in the drawing area every frame; outside it a plain walker rests one frame (0) and moves two the next (2): scripts/gameplay
if(self.dormant || guardian_near())guardian_hold();else if(step_k>0)enemy_pursue(step_k); // a resting guard group stands, a guardian stops before the hero (scripts/guardians)

if (burn_time > 0) {
    var burn_actual=min(max(0,hp),burn_dps / room_speed);hp-=burn_actual;
    if(variable_instance_exists(id,"burn_spell_id")) {run_stats_damage(burn_spell_id,burn_actual,false);if(!(variable_instance_exists(id,"burn_quiet") && burn_quiet))damage_number_add(id,burn_actual,burn_spell_id,true);run_stats_get(burn_spell_id).dot_damage+=burn_actual;} // burn_quiet: the weapon core's burn shows no tick numbers (crowds drowned in decimals, recording 28.11.)
    burn_time -= 1;
}
if (hurt_flash_timer > 0) hurt_flash_timer -= 1;
if (damage_number_timer > 0) {
    damage_number_timer -= 1;
    damage_number_y -= 0.5;
}

// training dummy of the test room: counts what it takes, never dies, never attacks (scripts/test_room)
if(self.troom_dummy){troom_dummy_step(min(.1,max(0,delta_time/1000000)));exit;}
// Monster stirbt, wenn HP <= 0
if (hp <= 0) {
    // Explicit self: the bare name resolves to the master_skeleton script asset (always truthy).
    var shard=instance_create_layer(x, y, "Instances", ObjectElementParticle); // elemental particle: experience and element
    var swallowed=variable_instance_exists(id,"fm_swallowed") && fm_swallowed; // the Abgrund took it: no burst, no body (scripts/form_flaeche)
    if(!swallowed){fx_enemy_death(id,shard.element);if(!self.boss_twin && !self.boss_minion && !(self.master_skeleton && (!self.elite || self.guardian_kind!="")))gf_corpse_add(id);} // the body tips over (K76; not the twin, the brood or a skeleton that leaves its own remains) and dissolves into the element of its particle (visual only)
    if(variable_instance_exists(id,"shatter_until") && shatter_until>=global.round_seconds)spell_shatter(id); // frozen by the nova: shards (choice rank 3)
    spell_event_kill(id); // souls, poison that jumps on, the risen elite (scripts/abilities_v3)
    if(self.elite){elite_on_death(id);gf_freeze(.06);gf_shake_add(.45);} // K76: the short stop and a shake when an elite falls
    if(self.master_skeleton && (!self.elite || self.guardian_kind!="") && !swallowed)master_skeleton_remains(id); // a guardian falls with its death strip
    if(self.guardian_kind!="")guardian_wake(id,false); // felled in one blow while resting: its escorts rise all the same
    else if(self.dormant && instance_exists(guardian_of))guardian_wake(guardian_of); // a resting escort felled in one blow wakes its group
    global.run_kills++;
    fg_sfx(self.elite ? "elite_kill" : "enemy_kill"); // K76: kill and elite kill sound apart
    run_pickup_drop(id); // potion, bomb, magnet; an elite always leaves something (scripts/run_pickups)
    instance_destroy();
    exit;
}

if(self.dormant){guardian_dormant_step(min(.05,max(0,delta_time/1000000)));exit;} // resting or rising (scripts/guardians)
if(self.foe_heavy_on && foe_heavy_step(id,min(.05,max(0,delta_time/1000000))))exit; // its heavy strike (scripts/foe_heavy)
if(self.elite && elite_step(id,min(.05,max(0,delta_time/1000000))))exit; // paused frames left above
if(self.master_skeleton){if(step_k>0)master_skeleton_step(min(.05,max(0,delta_time/1000000))*step_k);exit;}

var monster_action = "idle";
if (moving_to_player) monster_action = (player_distance <= 40) ? "attack" : "walk";
if (monster_hurt_timer > 0) {
    monster_hurt_timer -= 1;
    monster_action = "hurt";
}

if (instance_exists(ObjectPlayer)) image_xscale = (ObjectPlayer.x < x) ? -abs(image_xscale) : abs(image_xscale);

var monster_key = "spr_fg_" + monster_species + "_" + monster_action;
if (monster_visual_key != monster_key) {
    monster_visual_key = monster_key;
    monster_visual_sprite = player_artpack_sprite(monster_key);
    if (sprite_exists(monster_visual_sprite)) {
        sprite_index = monster_visual_sprite;
        image_index = 0;
        var monster_fps = monster_action == "idle" ? 4 : (monster_action == "walk" ? 8 : (monster_action == "attack" ? 9 : 8));
        image_speed = monster_fps / max(1, room_speed);
    }
}
if (sprite_exists(sprite_index) && (monster_action == "attack" || monster_action == "hurt")) {
    var monster_last_frame = sprite_get_number(sprite_index) - 1;
    if (image_index >= monster_last_frame) {
        image_index = monster_last_frame;
        image_speed = 0;
    }
}
