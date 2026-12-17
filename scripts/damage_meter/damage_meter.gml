/// Damage meter (K70, user 17.12.2026: "wie in World of Warcraft dieser DPS-Meter ... wo man die Faehigkeiten sieht, wie
/// viel Schaden die gemacht haben, bei Passiven wie viel die geheilt haben"). One row per source of the run with its
/// total, its damage per second (since its first hit) and its share; pages: damage, healing, shielding.
/// Small in the HUD top left (key M switches it, saved in firstgame_settings.ini [Anzeige] schadensmesser), large in
/// the status tab of the pause and beside the run summary. Data: run_spell_stats (sid 0 weapon, -3 discharges,
/// -4 reactions); a fusion is one row with the damage of both its abilities (before K70 the partner of a fusion left
/// the lists and its damage was shown nowhere).
#macro DMETER_HUD_ROWS 5
function dmeter_mode_name(_m) {static N=["Schaden","Heilung","Schutz"];return N[clamp(_m,0,2)];}
function dmeter_on() {
    if(!variable_global_exists("dmeter_on_v")){ini_open("firstgame_settings.ini");global.dmeter_on_v=ini_read_real("Anzeige","schadensmesser",1)>=1;ini_close();}
    return global.dmeter_on_v;
}
function dmeter_toggle() {
    global.dmeter_on_v=!dmeter_on();
    if(game_project_name=="FirstGame"){ini_open("firstgame_settings.ini");ini_write_real("Anzeige","schadensmesser",global.dmeter_on_v ? 1 : 0);ini_close();} // test copies leave the player's settings alone
    fg_sfx("ui_click");
}
/// Key M during play (not in the pause, the level-up or after the end).
function dmeter_step() {
    if(global.game_paused || global.game_over)return;
    if(keyboard_check_pressed(ord("M")))dmeter_toggle();
}
/// One row from the stats of the sources _ids (several for a fusion).
function dmeter_row(_mode,_ids,_name,_icon,_el,_now) {
    var S=global.run_spell_stats,amt=0,t0=-1;
    for(var i=0;i<array_length(_ids);i++){var k="s"+string(_ids[i]);if(!variable_struct_exists(S,k))continue;var s=S[$ k];
        amt+=_mode==0 ? s.damage : (_mode==1 ? s.healing : s.blocked);
        if(variable_struct_exists(s,"t0") && s.t0>=0)t0=t0<0 ? s.t0 : min(t0,s.t0);}
    return {name:_name,sid:_icon,el:_el,amount:amt,dps:amt/max(1,_now-(t0>=0 ? t0 : 0)),share:0};
}
/// Rows of page _mode, largest first, with the total and the summed rate.
function dmeter_rows(_mode) {
    var out=[],now=variable_global_exists("round_seconds") ? global.round_seconds : 0,done={},total=0,rate=0;
    if(!variable_global_exists("run_spell_stats"))run_stats_reset();
    var A=variable_global_exists("active_spells") ? global.active_spells : [];
    for(var i=0;i<array_length(A);i++)if(variable_struct_exists(A[i],"fused")) { // a fusion: both its abilities in one row
        var a=A[i].id,b=A[i].fused,ea=rx_spell_element(a),eb=rx_spell_element(b),P=(ea>=0 && eb>=0 && ea!=eb) ? rx_pair(ea,eb) : undefined;
        var r=dmeter_row(_mode,[a,b],is_struct(P) ? "Fusion: "+P.name : spell_title(a)+" + "+spell_title(b),a,ea,now);
        done[$ string(a)]=true;done[$ string(b)]=true;if(r.amount>0)array_push(out,r);
    }
    var K=variable_struct_get_names(global.run_spell_stats);
    for(var i=0;i<array_length(K);i++) {
        var sid=real(string_delete(K[i],1,1));if(variable_struct_exists(done,string(sid)))continue;
        var nm=sid==0 ? "Waffe" : (sid==-3 ? "Entladungen" : (sid==-4 ? "Reaktionen" : (sid>0 ? spell_title(sid) : "")));if(nm=="")continue;
        var r=dmeter_row(_mode,[sid],nm,sid,sid>0 ? rx_spell_element(sid) : -1,now);if(r.amount>0)array_push(out,r);
    }
    array_sort(out,function(_a,_b){return _b.amount>_a.amount ? 1 : (_b.amount<_a.amount ? -1 : 0);});
    for(var i=0;i<array_length(out);i++){total+=out[i].amount;rate+=out[i].dps;}
    for(var i=0;i<array_length(out);i++)out[i].share=out[i].amount/max(1,total);
    return {rows:out,total:total,dps:rate};
}
/// Colour of a row: its element, steel for the weapon, gold for reactions, violet for discharges, green for healing
/// without an element.
function dmeter_color(_r,_mode=0) {
    if(_r.el>=0)return element_color(_r.el,1);
    switch(_r.sid){case 0:return make_color_rgb(150,160,182);case -3:return make_color_rgb(166,136,232);case -4:return make_color_rgb(226,172,56);}
    return _mode==1 ? make_color_rgb(96,190,108) : (_mode==2 ? make_color_rgb(106,158,226) : make_color_rgb(186,164,124));
}
/// Short numbers for the HUD: 950, 12.3k, 1.20M.
function dmeter_short(_v) {var n=round(_v);if(n<1000)return string(n);if(n<1000000)return string_format(n/1000,0,1)+"k";return string_format(n/1000000,0,2)+"M";}
/// _t cut with ".." until it fits _w at scale _s.
function dmeter_fit(_t,_w,_s) {if(ui_text_w(_t,_s)<=_w)return _t;while(string_length(_t)>1 && ui_text_w(_t+"..",_s)>_w)_t=string_copy(_t,1,string_length(_t)-1);return _t+"..";}
/// The small meter in the HUD (HUD px, first HUD pass): damage per second of the five strongest sources.
function dmeter_hud_draw() {
    if(!dmeter_on() || (troom_active() && troom().list.show))return; // the test room list stands there
    var D=dmeter_rows(0),n=min(DMETER_HUD_ROWS,array_length(D.rows));if(n==0)return;
    var x0=4,y0=4,w=150,rh=10,h=14+n*rh+3,top=max(1,D.rows[0].amount);
    hud_frame(x0,y0,w,h,.72);
    draw_set_valign(fa_top);draw_set_halign(fa_left);draw_set_color(HUD_GOLD);ui_text(x0+4,y0+1,"SCHADEN / S",.6);
    draw_set_halign(fa_right);draw_set_color(HUD_TEXT);ui_text(x0+w-4,y0+1,dmeter_short(D.dps)+"  [M]",.6);
    for(var i=0;i<n;i++) {
        var r=D.rows[i],yy=y0+13+i*rh,col=dmeter_color(r);
        hud_bar(x0+3,yy,w-6,rh-1,r.amount/top,merge_color(col,c_black,.6),merge_color(col,c_black,.4),merge_color(col,c_black,.8)); // dark fill: the white text stays clear on light colours
        var v=dmeter_short(r.dps),vw=ui_text_w(v,.6),nm=dmeter_fit(r.name,w-14-vw-6,.6);
        for(var p=0;p<2;p++){draw_set_color(p==0 ? HUD_INK : c_white);var o=p==0 ? 1 : 0;
            draw_set_halign(fa_left);ui_text(x0+6+o,yy-2+o,nm,.6);draw_set_halign(fa_right);ui_text(x0+w-6+o,yy-2+o,v,.6);}
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);
}
/// The large meter on a light menu card (GUI px): page tabs, a line of totals, one row per source with icon, bar, total,
/// rate and share. Returns the y below it. _tabs: draw the page buttons (dmeter_tab_rect, clicked in dmeter_menu_step).
function dmeter_menu_draw(_x,_y,_w,_h,_mode,_tabs=true) {
    var D=dmeter_rows(_mode),yy=_y;
    if(_tabs){for(var m=0;m<3;m++){var r=dmeter_tab_rect(_x,_y,_w,m);mv3_button(r.x,r.y,r.w,r.h,dmeter_mode_name(m),m==_mode ? 2 : (mv3_hover(r.x,r.y,r.w,r.h) ? 1 : 0),.8,false);}yy+=34;}
    var head=dmeter_mode_name(_mode)+" gesamt "+mv3_number(D.total)+"   |   "+mv3_number(D.dps)+" pro Sekunde";
    mv3_text(_x,yy,head,mv3_col("ink_soft"),.82);yy+=22;
    var n=array_length(D.rows),rh=26,fit=max(0,floor((_y+_h-yy)/rh)),top=n>0 ? max(1,D.rows[0].amount) : 1;
    if(n==0){mv3_text(_x,yy+4,_mode==0 ? "Noch kein Schaden in diesem Lauf." : (_mode==1 ? "Noch keine Heilung in diesem Lauf." : "Noch nichts abgewehrt in diesem Lauf."),mv3_col("ink_soft"),.9);return yy+30;}
    for(var i=0;i<min(n,fit);i++) {
        var r=D.rows[i],ry=yy+i*rh,col=dmeter_color(r,_mode),bx=_x+28,bw=_w-28;
        mv3_rect(bx,ry,bw,rh-4,make_color_rgb(232,226,208));mv3_rect(bx,ry,bw*r.amount/top,rh-4,merge_color(col,c_white,.12));mv3_line_rect(bx,ry,bw,rh-4,mv3_col("ink_soft"));
        if(r.sid>0 || r.sid==0)spell_ui_icon(r.sid>0 ? r.sid : -2,_x,ry,22);else mv3_diamond(_x+11,ry+11,7,col);
        var tail=mv3_number(r.amount)+"   "+mv3_number(r.dps)+"/s   "+string(round(r.share*100))+" %";
        mv3_text(bx+bw-6,ry+3,tail,mv3_col("ink"),.82,fa_right);
        mv3_text(bx+6,ry+3,dmeter_fit(r.name,bw-12-ui_text_w(tail,.82)-12,.82),mv3_col("ink"),.82);
    }
    if(n>fit && fit>0)mv3_text(_x+_w,yy+fit*rh-2,"+"+string(n-fit)+" weitere",mv3_col("ink_soft"),.75,fa_right);
    return yy+min(n,fit)*rh;
}
function dmeter_tab_rect(_x,_y,_w,_m) {var bw=min(130,(_w-16)/3);return {x:_x+_m*(bw+8),y:_y,w:bw,h:26};}
/// Page of the large meter (kept for the run, the status tab and the run summary share it).
function dmeter_mode() {if(!variable_global_exists("dmeter_mode_v"))global.dmeter_mode_v=0;return global.dmeter_mode_v;}
/// A click on a page button of a meter drawn at (_x,_y,_w).
function dmeter_menu_step(_x,_y,_w,_mx,_my) {
    if(!(mouse_check_button_pressed(mb_left) || pad_pressed("click")))return false;
    for(var m=0;m<3;m++){var r=dmeter_tab_rect(_x,_y,_w,m);if(point_in_rectangle(_mx,_my,r.x,r.y,r.x+r.w,r.y+r.h)){global.dmeter_mode_v=m;fg_sfx("ui_click");return true;}}
    return false;
}
