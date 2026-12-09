/// Dynamic World Progression (prototype, level 1 "Wald"; docs/Systeme/Level & Welten.md, Kampf & Begegnungen 9).
/// The open forest stays as it is until minute 25. Then the forest closes like a shrinking valley around the way from the
/// player to a temple court that is placed relative to the player's position and heading:
///   - thickets block cells outside the valley, but only cells that are off screen (nothing visible is ever rewritten);
///   - the forest closes like a zone (user order 29.11.2026, reworked 01.12.2026 after the user's playtest: "von aussen
///     pro Tick eine Schicht Nebel ... von aussen nach innen"): from minute 25 a mist comes from the edge of the forest
///     toward the temple, one layer of cells (128 px) at a time, and reaches the court after DWP_CLOSE_SECONDS; inside it
///     health drains in steady ticks (no bursts to dodge). The thickets close the valley around the way much faster
///     (DWP_THICKET_SECONDS, "viel aggressiver die Baeume"), always off screen;
///   - the court (ruin kit, texture group Level_Ruin) is built off screen; the third miniboss waits there and appears
///     when the player enters; the final boss awakens from minute 30 on; after it the level ends.
/// Fairness by construction: blocked cells are never visible when they change, the valley is never narrower than the
/// player's distance to the way minus 100 px (so the view always overlaps it), and a flood fill watches reachability.
/// One struct global.dwp; work happens in a 0.1 s tick over a slice of the 32x32 cell grid (no per-frame world scans).
/// Prefix dwp_. The generator keeps the run seed and only changes its rules (cells, width, front) with time and player.

#macro DWP_CELL 128
#macro DWP_T_TRANSITION 1500
#macro DWP_T_TEMPLE 300       // minute 5: the temple court is built and can be found and explored (user order 29.11.2026)
// Enemy pressure near the temple as shares of the level's normal population (population_profile). New values of
// 29.11.2026, checked by the world suite (the court never fills up, the way to the guardian stays open), not balanced.
#macro DWP_POP_CLOSING .5     // while the forest closes
#macro DWP_POP_COURT .4       // in the court without a boss
#macro DWP_POP_FIGHT .25      // in the court while the guardian or the final boss lives
#macro DWP_WAVE_PAUSE 6       // seconds between two waves at least
#macro DWP_WAVE_CLEAR 220     // no enemy appears this close to the line between the player and the boss
#macro DWP_T_BOSS 1800
#macro DWP_ARENA_CW 14
#macro DWP_ARENA_CH 10
#macro DWP_W_START 1500
#macro DWP_W_END 250
#macro DWP_CLOSE_SECONDS 55      // the mist reaches the temple court after this time (one layer of cells per step)
#macro DWP_THICKET_SECONDS 20    // the thickets close the valley around the way in this time (user 01.12.2026: much faster)
#macro DWP_FRONT_DELAY 4
#macro DWP_VIEW_MARGIN 128
#macro DWP_ROUTE_MARGIN 150     // 3D levels: the way round the boss place runs this far outside its walls (dwp_route)
// Mist outside the safe valley: grace before it hurts, tick length, share of the maximum health per tick (new, untested)
#macro DWP_MIST_GRACE 1.2
#macro DWP_MIST_TICK 0.5
#macro DWP_MIST_DAMAGE_PCT 0.03

/// Fresh state (reset_round). Ruin textures of a previous run are released here.
function dwp_reset() {
    if(variable_global_exists("dwp") && is_struct(global.dwp) && global.dwp.textures)texture_flush("Level_Ruin");
    global.level_complete=false;
    global.dwp={phase:"open",t:0,seed:0,rng:1,cols:0,rows:0,cell:[],inst:[],grow:[],scan:0,tick:0,slow:0,
        ax0:0,ay0:0,ax1:0,ay1:0,ix0:0,iy0:0,ix1:0,iy1:0,cx:0,cy:0,gate_x:0,gate_y:0,out_x:0,out_y:0,gate_side:0,
        p0x:0,p0y:0,path_len:1,front:0,w:DWP_W_START,w_sched:DWP_W_START,progress:0,
        hx:0,hy:0,hx_prev:0,hy_prev:0,h_timer:0,exposure:0,mist_timer:0,mist_hits:0,
        boss:noone,boss_timer:-1,mini:noone,mini_timer:-1,clear_timer:-1,msg:"",msg_time:0,textures:false,
        placed:0,removed:0,violations:0,carved:0,step_us:0,built:false,gates:[],zone_r:100000,zone_max:100000,zone_min:0,zone_layers:1,thinned:false,fixed:false,gate_open:-1};
}
function dwp_state() {if(!variable_global_exists("dwp") || !is_struct(global.dwp))dwp_reset();return global.dwp;}
/// Rooms with a course: the forest (its temple court is built during the run) and the 3D levels (the boss place of
/// the floor plan stands from the start, dwp_prepare_fixed; nothing is built, no thicket grows, the mist alone closes
/// the level, and from minute 25 only one gate of the boss place stays open, a different one from run to run).
function dwp_room() {return room==Room1 || w3_on();}
/// Words of the course per level: the 2D forest closes toward its temple, the mist of the 3D levels drives into the boss
/// place (forest: the clearing before the outer gate of the temple; temple: the hall of the descent; sunken temple: the
/// dry hall). The words of the 3D levels end where the way in of this run is named (begin, closed; dwp_gate_name, whose
/// last word is gate: a gate in the temples, a path in the forest).
function dwp_text(_key) {
    static forest={begin:"Der Wald schliesst sich! Lauf zum Tempel.",mist:"Im Nebel! Zurueck auf den Weg zum Tempel.",closing:"Der Wald schliesst sich in ",goal:"zum Tempel",
        closed:"Der Wald ist verschlossen  -  in den Tempel",wake:"Der Tempel erwacht in ",stir:"Etwas regt sich im Tempelhof ...",guard:"Ein Waechter stellt sich dir in den Weg.",
        seal:"Das Siegel bricht ...",boss:"Der Waechter des Tempels erwacht.",done:"Der Wald ist bezwungen.",title:"WALD BEZWUNGEN",place:"Tempelhof",gate:"tor"};
    static shrine={begin:"Nebel zieht ueber das Wasser! In den Saal durch das ",mist:"Im Nebel! Zurueck auf den Weg in den Saal.",closing:"Der Nebel schliesst den Tempel in ",goal:"in den Saal",
        closed:"Der Tempel liegt im Nebel",wake:"Der Saal erwacht in ",stir:"Etwas regt sich im Saal ...",guard:"Ein Waechter stellt sich dir in den Weg.",
        seal:"Der Saal bebt ...",boss:"Der Waechter des versunkenen Tempels erwacht.",done:"Der versunkene Tempel ist bezwungen.",title:"VERSUNKENER TEMPEL BEZWUNGEN",place:"Saal",gate:"tor"};
    static temple={begin:"Nebel zieht durch die Hoefe! Zur Halle des Abstiegs durch das ",mist:"Im Nebel! Zurueck auf den Weg zur Halle.",closing:"Der Nebel schliesst den Tempel in ",goal:"zur Halle",
        closed:"Der Tempel liegt im Nebel",wake:"Die Halle erwacht in ",stir:"Etwas regt sich in der Halle ...",guard:"Ein Waechter stellt sich dir in den Weg.",
        seal:"Die Halle bebt ...",boss:"Der Waechter des Abstiegs erwacht.",done:"Der Tempel ist bezwungen.",title:"TEMPEL BEZWUNGEN",place:"Halle des Abstiegs",gate:"tor"};
    static wald={begin:"Nebel zieht durch den Wald! Zur Lichtung am Tempeltor ueber den ",mist:"Im Nebel! Zurueck auf den Weg zur Lichtung.",closing:"Der Nebel schliesst den Wald in ",goal:"zur Lichtung",
        closed:"Der Wald liegt im Nebel",wake:"Die Lichtung erwacht in ",stir:"Etwas regt sich auf der Lichtung ...",guard:"Ein Waechter stellt sich dir in den Weg.",
        seal:"Das Tempeltor bebt ...",boss:"Der Waechter des Tempeltors erwacht.",done:"Der Wald ist bezwungen.",title:"WALD BEZWUNGEN",place:"Lichtung am Tempeltor",gate:"pfad"};
    static burg={begin:"Nebel steigt aus dem Tal! In den Oberen Hof durch das ",mist:"Im Nebel! Zurueck auf den Weg zum Oberen Hof.",closing:"Der Nebel schliesst die Burg in ",goal:"zum Oberen Hof",
        closed:"Die Burg liegt im Nebel",wake:"Der Obere Hof erwacht in ",stir:"Etwas regt sich vor dem Bergfried ...",guard:"Ein Waechter stellt sich dir in den Weg.",
        seal:"Das Tor des Bergfrieds bebt ...",boss:"Der Waechter von Nebelgrat erwacht.",done:"Burg Nebelgrat ist bezwungen.",title:"NEBELGRAT BEZWUNGEN",place:"Oberer Hof",gate:"tor"};
    var key=w3_on() ? w3_level().key : "",t=key=="tempel" ? temple : (key=="wald" ? wald : (key=="nebelgrat" ? burg : (key=="" ? forest : shrine)));
    return t[$ _key];
}
/// The forest of a normal run and the free test scene use the progression; isolated boss fights, reviews and test
/// set-ups that consumed the whole boss schedule do not.
function dwp_level_enabled() {
    if(!dwp_room())return false;
    var d=level_def(0);if(!variable_struct_exists(d,"progression") || d.progression!="dwp")return false;
    if(variable_global_exists("dwp_disabled") && global.dwp_disabled)return false;
    if(review_active())return false;
    if(troom_active())return false; // the test room: time stands still, no temple, no closing forest
    if(variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active)return variable_struct_exists(global.boss_test,"scene") && global.boss_test.scene;
    return dwp_state().phase!="open" || !global.boss_spawned[BOSS_SLOT_FINAL];
}
/// The last two schedule slots belong to the progression in the forest (boss_schedule_step skips them): the miniboss of
/// minute 25 waits in the temple court (user decision 29.11.), the final boss awakens there from minute 30 on.
function dwp_owns_slot(_i) {
    if(_i<BOSS_SLOT_FINAL-1 || _i>BOSS_SLOT_FINAL || !dwp_room())return false;
    var d=level_def(0);return variable_struct_exists(d,"progression") && d.progression=="dwp" && !(variable_global_exists("dwp_disabled") && global.dwp_disabled);
}
/// While the forest closes and in the court the timed schedule pauses.
function dwp_schedule_locked() {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp))return false;
    return global.dwp.phase!="open" && global.dwp.phase!="done" && dwp_room();
}
function dwp_rand(_limit) {var s=dwp_state();s.rng=(s.rng*16807) mod 2147483647;return floor(s.rng/2147483647*_limit);}
function dwp_randf() {var s=dwp_state();s.rng=(s.rng*16807) mod 2147483647;return s.rng/2147483647;}
function dwp_message(_text,_seconds=5) {var s=dwp_state();s.msg=_text;s.msg_time=_seconds;}

