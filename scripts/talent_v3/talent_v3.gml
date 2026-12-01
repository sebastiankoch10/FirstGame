/// Talent screen (layout of Codex of 29.11.2026, reworked the same day after the user's play test, review pictures 1, 2):
/// - a field of orbs around the hero in four areas (Kampf, Magie, Bewegung, Ueberleben) that uses the whole content
///   area; nodes are plain pearl orbs, bought nodes sapphires, locked ones grey;
/// - a left click on a node that can be learned learns it at once, a right click on a learned node takes one rank
///   back (talent_invest, talent_refund); there is no button;
/// - name, effect, rank and cost stand in a compact chip at the node under the mouse;
/// - a large node whose ranks are complete opens its element ring with one more click (unfound elements: a neutral
///   "?" crystal); an owned element is switched with a click, a new one needs a second click to confirm its price;
/// - while a large node is under the mouse or its ring is open, a live preview plays its auto hits with the game's own
///   figure, timelines and effect functions (tv3_preview_draw).
/// Logic stays in scripts/talents (talent_invest, talent_refund, talent_big_buy, talent_big_set_active, talent_respec).

/// Shared layout of the talent and the equipment tab.
function talent_menu_layout(_local=false) {
    var L=mv3_layout(),hero_w=min(250,L.aw*.21),eq_w=min(320,L.aw*.29),fw=floor(L.aw*.56),open=!variable_global_exists("talent_stats_open") || global.talent_stats_open,sw=open ? min(236,floor(L.aw*.2)) : 22;
    // the talent field leaves a column for the values on the left (user order 01.12.2026, like the equipment tab); folded
    // in, it is a narrow tab and the tree fills the whole area (concept of the star-map tree, 01.12.2026)
    return {w:L.w,h:L.h,ax:L.ax,ay:L.ay,aw:L.aw,ah:L.ah,
        hero_x:L.ax,hero_w:hero_w,eq_x:L.ax+hero_w+12,eq_y:L.ay,eq_w:eq_w,eq_h:L.ah,bag_x:L.ax+hero_w+eq_w+24,bag_w:L.aw-hero_w-eq_w-24,
        sx:L.ax,sw:sw,fx:L.ax+sw+12,fy:L.ay,fw:L.aw-sw-12,fh:L.ah-46,cx:L.ax+fw+12,cw:L.aw-fw-12,px:L.ax+sw+12,py:L.ay+L.ah-38,pw:L.aw-sw-12,ph:38};
}
function tv3_state() {
    if(!variable_global_exists("tv3"))global.tv3={focus:"",sel:"",radial:"",el:-1,hover_el:-2,confirm:-1,note:"",note_time:0,pv:undefined,surf:-1,pin:"",rows:[],box:undefined};
    return global.tv3;
}
/// Nodes of the current class with positions: [{id, d, size, big, mid, area, depth, lane, x, y, r}] (tt4_layout).
function tv3_nodes(_L) {
    // the layout of a class is fixed for a field size: built once and kept (the field asks for it many times per frame)
    var ckey=talent_class_key()+":"+string(_L.fx)+":"+string(_L.fy)+":"+string(_L.fw)+":"+string(_L.fh);
    if(variable_global_exists("tv3_layout") && global.tv3_layout.key==ckey)return global.tv3_layout.list;
    // radial star-map layout since 01.12.2026 (scripts/talent_tree_v4); an editor layout taken into the game wins
    var list=tt4_layout(talent_class_key(),_L.fx,_L.fy,_L.fw,_L.fh);
    global.tv3_layout={key:ckey,list:list};
    return list;
}
function talent_node_pos(_L,_d) {var n=tv3_nodes(_L);for(var i=0;i<array_length(n);i++)if(n[i].id==_d.id)return {x:n[i].x,y:n[i].y};return {x:-9999,y:-9999};}
function tv3_node_state(_n) {
    var rk=talent_rank(_n.id);
    if(_n.big)return rk>0 ? (talent_big_active(_n.id)>=0 ? 3 : 2) : (talent_requirements_met(_n.id) ? 1 : 0);
    if(rk>0)return 2;
    return talent_requirements_met(_n.id) ? 1 : 0;
}
/// Icon of a node: the sheet of Codex (icon_tal_<id>, three drafts to choose from, scripts/spell icon_variant) or the older single icon.
function tv3_icon(_d) {var t=asset_get_index("icon_tal_"+_d.id);return sprite_exists(t) ? t : asset_get_index(_d.icon);}
function tv3_icon_frame(_d) {return icon_variant(tv3_icon(_d));}
function tv3_radial_pos(_n,_k,_count) {var a=90+_k*360/_count;return {x:_n.x+lengthdir_x(46,a),y:_n.y+lengthdir_y(46,a)};}
/// Elements of the ring: the ones with a version, then one grey "?" for the rest.
function tv3_radial_elements() {var e=talent_big_elements(),out=[];for(var i=0;i<array_length(e);i++)array_push(out,e[i]);array_push(out,-1);return out;}
function tv3_find(_L,_id) {var n=tv3_nodes(_L);for(var i=0;i<array_length(n);i++)if(n[i].id==_id)return n[i];return undefined;}
/// Rectangle of the live preview: a corner of the field away from the node (large nodes sit in the Kampf quarter).
function tv3_preview_rect(_L,_n) {
    var w=372,h=210,left=_n.x>_L.fx+_L.fw/2,top=_n.y>_L.fy+_L.fh/2;
    return {x:left ? _L.fx+16 : _L.fx+_L.fw-w-16,y:top ? _L.fy+52 : _L.fy+_L.fh-h-52,w:w,h:h};
}
function tv3_note(_text) {var S=tv3_state();S.note=_text;S.note_time=2.2;}
/// Values beside the talent field (user order 01.12.2026, like the equipment tab): in a run the live values of the
/// figure, below them what the learned talents add together. Development builds: the test-point buttons at the bottom.
function talent_dev_buttons() {return boss_test_enabled() && talent_edit_allowed();}
function talent_dev_rect(_L,_i) {return {x:_L.sx+12,y:_L.ay+_L.ah-104+_i*32,w:_L.sw-24,h:26};}
function talent_stats_open() {return !variable_global_exists("talent_stats_open") || global.talent_stats_open;}
function talent_stats_toggle_rect(_L) {return talent_stats_open() ? {x:_L.sx+_L.sw-24,y:_L.ay+12,w:18,h:24} : {x:_L.sx+2,y:_L.ay+12,w:18,h:24};}
function talent_stats_draw(_L) {
    mv3_card(_L.sx,_L.ay,_L.sw,_L.ah);
    var tg=talent_stats_toggle_rect(_L);mv3_button(tg.x,tg.y,tg.w,tg.h,talent_stats_open() ? "<" : ">",mv3_hover(tg.x,tg.y,tg.w,tg.h) ? 1 : 0,.8);
    if(!talent_stats_open()){for(var c=0;c<5;c++)mv3_text(_L.sx+11,_L.ay+56+c*16,string_char_at("Werte",c+1),mv3_col("ink"),.8,fa_center);return;}
    var x0=_L.sx+14,x1=_L.sx+_L.sw-30,yy=_L.ay+12;
    if(instance_exists(ObjectPlayer) && variable_global_exists("round_active") && global.round_active) {
        mv3_ribbon(x0,yy,x1-x0,"Werte",24);yy+=34;x1=_L.sx+_L.sw-14;
        var st=mv3_player_stats();
        for(var i=0;i<array_length(st);i++){draw_set_color(st[i][2]);draw_circle(x0+5,yy+7,4,false);mv3_text(x0+14,yy,st[i][0],mv3_col("ink"),.78);mv3_text(x1,yy,st[i][1],mv3_col("ink"),.78,fa_right);yy+=21;}
        yy+=8;
    }
    mv3_ribbon(x0,yy,_L.sx+_L.sw-30-x0,"Aus Talenten",24);yy+=34;x1=_L.sx+_L.sw-14;
    var tt=talent_stat_totals(),bottom=_L.ay+_L.ah-(talent_dev_buttons() ? 112 : 12);
    if(array_length(tt)==0)mv3_text(x0,yy,"Noch keine Talente erlernt",mv3_col("ink_soft"),.76);
    for(var i=0;i<array_length(tt) && yy<bottom-18;i++){mv3_text(x0,yy,tt[i][0],mv3_col("ink"),.74);mv3_text(x1,yy,tt[i][1],mv3_col("blue"),.74,fa_right);yy+=19;}
    if(talent_dev_buttons())for(var i=0;i<3;i++){var r=talent_dev_rect(_L,i);mv3_button(r.x,r.y,r.w,r.h,["+10 Testpunkte","+100 Testpunkte","Testpunkte weg"][i],mv3_hover(r.x,r.y,r.w,r.h) ? 1 : 0,.8);}
}
/// A small window of text (title, lines) at _x,_y: the details of a row of the talent window. Kept inside the screen.
function tv3_panel_draw(_x,_y,_title,_lines,_left=false) {
    var sc=.8,w=300,tw=w-20,h=30;draw_set_font(-1);
    for(var i=0;i<array_length(_lines);i++)h+=string_height_ext(_lines[i],16,tw/sc)*sc+3;h+=6;
    var gw=display_get_gui_width(),gh=display_get_gui_height(),bx=_left ? _x-w : _x;bx=clamp(bx,6,gw-w-6);var by=clamp(_y,6,gh-h-6);
    mv3_rect(bx+2,by+3,w,h,make_color_rgb(2,4,12),.5);mv3_rect(bx,by,w,h,make_color_rgb(14,20,46),.97);mv3_line_rect(bx,by,w,h,mv3_col("gold"));
    mv3_rect(bx+1,by+1,w-2,24,make_color_rgb(8,12,30));mv3_text(bx+10,by+6,_title,mv3_col("gold_light"),.9);
    var yy=by+30;
    for(var i=0;i<array_length(_lines);i++){draw_set_color(make_color_rgb(226,232,246));draw_set_halign(fa_left);draw_set_valign(fa_top);draw_text_ext_transformed(bx+10,yy,_lines[i],16,tw/sc,sc,sc,0);yy+=string_height_ext(_lines[i],16,tw/sc)*sc+3;}
}
function talent_map_step(_T,_mx,_my) {
    var L=talent_menu_layout(),S=tv3_state(),nodes=tv3_nodes(L),armed=global.talent_mouse_armed,click=(mouse_check_button_pressed(mb_left) || pad_pressed("click")) && armed,rclick=(mouse_check_button_pressed(mb_right) || pad_pressed("rclick")) && armed;
    S.note_time=max(0,S.note_time-delta_time/1000000);
    var tg=talent_stats_toggle_rect(L);
    if(click && point_in_rectangle(_mx,_my,tg.x,tg.y,tg.x+tg.w,tg.y+tg.h)){global.talent_stats_open=!talent_stats_open();global.talent_mouse_armed=false;fg_sfx("ui_click");return;}
    // Shift holds the window of a node (user order 01.12.2026): it stays when the mouse leaves the node, the mouse can
    // enter it and its rows open their details; nothing is learned meanwhile
    if(!keyboard_check(vk_shift) || S.radial!="")S.pin="";
    else if(S.pin=="" && S.focus!="")S.pin=S.focus;
    if(S.pin!=""){S.focus=S.pin;return;}
    // in a run the tab is an overview (user 30.11.2026): talents are spent in the title menu between runs
    if(!talent_edit_allowed()) {
        S.focus="";S.hover_el=-2;S.radial="";
        for(var i=0;i<array_length(nodes);i++)if(point_distance(_mx,_my,nodes[i].x,nodes[i].y)<=nodes[i].r+5)S.focus=nodes[i].id;
        if(click || rclick || keyboard_check_pressed(ord("R"))){global.talent_mouse_armed=false;tv3_note("Talente verteilst du im Titelmenue zwischen den Laeufen");fg_sfx("ui_back");}
        return;
    }
    if(talent_dev_buttons() && click)for(var i=0;i<3;i++){var dr=talent_dev_rect(L,i);if(point_in_rectangle(_mx,_my,dr.x,dr.y,dr.x+dr.w,dr.y+dr.h)){global.talent_mouse_armed=false;fg_sfx("ui_click");talent_test_points([10,100,-1][i]);return;}}
    if(keyboard_check_pressed(ord("R"))){if(talent_respec()){fg_sfx("spell_upgrade");feedback_toast_add("Talente zurueckgesetzt - Punkte erstattet",make_color_rgb(242,206,120));}}
    S.focus="";S.hover_el=-2;
    if(S.radial!="") {
        var n=tv3_find(L,S.radial);if(!is_struct(n) || !talent_big_reached(n.id)){S.radial="";S.confirm=-1;return;}
        var els=tv3_radial_elements(),hit=false;S.focus=S.radial;
        for(var k=0;k<array_length(els);k++) {
            var p=tv3_radial_pos(n,k,array_length(els));if(point_distance(_mx,_my,p.x,p.y)>17)continue;
            var el=els[k];S.hover_el=el;hit=true;
            if(!click || el<0 || !element_seen(el))continue;
            S.el=el;
            if(talent_big_owned(n.id,el)){talent_big_set_active(n.id,talent_big_active(n.id)==el ? -1 : el);S.confirm=-1;fg_sfx("ui_click");}
            else if(talent_big_block_reason(n.id,el)!=""){tv3_note(talent_big_block_reason(n.id,el));S.confirm=-1;fg_sfx("ui_back");}
            else if(S.confirm==el){if(talent_big_buy(n.id,el)){fg_sfx("spell_upgrade");feedback_toast_add(n.d.name+": "+element_name(el)+" erlernt",element_color(el,1));}S.confirm=-1;}
            else {S.confirm=el;fg_sfx("ui_click");} // first click shows the price, the second one pays it
            global.talent_mouse_armed=false;
        }
        if(keyboard_check_pressed(vk_escape) || pad_pressed("back") || rclick || (click && !hit)){S.radial="";S.confirm=-1;fg_sfx("ui_back");global.talent_mouse_armed=false;}
        return;
    }
    for(var i=0;i<array_length(nodes);i++)if(point_distance(_mx,_my,nodes[i].x,nodes[i].y)<=nodes[i].r+5)S.focus=nodes[i].id;
    if(S.focus=="" || (!click && !rclick))return;
    var n=tv3_find(L,S.focus);S.sel=S.focus;global.talent_mouse_armed=false;
    if(rclick) {
        var why=talent_refund_block_reason(n.id);
        if(why=="" && talent_refund(n.id))fg_sfx("ui_back");else {tv3_note(why);fg_sfx("ui_back");}
        return;
    }
    // a large node with all its ranks opens the element ring with this further click
    if(n.big && talent_big_reached(n.id) && !variable_struct_exists(n.d,"no_element")){S.radial=n.id;S.el=-1;S.confirm=-1;fg_sfx("ui_click");return;}
    var block=talent_block_reason(n.id);
    if(block=="" && talent_invest(n.id))fg_sfx("spell_upgrade");else {tv3_note(block);fg_sfx("ui_back");}
}

