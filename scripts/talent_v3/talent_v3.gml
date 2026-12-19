/// Talent screen (layout of Codex of 29.11.2026, reworked the same day after the user's play test, review pictures 1, 2;
/// since 15.12.2026 the talent net: one node per rank, links in every direction, the compass as the start):
/// - the net of the class on a star map that uses the whole content area: four general areas (Kampf, Magie,
///   Bewegung, Ueberleben), the crown of the class above the compass and its foot below it; learned nodes are lit,
///   open ones (beside a learned node or the compass) gold, the rest grey;
/// - a left click on an open node learns it at once, a right click on a learned node takes it back when the rest
///   stays tied to the compass (talent_node_learn, talent_node_refund); there is no button;
/// - name, effect, rank and cost stand in a fixed window at the edge of the field (tv3_info_draw, since 06.12.2026);
/// - a large node whose ranks are complete opens its element ring with one more click (unfound elements: a neutral
///   "?" crystal); an owned element is switched with a click, a new one needs a second click to confirm its price;
/// - while a large node is under the mouse or its ring is open, a live preview plays its auto hits with the game's own
///   figure, timelines and effect functions (tv3_preview_draw).
/// Logic stays in scripts/talents (talent_node_learn, talent_node_refund, talent_big_buy, talent_big_set_active, talent_respec).

