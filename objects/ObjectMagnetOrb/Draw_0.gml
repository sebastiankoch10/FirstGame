if(probe_on())probe_magnet_draw(id); // painted orb of the probe level (scripts/probe_level)
else draw_sprite_ext(spr_fg_magnet_orb,0,x,y-12+sin(current_time/220)*2,1.1,1.1,0,c_white,1);
