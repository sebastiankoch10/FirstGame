/// Run progress (user order 29.11.2026, menus and map of Codex: FirstGame_ArtPack/ui/menu_style_tests_2026-11/).
/// - Run totals for the status page and the world map: spell and auto damage, auto hits, triggers, healing, hits taken.
/// - Places of interest that lie elsewhere in every run (seeded, stable within the run): two hidden chests, a ruin and an
///   elite guard. A place is found when the player comes close; only found places are marked on the map.
/// - Two optional goals per run with a reward on completion.
/// - The explored part of the map (cells of RP_CELL px around the player).
/// All rules, counts and rewards are new, untested placeholder values (docs/Design/Progression & Builds.md).
#macro RP_CELL 160
function run_progress_config() {
    // Places of a run since 01.12.2026 (user: "auf der ganzen Map irgendwas zu erkunden ... schlag du eine Zahl vor"):
    // twelve, one in each of 4 x 3 regions of the map, of seven kinds. Ruin, altar on a clearing, spring, shrine and camp
    // are explored by standing in them (ruin_radius, ruin_seconds); the kinds are templates for further maps.
    static c={reveal:520,discover:380,margin:320,start_gap:700,gap:420,chests:2,ruins:2,guards:2,altars:2,springs:1,shrines:1,camps:2,regions:[4,3],
        ruin_radius:95,ruin_seconds:1.5,ruin_particles:8,guard_escorts:3,clearing:150,
        altar_seconds:60,altar_haste:.3,altar_move:.2,shrine_particles:16,
        goals:2,goal_xp:600,kill_goal:400,particle_goal:300}; // goal_xp: experience of the account for a goal (a run gives no talent points since 30.11.2026)
    return c;
}
/// Off in test builds (the suites keep their fixed worlds), in boss tests, free scenes and review scenarios;
/// on in the real game and in "Run ab Minute X". Tests switch it on with global.run_progress_force.
function run_progress_enabled() {
    if(variable_global_exists("run_progress_force") && global.run_progress_force)return true;
    if(game_project_name!="FirstGame" || review_active())return false;
    if(variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active)return variable_struct_exists(global.boss_test,"run") && global.boss_test.run;
    return true;
}
function run_progress_reset() {
    global.run_totals={spell_damage:0,auto_damage:0,auto_hits:0,casts:0,healing:0,hits_taken:0,particles:0};
    // no draw from the game's random generator: seeded test runs stay exactly as they were
    var seed=floor(abs(current_time*7919+get_timer() div 1000)) mod 2147483646+1;
    if(variable_global_exists("boss_test_pending") && is_struct(global.boss_test_pending) && variable_struct_exists(global.boss_test_pending,"seed"))seed=floor(abs(global.boss_test_pending.seed)) mod 2147483646+1;
    global.run_progress={seed:seed,rng:seed,placed:false,pois:[],goals:[],explored:[],cols:0,rows:0,reveal_t:0,room:-1};
    global.run_blessing_until=0; // blessing of an altar (run_progress_explored)
}
function run_progress() {if(!variable_global_exists("run_progress"))run_progress_reset();return global.run_progress;}
function run_totals() {if(!variable_global_exists("run_totals"))run_progress_reset();return global.run_totals;}
/// Seeded random number in [0, 1) of this run (its own generator, the game's stays untouched).
function run_progress_rand() {var p=run_progress();p.rng=(p.rng*48271) mod 2147483647;return p.rng/2147483647;}

// ---------------------------------------------------------------- totals (hooks)
function run_progress_damage(_sid,_amount,_hit) {
    var t=run_totals();
    if(_sid>0)t.spell_damage+=_amount;
    else {t.auto_damage+=_amount;if(_hit)t.auto_hits++;}
}
function run_progress_total_damage() {var t=run_totals();return t.spell_damage+t.auto_damage;}

