/// Native checks of the world progression of the 3D levels (scripts/world_progression): open phase, start of the
/// transition, every way of moving (run, standing still, zigzag, crowd), the mist outside the safe zone, the way of the run
/// into the boss place, the final boss, end of the level, the kits of forest, temple, sunken temple and castle, the hydra.
/// The cases of the 2D forest went with it (09.12.2026); the cost of a step is a measurement since then (step_us_max).
/// Injected only into the isolated copy built by tests/tools/run_native_harness.py world (prefix wp, tag WORLD).
/// The closing runs in fast motion in most cases (global.dwp_time_scale); the mist ticks and the player's speed stay real.

#macro WP_PLACE_SEED 20261206   // places of the run in the shrine case (run_progress)
// Scripted input: global.wp_move is a screen direction in degrees (-1 = stand).
function gp_key_down(_key) {
    if(!variable_global_exists("wp_move") || global.wp_move<0)return false;
    var dx=lengthdir_x(1,global.wp_move),dy=lengthdir_y(1,global.wp_move);
    if(_key==ord("D"))return dx>.38;
    if(_key==ord("A"))return dx<-.38;
    if(_key==ord("S"))return dy>.38;
    if(_key==ord("W"))return dy<-.38;
    return false;
}
function gp_key_pressed(_key) {return false;}
function gp_mouse_down(_button) {return false;}
function gp_mouse_pressed(_button) {return false;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x+200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return -100;}
function gp_gui_y(_device) {return -100;}
function wp_show_error(_msg,_abort=false) {show_debug_message("WORLD_EXCEPTION show_error "+string(_msg));throw string(_msg);}
/// Pictures of the generated maps (K73): the world under the GUI as the run shows it (3D world plus pixel layer).
function wp_gui_capture_begin() {
    if(!variable_global_exists("wp_shot") || global.wp_shot=="")return;
    var gw=display_get_gui_width(),gh=display_get_gui_height();
    global.wp_surface=surface_create(gw,gh);surface_set_target(global.wp_surface);draw_clear_alpha(c_black,1);
    if(!world_map_active()) {
        if(w3_on() && surface_exists(global.w3.out))draw_surface_stretched(global.w3.out,0,0,gw,gh);
        gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);draw_surface_stretched(application_surface,0,0,gw,gh);gpu_set_blendmode(bm_normal);
        hud_draw();
    } else world_map_draw(); // the map is drawn by the overlay; here into the picture
}
function wp_gui_capture_end() {
    if(!variable_global_exists("wp_shot") || global.wp_shot=="" || !surface_exists(global.wp_surface))return;
    surface_reset_target();surface_save(global.wp_surface,"wpcapture-"+global.wp_shot+".png");
    draw_surface(global.wp_surface,0,0);surface_free(global.wp_surface);global.wp_shot="";
}
function wp_world_capture() {}

