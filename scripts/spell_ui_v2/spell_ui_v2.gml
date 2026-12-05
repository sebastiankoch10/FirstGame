/// List tiles and the detail component are deliberately separate; no statistics inside the list.
function spell_values_text(_sid,_level) {
    var d=GetSpellData(_sid),v=spell_values(_sid,_level),lv=v.level;
    if(d.type==2)return pv3_values_text(_sid,lv);
    var text=(_sid==SPELL.GRAVITY ? "Schaden pro Puls" : "Schaden pro Treffer")+": "+string(v.damage);
    text+="\nAbklingzeit: "+string_format(v.cooldown/room_speed,0,2)+" Sekunden";
    if(_sid==103)text+="\nKettenziele: "+string(v.chain_targets)+" | Sprungweite: "+string(v.chain_range);
    else if(_sid==SPELL.FIREBALL)text+="\nProjektile: "+string(v.count)+" | Reichweite: "+string(v.range);
    else if(_sid==SPELL.STARFALL)text+="\nEinschlaege: "+string(v.stages);
    if(v.radius>0)text+="\nEffektradius: "+string(round(v.radius))+" Pixel";
    if(_sid==SPELL.GRAVITY)text+="\nWirkdauer: "+string_format(v.duration,0,1)+" Sekunden";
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
function spell_detail_draw(_sid,_level,_x,_y,_width,_bottom,_offer=false) {
    var d=GetSpellData(_sid);if(!is_struct(d))return;
    var color=spell_type_color(_sid),lv=clamp(_level,1,9),stats=run_stats_get(_sid);
    var body=d.desc+"\n\n"+spell_values_text(_sid,lv);
    // a fusion names both abilities (user 04.12.2026: the HUD showed only the first), with elements and reaction
    var fp=_offer ? 0 : spell_fused_partner(_sid),title=spell_title(_sid);
    if(fp>0){var T=spell_fusion_lines(_sid,fp),dp=GetSpellData(fp);title=spell_title(_sid)+" + "+spell_title(fp);
        body=T.elements+(T.reaction!="" ? "\n"+T.reaction : "")+"\n\n"+spell_title(_sid)+": "+d.desc+"\n"+spell_title(fp)+": "+(is_struct(dp) ? dp.desc : "")+"\n\n"+spell_values_text(_sid,lv);}
    // the chosen choice ranks (user 04.12.2026), of both abilities of a fusion
    if(!_offer){var vl=spell_variant_lines(_sid);if(fp>0){var vp=spell_variant_lines(fp);if(vp!="")vl+=(vl=="" ? "" : "\n")+spell_title(fp)+": "+string_replace_all(vp,"\n","\n"+spell_title(fp)+": ");}
        if(vl!="")body+="\n\nGEWAEHLT\n"+vl;}
    if(!_offer) {
        body+="\n\nAKTUELLER RUN\nGesamtschaden: "+string_format(stats.damage,0,1);
        body+="\nGesamtheilung: "+string_format(stats.healing,0,1);
        body+="\nTreffer: "+string(stats.hits)+"\nAusloesungen: "+string(stats.casts);
        if(stats.dot_damage>0)body+="\nDavon Statusschaden: "+string_format(stats.dot_damage,0,1);
        if(stats.blocked>0)body+="\nVerhinderter Schaden: "+string_format(stats.blocked,0,1);
    }
    if(lv<9)body+="\n\nNAECHSTE STUFE\n"+spell_upgrade_v2(_sid,lv);else body+="\n\nMaximal ausgebaut";
    var tw=_width-28,body_height=string_height_ext(body,18,tw),scale=min(1,(_bottom-_y-108)/max(1,body_height));
    var height=min(_bottom-_y,108+body_height*scale);
    spell_ui_panel(_x,_y,_width,height,false);draw_set_color(color);draw_rectangle(_x,_y,_x+_width,_y+height,true);
    if(fp>0)spell_fusion_icon(_sid,fp,_x+12,_y+12,36);else spell_ui_icon(_sid,_x+12,_y+12,36);draw_set_color(color);
    draw_text_ext_transformed(_x+58,_y+10,title,18,(_width-70)/max(.75,scale),max(.75,scale),max(.75,scale),0);
    draw_text_transformed(_x+58,_y+36,(fp>0 ? "FUSION" : (d.type==1 ? "AKTIV" : "PASSIV"))+" | Stufe "+string(lv)+" / 9",.82,.82,0);
    draw_upgrade_orbs(_x+18,_y+76,lv,12,color);
    draw_set_color(c_white);draw_text_ext_transformed(_x+14,_y+96,body,18,tw/max(.1,scale),scale,scale,0);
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
    mv3_ribbon(ui.x+2,24,rw,vpick ? "Wahlrang" : (global.levelup_active ? "Stufenaufstieg" : "Truhenfund"),30);
    mv3_text(ui.x+rw+20,30,pad_hint("Waehle eine Faehigkeit mit einem frischen Mausklick.","Waehle mit dem Steuerkreuz, bestaetige mit A."),mv3_col("ivory"),.9);
    if(global.levelup_active){var lg=level_growth_step();mv3_text(ui.x+6,66,"Stufe "+string(global.current_level)+":  +"+string_format(lg.power,0,2)+" Power,  +"+string_format(lg.hp,0,1)+" Leben,  +"+string_format(lg.haste*100,0,1)+"% Waffentempo",mv3_col("gold_light"),.85);}
    for(var i=0;i<array_length(global.spell_options);i++) {
        var e=global.spell_options[i],yy=ui.y+i*(ui.row+ui.gap),on=i==global.selected_spell_index;
        mv3_card(ui.x,yy,ui.w,ui.row);
        if(on){mv3_rect(ui.x+4,yy+4,ui.w-8,ui.row-8,mv3_col("blue"));mv3_line_rect(ui.x+4,yy+4,ui.w-8,ui.row-8,mv3_col("gold_light"));}
        mv3_rect(ui.x+12,yy+12,48,48,make_color_rgb(250,244,228));mv3_line_rect(ui.x+12,yy+12,48,48,mv3_col("gold"));if(e.type=="fusion")spell_fusion_icon(e.fa,e.fb,ui.x+16,yy+16,40);else spell_ui_icon(e.id,ui.x+16,yy+16,40);
        draw_set_color(on ? c_white : mv3_col("ink"));draw_text_ext_transformed(ui.x+70,yy+9,e.name,18,(ui.w-84)/.95,.95,.95,0);
        var kind=e.type=="active" ? "Aktiv" : (e.type=="passive" ? "Passiv" : (e.type=="fusion" ? "Fusion, ein Platz wird frei" : (e.type=="duo" ? "Gabe, einmal je Lauf, ohne Platz" : "Vollstaendig"))),badge=spell_choice_badge(e),bw=string_width(badge)*.75+14;
        mv3_text(ui.x+70,yy+33,kind,on ? mv3_col("gold_light") : mv3_col("ink_soft"),.8);
        if(variable_struct_exists(e,"variant"))mv3_text(ui.x+70,yy+50,spell_title(e.id)+"  -  Rang "+string(e.rank)+", Wahl "+string_upper(e.variant),on ? mv3_col("ivory") : mv3_col("ink"),.8);
        else if(e.id>0)mv3_text(ui.x+70,yy+50,"Stufe "+string(e.level)+" -> "+string(e.level+1)+(variable_struct_exists(e,"variants") ? "  Wahlrang" : "")+(e.level+1==6 ? "  Grosser Sprung" : ""),on ? mv3_col("ivory") : mv3_col("ink"),.8);
        mv3_rect(ui.x+ui.w-bw-12,yy+ui.row-28,bw,18,e.level>0 ? mv3_col("gold") : mv3_col("green"));mv3_text(ui.x+ui.w-bw/2-12,yy+ui.row-26,badge,e.level>0 ? mv3_col("ink") : c_white,.75,fa_center);
    }
    mv3_card(ui.tx,ui.ty,ui.tw,ui.bottom-ui.ty);
    if(array_length(global.spell_options)>0){var e=global.spell_options[global.selected_spell_index];if(variable_struct_exists(e,"variant"))spell_variant_detail_draw(e,ui.tx,ui.ty,ui.tw,ui.bottom-ui.ty);else if(e.id>0)spell_choice_detail_draw(e.id,e.level+1,ui.tx,ui.ty,ui.tw,ui.bottom-ui.ty);
        else if(e.type=="fusion")spell_fusion_detail_draw(e.fa,e.fb,ui.tx,ui.ty,ui.tw,ui.bottom-ui.ty);
        else if(variable_struct_exists(e,"rtext")){mv3_text(ui.tx+24,ui.ty+28,e.name,mv3_col("ink"),1.2);mv3_ribbon(ui.tx+20,ui.ty+70,min(320,ui.tw-40),"Reaktion: "+e.rname,22);draw_set_color(mv3_col("ink"));draw_text_ext_transformed(ui.tx+24,ui.ty+104,e.rtext+(e.type=="fusion" ? "\n\nBeide Zauber teilen sich einen Platz, wirken weiter wie bisher und loesen ihre Reaktion selbst aus, ohne Waffe." : "\n\nDiese Reaktion wird etwas staerker. Eine Gabe je Lauf, sie belegt keinen Platz."),19,(ui.tw-48)/.95,.95,.95,0);}
        else mv3_text(ui.tx+24,ui.ty+28,e.name,mv3_col("ink"),1.2);}
    draw_set_color(c_white);draw_set_alpha(1);draw_set_halign(fa_left);draw_set_valign(fa_top);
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
        draw_set_color(mv3_col("ink"));draw_text_ext_transformed(_x+24,yy,blocks[i][1],19,tw/.95,.95,.95,0);
        yy+=string_height_ext(blocks[i][1],19,tw/.95)*.95+16;
    }
}
/// Card of a fusion (level-up and spells tab, user 03.12.2026): the joined icon, where it comes from (both abilities
/// with their icons), both elements and the reaction it sets off by itself.
function spell_fusion_detail_draw(_a,_b,_x,_y,_w,_h) {
    var T=spell_fusion_lines(_a,_b),yy=_y+18,tw=_w-48;
    mv3_rect(_x+20,yy,58,58,make_color_rgb(250,244,228));mv3_line_rect(_x+20,yy,58,58,mv3_col("gold"));spell_fusion_icon(_a,_b,_x+25,yy+5,48);
    mv3_text(_x+92,yy+2,"Fusion",mv3_col("ink"),1.3);mv3_text(_x+92,yy+34,T.origin,mv3_col("ink_soft"),.9);yy+=74;
    for(var k=0;k<2;k++){var sid=k==0 ? _a : _b,el=rx_spell_element(sid);
        mv3_rect(_x+24,yy,30,30,make_color_rgb(250,244,228));mv3_line_rect(_x+24,yy,30,30,mv3_col("ivory_dark"));spell_ui_icon(sid,_x+26,yy+2,26,true);
        mv3_text(_x+62,yy+2,spell_title(sid),mv3_col("ink"),.9);
        if(el>=0){draw_set_color(element_color(el,1));draw_circle(_x+68,yy+22,4,false);mv3_text(_x+78,yy+15,element_name(el),mv3_col("ink_soft"),.8);}
        yy+=38;}
    if(T.reaction!=""){mv3_ribbon(_x+20,yy+4,min(320,_w-40),"Reaktion",22);yy+=36;draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));draw_text_ext_transformed(_x+24,yy,T.reaction,19,tw/.95,.95,.95,0);yy+=string_height_ext(T.reaction,19,tw/.95)*.95+12;}
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink_soft"));draw_text_ext_transformed(_x+24,yy,T.rule,19,tw/.9,.9,.9,0);
    draw_set_color(c_white);
}
