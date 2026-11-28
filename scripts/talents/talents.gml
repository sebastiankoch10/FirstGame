/// Talent trees: a data-driven system separate from the six active / six passive spell slots.
/// No earlier talent specification existed in the project or the Codex prompts (see DEVELOPMENT_PROGRESS.md);
/// point sources and persistence are therefore configuration values, not hard-wired rules.
function talent_config() {
    static cfg={
        first_point_level:2,   // first talent point at player level 2 ... (until 27.11.: 4 and every 4; levels are about
        level_interval:2,      // ... half as many since 28.11., so the pace of talent points per minute stays the same)
        boss_points:1,         // per defeated main boss (minibosses: miniboss_points)
        miniboss_points:0,
        persistent:true,       // true (user decision 25.11.2026): ranks/points persist per class between runs in save_file.
                               // Only in the real game (project "FirstGame"); renamed test/simulation builds stay per run.
        save_file:"firstgame_talents.ini"
    };
    return cfg;
}
/// tree: "general" for every class, otherwise the class key. col/row place the node in a 3 x 4 grid.
/// fx: per-rank values read through talent_stat(key). req: [[talent_id, minimum_rank], ...].
function talent_definitions() {
    static defs=[
        // ---------- Allgemein ----------
        {id:"g_vigor",tree:"general",name:"Zaehigkeit",icon:"icon_v2_205",col:0,row:0,max:3,req:[],fx:{max_hp:6},desc:"+{max_hp} maximales Leben."},
        {id:"g_stride",tree:"general",name:"Leichtfuessig",icon:"icon_v2_203",col:1,row:0,max:3,req:[],fx:{move_pct:.03},desc:"+{move_pct}% Bewegungstempo."},
        {id:"g_scav",tree:"general",name:"Sammlerblick",icon:"icon_v2_216",col:2,row:0,max:2,req:[],fx:{pickup:12},desc:"+{pickup} Pixel Sammelradius."},
        {id:"g_hide",tree:"general",name:"Schutzhaut",icon:"icon_v2_214",col:0,row:1,max:3,req:[["g_vigor",2]],fx:{armor:.4},desc:"+{armor} flache Ruestung (Abzug je Treffer)."},
        {id:"g_breath",tree:"general",name:"Zweiter Atem",icon:"icon_v2_204",col:1,row:1,max:3,req:[["g_stride",2]],fx:{dodge_cd:.1},desc:"Ausweichrolle {dodge_cd} s schneller wieder bereit."},
        {id:"g_focus",tree:"general",name:"Konzentration",icon:"icon_v2_210",col:2,row:1,max:3,req:[["g_scav",1]],fx:{cdr_pct:.02},desc:"Zauber-Abklingzeiten -{cdr_pct}%."},
        {id:"g_mend",tree:"general",name:"Lebenskraft",icon:"icon_v2_215",col:0,row:2,max:2,req:[["g_hide",1]],fx:{regen:.15},desc:"+{regen} Leben pro Sekunde."},
        {id:"g_luck",tree:"general",name:"Glueckstreffer",icon:"icon_v2_207",col:2,row:2,max:3,req:[["g_focus",2]],fx:{crit:.02},desc:"+{crit}% kritische Trefferchance."},
        {id:"g_last",tree:"general",name:"Ueberlebenswille",icon:"icon_v2_118",col:1,row:3,max:1,req:[["g_mend",1],["g_breath",2]],fx:{last_stand:1},desc:"Einmal pro Run: Ein toedlicher Treffer laesst dich mit 1 Leben zurueck, danach 1,5 s unverwundbar."},
        // Movement (order 28.11.): jump and dodge improve through talents, not at a point in the run. New, untested values.
        {id:"g_leap",tree:"general",name:"Weiter Sprung",icon:"icon_v2_203",col:0,row:3,max:3,req:[["g_breath",1]],fx:{jump_pct:.06,land_pct:.08},desc:"+{jump_pct}% Sprungweite. Erholung nach Landung und Rolle {land_pct}% kuerzer."},
        {id:"g_roll",tree:"general",name:"Gewandte Rolle",icon:"icon_v2_204",col:2,row:3,max:3,req:[["g_breath",1]],fx:{dodge_pct:.06},desc:"+{dodge_pct}% Ausweichdistanz."},
        // ---------- Schwertmeister: Nahkampf, Bewegung, kontrollierte Flaechen ----------
        {id:"s_edge",tree:"Sword",name:"Klingenschaerfe",icon:"icon_v2_116",col:0,row:0,max:3,req:[],fx:{sword_dmg_pct:.06},desc:"Schwertkette +{sword_dmg_pct}% Schaden."},
        {id:"s_reach",tree:"Sword",name:"Weiter Schwung",icon:"icon_v2_209",col:1,row:0,max:3,req:[],fx:{sword_reach_pct:.06},desc:"Schwerthiebe +{sword_reach_pct}% Reichweite."},
        {id:"s_rhythm",tree:"Sword",name:"Kampfrhythmus",icon:"icon_v2_204",col:2,row:0,max:3,req:[],fx:{haste:.04},desc:"+{haste}% Angriffstempo der Startwaffe."},
        {id:"s_wave",tree:"Sword",name:"Wellenfinale",icon:"icon_v2_104",col:0,row:1,max:2,req:[["s_edge",2]],fx:{sword_wave:.35},desc:"Der dritte Hieb loest eine Druckwelle (Radius 95) mit {sword_wave}% Schaden aus."},
        {id:"s_charge",tree:"Sword",name:"Sturmangriff",icon:"icon_v2_203",col:2,row:1,max:2,req:[["s_rhythm",2]],fx:{sword_charge:.2},desc:"Nach einer Ausweichrolle: naechste Schwertkette innerhalb 1,5 s +{sword_charge}% Schaden."},
        {id:"s_stance",tree:"Sword",name:"Eiserne Haltung",icon:"icon_v2_201",col:1,row:1,max:2,req:[["s_reach",1]],fx:{armor:.5},desc:"+{armor} flache Ruestung."},
        {id:"s_blood",tree:"Sword",name:"Blutrausch",icon:"icon_v2_106",col:0,row:2,max:2,req:[["s_wave",1]],fx:{sword_leech:2},desc:"Ein Finale, das mindestens einen Gegner erreicht, heilt {sword_leech} Leben."},
        {id:"s_whirl",tree:"Sword",name:"Klingensturm",icon:"icon_v2_109",col:1,row:3,max:1,req:[["s_wave",2],["s_charge",1]],fx:{sword_whirl:1},desc:"Jede vierte Schwertkette endet in einem Rundumhieb (360 Grad)."},
        // ---------- Arkanistin: langsame, starke Kombos, grosse Effekte ----------
        {id:"m_power",tree:"Mage",name:"Arkane Macht",icon:"icon_v2_202",col:0,row:0,max:3,req:[],fx:{power:1},desc:"+{power} Power (Startwaffe und Zauber)."},
        {id:"m_glyph",tree:"Mage",name:"Weite Glyphen",icon:"icon_v2_209",col:1,row:0,max:3,req:[],fx:{area_pct:.05},desc:"+{area_pct}% Wirkflaeche."},
        {id:"m_ward",tree:"Mage",name:"Arkaner Schild",icon:"icon_v2_201",col:2,row:0,max:2,req:[],fx:{dr:.04},desc:"{dr}% weniger Schaden (Gesamtgrenze 60%)."},
        {id:"m_star",tree:"Mage",name:"Sternenkunde",icon:"icon_v2_113",col:0,row:1,max:2,req:[["m_power",2]],fx:{mage_star:.12},desc:"Sternenorb (Kombo 4): +{mage_star}% Radius und Schaden."},
        {id:"m_flow",tree:"Mage",name:"Zauberfluss",icon:"icon_v2_210",col:1,row:1,max:3,req:[["m_glyph",1]],fx:{cdr_pct:.03},desc:"Zauber-Abklingzeiten -{cdr_pct}%."},
        {id:"m_frost",tree:"Mage",name:"Bannkreis",icon:"icon_v2_115",col:2,row:1,max:2,req:[["m_glyph",2]],fx:{mage_slow:1.2},desc:"Der Magiekreis (Kombo 3) verlangsamt Gegner {mage_slow} s um 30%."},
        {id:"m_elem",tree:"Mage",name:"Elementarfokus",icon:"icon_v2_211",col:1,row:2,max:3,req:[["m_flow",2]],fx:{elem_pct:.05},desc:"+{elem_pct}% Feuer-, Kaelte- und Blitzbonus."},
        {id:"m_nova",tree:"Mage",name:"Supernova",icon:"icon_v2_118",col:1,row:3,max:1,req:[["m_star",2],["m_elem",1]],fx:{mage_nova:1},desc:"Die Sternen-Implosion zieht normale Gegner an und explodiert ein zweites Mal (50% Schaden)."},
        // ---------- Waldlaeufer: schnelle Schuesse, Salven, Pfeilhagel ----------
        {id:"r_tips",tree:"Ranger",name:"Scharfe Spitzen",icon:"icon_v2_108",col:0,row:0,max:3,req:[],fx:{ranger_dmg_pct:.08},desc:"Pfeile +{ranger_dmg_pct}% Schaden."},
        {id:"r_string",tree:"Ranger",name:"Schnelle Sehne",icon:"icon_v2_204",col:1,row:0,max:3,req:[],fx:{haste:.04},desc:"+{haste}% Angriffstempo der Startwaffe."},
        {id:"r_eye",tree:"Ranger",name:"Falkenauge",icon:"icon_v2_208",col:2,row:0,max:2,req:[],fx:{range_pct:.1},desc:"+{range_pct}% Reichweite der Startwaffe."},
        {id:"r_volley",tree:"Ranger",name:"Breite Salve",icon:"icon_v2_105",col:1,row:1,max:2,req:[["r_string",2]],fx:{ranger_volley:1},desc:"Drei- und Fuenf-Pfeil-Salven: +{ranger_volley} Pfeil."},
        {id:"r_rain",tree:"Ranger",name:"Dichter Hagel",icon:"icon_v2_113",col:0,row:1,max:2,req:[["r_tips",2]],fx:{ranger_rain:1},desc:"Pfeilhagel: +{ranger_rain} Einschlagwelle."},
        {id:"r_hunt",tree:"Ranger",name:"Jaegerinstinkt",icon:"icon_v2_203",col:2,row:1,max:3,req:[["r_eye",1]],fx:{move_pct:.03},desc:"+{move_pct}% Bewegungstempo."},
        {id:"r_crit",tree:"Ranger",name:"Praezision",icon:"icon_v2_207",col:2,row:2,max:3,req:[["r_hunt",1]],fx:{crit:.03},desc:"+{crit}% kritische Trefferchance."},
        {id:"r_quiver",tree:"Ranger",name:"Sturmkoecher",icon:"icon_v2_116",col:1,row:3,max:1,req:[["r_volley",1],["r_rain",1]],fx:{ranger_quiver:1},desc:"Jeder Pfeilhagel feuert zusaetzlich einen Faecher aus sieben Pfeilen."}
    ];
    return defs;
}
/// Large nodes (user order 28.11.2026): ONE node that can take any element; there are no separate fire, ice or lightning
/// nodes. Small nodes (talent_definitions) cost talent points; a version of a large node is bought once with particles of
/// its element (scripts/elements) and is owned for ever. Exactly one owned version is active, switching is free.
/// col/row place the node in the class tree. cost is a new, untested design value.
function talent_big_nodes() {return talent_big_definitions();}
function talent_big_definitions() {
    static defs=[
        {id:"s_core",tree:"Sword",name:"Elementarklinge",icon:"icon_v2_116",col:2,row:3,req:[["s_charge",1]],cost:500,kind:"weapon",
         desc:"Grosser Knoten. Verleiht der Klinge ein Element und veraendert damit, wie die Schwertkette wirkt."},
        {id:"m_core",tree:"Mage",name:"Elementarstab",icon:"icon_v2_211",col:2,row:3,req:[["m_frost",1]],cost:500,kind:"weapon",
         desc:"Grosser Knoten. Verleiht dem Sternenstab ein Element und veraendert damit, wie die Stabkombo wirkt."},
        {id:"r_core",tree:"Ranger",name:"Elementarsehne",icon:"icon_v2_108",col:2,row:3,req:[["r_hunt",1]],cost:500,kind:"weapon",
         desc:"Grosser Knoten. Verleiht dem Jagdbogen ein Element und veraendert damit, wie die Pfeile wirken."}
    ];
    return defs;
}
function talent_big_find(_id) {var d=talent_big_definitions();for(var i=0;i<array_length(d);i++)if(d[i].id==_id)return d[i];return undefined;}
/// The weapon core of the current class ("" if it has none).
function talent_core_id() {
    var cls=talent_class_key(),d=talent_big_definitions();
    for(var i=0;i<array_length(d);i++)if(d[i].tree==cls && d[i].kind=="weapon")return d[i].id;
    return "";
}
/// Elements that have versions (prototype: fire, ice, lightning).
function talent_big_elements() {
    static out=undefined;
    if(is_undefined(out)){out=[];var e=element_definitions();for(var i=0;i<ELEMENT_COUNT;i++)if(e[i].ready)array_push(out,i);}
    return out;
}
function talent_big_key(_id,_el) {return _id+"."+element_definitions()[clamp(_el,0,ELEMENT_COUNT-1)].id;}
function talent_big_owned(_id,_el) {return _el>=0 && variable_struct_exists(element_state().owned,talent_big_key(_id,_el));}
/// Reached: the requirement in the tree is met now, or a version was bought before (a node you own stays yours,
/// also in a new run and after a respec).
function talent_big_reached(_id) {
    var d=talent_big_find(_id);if(!is_struct(d))return false;
    var els=talent_big_elements();
    for(var k=0;k<array_length(els);k++)if(talent_big_owned(_id,els[k]))return true;
    for(var i=0;i<array_length(d.req);i++){var r=d.req[i];if(talent_rank(r[0])<r[1])return false;}
    return true;
}
/// Active version: element index or -1.
function talent_big_active(_id) {
    var s=element_state();if(!variable_struct_exists(s.active,_id))return -1;
    var el=element_index(s.active[$ _id]);
    return (el>=0 && talent_big_owned(_id,el)) ? el : -1;
}
/// "" when the version can be bought now, otherwise a readable German reason.
function talent_big_block_reason(_id,_el) {
    var d=talent_big_find(_id);if(!is_struct(d) || _el<0 || _el>=ELEMENT_COUNT)return "Unbekannter Knoten";
    if(!talent_applies(d))return "Gehoert zu einer anderen Klasse";
    if(!element_definitions()[_el].ready)return "Dieses Element hat noch keine Version";
    if(talent_big_owned(_id,_el))return "Bereits erworben";
    if(!talent_big_reached(_id))return "Knoten noch nicht erreicht";
    if(element_stock(_el)<d.cost)return "Zu wenig "+element_name(_el)+"-Partikel";
    return "";
}
function talent_big_buy(_id,_el) {
    if(talent_big_block_reason(_id,_el)!="")return false;
    var d=talent_big_find(_id),s=element_state();
    if(!element_spend(_el,d.cost))return false;
    s.owned[$ talent_big_key(_id,_el)]=true;
    if(talent_big_active(_id)<0)s.active[$ _id]=element_definitions()[_el].id; // the first version starts working at once
    element_save();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
/// Switch the active version (free, immediate, nothing is lost). _el -1 switches the node off.
function talent_big_set_active(_id,_el) {
    var s=element_state();
    if(_el<0){if(variable_struct_exists(s.active,_id))variable_struct_remove(s.active,_id);}
    else {if(!talent_big_owned(_id,_el))return false;s.active[$ _id]=element_definitions()[_el].id;}
    element_save();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
function talent_tree_title(_tree) {
    switch(_tree){case "general":return "ALLGEMEIN";case "Sword":return "SCHWERTKAEMPFER";case "Mage":return "ZAUBERMEISTERIN";default:return "WALDLAEUFER";}
}
function talent_tree_color(_tree) {
    switch(_tree){case "general":return make_color_rgb(233,196,118);case "Sword":return make_color_rgb(242,140,96);case "Mage":return make_color_rgb(176,132,255);default:return make_color_rgb(134,222,120);}
}
function talent_find(_id) {
    var defs=talent_definitions();
    for(var i=0;i<array_length(defs);i++)if(defs[i].id==_id)return defs[i];
    return undefined;
}
function talent_class_key() {return variable_global_exists("selected_character") ? global.selected_character : "Sword";}
function talent_applies(_def) {return _def.tree=="general" || _def.tree==talent_class_key();}

// ---------------- State ----------------
/// Persistence is on for the real game only, so native suites and bot simulations stay reproducible.
/// global.talent_persist_override (true/false) lets a harness test the save/load path explicitly.
function talent_persistent() {
    if(variable_global_exists("talent_persist_override"))return global.talent_persist_override;
    if(dev_session_active())return false; // review scenarios and test mode never read or write the real talent save
    return talent_config().persistent && game_project_name=="FirstGame";
}
/// Two pools (user decision 25.11.2026, slower meta progression): main-boss points are permanent ("meta"),
/// level points only last for the current run. Investing uses meta points first, so progress is kept.
/// talent_ranks = effective ranks (meta + run); talent_ranks_meta = the permanent part that is saved.
function talent_rank_meta(_id) {return variable_global_exists("talent_ranks_meta") && variable_struct_exists(global.talent_ranks_meta,_id) ? global.talent_ranks_meta[$ _id] : 0;}
/// Respec: all spent points of the current class (general + class tree) come back, ranks reset.
function talent_respec() {
    if(global.talent_spent<=0)return false;
    global.talent_points+=global.talent_spent;global.talent_points_meta+=global.talent_spent_meta;
    global.talent_spent=0;global.talent_spent_meta=0;global.talent_ranks={};global.talent_ranks_meta={};
    talent_rebuild_cache();
    if(talent_persistent())talent_save();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
function talent_reset_run() {
    global.talent_ranks={};global.talent_points=0;global.talent_spent=0;global.talent_earned=0;
    global.talent_ranks_meta={};global.talent_points_meta=0;global.talent_spent_meta=0;
    weapon_upgrade_reset();
    global.talent_menu_active=false;global.talent_hover="";global.talent_mouse_armed=false;global.talent_flash=0;
    global.talent_last_stand_used=false;global.talent_tab=0;
    if(talent_persistent())talent_load();
    talent_rebuild_cache();
    // One hint per session so the new character screen is discoverable.
    if(!variable_global_exists("talent_hint_shown")){global.talent_hint_shown=true;global.toasts=[];feedback_toast_add("Neu: Talente und Ausruestung - Taste [T] oeffnet den Charakter",make_color_rgb(242,206,120));}
}
function talent_rank(_id) {
    if(!variable_global_exists("talent_ranks"))return 0;
    return variable_struct_exists(global.talent_ranks,_id) ? global.talent_ranks[$ _id] : 0;
}
/// Returns "" when investing is allowed, otherwise a readable German reason.
function talent_block_reason(_id) {
    var d=talent_find(_id);if(!is_struct(d))return "Unbekanntes Talent";
    if(!talent_applies(d))return "Gehoert zu einer anderen Klasse";
    if(talent_rank(_id)>=d.max)return "Maximaler Rang erreicht";
    for(var i=0;i<array_length(d.req);i++){var r=d.req[i];if(talent_rank(r[0])<r[1])return "Voraussetzung fehlt";}
    if(global.talent_points<=0)return "Keine Talentpunkte";
    return "";
}
function talent_requirements_met(_id) {
    var d=talent_find(_id);if(!is_struct(d))return false;
    for(var i=0;i<array_length(d.req);i++){var r=d.req[i];if(talent_rank(r[0])<r[1])return false;}
    return true;
}
function talent_invest(_id) {
    if(talent_block_reason(_id)!="")return false;
    global.talent_ranks[$ _id]=talent_rank(_id)+1;global.talent_points--;global.talent_spent++;
    if(global.talent_points_meta>0){global.talent_points_meta--;global.talent_spent_meta++;global.talent_ranks_meta[$ _id]=talent_rank_meta(_id)+1;}
    talent_rebuild_cache();
    if(talent_persistent())talent_save();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
function talent_grant(_amount,_reason="",_meta=false) {
    if(_amount<=0)return;
    global.talent_points+=_amount;global.talent_earned+=_amount;global.talent_flash=3;
    if(_meta)global.talent_points_meta+=_amount;
    if(_reason!="")feedback_toast_add("+"+string(_amount)+" Talentpunkt"+(_amount>1 ? "e" : "")+(_meta && talent_persistent() ? " dauerhaft" : "")+" ("+_reason+") - [T]",make_color_rgb(242,206,120));
    if(talent_persistent())talent_save();
}
function talent_on_level(_level) {
    var cfg=talent_config();
    var first=spell_legacy() ? 4 : cfg.first_point_level,every=spell_legacy() ? 4 : cfg.level_interval; // legacy suites keep the old pace
    if(_level>=first && (_level-first) mod every==0)talent_grant(1,"Stufe "+string(_level));
}
function talent_on_boss_defeated(_main) {
    var cfg=talent_config();
    talent_grant(_main ? cfg.boss_points : cfg.miniboss_points,_main ? "Hauptboss" : "Miniboss",_main);
}
/// Sum of rank * per-rank value for every node of the general tree and the current class tree.
function talent_rebuild_cache() {
    var cache={},defs=talent_definitions();
    for(var i=0;i<array_length(defs);i++) {
        var d=defs[i],rank=talent_rank(d.id);if(rank<=0 || !talent_applies(d))continue;
        var keys=variable_struct_get_names(d.fx);
        for(var k=0;k<array_length(keys);k++){var key=keys[k];cache[$ key]=(variable_struct_exists(cache,key) ? cache[$ key] : 0)+d.fx[$ key]*rank;}
    }
    global.talent_cache=cache;
}
/// Talents plus weapon upgrades: both feed the same weapon hooks.
function talent_stat(_key) {
    if(!variable_global_exists("talent_cache"))return weapon_upgrade_stat(_key);
    return (variable_struct_exists(global.talent_cache,_key) ? global.talent_cache[$ _key] : 0)+weapon_upgrade_stat(_key);
}
function talent_save() {
    var cfg=talent_config(),cls=talent_class_key();
    ini_open(cfg.save_file);
    // Only the permanent (main boss) pool is saved; keys are prefixed so older files are not misread.
    ini_write_real(cls,"meta_points",global.talent_points_meta);ini_write_real(cls,"meta_spent",global.talent_spent_meta);
    var defs=talent_definitions();
    for(var i=0;i<array_length(defs);i++)if(talent_applies(defs[i]))ini_write_real(cls,"m_"+defs[i].id,talent_rank_meta(defs[i].id));
    ini_close();
}
function talent_load() {
    var cfg=talent_config(),cls=talent_class_key();
    ini_open(cfg.save_file);
    global.talent_points_meta=ini_read_real(cls,"meta_points",0);global.talent_spent_meta=ini_read_real(cls,"meta_spent",0);
    global.talent_points=global.talent_points_meta;global.talent_spent=global.talent_spent_meta;
    var defs=talent_definitions();
    for(var i=0;i<array_length(defs);i++)if(talent_applies(defs[i])){var r=clamp(ini_read_real(cls,"m_"+defs[i].id,0),0,defs[i].max);if(r>0){global.talent_ranks[$ defs[i].id]=r;global.talent_ranks_meta[$ defs[i].id]=r;}}
    ini_close();
}
/// Readable effect text: {key} is replaced with rank * value (percent keys as percentages).
function talent_effect_text(_def,_rank) {
    var text=_def.desc,keys=variable_struct_get_names(_def.fx),r=max(1,_rank);
    for(var k=0;k<array_length(keys);k++) {
        var key=keys[k],v=_def.fx[$ key]*r,shown;
        if(string_pos("pct",key)>0 || key=="crit" || key=="dr" || key=="haste" || key=="sword_wave" || key=="sword_charge" || key=="mage_star")shown=string_format(v*100,0,v*100==floor(v*100) ? 0 : 1);
        else shown=string_format(v,0,v==floor(v) ? 0 : (abs(v*10-round(v*10))<0.001 ? 1 : 2));
        text=string_replace_all(text,"{"+key+"}",string_replace(shown," ",""));
    }
    return text;
}

// ---------------- Applying talents and equipment to the player ----------------
/// Called at the end of apply_passives: talents and equipment add to the rebuilt spell baselines.
function talent_equipment_apply(_pl) {
    var E=function(_k){return equipment_stat(_k);};
    _pl.player_power+=talent_stat("power")+E("power");
    _pl.moveSpeed*=1+talent_stat("move_pct")+E("move_pct");
    _pl.damage_reduction=min(.6,_pl.damage_reduction+talent_stat("dr")+E("dr"));
    _pl.weapon_haste+=talent_stat("haste")+E("haste");
    _pl.crit_chance+=talent_stat("crit")+E("crit");
    _pl.spell_area*=1+talent_stat("area_pct")+E("area_pct");
    _pl.spell_cdr=max(GetSpellData(SPELL.COOLDOWN).min_cooldown_factor,_pl.spell_cdr-talent_stat("cdr_pct")-E("cdr_pct"));
    var elem=talent_stat("elem_pct")+E("elem_pct");_pl.fire_bonus+=elem;_pl.cold_bonus+=elem;_pl.storm_bonus+=elem;
    _pl.armor_flat+=talent_stat("armor")+E("armor");
    _pl.regen_rate+=talent_stat("regen")+E("regen");
    _pl.pickup_radius+=talent_stat("pickup")+E("pickup");
    _pl.weapon_range_mult=1+talent_stat("range_pct");
    _pl.weapon_damage_mult=1+E("weapon_pct");
    weapon_element_apply(_pl); // active elemental version of the weapon core: tempo, damage, on-hit mechanics
    var extra=round(talent_stat("max_hp")+E("max_hp"));
    var previous=variable_instance_exists(_pl,"extra_hp_bonus") ? _pl.extra_hp_bonus : 0;
    _pl.max_hp+=extra;
    if(extra>previous)_pl.hp=min(_pl.max_hp,_pl.hp+extra-previous);
    _pl.hp=min(_pl.hp,_pl.max_hp);_pl.extra_hp_bonus=extra;
}
/// Lethal-hit guard of the "Ueberlebenswille" capstone. Returns true when the hit was converted.
function talent_last_stand(_pl) {
    if(talent_stat("last_stand")<=0 || global.talent_last_stand_used)return false;
    global.talent_last_stand_used=true;_pl.hp=1;_pl.last_stand_until=global.round_seconds+1.5;
    feedback_toast_add("Ueberlebenswille!",make_color_rgb(255,214,120));light_pulse(_pl.x,_pl.y-20,220,make_color_rgb(255,226,150),1.2,.6);
    fg_sfx("level_up");return true;
}

// ---------------- Talent and equipment tabs of the pause menu ----------------
/// Since 28.11.2026 talents and equipment are tabs of the pause menu (scripts/pause_tabs). T is the short way: it opens
/// that menu on the talent tab. global.talent_menu_active stays as "the talent or the equipment tab is open".
function talent_menu_open() {
    if(global.game_over || !global.round_active)return;
    if(!global.game_paused){global.game_paused=true;global.normal_pause_active=true;global._pause_index=0;global.pause_initialized=false;}
    pause_tab_set(1);global.talent_menu_active=true;global.talent_mouse_armed=false;global.talent_hover="";equipment_drag_cancel();
    global.equipment_hover=-1;global.talent_big_hover="";global.talent_big_hover_el=-1;global.talent_orb_hover=-1;fg_sfx("ui_click");
}
function talent_menu_close() {
    global.talent_menu_active=false;global.game_paused=false;global.pause_initialized=false;
    global.normal_pause_active=false;instance_activate_all();fg_sfx("ui_back");
    if(instance_exists(ObjectPlayer)){ObjectPlayer.mouse_move_armed=false;ObjectPlayer.menu_input_guard=1;apply_passives(ObjectPlayer);}
}
/// Controller hook (before the Escape handling). Returns true when it used the frame (T pressed, drag cancelled).
function talent_menu_step() {
    if(!variable_global_exists("talent_menu_active"))talent_reset_run();
    global.talent_flash=max(0,global.talent_flash-max(0,delta_time/1000000));
    var menu=global.game_paused && global.normal_pause_active && !global.game_over && !global.settings_active;
    global.talent_menu_active=menu && pause_tab_get()>0;
    if(review_feedback_active())return false;
    if(keyboard_check_pressed(ord("T"))) {
        if(!global.game_paused && !global.game_over && global.round_active && !global.levelup_active && !global.chest_collected){talent_menu_open();return true;}
        if(menu){if(pause_tab_get()==1)talent_menu_close();else pause_tab_set(1);return true;}
    }
    // Escape first puts down an item that is being dragged, a second Escape closes the menu
    if(menu && keyboard_check_pressed(vk_escape) && variable_global_exists("eq_drag") && is_struct(global.eq_drag)){equipment_drag_cancel();fg_sfx("ui_back");return true;}
    return false;
}
/// Position of the talent map inside its tab: offset in map pixels, drag state.
function talent_map_pan() {
    if(!variable_global_exists("talent_pan") || !is_struct(global.talent_pan))global.talent_pan={x:-1,y:0,drag:false,mx:0,my:0,moved:0};
    return global.talent_pan;
}
/// Layout of the open tab in GUI coordinates (_local true: relative to the map surface the talent map is drawn into).
/// The talent map is larger than its tab: general tree on the left, class tree with the large node on the right, the
/// elemental orbs below the general tree, with room to grow. It is moved with the mouse (talent_map_step).
function talent_menu_layout(_local=false) {
    var w=display_get_gui_width(),h=display_get_gui_height(),T=pause_tabs_layout(),tab=pause_tab_get();
    var node=58,tree_w=480,tree_h=760,gap_x=140,pad=60,map_w=pad*2+tree_w*2+gap_x,map_h=40+tree_h+50,p=talent_map_pan();
    if(p.x<0)p.x=max(0,(map_w-T.aw)*.5); // first view: both trees in sight
    p.x=clamp(p.x,0,max(0,map_w-T.aw));p.y=clamp(p.y,0,max(0,map_h-T.ah));
    var ox=(_local ? 0 : T.ax)-round(p.x),oy=(_local ? 0 : T.ay)-round(p.y);
    var L={w:w,h:h,top:T.ay,margin:16,node:node,
        eq_x:T.ax+14,eq_y:T.ay+14,eq_w:clamp(T.aw*.46,300,460),eq_h:T.ah-28,
        g_x:ox+pad,g_y:oy+40,tree_w:tree_w,tree_h:tree_h,c_x:ox+pad+tree_w+gap_x,c_y:oy+40,
        map_w:map_w,map_h:map_h,ax:T.ax,ay:T.ay,aw:T.aw,ah:T.ah};
    if(tab!=1){L.g_x=-99999;L.c_x=-99999;} // the trees exist on the talent tab only
    if(tab!=2)L.eq_x=-99999;               // the equipment on its tab only
    return L;
}
/// Input of the talent tab: drag the map, hover and click nodes, large nodes and orbs, R resets.
function talent_map_step(_T,_mx,_my) {
    var p=talent_map_pan(),inside=point_in_rectangle(_mx,_my,_T.ax,_T.ay,_T.ax+_T.aw,_T.ay+_T.ah);
    if(keyboard_check_pressed(ord("R"))){if(talent_respec()){fg_sfx("spell_upgrade");feedback_toast_add("Talente zurueckgesetzt - Punkte erstattet",make_color_rgb(242,206,120));}else fg_sfx("ui_back");}
    // move the map: W A S D, the mouse wheel, or drag with the mouse (below)
    p.x+=((keyboard_check(ord("D")) ? 1 : 0)-(keyboard_check(ord("A")) ? 1 : 0))*10;
    p.y+=((keyboard_check(ord("S")) ? 1 : 0)-(keyboard_check(ord("W")) ? 1 : 0))*10+(inside ? ((mouse_wheel_down() ? 1 : 0)-(mouse_wheel_up() ? 1 : 0))*70 : 0);
    var L=talent_menu_layout(),defs=talent_definitions();
    global.talent_hover="";global.talent_orb_hover=-1;global.talent_big_hover="";global.talent_big_hover_el=-1;
    if(inside && !(p.drag && p.moved>6)) {
        for(var i=0;i<array_length(defs);i++) {
            var d=defs[i];if(!talent_applies(d))continue;
            var np=talent_node_pos(L,d);
            if(point_distance(_mx,_my,np.x,np.y)<=L.node*.58)global.talent_hover=d.id;
        }
        for(var oi=0;oi<ELEMENT_COUNT;oi++){var orb=talent_orb_pos(L,oi);if(point_distance(_mx,_my,orb.x,orb.y)<=orb.r+4){global.talent_orb_hover=oi;global.talent_hover="";}}
        // large nodes: the node itself (tooltip) and its elemental versions (buy or switch)
        var bigs=talent_big_definitions(),big_els=talent_big_elements(),big_n=array_length(big_els);
        for(var i=0;i<array_length(bigs);i++) {
            var bd=bigs[i];if(!talent_applies(bd))continue;
            var bp=talent_big_pos(L,bd);
            if(point_distance(_mx,_my,bp.x,bp.y)<=L.node*.7){global.talent_big_hover=bd.id;global.talent_hover="";}
            for(var k=0;k<big_n;k++){var op=talent_big_orb_pos(L,bd,k,big_n);if(point_distance(_mx,_my,op.x,op.y)<=14){global.talent_big_hover=bd.id;global.talent_big_hover_el=big_els[k];global.talent_hover="";}}
        }
    }
    var on_node=global.talent_hover!="" || global.talent_big_hover!="" || global.talent_orb_hover>=0;
    // drag: the left button on free map space, or the right / middle button anywhere on the map
    if(inside && !p.drag && ((mouse_check_button_pressed(mb_left) && !on_node) || mouse_check_button_pressed(mb_right) || mouse_check_button_pressed(mb_middle))){p.drag=true;p.mx=_mx;p.my=_my;p.moved=0;}
    if(p.drag) {
        if(mouse_check_button(mb_left) || mouse_check_button(mb_right) || mouse_check_button(mb_middle)){p.x-=_mx-p.mx;p.y-=_my-p.my;p.moved+=abs(_mx-p.mx)+abs(_my-p.my);p.mx=_mx;p.my=_my;}
        else p.drag=false;
        return;
    }
    if(global.talent_mouse_armed && mouse_check_button_pressed(mb_left) && global.talent_big_hover!="" && global.talent_big_hover_el>=0) {
        var bid=global.talent_big_hover,bel=global.talent_big_hover_el,done=false;
        if(talent_big_owned(bid,bel))done=talent_big_set_active(bid,talent_big_active(bid)==bel ? -1 : bel);
        else done=talent_big_buy(bid,bel);
        fg_sfx(done ? "spell_upgrade" : "ui_back");
        if(done && instance_exists(ObjectPlayer))light_pulse(ObjectPlayer.x,ObjectPlayer.y-20,160,element_color(bel,1),.7,.3);
        global.talent_mouse_armed=false;
    }
    if(global.talent_mouse_armed && mouse_check_button_pressed(mb_left) && global.talent_hover!="") {
        if(talent_invest(global.talent_hover)){fg_sfx("spell_upgrade");if(instance_exists(ObjectPlayer))light_pulse(ObjectPlayer.x,ObjectPlayer.y-20,140,talent_tree_color(talent_find(global.talent_hover).tree),.6,.3);}
        else fg_sfx("ui_back");
        global.talent_mouse_armed=false;
    }
}
function talent_node_pos(_L,_def) {
    var base_x=_def.tree=="general" ? _L.g_x : _L.c_x,base_y=_L.g_y;
    var gap_y=min((_L.tree_h-70)/4.15,_L.node*2.1);
    return {x:base_x+_L.tree_w*(_def.col+.5)/3,y:base_y+50+_L.node*.6+_def.row*gap_y};
}
/// Elemental orbs (order 28.11.): large glowing orbs along the bottom of the general tree. Each shows one element: whether
/// it was discovered, the stock (number and fill level against the price of a version) and, for the large node of the
/// current class, whether its version is owned (pip) and active (white ring). Own design in the existing screen.
function talent_orbs_layout(_L) {
    // inside the general tree panel, below its last row (the class panel keeps its bottom for the large node)
    var x0=_L.g_x+14,x1=_L.g_x+_L.tree_w-14;
    return {x0:x0,x1:x1,y:_L.g_y+_L.tree_h-84,r:22,step:(x1-x0)/ELEMENT_COUNT};
}
function talent_orb_pos(_L,_i) {var o=talent_orbs_layout(_L);return {x:o.x0+o.step*(_i+.5),y:o.y,r:o.r};}
function talent_orbs_draw(_L,_t) {
    var o=talent_orbs_layout(_L),s=element_state(),core=talent_core_id(),act=core=="" ? -1 : talent_big_active(core);
    var bd=core=="" ? undefined : talent_big_find(core),price=is_struct(bd) ? bd.cost : 500,defs=element_definitions();
    draw_set_color(make_color_rgb(42,52,66));draw_line(o.x0-8,o.y-o.r-22,o.x1+8,o.y-o.r-22);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(make_color_rgb(214,190,140));draw_text_transformed(o.x0-8,o.y-o.r-42,"ELEMENTE",.9,.9,0);
    for(var i=0;i<ELEMENT_COUNT;i++) {
        var p=talent_orb_pos(_L,i),cx=round(p.x),cy=round(p.y),r=p.r,seen=s.seen[i],own=core!="" && talent_big_owned(core,i),on=act==i;
        var hover=variable_global_exists("talent_orb_hover") && global.talent_orb_hover==i;
        var can=core!="" && !own && defs[i].ready && talent_big_block_reason(core,i)=="";
        if(seen){gpu_set_blendmode(bm_add);draw_set_color(element_color(i,1));draw_set_alpha(.13+.05*sin(_t*2.4+i)+(on ? .1 : 0));draw_circle(cx,cy,r*1.55,false);gpu_set_blendmode(bm_normal);draw_set_alpha(1);}
        draw_set_color(make_color_rgb(8,11,17));draw_circle(cx,cy,r+5,false);
        draw_set_color(on ? c_white : (can ? merge_color(make_color_rgb(242,206,120),c_white,.2+.2*sin(_t*5)) : (seen ? merge_color(element_color(i,1),c_black,.3) : make_color_rgb(46,54,66))));draw_circle(cx,cy,r+3,false);
        draw_set_color(make_color_rgb(12,16,24));draw_circle(cx,cy,r,false);
        if(seen) {
            // fill level: the stock against the price of one version, drawn row by row inside the circle
            var fill=clamp(s.total[i]/max(1,price),0,1),top=cy+r-1-round((2*r-2)*fill);
            draw_set_color(element_color(i,0));
            for(var yy=cy+r-1;yy>=top;yy--){var hw=floor(sqrt(max(0,(r-1)*(r-1)-(yy-cy)*(yy-cy))));if(hw>0)draw_line(cx-hw,yy,cx+hw,yy);}
            if(fill>0 && fill<1){var hw2=floor(sqrt(max(0,(r-1)*(r-1)-(top-cy)*(top-cy))));draw_set_color(element_color(i,1));draw_line(cx-hw2,top,cx+hw2,top);}
            draw_set_alpha(.6);draw_set_color(element_color(i,2));draw_circle(cx-r*.42,cy-r*.44,max(2,r*.14),false);draw_set_alpha(1); // small glint
            var spr=element_sprite(i,true);if(spr>=0)draw_sprite_ext(spr,floor(_t*8+i*2) mod 6,cx,cy+2,1,1,0,c_white,1);
        } else {
            draw_set_halign(fa_center);draw_set_valign(fa_middle);draw_set_color(make_color_rgb(70,76,88));draw_text(cx,cy,"?");draw_set_valign(fa_top);
        }
        if(hover){draw_set_color(c_white);draw_set_alpha(.8);draw_circle(cx,cy,r+7,true);draw_set_alpha(1);}
        if(own){draw_set_color(make_color_rgb(8,11,17));draw_circle(cx+r*.74,cy-r*.74,6,false);draw_set_color(on ? c_white : element_color(i,1));draw_circle(cx+r*.74,cy-r*.74,4,false);}
        draw_set_halign(fa_center);draw_set_valign(fa_top);
        draw_set_color(seen ? make_color_rgb(226,236,232) : make_color_rgb(90,98,110));draw_text_transformed(cx,cy+r+8,seen ? string(s.total[i]) : "-",.95,.95,0);
        if(seen){draw_set_color(element_color(i,1));draw_text_transformed(cx,cy+r+25,defs[i].name,.64,.64,0);} // undiscovered orbs stay unnamed ("?"), the tooltip explains
    }
    draw_set_halign(fa_left);
}
function talent_orb_tooltip_draw(_L,_i) {
    var s=element_state(),p=talent_orb_pos(_L,_i),defs=element_definitions(),core=talent_core_id(),bd=core=="" ? undefined : talent_big_find(core);
    var title=s.seen[_i] ? defs[_i].name : "Unentdecktes Element",body="";
    if(!s.seen[_i])body="Noch kein Partikel dieses Elements gefunden.";
    else {
        body="Bestand: "+string(s.total[_i])+" Partikel"+(s.run[_i]>0 ? "  (in diesem Run +"+string(s.run[_i])+")" : "")+"\nPartikel geben Erfahrung und zaehlen dauerhaft fuer ihr Element.";
        if(is_struct(bd)) {
            body+="\n\n"+bd.name+": ";
            if(!defs[_i].ready)body+="fuer dieses Element gibt es noch keine Version.";
            else if(talent_big_owned(core,_i))body+=(talent_big_active(core)==_i ? "Version aktiv." : "Version erworben (am Knoten aktivieren).");
            else {var reason=talent_big_block_reason(core,_i);body+="Version kostet "+string(bd.cost)+"."+(reason=="" ? " Am Knoten erwerben." : " "+reason+".");}
        }
    }
    var w=min(320,_L.w*.3),tw=w-24,h=44+string_height_ext(body,18,tw),xx=clamp(p.x-w/2,8,_L.w-w-8),yy=clamp(p.y-p.r-h-14,8,_L.h-h-8);
    spell_ui_panel(xx,yy,w,h,false);draw_set_color(s.seen[_i] ? element_color(_i,1) : make_color_rgb(110,118,130));draw_rectangle(xx,yy,xx+w,yy+h,true);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_text(xx+12,yy+10,title);
    draw_set_color(c_white);draw_text_ext(xx+12,yy+34,body,18,tw);
}
/// Large node: centre a little above its grid cell so the row of elemental versions fits below it.
function talent_big_pos(_L,_d) {
    var gap_y=min((_L.tree_h-70)/4.15,_L.node*2.1);
    return {x:_L.c_x+_L.tree_w*(_d.col+.5)/3,y:_L.g_y+50+_L.node*.6+_d.row*gap_y-_L.node*.2};
}
function talent_big_orb_pos(_L,_d,_k,_n) {var p=talent_big_pos(_L,_d);return {x:p.x+(_k-(_n-1)/2)*31,y:p.y+_L.node};}
/// A large node is round and clearly bigger than the small ones; it glows in the colour of its active element.
/// Below it: one small orb per elemental version (dark = not owned, coloured = owned, white ring = active).
function talent_big_draw(_L,_d,_t) {
    var p=talent_big_pos(_L,_d),r=_L.node*.64,act=talent_big_active(_d.id),reached=talent_big_reached(_d.id),els=talent_big_elements(),n=array_length(els);
    var col=act>=0 ? element_color(act,1) : (reached ? make_color_rgb(214,190,140) : make_color_rgb(60,68,80));
    var hover=global.talent_big_hover==_d.id && global.talent_big_hover_el<0;
    if(act>=0){gpu_set_blendmode(bm_add);draw_set_color(element_color(act,1));draw_set_alpha(.2+.07*sin(_t*3));draw_circle(p.x,p.y,r*1.4,false);draw_set_alpha(.1);draw_circle(p.x,p.y,r*1.8,false);gpu_set_blendmode(bm_normal);draw_set_alpha(1);}
    draw_set_color(merge_color(col,c_black,.5));draw_circle(p.x,p.y,r+5,false);
    draw_set_color(col);draw_circle(p.x,p.y,r+3,false);
    draw_set_color(make_color_rgb(12,16,24));draw_circle(p.x,p.y,r,false);
    if(act>=0) {
        // the orb: deep colour, a lighter crescent and the particle of the element turning inside
        draw_set_color(element_color(act,0));draw_circle(p.x,p.y,r-3,false);
        draw_set_alpha(.45);draw_set_color(element_color(act,1));draw_circle(p.x-r*.2,p.y-r*.22,r*.52,false);draw_set_alpha(1);
        var spr=element_sprite(act,true);if(spr>=0)draw_sprite_ext(spr,floor(_t*8) mod 6,round(p.x),round(p.y)+2,2,2,0,c_white,1);
    } else {
        var ic=asset_get_index(_d.icon);
        if(sprite_exists(ic))draw_sprite_stretched_ext(ic,0,p.x-r*.62,p.y-r*.62,r*1.24,r*1.24,reached ? make_color_rgb(196,196,204) : make_color_rgb(70,74,84),reached ? .95 : .8);
    }
    if(hover){draw_set_color(c_white);draw_set_alpha(.8);draw_circle(p.x,p.y,r+8,true);draw_set_alpha(1);}
    for(var k=0;k<n;k++) {
        var el=els[k],op=talent_big_orb_pos(_L,_d,k,n),own=talent_big_owned(_d.id,el),on=act==el;
        var oh=global.talent_big_hover==_d.id && global.talent_big_hover_el==el,can=!own && talent_big_block_reason(_d.id,el)=="";
        draw_set_color(on ? c_white : (own ? element_color(el,1) : (can ? merge_color(make_color_rgb(242,206,120),c_white,.2+.2*sin(_t*5)) : make_color_rgb(54,62,74))));draw_circle(op.x,op.y,12,false);
        draw_set_color(own ? element_color(el,0) : make_color_rgb(14,18,26));draw_circle(op.x,op.y,10,false);
        var es=element_sprite(el,false);
        if(es>=0)draw_sprite_ext(es,own ? (floor(_t*8) mod 6) : 0,round(op.x),round(op.y)+1,1,1,0,own ? c_white : make_color_rgb(104,110,122),own ? 1 : .8);
        if(oh){draw_set_color(c_white);draw_set_alpha(.85);draw_circle(op.x,op.y,15,true);draw_set_alpha(1);}
    }
}
/// Tooltip of a large node (_el -1) or of one elemental version.
function talent_big_tooltip_draw(_L,_d,_el) {
    if(!is_struct(_d))return;
    var p=talent_big_pos(_L,_d),title=_d.name,sub="Grosser Knoten",body="",col=make_color_rgb(214,190,140);
    if(_el<0) {
        var act=talent_big_active(_d.id);
        body=_d.desc+"\n\n"+(act>=0 ? "Aktiv: "+weapon_element_def(act).title+" ("+element_name(act)+")" : "Keine Version aktiv.");
        if(!talent_big_reached(_d.id)){body+="\n\nVoraussetzungen:";for(var i=0;i<array_length(_d.req);i++){var r=_d.req[i],src=talent_find(r[0]);body+="\n"+(talent_rank(r[0])>=r[1] ? "[x] " : "[ ] ")+src.name+" Rang "+string(r[1]);}}
        else body+="\n\nDie Kugeln darunter sind die Elementarversionen: einmal mit Partikeln des Elements erwerben, danach frei wechseln.";
        if(act>=0)col=element_color(act,1);
    } else {
        var wd=weapon_element_def(_el),own=talent_big_owned(_d.id,_el);
        title=is_struct(wd) ? wd.title : element_name(_el);sub=element_name(_el)+"-Version | "+_d.name;col=element_color(_el,1);
        body=(is_struct(wd) ? wd.desc : "")+"\n\n";
        if(own)body+=talent_big_active(_d.id)==_el ? "Aktiv. Linksklick: abschalten." : "Erworben. Linksklick: aktivieren (kostenlos, sofort).";
        else {var reason=talent_big_block_reason(_d.id,_el);body+="Kosten: "+string(_d.cost)+" "+element_name(_el)+"-Partikel (Bestand: "+string(element_stock(_el))+")\n"+(reason=="" ? "Linksklick: dauerhaft erwerben" : reason);}
    }
    var w=min(330,_L.w*.32),tw=w-24,h=62+string_height_ext(body,18,tw);
    var xx=clamp(p.x-_L.node-w,8,_L.w-w-8),yy=clamp(p.y-h*.6,8,_L.h-h-8);
    spell_ui_panel(xx,yy,w,h,false);draw_set_color(col);draw_rectangle(xx,yy,xx+w,yy+h,true);
    draw_text(xx+12,yy+10,title);draw_set_color(make_color_rgb(170,182,196));
    draw_text_transformed(xx+12,yy+32,sub,.82,.82,0);
    draw_set_color(c_white);draw_text_ext(xx+12,yy+54,body,18,tw);
}
/// Talent tab: the map is drawn into a surface of the size of the tab (so it is cut off cleanly at its border), then
/// the header, the hints and the tooltips on top in GUI coordinates.
function talent_map_draw(_T) {
    var sw=max(8,round(_T.aw)),sh=max(8,round(_T.ah));
    if(!variable_global_exists("talent_map_surf"))global.talent_map_surf=-1;
    if(!surface_exists(global.talent_map_surf) || surface_get_width(global.talent_map_surf)!=sw || surface_get_height(global.talent_map_surf)!=sh) {
        if(surface_exists(global.talent_map_surf))surface_free(global.talent_map_surf);
        global.talent_map_surf=surface_create(sw,sh);
    }
    var L=talent_menu_layout(true),t=current_time/1000,p=talent_map_pan(),cls=talent_class_key();
    surface_set_target(global.talent_map_surf);
    draw_clear(make_color_rgb(8,11,19));
    gpu_set_colorwriteenable(true,true,true,false); // keep the surface opaque: translucent drawing must not punch holes into its alpha
    draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);
    // backdrop that moves with the map: a faint dot grid, larger marks every fifth dot, so dragging is felt
    var step=44,gx0=-(round(p.x) mod step),gy0=-(round(p.y) mod step),ci0=round(p.x) div step,cj0=round(p.y) div step;
    for(var gi=0;gx0+gi*step<sw;gi++)for(var gj=0;gy0+gj*step<sh;gj++) {
        var major=((gi+ci0) mod 5)==0 && ((gj+cj0) mod 5)==0;
        draw_set_alpha(major ? .5 : .22);draw_set_color(major ? make_color_rgb(96,112,140) : make_color_rgb(60,72,94));
        draw_rectangle(gx0+gi*step,gy0+gj*step,gx0+gi*step+(major ? 1 : 0),gy0+gj*step+(major ? 1 : 0),false);
    }
    draw_set_alpha(1);
    var trees=["general",cls];
    for(var tr=0;tr<2;tr++) {
        var tree=trees[tr],x0=tr==0 ? L.g_x : L.c_x,col=talent_tree_color(tree);
        talent_frame_panel(x0,L.g_y,L.tree_w,L.tree_h,col);
        draw_set_halign(fa_center);draw_set_color(col);draw_text_transformed(x0+L.tree_w/2,L.g_y+10,talent_tree_title(tree),1.15,1.15,0);
        var spent=0,sdefs=talent_definitions();
        for(var i=0;i<array_length(sdefs);i++)if(sdefs[i].tree==tree)spent+=talent_rank(sdefs[i].id);
        draw_set_color(make_color_rgb(128,141,155));draw_text_transformed(x0+L.tree_w/2,L.g_y+32,"investiert: "+string(spent),.8,.8,0);draw_set_halign(fa_left);
    }
    var defs=talent_definitions();
    // Connections first, so nodes cover the line ends.
    for(var i=0;i<array_length(defs);i++) {
        var d=defs[i];if(!talent_applies(d))continue;var b=talent_node_pos(L,d);
        for(var r=0;r<array_length(d.req);r++) {
            var src=talent_find(d.req[r][0]);if(!is_struct(src))continue;var a=talent_node_pos(L,src);
            var ok=talent_rank(src.id)>=d.req[r][1];
            draw_set_color(ok ? merge_color(talent_tree_color(d.tree),c_white,.15) : make_color_rgb(52,60,72));draw_set_alpha(ok ? .9 : .7);
            draw_line_width(a.x,a.y+L.node*.5,b.x,b.y-L.node*.5,ok ? 3 : 2);
            if(ok){draw_set_alpha(.35+.25*sin(t*3+i));draw_set_color(c_white);draw_line_width(a.x,a.y+L.node*.5,b.x,b.y-L.node*.5,1);}
            draw_set_alpha(1);
        }
    }
    for(var i=0;i<array_length(defs);i++){var d=defs[i];if(talent_applies(d))talent_node_draw(L,d,t);}
    talent_orbs_draw(L,t);
    // large nodes: connection from the requirement, then the node with its elemental versions
    var bigs=talent_big_definitions();
    for(var i=0;i<array_length(bigs);i++) {
        var bd=bigs[i];if(!talent_applies(bd))continue;var bp=talent_big_pos(L,bd);
        for(var rq=0;rq<array_length(bd.req);rq++) {
            var bsrc=talent_find(bd.req[rq][0]);if(!is_struct(bsrc))continue;var ba=talent_node_pos(L,bsrc),bok=talent_rank(bsrc.id)>=bd.req[rq][1] || talent_big_reached(bd.id);
            draw_set_color(bok ? make_color_rgb(214,190,140) : make_color_rgb(52,60,72));draw_set_alpha(bok ? .9 : .7);
            draw_line_width(ba.x,ba.y+L.node*.5,bp.x,bp.y-L.node*.66,bok ? 3 : 2);draw_set_alpha(1);
        }
        talent_big_draw(L,bd,t);
    }
    draw_set_alpha(1);draw_set_color(c_white);gpu_set_colorwriteenable(true,true,true,true);
    surface_reset_target();
    draw_set_alpha(1);draw_set_color(c_white);draw_surface(global.talent_map_surf,_T.ax,_T.ay);
    // header strip and hints over the map
    var pts=global.talent_points,cls_name=cls=="Mage" ? "Arkanistin" : (cls=="Ranger" ? "Waldlaeufer" : "Schwertmeister");
    draw_set_alpha(.82);draw_set_color(make_color_rgb(7,10,17));draw_rectangle(_T.ax+1,_T.ay+1,_T.ax+_T.aw-1,_T.ay+26,false);draw_rectangle(_T.ax+1,_T.ay+_T.ah-24,_T.ax+_T.aw-1,_T.ay+_T.ah-1,false);draw_set_alpha(1);
    draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_top);
    draw_set_color(make_color_rgb(170,186,199));draw_text(_T.ax+12,_T.ay+6,cls_name+" | Stufe "+string(global.current_level));
    draw_set_halign(fa_right);draw_set_color(pts>0 ? merge_color(make_color_rgb(242,206,120),c_white,.25+.25*sin(t*5)) : make_color_rgb(140,152,166));
    draw_text(_T.ax+_T.aw-12,_T.ay+6,"Talentpunkte: "+string(pts)+(talent_persistent() ? "  (dauerhaft: "+string(global.talent_points_meta)+")" : ""));
    draw_set_halign(fa_left);draw_set_color(make_color_rgb(128,141,155));
    var cfg=talent_config();
    draw_text_transformed(_T.ax+12,_T.ay+_T.ah-19,"Karte ziehen: Maus, Mausrad, W A S D   |   Linksklick: investieren   |   [R] zuruecksetzen   |   Punkte ab Stufe "+string(cfg.first_point_level)+" alle "+string(cfg.level_interval)+" Stufen und je Hauptboss",.8,.8,0);
    // small arrows where more of the map lies beyond the border
    draw_set_color(make_color_rgb(239,211,158));draw_set_alpha(.55+.25*sin(t*4));
    var mxr=max(0,L.map_w-_T.aw),myr=max(0,L.map_h-_T.ah),ccx=_T.ax+_T.aw/2,ccy=_T.ay+_T.ah/2;
    if(p.x<mxr-2)draw_triangle(_T.ax+_T.aw-6,ccy,_T.ax+_T.aw-14,ccy-8,_T.ax+_T.aw-14,ccy+8,false);
    if(p.x>2)draw_triangle(_T.ax+6,ccy,_T.ax+14,ccy-8,_T.ax+14,ccy+8,false);
    if(p.y<myr-2)draw_triangle(ccx,_T.ay+_T.ah-28,ccx-8,_T.ay+_T.ah-36,ccx+8,_T.ay+_T.ah-36,false);
    if(p.y>2)draw_triangle(ccx,_T.ay+30,ccx-8,_T.ay+38,ccx+8,_T.ay+38,false);
    draw_set_alpha(1);
    // tooltips in GUI coordinates (not cut off by the map)
    var G=talent_menu_layout();
    if(variable_global_exists("talent_big_hover") && global.talent_big_hover!="")talent_big_tooltip_draw(G,talent_big_find(global.talent_big_hover),global.talent_big_hover_el);
    else if(variable_global_exists("talent_orb_hover") && global.talent_orb_hover>=0)talent_orb_tooltip_draw(G,global.talent_orb_hover);
    else if(variable_global_exists("talent_hover") && global.talent_hover!="")talent_tooltip_draw(G,talent_find(global.talent_hover));
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
function talent_frame_panel(_x,_y,_w,_h,_accent) {
    draw_set_alpha(.82);draw_set_color(make_color_rgb(13,18,28));draw_rectangle(_x,_y,_x+_w,_y+_h,false);draw_set_alpha(1);
    draw_set_color(make_color_rgb(42,52,66));draw_rectangle(_x+3,_y+3,_x+_w-3,_y+_h-3,true);
    draw_set_color(merge_color(_accent,make_color_rgb(20,24,32),.55));draw_rectangle(_x,_y,_x+_w,_y+_h,true);
    // pixel corner ornaments
    draw_set_color(_accent);
    var c=[[_x,_y,1,1],[_x+_w,_y,-1,1],[_x,_y+_h,1,-1],[_x+_w,_y+_h,-1,-1]];
    for(var i=0;i<4;i++){var q=c[i];draw_rectangle(q[0],q[1],q[0]+q[2]*9,q[1]+q[3]*2,false);draw_rectangle(q[0],q[1],q[0]+q[2]*2,q[1]+q[3]*9,false);}
}
function talent_node_draw(_L,_d,_t) {
    var p=talent_node_pos(_L,_d),s=_L.node,half=s/2,rank=talent_rank(_d.id),col=talent_tree_color(_d.tree);
    var met=talent_requirements_met(_d.id),avail=met && rank<_d.max && global.talent_points>0,maxed=rank>=_d.max,hover=global.talent_hover==_d.id;
    var cap=array_length(_d.req)>=2;
    // glow
    if(rank>0 || avail){gpu_set_blendmode(bm_add);draw_set_color(col);draw_set_alpha((maxed ? .22 : .12)+(avail ? .10*sin(_t*4)+.1 : 0));draw_circle(p.x,p.y,half*1.25,false);gpu_set_blendmode(bm_normal);draw_set_alpha(1);}
    // frame: capstones are diamonds, others rounded squares
    var bg=make_color_rgb(16,21,31),edge=maxed ? merge_color(col,c_white,.35) : (rank>0 ? col : (avail ? merge_color(make_color_rgb(242,206,120),c_white,.2+.2*sin(_t*5)) : (met ? make_color_rgb(94,108,124) : make_color_rgb(48,56,68))));
    if(cap) {
        draw_set_color(edge);draw_triangle(p.x,p.y-half-4,p.x+half+4,p.y,p.x,p.y+half+4,false);draw_triangle(p.x,p.y-half-4,p.x-half-4,p.y,p.x,p.y+half+4,false);
        draw_set_color(bg);draw_triangle(p.x,p.y-half+1,p.x+half-1,p.y,p.x,p.y+half-1,false);draw_triangle(p.x,p.y-half+1,p.x-half+1,p.y,p.x,p.y+half-1,false);
    } else {
        draw_set_color(edge);draw_roundrect_ext(p.x-half-2,p.y-half-2,p.x+half+2,p.y+half+2,9,9,false);
        draw_set_color(bg);draw_roundrect_ext(p.x-half+1,p.y-half+1,p.x+half-1,p.y+half-1,7,7,false);
    }
    var spr=asset_get_index(_d.icon),isz=cap ? s*.62 : s*.74;
    if(sprite_exists(spr))draw_sprite_stretched_ext(spr,0,p.x-isz/2,p.y-isz/2,isz,isz,rank>0 || avail ? c_white : (met ? make_color_rgb(150,156,166) : make_color_rgb(70,74,84)),rank>0 || avail ? 1 : .85);
    if(!met){draw_set_color(make_color_rgb(20,24,32));draw_rectangle(p.x+half-11,p.y+half-12,p.x+half-2,p.y+half-3,false);draw_set_color(make_color_rgb(150,160,172));draw_rectangle(p.x+half-10,p.y+half-8,p.x+half-3,p.y+half-4,false);draw_circle(p.x+half-6.5,p.y+half-9,2.4,true);}
    if(hover){draw_set_color(c_white);draw_set_alpha(.8);draw_rectangle(p.x-half-4,p.y-half-4,p.x+half+4,p.y+half+4,true);draw_set_alpha(1);}
    // rank pips
    for(var k=0;k<_d.max;k++) {
        var px=p.x+(k-(_d.max-1)/2)*9,py=p.y+half+(cap ? 10 : 8);
        draw_set_color(make_color_rgb(10,13,19));draw_circle(px,py,3.6,false);
        draw_set_color(k<rank ? merge_color(col,c_white,.2) : make_color_rgb(46,54,66));draw_circle(px,py,2.5,false);
    }
}
function talent_tooltip_draw(_L,_d) {
    if(!is_struct(_d))return;
    var rank=talent_rank(_d.id),col=talent_tree_color(_d.tree),body="";
    body+=(rank>0 ? "Aktuell: "+talent_effect_text(_d,rank) : "Wirkung: "+talent_effect_text(_d,1));
    if(rank>0 && rank<_d.max)body+="\nNaechster Rang: "+talent_effect_text(_d,rank+1);
    if(array_length(_d.req)>0) {
        body+="\n\nVoraussetzungen:";
        for(var i=0;i<array_length(_d.req);i++){var r=_d.req[i],src=talent_find(r[0]);body+="\n"+(talent_rank(r[0])>=r[1] ? "[x] " : "[ ] ")+src.name+" Rang "+string(r[1]);}
    }
    var reason=talent_block_reason(_d.id);
    body+="\n\n"+(reason=="" ? "Linksklick: Punkt investieren" : reason);
    var w=min(330,_L.w*.32),tw=w-24,h=62+string_height_ext(body,18,tw);
    var p=talent_node_pos(_L,_d),xx=clamp(p.x+_L.node*.75,8,_L.w-w-8),yy=clamp(p.y-30,8,_L.h-h-8);
    if(xx<p.x && xx+w>p.x-_L.node)xx=clamp(p.x-_L.node*.75-w,8,_L.w-w-8);
    spell_ui_panel(xx,yy,w,h,false);draw_set_color(col);draw_rectangle(xx,yy,xx+w,yy+h,true);
    draw_text(xx+12,yy+10,_d.name);draw_set_color(make_color_rgb(170,182,196));
    draw_text_transformed(xx+12,yy+32,"Rang "+string(rank)+" / "+string(_d.max)+(array_length(_d.req)>=2 ? "  |  Meistertalent" : ""),.82,.82,0);
    draw_set_color(c_white);draw_text_ext(xx+12,yy+54,body,18,tw);
}
/// Deterministic point spending for automated bots (QA simulations): class tree first, then the general tree,
/// always the first affordable node in definition order. Players use the character screen instead.
function talent_bot_invest() {
    var defs=talent_definitions(),guard=0;
    while(global.talent_points>0 && guard<64) {
        guard++;var done=false;
        for(var pass=0;pass<2 && !done;pass++)for(var i=0;i<array_length(defs) && !done;i++) {
            var d=defs[i];if((pass==0)==(d.tree=="general"))continue;
            if(talent_block_reason(d.id)=="")done=talent_invest(d.id);
        }
        if(!done)break;
    }
}
/// HUD hint while talent points are unspent.
function talent_hud_draw() {
    if(!variable_global_exists("talent_points") || global.talent_points<=0)return;
    var gh=display_get_gui_height(),pulse=.55+.45*sin(current_time/180);
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    draw_set_color(merge_color(make_color_rgb(242,206,120),c_white,pulse*.3+(global.talent_flash>0 ? .3 : 0)));
    draw_text(96,gh-31,"Talentpunkte: "+string(global.talent_points)+"  [T]");
    draw_set_color(c_white);
}
