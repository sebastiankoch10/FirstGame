/// Drag menu of the element containers (K57, concept B "Ueber dem Spiel", user 10.12.2026 evening; Progression & Builds
/// "Elementarbehaeltnisse, Elementarkonto und Fusion"). A click on a full container of the arc (pad: X) pauses the run:
/// the game dims, the six ability places grow large at the bottom middle and the container's element hangs at the
/// pointer. Held over an ability, a card above it shows what the ability becomes (and which element it loses); released
/// there, the element links (fm_give) and the container empties (element_orb_spend). Released elsewhere the element
/// stays at the pointer and a click on a place links it. Right click, Esc or B close; the container stays full.
/// Pad: left/right choose the place, A links, LB/RB switch between full containers.

function edrag_state() {
    if(!variable_global_exists("edrag") || !is_struct(global.edrag))global.edrag={open:false,el:-1,sel:-1,drag:false,mx:0,my:0};
    return global.edrag;
}
function edrag_active() {return variable_global_exists("edrag") && is_struct(global.edrag) && global.edrag.open;}
function edrag_can_open() {
    return !global.game_over && global.round_active && !global.game_paused && !global.levelup_active && !global.chest_collected
        && level_actor_room() && instance_exists(ObjectPlayer) && !probe_on(); // the probe level keeps the forms neutral (scripts/probe_level)
}
/// The six places at GUI size: {x, y, g (0 active, 1 passive), e (entry or undefined)} and the panel around them.
function edrag_layout() {
    var gw=display_get_gui_width(),gh=display_get_gui_height(),s=84,gap=12,split=28,na=spell_slot_limit(true),np=spell_slot_limit(false);
    var tw=(na+np)*s+(na+np-1)*gap+split,x0=round((gw-tw)/2),y0=gh-170,out=[];
    for(var g=0;g<2;g++){var L=g==0 ? global.active_spells : global.passive_spells,n=g==0 ? na : np;
        for(var i=0;i<n;i++){var k=g*na+i;array_push(out,{x:x0+k*(s+gap)+g*split,y:y0,g:g,e:i<array_length(L) ? L[i] : undefined});}}
    return {gw:gw,gh:gh,s:s,na:na,x0:x0,y0:y0,tw:tw,slots:out,px:x0-16,py:y0-38,pw:tw+32,ph:s+38+34};
}
function edrag_slot_at(_L,_x,_y) {
    for(var i=0;i<array_length(_L.slots);i++){var q=_L.slots[i];if(point_in_rectangle(_x,_y,q.x,q.y,q.x+_L.s-1,q.y+_L.s-1))return i;}
    return -1;
}
function edrag_ok(_q,_el) {return is_struct(_q.e) && fm_can_take(_q.e,_el);}
/// First place that can take element _el (else the first place).
function edrag_first(_L,_el) {for(var i=0;i<array_length(_L.slots);i++)if(edrag_ok(_L.slots[i],_el))return i;return 0;}
function edrag_open(_el,_drag) {
    if(!edrag_can_open() || _el<0 || !element_orb_state(_el).full)return false;
    var D=edrag_state();D.open=true;D.el=_el;D.drag=_drag;D.sel=edrag_first(edrag_layout(),_el);D.mx=ui_mx();D.my=ui_my();
    global.game_paused=true;global.pause_initialized=false;fg_sfx("ui_click");
    return true;
}
function edrag_close(_linked=false) {
    var D=edrag_state();D.open=false;D.el=-1;D.drag=false;
    global.game_paused=false;global.pause_initialized=false;if(!_linked)fg_sfx("ui_back");
    if(instance_exists(ObjectPlayer)){ObjectPlayer.mouse_move_armed=false;ObjectPlayer.menu_input_guard=1;}
}
/// Links the held element to place _i; false (and a short refusal) when that place cannot take it.
function edrag_link(_L,_i) {
    var D=edrag_state(),q=_L.slots[_i];
    if(!edrag_ok(q,D.el)){fg_sfx("ui_back");return false;}
    var pv=fm_preview(q.e,D.el),el=D.el;
    if(!fm_give(q.e,el))return false;
    element_orb_spend(el);fg_sfx("spell_upgrade");
    feedback_toast_add(pv.name+": "+element_name(el)+" verknuepft",element_color(el,1));
    edrag_close(true);
    return true;
}
/// Controller hook before the pause handling (ObjectController Step): opens on a click on a full container or on pad X;
/// true while the menu owns the frame.
function edrag_step() {
    if(!edrag_active()) {
        if(!edrag_can_open())return false;
        if(mouse_check_button_pressed(mb_left)){var mh=hud_mouse(),el=hud_orb_at(hud_layout(),mh.x,mh.y);if(el>=0 && element_orb_state(el).full)return edrag_open(el,true);}
        if(pad_pressed("rclick")){var F=element_orbs_full();if(array_length(F)>0)return edrag_open(F[0],false);}
        return false;
    }
    var D=edrag_state();
    if(!instance_exists(ObjectPlayer) || global.game_over || !element_orb_state(D.el).full){edrag_close();return true;}
    if(keyboard_check_pressed(vk_escape) || mouse_check_button_pressed(mb_right) || pad_pressed("back")){edrag_close();return true;}
    var L=edrag_layout(),n=array_length(L.slots),mx=ui_mx(),my=ui_my(),hv=edrag_slot_at(L,mx,my);
    if(hv>=0 && (mx!=D.mx || my!=D.my))D.sel=hv; // the pointer chooses the place it moves onto
    D.mx=mx;D.my=my;
    // another full container: a click on the arc or LB/RB
    var F=element_orbs_full(),nf=array_length(F);
    if(mouse_check_button_pressed(mb_left)){var mh=hud_mouse(),oe=hud_orb_at(hud_layout(),mh.x,mh.y);
        if(oe>=0){if(element_orb_state(oe).full && oe!=D.el){D.el=oe;fg_sfx("ui_click");}D.drag=true;return true;}}
    if(nf>1 && (pad_pressed("tab_next") || pad_pressed("tab_prev"))){var k=0;for(var i=0;i<nf;i++)if(F[i]==D.el)k=i;
        D.el=F[(k+(pad_pressed("tab_next") ? 1 : nf-1)) mod nf];fg_sfx("ui_click");return true;}
    var mv=(pad_pressed("right") || keyboard_check_pressed(vk_right)) - (pad_pressed("left") || keyboard_check_pressed(vk_left));
    if(mv!=0){D.sel=(max(0,D.sel)+mv+n) mod n;fg_sfx("ui_hover");}
    // link: release over a place after a drag, a click on a place, Enter or A
    if(D.drag && !mouse_check_button(mb_left)){D.drag=false;if(hv>=0)edrag_link(L,hv);return true;}
    if(!D.drag && mouse_check_button_pressed(mb_left) && hv>=0){edrag_link(L,hv);return true;}
    if((keyboard_check_pressed(vk_enter) || pad_pressed("confirm")) && D.sel>=0){edrag_link(L,D.sel);return true;} // the marked place (the pointer moving onto one marks it)
    return true;
}

