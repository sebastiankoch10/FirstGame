/// World progression of the 3D levels (docs/Systeme/Level & Welten.md, Kampf & Begegnungen 9 and 10). The boss place of
/// the floor plan stands from the start (dwp_prepare_fixed); from minute 25 a mist comes from the edge of the level
/// toward it, one layer (128 px) at a time, and reaches it after DWP_CLOSE_SECONDS; inside it health drains in steady
/// ticks. Only one gate of the boss place stays open, a different one from run to run, the others close while they are
/// out of view (nothing visible is ever rewritten). The third miniboss waits in the boss place and appears when the
/// player enters; the final boss awakens there from minute 30 on; after it the level ends. The 2D forest with its
/// thickets, valley and built temple court is gone (user 09.12.2026; git history up to then).
/// One struct global.dwp; work happens in a 0.1 s tick. Prefix dwp_.

#macro DWP_CELL 128
#macro DWP_T_TRANSITION 1500
// Enemy pressure near the temple as shares of the level's normal population (population_profile). New values of
// 29.11.2026, checked by the world suite (the court never fills up, the way to the guardian stays open), not balanced.
#macro DWP_POP_CLOSING .5     // while the forest closes
#macro DWP_POP_COURT .4       // in the court without a boss
#macro DWP_POP_FIGHT .25      // in the court while the guardian or the final boss lives
#macro DWP_WAVE_PAUSE 6       // seconds between two waves at least
#macro DWP_WAVE_CLEAR 220     // no enemy appears this close to the line between the player and the boss
#macro DWP_T_BOSS 1800
#macro DWP_CLOSE_SECONDS 55      // the mist reaches the temple court after this time (one layer of cells per step)
#macro DWP_VIEW_MARGIN 128
#macro DWP_ROUTE_MARGIN 150     // 3D levels: the way round the boss place runs this far outside its walls (dwp_route)
// Mist outside the safe zone: grace before it hurts, tick length, share of the maximum health per tick (new, untested)
#macro DWP_MIST_GRACE 1.2
#macro DWP_MIST_TICK 0.5
#macro DWP_MIST_DAMAGE_PCT 0.03

/// Fresh state (reset_round).
function dwp_reset() {
    global.level_complete=false;
    global.dwp={phase:"open",t:0,seed:0,rng:1,tick:0,
        ax0:0,ay0:0,ax1:0,ay1:0,ix0:0,iy0:0,ix1:0,iy1:0,cx:0,cy:0,gate_x:0,gate_y:0,out_x:0,out_y:0,gate_side:0,
        p0x:0,p0y:0,path_len:1,exposure:0,mist_timer:0,mist_hits:0,
        boss:noone,boss_timer:-1,mini:noone,mini_timer:-1,clear_timer:-1,msg:"",msg_time:0,
        placed:0,step_us:0,built:false,gates:[],zone_r:100000,zone_max:100000,zone_min:0,zone_layers:1,fixed:false,gate_open:-1};
}
function dwp_state() {if(!variable_global_exists("dwp") || !is_struct(global.dwp))dwp_reset();return global.dwp;}
/// Rooms with a course: the 3D levels.
function dwp_room() {return w3_on();}
/// Words of the course per level: the mist drives into the boss place (forest: the clearing before the outer gate of
/// the temple; temple: the hall of the descent; sunken temple: the dry hall; Nebelgrat: the upper court). They end
/// where the way in of this run is named (begin; dwp_gate_name, whose last word is gate: a gate in the temples and the
/// castle, a path in the forest).
function dwp_text(_key) {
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
    var key=w3_on() ? w3_level().key : "",t=key=="tempel" ? temple : (key=="wald" ? wald : (key=="nebelgrat" ? burg : shrine));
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
/// The last two schedule slots belong to the progression (boss_schedule_step skips them): the miniboss of minute 25
/// waits in the boss place (user decision 29.11.), the final boss awakens there from minute 30 on.
function dwp_owns_slot(_i) {
    if(_i<BOSS_SLOT_FINAL-1 || _i>BOSS_SLOT_FINAL || !dwp_room())return false;
    var d=level_def(0);return variable_struct_exists(d,"progression") && d.progression=="dwp" && !(variable_global_exists("dwp_disabled") && global.dwp_disabled);
}
/// While the level closes and in the boss place the timed schedule pauses.
function dwp_schedule_locked() {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp))return false;
    return global.dwp.phase!="open" && global.dwp.phase!="done" && dwp_room();
}
function dwp_rand(_limit) {var s=dwp_state();s.rng=(s.rng*16807) mod 2147483647;return floor(s.rng/2147483647*_limit);}
function dwp_message(_text,_seconds=5) {var s=dwp_state();s.msg=_text;s.msg_time=_seconds;}


