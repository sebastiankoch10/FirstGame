// Boss AI, phase and hazard time are advanced once by ObjectController.
depth=-y;
if(current_time<global.gf_freeze_until)exit; // K76 short stop (scripts/game_feel)

if(variable_instance_exists(id,"v2_enabled") && v2_enabled && v2_dying)boss_v2_death_step(id,max(0,delta_time/1000000));