function wp_check(_ok,_msg) {
    global.wp_checks++;
    var tag=global.wp_names[global.wp_case];
    if(!_ok){global.wp_failed=true;array_push(global.wp_failures,tag+" "+_msg);show_debug_message("WORLD FAIL "+tag+" "+_msg);}
    else show_debug_message("WORLD PASS "+tag+" "+_msg);
}
function wp_init() {
    if(variable_global_exists("wp_ready"))return;
    global.wp_ready=true;global.wp_checks=0;global.wp_failed=false;global.wp_failures=[];global.wp_metrics={};
    global.wp_names=["run","still","zigzag","crowd","forest","temple","castle","shrine","shrineway","hydra","gen_wald","gen_tempel","gen_schrein","gen_nebelgrat"];global.wp_case=0;global.wp_stage=0;global.wp_frame=0;
    global.wp_move=-1;global.wp_done=false;
}
function wp_menu_tick() {
    wp_init();
    if(global.wp_done){show_debug_message("WORLD_RESULT "+json_stringify({passed:!global.wp_failed,checks:global.wp_checks,failures:global.wp_failures,metrics:global.wp_metrics}));game_end();return;}
    if(global.wp_stage!=0)return;
    if(global.wp_names[global.wp_case]=="run") { // test mode "Run ab Minute X": a normal forest run that starts at minute 24
        var started=run_test_start({level:0,run_minute:24,class_name:"Sword",seed:1337,build:1,run_talents:0,run_gear:0});
        wp_check(started,"the run from minute 24 starts");global.wp_stage=1;global.wp_frame=0;return;
    }
    menu_mode="main";run_resume_delete();menu_activate(0);menu_activate(0); // a new run, not the one the last case left (K74)
    var nm=global.wp_names[global.wp_case],gen=string_pos("gen_",nm)==1;
    // K73: the generated maps; a fixed seed per world, the places of the run on
    if(gen){global.w3g_force=true;global.run_progress_force=true;global.w3g_seed_override=7001+global.wp_case;}
    var lv=gen ? (nm=="gen_tempel" ? 1 : (nm=="gen_schrein" ? 2 : (nm=="gen_nebelgrat" ? 3 : 0))) : ((string_pos("shrine",nm)==1 || nm=="hydra") ? 2 : (nm=="temple" ? 1 : (nm=="castle" ? 3 : 0)));
    global.wp_stage=1;global.wp_frame=0;menu_activate(lv); // "temple": level 2; "shrine..." and "hydra": level 3, the sunken temple; "castle": level 4 (all 3D)
}
/// Per-case trackers (reset when a case starts).
function wp_track_reset() {
    global.wp_t={hp_prev:-1,hits:0,big_hits:0,blind_hits:0,first_hit:-1,exposed_at:-1,arrive:-1,step_max:0,dmg:0};
}
function wp_begin_transition(_scale,_seed=4242) {
    for(var i=0;i<BOSS_SLOT_FINAL;i++)global.boss_spawned[i]=true; // no overdue timed bosses after the clock jump (the miniboss of minute 25 counts as fallen)
    global.dwp_seed_override=_seed;global.dwp_time_scale=_scale;dwp_debug_skip("transition");
}
/// Watches that must hold in every frame of the transition, however the player moves.
function wp_track(_f) {
    var t=global.wp_t,s=global.dwp,pl=ObjectPlayer,v=combat_view_rect();
    t.step_max=max(t.step_max,s.step_us);
    if(s.phase=="open")return;
    // damage comes only from the mist, after its grace, in small ticks (there are no enemies in these cases)
    if(t.exposed_at<0 && dwp_overgrown(pl.x,pl.y-6))t.exposed_at=_f;
    if(t.hp_prev>=0 && pl.hp<t.hp_prev-.01 && !instance_exists(ObjectBossMonster) && (s.phase=="closing" || s.phase=="arena")) {
        var amount=t.hp_prev-pl.hp,found=s.exposure>=DWP_MIST_GRACE-.11;
        t.hits++;t.dmg+=amount;if(!found)t.blind_hits++;
        if(amount>pl.max_hp*DWP_MIST_DAMAGE_PCT+.5)t.big_hits++;
        if(t.first_hit<0)t.first_hit=_f;
    }
    if(pl.hp<pl.max_hp*.45)pl.hp=pl.max_hp; // the bot must survive to finish the case; damage is still counted
    t.hp_prev=pl.hp;
}
/// Centre [x,y] of the free cell of the way field nearest to a point inside a rectangle [x0,y0,x1,y1]
/// (a room: its centre may hold a table), undefined if the rectangle has no free cell.
function wp_w3_free_in(_q) {
    var N=global.w3.nav,C=W3_NAV_CELL,cx=(_q[0]+_q[2])*.5,cy=(_q[1]+_q[3])*.5,best=undefined,bd=infinity;
    for(var r=max(0,floor(_q[1]/C));r<=min(N.rows-1,floor(_q[3]/C));r++)for(var c=max(0,floor(_q[0]/C));c<=min(N.cols-1,floor(_q[2]/C));c++) {
        if(N.block[r*N.cols+c])continue;
        var mx=(c+.5)*C,my=(r+.5)*C,d=point_distance(mx,my,cx,cy);if(d<bd){bd=d;best=[mx,my];}
    }
    return best;
}
/// Flood over the free cells of the way field of a 3D level from one point to another. _shut: a gate that counts as
/// closed as well (-1: none).
function wp_w3_reach(_x0,_y0,_x1,_y1,_shut) {
    var N=global.w3.nav,C=W3_NAV_CELL,cols=N.cols,rows=N.rows,a=floor(_y0/C)*cols+floor(_x0/C),b=floor(_y1/C)*cols+floor(_x1/C),seen=array_create(cols*rows,false),q=[a],qi=0,box=_shut>=0 ? w3_gate_rect(_shut,24) : undefined;
    seen[a]=true;
    while(qi<array_length(q)) {
        var k=q[qi];qi++;if(k==b)return true;
        var c=k mod cols,r=k div cols;
        for(var d=0;d<4;d++) {
            var cc=c+(d==0 ? 1 : (d==1 ? -1 : 0)),rr=r+(d==2 ? 1 : (d==3 ? -1 : 0));
            if(cc<0 || rr<0 || cc>=cols || rr>=rows)continue;
            var n=rr*cols+cc;if(seen[n] || N.block[n])continue;
            if(!is_undefined(box)){var mx=(cc+.5)*C,my=(rr+.5)*C;if(mx>box[0] && mx<box[2] && my>box[1] && my<box[3])continue;}
            seen[n]=true;array_push(q,n);
        }
    }
    return false;
}
/// 3D levels: a seed whose gate lies on the given side (0 west, 1 east, 2 north, 3 south), so that a case can ask for
/// a way in behind the boss place.
function wp_w3_seed(_side) {
    var s=global.dwp,keep=s.rng,found=-1;
    for(var sd=1;sd<=400 && found<0;sd++){s.rng=sd;if(s.gates[dwp_gate_draw()].side==_side)found=sd;}
    s.rng=keep;return found;
}
/// 3D levels: direction of a walker that follows the free cells of the way field through the gate of this run to the
/// middle of the boss place (the field of steps is built again whenever a gate has closed).
/// The keys of the harness know eight directions, and the cells of the way field are coarser than a small piece of a
/// place of the run (a pillar of a ruin beside the middle of its cell leaves the cell free): on a straight leg such a
/// piece can stop the hero. A walker that stands still for six frames steps to the side for a moment, alternately to
/// the left and to the right, and then goes on.
function wp_w3_dir() {
    if(!variable_global_exists("wp_walk"))global.wp_walk={lx:-1,ly:-1,still:0,turn:1,side_t:0,side_dir:0,sidesteps:0};
    var wk=global.wp_walk,hero=ObjectPlayer;
    if(wk.side_t>0){wk.side_t--;wk.lx=hero.x;wk.ly=hero.y;return wk.side_dir;}
    if(point_distance(hero.x,hero.y,wk.lx,wk.ly)<.5)wk.still++;else{wk.still=0;wk.lx=hero.x;wk.ly=hero.y;}
    var out=wp_w3_field_dir();
    if(wk.still>=6){wk.still=0;wk.turn=-wk.turn;wk.side_t=16;wk.side_dir=(out+90*wk.turn+360) mod 360;wk.sidesteps++;return wk.side_dir;}
    return out;
}
function wp_w3_field_dir() {
    var N=global.w3.nav,C=W3_NAV_CELL,cols=N.cols,rows=N.rows,s=global.dwp,pl=ObjectPlayer,ns=array_length(global.w3.gates_shut),key=w3_level().key;
    if(!variable_global_exists("wp_field") || global.wp_field.ns!=ns || global.wp_field.key!=key || global.wp_field.go!=s.gate_open) {
        var dist=array_create(cols*rows,-1),b=floor(s.cy/C)*cols+floor(s.cx/C),q=[b],qi=0;dist[b]=0;
        while(qi<array_length(q)) {
            var k=q[qi];qi++;var c=k mod cols,r=k div cols;
            for(var d=0;d<4;d++) {
                var cc=c+(d==0 ? 1 : (d==1 ? -1 : 0)),rr=r+(d==2 ? 1 : (d==3 ? -1 : 0));
                if(cc<0 || rr<0 || cc>=cols || rr>=rows)continue;
                var n=rr*cols+cc;if(dist[n]>=0 || N.block[n])continue;
                var mx=(cc+.5)*C,my=(rr+.5)*C,other_gate=false;
                for(var gi=0;gi<array_length(s.gates) && !other_gate;gi++)if(gi!=s.gate_open){var gr=w3_gate_rect(gi,24);if(mx>gr[0] && mx<gr[2] && my>gr[1] && my<gr[3])other_gate=true;}
                if(other_gate)continue; // only through the gate of this run, also while another one in view is still open
                dist[n]=dist[k]+1;array_push(q,n);
            }
        }
        global.wp_field={dist:dist,ns:ns,key:key,go:s.gate_open};
    }
    var D=global.wp_field.dist,pc=clamp(floor(pl.x/C),0,cols-1),pr=clamp(floor((pl.y-6)/C),0,rows-1),best=-1,bd=D[pr*cols+pc];
    if(bd<0)bd=1000000;
    for(var d=0;d<4;d++) {
        var cc=pc+(d==0 ? 1 : (d==1 ? -1 : 0)),rr=pr+(d==2 ? 1 : (d==3 ? -1 : 0));
        if(cc<0 || rr<0 || cc>=cols || rr>=rows)continue;
        var n=rr*cols+cc;if(D[n]>=0 && D[n]<bd){bd=D[n];best=n;}
    }
    if(best<0)return point_direction(pl.x,pl.y,s.cx,s.cy);
    return point_direction(pl.x,pl.y-6,(best mod cols+.5)*C,(best div cols+.5)*C);
}
/// Walk the way: to the gate front, then through the gate to the seal.
function wp_go_gate() {
    var s=global.dwp,pl=ObjectPlayer;
    if(dwp_in_court(pl.x,pl.y)){if(global.wp_t.arrive<0)global.wp_t.arrive=global.wp_frame;return point_distance(pl.x,pl.y,s.cx,s.cy)>240 ? point_direction(pl.x,pl.y,s.cx,s.cy) : -1;}
    if(s.gate_open>=0)return wp_w3_dir(); // the open gate may lie behind the boss place
    return point_direction(pl.x,pl.y,s.out_x,s.out_y);
}
/// K61: the grid of w3_blocked gives the same answer as testing every piece: points on a 61 px lattice over the level
/// and just inside and outside the rim of every round piece (level, placed in the run), pads 0, 12 and 32. Mismatches.
function wp_bgrid_same() {
    var L=w3_level(),w=L.walk,bad=0,pads=[0,12,32],R=[];
    for(var yy=w[1]-40;yy<=w[3]+40;yy+=61)for(var xx=w[0]-40;xx<=w[2]+40;xx+=61)for(var k=0;k<3;k++)if(w3_blocked(xx,yy,pads[k])!=w3_blocked(xx,yy,pads[k],true))bad++;
    var C=L.circles;for(var i=0;i<array_length(C);i++)array_push(R,C[i]);
    var S=global.w3.blocks;for(var i=0;i<array_length(S);i++)array_push(R,S[i]);
    for(var i=0;i<array_length(R);i++)for(var k=0;k<3;k++)for(var a=0;a<360;a+=45)for(var q=-1;q<=1;q+=2){
        var d=R[i][2]+pads[k]+q*.5,xx=R[i][0]+lengthdir_x(d,a),yy=R[i][1]+lengthdir_y(d,a);
        if(w3_blocked(xx,yy,pads[k])!=w3_blocked(xx,yy,pads[k],true))bad++;}
    return bad;
}
function wp_common_checks(_arrive_limit) {
    var t=global.wp_t;
    wp_check(t.blind_hits==0,"every hit came from the mist after its grace ("+string(t.hits)+" hits, "+string(t.blind_hits)+" unexplained)");
    wp_check(t.big_hits==0,"no hit above one mist tick ("+string(t.big_hits)+")");
    if(_arrive_limit>0)wp_check(t.arrive>0 && t.arrive<=_arrive_limit,"player reaches the boss place (frame "+string(t.arrive)+")");
}
function wp_next_case() {
    global.wp_stage=0;global.wp_case++;global.wp_move=-1;global.population_encounter_off=false;dev_cheats().god=false;
    global.w3g_force=undefined;global.w3g_seed_override=undefined;global.run_progress_force=false;
    if(global.wp_case>=array_length(global.wp_names))global.wp_done=true;
    global.dwp_time_scale=1;
    round_end_to_title();
}
/// Exercise the real hall spawn and victory callback after reaching the gate.
function wp_finale(_id){
    dwp_debug_skip("boss");
    var ok=dwp_spawn_boss(),b=global.active_boss,s=global.dwp;
    wp_check(ok && instance_exists(b) && b.boss_id==_id && s.phase=="boss" && b.v2_unlocked==9,_id+" spawns as the finale in the campaign");
    if(!ok || !instance_exists(b))return;
    wp_check(dwp_in_court(b.x,b.y) && !w3_blocked(b.x,b.y,b.body_radius),_id+" starts on free ground in the hall");
    boss_v2_die(b);
    wp_check(s.phase=="cleared" && s.clear_timer>0 && instance_exists(b.reward_chest),_id+" clears the level and drops a chest");
}
function wp_controller_tick() {
    wp_init();
    if(!instance_exists(ObjectPlayer) || global.wp_stage==0)return;
    var pl=ObjectPlayer,s=global.dwp,name=global.wp_names[global.wp_case];
    global.wp_frame++;var f=global.wp_frame;
    global.next_levelup_time=999999;
    if(f==1){wp_track_reset();global.wp_begin_frame=999999;global.wp_move=-1;}
    if(name!="crowd" && instance_exists(ObjectSpawner)){ObjectSpawner.population_timer=999;if(f==2)with(ObjectMonster)instance_destroy();}
    if(f>2)wp_track(f);
    switch(name) {
        case "run": {
            // Test mode "Run ab Minute X" (order 28.11.): the world and the hero are where a run would be after 24 minutes,
            // then everything continues normally: at minute 25 the forest closes at once, the miniboss waits in the court.
            if(f==5) {
                var pre=boss_test_preset(24),sp=global.boss_spawned;
                wp_check(boss_test_run() && global.round_seconds>=1440 && global.round_seconds<1446,"the run starts at minute 24 ("+string(global.round_seconds)+" s)");
                wp_check(sp[0] && sp[1] && sp[2] && sp[3] && !sp[4] && !sp[BOSS_SLOT_FINAL],"the four encounters before minute 24 count as won, the miniboss of minute 25 and the final boss are still to come");
                wp_check(global.current_level==pre.level && pre.level>37 && pre.level<45,"the hero has the level of minute 24, between the presets of minute 20 and 25 (level "+string(global.current_level)+")");
                wp_check(array_length(global.active_spells)==3 && array_length(global.passive_spells)==3,"three active and three passive abilities are learnt");
                wp_check(global.talent_spent>0 && global.talent_points==0,"the talent points of the levels and the four bosses are invested ("+string(global.talent_spent)+")");
                var worn=0,sl=equipment_slots();for(var i=0;i<array_length(sl);i++)if(is_struct(global.equipment[$ sl[i]]))worn++;
                wp_check(worn==array_length(sl),"equipment that fits the minute is worn ("+string(worn)+" pieces)");
                wp_check(s.phase=="open" && dwp_level_enabled(),"the forest is open before minute 25");
                wp_check(abs(global.monster_hp_multiplier/global.base_monster_hp_multiplier-(1+24*.07))<.02,"enemies have the strength of minute 24 ("+string(global.monster_hp_multiplier/global.base_monster_hp_multiplier)+")");
                wp_check(!talent_persistent(),"a test run never touches the real save");
            }
            if(f==6)global.round_seconds=1499.6;
            if(f==60) {
                wp_check(s.phase=="closing" && s.t<2,"at minute 25 the forest starts to close at once (phase "+s.phase+")");
                wp_check(!instance_exists(ObjectBossMonster) && !global.boss_spawned[BOSS_SLOT_FINAL-1],"no miniboss in the closing forest: it waits in the temple court");
                with(ObjectMonster)instance_destroy();ObjectSpawner.population_timer=999;
                pl.x=s.cx;pl.y=s.cy+120; // the walk itself is covered by the cases below
            }
            if(f==64)wp_check(s.phase=="arena","entering the court starts the arena phase ("+s.phase+")");
            if(f==300) {
                var b=global.active_boss;
                wp_check(instance_exists(b) && b.boss_id=="mini_thornkeeper" && global.boss_spawned[BOSS_SLOT_FINAL-1],"the miniboss of minute 25 appears in the court after the player has entered ("+(instance_exists(b) ? b.boss_id : "none")+")");
                wp_check(instance_exists(b) && dwp_in_court(b.x,b.y),"the miniboss stands inside the court");
                dwp_debug_skip("boss");
            }
            if(f==520) {
                var b=global.active_boss;
                wp_check(instance_exists(b) && b.boss_id=="mini_thornkeeper" && s.phase=="arena","the final boss waits while the miniboss lives");
                if(instance_exists(b))boss_complete(b);global.gf_freeze_until=0;with(ObjectChest)instance_destroy();
            }
            if(f==760) {
                var b=global.active_boss;
                wp_check(instance_exists(b) && variable_instance_exists(b,"dwp_final"),"after the miniboss the final boss awakens from minute 30 on (phase "+s.phase+")");
                with(ObjectBossMonster)instance_destroy();global.active_boss=noone;global.boss_exists=false;
                wp_next_case();
            }
        }break;
        case "forest": {
            // Level 1 in 3D (user 06.12.2026, roadmap K48): the forest of Codex on its floor plan, one ground of five
            // materials laid by its maps, the shallow water of the brook, crowns that fade around the hero, trunks that
            // block, the outer gate of the temple north of the clearing. From minute 25 one way into the clearing stays
            // open, drawn from the seed of the run; the others close out of view with the thickets of the kit.
            if(f==4) {
                var L=w3_level(),K=global.w3.kit;
                wp_check(room==RoomWorld3D && w3_on() && L.key=="wald" && level_def().world_name=="Verzauberter Wald","level 1 is the forest, a 3D world in the room of the 3D levels ("+L.key+")");
                var okk=is_struct(K) && K.n>800 && is_struct(K.ground) && K.ground.layers==4 && global.w3.ground_vb!=-1 && array_length(K.gates)==5;
                wp_check(okk,"the kit of Codex stands at its places on one ground of five materials, with its five closures ("+(is_struct(K) ? string(K.n) : "no kit")+")");
                var mq=map_marker_gui(ObjectPlayer.x,ObjectPlayer.y),mf=map_marker_gui(ObjectPlayer.x+4000,ObjectPlayer.y),MS=map_marker_screen();
                wp_check(mq[2] && point_in_rectangle(mq[0],mq[1],MS.l,MS.t,MS.r,MS.b) && !point_in_rectangle(mf[0],mf[1],MS.l,MS.t,MS.r,MS.b),"a map marker at the hero stands on the screen of the 3D level, one far east lies off it (scripts/map_markers; "+string(round(mq[0]))+","+string(round(mq[1]))+")");
                var trunks=0,loose=0,fades=0,fade_hide=0;
                if(is_struct(K))for(var q=0;q<K.n;q++){if(string_pos("_stamm",K.names[K.pp[q]])>0){trunks++;if(!w3_blocked(K.px[q],K.py[q],0))loose++;}if(K.pf[q]&2){fades++;if(K.pf[q]&1)fade_hide++;}}
                wp_check(trunks>100 && loose==0,"every trunk blocks feet ("+string(trunks)+" trunks, "+string(loose)+" free)");
                wp_check(fades>=130 && fade_hide==0 && global.w3.fade[3]>0,"the crowns fade around the hero and never hide a figure ("+string(fades)+")");
                var fr=L.front,gi=is_struct(K) ? K.idx[$ "tor_aussen"] : undefined,gate_ok=false;
                if(!is_undefined(gi))for(var q=0;q<K.n;q++)if(K.pp[q]==gi && K.px[q]>fr[0] && K.px[q]<fr[2] && K.py[q]>fr[1]-1 && K.py[q]<fr[3]+1)gate_ok=true;
                wp_check(gate_ok && w3_blocked((fr[0]+fr[2])*.5,(fr[1]+fr[3])*.5,0),"the outer gate of the temple stands closed north of the clearing and blocks");
                var wet=-1;if(is_struct(K) && K.wgrid!=-1)for(var i=0;i<K.wcols*K.wrows && wet<0;i++)if(buffer_peek(K.wgrid,i,buffer_u8)>0 && w3_water_round(((i mod K.wcols)+.5)*K.wcell,((i div K.wcols)+.5)*K.wcell,51))wet=i;
                wp_check(global.w3.water>0 && wet>=0 && !w3_water_at(L.start[0],L.start[1]),"shallow water lies only in the brook of the water map; the start is dry");
                wp_check(array_length(global.w3.lights)>=20 && array_length(global.w3.pix.flames)>=15,"the lights of the kit shine, flames burn in its bowls and lanterns ("+string(array_length(global.w3.lights))+", "+string(array_length(global.w3.pix.flames))+")");
                var bg1=wp_bgrid_same();wp_check(bg1==0,"the grid of the blocking test answers like testing every piece (K61, "+string(bg1)+" mismatches)");
                wp_check(point_distance(pl.x,pl.y,L.start[0],L.start[1])<60 && !w3_blocked(pl.x,pl.y,20),"the hero starts at the start of the floor plan, on free ground ("+string(round(pl.x))+","+string(round(pl.y))+")");
                wp_check(dwp_level_enabled() && s.built && s.fixed && s.phase=="open" && array_length(s.gates)==5 && s.gate_open<0,"the clearing before the gate is the boss place with five ways in, none chosen before minute 25");
                var open_ok=true;for(var i=0;i<array_length(s.gates);i++)if(w3_blocked(s.gates[i].x,s.gates[i].y,10) || w3_blocked(s.gates[i].ox,s.gates[i].oy,20))open_ok=false;
                wp_check(open_ok && array_length(global.w3.gates_shut)==0,"every way in and the ground in front of it is free");
                // the shared schedule of every level (moved here from the removed 2D cases, 10.12.2026)
                wp_check(global.boss_spawn_times[1]==600 && global.boss_spawn_times[3]==1200 && global.boss_spawn_times[5]==1800 && global.boss_spawn_times[4]==1500,"forest schedule: main bosses in minute 10, 20 and 30, last miniboss in minute 25");
                wp_check(dwp_owns_slot(BOSS_SLOT_FINAL) && dwp_owns_slot(BOSS_SLOT_FINAL-1) && !dwp_owns_slot(3),"the progression owns the last two slots: the miniboss of minute 25 and the final boss");
                wp_check(!dwp_schedule_locked(),"the timed boss schedule runs in the open phase");
            }
            if(f==5){for(var i=0;i<BOSS_SLOT_FINAL-1;i++)global.boss_spawned[i]=true;global.dwp_seed_override=wp_w3_seed(0);global.dwp_time_scale=1;dwp_debug_skip("transition");global.wp_begin_frame=f;global.wp_fo={stage:0,t:f,vis:0,shut:[false,false,false,false,false]};} // the way in from the west
            if(f>5 && variable_global_exists("wp_fo")) {
                var w=global.wp_fo;
                if(w.stage<1)for(var i=0;i<array_length(s.gates);i++){if(s.gates[i].shut && !w.shut[i] && dwp_gate_visible(i))w.vis++;w.shut[i]=s.gates[i].shut;} // no way closes in view
                if(f==20) {
                    var o=s.gate_open,K=global.w3.kit,cl=0;
                    wp_check(s.phase=="closing" && o>=0 && s.gates[o].side==0,"at minute 25 the mist starts and the seed of the run opens the way in from the west ("+string(o)+")");
                    wp_check(o>=0 && string_pos(dwp_gate_name(o),s.msg)>0 && string_pos("pfad",s.msg)>0,"the message names the path of this run ("+s.msg+")");
                    for(var j=0;j<array_length(K.gates);j++){var c=K.gates[j];if(!array_contains(global.w3.gates_shut,c[0]))continue;for(var q=0;q<K.n;q++)if(K.pp[q]==c[1] && point_distance(K.px[q],K.py[q],c[2],c[3])<1){cl++;break;}}
                    var sealed=true;for(var i=0;i<array_length(s.gates);i++)if(i!=o && s.gates[i].shut && !w3_blocked(s.gates[i].x,s.gates[i].y,0))sealed=false;
                    wp_check(sealed && cl==array_length(global.w3.gates_shut) && cl>=2,"each closed way in holds the thicket Codex placed for it and blocks feet ("+string(cl)+")");
                    var bg2=wp_bgrid_same();wp_check(bg2==0,"the grid of the blocking test answers like testing every piece, also with the shut gates (K61, "+string(bg2)+" mismatches)");
                    var rt=dwp_route(pl.x,pl.y);
                    wp_check(!w3_blocked(rt.x,rt.y,20) && rt.len/(3*60)<DWP_CLOSE_SECONDS*.6,"the hint leads to the open way in; the walk fits into the closing time ("+string(round(rt.len))+" px)");
                    wp_check(dwp_schedule_locked(),"timed boss schedule pauses during the transition");
                }
                if(f>20 && w.stage==0)global.wp_move=wp_go_gate();
                if(w.stage==0 && s.phase=="arena") {
                    wp_check(pl.hp>=pl.max_hp-.01,"the hero walks through the forest and the open way into the clearing unhurt (frame "+string(f)+")");
                    wp_check(w.vis==0,"no way in closed while it was in view");
                    w.stage=1;w.t=f;global.wp_move=-1;
                }
                if(w.stage==1 && f==w.t+30) {
                    var mg=world_map_goal();
                    wp_check(dwp_complete_title()=="WALD BEZWUNGEN" && is_struct(mg) && mg.label=="Lichtung am Tempeltor","end screen and map name the forest and its clearing");
                    global.wp_metrics.forest={arrive:w.t,gate:s.gate_open,sidesteps:variable_global_exists("wp_walk") ? global.wp_walk.sidesteps : 0,step_us_max:round(global.wp_t.step_max)}; // costliest progression step: a measurement, no limit since 10.12.2026 (Bugs & Ideen)
                    with(ObjectBossMonster)instance_destroy();
                    wp_next_case();
                }
            }
            if(f>3000){wp_check(false,"forest case timed out in phase "+s.phase);wp_next_case();}
        } break;
        case "temple": {
            // Level 2 (user 06.12.2026): the temple, a 3D world with the kit of Codex: one ground of four materials laid by
            // its map, shallow pools where its water map has them, crowns and arcades that fade around the hero, closures
            // in the gates. From minute 25 one gate of the hall of the descent stays open, drawn from the seed of the run;
            // the others close out of view with the closures of the kit. Then on into level 3, which runs in the same room.
            if(f==4) {
                var L=w3_level();
                wp_check(room==RoomWorld3D && w3_on() && L.key=="tempel" && level_def().world_name=="Tempel","level 2 is the temple, a 3D world in the room of the 3D levels ("+L.key+")");
                var K=global.w3.kit,okk=is_struct(K) && K.n>300 && is_struct(K.ground) && global.w3.ground_vb!=-1 && global.w3.deep_vb!=-1 && array_length(K.gates)==5 && array_length(K.holes)==1;
                wp_check(okk,"the kit of Codex stands at its places, on one ground plane laid by the map, with its five closures and the opening of the descent ("+(is_struct(K) ? string(K.n) : "no kit")+")");
                var fades=0,fade_hide=0;if(is_struct(K))for(var q=0;q<K.n;q++)if(K.pf[q]&2){fades++;if(K.pf[q]&1)fade_hide++;}
                wp_check(fades>0 && fade_hide==0 && global.w3.fade[3]>0,"crowns and arcades fade around the hero and never hide a figure ("+string(fades)+")");
                var wet=-1;if(is_struct(K) && K.wgrid!=-1)for(var i=0;i<K.wcols*K.wrows && wet<0;i++)if(buffer_peek(K.wgrid,i,buffer_u8)>0 && w3_water_round(((i mod K.wcols)+.5)*K.wcell,((i div K.wcols)+.5)*K.wcell,51))wet=i; // a splash fits in this pool
                wp_check(global.w3.water>0 && wet>=0 && !w3_water_at(L.start[0],L.start[1]),"shallow water lies only in the pools of the water map; the start is dry");
                var bg3=wp_bgrid_same();wp_check(bg3==0,"the grid of the blocking test answers like testing every piece (K61, "+string(bg3)+" mismatches)");
                wp_check(point_distance(pl.x,pl.y,L.start[0],L.start[1])<60 && !w3_blocked(pl.x,pl.y,20),"the hero starts at the start of this floor plan, on free ground ("+string(round(pl.x))+","+string(round(pl.y))+")");
                wp_check(dwp_level_enabled() && s.built && s.fixed && s.phase=="open" && array_length(s.gates)==5 && s.gate_open<0,"the hall of the descent is the boss place with five gates, none chosen before minute 25");
                var open_ok=true;for(var i=0;i<array_length(s.gates);i++)if(w3_blocked(s.gates[i].x,s.gates[i].y,10) || w3_blocked(s.gates[i].ox,s.gates[i].oy,20))open_ok=false;
                wp_check(open_ok && array_length(global.w3.gates_shut)==0,"every gate and the ground in front of it is free");
                var r0=array_length(global.w3.pix.rings);w3_pix_ring(L.start[0],L.start[1],2);
                var r1=array_length(global.w3.pix.rings);if(wet>=0)w3_pix_ring(((wet mod K.wcols)+.5)*K.wcell,((wet div K.wcols)+.5)*K.wcell,2);
                var r2=array_length(global.w3.pix.rings);if(wet>=0)w3_pix_ring(((wet mod K.wcols)+.5)*K.wcell-K.wcell,((wet div K.wcols)+.5)*K.wcell,2);
                wp_check(r1==r0 && r2==r1+1 && array_length(global.w3.pix.rings)==r2,"a step leaves no ring on dry ground, one in a pool, none that would run over its rim");
                // the draw: the same seed gives the same gate, and over many seeds every side comes up about equally often
                var keep=s.rng,cnt=[0,0,0,0],same=true;
                for(var sd=1;sd<=400;sd++){s.rng=max(1,sd mod 2147483646);var g1=dwp_gate_draw();s.rng=max(1,sd mod 2147483646);var g2=dwp_gate_draw();if(g1!=g2)same=false;cnt[s.gates[g1].side]++;}
                s.rng=keep;
                wp_check(same && min(cnt[0],cnt[1],cnt[2],cnt[3])>=60 && max(cnt[0],cnt[1],cnt[2],cnt[3])<=140,"the gate of a run comes from its seed; over 400 seeds every side comes up about equally often ("+string(cnt)+")");
            }
            if(f==5){global.wp_e2=population_spawn_enemy_base(s.gates[0].x,s.gates[0].y);if(instance_exists(global.wp_e2)){global.wp_e2.damage=0;global.wp_e2.hp=999999;global.wp_e2.max_hp=999999;}} // an enemy in the opening of the south gate, which is about to close
            if(f==5){for(var i=0;i<BOSS_SLOT_FINAL-1;i++)global.boss_spawned[i]=true;global.dwp_seed_override=wp_w3_seed(2);global.dwp_time_scale=1;dwp_debug_skip("transition");global.wp_begin_frame=f;global.wp_tm={stage:0,t:f,vis:0,shut:[false,false,false,false,false]};} // a gate in the north: the way leads round the hall
            if(f>5 && variable_global_exists("wp_tm")) {
                var w=global.wp_tm;
                if(w.stage<2)for(var i=0;i<array_length(s.gates);i++){if(s.gates[i].shut && !w.shut[i] && dwp_gate_visible(i))w.vis++;w.shut[i]=s.gates[i].shut;} // no gate closes in view
                if(f==20) {
                    var o=s.gate_open,nshut=0,sealed=true;
                    for(var i=0;i<array_length(s.gates);i++){var g=s.gates[i];if(i==o){if(g.shut || w3_blocked(g.x,g.y,10))sealed=false;}else{if(g.shut)nshut++;if(!g.shut || !w3_blocked(g.x,g.y,0))sealed=false;}}
                    wp_check(s.phase=="closing" && o>=0 && s.gate_side==s.gates[o].side && s.gate_x==s.gates[o].x,"at minute 25 the mist starts and one gate is this run's way in (gate "+string(o)+", "+dwp_gate_name(o)+")");
                    wp_check(o>=0 && s.gates[o].side==2 && s.seed==global.dwp_seed_override,"the seed of the run decides: this one opens a gate in the north, behind the hall (seed "+string(s.seed)+")");
                    wp_check(sealed && nshut==4 && array_length(global.w3.gates_shut)==4,"the four other gates, all out of view, are closed and block feet ("+string(nshut)+")");
                    var K=global.w3.kit,cl=0;
                    for(var j=0;j<array_length(K.gates);j++){var c=K.gates[j];if(!array_contains(global.w3.gates_shut,c[0]))continue;for(var q=0;q<K.n;q++)if(K.pp[q]==c[1] && point_distance(K.px[q],K.py[q],c[2],c[3])<1){cl++;break;}}
                    wp_check(global.w3.gate_vb==-1 && cl==4,"in each closed gate stands the closure Codex placed for it ("+string(cl)+")");
                    var e2=global.wp_e2,gr=w3_gate_rect(0,30),out_ok=instance_exists(e2) && !(e2.x>gr[0] && e2.x<gr[2] && e2.y>gr[1] && e2.y<gr[3]) && e2.y>s.gates[0].y && point_distance(e2.x,e2.y,s.gates[0].ox,s.gates[0].oy)<140 && !w3_blocked(e2.x,e2.y-6,0);
                    wp_check(out_ok,"the enemy that stood in the opening of the south gate was set on the ground in front of it"+(instance_exists(e2) ? " ("+string(round(e2.x))+","+string(round(e2.y))+")" : ""));
                    if(instance_exists(e2))with(e2)instance_destroy();
                    wp_check(wp_w3_reach(pl.x,pl.y,s.cx,s.cy,-1) && !wp_w3_reach(pl.x,pl.y,s.cx,s.cy,o),"the free ground leads into the hall, and only through the open gate");
                    var rt=dwp_route(pl.x,pl.y);
                    wp_check(!w3_blocked(rt.x,rt.y,20) && rt.len>point_distance(pl.x,pl.y,s.gate_x,s.gate_y)+200 && rt.len/(3*60)<DWP_CLOSE_SECONDS*.6,"the hint leads round the hall to the open gate, a longer way than the straight line; the walk fits into the closing time ("+string(round(rt.len))+" px)");
                    wp_check((rt.x<s.ax0 || rt.x>s.ax1) && rt.y>s.ay1,"its first point is a corner of the hall, not the gate behind it ("+string(round(rt.x))+","+string(round(rt.y))+")");
                    wp_check(string_pos(dwp_gate_name(o),s.msg)>0,"the message names the open gate ("+s.msg+")");
                    var rm=DWP_ROUTE_MARGIN,ring=s.zone_min-64,inside=point_distance(s.cx,s.cy,s.ax0-rm,s.ay0-rm)<ring && point_distance(s.cx,s.cy,s.ax1+rm,s.ay1+rm)<ring;
                    for(var i=0;i<array_length(s.gates);i++)if(point_distance(s.cx,s.cy,s.gates[i].ox,s.gates[i].oy)>=ring)inside=false;
                    wp_check(inside && s.zone_min<s.zone_max,"the last ring of the mist leaves the way round the corners of the hall and the ground in front of every gate clear ("+string(round(s.zone_min))+")");
                    var go=s.gates[o],near=dwp_route((go.x+go.ox)*.5,(go.y+go.oy)*.5);
                    wp_check(near.x==go.x && near.y==go.y && abs(near.len-100)<2,"between the ground in front of the gate and the gate the hint leads in, and the distance is what is left ("+string(round(near.len))+")");
                }
                if(f>20 && w.stage==0)global.wp_move=wp_go_gate();
                if(w.stage==0 && s.phase=="arena") {
                    wp_check(pl.hp>=pl.max_hp-.01,"the hero walks to the open gate and into the hall unhurt (frame "+string(f)+")");
                    wp_check(w.vis==0,"no gate closed while it was in view");
                    w.stage=1;w.t=f;global.wp_move=-1;
                }
                if(w.stage==1 && f==w.t+30) {
                    var mg=world_map_goal();
                    wp_check(dwp_complete_title()=="TEMPEL BEZWUNGEN" && is_struct(mg) && mg.label=="Halle des Abstiegs","end screen and map name the temple and its hall");
                    wp_finale("silk");
                    // on into level 3 as the end screen does it: both worlds share the room, it starts again with the other world
                    with(ObjectBossMonster)instance_destroy();
                    global.selected_level=2;reset_round();level_enter(2);w.stage=2;w.t=f;
                }
                if(w.stage==2 && f==w.t+12) {
                    wp_check(room==RoomWorld3D && w3_on() && w3_level().key=="schrein" && is_struct(global.w3.kit) && global.w3.water>0,"the next level starts in the same room with the world of the sunken temple ("+w3_level().key+")");
                    wp_check(array_length(global.w3.gates_shut)==0 && s.phase=="open" && s.gate_open<0,"its gates are all open again ("+s.phase+")");
                    var st=w3_level().start;
                    wp_check(point_distance(pl.x,pl.y,st[0],st[1])<60,"the hero stands at the start of the sunken temple ("+string(round(pl.x))+","+string(round(pl.y))+")");
                    global.wp_metrics.temple={arrive:w.t,gate:global.wp_tm_gate,step_us_max:round(global.wp_t.step_max)};
                    wp_next_case();
                }
                if(w.stage==0)global.wp_tm_gate=s.gate_open;
            }
            if(f>3000){wp_check(false,"temple case timed out in phase "+s.phase);wp_next_case();}
        } break;
        case "castle": {
            // Level 4 (user 08.12.2026): the castle Nebelgrat, a 3D world by day that Claude builds from the selection
            // boards of Codex. Rooms without a roof (tall back and side walls, low south walls, several openings), the
            // upper court before the keep as the boss place with five gates; from minute 25 one stays open.
            if(f==4) {
                var L=w3_level(),d=level_def(),W=global.w3;
                wp_check(room==RoomWorld3D && w3_on() && L.key=="nebelgrat" && d.world_name=="Burg Nebelgrat" && d.act==2 && d.stage==1,"level 4 is the castle Nebelgrat, act 2 level 1, a 3D world in the room of the 3D levels ("+L.key+")");
                wp_check(W.sun[2]>0 && W.sun[0]<0 && W.sun[1]<0 && W.inner[0]>0 && W.inner[1]>0 && W.inner_col[0]>W.inner_col[2] && array_length(L.rooms)==4 && W.water==0,"the castle stands dry in daylight: the sun from the south-east, four rooms without a roof that take less of it and a warm glow instead");
                var rr=L.rooms[0],bl=-1,bo=-1;
                if(surface_exists(W.shade)){bl=color_get_blue(surface_getpixel(W.shade,(rr[0]+rr[2])*.5/W3_SHADE_CELL,(rr[1]+rr[3])*.5/W3_SHADE_CELL));bo=color_get_blue(surface_getpixel(W.shade,L.boss[0]/W3_SHADE_CELL,L.boss[1]/W3_SHADE_CELL));}
                wp_check(bl>200 && bo>=0 && bo<20,"the shade map marks the rooms and nothing outside them ("+string(bl)+"/"+string(bo)+")");
                var bg4=wp_bgrid_same();wp_check(bg4==0,"the grid of the blocking test answers like testing every piece (K61, "+string(bg4)+" mismatches)");
                wp_check(point_distance(pl.x,pl.y,L.start[0],L.start[1])<60 && !w3_blocked(pl.x,pl.y,20),"the hero starts in the gatehouse, on free ground ("+string(round(pl.x))+","+string(round(pl.y))+")");
                var reach=0;for(var i=0;i<4;i++){var fp=wp_w3_free_in(L.rooms[i]);if(is_array(fp) && wp_w3_reach(pl.x,pl.y,fp[0],fp[1],-1))reach++;}
                wp_check(reach==4,"every room is reachable from the start through its openings ("+string(reach)+"/4)");
                // the kit Claude built and placed (FirstGame_ArtPack/world3d/nebelgrat/quellen): one ground of five
                // materials, the two openings of the abyss, five closures; what hides a figure stands on blocked ground of
                // the floor plan (the frames of doors and gates stand in their openings), gate frames and birches fade
                var K=W.kit,okk=is_struct(K) && K.n>300 && is_struct(K.ground) && K.ground.layers==4 && W.ground_vb!=-1 && array_length(K.gates)==5 && array_length(K.holes)==2;
                wp_check(okk,"the castle stands from its kit on one ground of five materials, with five closures and the two openings of the abyss ("+(is_struct(K) ? string(K.n) : "no kit")+")");
                var fades=0,fade_hide=0,loose=0;
                if(is_struct(K))for(var q=0;q<K.n;q++){var nm=K.names[K.pp[q]];if(K.pf[q]&2){fades++;if(K.pf[q]&1)fade_hide++;}if((K.pf[q]&1) && string_pos("tuerbogen",nm)==0 && string_pos("torpfosten",nm)==0 && string_pos("fundort_",nm)!=1 && !w3_blocked(K.px[q],K.py[q],0))loose++;} // the places of a run keep their middle free
                wp_check(fades>=9 && fade_hide==0 && W.fade[3]>0,"gate frames and birches fade around the hero and never hide a figure ("+string(fades)+")");
                wp_check(okk && loose==0,"everything that can hide a figure stands on blocked ground of the floor plan ("+string(loose)+" on free ground)");
                wp_check(array_length(W.lights)>=20 && array_length(W.pix.flames)>=20,"lanterns, fire bowls, the hearth and candles shine and burn ("+string(array_length(W.lights))+", "+string(array_length(W.pix.flames))+")");
                var sl=0;for(var i=0;i<array_length(W.lights);i++)if(W.lights[i][0]==2 && point_distance(W.lights[i][1],W.lights[i][2],L.start[0],L.start[1])<400)sl++;
                wp_check(sl>=4,"the lanterns of the gatehouse light the start ("+string(sl)+")");
                wp_check(dwp_level_enabled() && s.built && s.fixed && s.phase=="open" && array_length(s.gates)==5 && s.gate_open<0,"the upper court is the boss place with five gates, none chosen before minute 25");
                var open_ok=true;for(var i=0;i<array_length(s.gates);i++)if(w3_blocked(s.gates[i].x,s.gates[i].y,10) || w3_blocked(s.gates[i].ox,s.gates[i].oy,20))open_ok=false;
                wp_check(open_ok && array_length(W.gates_shut)==0,"every gate and the ground in front of it is free");
            }
            if(f==5){for(var i=0;i<BOSS_SLOT_FINAL-1;i++)global.boss_spawned[i]=true;global.dwp_seed_override=wp_w3_seed(0);global.dwp_time_scale=1;dwp_debug_skip("transition");global.wp_begin_frame=f;global.wp_ct={stage:0,t:f,vis:0,shut:[false,false,false,false,false]};} // the west gate: the way leads through the west court
            if(f>5 && variable_global_exists("wp_ct")) {
                var w=global.wp_ct;
                if(w.stage<1)for(var i=0;i<array_length(s.gates);i++){if(s.gates[i].shut && !w.shut[i] && dwp_gate_visible(i))w.vis++;w.shut[i]=s.gates[i].shut;} // no gate closes in view
                if(f==20) {
                    var o=s.gate_open,nshut=0,sealed=true;
                    for(var i=0;i<array_length(s.gates);i++){var g=s.gates[i];if(i==o){if(g.shut || w3_blocked(g.x,g.y,10))sealed=false;}else{if(g.shut)nshut++;if(!g.shut || !w3_blocked(g.x,g.y,0))sealed=false;}}
                    wp_check(s.phase=="closing" && o>=0 && s.gates[o].side==0 && s.seed==global.dwp_seed_override,"at minute 25 the mist starts and the seed of the run opens the west gate (gate "+string(o)+", "+dwp_gate_name(o)+")");
                    wp_check(sealed && nshut==4 && array_length(global.w3.gates_shut)==4,"the four other gates, all out of view, are closed and block feet ("+string(nshut)+")");
                    var K=global.w3.kit,cl=0;
                    for(var j=0;j<array_length(K.gates);j++){var c=K.gates[j];if(!array_contains(global.w3.gates_shut,c[0]))continue;for(var q=0;q<K.n;q++)if(K.pp[q]==c[1] && point_distance(K.px[q],K.py[q],c[2],c[3])<1){cl++;break;}}
                    wp_check(global.w3.gate_vb==-1 && cl==4,"in each closed gate stands the portcullis of the kit placed for it, no grey block ("+string(cl)+")");
                    wp_check(wp_w3_reach(pl.x,pl.y,s.cx,s.cy,-1) && !wp_w3_reach(pl.x,pl.y,s.cx,s.cy,o),"the free ground leads into the upper court, and only through the open gate");
                    wp_check(string_pos(dwp_gate_name(o),s.msg)>0 && string_pos("Oberen Hof",s.msg)>0,"the message names the open gate and the upper court ("+s.msg+")");
                }
                if(f>20 && w.stage==0)global.wp_move=wp_go_gate();
                if(w.stage==0 && s.phase=="arena") {
                    wp_check(pl.hp>=pl.max_hp-.01,"the hero walks through the west court into the upper court unhurt (frame "+string(f)+")");
                    wp_check(w.vis==0,"no gate closed while it was in view");
                    w.stage=1;w.t=f;global.wp_move=-1;
                }
                if(w.stage==1 && f==w.t+30) {
                    var mg=world_map_goal();
                    wp_check(dwp_complete_title()=="NEBELGRAT BEZWUNGEN" && is_struct(mg) && mg.label=="Oberer Hof","end screen and map name the castle and its upper court");
                    wp_finale("glass");
                    with(ObjectBossMonster)instance_destroy();
                    wp_next_case();
                }
            }
            if(f>3000){wp_check(false,"castle case timed out in phase "+s.phase);wp_next_case();}
        } break;
        case "shrine": {
            // The sunken temple in 3D (05.12.2026; level 3 since 06.12.): the same course with a fixed boss place, the dry
            // hall of the floor plan. Mist from the rim, one gate of the hall as this run's way in, the miniboss of
            // minute 25 and the final boss in the hall, then the end of the level.
            if(f==4) {
                wp_check(room==RoomWorld3D && w3_on() && w3_level().key=="schrein" && level_def().world_name=="Versunkener Tempel","level 3 is the sunken temple, in the room of the 3D levels");
                wp_check(dwp_level_enabled() && s.built && s.fixed && s.phase=="open","the course is ready from the start, nothing is built ("+s.phase+")");
                var L=w3_level();
                wp_check(s.ix0==L.arena[0] && s.iy1==L.arena[3] && array_length(s.gates)==4,"the hall of the floor plan is the boss place, with its four gates");
                // the world of Codex and its pixel effects (scripts/world3d w3_kit_load, scripts/w3_pixfx)
                var K=global.w3.kit,X=global.w3.pix,nb=0;for(var i=0;i<array_length(X.flames);i++)if(X.flames[i].kind==0)nb++;
                wp_check(is_struct(K) && K.n>2000 && array_length(global.w3.lights)>=8,"the kit of Codex stands at its places, with its lights ("+(is_struct(K) ? string(K.n) : "no kit")+")");
                wp_check(nb==8 && array_length(X.flames)>nb && tech_sprite("w3_flamme","k")>=0,"a flame burns in each of the eight fire bowls, small ones at candles and lantern ("+string(array_length(X.flames))+")");
                var r0=array_length(X.rings);w3_pix_ring(L.start[0],L.start[1],2);var r1=array_length(X.rings);w3_pix_ring((L.arena[0]+L.arena[2])*.5,(L.arena[1]+L.arena[3])*.5,2);
                wp_check(r1==r0+1 && array_length(X.rings)==r1,"a splash leaves a ring on the water, none on the dry floor of the hall");
                // places and goals of a run in the 3D level (scripts/run_progress): free ground away from the hall, built from the kit
                global.run_progress_force=true;run_progress_reset();global.run_progress.seed=WP_PLACE_SEED;global.run_progress.rng=WP_PLACE_SEED;run_progress_place(); // a fixed layout: the reset seeds the places from the clock, the suite must repeat
                var rp=run_progress(),okp=array_length(rp.pois)>0,n0=K.n,nbuilt=0,nl0=array_length(global.w3.lights),nf0=array_length(X.flames),kinds_ok=true;
                for(var i=0;i<array_length(rp.pois);i++){var o=rp.pois[i];if(w3_blocked(o.x,o.y,90) || point_in_rectangle(o.x,o.y,L.arena[0]-190,L.arena[1]-190,L.arena[2]+190,L.arena[3]+190))okp=false;}
                run_progress_w3_build();
                for(var i=0;i<array_length(rp.pois);i++)if(run_progress_explore_kind(rp.pois[i].kind) && rp.pois[i].built)nbuilt++;
                for(var q=n0;q<K.n;q++){var nm=K.names[K.pp[q]];if(string_pos("fundort_",nm)!=1)kinds_ok=false;}
                wp_check(okp,"the places of the run lie on free ground, away from walls and the hall ("+string(array_length(rp.pois))+")");
                wp_check(nbuilt>0 && K.n-n0==nbuilt && kinds_ok && array_length(global.w3.blocks)>0 && array_length(global.w3.lights)>nl0 && array_length(X.flames)>nf0,
                    "each place stands as the piece Codex designed for its kind, with its lights, flames and islands that block ("+string(nbuilt)+" places, "+string(K.n-n0)+" pieces)");
                var free=true;for(var i=0;i<array_length(rp.pois);i++)if(rp.pois[i].built && w3_blocked(rp.pois[i].x,rp.pois[i].y,20))free=false;
                wp_check(free,"the middle of every place stays free: the hero explores it standing there");
                var mg=world_map_goal();
                wp_check(is_struct(mg) && mg.label=="Saal" && array_length(rp.goals)>0,"the map of the shrine names the hall as the goal, the run has its optional goals");
                wp_check(!pad_cursor_mode(),"the stick moves the hero in the 3D level");
                global.run_progress_force=false;
            }
            if(f==48)wp_check(array_length(global.w3.pix.rings)>0 && global.w3.zone[3]>0,"the steps of the hero leave rings on the water, the mist shows at the edge of the zone ("+string(array_length(global.w3.pix.rings))+", "+string(global.w3.zone[3])+")");
            if(f==5){for(var i=0;i<BOSS_SLOT_FINAL-1;i++)global.boss_spawned[i]=true;global.dwp_seed_override=wp_w3_seed(0);global.dwp_time_scale=1;dwp_debug_skip("transition");global.wp_begin_frame=f;global.wp_gv=0;global.wp_gs=[false,false,false,false];} // the gate in the west: round a corner of the hall
            if(f>5 && s.phase!="open" && variable_global_exists("wp_gs"))for(var i=0;i<array_length(s.gates);i++){if(s.gates[i].shut && !global.wp_gs[i] && dwp_gate_visible(i))global.wp_gv++;global.wp_gs[i]=s.gates[i].shut;} // no gate closes in view
            if(f==20) {
                wp_check(s.phase=="closing","the mist starts to close the sunken temple at minute 25 ("+s.phase+")");
                wp_check(!instance_exists(ObjectBossMonster) && !global.boss_spawned[BOSS_SLOT_FINAL-1],"no miniboss outside: it waits in the hall");
                wp_check(s.gate_open>=0 && s.gates[s.gate_open].side==0,"the seed of this run opens the west gate; the south gate in view stays open until it is out of view");
                var o=s.gate_open,ok=o>=0,K=global.w3.kit,wings=0,wl=K.idx[$ "tor_fluegel_links"],wr=K.idx[$ "tor_fluegel_rechts"];
                for(var i=0;i<array_length(s.gates) && ok;i++){var g=s.gates[i];if(i==o){if(g.shut || w3_blocked(g.x,g.y,20) || w3_blocked(g.ox,g.oy,20))ok=false;}else if(g.shut!=w3_blocked(g.x,g.y,0) || (!g.shut && !dwp_gate_visible(i)))ok=false;}
                wp_check(ok,"one gate of the hall is this run's way in and open; every other gate that is out of view is closed and blocks feet (open: "+string(o)+(o>=0 ? ", "+dwp_gate_name(o) : "")+")");
                // the wings of the kit at a closed gate lie in the line of its wall, a hand apart in the middle
                for(var i=0;i<array_length(s.gates);i++){var g=s.gates[i];if(!g.shut)continue;var ns=g.side>=2;
                    for(var q=0;q<K.n;q++)if((K.pp[q]==wl || K.pp[q]==wr) && point_distance(K.px[q],K.py[q],g.x,g.y)<200){var off=ns ? abs(K.py[q]-g.y) : abs(K.px[q]-g.x),along=ns ? abs(K.px[q]-g.x) : abs(K.py[q]-g.y);if(off<1 && along>55 && along<68)wings++;}}
                wp_check(wings==2*array_length(global.w3.gates_shut) && wings>=4 && global.w3.gate_vb==-1,"at every closed gate the two wings of the kit stand shut ("+string(wings)+" wings, "+string(array_length(global.w3.gates_shut))+" gates)");
                var rt=dwp_route(pl.x,pl.y);
                wp_check(!w3_blocked(rt.x,rt.y,20) && rt.len/(3*60)<DWP_CLOSE_SECONDS*.6,"the hint leads round the hall to the open gate; the walk fits into the closing time ("+string(round(rt.len))+" px)");
            }
            if(f>20 && s.phase=="closing")global.wp_move=wp_go_gate();
            if(s.phase=="arena" && !variable_global_exists("wp_sh")){global.wp_sh={arena_at:f,stage:0,t:f};wp_go_gate();}
            if(variable_global_exists("wp_sh")) {
                var w=global.wp_sh;global.wp_move=wp_go_gate();
                if(w.stage==0 && instance_exists(ObjectBossMonster)) {
                    var b=instance_find(ObjectBossMonster,0);
                    wp_check(f-w.arena_at>=140 && f-w.arena_at<=220,"the miniboss appears about 2.5 s after the hall is entered ("+string(f-w.arena_at)+" frames)");
                    wp_check(dwp_in_court(b.x,b.y) && !w3_blocked(b.x,b.y,40),"the miniboss stands free inside the hall");
                    wp_check(is_struct(b.boss_data) && !b.boss_data.main && global.boss_spawned[BOSS_SLOT_FINAL-1],"it is the miniboss of minute 25");
                    wp_check(pl.hp>=pl.max_hp-.01,"no damage on the way into the hall");
                    wp_check(global.wp_gv==0 && array_length(global.w3.gates_shut)>=2,"no gate closed while it was in view ("+string(array_length(global.w3.gates_shut))+" closed so far)");
                    boss_complete(b);global.gf_freeze_until=0;with(ObjectChest)instance_destroy();w.stage=1;w.t=f;
                }
                if(w.stage==1 && f>=w.t+20 && !instance_exists(ObjectBossMonster)) {
                    wp_check(s.phase=="arena" && global.round_seconds<DWP_T_BOSS,"the miniboss fell, the hall waits for minute 30 ("+s.phase+")");
                    with(ObjectChest)instance_destroy();
                    global.dwp_time_scale=16;w.stage=5;w.t=f; // the mist closes in fast motion from here
                }
                // the zone only closes before the boss wakes: wait for the last layer, then unlock minute 30
                if(w.stage==5 && (s.zone_r==s.zone_min || f>=w.t+420)){dwp_debug_skip("boss");w.stage=2;w.t=f;}
                if(w.stage==2 && instance_exists(ObjectBossMonster)) {
                    var b=global.active_boss;
                    wp_check(f-w.t>=140 && f-w.t<=220,"the final boss awakens about 2.5 s after the unlock ("+string(f-w.t)+" frames)");
                    wp_check(instance_exists(b) && variable_instance_exists(b,"dwp_final") && s.phase=="boss","the final boss started in the hall ("+s.phase+")");
                    wp_check(dwp_in_court(b.x,b.y) && !w3_blocked(b.x,b.y,60),"the final boss stands free inside the hall");
                    wp_check(is_struct(b.boss_data) && b.boss_data.main && b.boss_id=="hydra","the final boss of the sunken temple is the hydra (Boss-Design E4, part 3: "+b.boss_id+")");
                    b.x=s.ax0-300;w.stage=3;w.t=f;
                }
                if(w.stage==3 && f==w.t+3) {
                    var b=global.active_boss;
                    wp_check(instance_exists(b) && b.x>=s.ix0,"the boss stays in the hall (position clamp)");
                    wp_check(s.zone_r==s.zone_min && dwp_overgrown(200,200) && !dwp_overgrown(s.out_x,s.out_y) && !dwp_overgrown(s.cx,s.cy),"the mist lies over the sunken temple up to the hall, the hall and its gates stay clear");
                    var rm=DWP_ROUTE_MARGIN,clear_way=!dwp_overgrown(s.ax0-rm,s.ay0-rm) && !dwp_overgrown(s.ax1+rm,s.ay0-rm) && !dwp_overgrown(s.ax1+rm,s.ay1+rm) && !dwp_overgrown(s.ax0-rm,s.ay1+rm);
                    for(var i=0;i<array_length(s.gates);i++)if(dwp_overgrown(s.gates[i].ox,s.gates[i].oy))clear_way=false;
                    wp_check(clear_way,"with the mist at its last ring the way round the corners of the hall and the ground in front of every gate are still clear");
                    boss_complete(b);global.gf_freeze_until=0;w.stage=4;w.t=f;
                }
                if(w.stage==4 && f==w.t+2) {
                    wp_check(s.phase=="cleared" && s.clear_timer>8,"defeat of the final boss ends the level after the loot ("+s.phase+")");
                    with(ObjectChest)instance_destroy();s.clear_timer=.3;
                }
                if(w.stage==4 && f==w.t+40) {
                    wp_check(global.level_complete && global.game_over && s.phase=="done","level end screen is up");
                    wp_check(dwp_complete_title()=="VERSUNKENER TEMPEL BEZWUNGEN","the end screen names the sunken temple");
                    var labels=round_menu_labels();wp_check(labels[0]=="Naechstes Level" && savegame_state().cleared>=3,"the end screen offers the next level; level 3 counts as cleared ("+string(savegame_state().cleared)+")");
                    wp_common_checks(1800); // the gate of the run may lie behind the hall
                    global.wp_metrics.shrine={arrive:global.wp_t.arrive,zone:[s.zone_min,s.zone_max,s.zone_layers],sidesteps:variable_global_exists("wp_walk") ? global.wp_walk.sidesteps : 0};
                    global.game_over=false;global.game_paused=false;global.level_complete=false;
                    wp_next_case();
                }
            }
            if(f>3600){wp_check(false,"shrine case timed out in phase "+s.phase);wp_next_case();}
        } break;
        case "gen_wald":case "gen_tempel":case "gen_schrein":case "gen_nebelgrat":wp_gen_case(string_delete(name,1,4),f,pl);break;
        case "shrineway": {
            // The horde finds the gates of the hall (way field of the 3D level): an enemy behind the closed south wall
            // walks round it through the gate to the hero inside.
            if(f==4) {
                pl.x=1700;pl.y=2540;global.wp_e=population_spawn_enemy_base(1700,2800);
                wp_check(instance_exists(global.wp_e),"an enemy stands outside the south wall of the hall");
                if(instance_exists(global.wp_e)){global.wp_e.damage=0;global.wp_e.hp=999999;global.wp_e.max_hp=999999;}
                wp_check(w3_blocked(1700,2672,10) && !w3_blocked(2048,2672,10),"the wall between them is closed, the gate east of it is open");
                wp_check(global.w3_nav_on && s.built,"the way field of the level exists");
            }
            if(f>6) {
                var e=global.wp_e,inside=instance_exists(e) && dwp_in_court(e.x,e.y-6);
                if(inside || f>1500 || !instance_exists(e)) {
                    wp_check(inside,"the enemy walks round the wall through the gate into the hall (frame "+string(f)+(instance_exists(e) ? ", at "+string(round(e.x))+"/"+string(round(e.y)) : ", enemy gone")+")");
                    wp_check(global.w3.nav.builds>0,"the way field was built ("+string(global.w3.nav.builds)+" times)");
                    global.wp_metrics.shrineway={frames:f,builds:global.w3.nav.builds};
                    if(instance_exists(e))with(e)instance_destroy();
                    wp_next_case();
                }
            }
        } break;
        case "hydra": {
            // The hydra of the sunken temple (07.12.2026, scripts/hydra_boss, hydra_attacks, hydra_fx). Part 1: figure in the
            // pool of the hall, hit shapes, the camera, never drawn at random, the death. Part 2: the arena (the flood rises
            // round the half circle once the hero stands in it, the hero wades at most a step into it), the eight mechanics
            // in the catalog, a forced attack makes its hazards, a perfect dodge of the heavy bite, the chest in the arena.
            if(f==4) {
                var b=boss_spawn("hydra"),L=w3_level(),c=hydra_config();global.wp_hy=b;
                wp_check(instance_exists(b) && b.boss_id=="hydra" && b.v2_enabled && b.v2_kind=="hydra","the hydra spawns in the sunken temple as a main boss of its own kind");
                if(!instance_exists(b)){wp_next_case();break;}
                hydra_test_place(b);
                var H=b.hyd,alive=0;for(var i=0;i<array_length(H.necks);i++)if(H.necks[i].alive)alive++;
                wp_check(H.bx==L.boss[0] && H.by==L.boss[1] && b.x==H.bx && b.y==H.by && dwp_in_court(b.x,b.y),"its pool lies at the boss point of the hall");
                wp_check(alive==3 && array_length(H.necks)==5 && hydra_parts_data().steps==32 && sprite_get_number(spr_hydra_head_closed)==32,"three heads to start with (five necks prepared), heads in 32 directions");
                wp_check(b.dp.active && array_length(b.dp.shapes)==9 && combat_body_distance(b,b.dp.shapes[0][0],b.dp.shapes[0][1])==0,"heads and necks are hit shapes of the boss ("+string(array_length(b.dp.shapes))+")");
                var ok=true;for(var i=0;i<20;i++)if(boss_v2_pick(-1)=="hydra")ok=false;
                wp_check(ok && boss_test_level("hydra")==2 && boss_test_level("storm_warden")==-1,"the hydra is never drawn at random; the test mode takes it to level 3");
                wp_check(pl.y>H.by+c.pool[1] && !instance_exists(ObjectMonster),"the hero stands in front of the pool");
                wp_check(array_length(hydra_abilities())==8 && b.v2_unlocked==8 && array_length(boss_v2_definition("hydra").abilities)==8,"eight mechanics in the catalog of the hydra, all of them unlocked");
                global.wp_hy_haz=0;
            }
            if(f>4 && f<=420 && instance_exists(global.wp_hy) && variable_global_exists("bv2_hazards"))for(var i=0;i<array_length(global.bv2_hazards);i++){var h=global.bv2_hazards[i];if(h.owner==global.wp_hy.id && string_pos("hydra_",h.kind)==1){global.wp_hy_haz++;break;}}
            if(f==200) {
                var H=global.wp_hy.hyd,A=H.arena;
                wp_check(A.on && A.rise>=.99 && hydra_water_z(H)<=H.fz-13,"the hero in the half circle turns the arena on: the flood stands round it (rise "+string(A.rise)+")");
                // just past the wading edge: the edge holds him (far out, the current carries him in over time; boss suite)
                pl.x=A.cx;pl.y=A.cy+A.r+hydra_config().wade+20;pl.xprevious=pl.x;pl.yprevious=pl.y;
            }
            if(f==202) {
                var H=global.wp_hy.hyd,A=H.arena,c=hydra_config(),d=point_distance(A.cx,A.cy,pl.x,pl.y);
                wp_check(d<=A.r+c.wade+1,"the hero wades at most "+string(c.wade)+" px into the flood ("+string(round(d-A.r))+")");
                var M=hydra_mid(H);pl.x=M[0];pl.y=M[1];pl.xprevious=pl.x;pl.yprevious=pl.y;
                hydra_attack_begin(global.wp_hy,3);
                var n=0;for(var i=0;i<array_length(global.bv2_hazards);i++){var h=global.bv2_hazards[i];if(h.owner==global.wp_hy.id && h.kind=="hydra_geyser")n++;}
                wp_check(n>0 && is_struct(H.atk) && H.atk.key=="geyser" && array_length(H.fx)>0,"a forced geyser makes its hazard and its 3D bodies");
            }
            // the heavy bite: the hero dodges just before it lands, inside its line, and the bite counts as perfectly dodged;
            // the hero stands far south, so the head must stretch
            if(f==300){var H=global.wp_hy.hyd;pl.x=H.arena.cx;pl.y=H.arena.cy+H.arena.r*.65;pl.xprevious=pl.x;pl.yprevious=pl.y;hydra_attack_begin(global.wp_hy,6);global.wp_hy_bite=-1;for(var i=0;i<array_length(H.necks);i++){var a=H.necks[i].act;if(is_struct(a) && a.type=="bite")global.wp_hy_bite=i;}global.wp_hy_dodged=false;}
            if(f>300 && f<420 && !global.wp_hy_dodged && global.wp_hy_bite>=0){var H=global.wp_hy.hyd,a=H.necks[global.wp_hy_bite].act;if(is_struct(a) && H.clock>=a.ts-.05){pl.dodge_timer=.12;pl.dodge_direction=270;global.wp_hy_dodged=true;}}
            if(f>4 && !instance_exists(global.wp_hy) && !variable_global_exists("wp_hy_dead")){wp_check(false,"the hydra vanished early");wp_next_case();break;}
            if(f==100) {
                var b=global.wp_hy,H=b.hyd,c=hydra_config(),k=H.necks[1],C=hydra_curve(k,H.fz);
                wp_check(global.w3.fx==round(H.bx) && global.w3.fy==round(H.by+c.cam_dy),"the camera holds pool, necks and the ground in front of them ("+string(global.w3.fx)+"/"+string(global.w3.fy)+")");
                wp_check(abs(C[9]-k.hx)<.01 && abs(C[11]-(H.fz-k.hh))<.01 && C[2]>H.fz,"each neck runs from below the water up to its head");
                global.wp_hy_reach=0;global.wp_hy_hp=pl.hp;
            }
            if(f>100 && f<=420){var H=global.wp_hy.hyd;for(var i=0;i<array_length(H.necks);i++){var k=H.necks[i];if(k.alive)global.wp_hy_reach=max(global.wp_hy_reach,point_distance(k.rx,k.ry,k.hx,k.hy));}}
            if(f==420) {
                wp_check(global.wp_hy_reach>200,"a head stretches its neck far towards the hero ("+string(round(global.wp_hy_reach))+" px from its root)");
                wp_check(global.wp_hy_haz>0,"the hydra attacks on its own and with hazards of its own kind");
                wp_check(global.wp_hy_bite>=0 && global.wp_hy_dodged && global.wp_hy.hyd.perfect_n>0,"a dodge just before the heavy bite counts as perfect (stunned head, counter)");
                global.wp_hy.hp=0;global.wp_hy_dead=f;pl.hp=max(pl.hp,global.wp_hy_hp);
                var A=global.wp_hy.hyd.arena;pl.x=A.cx+170;pl.y=A.cy+60;pl.xprevious=pl.x;pl.yprevious=pl.y; // aside, so the hero does not open the chest at once
            }
            if(variable_global_exists("wp_hy_dead") && f==global.wp_hy_dead+60) {
                wp_check(instance_exists(global.wp_hy) && global.wp_hy.v2_dying && !global.wp_hy.dp.active,"the dying hydra is no target any more");
                var M=hydra_mid(global.wp_hy.hyd),ch=instance_nearest(M[0],M[1],ObjectChest);
                wp_check(instance_exists(ch) && point_distance(ch.x,ch.y,M[0],M[1]+30)<2,"the chest stands in the middle of the arena, not in the pool");
            }
            if(variable_global_exists("wp_hy_dead") && f==global.wp_hy_dead+300) {
                wp_check(!instance_exists(global.wp_hy),"after its death it is gone");
                wp_check(global.w3.fx==round(pl.x) && global.w3.fy==round(pl.y),"the camera is back on the hero");
                with(ObjectChest)instance_destroy();
                wp_next_case();
            }
        } break;
        case "zigzag": {
            // 5, 13: sideways and repeated changes of direction while the forest closes
            if(f==5){wp_begin_transition(12);global.wp_begin_frame=f;}
            if(f>8 && f<=1100) {
                var base=point_direction(pl.x,pl.y,s.out_x,s.out_y),seq=[90,180,-90,0,135,-135,90,-90,180,45,-45,180],k=((f-9) div 90) mod 12;
                global.wp_move=base+seq[k];
            }
            if(f>1100)global.wp_move=wp_go_gate();
            if(f>1100 && (global.wp_t.arrive>0 && f>global.wp_t.arrive+30 || f>2900)) {
                wp_common_checks(2900);
                global.wp_metrics.zigzag={arrive:global.wp_t.arrive,hits:global.wp_t.hits};
                wp_next_case();
            }
        } break;
        case "still": {
            // 6, 7: standing still gets dangerous, but only with warning and never at once
            if(f==5){wp_begin_transition(16);global.wp_begin_frame=f;}
            if(f>8 && f<=900)global.wp_move=-1;
            if(f==900) {
                var t=global.wp_t;
                wp_check(t.exposed_at>0,"the mist reaches a player who stands still (frame "+string(t.exposed_at)+")");
                wp_check(t.hits>0,"standing still costs health ("+string(t.hits)+" hits, "+string(round(t.dmg))+" damage)");
                wp_check(t.first_hit-t.exposed_at>=DWP_MIST_GRACE*60-8,"first hit comes after the grace ("+string(t.first_hit-t.exposed_at)+" frames)");
                wp_check(t.dmg<pl.max_hp*.9*max(1,(900-t.exposed_at)/600),"no burst of damage: below 90 % of the health per 10 s exposed ("+string(round(t.dmg))+" of "+string(pl.max_hp)+")");
                wp_check(array_length(global.bv2_hazards)==0,"the zone has no hazards to dodge: no thorn bursts, only the mist ("+string(array_length(global.bv2_hazards))+")");
            }
            if(f>900)global.wp_move=wp_go_gate();
            if(f>900 && (global.wp_t.arrive>0 && f>global.wp_t.arrive+30 || f>2700)) {
                wp_common_checks(2700);
                global.wp_metrics.still={arrive:global.wp_t.arrive,hits:global.wp_t.hits,dmg:global.wp_t.dmg,mist:s.mist_hits};
                wp_next_case();
            }
        } break;
        case "crowd": {
            // Temple court at minute 25 with the guardian (user order 29.11.2026: the horde grew without end and blocked the
            // way). Measured twice in the same court: 15 s with the old steady refill, then 20 s with the encounter rule.
            pl.hp=pl.max_hp;dev_cheats().god=true; // a level-1 hero dies to one hit of the guardian of minute 25: this case measures the horde, not survival
            if(f==5){for(var i=0;i<8;i++)global.boss_spawned[i]=true;global.boss_spawned[BOSS_SLOT_FINAL-1]=false;global.boss_spawned[BOSS_SLOT_FINAL]=false;global.round_seconds=DWP_T_TRANSITION-20;ObjectSpawner.population_timer=0;global.wp_begin_frame=999999;
                global.population_encounter_off=true;global.wp_crowd={old_alive:0,old_line:0,old_n:0,new_alive:0,new_line:0,new_n:0,new_max:0,near:1000000,last_id:0,spawned:0};}
            if(f==300){wp_begin_transition(16);global.boss_spawned[BOSS_SLOT_FINAL-1]=false;global.wp_begin_frame=f;} // the guardian is still to come
            if(f==330){pl.x=s.cx-200;pl.y=s.cy+120;}
            if(f>330 && variable_global_exists("wp_crowd")) {
                var cw=global.wp_crowd,gb=instance_exists(ObjectBossMonster) ? instance_find(ObjectBossMonster,0) : noone,alive=0,line=0,top=cw.last_id,fresh=f>1230;
                with(ObjectMonster) {
                    if(hp<=0)continue;
                    alive++;
                    var dl=instance_exists(gb) ? boss_point_segment_distance(x,y,pl.x,pl.y,gb.x,gb.y) : 1000000;
                    if(dl<110)line++;
                    if(id>cw.last_id){top=max(top,id);if(fresh && instance_exists(gb)){cw.spawned++;cw.near=min(cw.near,dl);}}
                }
                cw.last_id=top;
                if(f>=700 && f<1230 && (f mod 10)==0){cw.old_alive+=alive;cw.old_line+=line;cw.old_n++;}
                if(f==1230) {
                    wp_check(instance_exists(gb),"the guardian stands in the court");
                    global.population_encounter_off=false;with(ObjectMonster)instance_destroy(); // same court, now with the rule
                    ObjectSpawner.population_timer=0;
                }
                if(f>=1250){cw.new_max=max(cw.new_max,alive);if((f mod 10)==0){cw.new_alive+=alive;cw.new_line+=line;cw.new_n++;}}
                if(f==2450) {
                    var oa=cw.old_alive/max(1,cw.old_n),ol=cw.old_line/max(1,cw.old_n),na=cw.new_alive/max(1,cw.new_n),nline=cw.new_line/max(1,cw.new_n),pw=variable_global_exists("population_wave") ? global.population_wave : {cap:-1,waves:0};
                    wp_check(oa>=60,"old refill: the court fills up ("+string(round(oa))+" enemies alive on average, "+string_format(ol,1,1)+" on the line to the guardian)");
                    wp_check(pw.cap>0 && cw.new_max<=pw.cap,"with the rule never more enemies than the cap ("+string(cw.new_max)+" of "+string(pw.cap)+")");
                    wp_check(na<oa*.5,"with the rule less than half of the old horde ("+string(round(na))+" against "+string(round(oa))+")");
                    wp_check(pw.waves>=1 && cw.spawned>0,"enemies still come, in waves ("+string(pw.waves)+" waves, "+string(cw.spawned)+" enemies)");
                    wp_check(cw.near>=DWP_WAVE_CLEAR-10,"no enemy appears on the line between the player and the guardian (nearest "+string(round(cw.near))+" px)");
                    wp_check(nline<=max(1,ol*.5),"the way to the guardian is clearer than before ("+string_format(nline,1,1)+" against "+string_format(ol,1,1)+" enemies on the line)");
                    global.wp_metrics.crowd={old_alive:oa,old_line:ol,new_alive:na,new_line:nline,new_max:cw.new_max,cap:pw.cap,waves:pw.waves,nearest_spawn:cw.near};
                    wp_next_case();
                }
            }
        } break;
    }
}

