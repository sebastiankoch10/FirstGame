/// Three lives per run (user order 01.12.2026 after the second own playtest: "man kann immer wieder rein, aber man hat
/// drei Leben; die Partikel bekommt man nach jedem Tod"). A lethal hit with a life left does not end the run: the
/// account is written at once (particles, experience, talent points), the pause opens on the talent tab and talents may
/// be spent there. When the pause closes, the figure stands up on the spot with full life and a short protection;
/// ordinary enemies close by are driven off without drops, flying shots and boss hazards end, and every boss starts its
/// fight again with full life from phase 1 (user: "der Boss behaelt sein Leben nicht"). The third death ends the run as
/// before. Not in review scenarios. First values, untested.
function run_lives_config() {static c={lives:3,guard:3,clear_radius:300};return c;}
function run_lives_active() {return !review_active();}
function run_lives_reset() {global.run_lives=run_lives_config().lives;global.life_pending=undefined;global.run_deaths=0;}
/// Lives lost in this run, the last one included once the run is over (death recap of the end card).
function run_deaths_total() {return (variable_global_exists("run_deaths") ? global.run_deaths : 0)+(global.game_over && !global.level_complete ? 1 : 0);}
function run_lives_left() {return variable_global_exists("run_lives") ? global.run_lives : run_lives_config().lives;}
function run_life_pending() {return variable_global_exists("life_pending") && is_struct(global.life_pending);}
/// Lethal hit (player_receive_damage): true when a life remained and the run goes on; the caller then skips the game over.
function run_life_lost(_pl) {
    if(!run_lives_active() || run_lives_left()<=1)return false;
    global.run_lives--;global.run_deaths=(variable_global_exists("run_deaths") ? global.run_deaths : 0)+1;
    var s=savegame_state();
    element_save();talent_account_sync();if(talent_persistent())talent_save();savegame_write();
    global.life_pending={lives:global.run_lives,xp:s.run_xp,points:max(0,savegame_level_of(s.xp)-s.run_level)};
    _pl.hp=1;_pl.hud_hp_trail=1;_pl.death_time=current_time;
    fg_sfx("life_lost");fx_shock(_pl.x,_pl.y-10,180,3,.35);
    global.game_paused=true;global.normal_pause_active=true;global._pause_index=0;global.pause_initialized=false;global.settings_active=false;
    pause_tab_set(PAUSE_TAB_TALENTS);
    return true;
}
/// First running step after the pause closed (ObjectController Step): the figure stands up again.
function run_life_resume_step() {
    if(!run_life_pending() || global.game_paused || global.game_over)return;
    global.life_pending=undefined;global.hurt_log=[]; // the death recap counts the hits of this life only
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,c=run_lives_config();
    apply_passives(pl);pl.hp=pl.max_hp;pl.hud_hp_trail=pl.hp;pl.guard_time=c.guard;
    with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && !(variable_instance_exists(id,"boss_minion") && boss_minion) && point_distance(x,y,pl.x,pl.y)<c.clear_radius)instance_destroy();
    global.hostile_bullets=[];bp_reset();global.bv2_hazards=[];dult_reset_all(); // the written fight of the dragon starts over
    with(ObjectBossMonster)if(hp>0) {
        hp=max_hp;boss_phase=1;
        if(variable_instance_exists(id,"v2_enabled") && v2_enabled){bv2_clear_owner(id);enc_zones=[];dragon_magma=[];v2_cycle=0;boss_encounter_state(id,"recovery",2);}
        if(variable_instance_exists(id,"hyd"))hydra_reset(id); // the hydra: planned hits and bodies end, three heads, the full arena (scripts/hydra_attacks)
    }
    fx_shock(pl.x,pl.y-10,c.clear_radius,4,.5);fx_heal_motes(pl,pl.max_hp*.5);fg_sfx("heal_cast");
    feedback_toast_add("Weiter! Noch "+string(run_lives_left())+(run_lives_left()==1 ? " Leben" : " Leben"),make_color_rgb(242,206,120));
}
/// Three small hearts above the life globe (hud_globe_draw, HUD px since K55): filled for every life left.
function run_lives_hud(_x,_y) {
    if(!run_lives_active())return;
    static m=[".XX.XX.","XooXooX","XoooooX",".XoooX.","..XoX..","...X..."];
    var n=run_lives_config().lives,left=run_lives_left();
    for(var i=0;i<n;i++){var on=i<left,hx=_x+i*9;
        for(var j=0;j<6;j++)for(var k=0;k<7;k++){var ch=string_char_at(m[j],k+1);if(ch==".")continue;
            draw_set_color(ch=="X" ? HUD_INK : (on ? (j==1 ? make_color_rgb(255,120,110) : make_color_rgb(214,58,64)) : make_color_rgb(60,56,70)));
            draw_rectangle(hx+k,_y+j,hx+k,_y+j,false);}}
    draw_set_color(c_white);
}
/// Line in the title row of the pause after a lost life.
function run_life_banner(_L) {
    if(!run_life_pending())return false;
    var p=global.life_pending;
    mv3_text(_L.fx+_L.fw/2,_L.fy+12,"LEBEN VERLOREN",make_color_rgb(255,140,120),1.45,fa_center);
    mv3_text(_L.fx+24,_L.fy+18,"Noch "+string(p.lives)+" von "+string(run_lives_config().lives)+" Leben - Talente verteilen, dann Weiter",mv3_col("ink_soft"),.8,fa_left);
    var cause=hurt_lethal_text(true);if(cause!="")mv3_text(_L.fx+24,_L.fy+31,"Toedlich: "+cause,make_color_rgb(255,170,150),.72,fa_left); // death recap (player_receive_damage)
    mv3_text(_L.fx+_L.fw-24,_L.fy+18,"Gutgeschrieben: +"+mv3_number(p.xp)+" Erfahrung, +"+string(p.points)+" Talentpunkte",mv3_col("gold_light"),.8,fa_right);
    return true;
}