// ---------------- Cells ----------------
function dwp_cell_index(_x,_y) {
    var s=global.dwp,c=floor(_x/DWP_CELL),r=floor(_y/DWP_CELL);
    if(c<0 || r<0 || c>=s.cols || r>=s.rows)return -1;
    return r*s.cols+c;
}
/// Collision of the dynamic layer (thickets, court rim); called from scenery_point_blocked for the forest.
function dwp_point_blocked(_x,_y,_pad=0) {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp))return false;
    var s=global.dwp;if(s.cols==0)return false;
    var c0=floor((_x-_pad)/DWP_CELL),c1=floor((_x+_pad)/DWP_CELL),r0=floor((_y-_pad)/DWP_CELL),r1=floor((_y+_pad)/DWP_CELL);
    for(var r=r0;r<=r1;r++)for(var c=c0;c<=c1;c++) {
        if(c<0 || r<0 || c>=s.cols || r>=s.rows)continue;
        var v=s.cell[r*s.cols+c];if(v==1 || v==3)return true;
    }
    return false;
}
/// A cell counts as visible while its square (plus the reach of a thicket sprite) touches the view.
function dwp_cell_visible(_c,_r) {
    var v=combat_view_rect(),x0=_c*DWP_CELL,y0=_r*DWP_CELL;
    return x0+DWP_CELL>v.left-DWP_VIEW_MARGIN && x0<v.right+DWP_VIEW_MARGIN && y0+DWP_CELL>v.top-DWP_VIEW_MARGIN && y0<v.bottom+DWP_VIEW_MARGIN+64; // props reach up from their foot: more room below
}
function dwp_cell_free(_c,_r) {var s=global.dwp;if(_c<0 || _r<0 || _c>=s.cols || _r>=s.rows)return false;var v=s.cell[_r*s.cols+_c];return v==0 || v==2;}
function dwp_cell_near_free(_c,_r,_d) {
    for(var rr=_r-_d;rr<=_r+_d;rr++)for(var cc=_c-_d;cc<=_c+_d;cc++)if(dwp_cell_free(cc,rr))return true;
    return false;
}
/// Thicket (or sometimes a fallen trunk) that shows a blocked cell. Only ever created off screen.
function dwp_cell_dress(_c,_r) {
    var s=global.dwp,k=_r*s.cols+_c;if(instance_exists(s.inst[k]))return;
    if(dwp_cell_visible(_c,_r)){s.violations++;return;}
    var h=vfx_hash(_c*7+_r*13,s.seed mod 1000)*.5+.5,h2=vfx_hash(_c*3+_r*17,s.seed mod 997)*.5+.5,prop=h>.9 ? 18 : (h>.45 ? 16 : 17),sc=.98+.14*h2;
    var e=instance_create_layer(_c*DWP_CELL+64+round((h2-.5)*26),_r*DWP_CELL+112+round((h-.5)*18),"MasterScenery",ObjectMasterScenery,{image_index:prop,image_xscale:(h2>.5 ? sc : -sc),image_yscale:sc});
    e.dwp_owned=true;s.inst[k]=e;s.placed++;
}
/// Flood fill over free cells from the player to the gate (softlock watch; also used by the tests).
function dwp_reachable() {
    var s=global.dwp;if(s.phase=="open" || !instance_exists(ObjectPlayer))return true;
    var a=dwp_cell_index(ObjectPlayer.x,ObjectPlayer.y-6),b=dwp_cell_index(s.gate_x,s.gate_y);if(a<0 || b<0)return false;
    if(a==b)return true;
    var seen=array_create(s.cols*s.rows,false),q=[a],qi=0;seen[a]=true;
    while(qi<array_length(q)) {
        var k=q[qi];qi++;var c=k mod s.cols,r=k div s.cols;
        for(var d=0;d<4;d++) {
            var cc=c+(d==0 ? 1 : (d==1 ? -1 : 0)),rr=r+(d==2 ? 1 : (d==3 ? -1 : 0));
            if(cc<0 || rr<0 || cc>=s.cols || rr>=s.rows)continue;
            var n=rr*s.cols+cc;if(seen[n])continue;
            var v=s.cell[n];if(v==1 || v==3)continue;
            if(n==b)return true;
            seen[n]=true;array_push(q,n);
        }
    }
    return false;
}

// ---------------- Way, valley, thorn front ----------------
/// Distance to the way [start .. gate front .. gate .. court centre]; _from: arc length of the start on p0 -> gate front.
function dwp_way_distance(_x,_y,_from) {
    var s=global.dwp,k=clamp(_from/max(1,s.path_len),0,1),sx=lerp(s.p0x,s.out_x,k),sy=lerp(s.p0y,s.out_y,k);
    var d=boss_point_segment_distance(_x,_y,sx,sy,s.out_x,s.out_y);
    d=min(d,boss_point_segment_distance(_x,_y,s.out_x,s.out_y,s.gate_x,s.gate_y));
    return min(d,boss_point_segment_distance(_x,_y,s.gate_x,s.gate_y,s.cx,s.cy));
}
/// Arc length of the projection of a point onto p0 -> gate front.
function dwp_way_progress(_x,_y) {
    var s=global.dwp,dx=s.out_x-s.p0x,dy=s.out_y-s.p0y,l2=max(1,dx*dx+dy*dy);
    return clamp(((_x-s.p0x)*dx+(_y-s.p0y)*dy)/l2,0,1)*s.path_len;
}
function dwp_in_court(_x,_y) {var s=global.dwp;return _x>s.ix0 && _x<s.ix1 && _y>s.iy0 && _y<s.iy1;}
/// Overgrown = taken by the mist: further from the temple court than the edge of the zone (never inside the court).
/// Since 01.12.2026 the zone is a circle around the court that shrinks from the far edge of the forest one layer at a
/// time (dwp_step); before, the mist covered everything outside a valley along the way at once.
function dwp_overgrown(_x,_y) {
    var s=global.dwp;if(s.phase=="open" || s.phase=="done")return false;
    if(_x>s.ax0 && _x<s.ax1 && _y>s.ay0 && _y<s.ay1)return false;
    return point_distance(_x,_y,s.cx,s.cy)>s.zone_r;
}

