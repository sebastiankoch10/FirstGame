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
        // Auto-hit path (order 29.11.): hit 1 is free, hits 2-4 cost one point each; afterwards the element node opens.
        {id:"s_hit2",tree:"Sword",name:"Zweiter Hieb",icon:"icon_v2_116",col:0,row:0,max:1,req:[],fx:{weapon_hit:1},hit:2,desc:"Auto-Hit 2: Die Schwertkette schlaegt ein zweites Mal zu."},
        {id:"s_hit3",tree:"Sword",name:"Dritter Hieb",icon:"icon_v2_104",col:0,row:0,max:1,req:[["s_hit2",1]],fx:{weapon_hit:1},hit:3,desc:"Auto-Hit 3: Die Kette endet in einem schweren dritten Hieb."},
        {id:"s_hit4",tree:"Sword",name:"Rundumhieb",icon:"icon_v2_109",col:0,row:0,max:1,req:[["s_hit3",1]],fx:{weapon_hit:1},hit:4,desc:"Auto-Hit 4: Der dritte Hieb wird zum Rundumhieb (360 Grad). Danach oeffnet sich die Elementarklinge."},
        {id:"s_edge",tree:"Sword",name:"Klingenschaerfe",icon:"icon_v2_116",col:0,row:0,max:3,req:[],fx:{sword_dmg_pct:.06},desc:"Schwertkette +{sword_dmg_pct}% Schaden."},
        {id:"s_reach",tree:"Sword",name:"Weiter Schwung",icon:"icon_v2_209",col:1,row:0,max:3,req:[],fx:{sword_reach_pct:.06},desc:"Schwerthiebe +{sword_reach_pct}% Reichweite."},
        {id:"s_rhythm",tree:"Sword",name:"Kampfrhythmus",icon:"icon_v2_204",col:2,row:0,max:3,req:[],fx:{haste:.04},desc:"+{haste}% Angriffstempo der Startwaffe."},
        {id:"s_wave",tree:"Sword",name:"Wellenfinale",icon:"icon_v2_104",col:0,row:1,max:2,req:[["s_edge",2],["s_hit3",1]],fx:{sword_wave:.35},desc:"Der dritte Hieb loest eine Druckwelle (Radius 95) mit {sword_wave}% Schaden aus."},
        {id:"s_charge",tree:"Sword",name:"Sturmangriff",icon:"icon_v2_203",col:2,row:1,max:2,req:[["s_rhythm",2]],fx:{sword_charge:.2},desc:"Nach einer Ausweichrolle: naechste Schwertkette innerhalb 1,5 s +{sword_charge}% Schaden."},
        {id:"s_stance",tree:"Sword",name:"Eiserne Haltung",icon:"icon_v2_201",col:1,row:1,max:2,req:[["s_reach",1]],fx:{armor:.5},desc:"+{armor} flache Ruestung."},
        {id:"s_blood",tree:"Sword",name:"Blutrausch",icon:"icon_v2_106",col:0,row:2,max:2,req:[["s_wave",1]],fx:{sword_leech:2},desc:"Ein Finale, das mindestens einen Gegner erreicht, heilt {sword_leech} Leben."},
        // ---------- Arkanistin: langsame, starke Kombos, grosse Effekte ----------
        {id:"m_hit2",tree:"Mage",name:"Sternensichel",icon:"icon_v2_209",col:0,row:0,max:1,req:[],fx:{weapon_hit:1},hit:2,desc:"Auto-Hit 2: Eine Sichel schneidet durch alle Gegner vor dir."},
        {id:"m_hit3",tree:"Mage",name:"Glyphenkreis",icon:"icon_v2_115",col:0,row:0,max:1,req:[["m_hit2",1]],fx:{weapon_hit:1},hit:3,desc:"Auto-Hit 3: Ein Glyphenkreis entlaedt sich unter dem Ziel."},
        {id:"m_hit4",tree:"Mage",name:"Sternenorb",icon:"icon_v2_113",col:0,row:0,max:1,req:[["m_hit3",1]],fx:{weapon_hit:1},hit:4,desc:"Auto-Hit 4: Jeder vierte Angriff entfesselt den Sternenorb. Danach oeffnet sich der Elementarstab."},
        {id:"m_power",tree:"Mage",name:"Arkane Macht",icon:"icon_v2_202",col:0,row:0,max:3,req:[],fx:{power:1},desc:"+{power} Power (Startwaffe und Zauber)."},
        {id:"m_glyph",tree:"Mage",name:"Weite Glyphen",icon:"icon_v2_209",col:1,row:0,max:3,req:[],fx:{area_pct:.05},desc:"+{area_pct}% Wirkflaeche."},
        {id:"m_ward",tree:"Mage",name:"Arkaner Schild",icon:"icon_v2_201",col:2,row:0,max:2,req:[],fx:{dr:.04},desc:"{dr}% weniger Schaden (Gesamtgrenze 60%)."},
        {id:"m_star",tree:"Mage",name:"Sternenkunde",icon:"icon_v2_113",col:0,row:1,max:2,req:[["m_power",2],["m_hit4",1]],fx:{mage_star:.12},desc:"Sternenorb (Kombo 4): +{mage_star}% Radius und Schaden."},
        {id:"m_flow",tree:"Mage",name:"Zauberfluss",icon:"icon_v2_210",col:1,row:1,max:3,req:[["m_glyph",1]],fx:{cdr_pct:.03},desc:"Zauber-Abklingzeiten -{cdr_pct}%."},
        {id:"m_frost",tree:"Mage",name:"Bannkreis",icon:"icon_v2_115",col:2,row:1,max:2,req:[["m_glyph",2],["m_hit3",1]],fx:{mage_slow:1.2},desc:"Der Magiekreis (Kombo 3) verlangsamt Gegner {mage_slow} s um 30%."},
        {id:"m_elem",tree:"Mage",name:"Elementarfokus",icon:"icon_v2_211",col:1,row:2,max:3,req:[["m_flow",2]],fx:{elem_pct:.05},desc:"+{elem_pct}% Feuer-, Kaelte- und Blitzbonus."},
        {id:"m_nova",tree:"Mage",name:"Supernova",icon:"icon_v2_118",col:1,row:3,max:1,req:[["m_star",2],["m_elem",1]],fx:{mage_nova:1},desc:"Die Sternen-Implosion zieht normale Gegner an und explodiert ein zweites Mal (50% Schaden)."},
        // ---------- Waldlaeufer: schnelle Schuesse, Salven, Pfeilhagel ----------
        {id:"r_hit2",tree:"Ranger",name:"Dreierschuss",icon:"icon_v2_105",col:0,row:0,max:1,req:[],fx:{weapon_hit:1},hit:2,desc:"Auto-Hit 2: Der dritte Pfeil der Folge wird zur Dreiersalve."},
        {id:"r_hit3",tree:"Ranger",name:"Fuenferfaecher",icon:"icon_v2_108",col:0,row:0,max:1,req:[["r_hit2",1]],fx:{weapon_hit:1},hit:3,desc:"Auto-Hit 3: Der neunte Pfeil wird zum Faecher aus fuenf Pfeilen."},
        {id:"r_hit4",tree:"Ranger",name:"Pfeilhagel",icon:"icon_v2_113",col:0,row:0,max:1,req:[["r_hit3",1]],fx:{weapon_hit:1},hit:4,desc:"Auto-Hit 4: Die Folge endet im Pfeilhagel. Danach oeffnet sich die Elementarsehne."},
        {id:"r_tips",tree:"Ranger",name:"Scharfe Spitzen",icon:"icon_v2_108",col:0,row:0,max:3,req:[],fx:{ranger_dmg_pct:.08},desc:"Pfeile +{ranger_dmg_pct}% Schaden."},
        {id:"r_string",tree:"Ranger",name:"Schnelle Sehne",icon:"icon_v2_204",col:1,row:0,max:3,req:[],fx:{haste:.04},desc:"+{haste}% Angriffstempo der Startwaffe."},
        {id:"r_eye",tree:"Ranger",name:"Falkenauge",icon:"icon_v2_208",col:2,row:0,max:2,req:[],fx:{range_pct:.1},desc:"+{range_pct}% Reichweite der Startwaffe."},
        {id:"r_volley",tree:"Ranger",name:"Breite Salve",icon:"icon_v2_105",col:1,row:1,max:2,req:[["r_string",2],["r_hit2",1]],fx:{ranger_volley:1},desc:"Drei- und Fuenf-Pfeil-Salven: +{ranger_volley} Pfeil."},
        {id:"r_rain",tree:"Ranger",name:"Dichter Hagel",icon:"icon_v2_113",col:0,row:1,max:2,req:[["r_tips",2],["r_hit4",1]],fx:{ranger_rain:1},desc:"Pfeilhagel: +{ranger_rain} Einschlagwelle."},
        {id:"r_hunt",tree:"Ranger",name:"Jaegerinstinkt",icon:"icon_v2_203",col:2,row:1,max:3,req:[["r_eye",1]],fx:{move_pct:.03},desc:"+{move_pct}% Bewegungstempo."},
        {id:"r_crit",tree:"Ranger",name:"Praezision",icon:"icon_v2_207",col:2,row:2,max:3,req:[["r_hunt",1]],fx:{crit:.03},desc:"+{crit}% kritische Trefferchance."},
        {id:"r_quiver",tree:"Ranger",name:"Sturmkoecher",icon:"icon_v2_116",col:1,row:3,max:1,req:[["r_volley",1],["r_rain",1]],fx:{ranger_quiver:1},desc:"Jeder Pfeilhagel feuert zusaetzlich einen Faecher aus sieben Pfeilen."}
    ];
    return defs;
}
/// Auto hits the class weapon plays (order 29.11.2026): 1 + the bought hits of the auto-hit path, up to 4. The legacy
/// mode of the suites "regression" and "classes" keeps the full sequence of before.
function weapon_hits_unlocked() {
    if(variable_global_exists("spell_legacy_mode") && global.spell_legacy_mode)return 4;
    return clamp(1+round(talent_stat("weapon_hit")),1,4);
}
/// Area of a node on the talent field (order 29.11.2026, layout of Codex): Kampf, Magie, Bewegung, Ueberleben.
function talent_area(_id) {
    static map={
        g_vigor:"survive",g_hide:"survive",g_mend:"survive",g_last:"survive",
        g_stride:"move",g_breath:"move",g_leap:"move",g_roll:"move",g_scav:"move",
        g_focus:"magic",g_luck:"magic",
        s_edge:"fight",s_reach:"fight",s_rhythm:"fight",s_wave:"fight",s_blood:"survive",s_charge:"move",s_stance:"survive",
        m_power:"magic",m_glyph:"magic",m_ward:"survive",m_star:"fight",m_flow:"magic",m_frost:"fight",m_elem:"magic",m_nova:"fight",
        r_tips:"fight",r_string:"fight",r_eye:"fight",r_volley:"fight",r_rain:"fight",r_hunt:"move",r_crit:"magic",r_quiver:"fight"};
    if(variable_struct_exists(map,_id))return map[$ _id];
    return "fight"; // the auto-hit path and the element nodes
}
/// Large nodes (user order 28.11.2026): ONE node that can take any element; there are no separate fire, ice or lightning
/// nodes. Small nodes (talent_definitions) cost talent points; a version of a large node is bought once with particles of
/// its element (scripts/elements) and is owned for ever. Exactly one owned version is active, switching is free.
/// col/row place the node in the class tree. cost is a new, untested design value.
function talent_big_nodes() {return talent_big_definitions();}
function talent_big_definitions() {
    static defs=[
        {id:"s_core",tree:"Sword",name:"Elementarklinge",icon:"icon_v2_116",col:2,row:3,req:[["s_hit4",1]],cost:500,kind:"weapon",
         desc:"Grosser Knoten. Verleiht der Klinge ein Element und veraendert damit, wie die Schwertkette wirkt."},
        {id:"m_core",tree:"Mage",name:"Elementarstab",icon:"icon_v2_211",col:2,row:3,req:[["m_hit4",1]],cost:500,kind:"weapon",
         desc:"Grosser Knoten. Verleiht dem Sternenstab ein Element und veraendert damit, wie die Stabkombo wirkt."},
        {id:"r_core",tree:"Ranger",name:"Elementarsehne",icon:"icon_v2_108",col:2,row:3,req:[["r_hit4",1]],cost:500,kind:"weapon",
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
function talent_stat(_key) {
    if(!variable_global_exists("talent_cache"))return 0;
    return variable_struct_exists(global.talent_cache,_key) ? global.talent_cache[$ _key] : 0;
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
    pause_tab_set(PAUSE_TAB_TALENTS);global.talent_menu_active=true;global.talent_mouse_armed=false;global.talent_hover="";equipment_drag_cancel();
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
        if(menu){if(pause_tab_get()==PAUSE_TAB_TALENTS)talent_menu_close();else pause_tab_set(PAUSE_TAB_TALENTS);return true;}
    }
    // Escape first puts down an item that is being dragged, a second Escape closes the menu
    if(menu && keyboard_check_pressed(vk_escape) && variable_global_exists("eq_drag") && is_struct(global.eq_drag)){equipment_drag_cancel();fg_sfx("ui_back");return true;}
    if(menu && keyboard_check_pressed(vk_escape) && pause_tab_get()==PAUSE_TAB_TALENTS && tv3_state().radial!=""){tv3_state().radial="";fg_sfx("ui_back");return true;} // Escape closes the element ring first
    return false;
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
/// Deterministic point spending for automated bots (QA simulations): class tree first, then the general tree,
/// always the first affordable node in definition order. Players use the character screen instead.
function talent_bot_invest() {
    var defs=talent_definitions(),guard=0;
    while(global.talent_points>0 && guard<64) {
        guard++;var done=false;
        for(var pass=0;pass<3 && !done;pass++)for(var i=0;i<array_length(defs) && !done;i++) {
            var d=defs[i],hit=variable_struct_exists(d,"hit");
            if(pass==0 && !hit)continue;                       // auto-hit path first
            if(pass>0 && (pass==1)==(d.tree=="general"))continue;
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
