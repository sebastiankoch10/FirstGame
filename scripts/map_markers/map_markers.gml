/// Map markers (user, play test 22 and 23, 07.12.2026): a left click on the world map or on the minimap sets a marker,
/// a right click on one removes it; up to five, each in its own colour (with five the oldest gives way). In the run a
/// marker on screen stands at its place, one off screen has an arrow in its colour at the edge of the screen (the shape
/// of the way hint, dwp_world_hint_draw). Drawings of Codex (FirstGame_ArtPack/ui/marker, imported by
/// tests/tools/ui/import_ui_symbols.py): spr_ui_marker (24 px, one frame per colour), spr_ui_marker_mini (12 px) and
/// spr_ui_marker_set (four frames per colour); their grey steps become the colours at the import.
/// The markers belong to the run and the level they were set in.
#macro MAP_MARKER_MAX 5
#macro MAP_MARKER_SET_MS 70
/// The five colours (central colours, 07.12.2026): red, amber, green, teal, violet; none is the gold of the goal or
/// the blue of the hero's pin. The import uses the same values (import_ui_symbols.py MARKER_COLORS).
function map_marker_colors() {static c=[make_color_rgb(232,76,72),make_color_rgb(248,148,56),make_color_rgb(96,208,112),make_color_rgb(64,200,208),make_color_rgb(176,112,248)];return c;}
function map_marker_tag() {return string(room)+(w3_level_room() ? w3_level().key+(w3g_on() ? "_"+string(w3_level().gen.seed)+"_"+string(w3_level().gen.stage) : "") : "");} // a generated map: each stage has its own
/// The markers of this run and level (a new run or another level starts an empty list).
function map_markers() {
    var run=variable_global_exists("run_token") ? global.run_token : 0,tag=map_marker_tag();
    if(!variable_global_exists("map_marker_state") || !is_struct(global.map_marker_state) || global.map_marker_state.run!=run || global.map_marker_state.tag!=tag)
        global.map_marker_state={run:run,tag:tag,list:[]};
    return global.map_marker_state.list;
}
/// Sets a marker at a world point in the first free colour; with five the oldest gives way.
function map_marker_add(_x,_y) {
    var M=map_markers(),used=array_create(MAP_MARKER_MAX,false);
    if(array_length(M)>=MAP_MARKER_MAX)array_delete(M,0,1);
    for(var i=0;i<array_length(M);i++)used[M[i].col]=true;
    var col=0;while(col<MAP_MARKER_MAX-1 && used[col])col++;
    var m={x:clamp(_x,0,map_land_w()),y:clamp(_y,0,map_land_h()),col:col,t0:current_time};
    array_push(M,m);fg_sfx("ui_click");
    return m;
}
/// Removes the marker nearest to a world point within _r world px; true when one went. _lift: how far above its foot
/// the middle of the drawn pin stands (world px), so a click on the pin itself counts.
function map_marker_remove_near(_x,_y,_r,_lift=0) {
    var M=map_markers(),best=-1,bd=_r;
    for(var i=0;i<array_length(M);i++){var d=point_distance(_x,_y,M[i].x,M[i].y-_lift);if(d<=bd){bd=d;best=i;}}
    if(best<0)return false;
    array_delete(M,best,1);fg_sfx("ui_back");return true;
}
/// One marker at a GUI point (its foot): the setting for its first frames, then the still picture; small on the minimap
/// (drawn in HUD pixels there, _s its scale).
function map_marker_draw(_m,_x,_y,_mini=false,_s=1) {
    if(_mini){draw_sprite_ext(spr_ui_marker_mini,_m.col,_x,_y,_s,_s,0,c_white,1);return;}
    var f=floor((current_time-_m.t0)/MAP_MARKER_SET_MS);
    if(f<4)draw_sprite(spr_ui_marker_set,_m.col*4+f,round(_x),round(_y));else draw_sprite(spr_ui_marker,_m.col,round(_x),round(_y));
}
/// GUI point of a world ground point: [x, y, in front of the camera].
function map_marker_gui(_x,_y) {
    var w=display_get_gui_width(),h=display_get_gui_height();
    if(w3_on()){var p=w3_project(_x,_y,w3_floor_z(_x,_y));return [p[0]/VIEW_W*w,p[1]/VIEW_H*h,p[2]>1];}
    var r=combat_view_rect();return [(_x-r.left)/max(1,r.right-r.left)*w,(_y-r.top)/max(1,r.bottom-r.top)*h,true];
}
/// The free part of the screen for markers and arrows: under the time or the boss (hud_top), over the globes, the
/// containers and the plate (from HUD y 800). The hole is the corner top right with the minimap, the line of the stage
/// and the test buttons (HUD of concept B since K75): no marker and no arrow lies there, an arrow stops at its edge.
function map_marker_screen() {
    var w=display_get_gui_width(),c=hud_corner(),b=c.btn,P=hud_particle_rects(),p0=P[0];
    return {l:34,t:hud_top_gui(),r:w-40,b:hud_gy(800),hole:{x0:min(hud_gx(c.fx-30),hud_levelup_rect().x,p0.x)-14,y0:0,x1:w,y1:p0.y+p0.h+30}}; // -30: a long line of the stage reaches left of the frame (mev_hud_draw)
}
/// In the run (HUD, before the minimap): markers on screen at their place, an arrow at the edge for the others.
function map_marker_hud_draw() {
    if(!instance_exists(ObjectPlayer) || !level_actor_room())return;
    var M=map_markers();if(array_length(M)==0)return;
    var S=map_marker_screen(),pl=ObjectPlayer,P=map_marker_gui(pl.x,pl.y),px=clamp(P[0],S.l+1,S.r-1),py=clamp(P[1],S.t+1,S.b-1),C=map_marker_colors();
    for(var i=0;i<array_length(M);i++) {
        var m=M[i],q=map_marker_gui(m.x,m.y);
        if(q[2] && q[0]>=S.l && q[0]<=S.r && q[1]>=S.t && q[1]<=S.b && !point_in_rectangle(q[0],q[1],S.hole.x0,S.hole.y0,S.hole.x1,S.hole.y1)){map_marker_draw(m,q[0],q[1]);continue;}
        // direction on screen from the hero to the marker (behind the camera: the direction on the ground)
        var a=q[2] ? point_direction(px,py,q[0],q[1]) : point_direction(pl.x,pl.y,m.x,m.y),dx=lengthdir_x(1,a),dy=lengthdir_y(1,a);
        var t=map_marker_edge(px,py,dx,dy,S);
        map_marker_arrow(px+dx*t,py+dy*t,a,C[m.col]);
        draw_sprite(spr_ui_marker_mini,m.col,round(px+dx*(t-46)),round(py+dy*(t-46))+5); // which marker: its small picture behind the arrow
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Distance from a point inside the free part S along (_dx, _dy) to its edge, or to the hole when the ray meets it first.
function map_marker_edge(_px,_py,_dx,_dy,_S) {
    var tx=_dx>.0001 ? (_S.r-_px)/_dx : (_dx<-.0001 ? (_S.l-_px)/_dx : 99999),ty=_dy>.0001 ? (_S.b-_py)/_dy : (_dy<-.0001 ? (_S.t-_py)/_dy : 99999),t=max(0,min(tx,ty));
    if(variable_struct_exists(_S,"hole")){var H=_S.hole,t0=0,t1=t,hit=true; // slab test of the ray against the hole
        if(abs(_dx)<.0001)hit=_px>=H.x0 && _px<=H.x1;else{var ax=(H.x0-_px)/_dx,bx=(H.x1-_px)/_dx;t0=max(t0,min(ax,bx));t1=min(t1,max(ax,bx));}
        if(abs(_dy)<.0001)hit=hit && _py>=H.y0 && _py<=H.y1;else{var ay=(H.y0-_py)/_dy,by=(H.y1-_py)/_dy;t0=max(t0,min(ay,by));t1=min(t1,max(ay,by));}
        if(hit && t0<=t1)t=t0;}
    return t;
}
/// The arrow of the way hint (dwp_world_hint_draw), its tip on the edge point: dark outline first, then the arrow in
/// the marker's colour.
function map_marker_arrow(_x,_y,_a,_col) {
    var xx=round(_x-lengthdir_x(14,_a)),yy=round(_y-lengthdir_y(14,_a)),bx=round(xx-lengthdir_x(18,_a)),by=round(yy-lengthdir_y(18,_a));
    for(var o=0;o<2;o++) {
        draw_set_alpha(o==0 ? .9 : .85+.15*sin(current_time/220));draw_set_color(o==0 ? make_color_rgb(14,18,24) : _col);
        var g=o==0 ? 3 : 0;
        draw_line_width(bx,by,xx,yy,5+g*2-o);
        draw_triangle(xx+lengthdir_x(14+g,_a),yy+lengthdir_y(14+g,_a),xx+lengthdir_x(11+g,_a+125),yy+lengthdir_y(11+g,_a+125),xx+lengthdir_x(11+g,_a-125),yy+lengthdir_y(11+g,_a-125),false);
    }
}