function dwp_in_court(_x,_y) {var s=global.dwp;return _x>s.ix0 && _x<s.ix1 && _y>s.iy0 && _y<s.iy1;}
/// Overgrown = taken by the mist: further from the boss place than the edge of the zone (never inside the place).
/// The zone is a circle around the place that shrinks from the far edge of the level one layer at a time (dwp_step).
function dwp_overgrown(_x,_y) {
    var s=global.dwp;if(s.phase=="open" || s.phase=="done")return false;
    if(_x>s.ax0 && _x<s.ax1 && _y>s.ay0 && _y<s.ay1)return false;
    return point_distance(_x,_y,s.cx,s.cy)>s.zone_r;
}

/// The gate the way leads to before minute 25: the one whose outside point is nearest to _px/_py.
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


// ---------------- Phases ----------------
/// The boss place is the one of the floor plan (w3_level) with its gates; until minute 25 every gate is open.
function dwp_prepare_fixed() {
    var s=global.dwp,L=w3_level(),a=L.arena,pl=ObjectPlayer;
    s.fixed=true;
    s.ix0=a[0];s.iy0=a[1];s.ix1=a[2];s.iy1=a[3];s.ax0=a[0]-32;s.ay0=a[1]-32;s.ax1=a[2]+32;s.ay1=a[3]+32; // inside the walls, and with them
    s.cx=(a[0]+a[2])*.5;s.cy=(a[1]+a[3])*.5;s.gates=[];
    for(var i=0;i<array_length(L.gates);i++) {
        // gates: 0 west, 1 east, 2 north, 3 south; ox/oy the point outside where the way arrives
        var g=L.gates[i],side=g[3]=="W" ? 0 : (g[3]=="O" ? 1 : (g[3]=="N" ? 2 : 3)),dx=side==0 ? -1 : (side==1 ? 1 : 0),dy=side==2 ? -1 : (side==3 ? 1 : 0);
        array_push(s.gates,{side:side,x:g[0],y:g[1],ox:g[0]+dx*200,oy:g[1]+dy*200,shut:false});
    }
    dwp_gate_use(pl.x,pl.y);
    s.built=true;
    show_debug_message("DWP_HALL "+json_stringify({seed:s.seed,t:round(global.round_seconds),court:[s.ax0,s.ay0,s.ax1,s.ay1]}));
    return true;
}
function dwp_prepare() {
    var s=dwp_state();
    if(s.built)return true;
    s.seed=variable_global_exists("dwp_seed_override") ? global.dwp_seed_override : ((variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active) ? global.boss_test.seed : global.boss_rng);
    s.rng=max(1,s.seed mod 2147483646);
    return dwp_prepare_fixed();
}
function dwp_begin() {
    var s=dwp_state(),pl=ObjectPlayer;
    if(!s.built && !dwp_prepare()){s.phase="done";return false;}
    // the gate of this run, drawn from its seed alone (tests name the seed after the boss place was prepared). The
    // game itself adds the clock: the test mode starts every run from the seed of its menu, and the gate shall change
    // there too. Test copies and the simulations keep the pure seed.
    if(variable_global_exists("dwp_seed_override"))s.seed=global.dwp_seed_override;
    else if(game_project_name=="FirstGame")s.seed=(s.seed+get_timer()+floor(date_current_datetime()*86400)) mod 2147483646;
    s.rng=max(1,s.seed mod 2147483646);
    s.gate_open=dwp_gate_draw();dwp_gate_set(s.gate_open);
    s.p0x=pl.x;s.p0y=pl.y;
    s.path_len=max(1,point_distance(s.p0x,s.p0y,s.out_x,s.out_y));
    // the zone of the mist: from beyond the farthest corner of the level down to the boss place with a margin of one
    // layer; the gate of this run may lie behind the place, so the way round its corners stays clear of the mist too
    s.zone_min=max(point_distance(s.ix0,s.iy0,s.ix1,s.iy1)*.5+DWP_CELL,point_distance(s.cx,s.cy,s.ax0-DWP_ROUTE_MARGIN,s.ay0-DWP_ROUTE_MARGIN)+96);
    s.zone_max=max(s.zone_min+DWP_CELL,max(point_distance(s.cx,s.cy,0,0),point_distance(s.cx,s.cy,w3_size(),0),point_distance(s.cx,s.cy,0,w3_size()),point_distance(s.cx,s.cy,w3_size(),w3_size()))+DWP_CELL);
    s.zone_r=s.zone_max;s.zone_layers=max(1,ceil((s.zone_max-s.zone_min)/DWP_CELL));
    s.phase="closing";s.t=0;
    fg_sfx("boss_phase");dwp_message(dwp_text("begin")+dwp_gate_name(s.gate_open)+".",7);
    show_debug_message("DWP_BEGIN "+json_stringify({seed:s.seed,px:round(pl.x),py:round(pl.y),court:[s.ax0,s.ay0,s.ax1,s.ay1],gate_side:s.gate_side,gate:s.gate_open,path:round(s.path_len),t:round(global.round_seconds)}));
    return true;
}
/// Enemy pressure near the boss place (user order 29.11.2026; before, the horde refilled to its full size inside the
/// closed court and blocked the way to the guardian). Read by population_step: no steady refill any more, capped waves, and
/// while a boss lives no enemy appears on the line between it and the player. undefined = normal population.
function dwp_population() {
    if(!variable_global_exists("dwp") || !is_struct(global.dwp) || !dwp_room())return undefined;
    var s=global.dwp;
    if(s.phase=="open" || s.phase=="done")return undefined;
    var boss=instance_exists(ObjectBossMonster) ? instance_find(ObjectBossMonster,0) : noone;
    var share=s.phase=="cleared" ? 0 : (s.phase=="closing" ? DWP_POP_CLOSING : (instance_exists(boss) ? DWP_POP_FIGHT : DWP_POP_COURT));
    return {share:share,guard:boss,court:s.phase!="closing",pause:DWP_WAVE_PAUSE,clear:DWP_WAVE_CLEAR};
}
/// The mist outside the zone: after a short grace it drains health in steady small ticks for as long as the player
/// stays in it. Nothing to dodge and nothing to read: just move on.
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
/// The miniboss of the schedule slot before the final one, placed across the middle from the player.
function dwp_spawn_mini() {
    var s=global.dwp,pl=ObjectPlayer,slot=BOSS_SLOT_FINAL-1;
    if(instance_exists(ObjectBossMonster))return false;
    var b=boss_spawn(boss_slot_mini_id(slot));
    global.boss_spawned[slot]=true;global.boss_index=max(global.boss_index,slot+1); // also when the spawn fails: the final boss must not wait for ever
    if(!instance_exists(b))return false;
    var a=point_direction(pl.x,pl.y,s.cx,s.cy);
    b.x=clamp(s.cx+lengthdir_x(220,a),s.ix0+160,s.ix1-160);b.y=clamp(s.cy+lengthdir_y(150,a)+40,s.iy0+200,s.iy1-60);
    if(w3_blocked(b.x,b.y,70)){var q=w3_level().miniboss;b.x=q[0];b.y=q[1];} // never inside a pillar of the hall
    b.teleport_x=b.x;b.teleport_y=b.y;s.mini=b;
    dwp_message(dwp_text("guard"),4);
    show_debug_message("DWP_MINI "+json_stringify({id:b.boss_id,t:round(global.round_seconds),x:round(b.x),y:round(b.y)}));
    return true;
}
function dwp_spawn_boss() {
    var s=global.dwp,pl=ObjectPlayer,pick=boss_v2_pick(BOSS_SLOT_FINAL);
    if(pick=="" || instance_exists(ObjectBossMonster))return false;
    global.boss_music_final=true;var b=boss_spawn(pick);global.boss_music_final=false;if(!instance_exists(b))return false; // the end boss theme from the first frame (K74)
    // opposite the player across the middle, inside the boss place
    var a=point_direction(pl.x,pl.y,s.cx,s.cy),ox=b.x,oy=b.y;
    b.x=clamp(s.cx+lengthdir_x(260,a),s.ix0+220,s.ix1-220);b.y=clamp(s.cy+lengthdir_y(170,a)+60,s.iy0+300,s.iy1-60);
    if(w3_blocked(b.x,b.y,90)){var q=w3_level().boss;b.x=q[0];b.y=q[1];} // never inside a pillar of the hall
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
/// Main step (from boss_world_step, so pause, game over and the combat time step are shared).
function dwp_step(_dt) {
    var s=dwp_state();
    if(s.phase=="done" || !instance_exists(ObjectPlayer) || !dwp_level_enabled())return;
    var pl=ObjectPlayer,started=get_timer();
    if(s.phase=="open") {
        s.msg_time=max(0,s.msg_time-_dt);
        if(!s.built && !instance_exists(ObjectBossMonster))dwp_prepare(); // the boss place stands from the start
        // minute 25: the level closes at once (a boss fight that is still running is finished first)
        if(global.round_seconds>=DWP_T_TRANSITION && !instance_exists(ObjectBossMonster))dwp_begin();
        return;
    }
    s.t+=_dt*(variable_global_exists("dwp_time_scale") ? global.dwp_time_scale : 1); // tests and recordings may run the closing in fast motion
    s.msg_time=max(0,s.msg_time-_dt);
    // one layer of mist per step, from the edge toward the boss place, the last one at DWP_CLOSE_SECONDS
    if(s.phase=="closing" || s.phase=="arena")s.zone_r=max(s.zone_min,s.zone_max-min(s.zone_layers,floor(s.t/(DWP_CLOSE_SECONDS/s.zone_layers)))*DWP_CELL);
    s.tick-=_dt;
    if(s.tick<=0) {
        s.tick=.1;
        if(s.gate_open>=0 && s.phase!="cleared")dwp_gates_step();
        if(s.phase=="closing" || s.phase=="arena") {
            if(!dwp_in_court(pl.x,pl.y))dwp_mist_step(.1);else{s.exposure=0;s.mist_timer=0;}
        }
    }
    if(s.phase=="closing" && dwp_in_court(pl.x,pl.y)){s.phase="arena";show_debug_message("DWP_ARENA "+string(round(global.round_seconds)));}
    if(s.phase=="arena") {
        // the third miniboss waits in the boss place: it appears shortly after the player has entered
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
        // the fight stays in the boss place: plain position clamp like the room clamp, the boss logic is untouched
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
    if(s.gate_open>=0) {
        // the opening counts, not its middle, and a gate south of the hero shows before its foot does (its arch stands
        // 4.7 m tall); the way leads round the boss place when the gate lies behind it
        var gr=w3_gate_rect(s.gate_open),tall=(is_struct(global.w3.kit) && variable_struct_exists(global.w3.kit.idx,"tor_rahmen")) ? 170 : 60;
        if(gr[2]>v.left && gr[0]<v.right && gr[3]>v.top && gr[1]<v.bottom+tall)return;
        var rt=dwp_route(p.x,p.y);tx=rt.x;ty=rt.y;
    } else if(point_in_rectangle(s.gate_x,s.gate_y,v.left,v.top,v.right,v.bottom))return;
    var a=point_direction(p.x,p.y,tx,ty);
    reach+=76*max(0,dsin(a)); // the figure stands upright on tilted ground: an arrow to the north lies beyond its head
    var xx=round(p.x+lengthdir_x(reach,a)),yy=round(p.y-12+lengthdir_y(reach,a)),bx=round(xx-lengthdir_x(22,a)),by=round(yy-lengthdir_y(22,a));
    for(var o=0;o<2;o++) { // dark outline first, then the light arrow: readable on moss, paving and red leaves
        draw_set_alpha(o==0 ? .9 : .8+.2*sin(current_time/220));draw_set_color(o==0 ? make_color_rgb(14,26,18) : make_color_rgb(176,240,186));
        var g=o==0 ? 3 : 0;
        draw_line_width(bx,by,xx,yy,5+g*2-o);
        draw_triangle(xx+lengthdir_x(16+g,a),yy+lengthdir_y(16+g,a),xx+lengthdir_x(12+g,a+125),yy+lengthdir_y(12+g,a+125),xx+lengthdir_x(12+g,a-125),yy+lengthdir_y(12+g,a-125),false);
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
        var left=max(0,ceil(DWP_CLOSE_SECONDS-s.t)),way=s.gate_open>=0,dist=round((way ? dwp_route(pl.x,pl.y).len : point_distance(pl.x,pl.y,s.gate_x,s.gate_y))/48);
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
/// Jump the run clock: "transition" = minute 25 (the level starts to close at once), "boss" = minute 30 (the final
/// boss can awaken as soon as the boss place is entered). Used by the test keys F11/F12 and by the world suite.
function dwp_debug_skip(_what) {
    if(_what=="transition")global.round_seconds=max(global.round_seconds,DWP_T_TRANSITION);
    if(_what=="boss")global.round_seconds=max(global.round_seconds,DWP_T_BOSS);
}
