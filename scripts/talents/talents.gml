/// Talent trees: a data-driven system separate from the six active / six passive spell slots.
/// No earlier talent specification existed in the project or the Codex prompts (see docs/_archive/berichte/DEVELOPMENT_PROGRESS.md);
/// point sources and persistence are therefore configuration values, not hard-wired rules.
function talent_config() {
    static cfg={
        first_point_level:2,   // first talent point at player level 2 ... (until 27.11.: 4 and every 4; levels are about
        level_interval:2,      // ... half as many since 28.11., so the pace of talent points per minute stays the same)
        boss_points:1,         // per defeated main boss (minibosses: miniboss_points)
        miniboss_points:0,
        persistent:true        // true (user decision 25.11.2026): ranks persist per class between runs, in the file of the
                               // save game (scripts/savegame). Only in the real game; renamed test/simulation builds stay per run.
    };
    return cfg;
}
/// tree: "general" for every class, otherwise the class key. col/row place the node in a 3 x 4 grid.
/// fx: per-rank values read through talent_stat(key). req: [[talent_id, minimum_rank], ...].
function talent_definitions() {
    static defs=undefined;
    if(!is_undefined(defs))return defs;
    defs=[
        // ---------- Allgemein ----------
        {id:"g_vigor",tree:"general",name:"Zaehigkeit",icon:"icon_v2_205",col:0,row:0,max:3,req:[],fx:{max_hp:6},desc:"+{max_hp} maximales Leben."},
        {id:"g_stride",tree:"general",name:"Leichtfuessig",icon:"icon_v2_203",col:1,row:0,max:3,req:[],fx:{move_pct:.03},desc:"+{move_pct}% Bewegungstempo."},
        {id:"g_scav",tree:"general",name:"Sammlerblick",icon:"icon_v2_216",col:2,row:0,max:2,req:[],fx:{pickup:12},desc:"+{pickup} Pixel Sammelradius."},
        {id:"g_hide",tree:"general",name:"Schutzhaut",icon:"icon_v2_214",col:0,row:1,max:3,req:[["g_vigor",2]],fx:{armor:.4},desc:"+{armor} flache Ruestung (Abzug je Treffer)."},
        {id:"g_breath",tree:"general",name:"Zweiter Atem",icon:"icon_v2_204",col:1,row:1,max:3,req:[["g_stride",2]],fx:{dodge_cd:.1},desc:"Ausweichrolle {dodge_cd} s schneller wieder bereit."},
        {id:"g_focus",tree:"general",name:"Konzentration",icon:"icon_v2_210",col:2,row:1,max:3,req:[["g_scav",1]],fx:{cdr_pct:.02},desc:"Zauber-Abklingzeiten -{cdr_pct}%."},
        {id:"g_mend",tree:"general",name:"Lebenskraft",icon:"icon_v2_215",col:0,row:2,max:2,req:[["g_hide",1]],fx:{regen:.15},desc:"+{regen} Leben pro Sekunde."},
        {id:"g_luck",tree:"general",name:"Glueckstreffer",icon:"icon_v2_207",col:2,row:2,max:3,req:[["g_focus",2]],fx:{crit:.02},desc:"+{crit}% kritische Trefferchance."},
        // Movement (order 28.11.): jump and dodge improve through talents, not at a point in the run. New, untested values.
        {id:"g_leap",tree:"general",name:"Weiter Sprung",icon:"icon_v2_203",col:0,row:3,max:3,req:[["g_breath",1]],fx:{jump_pct:.06,land_pct:.08},desc:"+{jump_pct}% Sprungweite. Erholung nach Landung und Rolle {land_pct}% kuerzer."},
        {id:"g_roll",tree:"general",name:"Gewandte Rolle",icon:"icon_v2_204",col:2,row:3,max:3,req:[["g_breath",1]],fx:{dodge_pct:.06},desc:"+{dodge_pct}% Ausweichdistanz."},
        // ---------- Schwertmeister: Nahkampf, Bewegung, kontrollierte Flaechen ----------
        {id:"s_edge",tree:"Sword",name:"Klingenschaerfe",icon:"icon_v2_116",col:0,row:0,max:3,req:[],fx:{sword_dmg_pct:.06},desc:"Schwertkette +{sword_dmg_pct}% Schaden."},
        // Large nodes (order 29.11.2026, second version): the only nodes that change the auto hit and the only ones that take
        // an element (bought with particles, scripts/elements). They cost talent points like every node.
        {id:"s_core",tree:"Sword",big:true,name:"Klingenfolge",icon:"icon_v2_116",col:1,row:0,max:2,req:[["s_edge",2]],fx:{weapon_hit:1},cost:500,hits:[2,3],desc:"Grosser Knoten. Jeder Rang gibt einen weiteren Auto-Hit: erst den Rueckhieb, dann den schweren dritten Hieb."},
        {id:"s_reach",tree:"Sword",name:"Weiter Schwung",icon:"icon_v2_209",col:1,row:0,max:3,req:[],fx:{sword_reach_pct:.06},desc:"Schwerthiebe +{sword_reach_pct}% Reichweite."},
        {id:"s_rhythm",tree:"Sword",name:"Kampfrhythmus",icon:"icon_v2_204",col:2,row:0,max:3,req:[],fx:{haste:.04},desc:"+{haste}% Angriffstempo der Startwaffe."},
        {id:"s_flow",tree:"Sword",big:true,name:"Klingensturm",icon:"icon_v2_109",col:2,row:0,max:1,req:[["s_core",2],["s_rhythm",3]],fx:{weapon_flow:1},cost:500,hits:[4,5,6],desc:"Grosser Knoten. Auto-Hits 4 bis 6: Rundumhieb, Wellenhieb, Sturmfinale. Ohne Schaden wiederholen sich 4-5-6. Nimmst du Schaden, beginnt die Folge wieder bei 1."},
        {id:"s_stance",tree:"Sword",name:"Eiserne Haltung",icon:"icon_v2_201",col:1,row:1,max:2,req:[["s_reach",1]],fx:{armor:.5},desc:"+{armor} flache Ruestung."},
        // ---------- Arkanistin: langsame, starke Kombos, grosse Effekte ----------
        {id:"m_power",tree:"Mage",name:"Arkane Macht",icon:"icon_v2_202",col:0,row:0,max:3,req:[],fx:{power:1},desc:"+{power} Power (Startwaffe und Zauber)."},
        {id:"m_core",tree:"Mage",big:true,name:"Sternenfolge",icon:"icon_v2_211",col:1,row:0,max:2,req:[["m_power",2]],fx:{weapon_hit:1},cost:500,hits:[2,3],desc:"Grosser Knoten. Jeder Rang gibt einen weiteren Auto-Hit: erst die Sternensichel, dann den Glyphenkreis."},
        {id:"m_glyph",tree:"Mage",name:"Weite Glyphen",icon:"icon_v2_209",col:1,row:0,max:3,req:[],fx:{area_pct:.05},desc:"+{area_pct}% Wirkflaeche."},
        {id:"m_flow",tree:"Mage",big:true,name:"Sternensturm",icon:"icon_v2_113",col:2,row:0,max:1,req:[["m_core",2],["m_glyph",3]],fx:{weapon_flow:1},cost:500,hits:[4,5,6],desc:"Grosser Knoten. Auto-Hits 4 bis 6: Sternenorb, Sternenfaecher, Supernova. Ohne Schaden wiederholen sich 4-5-6. Nimmst du Schaden, beginnt die Folge wieder bei 1."},
        {id:"m_ward",tree:"Mage",name:"Arkaner Schild",icon:"icon_v2_201",col:2,row:0,max:2,req:[],fx:{dr:.04},desc:"{dr}% weniger Schaden (Gesamtgrenze 60%)."},
        {id:"m_flow_cd",tree:"Mage",name:"Zauberfluss",icon:"icon_v2_210",col:1,row:1,max:3,req:[["m_glyph",1]],fx:{cdr_pct:.03},desc:"Zauber-Abklingzeiten -{cdr_pct}%."},
        {id:"m_elem",tree:"Mage",name:"Elementarfokus",icon:"icon_v2_211",col:1,row:2,max:3,req:[["m_flow_cd",2]],fx:{elem_pct:.05},desc:"+{elem_pct}% Feuer-, Kaelte- und Blitzbonus."},
        // ---------- Waldlaeufer: schnelle Schuesse, Salven, Pfeilhagel ----------
        {id:"r_tips",tree:"Ranger",name:"Scharfe Spitzen",icon:"icon_v2_108",col:0,row:0,max:3,req:[],fx:{ranger_dmg_pct:.08},desc:"Pfeile +{ranger_dmg_pct}% Schaden."},
        {id:"r_core",tree:"Ranger",big:true,name:"Pfeilfolge",icon:"icon_v2_108",col:1,row:0,max:2,req:[["r_tips",2]],fx:{weapon_hit:1},cost:500,hits:[2,3],desc:"Grosser Knoten. Jeder Rang gibt einen weiteren Auto-Hit: erst den Dreierschuss, dann den Fuenferfaecher."},
        {id:"r_string",tree:"Ranger",name:"Schnelle Sehne",icon:"icon_v2_204",col:1,row:0,max:3,req:[],fx:{haste:.04},desc:"+{haste}% Angriffstempo der Startwaffe."},
        {id:"r_flow",tree:"Ranger",big:true,name:"Pfeilsturm",icon:"icon_v2_113",col:2,row:0,max:1,req:[["r_core",2],["r_string",3]],fx:{weapon_flow:1},cost:500,hits:[4,5,6],desc:"Grosser Knoten. Auto-Hits 4 bis 6: Pfeilhagel, Siebenerfaecher, Sturmhagel. Ohne Schaden wiederholen sich 4-5-6. Nimmst du Schaden, beginnt die Folge wieder bei 1."},
        {id:"r_eye",tree:"Ranger",name:"Falkenauge",icon:"icon_v2_208",col:2,row:0,max:2,req:[],fx:{range_pct:.1},desc:"+{range_pct}% Reichweite der Startwaffe."},
        {id:"r_hunt",tree:"Ranger",name:"Jaegerinstinkt",icon:"icon_v2_203",col:2,row:1,max:3,req:[["r_eye",1]],fx:{move_pct:.03},desc:"+{move_pct}% Bewegungstempo."},
        {id:"r_crit",tree:"Ranger",name:"Praezision",icon:"icon_v2_207",col:2,row:2,max:3,req:[["r_hunt",1]],fx:{crit:.03},desc:"+{crit}% kritische Trefferchance."},
        // ---------- Samurai (fourth class, 29.11.2026): nodachi, long reach, three clean strokes ----------
        {id:"k_edge",tree:"Samurai",name:"Geschliffene Klinge",icon:"icon_v2_116",col:0,row:0,max:3,req:[],fx:{sword_dmg_pct:.06},desc:"Nodachi +{sword_dmg_pct}% Schaden."},
        {id:"k_core",tree:"Samurai",big:true,name:"Schwertfolge",icon:"icon_v2_116",col:1,row:0,max:2,req:[["k_edge",2]],fx:{weapon_hit:1},cost:500,hits:[2,3],desc:"Grosser Knoten. Jeder Rang gibt einen weiteren Auto-Hit: erst den Stich, dann den Faecher."},
        {id:"k_reach",tree:"Samurai",name:"Langer Arm",icon:"icon_v2_209",col:1,row:0,max:3,req:[],fx:{sword_reach_pct:.06},desc:"Nodachi +{sword_reach_pct}% Reichweite."},
        {id:"k_rhythm",tree:"Samurai",name:"Fliessender Schritt",icon:"icon_v2_204",col:2,row:0,max:3,req:[],fx:{haste:.04},desc:"+{haste}% Angriffstempo der Startwaffe."},
        {id:"k_flow",tree:"Samurai",big:true,name:"Klingentanz",icon:"icon_v2_109",col:2,row:0,max:1,req:[["k_core",2],["k_rhythm",3]],fx:{weapon_flow:1},cost:500,hits:[4,5,6],desc:"Grosser Knoten. Combo 2 (Auto-Hits 4 bis 6): drei schnelle Schnitte rundum, auch im Laufen. Jeder Combo-Hit gibt eine Ladung; mit zwei Ladungen folgt Combo 2 auf Combo 1. Ein Treffer setzt nur die laufende Combo zurueck."},
        {id:"k_stance",tree:"Samurai",name:"Ruhige Mitte",icon:"icon_v2_201",col:1,row:1,max:2,req:[["k_reach",1]],fx:{armor:.5},desc:"+{armor} flache Ruestung."}
    ];
    var more=talent_definitions_more();
    for(var i=0;i<array_length(more);i++)array_push(defs,more[i]);
    return defs;
}
/// Nodes for acts 2 and 3 (user decisions 30.11.2026, model Path of Exile 2). The tree offers clearly more than a save
/// game can buy: about 75 talent points are expected by the end of act 3 (nine levels, about four attempts each, the
/// experience factors of campaign_config), the tree of a class holds about 135, so a build is a choice.
///   small nodes : plain values; paths fork (e.g. attack speed or damage) and the points do not reach for both
///   medium nodes: one rank, a mechanic of their own (mid:true)
///   large nodes : always auto-hit stages. The two further ones per class are generic placeholders until the user has
///                 designed the stages of acts 2 and 3 (no_element: they take no elemental version yet)
/// All values are first, untested design values.
function talent_definitions_more() {
    var out=[
        // ---------- Allgemein: Ueberleben ----------
        {id:"g_wall",tree:"general",area:"survive",name:"Bollwerk",icon:"icon_v2_214",max:3,req:[["g_hide",2]],fx:{armor:.5},desc:"+{armor} flache Ruestung."},
        {id:"g_guard",tree:"general",area:"survive",name:"Standhaft",icon:"icon_v2_201",max:3,req:[["g_wall",2]],fx:{dr:.015},desc:"{dr}% weniger Schaden."},
        {id:"g_last",tree:"general",area:"survive",mid:true,name:"Ueberlebenswille",icon:"icon_v2_215",max:1,req:[["g_guard",2]],fx:{last_stand:1},desc:"Mittlerer Knoten. Einmal je Lauf: Ein toedlicher Treffer laesst dich mit 1 Leben zurueck, danach 1,5 s unverwundbar."},
        // K54 (10.12.2026): the value passives Kriegeratem (309) and Notwehr (312) became medium nodes with the values of
        // their first rank (scripts/abilities_v3, ab3_breath_combo, ab3_desperate); Erneuerung (301) is the regeneration of
        // talents and equipment. First values, untested.
        {id:"g_warbreath",tree:"general",area:"survive",mid:true,name:"Kriegeratem",icon:"icon_v2_205",max:1,req:[["g_blood",2]],fx:{war_breath:1},desc:"Mittlerer Knoten. Jeder Kombo-Abschluss heilt 0,75 Leben je getroffenem Gegner in der Naehe (hoechstens 6)."},
        {id:"g_despair",tree:"general",area:"survive",mid:true,name:"Notwehr",icon:"icon_v2_218",max:1,req:[["g_guard",2]],fx:{despair:1},desc:"Mittlerer Knoten. Unter 35 % Leben laeufst du 20 % schneller, und deine Abklingzeiten laufen doppelt so schnell."},
        {id:"g_heart",tree:"general",area:"survive",name:"Grosses Herz",icon:"icon_v2_205",max:3,req:[["g_mend",1]],fx:{max_hp:8},desc:"+{max_hp} maximales Leben."},
        {id:"g_blood",tree:"general",area:"survive",name:"Heilendes Blut",icon:"icon_v2_215",max:3,req:[["g_heart",2]],fx:{regen:.15},desc:"+{regen} Leben pro Sekunde."},
        {id:"g_titan",tree:"general",area:"survive",name:"Titanenkraft",icon:"icon_v2_205",max:3,req:[["g_blood",2]],fx:{max_hp:12},desc:"+{max_hp} maximales Leben."},
        // ---------- Allgemein: Bewegung ----------
        {id:"g_swift",tree:"general",area:"move",name:"Schnelle Beine",icon:"icon_v2_203",max:3,req:[["g_stride",3]],fx:{move_pct:.02},desc:"+{move_pct}% Bewegungstempo."},
        {id:"g_wind",tree:"general",area:"move",name:"Rueckenwind",icon:"icon_v2_204",max:3,req:[["g_swift",2]],fx:{dodge_cd:.08},desc:"Ausweichrolle {dodge_cd} s schneller wieder bereit."},
        {id:"g_rush",tree:"general",area:"move",mid:true,name:"Windschritt",icon:"icon_v2_203",max:1,req:[["g_wind",2]],fx:{rush_pct:.25},desc:"Mittlerer Knoten. Nach einer Ausweichrolle 2 s lang +{rush_pct}% Bewegungstempo."},
        {id:"g_magnet",tree:"general",area:"move",name:"Sog",icon:"icon_v2_216",max:3,req:[["g_scav",2]],fx:{pickup:14},desc:"+{pickup} Pixel Sammelradius."},
        {id:"g_land",tree:"general",area:"move",name:"Sichere Landung",icon:"icon_v2_203",max:2,req:[["g_magnet",1]],fx:{land_pct:.08,jump_pct:.04},desc:"Erholung nach Landung und Rolle {land_pct}% kuerzer, +{jump_pct}% Sprungweite."},
        {id:"g_glide",tree:"general",area:"move",name:"Weite Rolle",icon:"icon_v2_204",max:3,req:[["g_land",1]],fx:{dodge_pct:.05},desc:"+{dodge_pct}% Ausweichdistanz."},
        // ---------- Allgemein: Magie ----------
        {id:"g_spell",tree:"general",area:"magic",name:"Zauberkraft",icon:"icon_v2_202",max:3,req:[["g_focus",2]],fx:{spell_pct:.04},desc:"Zauber +{spell_pct}% Schaden."},
        {id:"g_spell2",tree:"general",area:"magic",name:"Entfesselte Magie",icon:"icon_v2_211",max:3,req:[["g_spell",2]],fx:{spell_pct:.05},desc:"Zauber +{spell_pct}% Schaden."},
        {id:"g_surge",tree:"general",area:"magic",mid:true,name:"Machtfluss",icon:"icon_v2_211",max:1,req:[["g_spell2",2]],fx:{flow_pct:.2},desc:"Mittlerer Knoten. Solange du mindestens 80 % Leben hast: Zauber +{flow_pct}% Schaden."},
        {id:"g_wide",tree:"general",area:"magic",name:"Weite Wirkung",icon:"icon_v2_209",max:3,req:[["g_focus",1]],fx:{area_pct:.04},desc:"+{area_pct}% Wirkflaeche."},
        {id:"g_haste",tree:"general",area:"magic",name:"Schnelle Formeln",icon:"icon_v2_210",max:3,req:[["g_wide",2]],fx:{cdr_pct:.02},desc:"Zauber-Abklingzeiten -{cdr_pct}%."},
        {id:"g_elem",tree:"general",area:"magic",name:"Elementarkunde",icon:"icon_v2_211",max:3,req:[["g_haste",2]],fx:{elem_pct:.04},desc:"+{elem_pct}% Feuer-, Kaelte- und Blitzbonus."},
        {id:"g_critd",tree:"general",area:"magic",name:"Toedliche Praezision",icon:"icon_v2_207",max:3,req:[["g_luck",2]],fx:{critdmg_pct:.08},desc:"Kritische Treffer +{critdmg_pct}% Schaden."},
        // ---------- Allgemein: Kampf (Gabelung: Tempo oder Schaden) ----------
        {id:"g_arms",tree:"general",area:"fight",name:"Waffenkunde",icon:"icon_v2_116",max:3,req:[],fx:{hit_pct:.04},desc:"Auto-Hits +{hit_pct}% Schaden."},
        {id:"g_arms2",tree:"general",area:"fight",name:"Wuchtige Hiebe",icon:"icon_v2_116",max:3,req:[["g_arms",2]],fx:{hit_pct:.05},desc:"Auto-Hits +{hit_pct}% Schaden."},
        {id:"g_exec",tree:"general",area:"fight",mid:true,name:"Hinrichtung",icon:"icon_v2_207",max:1,req:[["g_arms2",2]],fx:{execute_pct:.25},desc:"Mittlerer Knoten. +{execute_pct}% Schaden gegen normale Gegner unter 30 % Leben."},
        {id:"g_tempo",tree:"general",area:"fight",name:"Schnelle Hand",icon:"icon_v2_204",max:3,req:[["g_arms",2]],fx:{haste:.03},desc:"+{haste}% Angriffstempo der Startwaffe."},
        {id:"g_tempo2",tree:"general",area:"fight",name:"Wirbelnde Hand",icon:"icon_v2_204",max:3,req:[["g_tempo",2]],fx:{haste:.03},desc:"+{haste}% Angriffstempo der Startwaffe."}
    ];
    // ---------- per class: values after the first large nodes, two placeholder stages, one node each for life and pace ----------
    var classes=[
        {pre:"s",tree:"Sword",dmg:"sword_dmg_pct",far:"sword_reach_pct",far_v:.05,far_name:"Lange Klinge",far_text:"Schwerthiebe +{sword_reach_pct}% Reichweite.",edge:"Meisterklinge"},
        {pre:"m",tree:"Mage",dmg:"mage_dmg_pct",far:"area_pct",far_v:.04,far_name:"Sternenweite",far_text:"+{area_pct}% Wirkflaeche.",edge:"Sternenmacht"},
        {pre:"r",tree:"Ranger",dmg:"ranger_dmg_pct",far:"range_pct",far_v:.06,far_name:"Weitschuss",far_text:"+{range_pct}% Reichweite der Startwaffe.",edge:"Jagdspitzen"},
        {pre:"k",tree:"Samurai",dmg:"sword_dmg_pct",far:"sword_reach_pct",far_v:.05,far_name:"Mondbogen",far_text:"Nodachi +{sword_reach_pct}% Reichweite.",edge:"Meisterschliff"}];
    for(var c=0;c<array_length(classes);c++) {
        var k=classes[c],p=k.pre,dmg1={},dmg2={},far={},sam=p=="k";
        dmg1[$ k.dmg]=.05;dmg2[$ k.dmg]=.06;far[$ k.far]=k.far_v;
        // the Samurai's charges belong to her combos (user 08.12.2026, scripts/samurai_heavy): her third and fourth
        // large nodes strengthen the finale instead of a discharge and the flawless charges
        var f2_desc=sam ? "Grosser Knoten (08.12.2026). Die Schwertkreise deines Finales tragen das Element dieses Knotens. Rang 2: Schwertkreise +50%."
            : "Grosser Knoten (02.12.2026). Jeder Combo-Hit gibt eine Ladung; drei entladen sich von selbst. Ein Treffer setzt nur die Combo zurueck, die Ladungen bleiben. Rang 2: Entladung +50%. Das Element veraendert die Entladung.";
        var f3_desc=sam ? "Grosser Knoten (08.12.2026). Finale (Auto-Hits 7 bis 9) mit drei Ladungen: zwei schnelle Hiebe, 2 s Aufladen, ein Schnitt rundum, danach 5 s Schwertkreise um dich. Verbraucht die Ladungen; Treffer unterbrechen es nicht. Rang 2: Rundumschnitt +50%."
            : "Grosser Knoten (02.12.2026). Auto-Hits 7 bis 9, danach Schleife 7-8-9. Der Combo-Hit am Ende der Folge gibt ohne Treffer eine Makellos-Ladung, drei entladen sich gross. Jeder Treffer loescht sie, auch einer auf den Schild. Rang 2: Entladung +50%. Das Element bestimmt die Form der Entladung.";
        array_push(out,
            {id:p+"_edge2",tree:k.tree,area:"fight",name:k.edge,icon:"icon_v2_116",max:3,req:[[p+"_core",1]],fx:dmg1,desc:"Auto-Hits der Klasse +{"+k.dmg+"}% Schaden."},
            {id:p=="r" ? "r_weak" : p+"_crit",tree:k.tree,area:"fight",name:"Schwachstelle",icon:"icon_v2_207",max:3,req:[[p+"_edge2",1]],fx:{crit:.02},desc:"+{crit}% kritische Trefferchance."}, // Waldlaeufer: r_crit is his "Praezision", so an own id (01.12.2026; before, this node could never be learned)
                        {id:p+"_form2",tree:k.tree,area:"fight",big:true,name:"Ladung",label:"Ladung",icon:"icon_v2_109",max:2,req:[[p+"_flow",1],[p+"_edge2",2]],fx:{combo_charge:1},cost:500,hits:[],
                desc:f2_desc},
            {id:p+"_far",tree:k.tree,area:"fight",name:k.far_name,icon:"icon_v2_209",max:3,req:[[p+"_form2",1]],fx:far,desc:k.far_text},
            {id:p+"_fast",tree:k.tree,area:"fight",name:"Schlagfolge",icon:"icon_v2_204",max:3,req:[[p+"_form2",1]],fx:{haste:.03},desc:"+{haste}% Angriffstempo der Startwaffe."},
                        {id:p+"_form3",tree:k.tree,area:"fight",big:true,name:sam ? "Finale" : "Combo 7-9 und Makellos",label:sam ? "Finale" : "Hit 7-9",icon:"icon_v2_113",max:2,req:[[p+"_form2",2],[p+"_fast",2]],fx:{weapon_nine:1},cost:500,hits:[7,8,9],
                desc:f3_desc},
            {id:p+"_master",tree:k.tree,area:"fight",name:"Meisterschaft",icon:"icon_v2_116",max:3,req:[[p+"_form3",1]],fx:dmg2,desc:"Auto-Hits der Klasse +{"+k.dmg+"}% Schaden."},
            {id:p+"_guard",tree:k.tree,area:"survive",name:"Kampfhaerte",icon:"icon_v2_205",max:3,req:[],fx:{max_hp:8},desc:"+{max_hp} maximales Leben."},
            {id:p+"_step",tree:k.tree,area:"move",name:"Kampfschritt",icon:"icon_v2_203",max:3,req:[],fx:{move_pct:.02},desc:"+{move_pct}% Bewegungstempo."});
    }
    for(var i=0;i<array_length(out);i++){out[i].col=0;out[i].row=0;}
    return out;
}
/// Auto hits of the class weapon (order 29.11.2026, second version): hit 1 is free, the first large node adds hits 2
/// and 3 (one per rank), the second one hits 4 to 6.
function weapon_hits_unlocked() {
    
    if(talent_stat("weapon_flow")>0)return talent_stat("weapon_nine")>0 ? 9 : 6; // hits 7-9: fourth large node (02.12.2026)
    return clamp(1+round(talent_stat("weapon_hit")),1,3);
}
/// Next position of the auto-hit sequence (1-6). Without the second large node the unlocked hits repeat. With it the
/// sequence runs 1-6 once and then repeats 4-5-6 for as long as the player takes no damage (weapon_seq_break).
function weapon_seq_advance(_pl) {
    var n=weapon_hits_unlocked(),p=variable_instance_exists(_pl,"weapon_seq") ? _pl.weapon_seq : 0;
    p++;if(p>n)p=n>=9 ? 7 : (n>=6 ? 4 : 1); // loops 4-5-6 or 7-8-9
    _pl.weapon_seq=p;
    if(p==n)spell_event_combo(_pl); // the combo finish: Kombo-Schild and the abilities that listen to it
    return p;
}
/// Damage breaks the flow: with the second large node the sequence starts again at hit 1. The Samurai's running combo
/// starts again at its first hit; charges and the reached combo stay, the finale (hits 7-9) is protected (user
/// 08.12.2026; before, every hit set her back to hit 1).
function weapon_seq_break(_pl) {
    if(talent_class_key()=="Samurai") {
        var p=variable_instance_exists(_pl,"weapon_seq") ? _pl.weapon_seq : 0;
        if(p<=0 || p mod 3==0 || p>=7)return;
        _pl.weapon_seq_broken=global.round_seconds;_pl.weapon_seq=p-((p-1) mod 3)-1;return;
    }
    if(talent_stat("weapon_flow")<=0 || !variable_instance_exists(_pl,"weapon_seq") || _pl.weapon_seq<=0)return;
    if(_pl.weapon_seq>3)_pl.weapon_seq_broken=global.round_seconds;
    _pl.weapon_seq=0;_pl.weapon_seq_abort=true;
}
/// Area of a node on the talent field (layout of Codex): Kampf, Magie, Bewegung, Ueberleben.
function talent_area(_id) {
    static map={
        g_vigor:"survive",g_hide:"survive",g_mend:"survive",
        g_stride:"move",g_breath:"move",g_leap:"move",g_roll:"move",g_scav:"move",
        g_focus:"magic",g_luck:"magic",
        s_stance:"survive",k_stance:"survive",
        m_power:"fight",m_glyph:"fight",m_ward:"survive",m_flow_cd:"magic",m_elem:"magic",
        r_hunt:"move",r_crit:"magic"};
    if(variable_struct_exists(map,_id))return map[$ _id];
    var d=talent_find(_id);if(is_struct(d) && variable_struct_exists(d,"area"))return d.area; // nodes of acts 2 and 3 name their area
    return "fight"; // the large nodes and the weapon values that lead to them
}
/// Large nodes (user orders 28. and 29.11.2026): entries of talent_definitions with big:true. Ranks cost talent points
/// and give the auto hits; an element version is bought once with particles of its element from the account
/// (scripts/elements), is owned for ever and changes the hits of this node. One owned version is active, switching is
/// free. K54 (10.12.2026) had replaced this by an element orb for one run (with a fusion of two elements on the node);
/// K59 (10.12.2026 evening, user) brings the versions back as before.
function talent_big_definitions() {
    static out=undefined;
    if(is_undefined(out)){out=[];var d=talent_definitions();for(var i=0;i<array_length(d);i++)if(variable_struct_exists(d[i],"big"))array_push(out,d[i]);}
    return out;
}
function talent_is_big(_id) {var d=talent_find(_id);return is_struct(d) && variable_struct_exists(d,"big");}
function talent_big_find(_id) {var d=talent_big_definitions();for(var i=0;i<array_length(d);i++)if(d[i].id==_id)return d[i];return undefined;}
/// Large node of the current class that owns auto hit _k ("" if none): hits 1-3 the first node, 4-6 the second.
function talent_big_for_hit(_k) {
    var cls=talent_class_key(),d=talent_big_definitions();
    // the node that owns hit _k (1-3 first, 4-6 second, 7-9 fourth since 02.12.2026); nodes without hits own none
    for(var i=0;i<array_length(d);i++)if(d[i].tree==cls && array_length(d[i].hits)>0 && array_contains(d[i].hits,clamp(_k,1,9)) )return d[i].id;
    for(var i=0;i<array_length(d);i++)if(d[i].tree==cls && array_length(d[i].hits)>0 && ((_k>=4)==(d[i].hits[0]>=4)) && d[i].hits[0]<7)return d[i].id;
    return "";
}
/// The first large node of the current class ("" if it has none).
function talent_core_id() {return talent_big_for_hit(1);}
/// Elements with a version: all seven (since K54; fire, ice and lightning have their own weapon versions, the others play
/// the archetype of the forms, weapon_element_hit). Before K54 only the first three.
function talent_big_elements() {static out=[0,1,2,3,4,5,6];return out;}
function talent_big_key(_id,_el) {return _id+"."+element_definitions()[clamp(_el,0,ELEMENT_COUNT-1)].id;}
function talent_big_owned(_id,_el) {return _el>=0 && variable_struct_exists(element_state().owned,talent_big_key(_id,_el));}
/// Reached: every rank of the node is bought (user order 29.11.2026: the element choice opens only when the normal
/// ranks are complete). Only then the node plays its version; owned versions stay owned.
function talent_big_reached(_id) {var d=talent_find(_id);return is_struct(d) && variable_struct_exists(d,"big") && talent_rank(_id)>=d.max;}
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
    if(variable_struct_exists(d,"no_element"))return "Platzhalter: noch keine Elementarversion";
    if(talent_big_owned(_id,_el))return "Bereits erworben";
    if(!talent_big_reached(_id))return "Erst alle Raenge des Knotens erlernen";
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

