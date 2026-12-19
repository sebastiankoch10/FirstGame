/// K76 readability (user 19.12.2026, Kampf & Begegnungen 8 and 9): one marking language for everything the hero can
/// use, edge arrows only for the current goals, the direction of a hit on the hero and the warning at low life.
/// Everything here is drawn in the GUI (uk_begin(true)) over the ground point of the world (map_marker_gui).
///  - Usable things (chest, arena, wave circle, place of a run, element orb, item on the ground, the way down) glow
///    with a soft ring on the ground; near the hero their name and what to do stand on a dark plate.
///  - Edge arrows: the open way down (map_events) and the boss gate (world_progression), nothing else.
///  - A hit on the hero: a red arc at the edge of the screen toward where it came from. Low life: the edge pulses red,
///    with a heartbeat (recording heartbeat, K63 rules).
global.hc_hurt=[]; // arcs of hits on the hero: {a: screen angle, t: life left}
global.hc_hit_from=undefined; // a caller of player_receive_damage may name where the hit came from: [x, y, current_time]
global.hc_beat_t=0;
#macro HC_NEAR 170        // world units: closer than this the name and the action stand under the thing
#macro HC_LOW_LIFE .3     // share of life below which the edge pulses red
#macro HC_HURT_TIME .75   // seconds an arc of a hit stays

/// Ring of light on the ground under a usable thing (GUI point _x, _y).
function hc_glow(_x,_y,_col,_k=1) {
    var p=.5+.5*sin(current_time/260+_x*.01);
    uk_ring(_x,_y-2,15+3*p,3,_col,(.35+.35*p)*_k);
    uk_ring(_x,_y-2,24+5*p,2,_col,(.12+.12*p)*_k);
}
/// Name and action on a dark plate under a GUI point.
function hc_plate(_x,_y,_name,_action,_col) {
    var w=max(uk_text_w(_name,UKF_SERIFB,13,.14),uk_text_w(_action,UKF_BODY,11))+28;
    uk_panel(_x-w*.5,_y+12,w,42,8,uk_hex($100c16),.82,1,_col,.55);
    uk_textm_sh(_x,_y+25,_name,UKF_SERIFB,13,_col,1,1,.14);
    uk_textm_sh(_x,_y+42,_action,UKF_BODY,11,uk_hex($e9dcc0),1,1);
}
/// An arrow at the edge of the screen toward a current goal, with its word behind it (out of view only). True when
/// the goal is in view (the caller then marks it at its place).
function hc_goal_arrow(_wx,_wy,_col,_word) {
    if(!instance_exists(ObjectPlayer))return true;
    var S=map_marker_screen(),pl=ObjectPlayer,H=map_marker_gui(pl.x,pl.y),q=map_marker_gui(_wx,_wy);
    if(q[2] && q[0]>=S.l && q[0]<=S.r && q[1]>=S.t && q[1]<=S.b)return true;
    var px=clamp(H[0],S.l+1,S.r-1),py=clamp(H[1],S.t+1,S.b-1),a=q[2] ? point_direction(px,py,q[0],q[1]) : point_direction(pl.x,pl.y,_wx,_wy);
    var dx=lengthdir_x(1,a),dy=lengthdir_y(1,a),t=map_marker_edge(px,py,dx,dy,S);
    map_marker_arrow(px+dx*t,py+dy*t,a,_col);
    uk_begin(true);uk_textm_sh(px+dx*(t-62),py+dy*(t-62),_word,UKF_SERIFB,11,_col,1,1,.14);uk_end();
    draw_set_alpha(1);draw_set_colour(c_white);
    return false;
}
/// All usable things on screen (HUD, after the map markers).
function hc_marks_draw() {
    if(!instance_exists(ObjectPlayer) || global.game_over)return;
    var pl=ObjectPlayer,S=map_marker_screen(),gold=UK_GOLD_HI,L=[];
    // [world x, world y, colour, name, action, progress 0..1 or -1]
    with(ObjectChest)array_push(L,[x,y,gold,"TRUHE","beruehren zum Oeffnen",-1]);
    var M=mev_state();
    if(is_struct(M))for(var i=0;i<array_length(M.list);i++){var e=M.list[i];if(e.state!="idle" || global.round_seconds>=mev_config().until)continue;
        if(e.kind=="arena")array_push(L,[e.dx,e.dy,uk_hex($f08a5f),"ARENA","hineintreten: der Waechter erwacht",-1]);
        else array_push(L,[e.x,e.y,uk_hex($f0d080),"WELLENKREIS","hineintreten: drei Wellen",-1]);}
    if(variable_global_exists("run_progress") && is_struct(global.run_progress)){var P=global.run_progress.pois,c=run_progress_config();
        for(var i=0;i<array_length(P);i++){var o=P[i];if(!o.found || o.done || !run_progress_explore_kind(o.kind))continue;
            array_push(L,[o.x,o.y,uk_hex($b8e0a0),hc_place_name(o.kind),"stehen bleiben: erkunden",o.t/max(.01,c.ruin_seconds)]);}}
    if(variable_global_exists("hc_orbs"))for(var i=array_length(global.hc_orbs)-1;i>=0;i--){var b=global.hc_orbs[i];if(!instance_exists(b)){array_delete(global.hc_orbs,i,1);continue;}
        array_push(L,[b.x,b.y,element_color(b.element,1),"ELEMENTKUGEL","aufnehmen",-1]);}
    if(variable_global_exists("equipment_drops"))for(var i=0;i<array_length(global.equipment_drops);i++){var d=global.equipment_drops[i];
        array_push(L,[d.x,d.y,equipment_rarity_color(d.item.rarity),string_upper(d.item.name),"aufnehmen",-1]);}
    var n=array_length(L);if(n==0)return;
    uk_begin(true);
    for(var i=0;i<n;i++){var m=L[i],q=map_marker_gui(m[0],m[1]);if(!q[2] || q[0]<S.l || q[0]>S.r || q[1]<S.t || q[1]>S.b)continue;
        hc_glow(q[0],q[1],m[2]);
        if(m[5]>0){uk_ring(q[0],q[1]-2,15,3,c_black,.45);uk_ring(q[0],q[1]-2,15,3,m[2],1,0,clamp(m[5],0,1));}
        if(point_distance(pl.x,pl.y,m[0],m[1])<HC_NEAR)hc_plate(q[0],q[1],m[3],m[4],m[2]);}
    uk_end();
}
function hc_place_name(_k) {switch(_k){case "ruin":return "RUINE";case "altar":return "ALTAR";case "spring":return "QUELLE";case "shrine":return "SCHREIN";case "camp":return "LAGER";}return string_upper(_k);}
/// An element orb joins the marks (element_orb_drop).
function hc_track_orb(_inst) {if(!variable_global_exists("hc_orbs"))global.hc_orbs=[];array_push(global.hc_orbs,_inst);}

