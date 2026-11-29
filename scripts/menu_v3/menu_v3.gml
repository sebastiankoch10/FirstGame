/// Pause menu in the style Codex drew and the user chose (29.11.2026, FirstGame_ArtPack/ui/menu_style_tests_2026-11/,
/// third style "ausgewogener Hybrid"): ivory cards in a dark blue frame, blue selection, restrained gold edges.
/// Tabs: Status, Ausruestung, Zauber, Talente, Optionen; the world map is not a tab (Tab key, scripts/world_map).
/// Drawing primitives (mv3_*) are shared by the world map.

// ---------------------------------------------------------------- palette and primitives
function mv3_col(_name) {
    switch(_name) {
        case "navy":return make_color_rgb(22,36,82);
        case "navy_dark":return make_color_rgb(12,22,52);
        case "navy_line":return make_color_rgb(44,66,128);
        case "gold":return make_color_rgb(206,168,88);
        case "gold_light":return make_color_rgb(246,216,146);
        case "ivory":return make_color_rgb(240,231,207);
        case "ivory_dark":return make_color_rgb(214,199,166);
        case "ink":return make_color_rgb(26,36,72);
        case "ink_soft":return make_color_rgb(92,98,118);
        case "blue":return make_color_rgb(34,82,204);
        case "blue_light":return make_color_rgb(92,146,240);
        case "red":return make_color_rgb(196,52,52);
        case "green":return make_color_rgb(52,140,72);
    }
    return c_white;
}
function mv3_rect(_x,_y,_w,_h,_col,_alpha=1) {draw_set_alpha(_alpha);draw_set_color(_col);draw_rectangle(_x,_y,_x+_w,_y+_h,false);draw_set_alpha(1);}
function mv3_line_rect(_x,_y,_w,_h,_col) {draw_set_color(_col);draw_rectangle(_x,_y,_x+_w,_y+_h,true);}
function mv3_diamond(_x,_y,_r,_col) {draw_set_color(_col);draw_triangle(_x-_r,_y,_x,_y-_r,_x+_r,_y,false);draw_triangle(_x-_r,_y,_x,_y+_r,_x+_r,_y,false);}
/// Outer frame: dark blue with a double gold edge and gold corner studs.
function mv3_frame(_x,_y,_w,_h) {
    mv3_rect(_x,_y,_w,_h,mv3_col("navy"));
    mv3_line_rect(_x,_y,_w,_h,mv3_col("gold"));mv3_line_rect(_x+1,_y+1,_w-2,_h-2,mv3_col("gold_light"));
    mv3_line_rect(_x+5,_y+5,_w-10,_h-10,mv3_col("gold"));
    var cs=[[_x,_y],[_x+_w,_y],[_x,_y+_h],[_x+_w,_y+_h]];
    for(var i=0;i<4;i++){draw_set_color(mv3_col("gold"));draw_circle(cs[i][0],cs[i][1],7,false);draw_set_color(mv3_col("gold_light"));draw_circle(cs[i][0]-1,cs[i][1]-1,3,false);}
}
/// Ivory card with a thin gold inner line and small corner flourishes; _dark draws the navy variant.
function mv3_card(_x,_y,_w,_h,_dark=false) {
    mv3_rect(_x,_y,_w,_h,_dark ? mv3_col("navy_dark") : mv3_col("ivory"));
    mv3_line_rect(_x,_y,_w,_h,_dark ? mv3_col("gold") : mv3_col("ivory_dark"));
    mv3_line_rect(_x+3,_y+3,_w-6,_h-6,mv3_col("gold"));
    var c=_dark ? mv3_col("gold") : mv3_col("ivory_dark"),k=10;
    draw_set_color(c);
    draw_line(_x+6,_y+6+k,_x+6,_y+6);draw_line(_x+6,_y+6,_x+6+k,_y+6);
    draw_line(_x+_w-6-k,_y+6,_x+_w-6,_y+6);draw_line(_x+_w-6,_y+6,_x+_w-6,_y+6+k);
    draw_line(_x+6,_y+_h-6-k,_x+6,_y+_h-6);draw_line(_x+6,_y+_h-6,_x+6+k,_y+_h-6);
    draw_line(_x+_w-6-k,_y+_h-6,_x+_w-6,_y+_h-6);draw_line(_x+_w-6,_y+_h-6-k,_x+_w-6,_y+_h-6);
}
/// Dark blue header band with pointed ends and ivory capitals.
function mv3_ribbon(_x,_y,_w,_text,_h=24) {
    var c=mv3_col("navy");draw_set_color(c);
    draw_rectangle(_x+8,_y,_x+_w-8,_y+_h,false);
    draw_triangle(_x,_y+_h/2,_x+8,_y,_x+8,_y+_h,false);draw_triangle(_x+_w,_y+_h/2,_x+_w-8,_y,_x+_w-8,_y+_h,false);
    draw_set_color(mv3_col("gold"));draw_line(_x+8,_y+1,_x+_w-8,_y+1);draw_line(_x+8,_y+_h-1,_x+_w-8,_y+_h-1);
    draw_set_halign(fa_left);draw_set_valign(fa_middle);draw_set_color(mv3_col("ivory"));
    draw_text_transformed(_x+18,_y+_h/2+1,string_upper(_text),.95,.95,0);
    draw_set_valign(fa_top);
}
/// Button / tab. _state 0 normal, 1 hover, 2 active (blue), 3 disabled.
function mv3_button(_x,_y,_w,_h,_text,_state,_scale=1) {
    var fill=_state==2 ? mv3_col("blue") : (_state==1 ? make_color_rgb(250,243,224) : (_state==3 ? make_color_rgb(206,198,180) : mv3_col("ivory")));
    mv3_rect(_x,_y,_w,_h,fill);
    mv3_line_rect(_x,_y,_w,_h,_state==2 ? mv3_col("gold_light") : mv3_col("gold"));
    mv3_line_rect(_x+2,_y+2,_w-4,_h-4,_state==2 ? mv3_col("blue_light") : mv3_col("ivory_dark"));
    draw_set_halign(fa_center);draw_set_valign(fa_middle);
    draw_set_color(_state==2 ? c_white : (_state==3 ? mv3_col("ink_soft") : mv3_col("ink")));
    draw_text_transformed(_x+_w/2,_y+_h/2+1,string_upper(_text),_scale,_scale,0);
    draw_set_halign(fa_left);draw_set_valign(fa_top);
}
function mv3_text(_x,_y,_text,_col,_scale=1,_halign=fa_left) {draw_set_halign(_halign);draw_set_valign(fa_top);draw_set_color(_col);draw_text_transformed(_x,_y,_text,_scale,_scale,0);draw_set_halign(fa_left);}
function mv3_hover(_x,_y,_w,_h) {return point_in_rectangle(device_mouse_x_to_gui(0),device_mouse_y_to_gui(0),_x,_y,_x+_w,_y+_h);}
function mv3_number(_v) {
    var n=round(_v);if(n<10000)return string(n);
    if(n<1000000)return string_format(n/1000,0,1)+" Tsd.";
    return string_format(n/1000000,0,2)+" Mio.";
}
/// Talent / element orb: _state 0 locked, 1 open (pearl), 2 owned (sapphire), 3 element (_col). Icon only on focus.
function mv3_orb(_x,_y,_r,_state,_col,_icon=-1,_focus=false) {
    var rim=_state==0 ? make_color_rgb(110,106,96) : mv3_col("gold");
    if(_focus){draw_set_alpha(.35+.15*sin(current_time/180));draw_set_color(mv3_col("gold_light"));draw_circle(_x,_y,_r+6,false);draw_set_alpha(1);}
    draw_set_color(make_color_rgb(10,14,30));draw_circle(_x+1,_y+2,_r+2,false);
    draw_set_color(rim);draw_circle(_x,_y,_r+2,false);
    var base,light;
    switch(_state) {
        case 0:base=make_color_rgb(88,86,82);light=make_color_rgb(130,126,118);break;
        case 1:base=make_color_rgb(214,208,196);light=make_color_rgb(252,250,244);break;
        case 2:base=make_color_rgb(26,70,190);light=make_color_rgb(110,160,250);break;
        default:base=merge_color(_col,c_black,.25);light=merge_color(_col,c_white,.45);
    }
    draw_set_color(base);draw_circle(_x,_y,_r,false);
    draw_set_color(merge_color(base,light,.55));draw_circle(_x-_r*.18,_y-_r*.18,_r*.72,false);
    draw_set_color(light);draw_circle(_x-_r*.38,_y-_r*.38,max(2,_r*.26),false);
    if(_icon>=0 && sprite_exists(_icon) && (_focus || _state>=2)) {
        var sz=round(_r*1.3);draw_sprite_stretched_ext(_icon,0,round(_x-sz/2),round(_y-sz/2),sz,sz,c_white,_state==0 ? .5 : 1);
    }
}

