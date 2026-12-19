/// Create Event von ObjectMonster
max_hp = 72 * global.monster_hp_multiplier;
hp = max_hp;
damage = 8 * global.monster_damage_multiplier;
speed = 0.2;
slow_time = 0;
slow_factor = 1;
burn_time = 0;
burn_dps = 0;
master_skeleton=level_actor_room(); // forest skeletons, also in the 3D level 2
nav_t=0;nav_dir=-1; // way round the walls of the 3D level (scripts/world3d w3_nav_dir); nav_dir<0: walks straight
monster_species = self.master_skeleton ? "master_skeleton" : "slime";
monster_hurt_timer = 0;
monster_visual_key = "";
monster_visual_sprite = player_artpack_sprite(self.master_skeleton ? "spr_master_skeleton_idle_down" : "spr_fg_slime_idle");
sprite_index = monster_visual_sprite;
separation_phase = irandom(3);sep_x=0;sep_y=0; // staggered separation (enemy_pursue)
elite=false; // elite_make sets it (scripts/survivor_balance)
skeleton_baked=false;forest_role="";art_px=0; // set later by master_skeleton_prefix and the forest roles; read every frame (art_px: a painted horde, level_horde_art)
hurt_flash_timer = 0;
damage_number = 0;
damage_number_timer = 0;
damage_number_y = -20;
monster_scale = 1.3;

base_move_speed = 1.05;

mask_index=combat_mask();
contact_radius=11;
shock_time=0; chase_vx=0; chase_vy=0;
speed=0;

particle_phase=irandom(7); separation_angle=irandom(359);
hit_stun=0;stun_lockout=0;knock_vx=0;knock_vy=0;
foe_heavy_on=false;fh_state=undefined;fh_cd=0; // heavy strike of elites, guards and guardians (scripts/foe_heavy)
dormant=false;guardian_kind="";guardian_of=noone;guardian_wake_t=-1;rest_hp=0;run_guard=false;cull_extra=0; // guard places: resting group and its guardian (scripts/guardians)
rx_el=-1;rx_until=0;elem_frozen_until=0;rx_pop=0;rx_pop_el=-1;frz_img=-1;rx_fx_n=0; // spell state, freeze and the moment a finisher uses it up (scripts/reactions, enemy_draw)
fm_lift=0;fm_lift_until=0; // height the Sturmfalke carries it at, and until when (scripts/form_beschwoerung; Draw)
// set later by their systems, read every frame as plain fields (perf 15.12.2026; before, variable_instance_exists in
// every Step and Draw): twin and brood of a boss (boss_framework_v2, boss_hazards_v2), dummy of the test room, hitstop
// (combat_feedback; -1 keeps the lockout test "<= -0.1" of a fresh enemy as it was)
boss_twin=false;boss_minion=false;boss_owner=noone;troom_dummy=false;hitstop_t=-1;twitch_t=0;hit_dir=0;hp_trail=0;trail_hold=0; // twitch along the blow, gold trail of the bar (K76)
motion_init=false;far_tick=irandom(1); // enemy_motion_offset picks its profile once; half rate far outside the view (enemy_step_k)
if(self.master_skeleton)master_skeleton_init();
