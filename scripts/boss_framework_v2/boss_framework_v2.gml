/// Central immutable-at-spawn encounter definitions, scaling and seeded schedule selection.
/// Abilities by encounter (user decision 28.11.): the first main boss of a level has abilities 1-3, the second 1-6,
/// the third 1-9. The encounter follows from the schedule (main bosses of minute 10 / 20 / 30, slots 1 / 3 / 5).
function boss_v2_ability_count(_seconds) {
    // Test mode and review scenarios may fix the unlock stage of the encounter (boss_test.unlock: 3, 6 or 9).
    if(variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active && variable_struct_exists(global.boss_test,"unlock") && global.boss_test.unlock>0)return global.boss_test.unlock;
    return boss_v2_schedule_count(_seconds);
}
/// Unlock stage by the schedule alone (what a run gives at that time).
function boss_v2_schedule_count(_seconds) {
    var second=1200,third=1800;
    if(variable_global_exists("boss_spawn_times") && is_array(global.boss_spawn_times) && array_length(global.boss_spawn_times)>=6){second=global.boss_spawn_times[3];third=global.boss_spawn_times[5];}
    return _seconds>=third ? 9 : (_seconds>=second ? 6 : 3);
}
function boss_v2_random(_limit) {
    if(!variable_global_exists("boss_rng"))global.boss_rng=712403;
    global.boss_rng=(global.boss_rng*16807) mod 2147483647;
    return floor(global.boss_rng/2147483647*max(1,_limit));
}
function boss_v2_scaling(_seconds) {
    // hit points by tier of five minutes; since 03.12.2026 (bot measurement K33: from minute 15 on the bosses fell in
    // 2-67 s, the player grows faster than the old curve) steeper from minute 15 (x1.4 at minute 15 to x2.5 at minute
    // 30 against the old curve)
    var minute=max(5,_seconds/60),tier=clamp(floor(minute/5)-1,0,5),hp=[1.35,1.9,3.6,6.5,10,14.5];
    var difficulty=variable_global_exists("boss_test") && global.boss_test.active ? global.boss_test.difficulty_multiplier : 1;
    return {minute:minute,tier:tier,hp:hp[tier]*global.base_monster_hp_multiplier*difficulty,damage:(1+minute*.06)*global.base_monster_damage_multiplier*difficulty,
        speed:1+tier*.07,projectiles:min(3,floor((minute-5)/10)),projectile_speed:1+tier*.08};
}
function boss_v2_catalog() {
    var dragon_keys=["beam","arc","stomp","meteor","slam","wind","void","vortex","volley"],dragon=[];
    for(var i=0;i<9;i++){var c=dragon_encounter_config(dragon_keys[i]);array_push(dragon,{id:i+1,key:dragon_keys[i],name:dragon_pattern_label(dragon_keys[i]),mechanic:dragon_keys[i],warning:c.warning,active:c.active,damage:c.damage,radius:c.radius,implemented:true});}
    var witches=[],swamp=[];for(var i=1;i<=9;i++){array_push(witches,bv2_attack_profile("twins",i));array_push(swamp,bv2_attack_profile("behemoth",i));}
    var defs=[{id:"storm_warden",name:"Aschenfluegel",kind:"dragon",base_hp:9200,implemented:true,abilities:dragon,required_sprite:"spr_fg_dragonboss_idle"},
        {id:"twins",name:"Die Zwillingshexen",kind:"twins",base_hp:13000,implemented:true,abilities:witches,required_sprite:"spr_boss_astralfire_fly_down"},
        {id:"behemoth",name:"Sumpfbehemoth",kind:"behemoth",base_hp:9200,implemented:true,abilities:swamp,required_sprite:"spr_boss_mireheart_idle_down"},
        // the hydra (07.12.2026, Boss-Design E4, scripts/hydra_boss): end boss of the sunken temple only (world = w3 key),
        // never drawn at random (order_only); its eight attacks since part 2 (scripts/hydra_attacks)
        {id:"hydra",name:"Die Hydra",kind:"hydra",base_hp:9200,implemented:true,abilities:hydra_abilities(),required_sprite:"spr_hydra_body_idle",order_only:true,world:"schrein"}];
    var roster=court_roster();
    for(var n=0;n<array_length(roster);n++)array_push(defs,roster[n]);
    return defs;
}
function boss_v2_definition(_id) {var defs=boss_v2_catalog();for(var i=0;i<array_length(defs);i++)if(defs[i].id==_id)return defs[i];return undefined;}
function boss_v2_available(_d) {
    if(is_struct(_d) && _d.kind=="hydra")return _d.implemented && sprite_exists(asset_get_index(_d.required_sprite)); // the figure (part 1); its world decides boss_spawn
    if(!is_struct(_d) || !_d.implemented || array_length(_d.abilities)!=9 || !sprite_exists(asset_get_index(_d.required_sprite)))return false;
    for(var i=0;i<9;i++)if(!_d.abilities[i].implemented)return false;
    if(variable_struct_exists(_d,"court_level"))return court_assets_ready(_d);
    if(_d.kind=="twins" && !sprite_exists(asset_get_index("spr_boss_astralice_fly_down")))return false;
    if(_d.kind!="dragon"){
        var family=_d.kind=="twins" ? "twins" : "swamp";
        for(var i=0;i<9;i++)if(array_length(fg_cue_layers(family+"_"+string(i+1)))==0)return false; // recorded cues (K63, scripts/audio_manager)
        var actions=_d.kind=="twins" ? ["fly","fast","charge","cast","hurt","phase","death"] : ["idle","walk","spore_charge","spore","slam_charge","slam","hurt","phase","death"];
        var families=_d.kind=="twins" ? ["astralfire","astralice"] : ["mireheart"],dirs=["down","down_left","left","up_left","up","up_right","right","down_right"];
        for(var j=0;j<array_length(families);j++)for(var k=0;k<array_length(actions);k++)for(var d=0;d<8;d++)if(!sprite_exists(asset_get_index("spr_boss_"+families[j]+"_"+actions[k]+"_"+dirs[d])))return false;
    }
    return true;
}
function boss_v2_pick(_slot=-1) {
    // A level with boss_order (forest since 28.11.: behemoth, twins, dragon as the final boss in the ruin) has fixed main
    // bosses per schedule slot. Otherwise a random main boss; a level may weight its thematic boss without excluding others.
    var fixed=variable_struct_exists(level_def(),"boss_order") ? level_def().boss_order : undefined;
    if(is_array(fixed) && _slot>=0 && boss_slot_main(_slot)){var fid=fixed[clamp(_slot div 2,0,array_length(fixed)-1)],fd=boss_v2_definition(fid);if(is_struct(fd) && boss_v2_available(fd))return fid;}
    var defs=boss_v2_catalog(),pool=[],weights=level_def().boss_weights;
    for(var i=0;i<array_length(defs);i++)if(boss_v2_available(defs[i]) && !variable_struct_exists(defs[i],"order_only")) {
        var w=variable_struct_exists(weights,defs[i].id) ? max(1,variable_struct_get(weights,defs[i].id)) : 1;
        repeat(w)array_push(pool,defs[i].id);
    }
    return array_length(pool)>0 ? pool[boss_v2_random(array_length(pool))] : "";
}
function boss_v2_init(_b) {
    var d=boss_v2_definition(_b.boss_id);_b.v2_enabled=is_struct(d);_b.v2_child=noone;_b.v2_forced_ability=-1;_b.v2_dying=false;
    if(!_b.v2_enabled)return;
    _b.v2_kind=d.kind;_b.v2_spawn_seconds=global.round_seconds;_b.v2_unlocked=boss_v2_ability_count(global.round_seconds);_b.v2_scaling=boss_v2_scaling(global.round_seconds);
    // Which abilities the count unlocks: the first v2_unlocked entries of v2_order. Transitional rule (user 30.11.2026,
    // until the bosses are reworked): in a run every main boss draws them at random from its nine, so an encounter is
    // not always abilities 1-3 or 1-6. Test mode and review scenarios (forced abilities) keep 1..9.
    _b.v2_order=[1,2,3,4,5,6,7,8,9];
    if(!(variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active))
        for(var oi=8;oi>0;oi--){var oj=boss_v2_random(oi+1),ot=_b.v2_order[oi];_b.v2_order[oi]=_b.v2_order[oj];_b.v2_order[oj]=ot;}
    _b.max_hp=BOSS_HP_FACTOR*d.base_hp*_b.v2_scaling.hp;_b.hp=_b.max_hp;_b.damage=0;_b.v2_clock=0;_b.v2_origin_x=_b.x;_b.v2_origin_y=_b.y;_b.v2_attack_log=[];
    // state of the one encounter flow (boss_encounter_flow), the same for every kind
    _b.v2_state_age=0;_b.v2_attack_age=0;_b.v2_cycle=0;_b.v2_warning=1;_b.v2_active=0;_b.v2_move_speed=0;_b.v2_last_x=_b.x;_b.v2_last_y=_b.y;
    if(variable_struct_exists(d,"court_level"))court_init(_b,d);else if(d.kind=="hydra")hydra_init(_b);else if(d.kind!="dragon")bv2_encounter_init(_b);
}
function boss_v2_force_attack(_b,_ability) {
    if(!instance_exists(_b) || !_b.v2_enabled)return false;
    var defs=boss_v2_definition(_b.boss_id),idx=-1;
    for(var i=0;i<array_length(defs.abilities);i++)if(defs.abilities[i].id==_ability || defs.abilities[i].key==_ability)idx=i+1;
    if(!boss_v2_has(_b,idx))return false;
    if(variable_instance_exists(_b,"court"))_b.court.flights=[];
    bv2_clear_owner(_b);_b.enc_zones=[];_b.dragon_magma=[];
    boss_encounter_begin(_b,idx);
    return true;
}
function boss_v2_attack_allowed(_b,_key) {
    if(!variable_instance_exists(_b,"v2_enabled") || !_b.v2_enabled)return true;
    var d=boss_v2_definition(_b.boss_id);for(var i=0;i<array_length(d.abilities);i++)if(d.abilities[i].key==_key && boss_v2_has(_b,i+1))return true;return false;
}
/// Ability _index (1-9) is unlocked for this boss: it is among the first v2_unlocked entries of its order.
function boss_v2_has(_b,_index) {
    if(_index<1 || _index>9)return false;
    if(!variable_instance_exists(_b,"v2_order"))return _index<=_b.v2_unlocked;
    for(var i=0;i<min(9,_b.v2_unlocked);i++)if(_b.v2_order[i]==_index)return true;
    return false;
}
function boss_v2_note(_b,_index) {
    if(array_length(_b.v2_attack_log)>=64)array_delete(_b.v2_attack_log,0,1);
    array_push(_b.v2_attack_log,{ability:_index,phase:_b.boss_phase,time:global.round_seconds});
}
function boss_shared_target(_target) {
    if(instance_exists(_target) && variable_instance_exists(_target,"boss_twin") && _target.boss_twin && instance_exists(_target.boss_owner))return _target.boss_owner;
    return _target;
}
function boss_is_actor(_target) {return _target.object_index==ObjectBossMonster || (variable_instance_exists(_target,"boss_twin") && _target.boss_twin);}
function boss_twin_create(_b) {
    var e=instance_create_layer(_b.x+180,_b.y,"Instances",ObjectMonster);e.boss_twin=true;e.boss_owner=_b;e.master_skeleton=false;
    e.hp=_b.hp;e.max_hp=_b.max_hp;e.damage=0;e.body_radius=35;e.visual_height=135;e.contact_radius=25;e.mask_index=boss_body_mask(35,135);e.speed=0;e.image_speed=0;e.base_move_speed=0;
    _b.v2_child=e;return e;
}
function boss_twin_status(_b) {
    if(!instance_exists(_b.v2_child))return;
    var child=_b.v2_child;child.hp=_b.hp;child.max_hp=_b.max_hp;
    if(child.burn_time>0){if(_b.burn_time<=0 || child.burn_dps>=_b.burn_dps){_b.burn_dps=child.burn_dps;if(variable_instance_exists(child,"burn_spell_id"))_b.burn_spell_id=child.burn_spell_id;}_b.burn_time=max(_b.burn_time,child.burn_time);child.burn_time=0;}
    _b.slow_time=max(_b.slow_time,child.slow_time);if(child.slow_time>0)_b.slow_factor=min(_b.slow_factor,child.slow_factor);child.slow_time=0;
    _b.shock_time=max(_b.shock_time,child.shock_time);child.shock_time=0;
}
function bv2_clear_owner(_b) {
    if(!variable_global_exists("bv2_hazards"))return;
    for(var i=array_length(global.bv2_hazards)-1;i>=0;i--)if(global.bv2_hazards[i].owner==_b)array_delete(global.bv2_hazards,i,1);
}
function boss_v2_cleanup(_b) {
    bv2_clear_owner(_b);
    var keep_twin=instance_exists(_b) && variable_instance_exists(_b,"v2_dying") && _b.v2_dying;
    with(ObjectMonster)if((variable_instance_exists(id,"boss_twin") && boss_twin && boss_owner==_b && !keep_twin) || (variable_instance_exists(id,"boss_minion") && boss_minion && boss_owner==_b))instance_destroy();
}
/// Death of a main boss (the dragon's since 30.11.2026 too): chest and exactly one orb at the actual death, not when
/// the animation ends; the body plays its death, then goes.
function boss_v2_die(_b) {
    if(_b.v2_dying)return;
    _b.v2_dying=true;_b.v2_state_age=0;_b.boss_state="dying";_b.damage=0;dult_end(_b);
    if(_b.dragon_enabled){_b.dragon_dying=true;_b.dragon_magma=[];} // the model of parts plays its death
    if(variable_instance_exists(_b,"hyd"))hydra_reward_spot(_b); // chest and drops on the floor of the arena, not in the pool
    boss_reward_once(_b);
}
function boss_v2_death_step(_b,_dt) {
    if(global.game_paused)return;_b.v2_state_age+=_dt;_b.v2_clock+=_dt;
    if(_b.dragon_enabled)_b.dragon_clock+=_dt;
    if(_b.v2_state_age>=(_b.dragon_enabled ? dragon_config().death_time : (variable_instance_exists(_b,"hyd") ? hydra_config().death : 1.5))){if(instance_exists(_b.v2_child))with(_b.v2_child)instance_destroy();with(_b)instance_destroy();}
}