// ---------------------------------------------------------------- layout
function mv3_layout() {
    var w=display_get_gui_width(),h=display_get_gui_height(),review=review_active(),fx=32;
    if(review){var ui=pause_geometry();fx=ui.x+ui.w+16;}
    var fw=w-fx-(review ? 12 : 32),fy=8,fh=h-16,bottom=review ? 0 : 54;
    var tab_gap=8,tab_w=(fw-48-4*tab_gap)/5;
    return {fx:fx,fy:fy,fw:fw,fh:fh,tab_x:fx+24,tab_y:fy+44,tab_w:tab_w,tab_h:30,tab_gap:tab_gap,
        ax:fx+16,ay:fy+86,aw:fw-32,ah:fh-86-14-bottom,bar_y:fy+fh-52,review:review,w:w,h:h};
}
/// Rectangle of entry _i of the pause action list: the bottom bar in the normal pause, the column in review scenarios
/// (their long labels and verdict buttons; review_harness clicks through this function).
function pause_button_rect(_i,_count) {
    if(review_active() || global.game_over || global.settings_active) {
        var ui=review_active() && !global.game_over && !global.settings_active ? pause_geometry() : menu_geometry(_count),pitch=review_active() && !global.game_over && !global.settings_active ? pause_row_pitch(_count) : 62;
        return {x:ui.x,y:ui.y+_i*pitch,w:ui.w,h:ui.h};
    }
    var L=mv3_layout(),gap=12,bw=(L.fw-48-(_count-1)*gap)/max(1,_count);
    return {x:L.fx+24+_i*(bw+gap),y:L.bar_y,w:bw,h:34};
}
function pause_button_label(_label) {
    switch(_label){case "Weiter":return "Fortsetzen";case "Zurueck zum Titelbildschirm":return "Titelbildschirm";}
    return _label;
}