// ---------------- K73: generated maps ----------------
/// Can the hero walk from where he stands to the free ground nearest to (_x, _y) (way field of the level)?
function wp_gen_reach(_pl,_x,_y) {
    var q=wp_w3_free_in([_x-110,_y-110,_x+110,_y+110]);if(!is_array(q))return false;
    return wp_w3_reach(_pl.x,_pl.y-6,q[0],q[1],-1);
}
/// The way points of a generated map: outside every gate of the boss place, every event, the way down, the places.
function wp_gen_targets(_L) {
    var G=_L.gen,T=[];
    for(var i=0;i<array_length(_L.gates);i++){var g=_L.gates[i];array_push(T,["gate "+g[3],g[0]+(g[3]=="W" ? -200 : (g[3]=="O" ? 200 : 0)),g[1]+(g[3]=="N" ? -200 : (g[3]=="S" ? 200 : 0))]);}
    for(var i=0;i<array_length(G.events);i++)array_push(T,[G.events[i].kind,G.events[i].x,G.events[i].y]);
    if(is_array(G.portal))array_push(T,["portal",G.portal[0],G.portal[1]+60]);
    for(var i=0;i<array_length(G.sites);i++)array_push(T,["site",G.sites[i][0],G.sites[i][1]+90]);
    return T;
}
/// A map built without drawing it (another seed): its walls and islands rasterised into cells of 64 with the margin
/// of a foot, flooded from the start; the names of the way points it cannot reach.
function wp_gen_flood(_L) {
    var C=64,n=ceil(_L.size/C),B=array_create(n*n,false),w=_L.walk,pad=24;
    for(var r=0;r<n;r++)for(var c=0;c<n;c++){var mx=(c+.5)*C,my=(r+.5)*C;if(mx<w[0]+pad || my<w[1]+pad || mx>w[2]-pad || my>w[3]-pad)B[r*n+c]=true;}
    for(var i=0;i<array_length(_L.boxes);i++){var e=_L.boxes[i];
        for(var r=max(0,floor((e[1]-pad)/C));r<=min(n-1,floor((e[3]+pad)/C));r++)for(var c=max(0,floor((e[0]-pad)/C));c<=min(n-1,floor((e[2]+pad)/C));c++){var mx=(c+.5)*C,my=(r+.5)*C;if(mx>e[0]-pad && mx<e[2]+pad && my>e[1]-pad && my<e[3]+pad)B[r*n+c]=true;}}
    for(var i=0;i<array_length(_L.circles);i++){var e=_L.circles[i],rr=e[2]+pad;
        for(var r=max(0,floor((e[1]-rr)/C));r<=min(n-1,floor((e[1]+rr)/C));r++)for(var c=max(0,floor((e[0]-rr)/C));c<=min(n-1,floor((e[0]+rr)/C));c++)if(point_distance((c+.5)*C,(r+.5)*C,e[0],e[1])<rr)B[r*n+c]=true;}
    var seen=array_create(n*n,false),s=floor(_L.start[1]/C)*n+floor(_L.start[0]/C),q=[s],qi=0;seen[s]=true;
    while(qi<array_length(q)){var k=q[qi];qi++;var c=k mod n,r=k div n;
        if(c>0 && !seen[k-1] && !B[k-1]){seen[k-1]=true;array_push(q,k-1);}
        if(c<n-1 && !seen[k+1] && !B[k+1]){seen[k+1]=true;array_push(q,k+1);}
        if(r>0 && !seen[k-n] && !B[k-n]){seen[k-n]=true;array_push(q,k-n);}
        if(r<n-1 && !seen[k+n] && !B[k+n]){seen[k+n]=true;array_push(q,k+n);}}
    var T=wp_gen_targets(_L),bad=[];
    for(var i=0;i<array_length(T);i++) { // reached when a seen cell lies within 110 of the point
        var ok=false,tc=floor(T[i][1]/C),tr=floor(T[i][2]/C);
        for(var r=max(0,tr-2);r<=min(n-1,tr+2) && !ok;r++)for(var c=max(0,tc-2);c<=min(n-1,tc+2);c++)if(seen[r*n+c]){ok=true;break;}
        if(!ok)array_push(bad,T[i][0]);
    }
    return bad;
}
/// K73 (user 17.12.2026): a generated map of the world _key, its ways, an arena, a wave circle and the way down to
/// stage 2. The last world also builds 20 maps per world without drawing them and floods each.
function wp_gen_case(_key,_f,_pl) {
    if(_f==3 && echoice_active())echoice_take(0); // no choice of an element left open by the case before
    if(_f==4) {
        var L=w3_level(),K=global.w3.kit,G=L.gen;
        wp_check(w3g_on() && L.key==_key && L.size==W3G_SIZE && room_width>=W3G_SIZE,_key+": the map is generated for this run ("+L.key+", "+string(L.size)+")");
        wp_check(is_struct(K) && K.n>900,_key+": the kit stands on it ("+(is_struct(K) ? string(K.n) : "no kit")+" pieces)");
        wp_check(point_distance(_pl.x,_pl.y,L.start[0],L.start[1])<2 && !w3_blocked(_pl.x,_pl.y,24),_key+": the hero starts on free ground at the start of the map");
        var na=0,nw=0;for(var i=0;i<array_length(G.events);i++){if(G.events[i].kind=="arena")na++;else nw++;}
        wp_check(na==2 && nw==2 && is_array(G.portal) && array_length(G.sites)>=12,_key+": two arenas, two wave circles, the way down and the places ("+string(na)+"/"+string(nw)+", "+string(array_length(G.sites))+" places)");
        var a=L.arena;wp_check(a[0]>=G.block[0] && a[2]<=G.block[2] && a[3]<=W3G_Z && w3_floor_z((a[0]+a[2])*.5,(a[1]+a[3])*.5)==-a[4],_key+": the boss place of the floor plan stands in the boss zone (top row)");
        global.wp_gen={arena:-1,wave:-1,seed:G.seed};
    }
    if(_f==5)global.wp_shot="gen-"+_key+"-start";
    if(_f==6) { // from the start to every gate of the boss place, every event, the way down and every place of the run
        var T=wp_gen_targets(w3_level()),bad=[];
        for(var i=0;i<array_length(T);i++)if(!wp_gen_reach(_pl,T[i][1],T[i][2]))array_push(bad,T[i][0]);
        wp_check(array_length(bad)==0,_key+": every goal of the map can be walked to from the start ("+string(array_length(T)-array_length(bad))+"/"+string(array_length(T))+(array_length(bad)>0 ? ", not: "+string(bad) : "")+")");
        var p=run_progress();wp_check(p.placed && array_length(p.pois)>=12,_key+": the places of the run lie on the clearings of the map ("+string(array_length(p.pois))+")");
    }
    if(_f==7){var L=w3_level();for(var i=0;i<array_length(L.gates);i++)if(L.gates[i][3]=="S"){_pl.x=L.gates[i][0];_pl.y=L.gates[i][1]+260;}}
    if(_f==10)global.wp_shot="gen-"+_key+"-boss";
    if(_f==12){var M=mev_state();for(var i=0;i<array_length(M.list);i++)if(M.list[i].kind=="arena"){global.wp_gen.arena=i;break;}
        if(global.wp_gen.arena<0){wp_check(false,_key+": the map has an arena to fight in");wp_next_case();return;}
        var e=M.list[global.wp_gen.arena];_pl.x=e.x;_pl.y=e.y+60;}
    if(_f==15) {
        var e=mev_state().list[global.wp_gen.arena],b=e.boss,enc=population_encounter();
        wp_check(e.state=="fight" && instance_exists(b) && b.mev_arena && e.shut,_key+": standing in the arena wakes its guardian and shuts the door ("+e.state+(instance_exists(b) ? ", "+b.boss_id : "")+")");
        wp_check(is_struct(enc) && enc.share==0,_key+": no horde comes while the guardian fights");
        var ox=e.x+lengthdir_x(e.r+150,e.door),oy=e.y+lengthdir_y(e.r+150,e.door);
        wp_check(!wp_gen_reach(_pl,ox,oy),_key+": the shut door keeps the hero in");
        global.wp_shot="gen-"+_key+"-arena";
    }
    if(_f==16){var b=mev_state().list[global.wp_gen.arena].boss;if(instance_exists(b)){boss_complete(b);global.gf_freeze_until=0;}} // K76: the short stop of the kill would hold the next frames
    if(_f==19) {
        var e=mev_state().list[global.wp_gen.arena],orb=false;with(ObjectElementParticle)if(elem_orb && elem_choice)orb=true;
        var ox=e.x+lengthdir_x(e.r+150,e.door),oy=e.y+lengthdir_y(e.r+150,e.door);
        wp_check(e.state=="done" && !e.shut && wp_gen_reach(_pl,ox,oy) && mev_done("arena")==1,_key+": the fall of the guardian opens the door ("+e.state+")");
        wp_check(orb,_key+": the guardian leaves an orb with a choice of three elements");
        with(ObjectElementParticle)instance_destroy();with(ObjectChest)instance_destroy();
        var M=mev_state();for(var i=0;i<array_length(M.list);i++)if(M.list[i].kind=="wave"){global.wp_gen.wave=i;break;}
        if(global.wp_gen.wave<0){wp_check(false,_key+": the map has a wave circle");wp_next_case();return;}
        var w=M.list[global.wp_gen.wave];_pl.x=w.x;_pl.y=w.y+40;
    }
    if(_f>=21 && _f<65) {
        var e=mev_state().list[global.wp_gen.wave];
        if(_f==21)wp_check(e.state=="run" && array_length(e.live)>0,_key+": standing in the wave circle calls the first wave ("+string(array_length(e.live))+" enemies)");
        if(_f==22)global.wp_shot="gen-"+_key+"-wave";
        if(_f>=23)for(var i=0;i<array_length(e.live);i++)if(instance_exists(e.live[i]))with(e.live[i])instance_destroy();
        if(_f==64){var orb=echoice_active();with(ObjectElementParticle)if(elem_orb && elem_choice)orb=true; // the hero in the circle may have taken it already
            if(echoice_active())echoice_take(0); // the choice pauses the run: take the first element
            wp_check(e.state=="done" && e.wave==3 && mev_done("wave")==1 && orb,_key+": after three waves the circle is held and leaves an orb with a choice ("+e.state+", wave "+string(e.wave)+")");
            with(ObjectElementParticle)instance_destroy();
            var p=run_progress();for(var i=0;i<array_length(p.goals);i++)p.goals[i].done=true;}
    }
    if(_f==67) {
        var M=mev_state();
        wp_check(M.portal_open,_key+": the way down opens once both tasks of the stage are done");
        _pl.x=M.portal.x;_pl.y=M.portal.y+10;
    }
    if(_f==69)global.wp_shot="gen-"+_key+"-portal";
    if(_f==160) {
        var L=w3_level();
        wp_check(w3g_stage()==2 && w3g_on() && L.gen.stage==2 && L.gen.seed==global.wp_gen.seed,_key+": standing in the way down leads to stage 2, a new map of the same run (stage "+string(w3g_stage())+")");
        wp_check(point_distance(_pl.x,_pl.y,L.start[0],L.start[1])<2 && !instance_exists(ObjectMonster) && abs(w3g_stage_factor()-1.2)<.001,_key+": the hero starts on the new map without the enemies of the old one; enemies are stronger there");
        global.wp_metrics[$ "gen_"+_key]={pieces:global.w3.kit.n,circles:array_length(L.circles),boxes:array_length(L.boxes),sites:array_length(L.gen.sites)};
    }
    if(_f==164) {
        var T=wp_gen_targets(w3_level()),bad=[];
        for(var i=0;i<array_length(T);i++)if(!wp_gen_reach(_pl,T[i][1],T[i][2]))array_push(bad,T[i][0]);
        wp_check(array_length(bad)==0,_key+": on stage 2 too every goal can be walked to ("+string(array_length(T)-array_length(bad))+"/"+string(array_length(T))+(array_length(bad)>0 ? ", not: "+string(bad) : "")+")");
        world_map_open();
    }
    if(_f==167)global.wp_shot="gen-"+_key+"-map";
    if(_f==170) {
        if(world_map_active())world_map_close();
        if(_key!="nebelgrat"){wp_next_case();return;}
        global.wp_gen.many={i:0,bad:[],n:0,us:0};
    }
    if(_f>170 && _key=="nebelgrat") { // 20 maps per world without drawing them, one a frame
        var S=global.wp_gen.many,keys=["wald","tempel","schrein","nebelgrat"];
        if(S.i<80) {
            var keep=global.w3g_seed_override,t0=get_timer();global.w3g_seed_override=20000+S.i*7919;
            var L=w3g_world(keys[S.i div 20]);global.w3g_seed_override=keep;S.us=max(S.us,get_timer()-t0);
            var bad=wp_gen_flood(L),G=L.gen,na=0,nw=0;S.n++;for(var j=0;j<array_length(G.events);j++){if(G.events[j].kind=="arena")na++;else nw++;}
            if(na<2 || nw<2 || !is_array(G.portal))array_push(bad,"events "+string(na)+"/"+string(nw)+(is_array(G.portal) ? "" : ", no way down"));
            if(array_length(bad)>0)array_push(S.bad,keys[S.i div 20]+" "+string(20000+S.i*7919)+": "+string(bad));
            S.i++;
        } else {
            wp_check(array_length(S.bad)==0,"80 generated maps (20 per world): two arenas, two wave circles and the way down on each, every goal can be walked to from the start ("+string(S.n-array_length(S.bad))+"/"+string(S.n)+(array_length(S.bad)>0 ? "; "+string(S.bad[0]) : "")+")");
            global.wp_metrics.gen_many={maps:S.n,failed:array_length(S.bad),slowest_ms:S.us/1000};
            wp_next_case();
        }
    }
}
