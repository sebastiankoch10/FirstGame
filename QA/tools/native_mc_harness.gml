/// Isolated native fixed60Hz harness. All combat values and effects remain production.
function qa_arg(_key,_default) {
    var prefix="-qa_"+_key+"=";
    for(var i=1;i<=parameter_count();i++){var arg=parameter_string(i);if(string_pos(prefix,arg)==1)return string_delete(arg,1,string_length(prefix));}
    return _default;
}
function qa_menu_tick() {
    if(variable_global_exists("qa_started"))return;
    global.qa_started=true;global.qa_mode=qa_arg("mode","runs");global.qa_phase=qa_arg("phase","baseline");
    global.qa_runs=real(qa_arg("runs","1"));global.qa_seedstart=real(qa_arg("seed","710101"));global.qa_batch=real(qa_arg("batch","60"));global.qa_probe=real(qa_arg("probe","600"));
    global.qa_forced_persona=qa_arg("persona","cycle");global.qa_probe_class=qa_arg("class","Sword");global.qa_checkpoint_file=qa_arg("checkpoint","qa-native-checkpoints.jsonl");
    global.qa_run_index=0;global.qa_run_ready=false;global.qa_inside_tick=false;global.qa_capture_ready=false;global.qa_fixture_draws=0;
    global.qa_xaxis=0;global.qa_yaxis=0;global.qa_jump=false;global.qa_dodge=false;global.qa_mouse_x=0;global.qa_mouse_y=0;
    global.qa_tick_cap=real(qa_arg("cap","162000")); // 45 minutes: the final boss wakes at 30:00, the level ends after it
    global.qa_god=qa_arg("god","0")=="1";global.qa_career=undefined;if(global.qa_mode=="career")qa_career_init();
    // room_speed is a production gameplay unit (DoT, status counters, sprite
    // clocks). Keep the native room at60Hz; accelerate only by batching ticks.
    game_set_speed(60,gamespeed_fps);
    if(global.qa_mode!="fixture")draw_enable_drawevent(false);
    menu_mode="main";menu_activate(0);menu_activate(0);menu_activate(0);
}
function qa_key(_key) {
    if(_key==vk_left || _key==ord("A"))return global.qa_xaxis<0;
    if(_key==vk_right || _key==ord("D"))return global.qa_xaxis>0;
    if(_key==vk_up || _key==ord("W"))return global.qa_yaxis<0;
    if(_key==vk_down || _key==ord("S"))return global.qa_yaxis>0;
    return false;
}
function qa_key_pressed(_key) {return (_key==vk_space && global.qa_jump) || (_key==vk_control && global.qa_dodge);}
function qa_mouse(_key){return false;}
function qa_mouse_pressed(_key){return false;}
function qa_world_collision_cache() {
    // Production master_world_ground builds this same all-room physical list in
    // Draw. Headless tests must retain that nonvisual prerequisite explicitly.
    global.master_collision_props=[];
    with(ObjectMasterScenery)if(master_prop>=8 && master_prop<=10)array_push(global.master_collision_props,id);
    scenery_grid_build(); // same cell index as master_world_ground (identical results, faster queries)
    global.qa_scenery_count=instance_number(ObjectMasterScenery);
    if(instance_exists(ObjectMasterWorld))ObjectMasterWorld.master_cull_x=12345; // -100000 again = world progression changed the scenery
}
/// Production rebuilds the scenery list in master_world_ground (Draw) after the temple court or the closing forest
/// changed the scenery. Drawing is off in the simulation, so the same trigger is checked before every tick.
function qa_world_collision_refresh() {
    if(instance_number(ObjectMasterScenery)!=global.qa_scenery_count || (instance_exists(ObjectMasterWorld) && ObjectMasterWorld.master_cull_x==-100000))qa_world_collision_cache();
}
function qa_bot_observed(_entity,_reaction) {
    if(!variable_struct_exists(_entity,"qa_bot_first_seen"))_entity.qa_bot_first_seen=global.qa_ticks;
    return (global.qa_ticks-_entity.qa_bot_first_seen)/60>=_reaction;
}
function qa_mark_penalty(_g,_x,_y) {
    if(!telegraph_contains(_g,_x,_y))return 0;
    var dist=point_distance(_g.x,_g.y,_x,_y),inside=max(0,_g.radius-dist);
    if(_g.shape=="ring")inside=min(inside,max(0,dist-_g.inner));
    if(_g.shape=="sector"){
        var edge=max(0,_g.span*.5-abs(angle_difference(point_direction(_g.x,_g.y,_x,_y),_g.angle)));
        inside=min(inside,dist*sin(degtorad(min(90,edge))));
    }
    if(_g.shape=="line" || _g.shape=="rectangle"){
        var dx=_x-_g.x,dy=_y-_g.y,along=dx*lengthdir_x(1,_g.angle)+dy*lengthdir_y(1,_g.angle),across=dx*lengthdir_x(1,_g.angle+90)+dy*lengthdir_y(1,_g.angle+90);
        inside=min(max(0,_g.width*.5-abs(across)),max(0,min(along,_g.radius-along)));
    }
    return 160+inside*3;
}
function qa_bot_plan(_geometry,_remaining,_height,_policy) {
    if(!_policy.mobility)return;
    // Contact of normal enemies misses a player in the air (player_is_protected), so their strike is jumped;
    // boss areas have no hit heights since 28.11.: only the dodge roll protects there ("all", "high").
    var pl=ObjectPlayer,lead=_height=="ground" ? .20 : .075,kind=_height=="ground" ? "jump" : "dodge";
    if(pl.motion_state!=player_motion_state.grounded || pl.dodge_timer>0)return;
    var wait=max(0,_remaining-lead);
    if(pl.mobility_cooldown>wait || (kind=="dodge" && pl.dodge_cooldown>wait))return;
    var due=global.qa_ticks+round(wait*60);
    if(is_struct(global.qa_mobility_plan) && global.qa_mobility_plan.tick<=due)return;
    global.qa_mobility_plan={tick:due,expires:due+8,kind:kind,g:_geometry};
}
function qa_bot_apply_plan() {
    var plan=global.qa_mobility_plan;
    if(!is_struct(plan) || global.qa_ticks<plan.tick)return;
    global.qa_mobility_plan=undefined;
    var pl=ObjectPlayer;
    if(global.qa_ticks>plan.expires || (is_struct(plan.g) && !telegraph_contains(plan.g,pl.x,pl.y-10)))return;
    if(plan.kind=="jump" && pl.mobility_cooldown<=0 && pl.motion_state==player_motion_state.grounded)global.qa_jump=true;
    if(plan.kind=="dodge" && pl.mobility_cooldown<=0 && pl.dodge_cooldown<=0 && pl.motion_state==player_motion_state.grounded)global.qa_dodge=true;
}
function qa_reset(_class,_seed,_persona) {
    global.qa_inside_tick=true;
    with(ObjectChest)instance_destroy();with(ObjectMagnetOrb)instance_destroy();with(ObjectSkeletonRemains)instance_destroy();
    random_set_seed(_seed);global.selected_character=_class;global.selected_level=is_struct(global.qa_career) ? min(global.qa_career.level,level_count()-1) : 0;reset_round(); // a career plays the campaign levels
    var pl=ObjectPlayer;pl.x=2112;pl.y=1952;pl.pickup_prev_x=pl.x;pl.pickup_prev_y=pl.y;pl.menu_input_guard=0;pl.facing_direction=0;pl.visual_facing_angle=0;
    pl.speed=0;pl.hspeed=0;pl.vspeed=0;camera_set_view_pos(pl.camera,pl.x-VIEW_W*.5,pl.y-VIEW_H*.5);qa_world_collision_cache();
    with(ObjectSpawner){population_timer=0;runtime_cap=180;frame_ms=16.7;slow_seconds=0;recover_seconds=0;}
    global.qa_class=_class;global.qa_seed=_seed;global.qa_persona=_persona;global.qa_ticks=0;global.qa_choices=[];global.qa_bosses=[];global.qa_seen_boss=noone;
    global.qa_bot_rng=(_seed mod 1000000)+1;global.qa_bot_clock=0;global.qa_bot_direction=0;global.qa_xaxis=0;global.qa_yaxis=0;
    global.qa_jump=false;global.qa_dodge=false;global.qa_mouse_x=pl.x+100;global.qa_mouse_y=pl.y;global.qa_mobility_plan=undefined;global.qa_policy_version="visible-countdown-v3-zone";
    global.qa_run_wall=get_timer();global.qa_min_hp=pl.hp;global.qa_run_ready=true;global.qa_timecourse=[];global.qa_sample_index=0;
    global.qa_policy={reaction:_persona=="beginner" ? .65 : (_persona=="average" ? .30 : .12),avoid:_persona=="beginner" ? .65 : (_persona=="average" ? 1 : 1.2),mobility:_persona!="beginner",
        think:_persona=="beginner" ? .30 : (_persona=="average" ? .15 : .08)}; // steering interval; "reaction" stays the delay before something new is noticed
    global.qa_isolated_boss=false;global.qa_bench_freeze=false;qa_metrics_reset(_class,_seed,_persona);
    global.qa_zone={closing:-1,arrived:-1,outside:0};global.qa_death_cause="";global.qa_kill_mark=0;global.qa_kill_tick=0;
    qa_build_plan();qa_career_apply();if(global.qa_god)dev_cheats().god=true;
    global.qa_min_hp=pl.hp;global.qa_inside_tick=false;
}
/// Target build of the run: three active and three passive abilities of the pool, drawn from the bot's own RNG.
/// The bot prefers them in every offer, so the runs cover the combinations evenly instead of whatever comes first.
function qa_build_plan() {
    var act=[],pas=[],catalog=spell_catalog();
    for(var i=0;i<array_length(catalog);i++){var d=catalog[i];if(!d.implemented || !spell_in_pool(d) || !spell_passive_eligible(d))continue;if(d.type==SPELL_TYPE.ACTIVE)array_push(act,d.id);else array_push(pas,d.id);}
    var plan=[],lists=[act,pas],limits=[spell_slot_limit(true),spell_slot_limit(false)];
    for(var k=0;k<2;k++){var l=lists[k];for(var n=0;n<limits[k] && array_length(l)>0;n++){var j=floor(qa_bot_random()*array_length(l));array_push(plan,l[j]);array_delete(l,j,1);}}
    global.qa_build=plan;
}
/// Career = one save game: run after run with what the earlier runs left (talents, equipment), level after level.
/// Arguments: -qa_class, -qa_persona, -qa_keep=all|meta|none (talent points that survive a run: all earned ones,
/// only those of main bosses as in the game today, none), -qa_gear=1|0 (equipment survives), -qa_levels=N,
/// -qa_attempts=N (cap per level), -qa_hpmult / -qa_dmgmult = comma lists per level (enemy and boss factors),
/// -qa_xp=N (account experience at the start of the career, 1.12.2026: measures an advanced save game).
function qa_number_list(_text) {
    var parts=string_split(_text,","),out=[];for(var i=0;i<array_length(parts);i++)if(parts[i]!="")array_push(out,real(parts[i]));
    if(array_length(out)==0)array_push(out,1);return out;
}
function qa_career_init() {
    global.qa_career={class_name:qa_arg("class","Sword"),persona:qa_arg("persona","average"),keep:qa_arg("keep","all"),gear:qa_arg("gear","1")=="1",
        levels:real(qa_arg("levels","1")),max_attempts:real(qa_arg("attempts","12")),hp_mult:qa_number_list(qa_arg("hpmult","1")),dmg_mult:qa_number_list(qa_arg("dmgmult","1")),
        label:qa_arg("label",""),level:0,attempt:0,run:0,saved:undefined,start:undefined,finished:false,outcome:"",start_xp:real(qa_arg("xp","0"))};
}
function qa_gear_score() {
    var total=0,count=0,slots=equipment_slots();
    for(var i=0;i<array_length(slots);i++){var it=global.equipment[$ slots[i]];if(is_struct(it)){total+=equipment_score(it);count++;}}
    return {points:total,pieces:count};
}
function qa_career_apply() {
    var c=global.qa_career;if(!is_struct(c))return;
    var k=min(c.level,array_length(c.hp_mult)-1),k2=min(c.level,array_length(c.dmg_mult)-1);
    global.base_monster_hp_multiplier*=c.hp_mult[k];global.monster_hp_multiplier=global.base_monster_hp_multiplier;
    global.base_monster_damage_multiplier*=c.dmg_mult[k2];global.monster_damage_multiplier=global.base_monster_damage_multiplier;
    var sv=c.saved,pl=ObjectPlayer;
    if(is_struct(sv)) {
        // the account of the save game (30.11.2026): experience carries over, the points follow from the account level
        var acc=savegame_state();acc.xp=sv.xp;acc.run_level=savegame_level_of(acc.xp);
        global.talent_ranks=variable_clone(sv.ranks);global.talent_ranks_meta=variable_clone(sv.ranks);
        global.talent_points=0;global.talent_points_meta=0;global.talent_spent=sv.spent;global.talent_spent_meta=sv.spent;
        talent_account_sync();talent_rebuild_cache(); // the bot spends the free points at the start of the run (talent_bot_invest), standing for the title menu
        if(c.gear){global.equipment=variable_clone(sv.equipment);global.equipment_backpack=variable_clone(sv.backpack);equipment_rebuild_cache();}
    } else if(c.start_xp>0) { // first run of a career that starts with an advanced account
        var acc=savegame_state();acc.xp=c.start_xp;acc.run_level=savegame_level_of(acc.xp);
        global.talent_ranks={};global.talent_ranks_meta={};global.talent_points=0;global.talent_points_meta=0;global.talent_spent=0;global.talent_spent_meta=0;
        talent_account_sync();talent_rebuild_cache();
    }
    apply_passives(pl);pl.hp=pl.max_hp;
    var g=qa_gear_score();
    c.start={talent_spent:global.talent_spent,talent_points:global.talent_points,hits:weapon_hits_unlocked(),gear_points:g.points,gear_pieces:g.pieces,max_hp:pl.max_hp,
        hp_mult:c.hp_mult[k],dmg_mult:c.dmg_mult[k2]};
}
/// End of a run inside a career: keep what the rule keeps, then next attempt, next level or the end of the career.
function qa_career_after_run(_reason) {
    var c=global.qa_career,keep_all=c.keep=="all";
    // keep "none": nothing of the account carries over; every other value: the rule of the game (account experience)
    if(c.keep=="none")c.saved={xp:0,ranks:{},points:0,spent:0,equipment:variable_clone(global.equipment),backpack:variable_clone(global.equipment_backpack)};
    else c.saved={xp:savegame_state().xp,ranks:variable_clone(global.talent_ranks),points:global.talent_points,
        spent:global.talent_spent,equipment:variable_clone(global.equipment),backpack:variable_clone(global.equipment_backpack)};
    c.run++;
    if(_reason=="level_complete"){c.level++;c.attempt=0;if(c.level>=c.levels){c.finished=true;c.outcome="campaign_complete";}}
    else {c.attempt++;if(c.attempt>=c.max_attempts){c.finished=true;c.outcome="stuck_at_level_"+string(c.level+1);}}
}
/// Clearance between a shot's path and the player's body standing at (_px,_py): the body is the axis from the feet to
/// the head with PLAYER_BODY_R, as in player_body_hit. <= 0 means the shot would hit. A horizontal shot therefore
/// needs a much larger step up or down than a vertical one needs sideways, exactly as in the game.
function qa_body_clearance(_px,_py,_x0,_y0,_x1,_y1,_r) {
    var ay0=_py-PLAYER_BODY_FOOT,ay1=_py-PLAYER_BODY_TOP,rr=_r+PLAYER_BODY_R;
    if(_x0!=_x1 && (_x0-_px)*(_x1-_px)<=0){var yy=_y0+(_y1-_y0)*(_px-_x0)/(_x1-_x0);if(yy<=ay0 && yy>=ay1)return -rr;}
    return min(boss_point_segment_distance(_px,ay0,_x0,_y0,_x1,_y1),boss_point_segment_distance(_px,ay1,_x0,_y0,_x1,_y1),
        boss_point_segment_distance(_x0,_y0,_px,ay0,_px,ay1),boss_point_segment_distance(_x1,_y1,_px,ay0,_px,ay1))-rr;
}
function qa_bot_random() {global.qa_bot_rng=(global.qa_bot_rng*48271) mod 2147483647;return global.qa_bot_rng/2147483647;}
function qa_visible_point(_x,_y,_pad=0) {var r=combat_view_rect(-_pad);return point_in_rectangle(_x,_y,r.left,r.top,r.right,r.bottom);}
function qa_bot_step(_policy) {
    global.qa_jump=false;global.qa_dodge=false;global.qa_bot_clock-=1/60;
    if(variable_struct_exists(_policy,"noresponse") && _policy.noresponse){global.qa_xaxis=0;global.qa_yaxis=0;return;}
    qa_bot_apply_plan();
    if(global.qa_bot_clock>0)return;
    global.qa_bot_clock=variable_struct_exists(_policy,"think") ? _policy.think : _policy.reaction;
    var pl=ObjectPlayer,types=[ObjectMonster,ObjectBossMonster],enemies=[],nearest=noone,best=1000000;
    for(var t=0;t<2;t++)for(var i=0;i<instance_number(types[t]);i++){
        var e=instance_find(types[t],i);if(e.hp<=0 || !combat_target_visible(e))continue;
        array_push(enemies,e);var dist=combat_body_distance(e,pl.x,pl.y);
        if(dist<best){best=dist;nearest=e;}
    }
    var goal_x=pl.x+lengthdir_x(180,global.qa_bot_direction),goal_y=pl.y+lengthdir_y(180,global.qa_bot_direction);
    var coin=noone,coin_best=1000000;
    for(var i=0;i<instance_number(ObjectElementParticle);i++){var c=instance_find(ObjectElementParticle,i);if(!qa_visible_point(c.x,c.y))continue;var d=point_distance(pl.x,pl.y,c.x,c.y);if(d<coin_best){coin=c;coin_best=d;}}
    if(instance_exists(coin)){goal_x=coin.x;goal_y=coin.y;}
    // Visible rewards are goals just like a human-readable chest/orb marker.
    for(var t=0;t<2;t++){var obj=t==0 ? ObjectMagnetOrb : ObjectChest;for(var i=0;i<instance_number(obj);i++){var item=instance_find(obj,i);if(qa_visible_point(item.x,item.y) && point_distance(pl.x,pl.y,item.x,item.y)<350){goal_x=item.x;goal_y=item.y;}}}
    var is_melee=global.qa_class=="Sword" || global.qa_class=="Samurai",ideal=is_melee ? 74 : (global.qa_class=="Mage" ? 190 : 250);
    // While a boss lives the bot works on it: auto hits strike the nearest target, so the bot stays within weapon
    // range of the boss body (melee just outside its reach). Otherwise the nearest enemy is the anchor.
    var focus=nearest,want=ideal,boss_alive=instance_exists(global.active_boss) && global.active_boss.hp>0;
    if(boss_alive){focus=global.active_boss;want=is_melee ? 62 : min(ideal,pl.weapon.range*.75);}
    if(instance_exists(focus) && (boss_alive || !instance_exists(coin) || coin_best>160)) {
        var approach=point_direction(pl.x,pl.y,focus.x,focus.y),fd=combat_body_distance(focus,pl.x,pl.y);
        goal_x=pl.x+lengthdir_x(fd-want,approach);goal_y=pl.y+lengthdir_y(fd-want,approach);
        if(fd<want+28 && fd>want-35){goal_x=pl.x+lengthdir_x(130,approach+90);goal_y=pl.y+lengthdir_y(130,approach+90);}
    }
    // Dropped equipment is worth the detour, as for a player who sees it lie there.
    if(variable_global_exists("equipment_drops"))for(var i=0;i<array_length(global.equipment_drops);i++){var drop=global.equipment_drops[i];if(!drop.blocked && qa_visible_point(drop.x,drop.y) && point_distance(pl.x,pl.y,drop.x,drop.y)<260){goal_x=drop.x;goal_y=drop.y;}}
    // Closing forest (from minute 25): the way to the temple gate comes first, the mist outside it costs life.
    // In the court the bot stays inside. It reads the same things the player sees: way, gate, court, thicket.
    var zs=dwp_state(),zone=zs.cols>0 && (zs.phase=="closing" || zs.phase=="arena" || zs.phase=="boss" || zs.phase=="cleared"),goal_gain=.8,in_court=false;
    if(zone) {
        in_court=dwp_in_court(pl.x,pl.y);
        if(global.qa_zone.closing<0)global.qa_zone.closing=global.round_seconds;
        if(in_court && global.qa_zone.arrived<0)global.qa_zone.arrived=global.round_seconds;
        if(!in_court) {
            var far=point_distance(pl.x,pl.y,zs.out_x,zs.out_y)>70 && dwp_way_progress(pl.x,pl.y)<zs.path_len-40;
            goal_x=far ? zs.out_x : zs.cx;goal_y=far ? zs.out_y : zs.cy;goal_gain=3;global.qa_zone.outside+=_policy.reaction;
        }
    }
    var best_score=-1000000,best_angle=global.qa_bot_direction,danger_here=0;
    // Escape from a round mark the bot stands in (03.12.2026): every step would leave a small circle, but the goal and the
    // crowd pulled the bot back and forth inside it at every new decision, so it stayed there (ranged bots died to the
    // lightning of the minute-5 miniboss in nearly every run). A player picks a way out and keeps it: every direction
    // that leaves the mark gets a bonus (the crowd still chooses among them), staying in costs, and the heading the bot
    // already runs keeps a bonus until it is out. Visible marks only, after the bot's reaction time.
    var esc_g=undefined,esc_u=0;
    for(var i=0;i<array_length(global.bv2_hazards);i++) {
        var h=global.bv2_hazards[i],g=h.g;
        if(g.shape!="circle" || !qa_visible_point(g.x,g.y,g.radius) || !qa_bot_observed(h,_policy.reaction) || h.age>=h.warning)continue;
        if(!telegraph_contains(g,pl.x,pl.y-10))continue;
        var u=clamp(1-(h.warning-h.age-.2)/1,.35,1);
        if(u>esc_u){esc_u=u;esc_g=g;}
    }
    // Decisions use positions/velocity and presently visible marks only. No boss
    // hidden target, future rotation, cooldown, RNG or unreleased projectile reads.
    for(var candidate=0;candidate<8;candidate++) {
        var angle=candidate*45,reach=pl.moveSpeed*60*.3+8;
        var px=pl.x+lengthdir_x(reach,angle),py=pl.y+lengthdir_y(reach,angle);
        var candidate_score=(point_distance(pl.x,pl.y,goal_x,goal_y)-point_distance(px,py,goal_x,goal_y))*goal_gain;
        if(!is_undefined(esc_g)){candidate_score+=(telegraph_contains(esc_g,px,py-10) ? -300 : 500)*esc_u*_policy.avoid;if(abs(angle_difference(angle,global.qa_bot_direction))<1)candidate_score+=350*esc_u;} // out of the mark, and keep the way out
        if(zone){if(dwp_point_blocked(px,py,8))candidate_score-=600;if(in_court && !dwp_in_court(px,py))candidate_score-=500;}
        if(px<35 || py<35 || px>room_width-35 || py>room_height-35)candidate_score-=800;
        for(var segment=1;segment<=4;segment++)if(scenery_point_blocked(lerp(pl.x,px,segment/4),lerp(pl.y,py,segment/4)-6,12)){candidate_score-=600;break;}
        for(var i=0;i<array_length(enemies);i++){
            var e=enemies[i],dist=combat_body_distance(e,px,py),now=combat_body_distance(e,pl.x,pl.y);
            var is_boss=e.object_index==ObjectBossMonster,safe=is_boss ? 90 : (is_melee ? 56 : 105);
            // chasers close in while the bot moves: judge the gap they leave after the step, not the gap now
            if(!is_boss && variable_instance_exists(e,"base_move_speed"))dist=max(0,dist-e.base_move_speed*60*.3*.7);
            var gap=max(0,safe-dist);
            candidate_score-=(gap*3+gap*gap*.08)*_policy.avoid;
            candidate_score-=max(0,170-dist)*.04*_policy.avoid; // crowds: do not get surrounded
            if(now<52 && e.damage>0 && variable_instance_exists(e,"skeleton_attacking") && e.skeleton_attacking && e.skeleton_attack_time<.30){
                danger_here=max(danger_here,1); // the strike pose is visible: jump over it (touch misses a player in the air)
                if(candidate==0)qa_bot_plan(undefined,max(0,.20-e.skeleton_attack_time),"ground",_policy);
            }
            if(variable_instance_exists(e,"forest_role") && e.forest_role=="snake" && e.forest_cast>=0 && !e.forest_fired && e.forest_cast>=_policy.reaction-.1) {
                var sd=forest_enemy_config().snake,reach_line=sd.shot*1.5,sx=e.x+lengthdir_x(14,e.forest_aim),sy=e.y-14+lengthdir_y(14,e.forest_aim);
                var clear_line=qa_body_clearance(px,py,sx,sy,sx+lengthdir_x(reach_line,e.forest_aim),sy+lengthdir_y(reach_line,e.forest_aim),sd.radius);
                candidate_score-=max(0,16-clear_line)*9*_policy.avoid;
            }
        }
        for(var i=0;i<array_length(global.hostile_bullets);i++) {
            var bullet=global.hostile_bullets[i];if(!qa_visible_point(bullet.x,bullet.y) || !qa_bot_observed(bullet,_policy.reaction))continue;
            var tx=bullet.x+bullet.vx*.6,ty=bullet.y+bullet.vy*.6; // the stretch the shot flies while the bot steps aside
            candidate_score-=max(0,14-qa_body_clearance(px,py,bullet.x,bullet.y,tx,ty,bullet.radius))*9*_policy.avoid;
            if(candidate==0 && qa_body_clearance(pl.x,pl.y,bullet.x,bullet.y,bullet.x+bullet.vx*.4,bullet.y+bullet.vy*.4,bullet.radius)<=2){
                danger_here=max(danger_here,2); // it will hit within 0.4 s unless the bot rolls
                var velocity_squared=bullet.vx*bullet.vx+bullet.vy*bullet.vy,arrival=velocity_squared>0 ? ((pl.x-bullet.x)*bullet.vx+(pl.y-34-bullet.y)*bullet.vy)/velocity_squared : 0;
                qa_bot_plan(undefined,clamp(arrival-.05,0,.4),"high",_policy);
            }
        }
        for(var i=0;i<array_length(global.bv2_hazards);i++) {
            var h=global.bv2_hazards[i],g=h.g;
            if(!qa_visible_point(g.x,g.y,g.radius) || !qa_bot_observed(h,_policy.reaction))continue;
            if(h.age>=h.warning+h.active)continue;
            // v3: a sweeping beam/breath is announced as its whole fan; bots avoid that fan like an attentive player.
            if(variable_struct_exists(h,"sweep_from")){var lo=min(h.sweep_from,h.sweep_to),hi=max(h.sweep_from,h.sweep_to);g=telegraph_make("sector",g.x,g.y,min(g.radius,1400),1,(lo+hi)*.5,(hi-lo)+(g.shape=="sector" ? g.span : 8));g.elapsed=0;}
            // v3: like a player reading "next wave strong, later wave faint", weight hazards by urgency.
            var urgency=clamp(1-(h.warning-h.age-.4)/1.2,.15,1);
            candidate_score-=qa_mark_penalty(g,px,py-10)*_policy.avoid*urgency*(1+2*urgency); // an area about to fire outweighs the crowd
            if(telegraph_contains(g,pl.x,pl.y-10)){danger_here=max(danger_here,2);if(candidate==0)qa_bot_plan(g,max(0,h.warning-h.age),"all",_policy);} // boss areas: only the dodge roll protects since 28.11. (no hit heights)
        }
        // Miniboss zones and every dragon attack are bv2 hazards since 27.11. (boss paths merged): the loop above sees them.
        // Ranged classes kite: keeping the heading makes areas and spit aimed at the old position miss.
        if(!is_melee){var turn=abs(angle_difference(angle,global.qa_bot_direction));candidate_score+=turn<1 ? 30 : (turn<46 ? 12 : 0);}
        // Stable per-run tie jitter is bot-owned and never consumes gameplay RNG.
        candidate_score+=qa_bot_random()*5;
        if(candidate_score>best_score){best_score=candidate_score;best_angle=angle;}
    }
    global.qa_bot_direction=best_angle;global.qa_xaxis=round(lengthdir_x(1,best_angle));global.qa_yaxis=round(lengthdir_y(1,best_angle));
    global.qa_mouse_x=instance_exists(nearest) ? nearest.x : pl.x+lengthdir_x(100,best_angle);
    global.qa_mouse_y=instance_exists(nearest) ? nearest.y : pl.y+lengthdir_y(100,best_angle);
    // Execute a countdown plan due on this tick; future plans remain timed
    // inputs, never early invulnerability. ALL/high attacks never trigger jump.
    qa_bot_apply_plan();
}
function qa_resolve_choice() {
    if(variable_global_exists("talent_points") && global.talent_points>0 && !global.game_over)talent_bot_invest(true); // bots spend talent points deterministically, class and general tree in turn
    // a lost life (three lives since 01.12.2026) pauses the game on the talent tab until the player goes on: the bot
    // spends its points (above) and goes on like a player (03.12.2026; before, the run froze there and ended "stalled")
    if(!global.game_over && run_life_pending() && global.game_paused){instance_activate_all();global.game_paused=false;global.normal_pause_active=false;global.pause_initialized=false;run_life_resume_step();}
    if(global.game_over || (!global.levelup_active && !global.chest_collected))return;
    var opts=global.spell_options,index=0,best=-1000000;
    for(var i=0;i<array_length(opts);i++) {
        var d=opts[i].id>=0 ? GetSpellData(opts[i].id) : undefined,candidate_score=qa_bot_random()*3;
        if(variable_struct_exists(opts[i],"type") && (opts[i].type=="fusion" || opts[i].type=="duo") && global.qa_persona!="beginner")candidate_score+=5; // a strong card: experienced bots take it
        if(is_struct(d) && global.qa_persona!="beginner") {
            candidate_score+=array_contains(global.qa_build,d.id) ? (spell_level(d.id)==0 ? 7.5 : 6) : 0; // the run's target build, free slots first
            candidate_score+=d.type==SPELL_TYPE.ACTIVE && array_length(global.active_spells)==0 ? 3 : 0; // an attack first
            candidate_score+=spell_level(d.id)>0 ? .75 : 0;
        }
        if(candidate_score>best){best=candidate_score;index=i;}
    }
    var offered=[];for(var i=0;i<array_length(opts);i++)array_push(offered,opts[i].id);
    // the bot takes a card the way the game does (ObjectController Step, 03.12.2026): a choice rank opens its two
    // changes (A or B by the bot's own random number), fusion and duo cards go through rx_take
    if(array_length(opts)>0) {
        var sel=opts[index],tag="";
        if(variable_struct_exists(sel,"variants") && is_array(sel.variants) && array_length(sel.variants)>0)sel=sel.variants[qa_bot_random()<.5 ? 0 : array_length(sel.variants)-1];
        if(variable_struct_exists(sel,"type") && (sel.type=="fusion" || sel.type=="duo")){rx_take(sel);tag=sel.type;}
        else if(sel.id>=0)learn_spell(sel.id);
        if(variable_struct_exists(sel,"variant")){spell_variant_set(sel.id,sel.rank,sel.variant);tag="rank"+string(sel.rank)+sel.variant;}
        if(sel.id>=0 || tag!="")array_push(global.qa_choices,{seconds:global.round_seconds,level:global.current_level,offered:offered,chosen:sel.id,pick:tag});
    }
    global.choice_open=false;global.choice_mouse_armed=false;global.chest_collected=false;global.levelup_active=false;global.game_paused=false;
    instance_activate_all();global.pause_initialized=false;global._ui_hover_index=-1;global.start_choice_pending=false;
    global.next_levelup_time=global.round_seconds+progression_config().min_gap;ObjectPlayer.mouse_move_armed=false;ObjectPlayer.menu_input_guard=1;apply_passives(ObjectPlayer);
}
function qa_world_tick() {
    global.qa_inside_tick=true;qa_world_collision_refresh();qa_resolve_choice();
    if(global.game_over){global.qa_inside_tick=false;return;}
    qa_bot_step(global.qa_policy);
    with(ObjectController)qa_controller_production_step();
    with(ObjectPlayer)event_perform(ev_step,0);
    if(!global.qa_isolated_boss)with(ObjectSpawner)event_perform(ev_step,0);
    with(ObjectMonster)event_perform(ev_step,0);
    with(ObjectBossMonster)event_perform(ev_step,0);
    with(ObjectFireball)event_perform(ev_step,0);with(ObjectIceball)event_perform(ev_step,0);with(ObjectLightningball)event_perform(ev_step,0);with(ObjectSwordHitbox)event_perform(ev_step,0);
    with(ObjectElementParticle)event_perform(ev_step,0);with(ObjectChest)event_perform(ev_step,0);with(ObjectMagnetOrb)event_perform(ev_step,0);with(ObjectSkeletonRemains)event_perform(ev_step,0);
    qa_dispatch_collisions();qa_world_collision_refresh();qa_resolve_choice();global.qa_ticks++;
    if(global.qa_ticks mod 1800==0)show_debug_message("QA_HB "+string(round(global.round_seconds))+" s, stufe "+string(global.current_level)+", gegner "+string(instance_number(ObjectMonster))+", boss "+string(instance_exists(global.active_boss))); // heartbeat every 30 s of game time: where a hanging run stopped
    if(global.run_kills!=global.qa_kill_mark){global.qa_kill_mark=global.run_kills;global.qa_kill_tick=global.qa_ticks;}global.qa_min_hp=min(global.qa_min_hp,ObjectPlayer.hp);
    qa_track_boss();qa_metrics_tick(1/60);qa_sample_stage();global.qa_inside_tick=false;
}
/// A run the bot cannot finish (stuck behind scenery, a boss it never reaches) ends as "stalled" and counts as failed.
function qa_stalled() {
    if(global.qa_mode!="career" && global.qa_mode!="runs")return false;
    if(global.qa_ticks-global.qa_kill_tick>240*60)return true;
    // an invulnerable bot (pace measurements) keeps going through a long boss fight; only a run without kills stalls
    var n=array_length(global.qa_bosses);
    return !global.qa_god && n>0 && global.qa_bosses[n-1].ended<0 && global.round_seconds-global.qa_bosses[n-1].started>420;
}
function qa_sample_stage() {
    var points=[60,120,180,300,600,900,1200,1500,1800,2100,2400]; // 120: pace of the quick first levels (01.12.2026)
    if(global.qa_isolated_boss || global.qa_sample_index>=array_length(points) || global.round_seconds+.00001<points[global.qa_sample_index])return;
    var count=0,hp_sum=0,attack_sum=0;
    with(ObjectMonster)if(hp>0 && !boss_is_actor(id)){count++;hp_sum+=hp;attack_sum+=damage;}
    var m=qa_metrics_export(),steps=0;
    for(var i=0;i<array_length(global.active_spells);i++)steps+=global.active_spells[i].level;
    for(var i=0;i<array_length(global.passive_spells);i++)steps+=global.passive_spells[i].level;
    array_push(global.qa_timecourse,{seconds:points[global.qa_sample_index],level:global.current_level,hp:ObjectPlayer.hp,max_hp:ObjectPlayer.max_hp,
        kills:global.run_kills,bosses:global.run_boss_kills,ability_steps:steps,active_count:array_length(global.active_spells),passive_count:array_length(global.passive_spells),
        damage_out:m.damage_out,damage_in:m.damage_in,sources:variable_clone(m.sources),enemy_count:count,mean_enemy_remaining_hp:hp_sum/max(1,count),mean_enemy_attack_damage:attack_sum/max(1,count)});
    global.qa_sample_index++;
}
function qa_dispatch_collisions() {
    // place_meeting/instance_place_list use the exact GameMaker sprite masks.
    // Skeleton's wider43px sword window is already dispatched by its real Step.
    with(ObjectPlayer){var types=[ObjectMonster,ObjectBossMonster];for(var t=0;t<2;t++)for(var i=0;i<instance_number(types[t]);i++){var e=instance_find(types[t],i);if(place_meeting(x,y,e))player_contact(id,e);}}
    with(ObjectElementParticle)if(place_meeting(x,y,ObjectPlayer))event_perform(ev_collision,ObjectPlayer);
    with(ObjectMagnetOrb)if(place_meeting(x,y,ObjectPlayer))magnet_collect(id,ObjectPlayer,true);
    // Projectile monster Collision files are unregistered legacy orphans. Actual
    // production projectile Steps perform their own swept hit tests above.
}
function qa_track_boss() {
    var b=instance_exists(global.active_boss) ? global.active_boss : noone;
    if(instance_exists(b) && b!=global.qa_seen_boss){global.qa_seen_boss=b;array_push(global.qa_bosses,{boss:b.boss_data.id,started:global.round_seconds,ended:-1,defeated:false,hp_start:b.max_hp,hp_remaining:b.hp});}
    if(array_length(global.qa_bosses)>0){var entry=global.qa_bosses[array_length(global.qa_bosses)-1];if(entry.ended<0){if(instance_exists(global.qa_seen_boss)){entry.hp_remaining=global.qa_seen_boss.hp;if(entry.hp_remaining<=0){entry.ended=global.round_seconds;entry.defeated=true;}}else {entry.ended=global.round_seconds;entry.defeated=true;}}}
}
function qa_state_hash() {
    var pl=ObjectPlayer,s={ticks:global.qa_ticks,x:pl.x,y:pl.y,hp:pl.hp,level:global.current_level,xp:global.xp_earned,coins:global.xp,kills:global.run_kills,bosses:global.run_boss_kills,
        motion:pl.motion_state,jump_time:pl.jump_time,dodge_timer:pl.dodge_timer,dodge_cooldown:pl.dodge_cooldown,mobility_cooldown:pl.mobility_cooldown,
        weapon_cooldown:pl.weapon_cooldown,class_pending:pl.class_pending,class_combo:pl.class_combo_index,sword_clock:pl.sword_combo_clock,bot_rng:global.qa_bot_rng,
        choice_rng:global.choice_rng,boss_rng:global.boss_rng,active:global.active_spells,passive:global.passive_spells,offers:global.qa_choices,
        class_effects:global.class_effects,spell_fields:global.spell_fields,hostile_bullets:global.hostile_bullets,bv2_hazards:global.bv2_hazards,enemies:[],coins_pos:[],shots:[]};
    var types=[ObjectMonster,ObjectBossMonster];for(var t=0;t<2;t++)for(var i=0;i<instance_number(types[t]);i++){var e=instance_find(types[t],i);array_push(s.enemies,{t:t,x:e.x,y:e.y,hp:e.hp,slow:e.slow_time,burn:e.burn_time});}
    for(var i=0;i<instance_number(ObjectElementParticle);i++){var c=instance_find(ObjectElementParticle,i);array_push(s.coins_pos,[c.x,c.y,c.magnetized]);}
    var kinds=[ObjectFireball,ObjectIceball,ObjectLightningball];for(var t=0;t<3;t++)for(var i=0;i<instance_number(kinds[t]);i++){var p=instance_find(kinds[t],i);array_push(s.shots,[t,p.x,p.y,p.lifetime]);}
    return md5_string_utf8(json_stringify(s));
}
function qa_export(_complete,_reason) {
    var row={run_id:global.qa_phase+"-"+global.qa_class+"-"+string(global.qa_seed)+"-"+global.qa_persona,seed:global.qa_seed,class_name:global.qa_class,persona:global.qa_persona,
        completed:_complete,end_reason:_reason,simulation_version:"native-fixed60-v3",policy_version:global.qa_policy_version,ticks:global.qa_ticks,seconds:global.round_seconds,level:global.current_level,kills:global.run_kills,bosses_defeated:global.run_boss_kills,
        hp:ObjectPlayer.hp,max_hp:ObjectPlayer.max_hp,min_hp:global.qa_min_hp,level_complete:global.level_complete,zone:global.qa_zone,zone_phase:dwp_state().phase,
        build_plan:global.qa_build,talent_spent:global.talent_spent,talent_points:global.talent_points,hits_unlocked:weapon_hits_unlocked(),gear:qa_gear_score(),
        career:is_struct(global.qa_career) ? {label:global.qa_career.label,keep:global.qa_career.keep,gear:global.qa_career.gear,level:global.qa_career.level,attempt:global.qa_career.attempt,run:global.qa_career.run,start:global.qa_career.start} : undefined,
        xp_earned:global.xp_earned,coins:global.xp,active:global.active_spells,passive:global.passive_spells,
        offers_choices:global.qa_choices,boss_encounters:global.qa_bosses,run_stats:global.run_spell_stats,progression_samples:global.progression_samples,timecourse:global.qa_timecourse,
        metrics:qa_metrics_export(),state_hash:qa_state_hash(),talent_ranks:variable_global_exists("talent_ranks") ? global.talent_ranks : {},talent_earned:variable_global_exists("talent_earned") ? global.talent_earned : 0,
        equipment_found:variable_global_exists("equipment_found") ? global.equipment_found : 0,equipment_stats:variable_global_exists("equipment_cache") ? global.equipment_cache : {},batch_size:global.qa_batch,
        lives_lost:variable_global_exists("run_deaths") ? global.run_deaths : 0,variants:variable_global_exists("spell_variant") ? global.spell_variant : {},reactions:variable_global_exists("rx") ? {duo:global.rx.duo,fused:global.rx.fused} : {},logical_hz:60,native_room_speed:room_speed,
        physical_scenery_count:array_length(global.master_collision_props),wall_seconds:(get_timer()-global.qa_run_wall)/1000000};
    show_debug_message("QA_MC_ROW "+json_stringify(row));
    var f=file_text_open_append(global.qa_checkpoint_file);file_text_write_string(f,json_stringify(row));file_text_writeln(f);file_text_close(f);
}
function qa_controller_tick() {
    if(!variable_global_exists("qa_started"))return;
    if(global.qa_mode=="boss"){qa_boss_suite_step();return;}
    if(global.qa_mode=="bench"){qa_bench_suite_step();return;}
    if(!global.qa_run_ready){var classes=["Sword","Mage","Ranger","Samurai"],personas=["beginner","average","experienced"],index=global.qa_run_index;
        if(global.qa_mode=="career")qa_reset(global.qa_career.class_name,global.qa_seedstart+index,global.qa_career.persona);
        else {var chosen_class=global.qa_mode=="validation" ? global.qa_probe_class : classes[index mod 4];
            qa_reset(chosen_class,global.qa_seedstart+(index div 4),global.qa_forced_persona=="cycle" ? personas[(index div 4) mod 3] : global.qa_forced_persona);}}
    if(global.qa_mode=="fixture"){qa_fixture_step();return;}
    for(var i=0;i<global.qa_batch;i++) {
        qa_world_tick();var stalled=qa_stalled(),complete=global.game_over || global.level_complete || stalled || global.qa_ticks>=global.qa_tick_cap;
        if(complete || (global.qa_mode=="validation" && global.qa_ticks>=global.qa_probe)) {
            // the end of the level shows its end screen through game_over as well: a completed level wins (03.12.2026)
            var reason=global.level_complete ? "level_complete" : (global.game_over ? "death" : (stalled ? "stalled" : (complete ? "tick_cap" : "validation_probe")));
            qa_export(complete,reason);
            global.qa_run_ready=false;global.qa_run_index++;
            if(global.qa_mode=="career") {
                qa_career_after_run(reason);
                if(global.qa_career.finished){show_debug_message("QA_MC_DONE "+json_stringify({runs:global.qa_run_index,mode:"career",outcome:global.qa_career.outcome,level:global.qa_career.level}));game_end();}
                return;
            }
            var limit=global.qa_mode=="validation" ? 1 : global.qa_runs*4;
            if(global.qa_run_index>=limit){show_debug_message("QA_MC_DONE "+json_stringify({runs:global.qa_run_index,mode:global.qa_mode}));game_end();}
            return;
        }
    }
}
function qa_fixture_step() {
    if(global.qa_ticks==0){
        global.qa_inside_tick=true;var pl=ObjectPlayer;
        var dot=instance_create_layer(pl.x+300,pl.y,"Instances",ObjectMonster);dot.hp=10000;dot.max_hp=dot.hp;dot.burn_dps=60;dot.burn_time=60;dot.burn_spell_id=101;
        repeat(60)with(dot)event_perform(ev_step,0);
        var dot_loss=10000-dot.hp;with(dot)instance_destroy();
        var status_boss=boss_spawn("mini_sentinel");status_boss.hp=10000;status_boss.max_hp=10000;status_boss.burn_time=60;status_boss.burn_dps=60;status_boss.burn_spell_id=101;status_boss.slow_time=60;status_boss.shock_time=60;
        global.qa_bench_freeze=true;repeat(60)boss_step(status_boss,1/60);global.qa_bench_freeze=false;
        var boss_dot_loss=10000-status_boss.hp,status_left=status_boss.slow_time+status_boss.shock_time+status_boss.burn_time;with(status_boss)instance_destroy();boss_system_reset();
        var e=population_spawn_enemy(pl.x+27,pl.y);e.hp=10000;e.max_hp=e.hp;e.skeleton_attacking=true;e.skeleton_attack_time=.20;
        var before=pl.hp;with(e)event_perform(ev_step,0);var contact=pl.hp<before;
        var coin=instance_create_layer(pl.x,pl.y-18,"Instances",ObjectElementParticle),xp=global.xp_earned;
        qa_dispatch_collisions();var mask_coin=global.xp_earned==xp+1;
        var scenery_pass=false;
        if(array_length(global.master_collision_props)>0){var prop=global.master_collision_props[0];scenery_pass=scenery_point_blocked(prop.x+(prop.master_prop==9 ? 70*prop.image_xscale : 0),prop.y-6*prop.image_yscale,0);}
        global.qa_fixture_report={contact_hp_loss:before-pl.hp,contact_pass:contact,coin_mask_pass:mask_coin,player_mask:[pl.bbox_left-pl.x,pl.bbox_top-pl.y,pl.bbox_right-pl.x,pl.bbox_bottom-pl.y],
            native_room_speed:room_speed,logical_hz:60,monster_dot_60dps_one_second:dot_loss,boss_dot_60dps_one_second:boss_dot_loss,status_frames_remaining:status_left,
            clock_pass:room_speed==60 && abs(dot_loss-60)<.001 && abs(boss_dot_loss-60)<.001 && abs(status_left)<.001,
            physical_scenery_count:array_length(global.master_collision_props),scenery_footprint_pass:scenery_pass};
        global.qa_inside_tick=false;
    }
    qa_world_tick();
    if(global.qa_ticks==60){global.qa_capture_ready=true;show_debug_message("QA_MC_FIXTURE "+json_stringify(global.qa_fixture_report));}
    if(global.qa_ticks>=64){qa_export(false,"rendered_collision_fixture");show_debug_message("QA_MC_DONE "+json_stringify({fixture:global.qa_fixture_report}));game_end();}
}
function qa_capture_draw() {
    if(!variable_global_exists("qa_capture_ready") || !global.qa_capture_ready)return;
    if(surface_exists(application_surface)){surface_save(application_surface,"qa-mc-capture-collision-fixture.png");global.qa_capture_ready=false;}
}