// ---------------------------------------------------------------- character card (status, spells)
function mv3_portrait(_cx,_feet,_scale) {
    if(!instance_exists(ObjectPlayer))return;
    var spr=asset_get_index("spr_fg_"+player_actor(talent_class_key())+"_idle_down");
    if(sprite_exists(spr))draw_sprite_ext(spr,0,round(_cx),round(_feet),_scale,_scale,0,c_white,1);
}
function mv3_class_name() {var c=talent_class_key();return c=="Mage" ? "Arkanistin" : (c=="Ranger" ? "Waldlaeufer" : "Schwertmeister");}
function mv3_hero_card(_x,_y,_w,_h) {
    mv3_card(_x,_y,_w,_h);
    var cx=_x+_w/2,pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    draw_set_alpha(.18);draw_set_color(mv3_col("navy"));draw_ellipse(cx-60,_y+_h*.52-8,cx+60,_y+_h*.52+12,false);draw_set_alpha(1);
    mv3_portrait(cx,_y+_h*.52,2);
    mv3_text(cx,_y+_h*.56,mv3_class_name(),mv3_col("ink"),1.15,fa_center);
    mv3_text(cx,_y+_h*.56+26,"Stufe "+string(global.current_level),mv3_col("ink"),1,fa_center);
    draw_set_color(mv3_col("ink_soft"));draw_line(cx-70,_y+_h*.56+52,cx+70,_y+_h*.56+52);mv3_diamond(cx,_y+_h*.56+52,4,mv3_col("ink"));
    if(instance_exists(pl))mv3_text(cx,_y+_h*.56+62,string(ceil(pl.hp))+" / "+string(round(pl.max_hp))+" Leben",mv3_col("ink"),1,fa_center);
    mv3_text(cx,_y+_h*.56+86,"Zeit  "+format_round_time(global.round_seconds),mv3_col("ink_soft"),.9,fa_center);
}

