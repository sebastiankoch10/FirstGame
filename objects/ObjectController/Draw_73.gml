// World layer: lit by the world light; its post effects run in fx_post_layer below and, for the 3D world, in w3_present. Dust, ash, smoke and ground marks are drawn
// before the light so they take it; self-luminous effects after it.
if(w3_on())w3_effects_begin(); // 3D level: effects lie on the ground and are never hidden by walls (scripts/world3d)
heavy_mask_take(); // what stands on the floor now hides the Samurai's waves drawn below (scripts/samurai_heavy)
fxp_draw(FXP_LIT);atmos_draw(FXP_LIT);
tech_fx_draw("f"); // far layer of the technique sheets: takes the world light (scripts/technique_fx)
rx_fx_draw("f"); // far layer of the reaction forms (scripts/reactions)
heavy_draw(false); // far layer of the Samurai's heavy hits: band, rim, impact (scripts/samurai_heavy)
if(w3_on())w3_pix_over(); // 3D level: near wisps of the mist over the figures, lit like them (scripts/w3_pixfx)
atmosphere_draw(); // 3D level: lights the pixel layer and hands its light map to the 3D world (scripts/world3d w3_lm_set)
atmos_draw(FXP_EMIT);
spell_v2_draw();pv3_draw();equipment_world_draw();element_clouds_draw();
class_effects_draw();chain_visual_draw(); // the stars of the Arkanistin in flight; the other class effects show their bands (scripts/hit_bands, heavy_draw)
tech_fx_draw("k");tech_fx_draw("n"); // core and near layer of the technique sheets, self-luminous
rx_fx_draw("k");rx_fx_draw("n"); // core and near layer of the reaction forms
heavy_draw(true); // core and near layer of the heavy hits and the element mantle, self-luminous
style_side_set(1);fx_attacks_draw();style_side_set(0); // the dragon's beam decoration takes the enemy colours (style_colors)
fxp_decals_glow();fxp_draw(FXP_EMIT);
if(w3_on())fx_post_layer(); // shock rings, heat shimmer, colour shift, chromatic offset of the pixel layer (scripts/render_fx, 17.12.2026)

// Readability layer: never blurred, tinted or distorted (Leitbild G5, G15). Damage numbers, hints and markers, then
// every enemy warning and danger, the next impact on top.
if(w3_on())w3_hero_behind(); // 3D level: the hero behind a wall shows as a silhouette (scripts/world3d)
feedback_draw();pickup_hint_draw();miniboss_marker_draw(); // no names of reactions since 06.12.2026 (user: they are seen in the effect)
style_side_set(1); // from here every enemy warning and attack takes the enemy colours (style_colors), back to own below
bv2_hazards_draw(1); // boss warnings (queued)
boss_hazards_draw();boss_direction_draw(); // the way to the boss gate: dwp_goal_arrow_draw in the HUD since K76

if(instance_exists(global.active_boss) && global.active_boss.v2_enabled)boss_encounter_draw(global.active_boss); // the body's own effects (mouth, gust, pact)
telegraph_flush(); // enemy warnings sorted by time to impact (scripts/hazard_fx)
bv2_hazards_draw(2); // attacks that hit now lie above every warning (Kampf & Begegnungen 8, rank 2 over rank 3)
foe_heavy_draw(); // heavy strikes of the enemies: rim, glint, band (scripts/foe_heavy)
tech_fx_draw("f",1);tech_fx_draw("k",1);tech_fx_draw("n",1); // enemy techniques with the boss attacks (scripts/technique_fx)
dult_arena_draw(); // the cauldron of the dragon's written fight (scripts/dragon_ultimate)
style_side_set(0);
fxp_draw(FXP_TOP); // sparks and embers inside opaque danger surfaces (beams): over the surface
bp_draw_all();bp_core_draw(); // the shots of the bullet hell over everything, then the hero's core (visual-qa 10.12.2026: own effects covered them)
if(w3_on())w3_layer_end(); // instances visible again, matrices back to 2D (scripts/world3d)
