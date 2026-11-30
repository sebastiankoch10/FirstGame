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
    var minute=max(5,_seconds/60),tier=clamp(floor(minute/5)-1,0,5),hp=[1.35,1.9,2.5,3.4,4.5,5.8];
    var difficulty=variable_global_exists("boss_test") && global.boss_test.active ? global.boss_test.difficulty_multiplier : 1;
    return {minute:minute,tier:tier,hp:hp[tier]*global.base_monster_hp_multiplier*difficulty,damage:(1+minute*.06)*global.base_monster_damage_multiplier*difficulty,
        speed:1+tier*.07,projectiles:min(3,floor((minute-5)/10)),projectile_speed:1+tier*.08};
}
function boss_v2_catalog() {
    var dragon_keys=["beam","arc","stomp","meteor","slam","wind","void","vortex","volley"],dragon=[];
    for(var i=0;i<9;i++){var c=dragon_encounter_config(dragon_keys[i]);array_push(dragon,{id:i+1,key:dragon_keys[i],name:dragon_pattern_label(dragon_keys[i]),mechanic:dragon_keys[i],warning:c.warning,active:c.active,damage:c.damage,radius:c.radius,implemented:true});}
    var witches=[],swamp=[];for(var i=1;i<=9;i++){array_push(witches,bv2_attack_profile("twins",i));array_push(swamp,bv2_attack_profile("behemoth",i));}
    return [{id:"storm_warden",name:"Aschenfluegel",kind:"dragon",base_hp:9200,implemented:true,abilities:dragon,required_sprite:"spr_fg_dragonboss_idle"},
        {id:"twins",name:"Die Zwillingshexen",kind:"twins",base_hp:13000,implemented:true,abilities:witches,required_sprite:"spr_boss_astralfire_fly_down"},
        {id:"behemoth",name:"Sumpfbehemoth",kind:"behemoth",base_hp:9200,implemented:true,abilities:swamp,required_sprite:"spr_boss_mireheart_idle_down"}];
}
function boss_v2_definition(_id) {var defs=boss_v2_catalog();for(var i=0;i<array_length(defs);i++)if(defs[i].id==_id)return defs[i];return undefined;}
function boss_v2_available(_d) {
    if(!is_struct(_d) || !_d.implemented || array_length(_d.abilities)!=9 || !sprite_exists(asset_get_index(_d.required_sprite)))return false;
    for(var i=0;i<9;i++)if(!_d.abilities[i].implemented)return false;
    if(_d.kind=="twins" && !sprite_exists(asset_get_index("spr_boss_astralice_fly_down")))return false;
    if(_d.kind!="dragon"){
        var family=_d.kind=="twins" ? "twins" : "swamp";
        for(var i=0;i<9;i++)if(!sprite_exists(asset_get_index("spr_bv2_"+family+"_fx_"+string(i))) || !audio_exists(asset_get_index("sfx_fg_"+family+"_"+string(i+1))))return false;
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
    for(var i=0;i<array_length(defs);i++)if(boss_v2_available(defs[i])) {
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
    // not always abilities 1-3 or 1-6. Test mode, review scenarios (forced abilities) and the legacy suites keep 1..9.
    _b.v2_order=[1,2,3,4,5,6,7,8,9];
    if(!spell_legacy() && !(variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active))
        for(var oi=8;oi>0;oi--){var oj=boss_v2_random(oi+1),ot=_b.v2_order[oi];_b.v2_order[oi]=_b.v2_order[oj];_b.v2_order[oj]=ot;}
    _b.max_hp=d.base_hp*_b.v2_scaling.hp;_b.hp=_b.max_hp;_b.damage=0;_b.v2_clock=0;_b.v2_origin_x=_b.x;_b.v2_origin_y=_b.y;_b.v2_attack_log=[];
    if(d.kind!="dragon")bv2_encounter_init(_b);
}
function boss_v2_force_attack(_b,_ability) {
    if(!instance_exists(_b) || !_b.v2_enabled)return false;
    var defs=boss_v2_definition(_b.boss_id),idx=-1;
    for(var i=0;i<9;i++)if(defs.abilities[i].id==_ability || defs.abilities[i].key==_ability)idx=i+1;
    if(!boss_v2_has(_b,idx))return false;
    bv2_clear_owner(_b);_b.enc_zones=[];_b.dragon_magma=[];
    if(_b.dragon_enabled)dragon_attack_begin(_b,defs.abilities[idx-1].key);else bv2_encounter_attack_begin(_b,idx);
    return true;
}
function boss_v2_attack_allowed(_b,_key) {
    if(!variable_instance_exists(_b,"v2_enabled") || !_b.v2_enabled)return true;
    var d=boss_v2_definition(_b.boss_id);for(var i=0;i<9;i++)if(d.abilities[i].key==_key && boss_v2_has(_b,i+1))return true;return false;
}
/// Ability _index (1-9) is unlocked for this boss: it is among the first v2_unlocked entries of its order.
function boss_v2_has(_b,_index) {
    if(_index<1 || _index>9)return false;
    if(!variable_instance_exists(_b,"v2_order"))return _index<=_b.v2_unlocked;
    for(var i=0;i<min(9,_b.v2_unlocked);i++)if(_b.v2_order[i]==_index)return true;
    return false;
}
function boss_v2_dragon_rotation(_b) {
    var old=dragon_rotation(_b.boss_phase),out=[];for(var i=0;i<array_length(old);i++)if(boss_v2_attack_allowed(_b,old[i]))array_push(out,old[i]);
    var def=boss_v2_definition(_b.boss_id);for(var i=0;i<9;i++)if(boss_v2_has(_b,i+1) && !array_contains(out,def.abilities[i].key))array_push(out,def.abilities[i].key);
    return out;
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
function boss_v2_die(_b) {_b.v2_dying=true;_b.v2_state_age=0;_b.boss_state="dying";_b.damage=0;boss_reward_once(_b);}
function boss_v2_death_step(_b,_dt) {
    if(global.game_paused)return;_b.v2_state_age+=_dt;_b.v2_clock+=_dt;
    if(_b.v2_state_age>=1.5){if(instance_exists(_b.v2_child))with(_b.v2_child)instance_destroy();with(_b)instance_destroy();}
}