// ---------------------------------------------------------------- Status
function mv3_status_draw(_L) {
    var hw=min(300,_L.aw*.27),gx=_L.ax+hw+12,gw=_L.aw-hw-12,t=run_totals();
    mv3_hero_card(_L.ax,_L.ay,hw,_L.ah);
    mv3_card(gx,_L.ay,gw,_L.ah);
    mv3_ribbon(gx+16,_L.ay+14,gw-32,"Laufstatistiken",26);
    var rows=[
        ["Gesamtschaden",run_progress_total_damage(),0,make_color_rgb(214,150,52)],
        ["Zauberschaden",t.spell_damage,1,make_color_rgb(76,150,230)],
        ["Autoschaden",t.auto_damage,2,make_color_rgb(150,150,160)],
        ["Monster besiegt",global.run_kills,0,make_color_rgb(70,70,90)],
        ["Zauber-Ausloesungen",t.casts,0,make_color_rgb(140,90,200)],
        ["Auto-Hits",t.auto_hits,0,make_color_rgb(120,130,150)],
        ["Heilung",t.healing,0,make_color_rgb(70,170,90)],
        ["Erlittene Treffer",t.hits_taken,0,make_color_rgb(190,70,70)]];
    var yy=_L.ay+52,row=min(30,(_L.ah*.58-52)/array_length(rows));
    for(var i=0;i<array_length(rows);i++) {
        var r=rows[i],ind=r[2]*26,xx=gx+30+ind;
        if(r[2]>0){draw_set_color(mv3_col("ink_soft"));draw_line(gx+30+12,yy-row*.5,gx+30+12,yy+row*.45);draw_line(gx+30+12,yy+row*.45,xx-4,yy+row*.45);}
        draw_set_color(r[3]);draw_circle(xx+10,yy+row*.45,7,false);draw_set_color(mv3_col("gold"));draw_circle(xx+10,yy+row*.45,8,true);
        mv3_text(xx+28,yy+row*.45-8,string_upper(r[0]),mv3_col("ink"),r[2]>0 ? .9 : 1.02);
        mv3_text(gx+gw-34,yy+row*.45-8,mv3_number(r[1]),mv3_col("ink"),1,fa_right);
        draw_set_color(mv3_col("ivory_dark"));draw_line(xx+28,yy+row-2,gx+gw-30,yy+row-2);
        yy+=row;
    }
    yy+=12;mv3_ribbon(gx+16,yy,gw-32,"Optionale Ziele",26);yy+=38;
    var p=run_progress();
    if(!run_progress_enabled() || array_length(p.goals)==0){mv3_text(gx+34,yy,"In diesem Lauf gibt es keine optionalen Ziele.",mv3_col("ink_soft"),.95);return;}
    for(var g=0;g<array_length(p.goals);g++) {
        var goal=p.goals[g];
        mv3_rect(gx+32,yy,22,22,make_color_rgb(250,246,234));mv3_line_rect(gx+32,yy,22,22,mv3_col("ink"));
        if(goal.done){draw_set_color(mv3_col("green"));draw_line_width(gx+36,yy+11,gx+42,yy+17,3);draw_line_width(gx+42,yy+17,gx+51,yy+5,3);}
        mv3_text(gx+66,yy+3,goal.text,goal.done ? mv3_col("ink_soft") : mv3_col("ink"),.98);
        mv3_text(gx+gw-34,yy+3,goal.done ? "Erledigt" : string(goal.progress)+" / "+string(goal.target),goal.done ? mv3_col("green") : mv3_col("ink_soft"),.95,fa_right);
        yy+=32;
    }
    mv3_text(gx+34,yy+4,"Belohnung je Ziel: +"+string(run_progress_config().goal_points)+" Talentpunkt",mv3_col("ink_soft"),.8);
}

