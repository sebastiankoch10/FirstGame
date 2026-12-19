/// List tiles and the detail component are deliberately separate; no statistics inside the list.
function spell_values_text(_sid,_level) {
    var d=GetSpellData(_sid),v=spell_values(_sid,_level),lv=v.level;
    if(d.type==2)return pv3_values_text(_sid,lv)+fm_values_text(_sid,v);
    var text=(_sid==SPELL.GRAVITY ? "Schaden pro Puls" : "Schaden pro Treffer")+": "+string(v.damage);
    text+="\nAbklingzeit: "+uk_num(v.cooldown/room_speed,2)+" Sekunden";
    if(_sid==103)text+="\nKettenziele: "+string(v.chain_targets)+" | Sprungweite: "+string(v.chain_range);
    else if(_sid==SPELL.FIREBALL)text+="\nProjektile: "+string(v.count)+" | Reichweite: "+string(v.range);
    else if(_sid==SPELL.STARFALL)text+="\nEinschlaege: "+string(v.stages);
    if(v.radius>0)text+="\nEffektradius: "+string(round(v.radius))+" Pixel";
    if(_sid==SPELL.GRAVITY)text+="\nWirkdauer: "+uk_num(v.duration,1)+" Sekunden";
    text+=fm_values_text(_sid,v); // K54 forms (scripts/forms)
    return text;
}
function spell_upgrade_v2(_sid,_level) {
    var d=GetSpellData(_sid),a=spell_values(_sid,_level),b=spell_values(_sid,_level+1);
    if(d.type==2)return spell_values_text(_sid,_level+1);
    var text="Trefferschaden +"+string(b.damage-a.damage);
    if(b.cooldown<a.cooldown)text+=" | Abklingzeit kuerzer";
    if(b.radius>a.radius)text+="\nRadius +"+uk_num(b.radius-a.radius,1);
    if(b.chain_targets>a.chain_targets)text+=" | Ein weiterer Kettensprung";
    if(b.stages>a.stages && _sid==SPELL.STARFALL)text+=" | Ein weiterer Einschlag";
    return text;
}
/// _single: the ability alone, also when it carries a fusion (the origin rows of a fusion card show each old ability).
function spell_detail_draw(_sid,_level,_x,_y,_width,_bottom,_offer=false,_single=false) {
    var d=GetSpellData(_sid);if(!is_struct(d))return;
    var color=spell_type_color(_sid),lv=clamp(_level,1,9),stats=run_stats_get(_sid),fpz=spell_fused_partner(_sid);
    if(fpz>0){var o=run_stats_get(fpz);stats={damage:stats.damage+o.damage,healing:stats.healing+o.healing,hits:stats.hits+o.hits,casts:stats.casts+o.casts,dot_damage:stats.dot_damage+o.dot_damage,blocked:stats.blocked+o.blocked};} // a fusion counts both its abilities (K70)
    var body=d.desc+"\n\n"+spell_values_text(_sid,lv);
    // a fusion is the new ability (user 08.12.2026): the name and short line of its reaction (the equation is drawn above
    // the body), the two old abilities only as origin; until 08.12. both names, elements and both descriptions
    var fp=(_offer || _single) ? 0 : spell_fused_partner(_sid),fu=fp>0,title=spell_title(_sid),T=undefined;
    if(fu){T=spell_fusion_lines(_sid);title=T.name;body=T.text+"\n"+T.origin;}
    // the chosen choice ranks (user 04.12.2026), of both abilities of a fusion
    if(!_offer){var vl=spell_variant_lines(_sid);if(fu){var vp=spell_variant_lines(fp);if(vl!="")vl=spell_title(_sid)+": "+string_replace_all(vl,"\n","\n"+spell_title(_sid)+": ");if(vp!="")vl+=(vl=="" ? "" : "\n")+spell_title(fp)+": "+string_replace_all(vp,"\n","\n"+spell_title(fp)+": ");}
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
    mv3_panel(_x,_y,_width,height,false);draw_set_color(color);draw_rectangle(_x,_y,_x+_width,_y+height,true);
    if(fu)spell_fusion_icon(_sid,_x+12,_y+12,36);else spell_ui_icon(_sid,_x+12,_y+12,36,_single);draw_set_color(color);
    ui_text_ext(_x+58,_y+10,title,18,_width-70,1);
    ui_text(_x+58,_y+36,(fu ? "FUSION" : (d.type==1 ? "AKTIV" : "PASSIV"))+" | Stufe "+string(lv)+" / 9",.82);
    draw_upgrade_orbs(_x+18,_y+76,lv,12,color);
    if(eq>0)mv3_rx_equation(T.ea,T.eb,_x+14,_y+96,c_white,.9);
    draw_set_color(c_white);ui_text_ext(_x+14,_y+96+eq,body,18,tw/scale,scale);
    draw_set_color(c_white);draw_set_alpha(1);
}
/// Level-up and chest choice (K75, concept C, user 18.12.2026): over the blurred, darkened game (uk_backdrop) a badge
/// with the level, the title and what the level gives; the offers as cards side by side (icon in its element, name,
/// kind, form and element, the nine ranks with the next one lit, the text, the values before and after); the chosen
/// card grows a little, framed in amber with the button. Below the build, at the bottom the keys. Geometry:
/// spell_choice_cards (the input clicks the same cards, spell_choice_hit).
function spell_choices_draw() {
    var O=global.spell_options,n=array_length(O),C=spell_choice_cards(),sel=clamp(global.selected_spell_index,0,max(0,n-1));
    var vpick=n>0 && variable_struct_exists(O[0],"variant");
    uk_begin();
    uk_fade(0,0,UK_W,300,c_black,.35,0);uk_fade(0,UK_H-260,UK_W,260,c_black,0,.4);
    // header: the badge, the title, what the level gives
    var badge=vpick ? "WAHLRANG" : (global.levelup_active ? "STUFE "+string(global.current_level) : "TRUHE"),bw=uk_text_w(badge,UKF_HEAD,21,.08)+28;
    uk_rect(960-bw*.5,64,bw,34,9,UK_AC,1);uk_textm(960,81,badge,UKF_HEAD,21,UK_INK,1,1,.08);
    uk_textm_sh(960,141,vpick ? "WAEHLE EINE VERAENDERUNG" : (n==1 && O[0].type=="info" ? "BUILD VOLLSTAENDIG" : "WAEHLE EINE FAEHIGKEIT"),UKF_HEAD,58,UK_TX,1,1,.04);
    var G=[];
    if(vpick){var e=O[0];array_push(G,(variable_struct_exists(e,"vrow") ? "Fusion "+e.rname : spell_title(e.id))+" - Wahlrang "+string(e.rank),"Die Wahl gilt fuer den Rest des Laufs");}
    else if(global.levelup_active){var lg=level_growth_step();G=["+"+uk_num(lg.power,2)+" Power","+"+uk_num(lg.hp,1)+" Leben","+"+uk_num(lg.haste*100,1)+" % Waffentempo"];}
    var gw=0;for(var i=0;i<array_length(G);i++)gw+=uk_chip_w(G[i],30,16,.06)+(i>0 ? 10 : 0);
    var gx=960-gw*.5;for(var i=0;i<array_length(G);i++)gx+=uk_chip(gx,184,G[i],UK_TX2,c_white,.08,30,16,.06)+10;
    // the cards, the chosen one last (it lies over its neighbours)
    for(var i=0;i<n;i++)if(i!=sel)spell_choice_card_draw(O[i],C.x0+i*(C.cw+C.gap),C.y0,C.cw,C.h,false,i);
    if(n>0)spell_choice_card_draw(O[sel],C.x0+sel*(C.cw+C.gap),C.y0,C.cw,C.h,true,sel);
    spell_choice_build_draw(C.y0+C.h+58);
    var keys=[];for(var i=0;i<min(n,9);i++)array_push(keys,string(i+1));
    uk_hints(960,UK_H-54,pad_in_use() ? [[["<",">"],"Karte wechseln"],[["A"],"Waehlen"]] : [[keys,"Direkt waehlen"],[["<",">"],"Karte wechseln"],[["Enter"],"Waehlen"]],1);
    spell_reroll_draw();
    uk_end();
}
/// K76: the button "Neu wuerfeln" bottom right of the level-up, in kit pixels (tests point at it).
function spell_reroll_rect() {return {x:UK_W-72-300,y:UK_H-80,w:300,h:52};}
function spell_reroll_hit() {var r=spell_reroll_rect();return uk_in(r.x,r.y,r.w,r.h);}
/// Its key, the word and the draws left of three; dim once they are used up. Only in the level-up (spell_reroll_can).
function spell_reroll_draw() {
    if(!global.levelup_active)return;
    var O=global.spell_options;if(array_length(O)==0 || variable_struct_exists(O[0],"variant") || O[0][$ "type"]=="info")return;
    var r=spell_reroll_rect(),left=spell_reroll_left(),on=left>0,a=on ? 1 : .4;
    if(on)uk_button(r.x,r.y,r.w,r.h,"",spell_reroll_hit() ? 1 : 0);else uk_panel(r.x,r.y,r.w,r.h,10,c_white,.04,1,c_white,.08);
    var kw=uk_key(r.x+16,r.y+14,pad_in_use() ? "Y" : "R",a);
    uk_textm(r.x+16+kw+12,r.y+r.h*.5,"NEU WUERFELN",UKF_HEAD,20,UK_TX,a,0,.12);
    uk_textm(r.x+r.w-20,r.y+r.h*.5,string(left)+" / "+string(REROLL_PER_RUN),UKF_HEAD,20,on ? UK_AC : UK_MU,a,2,.06);
}
/// Geometry of the choice cards in kit pixels: n cards side by side, centred.
function spell_choice_cards() {
    var n=max(1,array_length(global.spell_options)),gap=n>3 ? 24 : 36,cw=min(410,(1800-(n-1)*gap)/n);
    return {n:n,cw:cw,gap:gap,x0:960-(n*cw+(n-1)*gap)*.5,y0:256,h:580};
}
/// Card _i in GUI units {x, y, w, h} (the tests point at it).
function spell_choice_rect(_i) {
    var C=spell_choice_cards(),M=uk_map();
    return {x:M.x+(C.x0+_i*(C.cw+C.gap))*M.sx,y:M.y+C.y0*M.sy,w:C.cw*M.sx,h:C.h*M.sy};
}
/// The card under the pointer, or -1.
function spell_choice_hit() {
    var C=spell_choice_cards();
    for(var i=0;i<array_length(global.spell_options);i++)if(uk_in(C.x0+i*(C.cw+C.gap),C.y0,C.cw,C.h))return i;
    return -1;
}
/// What one offer shows: its icon (ability or the pair of a fusion), elements, name, chips, the rank step, the text and
/// the value rows [label, before, after].
function spell_choice_card(_e) {
    var C={sid:-1,fa:-1,fb:-1,el:-1,el2:-1,name:_e.name,chips:[],from:-1,to:-1,line:"",wahl:false,text:"",stats:[],neu:false};
    if(_e.type=="info"){C.sid=-2;C.chips=["MAXIMUM"];C.from=9;C.to=9;C.line="Rang 9";C.text="Alle Faehigkeiten sind ausgebaut.";return C;}
    if(_e.type=="duo"){var ks=string_split(_e.key,"_");C.el=real(ks[0]);C.el2=real(ks[1]);C.chips=["GABE"];C.line="Einmal je Lauf - ohne Platz";
        C.text=_e.rtext+"\n\nDiese Reaktion wird etwas staerker.";return C;}
    var vp=variable_struct_exists(_e,"variant"),fus=_e.type=="fusion" || _e.type=="fusionrank" || (vp && variable_struct_exists(_e,"vrow"));
    if(fus){C.fa=_e.fa;C.fb=_e.fb;C.el=rx_spell_element(_e.fa);C.el2=rx_spell_element(_e.fb);}else{C.sid=_e.id;C.el=fm_el(_e.id);}
    if(vp){ // one change of a choice rank
        C.chips=["WAHL "+string_upper(_e.variant)];C.from=_e.rank-1;C.to=_e.rank;C.wahl=true;
        C.line="Wahlrang "+string(_e.rank)+(_e.rank==6 && !fus ? " - Grosser Sprung" : "");
        C.text=_e.vtext;array_push(C.chips,string_upper(fus ? "Fusion "+_e.rname : spell_title(_e.id)));return C;}
    if(_e.type=="fusion"){var T=spell_fusion_pair_lines(_e.fa,_e.fb);C.name=T.name;C.chips=["FUSION"];C.from=0;C.to=1;C.neu=true;C.line="Neue Fusion";
        C.text=T.text+"\n\nAus "+spell_title(_e.fa)+" und "+spell_title(_e.fb)+".";return C;}
    if(_e.type=="fusionrank"){C.name=_e.rname;C.chips=["FUSION"];C.from=_e.level;C.to=_e.level+1;C.wahl=variable_struct_exists(_e,"variants");
        C.line="Rang "+string(C.from)+" -> "+string(C.to)+(C.wahl ? " - Wahlrang" : "");C.text=fmc_fusion_card_text(_e);return C;}
    var d=GetSpellData(_e.id);if(!is_struct(d))return C;
    C.name=spell_title(_e.id);C.from=_e.level;C.to=_e.level+1;C.neu=_e.level==0;C.wahl=variable_struct_exists(_e,"variants");
    C.chips=[d.type==1 ? "AKTIV" : "PASSIV"];var f=fm_form_of(_e.id);if(f>0)array_push(C.chips,f==_e.id ? "FORM" : string_upper(spell_title(f)));
    C.line=(C.neu ? "Neue Faehigkeit" : "Rang "+string(C.from)+" -> "+string(C.to))+(C.to==6 && d.type==1 ? " - Grosser Sprung" : "")+(C.wahl ? " - Wahlrang" : "");
    C.text=d.desc;C.stats=spell_choice_rows(_e.id,C.from,C.to);
    return C;
}
/// Value rows of ability _sid from rank _a to rank _b, the changed ones first; a line without "label: value" keeps its
/// whole text as the label.
function spell_choice_rows(_sid,_a,_b) {
    var nw=spell_choice_pairs(spell_values_text(_sid,_b)),od=_a>0 ? spell_choice_pairs(spell_values_text(_sid,_a)) : [],ch=[],same=[];
    for(var i=0;i<array_length(nw);i++){
        var o="",seen=false;for(var k=0;k<array_length(od);k++)if(od[k][0]==nw[i][0]){o=od[k][1];seen=true;break;}
        if(_a>0 && (!seen || o!=nw[i][1]))array_push(ch,[nw[i][0],nw[i][1]=="" ? "" : o,nw[i][1]]);else array_push(same,[nw[i][0],"",nw[i][1]]);}
    return array_concat(ch,same);
}
/// "Label: value" lines (also "a: 1 | b: 2") as [label, value]; " Sekunden" becomes " s", a point a comma.
function spell_choice_pairs(_t) {
    var R=[],L=string_split(_t,"\n");
    for(var i=0;i<array_length(L);i++){var P=string_split(L[i]," | ");
        for(var k=0;k<array_length(P);k++){var s=string_trim(P[k]);if(s=="")continue;
            var c=string_pos(": ",s),v=c>0 ? string_delete(s,1,c+1) : "";
            v=spell_choice_dec(string_replace_all(v," Sekunden"," s"));
            array_push(R,[c>0 ? string_copy(s,1,c-1) : s,v]);}}
    return R;
}
/// Decimal comma: only a point between two digits becomes a comma, sentences keep their full stops.
function spell_choice_dec(_v) {
    var o="",n=string_length(_v);
    for(var i=1;i<=n;i++){var ch=string_char_at(_v,i);
        if(ch=="." && i>1 && i<n && string_digits(string_char_at(_v,i-1))!="" && string_digits(string_char_at(_v,i+1))!="")ch=",";
        o+=ch;}
    return o;
}
/// Icon of ability _sid (or of the fusion pair _fa, _fb) in a box with rounded corners.
function spell_choice_icon(_sid,_x,_y,_s,_r,_fa=-1,_fb=-1) {
    if(_fa>0 || (_sid>0 && spell_is_fusion(_sid))){uk_mask_begin(_x,_y,_s,_s,_r);if(_fa>0)spell_fusion_pair_icon(_fa,_fb,_x,_y,_s);else spell_fusion_icon(_sid,_x,_y,_s);uk_mask_end();return;}
    if(_sid==-2){uk_mask_begin(_x,_y,_s,_s,_r);spell_ui_icon(-2,_x,_y,_s);uk_mask_end();return;}
    var src=spell_icon_source(_sid);if(is_array(src))uk_icon(src[0],src[1],_x,_y,_s,_r);
}
/// Text with "->" drawn as arrows. Returns the width.
function spell_choice_arrows(_x,_y,_t,_face,_px,_c,_tr) {
    var P=string_split(_t," -> "),xx=_x;
    for(var i=0;i<array_length(P);i++){
        if(i>0){uk_arrow(xx+_px*.55,_y+uk_faces()[_face].cap*_px*.5,0,_px*.6,_c,1,1.6);xx+=_px*1.1;}
        xx+=uk_text(xx,_y,P[i],_face,_px,_c,1,0,_tr);}
    return xx-_x;
}
/// One card at _x, _y (_w x _h); _sel: the chosen one (larger, amber frame, the button).
function spell_choice_card_draw(_e,_x,_y,_w,_h,_sel,_i) {
    var C=spell_choice_card(_e),col=uk_elem_col(C.el),M0=matrix_get(matrix_world);
    if(_sel){var cx=_x+_w*.5,cy=_y+_h*.5,k=1.035;
        matrix_set(matrix_world,matrix_multiply(matrix_multiply(matrix_multiply(matrix_build(-cx,-cy,0,0,0,0,1,1,1),matrix_build(0,0,0,0,0,0,k,k,1)),matrix_build(cx,cy,0,0,0,0,1,1,1)),M0));}
    uk_shadow(_x,_y+20,_w,_h,16,30,c_black,_sel ? .6 : .5);
    if(_sel)uk_frame(_x-6,_y-6,_w+12,_h+12,22,6,UK_AC,.12);
    uk_panel(_x,_y,_w,_h,16,_sel ? uk_hex($161A23) : uk_hex($0F1219),_sel ? .97 : .93,_sel ? 2 : 1,_sel ? UK_AC : c_white,_sel ? 1 : .09);
    uk_grad(_x+1,_y+1,_w-2,170,15,col,.15,col,0);
    uk_rect(_x+6,_y,_w-12,5,2.5,col,1);
    // icon in its element
    var ix=_x+30,iy=_y+34;
    uk_shadow(ix,iy+8,96,96,14,12,col,.33);uk_rect(ix,iy,96,96,14,uk_hex($0B0D12),1);
    if(C.sid==-1 && C.fa<0){
        uk_glyph(C.el,ix+27,iy+30,29,col);uk_glyph(C.el2,ix+69,iy+30,29,uk_elem_col(C.el2));
        mv3_rx_symbol(C.el,C.el2,ix+48,iy+68,true);
    }
    else spell_choice_icon(C.sid,ix,iy,96,14,C.fa,C.fb);
    uk_frame(ix-2,iy-2,100,100,16,2,col,1);
    if(C.neu){var nw=uk_text_w("NEU",UKF_HEAD,15,.12)+20;uk_rect(_x+_w-22-nw,_y+24,nw,26,7,UK_UP,1);uk_textm(_x+_w-22-nw*.5,_y+37,"NEU",UKF_HEAD,15,uk_hex($0C1A12),1,1,.12);}
    if(C.fa>0){
        uk_rect(ix+67,iy+67,34,34,9,uk_hex($0B0D12),1);
        mv3_rx_symbol(C.el,C.el2,ix+84,iy+84,true);
    }
    // name, chips
    var tx=_x+146,tw=_w-176-(C.neu ? 54 : 0),nm=string_upper(C.name),px=36;
    while(px>26 && uk_para_h(nm,UKF_HEAD,px,px*1.06,tw)>px*1.06*2.2)px-=2;
    var yy=_y+40+uk_para(tx,_y+40,nm,UKF_HEAD,px,px*1.06,tw,UK_TX,1)+10;
    var cx2=tx;
    if(C.fa>0){draw_sprite_ext(spr_uk_reaction_16,21,round(cx2+8),round(yy+13),1,1,0,UK_GOLD_HI,1);cx2+=22;}
    for(var k=0;k<array_length(C.chips);k++){var cw=uk_chip_w(C.chips[k]);if(cx2+cw>_x+_w-24 && cx2>tx){cx2=tx;yy+=34;}cx2+=uk_chip(cx2,yy,C.chips[k])+8;}
    yy+=34;
    var E=[C.el,C.el2];
    for(var k=0;k<2;k++)if(E[k]>=0 && (k==0 || E[1]!=E[0])){var ec=uk_elem_col(E[k]),en=string_upper(element_name(E[k])),ew=uk_text_w(en,UKF_LABEL,14,.09)+41;
        var ex=k==0 ? tx : tx+uk_text_w(string_upper(element_name(E[0])),UKF_LABEL,14,.09)+49;
        uk_rect(ex,yy,ew,26,13,ec,.13);uk_glyph(E[k],ex+17,yy+13,15,ec);uk_textm(ex+31,yy+13,en,UKF_LABEL,14,ec,1,0,.09);}
    // the nine ranks: the reached ones white, the next one in the element's colour; every third carries a dot
    var sy=_y+178;
    if(C.from>=0)for(var r=1;r<=9;r++){var sx=_x+30+(r-1)*35,on=r<=C.from,nx=r==C.to && C.to>C.from;
        if(nx)uk_shadow(sx,sy,30,6,3,6,col,.8);
        uk_rect(sx,sy,30,6,3,on ? UK_TX : (nx ? col : c_white),on || nx ? 1 : .14);
        if(r mod 3==0)uk_rect(sx+12,sy-9,6,6,3,on ? UK_TX : (nx ? col : c_white),on || nx ? 1 : .35);}
    spell_choice_arrows(_x+30,sy+(C.from>=0 ? 20 : 0),string_upper(C.line),UKF_LABEL,16,C.wahl ? UK_AC : uk_hex($D7DCE5),.1);
    // values at the bottom, the text above them in the size that fits
    // a value that does not fit its row (a sentence, not a number) goes into the text instead of being cut
    var rows=[],txt=C.text,av=_w-60;
    for(var k=0;k<array_length(C.stats);k++){var R=C.stats[k];
        if(R[2]!="" && min(uk_text_w(R[0],UKF_BODY,18),av*.42)+24+uk_text_w(R[2],UKF_BOLD,18)>av)txt+=(txt=="" ? "" : "\n")+R[0]+": "+R[2];
        else array_push(rows,R);}
    var bot=_y+_h-(_sel ? 84 : 76),top=_y+248,nr=min(array_length(rows),4),rh=40,fs=[19,17,15],fl=[27,24,21],f=0;
    while(true){var avail=bot-nr*rh-12-top;while(f<2 && uk_para_h(txt,UKF_BODY,fs[f],fl[f],av)>avail)f++;
        if(uk_para_h(txt,UKF_BODY,fs[f],fl[f],av)<=avail || nr<=1)break;nr--;f=0;}
    uk_para(_x+30,top,txt,UKF_BODY,fs[f],fl[f],av,uk_hex($D0D6DF),1);
    for(var k=0;k<nr;k++){var ry=bot-(nr-k)*rh,R=rows[k],vx=_x+_w-30,vs=R[2],up=R[1]!="";
        uk_rect(_x+30,ry,av,1,0,c_white,.07);
        if(vs==""){uk_text(_x+30,ry+13,uk_fit(R[0],av,UKF_BODY,18),UKF_BODY,18,UK_MU,1);continue;} // a line without a value
        // the label keeps at least 42 % of the row; no room for old and new: the new value alone (still green), cut if needed
        var lw=min(uk_text_w(R[0],UKF_BODY,18),av*.42)+24,nv=uk_text_w(vs,UKF_BOLD,18);
        if(up && lw+uk_text_w(R[1],UKF_BODY,18)+34+nv>av)up=false;
        if(lw+nv>av){vs=uk_fit(vs,av-lw,UKF_BOLD,18);nv=uk_text_w(vs,UKF_BOLD,18);}
        uk_text(vx-nv,ry+13,vs,UKF_BOLD,18,R[1]!="" ? UK_UP : UK_TX,1);
        var lx=vx-nv;if(up){lx-=30;uk_arrow(lx+15,ry+13+uk_faces()[UKF_BODY].cap*9,0,11,UK_MU,1,1.4);lx-=uk_text_w(R[1],UKF_BODY,18)+4;uk_text(lx,ry+13,R[1],UKF_BODY,18,UK_MU,1);}
        uk_text(_x+30,ry+13,uk_fit(R[0],lx-_x-54,UKF_BODY,18),UKF_BODY,18,UK_MU,1);}
    if(_sel)uk_button(_x+30,_y+_h-70,_w-60,46,"WAEHLEN",2,20);
    else uk_key(_x+30,_y+_h-52,string(_i+1),.8);
    matrix_set(matrix_world,M0);
}
/// The build under the cards: the actives, a gap, the passives, each with its rank; free places as empty frames.
function spell_choice_build_draw(_y) {
    var A=global.active_spells,P=global.passive_spells,na=max(array_length(A),spell_slot_limit(true)),np=max(array_length(P),spell_slot_limit(false));
    var lw=uk_text_w("DEIN BUILD",UKF_LABEL,15,.16),w=lw+20+(na+np)*58+16,xx=960-w*.5;
    uk_textm_sh(xx,_y+24,"DEIN BUILD",UKF_LABEL,15,UK_MU,1,0,.16);xx+=lw+20;
    for(var g=0;g<2;g++){var L=g==0 ? A : P,m=g==0 ? na : np;
        for(var i=0;i<m;i++){var sx=xx+5,sy=_y;
            if(i<array_length(L)){var e=L[i];uk_shadow(sx,sy+3,48,48,7.5,9,c_black,.5);uk_rect(sx,sy,48,48,7.5,uk_hex($0B0D12),1);spell_choice_icon(e.id,sx,sy,48,7.5);uk_frame(sx,sy,48,48,7.5,1.2,c_white,.22);
                var rs=string(e.level),rw=max(15,uk_text_w(rs,UKF_HEAD,11)+7);uk_panel(sx+52-rw,sy+37,rw,15,5,uk_hex($0C0F15),1,1,c_white,.28);uk_textm(sx+52-rw*.5,sy+44.5,rs,UKF_HEAD,11,UK_TX,1,1);}
            else uk_frame(sx,sy,48,48,7.5,1.2,c_white,.12);
            xx+=58;}
        xx+=16;}
}
/// Card of a fusion (spells tab and the fusion card of the level-up; user 03.12.2026, since 08.12.2026 the new ability:
/// "nach der Fusion zeigt die Karte nur die neue Faehigkeit"): the joined icon, the name of its reaction, the equation and
/// its short line; below, small, the two old abilities as origin, each shows its own card under the pointer. Back as
/// before K54 since K58 (10.12.2026 evening).
function spell_fusion_pair_detail_draw(_a,_b,_x,_y,_w,_h) {
    var T=spell_fusion_pair_lines(_a,_b),yy=_y+18,tw=_w-48,tip=-1;
    mv3_rect(_x+20,yy,58,58,mv3_col("card_lo"));mv3_line_rect(_x+20,yy,58,58,mv3_col("line"));spell_fusion_pair_icon(_a,_b,_x+25,yy+5,48);
    mv3_text(_x+92,yy+2,T.name,mv3_col("ink"),1.3);mv3_text(_x+92,yy+34,"Fusion",mv3_col("ink_soft"),.9);yy+=78;
    if(T.ea>=0 && T.eb>=0){mv3_rx_equation(T.ea,T.eb,_x+24,yy,mv3_col("ink"),1);yy+=28;}
    if(T.text!=""){draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));ui_text_ext(_x+24,yy,T.text,19,tw/.95,.95);yy+=ui_text_ext_h(T.text,19,tw/.95,.95)+18;}
    mv3_text(_x+24,yy,"Herkunft",mv3_col("ink_soft"),.72);yy+=20;
    for(var k=0;k<2;k++){var sid=k==0 ? _a : _b,rw=min(tw,240);
        var hot=mv3_hover(_x+22,yy-2,rw,26);if(hot){tip=sid;mv3_rect(_x+22,yy-2,rw,26,mv3_col("card_hi"));}
        spell_ui_icon(sid,_x+24,yy,22,true);mv3_text(_x+52,yy+3,spell_title(sid),mv3_col("ink_soft"),.78);yy+=28;}
    draw_set_color(c_white);
    if(tip>0){var gw=display_get_gui_width(),gh=display_get_gui_height(),w=min(380,gw-16);spell_detail_draw(tip,max(1,spell_level(tip)),clamp(ui_mx()+16,8,gw-w-8),min(ui_my()+12,gh-120),w,gh-8,false,true);}
}
function spell_fusion_detail_draw(_sid,_x,_y,_w,_h) {spell_fusion_pair_detail_draw(_sid,spell_fused_partner(_sid),_x,_y,_w,_h);}