// ---------------------------------------------------------------- places of interest
/// Free spot for a place: inside the room, off scenery and away from the start and from the other places.
function run_progress_spot_free(_x,_y) {
    if(room==Room1) {
        if(dwp_point_blocked(_x,_y,40))return false;
        var ok=true;
        // trees do not count since 01.12.2026: a place clears its own glade, so the same seed finds the same spots again
        with(ObjectMasterScenery)if(ok && master_prop>=8 && master_prop<=10 && point_distance(x,y,_x,_y)<120)ok=false;
        return ok;
    }
    if(w3_on()) { // 3D level: clear of walls, pillars and gates, and never in or at the hall of the bosses
        var a=w3_level().arena;
        return !w3_blocked(_x,_y,100) && !point_in_rectangle(_x,_y,a[0]-200,a[1]-200,a[2]+200,a[3]+200);
    }
    return true;
}
/// A ruin from the scenery kit of the level (user order 29.11.2026: own graphics, usable in every level). The level
/// definition names the pieces in poi_kit {floor, pillar, wall, light} as frames of its scenery object; a level without
/// a kit keeps the drawn mark of run_progress_world_draw. Built once at placement, far from the player; a piece that
/// would stand inside other scenery is left out. The middle stays free to walk in.
/// Places that are explored by standing in them (ruin, altar, spring, shrine, camp).
function run_progress_explore_kind(_kind) {return _kind=="ruin" || _kind=="altar" || _kind=="spring" || _kind=="shrine" || _kind=="camp";}
function run_progress_build_ruin(_o) {
    var d=level_def();if(!variable_struct_exists(d,"poi_kit") || !layer_exists("MasterScenery"))return false;
    var kit=d.poi_kit,pieces=[[kit.floor,0,8,1.1,false],[kit.floor,-58,30,.9,true],[kit.floor,52,-22,.95,false],
        [kit.pillar,-78,-6,1.15,false],[kit.pillar,82,2,1.0,true],[kit.wall,4,-64,1.0,run_progress_rand()<.5],[kit.light,-34,-40,.9,false]];
    // the other places of 01.12.2026 from the same kit (placeholders until the user's own designs); the trees around them
    // give way to a clearing
    switch(_o.kind) {
        case "altar":pieces=[[kit.floor,0,10,1.2,false],[kit.floor,-46,26,.85,true],[kit.light,-46,-18,.9,false],[kit.light,46,-18,.9,true]];break;
        case "spring":pieces=[[kit.floor,-62,16,.8,false],[kit.floor,64,4,.8,true],[kit.pillar,-70,-30,.8,false]];break;
        case "shrine":pieces=[[kit.floor,0,8,1.1,false],[kit.pillar,0,-62,1.0,false],[kit.pillar,-58,30,.95,true],[kit.pillar,58,30,.95,false]];break;
        case "camp":pieces=[[kit.floor,0,10,1.0,false],[kit.floor,44,28,.8,true],[kit.light,0,-8,1.0,false]];break;
    }
    if(_o.kind!="ruin"){with(ObjectMasterScenery)if(master_prop<4 && point_distance(x,y,_o.x,_o.y)<run_progress_config().clearing)instance_destroy();if(instance_exists(ObjectMasterWorld))ObjectMasterWorld.master_cull_x=-100000;} // the world renderer rebuilds its lists
    for(var i=0;i<array_length(pieces);i++) {
        var q=pieces[i],px=_o.x+q[1],py=_o.y+q[2];
        if(q[0]!=kit.floor && scenery_point_blocked(px,py-6,18))continue;
        var e=instance_create_layer(px,py,"MasterScenery",ObjectMasterScenery,{image_index:q[0],image_xscale:q[4] ? -q[3] : q[3],image_yscale:q[3]});
        e.rp_owned=true;
    }
    _o.built=true;return true;
}
/// 3D level: a place stands as the piece Codex designed for its kind (kit.json "sites": fundort_ruine, _altar, _quelle,
/// _schrein, _lager), with the lights and flames of its markers and its islands that block feet (the middle stays
/// free, the hero explores it standing there). A kit without such a piece builds the place from pieces of the level
/// instead: [piece, dx, dy, turn, scale, origin over the floor, radius that blocks, scale of the height]; fire bowls
/// and candles get flame and light, blossoms and corals their glow. Built once per loaded level (the kit is loaded
/// with the room).
function run_progress_w3_build() {
    if(!w3_on() || global.w3.places)return;
    var K=global.w3.kit;
    if(is_struct(K) && variable_struct_names_count(K.sites)>0){run_progress_w3_sites(K);return;}
    static sets={
        ruin:[["saeule_bruch_hoch",-70,-30,0,.51,0,16,.97],["saeule_bruch",74,-12,60,.48,0,16,.95],["saeule_bruch_hoch",8,-84,140,.51,0,16,.77],["saeulen_trommel",34,46,35,.74,0,18,1],["geroell",-44,36,0,.85,-.4,0],["geroell",52,-56,120,.8,-.4,0],["kiesel",-8,60,40,.82,-.4,0]],
        altar:[["altar",0,-16,0,1,0,40],["kerzengruppe",-50,-10,0,.65,-56.2,0],["kerzengruppe",50,-10,180,.65,-56.2,0],["muscheln",-84,22,20,.85,-.4,0],["kiesel",86,26,70,.8,-.4,0]],
        spring:[["bluete_mittel",-58,-18,0,.88,-.4,0],["bluete_mittel",46,34,110,.88,-.4,0],["bluete_klein",40,-42,90,.85,-.4,0],["bluete_klein",-26,50,200,.77,-.4,0],["bluete_klein",-6,-62,30,.76,-.4,0],["koralle_mittel",66,-6,0,.94,-.4,0],["koralle_mittel",-66,24,150,.86,-.4,0],["schilf",78,28,0,.87,-.4,0],["schilf",-80,-4,70,.79,-.4,0],["wasserpflanze",12,70,0,.97,-.4,0],["muscheln",-40,-52,30,.85,-.4,0]],
        shrine:[["waechterstatue",0,-44,0,1,0,26],["feuerschale",-70,10,0,.86,0,18,1],["feuerschale",70,10,0,.86,0,18,1],["kiesel",-30,44,0,.82,-.4,0],["geroell",38,50,90,.8,-.4,0]],
        camp:[["teppich_ende",0,16,0,.9,-.9,0],["feuerschale",0,-44,0,.86,0,18,1],["saeulen_trommel",-64,4,80,.74,0,18,1],["saeulen_trommel",62,-10,20,.74,0,18,1],["kiesel",52,40,0,.85,-.4,0],["geroell",-34,58,60,.8,-.4,0]]};
    var W=global.w3,p=run_progress();W.places=true;
    for(var i=0;i<array_length(p.pois);i++) {
        var o=p.pois[i];if(!variable_struct_exists(sets,o.kind))continue;
        var S=sets[$ o.kind],lit=false;
        for(var j=0;j<array_length(S);j++) {
            var q=S[j],px=o.x+q[1],py=o.y+q[2],sz=array_length(q)>7 ? q[7] : q[4];
            if(!w3_kit_add(q[0],px,py,q[3],q[4],q[5],q[6],sz))continue;
            if(q[0]=="feuerschale"){w3_place_fire(0,px,py,60*sz+3.8,lit ? -1 : o.x);lit=true;} // one light per place, in its middle: two bowls side by side would glare
            else if(q[0]=="kerzengruppe") { // three candles of different height, as the marker of the piece has them
                var h=-q[5],m=q[3]==180 ? -1 : 1;
                array_push(W.lights,[1,px,py,h+10.8]);
                w3_pix_flame_add(1,px+5.6*m,py,h+12);w3_pix_flame_add(1,px-2.8*m,py-4.9*m,h+8.5);w3_pix_flame_add(1,px-2.8*m,py+4.8*m,h+12);
            }
            else if(q[0]=="bluete_mittel" || q[0]=="bluete_klein")array_push(W.lights,[4,px,py,9]);
            else if(q[0]=="koralle_mittel")array_push(W.lights,[3,px,py,9]);
        }
        o.built=true;
    }
}
/// The places of a run as the designed pieces of the kit (run_progress_w3_build): one light at the middle of the
/// markers of a piece, a flame at each flame marker (with embers in a fire bowl).
function run_progress_w3_sites(_K) {
    var W=global.w3,p=run_progress();W.places=true;
    for(var i=0;i<array_length(p.pois);i++) {
        var o=p.pois[i];if(!variable_struct_exists(_K.sites,o.kind))continue;
        var nm=_K.sites[$ o.kind];if(!w3_kit_add(nm,o.x,o.y))continue;
        var pc=_K.idx[$ nm],M=_K.marks[pc],I=_K.isles[pc],n=array_length(M),lx=0,ly=0,lh=0;
        for(var j=0;j<n;j++) {
            var m=M[j];lx+=m[2]/n;ly+=m[3]/n;lh+=m[4]/n;
            if(m[1]==0)array_push(W.bowls,[o.x+m[2],o.y+m[3],m[4]]);
            if(m[1]>=0)w3_pix_flame_add(m[1],o.x+m[2],o.y+m[3],m[4]);
        }
        if(n>0)array_push(W.lights,[M[0][0],o.x+lx,o.y+ly,lh]);
        for(var j=0;j<array_length(I);j++)w3_block_add(o.x+I[j][0],o.y+I[j][1],I[j][2]);
        o.built=true;
    }
}
function run_progress_place() {
    var p=run_progress(),c=run_progress_config(),pl=ObjectPlayer,kinds=[];
    p.placed=true;p.room=room;p.pois=[];
    p.cols=ceil(room_width/RP_CELL);p.rows=ceil(room_height/RP_CELL);p.explored=array_create(p.cols*p.rows,false);
    repeat(c.chests)array_push(kinds,"chest");repeat(c.ruins)array_push(kinds,"ruin");repeat(c.guards)array_push(kinds,"guard");
    repeat(c.altars)array_push(kinds,"altar");repeat(c.springs)array_push(kinds,"spring");repeat(c.shrines)array_push(kinds,"shrine");repeat(c.camps)array_push(kinds,"camp");
    // one place per region of the map (4 x 3), the kinds shuffled with the run's own generator: something everywhere
    for(var k=array_length(kinds)-1;k>0;k--){var j=floor(run_progress_rand()*(k+1)),tk=kinds[k];kinds[k]=kinds[j];kinds[j]=tk;}
    var rc=c.regions[0],rr=c.regions[1],rw=(room_width-2*c.margin)/rc,rh=(room_height-2*c.margin)/rr;
    for(var k=0;k<array_length(kinds);k++) {
        var reg=k mod (rc*rr),gx=c.margin+(reg mod rc)*rw,gy=c.margin+(reg div rc)*rh;
        for(var tries=0;tries<500;tries++) {
            var wide=tries>=250,xx=wide ? c.margin+run_progress_rand()*(room_width-2*c.margin) : gx+run_progress_rand()*rw,yy=wide ? c.margin+run_progress_rand()*(room_height-2*c.margin) : gy+run_progress_rand()*rh; // a full region lets the place move elsewhere
            if(point_distance(xx,yy,pl.x,pl.y)<c.start_gap)continue;
            var near=false;for(var j=0;j<array_length(p.pois);j++)if(point_distance(xx,yy,p.pois[j].x,p.pois[j].y)<c.gap)near=true;
            if(near || !run_progress_spot_free(xx,yy))continue;
            array_push(p.pois,{kind:kinds[k],x:round(xx),y:round(yy),found:false,done:false,t:0,inst:noone,built:false});
            if(run_progress_explore_kind(kinds[k]))run_progress_build_ruin(p.pois[array_length(p.pois)-1]);
            break;
        }
    }
    run_progress_pick_goals();
}
/// Two goals of the run, drawn from the pool with the run's own generator.
function run_progress_pick_goals() {
    var p=run_progress(),c=run_progress_config(),pool=[
        {id:"guard",text:"Besiege die Elite-Wache.",target:1},
        {id:"chest",text:"Oeffne eine verborgene Truhe.",target:1},
        {id:"ruin",text:"Erkunde eine Ruine.",target:1},
        {id:"explore",text:"Erkunde vier Orte (Ruine, Altar, Quelle, Schrein, Lager).",target:4},
        {id:"kills",text:"Besiege "+string(c.kill_goal)+" Monster.",target:c.kill_goal},
        {id:"particles",text:"Sammle "+string(c.particle_goal)+" Elementarpartikel.",target:c.particle_goal}];
    p.goals=[];
    while(array_length(p.goals)<c.goals && array_length(pool)>0) {
        var i=min(array_length(pool)-1,floor(run_progress_rand()*array_length(pool)));
        var g=pool[i];g.progress=0;g.done=false;array_push(p.goals,g);array_delete(pool,i,1);
    }
}
function run_progress_goal_value(_id) {
    var p=run_progress(),n=0;
    switch(_id) {
        case "kills":return global.run_kills;
        case "particles":return run_totals().particles;
        case "explore":for(var i=0;i<array_length(p.pois);i++)if(run_progress_explore_kind(p.pois[i].kind) && p.pois[i].done)n++;return n;
        default:for(var i=0;i<array_length(p.pois);i++)if(p.pois[i].kind==_id && p.pois[i].done)n++;return n;
    }
}
function run_progress_step(_dt) {
    if(!run_progress_enabled() || !global.round_active || global.game_paused || !instance_exists(ObjectPlayer) || !level_actor_room())return;
    var p=run_progress(),c=run_progress_config(),pl=ObjectPlayer;
    if(!p.placed || p.room!=room)run_progress_place();
    run_progress_w3_build();
    // explored cells
    p.reveal_t-=_dt;
    if(p.reveal_t<=0) {
        p.reveal_t=.25;var r=c.reveal,c0=max(0,floor((pl.x-r)/RP_CELL)),c1=min(p.cols-1,floor((pl.x+r)/RP_CELL)),r0=max(0,floor((pl.y-r)/RP_CELL)),r1=min(p.rows-1,floor((pl.y+r)/RP_CELL));
        for(var yy=r0;yy<=r1;yy++)for(var xx=c0;xx<=c1;xx++)if(point_distance(pl.x,pl.y,(xx+.5)*RP_CELL,(yy+.5)*RP_CELL)<=r)p.explored[yy*p.cols+xx]=true;
    }
    for(var i=0;i<array_length(p.pois);i++) {
        var o=p.pois[i],d=point_distance(pl.x,pl.y,o.x,o.y);
        if(!o.found && d<=c.discover) {
            o.found=true;
            switch(o.kind) {
                case "chest":o.inst=instance_create_layer(o.x,o.y,"Instances",ObjectChest);feedback_toast_add("Verborgene Truhe entdeckt",make_color_rgb(238,207,133));break;
                case "ruin":feedback_toast_add("Ruine entdeckt: betritt sie, um sie zu erkunden",make_color_rgb(198,206,214));break;
                case "altar":feedback_toast_add("Lichtung mit Altar: tritt heran fuer einen Segen",make_color_rgb(200,230,255));break;
                case "spring":feedback_toast_add("Eine Quelle: sie heilt dich",make_color_rgb(150,210,255));break;
                case "shrine":feedback_toast_add("Schrein der Elemente entdeckt",make_color_rgb(230,200,255));break;
                case "camp":feedback_toast_add("Verlassenes Lager: vielleicht liegt dort noch etwas",make_color_rgb(238,207,133));break;
                case "guard":o.inst=run_progress_spawn_guard(o.x,o.y);feedback_toast_add("Eine Elite-Wache stellt sich dir",make_color_rgb(255,150,120));break;
            }
        }
        if(!o.found || o.done)continue;
        switch(o.kind) {
            case "chest":if(!instance_exists(o.inst))o.done=true;break;
            case "ruin":case "altar":case "spring":case "shrine":case "camp":
                if(d<=c.ruin_radius){o.t+=_dt;if(o.t>=c.ruin_seconds){o.done=true;run_progress_explored(o);}}else o.t=max(0,o.t-_dt);
                break;
            case "guard":if(!instance_exists(o.inst) || o.inst.hp<=0){o.done=true;o.inst=instance_create_layer(o.x,o.y,"Instances",ObjectChest);feedback_toast_add("Elite-Wache besiegt",make_color_rgb(255,206,120));}break;
        }
    }
    for(var g=0;g<array_length(p.goals);g++) {
        var goal=p.goals[g];if(goal.done)continue;
        goal.progress=min(goal.target,run_progress_goal_value(goal.id));
        if(goal.progress>=goal.target){goal.done=true;savegame_xp_add(c.goal_xp);feedback_toast_add("Ziel erfuellt: "+goal.text+" (+"+string(c.goal_xp)+" Erfahrung)",make_color_rgb(150,226,150));fg_sfx("level_up");}
    }
}
/// Elite guard: a strong elite with escorts from the level's own enemy pool. Since 07.12.2026 the elite is the
/// guardian of the place (scripts/guardians): no traits, no leap; the group rests until it is harmed.
function run_progress_spawn_guard(_x,_y) {
    var c=run_progress_config(),leader=population_spawn_enemy_base(_x,_y,"guardian"),kind=guardian_level_kind(); // a role: never a forest special
    if(instance_exists(leader)){elite_force(leader,[]);leader.run_guard=true;guardian_make(leader,kind);} // life of every elite (elite_life, 07.12.2026)
    for(var i=0;i<c.guard_escorts;i++){var a=i*360/c.guard_escorts,e=population_spawn_enemy_base(_x+lengthdir_x(90,a),_y+lengthdir_y(64,a));if(instance_exists(leader) && leader.dormant)guardian_escort(e,leader);}
    return leader;
}
/// Reward of an explored place (01.12.2026, first values): ruin particles of all elements, altar a blessing of 60 s
/// (attack tempo and pace, talent_equipment_apply), spring full life and a magnet, shrine many particles of one
/// element, camp a potion and a bomb (scripts/run_pickups).
function run_progress_explored(_o) {
    var c=run_progress_config(),pl=ObjectPlayer;
    switch(_o.kind) {
        case "ruin":run_progress_ruin_reward(_o);return;
        case "altar":global.run_blessing_until=global.round_seconds+c.altar_seconds;feedback_toast_add("Segen des Altars: schneller fuer "+string(c.altar_seconds)+" s",make_color_rgb(200,230,255));fg_sfx("spell_upgrade");break;
        case "spring":if(instance_exists(pl)){fx_heal_motes(pl,pl.max_hp-pl.hp);pl.hp=pl.max_hp;}magnet_drop(_o.x,_o.y-10,true);feedback_toast_add("Die Quelle heilt dich",make_color_rgb(150,210,255));fg_sfx("heal_cast");break;
        case "shrine":{var els=talent_big_elements(),el=els[floor(run_progress_rand()*array_length(els))];for(var i=0;i<c.shrine_particles;i++)element_drop(_o.x+lengthdir_x(36,i*22.5),_o.y-10+lengthdir_y(24,i*22.5),el,true,6,0);feedback_toast_add("Der Schrein gibt "+element_name(el)+"-Partikel",element_color(el,1));fg_sfx("level_up");}break;
        case "camp":run_pickup_spawn("heal",_o.x-26,_o.y+10,true);run_pickup_spawn("bomb",_o.x+26,_o.y+10,true);feedback_toast_add("Im Lager liegen ein Trank und eine Bombe",make_color_rgb(238,207,133));fg_sfx("ui_click");break;
    }
    light_pulse(_o.x,_o.y-20,220,make_color_rgb(210,230,255),.8,.4);
}
function run_progress_ruin_reward(_o) {
    var c=run_progress_config(),els=talent_big_elements();
    for(var i=0;i<c.ruin_particles;i++)element_drop(_o.x+lengthdir_x(30,i*45),_o.y-10+lengthdir_y(20,i*45),els[i mod array_length(els)],true,6,0);
    feedback_toast_add("Ruine erkundet",make_color_rgb(198,226,240));fg_sfx("level_up");light_pulse(_o.x,_o.y-20,220,make_color_rgb(210,230,255),.8,.4);
}
/// World look of the places (Draw of ObjectController, below the figures): the ruin as a weathered stone circle.
function run_progress_world_draw() {
    if(!variable_global_exists("run_progress") || !level_actor_room())return;
    var p=global.run_progress;if(!p.placed || p.room!=room)return;
    var t=current_time/1000,kit3=w3_on();
    for(var i=0;i<array_length(p.pois);i++) {
        var o=p.pois[i];
        if(kit3) { // 3D level: the places stand as kit pieces (run_progress_w3_build); only the ring of the exploring lies on the ground
            if(run_progress_explore_kind(o.kind) && !o.done && o.t>0){draw_set_color(make_color_rgb(198,226,240));draw_set_alpha(.7);draw_circle(o.x,o.y,run_progress_config().ruin_radius*o.t/run_progress_config().ruin_seconds,true);draw_set_alpha(1);}
            continue;
        }
        // the places of 01.12.2026 are drawn from afar (they are what makes the map worth exploring); placeholders
        if(o.kind=="altar" || o.kind=="spring" || o.kind=="shrine" || o.kind=="camp") {
            var lit=o.done ? .35 : 1;
            if(o.kind=="altar"){draw_set_color(make_color_rgb(70,74,82));draw_rectangle(o.x-16,o.y-16,o.x+16,o.y,false);draw_set_color(make_color_rgb(120,126,136));draw_rectangle(o.x-18,o.y-20,o.x+18,o.y-15,false);
                draw_set_alpha(lit*(.6+.4*sin(t*3)));draw_set_color(make_color_rgb(170,220,255));draw_rectangle(o.x-4,o.y-28,o.x+3,o.y-22,false);draw_set_alpha(1);}
            if(o.kind=="spring"){draw_set_color(make_color_rgb(40,70,110));draw_ellipse(o.x-48,o.y-16,o.x+48,o.y+18,false);draw_set_color(make_color_rgb(80,140,200));draw_ellipse(o.x-42,o.y-12,o.x+42,o.y+14,false);
                for(var k=0;k<2;k++){var q=frac(t*.6+k*.5);draw_set_alpha(lit*(1-q)*.8);draw_set_color(make_color_rgb(190,230,255));draw_ellipse(o.x-10-28*q,o.y-4-9*q,o.x+10+28*q,o.y+4+9*q,true);}draw_set_alpha(1);}
            if(o.kind=="shrine"){var fy=o.y-40+round(sin(t*2)*4);draw_set_alpha(lit);draw_set_color(make_color_rgb(200,150,255));draw_triangle(o.x,fy-12,o.x-7,fy,o.x+7,fy,false);draw_triangle(o.x-7,fy,o.x+7,fy,o.x,fy+12,false);draw_set_color(c_white);draw_rectangle(o.x-1,fy-6,o.x,fy-2,false);draw_set_alpha(1);}
            if(o.kind=="camp"){draw_set_color(make_color_rgb(96,62,34));draw_rectangle(o.x+20,o.y-14,o.x+38,o.y,false);draw_rectangle(o.x-40,o.y-10,o.x-26,o.y+2,false);draw_set_color(make_color_rgb(150,104,60));draw_rectangle(o.x+20,o.y-14,o.x+38,o.y-11,false);draw_rectangle(o.x-40,o.y-10,o.x-26,o.y-7,false);}
            if(!o.done && o.t>0){draw_set_color(make_color_rgb(198,226,240));draw_set_alpha(.7);draw_circle(o.x,o.y,run_progress_config().ruin_radius*o.t/run_progress_config().ruin_seconds,true);draw_set_alpha(1);}
            continue;
        }
        if(o.kind!="ruin" || !o.found)continue;
        var a=o.done ? .55 : 1;
        if(!o.built)draw_set_alpha(.35*a);else draw_set_alpha(0);
        draw_set_color(make_color_rgb(20,24,30));draw_ellipse(o.x-74,o.y-26,o.x+74,o.y+26,false);
        draw_set_alpha(a);
        for(var k=0;k<(o.built ? 0 : 7);k++) { // drawn stones only where the level has no ruin kit
            var ang=k*360/7+20,px=round(o.x+lengthdir_x(62,ang)),py=round(o.y+lengthdir_y(22,ang)),h=k mod 3==0 ? 34 : (k mod 3==1 ? 22 : 14);
            draw_set_color(make_color_rgb(92,98,104));draw_rectangle(px-6,py-h,px+6,py,false);
            draw_set_color(make_color_rgb(132,140,146));draw_rectangle(px-6,py-h,px-3,py,false);
            draw_set_color(make_color_rgb(58,62,70));draw_rectangle(px-6,py-h,px+6,py-h+2,false);
        }
        if(!o.done && o.t>0){draw_set_color(make_color_rgb(198,226,240));draw_set_alpha(.7);draw_circle(o.x,o.y,run_progress_config().ruin_radius*o.t/run_progress_config().ruin_seconds,true);}
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