// ---------------- Site and court ----------------
/// Court position: off screen, inside the room, as far as possible along the player's heading at about 1500 px.
function dwp_pick_site(_px,_py,_heading) {
    var s=global.dwp,v=combat_view_rect(),m=DWP_VIEW_MARGIN+48,best=undefined,best_score=-1000000;
    for(var c=1;c+DWP_ARENA_CW<=s.cols-1;c++)for(var r=1;r+DWP_ARENA_CH<=s.rows-1;r++) {
        var x0=c*DWP_CELL,y0=r*DWP_CELL,x1=x0+DWP_ARENA_CW*DWP_CELL,y1=y0+DWP_ARENA_CH*DWP_CELL;
        if(!(x1<v.left-m || x0>v.right+m || y1<v.top-m || y0>v.bottom+m))continue;
        var mx=(x0+x1)*.5,my=(y0+y1)*.5,dist=point_distance(_px,_py,mx,my);
        var sc=dcos(angle_difference(point_direction(_px,_py,mx,my),_heading))*620-abs(dist-1850)*.7+vfx_hash(c*31+r,s.seed mod 991)*40;
        // the court must not swallow a place of the run (chest, ruin, guard): it exists from minute 5 on
        if(variable_global_exists("run_progress") && is_struct(global.run_progress) && variable_struct_exists(global.run_progress,"pois"))
            for(var q=0;q<array_length(global.run_progress.pois);q++){var po=global.run_progress.pois[q];if(po.x>x0-260 && po.x<x1+260 && po.y>y0-260 && po.y<y1+260)sc-=3000;}
        if(sc>best_score){best_score=sc;best={c:c,r:r};}
    }
    return best;
}
function dwp_scenery_add(_x,_y,_prop,_scale,_mirror=false) {
    var e=instance_create_layer(_x,_y,"MasterScenery",ObjectMasterScenery,{image_index:_prop,image_xscale:_mirror ? -_scale : _scale,image_yscale:_scale});
    e.dwp_owned=true;global.dwp.placed++;return e;
}
/// Build the temple court off screen: rim cells blocked (walls, pillars, thickets), a gate of three cells in the
/// middle of each of its four sides (since 29.11.2026: the court stands from minute 5 on and the player may come from
/// anywhere), floor cells reserved, braziers around the seal. Old scenery inside is removed (it was never in view).
function dwp_build_court(_site,_px,_py) {
    var s=global.dwp,C=DWP_CELL;
    s.ax0=_site.c*C;s.ay0=_site.r*C;s.ax1=s.ax0+DWP_ARENA_CW*C;s.ay1=s.ay0+DWP_ARENA_CH*C;
    s.ix0=s.ax0+C;s.iy0=s.ay0+C;s.ix1=s.ax1-C;s.iy1=s.ay1-C;s.cx=(s.ax0+s.ax1)*.5;s.cy=(s.ay0+s.ay1)*.5;
    var gc=_site.c+DWP_ARENA_CW div 2,gr=_site.r+DWP_ARENA_CH div 2,gxc=gc*C+C*.5,gyc=gr*C+C*.5,c0=_site.c,c1=_site.c+DWP_ARENA_CW-1,r0=_site.r,r1=_site.r+DWP_ARENA_CH-1;
    // gates: 0 west, 1 east, 2 north, 3 south; x/y the gate cell, ox/oy the point outside where the way arrives
    s.gates=[{side:0,x:s.ax0+C*.5,y:gyc,ox:s.ax0-C*1.6,oy:gyc},{side:1,x:s.ax1-C*.5,y:gyc,ox:s.ax1+C*1.6,oy:gyc},
        {side:2,x:gxc,y:s.ay0+C*.5,ox:gxc,oy:s.ay0-C*1.6},{side:3,x:gxc,y:s.ay1-C*.5,ox:gxc,oy:s.ay1+C*1.6}];
    dwp_gate_use(_px,_py);
    var old=[],G=s.gates;
    with(ObjectMasterScenery) {
        var hit=x>global.dwp.ax0-40 && x<global.dwp.ax1+40 && y>global.dwp.ay0-20 && y<global.dwp.ay1+60;
        // gate approaches: old trees would hide the gates
        if(!hit && master_prop<4)for(var q=0;q<4;q++){var gq=G[q];if(x>min(gq.x,gq.ox)-430 && x<max(gq.x,gq.ox)+430 && y>min(gq.y,gq.oy)-300 && y<max(gq.y,gq.oy)+420){hit=true;break;}}
        if(hit)array_push(old,id);
    }
    for(var i=0;i<array_length(old);i++){instance_destroy(old[i]);s.removed++;}
    for(var r=r0;r<=r1;r++)for(var c=c0;c<=c1;c++) {
        var rim=(c==c0 || r==r0 || c==c1 || r==r1),k=r*s.cols+c;
        var gate=rim && ((abs(r-gr)<=1 && (c==c0 || c==c1)) || (abs(c-gc)<=1 && (r==r0 || r==r1)));
        s.cell[k]=(rim && !gate) ? 3 : 2;
        if(rim && !gate)dwp_cell_dress(c,r);
    }
    // architecture on the rim: walls along the far and near side, pillars along the flanks, an arch or pillars at the gates
    for(var xx=s.ax0+C*.75;xx<s.ax1-C*.5;xx+=C*1.25) {
        if(abs(xx-gxc)<C*1.9)continue;
        dwp_scenery_add(xx,s.iy0-10,10,1.2,dwp_rand(2)==0);dwp_scenery_add(xx,s.ay1-18,10,1.2,dwp_rand(2)==0);
    }
    for(var yy=s.iy0+C*.9;yy<s.iy1;yy+=C*1.45) {
        if(abs(yy-gyc)<C*1.9)continue;
        dwp_scenery_add(s.ix0-30,yy,8,1.6);dwp_scenery_add(s.ix1+30,yy,8,1.6);
    }
    for(var q=0;q<4;q++) {
        var g=G[q],gx=g.side==0 ? 1 : (g.side==1 ? -1 : 0),gy=g.side==2 ? 1 : (g.side==3 ? -1 : 0); // gate -> court
        if(g.side>=2)dwp_scenery_add(g.x,g.side==2 ? s.iy0-6 : s.ay1-14,9,1.9);
        else {dwp_scenery_add(g.x,g.y-C*1.55,8,1.6);dwp_scenery_add(g.x,g.y+C*1.75,8,1.6);}
        dwp_scenery_add(g.x+gx*150-gy*150,g.y+gy*150+gx*150+20,11,.95);dwp_scenery_add(g.x+gx*150+gy*150,g.y+gy*150-gx*150+20,11,.95);
        for(var i=0;i<5;i++){var hx=g.x+(g.side>=2 ? (i-2)*62+dwp_rand(24)-12 : (g.side==0 ? -1 : 1)*(40+dwp_rand(70))),hy=g.y+(g.side>=2 ? (g.side==2 ? -1 : 1)*(40+dwp_rand(70)) : (i-2)*62+dwp_rand(24)-12);
            dwp_scenery_add(hx,hy+24,14,1.05+dwp_randf()*.25,dwp_rand(2)==0);} // broken flagstones spill out of the gate (no ruler-straight floor edge)
    }
    dwp_scenery_add(s.cx,s.cy+6,20,1.1);                                  // boss seal in the floor
    for(var i=0;i<4;i++)dwp_scenery_add(s.cx+(i mod 2==0 ? -1 : 1)*330,s.cy+(i<2 ? -1 : 1)*200+30,11,.95);
    for(var i=0;i<10;i++)dwp_scenery_add(s.ix0+60+dwp_rand(round(s.ix1-s.ix0-120)),s.iy0+70+dwp_rand(round(s.iy1-s.iy0-110)),i<4 ? 12 : 15,.8+dwp_randf()*.3,dwp_rand(2)==0);
}
/// The gate the way leads to: the one whose outside point is nearest to _px/_py.
function dwp_gate_use(_px,_py) {
    var s=global.dwp,best=0,bd=1000000000;
    for(var q=0;q<array_length(s.gates);q++){var d=point_distance(_px,_py,s.gates[q].ox,s.gates[q].oy);if(d<bd){bd=d;best=q;}}
    var g=s.gates[best];s.gate_side=g.side;s.gate_x=g.x;s.gate_y=g.y;s.out_x=g.ox;s.out_y=g.oy;
}
// ---------------- 3D levels: one way in per run ----------------
// User order 06.12.2026: the way into the boss place is not the same every time (from above, from below, from the
// left, from the right), in every level. From minute 25 one gate of the boss place stays open: first the side is
// drawn from the seed of the run, then a gate of that side (two gates in the north must not make the north twice as
// likely). The other gates close, each one only while it is out of view (nothing visible is ever rewritten); who
// stands at another gate at minute 25 can still walk in there. Hint, arrow and map lead to the open gate.
function dwp_gate_set(_q) {var s=global.dwp,g=s.gates[_q];s.gate_side=g.side;s.gate_x=g.x;s.gate_y=g.y;s.out_x=g.ox;s.out_y=g.oy;}
function dwp_gate_draw() {
    var s=global.dwp,sides=[],pick=[],n=array_length(s.gates);
    for(var i=0;i<n;i++)if(!array_contains(sides,s.gates[i].side))array_push(sides,s.gates[i].side);
    dwp_rand(2);dwp_rand(2); // the first numbers of a small seed are small: two steps mix them
    var side=sides[dwp_rand(array_length(sides))];
    for(var i=0;i<n;i++)if(s.gates[i].side==side)array_push(pick,i);
    return pick[dwp_rand(array_length(pick))];
}
/// Name of a gate for the hint: its side, and where a side has two gates, which of them.
function dwp_gate_name(_q) {
    static names=["West","Ost","Nord","Sued"];
    var s=global.dwp,g=s.gates[_q],twin=false,word=names[g.side];
    for(var i=0;i<array_length(s.gates);i++)if(i!=_q && s.gates[i].side==g.side)twin=true;
    if(twin)word=g.side>=2 ? word+(g.x<s.cx ? "west" : "ost") : (g.y<s.cy ? "Nord" : "Sued")+string_lower(word);
    return word+dwp_text("gate");
}
/// A gate counts as visible while its opening, with what closes it (up to 2.5 m tall), touches the view.
function dwp_gate_visible(_q) {
    var v=combat_view_rect(),r=w3_gate_rect(_q),m=DWP_VIEW_MARGIN;
    return r[2]>v.left-m && r[0]<v.right+m && r[3]>v.top-m && r[1]<v.bottom+m+120;
}
/// Every 0.1 s from minute 25 on: gates that are not this run's way in close as soon as they are out of view. An
/// enemy that stands in the opening is set in front of it first.
function dwp_gates_step() {
    var s=global.dwp;
    for(var i=0;i<array_length(s.gates);i++) {
        var g=s.gates[i];if(i==s.gate_open || g.shut || dwp_gate_visible(i))continue;
        var r=w3_gate_rect(i,30),ox=g.ox,oy=g.oy,k=0;
        with(ObjectMonster)if(x>r[0] && x<r[2] && y>r[1] && y<r[3]){x=ox+((k mod 5)-2)*18;y=oy+(((k div 5) mod 3)-1)*18;k++;}
        g.shut=true;w3_gate_close(i);s.placed++;
        show_debug_message("DWP_GATE_SHUT "+json_stringify({gate:i,side:g.side,t:round(global.round_seconds)}));
    }
}
/// Does the segment touch the rectangle? (Liang-Barsky)
function dwp_seg_rect(_x0,_y0,_x1,_y1,_l,_t,_r,_b) {
    var dx=_x1-_x0,dy=_y1-_y0,t0=0,t1=1,p=[-dx,dx,-dy,dy],q=[_x0-_l,_r-_x0,_y0-_t,_b-_y0];
    for(var i=0;i<4;i++) {
        if(p[i]==0){if(q[i]<0)return false;}
        else {var k=q[i]/p[i];if(p[i]<0){if(k>t1)return false;t0=max(t0,k);}else{if(k<t0)return false;t1=min(t1,k);}}
    }
    return true;
}
/// The way to the open gate leads round the boss place when the gate lies behind it. Way points are the four corners
/// of the place (with room to walk) and the point in front of the gate; walls are the place itself and the piece on
/// its north side that reaches the rim (outer gate, descent; front of the floor plan). Returns the next point to walk
/// to and the length of the whole way to the gate.
function dwp_route(_px,_py) {
    var s=global.dwp,m=DWP_ROUTE_MARGIN,F=w3_level().front,hf=array_length(F)==4,tail=point_distance(s.out_x,s.out_y,s.gate_x,s.gate_y);
    // in the place, or in one of its openings (walls are solid): to the middle
    if(_px>s.ax0-40 && _px<s.ax1+40 && _py>s.ay0-40 && _py<s.ay1+40)return {x:s.cx,y:s.cy,len:point_distance(_px,_py,s.cx,s.cy)};
    if(point_distance(_px,_py,s.gate_x,s.gate_y)<tail)return {x:s.gate_x,y:s.gate_y,len:point_distance(_px,_py,s.gate_x,s.gate_y)}; // on the ground in front of the gate: in
    var P=[[_px,_py],[s.ax0-m,s.ay0-m],[s.ax1+m,s.ay0-m],[s.ax1+m,s.ay1+m],[s.ax0-m,s.ay1+m],[s.out_x,s.out_y]],n=6,far=1000000000;
    var dist=array_create(n,far),prev=array_create(n,-1),used=array_create(n,false);
    dist[0]=0;
    repeat(n) {
        var k=-1;for(var i=0;i<n;i++)if(!used[i] && dist[i]<far && (k<0 || dist[i]<dist[k]))k=i;
        if(k<0 || k==n-1)break;
        used[k]=true;
        for(var j=1;j<n;j++) {
            if(used[j])continue;
            var ax=P[k][0],ay=P[k][1],bx=P[j][0],by=P[j][1];
            if(dwp_seg_rect(ax,ay,bx,by,s.ax0-40,s.ay0-40,s.ax1+40,s.ay1+40) || (hf && dwp_seg_rect(ax,ay,bx,by,F[0]-30,F[1]-30,F[2]+30,F[3]+30)))continue;
            var d=dist[k]+point_distance(ax,ay,bx,by);if(d<dist[j]){dist[j]=d;prev[j]=k;}
        }
    }
    if(prev[n-1]<0)return {x:s.out_x,y:s.out_y,len:point_distance(_px,_py,s.out_x,s.out_y)+tail}; // no chain (the hero stands inside the piece on the north side): straight
    var w=n-1;while(prev[w]>0)w=prev[w];
    if(w==n-1 && point_distance(_px,_py,s.out_x,s.out_y)<90)return {x:s.gate_x,y:s.gate_y,len:point_distance(_px,_py,s.gate_x,s.gate_y)}; // in front of the gate: in
    return {x:P[w][0],y:P[w][1],len:dist[n-1]+tail};
}

