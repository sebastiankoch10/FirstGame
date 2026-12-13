if(rx_fx_n>0)rx_body_draw(id,"f"); // far layer of reaction forms on this body, behind it (scripts/reactions)
if(variable_instance_exists(id,"boss_twin") && boss_twin){if(instance_exists(boss_owner))bv2_actor_draw(boss_owner,true);exit;}
if(variable_instance_exists(id,"troom_dummy") && troom_dummy){troom_dummy_draw(id);exit;} // training dummy of the test room
var cr=global.enemy_cull;if(!(x>cr.left && x<cr.right && y>cr.top && y<cr.bottom+cull_extra))exit; // nothing to see outside the view (enemy_on_screen inline; order 02.12.2026, twice the horde)
if(variable_instance_exists(id,"boss_minion") && boss_minion){master_shadow_draw(x,y,15,5,.35);draw_sprite_ext(spr_bv2_brood,floor(minion_clock*8) mod 4,x,y,1,1,0,c_white,1);exit;}
// hitstop picture (combat_feedback): frozen for 2 frames, visual only. Lift, outline and trait picture only for elites
// (perf 02.12.2026: every script call counts three hundred times a frame).
var hs=(variable_instance_exists(id,"hitstop_t") && hitstop_t>0) ? enemy_hitstop_begin() : undefined;
var fhp=(self.foe_heavy_on && is_struct(fh_state)) ? foe_heavy_pose_begin() : undefined; // the body of its heavy strike (scripts/foe_heavy)
// a guardian of a map place (scripts/guardians): no body aura (made for the small bodies), its sign over the head
if(self.elite){var elite_ly=elite_lift(id)+((fm_lift>0 && global.round_seconds<fm_lift_until) ? fm_lift : 0),aura=self.guardian_kind=="";y-=elite_ly;if(aura)elite_aura_draw(id,true);elite_outline_draw(id,monster_scale);enemy_draw(monster_scale,false);if(aura)elite_aura_draw(id,false);y+=elite_ly;elite_traits_draw(id);if(!aura)guardian_sign_draw(id);}
else if(fm_lift>0 && global.round_seconds<fm_lift_until){y-=fm_lift;enemy_draw(monster_scale,false);y+=fm_lift;} // carried by the Sturmfalke (scripts/form_beschwoerung)
else enemy_draw(monster_scale,false);
if(is_struct(fhp))foe_heavy_pose_end(fhp);
if(is_struct(hs))enemy_hitstop_end(hs);
