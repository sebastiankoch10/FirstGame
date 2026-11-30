/// Run progress (user order 29.11.2026, menus and map of Codex: FirstGame_ArtPack/ui/menu_style_tests_2026-11/).
/// - Run totals for the status page and the world map: spell and auto damage, auto hits, triggers, healing, hits taken.
/// - Places of interest that lie elsewhere in every run (seeded, stable within the run): two hidden chests, a ruin and an
///   elite guard. A place is found when the player comes close; only found places are marked on the map.
/// - Two optional goals per run with a reward on completion.
/// - The explored part of the map (cells of RP_CELL px around the player).
/// All rules, counts and rewards are new, untested placeholder values (docs/Design/Progression & Builds.md).
#macro RP_CELL 160
function run_progress_config() {
    static c={reveal:520,discover:380,margin:320,start_gap:700,gap:600,chests:2,ruins:1,guards:1,
        ruin_radius:95,ruin_seconds:1.5,ruin_particles:8,guard_escorts:3,guard_hp_mult:5,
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
        with(ObjectMasterScenery)if(ok && (master_prop<4 || (master_prop>=8 && master_prop<=10)) && point_distance(x,y,_x,_y)<(master_prop<4 ? 70 : 120))ok=false;
        return ok;
    }
    return true;
}
/// A ruin from the scenery kit of the level (user order 29.11.2026: own graphics, usable in every level). The level
/// definition names the pieces in poi_kit {floor, pillar, wall, light} as frames of its scenery object; a level without
/// a kit keeps the drawn mark of run_progress_world_draw. Built once at placement, far from the player; a piece that
/// would stand inside other scenery is left out. The middle stays free to walk in.
function run_progress_build_ruin(_o) {
    var d=level_def();if(!variable_struct_exists(d,"poi_kit") || !layer_exists("MasterScenery"))return false;
    var kit=d.poi_kit,pieces=[[kit.floor,0,8,1.1,false],[kit.floor,-58,30,.9,true],[kit.floor,52,-22,.95,false],
        [kit.pillar,-78,-6,1.15,false],[kit.pillar,82,2,1.0,true],[kit.wall,4,-64,1.0,run_progress_rand()<.5],[kit.light,-34,-40,.9,false]];
    for(var i=0;i<array_length(pieces);i++) {
        var q=pieces[i],px=_o.x+q[1],py=_o.y+q[2];
        if(q[0]!=kit.floor && scenery_point_blocked(px,py-6,18))continue;
        var e=instance_create_layer(px,py,"MasterScenery",ObjectMasterScenery,{image_index:q[0],image_xscale:q[4] ? -q[3] : q[3],image_yscale:q[3]});
        e.rp_owned=true;
    }
    _o.built=true;return true;
}
function run_progress_place() {
    var p=run_progress(),c=run_progress_config(),pl=ObjectPlayer,kinds=[];
    p.placed=true;p.room=room;p.pois=[];
    p.cols=ceil(room_width/RP_CELL);p.rows=ceil(room_height/RP_CELL);p.explored=array_create(p.cols*p.rows,false);
    repeat(c.chests)array_push(kinds,"chest");repeat(c.ruins)array_push(kinds,"ruin");repeat(c.guards)array_push(kinds,"guard");
    for(var k=0;k<array_length(kinds);k++) {
        for(var tries=0;tries<500;tries++) {
            var xx=c.margin+run_progress_rand()*(room_width-2*c.margin),yy=c.margin+run_progress_rand()*(room_height-2*c.margin);
            if(point_distance(xx,yy,pl.x,pl.y)<c.start_gap)continue;
            var near=false;for(var j=0;j<array_length(p.pois);j++)if(point_distance(xx,yy,p.pois[j].x,p.pois[j].y)<c.gap)near=true;
            if(near || !run_progress_spot_free(xx,yy))continue;
            array_push(p.pois,{kind:kinds[k],x:round(xx),y:round(yy),found:false,done:false,t:0,inst:noone,built:false});
            if(kinds[k]=="ruin")run_progress_build_ruin(p.pois[array_length(p.pois)-1]);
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
        {id:"ruin",text:"Erkunde die Ruine.",target:1},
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
        default:for(var i=0;i<array_length(p.pois);i++)if(p.pois[i].kind==_id && p.pois[i].done)n++;return n;
    }
}
function run_progress_step(_dt) {
    if(!run_progress_enabled() || !global.round_active || global.game_paused || !instance_exists(ObjectPlayer) || !level_world_room())return;
    var p=run_progress(),c=run_progress_config(),pl=ObjectPlayer;
    if(!p.placed || p.room!=room)run_progress_place();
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
                case "guard":o.inst=run_progress_spawn_guard(o.x,o.y);feedback_toast_add("Eine Elite-Wache stellt sich dir",make_color_rgb(255,150,120));break;
            }
        }
        if(!o.found || o.done)continue;
        switch(o.kind) {
            case "chest":if(!instance_exists(o.inst))o.done=true;break;
            case "ruin":
                if(d<=c.ruin_radius){o.t+=_dt;if(o.t>=c.ruin_seconds){o.done=true;run_progress_ruin_reward(o);}}else o.t=max(0,o.t-_dt);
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
/// Elite guard: a strong elite with escorts from the level's own enemy pool.
function run_progress_spawn_guard(_x,_y) {
    var c=run_progress_config(),leader=population_spawn_enemy_base(_x,_y);
    if(instance_exists(leader)){elite_force(leader);leader.max_hp*=c.guard_hp_mult/elite_config().hp_mult;leader.hp=leader.max_hp;leader.run_guard=true;}
    for(var i=0;i<c.guard_escorts;i++){var a=i*360/c.guard_escorts;population_spawn_enemy_base(_x+lengthdir_x(70,a),_y+lengthdir_y(50,a));}
    return leader;
}
function run_progress_ruin_reward(_o) {
    var c=run_progress_config(),els=talent_big_elements();
    for(var i=0;i<c.ruin_particles;i++)element_drop(_o.x+lengthdir_x(30,i*45),_o.y-10+lengthdir_y(20,i*45),els[i mod array_length(els)],true,6,0);
    feedback_toast_add("Ruine erkundet",make_color_rgb(198,226,240));fg_sfx("level_up");light_pulse(_o.x,_o.y-20,220,make_color_rgb(210,230,255),.8,.4);
}
/// World look of the places (Draw of ObjectController, below the figures): the ruin as a weathered stone circle.
function run_progress_world_draw() {
    if(!variable_global_exists("run_progress") || !level_world_room())return;
    var p=global.run_progress;if(!p.placed || p.room!=room)return;
    for(var i=0;i<array_length(p.pois);i++) {
        var o=p.pois[i];if(o.kind!="ruin" || !o.found)continue;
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