/// Signs of the ruin along the way (off-screen spots only): braziers as lights to follow, fallen pillars and paving
/// toward the gate.
function dwp_dress_way() {
    var s=global.dwp,nx=-(s.out_y-s.p0y)/s.path_len,ny=(s.out_x-s.p0x)/s.path_len,side=1;
    for(var d=320;d<s.path_len-60;d+=260) {
        var k=d/s.path_len,wx=lerp(s.p0x,s.out_x,k),wy=lerp(s.p0y,s.out_y,k);side=-side;
        var bx=wx+nx*side*105,by=wy+ny*side*105;
        if(!dwp_cell_visible(floor(bx/DWP_CELL),floor(by/DWP_CELL)))dwp_scenery_add(bx,by,11,.9);
        if(s.path_len-d<900) {
            var px=wx-nx*side*170,py=wy-ny*side*170;
            if(!dwp_cell_visible(floor(px/DWP_CELL),floor(py/DWP_CELL)))dwp_scenery_add(px,py,dwp_rand(3)==0 ? 12 : 8,1.25+dwp_randf()*.3);
            if(!dwp_cell_visible(floor(wx/DWP_CELL),floor(wy/DWP_CELL)))dwp_scenery_add(wx+dwp_rand(60)-30,wy+dwp_rand(40)-20,14,1.15,dwp_rand(2)==0);
        }
    }
}