function talent_map_draw(_T) {
    var L=talent_menu_layout(),S=tv3_state(),nodes=tv3_nodes(L),t=current_time/1000;
    var cx=L.fx+L.fw/2,cy=L.fy+L.fh/2;
    talent_stats_draw(L);
    // the tree as a star map (scripts/talent_tree_v4, user choice 01.12.2026): dark field, fine curved lines, compass
    tt4_field_draw(L.fx,L.fy,L.fw,L.fh);
    var labels=[["Kampf",L.fx+14,L.fy+10,fa_left],["Magie",L.fx+L.fw-14,L.fy+10,fa_right],["Bewegung",L.fx+14,L.fy+L.fh-24,fa_left],["Ueberleben",L.fx+L.fw-14,L.fy+L.fh-24,fa_right]];
    for(var i=0;i<4;i++)mv3_text(labels[i][1],labels[i][2],labels[i][0],make_color_rgb(150,165,210),.8,labels[i][3]);
    for(var i=0;i<array_length(nodes);i++) {
        var n=nodes[i],st=tv3_node_state(n),from=[];
        for(var k=0;k<array_length(n.d.req);k++){var q=tv3_find(L,n.d.req[k][0]);if(is_struct(q) && q.area==n.area)array_push(from,q);} // across areas the card names the requirement
        if(array_length(from)==0 && n.depth==0)array_push(from,{x:cx,y:cy});
        for(var k=0;k<array_length(from);k++)tt4_link_draw(from[k].x,from[k].y,n.x,n.y,st>=2 ? 2 : (st==1 ? 1 : 0),cx,cy);
    }
    tt4_hub_draw(cx,cy);
    for(var i=0;i<array_length(nodes);i++) {
        var n=nodes[i],st=tv3_node_state(n),focus=S.focus==n.id || S.sel==n.id,col=n.big && talent_big_active(n.id)>=0 ? element_color(talent_big_active(n.id),1) : c_white;
        tt4_node_draw(n.x,n.y,n.size,st,col,n.size>TT4_SMALL ? tv3_icon(n.d) : -1,focus,tv3_icon_frame(n.d));
        var rk=talent_rank(n.id),py=n.y+n.r+(n.size==TT4_BIG ? 12 : 6);
        if(n.size>TT4_SMALL && n.d.max>1)for(var p=0;p<n.d.max;p++)mv3_diamond(n.x-(n.d.max-1)*4+p*8,py,2,p<rk ? mv3_col("gold_light") : make_color_rgb(70,76,104));
        if(n.big)mv3_text(n.x,py+(n.d.max>1 ? 5 : -4),(variable_struct_exists(n.d,"label") ? n.d.label : "Hit "+string(n.d.hits[0])+"-"+string(n.d.hits[array_length(n.d.hits)-1])),st>=1 ? mv3_col("gold_light") : make_color_rgb(120,126,150),.7,fa_center);
    }
    if(S.radial!="") {
        var n=tv3_find(L,S.radial);
        if(is_struct(n)) {
            draw_set_alpha(.62);draw_set_color(make_color_rgb(8,12,26));draw_rectangle(L.fx+4,L.fy+4,L.fx+L.fw-4,L.fy+L.fh-4,false);draw_set_alpha(1);
            tt4_node_draw(n.x,n.y,TT4_BIG,tv3_node_state(n),talent_big_active(n.id)>=0 ? element_color(talent_big_active(n.id),1) : c_white,tv3_icon(n.d),true,tv3_icon_frame(n.d));
            var els=tv3_radial_elements();
            for(var k=0;k<array_length(els);k++) {
                var p=tv3_radial_pos(n,k,array_length(els)),el=els[k],seen=el>=0 && element_seen(el);
                draw_set_color(mv3_col("gold"));draw_line_width(n.x,n.y,p.x,p.y,2);
                mv3_orb(p.x,p.y,15,seen ? 3 : 0,seen ? element_color(el,1) : c_white,-1,S.el==el || S.hover_el==el);
                if(!seen){mv3_crystal(p.x,p.y,8,make_color_rgb(150,150,158));mv3_text(p.x,p.y-8,"?",c_white,1.1,fa_center);} // unknown: a neutral crystal, no colour
                else{mv3_crystal(p.x,p.y,8,merge_color(element_color(el,1),c_white,.4));if(talent_big_owned(n.id,el)){draw_set_color(mv3_col("gold_light"));draw_circle(p.x,p.y,18,true);}}
            }
            mv3_rect(L.fx+L.fw/2-320,L.fy+L.fh-40,640,28,mv3_col("navy_dark"));mv3_line_rect(L.fx+L.fw/2-320,L.fy+L.fh-40,640,28,mv3_col("gold"));
            mv3_text(L.fx+L.fw/2,L.fy+L.fh-34,pad_hint("Klick: Element waehlen   Esc, Rechtsklick oder daneben klicken: schliessen","A: Element waehlen   B, X oder A daneben: schliessen"),mv3_col("ivory"),.85,fa_center);
        }
    }
    tv3_chip_draw(L);
    // talent points along the bottom
    mv3_rect(L.px,L.py,L.pw,L.ph,mv3_col("ivory"));mv3_line_rect(L.px,L.py,L.pw,L.ph,mv3_col("gold"));
    mv3_text(L.px+18,L.py+10,"Talentpunkte",mv3_col("ink"),1);
    var pts=global.talent_points;for(var p=0;p<min(10,max(7,pts));p++){draw_set_color(p<pts ? mv3_col("blue") : make_color_rgb(200,192,170));draw_circle(L.px+150+p*18,L.py+19,6,false);draw_set_color(mv3_col("gold"));draw_circle(L.px+150+p*18,L.py+19,6,true);}
    if(pts>10)mv3_text(L.px+340,L.py+10,"+"+string(pts-10),mv3_col("ink"),1);
    mv3_text(L.px+L.pw-18,L.py+11,talent_edit_allowed() ? pad_hint("Linksklick: erlernen   Rechtsklick: verlernen   [R] alles zuruecksetzen","A: erlernen   X: verlernen   LB / RB: Reiter") : "Uebersicht - Talente verteilst du im Titelmenue zwischen den Laeufen",mv3_col("ink_soft"),.8,fa_right);
}
/// Compact information at the node under the mouse (or in the open ring): name, effect, rank, cost and, when
/// something is refused, the reason. It stands on the outer side of the node, so the paths toward the hero stay free.
/// For a large node the live preview of its auto hits appears in a corner of the field.
function tv3_chip_draw(_L) {
    var S=tv3_state(),nid=S.radial!="" ? S.radial : S.focus;
    if(nid==""){if(is_struct(S.pv))S.pv=undefined;return;}
    var n=tv3_find(_L,nid);if(!is_struct(n))return;
    var d=n.d,rk=talent_rank(n.id),ring=n.big && S.radial==n.id,el=ring ? (S.hover_el>=0 ? S.hover_el : S.el) : -1,el_seen=el>=0 && element_seen(el);
    var title=d.name,lines=[],keys=[],cost="",cost_col=make_color_rgb(226,232,246),cost_el=-1;
    if(ring && el>=0) {
        title=el_seen ? d.name+": "+element_name(el) : "Unbekanntes Element";
        if(!el_seen)array_push(lines,"Dieses Element ist noch nicht gefunden.");
        else {
            array_push(lines,weapon_element_def(el).desc);
            array_push(lines,"Wirkt auf die Auto-Hits "+string(d.hits[0])+" bis "+string(d.hits[array_length(d.hits)-1])+".");
            if(talent_big_owned(n.id,el)){cost=talent_big_active(n.id)==el ? "Aktiv - Klick schaltet aus" : "Erlernt - Klick aktiviert";cost_col=mv3_col("green");}
            else {var have=floor(element_stock(el));cost=string(d.cost)+" "+element_name(el)+"-Partikel  (du hast "+string(have)+")"+(S.confirm==el ? "  -  nochmal klicken" : "");cost_col=have>=d.cost ? make_color_rgb(226,232,246) : make_color_rgb(255,120,110);cost_el=el;}
        }
    } else if(n.big) {
        var mv=weapon_moves(talent_class_key());
        for(var k=0;k<array_length(d.hits);k++){var hk=d.hits[k],have=d.max>1 ? rk>k : rk>0;array_push(lines,(have ? "[x] " : "[ ] ")+"Auto-Hit "+string(hk)+": "+mv[hk-1].name);keys[array_length(lines)-1]="hit:"+string(hk);}
        if(rk>=d.max){cost=ring ? "Element im Ring waehlen" : "Klick: Element waehlen";cost_col=mv3_col("green");}
    } else {
        var fk=variable_struct_get_names(d.fx),fkey=array_length(fk)>0 ? "fx:"+fk[0] : "";
        if(rk>0){array_push(lines,"Jetzt: "+talent_effect_text(d,rk));keys[array_length(lines)-1]=fkey;}
        if(rk<d.max){array_push(lines,(rk>0 ? "Naechster Rang: " : "")+talent_effect_text(d,rk+1));keys[array_length(lines)-1]=fkey;}
    }
    if(!(ring && el>=0)) {
        var need="";for(var k=0;k<array_length(d.req);k++){var rq=talent_find(d.req[k][0]);if(is_struct(rq) && talent_rank(rq.id)<d.req[k][1])need+=(need=="" ? "" : ", ")+rq.name+(d.req[k][1]>1 ? " (Rang "+string(d.req[k][1])+")" : "");}
        if(need!="")array_push(lines,"Braucht: "+need);
        if(cost=="" && rk<d.max){cost="Kosten: 1 Talentpunkt";cost_col=(global.talent_points>0 && need=="") ? make_color_rgb(226,232,246) : make_color_rgb(255,120,110);}
        else if(cost=="" && !n.big){cost="Voll ausgebaut";cost_col=mv3_col("green");}
    }
    var rank_txt=d.max>1 ? "Rang "+string(rk)+" / "+string(d.max) : (rk>0 ? "Erlernt" : "");
    var note=S.note_time>0 && S.sel==n.id ? S.note : "",sc=.82,wmax=300,any_key=false;
    for(var i=0;i<array_length(keys);i++)if(is_string(keys[i]) && keys[i]!="")any_key=true;
    var pin_hint=any_key ? (S.pin!="" ? "Zeile mit der Maus: Details" : "Shift halten: Fenster festhalten") : "";
    draw_set_font(-1);
    var bw=max(214,min(wmax,string_width(title)+string_width(rank_txt)*sc+76)),tw=bw-20,hh=30;
    for(var i=0;i<array_length(lines);i++)hh+=string_height_ext(lines[i],16,tw/sc)*sc+2;
    if(cost!="")hh+=20;if(note!="")hh+=18;if(pin_hint!="")hh+=18;hh+=6;
    // outer side of the node: above it in the upper half, below it in the lower half; kept inside the field
    var upper=n.y<_L.fy+_L.fh/2,off=n.r+(ring ? 74 : (n.big ? 30 : 14)),bx=clamp(round(n.x-bw/2),_L.fx+8,_L.fx+_L.fw-bw-8),by=upper ? n.y-off-hh : n.y+off;
    if(by<_L.fy+8)by=n.y+off;if(by+hh>_L.fy+_L.fh-8)by=n.y-off-hh;
    // dark card inside the star map (concept 01.12.2026)
    mv3_rect(bx+2,by+3,bw,hh,make_color_rgb(2,4,12),.5);
    mv3_rect(bx,by,bw,hh,make_color_rgb(14,20,46),.97);mv3_line_rect(bx,by,bw,hh,mv3_col("gold"));
    mv3_rect(bx+1,by+1,bw-2,24,make_color_rgb(8,12,30));
    var chip_icon=tv3_icon(d);
    if(sprite_exists(chip_icon))draw_sprite_stretched(chip_icon,clamp((ring && el>=0) ? tv3_icon_frame(d) : (rk<d.max ? rk : rk-1),0,sprite_get_number(chip_icon)-1),bx+3,by+2,22,22); // the look of the rank this click would give
    mv3_text(bx+(sprite_exists(chip_icon) ? 30 : 10),by+6,title,mv3_col("ivory"),.95);
    if(rank_txt!="")mv3_text(bx+bw-10,by+7,rank_txt,mv3_col("gold_light"),sc,fa_right);
    var yy=by+30,mx=device_mouse_x_to_gui(0),my=device_mouse_y_to_gui(0),detail="",detail_y=0;
    for(var i=0;i<array_length(lines);i++) {
        var lh=string_height_ext(lines[i],16,tw/sc)*sc+2,key=i<array_length(keys) && is_string(keys[i]) ? keys[i] : "";
        if(S.pin!="" && key!="" && point_in_rectangle(mx,my,bx,yy-1,bx+bw,yy+lh)){mv3_rect(bx+3,yy-1,bw-6,lh,mv3_col("gold_light"),.45);detail=key;detail_y=yy-1;}
        draw_set_color(make_color_rgb(226,232,246));draw_set_halign(fa_left);draw_set_valign(fa_top);draw_text_ext_transformed(bx+10,yy,lines[i],16,tw/sc,sc,sc,0);yy+=lh;
    }
    if(cost!="") {
        draw_set_color(mv3_col("gold"));draw_line(bx+8,yy+2,bx+bw-8,yy+2);
        if(cost_el>=0){mv3_crystal(bx+16,yy+12,6,element_color(cost_el,1));mv3_text(bx+28,yy+5,cost,cost_col,sc);} // the price shows the kind of particle
        else mv3_text(bx+10,yy+5,cost,cost_col,sc);
        yy+=20;
    }
    if(note!=""){mv3_text(bx+10,yy+1,note,mv3_col("red"),sc);yy+=18;}
    if(pin_hint!="")mv3_text(bx+10,yy+1,pin_hint,make_color_rgb(150,162,196),.74);
    S.box={x:bx,y:by,w:bw,h:hh};
    // details of the row under the mouse while the window is held (Doppelschnitt, Durchstoss, values ...)
    if(detail!=""){var dt=talent_attr_detail(detail,d),right=bx+bw+8+300<display_get_gui_width();tv3_panel_draw(right ? bx+bw+8 : bx-8,detail_y,dt.title,dt.lines,!right);}
    // live preview of the auto hits of a large node
    if(n.big){var pr=tv3_preview_rect(_L,n);tv3_preview_draw(pr.x,pr.y,pr.w,pr.h,n,(ring && el>=0 && el_seen) ? el : talent_big_active(n.id));}
    else if(is_struct(S.pv))S.pv=undefined;
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------------------------------------------------------- live preview
/// Live preview of a large node (user order 29.11.2026, review picture 2: no stand-in sprites, no invented attack). A
/// small scene is played into its own surface at world scale with the things the game itself uses: the figure's attack
/// sprites, the attack timelines (attack_timeline), the hit shapes (master_hit_shape), the effect functions of the
/// class weapons (vfx_slash_draw, class_effects_draw, class_fx_sprite) and a skeleton warrior of the forest as the
/// target. The hits of the node play one after the other in a loop. Before, this window drew a slime of the old
/// prototype (spr_fg_slime_idle) and hand-made arcs, because the first version of the talent screen was built without
/// a path to the real effects.
#macro TV3_PV_W 480
#macro TV3_PV_H 270
function tv3_preview_reset(_n,_el) {
    return {node:_n.id,el:_el,idx:0,clock:0,fired:false,fx:[],shots:[],struck:0,time:current_time};
}
/// One step of the preview scene (60 Hz clock like the weapons). Hero at hx, feet at fy, target at tx.
function tv3_preview_step(_pv,_n,_dt,_hx,_fy,_tx) {
    var d=_n.d,cls=talent_class_key(),k=d.hits[_pv.idx mod array_length(d.hits)],melee=cls=="Sword" || cls=="Samurai",samurai=cls=="Samurai";
    _pv.clock+=_dt*60;_pv.struck=max(0,_pv.struck-_dt);
    var dur=30,release=10;
    if(melee) {
        var tl=atl_get(master_chain_name()),stage=((k-1) mod 3)+1,tw=atl_time(tl,"windup",stage),th=atl_time(tl,"hitbox_on",stage),ev=undefined;
        for(var i=0;i<array_length(tl.events);i++)if(tl.events[i].ev=="hitbox_on" && tl.events[i].stage==stage)ev=tl.events[i];
        dur=(stage<3 ? atl_time(tl,"windup",stage+1) : tl.length)-tw;release=th-tw;
        if(!_pv.fired && _pv.clock>=release) {
            _pv.fired=true;
            var sh=master_hit_shape(k,samurai,ev.radius,ev.span);
            _pv.slash={stage:stage,span:sh.span,radius:sh.radius,life:ev.life,age:0,baked:sh.baked};
            if(sh.wave>0)array_push(_pv.fx,{kind:"sword_wave",x:_hx,y:_fy-10,sx:0,sy:0,damage:0,radius:sh.wave,duration:.42,age:0,ticks:0,angle:0});
            var hf=auto_hit_flourish_fx(cls,k,_hx,_fy-16,0,sh.radius,sh.span);if(is_struct(hf))array_push(_pv.fx,hf); // own look of the hit
            if(_tx-_hx<=sh.radius+12)_pv.struck=.18;
        }
    } else {
        var tl=class_move_timeline(k);dur=tl.events[0].dur;release=tl.events[1].t;
        if(!_pv.fired && _pv.clock>=release) {
            _pv.fired=true;
            if(cls=="Mage") {
                if(k==1 || k==5)for(var i=(k==5 ? -1 : 0);i<=(k==5 ? 1 : 0);i++)array_push(_pv.shots,{x:_hx+23,y:_fy-20,dir:i*14,v:10,row:0,r:10,life:40});
                if(k==2)array_push(_pv.fx,{kind:"mage_arc",x:_hx,y:_fy-10,sx:0,sy:0,damage:0,radius:155,duration:.42,age:0,ticks:0,angle:0});
                if(k==3)array_push(_pv.fx,{kind:"mage_circle",x:_tx,y:_fy-8,sx:0,sy:0,damage:0,radius:130,duration:.65,age:0,ticks:0,angle:0});
                if(k==4)array_push(_pv.fx,{kind:"mage_star",x:_tx,y:_fy-8,sx:_hx,sy:_fy-28,damage:0,radius:170,duration:1.25,age:0,ticks:0,angle:0});
                if(k==6)array_push(_pv.fx,{kind:"mage_star_nova",x:_tx,y:_fy-8,sx:_hx,sy:_fy-28,damage:0,radius:190,duration:1.55,age:0,ticks:0,angle:0});
            } else {
                if(k==4 || k==6)array_push(_pv.fx,{kind:"ranger_rain",x:_tx,y:_fy-8,sx:0,sy:0,damage:0,radius:k==6 ? 150 : 125,duration:k==6 ? 1.57 : 1.25,age:0,ticks:0,angle:0,waves:k==6 ? 7 : 5});
                else {var count=k==2 ? 3 : (k==3 ? 5 : (k==5 ? 7 : 1)),spread=k==5 ? 9 : 8;for(var i=0;i<count;i++)array_push(_pv.shots,{x:_hx+23,y:_fy-20,dir:(i-(count-1)*.5)*spread,v:16,row:4,r:5,life:30});}
            }
            var hf=auto_hit_flourish_fx(cls,k,_hx,_fy-16,0,60,30);if(is_struct(hf))array_push(_pv.fx,hf); // own look of the hit
        }
    }
    if(variable_struct_exists(_pv,"slash") && is_struct(_pv.slash)){_pv.slash.age+=_dt*60;if(_pv.slash.age>_pv.slash.life)_pv.slash=undefined;}
    // projectiles fly as in the game (speed in px per 60 Hz step) and end at the target
    for(var i=array_length(_pv.shots)-1;i>=0;i--) {
        var sh2=_pv.shots[i];sh2.x+=lengthdir_x(sh2.v*_dt*60,sh2.dir);sh2.y+=lengthdir_y(sh2.v*_dt*60,sh2.dir);sh2.life-=_dt*60;
        if(sh2.x>=_tx-8 && abs(sh2.y-(_fy-20))<26){_pv.struck=.18;array_delete(_pv.shots,i,1);continue;}
        if(sh2.life<=0 || sh2.x>TV3_PV_W+20)array_delete(_pv.shots,i,1);
    }
    // class effects age as in class_effects_step; their follow-up bursts are the same pictures
    for(var i=array_length(_pv.fx)-1;i>=0;i--) {
        var f=_pv.fx[i];f.age+=_dt;
        if(f.kind=="mage_circle" && f.age>=.3 && f.ticks==0){f.ticks++;_pv.struck=.18;array_push(_pv.fx,{kind:"burst2",x:f.x,y:f.y,sx:0,sy:0,damage:0,radius:f.radius,duration:.4,age:0,ticks:0,angle:0});}
        if((f.kind=="mage_star" || f.kind=="mage_star_nova") && f.age>=1 && f.ticks==0){f.ticks++;_pv.struck=.18;array_push(_pv.fx,{kind:"burst3",x:f.x,y:f.y,sx:0,sy:0,damage:0,radius:f.radius,duration:.4,age:0,ticks:0,angle:0});}
        if(f.kind=="mage_star_nova" && f.age>=1.32 && f.ticks==1){f.ticks++;_pv.struck=.18;array_push(_pv.fx,{kind:"burst3",x:f.x,y:f.y,sx:0,sy:0,damage:0,radius:f.radius*.85,duration:.4,age:0,ticks:0,angle:0});}
        if(f.kind=="ranger_rain" && f.age>=.4+f.ticks*.16 && f.ticks<f.waves){f.ticks++;_pv.struck=.12;array_push(_pv.fx,{kind:"burst5",x:f.x,y:f.y,sx:0,sy:0,damage:0,radius:f.radius*.45,duration:.4,age:0,ticks:0,angle:0});}
        if(f.kind=="mage_arc" && f.age>=.09 && f.ticks==0){f.ticks++;if(_tx-_hx<=f.radius)_pv.struck=.18;}
        if(f.age>=f.duration)array_delete(_pv.fx,i,1);
    }
    // next hit when the body is done and nothing of this one is left in the air
    if(_pv.clock>=dur+14 && array_length(_pv.shots)==0 && array_length(_pv.fx)==0){_pv.idx=(_pv.idx+1) mod array_length(d.hits);_pv.clock=0;_pv.fired=false;}
    return {k:k,dur:dur,melee:melee};
}
function tv3_preview_draw(_x,_y,_w,_h,_n,_el) {
    var S=tv3_state(),cls=talent_class_key(),actor=player_actor(cls),d=_n.d;
    if(!is_struct(S.pv) || S.pv.node!=_n.id || S.pv.el!=_el)S.pv=tv3_preview_reset(_n,_el);
    var pv=S.pv,dt=clamp((current_time-pv.time)/1000,0,.05);pv.time=current_time;
    var melee=cls=="Sword" || cls=="Samurai",hx=melee ? 170 : 110,fy=melee ? 176 : 190,tx=melee ? hx+(cls=="Samurai" ? 104 : 88) : 330;
    var info=tv3_preview_step(pv,_n,dt,hx,fy,tx),k=info.k;
    if(!surface_exists(S.surf))S.surf=surface_create(TV3_PV_W,TV3_PV_H);
    surface_set_target(S.surf);
    draw_clear(make_color_rgb(22,30,26));
    // ground: the forest floor of the level, cut around the scene (the same tiles the game draws)
    var floor_spr=asset_get_index("spr_master_ground");
    if(sprite_exists(floor_spr))draw_sprite_tiled_ext(floor_spr,0,0,0,1,1,make_color_rgb(150,150,150),1);
    draw_set_alpha(.35);draw_set_color(c_black);draw_ellipse(hx-16,fy-4,hx+16,fy+5,false);draw_ellipse(tx-15,fy-4,tx+15,fy+5,false);draw_set_alpha(1);
    // target: a skeleton warrior of the forest, as the game draws it
    var sk=asset_get_index("spr_master_skeleton_warrior_idle_left");if(!sprite_exists(sk))sk=asset_get_index("spr_master_skeleton_idle_left");
    if(sprite_exists(sk)){var sks=sprite_get_name(sk)=="spr_master_skeleton_idle_left" ? 1.4 : 1;draw_sprite_ext(sk,floor(current_time/260) mod sprite_get_number(sk),tx+(pv.struck>0 ? 2 : 0),fy,sks,sks,0,pv.struck>0 ? make_color_rgb(255,170,160) : c_white,1);}
    // effects behind the figure: class effects through the game's own drawing
    var keep=variable_global_exists("class_effects") ? global.class_effects : [];
    global.class_effects=pv.fx;class_effects_draw();global.class_effects=keep;
    // the figure: the same sprite and frame rule as ObjectPlayer (Step)
    var stage=melee ? ((k-1) mod 3)+1 : (cls=="Mage" ? (k==5 ? 1 : (k==6 ? 4 : k)) : (k==1 ? 1 : ((k==4 || k==6) ? 3 : 2)));
    var busy=pv.clock<info.dur,a=busy ? player_visual_asset(actor,"attack","right",stage) : player_visual_asset(actor,"idle","right");
    if(sprite_exists(a.sprite)) {
        var cnt=sprite_get_number(a.sprite),prog=clamp(pv.clock/max(1,info.dur),0,1),fr=busy ? clamp(floor(prog*cnt*(actor=="mage" ? 1.7 : (actor=="ranger" ? 2 : 1))),0,cnt-1) : (floor(current_time/250) mod cnt);
        if(busy && actor=="swordsman")fr=clamp(master_sword_frame(stage,atl_time(atl_get(master_chain_name()),"windup",stage)+pv.clock-1),0,cnt-1);
        draw_sprite_ext(a.sprite,fr,hx,fy,a.mirror,1,0,c_white,1);
    }
    // the stroke of the melee classes: the game's slash, unless the figure's frames carry it
    if(variable_struct_exists(pv,"slash") && is_struct(pv.slash) && !pv.slash.baked) {
        var rim=_el>=0 ? vfx_palette(element_vfx(_el))[1] : undefined;
        vfx_slash_draw(hx,fy,0,pv.slash.span,pv.slash.radius,clamp(pv.slash.age/max(1,pv.slash.life),0,1),pv.slash.stage,weapon_visual_tier(),rim);
    }
    for(var i=0;i<array_length(pv.shots);i++){var sh=pv.shots[i];class_fx_sprite(sh.row,.2,sh.x,sh.y,sh.r+12,sh.dir,1);}
    surface_reset_target();
    // window: frame, the scene scaled to it, the name of the running hit
    var mv=weapon_moves(cls);
    mv3_rect(_x+3,_y+4,_w,_h,make_color_rgb(6,10,24),.5);
    gpu_set_texfilter(true);draw_surface_stretched(S.surf,_x,_y,_w,_h);gpu_set_texfilter(false);
    mv3_rect(_x,_y+_h-22,_w,22,mv3_col("navy_dark"),.92);
    mv3_text(_x+_w/2,_y+_h-19,"Auto-Hit "+string(k)+": "+mv[k-1].name+(_el>=0 ? "  -  "+element_name(_el) : ""),mv3_col("ivory"),.85,fa_center);
    mv3_line_rect(_x,_y,_w,_h,mv3_col("gold"));mv3_line_rect(_x+1,_y+1,_w-2,_h-2,mv3_col("gold_light"));
    draw_set_alpha(1);draw_set_color(c_white);
}