// ---------------- Net (user 09.12.2026 "ein richtiger Baum wie in Path of Exile 2", built 15.12.2026) ----------------
/// The talent net of a class: one node per rank (scripts/talent_net_data, generated by tests/tools/ui/talent_net.py,
/// docs/Design/Progression & Builds.md "Talentbaum"). {cls, version, nodes:[{id, grp, part, d, mx, my, size, big,
/// bigpart, mid, adj:[node indices], hub, need}], idx:{node id: index}, big:[node indices of the large talents in
/// order]}. big: the medallion of a large talent (its first rank); its further ranks (bigpart) are medium nodes that
/// hang on it. need [talent, rank]: the large talents keep their order (hits 2-3, 4-6, Ladung, 7-9): a medallion needs
/// the large talent before it, with all its auto hits. The node "<talent>" is its first rank, "<talent>/2" the second.
function talent_net(_cls=talent_class_key()) {
    static cache={};
    if(variable_struct_exists(cache,_cls))return cache[$ _cls];
    var D=talent_net_data(_cls),out={cls:_cls,version:0,nodes:[],idx:{},big:[]};
    cache[$ _cls]=out;
    if(is_undefined(D))return out;
    out.version=D.version;
    var prev={},order=talent_big_definitions(),last=undefined;
    for(var i=0;i<array_length(order);i++)if(order[i].tree==_cls){if(is_struct(last))prev[$ order[i].id]=[last.id,array_length(last.hits)>0 ? last.max : 1];last=order[i];}
    for(var i=0;i<array_length(D.nodes);i++) {
        var r=D.nodes[i],d=talent_find(r[1]),bigt=is_struct(d) && variable_struct_exists(d,"big"),cut=string_pos("/",r[0]),part=cut>0 ? real(string_delete(r[0],1,cut)) : 1;
        var n={id:r[0],grp:r[1],part:part,d:d,mx:r[2],my:r[3],big:bigt && part==1,bigpart:bigt && part>1,mid:is_struct(d) && variable_struct_exists(d,"mid"),adj:[],hub:false,need:undefined};
        n.size=n.big ? TT4_BIG : ((n.bigpart || n.mid) ? TT4_MID : TT4_SMALL);
        if(n.big && variable_struct_exists(prev,n.grp))n.need=prev[$ n.grp];
        out.idx[$ n.id]=i;array_push(out.nodes,n);
    }
    for(var i=0;i<array_length(D.links);i++){var a=D.links[i][0],b=D.links[i][1];array_push(out.nodes[a].adj,b);array_push(out.nodes[b].adj,a);}
    for(var i=0;i<array_length(D.hub);i++)out.nodes[D.hub[i]].hub=true;
    for(var i=0;i<array_length(order);i++)if(order[i].tree==_cls)for(var k=0;k<array_length(out.nodes);k++)if(out.nodes[k].grp==order[i].id)array_push(out.big,k);
    return out;
}
function talent_net_node(_id,_cls=talent_class_key()) {var N=talent_net(_cls);return variable_struct_exists(N.idx,_id) ? N.nodes[N.idx[$ _id]] : undefined;}
function talent_node_learned(_id) {return variable_global_exists("talent_nodes") && variable_struct_exists(global.talent_nodes,_id);}
/// Reached: the node lies beside the compass or beside a learned node.
function talent_node_reached(_n) {
    if(_n.hub)return true;
    var N=talent_net();for(var k=0;k<array_length(_n.adj);k++)if(talent_node_learned(N.nodes[_n.adj[k]].id))return true;
    return false;
}
function talent_node_need_met(_n) {return is_undefined(_n.need) || talent_rank(_n.need[0])>=_n.need[1];}
/// Open: not learned, reached and the order of the large talents kept (lit on the field; points are not asked).
function talent_node_open(_n) {return !talent_node_learned(_n.id) && talent_node_reached(_n) && talent_node_need_met(_n);}
/// "" when node _id can be learned now, otherwise a readable German reason.
function talent_node_block_reason(_id) {
    var n=talent_net_node(_id);if(!is_struct(n) || !is_struct(n.d))return "Unbekanntes Talent";
    if(talent_node_learned(_id))return "Bereits erlernt";
    if(!talent_node_need_met(n)){var q=talent_find(n.need[0]);return "Erst "+q.name+(n.need[1]>1 ? " ganz" : "")+" erlernen";}
    if(!talent_node_reached(n))return "Nicht verbunden: erst einen Nachbarn erlernen";
    if(global.talent_points<=0)return "Keine Talentpunkte";
    return "";
}
/// Learn node _id: one talent point, account points first (they are kept in the save game).
function talent_node_learn(_id) {
    if(talent_node_block_reason(_id)!="")return false;
    var meta=global.talent_points_meta>0;
    global.talent_nodes[$ _id]=meta ? 2 : 1;global.talent_points--;global.talent_spent++;
    if(meta){global.talent_points_meta--;global.talent_spent_meta++;}
    talent_net_sync();
    if(talent_persistent())talent_save();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
/// "" when node _id can be taken back: every other learned node stays tied to the compass, and no learned large
/// talent loses the one before it.
function talent_node_refund_block_reason(_id) {
    var n=talent_net_node(_id);if(!is_struct(n))return "Unbekanntes Talent";
    if(!talent_node_learned(_id))return "Nicht erlernt";
    var N=talent_net(),cnt=array_length(N.nodes),me=N.idx[$ _id];
    for(var i=0;i<cnt;i++){var o=N.nodes[i];if(o.big && !is_undefined(o.need) && o.need[0]==n.grp && talent_node_learned(o.id) && talent_rank(n.grp)-1<o.need[1])return "Erst "+o.d.name+" verlernen";}
    var seen=array_create(cnt,false),todo=[],found=0,total=0;
    for(var i=0;i<cnt;i++)if(i!=me && talent_node_learned(N.nodes[i].id)){total++;if(N.nodes[i].hub){seen[i]=true;array_push(todo,i);}}
    while(array_length(todo)>0){var i=array_pop(todo);found++;var a=N.nodes[i].adj;for(var k=0;k<array_length(a);k++){var j=a[k];if(!seen[j] && j!=me && talent_node_learned(N.nodes[j].id)){seen[j]=true;array_push(todo,j);}}}
    return found<total ? "Erst die Knoten dahinter verlernen" : "";
}
/// Take node _id back: the point returns to the pool it came from.
function talent_node_refund(_id) {
    if(talent_node_refund_block_reason(_id)!="")return false;
    var meta=global.talent_nodes[$ _id]==2;variable_struct_remove(global.talent_nodes,_id);
    global.talent_points++;global.talent_spent=max(0,global.talent_spent-1);
    if(meta){global.talent_points_meta++;global.talent_spent_meta=max(0,global.talent_spent_meta-1);}
    talent_net_sync();
    if(talent_persistent())talent_save();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
/// Ranks of every talent from the learned nodes: global.talent_ranks drives the effects (talent_rebuild_cache) and
/// is only written here in the game; tests may set it directly to switch effects.
function talent_net_sync() {
    var r={},rm={},ids=variable_struct_get_names(global.talent_nodes);
    for(var i=0;i<array_length(ids);i++){var n=talent_net_node(ids[i]);if(!is_struct(n))continue;r[$ n.grp]=(variable_struct_exists(r,n.grp) ? r[$ n.grp] : 0)+1;if(global.talent_nodes[$ ids[i]]==2)rm[$ n.grp]=(variable_struct_exists(rm,n.grp) ? rm[$ n.grp] : 0)+1;}
    global.talent_ranks=r;global.talent_ranks_meta=rm;
    talent_rebuild_cache();
}
/// Nodes of talent _grp in the net of the class, in rank order.
function talent_group_nodes(_grp) {var N=talent_net(),out=[];for(var i=0;i<array_length(N.nodes);i++)if(N.nodes[i].grp==_grp)array_push(out,N.nodes[i]);return out;}
/// Shortest way from the learned part of the net (or the compass) to node _target: the node indices still to learn,
/// the target last; [] when it is learned or cannot be reached. A medallion whose order is not kept blocks the way.
function talent_net_path(_target) {
    var N=talent_net();if(!variable_struct_exists(N.idx,_target) || talent_node_learned(_target))return [];
    var n=array_length(N.nodes),t=N.idx[$ _target],from=array_create(n,-2),q=[],head=0;
    for(var i=0;i<n;i++){var o=N.nodes[i];if(talent_node_learned(o.id) || !talent_node_reached(o) || (o.big && i!=t && !talent_node_need_met(o)))continue;from[i]=-1;array_push(q,i);}
    while(head<array_length(q)) {
        var i=q[head];head++;if(i==t)break;
        var a=N.nodes[i].adj;
        for(var k=0;k<array_length(a);k++){var j=a[k],o=N.nodes[j];if(from[j]!=-2 || talent_node_learned(o.id) || (o.big && j!=t && !talent_node_need_met(o)))continue;from[j]=i;array_push(q,j);}
    }
    if(from[t]==-2)return [];
    var out=[];for(var i=t;i>=0;i=from[i])array_insert(out,0,i);
    return out;
}
/// Learn along the shortest way until talent _id has rank _rank (tests, review scenes). With _grant every node on the way
/// brings its own session point (free points stay as they were). True when the rank is reached.
function talent_learn_to(_id,_rank,_grant=false) {
    var guard=0;
    while(talent_rank(_id)<_rank && guard<200) {
        guard++;var g=talent_group_nodes(_id),best=[];
        for(var i=0;i<array_length(g);i++)if(!talent_node_learned(g[i].id)){var p=talent_net_path(g[i].id);if(array_length(p)>0 && (array_length(best)==0 || array_length(p)<array_length(best)))best=p;}
        if(array_length(best)==0)return false;
        if(_grant)talent_grant(1); // its own session point for every node on the way: free points given before stay free
        if(!talent_node_learn(talent_net().nodes[best[0]].id))return false;
    }
    return talent_rank(_id)>=_rank;
}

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
/// Points of the account for the class in play (since 30.11.2026): one per account level (scripts/savegame) minus what
/// this class has spent. Points granted inside a session (tests, test helpers) stay on top.
function talent_account_sync() {
    if(dev_session_active() || !variable_global_exists("talent_points"))return;
    var extra=max(0,global.talent_points-global.talent_points_meta);
    global.talent_points_meta=max(0,savegame_points_total()-global.talent_spent_meta);
    global.talent_points=global.talent_points_meta+extra;
}
/// Respec: all spent points of the current class (general + class tree) come back, ranks reset.
/// Talents are spent and reset at any time, in the title menu and in a run through the pause (user 10.12.2026,
/// K60; until then the tab of a run was an overview).
function talent_respec() {
    if(global.talent_spent<=0)return false;
    global.talent_points+=global.talent_spent;global.talent_points_meta+=global.talent_spent_meta;
    global.talent_spent=0;global.talent_spent_meta=0;global.talent_nodes={};
    talent_net_sync();
    if(talent_persistent())talent_save();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
function talent_reset_run() {
    global.talent_ranks={};global.talent_nodes={};global.talent_points=0;global.talent_spent=0;global.talent_earned=0;
    global.talent_ranks_meta={};global.talent_points_meta=0;global.talent_spent_meta=0;
    global.talent_menu_active=false;global.talent_hover="";global.talent_mouse_armed=false;global.talent_flash=0;
    global.talent_tab=0;
    if(talent_persistent())talent_load();
    talent_account_sync();
    talent_net_sync();
    // One hint per session so the new character screen is discoverable (first: it clears the toasts, and until
    // 15.12.2026 it cleared the note of the refund below in the same call).
    if(!variable_global_exists("talent_hint_shown")){global.talent_hint_shown=true;global.toasts=[];feedback_toast_add("Neu: Talente und Ausruestung - Taste [T] oeffnet den Charakter",make_color_rgb(242,206,120));}
    // a save of an older net got its points back once (talent_load): say so and keep the new state
    if(variable_global_exists("talent_net_refund") && global.talent_net_refund){global.talent_net_refund=false;talent_save();feedback_toast_add("Neuer Talentbaum: alle Talentpunkte erstattet",make_color_rgb(242,206,120));}
}
function talent_rank(_id) {
    if(!variable_global_exists("talent_ranks"))return 0;
    return variable_struct_exists(global.talent_ranks,_id) ? global.talent_ranks[$ _id] : 0;
}
/// Talent level (scripts, tests, bots; the field works with nodes): "" when one more rank of talent _id can be learned
/// now, i.e. one of its nodes is open; otherwise a readable German reason.
function talent_block_reason(_id) {
    var d=talent_find(_id);if(!is_struct(d))return "Unbekanntes Talent";
    if(!talent_applies(d))return "Gehoert zu einer anderen Klasse";
    if(talent_rank(_id)>=d.max)return "Maximaler Rang erreicht";
    var g=talent_group_nodes(_id),why="Voraussetzung fehlt";
    for(var i=0;i<array_length(g);i++)if(!talent_node_learned(g[i].id)){var w=talent_node_block_reason(g[i].id);if(w=="")return "";if(w=="Keine Talentpunkte")why=w;}
    return why;
}
function talent_requirements_met(_id) {var g=talent_group_nodes(_id);for(var i=0;i<array_length(g);i++)if(talent_node_open(g[i]))return true;return false;}
/// One more rank of talent _id: learns the first of its nodes that is open.
function talent_invest(_id) {
    if(talent_block_reason(_id)!="")return false;
    var g=talent_group_nodes(_id);
    for(var i=0;i<array_length(g);i++)if(talent_node_block_reason(g[i].id)=="")return talent_node_learn(g[i].id);
    return false;
}
/// "" when one rank of talent _id can be taken back (one of its learned nodes), otherwise a readable German reason.
function talent_refund_block_reason(_id) {
    var g=talent_group_nodes(_id),why="Nicht erlernt";
    for(var i=array_length(g)-1;i>=0;i--)if(talent_node_learned(g[i].id)){var w=talent_node_refund_block_reason(g[i].id);if(w=="")return "";why=w;}
    return why;
}
/// Take one rank of talent _id back: its last learned node that can go.
function talent_refund(_id) {
    var g=talent_group_nodes(_id);
    for(var i=array_length(g)-1;i>=0;i--)if(talent_node_learned(g[i].id) && talent_node_refund_block_reason(g[i].id)=="")return talent_node_refund(g[i].id);
    return false;
}
function talent_grant(_amount,_reason="",_meta=false) {
    if(_amount<=0)return;
    global.talent_points+=_amount;global.talent_earned+=_amount;global.talent_flash=3;
    if(_meta)global.talent_points_meta+=_amount;
    if(_reason!="")feedback_toast_add("+"+string(_amount)+" Talentpunkt"+(_amount>1 ? "e" : "")+(_meta && talent_persistent() ? " dauerhaft" : "")+" ("+_reason+") - [T]",make_color_rgb(242,206,120));
    if(talent_persistent())talent_save();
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
/// Only the account pool is saved: the nodes bought with account points ("n_<node>") and the version of the net. The
/// ranks per talent of the tree before the net ("m_<talent>", until 15.12.2026) are removed.
function talent_save() {
    var cls=talent_class_key(),N=talent_net(),defs=talent_definitions();
    ini_open(savegame_talent_file());
    ini_write_real(cls,"meta_points",global.talent_points_meta);ini_write_real(cls,"meta_spent",global.talent_spent_meta);ini_write_real(cls,"net",N.version);
    for(var i=0;i<array_length(defs);i++)if(talent_applies(defs[i]) && ini_key_exists(cls,"m_"+defs[i].id))ini_key_delete(cls,"m_"+defs[i].id);
    for(var i=0;i<array_length(N.nodes);i++){var nid=N.nodes[i].id,k="n_"+nid;if(talent_node_learned(nid) && global.talent_nodes[$ nid]==2)ini_write_real(cls,k,1);else if(ini_key_exists(cls,k))ini_key_delete(cls,k);}
    ini_close();
}
/// The free points follow from the account level (talent_account_sync); the file holds the learned nodes. A save of
/// another net (older tree, changed links) gets every point of the class back once (user 15.12.2026); the elemental
/// versions bought with particles stay (scripts/elements).
function talent_load() {
    var cls=talent_class_key(),N=talent_net();
    ini_open(savegame_talent_file());
    global.talent_points_meta=0;global.talent_points=0;global.talent_nodes={};global.talent_spent_meta=0;
    if(ini_read_real(cls,"net",-1)!=N.version)global.talent_net_refund=ini_read_real(cls,"meta_spent",0)>0;
    else for(var i=0;i<array_length(N.nodes);i++)if(ini_read_real(cls,"n_"+N.nodes[i].id,0)>0){global.talent_nodes[$ N.nodes[i].id]=2;global.talent_spent_meta++;}
    global.talent_spent=global.talent_spent_meta;
    ini_close();
}
/// Readable effect text: {key} is replaced with rank * value (percent keys as percentages).
function talent_effect_text(_def,_rank) {
    var text=_def.desc,keys=variable_struct_get_names(_def.fx),r=max(1,_rank);
    for(var k=0;k<array_length(keys);k++) {
        var key=keys[k],v=_def.fx[$ key]*r,shown;
        if(string_pos("pct",key)>0 || key=="crit" || key=="dr" || key=="haste")shown=string_format(v*100,0,v*100==floor(v*100) ? 0 : 1);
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
    _pl.spell_cdr=max(.6,_pl.spell_cdr-talent_stat("cdr_pct")-E("cdr_pct"));
    var elem=talent_stat("elem_pct")+E("elem_pct");_pl.fire_bonus+=elem;_pl.cold_bonus+=elem;_pl.storm_bonus+=elem;
    _pl.armor_flat+=talent_stat("armor")+E("armor");
    _pl.regen_rate+=talent_stat("regen")+E("regen");
    _pl.pickup_radius+=talent_stat("pickup")+E("pickup");
    _pl.weapon_range_mult=1+talent_stat("range_pct");
    _pl.weapon_damage_mult=1+E("weapon_pct")+talent_stat("hit_pct"); // auto hits of every class (nodes of acts 2 and 3)
    _pl.crit_damage+=talent_stat("critdmg_pct");
    if(variable_global_exists("run_blessing_until") && global.round_seconds<global.run_blessing_until){var rc=run_progress_config();_pl.weapon_haste+=rc.altar_haste;_pl.moveSpeed*=1+rc.altar_move;} // blessing of an altar (scripts/run_progress)
    if(talent_stat("rush_pct")>0 && variable_instance_exists(_pl,"rush_time") && _pl.rush_time>0)_pl.moveSpeed*=1+talent_stat("rush_pct"); // Windschritt: pace after a dodge roll
    _pl.moveSpeed*=spell_move_factor(_pl); // heat veil, second wind, Notwehr (scripts/abilities_v3)
    weapon_element_apply(_pl); // active elemental version of the weapon core: tempo, damage, on-hit mechanics
    var extra=round(talent_stat("max_hp")+E("max_hp"));
    var previous=variable_instance_exists(_pl,"extra_hp_bonus") ? _pl.extra_hp_bonus : 0;
    _pl.max_hp+=extra;
    if(extra>previous)_pl.hp=min(_pl.max_hp,_pl.hp+extra-previous);
    _pl.hp=min(_pl.hp,_pl.max_hp);_pl.extra_hp_bonus=extra;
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
    if(keyboard_check_pressed(ord("T")) || pad_pressed("talents")) {
        if(!global.game_paused && !global.game_over && global.round_active && !global.levelup_active && !global.chest_collected){talent_menu_open();return true;}
        if(menu){if(pause_tab_get()==PAUSE_TAB_TALENTS)talent_menu_close();else pause_tab_set(PAUSE_TAB_TALENTS);return true;}
    }
    // Escape first puts down an item that is being dragged, a second Escape closes the menu
    if(menu && (keyboard_check_pressed(vk_escape) || pad_pressed("back")) && variable_global_exists("eq_drag") && is_struct(global.eq_drag)){equipment_drag_cancel();fg_sfx("ui_back");return true;}
    if(menu && (keyboard_check_pressed(vk_escape) || pad_pressed("back")) && pause_tab_get()==PAUSE_TAB_TALENTS && tv3_state().radial!=""){tv3_state().radial="";fg_sfx("ui_back");return true;} // Escape closes the element ring first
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
/// Bots (QA simulations, test presets): first the large talents in order, each by the shortest way through the net,
/// then the open value nodes. _mixed: after the large talents, alternate between class and general nodes (career bots,
/// K4 1.12.2026); otherwise the class first (test mode and review keep their builds).
function talent_bot_invest(_mixed=false) {
    var N=talent_net(),guard=0;
    while(global.talent_points>0 && guard<400) { // 400: the preset "every node" spends about 135 points
        guard++;var done=false;
        // pass 0: the next large node in order (medallion, then its further ranks): the first node of the way to it
        for(var b=0;b<array_length(N.big);b++) {
            var o=N.nodes[N.big[b]];if(talent_node_learned(o.id))continue;
            var p=talent_net_path(o.id);if(array_length(p)>0 && talent_node_block_reason(N.nodes[p[0]].id)=="")done=talent_node_learn(N.nodes[p[0]].id);
            break; // the order is kept: never on to a later large node
        }
        var general_first=_mixed && (global.talent_spent mod 2)==1;
        for(var pass=1;pass<3 && !done;pass++)for(var i=0;i<array_length(N.nodes) && !done;i++) {
            var o=N.nodes[i];if(((pass==1)!=general_first)==(o.d.tree=="general"))continue;
            if(talent_node_block_reason(o.id)=="")done=talent_node_learn(o.id);
        }
        if(!done)break;
    }
}
/// Talent presets of the test modes (user order 01.12.2026: different power levels at a click, every large auto-hit
/// node included). _stage 1-3: the talent points a save game has at the end of act 1, 2 and 3 (estimate of 01.12.2026,
/// talent_act_points); 4: every node of the class. The large nodes come first (talent_bot_invest). Ranks and points
/// are those of a test session; the save is never touched there (talent_persistent).
function talent_act_points() {static p=[25,50,75];return p;}
function talent_tree_total() {var defs=talent_definitions(),n=0;for(var i=0;i<array_length(defs);i++)if(talent_applies(defs[i]))n+=defs[i].max;return n;}
function talent_test_preset(_stage) {
    talent_respec();
    global.talent_points=_stage>=4 ? talent_tree_total() : talent_act_points()[clamp(_stage,1,3)-1];global.talent_points_meta=0;
    talent_bot_invest();
    if(instance_exists(ObjectPlayer)){apply_passives(ObjectPlayer);ObjectPlayer.hp=ObjectPlayer.max_hp;ObjectPlayer.hud_hp_trail=ObjectPlayer.hp;}
}
/// Test points of the talent window (development builds): in a run they are session points (dev_cheat_points), in the
/// title they are the bonus points of the save game (savegame_bonus). _amount -1 takes them all back.
function talent_test_points(_amount) {
    if(variable_global_exists("round_active") && global.round_active)dev_cheat_points(_amount);else savegame_bonus(_amount);
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
}
/// Values of the talents for the column beside the talent field: [key, label, kind, short explanation]. kind 0 plain
/// number, 1 percent, 2 seconds earlier, 3 yes, 4 auto hits unlocked.
function talent_stat_labels() {
    static L=[["power","Power",0,"Mehr Schaden der Startwaffe und der Zauber."],["max_hp","Leben",0,"Mehr maximales Leben."],
        ["regen","Leben pro Sekunde",0,"Heilt dich jede Sekunde ein wenig."],["armor","Ruestung",0,"Zieht von jedem Treffer einen festen Betrag ab."],
        ["dr","Schadensreduktion",1,"Weniger Schaden von jedem Treffer (Grenze 60 %)."],["haste","Angriffstempo",1,"Die Auto-Hits kommen schneller."],
        ["crit","Kritische Chance",1,"Chance, dass ein Treffer kritisch trifft."],["critdmg_pct","Kritischer Schaden",1,"Kritische Treffer schaden mehr."],
        ["hit_pct","Auto-Hit-Schaden",1,"Mehr Schaden aller Auto-Hits."],["sword_dmg_pct","Klingenschaden",1,"Mehr Schaden der Hiebe."],
        ["mage_dmg_pct","Stabschaden",1,"Mehr Schaden der Auto-Hits der Arkanistin."],["ranger_dmg_pct","Pfeilschaden",1,"Mehr Schaden der Pfeile."],
        ["sword_reach_pct","Klingenreichweite",1,"Die Hiebe reichen weiter."],["range_pct","Reichweite",1,"Die Startwaffe trifft weiter entfernte Ziele."],
        ["spell_pct","Zauberschaden",1,"Mehr Schaden der Faehigkeiten."],["area_pct","Wirkflaeche",1,"Groessere Flaechen von Auto-Hits und Faehigkeiten."],
        ["cdr_pct","Kuerzere Abklingzeit",1,"Faehigkeiten sind frueher wieder bereit."],["elem_pct","Elementbonus",1,"Mehr Feuer-, Kaelte- und Blitzschaden."],
        ["flow_pct","Machtfluss",1,"Mehr Zauberschaden, solange du mindestens 80 % Leben hast."],["execute_pct","Hinrichtung",1,"Mehr Schaden gegen normale Gegner unter 30 % Leben."],
        ["move_pct","Bewegungstempo",1,"Du laeufst schneller."],["rush_pct","Tempo nach der Rolle",1,"Nach einer Ausweichrolle 2 s schneller."],
        ["dodge_cd","Rolle frueher bereit",2,"Die Ausweichrolle ist frueher wieder bereit."],["dodge_pct","Ausweichdistanz",1,"Die Rolle traegt dich weiter."],
        ["jump_pct","Sprungweite",1,"Weitere Spruenge bei gleicher Dauer."],["land_pct","Kuerzere Erholung",1,"Kuerzere Pause nach Landung und Rolle."],
        ["pickup","Sammelradius (px)",0,"Partikel und Fundstuecke kommen aus groesserer Entfernung."],["last_stand","Ueberlebenswille",3,"Einmal je Lauf rettet dich ein toedlicher Treffer mit 1 Leben."],
        ["war_breath","Kriegeratem",3,"Kombo-Abschluesse heilen je getroffenem Gegner in der Naehe."],["despair","Notwehr",3,"Unter 35 % Leben schneller, Abklingzeiten doppelt so schnell."],
        ["weapon_hit","Auto-Hits",4,"Freigeschaltete Auto-Hits der Startwaffe."]];
    return L;
}
function talent_stat_value_text(_kind,_v) {
    switch(_kind) {
        case 1:return "+"+string(round(_v*100))+"%";
        case 2:return "-"+string_format(_v,0,2)+" s";
        case 3:return "Ja";
        case 4:return string(weapon_hits_unlocked())+" / "+("9"); // hits 7-9 since 02.12.2026 (the row read "9 / 6")
    }
    return "+"+(_v==round(_v) ? string(_v) : string_format(_v,0,1));
}
/// [[label, value text]] of every value the learned talents of this class give together.
function talent_stat_totals() {
    var L=talent_stat_labels(),out=[];
    for(var i=0;i<array_length(L);i++){var v=talent_stat(L[i][0]);if(v!=0)array_push(out,[L[i][1],talent_stat_value_text(L[i][2],v),L[i][0]]);}
    return out;
}
/// Details of a row of the talent window (user order 01.12.2026): "hit:<k>" an auto hit, "fx:<key>" a value.
function talent_attr_detail(_key,_d) {
    if(string_pos("hit:",_key)==1)return talent_hit_detail(real(string_delete(_key,1,4)));
    var k=string_delete(_key,1,3),L=talent_stat_labels(),out={title:k,lines:[]};
    for(var i=0;i<array_length(L);i++)if(L[i][0]==k) {
        out.title=L[i][1];array_push(out.lines,L[i][3]);
        var rk=talent_rank(_d.id);array_push(out.lines,"Dieser Knoten: "+talent_effect_text(_d,max(1,rk))+(rk<_d.max ? " (Rang "+string(max(1,rk))+")" : ""));
        array_push(out.lines,"Alle Talente zusammen: "+talent_stat_value_text(L[i][2],talent_stat(k)));
    }
    return out;
}
/// Details of auto hit _k (1-9, every class): what it does, its damage, its shape and the conditions of the sequence.
/// Melee numbers come from the chain timeline and master_hit_shape, ranged ones from weapon_move_numbers and
/// class_effects_step: the tables the attacks use. Until 15.12.2026 hits 7-9 showed hit 6 except for the Samurai.
function talent_hit_detail(_k) {
    var cls=talent_class_key(),mvs=weapon_moves(cls),k=clamp(_k,1,array_length(mvs)),mv=mvs[k-1],out={title:"Auto-Hit "+string(k)+": "+mv.name,lines:[mv.text]};
    var pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone,base=-1;
    if(instance_exists(pl))base=(pl.weapon.damage+pl.player_power*pl.weapon.power_scale)*(variable_instance_exists(pl,"weapon_damage_mult") ? pl.weapon_damage_mult : 1);
    if(cls=="Mage" || cls=="Ranger") {
        var m=weapon_move_numbers(cls)[k-1],each=m.mult*(1+talent_stat(cls=="Mage" ? "mage_dmg_pct" : "ranger_dmg_pct"));
        if(m.waves>0)each*=.55; // every wave of a rain deals 55 % (class_effects_step)
        array_push(out.lines,"Schaden: "+string_format(each,0,2)+" x Grundschaden"+(m.count>1 ? " je Geschoss, "+string(m.count)+" Geschosse" : "")+(m.waves>0 ? " je Welle, "+string(m.waves)+" Wellen" : "")+(base>0 ? " (= "+string(round(base*each))+")" : ""));
        if(m.radius>0)array_push(out.lines,"Flaeche: "+string(m.radius)+" px Radius");
        if(cls=="Mage" && (k==6 || k==8))array_push(out.lines,"Nach 1 s explodiert der Stern, zieht die Gegner an und explodiert 0,3 s spaeter noch einmal mit 50% auf etwas kleinerer Flaeche.");
        if(cls=="Mage" && k==8)array_push(out.lines,"Die zweite Nova faellt auf den naechsten anderen Gegner in bis zu 420 px um dich, sonst auf dasselbe Ziel.");
    } else if(cls=="Samurai") { // heavy single hits (scripts/samurai_heavy): the numbers the hit itself uses
        var sh=heavy_shape(k,pl),T=heavy_hit_table(k),mult=sh.mult*(1+talent_stat("sword_dmg_pct")),stab=T.strokes[0].stab,cuts=array_length(T.strokes);
        array_push(out.lines,"Schaden: "+string_format(mult,0,2)+" x Grundschaden"+(cuts>1 ? " auf zwei Schnitte" : "")+(base>0 ? " (= "+string(round(base*mult))+")" : ""));
        array_push(out.lines,"Reichweite "+string(round(sh.radius))+" px"+(stab ? ", gerader Stich" : (sh.span>=180 ? ", rundum" : ", Bogen "+string(round(sh.span*2))+" Grad")));
        // the three combos (user 08.12.2026, scripts/samurai_heavy)
        if(k<=3)array_push(out.lines,"Combo 1: ein schwerer Hieb, langes Ausholen, kurzer Schlag. Getroffene Gegner taumeln.");
        else if(k<=6)array_push(out.lines,"Combo 2, ab zwei Ladungen: drei schnelle Schnitte rundum in einer halben Sekunde, auch im Laufen.");
        else array_push(out.lines,"Finale, mit drei Ladungen (verbraucht sie): zwei schnelle Hiebe, 2 s Aufladen, ein Schnitt rundum. Treffer unterbrechen es nicht.");
        if(k==9){var rs=heavy_ring_shape(pl),rm=rs.mult*(1+talent_stat("sword_dmg_pct"));array_push(out.lines,"Danach 5 s Schwertkreise: alle 0,5 s einer bis "+string(round(rs.radius))+" px, je "+string_format(rm,0,2)+" x Grundschaden"+(base>0 ? " (= "+string(round(base*rm))+")" : ""));}
        if(rx_is_finisher(k))array_push(out.lines,k<9 ? "Combo-Hit: zuendet die Markierungen deiner Zauber und gibt eine Ladung." : "Combo-Hit: zuendet die Markierungen deiner Zauber, die Schwertkreise auch.");
        array_push(out.lines,"Ein Treffer setzt nur die laufende Combo auf ihren ersten Hieb zurueck; die Ladungen bleiben.");
        var node=talent_big_for_hit(k),el=node!="" ? talent_big_active(node) : -1;
        if(el>=0)array_push(out.lines,element_name(el)+": "+weapon_element_text(el)); // all seven versions since K59
        return out;
    } else {
        var tl=atl_get("sword_chain"),stage=((k-1) mod 3)+1,ev=undefined; // every chain plays the three stages of the timeline
        for(var i=0;i<array_length(tl.events);i++)if(tl.events[i].ev=="hitbox_on" && tl.events[i].stage==stage)ev=tl.events[i];
        if(is_struct(ev)) {
            var r=ev.radius*(instance_exists(pl) ? pl.spell_area : 1)*(1+talent_stat("sword_reach_pct")),sh=master_hit_shape(k,r,ev.span),mult=ev.mult*sh.mult*(1+talent_stat("sword_dmg_pct"));
            array_push(out.lines,"Schaden: "+string_format(mult,0,2)+" x Grundschaden"+(base>0 ? " (= "+string(round(base*mult))+")" : ""));
            array_push(out.lines,"Reichweite "+string(round(sh.radius))+" px, Bogen "+string(round(sh.span*2))+" Grad");
            if(sh.wave>0)array_push(out.lines,"Druckwelle "+string(sh.wave)+" px mit "+string(round(sh.wave_mult*100))+"% des Hiebs");
        }
        array_push(out.lines,"Eine Kette spielt drei Hiebe hintereinander.");
    }
    if(k<=3)array_push(out.lines,"Folge 1-2-3; ohne den zweiten grossen Knoten wiederholt sie sich.");
    else if(k<=6)array_push(out.lines,"Nach 1-2-3 folgen 4-5-6. Ohne Combo 7-9 wiederholen sie sich, solange du keinen Schaden nimmst. Ein Treffer setzt die Folge auf Hit 1 zurueck.");
    else array_push(out.lines,"Nach 1-2-3 und 4-5-6 folgen 7-8-9 und wiederholen sich, solange du keinen Schaden nimmst. Ein Treffer setzt die Folge auf Hit 1 zurueck.");
    if(rx_is_finisher(k))array_push(out.lines,"Abschluss-Hit: normale Gegner taumeln; mit einem Element zuendet er den Zustand eines anderen Elements am Gegner (Reaktion).");
    if(k==9)array_push(out.lines,"Combo-Hit: gibt eine Makellos-Ladung; drei entladen sich gross. Jeder Treffer auf dich loescht sie, auch einer auf den Schild.");
    var node=talent_big_for_hit(k),el=node!="" ? talent_big_active(node) : -1;
    if(el>=0)array_push(out.lines,element_name(el)+": "+weapon_element_text(el)); // all seven versions since K59
    return out;
}
/// HUD hint while talent points are unspent.
function talent_hud_draw() {
    if(!variable_global_exists("talent_points") || global.talent_points<=0)return;
    var gh=display_get_gui_height(),pulse=.55+.45*sin(current_time/180);
    var txt="Talentpunkte: "+string(global.talent_points)+"  [T]";
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    // since K60 the hint stands over the world during play: a dark outline like the life number keeps it readable on light ground
    draw_set_color(HUD_INK);for(var d=0;d<4;d++)ui_text(14+(d==0)-(d==1),gh-28+(d==2)-(d==3),txt);
    draw_set_color(merge_color(make_color_rgb(242,206,120),c_white,pulse*.3+(global.talent_flash>0 ? .3 : 0)));
    ui_text(14,gh-28,txt);
    draw_set_color(c_white);
}