// ---------------------------------------------------------------- Ausruestung
function mv3_player_stats() {
    var pl=ObjectPlayer,out=[];
    if(!instance_exists(pl))return out;
    var atk=round((pl.weapon.damage+pl.player_power*pl.weapon.power_scale)*(variable_instance_exists(pl,"weapon_damage_mult") ? pl.weapon_damage_mult : 1));
    array_push(out,["Angriff",string(atk),make_color_rgb(150,150,170)]);
    array_push(out,["Leben",string(ceil(pl.hp))+"/"+string(round(pl.max_hp)),make_color_rgb(200,60,60)]);
    array_push(out,["Lebensregen.",string_format(variable_instance_exists(pl,"regen_rate") ? pl.regen_rate : 0,0,1)+"/s",make_color_rgb(70,170,90)]);
    array_push(out,["Angriffstempo",(pl.weapon_haste>=0 ? "+" : "")+string(round(pl.weapon_haste*100))+"%",make_color_rgb(170,150,110)]);
    array_push(out,["Kritisch",string(round(pl.crit_chance*100))+"%",make_color_rgb(230,170,60)]);
    array_push(out,["Ruestung",string_format(variable_instance_exists(pl,"armor_flat") ? pl.armor_flat : 0,0,1),make_color_rgb(80,110,170)]);
    array_push(out,["Reichweite","x"+string_format(variable_instance_exists(pl,"weapon_range_mult") ? pl.weapon_range_mult : 1,0,2),make_color_rgb(190,80,80)]);
    return out;
}
function mv3_equipment_draw(_L) {
    var E=talent_menu_layout(),G=equipment_panel_geometry(E),s=equipment_slots();
    // left: small portrait and the character values under it
    mv3_card(E.hero_x,E.ay,E.hero_w,E.ah);
    var px=E.hero_x+E.hero_w/2;
    mv3_rect(px-46,E.ay+16,92,92,make_color_rgb(250,244,228));mv3_line_rect(px-46,E.ay+16,92,92,mv3_col("gold"));
    mv3_portrait(px,E.ay+150,1.3);
    mv3_rect(px-46,E.ay+108,92,60,mv3_col("ivory"));mv3_line_rect(px-46,E.ay+16,92,92,mv3_col("gold"));
    var st=mv3_player_stats(),yy=E.ay+124;
    for(var i=0;i<array_length(st);i++) {
        draw_set_color(st[i][2]);draw_circle(E.hero_x+24,yy+8,6,false);
        mv3_text(E.hero_x+36,yy,st[i][0],mv3_col("ink"),.88);
        mv3_text(E.hero_x+E.hero_w-16,yy,st[i][1],mv3_col("ink"),.88,fa_right);
        yy+=28;
    }
    // middle: compact info of the focused item, then the slot icons
    mv3_card(E.eq_x,E.ay,E.eq_w,E.ah);
    var h=variable_global_exists("equipment_hover") ? global.equipment_hover : -1,item=equipment_hover_item(h);
    if(!is_struct(item))item=global.equipment[$ "weapon"];
    var bx=E.eq_x+18,bw=E.eq_w-36;
    mv3_rect(bx,E.ay+16,bw,62,mv3_col("navy_dark"));mv3_line_rect(bx,E.ay+16,bw,62,mv3_col("gold"));
    if(is_struct(item)) {
        equipment_icon_draw(item,bx+8,E.ay+24,44);
        mv3_text(bx+60,E.ay+22,item.name,equipment_rarity_color(item.rarity),.9);
        var keys=variable_struct_get_names(item.stats);
        if(array_length(keys)>0)mv3_text(bx+60,E.ay+44,equipment_stat_text(keys[0],item.stats[$ keys[0]]),mv3_col("ivory"),.82);
    } else mv3_text(bx+12,E.ay+38,"Kein Gegenstand gewaehlt",mv3_col("ivory_dark"),.85);
    for(var i=0;i<6;i++) {
        var r=equipment_slot_rect(G,i),it=global.equipment[$ s[i]];
        mv3_slot_cell(r,it,global.equipment_hover==i);
        mv3_text(r.x+r.w/2,r.y+r.h+3,equipment_slot_label(s[i]),mv3_col("ink"),.82,fa_center);
    }
    // right: inventory
    mv3_card(E.bag_x,E.ay,E.bag_w,E.ah);
    mv3_ribbon(E.bag_x+14,E.ay+14,E.bag_w-28,"Inventar  "+string(array_length(global.equipment_backpack))+" / "+string(equipment_config().backpack_size),26);
    for(var i=0;i<equipment_config().backpack_size;i++)mv3_slot_cell(equipment_bag_rect(G,i),i<array_length(global.equipment_backpack) ? global.equipment_backpack[i] : undefined,global.equipment_hover==100+i);
    mv3_text(E.bag_x+18,E.ay+E.ah-30,"Ziehen oder Klick: anlegen / ablegen   Rechtsklick: ablegen / wegwerfen",mv3_col("ink_soft"),.72);
    equipment_tooltip_draw(E);
}
function mv3_slot_cell(_r,_item,_hover) {
    mv3_rect(_r.x,_r.y,_r.w,_r.h,make_color_rgb(234,222,192));
    mv3_line_rect(_r.x,_r.y,_r.w,_r.h,_hover ? mv3_col("blue") : mv3_col("ivory_dark"));
    if(_hover)mv3_line_rect(_r.x+1,_r.y+1,_r.w-2,_r.h-2,mv3_col("blue_light"));
    if(is_struct(_item)) {
        draw_set_alpha(.22);draw_set_color(equipment_rarity_color(_item.rarity));draw_rectangle(_r.x+3,_r.y+3,_r.x+_r.w-3,_r.y+_r.h-3,false);draw_set_alpha(1);
        var isz=min(_r.w,_r.h)-10;equipment_icon_draw(_item,_r.x+(_r.w-isz)/2,_r.y+(_r.h-isz)/2,isz);
    }
}

