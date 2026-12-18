/// Title menu in the style of the game menus (user 30.11.2026; building blocks of scripts/menu_v3):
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
    var ui=menu_geometry(count,menu_mode=="characters" || menu_mode=="levels"),mx=ui_mx(),my=ui_my(),hover=-1;
    for(var i=0;i<count;i++)if(point_in_rectangle(mx,my,ui.x,ui.y+i*62,ui.x+ui.w,ui.y+i*62+ui.h))hover=i;
    if(hover>=0 && (ui_pointer_moved() || mouse_check_button_pressed(mb_left)))menu_index=hover; // a resting pointer does not undo the arrow keys / d-pad
    fg_audio_hover(previous_menu_index,menu_index);
    // character card: left/right or a click on the line of the look switches the look of the marked class (scripts/player_looks)
    if(menu_mode=="characters") {
        var lr=title_look_rect(ui),side=keyboard_check_pressed(vk_left) || keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("A")) || keyboard_check_pressed(ord("D")) || pad_pressed("left") || pad_pressed("right");
        if(side || (mouse_check_button_pressed(mb_left) && point_in_rectangle(mx,my,lr[0],lr[1],lr[2],lr[3]))) {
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
    var ready=texture_warmup_done() && T.splash>=TITLE_SPLASH_MIN;
    if(ready && (T.splash>=TITLE_SPLASH_MIN+1.4 || keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_left) || pad_pressed("confirm") || pad_pressed("pause"))) {
        T.booted=true;menu_mode="slots";menu_index=0;
        for(var i=1;i<=SAVE_SLOTS;i++)if(savegame_peek(i).exists){menu_index=i-1;break;} // start on the first used slot
    }
}
function title_slot_rect(_i) {
    var w=display_get_gui_width(),h=display_get_gui_height(),cw=min(340,(w-140)/3),gap=24,x0=(w-(cw*3+gap*2))/2;
    return {x:x0+_i*(cw+gap),y:h*.30,w:cw,h:300};
}
function title_slot_delete_rect(_i) {var r=title_slot_rect(_i);return {x:r.x+r.w-132,y:r.y+r.h-44,w:116,h:28};}
function title_slots_step() {
    var T=title_state(),mx=ui_mx(),my=ui_my(),click=mouse_check_button_pressed(mb_left) || pad_pressed("click"),hover=-1,previous=menu_index;
    if(keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A")) || pad_pressed("left")){menu_index=(menu_index+SAVE_SLOTS-1) mod SAVE_SLOTS;T.confirm=-1;}
    if(keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")) || pad_pressed("right")){menu_index=(menu_index+1) mod SAVE_SLOTS;T.confirm=-1;}
    for(var i=0;i<SAVE_SLOTS;i++){var r=title_slot_rect(i);if(point_in_rectangle(mx,my,r.x,r.y,r.x+r.w,r.y+r.h))hover=i;}
    if(hover>=0 && (ui_pointer_moved() || click))menu_index=hover;
    fg_audio_hover(previous,menu_index);
    // delete: first press asks, the second one on the same slot deletes
    var del=keyboard_check_pressed(vk_delete) || pad_pressed("rclick");
    if(click && hover>=0){var d=title_slot_delete_rect(hover);if(point_in_rectangle(mx,my,d.x,d.y,d.x+d.w,d.y+d.h)){del=true;click=false;}}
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
/// Level choice: three acts side by side, three levels each. A level opens with the end boss of the level before.
function title_level_rect(_i) {
    var gw=display_get_gui_width(),cw=300,gap=24,x0=(gw-(cw*3+gap*2))/2;
    return {x:x0+(_i div 3)*(cw+gap),y:214+(_i mod 3)*96,w:cw,h:82};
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
    for(var i=0;i<n;i++){var r=title_level_rect(i);if(point_in_rectangle(mx,my,r.x,r.y,r.x+r.w,r.y+r.h))hover=i;}
    if(hover>=0 && (ui_pointer_moved() || click))menu_index=hover;
    fg_audio_hover(previous,menu_index);
    if(keyboard_check_pressed(vk_escape) || pad_pressed("back")){fg_sfx("ui_back");menu_mode="characters";menu_index=title_class_index();return;}
    if(keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm") || (click && hover>=0))menu_activate(menu_index);
}
function title_levels_draw() {
    var gw=display_get_gui_width(),gh=display_get_gui_height(),n=level_count(),cleared=savegame_state().cleared;
    title_heading("LEVEL",gh*.11);
    for(var a=0;a<3;a++){var r0=title_level_rect(a*3);mv3_ribbon(r0.x,r0.y-36,r0.w,"Akt "+string(a+1),26);}
    for(var i=0;i<n;i++) {
        var r=title_level_rect(i),d=level_def(i),open=campaign_unlocked(i),done=i<cleared,on=i==menu_index;
        mv3_button(r.x,r.y,r.w,r.h,"",!open ? 3 : (on ? 2 : (mv3_hover(r.x,r.y,r.w,r.h) ? 1 : 0)),1);
        var ink=on && open ? c_white : (open ? mv3_col("ink") : mv3_col("ink_soft"));
        mv3_text(r.x+16,r.y+10,"Level "+string(d.stage),ink,1.15);
        mv3_text(r.x+r.w-14,r.y+10,done ? "Geschafft" : (open ? (i<=cleared ? "Frei" : "Test") : "Gesperrt"),done ? (on ? mv3_col("gold_light") : mv3_col("green")) : ink,.85,fa_right);
        mv3_text(r.x+16,r.y+38,d.world_name,ink,.85);
        mv3_text(r.x+16,r.y+58,"Gegner x"+string_format(d.hp_mult,0,2)+" Leben   x"+string_format(d.damage_mult,0,2)+" Schaden",on && open ? mv3_col("gold_light") : mv3_col("ink_soft"),.75);
        var w=d.elements;for(var e=0;e<array_length(w);e++){var ei=element_index(w[e][0]);if(ei>=0)mv3_crystal(r.x+r.w-22-e*20,r.y+66,7,element_color(ei,1));}
    }
    // details of the chosen level
    var d=level_def(clamp(menu_index,0,n-1)),px=(gw-948)/2,py=214+3*96+14,pw=948,ph=gh-py-34,spr=asset_get_index(d.preview);
    mv3_card(px,py,pw,ph);
    var tx=px+20;
    if(sprite_exists(spr)){var sc=min(180/sprite_get_width(spr),(ph-24)/sprite_get_height(spr));draw_sprite_ext(spr,0,px+14+sprite_get_xoffset(spr)*sc,py+12+sprite_get_yoffset(spr)*sc,sc,sc,0,c_white,1);tx=px+14+sprite_get_width(spr)*sc+18;}
    mv3_text(tx,py+12,d.label+": "+d.world_name,mv3_col("ink"),1.1);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));
    ui_text_ext(tx,py+38,campaign_unlocked(d.index) ? d.desc+" 30 Minuten, drei Hauptbosse; der Endboss oeffnet das naechste Level." : "Gesperrt: Erst den Endboss von "+level_def(d.index-1).label+" besiegen.",18,(px+pw-tx-20)/.85,.85);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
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
function title_backdrop() {
    var gw=display_get_gui_width(),gh=display_get_gui_height();
    draw_set_font(-1);draw_set_alpha(1);
    mv3_rect(0,0,gw,gh,make_color_rgb(8,12,26));
    mv3_frame(6,6,gw-12,gh-12);
}
function title_heading(_text,_y) {
    var gw=display_get_gui_width();
    mv3_text(gw/2+2,_y+2,_text,make_color_rgb(8,12,26),2.6,fa_center);
    mv3_text(gw/2,_y,_text,mv3_col("gold_light"),2.6,fa_center);
    mv3_diamond(gw/2-ui_text_w(_text,1.3)-26,_y+22,6,mv3_col("gold"));mv3_diamond(gw/2+ui_text_w(_text,1.3)+26,_y+22,6,mv3_col("gold"));
}
function title_draw() {
    if(menu_mode=="boss_test"){boss_test_menu_draw();return;}
    if(menu_mode=="review"){review_center_draw();return;}
    var gw=display_get_gui_width(),gh=display_get_gui_height(),T=title_state();
    if(menu_mode=="splash"){title_splash_draw();return;}
    if(menu_mode=="talents"){title_talents_draw();title_note_draw();return;}
    if(menu_mode=="talent_editor"){tte_draw();return;}
    title_backdrop();
    if(menu_mode=="slots"){title_slots_draw();title_note_draw();return;}
    if(menu_mode=="levels"){title_levels_draw();title_note_draw();return;}
    if(menu_mode=="credits"){title_credits_draw();title_note_draw();return;}
    var labels=menu_labels(menu_mode),count=array_length(labels),wide=menu_mode=="characters" || menu_mode=="levels";
    var ui=menu_geometry(count,wide),mx=ui_mx(),my=ui_my();
    // long lists start high: the heading keeps about 20 px above the first button
    title_heading(menu_mode=="characters" ? "CHARAKTER" : (menu_mode=="levels" ? "LEVEL" : (menu_mode=="settings" ? "EINSTELLUNGEN" : (menu_mode=="new_confirm" ? "NEUES SPIEL" : "FIRSTGAME"))),min(gh*.11,ui.y-66));
    if(menu_mode=="new_confirm") { // what would be lost
        var S=run_resume_read();
        mv3_text(gw/2,ui.y-104,"Ein neues Spiel ersetzt den gespeicherten Lauf:",mv3_col("ivory"),1,fa_center);
        mv3_text(gw/2,ui.y-74,run_resume_info(S),mv3_col("gold_light"),1,fa_center);
    }
    for(var i=0;i<count;i++) {
        var by=ui.y+i*62,hovered=point_in_rectangle(mx,my,ui.x,by,ui.x+ui.w,by+ui.h),text_label=labels[i];
        if(menu_mode=="settings" && i>=1 && i<=3)text_label+=fg_audio_volume_label(i);
        if(menu_mode=="settings" && i==4)text_label+=global.audio_background ? ": Ein" : ": Aus";
        if(menu_mode=="settings" && i==5)text_label+=vfx_quality_label();
        if(menu_mode=="settings" && i==6)text_label+=light_flash_label();
        mv3_button(ui.x,by,ui.w,ui.h,text_label,i==menu_index ? 2 : (hovered ? 1 : 0),1);
    }
    if(menu_mode=="main")title_account_draw(ui);
    else if(menu_mode=="characters") {
        var descriptions=["Ausgeglichen - hohes Leben - Schwert","Sternenstab - maechtige Viererkombo","Waldbogen - schnelle Salven und Pfeilhagel","Nodachi - Schnitt, Stich und Faecher mit weiter Reichweite"];
        var cx=round(gw*.74),cw=min(360,gw*.36),cy=ui.y,cls=title_classes()[clamp(menu_index,0,3)];
        mv3_card(cx-cw/2,cy,cw,340);
        // the chosen look: a pixel figure at a whole-number scale (every figure pixel stays a square), a painted one smooth
        var pt=player_portrait(cls);
        if(sprite_exists(pt.spr)){gpu_set_texfilter(pt.smooth);draw_sprite_ext(pt.spr,0,cx,cy+200,2*pt.k,2*pt.k,0,c_white,1);gpu_set_texfilter(false);}
        mv3_ribbon(cx-cw/2+16,cy+14,cw-32,labels[clamp(menu_index,0,count-1)],26);
        draw_set_halign(fa_center);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));
        ui_text_ext(cx,cy+226,descriptions[clamp(menu_index,0,3)],20,(cw-40)/.95,.95);
        var lr=title_look_rect(ui),lh=point_in_rectangle(mx,my,lr[0],lr[1],lr[2],lr[3]);
        mv3_text(cx,lr[1]+4,"<  Optik: "+player_look_label(cls,player_look_alt(cls))+"  >",mv3_col(lh ? "gold" : "ink_soft"),.95,fa_center);
        draw_set_halign(fa_left);
    }
    title_note_draw();
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
/// Line of the look on the character card (title_draw): click area [x0, y0, x1, y1] in GUI pixels.
function title_look_rect(_ui) {
    var gw=display_get_gui_width(),cx=round(gw*.74),cw=min(360,gw*.36);
    return [cx-cw/2+16,_ui.y+298,cx+cw/2-16,_ui.y+330];
}
/// The account next to the main list: save game, level, experience bar, free talent points, elemental stock.
function title_account_draw(_ui) {
    var gw=display_get_gui_width(),s=savegame_state(),p=savegame_progress(s.xp),x0=_ui.x+_ui.w+36,w=min(330,gw-x0-40);
    if(w<220)return;
    var y0=_ui.y,R=run_resume_read();
    mv3_card(x0,y0,w,is_struct(R) ? 290 : 236);
    mv3_ribbon(x0+14,y0+14,w-28,"Spielstand "+string(s.slot),26);
    mv3_text(x0+22,y0+52,"Kontostufe "+string(p.level),mv3_col("ink"),1.25);
    mv3_rect(x0+22,y0+84,w-44,10,make_color_rgb(200,192,170));mv3_rect(x0+22,y0+84,(w-44)*clamp(p.into/max(1,p.need),0,1),10,mv3_col("blue"));mv3_line_rect(x0+22,y0+84,w-44,10,mv3_col("gold"));
    mv3_text(x0+22,y0+100,mv3_number(p.into)+" / "+mv3_number(p.need)+" Erfahrung",mv3_col("ink_soft"),.85);
    mv3_text(x0+22,y0+126,"Talentpunkte gesamt: "+string(savegame_points_total()),mv3_col("ink"),1);
    mv3_text(x0+22,y0+150,"Laeufe: "+string(s.runs)+"   Spielzeit: "+savegame_time_text(s.seconds),mv3_col("ink_soft"),.9);
    // the element account (K57, as before K54): every element with particles on it
    var e=element_state(),ex=x0+30,n=0;
    for(var i=0;i<ELEMENT_COUNT;i++) {
        if(e.total[i]<=0)continue;
        mv3_crystal(ex,y0+196,9,element_color(i,1));mv3_text(ex+13,y0+189,mv3_number(e.total[i]),mv3_col("ink"),.85);
        ex+=24+ui_text_w(mv3_number(e.total[i]),.85)+14;n++;if(ex>x0+w-60)break;
    }
    if(n==0)mv3_text(x0+22,y0+189,"Noch keine Elemente gesammelt",mv3_col("ink_soft"),.85);
    if(is_struct(R)){mv3_text(x0+22,y0+226,"Gespeicherter Lauf:",mv3_col("ink"),.9);draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));ui_text_ext(x0+22,y0+246,run_resume_info(R),18,(w-44)/.8,.8);} // K74
}
// ---------------------------------------------------------------- music and licences (K74)
function title_credits_back_rect() {var gw=display_get_gui_width(),gh=display_get_gui_height(),w=min(420,gw*.6);return {x:(gw-w)/2,y:gh-118,w:w,h:52};}
function title_credits_step() {
    var r=title_credits_back_rect(),hover=point_in_rectangle(ui_mx(),ui_my(),r.x,r.y,r.x+r.w,r.y+r.h);
    if(keyboard_check_pressed(vk_escape) || pad_pressed("back") || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm") || (mouse_check_button_pressed(mb_left) && hover)){fg_sfx("ui_back");menu_mode="main";menu_index=title_main_index("Musik");}
}
function title_credits_draw() {
    var gw=display_get_gui_width(),gh=display_get_gui_height(),C=music_credits(),w=min(760,gw-80),x0=(gw-w)/2,y0=gh*.11+70,rows=array_length(C),h=min(gh-y0-150,96+rows*34+90);
    title_heading("MUSIK UND LIZENZEN",gh*.11);
    mv3_card(x0,y0,w,h);
    mv3_ribbon(x0+16,y0+14,w-32,"Musik: Kevin MacLeod (incompetech.com)",26);
    for(var i=0;i<rows;i++) {
        var yy=y0+62+i*34;
        mv3_text(x0+30,yy,C[i][0],mv3_col("ink_soft"),.95);
        mv3_text(x0+w*.42,yy,"\""+C[i][1]+"\"",mv3_col("ink"),1);
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));
    ui_text_ext(x0+30,y0+62+rows*34+12,music_credit_line(),20,(w-60)/.8,.8);
    var r=title_credits_back_rect(); // the only entry, so always the chosen one (blue like the chosen entry of every menu)
    mv3_button(r.x,r.y,r.w,r.h,"Zurueck",2,1);
}
function title_splash_draw() {
    var gw=display_get_gui_width(),gh=display_get_gui_height(),T=title_state(),pages=texture_warmup_pages(),n=max(1,array_length(pages));
    var k=clamp(global.texture_warmup_index/n,0,1),a=clamp(T.splash/.5,0,1);
    draw_set_font(-1);mv3_rect(0,0,gw,gh,make_color_rgb(6,9,20));
    draw_set_alpha(a);
    mv3_text(gw/2+3,gh*.36+3,"FIRSTGAME",make_color_rgb(18,26,58),4.2,fa_center);
    mv3_text(gw/2,gh*.36,"FIRSTGAME",mv3_col("gold_light"),4.2,fa_center);
    mv3_diamond(gw/2,gh*.36+78,6,mv3_col("gold"));draw_set_color(mv3_col("gold"));draw_line(gw/2-150,gh*.36+78,gw/2-16,gh*.36+78);draw_line(gw/2+16,gh*.36+78,gw/2+150,gh*.36+78);
    var bw=320,bx=gw/2-bw/2,by=gh*.62;
    mv3_rect(bx,by,bw,8,make_color_rgb(22,36,82));mv3_rect(bx,by,bw*k,8,mv3_col("gold"));mv3_line_rect(bx,by,bw,8,mv3_col("gold_light"));
    mv3_text(gw/2,by+18,k<1 ? "Lade ..." : pad_hint("Weiter mit einer Taste","Weiter mit A"),mv3_col("ivory"),.9,fa_center);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
function title_slots_draw() {
    var gw=display_get_gui_width(),gh=display_get_gui_height(),T=title_state();
    title_heading("FIRSTGAME",gh*.11);
    mv3_text(gw/2,gh*.11+62,"Spielstand waehlen - gespeichert wird automatisch",mv3_col("ivory"),1,fa_center);
    for(var i=0;i<SAVE_SLOTS;i++) {
        var r=title_slot_rect(i),info=savegame_peek(i+1),on=i==menu_index;
        mv3_card(r.x,r.y,r.w,r.h);
        if(on){mv3_line_rect(r.x-3,r.y-3,r.w+6,r.h+6,mv3_col("gold_light"));mv3_line_rect(r.x-4,r.y-4,r.w+8,r.h+8,mv3_col("gold"));}
        mv3_ribbon(r.x+14,r.y+14,r.w-28,"Spielstand "+string(i+1),26);
        if(info.exists) {
            mv3_text(r.x+24,r.y+62,"Kontostufe "+string(info.level),mv3_col("ink"),1.3);
            mv3_text(r.x+24,r.y+100,"Laeufe: "+string(info.runs),mv3_col("ink"),1);
            mv3_text(r.x+24,r.y+126,"Spielzeit: "+savegame_time_text(info.seconds),mv3_col("ink"),1);
            if(info.last!="")mv3_text(r.x+24,r.y+156,"Zuletzt: "+info.last,mv3_col("ink_soft"),.8);
            var d=title_slot_delete_rect(i),ask=T.confirm==i;
            mv3_button(d.x,d.y,d.w,d.h,ask ? "Wirklich?" : "Loeschen",ask ? 2 : (mv3_hover(d.x,d.y,d.w,d.h) ? 1 : 0),.8);
            if(ask)mv3_text(r.x+24,r.y+r.h-76,"Nochmal druecken loescht den Spielstand.",mv3_col("red"),.8);
        } else {
            mv3_text(r.x+r.w/2,r.y+110,"Leer",mv3_col("ink_soft"),1.4,fa_center);
            mv3_text(r.x+r.w/2,r.y+150,"Neues Spiel beginnen",mv3_col("ink"),1,fa_center);
        }
        mv3_button(r.x+16,r.y+r.h-44,r.w-164,28,info.exists ? "Laden" : "Neu",on ? 2 : 0,.85);
    }
    mv3_text(gw/2,gh*.30+326,pad_hint("Links / Rechts waehlt, Enter oder Klick startet, Entf loescht","Steuerkreuz waehlt, A startet, X loescht"),mv3_col("ivory"),.85,fa_center);
}
function title_talents_draw() {
    var L=mv3_layout(),classes=title_classes(),nc=array_length(classes),names=menu_labels("characters"),ci=title_class_index(),s=savegame_state();
    draw_set_font(-1);draw_set_alpha(1);
    mv3_rect(0,0,L.w,L.h,make_color_rgb(8,12,26));
    mv3_frame(L.fx,L.fy,L.fw,L.fh);
    mv3_text(L.fx+L.fw/2,L.fy+12,"TALENTE",mv3_col("ivory"),1.45,fa_center);
    mv3_diamond(L.fx+L.fw/2-76,L.fy+24,5,mv3_col("gold"));mv3_diamond(L.fx+L.fw/2+76,L.fy+24,5,mv3_col("gold"));
    mv3_text(L.fx+26,L.fy+16,"Spielstand "+string(s.slot)+"  |  Kontostufe "+string(savegame_level()),mv3_col("gold_light"),.9);
    for(var i=0;i<=nc;i++) {
        var r=pause_tab_rect(i);
        mv3_button(r.x,r.y,r.w,r.h,i==nc ? "Zurueck" : names[i],i==ci ? 2 : (mv3_hover(r.x,r.y,r.w,r.h) ? 1 : 0),1);
    }
    talent_map_draw(pause_tabs_layout());
    mv3_text(L.fx+26,L.bar_y+9,"Talente verteilst du hier oder im Lauf in der Pause (T). Shift haelt das Fenster eines Knotens fest.",mv3_col("ivory"),.85);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
function title_note_draw() {
    var T=title_state();if(T.note_time<=0 || T.note=="")return;
    var gw=display_get_gui_width(),gh=display_get_gui_height(),w=ui_text_w(T.note)+48;
    draw_set_alpha(min(1,T.note_time));
    mv3_rect(gw/2-w/2,gh-64,w,30,mv3_col("navy_dark"));mv3_line_rect(gw/2-w/2,gh-64,w,30,mv3_col("gold"));
    mv3_text(gw/2,gh-57,T.note,mv3_col("ivory"),1,fa_center);
    draw_set_alpha(1);
}
