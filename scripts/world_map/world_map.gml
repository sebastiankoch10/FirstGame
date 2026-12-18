/// World map (user order 29.11.2026, karte_prozedurale_punkte_v2 of Codex): Tab opens and closes it during a run; it is
/// no tab of the pause menu. It shows the real level of this run: land, trees, stones and the temple court of the forest
/// (or the map of a generated level), the explored part (the rest is parchment with question marks), the main goal, the
/// places found in this run (scripts/run_progress) and the player, with the run statistics in the bottom right.
/// The game is paused while the map is open. Since 07.12.2026 a left click on the land sets a marker, a right click on
/// one removes it (scripts/map_markers); the minimap is the same map in small (hud_minimap).
function world_map_active() {return variable_global_exists("world_map_open") && global.world_map_open;}
function world_map_open() {
    if(global.game_over || !global.round_active || global.game_paused || !level_actor_room() || !instance_exists(ObjectPlayer))return false;
    global.world_map_open=true;global.game_paused=true;global.pause_initialized=false;fg_sfx("ui_click");
    return true;
}
function world_map_close() {
    global.world_map_open=false;global.game_paused=false;global.pause_initialized=false;fg_sfx("ui_back");
    if(instance_exists(ObjectPlayer)){ObjectPlayer.mouse_move_armed=false;ObjectPlayer.menu_input_guard=1;}
}
/// Controller hook before the pause handling; true while the map owns the frame.
function world_map_step() {
    if(world_map_active()) {
        var L=world_map_layout(),b=L.close,mx=ui_mx(),my=ui_my(),lc=mouse_check_button_pressed(mb_left) || pad_pressed("click"),rc=mouse_check_button_pressed(mb_right) || pad_pressed("rclick");
        if(keyboard_check_pressed(vk_tab) || keyboard_check_pressed(vk_escape) || pad_pressed("map") || pad_pressed("back") || (lc && point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h))){world_map_close();return true;}
        // markers: a left click on the land sets one, a right click on one removes it; not through the two cards
        if((lc || rc) && world_map_on_land(L,mx,my)) {
            var wx=(mx-L.ox)/L.k,wy=(my-L.oy)/L.k;
            if(lc)map_marker_add(wx,wy);else map_marker_remove_near(wx,wy,14/L.k,10/L.k); // the middle of the 24 px pin
        }
        return true;
    }
    if((keyboard_check_pressed(vk_tab) || pad_pressed("map")) && !global.levelup_active && !global.chest_collected)return world_map_open();
    return false;
}
/// The land the maps show: the world of a 3D level (its floor plan or generated map, w3_size), else the room.
function map_land_w() {return w3_level_room() ? w3_size() : room_width;}
function map_land_h() {return w3_level_room() ? w3_size() : room_height;}
function world_map_layout() {
    var w=display_get_gui_width(),h=display_get_gui_height(),fx=40,fy=14,fw=w-80,fh=h-28,lw=map_land_w(),lh=map_land_h();
    var mx=fx+20,my=fy+56,mw=fw-40,mh=fh-76,k=min(mw/lw,mh/lh),dw=lw*k,dh=lh*k;
    return {fx:fx,fy:fy,fw:fw,fh:fh,mx:mx,my:my,mw:mw,mh:mh,k:k,ox:mx+(mw-dw)/2,oy:my+(mh-dh)/2,dw:dw,dh:dh,close:{x:fx+fw-190,y:fy+14,w:170,h:30},
        legend:{x:mx+12,y:my+12,w:210,h:w3g_on() ? 234 : 171},stats:{x:mx+mw-282,y:my+mh-187,w:270,h:175}};
}
/// A GUI point lies on the drawn land and under neither card (legend, run statistics).
function world_map_on_land(_L,_x,_y) {
    if(!point_in_rectangle(_x,_y,_L.ox,_L.oy,_L.ox+_L.dw,_L.oy+_L.dh))return false;
    var c=_L.legend;if(point_in_rectangle(_x,_y,c.x,c.y,c.x+c.w,c.y+c.h))return false;
    c=_L.stats;return !point_in_rectangle(_x,_y,c.x,c.y,c.x+c.w,c.y+c.h);
}
function world_map_point(_L,_x,_y) {return {x:_L.ox+_x*_L.k,y:_L.oy+_y*_L.k};}
/// The land of the level, drawn once into a surface (rebuilt when the room, the 3D world, its closed gates or the size
/// change).
function world_map_surface(_L) {
    if(!variable_global_exists("world_map_cache"))global.world_map_cache={surf:-1,room:-1,w:0,h:0,tag:""};
    var c=global.world_map_cache,w=max(1,round(_L.dw)),h=max(1,round(_L.dh));
    var tag=w3_level_room() ? w3_level().key+string(w3_on() ? array_length(global.w3.gates_shut) : 0)+(w3g_on() ? "_"+string(w3_level().gen.seed)+"_"+string(w3_level().gen.stage) : "") : ""; // the 3D worlds share one room; a generated map per stage
    if(surface_exists(c.surf) && c.room==room && c.w==w && c.h==h && c.tag==tag)return c.surf;
    if(surface_exists(c.surf))surface_free(c.surf);
    c.surf=surface_create(w,h);c.room=room;c.w=w;c.h=h;c.tag=tag;
    var k=_L.k;
    surface_set_target(c.surf);draw_clear(make_color_rgb(116,150,84));
    if(w3_level_room()) {
        // 3D levels: the walls, pillars and rocks of the floor plan, the boss place as its own floor. Sunken temple:
        // water over pale slabs; a world with a water map (temple): paving with its pools (water_grid.bin of the kit)
        var L2=w3_level(),a=L2.arena,wk=L2.walk,K2=w3_on() ? global.w3.kit : undefined,pools=is_struct(K2) && K2.wgrid!=-1,wet=(w3_on() ? global.w3.water : L2.water)>0 && !L2.pools;
        draw_clear(wet ? make_color_rgb(36,58,74) : make_color_rgb(44,44,50));
        draw_set_color(wet ? make_color_rgb(70,116,132) : make_color_rgb(104,98,88));draw_rectangle(wk[0]*k,wk[1]*k,wk[2]*k,wk[3]*k,false);
        if(wet)for(var i=0;i<46;i++){var px=((i*7919) mod 997)/997*w,py=((i*104729) mod 991)/991*h;draw_set_alpha(.22);draw_set_color(make_color_rgb(110,160,170));draw_circle(px,py,8+((i*31) mod 20),false);}
        if(pools) { // one rectangle per run of wet cells in a row
            var cs=K2.wcell*k;draw_set_color(make_color_rgb(70,116,132));
            for(var r=0;r<K2.wrows;r++){var c0=-1;for(var q=0;q<=K2.wcols;q++){var on=q<K2.wcols && buffer_peek(K2.wgrid,r*K2.wcols+q,buffer_u8)>0;if(on && c0<0)c0=q;else if(!on && c0>=0){draw_rectangle(c0*cs,r*cs,q*cs,(r+1)*cs,false);c0=-1;}}}
        }
        draw_set_alpha(1);
        if(variable_struct_exists(L2,"gen")){var P=L2.gen.paths;draw_set_color(wet ? make_color_rgb(96,140,150) : make_color_rgb(150,138,112));for(var i=0;i<array_length(P);i++){var e=P[i];draw_line_width(e[0]*k,e[1]*k,e[2]*k,e[3]*k,max(1.5,e[4]*k*.8));}} // the paths of a generated map
        draw_set_color(make_color_rgb(168,170,152));draw_rectangle(a[0]*k,a[1]*k,a[2]*k,a[3]*k,false);
        draw_set_color(make_color_rgb(40,48,60));
        for(var i=0;i<array_length(L2.boxes);i++){var e=L2.boxes[i];draw_rectangle(e[0]*k,e[1]*k,max(e[0]*k+1,e[2]*k),max(e[1]*k+1,e[3]*k),false);}
        for(var i=0;i<array_length(L2.circles);i++){var e=L2.circles[i];draw_circle(e[0]*k,e[1]*k,max(1.5,e[2]*k),false);}
        // closed gates are wall: the map shows which way in is left
        if(w3_on())for(var i=0;i<array_length(global.w3.gates_shut);i++){var e=w3_gate_rect(global.w3.gates_shut[i]);draw_rectangle(e[0]*k,e[1]*k,max(e[0]*k+1,e[2]*k),max(e[1]*k+1,e[3]*k),false);}
    }
    // a frame of water and cliffs around the land
    draw_set_color(make_color_rgb(64,92,120));draw_rectangle(0,0,w-1,h-1,true);
    surface_reset_target();draw_set_alpha(1);draw_set_color(c_white);
    return c.surf;
}
/// Main goal of the level: the temple court once the forest closes, otherwise the boss that is alive.
function world_map_goal() {
    if(level_actor_room() && variable_global_exists("dwp") && is_struct(global.dwp) && variable_struct_exists(global.dwp,"ix0") && global.dwp.ix1>global.dwp.ix0)
        return {x:(global.dwp.ix0+global.dwp.ix1)/2,y:(global.dwp.iy0+global.dwp.iy1)/2,label:dwp_text("place")};
    if(instance_exists(ObjectBossMonster))with(ObjectBossMonster)if(hp>0)return {x:x,y:y,label:"Boss"};
    return undefined;
}
function world_map_icon(_kind,_x,_y,_s=1) {
    switch(_kind) {
        case "chest":draw_set_color(make_color_rgb(120,70,30));draw_rectangle(_x-7*_s,_y-5*_s,_x+7*_s,_y+5*_s,false);draw_set_color(make_color_rgb(230,180,70));draw_rectangle(_x-7*_s,_y-5*_s,_x+7*_s,_y-2*_s,false);draw_rectangle(_x-1*_s,_y-3*_s,_x+1*_s,_y+1*_s,false);break;
        case "ruin":draw_set_color(make_color_rgb(120,124,130));draw_rectangle(_x-8*_s,_y-6*_s,_x-4*_s,_y+6*_s,false);draw_rectangle(_x+4*_s,_y-6*_s,_x+8*_s,_y+6*_s,false);draw_rectangle(_x-8*_s,_y-8*_s,_x+8*_s,_y-5*_s,false);draw_set_color(make_color_rgb(70,72,80));draw_rectangle(_x-3*_s,_y-4*_s,_x+3*_s,_y+6*_s,false);break;
        case "guard":{var gs=asset_get_index((_s<.75 ? "spr_ui_guardian_map12_" : "spr_ui_guardian_map16_")+guardian_level_kind());if(sprite_exists(gs)){draw_sprite_ext(gs,0,round(_x),round(_y),max(1,round(_s)),max(1,round(_s)),0,c_white,1);break;}} // sign of Codex (scripts/guardians), the 12 px one on the minimap
            draw_set_color(make_color_rgb(120,70,170));draw_circle(_x,_y,7*_s,false);draw_set_color(make_color_rgb(230,220,240));draw_triangle(_x-8*_s,_y-3*_s,_x-5*_s,_y-11*_s,_x-3*_s,_y-5*_s,false);draw_triangle(_x+8*_s,_y-3*_s,_x+5*_s,_y-11*_s,_x+3*_s,_y-5*_s,false);draw_set_color(c_black);draw_circle(_x-3*_s,_y,1.5*_s,false);draw_circle(_x+3*_s,_y,1.5*_s,false);break;
        // places of 01.12.2026: altar (blue rune), spring (water), shrine (crystal), camp (crate)
        case "altar":draw_set_color(make_color_rgb(110,116,126));draw_rectangle(_x-7*_s,_y-4*_s,_x+7*_s,_y+5*_s,false);draw_set_color(make_color_rgb(170,220,255));draw_rectangle(_x-2*_s,_y-9*_s,_x+2*_s,_y-5*_s,false);break;
        case "spring":draw_set_color(make_color_rgb(80,140,200));draw_ellipse(_x-8*_s,_y-5*_s,_x+8*_s,_y+5*_s,false);draw_set_color(make_color_rgb(190,230,255));draw_ellipse(_x-4*_s,_y-2*_s,_x+4*_s,_y+2*_s,true);break;
        case "shrine":draw_set_color(make_color_rgb(200,150,255));draw_triangle(_x,_y-9*_s,_x-6*_s,_y,_x+6*_s,_y,false);draw_triangle(_x-6*_s,_y,_x+6*_s,_y,_x,_y+9*_s,false);break;
        case "camp":draw_set_color(make_color_rgb(150,104,60));draw_rectangle(_x-7*_s,_y-5*_s,_x+7*_s,_y+5*_s,false);draw_set_color(make_color_rgb(255,170,80));draw_rectangle(_x-2*_s,_y-2*_s,_x+2*_s,_y+2*_s,false);break;
        case "goal":draw_set_color(make_color_rgb(40,30,10));draw_triangle(_x,_y-11*_s,_x-11*_s,_y,_x+11*_s,_y,false);draw_triangle(_x-11*_s,_y,_x+11*_s,_y,_x,_y+11*_s,false);draw_set_color(make_color_rgb(250,200,40));draw_triangle(_x,_y-9*_s,_x-9*_s,_y,_x+9*_s,_y,false);draw_triangle(_x-9*_s,_y,_x+9*_s,_y,_x,_y+9*_s,false);draw_set_color(c_black);draw_rectangle(_x-1*_s,_y-5*_s,_x+1*_s,_y+1*_s,false);draw_rectangle(_x-1*_s,_y+3*_s,_x+1*_s,_y+5*_s,false);break;
        case "player":draw_set_color(make_color_rgb(250,250,255));draw_circle(_x,_y,7*_s,false);draw_set_color(make_color_rgb(60,140,240));draw_circle(_x,_y,5*_s,false);draw_triangle(_x-5*_s,_y+7*_s,_x+5*_s,_y+7*_s,_x,_y+14*_s,false);break;
        case "marker":draw_sprite(spr_ui_marker,0,round(_x),round(_y)+8);break; // the first colour, its foot under the middle of the row
        // events of the generated maps (K73): arena (ring), wave circle (rings), the way down (arch); grey when done
        case "arena":case "arena_done":draw_set_color(_kind=="arena" ? make_color_rgb(150,56,44) : make_color_rgb(120,116,110));draw_circle(_x,_y,8*_s,false);draw_set_color(_kind=="arena" ? make_color_rgb(250,206,140) : make_color_rgb(190,186,176));draw_circle(_x,_y,4*_s,false);break;
        case "wave":case "wave_done":draw_set_color(_kind=="wave" ? make_color_rgb(48,140,166) : make_color_rgb(120,126,130));draw_circle(_x,_y,8*_s,false);draw_set_color(_kind=="wave" ? make_color_rgb(190,236,246) : make_color_rgb(196,200,204));draw_circle(_x,_y,5*_s,true);draw_circle(_x,_y,2*_s,false);break;
        case "portal":case "portal_open":draw_set_color(make_color_rgb(110,72,160));draw_rectangle(_x-7*_s,_y-9*_s,_x+7*_s,_y+7*_s,false);draw_set_color(_kind=="portal_open" ? make_color_rgb(220,190,255) : make_color_rgb(34,24,44));draw_rectangle(_x-4*_s,_y-5*_s,_x+4*_s,_y+7*_s,false);break;
        case "fog":draw_set_color(uk_hex($2A303C));draw_rectangle(_x-7*_s,_y-5*_s,_x+7*_s,_y+5*_s,false);draw_set_color(uk_hex($4A5366));draw_rectangle(_x-7*_s,_y-5*_s,_x+7*_s,_y+5*_s,true);break; // the dark fog of the map (K75)
    }
}
function world_map_draw() {
    var L=world_map_layout(),p=run_progress(),pl=ObjectPlayer;
    // concept C (K75 package 5): the game blurred behind it (uk_backdrop_wanted), the name with its amber bar like the pause
    draw_set_alpha(uk_backdrop_wanted() ? .3 : .75);draw_set_color(make_color_rgb(6,10,20));draw_rectangle(0,0,display_get_gui_width(),display_get_gui_height(),false);draw_set_alpha(1);
    mv3_frame(L.fx,L.fy,L.fw,L.fh);
    uk_begin(true);uk_rect(L.fx+24,L.fy+14,24,3,1.5,UK_AC,1);uk_text(L.fx+24,L.fy+22,"WELTKARTE",UKF_HEAD,22,UK_TX,1,0,.02);
    uk_textm(L.fx+L.fw/2,L.fy+30,pad_hint("Linksklick: Marker setzen   Rechtsklick: Marker entfernen","A: Marker setzen   X: Marker entfernen"),UKF_BODY,12,UK_MU,1,1);uk_end();
    mv3_button(L.close.x,L.close.y,L.close.w,L.close.h,pad_hint("Tab / Zurueck","B / View: Zurueck"),mv3_hover(L.close.x,L.close.y,L.close.w,L.close.h) ? 1 : 0,.9);
    // parchment and the land
    mv3_rect(L.mx,L.my,L.mw,L.mh,mv3_col("card_lo"));mv3_line_rect(L.mx,L.my,L.mw,L.mh,mv3_col("line"));
    var s=world_map_surface(L);if(surface_exists(s))draw_surface(s,L.ox,L.oy);
    // fog over the unexplored cells, with hatching and a few question marks
    if(p.placed && p.room==room) {
        var cw=RP_CELL*L.k,marks=0;
        for(var r=0;r<p.rows;r++)for(var c=0;c<p.cols;c++) {
            if(p.explored[r*p.cols+c])continue;
            var x0=L.ox+c*cw,y0=L.oy+r*cw;
            draw_set_color(uk_hex($1E232D));draw_rectangle(x0,y0,min(x0+cw+1,L.ox+L.dw),min(y0+cw+1,L.oy+L.dh),false);
            if((c+r) mod 3==0 && y0+cw<=L.oy+L.dh && x0+cw<=L.ox+L.dw){draw_set_color(uk_hex($2A303C));draw_line(x0,y0+cw,x0+cw,y0);}
        }
        for(var r=1;r<p.rows-1;r+=4)for(var c=1;c<p.cols-1;c+=5){if(!p.explored[r*p.cols+c] && marks<9){marks++;mv3_text(L.ox+(c+.5)*cw,L.oy+(r+.2)*cw,"?",mv3_col("ivory_dark"),1.6,fa_center);}}
    }
    // places of this run, only the found ones
    for(var i=0;i<array_length(p.pois);i++) {
        var o=p.pois[i];if(!o.found || p.room!=room)continue;
        var q=world_map_point(L,o.x,o.y);world_map_icon(o.kind,q.x,q.y,1.1);
        if(o.done){draw_set_color(mv3_col("green"));draw_line_width(q.x+6,q.y+6,q.x+9,q.y+10,2);draw_line_width(q.x+9,q.y+10,q.x+15,q.y+2,2);}
    }
    mev_map_icons(L.ox,L.oy,L.k,1.1); // events and the way down of a generated map, once found
    var goal=world_map_goal();
    if(is_struct(goal)){var q=world_map_point(L,goal.x,goal.y);world_map_icon("goal",q.x,q.y,1.2);var gw2=ui_text_w(goal.label,.8)+16;uk_begin(true);uk_panel(q.x-gw2*.5,q.y+12,gw2,ui_text_h(goal.label,.8)+5,6,mv3_col("navy"),.85,0,c_white,0);uk_end(); // a dark plate: the light name reads on any ground (visual-qa K75)
        mv3_text(q.x,q.y+14,goal.label,mv3_col("ink"),.8,fa_center);}
    var M=map_markers();for(var i=0;i<array_length(M);i++){var q=world_map_point(L,M[i].x,M[i].y);map_marker_draw(M[i],q.x,q.y);} // the player's own marks over the goal
    if(instance_exists(pl)){var q=world_map_point(L,pl.x,pl.y);world_map_icon("player",q.x,q.y-6,1.1);}
    // legend
    var lx=L.legend.x,ly=L.legend.y,lw=L.legend.w,lh=L.legend.h;
    mv3_card(lx,ly,lw,lh);
    var legend=[["player","Spieler"],["goal","Ziel"],["chest","Truhe"],["ruin","Ruine (optional)"],["guard","Waechter (optional)"],["marker","Marker"],["fog","Unerkundetes Gebiet"]];
    if(w3g_on())array_push(legend,["arena","Arena"],["wave","Wellenkreis"],["portal_open","Weg zur naechsten Etage"]);
    for(var i=0;i<array_length(legend);i++){world_map_icon(legend[i][0],lx+24,ly+22+i*21,.8);mv3_text(lx+42,ly+14+i*21,legend[i][1],mv3_col("ink"),.82);}
    // run statistics, bottom right (concept: stays at its place); without the count of spell casts since 06.12.2026 (user, play test 21)
    var t=run_totals(),sw=L.stats.w,sh=L.stats.h,sx=L.stats.x,sy=L.stats.y;
    mv3_card(sx,sy,sw,sh);mv3_ribbon(sx+10,sy+10,sw-20,"Laufstatistik",22);
    var rows=[["Gesamtschaden",run_progress_total_damage(),0],["Zauberschaden",t.spell_damage,1],["Autoschaden",t.auto_damage,1],["Monster besiegt",global.run_kills,0],["Auto-Hits",t.auto_hits,0],["Heilung",t.healing,0]];
    for(var i=0;i<array_length(rows);i++){var yy=sy+40+i*21;mv3_text(sx+16+rows[i][2]*14,yy,(rows[i][2]>0 ? "- " : "")+rows[i][0],i==0 ? mv3_col("blue") : mv3_col("ink"),.85);mv3_text(sx+sw-16,yy,mv3_number(rows[i][1]),mv3_col("ink"),.85,fa_right);}
    if(!run_progress_enabled())mv3_text(L.mx+L.mw/2,L.my+L.mh-26,"In diesem Modus gibt es keine Fundorte.",mv3_col("ink_soft"),.85,fa_center);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
