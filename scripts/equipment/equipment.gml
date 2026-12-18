/// Equipment (reworked 30.11.2026, user decisions): finds are rare and strong, the immediate reward inside a run (talents
/// are spent between runs). Rarities as in Path of Exile: white, blue, yellow, legendary; early levels give white only,
/// higher rarities come with the later levels of the campaign. Gear stays in the save game, per class
/// (scripts/savegame). Items are picked up by walking over them, auto-equip into empty slots, otherwise go to the
/// backpack. All numbers are first, untested values.
/// Since K71 (user 17.12.2026: "viel, viel seltener ... soll nie Stats geben, sondern immer sowas wie Cooldown Reduction,
/// Prozent Schaden auf X Element"): only the end boss leaves an item for sure, the main bosses of minutes 10 and 20 and
/// the arenas now and then, normal enemies and elites never; every value changes the build (cooldown, damage of one
/// element, reactions, area, duration, the finishing hit, healing), none is a base value (life, armour, power, crit).
/// Items of the old values are removed from the save game when it loads (equipment_load).
function equipment_config() {
    static cfg={boss_chance:.25,arena_chance:.2,backpack_size:99,pickup_radius:34,max_world_drops:24, // K71: no enemy finds; main bosses of minutes 10/20 25 %, arenas 20 %, the end boss always
        ilvl_per_level:4,ilvl_minutes:7.5,   // item level: 1, plus 4 per campaign level, plus 1 every 7.5 minutes of the run
        power:1,                              // factor on every value of an item (2.2 until K71; the new values are set directly)
        rarity_mult:[1,1.25,1.6,2.1],rarity_stats:[1,2,3,4],
        // chances of white / blue / yellow / legendary per campaign level; bosses roll some levels higher (luck)
        rarity_weights:[[100,0,0,0],[86,14,0,0],[72,26,2,0],[58,36,6,0],[46,42,11,1],[36,46,16,2],[28,46,22,4],[22,44,28,6],[16,42,34,8]]};
    return cfg;
}
/// Rarity of a find in the current campaign level; _luck rolls as if the level were that much higher.
function equipment_roll_rarity(_luck=0) {
    var w=equipment_config().rarity_weights,lv=variable_global_exists("selected_level") ? global.selected_level : 0;
    var row=w[clamp(lv+_luck,0,array_length(w)-1)],roll=equipment_rng()*100,acc=0;
    for(var r=0;r<4;r++){acc+=row[r];if(roll<acc)return r;}
    return 0;
}
/// Seven slots since 29.11.2026 (user decision: the ring of the menu drafts). New, untested values for the ring.
function equipment_slots() {static s=["weapon","head","chest","hands","feet","trinket","ring"];return s;}
function equipment_slot_label(_slot) {
    switch(_slot){case "weapon":return "Waffe";case "head":return "Kopf";case "chest":return "Brust";case "hands":return "Haende";case "feet":return "Fuesse";case "ring":return "Ring";default:return "Talisman";}
}
function equipment_rarity_name(_r) {static n=["Gewoehnlich","Magisch","Selten","Legendaer"];return n[clamp(_r,0,3)];}
/// White, blue, yellow, legendary orange.
function equipment_rarity_color(_r) {
    switch(clamp(_r,0,3)){case 0:return make_color_rgb(232,236,240);case 1:return make_color_rgb(104,162,255);case 2:return make_color_rgb(246,208,84);default:return make_color_rgb(255,140,46);}
}
function equipment_stat_info() {
    // K71: values that change the build (first, untested values; per item: (base + per * item level) * rarity factor)
    static info={
        cdr_pct:{label:"Abklingzeit der Faehigkeiten",base:.04,per:.001,dec:1,pct:true,minus:true},
        el0_pct:{label:"Schaden mit Feuer",base:.08,per:.002,dec:1,pct:true},
        el1_pct:{label:"Schaden mit Eis",base:.08,per:.002,dec:1,pct:true},
        el2_pct:{label:"Schaden mit Blitz",base:.08,per:.002,dec:1,pct:true},
        el3_pct:{label:"Schaden mit Wind",base:.08,per:.002,dec:1,pct:true},
        el4_pct:{label:"Schaden mit Erde",base:.08,per:.002,dec:1,pct:true},
        el5_pct:{label:"Schaden mit Licht",base:.08,per:.002,dec:1,pct:true},
        el6_pct:{label:"Schaden mit Dunkelheit",base:.08,per:.002,dec:1,pct:true},
        rx_pct:{label:"Reaktionsschaden",base:.10,per:.002,dec:1,pct:true},
        area_pct:{label:"Wirkflaeche",base:.06,per:.002,dec:1,pct:true},
        dur_pct:{label:"Dauer von Feldern",base:.08,per:.002,dec:1,pct:true},
        fin_pct:{label:"Schaden des Abschlusses (Hit 3, 6, 9)",base:.10,per:.002,dec:1,pct:true},
        heal_pct:{label:"Heilung der Faehigkeiten",base:.08,per:.002,dec:1,pct:true},
        // one more projectile, creature or jump of one form (fixed 1, spell_v2_values and fm_cast; "pj" in the pools)
        pj_geschoss:{label:"Geschoss der Form Geschoss",base:1,per:0,dec:0,pct:false,fixed:true},
        pj_faecher:{label:"Geschoss der Form Faecher",base:1,per:0,dec:0,pct:false,fixed:true},
        pj_regen:{label:"Einschlag der Form Regen",base:1,per:0,dec:0,pct:false,fixed:true},
        pj_beschwoerung:{label:"Wesen der Form Beschwoerung",base:1,per:0,dec:0,pct:false,fixed:true},
        pj_kette:{label:"Sprung der Form Kette",base:1,per:0,dec:0,pct:false,fixed:true}
    };
    return info;
}
/// First entry is the slot's guaranteed primary stat.
function equipment_slot_pool(_slot) { // "el": the damage of one element, "pj": one more projectile of a form, rolled per item (equipment_generate)
    switch(_slot) {
        case "weapon":return ["fin_pct","el","pj","rx_pct","cdr_pct"];
        case "head":return ["cdr_pct","el","area_pct","dur_pct"];
        case "chest":return ["heal_pct","el","dur_pct","rx_pct"];
        case "hands":return ["fin_pct","rx_pct","el","area_pct","pj"];
        case "feet":return ["dur_pct","cdr_pct","el","heal_pct"];
        case "ring":return ["el","cdr_pct","heal_pct","fin_pct"];
        default:return ["el","rx_pct","area_pct","dur_pct","pj"];
    }
}
function equipment_base_name(_slot,_tier) {
    var t=clamp(_tier,0,3),cls=variable_global_exists("selected_character") ? global.selected_character : "Sword";
    switch(_slot) {
        case "weapon":
            if(cls=="Mage"){var n1=["Eichenstab","Kristallstab","Sternenzepter","Leerenfokus"];return n1[t];}
            if(cls=="Ranger"){var n2=["Jagdbogen","Kompositbogen","Mondbogen","Sturmbogen"];return n2[t];}
            if(cls=="Samurai"){var n0=["Wanderklinge","Nodachi","Mondklinge","Drachenklinge"];return n0[t];}
            var n3=["Kurzschwert","Langschwert","Runenklinge","Drachenzahn"];return n3[t];
        case "head":var n4=["Lederkappe","Eisenhelm","Runenhelm","Schuppenhelm"];return n4[t];
        case "chest":var n5=["Lederwams","Kettenhemd","Plattenpanzer","Schuppenpanzer"];return n5[t];
        case "hands":var n6=["Lederhandschuhe","Eisenhandschuhe","Runenhandschuhe","Klauenhandschuhe"];return n6[t];
        case "feet":var n7=["Lederstiefel","Wanderstiefel","Runenstiefel","Schattentreter"];return n7[t];
        case "ring":var n9=["Kupferring","Silberring","Mondring","Drachenring"];return n9[t];
        default:var n8=["Knochenamulett","Silberamulett","Mondtalisman","Phoenixamulett"];return n8[t];
    }
}
function equipment_suffix(_stat) {
    switch(_stat){case "cdr_pct":return " der Weisheit";case "rx_pct":return " der Reaktion";case "area_pct":return " der Weite";case "dur_pct":return " der Dauer";
        case "fin_pct":return " des Abschlusses";case "heal_pct":return " der Heilung";case "el0_pct":return " der Glut";case "el1_pct":return " des Frosts";
        case "el2_pct":return " des Sturms";case "pj_geschoss":case "pj_faecher":case "pj_regen":case "pj_beschwoerung":case "pj_kette":return " der Vielfalt";case "el3_pct":return " des Windes";case "el4_pct":return " der Erde";case "el5_pct":return " des Lichts";case "el6_pct":return " der Schatten";}
    return " der Klinge";
}
/// Damage bonus of the equipment on one hit (apply_attack_damage, K71): the element of the source, the finishing hit of
/// the weapon (3, 6, 9) and the reactions. Additive like the spell damage of the talents.
function equipment_hit_bonus(_sid,_source) {
    if(!variable_global_exists("equipment_cache") || variable_struct_names_count(global.equipment_cache)==0)return 0;
    var b=0,el=-1;
    if(_sid>0)el=rx_spell_element(_sid);
    else if(_sid==0){var hi=rx_hit_info(_source);el=hi[1];if(rx_is_finisher(hi[0]))b+=equipment_stat("fin_pct");}
    else if(_sid==-4 || (_sid==-3 && variable_global_exists("rx_firing") && global.rx_firing))b+=equipment_stat("rx_pct"); // the blast of a reaction runs as a discharge (run_stats_damage)
    if(el>=0 && el<ELEMENT_COUNT)b+=equipment_stat("el"+string(el)+"_pct");
    return b;
}
/// Extra healing of the equipment (run_stats_heal, K71): every heal of an ability heals heal_pct more; returns what it added.
function equipment_heal_bonus(_amount) {
    var e=equipment_stat("heal_pct");if(e<=0 || _amount<=0 || !instance_exists(ObjectPlayer))return 0;
    var pl=ObjectPlayer,b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+_amount*e);return pl.hp-b;
}
/// One more projectile, creature or jump of the form of ability _sid from the equipment (spell_v2_values, fm_cast; K71).
function equipment_form_extra(_sid) {
    if(!variable_global_exists("equipment_cache") || variable_struct_names_count(global.equipment_cache)==0)return 0;
    var k=fm_key(_sid);return is_string(k) ? round(equipment_stat("pj_"+k)) : 0;
}
/// An item of the current values only (K71): pieces of the old base values are taken from the save game.
function equipment_item_valid(_item) {
    if(!is_struct(_item) || !variable_struct_exists(_item,"stats") || !is_struct(_item.stats))return false;
    var info=equipment_stat_info(),k=variable_struct_get_names(_item.stats);
    for(var i=0;i<array_length(k);i++)if(!variable_struct_exists(info,k[i]))return false;
    return true;
}
/// Icon frame in spr_eq_icons: 0 sword, 1 staff, 2 bow, 3 head, 4 chest, 5 hands, 6 feet, 7 trinket, 8 ring.
function equipment_icon_frame(_slot) {
    if(_slot=="weapon"){var cls=variable_global_exists("selected_character") ? global.selected_character : "Sword";return cls=="Mage" ? 1 : (cls=="Ranger" ? 2 : 0);}
    var order=["head","chest","hands","feet","trinket","ring"];
    for(var i=0;i<6;i++)if(order[i]==_slot)return 3+i;
    return 7;
}
/// Deterministic item generation from the run's own RNG stream (independent of particles/boss choice).
function equipment_rng() {
    global.equipment_seed=(global.equipment_seed*16807) mod 2147483647;
    return global.equipment_seed/2147483647;
}
function equipment_generate(_slot,_rarity,_ilvl) {
    var cfg=equipment_config(),info=equipment_stat_info(),pool=equipment_slot_pool(_slot),r=clamp(_rarity,0,3);
    var count=min(array_length(pool),cfg.rarity_stats[r]),chosen=[pool[0]],rest=[];
    for(var i=1;i<array_length(pool);i++)array_push(rest,pool[i]);
    while(array_length(chosen)<count && array_length(rest)>0){var k=floor(equipment_rng()*array_length(rest));array_push(chosen,rest[k]);array_delete(rest,k,1);}
    var stats={};
    for(var i=0;i<array_length(chosen);i++) {
        if(chosen[i]=="el")chosen[i]="el"+string(min(ELEMENT_COUNT-1,floor(equipment_rng()*ELEMENT_COUNT)))+"_pct"; // one element per item (K71)
        if(chosen[i]=="pj"){var PJ=["pj_geschoss","pj_faecher","pj_regen","pj_beschwoerung","pj_kette"];chosen[i]=PJ[min(4,floor(equipment_rng()*5))];}
        var key=chosen[i],s=info[$ key],v=(s.base+s.per*_ilvl)*cfg.power*cfg.rarity_mult[r]*(.88+equipment_rng()*.24);
        if(variable_struct_exists(s,"fixed"))v=s.base;else if(s.dec==0)v=max(1,round(v));
        stats[$ key]=v;
    }
    var name=equipment_base_name(_slot,floor((_ilvl-1)/12)); // the base name follows the act (twelve item levels each)
    if(r>=1 && count>=2)name+=equipment_suffix(chosen[1]);
    return {slot:_slot,rarity:r,ilvl:_ilvl,stats:stats,name:name,order:chosen};
}
function equipment_random_slot() {var s=equipment_slots();return s[floor(equipment_rng()*array_length(s))];}
function equipment_item_level() {
    var cfg=equipment_config(),lv=variable_global_exists("selected_level") ? global.selected_level : 0;
    return 1+lv*cfg.ilvl_per_level+floor((variable_global_exists("round_seconds") ? global.round_seconds : 0)/60/cfg.ilvl_minutes);
}