// ---------------- Phases ----------------
/// Start of the transition: seed, grid, court, way. Rules of the generator change from here on; the seed stays.
/// Minute 5 (user order 29.11.2026): the temple court is built off screen and stays in the forest for the rest of the
/// run. It can be found and explored long before the forest closes; the world map marks it. Seed, grid and court come
/// from here, dwp_begin only starts the closing toward it.
/// 3D levels: the boss place is the one of the floor plan (w3_level) with its gates. The grid only remembers where
/// the mist already lies. Until minute 25 every gate is open.
function dwp_prepare_fixed() {
    var s=global.dwp,L=w3_level(),a=L.arena,pl=ObjectPlayer;
    s.fixed=true;
    s.ix0=a[0];s.iy0=a[1];s.ix1=a[2];s.iy1=a[3];s.ax0=a[0]-32;s.ay0=a[1]-32;s.ax1=a[2]+32;s.ay1=a[3]+32; // inside the walls, and with them
    s.cx=(a[0]+a[2])*.5;s.cy=(a[1]+a[3])*.5;s.gates=[];
    for(var i=0;i<array_length(L.gates);i++) {
        // gates as in the forest: 0 west, 1 east, 2 north, 3 south; ox/oy the point outside where the way arrives
        var g=L.gates[i],side=g[3]=="W" ? 0 : (g[3]=="O" ? 1 : (g[3]=="N" ? 2 : 3)),dx=side==0 ? -1 : (side==1 ? 1 : 0),dy=side==2 ? -1 : (side==3 ? 1 : 0);
        array_push(s.gates,{side:side,x:g[0],y:g[1],ox:g[0]+dx*200,oy:g[1]+dy*200,shut:false});
    }
    dwp_gate_use(pl.x,pl.y);
    s.built=true;
    show_debug_message("DWP_HALL "+json_stringify({seed:s.seed,t:round(global.round_seconds),court:[s.ax0,s.ay0,s.ax1,s.ay1]}));
    return true;
}
function dwp_prepare() {
    var s=dwp_state(),pl=ObjectPlayer;
    if(s.built)return true;
    s.seed=variable_global_exists("dwp_seed_override") ? global.dwp_seed_override : ((variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active) ? global.boss_test.seed : global.boss_rng);
    s.rng=max(1,s.seed mod 2147483646);
    s.cols=ceil(room_width/DWP_CELL);s.rows=ceil(room_height/DWP_CELL);
    s.cell=array_create(s.cols*s.rows,0);s.inst=array_create(s.cols*s.rows,noone);s.grow=array_create(s.cols*s.rows,-1);
    if(w3_on())return dwp_prepare_fixed();
    var moved=point_distance(s.hx_prev,s.hy_prev,pl.x,pl.y),heading=moved>60 ? point_direction(s.hx_prev,s.hy_prev,pl.x,pl.y) : point_direction(pl.x,pl.y,room_width*.5,room_height*.5);
    var site=dwp_pick_site(pl.x,pl.y,heading);
    if(!is_struct(site)){show_debug_message("DWP_BLOCKED no court site");return false;}
    texture_prefetch("Level_Ruin");s.textures=true; // ruin kit stays loaded from here and is released with the run
    dwp_build_court(site,pl.x,pl.y);
    if(instance_exists(ObjectMasterWorld))ObjectMasterWorld.master_cull_x=-100000; // scenery changed: the ground list is rebuilt
    s.built=true;
    if(global.round_seconds<DWP_T_TRANSITION-10)dwp_message("Ein alter Tempel liegt im Wald. Die Karte (Tab) zeigt ihn.",7);
    show_debug_message("DWP_TEMPLE "+json_stringify({seed:s.seed,t:round(global.round_seconds),court:[s.ax0,s.ay0,s.ax1,s.ay1]}));
    return true;
}
function dwp_begin() {
    var s=dwp_state(),pl=ObjectPlayer;
    if(!s.built && !dwp_prepare()){s.phase="done";return false;}
    if(s.fixed) {
        // 3D levels: the gate of this run, drawn from its seed alone (tests name the seed after the boss place was
        // prepared). The game itself adds the clock: the test mode starts every run from the seed of its menu, and
        // the gate shall change there too. Test copies and the simulations keep the pure seed.
        if(variable_global_exists("dwp_seed_override"))s.seed=global.dwp_seed_override;
        else if(game_project_name=="FirstGame")s.seed=(s.seed+get_timer()+floor(date_current_datetime()*86400)) mod 2147483646;
        s.rng=max(1,s.seed mod 2147483646);
        s.gate_open=dwp_gate_draw();dwp_gate_set(s.gate_open);
    } else dwp_gate_use(pl.x,pl.y); // the way leads to the gate that is nearest now
    s.p0x=pl.x;s.p0y=pl.y;
    s.path_len=max(1,point_distance(s.p0x,s.p0y,s.out_x,s.out_y));
    // the zone of the mist: from beyond the farthest corner of the forest down to the court with a margin of one cell
    s.zone_min=point_distance(s.ix0,s.iy0,s.ix1,s.iy1)*.5+DWP_CELL;
    // 3D levels: the gate of this run may lie behind the boss place, so the way round its corners stays clear of the mist too
    if(s.fixed)s.zone_min=max(s.zone_min,point_distance(s.cx,s.cy,s.ax0-DWP_ROUTE_MARGIN,s.ay0-DWP_ROUTE_MARGIN)+96);
    s.zone_max=max(s.zone_min+DWP_CELL,max(point_distance(s.cx,s.cy,0,0),point_distance(s.cx,s.cy,room_width,0),point_distance(s.cx,s.cy,0,room_height),point_distance(s.cx,s.cy,room_width,room_height))+DWP_CELL);
    s.zone_r=s.zone_max;s.zone_layers=max(1,ceil((s.zone_max-s.zone_min)/DWP_CELL));
    if(!s.fixed)dwp_dress_way();
    s.phase="closing";s.t=0;s.front=0;s.w=DWP_W_START;s.w_sched=DWP_W_START;s.progress=0;s.scan=0;
    if(instance_exists(ObjectMasterWorld))ObjectMasterWorld.master_cull_x=-100000;
    fg_sfx("boss_phase");dwp_message(s.fixed ? dwp_text("begin")+dwp_gate_name(s.gate_open)+"." : dwp_text("begin"),s.fixed ? 7 : 6);
    show_debug_message("DWP_BEGIN "+json_stringify({seed:s.seed,px:round(pl.x),py:round(pl.y),court:[s.ax0,s.ay0,s.ax1,s.ay1],gate_side:s.gate_side,gate:s.gate_open,path:round(s.path_len),t:round(global.round_seconds)}));
    return true;
}
/// Enemy pressure near the temple (user order 29.11.2026; before, the horde refilled to its full size inside the closed
/// court and blocked the way to the guardian). Read by population_step: no steady refill any more, capped waves, and
/// while a boss lives no enemy appears on the line between it and the player. undefined = normal population.
function dwp_population() {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp) || !dwp_room())return undefined;
    var s=global.dwp;
    if(s.phase=="open" || s.phase=="done")return undefined;
    var boss=instance_exists(ObjectBossMonster) ? instance_find(ObjectBossMonster,0) : noone;
    var share=s.phase=="cleared" ? 0 : (s.phase=="closing" ? DWP_POP_CLOSING : (instance_exists(boss) ? DWP_POP_FIGHT : DWP_POP_COURT));
    return {share:share,guard:boss,court:s.phase!="closing",pause:DWP_WAVE_PAUSE,clear:DWP_WAVE_CLEAR};
}
/// The mist outside the safe valley (replaces the thorn bursts of the prototype): after a short grace it drains health
/// in steady small ticks for as long as the player stays in it. Nothing to dodge and nothing to read: just move on.
function dwp_mist_step(_dt) {
    var s=global.dwp,pl=ObjectPlayer,exposed=dwp_overgrown(pl.x,pl.y-6);
    s.exposure=exposed ? s.exposure+_dt : max(0,s.exposure-_dt*3);
    if(!exposed){s.mist_timer=0;return;}
    if(s.exposure<DWP_MIST_GRACE)return;
    s.mist_timer-=_dt;
    if(s.mist_timer>0)return;
    s.mist_timer=DWP_MIST_TICK;
    if(player_receive_damage(pl,max(1,pl.max_hp*DWP_MIST_DAMAGE_PCT),"all",0,"Nebel")){s.mist_hits++;pl.health_visible_time=3;}
}
/// Slice of the grid: block cells outside the valley (off screen only), mark overgrown ground, retire hidden thickets.
function dwp_cells_step(_count) {
    var s=global.dwp,total=s.cols*s.rows,pl=ObjectPlayer,anchor=min(s.front,s.progress+150),vr=combat_view_rect(),far=7*DWP_CELL;
    for(var n=0;n<_count;n++) {
        var k=s.scan;s.scan=(s.scan+1) mod total;
        var c=k mod s.cols,r=k div s.cols,v=s.cell[k],mx=c*DWP_CELL+64,my=r*DWP_CELL+64;
        if(v==0) {
            if(!s.fixed && dwp_way_distance(mx,my,anchor)>s.w+92 && !dwp_cell_visible(c,r)) {
                s.cell[k]=1;s.grow[k]=-1; // props come from dwp_dress_near, only around the view
            } else if(s.grow[k]<0 && dwp_overgrown(mx,my))s.grow[k]=s.t;
        } else if(v==1 && instance_exists(s.inst[k]) && !dwp_cell_visible(c,r) && (!dwp_cell_near_free(c,r,2) || mx<vr.left-far || mx>vr.right+far || my<vr.top-far || my>vr.bottom+far)) {
            instance_destroy(s.inst[k]);s.inst[k]=noone;s.removed++; // deep inside the thicket or far from the player: no prop needed
        }
    }
}
/// Thickets exist only where they can come into view: every blocked cell next to free ground inside a ring of five
/// cells around the view has its prop, placed while the cell is still off screen. The pass is complete every tick (no
/// budget): a budget let a blocked cell come into view without its thicket (world suite, zigzag, 27.11.).
function dwp_dress_near() {
    var s=global.dwp,v=combat_view_rect(),R=5*DWP_CELL;
    if(s.fixed)return; // a fixed boss place grows no thicket
    var c0=max(0,floor((v.left-R)/DWP_CELL)),c1=min(s.cols-1,floor((v.right+R)/DWP_CELL)),r0=max(0,floor((v.top-R)/DWP_CELL)),r1=min(s.rows-1,floor((v.bottom+R)/DWP_CELL));
    for(var r=r0;r<=r1;r++)for(var c=c0;c<=c1;c++) {
        var k=r*s.cols+c;if(s.cell[k]!=1 || instance_exists(s.inst[k]) || dwp_cell_visible(c,r))continue;
        if(dwp_cell_near_free(c,r,1))dwp_cell_dress(c,r);
    }
}
/// The miniboss of the schedule slot before the final one, placed across the seal from the player.
function dwp_spawn_mini() {
    var s=global.dwp,pl=ObjectPlayer,slot=BOSS_SLOT_FINAL-1;
    if(instance_exists(ObjectBossMonster))return false;
    var b=boss_spawn(boss_slot_mini_id(slot));
    global.boss_spawned[slot]=true;global.boss_index=max(global.boss_index,slot+1); // also when the spawn fails: the final boss must not wait for ever
    if(!instance_exists(b))return false;
    var a=point_direction(pl.x,pl.y,s.cx,s.cy);
    b.x=clamp(s.cx+lengthdir_x(220,a),s.ix0+160,s.ix1-160);b.y=clamp(s.cy+lengthdir_y(150,a)+40,s.iy0+200,s.iy1-60);
    if(w3_on() && w3_blocked(b.x,b.y,70)){var q=w3_level().miniboss;b.x=q[0];b.y=q[1];} // never inside a pillar of the hall
    b.teleport_x=b.x;b.teleport_y=b.y;s.mini=b;
    dwp_message(dwp_text("guard"),4);
    show_debug_message("DWP_MINI "+json_stringify({id:b.boss_id,t:round(global.round_seconds),x:round(b.x),y:round(b.y)}));
    return true;
}
function dwp_spawn_boss() {
    var s=global.dwp,pl=ObjectPlayer,pick=boss_v2_pick(BOSS_SLOT_FINAL);
    if(pick=="" || instance_exists(ObjectBossMonster))return false;
    var b=boss_spawn(pick);if(!instance_exists(b))return false;
    // opposite the player across the seal, inside the court
    var a=point_direction(pl.x,pl.y,s.cx,s.cy),ox=b.x,oy=b.y;
    b.x=clamp(s.cx+lengthdir_x(260,a),s.ix0+220,s.ix1-220);b.y=clamp(s.cy+lengthdir_y(170,a)+60,s.iy0+300,s.iy1-60);
    if(w3_on() && w3_blocked(b.x,b.y,90)){var q=w3_level().boss;b.x=q[0];b.y=q[1];} // never inside a pillar of the hall
    b.teleport_x=b.x;b.teleport_y=b.y;
    if(variable_instance_exists(b,"v2_child") && instance_exists(b.v2_child)){b.v2_child.x+=b.x-ox;b.v2_child.y+=b.y-oy;}
    b.dwp_final=true;s.boss=b;s.phase="boss";global.boss_spawned[BOSS_SLOT_FINAL]=true;global.boss_index=BOSS_SLOT_FINAL+1;
    dwp_message(dwp_text("boss"),4);
    show_debug_message("DWP_BOSS "+json_stringify({id:pick,t:round(global.round_seconds),x:round(b.x),y:round(b.y)}));
    return true;
}
/// Called from boss_reward_once: the final boss fell, the level ends after the loot.
function dwp_on_boss_defeated(_b) {
    var s=dwp_state();
    if(!variable_instance_exists(_b,"dwp_final") || s.phase!="boss")return;
    s.phase="cleared";s.clear_timer=10;dwp_message(dwp_text("done"),8);
}
function dwp_level_complete() {
    var s=global.dwp;s.phase="done";
    global.level_complete=true;fg_audio_stop_effects();fg_sfx("level_up");fg_music_set("none");
    element_save();savegame_run_end("victory");global.game_over=true;global.game_paused=true;global._pause_index=0;
    show_debug_message("DWP_COMPLETE "+json_stringify({t:round(global.round_seconds),kills:global.run_kills,bosses:global.run_boss_kills}));
}
/// Thinner forest (user 01.12.2026: "teilweise zu viel Baeume auf einmal"): once per run, in every square of 224 px at most
/// two trees stay (oak, maple, pine, ancient tree); the others go, chosen by position, so every run of a seed looks the
/// same. Trees do not block movement, so ways and the closing forest are not affected.
#macro FOREST_THIN_CELL 224
#macro FOREST_THIN_KEEP 2
function forest_thin() {
    var cols=ceil(room_width/FOREST_THIN_CELL),rows=ceil(room_height/FOREST_THIN_CELL),count=array_create(cols*rows,0),gone=0;
    var trees=[];with(ObjectMasterScenery)if(master_prop<4 && !variable_instance_exists(id,"dwp_owned") && !variable_instance_exists(id,"rp_owned"))array_push(trees,id);
    array_sort(trees,function(_a,_b){return (_a.y*8192+_a.x)-(_b.y*8192+_b.x);});
    for(var i=0;i<array_length(trees);i++) {
        var e=trees[i],k=clamp(floor(e.y/FOREST_THIN_CELL),0,rows-1)*cols+clamp(floor(e.x/FOREST_THIN_CELL),0,cols-1);
        count[k]++;if(count[k]>FOREST_THIN_KEEP){instance_destroy(e);gone++;}
    }
    if(instance_exists(ObjectMasterWorld))ObjectMasterWorld.master_cull_x=-100000; // the world renderer rebuilds its lists of trees
    global.forest_thinned=gone;return gone;
}
/// Main step (from boss_world_step, so pause, game over and the combat time step are shared).
function dwp_step(_dt) {
    var s=dwp_state();
    if(s.phase=="done" || !instance_exists(ObjectPlayer) || !dwp_level_enabled())return;
    var pl=ObjectPlayer,started=get_timer();
    if(s.phase=="open") {
        if(!s.thinned){s.thinned=true;if(room==Room1)forest_thin();}
        // heading memory: where the player was about three seconds ago
        s.h_timer-=_dt;if(s.h_timer<=0){s.h_timer=3;if(s.hx==0 && s.hy==0){s.hx=pl.x;s.hy=pl.y;}s.hx_prev=s.hx;s.hy_prev=s.hy;s.hx=pl.x;s.hy=pl.y;}
        s.msg_time=max(0,s.msg_time-_dt);
        // minute 5: the temple court is built (a boss fight that is running is finished first: it clears scenery)
        if(!s.built && (w3_on() || global.round_seconds>=DWP_T_TEMPLE) && !instance_exists(ObjectBossMonster))dwp_prepare(); // 3D level: its hall stands from the start
        // minute 25: the forest closes at once (a boss fight that is still running is finished first)
        if(global.round_seconds>=DWP_T_TRANSITION && !instance_exists(ObjectBossMonster))dwp_begin();
        return;
    }
    s.t+=_dt*(variable_global_exists("dwp_time_scale") ? global.dwp_time_scale : 1); // tests and recordings may run the closing in fast motion
    s.msg_time=max(0,s.msg_time-_dt);
    if(s.phase=="closing" || s.phase=="arena") {
        var k=clamp(s.t/DWP_THICKET_SECONDS,0,1);k=k*k*(3-2*k);
        s.w_sched=lerp(DWP_W_START,DWP_W_END,k);
        // one layer of mist per step, from the edge toward the temple, the last one at DWP_CLOSE_SECONDS
        s.zone_r=max(s.zone_min,s.zone_max-min(s.zone_layers,floor(s.t/(DWP_CLOSE_SECONDS/s.zone_layers)))*DWP_CELL);
        s.front=s.path_len*clamp((s.t-DWP_FRONT_DELAY)/(DWP_CLOSE_SECONDS-DWP_FRONT_DELAY),0,1); // the front reaches the gate when the valley is shut
        s.progress=max(s.progress,dwp_way_progress(pl.x,pl.y));
        // the valley is never narrower than the player's distance to the way minus 100 px: the view always overlaps it
        s.w=max(s.w_sched,dwp_way_distance(pl.x,pl.y,min(s.front,s.progress+150))-100);
    }
    s.tick-=_dt;
    if(s.tick<=0) {
        s.tick=.1;
        if(s.fixed && s.gate_open>=0 && s.phase!="cleared")dwp_gates_step();
        if(s.phase=="closing" || s.phase=="arena") {
            dwp_cells_step(72);dwp_dress_near();
            if(!dwp_in_court(pl.x,pl.y))dwp_mist_step(.1);else{s.exposure=0;s.mist_timer=0;}
        }
        s.slow+=.1;
        if(s.slow>=3) {
            s.slow=0;
            // safety nets (should never fire; counted for the tests): reopen the straight line to the gate, free a pushed player
            if(!s.fixed && !dwp_reachable()){s.carved++;var steps=ceil(point_distance(pl.x,pl.y,s.gate_x,s.gate_y)/48);for(var i=0;i<=steps;i++){var kx=lerp(pl.x,s.gate_x,i/max(1,steps)),ky=lerp(pl.y,s.gate_y,i/max(1,steps)),ci=dwp_cell_index(kx,ky);if(ci>=0 && s.cell[ci]==1){s.cell[ci]=0;if(instance_exists(s.inst[ci])){instance_destroy(s.inst[ci]);s.inst[ci]=noone;}}}show_debug_message("DWP_CARVE");}
        }
        if(dwp_point_blocked(pl.x,pl.y-6)) {
            var pc=floor(pl.x/DWP_CELL),pr=floor((pl.y-6)/DWP_CELL),done=false;
            for(var d=1;d<=3 && !done;d++)for(var rr=pr-d;rr<=pr+d && !done;rr++)for(var cc=pc-d;cc<=pc+d && !done;cc++)if(dwp_cell_free(cc,rr)){pl.x=cc*DWP_CELL+64;pl.y=rr*DWP_CELL+70;done=true;}
        }
    }
    if(s.phase=="closing" && dwp_in_court(pl.x,pl.y)){s.phase="arena";show_debug_message("DWP_ARENA "+string(round(global.round_seconds)));}
    if(s.phase=="arena") {
        // the third miniboss waits in the court: it appears shortly after the player has entered
        if(!global.boss_spawned[BOSS_SLOT_FINAL-1] && !instance_exists(ObjectBossMonster) && dwp_in_court(pl.x,pl.y)) {
            if(s.mini_timer<0){s.mini_timer=2.5;dwp_message(dwp_text("stir"),3);}
            s.mini_timer-=_dt;
            if(s.mini_timer<=0){s.mini_timer=-1;dwp_spawn_mini();}
        }
        if(instance_exists(s.mini)){var mb=s.mini;mb.x=clamp(mb.x,s.ix0+50,s.ix1-50);mb.y=clamp(mb.y,s.iy0+60,s.iy1-10);}
        if(global.round_seconds>=DWP_T_BOSS && global.boss_spawned[BOSS_SLOT_FINAL-1] && !instance_exists(ObjectBossMonster) && dwp_in_court(pl.x,pl.y)) {
            if(s.boss_timer<0){s.boss_timer=2.5;fg_sfx("boss_phase");dwp_message(dwp_text("seal"),3);}
            s.boss_timer-=_dt;
            if(s.boss_timer<=0){s.boss_timer=-1;dwp_spawn_boss();}
        } else if(s.boss_timer>=0 && !dwp_in_court(pl.x,pl.y))s.boss_timer=-1;
    }
    if(s.phase=="boss" && instance_exists(s.boss)) {
        // the fight stays in the court: plain position clamp like the room clamp, the boss logic is untouched
        var b=s.boss,m=variable_instance_exists(b,"body_radius") ? b.body_radius*.6 : 60;
        b.x=clamp(b.x,s.ix0+m,s.ix1-m);b.y=clamp(b.y,s.iy0+m,s.iy1-10);
        if(variable_instance_exists(b,"v2_child") && instance_exists(b.v2_child)){b.v2_child.x=clamp(b.v2_child.x,s.ix0+40,s.ix1-40);b.v2_child.y=clamp(b.v2_child.y,s.iy0+40,s.iy1-10);}
    }
    if(s.phase=="cleared") {
        s.clear_timer-=_dt;
        if(s.clear_timer<=0 && !global.levelup_active && !global.chest_collected)dwp_level_complete();
    }
    s.step_us=max(s.step_us*.98,get_timer()-started);
}

