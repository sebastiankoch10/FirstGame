/// Persistent audio state, owned sound handles, bounded effects and short music crossfades.
/// K63 (user 14.12.2026): every effect is a real recording (Sonniss GDC bundles, provenance per file in
/// Audio/Recorded/sources.json, built by Audio/Sources/build_recorded_sfx.py). A slot is one recorded sound with up to
/// four variants sfx_rec_<slot>_<n>; a cue names one slot or several joined by "+", which sound together (form body and
/// element, weapon and impact). fg_audio_cues() keeps the old cue names of the call sites working.
function fg_audio_cues() {
    static c={
        // hero: weapons and hits
        sword_swing:"w_sword_swing",sword_hit:"w_sword_hit",heavy_swing:"w_heavy_swing",heavy_hit:"w_heavy_hit",heavy_ring:"w_heavy_ring",
        mage_bolt:"w_mage_bolt",mage_arc:"w_mage_bolt+e_light_cast",mage_circle:"w_mage_nova",mage_star:"e_light_cast",mage_implosion:"w_mage_nova+e_dark_hit",
        ranger_arrow:"w_bow_shot",ranger_volley:"w_bow_shot+w_arrow_rain",ranger_rain:"w_arrow_rain",crossbow:"w_crossbow",arrow_hit:"w_arrow_hit",
        magic_hit:"w_mage_hit",arcane_hit:"w_mage_hit",magic_projectile:"e_dark_cast",
        // elements under their old names
        fireball:"e_fire_cast",explosion:"e_fire_big",ice:"e_ice_cast",ice_hit:"e_ice_hit",lightning:"e_bolt_hit",shock_hit:"e_bolt_hit",nova_cast:"f_nova",
        // classic abilities (catalog field cue)
        skill_101:"f_geschoss+e_fire_cast",skill_103:"e_bolt_cast+e_bolt_hit",skill_104:"f_nova+e_ice_big",skill_113:"e_light_cast+e_earth_hit",
        skill_114:"e_dark_big",skill_118:"e_light_big",skill_119:"f_wirbel+e_steel_cast",skill_123:"e_ice_cast+f_strahl",
        // hero movement, run and interface
        jump:"f_schritt",dodge:"f_schritt",slide:"f_schritt",heal_cast:"heal_cast",player_hit:"player_hit",life_lost:"life_lost",game_over:"game_over",
        enemy_death:"enemy_death",enemy_kill:"k_kill",elite_kill:"k_elite+enemy_death",crit_hit:"k_crit",pickup:"pickup",roll_ready:"roll_ready",heartbeat:"heartbeat",
        chest_open:"chest_open+pickup",level_up:"level_up",spell_select:"spell_select",spell_upgrade:"spell_upgrade",
        ui_hover:"ui_hover",ui_click:"ui_click",ui_back:"ui_back",ui_place:"ui_place",character_select:"character_select",game_start:"game_start",
        // enemies and bosses
        heavy_warn:"heavy_warn",heavy_slam:"heavy_slam",heavy_counter:"heavy_counter",boss_spawn:"boss_spawn",boss_phase:"boss_phase",boss_defeated:"boss_defeated",
        dragon_roar:"dragon_roar",dragon_fire:"dragon_fire",dragon_beam:"dragon_fire+e_fire_cast",dragon_volley:"e_fire_cast",dragon_wall:"e_fire_big",
        dragon_charge:"dragon_wing",dragon_wind:"dragon_wing+e_wind_cast",dragon_meteor:"e_fire_big",dragon_slam:"e_earth_big",dragon_void:"e_dark_big",
        dragon_magma:"e_earth_hit+e_fire_hit",dragon_vortex:"e_wind_big",
        hydra_rise:"hydra_water",hydra_slam:"hydra_water+e_earth_hit",hydra_ice:"e_ice_big",hydra_bolt:"e_bolt_big",hydra_dark:"e_dark_big",hydra_dive:"hydra_water",
        hydra_swell:"hydra_bubble",hydra_wave:"hydra_water",hydra_bubble:"hydra_bubble",hydra_geyser:"hydra_geyser",hydra_burst:"hydra_water",hydra_charge:"hydra_roar",
        hydra_beam:"hydra_geyser",hydra_hiss:"hydra_hiss",hydra_bite:"hydra_hiss+w_heavy_hit",hydra_roar:"hydra_roar",hydra_mist:"e_wind_cast",hydra_flood:"hydra_water",
        // Zwillingshexen (fire and ice): dual_salvo, element_ring, paired_rain, moving_link, counter_spirals, cross_beams, burning_frost, paired_flood, three_stage_nova
        twins_1:"e_fire_cast+e_ice_cast",twins_2:"f_nova+e_ice_cast",twins_3:"f_regen+e_fire_cast",twins_4:"f_strahl+e_light_cast",twins_5:"f_wirbel+e_fire_cast",
        twins_6:"f_strahl+e_ice_cast",twins_7:"e_fire_big+e_ice_hit",twins_8:"f_welle+e_fire_cast",twins_9:"e_fire_big+e_ice_big",
        // Sumpfbehemoth: poison_spit, acid_pools, grasping_roots, growing_mushrooms, ground_shockwave, bounded_brood, poison_breath, travelling_mud_wave, decay_bloom
        swamp_1:"swamp_spit",swamp_2:"swamp_mud",swamp_3:"swamp_roots",swamp_4:"swamp_spores",swamp_5:"e_earth_big",swamp_6:"swamp_roar",swamp_7:"swamp_breath",
        swamp_8:"swamp_mud+f_welle",swamp_9:"swamp_spores+e_dark_big"};
    return c;
}
/// The variants of slot _slot (sound assets), empty when none is imported.
function fg_rec_slot(_slot) {
    static cache={};
    if(variable_struct_exists(cache,_slot))return cache[$ _slot];
    var v=[];for(var i=1;i<=4;i++){var s=asset_get_index("sfx_rec_"+_slot+"_"+string(i));if(s<0 || !audio_exists(s))break;array_push(v,s);}
    cache[$ _slot]=v;return v;
}
/// The layers of cue _event: an array with one array of variants per slot (empty: the cue stays silent).
function fg_audio_bank() {static bank={};return bank;}
function fg_cue_layers(_event) {
    var bank=fg_audio_bank();
    if(variable_struct_exists(bank,_event))return bank[$ _event];
    var C=fg_audio_cues(),spec=variable_struct_exists(C,_event) ? C[$ _event] : _event,parts=string_split(spec,"+"),L=[];
    for(var i=0;i<array_length(parts);i++){var v=fg_rec_slot(parts[i]);if(array_length(v)>0)array_push(L,v);}
    bank[$ _event]=L;return L;
}
/// The cast sound of a form ability (K63): the body of the form and the cast of its element sound together; without an
/// element steel. Creatures of Beschwoerung speak with their own voice. _cue "" (the cast chose silence) stays silent.
function fg_form_cue(_k,_el,_sid,_cue="x") {
    if(_cue=="")return "";
    static voice={s410:"b_golem",s691:"b_wolf",s693:"b_falcon",s694:"b_worm",s696:"b_raven"}; // no recording of a toad, lynx or crane (gaps, K63)
    var body=_k=="kette" ? "f_geschoss" : "f_"+_k,key="s"+string(_sid);
    if(variable_struct_exists(voice,key))return body+"+"+voice[$ key];
    return body+"+"+fg_el_slot(_el,"cast");
}
/// Slot of element _el (0 fire ... 6 dark, else steel) in phase _phase: "cast", "hit" or "big".
function fg_el_slot(_el,_phase) {
    static E=["fire","ice","bolt","wind","earth","light","dark"];
    return "e_"+((_el>=0 && _el<7) ? E[_el] : "steel")+"_"+_phase;
}
function fg_audio_init() {
    if(variable_global_exists("fg_audio")) return;
    if(!variable_global_exists("audio_background")) {
        ini_open("firstgame_audio.ini");global.audio_background=ini_read_real("Audio","background",0)!=0;ini_close();
    }
    if(!variable_global_exists("master_volume")) global.master_volume=1;
    if(!variable_global_exists("music_volume")) global.music_volume=0.65;
    if(!variable_global_exists("effects_volume")) global.effects_volume=0.8;
    // Volumes persist across restarts (firstgame_audio.ini [Audio] master/music/effects); missing keys keep the defaults.
    ini_open("firstgame_audio.ini");
    global.master_volume=clamp(ini_read_real("Audio","master",global.master_volume),0,1);
    global.music_volume=clamp(ini_read_real("Audio","music",global.music_volume),0,1);
    global.effects_volume=clamp(ini_read_real("Audio","effects",global.effects_volume),0,1);
    ini_close();
    global.fg_audio={context:"",asset:-1,current:-1,retiring:-1,fade:1,retire_level:0,
        voices:[],last_sfx:{},requests:{},played:{},music_starts:0,skipped:0,group:0,pick_streak:0,pick_last:-10000};
    audio_channel_num(32); // K63: a cue may play two or three layers
    fg_audio_apply_focus(window_has_focus());
}
function fg_audio_prune() {
    var a=global.fg_audio;
    for(var i=array_length(a.voices)-1;i>=0;i--) if(!audio_is_playing(a.voices[i].handle)) array_delete(a.voices,i,1);
}
function fg_audio_stop_effects() {
    fg_audio_init();
    var a=global.fg_audio;
    for(var i=0;i<array_length(a.voices);i++) audio_stop_sound(a.voices[i].handle);
    a.voices=[];
}
function fg_sfx(_event) {
    fg_audio_init();
    var a=global.fg_audio,L=fg_cue_layers(_event);
    if(array_length(L)==0) return -1;
    var requests=variable_struct_exists(a.requests,_event) ? variable_struct_get(a.requests,_event) : 0;
    if(_event=="pickup"){a.pick_streak=current_time-a.pick_last<500 ? min(a.pick_streak+1,12) : 0;a.pick_last=current_time;} // K76: quick pickups rise in pitch
    variable_struct_set(a.requests,_event,requests+1);
    var interval=70;
    if(_event=="ui_hover") interval=35;
    if(_event=="explosion") interval=140;
    if(_event=="pickup") interval=55;
    var last=variable_struct_exists(a.last_sfx,_event) ? variable_struct_get(a.last_sfx,_event) : -10000;
    if(current_time-last<interval) {a.skipped++;return -1;}
    fg_audio_prune();
    // one cue counts once, however many layers it plays
    var mains=0,same=0;for(var i=0;i<array_length(a.voices);i++)if(a.voices[i].main){mains++;if(a.voices[i].event==_event)same++;}
    if(same>=2){a.skipped++;return -1;}
    var important=array_contains(["game_over","level_up","boss_spawn","boss_phase","boss_defeated","spell_select","spell_upgrade","player_hit","elite_kill"],_event); // player_hit: playtest 09.12.2026, it was lost when the crowd filled every voice
    if(mains>=16) {
        if(!important) {a.skipped++;return -1;}
        var g=a.voices[0].group;for(var i=array_length(a.voices)-1;i>=0;i--)if(a.voices[i].group==g){audio_stop_sound(a.voices[i].handle);array_delete(a.voices,i,1);}
    }
    // Layers share the level (two layers about -1.5 dB each); the variant follows the request count, so repeats differ.
    var gain=important ? 0.8 : 0.55,n=array_length(L),lg=min(1,1.2/sqrt(n)),handle=-1;
    a.group++;
    for(var j=0;j<n;j++){
        var V=L[j],h=audio_play_sound(V[requests mod array_length(V)],important ? 30 : 10,false);
        if(h<0) continue;
        audio_sound_gain(h,gain*lg*clamp(global.effects_volume,0,1),0);
        // Repeated cues vary slightly in pitch (+-5 %) so rapid fire does not sound mechanical. Deterministic, no RNG.
        if(_event=="pickup")audio_sound_pitch(h,1+a.pick_streak*.03); // K76: a run of pickups climbs, up to +36 %
        else if(!important)audio_sound_pitch(h,1+((requests mod 5)-2)*.025);
        array_push(a.voices,{handle:h,gain:gain*lg,event:_event,main:handle<0,group:a.group});
        if(handle<0)handle=h;
    }
    if(handle<0) return -1;
    variable_struct_set(a.last_sfx,_event,current_time);
    var played=variable_struct_exists(a.played,_event) ? variable_struct_get(a.played,_event) : 0;
    variable_struct_set(a.played,_event,played+1);
    return handle;
}
function fg_music_set(_context) {
    fg_audio_init();
    var a=global.fg_audio,asset=-1;
    // K74 (user 17.12.2026: "Musik, mach alles neu"): the title, one piece per world, two boss themes in turn and
    // one for the end boss (Audio/Sources/build_music.py; names in music_credits).
    if(_context=="menu") asset=mus_fg_title;
    if(_context=="level") asset=level_music_asset();
    if(_context=="boss") asset=boss_music_asset();
    // the same track keeps playing across contexts (title -> run) without a restart
    if(a.asset==asset && (asset==-1 || audio_is_playing(a.current))) {a.context=_context;return;}
    // a new track inside the same context (the end boss theme taking over from a boss theme) cross-fades slowly, 2.5 s
    a.fade_time=(a.context==_context && a.asset!=asset && asset!=-1 && a.asset!=-1) ? 2.5 : .65;
    if(a.retiring!=-1) audio_stop_sound(a.retiring);
    a.retiring=a.current;a.retire_level=a.fade;
    a.context=_context;a.asset=asset;a.current=-1;a.fade=0;
    if(asset!=-1) {
        a.current=audio_play_sound(asset,100,true);
        audio_sound_gain(a.current,0,0);
        a.music_starts++;
    }
}
/// Music of a boss fight: the end boss of a level has its own theme, every other boss one of two in turn
/// (global.boss_music_n counts the fights, boss_spawn).
function boss_music_asset() {
    var b=variable_global_exists("active_boss") ? global.active_boss : noone;
    if((variable_global_exists("boss_music_final") && global.boss_music_final) || (instance_exists(b) && variable_instance_exists(b,"dwp_final") && b.dwp_final))return mus_fg_endboss; // dwp_spawn_boss sets the flag around boss_spawn
    return (variable_global_exists("boss_music_n") ? global.boss_music_n : 0) mod 2==0 ? mus_fg_boss_a : mus_fg_boss_b;
}
/// Credits of the music (title menu, "Musik"): every piece by Kevin MacLeod under CC BY 4.0, as the licence asks.
/// Audio/Sources/build_music.py check compares this list with its table.
function music_credits() {
    static c=[["Titel","Crusade"],["Wald","Willow and the Light"],["Tempel","Temple of the Manes"],["Versunkener Tempel","Shadowlands 1 - Horizon"],
        ["Burg Nebelgrat","Lord of the Land"],["Bosskampf","Clash Defiant"],["Bosskampf","Volatile Reaction"],["Endboss","Five Armies"]];
    return c;
}
function music_credit_line() {return "Kevin MacLeod (incompetech.com), Licensed under Creative Commons: By Attribution 4.0 License, http://creativecommons.org/licenses/by/4.0/";}
function fg_audio_tick(_dt) {
    fg_audio_init();
    var a=global.fg_audio;
    var context="menu";
    if(room!=RoomMenu) {
        context="level";
        if(!global.round_active || global.game_over) context="none";
        else if(instance_exists(global.active_boss)) context="boss";
    }
    fg_music_set(context);
    a.fade=min(1,a.fade+max(0,_dt)/(variable_struct_exists(a,"fade_time") ? a.fade_time : .65));
    var duck=(room!=RoomMenu && global.game_paused && !global.game_over) ? 0.45 : 1;
    // While a boss hazard is in its warning phase the music dips smoothly to 72 %, so warning cues stand out.
    var danger=false;
    if(variable_global_exists("bv2_hazards"))for(var i=0;i<array_length(global.bv2_hazards);i++){var h=global.bv2_hazards[i];if(h.age<h.warning){danger=true;break;}}
    if(!variable_struct_exists(a,"danger_duck"))a.danger_duck=1;
    a.danger_duck=lerp(a.danger_duck,danger ? .72 : 1,min(1,max(0,_dt)*6));
    var music=clamp(global.music_volume,0,1)*duck*a.danger_duck;
    fg_audio_apply_focus(window_has_focus());
    if(a.current!=-1) audio_sound_gain(a.current,music*a.fade,0);
    if(a.retiring!=-1) {
        audio_sound_gain(a.retiring,music*a.retire_level*(1-a.fade),0);
        if(a.fade>=1 || !audio_is_playing(a.retiring)) {audio_stop_sound(a.retiring);a.retiring=-1;}
    }
    fg_audio_prune();
    for(var i=0;i<array_length(a.voices);i++) audio_sound_gain(a.voices[i].handle,a.voices[i].gain*clamp(global.effects_volume,0,1),0);
}
function fg_audio_cycle_volume(_which) {
    fg_audio_init();
    var value=variable_global_get(_which);
    variable_global_set(_which,value>=1 ? 0 : min(1,value+0.25));
    ini_open("firstgame_audio.ini");ini_write_real("Audio",string_replace(_which,"_volume",""),variable_global_get(_which));ini_close(); // saved at once
    fg_audio_apply_focus(window_has_focus());
}
function fg_audio_volume_label(_index) {
    var values=[global.master_volume,global.music_volume,global.effects_volume];
    return ": "+string(round(values[_index-1]*100))+" %";
}

function fg_audio_hover(_before,_after) {
    if(_before!=_after) return fg_sfx("ui_hover");
    return -1;
}

function fg_audio_apply_focus(_focused) {
    fg_audio_init();
    global.fg_audio.focused=_focused;
    global.fg_audio.effective_master=clamp(global.master_volume,0,1)*((_focused || global.audio_background) ? 1 : 0);
    audio_master_gain(global.fg_audio.effective_master);
}
function fg_audio_toggle_background() {
    global.audio_background=!global.audio_background;
    ini_open("firstgame_audio.ini");ini_write_real("Audio","background",global.audio_background ? 1 : 0);ini_close();
    fg_audio_apply_focus(window_has_focus());
}