/// player_receive_damage: an arc toward where the hit came from. Without a named source the nearest enemy or boss
/// within 360 world units counts; with none, no arc (the red blink of the figure still shows the hit).
function hc_hurt_add(_pl) {
    var src=global.hc_hit_from;global.hc_hit_from=undefined;
    if(is_array(src) && current_time-src[2]>40)src=undefined; // named in this frame only
    if(!is_array(src)){var e=instance_nearest(_pl.x,_pl.y,ObjectMonster),b=instance_nearest(_pl.x,_pl.y,ObjectBossMonster),de=instance_exists(e) ? point_distance(_pl.x,_pl.y,e.x,e.y) : 1000000000,db=instance_exists(b) ? point_distance(_pl.x,_pl.y,b.x,b.y) : 1000000000;
        if(min(de,db)>360)return;src=de<=db ? [e.x,e.y] : [b.x,b.y];}
    var H=map_marker_gui(_pl.x,_pl.y),Q=map_marker_gui(src[0],src[1]),a=Q[2] ? point_direction(H[0],H[1],Q[0],Q[1]) : point_direction(_pl.x,_pl.y,src[0],src[1]);
    if(array_length(global.hc_hurt)>=4)array_delete(global.hc_hurt,0,1);
    array_push(global.hc_hurt,{a:a,t:HC_HURT_TIME});
}
/// ObjectController (after the short stop): the arcs fade, the heartbeat at low life.
function hc_step(_dt) {
    for(var i=array_length(global.hc_hurt)-1;i>=0;i--){global.hc_hurt[i].t-=_dt;if(global.hc_hurt[i].t<=0)array_delete(global.hc_hurt,i,1);}
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,f=pl.hp/max(1,pl.max_hp);
    if(pl.hp>0 && f<HC_LOW_LIFE){global.hc_beat_t-=_dt;if(global.hc_beat_t<=0){global.hc_beat_t=lerp(.62,1.05,f/HC_LOW_LIFE);fg_sfx("heartbeat");}} else global.hc_beat_t=0;
}
/// GUI: arcs of hits and the red edge of low life (HUD, before everything else, so the HUD stays on top).
function hc_edges_draw() {
    if(!instance_exists(ObjectPlayer) || global.game_over)return;
    var pl=ObjectPlayer,gw=display_get_gui_width(),gh=display_get_gui_height(),red=uk_hex($e8403a),f=pl.hp/max(1,pl.max_hp);
    uk_begin(true);
    if(pl.hp>0 && f<HC_LOW_LIFE) {
        var k=(1-f/HC_LOW_LIFE)*.5+.25,ph=global.hc_beat_t>0 ? clamp(1-global.hc_beat_t/.5,0,1) : 0,a=k*(.55+.45*(1-ph)),e=gh*.16;
        uk_fade(0,0,gw,e,red,a,0);uk_fade(0,gh-e,gw,e,red,0,a);uk_fade(0,0,e,gh,red,a,0,true);uk_fade(gw-e,0,e,gh,red,0,a,true);
    }
    // the arc runs along a rounded frame just inside the screen edge, in the sector toward the hit (turns clockwise from the top)
    var m=14,w=gw-2*m,h=gh-2*m;
    for(var i=0;i<array_length(global.hc_hurt);i++){var H=global.hc_hurt[i],al=clamp(H.t/HC_HURT_TIME,0,1),turn=((90-H.a)/360+1) mod 1;
        uk_shape(0,m,m,w,h,120,red,0,red,0,0,22,red,.2*al,0,turn-.045,.09,0,0,0,0);
        uk_shape(0,m,m,w,h,120,red,0,red,0,0,7,red,.8*al,0,turn-.03,.06,0,0,0,0);}
    uk_end();
}
