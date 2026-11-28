/// Pause menu with tabs (user order 28.11.2026 after the first play test). Escape opens ONE menu:
/// - the narrow column on the left holds the actions (continue, new game, settings, title, quit; scripts/gameplay);
/// - the tabs along the top switch the large area: overview of the build, talents (a large map that is dragged with the
///   mouse), equipment. T opens the same menu directly on the talent tab; the former full-screen character screen is gone.
/// Layout of the content: talent_menu_layout (scripts/talents). The verdict buttons of the Review-Center stay in the
/// left column (wide column in review scenarios, pause_geometry).
function pause_tab_names() {static n=["Uebersicht","Talente","Ausruestung"];return n;}
function pause_tab_get() {
    if(!variable_global_exists("pause_tab"))global.pause_tab=0;
    return clamp(global.pause_tab,0,array_length(pause_tab_names())-1);
}
function pause_tab_set(_i) {
    var was=pause_tab_get();global.pause_tab=clamp(_i,0,array_length(pause_tab_names())-1);
    if(was!=global.pause_tab) {
        equipment_drag_cancel();global.talent_mouse_armed=false;global.talent_hover="";global.talent_big_hover="";global.talent_big_hover_el=-1;
        global.talent_orb_hover=-1;global.equipment_hover=-1;talent_map_pan().drag=false;fg_sfx("ui_click");
    }
}
/// Tab bar and content area, right of the action column.
function pause_tabs_layout() {
    var w=display_get_gui_width(),h=display_get_gui_height(),ui=pause_geometry(),x0=ui.x+ui.w+20;
    return {x:x0,y:14,tab_w:150,tab_h:30,gap:6,ax:x0,ay:56,aw:w-x0-14,ah:h-56-14};
}
function pause_tab_rect(_i) {var T=pause_tabs_layout();return {x:T.x+_i*(T.tab_w+T.gap),y:T.y,w:T.tab_w,h:T.tab_h};}
/// Input of the tab bar and of the open tab (called from round_menu_step while the normal pause list is shown).
function pause_tabs_step() {
    var T=pause_tabs_layout(),mx=device_mouse_x_to_gui(0),my=device_mouse_y_to_gui(0),n=array_length(pause_tab_names()),tab=pause_tab_get();
    if(!variable_global_exists("talent_mouse_armed"))global.talent_mouse_armed=false;
    if(!mouse_check_button(mb_left) && !mouse_check_button(mb_right))global.talent_mouse_armed=true;
    if(keyboard_check_pressed(vk_right) || keyboard_check_pressed(vk_tab))pause_tab_set((tab+1) mod n);
    if(keyboard_check_pressed(vk_left))pause_tab_set((tab+n-1) mod n);
    for(var i=0;i<n;i++) {
        var r=pause_tab_rect(i);
        if(mouse_check_button_pressed(mb_left) && point_in_rectangle(mx,my,r.x,r.y,r.x+r.w,r.y+r.h)){pause_tab_set(i);global.talent_mouse_armed=false;return;}
    }
    tab=pause_tab_get();
    if(tab==1)talent_map_step(T,mx,my);
    else if(tab==2)equipment_menu_step(talent_menu_layout(),mx,my);
}
function pause_tabs_draw() {
    var T=pause_tabs_layout(),names=pause_tab_names(),tab=pause_tab_get(),mx=device_mouse_x_to_gui(0),my=device_mouse_y_to_gui(0);
    draw_set_font(-1);
    for(var i=0;i<array_length(names);i++) {
        var r=pause_tab_rect(i),on=i==tab,hov=point_in_rectangle(mx,my,r.x,r.y,r.x+r.w,r.y+r.h);
        draw_set_alpha(on ? .96 : .7);draw_set_color(on ? make_color_rgb(30,40,56) : make_color_rgb(13,18,28));draw_rectangle(r.x,r.y,r.x+r.w,r.y+r.h+(on ? 12 : 0),false);
        draw_set_alpha(1);draw_set_color(on ? make_color_rgb(239,211,158) : (hov ? make_color_rgb(150,166,182) : make_color_rgb(52,62,76)));
        draw_rectangle(r.x,r.y,r.x+r.w,r.y+2,false);draw_rectangle(r.x,r.y,r.x,r.y+r.h+(on ? 12 : 0),false);draw_rectangle(r.x+r.w,r.y,r.x+r.w,r.y+r.h+(on ? 12 : 0),false);
        draw_set_halign(fa_center);draw_set_valign(fa_middle);draw_set_color(on ? c_white : (hov ? make_color_rgb(221,233,230) : make_color_rgb(140,152,166)));
        draw_text(r.x+r.w/2,r.y+r.h/2+1,names[i]);
        // unspent talent points: a small pulsing mark on the talent tab
        if(i==1 && variable_global_exists("talent_points") && global.talent_points>0){draw_set_color(merge_color(make_color_rgb(242,206,120),c_white,.3+.3*sin(current_time/160)));draw_circle(r.x+r.w-12,r.y+9,4,false);}
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    // frame of the content area
    draw_set_alpha(.9);draw_set_color(make_color_rgb(9,12,20));draw_rectangle(T.ax,T.ay,T.ax+T.aw,T.ay+T.ah,false);draw_set_alpha(1);
    if(tab==0)pause_inventory_draw();
    else if(tab==1)talent_map_draw(T);
    else equipment_tab_draw(T);
    draw_set_alpha(1);draw_set_color(make_color_rgb(239,211,158));draw_rectangle(T.ax,T.ay,T.ax+T.aw,T.ay,false);
    draw_set_color(make_color_rgb(42,52,66));draw_rectangle(T.ax,T.ay,T.ax+T.aw,T.ay+T.ah,true);
    draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
/// Equipment tab: the equipment panel on the left, the hero with the key facts of the run beside it.
function equipment_tab_draw(_T) {
    var L=talent_menu_layout(),px=L.eq_x+L.eq_w+24,pw=_T.ax+_T.aw-px-14,t=current_time/1000;
    equipment_panel_draw(L);
    if(pw>180 && instance_exists(ObjectPlayer)) {
        var pl=ObjectPlayer,cx=px+pw/2,cy=_T.ay+_T.ah*.56,cls=talent_class_key(),cls_name=cls=="Mage" ? "Arkanistin" : (cls=="Ranger" ? "Waldlaeufer" : "Schwertmeister");
        talent_frame_panel(px,_T.ay+14,pw,_T.ah-28,talent_tree_color(cls));
        draw_set_halign(fa_center);draw_set_color(talent_tree_color(cls));draw_text_transformed(cx,_T.ay+30,cls_name,1.2,1.2,0);
        draw_set_color(make_color_rgb(170,186,199));draw_text(cx,_T.ay+56,"Stufe "+string(global.current_level)+"   |   "+format_round_time(global.round_seconds));
        // pedestal light and the figure, three art pixels per pixel
        draw_set_alpha(.5);draw_set_color(make_color_rgb(20,26,38));draw_ellipse(cx-90,cy+54,cx+90,cy+86,false);
        draw_set_alpha(.25+.05*sin(t*2));draw_set_color(talent_tree_color(cls));draw_ellipse(cx-70,cy+60,cx+70,cy+80,false);draw_set_alpha(1);
        if(variable_instance_exists(pl,"visual_sprite_index") && sprite_exists(pl.visual_sprite_index)) {
            var mirror=variable_instance_exists(pl,"visual_mirror") ? pl.visual_mirror : 1;
            draw_sprite_ext(pl.visual_sprite_index,variable_instance_exists(pl,"visual_frame_index") ? pl.visual_frame_index : 0,cx,cy+72,3*mirror,3,0,c_white,1);
        }
        draw_set_color(make_color_rgb(213,64,82));draw_text(cx,_T.ay+_T.ah-74,"Leben  "+string(ceil(pl.hp))+" / "+string(round(pl.max_hp)));
        draw_set_color(make_color_rgb(150,166,182));draw_text_transformed(cx,_T.ay+_T.ah-50,"Klick: anlegen / ablegen   Ziehen: verschieben",.85,.85,0);
        draw_set_halign(fa_left);
    }
    equipment_tooltip_draw(L);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