/// Shared layout of the talent and the equipment tab.
function talent_menu_layout(_local=false) {
    var L=mv3_layout(),hero_w=min(250,L.aw*.21),eq_w=min(320,L.aw*.29),fw=floor(L.aw*.56),open=!variable_global_exists("talent_stats_open") || global.talent_stats_open,sw=open ? min(236,floor(L.aw*.2)) : 22;
    // the talent field leaves a column for the values on the left (user order 01.12.2026, like the equipment tab); folded
    // in, it is a narrow tab and the tree fills the whole area (concept of the star-map tree, 01.12.2026)
    return {w:L.w,h:L.h,ax:L.ax,ay:L.ay,aw:L.aw,ah:L.ah,
        hero_x:L.ax,hero_w:hero_w,eq_x:L.ax+hero_w+12,eq_y:L.ay,eq_w:eq_w,eq_h:L.ah,bag_x:L.ax+hero_w+eq_w+24,bag_w:L.aw-hero_w-eq_w-24,
        sx:L.ax,sw:sw,fx:L.ax+sw+12,fy:L.ay,fw:L.aw-sw-12,fh:L.ah-60,cx:L.ax+fw+12,cw:L.aw-fw-12,px:L.ax+sw+12,py:L.ay+L.ah-52,pw:L.aw-sw-12,ph:52}; // bar of two rows (06.12.2026): points and experience, particles and keys
}
function tv3_state() {
    if(!variable_global_exists("tv3"))global.tv3={focus:"",sel:"",radial:"",el:-1,hover_el:-2,confirm:-1,note:"",note_time:0,pv:undefined,surf:-1,pin:"",rows:[],box:undefined,
        z:1,px:0,py:0,drag:false,dragged:false,drag_x:0,drag_y:0,drag_px:0,drag_py:0,pad_node:"",pad_t:0,pad_hold:false};
    return global.tv3;
}
// ---------------------------------------------------------------- zoom of the talent field
/// Zoom (user 02.12.2026: "in dem Talentefenster rein und raus scrollen ... fuer einen besseren Ueberblick"): mouse
/// wheel or RT / LT around the pointer, from the whole tree (1) to three-fold; dragging an empty spot with the left or
/// middle button moves the zoomed map. The node positions stay in map space (tv3_nodes); only drawing and the pointer
/// are transformed: screen = centre + (map - centre) * z + pan. The pan is held so the map always covers the field.
#macro TV3_ZOOM_MAX 3
function tv3_to_screen(_L,_x,_y) {var S=tv3_state(),cx=_L.fx+_L.fw/2,cy=_L.fy+_L.fh/2;return {x:cx+(_x-cx)*S.z+S.px,y:cy+(_y-cy)*S.z+S.py};}
function tv3_to_map(_L,_x,_y) {var S=tv3_state(),cx=_L.fx+_L.fw/2,cy=_L.fy+_L.fh/2;return {x:cx+(_x-cx-S.px)/S.z,y:cy+(_y-cy-S.py)/S.z};}
function tv3_zoom_clamp(_L) {var S=tv3_state();S.z=clamp(S.z,1,TV3_ZOOM_MAX);var ax=(S.z-1)*_L.fw/2,ay=(S.z-1)*_L.fh/2;S.px=clamp(S.px,-ax,ax);S.py=clamp(S.py,-ay,ay);}
/// Zoom to _z keeping the map point under the screen point (_sx, _sy) where it is.
function tv3_zoom_at(_L,_sx,_sy,_z) {
    var S=tv3_state(),m=tv3_to_map(_L,_sx,_sy),cx=_L.fx+_L.fw/2,cy=_L.fy+_L.fh/2;
    S.z=clamp(_z,1,TV3_ZOOM_MAX);S.px=_sx-cx-(m.x-cx)*S.z;S.py=_sy-cy-(m.y-cy)*S.z;tv3_zoom_clamp(_L);
}
function tv3_zoom_reset() {var S=tv3_state();S.z=1;S.px=0;S.py=0;S.drag=false;}
/// A node as it stands on the screen (zoomed position and radius), for the card and the preview beside it.
function tv3_screen_node(_L,_n) {
    var o={},k=variable_struct_get_names(_n);for(var i=0;i<array_length(k);i++)o[$ k[i]]=_n[$ k[i]];
    var p=tv3_to_screen(_L,_n.x,_n.y);o.x=p.x;o.y=p.y;o.r=_n.r*tv3_state().z;return o;
}
/// Pad on the talent tree (user 02.12.2026: "man kann mit dem nicht die einzelnen Talente anklicken"): the left stick
/// and the d-pad jump from the selected orb to the nearest orb in that direction; the pad's pointer sits on it, so A
/// learns and X takes back exactly like a click. A zoomed map follows the selection.
function tv3_pad_nav(_L,_nodes) {
    var P=pad_state(),S=tv3_state(),dt=clamp(delta_time/1000000,0,.1),dir=-1;
    if(pad_pressed("right"))dir=0;else if(pad_pressed("up"))dir=90;else if(pad_pressed("left"))dir=180;else if(pad_pressed("down"))dir=270;
    if(point_distance(0,0,P.lx,P.ly)>.55) {
        // a flick jumps once, holding repeats after a short wait
        S.pad_t-=dt;if(!S.pad_hold || S.pad_t<=0){dir=point_direction(0,0,P.lx,P.ly);S.pad_t=S.pad_hold ? .16 : .32;}S.pad_hold=true;
    } else {S.pad_hold=false;S.pad_t=0;}
    if(P.free)S.pad_node=""; // the right stick moved the pointer: the next jump starts from there
    var cur=S.pad_node!="" ? tv3_find(_L,S.pad_node) : undefined;
    if(dir<0) {
        if(is_struct(cur)){var p=tv3_to_screen(_L,cur.x,cur.y);if(!P.free && (abs(p.x-P.cursor_x)>.5 || abs(p.y-P.cursor_y)>.5))pad_pointer_set(p.x,p.y);} // stays on its orb while zooming
        return;
    }
    var from=is_struct(cur) ? {x:cur.x,y:cur.y} : tv3_to_map(_L,P.cursor_x,P.cursor_y),best=undefined,bs=1000000;
    for(var i=0;i<array_length(_nodes);i++) {
        var n=_nodes[i];if(n.id==S.pad_node)continue;
        var d=point_distance(from.x,from.y,n.x,n.y);if(d<1)continue;
        var off=abs(angle_difference(point_direction(from.x,from.y,n.x,n.y),dir));if(off>60)continue;
        var sc=d*(1+off/30);if(sc<bs){bs=sc;best=n;}
    }
    if(!is_struct(best))return;
    S.pad_node=best.id;
    var p=tv3_to_screen(_L,best.x,best.y),mg=48;
    if(p.x<_L.fx+mg)S.px+=_L.fx+mg-p.x;if(p.x>_L.fx+_L.fw-mg)S.px-=p.x-(_L.fx+_L.fw-mg);
    if(p.y<_L.fy+mg)S.py+=_L.fy+mg-p.y;if(p.y>_L.fy+_L.fh-mg)S.py-=p.y-(_L.fy+_L.fh-mg);
    tv3_zoom_clamp(_L);p=tv3_to_screen(_L,best.x,best.y);pad_pointer_set(p.x,p.y);
}
/// Scale of the net on the field: map units of talent_net_data, uniformly into the field around its middle.
function tv3_net_scale(_L) {return min(_L.fw/TALENT_NET_W,_L.fh/TALENT_NET_H);}
/// The compass on the field (start of the net) and any point of the net's map.
function tv3_net_point(_L,_mx,_my) {var k=tv3_net_scale(_L);return {x:round(_L.fx+_L.fw/2+_mx*k),y:round(_L.fy+_L.fh/2+_my*k)};}
function tv3_hub(_L) {return tv3_net_point(_L,TALENT_NET_HUB_X,TALENT_NET_HUB_Y);}
/// Nodes of the current class on the field: the nodes of talent_net ({id, grp, part, d, size, big, bigpart, mid, adj,
/// hub, need}, adj and the order the same) with their place x, y and radius r.
function tv3_nodes(_L) {
    // the layout of a class is fixed for a field size: built once and kept (the field asks for it many times per frame)
    var ckey=talent_class_key()+":"+string(_L.fx)+":"+string(_L.fy)+":"+string(_L.fw)+":"+string(_L.fh);
    if(variable_global_exists("tv3_layout") && global.tv3_layout.key==ckey)return global.tv3_layout.list;
    var N=talent_net(),list=[];
    for(var i=0;i<array_length(N.nodes);i++) {
        var o=N.nodes[i],n={},names=variable_struct_get_names(o);
        for(var j=0;j<array_length(names);j++)n[$ names[j]]=o[$ names[j]];
        var p=tv3_net_point(_L,o.mx,o.my);n.x=p.x;n.y=p.y;n.r=tt4_radius(o.size);
        array_push(list,n);
    }
    global.tv3_layout={key:ckey,list:list};
    return list;
}
/// A label on the map on a dark plate, so that the links under it do not cross the text (visual-qa 15.12.2026).
function tv3_map_label(_x,_y,_t,_col,_s) {
    var w=ui_text_w(_t,_s),h=ui_text_h(_t,_s);
    draw_set_alpha(.85);draw_set_color(make_color_rgb(9,13,30));draw_roundrect_ext(_x-w/2-3,_y-1,_x+w/2+3,_y+h+1,6,6,false);draw_set_alpha(1);
    mv3_text(_x,_y,_t,_col,_s,fa_center);
}
function talent_node_pos(_L,_d) {var n=tv3_nodes(_L);for(var i=0;i<array_length(n);i++)if(n[i].id==_d.id)return {x:n[i].x,y:n[i].y};return {x:-9999,y:-9999};}
/// 0 locked, 1 open (beside a learned node or the compass, the order of the large nodes kept), 2 learned, 3 learned
/// part of a large node with an active element.
function tv3_node_state(_n) {
    if(talent_node_learned(_n.id))return ((_n.big || _n.bigpart) && talent_big_active(_n.grp)>=0) ? 3 : 2;
    return talent_node_open(_n) ? 1 : 0;
}
/// Icon of a node: the sheet of Codex (icon_tal_<id>, three drafts to choose from, scripts/spell icon_variant) or the older single icon.
function tv3_icon(_d) {var t=asset_get_index("icon_tal_"+_d.id);return sprite_exists(t) ? t : asset_get_index(_d.icon);}
function tv3_icon_frame(_d) {return icon_variant(tv3_icon(_d));}
function tv3_radial_pos(_n,_k,_count) {var a=90+_k*360/_count;return {x:_n.x+lengthdir_x(54,a),y:_n.y+lengthdir_y(54,a)};} // clear of the ornate ring (03.12.2026: 46 -> 54)
/// Versions listed by name in the window of node _n: the owned and the found ones (tv3_info_draw).
function tv3_versions_found(_n,_els) {var c=0;for(var k=0;k<array_length(_els);k++)if(talent_big_owned(_n.id,_els[k]) || element_seen(_els[k]))c++;return c;}
/// Elements of the ring: all seven have a version since K54; an unfound one shows a grey "?" (until K54 three elements
/// and one "?" for the rest).
function tv3_radial_elements() {return talent_big_elements();}
function tv3_find(_L,_id) {var n=tv3_nodes(_L);for(var i=0;i<array_length(n);i++)if(n[i].id==_id)return n[i];return undefined;}
/// Shared area of two rectangles {x,y,w,h}.
function tv3_overlap(_a,_b) {return max(0,min(_a.x+_a.w,_b.x+_b.w)-max(_a.x,_b.x))*max(0,min(_a.y+_a.h,_b.y+_b.h)-max(_a.y,_b.y));}
/// A short refusal or hint in the window of the node it belongs to (the selected one when it was given; 06.12.2026: it
/// no longer moves on to the next node clicked within its 2.2 s).
function tv3_note(_text) {var S=tv3_state();S.note=_text;S.note_time=2.2;S.note_id=S.sel;}
/// Values beside the talent field (user order 01.12.2026, like the equipment tab): in a run the live values of the
/// figure, below them what the learned talents add together. Development builds: the test-point buttons at the bottom.
function talent_dev_buttons() {return boss_test_enabled();}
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
    for(var i=0;i<array_length(_lines);i++)h+=ui_text_ext_h(_lines[i],16,tw/sc,sc)+3;h+=6;
    var gw=display_get_gui_width(),gh=display_get_gui_height(),bx=_left ? _x-w : _x;bx=clamp(bx,6,gw-w-6);var by=clamp(_y,6,gh-h-6);
    mv3_rect(bx+2,by+3,w,h,make_color_rgb(2,4,12),.5);mv3_rect(bx,by,w,h,make_color_rgb(14,20,46),.97);mv3_line_rect(bx,by,w,h,mv3_col("line"));
    mv3_rect(bx+1,by+1,w-2,24,make_color_rgb(8,12,30));mv3_text(bx+10,by+6,_title,mv3_col("gold_light"),.9);
    var yy=by+30;
    for(var i=0;i<array_length(_lines);i++){draw_set_color(make_color_rgb(226,232,246));draw_set_halign(fa_left);draw_set_valign(fa_top);ui_text_ext(bx+10,yy,_lines[i],16,tw/sc,sc);yy+=ui_text_ext_h(_lines[i],16,tw/sc,sc)+3;}
}
function talent_map_step(_T,_mx,_my) {
    var L=talent_menu_layout(),S=tv3_state(),nodes=tv3_nodes(L),armed=global.talent_mouse_armed,click=(mouse_check_button_pressed(mb_left) || pad_pressed("click")) && armed,rclick=(mouse_check_button_pressed(mb_right) || pad_pressed("rclick")) && armed;
    S.note_time=max(0,S.note_time-delta_time/1000000);
    var dt=clamp(delta_time/1000000,0,.1);
    // pad: jump from orb to orb with the left stick or the d-pad; the pad's pointer then rests on the orb
    if(pad_in_use()){pad_snap_claim();if(S.radial=="")tv3_pad_nav(L,nodes);_mx=ui_mx();_my=ui_my();}
    // zoom around the pointer (mouse wheel, RT / LT) and moving the zoomed map by dragging an empty spot
    tv3_zoom_clamp(L);
    var inside=point_in_rectangle(_mx,_my,L.fx,L.fy,L.fx+L.fw,L.fy+L.fh);
    if(S.radial=="") {
        if(inside && mouse_wheel_up())tv3_zoom_at(L,_mx,_my,S.z*1.25);
        if(inside && mouse_wheel_down())tv3_zoom_at(L,_mx,_my,S.z/1.25);
        var zin=pad_held("zoom_in"),zout=pad_held("zoom_out");
        if(zin!=zout)tv3_zoom_at(L,inside ? _mx : L.fx+L.fw/2,inside ? _my : L.fy+L.fh/2,S.z*power(2.4,(zin ? 1 : -1)*dt));
    }
    if(S.drag) {
        if(!mouse_check_button(mb_left) && !mouse_check_button(mb_middle))S.drag=false;
        else {var ddx=_mx-S.drag_x,ddy=_my-S.drag_y;if(!S.dragged && point_distance(0,0,ddx,ddy)>4)S.dragged=true;if(S.dragged){S.px=S.drag_px+ddx;S.py=S.drag_py+ddy;tv3_zoom_clamp(L);}}
    }
    // hit tests of orbs and the element ring run in map space
    var mp=inside ? tv3_to_map(L,_mx,_my) : {x:-100000,y:-100000},fmx=mp.x,fmy=mp.y;
    if(!S.drag && S.z>1.001 && inside && S.radial=="" && (mouse_check_button_pressed(mb_left) || mouse_check_button_pressed(mb_middle))) {
        var on=false;for(var i=0;i<array_length(nodes);i++)if(point_distance(fmx,fmy,nodes[i].x,nodes[i].y)<=nodes[i].r+5)on=true;
        if(!on){S.drag=true;S.dragged=false;S.drag_x=_mx;S.drag_y=_my;S.drag_px=S.px;S.drag_py=S.py;}
    }
    if(S.drag && S.dragged){S.focus="";global.talent_mouse_armed=false;return;} // while the map moves nothing is hovered or clicked
    var tg=talent_stats_toggle_rect(L);
    if(click && point_in_rectangle(_mx,_my,tg.x,tg.y,tg.x+tg.w,tg.y+tg.h)){global.talent_stats_open=!talent_stats_open();global.talent_mouse_armed=false;fg_sfx("ui_click");return;}
    // Shift holds the window of a node (user order 01.12.2026): it stays when the mouse leaves the node, the mouse can
    // enter it and its rows open their details; nothing is learned meanwhile
    if(!keyboard_check(vk_shift) || S.radial!="")S.pin="";
    else if(S.pin=="" && S.focus!="")S.pin=S.focus;
    if(S.pin!=""){S.focus=S.pin;return;}
    if(talent_dev_buttons() && click)for(var i=0;i<3;i++){var dr=talent_dev_rect(L,i);if(point_in_rectangle(_mx,_my,dr.x,dr.y,dr.x+dr.w,dr.y+dr.h)){global.talent_mouse_armed=false;fg_sfx("ui_click");talent_test_points([10,100,-1][i]);return;}}
    if(keyboard_check_pressed(ord("R"))){if(talent_respec()){fg_sfx("spell_upgrade");feedback_toast_add("Talente zurueckgesetzt - Punkte erstattet",make_color_rgb(242,206,120));}}
    S.focus="";S.hover_el=-2;
    if(S.radial!="") {
        var n=tv3_find(L,S.radial);if(!is_struct(n) || !talent_big_reached(n.id)){S.radial="";S.confirm=-1;return;}
        var els=tv3_radial_elements(),hit=false;S.focus=S.radial;
        for(var k=0;k<array_length(els);k++) {
            var p=tv3_radial_pos(n,k,array_length(els));if(point_distance(fmx,fmy,p.x,p.y)>17)continue;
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
    for(var i=0;i<array_length(nodes);i++)if(point_distance(fmx,fmy,nodes[i].x,nodes[i].y)<=nodes[i].r+5)S.focus=nodes[i].id;
    if(S.focus=="" || (!click && !rclick))return;
    var n=tv3_find(L,S.focus);S.sel=S.focus;global.talent_mouse_armed=false;
    if(rclick) {
        var why=talent_node_refund_block_reason(n.id);
        if(why=="" && talent_node_refund(n.id))fg_sfx("ui_back");else {tv3_note(why);fg_sfx("ui_back");}
        return;
    }
    // a learned medallion opens the element ring with this further click once every rank of its large node is learned
    if(n.big && talent_node_learned(n.id) && !variable_struct_exists(n.d,"no_element")) {
        if(talent_big_reached(n.grp)){S.radial=n.id;S.el=-1;S.confirm=-1;fg_sfx("ui_click");}
        else {tv3_note("Das Element waehlst du, wenn auch der Knoten daneben erlernt ist");fg_sfx("ui_back");}
        return;
    }
    var block=talent_node_block_reason(n.id);
    if(block=="" && talent_node_learn(n.id))fg_sfx("spell_upgrade");else {tv3_note(block);fg_sfx("ui_back");}
}

function talent_map_draw(_T) {
    var L=talent_menu_layout(),S=tv3_state(),nodes=tv3_nodes(L),t=current_time/1000;
    var cx=L.fx+L.fw/2,cy=L.fy+L.fh/2,hub=tv3_hub(L),hx=hub.x,hy=hub.y;
    talent_stats_draw(L);tv3_zoom_clamp(L);
    // round pictures of the medallions are made before the field's own surface is set (tt4_round_icon draws to a surface)
    for(var i=0;i<array_length(nodes);i++)if(nodes[i].size>TT4_SMALL){var ic=tv3_icon(nodes[i].d);if(sprite_exists(ic)){var fr=clamp(tv3_icon_frame(nodes[i].d),0,sprite_get_number(ic)-1);tt4_round_icon(ic,fr,false);tt4_round_icon(ic,fr,true);}}
    // The field is drawn into its own surface at the window's resolution, so a zoomed map is cut at the field's edge.
    // Two transforms: field space (background, labels, overlays) and map space (orbs and lines, zoomed and moved).
    var rs=max(1,window_get_width()/max(1,display_get_gui_width())),sw=max(1,ceil(L.fw*rs)),sh=max(1,ceil(L.fh*rs)); // rs: not k, the loops below count with k
    // created and freed within this draw (a surface number kept across frames can pass to another system after a loss)
    var surf=surface_create(sw,sh);if(!surface_exists(surf))return;
    var old_world=matrix_get(matrix_world),m_field=matrix_build(-L.fx*rs,-L.fy*rs,0,0,0,0,rs,rs,1);
    var m_map=matrix_build((cx*(1-S.z)+S.px-L.fx)*rs,(cy*(1-S.z)+S.py-L.fy)*rs,0,0,0,0,S.z*rs,S.z*rs,1);
    surface_set_target(surf);draw_clear_alpha(c_black,1);gpu_set_colorwriteenable(true,true,true,false);matrix_set(matrix_world,m_field); // alpha stays 1: an opaque card
    // the tree as a star map (scripts/talent_tree_v4, user choice 01.12.2026): dark field, fine curved lines, compass
    tt4_field_draw(L.fx,L.fy,L.fw,L.fh);
    var labels=[["Kampf",L.fx+14,L.fy+10,fa_left],["Magie",L.fx+L.fw-14,L.fy+10,fa_right],["Bewegung",L.fx+14,L.fy+L.fh-24,fa_left],["Ueberleben",L.fx+L.fw-14,L.fy+L.fh-24,fa_right]];
    for(var i=0;i<4;i++)mv3_text(labels[i][1],labels[i][2],labels[i][0],make_color_rgb(150,165,210),.8,labels[i][3]);
    matrix_set(matrix_world,m_map);draw_set_circle_precision(S.z*rs>1.6 ? 48 : 24);
    // the links of the net, bowed away from the compass: lit between two learned nodes, gold from a learned node (or
    // the compass) to an open one, dark otherwise; the name of the class stands in its crown above the compass
    var st=array_create(array_length(nodes),0);for(var i=0;i<array_length(nodes);i++)st[i]=tv3_node_state(nodes[i]);
    for(var i=0;i<array_length(nodes);i++) {
        var n=nodes[i];
        if(n.hub)tt4_link_draw(hx,hy,n.x,n.y,st[i]>=2 ? 2 : (st[i]==1 ? 1 : 0),hx,hy);
        for(var k=0;k<array_length(n.adj);k++){var j=n.adj[k];if(j<i)continue;var a=st[i]>=2,b=st[j]>=2;tt4_link_draw(n.x,n.y,nodes[j].x,nodes[j].y,(a && b) ? 2 : ((a && st[j]==1) || (b && st[i]==1) ? 1 : 0),hx,hy);}
    }
    tt4_hub_draw(hx,hy);
    var cn=tv3_net_point(L,TALENT_NET_HUB_X,TALENT_NET_HUB_Y-70);tv3_map_label(cn.x,cn.y,string_upper(mv3_class_name()),make_color_rgb(150,165,210),.72); // under the nodes
    for(var i=0;i<array_length(nodes);i++) {
        var n=nodes[i],focus=S.focus==n.id || S.sel==n.id,ae=(n.big || n.bigpart) ? talent_big_active(n.grp) : -1,col=ae>=0 ? element_color(ae,1) : c_white;
        tt4_node_draw(n.x,n.y,n.size,st[i],col,n.size>TT4_SMALL ? tv3_icon(n.d) : -1,focus,n.bigpart ? n.part-1 : tv3_icon_frame(n.d));
    }
    // the labels of the large nodes after every node, below the lower point of the large ring (visual-qa 15.12.2026:
    // links and neighbours crossed them when each was drawn with its own node)
    for(var i=0;i<array_length(nodes);i++){var n=nodes[i];if(n.big)tv3_map_label(n.x,n.y+n.r+12,(variable_struct_exists(n.d,"label") ? n.d.label : "Hit "+string(n.d.hits[0])+"-"+string(n.d.hits[array_length(n.d.hits)-1])),st[i]>=1 ? mv3_col("gold_light") : make_color_rgb(120,126,150),.7);}
    // the node of the window (06.12.2026): the window stands at the edge of the field, a light gold ring ties it to its node
    var wid=S.radial!="" ? S.radial : S.focus,wn=wid!="" && S.radial=="" ? tv3_find(L,wid) : undefined;
    if(is_struct(wn)){var wr=wn.r+(wn.size==TT4_BIG ? 13 : (wn.size>TT4_SMALL ? 6 : 4));draw_set_color(mv3_col("gold_light"));draw_circle(wn.x,wn.y,wr,true);draw_circle(wn.x,wn.y,wr+1,true);}
    if(S.radial!="") {
        var n=tv3_find(L,S.radial);
        if(is_struct(n)) {
            matrix_set(matrix_world,m_field);
            draw_set_alpha(.62);draw_set_color(make_color_rgb(8,12,26));draw_rectangle(L.fx+4,L.fy+4,L.fx+L.fw-4,L.fy+L.fh-4,false);draw_set_alpha(1);
            matrix_set(matrix_world,m_map);
            var els=tv3_radial_elements(),act_el=talent_big_active(n.id);
            // the spokes first, from the rim of the node: they must not cross its picture (visual-qa K59)
            draw_set_color(mv3_col("gold"));for(var k=0;k<array_length(els);k++){var p=tv3_radial_pos(n,k,array_length(els)),a=point_direction(n.x,n.y,p.x,p.y);draw_line_width(n.x+lengthdir_x(26,a),n.y+lengthdir_y(26,a),p.x,p.y,2);}
            tt4_node_draw(n.x,n.y,TT4_BIG,tv3_node_state(n),act_el>=0 ? element_color(act_el,1) : c_white,tv3_icon(n.d),true,tv3_icon_frame(n.d));
            draw_set_circle_precision(48);
            for(var k=0;k<array_length(els);k++) {
                var p=tv3_radial_pos(n,k,array_length(els)),el=els[k],seen=el>=0 && element_seen(el),spr=seen ? element_sprite(el,false) : -1;
                mv3_orb(p.x,p.y,15,seen ? 3 : 0,seen ? element_color(el,1) : c_white,-1,S.el==el || S.hover_el==el);
                if(!seen){mv3_crystal(p.x,p.y,8,make_color_rgb(150,150,158));mv3_text(p.x,p.y-8,"?",c_white,1.1,fa_center);} // unknown: a neutral crystal, no colour
                else {
                    if(spr>=0)draw_sprite(spr,0,p.x,p.y);else mv3_crystal(p.x,p.y,8,merge_color(element_color(el,1),c_white,.4)); // the sign of the element, as in the bar (visual-qa K59)
                    // owned: a 2 px light gold ring; the active one also a white outer ring (visual-qa K59: owned and active were hard to see)
                    if(talent_big_owned(n.id,el)){draw_set_color(mv3_col("gold_light"));draw_circle(p.x,p.y,18,true);draw_circle(p.x,p.y,19,true);
                        if(act_el==el){draw_set_color(c_white);draw_circle(p.x,p.y,21,true);}}
                }
            }
            draw_set_circle_precision(S.z*rs>1.6 ? 48 : 24); // back to the map's own
            // the keys of the ring stand in the window of the node (tv3_info_draw)
        }
    }
    matrix_set(matrix_world,m_field);
    if(S.z>1.01){var zt="Zoom "+string(round(S.z*100))+" %   "+pad_hint("Mausrad: zoomen   Ziehen: verschieben","RT / LT: zoomen"),zw=ui_text_w(zt,.75)+20;
        mv3_rect(cx-zw/2,L.fy+5,zw,19,make_color_rgb(8,12,30),.9);mv3_text(cx,L.fy+8,zt,make_color_rgb(170,184,226),.75,fa_center);} // readable over the orbs
    draw_set_circle_precision(24);matrix_set(matrix_world,old_world);gpu_set_colorwriteenable(true,true,true,true);surface_reset_target();
    gpu_set_texfilter(rs>1.001);draw_surface_ext(surf,L.fx,L.fy,1/rs,1/rs,0,c_white,1);gpu_set_texfilter(false);surface_free(surf);
    tv3_info_draw(L);
    talent_bar_draw(L);
}
/// Bar under the talent field (user 05./06.12.2026, play test 2 and 15): first row the talent points and the experience
/// of the account up to the next point (one point per account level, scripts/savegame), second row the elemental
/// particles of every found element behind the pearl of Codex (spr_ui_particle) and the keys of the tab.
function talent_bar_draw(_L) {
    var x0=_L.px,y0=_L.py,ink=mv3_col("ink"),soft=mv3_col("ink_soft"); // the muted text of the dark card (K75; until then a darker grey on ivory)
    mv3_rect(x0,y0,_L.pw,_L.ph,mv3_col("card"));mv3_line_rect(x0,y0,_L.pw,_L.ph,mv3_col("line"));
    draw_set_color(mv3_col("ivory_dark"));draw_line(x0+12,y0+26,x0+_L.pw-12,y0+26);
    mv3_text(x0+14,y0+5,"Talentpunkte",ink,.9);
    var pts=global.talent_points;for(var p=0;p<min(10,max(7,pts));p++){var dx=x0+130+p*17;draw_set_color(p<pts ? mv3_col("blue") : mv3_col("track"));draw_circle(dx,y0+13,6,false);draw_set_color(mv3_col("gold"));draw_circle(dx,y0+13,6,true);}
    if(pts>10)mv3_text(x0+305,y0+5,"+"+string(pts-10),ink,.9);
    // experience of the account: level, a bar of the current level and what is missing for the next point
    var g=savegame_progress(savegame_state().xp),bx=x0+382,bw=110,fill=g.need>0 ? clamp(g.into/g.need,0,1) : 0;
    mv3_text(bx-8,y0+5,"Stufe "+string(g.level),ink,.9,fa_right);
    mv3_rect(bx,y0+9,bw,8,mv3_col("track"));mv3_rect(bx,y0+9,round(bw*fill),8,mv3_col("blue"));mv3_line_rect(bx,y0+9,bw,8,mv3_col("line"));
    mv3_text(bx+bw+8,y0+7,mv3_number(g.into)+" / "+mv3_number(g.need)+" EP - noch "+mv3_number(max(0,g.need-g.into))+" bis zum naechsten Talentpunkt",soft,.76);
    // particles of every found element (the same symbols and counter text as the HUD, scripts/elements)
    var px=x0+14,py=y0+38,ps=asset_get_index("spr_ui_particle");draw_set_font(-1);
    if(sprite_exists(ps))draw_sprite(ps,floor(current_time/140) mod sprite_get_number(ps),px+8,py);
    mv3_text(px+20,py-7,"Partikel",ink,.8);px+=20+ui_text_w("Partikel",.8)+16;
    var any=false;
    for(var i=0;i<ELEMENT_COUNT;i++){if(!element_seen(i))continue;any=true;
        var spr=element_sprite(i,false),txt=element_hud_text(floor(element_stock(i)));
        if(spr>=0)draw_sprite(spr,floor(current_time/110) mod sprite_get_number(spr),px+8,py);else mv3_crystal(px+8,py,6,element_color(i,1));
        mv3_text(px+19,py-7,txt,ink,.8);px+=ui_text_w(txt,.8)+28;}
    if(!any){mv3_text(px,py-7,"noch kein Element gefunden",soft,.8);px+=ui_text_w("noch kein Element gefunden",.8);}
    // the keys right of the counters: the longest form that leaves the counters free (seven found elements leave less room)
    var hints=[pad_hint("Linksklick: erlernen   Rechtsklick: verlernen   Mausrad: zoomen   [R] alles zuruecksetzen","Stick: Talent waehlen   A: erlernen   X: verlernen   RT / LT: zoomen"),
            pad_hint("Links: erlernen  Rechts: verlernen  Rad: zoomen  R: zuruecksetzen","A: erlernen  X: verlernen  RT / LT: zoomen"),pad_hint("Links: erlernen  Rechts: verlernen","A: erlernen  X: verlernen")];
    for(var i=0;i<array_length(hints);i++)if(x0+_L.pw-14-ui_text_w(hints[i],.74)>=px+12){mv3_text(x0+_L.pw-14,y0+31,hints[i],soft,.74,fa_right);break;}
}
/// Window of the node under the mouse or of the open ring (user 06.12.2026, play test 14): a fixed panel at the right
/// edge of the field, its text on top and the live preview of a large node below it; it moves to the left edge when the
/// node or its ring would lie under it. Until 06.12.2026 a card stood at the node and the preview in a free corner.
/// Text: name, rank, kind, what the node does (large nodes: their description, then their hits), requirements, the
/// elemental versions with price and own stock, the cost or the reason a click is refused. In a run the tab is an
/// overview: the window says where talents and elements are chosen instead of offering a click (play test 16).
#macro TV3_INFO_W 392
/// Description of a node without the "Grosser Knoten (date)." / "Mittlerer Knoten." head of its data (the kind has its own line).
function tv3_plain(_t) {
    if(string_copy(_t,1,14)=="Grosser Knoten" || string_copy(_t,1,16)=="Mittlerer Knoten"){var q=string_pos(". ",_t);if(q>0)return string_delete(_t,1,q+1);}
    return _t;
}
/// Rectangle of the window (height _h): the right edge of the field unless the node (_keep around it) lies under it, then
/// the left edge; when both touch it (zoomed in), the side with less overlap.
function tv3_info_rect(_L,_n,_h,_keep) {
    var k={x:_n.x-_keep,y:_n.y-_keep,w:2*_keep,h:2*_keep},r={x:_L.fx+_L.fw-TV3_INFO_W-8,y:_L.fy+8,w:TV3_INFO_W,h:_h},l={x:_L.fx+8,y:_L.fy+8,w:TV3_INFO_W,h:_h};
    var cr=tv3_overlap(r,k);if(cr<=0)return r;
    return tv3_overlap(l,k)<cr ? l : r;
}
function tv3_info_draw(_L) {
    var S=tv3_state(),nid=S.radial!="" ? S.radial : S.focus;
    if(nid==""){if(is_struct(S.pv))S.pv=undefined;return;}
    var n=tv3_find(_L,nid);if(!is_struct(n))return;
    n=tv3_screen_node(_L,n); // the node as it is shown (zoomed and moved): the window keeps it free
    var d=n.d,rk=talent_rank(n.grp),learned=talent_node_learned(n.id),ring=n.big && S.radial==n.id,el=ring ? (S.hover_el>=0 ? S.hover_el : S.el) : -1,el_seen=el>=0 && element_seen(el);
    var title=d.name,kind="",lines=[],keys=[],cost="",cost_col=make_color_rgb(226,232,246),cost_el=-1,act="",act_col=make_color_rgb(86,186,110),els=[]; // lighter than the menu green: small text on the dark window
    var hits=(n.big || n.bigpart) ? array_length(d.hits) : 0,versions=n.big && !variable_struct_exists(d,"no_element");
    if(n.big)kind="Grosser Knoten"+(hits>1 ? " - Auto-Hits "+string(d.hits[0])+" bis "+string(d.hits[hits-1]) : (hits==1 ? " - Auto-Hit "+string(d.hits[0]) : ""));
    else if(n.bigpart){kind="Teil des grossen Knotens "+d.name;title=d.name+" "+["","II","III"][clamp(n.part-1,0,2)];}
    else if(n.mid)kind="Mittlerer Knoten";
    if(ring && el>=0) {
        title=el_seen ? d.name+": "+element_name(el) : "Unbekanntes Element";
        if(!el_seen)array_push(lines,"Dieses Element ist noch nicht gefunden.");
        else {
            array_push(lines,weapon_element_text(el)); // wind, earth, light, dark: the archetype of the forms
            array_push(lines,hits>0 ? "Wirkt auf die Auto-Hits "+string(d.hits[0])+" bis "+string(d.hits[hits-1])+"." : "Wirkt auf die Entladung."); // the charge node has no hits of its own
            if(talent_big_owned(n.id,el)){cost=talent_big_active(n.id)==el ? "Aktiv - Klick schaltet aus" : "Erlernt - Klick aktiviert";cost_col=mv3_col("green");}
            else {var have=floor(element_stock(el));cost=string(d.cost)+" "+element_name(el)+"-Partikel  (du hast "+string(have)+")"+(S.confirm==el ? "  -  nochmal klicken" : "");cost_col=have>=d.cost ? make_color_rgb(226,232,246) : make_color_rgb(255,120,110);cost_el=el;}
        }
    } else if(n.big) {
        array_push(lines,tv3_plain(d.desc)); // what the node does (play test 16: "Ladung" and "Klingentanz" showed only their hits)
        var mv=weapon_moves(talent_class_key());
        // one hit per rank only when the node has as many ranks as hits (the core: hits 2 and 3); hits 7-9 all come with rank 1
        var per=d.max>1 && d.max==hits;
        for(var k=0;k<hits;k++){var hk=d.hits[k],have=per ? rk>k : rk>0;array_push(lines,(have ? "[x] " : "[ ] ")+"Auto-Hit "+string(hk)+": "+mv[hk-1].name+(per && k>0 ? " (Knoten daneben)" : ""));keys[array_length(lines)-1]="hit:"+string(hk);}
        if(versions)els=talent_big_elements();
        if(rk>=d.max && versions && !ring)act="Klick: Element waehlen";
        else if(learned && versions && !ring)array_push(lines,"Das Element waehlst du, wenn auch der Knoten daneben erlernt ist.");
    } else if(n.bigpart) { // a further rank of a large node: its own auto hit, or the "Rang 2" of its description
        if(d.max==hits && n.part<=hits){var hk=d.hits[n.part-1];array_push(lines,"Auto-Hit "+string(hk)+": "+weapon_moves(talent_class_key())[hk-1].name);keys[array_length(lines)-1]="hit:"+string(hk);}
        else {var q=string_pos("Rang "+string(n.part)+": ",d.desc),tx=q>0 ? string_delete(d.desc,1,q+7) : tv3_plain(d.desc),e=string_pos(".",tx);array_push(lines,e>0 ? string_copy(tx,1,e) : tx);}
    } else {
        var fk=variable_struct_get_names(d.fx),fkey=array_length(fk)>0 ? "fx:"+fk[0] : "";
        array_push(lines,tv3_plain(talent_effect_text(d,1)));keys[array_length(lines)-1]=fkey;
        if(d.max>1){array_push(lines,"Knoten dieser Art: "+string(rk)+" von "+string(d.max)+" erlernt"+(rk>1 ? ", zusammen "+tv3_plain(talent_effect_text(d,rk)) : ""));keys[array_length(lines)-1]=fkey;}
    }
    if(!(ring && el>=0)) {
        var need="";
        if(!learned){if(!talent_node_need_met(n)){var q=talent_find(n.need[0]);need=q.name+(n.need[1]>1 ? " (alle "+string(n.need[1])+" Knoten)" : "");}else if(!talent_node_reached(n))need="einen erlernten Nachbarn";}
        if(need!="")array_push(lines,"Braucht: "+need);
        if(!learned){cost="Kosten: 1 Talentpunkt";cost_col=(global.talent_points>0 && need=="") ? make_color_rgb(226,232,246) : make_color_rgb(255,120,110);}
        else if(!n.big){cost="Erlernt";cost_col=mv3_col("green");}
    }
    // the keys of the open ring stand in the window, also while an element is shown (until 06.12.2026 a bar in the field that the window covered)
    if(ring)act=pad_hint("Klick: Element waehlen   Esc, Rechtsklick oder daneben klicken: schliessen","A: Element waehlen   B, X oder A daneben: schliessen");
    var rank_txt=learned ? "Erlernt" : "";
    var note=S.note_time>0 && variable_struct_exists(S,"note_id") && S.note_id==n.id ? S.note : "",sc=.82,any_key=false;
    for(var i=0;i<array_length(keys);i++)if(is_string(keys[i]) && keys[i]!="")any_key=true;
    var pin_hint=any_key ? (S.pin!="" ? "Zeile mit der Maus: Details" : "Shift halten: Fenster festhalten") : "";
    // height of the text; the preview below it shrinks (same aspect) when the field is too low for both
    draw_set_font(-1);
    var bw=TV3_INFO_W,tw=bw-20,hh=30+(kind!="" ? 16 : 0);
    for(var i=0;i<array_length(lines);i++)hh+=ui_text_ext_h(lines[i],16,tw/sc,sc)+2;
    if(array_length(els)>0){var vf=tv3_versions_found(n,els);hh+=22+18*(ceil(vf/2)+(vf<array_length(els) ? 1 : 0));} // found ones in two columns, the rest in one line (K59: seven elements)
    if(cost!="")hh+=20;if(act!="")hh+=ui_text_ext_h(act,16,tw/sc,sc)+4;if(note!="")hh+=ui_text_ext_h(note,16,tw/sc,sc)+2;if(pin_hint!="")hh+=18;hh+=6;hh=ceil(hh);
    var video=n.big && hits>0,vw=bw-20,vh=video ? round(vw*TV3_PV_H/TV3_PV_W) : 0;
    if(video && hh+vh+10>_L.fh-16){vh=max(96,floor(_L.fh-16-hh-10));vw=round(vh*TV3_PV_W/TV3_PV_H);}
    var th=hh+(video ? vh+10 : 0);
    // the element ring reaches 54 + 18 map pixels from the orb (tv3_radial_pos, outline of an owned element)
    var keep=ring ? 74*S.z : n.r+16,R=tv3_info_rect(_L,n,th,keep),bx=R.x,by=R.y;
    mv3_rect(bx+2,by+3,bw,th,make_color_rgb(2,4,12),.5);
    mv3_rect(bx,by,bw,th,make_color_rgb(14,20,46));mv3_line_rect(bx,by,bw,th,mv3_col("line"));
    mv3_rect(bx+1,by+1,bw-2,24,make_color_rgb(8,12,30));
    var chip_icon=tv3_icon(d);
    if(sprite_exists(chip_icon)){var ci=tt4_round_icon(chip_icon,clamp((ring && el>=0) ? tv3_icon_frame(d) : n.part-1,0,sprite_get_number(chip_icon)-1)); // the look of the rank of this node, round like the medallions
        if(ci>=0){draw_set_color(mv3_col("gold"));draw_circle(bx+14,by+13,12,false);draw_sprite_ext(ci,0,bx+14,by+13,20/sprite_get_width(ci),20/sprite_get_width(ci),0,c_white,1);}}
    mv3_text(bx+(sprite_exists(chip_icon) ? 30 : 10),by+5,title,mv3_col("ivory"),.95);
    if(rank_txt!="")mv3_text(bx+bw-10,by+5,rank_txt,mv3_col("gold_light"),sc,fa_right);
    var yy=by+30,mx=ui_mx(),my=ui_my(),detail="",detail_y=0;
    if(kind!=""){mv3_text(bx+10,yy,kind,make_color_rgb(150,162,196),.74);yy+=16;}
    for(var i=0;i<array_length(lines);i++) {
        var lh=ui_text_ext_h(lines[i],16,tw/sc,sc)+2,key=i<array_length(keys) && is_string(keys[i]) ? keys[i] : "";
        if(S.pin!="" && key!="" && point_in_rectangle(mx,my,bx,yy-1,bx+bw,yy+lh)){mv3_rect(bx+3,yy-1,bw-6,lh,mv3_col("sel"),.9);detail=key;detail_y=yy-1;}
        draw_set_color(make_color_rgb(226,232,246));draw_set_halign(fa_left);draw_set_valign(fa_top);ui_text_ext(bx+10,yy,lines[i],16,tw/sc,sc);yy+=lh;
    }
    // elemental versions: price, own stock, what is learned or active (play test 16: the stock per element was not seen)
    if(array_length(els)>0) {
        draw_set_color(mv3_col("gold"));draw_line(bx+8,yy+3,bx+bw-8,yy+3);
        mv3_text(bx+10,yy+6,"Elementarversionen: je "+string(d.cost)+" Partikel",mv3_col("gold_light"),.78);yy+=22;
        // K59: seven elements; the found ones in two columns (owned: "aktiv"/"erlernt", else the own stock, red below the
        // price), the unfound ones in one line
        var cw2=floor((bw-20)/2),ci=0,unseen=0,grey=make_color_rgb(150,162,196);
        for(var k=0;k<array_length(els);k++){var e=els[k],own=talent_big_owned(n.id,e);if(!own && !element_seen(e)){unseen++;continue;}
            var cx=bx+10+ci*cw2,spr=element_sprite(e,false),txt,col;
            if(own){txt=talent_big_active(n.id)==e ? "aktiv" : "erlernt";col=mv3_col("green");}
            else {var have=floor(element_stock(e));txt=element_hud_text(have);col=have>=d.cost ? make_color_rgb(226,232,246) : make_color_rgb(255,120,110);}
            if(spr>=0)draw_sprite(spr,0,cx+8,yy+8);else mv3_crystal(cx+8,yy+8,6,element_color(e,1));
            mv3_text(cx+22,yy+1,element_name(e),make_color_rgb(226,232,246),.8);mv3_text(cx+cw2-8,yy+1,txt,col,.8,fa_right);
            ci++;if(ci==2){ci=0;yy+=18;}}
        if(ci>0)yy+=18;
        if(unseen>0){mv3_crystal(bx+18,yy+8,6,make_color_rgb(150,150,158));mv3_text(bx+32,yy+1,string(unseen)+(unseen==1 ? " Element" : " Elemente")+" noch nicht gefunden",grey,.8);yy+=18;}
    }
    if(cost!="") {
        draw_set_color(mv3_col("gold"));draw_line(bx+8,yy+2,bx+bw-8,yy+2);
        if(cost_el>=0){var cs=element_sprite(cost_el,false);if(cs>=0)draw_sprite(cs,0,bx+16,yy+12);else mv3_crystal(bx+16,yy+12,6,element_color(cost_el,1));mv3_text(bx+28,yy+5,cost,cost_col,sc);} // the price shows the kind of particle
        else mv3_text(bx+10,yy+5,cost,cost_col,sc);
        yy+=20;
    }
    if(act!=""){draw_set_color(act_col);draw_set_halign(fa_left);draw_set_valign(fa_top);ui_text_ext(bx+10,yy+2,act,16,tw/sc,sc);yy+=ui_text_ext_h(act,16,tw/sc,sc)+4;}
    if(note!=""){draw_set_color(mv3_col("red"));draw_set_halign(fa_left);draw_set_valign(fa_top);ui_text_ext(bx+10,yy+1,note,16,tw/sc,sc);yy+=ui_text_ext_h(note,16,tw/sc,sc)+2;}
    if(pin_hint!="")mv3_text(bx+10,yy+1,pin_hint,make_color_rgb(150,162,196),.74);
    S.box={x:bx,y:by,w:bw,h:th};S.pv_keep={x:n.x-keep,y:n.y-keep,w:2*keep,h:2*keep};
    // details of the row under the mouse while the window is held (Doppelschnitt, Durchstoss, values ...), beside the window
    if(detail!=""){var dt=talent_attr_detail(detail,d),right=bx<_L.fx+_L.fw/2;tv3_panel_draw(right ? bx+bw+8 : bx-8,detail_y,dt.title,dt.lines,!right);}
    // live preview of the auto hits of a large node, under the text
    if(video){var pr={x:bx+(bw-vw)/2,y:by+hh,w:vw,h:vh};S.pv_rect=pr;tv3_preview_draw(pr.x,pr.y,pr.w,pr.h,n,(ring && el>=0 && el_seen) ? el : talent_big_active(n.id));}
    else if(is_struct(S.pv))S.pv=undefined;
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------------------------------------------------------- live preview
/// Live preview of a large node (user order 29.11.2026, review picture 2: no stand-in sprites, no invented attack). A
/// small scene is played into its own surface at world scale with the things the game itself uses: the figure's attack
/// sprites, the attack timelines (attack_timeline), the hit shapes (master_hit_shape), the bands of the hits (scripts/
/// hit_bands, scripts/samurai_heavy), the shots of the class weapons (class_shot_draw) and a skeleton warrior of the forest as the
/// target. The hits of the node play one after the other in a loop. Before, this window drew a slime of the old
/// prototype (spr_fg_slime_idle) and hand-made arcs, because the first version of the talent screen was built without
/// a path to the real effects.
#macro TV3_PV_W 480
#macro TV3_PV_H 270
function tv3_preview_reset(_n,_el) {
    return {node:_n.id,el:_el,idx:0,clock:0,fired:false,fx:[],shots:[],struck:0,time:current_time,hv:[],hs:0,pend:[]};
}
/// One step of the preview scene (60 Hz clock like the weapons). Hero at hx, feet at fy, target at tx.
function tv3_preview_step(_pv,_n,_dt,_hx,_fy,_tx) {
    var d=_n.d,cls=talent_class_key(),k=d.hits[_pv.idx mod array_length(d.hits)],melee=cls=="Sword" || cls=="Samurai",samurai=cls=="Samurai";
    _pv.clock+=_dt*60;_pv.struck=max(0,_pv.struck-_dt);
    var dur=30,release=10;
    if(samurai) { // her heavy hit as the game plays it (scripts/samurai_heavy): rim, glint, band, wave and impact
        var T=heavy_hit_table(k),st=heavy_pose_starts(k),sh=heavy_shape(k),vel=heavy_ramp_el(_pv.el),t0=st[T.strokes[0].pose];
        dur=st[8];
        if(!_pv.fired && _pv.clock>=st[T.hold+1]-8){_pv.fired=true;heavy_fx_add({kind:"glint",x:_hx,y:_fy,k:T.sheet,dir:0,age:0,el:vel},_pv.hv);}
        while(_pv.hs<array_length(T.strokes) && _pv.clock>=st[T.strokes[_pv.hs].pose]) {
            var S=T.strokes[_pv.hs],p=S.pose,len=st[min(8,p+2)]-st[p];
            if(variable_struct_exists(S,"wave"))heavy_fx_add({kind:"wave",x:_hx,y:_fy,dir:0,r0:sh.radius*.5,r1:max(sh.radius*.6,sh.wave),form:S.form,age:0,dur:25,el:vel},_pv.hv);
            else {
                var r=sh.radius*(variable_struct_exists(S,"inner") ? S.inner : 1);
                heavy_fx_add({kind:"band",x:_hx,y:_fy,dir:0,span:sh.span,r:r,from:S.stab ? 0 : S.from,to:S.stab ? 0 : S.to,stab:S.stab,form:S.form,age:0,dur:max(1,len),el:vel,seed:k*131+_pv.hs*37},_pv.hv);
                if(_tx-_hx<=r+12)array_push(_pv.pend,{t:st[p]+len*.5,dir:S.stab ? 0 : (S.to>S.from ? 90 : -90)}); // the head reaches the target
            }
            _pv.hs++;
        }
        for(var i=array_length(_pv.pend)-1;i>=0;i--)if(_pv.clock>=_pv.pend[i].t){_pv.struck=.18;heavy_fx_add({kind:"hit",x:_tx,y:_fy,dir:_pv.pend[i].dir,age:0,el:vel},_pv.hv);array_delete(_pv.pend,i,1);}
    } else if(melee) {
        var tl=atl_get("sword_chain"),stage=((k-1) mod 3)+1,tw=atl_time(tl,"windup",stage),th=atl_time(tl,"hitbox_on",stage),ev=undefined;
        for(var i=0;i<array_length(tl.events);i++)if(tl.events[i].ev=="hitbox_on" && tl.events[i].stage==stage)ev=tl.events[i];
        dur=(stage<3 ? atl_time(tl,"windup",stage+1) : tl.length)-tw;release=th-tw;
        if(!_pv.fired && _pv.clock>=release) {
            _pv.fired=true;
            var sh=master_hit_shape(k,ev.radius,ev.span);
            hb_sword_hit(k,_hx,_fy,0,sh.span,sh.radius,ev.sweep,sh.wave,heavy_ramp_el(_pv.el),_pv.hv); // the bands of the hit, as in the game
            if(_tx-_hx<=sh.radius+12)_pv.struck=.18;
        }
    } else {
        var tl=class_move_timeline(k);dur=tl.events[0].dur;release=tl.events[1].t;
        if(!_pv.fired && _pv.clock>=release) {
            _pv.fired=true;
            if(cls=="Mage") {
                if(k==1 || k==5)for(var i=(k==5 ? -1 : 0);i<=(k==5 ? 1 : 0);i++)array_push(_pv.shots,{x:_hx+23,y:_fy-20,sx:_hx+23,sy:_fy-20,dir:i*14,v:10,row:0,r:10,life:40});
                if(k==2)array_push(_pv.fx,{kind:"mage_arc",x:_hx,y:_fy-10,sx:0,sy:0,damage:0,radius:155,duration:.42,age:0,ticks:0,angle:0});
                if(k==3)array_push(_pv.fx,{kind:"mage_circle",x:_tx,y:_fy-8,sx:0,sy:0,damage:0,radius:130,duration:.65,age:0,ticks:0,angle:0});
                if(k==4)array_push(_pv.fx,{kind:"mage_star",x:_tx,y:_fy-8,sx:_hx,sy:_fy-28,damage:0,radius:170,duration:1.25,age:0,ticks:0,angle:0,el:_pv.el});
                if(k==6)array_push(_pv.fx,{kind:"mage_star_nova",x:_tx,y:_fy-8,sx:_hx,sy:_fy-28,damage:0,radius:190,duration:1.55,age:0,ticks:0,angle:0,el:_pv.el});
            } else {
                if(k==4 || k==6)array_push(_pv.fx,{kind:"ranger_rain",x:_tx,y:_fy-8,sx:0,sy:0,damage:0,radius:k==6 ? 150 : 125,duration:k==6 ? 1.57 : 1.25,age:0,ticks:0,angle:0,waves:k==6 ? 7 : 5});
                else {var count=k==2 ? 3 : (k==3 ? 5 : (k==5 ? 7 : 1)),spread=k==5 ? 9 : 8;for(var i=0;i<count;i++)array_push(_pv.shots,{x:_hx+23,y:_fy-20,sx:_hx+23,sy:_fy-20,dir:(i-(count-1)*.5)*spread,v:16,row:4,r:5,life:30});}
            }
            // the bands of the hit, as in the game; the class effects above only keep the times of its impacts
            var nm=weapon_move_numbers(cls)[clamp(k,1,9)-1];
            hb_class_hit(cls=="Mage",k,_hx,_fy,0,_tx,_fy,nm.radius,nm.waves,heavy_ramp_el(_pv.el),_pv.hv);
        }
    }
    heavy_fx_age(_pv.hv,_dt*60,false,true);
    // projectiles fly as in the game (speed in px per 60 Hz step) and end at the target
    for(var i=array_length(_pv.shots)-1;i>=0;i--) {
        var sh2=_pv.shots[i];sh2.x+=lengthdir_x(sh2.v*_dt*60,sh2.dir);sh2.y+=lengthdir_y(sh2.v*_dt*60,sh2.dir);sh2.life-=_dt*60;
        if(sh2.x>=_tx-8 && abs(sh2.y-(_fy-20))<26){_pv.struck=.18;array_delete(_pv.shots,i,1);continue;}
        if(sh2.life<=0 || sh2.x>TV3_PV_W+20)array_delete(_pv.shots,i,1);
    }
    // class effects age as in class_effects_step: the target flinches when they strike
    for(var i=array_length(_pv.fx)-1;i>=0;i--) {
        var f=_pv.fx[i];f.age+=_dt;
        if(f.kind=="mage_circle" && f.age>=.3 && f.ticks==0){f.ticks++;_pv.struck=.18;}
        if((f.kind=="mage_star" || f.kind=="mage_star_nova") && f.age>=1 && f.ticks==0){f.ticks++;_pv.struck=.18;}
        if(f.kind=="mage_star_nova" && f.age>=1.32 && f.ticks==1){f.ticks++;_pv.struck=.18;}
        if(f.kind=="ranger_rain" && f.age>=.4+f.ticks*.16 && f.ticks<f.waves){f.ticks++;_pv.struck=.12;}
        if(f.kind=="mage_arc" && f.age>=.09 && f.ticks==0){f.ticks++;if(_tx-_hx<=f.radius)_pv.struck=.18;}
        if(f.age>=f.duration)array_delete(_pv.fx,i,1);
    }
    // next hit when the body is done and nothing of this one is left in the air
    if(_pv.clock>=dur+14 && array_length(_pv.shots)==0 && array_length(_pv.fx)==0 && array_length(_pv.hv)==0){_pv.idx=(_pv.idx+1) mod array_length(d.hits);_pv.clock=0;_pv.fired=false;_pv.hs=0;_pv.pend=[];}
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
    // the figure: the same sprite and frame rule as ObjectPlayer (Step)
    var pk=cls=="Samurai" ? heavy_hit_table(k).sheet : k; // the Samurai borrows pose sheets for combo 2 and the finale
    var stage=melee ? ((pk-1) mod 3)+1 : (cls=="Mage" ? (k==5 ? 1 : (k==6 ? 4 : k)) : (k==1 ? 1 : ((k==4 || k==6) ? 3 : 2)));
    var busy=pv.clock<info.dur,a=busy ? player_visual_asset(actor,"attack","right",stage,pk) : player_visual_asset(actor,"idle","right");
    if(sprite_exists(a.sprite)) {
        var cnt=sprite_get_number(a.sprite),prog=clamp(pv.clock/max(1,info.dur),0,1),fr=busy ? clamp(floor(prog*cnt*(actor=="ranger" ? 2 : 1)),0,cnt-1) : (floor(current_time/250) mod cnt);
        if(busy && a.hit>0) { // own sheet of the hit: blow on contact, as in the game (player_attack_frame)
            var hc=player_hit_contact(actor,a.hit);if(hc<0)hc=cnt div 2;
            if(cls=="Samurai")fr=clamp(heavy_pose_at(heavy_pose_starts(k),pv.clock),0,cnt-1); // one pose per phase of the heavy hit
            else if(melee){var w=atl_stage_window(atl_get("sword_chain"),stage);fr=player_hit_frame(cnt,hc,pv.clock-1,w.tc-w.tw,w.te-w.tw);}
            else fr=player_hit_frame(cnt,hc,pv.clock,atl_time(class_move_timeline(k),"release"),info.dur);
        }
        if(busy && cls=="Samurai" && k>=4){
            var pose=heavy_combo_pose(k,heavy_pose_starts(k),pv.clock,0,false);
            draw_sprite(pose.spr,pose.fr,hx,fy);
            if(pose.glow>=0){var on=style_ramp_any(heavy_ramp_el(pv.el),0);draw_sprite(spr_heavy_charge,pose.glow,hx,fy);style_ramp_end(on);}
        }else draw_sprite_ext(a.sprite,fr,hx,fy,a.mirror,1,0,c_white,1);
    }
    var keep=variable_global_exists("class_effects") ? global.class_effects : []; // the star in flight, through the game's own drawing
    global.class_effects=pv.fx;class_effects_draw();global.class_effects=keep;
    var pvel=heavy_ramp_el(_el);
    for(var i=0;i<array_length(pv.shots);i++){var sh=pv.shots[i];class_shot_draw(sh.row,sh.x,sh.y,sh.r+12,sh.dir,1,pvel,min(sh.row==0 ? HB_TRAIL_BOLT : HB_TRAIL_ARROW,point_distance(sh.sx,sh.sy,sh.x,sh.y)));}
    heavy_draw_list(pv.hv,false);heavy_draw_list(pv.hv,true); // the bands of the hit: far, then core and near layer
    surface_reset_target();
    // window: frame, the scene scaled to it, the name of the running hit
    var mv=weapon_moves(cls);
    mv3_rect(_x+3,_y+4,_w,_h,make_color_rgb(6,10,24),.5);
    gpu_set_texfilter(true);draw_surface_stretched(S.surf,_x,_y,_w,_h);gpu_set_texfilter(false);
    mv3_rect(_x,_y+_h-22,_w,22,mv3_col("navy_dark"),.92);
    mv3_text(_x+_w/2,_y+_h-19,"Auto-Hit "+string(k)+": "+mv[k-1].name+(_el>=0 ? "  -  "+element_name(_el) : ""),mv3_col("ivory"),.85,fa_center);
    mv3_line_rect(_x,_y,_w,_h,mv3_col("line"));mv3_line_rect(_x+1,_y+1,_w-2,_h-2,mv3_col("gold_light"));
    draw_set_alpha(1);draw_set_color(c_white);
}
