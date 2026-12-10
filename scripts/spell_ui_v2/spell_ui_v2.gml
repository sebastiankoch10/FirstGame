/// List tiles and the detail component are deliberately separate; no statistics inside the list.
function spell_values_text(_sid,_level) {
    var d=GetSpellData(_sid),v=spell_values(_sid,_level),lv=v.level;
    if(d.type==2)return pv3_values_text(_sid,lv)+fm_values_text(_sid,v);
    var text=(_sid==SPELL.GRAVITY ? "Schaden pro Puls" : "Schaden pro Treffer")+": "+string(v.damage);
    text+="\nAbklingzeit: "+string_format(v.cooldown/room_speed,0,2)+" Sekunden";
    if(_sid==103)text+="\nKettenziele: "+string(v.chain_targets)+" | Sprungweite: "+string(v.chain_range);
    else if(_sid==SPELL.FIREBALL)text+="\nProjektile: "+string(v.count)+" | Reichweite: "+string(v.range);
    else if(_sid==SPELL.STARFALL)text+="\nEinschlaege: "+string(v.stages);
    if(v.radius>0)text+="\nEffektradius: "+string(round(v.radius))+" Pixel";
    if(_sid==SPELL.GRAVITY)text+="\nWirkdauer: "+string_format(v.duration,0,1)+" Sekunden";
    text+=fm_values_text(_sid,v); // K54 forms (scripts/forms)
    return text;
}
function spell_upgrade_v2(_sid,_level) {
    var d=GetSpellData(_sid),a=spell_values(_sid,_level),b=spell_values(_sid,_level+1);
    if(d.type==2)return spell_values_text(_sid,_level+1);
    var text="Trefferschaden +"+string(b.damage-a.damage);
    if(b.cooldown<a.cooldown)text+=" | Abklingzeit kuerzer";
    if(b.radius>a.radius)text+="\nRadius +"+string_format(b.radius-a.radius,0,1);
    if(b.chain_targets>a.chain_targets)text+=" | Ein weiterer Kettensprung";
    if(b.stages>a.stages && _sid==SPELL.STARFALL)text+=" | Ein weiterer Einschlag";
    return text;
}
/// _single: the ability alone, also when it carries a fusion (the origin rows of a fusion card show each old ability).
function spell_detail_draw(_sid,_level,_x,_y,_width,_bottom,_offer=false,_single=false) {
    var d=GetSpellData(_sid);if(!is_struct(d))return;
    var color=spell_type_color(_sid),lv=clamp(_level,1,9),stats=run_stats_get(_sid);
    var body=d.desc+"\n\n"+spell_values_text(_sid,lv);
    // a fusion is the new ability (user 08.12.2026): the name and short line of its reaction (the equation is drawn above
    // the body), the two old abilities only as origin; until 08.12. both names, elements and both descriptions
    var fu=!(_offer || _single) && spell_is_fusion(_sid),title=spell_title(_sid),T=undefined;
    if(fu){T=spell_fusion_lines(_sid);title=T.name;body=T.text+"\n"+T.origin+"\n\n"+body;} // K54: one ability with two elements
    // the chosen choice ranks (user 04.12.2026), of both abilities of a fusion
    if(!_offer){var vl=spell_variant_lines(_sid);
        if(vl!="")body+="\n\nGEWAEHLT\n"+vl;}
    if(!_offer) {
        body+="\n\nAKTUELLER RUN\nGesamtschaden: "+string_format(stats.damage,0,1);
        body+="\nGesamtheilung: "+string_format(stats.healing,0,1);
        body+="\nTreffer: "+string(stats.hits)+"\nAusloesungen: "+string(stats.casts);
        if(stats.dot_damage>0)body+="\nDavon Statusschaden: "+string_format(stats.dot_damage,0,1);
        if(stats.blocked>0)body+="\nVerhinderter Schaden: "+string_format(stats.blocked,0,1);
    }
    if(lv<9)body+="\n\nNAECHSTE STUFE\n"+spell_upgrade_v2(_sid,lv);else body+="\n\nMaximal ausgebaut";
    var eq=fu && T.ea>=0 && T.eb>=0 ? 24 : 0,top=108+eq; // a fusion: the equation of its reaction between the orbs and the body
    var tw=_width-28,scale=ui_text_ext_h(body,18,tw/.9,.9)<=_bottom-_y-top ? .9 : .7,body_height=ui_text_ext_h(body,18,tw/scale,scale); // two sizes of the ladder (scripts/ui_type)
    if(top+body_height>_bottom-_y)_y=max(4,_bottom-top-body_height); // the small size is only shorter, not narrower: lift the panel
    var height=min(_bottom-_y,top+body_height);
    spell_ui_panel(_x,_y,_width,height,false);draw_set_color(color);draw_rectangle(_x,_y,_x+_width,_y+height,true);
    spell_ui_icon(_sid,_x+12,_y+12,36,_single);draw_set_color(color);
    ui_text_ext(_x+58,_y+10,title,18,_width-70,1);
    ui_text(_x+58,_y+36,(fu ? "FUSION" : (d.type==1 ? "AKTIV" : "PASSIV"))+" | Stufe "+string(lv)+" / 9",.82);
    draw_upgrade_orbs(_x+18,_y+76,lv,12,color);
    if(eq>0)mv3_rx_equation(T.ea,T.eb,_x+14,_y+96,c_white,.9);
    draw_set_color(c_white);ui_text_ext(_x+14,_y+96+eq,body,18,tw/scale,scale);
    draw_set_color(c_white);draw_set_alpha(1);
}
/// Level-up and chest choice in the menu style of Codex (user order 29.11.2026): ivory cards in the dark blue frame,
/// the chosen card blue with a gold edge, details of the pointed ability on the right. Geometry: spell_ui_layout
/// (the input code clicks the same rectangles).
function spell_choices_draw() {
    var ui=spell_ui_layout(),gw=display_get_gui_width(),gh=display_get_gui_height();
    draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_top);
    mv3_rect(0,0,gw,gh,make_color_rgb(8,12,26),.8);
    mv3_frame(6,6,gw-12,gh-12);
    var rw=min(300,ui.w);
    var vpick=array_length(global.spell_options)>0 && variable_struct_exists(global.spell_options[0],"variant");
    var orb=array_length(global.spell_options)>0 && global.spell_options[0].type=="orb"; // K54: where a full element orb goes
    mv3_ribbon(ui.x+2,24,rw,orb ? "Wohin geht "+element_name(global.spell_options[0].el)+"?" : (vpick ? "Wahlrang" : (global.levelup_active ? "Stufenaufstieg" : "Truhenfund")),30);
    mv3_text(ui.x+rw+20,30,orb ? pad_hint("Eine Elementkugel ist voll: waehle, was ihr Element fuer diesen Lauf traegt.","Kugel voll: waehle mit dem Steuerkreuz, was ihr Element traegt.")
        : pad_hint("Waehle eine Faehigkeit mit einem frischen Mausklick.","Waehle mit dem Steuerkreuz, bestaetige mit A."),mv3_col("ivory"),.9);
    if(global.levelup_active && !orb){var lg=level_growth_step(); // not above the orb cards (visual-qa 10.12.)
       mv3_text(ui.x+6,66,"Stufe "+string(global.current_level)+":  +"+string_format(lg.power,0,2)+" Power,  +"+string_format(lg.hp,0,1)+" Leben,  +"+string_format(lg.haste*100,0,1)+"% Waffentempo",mv3_col("gold_light"),.85);}
    for(var i=0;i<array_length(global.spell_options);i++) {
        var e=global.spell_options[i],yy=ui.y+i*(ui.row+ui.gap),on=i==global.selected_spell_index;
        mv3_card(ui.x,yy,ui.w,ui.row);
        if(on){mv3_rect(ui.x+4,yy+4,ui.w-8,ui.row-8,mv3_col("blue"));mv3_line_rect(ui.x+4,yy+4,ui.w-8,ui.row-8,mv3_col("gold_light"));}
        // the icon box shrinks with lower rows (more than six cards, spell_ui_layout)
        var ib=min(48,ui.row-12),iy=yy+round((ui.row-ib)/2),low=ui.row<64;
        mv3_rect(ui.x+12,iy,ib,ib,make_color_rgb(250,244,228));mv3_line_rect(ui.x+12,iy,ib,ib,mv3_col("gold"));
        if(e.type=="orb"){spell_orb_icon(e,ui.x+16,iy+4,ib-8);mv3_elem_icon(e.el,ui.x+12+ib-3,iy+ib-3);}else spell_ui_icon(e.id,ui.x+16,iy+4,ib-8);
        draw_set_color(on ? c_white : mv3_col("ink"));ui_text_ext(ui.x+ib+22,yy+(low ? 5 : 9),e.type=="orb" ? e.pv.name : e.name,18,ui.w-ib-36,1);
        var kind=e.type=="active" ? "Aktiv" : (e.type=="passive" ? "Passiv" : (e.type=="orb" ? (e.target=="node" ? "Grosser Knoten "+e.name : (e.pv.fusion ? "Fusion: " : "")+spell_title(e.id)+", Stufe "+string(e.level)) : (e.type=="duo" ? "Gabe, einmal je Lauf, ohne Platz" : "Vollstaendig")));
        var badge=spell_choice_badge(e),bw=ui_text_w(badge,.75)+14;
        // the line ends before the badge (long node names on low rows, K54)
        var kw=ui.w-bw-ib-48;if(ui_text_w(kind,.8)>kw){while(string_length(kind)>4 && ui_text_w(kind+"...",.8)>kw)kind=string_copy(kind,1,string_length(kind)-1);kind+="...";}
        mv3_text(ui.x+ib+22,yy+(low ? 27 : 33),kind,on ? mv3_col("gold_light") : mv3_col("ink_soft"),.8);
        if(e.type=="orb" || low){}
        else if(variable_struct_exists(e,"variant"))mv3_text(ui.x+70,yy+50,spell_title(e.id)+"  -  Rang "+string(e.rank)+", Wahl "+string_upper(e.variant),on ? mv3_col("ivory") : mv3_col("ink"),.8);
        else if(e.id>0)mv3_text(ui.x+70,yy+50,"Stufe "+string(e.level)+" -> "+string(e.level+1)+(variable_struct_exists(e,"variants") ? "  Wahlrang" : "")+(e.level+1==6 ? "  Grosser Sprung" : ""),on ? mv3_col("ivory") : mv3_col("ink"),.8);
        var bcol=e.type=="orb" ? element_color(e.el,1) : (e.level>0 ? mv3_col("gold") : mv3_col("green")),btxt=e.type=="orb" ? mv3_col("ink") : (e.level>0 ? mv3_col("ink") : c_white);
        if(!(low && e.type!="orb"))mv3_rect(ui.x+ui.w-bw-12,yy+ui.row-(low ? 24 : 28),bw,18,bcol);
        if(!(low && e.type!="orb"))mv3_text(ui.x+ui.w-bw/2-12,yy+ui.row-(low ? 23 : 27),badge,btxt,.75,fa_center);
    }
    mv3_card(ui.tx,ui.ty,ui.tw,ui.bottom-ui.ty);
    if(array_length(global.spell_options)>0){var e=global.spell_options[global.selected_spell_index];if(e.type=="orb")spell_orb_detail_draw(e,ui.tx,ui.ty,ui.tw,ui.bottom-ui.ty);else if(variable_struct_exists(e,"variant"))spell_variant_detail_draw(e,ui.tx,ui.ty,ui.tw,ui.bottom-ui.ty);else if(e.id>0)spell_choice_detail_draw(e.id,e.level+1,ui.tx,ui.ty,ui.tw,ui.bottom-ui.ty);
        else if(variable_struct_exists(e,"rtext")){ // a gift: the equation of its reaction, the short line, what the gift does
            mv3_text(ui.tx+24,ui.ty+28,e.name,mv3_col("ink"),1.2);var ks=string_split(e.key,"_");mv3_rx_equation(real(ks[0]),real(ks[1]),ui.tx+24,ui.ty+72,mv3_col("ink"),.95);
            draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));ui_text_ext(ui.tx+24,ui.ty+102,e.rtext+"\n\nDiese Reaktion wird etwas staerker. Eine Gabe je Lauf, sie belegt keinen Platz.",19,(ui.tw-48)/.95,.95);}
        else mv3_text(ui.tx+24,ui.ty+28,e.name,mv3_col("ink"),1.2);}
    draw_set_color(c_white);draw_set_alpha(1);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
