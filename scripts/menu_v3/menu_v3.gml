/// Pause menu (user order 28.11.2026). Since 18.12.2026 (K75 package 4) the primitives draw the dark surfaces of
/// concept C with the building blocks of scripts/ui_kit; the palette keeps its old names ("ink" is the light text on
/// the dark cards now, "blue" the amber of a selection). 29.11.-18.12.: ivory cards in a dark blue frame (Codex).
/// Tabs: Status, Ausruestung, Zauber, Talente, Optionen; the world map is not a tab (Tab key, scripts/world_map).
/// Drawing primitives (mv3_*) are shared by the world map, the talents, the test mode and the review center.

// ---------------------------------------------------------------- palette and primitives
function mv3_col(_name) {
    switch(_name) {
        case "navy":return uk_hex($0E1118);       // ground of a frame
        case "navy_dark":return uk_hex($0A0C11);  // dark inset
        case "navy_line":return uk_hex($2A3140);
        case "gold":return UK_AC;                 // the amber of concept C
        case "gold_light":return uk_hex($FFD98A);
        case "ivory":return uk_hex($EEF1F6);      // light text
        case "ivory_dark":return uk_hex($3A4252); // lines on a card
        case "ink":return UK_TX;                  // text on a card
        case "ink_soft":return UK_MU;
        case "blue":return UK_AC;                 // selection
        case "blue_light":return uk_hex($FFD98A);
        case "red":return UK_HP;
        case "green":return UK_UP;
        case "card":return uk_hex($161A23);       // a card
        case "card_hi":return uk_hex($1E2330);    // a card under the pointer
        case "card_lo":return uk_hex($11141B);    // a disabled card, a well
        case "sel":return uk_hex($2B2518);        // a selected row: amber in the dark
        case "track":return uk_hex($2A303C);      // empty part of a bar, an empty dot
        case "line":return uk_hex($343C4E);       // the hairline round a box (amber stays for a selection)
    }
    return c_white;
}
function mv3_rect(_x,_y,_w,_h,_col,_alpha=1) {draw_set_alpha(_alpha);draw_set_color(_col);draw_rectangle(_x,_y,_x+_w,_y+_h,false);draw_set_alpha(1);}
function mv3_line_rect(_x,_y,_w,_h,_col) {draw_set_color(_col);draw_rectangle(_x,_y,_x+_w,_y+_h,true);}
function mv3_diamond(_x,_y,_r,_col) {draw_set_color(_col);draw_triangle(_x-_r,_y,_x,_y-_r,_x+_r,_y,false);draw_triangle(_x-_r,_y,_x,_y+_r,_x+_r,_y,false);}
/// Outer frame: the dark ground of concept C with a hairline and a soft shadow; the game shows through a little.
function mv3_frame(_x,_y,_w,_h) {
    var ha=draw_get_halign(),va=draw_get_valign(); // the drawn cards of before left the alignment alone; callers rely on it
    uk_begin(true);uk_shadow(_x,_y+8,_w,_h,14,22,c_black,.5);uk_panel(_x,_y,_w,_h,14,mv3_col("navy"),.95,1,c_white,.08);uk_end();
    draw_set_halign(ha);draw_set_valign(va);
}
/// A card on the frame; _dark draws the darker inset.
function mv3_card(_x,_y,_w,_h,_dark=false) {
    var ha=draw_get_halign(),va=draw_get_valign();
    uk_begin(true);uk_panel(_x,_y,_w,_h,10,_dark ? mv3_col("navy_dark") : mv3_col("card"),.97,1,c_white,_dark ? .06 : .08);uk_end();
    draw_set_halign(ha);draw_set_valign(va);
}
/// A row or box of the older screens (test mode, Review Center, tooltips; was spell_ui_panel): a dark card with a hairline,
/// chosen with an amber edge on the amber-dark ground. Keeps alignment, colour and alpha: its callers set them before.
function mv3_panel(_x,_y,_w,_h,_sel=false) {
    var ha=draw_get_halign(),va=draw_get_valign(),c=draw_get_colour(),a=draw_get_alpha();
    uk_begin(true);uk_panel(_x,_y,_w,_h,min(7,_h*.25),_sel ? mv3_col("sel") : mv3_col("card"),.96,_sel ? 1.5 : 1,_sel ? UK_AC : c_white,_sel ? 1 : .1);uk_end();
    draw_set_halign(ha);draw_set_valign(va);draw_set_colour(c);draw_set_alpha(a);
}
/// Section heading: an amber bar, spaced capitals and a hairline under them.
function mv3_ribbon(_x,_y,_w,_text,_h=24) {
    uk_begin(true);
    uk_rect(_x+2,_y+_h*.5-6,3,12,1.5,UK_AC,1);
    uk_textm(_x+14,_y+_h*.5,string_upper(_text),UKF_LABEL,12.5,UK_TX2,1,0,.12);
    uk_rect(_x,_y+_h-1,_w,1,0,c_white,.07);
    uk_end();draw_set_halign(fa_left);draw_set_valign(fa_top);
}
/// Button / tab. _state 0 normal, 1 hover, 2 active (amber), 3 disabled.
function mv3_button(_x,_y,_w,_h,_text,_state,_scale=1,_bold=true) {
    var t=string_upper(_text),px=_scale<.74 ? 10.5 : 12.5;
    uk_begin(true);
    if(_state==2)uk_panel(_x,_y,_w,_h,7,UK_AC,1,0,UK_AC,0);
    else uk_panel(_x,_y,_w,_h,7,_state==1 ? mv3_col("card_hi") : (_state==3 ? mv3_col("card_lo") : mv3_col("card")),.96,1,c_white,_state==1 ? .2 : .1);
    while(px>8.5 && uk_text_w(t,UKF_LABEL,px,.08)>_w-12)px-=.5; // the label fits its button
    uk_textm(_x+_w*.5,_y+_h*.5,t,UKF_LABEL,px,_state==2 ? UK_INK : (_state==3 ? UK_MU : UK_TX),_state==3 ? .6 : 1,1,.08);
    uk_end();draw_set_halign(fa_left);draw_set_valign(fa_top);
}
function mv3_text(_x,_y,_text,_col,_scale=1,_halign=fa_left) {draw_set_halign(_halign);draw_set_valign(fa_top);draw_set_color(_col);ui_text(_x,_y,_text,_scale);draw_set_halign(fa_left);}
function mv3_hover(_x,_y,_w,_h) {return point_in_rectangle(ui_mx(),ui_my(),_x,_y,_x+_w,_y+_h);}
function mv3_number(_v) {
    var n=round(_v);if(n<10000)return string(n);
    if(n<1000000)return uk_num(n/1000,1)+" Tsd."; // the decimal comma of German (K75)
    return uk_num(n/1000000,2)+" Mio.";
}
/// Talent / element orb: _state 0 locked, 1 open (pearl), 2 owned (sapphire), 3 element (_col). Icon only on focus.
function mv3_orb(_x,_y,_r,_state,_col,_icon=-1,_focus=false,_frame=0) {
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
        var sz=round(_r*1.3);draw_sprite_stretched_ext(_icon,clamp(_frame,0,sprite_get_number(_icon)-1),round(_x-sz/2),round(_y-sz/2),sz,sz,c_white,_state==0 ? .5 : 1);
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
/// Area of the damage meter on the status tab: below the ribbon, about 60 % of the card's height (the goals below).
function mv3_status_meter(_L) {var hw=min(300,_L.aw*.27),gx=_L.ax+hw+12,gw=_L.aw-hw-12;return {x:gx+30,y:_L.ay+48,w:gw-60,h:max(120,_L.ah*.6-48)};}
/// Page buttons of the damage meter (pause_tabs_step).
function mv3_status_step(_L,_mx,_my) {var M=mv3_status_meter(_L);dmeter_menu_step(M.x,M.y,M.w,_mx,_my);}
function mv3_portrait(_cx,_feet,_scale) {
    if(!instance_exists(ObjectPlayer))return;
    var pt=player_portrait(talent_class_key()); // the look chosen for the class (scripts/player_looks)
    if(sprite_exists(pt.spr)){gpu_set_texfilter(pt.smooth);draw_sprite_ext(pt.spr,0,round(_cx),round(_feet),_scale*pt.k,_scale*pt.k,0,c_white,1);gpu_set_texfilter(false);}
}
function mv3_class_name() {return review_class_name(talent_class_key());}
function mv3_hero_card(_x,_y,_w,_h) {
    mv3_card(_x,_y,_w,_h);
    var cx=_x+_w/2,pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    draw_set_alpha(.18);draw_set_color(mv3_col("navy"));draw_ellipse(cx-60,_y+_h*.52-8,cx+60,_y+_h*.52+12,false);draw_set_alpha(1);
    mv3_portrait(cx,_y+_h*.52,2);
    mv3_text(cx,_y+_h*.56-6,mv3_class_name(),mv3_col("ink"),1.3,fa_center);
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
    // damage meter (K70, user 17.12.2026: "wie in World of Warcraft dieser DPS-Meter"); before K70 seven run totals
    mv3_ribbon(gx+16,_L.ay+14,gw-32,"Schadensmesser",26);
    var M=mv3_status_meter(_L),info="Monster besiegt "+mv3_number(global.run_kills)+"   |   Auto-Hits "+mv3_number(t.auto_hits)+"   |   Erlittene Treffer "+mv3_number(t.hits_taken);
    mv3_text(gx+gw-30,_L.ay+52,info,mv3_col("ink_soft"),.78,fa_right);
    var yy=dmeter_menu_draw(M.x,M.y,M.w,M.h,dmeter_mode());
    yy=max(yy,M.y+M.h)+12;mv3_ribbon(gx+16,yy,gw-32,"Optionale Ziele",26);yy+=38;
    var p=run_progress();
    if(!run_progress_enabled() || array_length(p.goals)==0){mv3_text(gx+34,yy,"In diesem Lauf gibt es keine optionalen Ziele.",mv3_col("ink_soft"),.95);return;}
    for(var g=0;g<array_length(p.goals);g++) {
        var goal=p.goals[g];
        mv3_rect(gx+32,yy,22,22,mv3_col("card_lo"));mv3_line_rect(gx+32,yy,22,22,mv3_col("ink"));
        if(goal.done){draw_set_color(mv3_col("green"));draw_line_width(gx+36,yy+11,gx+42,yy+17,3);draw_line_width(gx+42,yy+17,gx+51,yy+5,3);}
        mv3_text(gx+66,yy+3,goal.text,goal.done ? mv3_col("ink_soft") : mv3_col("ink"),.98);
        mv3_text(gx+gw-34,yy+3,goal.done ? "Erledigt" : string(goal.progress)+" / "+string(goal.target),goal.done ? mv3_col("green") : mv3_col("ink_soft"),.95,fa_right);
        yy+=32;
    }
    mv3_text(gx+34,yy+4,"Belohnung je Ziel: +"+string(run_progress_config().goal_xp)+" Erfahrung",mv3_col("ink_soft"),.8);
}

// ---------------------------------------------------------------- Ausruestung
function mv3_player_stats() {
    var pl=ObjectPlayer,out=[];
    if(!instance_exists(pl))return out;
    var atk=round((pl.weapon.damage+pl.player_power*pl.weapon.power_scale)*(variable_instance_exists(pl,"weapon_damage_mult") ? pl.weapon_damage_mult : 1));
    array_push(out,["Angriff",string(atk),make_color_rgb(150,150,170)]);
    array_push(out,["Leben",string(ceil(pl.hp))+"/"+string(round(pl.max_hp)),make_color_rgb(200,60,60)]);
    array_push(out,["Lebensregen.",uk_num(variable_instance_exists(pl,"regen_rate") ? pl.regen_rate : 0,1)+"/s",make_color_rgb(70,170,90)]);
    array_push(out,["Angriffstempo",(pl.weapon_haste>=0 ? "+" : "")+string(round(pl.weapon_haste*100))+"%",make_color_rgb(170,150,110)]);
    array_push(out,["Kritisch",string(round(pl.crit_chance*100))+"%",make_color_rgb(230,170,60)]);
    array_push(out,["Ruestung",uk_num(variable_instance_exists(pl,"armor_flat") ? pl.armor_flat : 0,1),make_color_rgb(80,110,170)]);
    array_push(out,["Reichweite","x"+uk_num(variable_instance_exists(pl,"weapon_range_mult") ? pl.weapon_range_mult : 1,2),make_color_rgb(190,80,80)]);
    return out;
}
function mv3_equipment_draw(_L) {
    var E=talent_menu_layout(),G=equipment_panel_geometry(E),s=equipment_slots();
    // left: small portrait and the character values under it
    mv3_card(E.hero_x,E.ay,E.hero_w,E.ah);
    var px=E.hero_x+E.hero_w/2;
    mv3_rect(px-46,E.ay+16,92,92,mv3_col("card_lo"));mv3_line_rect(px-46,E.ay+16,92,92,mv3_col("line"));
    mv3_portrait(px,E.ay+150,1.3);
    mv3_rect(px-46,E.ay+108,92,60,mv3_col("card"));mv3_line_rect(px-46,E.ay+16,92,92,mv3_col("line"));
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
    mv3_rect(bx,E.ay+16,bw,62,mv3_col("navy_dark"));mv3_line_rect(bx,E.ay+16,bw,62,mv3_col("line"));
    if(is_struct(item)) {
        equipment_icon_draw(item,bx+8,E.ay+24,44);
        mv3_text(bx+60,E.ay+22,item.name,equipment_rarity_color(item.rarity),.9);
        var keys=variable_struct_get_names(item.stats);
        if(array_length(keys)>0)mv3_text(bx+60,E.ay+44,equipment_stat_text(keys[0],item.stats[$ keys[0]]),mv3_col("ivory"),.82);
    } else mv3_text(bx+12,E.ay+38,"Kein Gegenstand gewaehlt",mv3_col("ink_soft"),.85);
    for(var i=0;i<array_length(s);i++) {
        var r=equipment_slot_rect(G,i),it=global.equipment[$ s[i]];
        mv3_slot_cell(r,it,global.equipment_hover==i);
        mv3_text(r.x+r.w/2,r.y+r.h+3,equipment_slot_label(s[i]),mv3_col("ink"),.82,fa_center);
    }
    // right: inventory
    mv3_card(E.bag_x,E.ay,E.bag_w,E.ah);
    mv3_ribbon(E.bag_x+14,E.ay+14,E.bag_w-28,"Inventar  "+string(array_length(global.equipment_backpack))+" / "+string(equipment_config().backpack_size),26);
    for(var i=0;i<equipment_config().backpack_size;i++){var br=equipment_bag_rect(G,i);if(br.vis){var bi=i<array_length(global.equipment_backpack) ? global.equipment_backpack[i] : undefined;mv3_slot_cell(br,bi,global.equipment_hover==100+i,equipment_is_upgrade(bi));}}
    equipment_bag_bar_draw(G);
    mv3_text(E.bag_x+18,E.ay+E.ah-30,pad_hint("Ziehen oder Klick: anlegen / ablegen   Rechtsklick: ablegen / wegwerfen","A: anlegen / ablegen   A halten: ziehen   X: ablegen / wegwerfen"),mv3_col("ink_soft"),.72);
    equipment_tooltip_draw(E);
}
function mv3_slot_cell(_r,_item,_hover,_up=false) {
    mv3_rect(_r.x,_r.y,_r.w,_r.h,mv3_col("card_lo"));
    mv3_line_rect(_r.x,_r.y,_r.w,_r.h,_hover ? mv3_col("blue") : mv3_col("ivory_dark"));
    if(_hover)mv3_line_rect(_r.x+1,_r.y+1,_r.w-2,_r.h-2,mv3_col("blue_light"));
    if(is_struct(_item)) {
        draw_set_alpha(.22);draw_set_color(equipment_rarity_color(_item.rarity));draw_rectangle(_r.x+3,_r.y+3,_r.x+_r.w-3,_r.y+_r.h-3,false);draw_set_alpha(1);
        var isz=min(_r.w,_r.h)-10;equipment_icon_draw(_item,_r.x+(_r.w-isz)/2,_r.y+(_r.h-isz)/2,isz);
        if(_up)mv3_upgrade_arrow(_r.x+_r.w-12,_r.y+_r.h-6);
    }
}
/// Small green arrow pointing up, bottom right of a bag cell (better than what is worn, user 04.12.2026); _x, _y: its
/// bottom centre. Dark outline first, so it reads on every icon.
function mv3_upgrade_arrow(_x,_y) {
    var x0=round(_x),y0=round(_y);
    draw_set_color(make_color_rgb(18,40,22));draw_triangle(x0-6,y0-6,x0+6,y0-6,x0,y0-13,false);draw_rectangle(x0-3,y0-7,x0+3,y0+1,false);
    draw_set_color(make_color_rgb(96,214,104));draw_triangle(x0-4,y0-7,x0+4,y0-7,x0,y0-11,false);draw_rectangle(x0-1,y0-7,x0+1,y0-1,false);
    draw_set_color(c_white);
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
    // detail and element window share the right part (user 04.12.2026: the detail at half its former width)
    var full=_L.ax+_L.aw-dx,dw=floor((full-12)*.5);
    return {hw:hw,lx:lx,lw:lw,dx:dx,dw:dw,ex:dx+dw+12,ew:full-dw-12,row:34,cry:_L.ay+136,crw:0};
}
function mv3_spell_row_rect(_S,_L,_k) {var g=_k>=spell_slot_limit(true) ? 1 : 0,i=g==1 ? _k-spell_slot_limit(true) : _k;return {x:_S.lx+14,y:_L.ay+48+g*(spell_slot_limit(true)*_S.row+52)+i*_S.row,w:_S.lw-28,h:_S.row-4};}
function mv3_spells_step(_L,_mx,_my) {
    var S=mv3_spell_geometry(_L),rows=mv3_spell_rows();mv3_spell_selected();
    if(!mouse_check_button_pressed(mb_left) && !pad_pressed("click"))return;
    for(var k=0;k<array_length(rows);k++){var r=mv3_spell_row_rect(S,_L,k);if(point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h) && global.mv3_spell_sel!=k){global.mv3_spell_sel=k;fg_sfx("ui_click");}}
}
/// Spells tab: the three active and three passive slots and the details of the chosen one. Spells take no element
/// (user decision 29.11.2026: element versions belong to the auto hits of the large talent nodes only).
function mv3_spells_draw(_L) {
    var S=mv3_spell_geometry(_L),rows=mv3_spell_rows(),sel=mv3_spell_selected();
    mv3_hero_card(_L.ax,_L.ay,S.hw,_L.ah);
    mv3_card(S.lx,_L.ay,S.lw,_L.ah);
    for(var g=0;g<2;g++)mv3_ribbon(S.lx+12,_L.ay+14+g*(spell_slot_limit(true)*S.row+52),S.lw-24,g==0 ? "Aktive Zauber" : "Passive Zauber",24);
    for(var k=0;k<array_length(rows);k++) {
        var r=mv3_spell_row_rect(S,_L,k),e=rows[k].entry,on=k==global.mv3_spell_sel;
        if(on){mv3_rect(r.x,r.y,r.w,r.h,mv3_col("sel"));mv3_line_rect(r.x,r.y,r.w,r.h,mv3_col("gold"));}
        else if(mv3_hover(r.x,r.y,r.w,r.h))mv3_rect(r.x,r.y,r.w,r.h,mv3_col("card_hi"));
        if(!is_struct(e)){mv3_text(r.x+40,r.y+8,"- frei -",on ? mv3_col("ivory") : mv3_col("ink_soft"),.9);continue;}
        spell_ui_icon(e.id,r.x+4,r.y+2,26);
        var fu=spell_is_fusion(e.id);
        mv3_text(r.x+38,r.y+3,fu ? spell_fusion_lines(e.id).name : spell_title(e.id),on ? mv3_col("gold_light") : mv3_col("ink"),.88); // a fusion is a new ability with the name of its reaction (08.12.2026)
        // element marks at the right end (user 04.12.2026), two for a fusion
        var fp=spell_fused_partner(e.id),re=rx_spell_element(e.id),rf=fp>0 ? rx_spell_element(fp) : -1; // the element a container gave it, and its fusion partner's (K58)
        if(re>=0)mv3_elem_icon(re,r.x+r.w-12-(rf>=0 ? 18 : 0),r.y+r.h*.5);if(rf>=0)mv3_elem_icon(rf,r.x+r.w-12,r.y+r.h*.5);
        for(var p=0;p<9;p++){draw_set_color(p<e.level ? (on ? mv3_col("gold_light") : mv3_col("blue")) : mv3_col("track"));draw_circle(r.x+42+p*9,r.y+23,2.5,false);}
    }
    // detail: half of the former width since 04.12.2026, the other half is the element window (user)
    mv3_card(S.dx,_L.ay,S.dw,_L.ah);
    mv3_element_window(S.ex,_L.ay,S.ew,_L.ah);
    var e=sel.entry;
    if(!is_struct(e)){draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));ui_text_ext(S.dx+24,_L.ay+40,"Dieser Platz ist noch frei. Zauber kommen ueber Stufenaufstiege und Truhen.",20,S.dw-48);mv3_element_tip(S.ex,_L.ay,S.ew,_L.ah);return;}
    var sid=e.id,d=GetSpellData(sid),lv=clamp(e.level,1,9);
    if(spell_is_fusion(sid)){spell_fusion_detail_draw(sid,S.dx,_L.ay,S.dw,_L.ah);mv3_spells_fusion_tip(S,_L,rows);mv3_element_tip(S.ex,_L.ay,S.ew,_L.ah);return;} // a fusion: its own card (03.12.2026)
    mv3_rect(S.dx+20,_L.ay+18,58,58,mv3_col("card_lo"));mv3_line_rect(S.dx+20,_L.ay+18,58,58,mv3_col("line"));spell_ui_icon(sid,S.dx+25,_L.ay+23,48);
    var el=rx_spell_element(sid);
    mv3_text(S.dx+92,_L.ay+18,spell_title(sid),mv3_col("ink"),1.1);
    mv3_text(S.dx+92,_L.ay+46,(sel.group==0 ? "Aktiv" : "Passiv")+"  |  Stufe "+string(lv)+" / 9"+(el>=0 ? "  |  "+element_name(el) : ""),mv3_col("ink"),.82);
    for(var p=0;p<9;p++){draw_set_color(p<lv ? mv3_col("blue") : mv3_col("track"));draw_circle(S.dx+98+p*14,_L.ay+72,4,false);}
    if(el>=0)mv3_elem_icon(el,S.dx+S.dw-28,_L.ay+30,true);
    draw_set_color(mv3_col("ink_soft"));draw_line(S.dx+20,_L.ay+88,S.dx+S.dw-20,_L.ay+88);
    var tw=S.dw-40,yy=_L.ay+98,lim=_L.ay+_L.ah-92;
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));
    if(is_struct(d)){ui_text_ext(S.dx+20,yy,d.desc,18,tw/.86,.86);yy+=ui_text_ext_h(d.desc,18,tw/.86,.86)+10;}
    mv3_ribbon(S.dx+20,yy,min(200,tw),"Werte",22);yy+=28;
    var vt=spell_values_text(sid,lv);draw_set_color(mv3_col("ink"));ui_text_ext(S.dx+20,yy,vt,19,tw/.84,.84);yy+=ui_text_ext_h(vt,19,tw/.84,.84)+10;
    // choice ranks taken in this run, with their text (04.12.2026: everything explained)
    var vs=spell_variant_lines(sid);if(vs!="" && yy<lim-40){mv3_ribbon(S.dx+20,yy,min(200,tw),"Wahlraenge",22);yy+=28;draw_set_color(mv3_col("ink"));ui_text_ext(S.dx+20,yy,vs,19,tw/.8,.8);yy+=ui_text_ext_h(vs,19,tw/.8,.8)+10;}
    if(lv<9 && yy<lim-40){mv3_ribbon(S.dx+20,yy,min(200,tw),"Naechste Stufe",22);yy+=28;draw_set_color(mv3_col("ink"));ui_text_ext(S.dx+20,yy,spell_upgrade_v2(sid,lv),19,tw/.8,.8);}
    // this run: a strip at the bottom
    var stt=run_stats_get(sid),vx=S.dx+20,vy=_L.ay+_L.ah-80,vw=S.dw-40,fpz=spell_fused_partner(sid);
    if(fpz>0){var o=run_stats_get(fpz);stt={damage:stt.damage+o.damage,healing:stt.healing+o.healing,casts:stt.casts+o.casts,hits:stt.hits+o.hits};} // a fusion counts both its abilities (K70; the partner left the lists)
    mv3_rect(vx,vy,vw,64,mv3_col("card_lo"));mv3_line_rect(vx,vy,vw,64,mv3_col("line"));
    mv3_ribbon(vx,vy-30,min(188,vw),"In diesem Lauf",20); // above its box like every heading of concept C (K75)
    var vals=[["Schaden",stt.damage],["Heilung",stt.healing],["Ausloesungen",stt.casts],["Treffer",stt.hits]];
    for(var i=0;i<4;i++){var cx=vx+12+(i mod 2)*(vw*.5),cy=vy+18+(i div 2)*22;mv3_text(cx,cy,vals[i][0],mv3_col("ink_soft"),.78);mv3_text(cx+vw*.5-24,cy,mv3_number(vals[i][1]),mv3_col("ink"),.78,fa_right);}
    mv3_spells_fusion_tip(S,_L,rows);
    mv3_element_tip(S.ex,_L.ay,S.ew,_L.ah);
}
/// Element window of the spells tab (user 04.12.2026): the seven elements in a circle; those of the hero's abilities light
/// up, a gold ring marks the element of an auto hit (large talent nodes). Thin lines join every pair with a reaction,
/// strong lines the pairs he can set off now (rx_owned); below the rule and his reactions as equations with their short
/// line (user 08.12.2026: read like a collectible card). Hovering an element explains it (mv3_element_tip, drawn last so
/// it lies on top).
function mv3_element_geo(_x,_y,_w,_h) {var R=clamp(min(_w*.5-46,_h*.22),56,116);return {cx:_x+_w*.5,cy:_y+66+R,R:R};}
function mv3_element_pos(_G,_i) {var a=90-_i*360/ELEMENT_COUNT;return [_G.cx+lengthdir_x(_G.R,a),_G.cy+lengthdir_y(_G.R,a)];}
/// Icon frames are ordered by lower element, then upper element (import_skill_delivery.py).
function mv3_rx_frame(_a,_b) {
    var lo=min(_a,_b),hi=max(_a,_b);
    return lo<0 || hi>6 || lo==hi ? -1 : (lo*(13-lo) div 2)+hi-lo-1;
}
function mv3_rx_symbol(_a,_b,_x,_y,_big=false) {
    var frame=mv3_rx_frame(_a,_b);if(frame<0)return;
    var ink=merge_color(element_color(_a,1),element_color(_b,1),.5);
    draw_sprite_ext(_big ? spr_uk_reaction_28 : spr_uk_reaction_16,frame,round(_x),round(_y),1,1,0,ink,1);
}
/// Effect glyph next to the short description, in the same triangular pair order.
function mv3_rx_effect(_a,_b,_x,_y){
    static marks=[32,25,27,31,29,30,28,32,26,30,23,23,24,30,33,27,31,27,33,27,27];
    var fr=mv3_rx_frame(_a,_b);
    if(fr>=0)draw_sprite_ext(spr_uk_reaction_16,marks[fr],round(_x),round(_y),1,1,0,UK_TX,1);
}
function mv3_elem_icon(_el,_x,_y,_big=false) {
    if(_el==2 && !_big){draw_sprite_ext(spr_uk_reaction_16,34,round(_x),round(_y),1,1,0,element_color(2,1),1);return;}
    var s=element_sprite(_el,_big);if(s>=0)draw_sprite(s,floor(current_time/110) mod sprite_get_number(s),round(_x),round(_y));
}
/// Keep the name next to the result, including in the tooltip and the fusion detail.
function mv3_rx_equation(_a,_b,_x,_y,_col,_sc=.85,_draw=true) {
    var P=rx_pair(_a,_b),name=is_struct(P) ? P.name : "",g=5,pw=ui_text_w("+",_sc),qw=ui_text_w("=",_sc),w=3*16+5*g+pw+qw+ui_text_w(name,_sc);
    if(!_draw)return w;
    var xx=_x;mv3_elem_icon(_a,xx+8,_y+9);xx+=16+g;mv3_text(xx,_y+1,"+",_col,_sc);xx+=pw+g;
    mv3_elem_icon(_b,xx+8,_y+9);xx+=16+g;mv3_text(xx,_y+1,"=",_col,_sc);xx+=qw+g;
    mv3_rx_symbol(_a,_b,xx+8,_y+9);mv3_text(xx+16+g,_y+1,name,_col,_sc);
    return w;
}
function mv3_element_window(_x,_y,_w,_h) {
    mv3_card(_x,_y,_w,_h);
    mv3_ribbon(_x+12,_y+14,_w-24,"Elemente und Reaktionen",24);
    var G=mv3_element_geo(_x,_y,_w,_h),O=rx_owned(),n=ELEMENT_COUNT,hov=mv3_element_line_at(G,O,ui_mx(),ui_my());
    for(var a=0;a<n;a++)for(var b=a+1;b<n;b++) {
        if(!is_struct(rx_pair(a,b)))continue;
        var pa=mv3_element_pos(G,a),pb=mv3_element_pos(G,b),on=mv3_pair_owned(O,a,b),hot=is_array(hov) && hov[0]==a && hov[1]==b;
        // strong line (visual-qa 09.12.2026: the mixed colour had 1.5-1.9:1 against the paper): a dark outline, each half in
        // the colour of its own element, so it reads at any colour pair and shows which two elements meet
        if(on || hot){var wl=hot ? 5 : 3,mx=(pa[0]+pb[0])*.5,my=(pa[1]+pb[1])*.5;draw_set_alpha(on ? 1 : .7);
            draw_set_color(mv3_col("ink"));draw_line_width(pa[0],pa[1],pb[0],pb[1],wl+3);
            draw_set_color(element_color(a,1));draw_line_width(pa[0],pa[1],mx,my,wl);draw_set_color(element_color(b,1));draw_line_width(mx,my,pb[0],pb[1],wl);}
        else{draw_set_alpha(.14);draw_set_color(mv3_col("ink_soft"));draw_line(pa[0],pa[1],pb[0],pb[1]);}
    }
    draw_set_alpha(1);
    for(var i=0;i<n;i++) {
        var p=mv3_element_pos(G,i),lit=O.spell[i] || O.weapon[i],col=element_color(i,1);
        if(lit){draw_set_alpha(.28);draw_set_color(col);draw_circle(p[0],p[1],25,false);draw_set_alpha(1);}
        draw_set_color(mv3_col("card_lo"));draw_circle(p[0],p[1],18,false);
        draw_set_color(lit ? col : mv3_col("track"));draw_circle(p[0],p[1],18,true);
        if(O.weapon[i]){draw_set_color(mv3_col("gold"));draw_circle(p[0],p[1],21,true);draw_circle(p[0],p[1],22,true);}
        var spr=element_sprite(i,true);
        if(spr>=0)draw_sprite_ext(spr,lit ? floor(current_time/110) mod sprite_get_number(spr) : 0,round(p[0]),round(p[1]),1,1,0,lit ? c_white : make_color_rgb(150,150,150),lit ? 1 : .45);
        // the name on a patch of paper: a line through it does not eat its letters (visual-qa 09.12.2026: "Eis" read "Ei")
        var nm=element_name(i),nw=ceil(ui_text_w(nm,.7));mv3_rect(round(p[0]-nw*.5)-2,p[1]+24,nw+4,ceil(ui_text_h(nm,.7)),mv3_col("card"));
        mv3_text(p[0],p[1]+24,nm,lit ? mv3_col("ink") : mv3_col("ink_soft"),.7,fa_center);
    }
    var yy=G.cy+G.R+44,tw=_w-40;
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));
    var rule="Zauber hinterlassen ihr Element. Trifft ein Zauber oder Combo-Hit mit einem anderen Element, zuendet die Reaktion.";
    draw_sprite_ext(spr_uk_reaction_16,22,round(_x+28),round(yy+9),1,1,0,UK_GOLD_HI,1);
    ui_text_ext(_x+41,yy,rule,18,(tw-21)/.76,.76);yy+=ui_text_ext_h(rule,18,(tw-21)/.76,.76)+12;
    if(array_length(O.pairs)==0){draw_set_color(mv3_col("ink_soft"));ui_text_ext(_x+20,yy,"Noch keine Reaktion moeglich.",18,tw/.8,.8);}
    for(var q=0;q<array_length(O.pairs) && yy<_y+_h-44;q++) { // each of his reactions: the equation, below its short line
        var a=O.pairs[q][0],b=O.pairs[q][1],P=rx_pair(a,b);
        mv3_rx_equation(a,b,_x+20,yy,mv3_col("ink"),.85);yy+=20;mv3_rx_effect(a,b,_x+28,yy+9);
        draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));ui_text_ext(_x+41,yy,P.text,18,(tw-21)/.74,.74);yy+=ui_text_ext_h(P.text,18,(tw-21)/.74,.74)+8;
    }
    draw_set_color(c_white);
}
/// Tooltip of the element under the mouse: what it does and which of the hero's abilities carry it.
function mv3_element_tip(_x,_y,_w,_h) {
    var G=mv3_element_geo(_x,_y,_w,_h);
    for(var i=0;i<ELEMENT_COUNT;i++) {
        var p=mv3_element_pos(G,i);if(point_distance(ui_mx(),ui_my(),p[0],p[1])>20)continue;
        var who="",lists=[global.active_spells,global.passive_spells];
        for(var g=0;g<2;g++)for(var k=0;k<array_length(lists[g]);k++){var e=lists[g][k];if(!is_struct(e))continue;
            if(rx_spell_element(e.id)==i)who+=(who=="" ? "" : ", ")+spell_title(e.id);
            var fp=g==0 ? spell_fused_partner(e.id) : -1;if(fp>0 && rx_spell_element(fp)==i)who+=(who=="" ? "" : ", ")+spell_title(fp);} // the partner of a fusion (K58)
        var txt=element_name(i)+"\n"+element_role_text(i)+(who!="" ? "\nDeine Faehigkeiten: "+who : "")+(rx_owned().weapon[i] ? "\nGoldring: Deine Combo-Hits tragen dieses Element." : "");
        var w=280,h=ui_text_ext_h(txt,18,(w-20)/.85,.85)+18,mx=min(ui_mx()+16,_x+_w-w),my=min(ui_my()+12,_y+_h-h);
        mv3_rect(mx,my,w,h,mv3_col("card_hi"));mv3_line_rect(mx,my,w,h,mv3_col("line"));
        draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));ui_text_ext(mx+10,my+9,txt,18,(w-20)/.85,.85);draw_set_color(c_white);
        return;
    }
    var hov=mv3_element_line_at(G,rx_owned(),ui_mx(),ui_my());if(is_array(hov))mv3_pair_tip(hov[0],hov[1],G,_x,_w);
}
function mv3_pair_owned(_O,_a,_b) {for(var q=0;q<array_length(_O.pairs);q++)if(_O.pairs[q][0]==_a && _O.pairs[q][1]==_b)return true;return false;}
/// Pair of the connection line under the mouse ([a, b] with a < b, or undefined): the nearest line within 6 px, the
/// hero's own reactions first; never over an element circle (that has its own tooltip).
function mv3_element_line_at(_G,_O,_mx,_my) {
    for(var i=0;i<ELEMENT_COUNT;i++){var p=mv3_element_pos(_G,i);if(point_distance(_mx,_my,p[0],p[1])<=22)return undefined;}
    var best=undefined,bd=6.5;
    for(var a=0;a<ELEMENT_COUNT;a++)for(var b=a+1;b<ELEMENT_COUNT;b++){
        if(!is_struct(rx_pair(a,b)))continue;
        var pa=mv3_element_pos(_G,a),pb=mv3_element_pos(_G,b),d=boss_point_segment_distance(_mx,_my,pa[0],pa[1],pb[0],pb[1])-(mv3_pair_owned(_O,a,b) ? 3 : 0);
        if(d<bd){bd=d;best=[a,b];}
    }
    return best;
}
/// Window of a connection line (user 05.12.2026; since 08.12.2026 only the card: "Feuer + Eis = Dampf" and the short
/// line, without the hero's combination and without the fusion part). Since 09.12.2026 (visual-qa) it sits in the text
/// area under the circle, centred in the element window (_G its geometry, _x/_w its left edge and width), so it never
/// covers an element node or name; it lies over the rule and the list while the mouse is on the line.
function mv3_pair_tip(_a,_b,_G,_x,_w) {
    // as wide as the text below the circle, so it covers that text whole (visual-qa 09.12.2026: torn words beside it)
    var P=rx_pair(_a,_b),sc=.8,w=_w-40,tw=w-24,th=ui_text_ext_h(P.text,18,tw/sc,sc),h=10+20+6+th+12;
    var mx=round(_x+20),my=round(_G.cy+_G.R+40);
    mv3_rect(mx,my,w,h,mv3_col("card_hi"));mv3_line_rect(mx,my,w,h,mv3_col("line"));
    var hw=floor(w*.5); // its band in the two colours, like the line (their mix was a muddy grey)
    draw_set_color(element_color(_a,1));draw_rectangle(mx+1,my+1,mx+hw,my+4,false);draw_set_color(element_color(_b,1));draw_rectangle(mx+hw+1,my+1,mx+w-1,my+4,false);
    mv3_rx_equation(_a,_b,mx+12,my+10,mv3_col("ink"),.95);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));ui_text_ext(mx+12,my+36,P.text,18,tw/sc,sc);
    draw_set_color(c_white);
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
    return [["Anzeige",render_display_label()],["Gesamtlautstaerke",fg_audio_volume_label(1)],["Musik",fg_audio_volume_label(2)],
        ["Effekte",fg_audio_volume_label(3)],["Ton im Hintergrund",global.audio_background ? "Ein" : "Aus"],["Effektqualitaet",vfx_quality_label()],["Lichtblitze",light_flash_label()]];
}
function mv3_option_rect(_L,_i) {var w=min(560,_L.aw/2-48);return {x:_L.ax+24,y:_L.ay+64+_i*50,w:w,h:40};}
/// Test helpers (user order 29.11.2026): small switches for trying things out. Session only, never saved (gameplay.gml).
function mv3_cheat_rows() {
    var c=dev_cheats();
    // test points stand in the talent window since 01.12.2026 (talent_stats_draw, development builds)
    return [["Unverwundbar",c.god ? "Ein" : "Aus"],["Jeder Treffer toetet",c.oneshot ? "Ein" : "Aus"]];
}
function mv3_cheat_rect(_L,_i) {var w=min(560,_L.aw/2-48);return {x:_L.ax+_L.aw/2+24,y:_L.ay+64+_i*50,w:w,h:40};}
function mv3_options_step(_L,_mx,_my) {
    if(!mouse_check_button_pressed(mb_left) && !pad_pressed("click"))return;
    var rows=mv3_option_rows();
    for(var i=0;i<array_length(rows);i++) {
        var r=mv3_option_rect(_L,i);if(!point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h))continue;
        fg_sfx("ui_click");
        switch(i) {
            case 0:render_set_display_mode((render_display_mode()+1) mod 3);break; // window, fullscreen, fullscreen window
            case 1:fg_audio_cycle_volume("master_volume");break;
            case 2:fg_audio_cycle_volume("music_volume");break;
            case 3:fg_audio_cycle_volume("effects_volume");break;
            case 4:fg_audio_toggle_background();break;
            case 5:vfx_quality_cycle();break;
            case 6:light_flash_toggle();break;
        }
    }
    var cr=mv3_cheat_rows(),c=dev_cheats();
    for(var i=0;i<array_length(cr);i++) {
        var r=mv3_cheat_rect(_L,i);if(!point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h))continue;
        fg_sfx("ui_click");
        switch(i) {
            case 0:c.god=!c.god;break;
            case 1:c.oneshot=!c.oneshot;break;
        }
    }
}
function mv3_options_draw(_L) {
    mv3_card(_L.ax,_L.ay,_L.aw,_L.ah);
    var rows=mv3_option_rows(),cr=mv3_cheat_rows(),r0=mv3_option_rect(_L,0),c0=mv3_cheat_rect(_L,0);
    mv3_ribbon(r0.x,_L.ay+18,min(360,r0.w),"Einstellungen",26);
    mv3_ribbon(c0.x,_L.ay+18,min(360,c0.w),"Testhilfen",26);
    for(var g=0;g<2;g++) {
        var list=g==0 ? rows : cr;
        for(var i=0;i<array_length(list);i++) {
            var r=g==0 ? mv3_option_rect(_L,i) : mv3_cheat_rect(_L,i),hov=mv3_hover(r.x,r.y,r.w,r.h);
            mv3_rect(r.x,r.y,r.w,r.h,hov ? mv3_col("card_hi") : mv3_col("card_lo"));mv3_line_rect(r.x,r.y,r.w,r.h,hov ? mv3_col("blue") : mv3_col("ivory_dark"));
            mv3_text(r.x+18,r.y+12,list[i][0],mv3_col("ink"),1);
            var v=string_replace(string_replace(list[i][1],": ",""),":",""),lit=g==1 && i<2 && list[i][1]=="Ein";
            var bw=max(136,ui_text_w(string_upper(v),1)+24); // long values ("Vollbild im Fenstermodus") get a wider button
            mv3_button(r.x+r.w-14-bw,r.y+5,bw,30,v,(hov || lit) ? 2 : 0,.9);
        }
    }
    var ty=mv3_cheat_rect(_L,array_length(cr)).y+6;
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));
    ui_text_ext(c0.x+4,ty,"Nur zum Ausprobieren: gilt bis zum Beenden des Spiels und wird nie gespeichert. Im Spiel zeigt oben links ein Hinweis, was eingeschaltet ist.",18,c0.w/.85,.85);
    mv3_text(r0.x+4,_L.ay+_L.ah-34,"Klick auf eine Zeile schaltet weiter.",mv3_col("ink_soft"),.85);
}
/// Tooltip over a fused row of the spells tab (user 03.12.2026: details on hover, without filling the screen; since
/// 08.12.2026 the card of the new ability: the equation, its short line, small the origin). Since 09.12.2026 (visual-qa)
/// it stands right of the list at the height of its row, so it covers no other row; none for the chosen row, whose card
/// the detail already shows.
function mv3_spells_fusion_tip(_S,_L,_rows) {
    for(var k=0;k<array_length(_rows);k++){var e=_rows[k].entry;if(!is_struct(e) || k==global.mv3_spell_sel || !spell_is_fusion(e.id))continue;
        var r=mv3_spell_row_rect(_S,_L,k);if(!mv3_hover(r.x,r.y,r.w,r.h))continue;
        var T=spell_fusion_lines(e.id),w=300,tw=w-20,th=ui_text_ext_h(T.text,18,tw/.85,.85),oh=ui_text_ext_h(T.origin,18,tw/.72,.72),eq=T.ea>=0 && T.eb>=0,h=9+(eq ? 24 : 0)+th+6+oh+10;
        var mx=min(_S.lx+_S.lw+6,_L.ax+_L.aw-w),my=clamp(r.y-4,_L.ay,_L.ay+_L.ah-h);
        mv3_rect(mx+3,my+3,w,h,c_black,.35);mv3_rect(mx,my,w,h,mv3_col("card_hi"));mv3_line_rect(mx,my,w,h,mv3_col("line"));mv3_line_rect(mx+1,my+1,w-2,h-2,mv3_col("line")); // shadow and a double frame: it lies over the detail card (visual-qa K58)
        var yy=my+9;if(eq){mv3_rx_equation(T.ea,T.eb,mx+10,yy,mv3_col("ink"),.9);yy+=24;}
        draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));ui_text_ext(mx+10,yy,T.text,18,tw/.85,.85);yy+=th+6;
        draw_set_color(mv3_col("ink_soft"));ui_text_ext(mx+10,yy,T.origin,18,tw/.72,.72);draw_set_color(c_white);return;}
}
