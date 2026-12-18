/// Saved runs (K74, user 17.12.2026): a run that is left (back to the title, closing the window) is kept and goes on
/// from the title with "Spiel fortsetzen". Saved: class, level, time, player level and experience, abilities with
/// their ranks and choices, reactions and fusions, the elements of the run with their orbs, lives, bosses already met,
/// the map (seed and stage), its places, tasks and events, kills and the damage meter. Not saved: the horde, things
/// lying on the ground, a fight under way (a boss or an arena starts again), a choice of a chest. Equipment, talents
/// and the element account belong to the save game anyway (scripts/savegame).
/// One file per slot ("firstgame_slot<n>_run.json"), written every 20 s while the run goes on and when it is left;
/// a death, a victory, a restart and a new game remove it. Test builds keep it in memory (global.rr_mem), test
/// mode, test room and review scenarios never save a run.
function run_resume_file(_slot=-1) {return "firstgame_slot"+string(_slot<0 ? savegame_state().slot : _slot)+"_run.json";}
function run_resume_allowed() {
    return !dev_session_active() && level_actor_room() && variable_global_exists("round_active") && global.round_active && !global.game_over && instance_exists(ObjectPlayer)
        && global.round_seconds>=1; // a round that never began is no run (savegame_run_end)
}
function run_resume_mem() {if(!variable_global_exists("rr_mem") || !is_struct(global.rr_mem))global.rr_mem={};return global.rr_mem;}
/// The saved run of slot _slot as a struct, or undefined. Read once and kept (the title asks every frame); writing
/// and deleting forget the kept copy.
function run_resume_read(_slot=-1) {
    var sl=_slot<0 ? savegame_state().slot : _slot,txt="";
    if(variable_global_exists("rr_cache") && is_struct(global.rr_cache) && global.rr_cache.slot==sl)return global.rr_cache.S;
    global.rr_cache={slot:sl,S:undefined};
    if(savegame_persistent()) {
        var fn=run_resume_file(sl);if(!file_exists(fn))return undefined;
        var f=file_text_open_read(fn);if(f<0)return undefined;
        while(!file_text_eof(f)){txt+=file_text_read_string(f);file_text_readln(f);}
        file_text_close(f);
    } else {var M=run_resume_mem();if(!variable_struct_exists(M,string(sl)))return undefined;txt=M[$ string(sl)];}
    var S=undefined;try{S=json_parse(txt);}catch(_e){S=undefined;}
    if(!(is_struct(S) && variable_struct_exists(S,"v") && S.v==1))S=undefined;
    global.rr_cache.S=S;
    return S;
}
function run_resume_exists(_slot=-1) {return is_struct(run_resume_read(_slot));}
function run_resume_forget() {global.rr_cache=undefined;}
function run_resume_delete(_slot=-1) {
    var sl=_slot<0 ? savegame_state().slot : _slot;run_resume_forget();
    if(savegame_persistent()){var fn=run_resume_file(sl);if(file_exists(fn))file_delete(fn);}
    var M=run_resume_mem();if(variable_struct_exists(M,string(sl)))variable_struct_remove(M,string(sl));
}
/// "Arkanistin - Verlorener Wald - Minute 12" for the title.
function run_resume_info(_S) {
    if(!is_struct(_S))return "";
    var ci=0,cl=title_classes();for(var i=0;i<array_length(cl);i++)if(cl[i]==_S.cls)ci=i;
    return menu_labels("characters")[ci]+" - "+level_def(clamp(_S.lvl,0,level_count()-1)).label+" - Minute "+string(floor(_S.seconds/60))+(_S.stage>1 ? " - Etage "+string(_S.stage) : "");
}
/// Plain data of a value for the file: numbers, text, flags, arrays and structs; instances and methods are left out.
function run_resume_clean(_v,_d=0) {
    var t=typeof(_v);if(t=="method" || t=="ref" || t=="ptr" || _d>16)return undefined; // depth: a struct that holds itself ends here
    if(is_array(_v)){var a=[];for(var i=0;i<array_length(_v);i++)array_push(a,run_resume_clean(_v[i],_d+1));return a;}
    if(is_struct(_v)) {
        var o={},k=variable_struct_get_names(_v);
        for(var i=0;i<array_length(k);i++){var tk=typeof(_v[$ k[i]]);if(tk=="ref" || tk=="method" || tk=="ptr")continue;o[$ k[i]]=run_resume_clean(_v[$ k[i]],_d+1);}
        return o;
    }
    return (t=="number" || t=="string" || t=="bool" || t=="int32" || t=="int64") ? _v : undefined;
}
/// Write the running run (every 20 s from savegame_step, and when it is left). Returns true when written.
function run_resume_write() {
    if(!run_resume_allowed())return false;
    var e=element_state(),p=run_progress(),s=savegame_state(),pl=ObjectPlayer;
    // a level-up choice that is open: the level is taken back, so the choice comes again at once after the resume
    var lv=global.current_level,xp=global.xp,need=global.xp_needed,nxt=global.next_levelup_time;
    if(global.levelup_active && lv>1){lv--;need=progression_cost(lv);xp+=need;nxt=global.round_seconds;}
    // the boss of the schedule that is fighting now comes again (its slot opens); an arena guardian too (state idle)
    var spawned=array_create(array_length(global.boss_spawned),false);for(var i=0;i<array_length(spawned);i++)spawned[i]=global.boss_spawned[i];
    var b=global.active_boss;
    if(instance_exists(b) && !(variable_instance_exists(b,"mev_arena") && b.mev_arena) && global.boss_index>0 && global.boss_index<=array_length(spawned))spawned[global.boss_index-1]=false;
    var M=w3g_on() ? mev_state() : undefined,ev=undefined;
    if(is_struct(M)) {
        ev={arenas:M.arenas,waves:M.waves,portal_found:is_struct(M.portal) && M.portal.found,list:[]};
        for(var i=0;i<array_length(M.list);i++){var q=M.list[i];array_push(ev.list,{done:q.state=="done",found:q.found});}
    }
    var pois=[];for(var i=0;i<array_length(p.pois);i++){var o=p.pois[i];array_push(pois,{kind:o.kind,x:o.x,y:o.y,found:o.found,done:o.done,t:o.t});}
    var S={v:1,stamp:savegame_stamp(),cls:global.selected_character,lvl:global.selected_level,seconds:global.round_seconds,
        seed:p.seed,stage:w3g_stage(),mini_i:global.mev_mini_i,
        level:lv,xp:xp,need:need,next:nxt,choice_rng:global.choice_rng,xp_earned:global.xp_earned,
        active:run_resume_clean(global.active_spells),passive:run_resume_clean(global.passive_spells),variant:run_resume_clean(global.spell_variant),
        rx:{duo:run_resume_clean(global.rx.duo),fused:run_resume_clean(global.rx.fused),seen:run_resume_clean(global.rx.seen)},
        el:{run:e.run,orb_n:e.orb_n,orb_full:e.orb_full,drain:e.drain,orbs_done:e.orbs_done,rng:e.rng,spawn_n:e.spawn_n},
        lives:global.run_lives,deaths:global.run_deaths,spawned:spawned,boss_index:global.boss_index,kills:global.run_kills,boss_kills:global.run_boss_kills,
        totals:run_resume_clean(run_totals()),stats:run_resume_clean(global.run_spell_stats),
        prog:{placed:p.placed,pois:pois,goals:run_resume_clean(p.goals),explored:p.explored,cols:p.cols,rows:p.rows},ev:ev,
        acct:{xp:s.run_xp,level:s.run_level},hp:pl.hp/max(1,pl.max_hp)};
    var txt=json_stringify(S);
    if(savegame_persistent()){var f=file_text_open_write(run_resume_file());if(f<0)return false;file_text_write_string(f,txt);file_text_close(f);}
    else run_resume_mem()[$ string(s.slot)]=txt;
    global.rr_t=0;run_resume_forget();
    return true;
}
/// Every 20 s while a run goes on (not while a choice or the pause is open: the last state stays).
function run_resume_step(_dt) {
    if(!variable_global_exists("rr_t"))global.rr_t=0;
    if(!run_resume_allowed() || global.game_paused)return;
    global.rr_t+=_dt;if(global.rr_t>=savegame_config().save_interval)run_resume_write();
}
/// Leave the run and keep it: written, then the run is closed without counting it (savegame_run_end "suspend").
/// Returns true when the run was kept.
function run_resume_suspend() {
    if(!run_resume_write())return false;
    savegame_run_end("suspend");
    return true;
}
/// Title "Spiel fortsetzen": class and level of the saved run, then the room of the level (ObjectController Create
/// calls run_resume_early, its first step run_resume_apply).
function run_resume_start() {
    var S=run_resume_read();if(!is_struct(S)){title_note("Kein gespeicherter Lauf");return false;}
    run_resume_forget(); // the run takes this copy over
    global.selected_character=S.cls;global.selected_level=clamp(S.lvl,0,level_count()-1);
    pending_new_game=false;
    reset_round();
    global.rr_snap=S; // after the reset: reset_round leaves it alone, ObjectController uses it
    room_goto(level_room(global.selected_level));
    return true;
}
/// Room start (ObjectController Create, after reset_round, before w3_room_start): what the map is built from.
function run_resume_early() {
    if(!variable_global_exists("rr_snap") || !is_struct(global.rr_snap))return;
    var S=global.rr_snap,p=run_progress();
    p.seed=S.seed;p.rng=S.seed;global.w3g_stage=S.stage;global.mev_mini_i=S.mini_i;global.round_seconds=S.seconds;
    var s=savegame_state();s.run_xp=S.acct.xp;s.run_level=S.acct.level; // the end screen shows the whole run
}
/// First step of the room: everything else of the saved run.
function run_resume_apply() {
    if(!variable_global_exists("rr_snap") || !is_struct(global.rr_snap) || !instance_exists(ObjectPlayer))return;
    var S=global.rr_snap;global.rr_snap=undefined;
    global.current_level=S.level;global.xp=S.xp;global.xp_needed=S.need;global.next_levelup_time=S.next;global.choice_rng=S.choice_rng;global.xp_earned=S.xp_earned;
    global.active_spells=S.active;global.passive_spells=S.passive;global.spell_variant=S.variant;global.fmc_cache_t=-1;
    global.rx.duo=S.rx.duo;global.rx.fused=S.rx.fused;global.rx.seen=S.rx.seen;
    var e=element_state(),E=S.el;
    for(var i=0;i<ELEMENT_COUNT;i++){e.run[i]=E.run[i];e.orb_n[i]=E.orb_n[i];e.orb_full[i]=E.orb_full[i];e.drain[i]=E.drain[i];}
    e.orbs_done=E.orbs_done;e.rng=E.rng;e.spawn_n=E.spawn_n;
    global.run_lives=S.lives;global.run_deaths=S.deaths;global.boss_index=S.boss_index;global.run_kills=S.kills;global.run_boss_kills=S.boss_kills;
    for(var i=0;i<min(array_length(S.spawned),array_length(global.boss_spawned));i++)global.boss_spawned[i]=S.spawned[i];
    var T=run_totals(),k=variable_struct_get_names(S.totals);for(var i=0;i<array_length(k);i++)T[$ k[i]]=S.totals[$ k[i]];
    global.run_spell_stats=S.stats;
    // the places of the run: placed as at the start, then their state and the tasks as they were
    var p=run_progress(),P=S.prog;
    if(P.placed) {
        if(!p.placed || p.room!=room)run_progress_place();
        // a chest or a guard found but not yet taken is found again (its instance is gone with the room)
        p.pois=[];for(var i=0;i<array_length(P.pois);i++){var o=P.pois[i],again=o.found && !o.done && (o.kind=="chest" || o.kind=="guard");
            array_push(p.pois,{kind:o.kind,x:o.x,y:o.y,found:o.found && !again,done:o.done,t:o.t,inst:noone,built:false});}
        p.goals=P.goals;
        if(P.cols==p.cols && P.rows==p.rows && array_length(P.explored)==array_length(p.explored))p.explored=P.explored;
    }
    var M=w3g_on() ? mev_state() : undefined;
    if(is_struct(M) && is_struct(S.ev)) {
        M.arenas=S.ev.arenas;M.waves=S.ev.waves;if(is_struct(M.portal))M.portal.found=S.ev.portal_found;
        for(var i=0;i<min(array_length(M.list),array_length(S.ev.list));i++){var q=M.list[i];q.found=S.ev.list[i].found;if(S.ev.list[i].done)q.state="done";}
    }
    var pl=ObjectPlayer;apply_passives(pl);pl.hp=clamp(round(S.hp*pl.max_hp),1,pl.max_hp);
    talent_account_sync();
    feedback_toast_add("Lauf fortgesetzt: Minute "+string(floor(S.seconds/60)),make_color_rgb(238,207,133));
}
