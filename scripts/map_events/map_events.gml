/// Events and stages of the generated maps (K73, user 17.12.2026: "Ereignisse wie in Path of Exile ... Hoehlen oder
/// Arenen, wo nur der Boss kommt"; "wenn die Aufgaben erledigt sind, oeffnet sich ein Eingang zu einer neuen, schwereren
/// Karte"). scripts/w3_gen builds them into the map (w3_level().gen: events, portal); this script runs them.
/// - Arena: a ring with one door. Standing inside wakes its guardian (the three minibosses in turn, shorter life): the
///   door closes, no horde comes (population_encounter), the bosses of the schedule wait. Its fall opens the door and
///   leaves an orb with a choice of three elements and now and then an item. None wakes from minute 24 on, none while
///   another boss lives.
/// - Wave circle: standing inside calls three waves round it, the last with an elite; the last kill leaves an orb with a
///   choice of three elements.
/// - The way down: an arch that wakes when the two tasks of the stage are done (run_progress goals); standing in it
///   leads to the next stage: a new map, enemies stronger (w3g_stage_factor). Not while a boss lives or once the level
///   closes (minute 25: end boss and mist on the stage the hero is on).
/// All numbers are first values (mev_config), not measured.
function mev_config() {
    static c={arena_hp:.6,until:1440,wave_counts:[10,14,18],wave_gap:20,wave_ring:560,portal_radius:80,portal_seconds:1.2,find:900,
        minis:["mini_sentinel","mini_warden","mini_thornkeeper"]};
    return c;
}
/// Fresh run (reset_round): stage 1, the guardians of the arenas start with the first miniboss.
function mev_reset() {global.mev=undefined;global.mev_mini_i=0;global.w3g_stage=1;}
/// The events of the running generated map, built from its plan on first use (a new stage has a new plan).
function mev_state() {
    if(!w3g_on())return undefined;
    var G=w3_level().gen,tag=G.key+"_"+string(G.seed)+"_"+string(G.stage);
    if(variable_global_exists("mev") && is_struct(global.mev) && global.mev.tag==tag)return global.mev;
    var M={tag:tag,list:[],portal:undefined,portal_open:false,portal_t:0,pulse:0,msg:"",msg_t:0,arenas:0,waves:0};
    for(var i=0;i<array_length(G.events);i++) {
        var e=G.events[i];
        array_push(M.list,{kind:e.kind,x:e.x,y:e.y,r:e.r,door:variable_struct_exists(e,"door") ? e.door : 0,dx:variable_struct_exists(e,"dx") ? e.dx : e.x,dy:variable_struct_exists(e,"dy") ? e.dy : e.y,
            half:variable_struct_exists(e,"half") ? e.half : 0,state:"idle",boss:noone,closure:[],blocks:[],shut:false,wave:0,live:[],t:0,found:false});
    }
    if(is_array(G.portal))M.portal={x:G.portal[0],y:G.portal[1],found:false};
    global.mev=M;
    return M;
}
function mev_msg(_M,_text,_t=4) {_M.msg=_text;_M.msg_t=_t;}
/// Main step (run_progress_step: only while a run is under way).
function mev_step(_dt) {
    var M=mev_state();if(!is_struct(M) || !w3_on() || !instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,c=mev_config();
    M.msg_t=max(0,M.msg_t-_dt);
    for(var i=0;i<array_length(M.list);i++) {
        var e=M.list[i],d=point_distance(pl.x,pl.y,e.x,e.y);
        if(!e.found && d<c.find){e.found=true;feedback_toast_add(e.kind=="arena" ? "Eine Arena: tritt ein, um ihren Waechter zu wecken" : "Ein Wellenkreis: tritt ein, um die Wellen zu rufen",make_color_rgb(238,207,133));}
        if(e.kind=="arena")mev_arena_step(M,e,d);else mev_wave_step(M,e,d,_dt);
    }
    mev_portal_step(M,_dt);
}

// ---------------- Arenas ----------------
function mev_arena_step(_M,_e,_d) {
    var c=mev_config();
    if(_e.state=="idle") {
        if(global.round_seconds>=c.until){if(_d>_e.r+60){_e.state="sealed";mev_door_close(_e);}return;} // from minute 24 the arenas stay shut
        if(_d>_e.r-70)return;
        if(instance_exists(ObjectBossMonster) || dwp_state().phase!="open"){if(_M.msg_t<=0)mev_msg(_M,"Die Arena erwacht erst, wenn kein Boss mehr lebt.",3);return;}
        mev_arena_start(_M,_e);
    } else if(_e.state=="fight" && !instance_exists(_e.boss))mev_arena_done(_M,_e);
}
function mev_arena_start(_M,_e) {
    var c=mev_config(),pl=ObjectPlayer,ex=_e.x,ey=_e.y,er=_e.r+40;
    with(ObjectMonster)if(point_distance(x,y,ex,ey)<er)instance_destroy(); // the horde inside the ring leaves without drops
    var b=boss_spawn(c.minis[global.mev_mini_i mod array_length(c.minis)]);
    if(!instance_exists(b))return;
    global.mev_mini_i++;
    _e.state="fight";_e.boss=b;mev_door_close(_e);
    b.mev_arena=true;b.max_hp*=c.arena_hp;b.hp=b.max_hp; // a short fight of about a minute (user 17.12.2026: "kurz und knackig")
    var a=point_direction(pl.x,pl.y,ex,ey);b.x=ex+lengthdir_x(150,a);b.y=ey+lengthdir_y(120,a);
    if(w3_blocked(b.x,b.y,70)){b.x=ex;b.y=ey;}
    b.teleport_x=b.x;b.teleport_y=b.y;
    mev_msg(_M,"Arena: Besiege den Waechter!",4);fg_sfx("boss_phase");
    show_debug_message("MEV_ARENA "+json_stringify({id:b.boss_id,t:round(global.round_seconds),x:round(ex),y:round(ey)}));
}
function mev_arena_done(_M,_e) {
    _e.state="done";_e.boss=noone;mev_door_open(_e);_M.arenas++;
    equipment_arena_drop(_e.x+48,_e.y+30); // now and then an item (K71: one arena in five)
    mev_msg(_M,"Arena bezwungen: das Tor ist offen.",4);
}
/// The door of an arena: the closure of the kit in its opening and islands across it (the way field of the horde
/// learns them); opened again, the closure vanishes and the islands go.
function mev_door_close(_e) {
    if(_e.shut || !w3_on())return;
    var W=global.w3,K=W.kit,st=w3g_style(w3_level().key),a=_e.door,south=lengthdir_y(1,a)>.25,nm=south ? st.closure_s : st.closure,q0=is_struct(K) ? K.n : 0;
    _e.shut=true;
    if(nm=="tor_fluegel"){w3_kit_add("tor_fluegel_links",_e.dx+lengthdir_x(80,a+90),_e.dy+lengthdir_y(80,a+90),a+90);w3_kit_add("tor_fluegel_rechts",_e.dx+lengthdir_x(80,a-90),_e.dy+lengthdir_y(80,a-90),a+90);}
    else w3_kit_add(nm,_e.dx,_e.dy,a+90,1.12,0,0,1);
    _e.closure=[];if(is_struct(K))for(var q=q0;q<K.n;q++)array_push(_e.closure,q);
    _e.blocks=[];
    for(var k=-_e.half;k<=_e.half+.01;k+=_e.half/3) {
        w3_block_add(_e.x+lengthdir_x(_e.r,a+k),_e.y+lengthdir_y(_e.r,a+k),46);
        array_push(_e.blocks,W.blocks[array_length(W.blocks)-1]);
    }
}
function mev_door_open(_e) {
    if(!_e.shut || !w3_on())return;
    var W=global.w3,K=W.kit;_e.shut=false;
    if(is_struct(K))for(var i=0;i<array_length(_e.closure);i++){var q=_e.closure[i],m=array_create(16,0);m[15]=1;K.pm[q]=m;} // a matrix of scale zero: drawn as nothing
    for(var i=0;i<array_length(_e.blocks);i++){var j=array_get_index(W.blocks,_e.blocks[i]);if(j>=0)array_delete(W.blocks,j,1);}
    _e.closure=[];_e.blocks=[];W.vis_frame=-1;
    global.w3_bg=undefined; // the grid of w3_blocked is built again without them
    w3_nav_refresh(_e.x-_e.r-80,_e.y-_e.r-80,_e.x+_e.r+80,_e.y+_e.r+80);
}

// ---------------- Wave circles ----------------
function mev_wave_step(_M,_e,_d,_dt) {
    var c=mev_config();
    if(_e.state=="idle") {
        if(_d>_e.r-40 || global.round_seconds>=c.until)return;
        _e.state="run";_e.wave=0;_e.live=[];
        mev_msg(_M,"Wellenkreis: halte drei Wellen stand!",4);fg_sfx("boss_phase");
        mev_wave_spawn(_e);
    } else if(_e.state=="run") {
        for(var i=array_length(_e.live)-1;i>=0;i--)if(!instance_exists(_e.live[i]) || _e.live[i].hp<=0)array_delete(_e.live,i,1);
        _e.t+=_dt;
        if(_e.wave<array_length(c.wave_counts)){if(array_length(_e.live)<=2 || _e.t>=c.wave_gap)mev_wave_spawn(_e);}
        else if(array_length(_e.live)==0) {
            _e.state="done";_M.waves++;
            element_orb_drop(_e.x,_e.y-10,element_orb_roll(),true); // an orb with a choice of three elements (K71)
            mev_msg(_M,"Wellenkreis gehalten!",4);fg_sfx("level_up");light_pulse(_e.x,_e.y-20,260,make_color_rgb(210,230,255),.8,.5);
        }
    }
}
/// One wave round the circle (the last with an elite), from the level's own enemies.
function mev_wave_spawn(_e) {
    var c=mev_config(),n=c.wave_counts[_e.wave],last=_e.wave==array_length(c.wave_counts)-1,made=0;
    for(var i=0;i<n*2 && made<n;i++) {
        var a=i*360/n+irandom(24),r=c.wave_ring+irandom(90),px=_e.x+lengthdir_x(r,a),py=_e.y+lengthdir_y(r*.8,a);
        if(w3_blocked(px,py,22))continue;
        var m=population_spawn_enemy(px,py);if(!instance_exists(m))continue;
        if(last && made==0)elite_force(m,[]);
        array_push(_e.live,m);made++;
    }
    _e.wave++;_e.t=0;
}

// ---------------- The way down ----------------
function mev_tasks_done() {
    var p=run_progress(),n=array_length(p.goals);if(n==0)return false;
    for(var i=0;i<n;i++)if(!p.goals[i].done)return false;
    return true;
}
function mev_portal_step(_M,_dt) {
    var P=_M.portal;if(!is_struct(P))return;
    var c=mev_config(),pl=ObjectPlayer,d=point_distance(pl.x,pl.y,P.x,P.y);
    if(!P.found && d<c.find)P.found=true;
    if(!_M.portal_open && mev_tasks_done()) {
        _M.portal_open=true;P.found=true;
        array_push(global.w3.lights,[4,P.x,P.y-8,80]); // the arch glows (violet light of the kit's colours)
        feedback_toast_add("Der Weg zur naechsten Etage ist offen: folge dem violetten Pfeil",make_color_rgb(210,180,255));fg_sfx("spell_upgrade");
    }
    if(!_M.portal_open)return;
    // overlapping pulses: a steady violet glow in the arch that reads from afar (19.12.2026, it was too faint to find)
    _M.pulse-=_dt;if(_M.pulse<=0){_M.pulse=.35;light_pulse(P.x,P.y-30,250,make_color_rgb(190,140,255),.9,.8);}
    if(d>c.portal_radius){_M.portal_t=max(0,_M.portal_t-_dt*2);return;}
    if(instance_exists(ObjectBossMonster) || dwp_state().phase!="open"){if(_M.msg_t<=0)mev_msg(_M,"Der Weg nach unten ist versperrt, solange ein Boss lebt.",3);_M.portal_t=0;return;}
    _M.portal_t+=_dt;
    if(_M.portal_t>=c.portal_seconds)mev_stage_next();
}
/// To the next stage: a new map of the same world. The enemies and shots of the old one go without drops; chests,
/// items and element orbs that lie there come along to the new start. Places, tasks and events start afresh.
function mev_stage_next() {
    var pl=ObjectPlayer,carry=[];
    global.w3g_stage=w3g_stage()+1;
    instance_activate_object(ObjectElementParticle); // the far ones are switched off (particle_cull_step) and would stay behind
    with(ObjectMonster)instance_destroy();with(ObjectSkeletonRemains)instance_destroy();
    if(variable_global_exists("hostile_bullets"))global.hostile_bullets=[];
    with(ObjectChest)array_push(carry,id);with(ObjectMagnetOrb)array_push(carry,id);with(ObjectRunPickup)array_push(carry,id);
    with(ObjectElementParticle)if(elem_orb)array_push(carry,id);else instance_destroy();
    var drops=variable_global_exists("equipment_drops") ? global.equipment_drops : [];
    w3_room_start(); // the new map: w3g_world with the new stage, the hero at its start
    var L=w3_level(),sx=L.start[0],sy=L.start[1];
    for(var i=0;i<array_length(carry);i++){var o=carry[i];o.x=sx-120+(i mod 4)*80;o.y=sy-150-(i div 4)*60;}
    for(var i=0;i<array_length(drops);i++){var d=drops[i];d.x=sx+140+(i mod 3)*50;d.y=sy-120-(i div 3)*50;}
    dwp_reset();
    var p=run_progress();p.placed=false; // places, explored land and the tasks of the new stage (run_progress_place)
    global.mev=undefined;
    feedback_toast_add("Etage "+string(global.w3g_stage)+": die Gegner werden staerker",make_color_rgb(210,180,255));fg_sfx("boss_spawn");
    show_debug_message("MEV_STAGE "+json_stringify({stage:global.w3g_stage,t:round(global.round_seconds),x:round(pl.x),y:round(pl.y)}));
}
/// Encounter of an arena for the horde (population_encounter): none comes while its guardian fights.
function mev_population() {
    if(!variable_global_exists("mev") || !is_struct(global.mev))return undefined;
    var M=global.mev;
    for(var i=0;i<array_length(M.list);i++){var e=M.list[i];if(e.state=="fight")return {share:0,guard:e.boss,court:false,pause:6,clear:220};}
    return undefined;
}
/// Count of a kind of event done on this stage (tasks "arena", "wave").
function mev_done(_kind) {var M=mev_state();if(!is_struct(M))return 0;return _kind=="arena" ? M.arenas : M.waves;}
/// Has the map events of a kind (the tasks offer only what the map has)?
function mev_has(_kind) {var M=mev_state();if(!is_struct(M))return false;for(var i=0;i<array_length(M.list);i++)if(M.list[i].kind==_kind)return true;return false;}

// ---------------- Display ----------------
/// HUD (K75, concept B): the stage and its tasks in a line under the minimap (hud_corner().stage_y); the messages of the
/// events as a band below the stack of messages (feedback_toast_draw).
function mev_hud_draw() {
    if(global.game_over || !instance_exists(ObjectPlayer) || world_map_active())return; // the world map has its own legend
    var M=mev_state();if(!is_struct(M))return;
    var c=hud_corner(),p=run_progress(),n=array_length(p.goals),d=0;
    for(var i=0;i<n;i++)if(p.goals[i].done)d++;
    var t1="Etage "+string(w3g_stage()),t2=M.portal_open ? "Der Weg nach unten ist offen" : "Aufgaben "+string(d)+"/"+string(n);
    var c1=uk_hex($e9dcc0),c2=M.portal_open ? uk_hex($d2b4ff) : c1,w1=uk_text_w(t1,UKF_SERIFB,15,.12),w2=uk_text_w(t2,UKF_SERIFB,15,.12);
    var x0=min(c.fx+c.fw*.5-(w1+36+w2)*.5,HUD_W-16-(w1+36+w2)),yy=c.stage_y;
    uk_begin();
    uk_textm_sh(x0,yy,t1,UKF_SERIFB,15,c1,1,0,.12);
    uk_diamond(x0+w1+18,yy,5,uk_hex($f6dc9a),1,1,uk_hex($120e12),1,uk_hex($b98e47));
    uk_textm_sh(x0+w1+36,yy,t2,UKF_SERIFB,15,c2,1,0,.12);
    if(M.msg_t>0)hud_band(hud_stack_y()+(variable_global_exists("toasts") ? array_length(global.toasts) : 0)*46,M.msg,uk_hex($eecf85),clamp(M.msg_t/.3,0,1)); // below the stack of messages
    uk_end();
    mev_portal_hint_draw(M);
}
/// The way down while it is open (19.12.2026, players did not find the arch): out of view an arrow in its violet at the
/// edge of the screen (the arrows of the map markers) with the word ABSTIEG behind it; in view its name on the ground
/// before the arch and, while the hero stands in it, a ring at his feet that fills over the seconds to the next stage.
function mev_portal_hint_draw(_M) {
    var P=_M.portal;if(!is_struct(P) || !_M.portal_open || !instance_exists(ObjectPlayer))return;
    var col=uk_hex($b48cff),S=map_marker_screen(),pl=ObjectPlayer,H=map_marker_gui(pl.x,pl.y),q=map_marker_gui(P.x,P.y);
    if(!(q[2] && q[0]>=S.l && q[0]<=S.r && q[1]>=S.t && q[1]<=S.b)) {
        var px=clamp(H[0],S.l+1,S.r-1),py=clamp(H[1],S.t+1,S.b-1),a=q[2] ? point_direction(px,py,q[0],q[1]) : point_direction(pl.x,pl.y,P.x,P.y);
        var dx=lengthdir_x(1,a),dy=lengthdir_y(1,a),t=map_marker_edge(px,py,dx,dy,S);
        map_marker_arrow(px+dx*t,py+dy*t,a,col);
        uk_begin(true);uk_textm_sh(px+dx*(t-62),py+dy*(t-62),"ABSTIEG",UKF_SERIFB,11,col,1,1,.14);uk_end();
        draw_set_alpha(1);draw_set_colour(c_white);
        return;
    }
    var f=clamp(_M.portal_t/mev_config().portal_seconds,0,1);
    uk_begin(true);
    var w=max(uk_text_w("WEG NACH UNTEN",UKF_SERIFB,13,.14),uk_text_w("hineintreten",UKF_BODY,11))+28; // a dark plate: the arch lights the ground violet
    uk_panel(q[0]-w*.5,q[1]+12,w,42,8,uk_hex($100c16),.82,1,col,.55);
    uk_textm_sh(q[0],q[1]+25,"WEG NACH UNTEN",UKF_SERIFB,13,col,1,1,.14);
    uk_textm_sh(q[0],q[1]+42,"hineintreten",UKF_BODY,11,uk_hex($e9dcc0),1,1);
    if(f>0){uk_ring(H[0],H[1],24,3,c_black,.45);uk_ring(H[0],H[1],24,3,col,1,0,f);}
    uk_end();
}
/// Found events and the way down as icons of the world map and the minimap (world_map_icon kinds).
function mev_map_icons(_ox,_oy,_k,_s) {
    var M=mev_state();if(!is_struct(M))return;
    for(var i=0;i<array_length(M.list);i++){var e=M.list[i];if(e.found)world_map_icon(e.kind=="arena" ? (e.state=="done" || e.state=="sealed" ? "arena_done" : "arena") : (e.state=="done" ? "wave_done" : "wave"),_ox+e.x*_k,_oy+e.y*_k,_s);}
    var P=M.portal;if(is_struct(P) && P.found)world_map_icon(M.portal_open ? "portal_open" : "portal",_ox+P.x*_k,_oy+P.y*_k,_s);
}
