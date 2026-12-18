/// Title menu (user 30.11.2026; since 18.12.2026 after concept C of K75, drawn with scripts/ui_kit, section at the end):
///   splash  : "FirstGame" with a loading bar while the texture pages are unpacked, so the first run does not stutter
///   slots   : three save games, saved automatically (scripts/savegame); an empty slot starts a new game
///   main    : Spiel fortsetzen (while a run is saved, scripts/run_resume), Neues Spiel, Talente, Einstellungen, Musik und
///             Lizenzen, Spielstand wechseln, Beenden (and the development entries)
///   new_confirm : "Neues Spiel" while a run is saved asks before the saved run is dropped (K74)
///   credits : the music and its licences (K74, music_credits in scripts/audio_manager)
///   characters / levels : choice of class and level, then the run starts
///   talents : the talent tree of a class; talents are only spent here, between runs (in a run the tab is an overview)
///   settings: the list of settings
/// Runs inside ObjectMainMenu (menu_mode, menu_index). Test mode and Review Center keep their own screens.

// Start of the real game (user 06.12.2026): its own random numbers. GameMaker starts every session with the same
// seed unless the game asks for another one, so spawns, loot and boss patterns began the same way after every
// start. Test copies (another project name) keep the fixed seed: harnesses and simulations repeat.
if(game_project_name=="FirstGame")randomize();
#macro TITLE_SPLASH_MIN 1.2
function title_state() {
    if(!variable_global_exists("title") || !is_struct(global.title))global.title={t:0,splash:0,confirm:-1,note:"",note_time:0,booted:false};
    return global.title;
}
/// Mode the title opens with: the splash once per start of the real game, afterwards the main list.
function title_start_mode() {
    var T=title_state();
    if(T.booted || !savegame_persistent())return "main";
    return "splash";
}
function title_classes() {static c=["Sword","Mage","Ranger","Samurai"];return c;}
function title_class_index() {var c=title_classes();for(var i=0;i<array_length(c);i++)if(c[i]==global.selected_character)return i;return 0;}
/// Index of a main entry by the start of its label (the list changes with the development entries).
function title_main_index(_label) {var l=menu_labels("main");for(var i=0;i<array_length(l);i++)if(string_pos(_label,l[i])==1)return i;return 0;}
function title_note(_text) {var T=title_state();T.note=_text;T.note_time=4;}