// ---------------- One encounter flow for every main boss (user 30.11.2026) ----------------
/// The dragon is a boss like the others: one flow runs intro, windup, active, recovery and phase change, navigation,
/// catch-up, the choice of the next attack and the death of every main boss. The kind adds only its own parts: the
/// dragon (scripts/dragon_encounter: aim, bite and tail sweep, sequences, waves; scripts/dragon_boss: model of parts),
/// twins and behemoth (scripts/boss_encounters_v2: formations, links, movement). Until 30.11. the dragon had a flow
/// of its own (dragon_encounter_step).
function boss_encounter_step(_b,_dt) {
    if(_b.hp<=0)boss_v2_die(_b);
    else if(instance_exists(ObjectPlayer))boss_encounter_flow(_b,_dt);
    if(_b.dragon_enabled){dragon_face_step(_b);dragon_parts_step(_b,_dt);} // the model of parts follows every state
    if(_b.v2_kind=="hydra")hydra_step(_b,_dt); // heads, necks and hit shapes in every state (scripts/hydra_boss)
}
function boss_encounter_state(_b,_state,_time) {_b.boss_state=_state;_b.boss_timer=_time;_b.v2_state_age=0;}
/// Pauses of the flow per kind (the values of the two former flows): settle after the intro or a phase change, length
/// of the phase change, rest after an attack (before the pressure and sequence rules).
function boss_encounter_timing(_b) {
    if(_b.v2_kind=="dragon")return {settle:.8,transition:1.2,rest:_b.boss_phase>=3 ? .85 : 1.0};
    return {settle:.65,transition:1.1,rest:max(.65,1.05/max(1,_b.v2_scaling.speed))};
}
function boss_encounter_flow(_b,_dt) {
    var dragon=_b.v2_kind=="dragon",custom=_b.v2_kind=="hydra" || variable_instance_exists(_b,"court"),was_teleport=_b.teleport_warning>0;
    _b.v2_clock+=_dt; // the one clock of this boss: drives every bv2 hazard of the encounter (warning, hit, expiry)
    _b.v2_state_age+=_dt;
    dult_step(_b,_dt); // combinations, cauldron, flight and enrage of the written fights (dragon, behemoth, twins; scripts/dragon_ultimate)
    if(variable_instance_exists(_b,"court"))court_step(_b,_dt);
    if(dragon)dragon_encounter_tick(_b,_dt);else if(!custom)bv2_encounter_tick(_b,_dt);
    if(!custom && boss_navigation_step(_b,_dt)){if(dragon)dragon_encounter_break(_b);else bv2_encounter_break(_b,was_teleport);return;}
    if(!custom && bc_catchup_step(_b,_b.v2_kind,_dt)){_b.v2_move_speed=0;return;}
    _b.boss_timer=max(0,_b.boss_timer-_dt);
    if(_b.boss_state=="windup" || _b.boss_state=="active")_b.v2_attack_age+=_dt;
    if(_b.boss_state=="windup") {
        if(dragon)dragon_encounter_windup(_b);
        if(_b.v2_attack_age>=_b.v2_warning) {
            var overflow=max(0,_b.v2_attack_age-_b.v2_warning);
            boss_encounter_state(_b,"active",max(0,_b.v2_active-overflow));_b.v2_state_age=overflow;
            if(dragon)dragon_encounter_release(_b);else if(!custom)bv2_encounter_release(_b);
        }
    } else if(_b.boss_timer<=0) {
        var tm=boss_encounter_timing(_b);
        if(_b.boss_state=="active"){if(dragon)dragon_encounter_finish(_b);boss_encounter_state(_b,"recovery",bc_seq_recovery(_b,bc_recovery(_b,tm.rest)));}
        else if(_b.boss_state=="intro" || _b.boss_state=="transition")boss_encounter_state(_b,"recovery",tm.settle);
        else {
            var phase=boss_encounter_phase(_b);
            // a new phase starts its order from the beginning (every kind since 30.11.2026; before only the dragon)
            if(phase!=_b.boss_phase){_b.boss_phase=phase;_b.v2_cycle=0;boss_encounter_state(_b,"transition",tm.transition);fg_sfx("boss_phase");}
            else boss_encounter_next(_b,_dt);
        }
    }
    if(dragon)dragon_encounter_move(_b,_dt);else if(!custom)bv2_encounter_move(_b,_dt);
    _b.v2_move_speed=point_distance(_b.x,_b.y,_b.v2_last_x,_b.v2_last_y)/max(.001,_dt);_b.depth=-_b.y;_b.v2_last_x=_b.x;_b.v2_last_y=_b.y;
}
/// Phase by remaining life: the behemoth turns at 70 / 40 / 10 %, the hydra at 70 / 35 % (three phases, Boss-Design E4),
/// the others at 75 / 50 / 25 %.
function boss_encounter_phase(_b) {
    var f=_b.hp/max(1,_b.max_hp);
    if(_b.v2_kind=="behemoth")return f<=.10 ? 4 : (f<=.40 ? 3 : (f<=.70 ? 2 : 1));
    if(_b.v2_kind=="hydra")return f<=.35 ? 3 : (f<=.70 ? 2 : 1);
    return f<=.25 ? 4 : (f<=.50 ? 3 : (f<=.75 ? 2 : 1));
}
/// Order of the main attacks in the current phase (abilities 1-9, authored per kind and phase), reduced to the unlocked
/// ones; unlocked abilities the order does not name are appended (the dragon's lists name only a few of them).
function boss_encounter_rotation(_b) {
    var seq;
    switch(_b.v2_kind) {
        case "dragon": // beam 1, arc 2, stomp 3, meteor 4, slam 5, wind 6, void 7, vortex 8, volley 9
            switch(_b.boss_phase){case 1:seq=[1,2,3,1];break;case 2:seq=[4,7,5,6,2];break;case 3:seq=[8,9,4,3,1];break;default:seq=[7,1,4,5,3,9,8,6];break;}
            break;
        case "twins":
            switch(_b.boss_phase){case 1:seq=[1,2,3,4,1,5,6,7,8,9];break;case 2:seq=[3,1,4,2,6,5,7,8,9];break;case 3:seq=[4,3,5,6,2,8,7,9,1];break;default:seq=[1,4,3,6,8,5,7,9,2];break;}
            break;
        default:
            switch(_b.boss_phase){case 1:seq=[1,2,3,1,4,5,6,7,8,9];break;case 2:seq=[2,3,1,6,4,5,7,8,9];break;case 3:seq=[3,2,5,4,6,7,8,9,1];break;default:seq=[2,3,6,4,7,8,9,5,1];break;}
            break;
    }
    var out=[];for(var i=0;i<array_length(seq);i++)if(boss_v2_has(_b,seq[i]))array_push(out,seq[i]);
    for(var i=1;i<=9;i++)if(boss_v2_has(_b,i) && !array_contains(out,i))array_push(out,i);
    return out;
}
/// Index (1-9) of the ability with this key, -1 when the boss has none.
function boss_v2_key_index(_b,_key) {var d=boss_v2_definition(_b.boss_id);for(var i=0;i<array_length(d.abilities);i++)if(d.abilities[i].key==_key)return i+1;return -1;}
/// Start main attack _index (1-9).
function boss_encounter_begin(_b,_index) {
    if(_index<1 || _index>9)return;
    if(variable_instance_exists(_b,"court")){court_begin(_b,_index);return;}
    if(_b.v2_kind=="dragon")dragon_encounter_begin(_b,boss_v2_definition(_b.boss_id).abilities[_index-1].key);else if(_b.v2_kind=="hydra")hydra_attack_begin(_b,_index);else bv2_encounter_attack_begin(_b,_index);
}
function boss_encounter_begin_key(_b,_key) {boss_encounter_begin(_b,boss_v2_key_index(_b,_key));}
/// The next attack: a forced one (test mode, review), a learnable sequence (boss_choreo; so far only the dragon has
/// sequences), the dragon's bite or tail sweep while the player stays close, otherwise the next one of the phase order.
function boss_encounter_next(_b,_dt) {
    if(variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active && global.boss_test.ability!=-1 && boss_v2_force_attack(_b,global.boss_test.ability))return;
    var dragon=_b.v2_kind=="dragon";
    if(dult_next(_b))return; // written fights: the end boss dragon, the behemoth and the twins (scripts/dragon_ultimate)
    if(variable_instance_exists(_b,"court")){boss_encounter_begin(_b,_b.v2_order[_b.v2_cycle mod _b.v2_unlocked]);_b.v2_cycle++;return;}
    if(bc_seq_decide(_b,_b.v2_kind,boss_encounter_begin_key,_dt))return;
    if(!(dragon && dragon_melee_try(_b))) {
        var rotation=boss_encounter_rotation(_b);
        if(array_length(rotation)>0) {
            var idx=rotation[_b.v2_cycle mod array_length(rotation)];
            if(dragon)idx=boss_v2_key_index(_b,bc_dragon_far_pick(_b,boss_v2_definition(_b.boss_id).abilities[idx-1].key)); // reaching attacks while the player keeps away
            boss_encounter_begin(_b,idx);
        }
        _b.v2_cycle++;
    }
    bc_seq_regular(_b);
}
/// What belongs to the body of the running encounter and is no hazard (bv2_hazards_draw draws every hazard): the pact
/// line of the twins, the glow of the hydra. The dragon draws all of it as 3D bodies (scripts/dragon3d).
function boss_encounter_draw(_b) {if(_b.v2_kind=="dragon")return;if(variable_instance_exists(_b,"court"))court_draw_anchors(_b);else if(_b.v2_kind=="hydra")hydra_glow_draw(_b);else bv2_encounter_draw(_b);}
