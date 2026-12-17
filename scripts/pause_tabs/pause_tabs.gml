/// Pause menu with tabs (user order 28.11.2026; style and tab order of Codex since 29.11.2026, scripts/menu_v3).
/// Escape opens ONE menu: the tabs along the top (Status, Ausruestung, Zauber, Talente, Optionen), the actions in the
/// bar along the bottom (in review scenarios in the column on the left, with the verdict buttons). T opens the talent
/// tab directly; Tab opens the world map during the run (scripts/world_map), not in the menu.
#macro PAUSE_TAB_STATUS 0
#macro PAUSE_TAB_EQUIPMENT 1
#macro PAUSE_TAB_SPELLS 2
#macro PAUSE_TAB_TALENTS 3
#macro PAUSE_TAB_OPTIONS 4
function pause_tab_names() {static n=["Status","Ausruestung","Zauber","Talente","Optionen"];return n;}
function pause_tab_get() {
    if(!variable_global_exists("pause_tab"))global.pause_tab=0;
    return clamp(global.pause_tab,0,array_length(pause_tab_names())-1);
}
function pause_tab_set(_i) {
    var was=pause_tab_get();global.pause_tab=clamp(_i,0,array_length(pause_tab_names())-1);
    if(was!=global.pause_tab) {
        equipment_drag_cancel();global.talent_mouse_armed=false;global.talent_hover="";global.equipment_hover=-1;
        var S=tv3_state();S.radial="";S.focus="";fg_sfx("ui_click");
    }
}
/// Tab bar and content area (kept as a struct with the former field names for the callers).
function pause_tabs_layout() {
    var L=mv3_layout();
    return {x:L.tab_x,y:L.tab_y,tab_w:L.tab_w,tab_h:L.tab_h,gap:L.tab_gap,ax:L.ax,ay:L.ay,aw:L.aw,ah:L.ah};
}
function pause_tab_rect(_i) {var T=pause_tabs_layout();return {x:T.x+_i*(T.tab_w+T.gap),y:T.y,w:T.tab_w,h:T.tab_h};}
/// Input of the tab bar and of the open tab (called from round_menu_step).
function pause_tabs_step() {
    var T=pause_tabs_layout(),mx=ui_mx(),my=ui_my(),n=array_length(pause_tab_names()),tab=pause_tab_get();
    if(!variable_global_exists("talent_mouse_armed"))global.talent_mouse_armed=false;
    if(!mouse_check_button(mb_left) && !mouse_check_button(mb_right) && !pad_held("click") && !pad_held("rclick"))global.talent_mouse_armed=true;
    if(tv3_state().radial=="") {
        if(keyboard_check_pressed(vk_right) || pad_pressed("right") || pad_pressed("tab_next"))pause_tab_set((tab+1) mod n);
        if(keyboard_check_pressed(vk_left) || pad_pressed("left") || pad_pressed("tab_prev"))pause_tab_set((tab+n-1) mod n);
    }
    for(var i=0;i<n;i++) {
        var r=pause_tab_rect(i);
        if((mouse_check_button_pressed(mb_left) || pad_pressed("click")) && point_in_rectangle(mx,my,r.x,r.y,r.x+r.w,r.y+r.h)){pause_tab_set(i);global.talent_mouse_armed=false;return;}
    }
    var L=mv3_layout();
    switch(pause_tab_get()) {
        case PAUSE_TAB_STATUS:mv3_status_step(L,mx,my);break; // pages of the damage meter (K70)
        case PAUSE_TAB_EQUIPMENT:equipment_menu_step(talent_menu_layout(),mx,my);break;
        case PAUSE_TAB_SPELLS:mv3_spells_step(L,mx,my);break;
        case PAUSE_TAB_TALENTS:talent_map_step(T,mx,my);break;
        case PAUSE_TAB_OPTIONS:mv3_options_step(L,mx,my);break;
    }
}
/// Frame, title, tabs and the open tab.
function pause_tabs_draw() {
    var L=mv3_layout(),names=pause_tab_names(),tab=pause_tab_get();
    draw_set_font(-1);
    mv3_frame(L.fx,L.fy,L.fw,L.fh);
    if(!run_life_banner(L))mv3_text(L.fx+L.fw/2,L.fy+12,"PAUSE",mv3_col("ivory"),1.45,fa_center);
    mv3_diamond(L.fx+L.fw/2-62,L.fy+24,5,mv3_col("gold"));mv3_diamond(L.fx+L.fw/2+62,L.fy+24,5,mv3_col("gold"));
    for(var i=0;i<array_length(names);i++) {
        var r=pause_tab_rect(i);
        mv3_button(r.x,r.y,r.w,r.h,names[i],i==tab ? 2 : (mv3_hover(r.x,r.y,r.w,r.h) ? 1 : 0),1);
        // unspent talent points: a small pulsing mark on the talent tab
        if(i==PAUSE_TAB_TALENTS && variable_global_exists("talent_points") && global.talent_points>0){draw_set_color(merge_color(mv3_col("gold_light"),c_white,.3+.3*sin(current_time/160)));draw_circle(r.x+r.w-12,r.y+9,4,false);}
    }
    switch(tab) {
        case PAUSE_TAB_STATUS:mv3_status_draw(L);break;
        case PAUSE_TAB_EQUIPMENT:mv3_equipment_draw(L);break;
        case PAUSE_TAB_SPELLS:mv3_spells_draw(L);break;
        case PAUSE_TAB_TALENTS:talent_map_draw(pause_tabs_layout());break;
        case PAUSE_TAB_OPTIONS:mv3_options_draw(L);break;
    }
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