// ---------------------------------------------------------------- Zauber
function mv3_spell_rows() {
    var out=[],lists=[global.active_spells,global.passive_spells];
    for(var g=0;g<2;g++){var n=spell_slot_limit(g==0);for(var i=0;i<n;i++)array_push(out,{group:g,slot:i,entry:i<array_length(lists[g]) ? lists[g][i] : undefined});}
    return out;
}
function mv3_spell_selected() {
    if(!variable_global_exists("mv3_spell_sel"))global.mv3_spell_sel=0;
    var rows=mv3_spell_rows();global.mv3_spell_sel=clamp(global.mv3_spell_sel,0,array_length(rows)-1);
    return rows[global.mv3_spell_sel];
}
function mv3_spell_geometry(_L) {
    var hw=min(250,_L.aw*.22),lw=min(270,_L.aw*.25),lx=_L.ax+hw+12,dx=lx+lw+12;
    return {hw:hw,lx:lx,lw:lw,dx:dx,dw:_L.ax+_L.aw-dx,row:34,cry:_L.ay+136,crw:0};
}
function mv3_spell_row_rect(_S,_L,_k) {var g=_k>=spell_slot_limit(true) ? 1 : 0,i=g==1 ? _k-spell_slot_limit(true) : _k;return {x:_S.lx+14,y:_L.ay+48+g*(spell_slot_limit(true)*_S.row+52)+i*_S.row,w:_S.lw-28,h:_S.row-4};}
/// Element crystals of the specialisation: the elements with an effect, then one grey crystal for the rest.
function mv3_spell_crystals() {return [0,1,2,-1];}
function mv3_crystal_rect(_S,_L,_i) {var n=array_length(mv3_spell_crystals()),cw=min(110,(_S.dw-40-(n-1)*10)/n);return {x:_S.dx+20+_i*(cw+10),y:_L.ay+136,w:cw,h:96};}
function mv3_spells_step(_L,_mx,_my) {
    var S=mv3_spell_geometry(_L),rows=mv3_spell_rows(),click=mouse_check_button_pressed(mb_left);
    if(!variable_global_exists("mv3_spell_el"))global.mv3_spell_el=0;
    if(!variable_global_exists("mv3_spell_hover_el"))global.mv3_spell_hover_el=-2;
    global.mv3_spell_hover_el=-2;
    for(var k=0;k<array_length(rows);k++){var r=mv3_spell_row_rect(S,_L,k);if(click && point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h)){global.mv3_spell_sel=k;fg_sfx("ui_click");}}
    var cr=mv3_spell_crystals();
    for(var i=0;i<array_length(cr);i++){var r=mv3_crystal_rect(S,_L,i);if(point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h)){global.mv3_spell_hover_el=cr[i];if(click && cr[i]>=0){global.mv3_spell_el=cr[i];fg_sfx("ui_click");}}}
    var b=mv3_spell_button_rect(S,_L),sel=mv3_spell_selected();
    if(click && is_struct(sel.entry) && point_in_rectangle(_mx,_my,b.x,b.y,b.x+b.w,b.y+b.h)) {
        var sid=sel.entry.id,el=global.mv3_spell_el;
        if(spell_spec_active(sid)==el)spell_spec_set_active(sid,-1);
        else if(spell_spec_owned(sid,el))spell_spec_set_active(sid,el);
        else if(!spell_spec_buy(sid,el))fg_sfx("ui_back");
    }
}
function mv3_spell_button_rect(_S,_L) {return {x:_S.dx+_S.dw-230,y:_L.ay+_L.ah-56,w:210,h:38};}
function mv3_spells_draw(_L) {
    var S=mv3_spell_geometry(_L),rows=mv3_spell_rows(),sel=mv3_spell_selected();
    if(!variable_global_exists("mv3_spell_el"))global.mv3_spell_el=0;
    mv3_hero_card(_L.ax,_L.ay,S.hw,_L.ah);
    mv3_card(S.lx,_L.ay,S.lw,_L.ah);
    for(var g=0;g<2;g++)mv3_ribbon(S.lx+12,_L.ay+14+g*(spell_slot_limit(true)*S.row+52),S.lw-24,g==0 ? "Aktive Zauber" : "Passive Zauber",24);
    for(var k=0;k<array_length(rows);k++) {
        var r=mv3_spell_row_rect(S,_L,k),e=rows[k].entry,on=k==global.mv3_spell_sel;
        if(on){mv3_rect(r.x,r.y,r.w,r.h,mv3_col("blue"));mv3_line_rect(r.x,r.y,r.w,r.h,mv3_col("gold"));}
        else if(mv3_hover(r.x,r.y,r.w,r.h))mv3_rect(r.x,r.y,r.w,r.h,make_color_rgb(226,214,184));
        if(!is_struct(e)){mv3_text(r.x+40,r.y+8,"- frei -",on ? mv3_col("ivory") : mv3_col("ink_soft"),.9);continue;}
        spell_ui_icon(e.id,r.x+4,r.y+2,26);
        var el=spell_spec_active(e.id);if(el>=0){draw_set_color(element_color(el,1));draw_circle(r.x+27,r.y+24,4,false);}
        mv3_text(r.x+38,r.y+3,spell_title(e.id),on ? c_white : mv3_col("ink"),.88);
        for(var p=0;p<9;p++){draw_set_color(p<e.level ? (on ? mv3_col("gold_light") : mv3_col("blue")) : make_color_rgb(190,182,160));draw_circle(r.x+42+p*9,r.y+23,2.5,false);}
    }
    // detail
    mv3_card(S.dx,_L.ay,S.dw,_L.ah);
    var e=sel.entry;
    if(!is_struct(e)){draw_set_color(mv3_col("ink_soft"));draw_text_ext(S.dx+24,_L.ay+40,"Dieser Platz ist noch frei. Zauber kommen ueber Stufenaufstiege und Truhen.",20,S.dw-48);return;}
    var sid=e.id;
    mv3_rect(S.dx+20,_L.ay+18,58,58,make_color_rgb(250,244,228));mv3_line_rect(S.dx+20,_L.ay+18,58,58,mv3_col("gold"));spell_ui_icon(sid,S.dx+25,_L.ay+23,48);
    mv3_text(S.dx+92,_L.ay+20,spell_title(sid),mv3_col("ink"),1.35);
    mv3_text(S.dx+92,_L.ay+52,"Stufe "+string(e.level),mv3_col("ink"),1);
    for(var p=0;p<9;p++){draw_set_color(p<e.level ? mv3_col("blue") : make_color_rgb(190,182,160));draw_circle(S.dx+170+p*16,_L.ay+60,5,false);}
    draw_set_color(mv3_col("ink_soft"));draw_line(S.dx+20,_L.ay+88,S.dx+S.dw-20,_L.ay+88);
    mv3_ribbon(S.dx+20,_L.ay+98,min(320,S.dw-40),"Elementare Spezialisierung",26);
    var cr=mv3_spell_crystals();
    for(var i=0;i<array_length(cr);i++) {
        var r=mv3_crystal_rect(S,_L,i),el=cr[i],seen=el>=0 && element_state().seen[el],chosen=el>=0 && el==global.mv3_spell_el;
        var owned=el>=0 && spell_spec_owned(sid,el),active=el>=0 && spell_spec_active(sid)==el;
        mv3_rect(r.x,r.y,r.w,r.h,chosen ? make_color_rgb(252,236,180) : make_color_rgb(246,240,224));
        mv3_line_rect(r.x,r.y,r.w,r.h,chosen ? mv3_col("gold") : mv3_col("ivory_dark"));if(chosen)mv3_line_rect(r.x+1,r.y+1,r.w-2,r.h-2,mv3_col("gold_light"));
        var cx=r.x+r.w/2,cy=r.y+34,col=seen ? element_color(el,1) : make_color_rgb(150,150,156);
        if(active){draw_set_alpha(.4+.2*sin(current_time/160));draw_set_color(col);draw_circle(cx,cy,26,false);draw_set_alpha(1);}
        mv3_crystal(cx,cy,18,col);
        mv3_text(cx,r.y+r.h-26,seen ? string_upper(element_name(el)) : "?",mv3_col("ink"),1,fa_center);
        if(owned){draw_set_color(mv3_col("green"));draw_circle(r.x+r.w-12,r.y+12,6,false);draw_set_color(c_white);draw_line_width(r.x+r.w-15,r.y+12,r.x+r.w-12,r.y+15,2);draw_line_width(r.x+r.w-12,r.y+15,r.x+r.w-8,r.y+8,2);}
    }
    // spell values of the run
    var stt=run_stats_get(sid),vx=S.dx+S.dw-170,vy=_L.ay+250;
    var vals=[["Schaden",stt.damage],["Heilung",stt.healing],["Ausloesungen",stt.casts],["Treffer",stt.hits]];
    for(var i=0;i<4;i++){mv3_text(vx,vy+i*24,vals[i][0],mv3_col("ink_soft"),.88);mv3_text(vx+150,vy+i*24,mv3_number(vals[i][1]),mv3_col("ink"),.88,fa_right);}
    // preview of the chosen element
    var el=global.mv3_spell_el,hov=global.mv3_spell_hover_el;if(hov>=-1)el=hov;
    var bx=S.dx+20,by=_L.ay+250,bw=S.dw-220;
    mv3_rect(bx,by,bw,118,mv3_col("navy_dark"));mv3_line_rect(bx,by,bw,118,mv3_col("gold"));
    if(el<0 || !element_state().seen[el]) {
        mv3_text(bx+14,by+12,"Unbekanntes Element",mv3_col("gold_light"),1);
        mv3_text(bx+14,by+40,"Ein noch nicht gefundenes Element bleibt verborgen.",mv3_col("ivory"),.85);
    } else {
        var eff=spell_spec_effect(el),stock=element_stock(el);
        mv3_text(bx+14,by+10,"Wirkungsvorschau: "+element_name(el),mv3_col("gold_light"),1);
        draw_set_color(mv3_col("ivory"));draw_text_ext_transformed(bx+14,by+36,is_struct(eff) ? eff.desc : "Fuer dieses Element gibt es noch keine Wirkung.",18,(bw-28)/.85,.85,.85,0);
        if(!spell_spec_owned(sid,el)) {
            mv3_text(bx+14,by+80,"Kosten: "+string(SPELL_SPEC_COST)+"   Verfuegbar: "+string(floor(stock)),mv3_col("ivory"),.85);
            if(stock<SPELL_SPEC_COST)mv3_text(bx+14,by+98,"Fehlend: "+string(ceil(SPELL_SPEC_COST-stock))+" "+element_name(el)+"-Partikel",make_color_rgb(255,120,110),.85);
        } else mv3_text(bx+14,by+84,spell_spec_active(sid)==el ? "Aktiv" : "Erlernt, nicht aktiv",make_color_rgb(150,226,150),.9);
    }
    // particles and the action
    var pel=max(0,global.mv3_spell_el),pb={x:S.dx+20,y:_L.ay+_L.ah-56,w:S.dw-270,h:38};
    mv3_rect(pb.x,pb.y,pb.w,pb.h,make_color_rgb(246,240,224));mv3_line_rect(pb.x,pb.y,pb.w,pb.h,mv3_col("ivory_dark"));
    mv3_crystal(pb.x+20,pb.y+19,9,element_state().seen[pel] ? element_color(pel,1) : make_color_rgb(150,150,156));
    mv3_text(pb.x+38,pb.y+11,(element_state().seen[pel] ? element_name(pel) : "?")+"-Partikel:  "+string(floor(element_stock(pel)))+" / "+string(SPELL_SPEC_COST),mv3_col("ink"),.9);
    var b=mv3_spell_button_rect(S,_L),label="Spezialisieren",state=0,reason=spell_spec_block_reason(sid,global.mv3_spell_el);
    if(spell_spec_active(sid)==global.mv3_spell_el){label="Aktiv";state=2;}
    else if(spell_spec_owned(sid,global.mv3_spell_el)){label="Aktivieren";state=mv3_hover(b.x,b.y,b.w,b.h) ? 1 : 0;}
    else state=reason=="" ? 2 : 3;
    mv3_button(b.x,b.y,b.w,b.h,label,state);
    if(reason!="" && state==3)mv3_text(b.x+b.w,b.y-20,reason,mv3_col("red"),.75,fa_right);
}
function mv3_crystal(_x,_y,_r,_col) {
    var d=merge_color(_col,c_black,.35),l=merge_color(_col,c_white,.5);
    draw_set_color(d);draw_triangle(_x,_y-_r,_x-_r*.7,_y,_x+_r*.7,_y,false);draw_triangle(_x-_r*.7,_y,_x+_r*.7,_y,_x,_y+_r,false);
    draw_set_color(_col);draw_triangle(_x,_y-_r,_x-_r*.7,_y,_x,_y+_r*.2,false);draw_triangle(_x,_y-_r,_x,_y+_r*.2,_x+_r*.35,_y,false);
    draw_set_color(l);draw_triangle(_x,_y-_r,_x-_r*.35,_y-_r*.2,_x,_y-_r*.1,false);
    draw_set_color(merge_color(_col,c_black,.6));draw_triangle(_x-_r*.7,_y,_x,_y-_r,_x+_r*.7,_y,true);draw_triangle(_x-_r*.7,_y,_x,_y+_r,_x+_r*.7,_y,true);
}