/// Icon of an orb card (K54): the ability as it will be (its Fassung or the form in the element's frame), or the icon
/// of the large node.
function spell_orb_icon(_o,_x,_y,_size) {
    if(_o.target=="node"){var d=talent_find(_o.node),ti=is_struct(d) ? tv3_icon(d) : -1;if(sprite_exists(ti))draw_sprite_stretched(ti,tv3_icon_frame(d),_x,_y,_size,_size);return;}
    spell_ui_icon(_o.pv.id,_x,_y,_size,true,_o.pv.fusion ? -2 : _o.el);
}
/// Details of an orb card (K54): what the target becomes, the role of the element or the equation of the fusion, and
/// that it lasts for this run.
function spell_orb_detail_draw(_o,_x,_y,_w,_h) {
    var el=_o.el,pv=_o.pv,tw=_w-48,yy=_y+20,ink=mv3_col("ink");
    mv3_rect(_x+20,yy,58,58,make_color_rgb(250,244,228));mv3_line_rect(_x+20,yy,58,58,mv3_col("gold"));spell_orb_icon(_o,_x+25,yy+5,48);mv3_elem_icon(el,_x+74,yy+54);
    mv3_text(_x+92,yy+2,pv.name,ink,1.3);
    var sub=_o.target=="node" ? "Grosser Knoten "+_o.name : spell_title(_o.id)+"  |  Stufe "+string(_o.level)+" / 9";
    mv3_text(_x+92,yy+34,(pv.fusion ? "Fusion  |  " : element_name(el)+"  |  ")+sub,mv3_col("ink_soft"),.9);
    yy+=70;draw_set_color(mv3_col("ink_soft"));draw_line(_x+20,yy,_x+_w-20,yy);yy+=12;
    var first=-1;
    if(pv.fusion){var E=_o.target=="node" ? talent_big_els(_o.node) : fm_els(_o.id);first=array_length(E)>0 ? E[0] : -1;}
    if(first>=0){mv3_rx_equation(first,el,_x+24,yy,ink,1);yy+=30;}
    var body=pv.text;
    if(pv.fusion)body+="\nJeder Treffer loest die Reaktion aus (je Gegner hoechstens alle 1,5 s).";
    else if(_o.target=="spell" && pv.id!=_o.id)body="Wird zu "+spell_title(pv.id)+".\n"+body;
    else body=element_role_text(el)+"\n"+body;
    if(_o.target=="node"){var d=talent_find(_o.node),nh=is_struct(d) ? array_length(d.hits) : 0;if(nh>0)body+="\nWirkt auf die Auto-Hits "+string(d.hits[0])+" bis "+string(d.hits[nh-1])+".";}
    body+="\n\nGilt bis zum Ende des Laufs.";
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(ink);ui_text_ext(_x+24,yy,body,19,tw/.95,.95);
}
/// Details of one offered ability on the ivory card: what it does, its values at the offered level, what the step adds.
function spell_choice_detail_draw(_sid,_level,_x,_y,_w,_h) {
    var d=GetSpellData(_sid);if(!is_struct(d))return;
    var lv=clamp(_level,1,9),tw=_w-48,yy=_y+20;
    mv3_rect(_x+20,yy,58,58,make_color_rgb(250,244,228));mv3_line_rect(_x+20,yy,58,58,mv3_col("gold"));spell_ui_icon(_sid,_x+25,yy+5,48);
    mv3_text(_x+92,yy+2,spell_title(_sid),mv3_col("ink"),1.35);
    mv3_text(_x+92,yy+34,(d.type==1 ? "Aktiv" : "Passiv")+"  |  Stufe "+string(lv)+" / 9",mv3_col("ink"),.95);
    for(var p=0;p<9;p++){draw_set_color(p<lv ? mv3_col("blue") : make_color_rgb(190,182,160));draw_circle(_x+_w-170+p*16,yy+44,5,false);if(p==lv-1){draw_set_color(mv3_col("gold"));draw_circle(_x+_w-170+p*16,yy+44,7,true);}}
    yy+=70;draw_set_color(mv3_col("ink_soft"));draw_line(_x+20,yy,_x+_w-20,yy);yy+=12;
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    var blocks=[["",d.desc],["Werte auf Stufe "+string(lv),spell_values_text(_sid,lv)]];
    // rank 6 is the big step (user order 01.12.2026); the Haki stage on rank 9 is gone since 05.12.2026
    if(lv==6 && d.type==1)array_push(blocks,["Grosser Sprung (Rang 6)","Ab jetzt wirkt die Faehigkeit viel staerker auf Gruppen: siehe Beschreibung. Bosse nehmen je Wirken den gewohnten Schaden."]);
    if(lv>1)array_push(blocks,["Dieser Schritt",spell_upgrade_v2(_sid,lv-1)]);
    for(var i=0;i<array_length(blocks);i++) {
        if(yy>_y+_h-60)break;
        if(blocks[i][0]!=""){mv3_ribbon(_x+20,yy,min(280,tw),blocks[i][0],22);yy+=30;}
        draw_set_color(mv3_col("ink"));ui_text_ext(_x+24,yy,blocks[i][1],19,tw/.95,.95);
        yy+=ui_text_ext_h(blocks[i][1],19,tw/.95,.95)+16;
    }
}
/// Card of a fusion (spells tab; user 03.12.2026, since 08.12.2026 the new ability: "nach der Fusion zeigt die Karte nur
/// die neue Faehigkeit"): the icon with its two elements, the name of its reaction, the equation and its short line;
/// below, small, the origin. Since K54 (10.12.2026) a fusion is one ability with a second element orb; pointing at the
/// origin shows the ability's own card.
function spell_fusion_detail_draw(_sid,_x,_y,_w,_h) {
    var T=spell_fusion_lines(_sid),yy=_y+18,tw=_w-48,tip=false;
    mv3_rect(_x+20,yy,58,58,make_color_rgb(250,244,228));mv3_line_rect(_x+20,yy,58,58,mv3_col("gold"));spell_fusion_icon(_sid,_x+25,yy+5,48);
    mv3_text(_x+92,yy+2,T.name,mv3_col("ink"),1.3);mv3_text(_x+92,yy+34,"Fusion  |  Stufe "+string(max(1,spell_level(_sid)))+" / 9",mv3_col("ink_soft"),.9);yy+=78;
    if(T.ea>=0 && T.eb>=0){mv3_rx_equation(T.ea,T.eb,_x+24,yy,mv3_col("ink"),1);yy+=28;}
    if(T.text!=""){draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));ui_text_ext(_x+24,yy,T.text+"\nJeder Treffer loest die Reaktion aus (je Gegner hoechstens alle 1,5 s).",19,tw/.95,.95);yy+=ui_text_ext_h(T.text+"\nJeder Treffer loest die Reaktion aus (je Gegner hoechstens alle 1,5 s).",19,tw/.95,.95)+18;}
    mv3_text(_x+24,yy,"Herkunft",mv3_col("ink_soft"),.72);yy+=20;
    var rw=min(tw,280),hot=mv3_hover(_x+22,yy-2,rw,26);if(hot){tip=true;mv3_rect(_x+22,yy-2,rw,26,make_color_rgb(226,214,184));}
    spell_ui_icon(_sid,_x+24,yy,22,true);mv3_text(_x+52,yy+3,T.origin,mv3_col("ink_soft"),.78);
    draw_set_color(c_white);
    if(tip){var gw=display_get_gui_width(),gh=display_get_gui_height(),w=min(380,gw-16);spell_detail_draw(_sid,max(1,spell_level(_sid)),clamp(ui_mx()+16,8,gw-w-8),min(ui_my()+12,gh-120),w,gh-8,false,true);}
}