// ---------------------------------------------------------------- step
function title_step() {
    var T=title_state(),dt=clamp(delta_time/1000000,0,.1);T.t+=dt;T.note_time=max(0,T.note_time-dt);
    switch(menu_mode) {
        case "boss_test":texture_warmup_step();boss_test_menu_step();return;
        case "review":texture_warmup_step();review_center_step();return;
        case "splash":title_splash_step(dt);return;
        case "slots":texture_warmup_step();title_slots_step();return;
        case "talents":title_talents_step();return;
        case "talent_editor":tte_step();return;
        case "levels":texture_warmup_step();title_levels_step();return;
        case "credits":texture_warmup_step();title_credits_step();return;
    }
    texture_warmup_step();
    var previous_menu_index=menu_index,labels=menu_labels(menu_mode),count=array_length(labels);
    if(keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")) || pad_pressed("up"))menu_index=(menu_index+count-1) mod count;
    if(keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")) || pad_pressed("down"))menu_index=(menu_index+1) mod count;
    // the rows as drawn (kit pixels, K75): the main list, the classes, the plain lists
    var R=menu_mode=="main" ? title_main_rows() : (menu_mode=="characters" ? title_class_rows() : title_list_rows(count)),hover=-1;
    for(var i=0;i<min(count,array_length(R));i++)if(uk_in(R[i].x,R[i].y,R[i].w,R[i].h))hover=i;
    if(hover>=0 && (ui_pointer_moved() || mouse_check_button_pressed(mb_left)))menu_index=hover; // a resting pointer does not undo the arrow keys / d-pad
    fg_audio_hover(previous_menu_index,menu_index);
    // character card: left/right or a click on the line of the look switches the look of the marked class (scripts/player_looks)
    if(menu_mode=="characters") {
        var lr=title_look_rect(),side=keyboard_check_pressed(vk_left) || keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("A")) || keyboard_check_pressed(ord("D")) || pad_pressed("left") || pad_pressed("right");
        if(side || (mouse_check_button_pressed(mb_left) && uk_in(lr.x,lr.y,lr.w,lr.h))) {
            var lc=title_classes()[clamp(menu_index,0,3)];player_look_set(lc,!player_look_alt(lc));fg_sfx("ui_click");
        }
    }
    if(menu_mode!="main" && (keyboard_check_pressed(vk_escape) || pad_pressed("back"))) {
        fg_sfx("ui_back");
        menu_mode=menu_mode=="levels" ? "characters" : "main";
        menu_index=menu_mode=="characters" ? title_class_index() : 0;
        return;
    }
    if(keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm") || (mouse_check_button_pressed(mb_left) && hover>=0))menu_activate(menu_index);
}
/// Unpack the texture pages quickly while the name of the game stands; any key or click goes on once all is loaded.
function title_splash_step(_dt) {
    var T=title_state(),pages=texture_warmup_pages();T.splash+=_dt;
    repeat(3)if(global.texture_warmup_index<array_length(pages)){var tex=pages[global.texture_warmup_index];global.texture_warmup_index++;if(!texture_is_ready(tex))texture_prefetch(tex);}
    if(T.splash>.2)uk_fonts_load(); // the faces of the interface behind the loading screen, once its name stands (K75)
    var ready=texture_warmup_done() && T.splash>=TITLE_SPLASH_MIN;
    if(ready && (T.splash>=TITLE_SPLASH_MIN+1.4 || keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_left) || pad_pressed("confirm") || pad_pressed("pause"))) {
        T.booted=true;menu_mode="slots";menu_index=0;
        for(var i=1;i<=SAVE_SLOTS;i++)if(savegame_peek(i).exists){menu_index=i-1;break;} // start on the first used slot
    }
}
function title_slots_step() {
    var T=title_state(),mx=ui_mx(),my=ui_my(),click=mouse_check_button_pressed(mb_left) || pad_pressed("click"),hover=-1,previous=menu_index;
    if(keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A")) || pad_pressed("left")){menu_index=(menu_index+SAVE_SLOTS-1) mod SAVE_SLOTS;T.confirm=-1;}
    if(keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")) || pad_pressed("right")){menu_index=(menu_index+1) mod SAVE_SLOTS;T.confirm=-1;}
    for(var i=0;i<SAVE_SLOTS;i++){var r=title_slot_rect(i);if(uk_in(r.x,r.y,r.w,r.h))hover=i;}
    if(hover>=0 && (ui_pointer_moved() || click))menu_index=hover;
    fg_audio_hover(previous,menu_index);
    // delete: first press asks, the second one on the same slot deletes
    var del=keyboard_check_pressed(vk_delete) || pad_pressed("rclick");
    if(click && hover>=0){var d=title_slot_delete_rect(hover);if(uk_in(d.x,d.y,d.w,d.h)){del=true;click=false;}}
    if(del && savegame_peek(menu_index+1).exists) {
        if(T.confirm==menu_index){savegame_delete(menu_index+1);T.confirm=-1;fg_sfx("ui_back");title_note("Spielstand "+string(menu_index+1)+" geloescht");}
        else {T.confirm=menu_index;fg_sfx("ui_click");}
        return;
    }
    if(keyboard_check_pressed(vk_escape) || pad_pressed("back")){if(T.confirm>=0){T.confirm=-1;fg_sfx("ui_back");}return;}
    if(keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm") || (click && hover>=0)) {
        T.confirm=-1;fg_sfx("ui_click");
        savegame_select(menu_index+1);
        menu_mode="main";menu_index=0;
    }
}
function title_levels_step() {
    var n=level_count(),mx=ui_mx(),my=ui_my(),click=mouse_check_button_pressed(mb_left) || pad_pressed("click"),hover=-1,previous=menu_index;
    menu_index=clamp(menu_index,0,n-1);
    var act=menu_index div 3,st=menu_index mod 3;
    if(keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")) || pad_pressed("up"))st=(st+2) mod 3;
    if(keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")) || pad_pressed("down"))st=(st+1) mod 3;
    if(keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A")) || pad_pressed("left"))act=(act+2) mod 3;
    if(keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")) || pad_pressed("right"))act=(act+1) mod 3;
    menu_index=clamp(act*3+st,0,n-1);
    for(var i=0;i<n;i++){var r=title_level_rect(i);if(uk_in(r.x,r.y,r.w,r.h))hover=i;}
    if(hover>=0 && (ui_pointer_moved() || click))menu_index=hover;
    fg_audio_hover(previous,menu_index);
    if(keyboard_check_pressed(vk_escape) || pad_pressed("back")){fg_sfx("ui_back");menu_mode="characters";menu_index=title_class_index();return;}
    if(keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm") || (click && hover>=0))menu_activate(menu_index);
}
function title_talents_open() {
    menu_mode="talents";global.talent_mouse_armed=false;
    var S=tv3_state();S.radial="";S.focus="";S.sel="";
    talent_reset_run(); // loads the talents of the chosen class from the save game
}
function title_talents_class(_class) {
    if(global.selected_character==_class)return;
    global.selected_character=_class;fg_sfx("ui_click");title_talents_open();
}
function title_talents_close() {fg_sfx("ui_back");menu_mode="main";menu_index=title_main_index("Talente");}
function title_talents_step() {
    var T=pause_tabs_layout(),mx=ui_mx(),my=ui_my(),classes=title_classes(),nc=array_length(classes);
    if(!variable_global_exists("talent_mouse_armed"))global.talent_mouse_armed=false;
    if(!mouse_check_button(mb_left) && !mouse_check_button(mb_right) && !pad_held("click") && !pad_held("rclick"))global.talent_mouse_armed=true;
    var click=mouse_check_button_pressed(mb_left) || pad_pressed("click"),ring=tv3_state().radial!=""; // the open element ring takes Escape and clicks (K59)
    if(!ring) {
        if(keyboard_check_pressed(vk_escape) || pad_pressed("back")){title_talents_close();return;}
        var ci=title_class_index();
        if(pad_pressed("tab_next")){title_talents_class(classes[(ci+1) mod nc]);return;}
        if(pad_pressed("tab_prev")){title_talents_class(classes[(ci+nc-1) mod nc]);return;}
        for(var i=0;i<=nc;i++) {
            var r=pause_tab_rect(i);if(!click || !point_in_rectangle(mx,my,r.x,r.y,r.x+r.w,r.y+r.h))continue;
            global.talent_mouse_armed=false;
            if(i==nc)title_talents_close();else title_talents_class(classes[i]);
            return;
        }
    }
    talent_map_step(T,mx,my);
}

// ---------------------------------------------------------------- draw
/// Ground of a title screen in the frame of the pause (the talent net editor): the scene, veiled, and the dark frame.
function title_backdrop() {
    var gw=display_get_gui_width(),gh=display_get_gui_height();
    uk_begin();title_scene_draw(.55);uk_end();
    draw_set_font(-1);draw_set_alpha(1);
    mv3_frame(6,6,gw-12,gh-12);
}
// ---------------------------------------------------------------- music and licences (K74)
function title_credits_step() {
    var r=title_credits_back_rect(),hover=uk_in(r.x,r.y,r.w,r.h);
    if(keyboard_check_pressed(vk_escape) || pad_pressed("back") || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm") || (mouse_check_button_pressed(mb_left) && hover)){fg_sfx("ui_back");menu_mode="main";menu_index=title_main_index("Musik");}
}
function title_talents_draw() {
    var L=mv3_layout(),classes=title_classes(),nc=array_length(classes),names=menu_labels("characters"),ci=title_class_index(),s=savegame_state();
    // concept C (K75 package 4): the scene of the title behind the frame, the name with its amber bar like the pause
    uk_begin();title_scene_draw(.55);uk_end();
    draw_set_font(-1);draw_set_alpha(1);
    mv3_frame(L.fx,L.fy,L.fw,L.fh);
    uk_begin(true);
    uk_rect(L.fx+24,L.fy+12,24,3,1.5,UK_AC,1);uk_text(L.fx+24,L.fy+20,"TALENTE",UKF_HEAD,22,UK_TX,1,0,.02);
    uk_text(L.fx+L.fw-24,L.fy+22,"SPIELSTAND "+string(s.slot)+"   KONTOSTUFE "+string(savegame_level()),UKF_LABEL,12.5,UK_TX2,1,2,.1);
    uk_end();
    for(var i=0;i<=nc;i++) {
        var r=pause_tab_rect(i);
        mv3_button(r.x,r.y,r.w,r.h,i==nc ? "Zurueck" : names[i],i==ci ? 2 : (mv3_hover(r.x,r.y,r.w,r.h) ? 1 : 0),1);
    }
    talent_map_draw(pause_tabs_layout());
    mv3_text(L.fx+26,L.bar_y+9,"Talente verteilst du hier oder im Lauf in der Pause (T). Shift haelt das Fenster eines Knotens fest.",mv3_col("ink_soft"),.85);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}

// ---------------------------------------------------------------- look of the title (K75, concept C, user 18.12.2026)
// Drawn with the kit (scripts/ui_kit) in kit pixels of 1920 x 1080; the geometry functions below are the same for
// drawing and input (uk_in). Test mode, Review Center, the talent net and its editor keep their own screens for now.
/// The picture behind the title: a scene of the game drifting slowly, dark to the left where the lists stand;
/// _veil darkens it evenly for the screens with cards in the middle.
function title_scene_draw(_veil=0) {
    var T=title_state(),k=1.05+.015*sin(T.t*.05),w=UK_W*k,h=UK_H*k,ink=uk_hex($07090D);
    if(sprite_exists(spr_uk_title))draw_sprite_ext(spr_uk_title,0,(UK_W-w)*.5+sin(T.t*.031)*16,(UK_H-h)*.5+cos(T.t*.027)*9,k,k,0,c_white,1);
    else uk_rect(0,0,UK_W,UK_H,0,ink,1);
    uk_fade(0,0,615,UK_H,ink,.94,.82,true);uk_fade(615,0,575,UK_H,ink,.82,.25,true);uk_fade(1190,0,730,UK_H,ink,.25,.1,true); // edge to edge: an overlap drew a dark seam
    uk_fade(0,0,UK_W,324,ink,.4,0);uk_fade(0,756,UK_W,324,ink,0,.6);
    if(_veil>0)uk_rect(0,0,UK_W,UK_H,0,ink,_veil);
}
/// Heading of a title screen: the amber bar, the name, a line under it.
function title_head(_text,_sub="") {
    uk_rect(150,128,72,7,3.5,UK_AC,1);
    uk_text_sh(146,154,_text,UKF_HEAD,72,UK_TX,1,0,.03);
    if(_sub!="")uk_text_sh(150,236,_sub,UKF_BODY,22,UK_TX2,1);
}
/// Key hints at the bottom left of the title screens.
function title_hints(_list) {uk_hints(132,UK_H-76,_list);}
function title_back_hint() {return [[[pad_in_use() ? "B" : "Esc"],"Zurueck"]];}

// ---- main list
/// The line under the chosen main entry.
function title_main_sub(_label) {
    if(_label=="Spiel fortsetzen")return run_resume_info(run_resume_read());
    if(_label=="Neues Spiel")return "Klasse und Level waehlen";
    if(_label=="Talente")return "Das Talentnetz jeder Klasse - "+string(savegame_points_total())+" Punkte im Konto";
    if(_label=="Einstellungen")return "Bild, Ton und Effekte";
    if(_label=="Musik und Lizenzen")return "Musik, Schriften und ihre Lizenzen";
    if(_label=="Spielstand wechseln")return "Spielstand "+string(savegame_state().slot)+" ist geladen";
    return "";
}
/// Rows of the main list: the chosen entry tall with its line, the others smaller (they move closer with many entries).
function title_main_rows() {
    var L=menu_labels("main"),n=array_length(L),sel=clamp(menu_index,0,n-1),hs=title_main_sub(L[sel])!="" ? 116 : 80,step=min(60,(1000-372-hs)/max(1,n-1)),R=[],yy=372;
    for(var i=0;i<n;i++){var h=i==sel ? hs : step;array_push(R,{x:120,y:yy,w:780,h:h});yy+=h;}
    return R;
}
function title_main_draw() {
    var L=menu_labels("main"),R=title_main_rows(),n=array_length(L),sel=clamp(menu_index,0,n-1);
    uk_rect(150,128,72,7,3.5,UK_AC,1);uk_text_sh(144,158,"FIRSTGAME",UKF_HEAD,132,UK_TX,1,0,.015);
    for(var i=0;i<n;i++){
        var r=R[i],t=L[i],chip="",p=string_pos(" (",t);
        if(p>0){chip=string_copy(t,p+2,string_length(t)-p-2);t=string_copy(t,1,p-1);} // "Review-Center (3 offen)": the count as a chip
        if(i==sel){var sub=title_main_sub(L[i]);
            uk_rect(120,r.y+4,6,sub!="" ? 82 : 50,3,UK_AC,1);
            var w=uk_text_sh(150,r.y+12,string_upper(t),UKF_HEAD,54,UK_TX,1,0,.03);
            if(chip!="")uk_chip(150+w+18,r.y+14,string_upper(chip),UK_AC,UK_AC,.18);
            if(sub!="")uk_text_sh(152,r.y+70,uk_fit(sub,740,UKF_BODY,21),UKF_BODY,21,uk_hex($D7DCE5),1);}
        else{var w=uk_text_sh(150,r.y+10,string_upper(t),UKF_LABEL,38,UK_TX,uk_in(r.x,r.y,r.w,r.h) ? .85 : .6,0,.03);
            if(chip!="")uk_chip(150+w+16,r.y+9,string_upper(chip),UK_AC,UK_AC,.18);}
    }
    title_account_draw();
    title_hints([[["^","v"],"Waehlen"],[[pad_in_use() ? "A" : "Enter"],"Bestaetigen"]]);
}
/// The account at the bottom right: save game, runs and time, account level with its bar, the element stock.
function title_account_draw() {
    var s=savegame_state(),p=savegame_progress(s.xp),w=450,h=212,x0=UK_W-48-w,y0=UK_H-48-h,e=element_state();
    uk_card(x0,y0,w,h,16,.78);
    uk_text(x0+26,y0+26,"SPIELSTAND "+string(s.slot),UKF_LABEL,15,UK_AC,1,0,.14);
    uk_text(x0+w-26,y0+26,string(s.runs)+" LAEUFE - "+string_upper(savegame_time_text(s.seconds)),UKF_LABEL,15,UK_MU,1,2,.14);
    uk_text(x0+26,y0+58,"KONTOSTUFE "+string(p.level),UKF_HEAD,36,UK_TX,1,0,.03);
    uk_text(x0+w-26,y0+68,mv3_number(p.into)+" / "+mv3_number(p.need)+" EP",UKF_BODY,17,UK_MU,1,2);
    uk_bar(x0+26,y0+106,w-52,6,p.into/max(1,p.need),UK_AC);
    for(var i=0;i<ELEMENT_COUNT;i++){var cx=x0+54+i*(w-108)/(ELEMENT_COUNT-1),n=e.total[i],c=n>0 ? uk_elem_col(i) : UK_MU;
        uk_glyph(i,cx,y0+146,24,c,n>0 ? 1 : .35);uk_textm(cx,y0+182,n>0 ? mv3_number(n) : "-",UKF_LABEL,17,UK_TX,n>0 ? 1 : .35,1,.02);}
}

// ---- save games
function title_slot_rect(_i) {var w=440,gap=36,x0=960-(3*w+2*gap)*.5;return {x:x0+_i*(w+gap),y:330,w:w,h:450};}
function title_slot_delete_rect(_i) {var r=title_slot_rect(_i);return {x:r.x+r.w-30-150,y:r.y+r.h-30-46,w:150,h:46};}
function title_slot_load_rect(_i,_used) {var r=title_slot_rect(_i);return {x:r.x+30,y:r.y+r.h-30-46,w:r.w-60-(_used ? 162 : 0),h:46};}
function title_slots_draw() {
    var T=title_state();
    title_head("SPIELSTAND WAEHLEN","Gespeichert wird automatisch.");
    for(var i=0;i<SAVE_SLOTS;i++){
        var r=title_slot_rect(i),info=savegame_peek(i+1),on=i==menu_index,hv=uk_in(r.x,r.y,r.w,r.h);
        uk_shadow(r.x,r.y+16,r.w,r.h,16,26,c_black,.5);
        if(on)uk_frame(r.x-6,r.y-6,r.w+12,r.h+12,22,6,UK_AC,.12);
        uk_panel(r.x,r.y,r.w,r.h,16,on ? uk_hex($161A23) : uk_hex($0F1219),on ? .97 : .9,on ? 2 : 1,on ? UK_AC : c_white,on ? 1 : (hv ? .2 : .09));
        uk_text(r.x+30,r.y+32,"SPIELSTAND "+string(i+1),UKF_LABEL,16,on ? UK_AC : UK_MU,1,0,.14);
        if(info.exists){
            uk_text(r.x+30,r.y+66,"KONTOSTUFE "+string(info.level),UKF_HEAD,44,UK_TX,1,0,.03);
            var rows=[["Laeufe",string(info.runs)],["Spielzeit",savegame_time_text(info.seconds)],["Level geschafft",string(info.cleared)+" / "+string(level_count())],["Zuletzt",info.last=="" ? "-" : info.last]];
            for(var k=0;k<4;k++){var ry=r.y+140+k*46;uk_rect(r.x+30,ry,r.w-60,1,0,c_white,.07);
                uk_text(r.x+30,ry+15,rows[k][0],UKF_BODY,18,UK_MU,1);uk_text(r.x+r.w-30,ry+15,uk_fit(rows[k][1],r.w-210,UKF_BOLD,18),UKF_BOLD,18,UK_TX,1,2);}
            var d=title_slot_delete_rect(i),ask=T.confirm==i;
            if(ask){uk_rect(d.x,d.y,d.w,d.h,10,UK_HP,1);uk_textm(d.x+d.w*.5,d.y+d.h*.5,"WIRKLICH?",UKF_HEAD,18,c_white,1,1,.12);
                uk_text(r.x+30,r.y+r.h-104,"Nochmal druecken loescht ihn.",UKF_BODY,17,UK_HP,1);}
            else uk_button(d.x,d.y,d.w,d.h,"LOESCHEN",uk_in(d.x,d.y,d.w,d.h) ? 1 : 0,18);
        } else {
            uk_textm(r.x+r.w*.5,r.y+200,"LEER",UKF_HEAD,48,UK_TX,.45,1,.08);
            uk_textm(r.x+r.w*.5,r.y+252,"Neues Spiel beginnen",UKF_BODY,20,UK_TX2,1,1);
        }
        var b=title_slot_load_rect(i,info.exists);uk_button(b.x,b.y,b.w,b.h,info.exists ? "LADEN" : "NEU",on ? 2 : (uk_in(b.x,b.y,b.w,b.h) ? 1 : 0),20);
    }
    title_hints(pad_in_use() ? [[["<",">"],"Waehlen"],[["A"],"Laden"],[["X"],"Loeschen"]] : [[["<",">"],"Waehlen"],[["Enter"],"Laden"],[["Entf"],"Loeschen"]]);
}

// ---- loading at the start
function title_splash_draw() {
    var T=title_state(),pages=texture_warmup_pages(),n=max(1,array_length(pages)),k=clamp(global.texture_warmup_index/n,0,1),a=clamp(T.splash/.5,0,1);
    uk_rect(0,0,UK_W,UK_H,0,uk_hex($07090D),1);
    uk_rect(924,374,72,7,3.5,UK_AC,a);
    uk_text(960,404,"FIRSTGAME",UKF_HEAD,132,UK_TX,a,1,.015);
    uk_rect(750,640,420,6,3,c_white,.12*a);if(k>0)uk_rect(750,640,max(6,420*k),6,3,UK_AC,a);
    uk_textm(960,682,k<1 ? "Lade ..." : pad_hint("Weiter mit einer Taste","Weiter mit A"),UKF_BODY,20,UK_TX2,a,1);
}

// ---- class
function title_class_rows() {var R=[];for(var i=0;i<4;i++)array_push(R,{x:120,y:330+i*112,w:820,h:100});return R;}
function title_class_text(_i) {static d=["Ausgeglichen, hohes Leben, Morgenstern","Sternenstab, maechtige Viererkombo","Waldbogen, schnelle Salven und Pfeilhagel","Nodachi: Schnitt, Stich und Faecher mit weiter Reichweite"];return d[clamp(_i,0,3)];}
/// Line of the look on the card of the class (a click or left and right switch it).
function title_look_rect() {return {x:1110,y:806,w:560,h:56};}
function title_classes_draw() {
    var L=menu_labels("characters"),R=title_class_rows(),sel=clamp(menu_index,0,3);
    title_head("KLASSE WAEHLEN","Neues Spiel - zuerst die Klasse, danach das Level.");
    for(var i=0;i<4;i++){var r=R[i],on=i==sel,hv=uk_in(r.x,r.y,r.w,r.h);
        if(on){uk_panel(r.x,r.y,r.w,r.h,14,c_white,.07,1,c_white,.12);uk_rect(r.x,r.y+14,6,r.h-28,3,UK_AC,1);}
        else if(hv)uk_rect(r.x,r.y,r.w,r.h,14,c_white,.04);
        uk_text_sh(r.x+36,r.y+20,string_upper(L[i]),UKF_HEAD,40,UK_TX,on ? 1 : .7,0,.03);
        uk_text_sh(r.x+38,r.y+68,title_class_text(i),UKF_BODY,19,on ? uk_hex($D7DCE5) : UK_MU,1);}
    // the card of the chosen class: the figure, its look
    var cls=title_classes()[sel],cx=1390,x0=1080,y0=300,w=620,h=590;
    uk_card(x0,y0,w,h,16,.82);
    uk_grad(x0+1,y0+1,w-2,300,15,UK_AC,.10,UK_AC,0);
    uk_text(x0+30,y0+32,string_upper(L[sel]),UKF_LABEL,16,UK_AC,1,0,.14);
    var pt=player_portrait(cls);
    if(sprite_exists(pt.spr)){gpu_set_texfilter(pt.smooth);draw_sprite_ext(pt.spr,0,cx,y0+430,6*pt.k,6*pt.k,0,c_white,1);gpu_set_texfilter(true);}
    var lr=title_look_rect(),lh=uk_in(lr.x,lr.y,lr.w,lr.h);
    uk_panel(lr.x,lr.y,lr.w,lr.h,10,c_white,lh ? .12 : .06,1,c_white,lh ? .3 : .14);
    uk_arrow(lr.x+26,lr.y+lr.h*.5,2,14,UK_TX,lh ? 1 : .7,2);uk_arrow(lr.x+lr.w-26,lr.y+lr.h*.5,0,14,UK_TX,lh ? 1 : .7,2);
    uk_textm(lr.x+lr.w*.5,lr.y+lr.h*.5,"OPTIK: "+string_upper(player_look_label(cls,player_look_alt(cls))),UKF_LABEL,20,UK_TX,1,1,.1);
    title_hints([[["^","v"],"Klasse"],[["<",">"],"Optik"],[[pad_in_use() ? "A" : "Enter"],"Weiter"]]);
    var b=title_back_hint();uk_hints(UK_W-132-uk_hints_w(b),UK_H-76,b);
}

// ---- level
function title_level_rect(_i) {var cw=380,gap=36,x0=960-(3*cw+2*gap)*.5;return {x:x0+(_i div 3)*(cw+gap),y:330+(_i mod 3)*126,w:cw,h:112};}
function title_levels_draw() {
    var n=level_count(),cleared=savegame_state().cleared;
    title_head("LEVEL WAEHLEN","Drei Akte mit je drei Leveln. Der Endboss eines Levels oeffnet das naechste.");
    for(var a=0;a<3;a++){var r0=title_level_rect(a*3);uk_text_sh(r0.x+2,r0.y-34,"AKT "+string(a+1),UKF_LABEL,16,UK_MU,1,0,.16);}
    for(var i=0;i<n;i++){
        var r=title_level_rect(i),d=level_def(i),open=campaign_unlocked(i),done=i<cleared,on=i==menu_index,hv=uk_in(r.x,r.y,r.w,r.h),fa=open ? 1 : .45;
        if(on)uk_frame(r.x-6,r.y-6,r.w+12,r.h+12,20,6,UK_AC,.12);
        uk_panel(r.x,r.y,r.w,r.h,14,on ? uk_hex($161A23) : uk_hex($0F1219),on ? .97 : .88,on ? 2 : 1,on ? UK_AC : c_white,on ? 1 : (hv ? .2 : .09));
        uk_text(r.x+24,r.y+22,"LEVEL "+string(d.stage),UKF_HEAD,30,UK_TX,fa,0,.03);
        var st=done ? "GESCHAFFT" : (open ? (i<=cleared ? "FREI" : "TEST") : "GESPERRT"),sc=done ? UK_UP : (open ? UK_AC : UK_MU),sw=uk_chip_w(st);
        uk_chip(r.x+r.w-22-sw,r.y+18,st,sc,sc,.16);
        uk_text(r.x+24,r.y+62,d.world_name,UKF_BODY,19,UK_TX2,fa);
        uk_text(r.x+24,r.y+88,"Gegner x"+uk_num(d.hp_mult,2)+" Leben, x"+uk_num(d.damage_mult,2)+" Schaden",UKF_BODY,15,UK_MU,fa);
        var w=d.elements;for(var e=0;e<array_length(w);e++){var ei=element_index(w[e][0]);if(ei>=0)uk_glyph(ei,r.x+r.w-30-e*26,r.y+92,18,uk_elem_col(ei),fa);}
    }
    // details of the chosen level
    var d=level_def(clamp(menu_index,0,n-1)),r0=title_level_rect(0),px=r0.x,py=r0.y+3*126+20,pw=3*380+72,ph=UK_H-96-py,spr=asset_get_index(d.preview),tx=px+30;
    uk_card(px,py,pw,ph,16,.82);
    if(sprite_exists(spr)){var ih=ph-36,sc=ih/sprite_get_height(spr),iw=sprite_get_width(spr)*sc;
        uk_mask_begin(px+18,py+18,iw,ih,10);draw_sprite_ext(spr,0,px+18+sprite_get_xoffset(spr)*sc,py+18+sprite_get_yoffset(spr)*sc,sc,sc,0,c_white,1);uk_mask_end();tx=px+18+iw+28;}
    uk_text(tx,py+28,string_upper(d.label),UKF_LABEL,16,UK_AC,1,0,.14);
    uk_text(tx,py+56,string_upper(d.world_name),UKF_HEAD,36,UK_TX,1,0,.03);
    uk_para(tx,py+108,campaign_unlocked(d.index) ? d.desc+" 30 Minuten, drei Hauptbosse; der Endboss oeffnet das naechste Level." : "Gesperrt: Erst den Endboss von "+level_def(d.index-1).label+" besiegen.",UKF_BODY,19,27,px+pw-tx-30,uk_hex($D0D6DF),1);
    title_hints([[["^","v","<",">"],"Waehlen"],[[pad_in_use() ? "A" : "Enter"],"Starten"]]);
    var b=title_back_hint();uk_hints(UK_W-132-uk_hints_w(b),UK_H-76,b);
}

// ---- lists: settings, a new game over a saved run
function title_list_rows(_n,_y=320,_h=64,_gap=8) {var R=[];for(var i=0;i<_n;i++)array_push(R,{x:150,y:_y+i*(_h+_gap),w:900,h:_h});return R;}
function title_setting_label(_i) {static l=["Vollbild","Gesamtlautstaerke","Musik","Effekte","Ton im Hintergrund","Effektqualitaet","Lichtblitze","Zurueck zum Titel"];return l[clamp(_i,0,7)];}
function title_setting_value(_i) {
    switch(_i){
        case 0:return render_display_label();
        case 1:case 2:case 3:return string_delete(fg_audio_volume_label(_i),1,2);
        case 4:return global.audio_background ? "Ein" : "Aus";
        case 5:return string_delete(vfx_quality_label(),1,2);
        case 6:return string_delete(light_flash_label(),1,2);
    }
    return "";
}
function title_list_draw(_labels,_values) {
    var n=array_length(_labels),R=title_list_rows(n);
    for(var i=0;i<n;i++){var r=R[i],on=i==menu_index,hv=uk_in(r.x,r.y,r.w,r.h),v=_values[i];
        if(on){uk_panel(r.x,r.y,r.w,r.h,12,c_white,.08,1,c_white,.14);uk_rect(r.x,r.y+12,6,r.h-24,3,UK_AC,1);}
        else uk_panel(r.x,r.y,r.w,r.h,12,uk_hex($0F1219),hv ? .9 : .78,1,c_white,hv ? .16 : .07);
        uk_textm(r.x+32,r.y+r.h*.5,string_upper(_labels[i]),UKF_LABEL,24,UK_TX,on ? 1 : .8,0,.06);
        if(v!=""){var vw=uk_text_w(string_upper(v),UKF_LABEL,22,.06);uk_textm(r.x+r.w-30,r.y+r.h*.5,string_upper(v),UKF_LABEL,22,on ? UK_AC : UK_TX2,1,2,.06);
            if(on){uk_arrow(r.x+r.w-30-vw-22,r.y+r.h*.5,2,11,UK_AC,.8,1.6);}}
    }
}
function title_settings_draw() {
    var L=[],V=[];for(var i=0;i<8;i++){array_push(L,title_setting_label(i));array_push(V,title_setting_value(i));}
    title_head("EINSTELLUNGEN","Gilt fuer alle Spielstaende.");
    title_list_draw(L,V);
    title_hints([[["^","v"],"Waehlen"],[[pad_in_use() ? "A" : "Enter"],"Aendern"]]);
    var b=title_back_hint();uk_hints(UK_W-132-uk_hints_w(b),UK_H-76,b);
}
function title_new_confirm_draw() {
    title_head("NEUES SPIEL","Ein neues Spiel ersetzt den gespeicherten Lauf:");
    uk_text_sh(150,272,run_resume_info(run_resume_read()),UKF_BOLD,22,UK_AC,1);
    title_list_draw(menu_labels("new_confirm"),["",""]);
    title_hints([[["^","v"],"Waehlen"],[[pad_in_use() ? "A" : "Enter"],"Bestaetigen"]]);
}

// ---- music, fonts and their licences
function title_credits_back_rect() {return {x:960-170,y:UK_H-150,w:340,h:52};}
function title_credits_draw() {
    var C=music_credits(),x0=150,y0=300,w=1620,h=UK_H-150-36-y0,cw=(w-90)*.5;
    title_head("MUSIK UND LIZENZEN");
    uk_card(x0,y0,w,h,16,.82);
    uk_text(x0+30,y0+32,"MUSIK - KEVIN MACLEOD (INCOMPETECH.COM)",UKF_LABEL,16,UK_AC,1,0,.14);
    for(var i=0;i<array_length(C);i++){var yy=y0+66+i*40;uk_rect(x0+30,yy,cw,1,0,c_white,.07);
        uk_text(x0+30,yy+13,C[i][0],UKF_BODY,18,UK_MU,1);uk_text(x0+30+cw*.42,yy+13,"\""+C[i][1]+"\"",UKF_BOLD,18,UK_TX,1);}
    uk_para(x0+30,y0+66+array_length(C)*40+16,music_credit_line(),UKF_BODY,16,22,cw,UK_MU,1);
    var fx=x0+60+cw,F=[["Barlow, Barlow Condensed","Jeremy Tribby"],["Cinzel","Natanael Gama"],["Alegreya Sans","Huerta Tipografica"]];
    uk_text(fx,y0+32,"SCHRIFTEN - SIL OPEN FONT LICENSE 1.1",UKF_LABEL,16,UK_AC,1,0,.14);
    for(var i=0;i<array_length(F);i++){var yy=y0+66+i*40;uk_rect(fx,yy,cw,1,0,c_white,.07);
        uk_text(fx,yy+13,F[i][0],UKF_BOLD,18,UK_TX,1);uk_text(fx+cw,yy+13,F[i][1],UKF_BODY,18,UK_MU,1,2);}
    uk_para(fx,y0+66+3*40+16,"Die Schriften liegen mit ihren Lizenztexten unter datafiles/fonts und duerfen frei genutzt und weitergegeben werden.",UKF_BODY,16,22,cw,UK_MU,1);
    var r=title_credits_back_rect();uk_button(r.x,r.y,r.w,r.h,"ZURUECK",2,20);
}

// ---- a short message at the bottom
function title_note_draw() {
    var T=title_state();if(T.note_time<=0 || T.note=="")return;
    var a=min(1,T.note_time),w=uk_text_w(T.note,UKF_BODY,20)+56;
    uk_shadow(960-w*.5,UK_H-150+6,w,46,23,14,c_black,.5*a);uk_panel(960-w*.5,UK_H-150,w,46,23,uk_hex($0F1219),.94*a,1,UK_AC,.5*a);
    uk_textm(960,UK_H-127,T.note,UKF_BODY,20,UK_TX,a,1);
}
function title_draw() {
    if(menu_mode=="boss_test"){boss_test_menu_draw();return;}
    if(menu_mode=="review"){review_center_draw();return;}
    if(menu_mode=="talents"){title_talents_draw();uk_begin();title_note_draw();uk_end();return;}
    if(menu_mode=="talent_editor"){tte_draw();return;}
    uk_begin();
    switch(menu_mode){
        case "splash":title_splash_draw();break;
        case "main":title_scene_draw();title_main_draw();break;
        case "slots":title_scene_draw(.45);title_slots_draw();break;
        case "characters":title_scene_draw(.35);title_classes_draw();break;
        case "levels":title_scene_draw(.5);title_levels_draw();break;
        case "settings":title_scene_draw(.35);title_settings_draw();break;
        case "new_confirm":title_scene_draw(.35);title_new_confirm_draw();break;
        case "credits":title_scene_draw(.5);title_credits_draw();break;
        default:title_scene_draw();
    }
    title_note_draw();
    uk_end();
}