// ---------------------------------------------------------------- Optionen
function mv3_option_rows() {
    return [["Vollbild",window_get_fullscreen() ? "Ein" : "Aus"],["Gesamtlautstaerke",fg_audio_volume_label(1)],["Musik",fg_audio_volume_label(2)],
        ["Effekte",fg_audio_volume_label(3)],["Ton im Hintergrund",global.audio_background ? "Ein" : "Aus"],["Effektqualitaet",vfx_quality_label()],["Lichtblitze",light_flash_label()]];
}
function mv3_option_rect(_L,_i) {var w=min(620,_L.aw-80);return {x:_L.ax+(_L.aw-w)/2,y:_L.ay+64+_i*50,w:w,h:40};}
function mv3_options_step(_L,_mx,_my) {
    if(!mouse_check_button_pressed(mb_left))return;
    var rows=mv3_option_rows();
    for(var i=0;i<array_length(rows);i++) {
        var r=mv3_option_rect(_L,i);if(!point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h))continue;
        fg_sfx("ui_click");
        switch(i) {
            case 0:render_set_fullscreen(!window_get_fullscreen());break;
            case 1:fg_audio_cycle_volume("master_volume");break;
            case 2:fg_audio_cycle_volume("music_volume");break;
            case 3:fg_audio_cycle_volume("effects_volume");break;
            case 4:fg_audio_toggle_background();break;
            case 5:vfx_quality_cycle();break;
            case 6:light_flash_toggle();break;
        }
    }
}
function mv3_options_draw(_L) {
    mv3_card(_L.ax,_L.ay,_L.aw,_L.ah);
    mv3_ribbon(_L.ax+(_L.aw-360)/2,_L.ay+18,360,"Einstellungen",26);
    var rows=mv3_option_rows();
    for(var i=0;i<array_length(rows);i++) {
        var r=mv3_option_rect(_L,i),hov=mv3_hover(r.x,r.y,r.w,r.h);
        mv3_rect(r.x,r.y,r.w,r.h,hov ? make_color_rgb(250,243,224) : make_color_rgb(244,236,214));mv3_line_rect(r.x,r.y,r.w,r.h,hov ? mv3_col("blue") : mv3_col("ivory_dark"));
        mv3_text(r.x+18,r.y+11,rows[i][0],mv3_col("ink"),1);
        var v=string_replace(string_replace(rows[i][1],": ",""),":","");
        mv3_button(r.x+r.w-170,r.y+5,156,30,v,hov ? 2 : 0,.9);
    }
    mv3_text(_L.ax+_L.aw/2,_L.ay+_L.ah-34,"Klick auf eine Zeile schaltet weiter.",mv3_col("ink_soft"),.85,fa_center);
}