// ---------------- State ----------------
function equipment_reset_run() {
    global.equipment={};var s=equipment_slots();for(var i=0;i<array_length(s);i++)global.equipment[$ s[i]]=undefined;
    global.equipment_backpack=[];global.equipment_drops=[];global.equipment_hover=-1;global.equipment_found=0;global.equipment_bag_scroll=0;
    global.equipment_seed=max(1,(variable_global_exists("choice_rng") ? global.choice_rng : 12345) mod 2147483646);
    if(!variable_global_exists("toasts"))global.toasts=[];
    if(equipment_persistent())equipment_load(); // the gear of the class from the save game
    equipment_rebuild_cache();
}
/// Gear stays in the save game per class (user 30.11.2026). Same rule as talents: only the real game reads and writes;
/// test mode, review scenarios and renamed test builds start every run without gear.
function equipment_persistent() {return talent_persistent();}
function equipment_snapshot() {return json_stringify({equipment:global.equipment,backpack:global.equipment_backpack});}
function equipment_save() {
    if(!equipment_persistent() || !variable_global_exists("equipment") || !is_struct(global.equipment))return false;
    var now=equipment_snapshot();
    if(variable_global_exists("equipment_saved") && global.equipment_saved==now)return false;
    // one JSON text file per save game and class (an ini value cannot hold the quotes and the length of the JSON)
    var f=file_text_open_write(savegame_gear_file());if(f<0)return false;
    file_text_write_string(f,now);file_text_close(f);
    global.equipment_saved=now;
    return true;
}
function equipment_load() {
    var name=savegame_gear_file(),text="";global.equipment_saved="";
    if(!file_exists(name))return false;
    var f=file_text_open_read(name);if(f<0)return false;
    while(!file_text_eof(f)){text+=file_text_read_string(f);file_text_readln(f);}
    file_text_close(f);
    if(text=="")return false;
    try {
        global.equipment_saved=text;
        var data=json_parse(text),s=equipment_slots();
        // since K71 only items of the current values come back (equipment_item_valid); the old pieces are dropped
        for(var i=0;i<array_length(s);i++)if(variable_struct_exists(data.equipment,s[i]) && equipment_item_valid(data.equipment[$ s[i]]))global.equipment[$ s[i]]=data.equipment[$ s[i]];
        if(is_array(data.backpack))for(var i=0;i<min(array_length(data.backpack),equipment_config().backpack_size);i++)if(equipment_item_valid(data.backpack[i]))array_push(global.equipment_backpack,data.backpack[i]);
    } catch(_e) {show_debug_message("EQUIPMENT_LOAD_FAILED "+string(_e));return false;}
    return true;
}
function equipment_rebuild_cache() {
    var cache={},s=equipment_slots();
    for(var i=0;i<array_length(s);i++) {
        var it=global.equipment[$ s[i]];if(!is_struct(it))continue;
        var keys=variable_struct_get_names(it.stats);
        for(var k=0;k<array_length(keys);k++)cache[$ keys[k]]=(variable_struct_exists(cache,keys[k]) ? cache[$ keys[k]] : 0)+it.stats[$ keys[k]];
    }
    global.equipment_cache=cache;
}
function equipment_stat(_key) {
    if(!variable_global_exists("equipment_cache"))return 0;
    return variable_struct_exists(global.equipment_cache,_key) ? global.equipment_cache[$ _key] : 0;
}
function equipment_score(_item) {
    if(!is_struct(_item))return 0;
    var info=equipment_stat_info(),keys=variable_struct_get_names(_item.stats),total=0;
    for(var k=0;k<array_length(keys);k++)total+=_item.stats[$ keys[k]]/info[$ keys[k]].base;
    return total;
}
/// Put an item into its slot. The previous item (if any) goes to the backpack. Returns false if nothing changed.
function equipment_equip(_item) {
    if(!is_struct(_item))return false;
    var old=global.equipment[$ _item.slot];
    global.equipment[$ _item.slot]=_item;
    if(is_struct(old))array_push(global.equipment_backpack,old);
    equipment_rebuild_cache();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
/// Pickup rule: empty slot -> equip, otherwise backpack. Returns false only if the backpack is full.
function equipment_receive(_item) {
    var name_col=equipment_rarity_color(_item.rarity),cur=global.equipment[$ _item.slot];
    if(!is_struct(cur)){equipment_equip(_item);feedback_toast_add("Angelegt: "+_item.name,name_col);}
    else if((_item.rarity>cur.rarity || equipment_score(_item)>=equipment_score(cur)*1.2) && (array_length(global.equipment_backpack)<equipment_config().backpack_size || cur.rarity==0)) {
        // Clearly better (higher rarity or >= 20 % stronger): equip directly; the old piece goes to the backpack
        // (a common piece is dropped when the backpack is full). Manual choice stays possible in the character screen.
        global.equipment[$ _item.slot]=undefined;equipment_rebuild_cache();
        if(array_length(global.equipment_backpack)<equipment_config().backpack_size)array_push(global.equipment_backpack,cur);
        equipment_equip(_item);feedback_toast_add("Besser - angelegt: "+_item.name,name_col);
    }
    else if(array_length(global.equipment_backpack)<equipment_config().backpack_size){array_push(global.equipment_backpack,_item);feedback_toast_add("Gefunden: "+_item.name+" (Rucksack, [T])",name_col);}
    else return false;
    global.equipment_found++;fg_sfx("chest_open");
    return true;
}
function equipment_drop(_x,_y,_item) {
    var cfg=equipment_config();
    if(array_length(global.equipment_drops)>=cfg.max_world_drops)array_delete(global.equipment_drops,0,1);
    array_push(global.equipment_drops,{x:clamp(_x,24,room_width-24),y:clamp(_y,24,room_height-24),item:_item,age:0,blocked:false});
}
/// Finds of bosses (K71, user 17.12.2026: "viel, viel seltener. Vielleicht auch bei einem Endboss droppen"): the end boss of
/// a level always leaves one item (rarity as if the level were three higher), the main bosses of minutes 10 and 20 one
/// in four (two higher), minibosses none. Until K71 one item per boss and an extra weapon from the end boss.
function equipment_boss_drop(_b) {
    if(!variable_global_exists("equipment_drops"))return false;
    var main=is_struct(_b.boss_data) && _b.boss_data.main,ilvl=equipment_item_level(),cfg=equipment_config();
    var final=(is_struct(_b) ? variable_struct_exists(_b,"dwp_final") : variable_instance_exists(_b,"dwp_final")) && _b.dwp_final;
    if(final){equipment_drop(_b.x-36,_b.y+18,equipment_generate(equipment_random_slot(),equipment_roll_rarity(3),ilvl+2));return true;}
    if(main && equipment_rng()<cfg.boss_chance){equipment_drop(_b.x-36,_b.y+18,equipment_generate(equipment_random_slot(),equipment_roll_rarity(2),ilvl+1));return true;}
    return false;
}
/// A find of an arena (scripts/map_events, K73): now and then, rarity as for a main boss.
function equipment_arena_drop(_x,_y) {
    if(!variable_global_exists("equipment_drops") || equipment_rng()>=equipment_config().arena_chance)return false;
    equipment_drop(_x,_y,equipment_generate(equipment_random_slot(),equipment_roll_rarity(2),equipment_item_level()+1));return true;
}
function equipment_step(_dt) {
    if(!variable_global_exists("equipment_drops") || !instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,r=equipment_config().pickup_radius;
    for(var i=array_length(global.equipment_drops)-1;i>=0;i--) {
        var d=global.equipment_drops[i];d.age+=_dt;
        var near=point_distance(pl.x,pl.y,d.x,d.y)<=r;
        if(near && !d.blocked) {
            if(equipment_receive(d.item)){light_pulse(d.x,d.y-12,170,equipment_rarity_color(d.item.rarity),1,.35);array_delete(global.equipment_drops,i,1);continue;}
            d.blocked=true;feedback_toast_add("Rucksack voll - im Charaktermenue [T] Platz schaffen",make_color_rgb(255,150,120));
        }
        if(!near)d.blocked=false;
    }
}
function equipment_world_draw() {
    if(!variable_global_exists("equipment_drops"))return;
    var t=current_time/1000;
    for(var i=0;i<array_length(global.equipment_drops);i++) {
        var d=global.equipment_drops[i],col=equipment_rarity_color(d.item.rarity),bob=sin(t*3+i)*3,fade=clamp(d.age*3,0,1),up=w3_fx_up(d.x,d.y);
        gpu_set_blendmode(bm_add);
        draw_set_color(col);
        for(var k=0;k<4;k++){draw_set_alpha((.10-k*.02)*fade);draw_rectangle(d.x-3+k*-1,d.y-14-(70-k*12),d.x+3+k,d.y-14,false);}
        draw_set_alpha(.16*fade);draw_ellipse(d.x-20,d.y-6,d.x+20,d.y+6,false);
        gpu_set_blendmode(bm_normal);
        draw_set_alpha(.5*fade);draw_set_color(c_black);draw_ellipse(d.x-11,d.y-3,d.x+11,d.y+3,false);draw_set_alpha(fade);
        var ic=equipment_item_icon(d.item);
        if(sprite_exists(ic.spr))draw_sprite_ext(ic.spr,ic.frame,d.x,d.y-16+bob,.75,.75,0,c_white,fade);
        else{draw_set_color(col);draw_circle(d.x,d.y-16+bob,7,false);}
        w3_fx_end(up);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
function equipment_lights(_rect) {
    if(!variable_global_exists("equipment_drops"))return;
    for(var i=0;i<array_length(global.equipment_drops);i++){var d=global.equipment_drops[i];atmosphere_source(d.x,d.y-14,95+d.item.rarity*18,equipment_rarity_color(d.item.rarity),.85,_rect);}
}
/// Dropped gear on the minimap: a dot in its rarity colour (_ox, _oy: corner of the level on screen, _k: its scale).
function equipment_minimap_draw(_ox,_oy,_k) {
    if(!variable_global_exists("equipment_drops"))return;
    for(var i=0;i<array_length(global.equipment_drops);i++){var d=global.equipment_drops[i],px=_ox+d.x*_k,py=_oy+d.y*_k;draw_set_color(equipment_rarity_color(d.item.rarity));draw_rectangle(px-1,py-1,px+1,py+1,false);}
}

// ---------------- Text helpers ----------------
function equipment_stat_text(_key,_value) {
    var all_info=equipment_stat_info(),s=all_info[$ _key],v=s.pct ? _value*100 : _value;
    var num=string_replace_all(string_format(v,0,s.dec)," ","");
    var unit=s.pct ? "%" : (variable_struct_exists(s,"unit") ? s.unit : "");
    return (variable_struct_exists(s,"minus") ? "-" : "+")+num+unit+" "+s.label;
}

// ---------------- Toast notifications (GUI, real time so they also fade in menus) ----------------
function feedback_toast_add(_text,_color) {
    if(!variable_global_exists("toasts"))global.toasts=[];
    if(array_length(global.toasts)>=5)array_delete(global.toasts,0,1);
    array_push(global.toasts,{text:_text,color:_color,t0:current_time});
}
function feedback_toast_draw() {
    if(!variable_global_exists("toasts"))return;
    var w=display_get_gui_width(),y0=(variable_global_exists("active_boss") && instance_exists(global.active_boss)) ? max(58,round(hud_gy(58))) : 58; // below the boss bar (HUD since K55)
    draw_set_halign(fa_center);draw_set_valign(fa_top);
    for(var i=array_length(global.toasts)-1;i>=0;i--) {
        var e=global.toasts[i],age=(current_time-e.t0)/1000;
        if(age>3.6){array_delete(global.toasts,i,1);continue;}
    }
    for(var i=0;i<array_length(global.toasts);i++) {
        var e=global.toasts[i],age=(current_time-e.t0)/1000,a=clamp(min(age*6,(3.6-age)*2),0,1),tw=ui_text_w(e.text)+24,yy=y0+i*26;
        draw_set_alpha(.72*a);draw_set_color(make_color_rgb(9,13,21));draw_rectangle(w/2-tw/2,yy,w/2+tw/2,yy+22,false);
        draw_set_alpha(a);draw_set_color(e.color);draw_rectangle(w/2-tw/2,yy,w/2+tw/2,yy+22,true);ui_text(w/2,yy+3,e.text);
    }
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);
}

// ---------------- Character screen panel ----------------
/// Equipment tab (scripts/menu_v3): the six slot icons in two rows of three in the middle card, the backpack as a grid
/// in the right card (6 to 10 columns, as many as fit its width, so the card has no empty strip). Drag and drop and clicks use these rectangles (scripts/equipment_ui).
/// Since 03.12.2026 the backpack holds 99 pieces (user): the grid shows as many rows as fit above the hint line and
/// scrolls by rows (global.equipment_bag_scroll; mouse wheel, right stick, dragging to its edge).
function equipment_panel_geometry(_L) {
    var cell=min(72,(_L.eq_w-36-2*16)/3),x0=_L.eq_x+(_L.eq_w-(3*cell+2*16))/2,y0=_L.ay+104;
    var avail=_L.bag_w-36-14,cols=clamp(floor((avail+8)/64),6,10),bag_cell=floor(min(64,(avail-(cols-1)*8)/cols)),gw=cols*(bag_cell+8)-8;
    var bx0=_L.bag_x+18+floor((avail-gw)/2),bag_y=_L.ay+56;
    var rows=max(1,floor((_L.ay+_L.ah-40-bag_y+8)/(bag_cell+8))),total=ceil(equipment_config().backpack_size/cols),max_scroll=max(0,total-rows);
    if(!variable_global_exists("equipment_bag_scroll"))global.equipment_bag_scroll=0;
    global.equipment_bag_scroll=clamp(global.equipment_bag_scroll,0,max_scroll);
    return {cell:cell,x0:x0,y0:y0,bag_cell:bag_cell,bag_cols:cols,bx0:bx0,bag_y:bag_y,bag_rows:rows,bag_total:total,bag_scroll:global.equipment_bag_scroll,bag_max_scroll:max_scroll,
            bag_h:rows*(bag_cell+8)-8,bar_x:bx0+gw+10};
}
function equipment_slot_rect(_G,_i) {var col=_i==6 ? 1 : _i mod 3,row=_i div 3;return {x:_G.x0+col*(_G.cell+16),y:_G.y0+row*(_G.cell+30),w:_G.cell,h:_G.cell};} // the ring sits alone in the middle of the third row
/// Cell _i of the backpack on screen; vis false when its row is scrolled out of the grid (then it is neither drawn nor hit).
function equipment_bag_rect(_G,_i) {var col=_i mod _G.bag_cols,row=(_i div _G.bag_cols)-_G.bag_scroll;return {x:_G.bx0+col*(_G.bag_cell+8),y:_G.bag_y+row*(_G.bag_cell+8),w:_G.bag_cell,h:_G.bag_cell,vis:row>=0 && row<_G.bag_rows};}
/// Scroll the backpack grid so that cell _i is visible.
function equipment_bag_show(_L,_i) {var G=equipment_panel_geometry(_L),row=_i div G.bag_cols;if(row<G.bag_scroll)global.equipment_bag_scroll=row;else if(row>=G.bag_scroll+G.bag_rows)global.equipment_bag_scroll=row-G.bag_rows+1;}
/// Scrolling of the backpack grid: mouse wheel or right stick over the inventory card, or an item dragged to its top or
/// bottom edge (one row every 0.15 s).
function equipment_bag_scroll_step(_L,_G,_mx,_my) {
    if(_G.bag_max_scroll<=0)return;
    var over=point_in_rectangle(_mx,_my,_L.bag_x,_L.ay,_L.bag_x+_L.bag_w,_L.ay+_L.ah),dir=0;
    if(over){if(mouse_wheel_down())dir=1;if(mouse_wheel_up())dir=-1;}
    var P=pad_state(),drag=variable_global_exists("eq_drag") && is_struct(global.eq_drag) && global.eq_drag.moved,want=0;
    if(over && abs(P.ry)>.5)want=sign(P.ry);
    if(drag && _mx>=_L.bag_x && _mx<=_L.bag_x+_L.bag_w){if(_my<_G.bag_y+10)want=-1;else if(_my>_G.bag_y+_G.bag_h-10 && _my<_G.bag_y+_G.bag_h+40)want=1;}
    if(!variable_global_exists("equipment_bag_rep"))global.equipment_bag_rep=0;
    if(want!=0){global.equipment_bag_rep-=delta_time/1000000;if(global.equipment_bag_rep<=0){dir=want;global.equipment_bag_rep=.15;}}else global.equipment_bag_rep=0;
    if(dir!=0)global.equipment_bag_scroll=clamp(global.equipment_bag_scroll+dir,0,_G.bag_max_scroll);
}
/// Thin scroll bar right of the grid (only when the backpack has more rows than fit).
function equipment_bag_bar_draw(_G) {
    if(_G.bag_max_scroll<=0)return;
    var x0=_G.bar_x,y0=_G.bag_y,h=_G.bag_h,th=max(18,h*_G.bag_rows/_G.bag_total),ty=y0+(h-th)*_G.bag_scroll/_G.bag_max_scroll;
    draw_set_alpha(.35);draw_set_color(mv3_col("ivory_dark"));draw_rectangle(x0,y0,x0+5,y0+h,false);
    draw_set_alpha(.9);draw_set_color(mv3_col("blue"));draw_rectangle(x0,ty,x0+5,ty+th,false);draw_set_alpha(1);
}
function equipment_menu_step(_L,_mx,_my) {
    var G=equipment_panel_geometry(_L);global.equipment_hover=-1;
    equipment_bag_scroll_step(_L,G,_mx,_my);G=equipment_panel_geometry(_L);
    for(var i=0;i<array_length(equipment_slots());i++){var r=equipment_slot_rect(G,i);if(point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h))global.equipment_hover=i;}
    for(var i=0;i<equipment_config().backpack_size;i++){var r=equipment_bag_rect(G,i);if(r.vis && point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h))global.equipment_hover=100+i;}
    equipment_input(_mx,_my); // drag and drop, click, right click (scripts/equipment_ui)
}
/// Item picture: the slot icon in spr_eq_icons. (The per-class pictures cut from the old figures' gear are gone,
/// user order 29.11.2026; the rarity shows in the frame colour.)
/// Since 29.11.2026 (icon sheets of Codex): a picture of the piece itself, spr_eqi_<kind> with three drafts to choose from
/// (user 30.11.2026; until chosen, draft 1, scripts/spell icon_variant);
/// the weapon follows the class. The slot symbols of spr_eq_icons stay as the fallback and for empty slots.
function equipment_item_icon(_item) {
    var kind=_item.slot;
    if(kind=="weapon"){var cls=variable_global_exists("selected_character") ? global.selected_character : "Sword";kind="weapon_"+(cls=="Mage" ? "mage" : (cls=="Ranger" ? "ranger" : (cls=="Samurai" ? "samurai" : "sword")));}
    var piece=asset_get_index("spr_eqi_"+kind);
    if(sprite_exists(piece))return {spr:piece,frame:icon_variant(piece)};
    return {spr:asset_get_index("spr_eq_icons"),frame:equipment_icon_frame(_item.slot)};
}
function equipment_icon_draw(_item,_x,_y,_size,_alpha=1) {
    var ic=equipment_item_icon(_item),spr=ic.spr;
    if(sprite_exists(spr))draw_sprite_stretched_ext(spr,ic.frame,_x,_y,_size,_size,c_white,_alpha);
    else{draw_set_color(equipment_rarity_color(_item.rarity));draw_circle(_x+_size/2,_y+_size/2,_size*.3,false);}
}
function equipment_tooltip_draw(_L) {equipment_drag_draw(_L);equipment_tooltips_draw(_L);} // scripts/equipment_ui
