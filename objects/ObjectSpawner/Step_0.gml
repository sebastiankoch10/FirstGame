if(current_time<global.gf_freeze_until)exit; // K76 short stop (scripts/game_feel)
population_step(id,max(0,delta_time/1000000));