// ---------------- Drawing ----------------
/// Ground layer (from master_world_ground): court floor, creeping roots on overgrown ground.
function dwp_ground_draw() {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp))return;
    var s=global.dwp;if(s.cols==0 || s.phase=="open")return;
    var v=combat_view_rect(-140),c0=max(0,floor(v.left/DWP_CELL)),c1=min(s.cols-1,floor(v.right/DWP_CELL)),r0=max(0,floor(v.top/DWP_CELL)),r1=min(s.rows-1,floor(v.bottom/DWP_CELL));
    for(var r=r0;r<=r1;r++)for(var c=c0;c<=c1;c++) {
        var k=r*s.cols+c,st=s.cell[k];
        if(st==2 || st==3)draw_sprite_part(spr_ruin_floor,0,(c mod 4)*DWP_CELL,(r mod 4)*DWP_CELL,DWP_CELL,DWP_CELL,c*DWP_CELL,r*DWP_CELL);
        else if(st==0 && s.grow[k]>=0) {
            // roots creep in over about a second: the ground shows where the mist already is
            // a quiet ground texture (dark, thin, not in every cell): warnings and figures must stay on top of it
            var g=clamp((s.t-s.grow[k])/1.2,0,1),h=vfx_hash(c*5+r*11,3)*.5+.5,sc=(.4+.4*g)*(.85+.3*h);
            if(vfx_hash(c*9+r*7,5)>-.45)draw_sprite_ext(spr_dwp_roots,0,c*DWP_CELL+64+round((h-.5)*44),r*DWP_CELL+64+round(vfx_hash(c,r)*22),(h>.5 ? sc : -sc),sc,0,make_color_rgb(150,136,126),.25+.4*g);
            // the ground under the mist darkens: the zone is readable at a glance against the clean safe valley
            draw_set_alpha(.3*g);draw_set_color(make_color_rgb(34,22,52));draw_rectangle(c*DWP_CELL,r*DWP_CELL,c*DWP_CELL+DWP_CELL-1,r*DWP_CELL+DWP_CELL-1,false);
            draw_set_alpha(1);draw_set_color(c_white);
        }
    }
}
/// Light of the seal (inside atmosphere_draw): faint while it sleeps, strong while it breaks.
function dwp_lights(_rect) {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp))return;
    var s=global.dwp;if(s.phase!="arena" && s.phase!="closing")return;
    var k=s.boss_timer>=0 ? .8 : (global.round_seconds>=DWP_T_BOSS ? .34+.1*sin(current_time/160) : .1);
    atmosphere_source(s.cx,s.cy,s.boss_timer>=0 ? 260 : 150,make_color_rgb(170,215,170),k,_rect);
}
/// World-space hint at the player: an arrow toward the gate while it is not in view (readability layer).
function dwp_world_hint_draw() {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp) || !instance_exists(ObjectPlayer))return;
    var s=global.dwp,p=ObjectPlayer;if(s.phase!="closing" && !(s.phase=="arena" && !dwp_in_court(p.x,p.y)))return;
    var v=combat_view_rect(30),tx=s.gate_x,ty=s.gate_y,reach=86;
    if(s.fixed && s.gate_open>=0) {
        // 3D levels: the opening counts, not its middle, and a gate south of the hero shows before its foot does (its
        // arch stands 4.7 m tall); the way leads round the boss place when the gate lies behind it
        var gr=w3_gate_rect(s.gate_open),tall=(is_struct(global.w3.kit) && variable_struct_exists(global.w3.kit.idx,"tor_rahmen")) ? 170 : 60;
        if(gr[2]>v.left && gr[0]<v.right && gr[3]>v.top && gr[1]<v.bottom+tall)return;
        var rt=dwp_route(p.x,p.y);tx=rt.x;ty=rt.y;
    } else if(point_in_rectangle(s.gate_x,s.gate_y,v.left,v.top,v.right,v.bottom))return;
    var a=point_direction(p.x,p.y,tx,ty);
    if(w3_on())reach+=76*max(0,dsin(a)); // the figure stands upright on tilted ground: an arrow to the north lies beyond its head
    var xx=round(p.x+lengthdir_x(reach,a)),yy=round(p.y-12+lengthdir_y(reach,a)),bx=round(xx-lengthdir_x(22,a)),by=round(yy-lengthdir_y(22,a));
    for(var o=0;o<2;o++) { // dark outline first, then the light arrow: readable on moss, paving and red leaves
        draw_set_alpha(o==0 ? .9 : .8+.2*sin(current_time/220));draw_set_color(o==0 ? make_color_rgb(14,26,18) : make_color_rgb(176,240,186));
        var g=o==0 ? 3 : 0;
        draw_line_width(bx,by,xx,yy,5+g*2-o);
        draw_triangle(xx+lengthdir_x(16+g,a),yy+lengthdir_y(16+g,a),xx+lengthdir_x(12+g,a+125),yy+lengthdir_y(12+g,a+125),xx+lengthdir_x(12+g,a-125),yy+lengthdir_y(12+g,a-125),false);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Mist over the overgrown ground (after the figures, before the light): drifting dark veils, denser the longer a
/// cell has been taken. Figures stay readable through it; the clean valley has none.
function dwp_mist_draw() {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp))return;
    var s=global.dwp;if(s.cols==0 || (s.phase!="closing" && s.phase!="arena"))return;
    if(w3_on())return; // 3D level: the banks of Codex stand in the mist instead (w3_pix_mist), the world itself turns violet
    var v=combat_view_rect(-140),c0=max(0,floor(v.left/DWP_CELL)),c1=min(s.cols-1,floor(v.right/DWP_CELL)),r0=max(0,floor(v.top/DWP_CELL)),r1=min(s.rows-1,floor(v.bottom/DWP_CELL)),t=current_time/1000;
    for(var r=r0;r<=r1;r++)for(var c=c0;c<=c1;c++) {
        var k=r*s.cols+c;if(s.cell[k]!=0 || s.grow[k]<0)continue;
        var g=clamp((s.t-s.grow[k])/1.2,0,1),h=vfx_hash(c*7+r*13,17)*.5+.5;
        for(var q=0;q<2;q++) {
            var px=c*DWP_CELL+64+round(sin(t*(.25+.1*q)+h*6+q*2.1)*38),py=r*DWP_CELL+58+round(cos(t*(.2+.08*q)+h*4+q)*20)-q*14,rw=74+q*18,rh=30+q*8;
            draw_set_alpha(g*(.2-.05*q));draw_set_color(q==0 ? make_color_rgb(58,40,84) : make_color_rgb(104,86,128));
            draw_ellipse(px-rw,py-rh,px+rw,py+rh,false);
        }
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// GUI: where to go and how long it stays open; a warning while the mist drains the player; the temple's countdown.
function dwp_hud_draw() {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp) || global.game_over)return;
    var s=global.dwp;if(s.phase=="done" || (s.phase=="open" && s.msg_time<=0))return;
    var gw=display_get_gui_width(),gh=display_get_gui_height(),text=s.msg_time>0 ? s.msg : "",col=make_color_rgb(214,236,190),pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    var outside=instance_exists(pl) && (s.phase=="closing" || s.phase=="arena") && !dwp_in_court(pl.x,pl.y);
    if(outside && s.exposure>.2) {
        // in the mist: red veil at the screen edge and a plain order
        var k=.25+.15*sin(current_time/140);
        draw_set_color(make_color_rgb(150,40,90));
        for(var e=0;e<4;e++){draw_set_alpha(k*(1-e/4));draw_rectangle(e*10,e*10,gw-e*10,e*10+9,false);draw_rectangle(e*10,gh-e*10-10,gw-e*10,gh-e*10-1,false);draw_rectangle(e*10,e*10,e*10+9,gh-e*10,false);draw_rectangle(gw-e*10-10,e*10,gw-e*10-1,gh-e*10,false);}
        draw_set_alpha(1);text=dwp_text("mist");col=make_color_rgb(255,150,170);
    } else if(text=="" && outside) {
        var left=max(0,ceil(DWP_CLOSE_SECONDS-s.t)),way=s.fixed && s.gate_open>=0,dist=round((way ? dwp_route(pl.x,pl.y).len : point_distance(pl.x,pl.y,s.gate_x,s.gate_y))/(w3_on() ? 48 : 32));
        var goal=way ? "zum "+dwp_gate_name(s.gate_open) : dwp_text("goal"),shut=way ? dwp_text("closed")+"  -  "+goal : dwp_text("closed"); // 3D levels name the gate of this run
        text=left>0 ? dwp_text("closing")+"0:"+(left<10 ? "0" : "")+string(left)+"  -  "+goal+" ("+string(dist)+" m)" : shut+" ("+string(dist)+" m)";
    }
    if(text=="" && s.phase=="arena" && global.round_seconds<DWP_T_BOSS){var left2=ceil(DWP_T_BOSS-global.round_seconds);text=dwp_text("wake")+string(left2 div 60)+":"+(left2 mod 60<10 ? "0" : "")+string(left2 mod 60);}
    if(text=="")return;
    draw_set_halign(fa_center);draw_set_valign(fa_top);
    draw_set_alpha(.6);draw_set_color(c_black);draw_rectangle(gw*.5-ui_text_w(text)*.5-14,82,gw*.5+ui_text_w(text)*.5+14,114,false);
    draw_set_alpha(1);draw_set_color(col);ui_text(gw*.5,89,text);
    draw_set_halign(fa_left);draw_set_color(c_white);
}
/// Title and summary of the end screen (round_menu_draw).
function dwp_complete_title() {return dwp_text("title");}
function dwp_complete_summary() {
    var sec=floor(global.round_seconds);
    return "Zeit "+string(sec div 60)+":"+(sec mod 60<10 ? "0" : "")+string(sec mod 60)+"   Gegner "+string(global.run_kills)+"   Bosse "+string(global.run_boss_kills);
}

// ---------------- Development and tests ----------------
/// Jump the run clock: "transition" = minute 25 (the forest starts to close at once), "boss" = minute 30 (the temple
/// boss can awaken as soon as the court is entered). Used by the test keys F11/F12 and by the world suite.
function dwp_debug_skip(_what) {
    if(_what=="transition")global.round_seconds=max(global.round_seconds,DWP_T_TRANSITION);
    if(_what=="boss")global.round_seconds=max(global.round_seconds,DWP_T_BOSS);
}