// ---------------------------------------------------------------- drawing (GUI, ui_modal_draw)
/// The element at the pointer (GUI point _x, _y), drawn on the HUD grid like the containers: a bright drop of the element
/// (ink edge, light rim, body, highlight) with its sign, as in the chosen concept; a soft glow around it on the screen grid.
function edrag_token(_x,_y,_el) {
    var R=style_base(element_vfx(_el)),M=hud_map(),r=9,cx=round((_x-M.x)/M.sx),cy=round((_y-M.y)/M.sy);
    hud_pass_begin();
    hud_disc(cx,cy,r+1,HUD_INK);hud_disc(cx,cy,r,R[1]);hud_disc(cx,cy,r-2,R[2]);hud_disc(cx-1,cy-1,r-5,R[1]);
    draw_set_color(c_white);for(var k=0;k<3;k++)draw_rectangle(cx-r+3+k,cy-r+5-k,cx-r+3+k,cy-r+5-k,false);
    var spr=element_sprite(_el,false);
    if(spr>=0){var f=floor(current_time/110) mod sprite_get_number(spr);
        for(var d=0;d<4;d++)draw_sprite_ext(spr,f,cx+(d==0)-(d==1),cy+(d==2)-(d==3),1,1,0,HUD_INK,1);draw_sprite(spr,f,cx,cy);}
    hud_pass_end();
    var gx=M.x+cx*M.sx,gy=M.y+cy*M.sy;gpu_set_blendmode(bm_add);draw_set_color(R[1]);
    for(var k=0;k<3;k++){draw_set_alpha(.08);draw_circle(gx,gy,(r+4+k*3)*M.sx,false);}
    gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
}
/// Element an ability carries: a small round plaque at the outer corner of its place (as in the concept).
function edrag_badge(_x,_y,_el) {
    var R=style_base(element_vfx(_el));
    hud_disc(_x,_y,11,HUD_INK);hud_disc(_x,_y,10,R[3]);hud_disc(_x,_y,9,merge_color(R[3],R[2],.5));mv3_elem_icon(_el,_x,_y);
}
/// Dashes from (_x0, _y0) to (_x1, _y1).
function edrag_dashes(_x0,_y0,_x1,_y1,_col) {
    var d=point_distance(_x0,_y0,_x1,_y1),n=floor(d/11);draw_set_color(_col);
    for(var i=0;i<=n;i++){var t0=i*11/max(1,d),t1=min(1,(i*11+6)/max(1,d));if(t0>=1)break;
        draw_line_width(lerp(_x0,_x1,t0),lerp(_y0,_y1,t0),lerp(_x0,_x1,t1),lerp(_y0,_y1,t1),2);}
}
/// Card above place _q: what it becomes with element _el, or why it cannot take it.
function edrag_preview_draw(_L,_q,_el,_drag) {
    var cw=340,ok=edrag_ok(_q,_el),ink=mv3_col("ink"),soft=mv3_col("ink_soft"),txt="",title="",sub="",old=-1,pv=undefined;
    if(ok){pv=fm_preview(_q.e,_el);title=pv.name;sub=spell_title(fm_form_of(_q.e.id))+" + "+element_name(_el);txt=pv.text;old=pv.old;}
    else if(!is_struct(_q.e)){title="Leerer Platz";txt="Hier liegt noch keine Faehigkeit.";}
    else if(spell_is_fusion(_q.e.id)){title=spell_fusion_lines(_q.e.id).name;txt="Eine Fusion behaelt ihre beiden Elemente.";} // K58
    else {title=spell_title(_q.e.id);var E=variable_struct_exists(_q.e,"els") ? _q.e.els : [];
        txt=(array_length(E)==1 && E[0]==_el) ? "Traegt schon "+element_name(_el)+"." : "Nimmt kein Element auf.";}
    var th=ui_text_ext_h(txt,16,(cw-28)/.8,.8),ch=(ok ? 70 : 44)+th+(ok ? 30 : 12)+(old>=0 ? 16 : 0);
    var cx=clamp(_q.x+_L.s/2-cw/2,8,_L.gw-cw-8),cy=_L.py-ch-12;
    mv3_card(cx,cy,cw,ch);
    if(ok) {
        spell_ui_icon(_q.e.id,cx+14,cy+14,44);mv3_text(cx+66,cy+26,">",ink);spell_ui_icon(pv.id,cx+82,cy+14,44,false,_el);
        mv3_text(cx+138,cy+14,title,ink);mv3_text(cx+138,cy+36,sub,soft,.8);
        var ty=cy+70;
        if(old>=0){mv3_text(cx+14,ty,"Ersetzt "+element_name(old)+".",make_color_rgb(170,40,40),.8);ty+=16;} // darker than the menu red: small text on ivory
        draw_set_color(ink);ui_text_ext(cx+14,ty,txt,16,(cw-28)/.8,.8);
        mv3_text(cx+14,cy+ch-22,_drag ? "Loslassen: verknuepfen" : pad_hint("Klick oder Enter: verknuepfen","A: verknuepfen"),mv3_col("blue"),.8);
    } else {
        mv3_text(cx+14,cy+12,title,ink);draw_set_color(is_struct(_q.e) ? make_color_rgb(170,40,40) : soft);ui_text_ext(cx+14,cy+36,txt,16,(cw-28)/.8,.8); // a refusal in the warning red, like "Ersetzt"
    }
    draw_set_color(c_white);
}
function edrag_draw() {
    var D=edrag_state(),L=edrag_layout(),ui=hud_layout(),M=hud_map(),el=D.el,s=L.s,R=style_base(element_vfx(el));
    var mx=ui_mx(),my=ui_my(),pad=pad_in_use();
    // the paused game, dimmed and tinted night blue
    mv3_rect(0,0,L.gw,L.gh,c_black,.5);mv3_rect(0,0,L.gw,L.gh,mv3_col("navy_dark"),.28);
    var bw=420,bx=round((L.gw-bw)/2);mv3_rect(bx,24,bw,34,mv3_col("navy_dark"));mv3_line_rect(bx,24,bw,34,mv3_col("gold"));
    mv3_text(L.gw/2,32,"PAUSE - ELEMENT EINSETZEN",mv3_col("ivory"),1,fa_center);
    // the arc, the held container as an empty socket
    hud_pass_begin();hud_orbs_draw(ui,el);hud_pass_end();hud_orb_glow(ui,el);
    // the six places, large
    mv3_rect(L.px,L.py,L.pw,L.ph,mv3_col("navy_dark"),.92);mv3_line_rect(L.px,L.py,L.pw,L.ph,mv3_col("gold"));
    mv3_text(L.slots[0].x,L.py+10,"AKTIV",mv3_col("gold_light"));mv3_text(L.slots[L.na].x,L.py+10,"PASSIV",mv3_col("gold_light"));
    // the element: at the pointer, or above the chosen place on the pad; the dashes to its container run under the places
    var q=L.slots[max(0,D.sel)],tx=(pad && !D.drag) ? q.x+s/2 : mx,ty=(pad && !D.drag) ? q.y-14+round(2*sin(current_time/180)) : my;
    var O=hud_orbs(ui),o=O[el];edrag_dashes(M.x+o.x*M.sx,M.y+o.y*M.sy,tx,ty,R[1]);
    for(var i=0;i<array_length(L.slots);i++){var q=L.slots[i],ok=edrag_ok(q,el),sel=i==D.sel;
        mv3_rect(q.x-2,q.y-2,s+3,s+3,sel ? (ok ? mv3_col("gold_light") : make_color_rgb(170,70,60)) : HUD_INK); // chosen but refused: red, not gold
        mv3_rect(q.x,q.y,s-1,s-1,sel && ok ? mv3_col("blue") : make_color_rgb(34,32,44));
        if(is_struct(q.e)){var fu=spell_is_fusion(q.e.id);
            if(fu)spell_fusion_icon(q.e.id,q.x+10,q.y+10,64);else spell_ui_icon(q.e.id,q.x+10,q.y+10,64); // a fusion: both halves (K58)
            if(!ok)mv3_rect(q.x,q.y,s-1,s-1,c_black,.5); // dims the icon only: the plaques stay whole (visual-qa K58)
            if(fu){var fa=rx_spell_element(q.e.id),fb=rx_spell_element(spell_fused_partner(q.e.id));if(fa>=0)edrag_badge(q.x+s-4,q.y+4,fa);if(fb>=0)edrag_badge(q.x+s-4,q.y+26,fb);}
            else {var E=variable_struct_exists(q.e,"els") ? q.e.els : [];if(array_length(E)>0)edrag_badge(q.x+s-4,q.y+4,E[0]);}
            mv3_text(q.x+s/2,q.y+s+5,fu ? spell_fusion_lines(q.e.id).name : spell_title(q.e.id),mv3_col("ivory"),.7,fa_center);}
        else {mv3_text(q.x+s/2,q.y+s/2-8,"leer",make_color_rgb(126,134,158),.8,fa_center);if(!ok)mv3_rect(q.x,q.y,s-1,s-1,c_black,.5);}}
    if(D.sel>=0)edrag_preview_draw(L,L.slots[D.sel],el,D.drag);
    edrag_token(tx,ty,el);
    var hint=pad_hint("Halten und ziehen - Rechtsklick: zuruecklegen - Esc: schliessen","Steuerkreuz: Faehigkeit - A: verknuepfen - LB/RB: Element - B: zuruecklegen");
    mv3_text(21,L.gh-25,hint,HUD_INK,.8);mv3_text(20,L.gh-26,hint,HUD_TEXT,.8);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
