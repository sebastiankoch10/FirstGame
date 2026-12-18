/// Generated maps of a run (K73, user 17.12.2026: "Karten pro Run aus Bausatzteilen", about three times the area, with
/// paths; stages; docs/Systeme/Welt 3D.md "Erzeugte Karten"). A map is 3 x 3 zones of W3G_Z units:
/// - The zones form a maze: a random spanning tree from the start zone (bottom row) plus two extra links (loops). Every
///   link is an opening in the wall between two zones, with a frame of the kit.
/// - The boss zone (top row) carries the boss place of Codex's floor plan: arena, the piece in front of it and a
///   margin, copied with every placement, wall, gate, light and the ground under them (w3g_kit_place, w3g_ground). Its
///   openings meet the gates of the boss place.
/// - Paths run from every opening to the middle of its zone (painted on the ground, kept free); clearings off the paths
///   take the places of the run (run_progress), two arenas, two wave circles and the way down to the next stage
///   (scripts/map_events).
/// - Walls that run north-south are high, those that run east-west stay low (the camera looks north over them).
/// The same seed of the run, stage and world give the same map (continue, K74). Pieces a kit lacks are left out.
#macro W3G_Z 2304
#macro W3G_SIZE 6912
#macro W3G_DOOR 380
#macro W3G_PATH 170
#macro W3G_RIM 176
#macro W3G_ARENA_R 470

/// Generated maps: in the game and in "Run ab Minute X"; tests keep the fixed floor plans unless they set
/// global.w3g_force (true or false).
function w3g_enabled() {
    if(variable_global_exists("w3g_force") && !is_undefined(global.w3g_force))return global.w3g_force;
    if(game_project_name!="FirstGame" || review_active())return false;
    if(variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active)return variable_struct_exists(global.boss_test,"run") && global.boss_test.run;
    return true;
}
/// Stage of the run (1 at the start; the way down of scripts/map_events counts it up).
function w3g_stage() {return variable_global_exists("w3g_stage") ? global.w3g_stage : 1;}
/// Life and damage of enemies on deeper stages (first value K73: +20 % per stage, not measured).
function w3g_stage_factor() {return 1+.2*(w3g_stage()-1);}
/// Is the running level a generated map?
function w3g_on() {return w3_level_room() && variable_struct_exists(w3_level(),"gen");}
function w3g_rand(_G) {_G.rng=(_G.rng*48271) mod 2147483647;return _G.rng/2147483647;}
function w3g_range(_G,_a,_b) {return _a+(_b-_a)*w3g_rand(_G);}
function w3g_pick(_G,_a) {return _a[min(array_length(_a)-1,floor(w3g_rand(_G)*array_length(_a)))];}
/// Weighted pick from [[name, weight, scale min, scale max], ...].
function w3g_wpick(_G,_a) {
    var s=0;for(var i=0;i<array_length(_a);i++)s+=_a[i][1];
    var r=w3g_rand(_G)*s;for(var i=0;i<array_length(_a);i++){r-=_a[i][1];if(r<=0)return _a[i];}
    return _a[array_length(_a)-1];
}
function w3g_link(_G,_a,_b) {_G.links[$ string(min(_a,_b))+"_"+string(max(_a,_b))]=true;}
function w3g_linked(_G,_a,_b) {return variable_struct_exists(_G.links,string(min(_a,_b))+"_"+string(max(_a,_b)));}

/// Look of the generated parts per world: pieces of the walls, openings, clutter, lights, events; channels of the
/// ground map (0 red, 1 green, 2 blue: see the layers of each kit). Scales are [min, max]; weights are relative.
function w3g_style(_key) {
    static S={
        wald:{wall:"trees",wall_hi:"wurzelrand_hoch",wall_lo:"wurzelrand_niedrig",frame:"wurzelbogen",frame_s:[1.39,1,1.1],post:"",
            trees:[["eiche",-114.7,1],["eiche_b",-123.8,1],["eiche_c",-108,1],["ahorn",-110.8,1],["ahorn_b",-123.8,1],["kiefer_a",-84,1],["kiefer_b",-87,.6],["urbaum",-111,.5],["urbaum_b",-122.4,.5]],
            tree_n:40,groves:6,
            solids:[["fels",3,.7,1.2],["stehender_stein",.6,.8,1.1],["saeule_bruch_klein",.6,.8,1.1],["saeule_bruch_mittel",.3,.8,1],["waechter_gefallen",.06,.9,1],["mauer_zerbrochen_a",.15,.8,1]],solid_n:12,
            plants:[["farn_gross",4,.6,.9],["farn",2,.8,1.1],["farn_klein",2,.8,1.1],["krautbueschel",2,.8,1.2],["ufergras",1,.8,1.1],["mondpilze",.4,.8,1.1],["mondblueten",.15,.8,1]],plant_n:110,
            decals:[["laubhaufen_a",3,.7,1.1],["laubhaufen_b",3,.7,1.1],["laubhaufen_c",2,.7,1.1],["moosfeld_a",3,.8,1.3],["moosfeld_b",2,.8,1.2],["erdfleck",3,.8,1.3],["wurzeldecal_a",2,.8,1.1],["wurzeldecal_b",.5,.8,1],["pfuetze",1.5,.8,1.2]],decal_n:80,
            pathdecals:[["plattenreste_a",3,.8,1.1],["plattenreste_b",2,.8,1.1],["plattenreste_c",2,.8,1.1],["trittsteine",.5,.9,1.1]],
            lamp:"laternenpfeiler",lamp_gap:820,fire:"feuerschale",tiles:[],
            ring_hi:"wurzelrand_hoch",ring_lo:"wurzelrand_niedrig",ring_s:[.85,.65,.96],closure:"verschluss_a",closure_s:"verschluss_sued",door_post:"stehender_stein",stone:"stehender_stein",stone_s:1.1,portal:"wurzelbogen",seal:"",
            path_ch:2,patches:[[0,24,180,420,.9],[1,20,140,360,.8]]},
        tempel:{wall:"aussenmauer",wall_sy:2.0,wall_lo:"bruestung",wall_lo_sy:3.0,frame:"hoftor",frame_s:[1.21,.7,.7],post:"saeule_ganz",post_s:[.9,.9,1.1],
            trees:[["ahorn_b",-123.8,1]],tree_n:3,groves:0,
            solids:[["saeule_bruch",3,.8,1.1],["statue_bruch",1,.9,1.1],["torwaechter",.6,.9,1],["hofmauer_bruch",1,.9,1.1],["glimmbecken",.4,.9,1],["saeule_vordergrund",.5,.9,1]],solid_n:16,
            plants:[["wurzelbruch",1,.8,1.1],["kerzengruppe",.5,.9,1.1]],plant_n:10,
            decals:[["decal_laub",3,.6,1],["decal_moos",3,.6,1],["decal_riss",3,.6,1],["decal_russ",2,.6,1],["decal_wurzeln",2,.6,1],["truemmer",3,.5,.9],["laubhaufen_a",1,.7,1],["laubhaufen_b",2,.7,1]],decal_n:70,
            pathdecals:[["decal_rinne",1,.8,1],["decal_riss",1,.6,.9]],
            lamp:"feuerschale_gross",lamp_s:[.8,.8,1],lamp_gap:900,fire:"feuerschale_gross",tiles:[],
            ring_hi:"hofmauer",ring_lo:"bruestung",ring_s:[1,1,1],closure:"verschluss_a",closure_s:"verschluss_sued",door_post:"saeule_ganz",stone:"saeule_bruch",stone_s:1,portal:"hoftor",seal:"bodensiegel",
            path_ch:0,patches:[[1,20,160,380,.9],[2,12,120,300,.8]]},
        schrein:{wall:"mauer_4",wall_sy:3.0,wall_lo:"bruestung",wall_lo_sy:3.0,frame:"tor_rahmen",frame_s:[1.36,1,1],post:"saeule",post_s:[.5,.5,1],
            trees:[],tree_n:0,groves:0,
            solids:[["fels_gross",2,.6,1],["saeule_bruch",1.5,.8,1.1],["saeule_bruch_hoch",1,.8,1.1],["saeulen_trommel",1,.9,1.2],["waechterstatue",.15,.9,1]],solid_n:14,
            plants:[["koralle_klein",2,.8,1.1],["koralle_mittel",1,.8,1.1],["bluete_klein",2,.8,1.1],["bluete_mittel",1,.8,1.1],["schilf",3,.9,1.2],["wasserpflanze",2,.9,1.2]],plant_n:45,
            decals:[["decal_algen",3,.8,1.2],["decal_moos",2,.8,1.2],["decal_muscheln",1,.8,1.1],["decal_pfuetze",1,.8,1.1],["decal_riss",1,.8,1.1],["geroell",2,.8,1.1],["kiesel",2,.8,1.1],["muscheln",1,.8,1.1]],decal_n:50,
            pathdecals:[],
            lamp:"feuerschale",lamp_s:[.9,.9,1],lamp_gap:900,fire:"feuerschale",
            tiles:[["bodenplatte",68],["bodenplatte_riss",18],["bodenplatte_schief",11],["bodenplatte_gravur",3]],
            ring_hi:"mauer_4",ring_lo:"bruestung",ring_s:[1,1,1],closure:"tor_fluegel",closure_s:"tor_fluegel",door_post:"saeule",stone:"saeule_bruch_hoch",stone_s:1,portal:"bogen",seal:"bodenornament",
            path_ch:-1,patches:[]},
        nebelgrat:{wall:"mauer_4m",wall_sy:1.6,wall_lo:"wehrmauer",wall_lo_sy:2.0,rim:"ringmauer",frame:"d5_tuerbogen",frame_s:[1.18,1,1],post:"pfeiler",post_s:[.9,.9,1],
            trees:[],tree_n:0,groves:0,
            solids:[["a1_windbirken",3,.9,1.1],["a3_ziehbrunnen",.3,1,1],["a4_traenke",.4,1,1],["a8_trockengestell",.4,1,1],["a9_regenfaesser",.6,1,1],["b1_speerstaender",.4,1,1],["b2_waffenbank",.4,1,1],
                ["b3_ruestung",.3,1,1],["b4_uebungspuppe",.5,1,1],["b8_bogenstaender",.3,1,1],["b9_seilwinde",.2,1,1],["d1_karren",.5,1,1],["d2_holzstapel",.6,1,1],["d4_seilrollen",.4,1,1],["a5_feuerkorb",.5,1,1]],solid_n:14,
            plants:[["grasbueschel",1,.9,1.3]],plant_n:70,
            decals:[["decal_laub",2,.7,1],["decal_moos",3,.7,1],["decal_risse",3,.7,1],["decal_russ",1,.7,1],["decal_splitt",2,.7,1],["decal_stroh",1.5,.7,1]],decal_n:45,
            pathdecals:[["decal_splitt",1,.6,.9]],
            lamp:"laternenpfahl",lamp_s:[1,1,1],lamp_gap:800,fire:"feuerschale_hof",tiles:[],
            ring_hi:"mauer_4m",ring_lo:"wehrmauer",ring_s:[1,1,1],closure:"fallgitter",closure_s:"fallgitter_sued",door_post:"pfeiler",stone:"pfeiler",stone_s:.7,portal:"d5_tuerbogen",seal:"",
            path_ch:0,patches:[[1,16,160,380,.8],[2,10,140,320,.7]]}};
    return variable_struct_exists(S,_key) ? S[$ _key] : S.schrein;
}

/// A placement of the generated map (kit pieces by name, w3g_kit_place resolves them): rotation as in the kit (the
/// x axis of the piece points along _rot), scale per axis, origin over the floor (up is negative). Lights and flames
/// come from the markers of the piece. false when the kit has no such piece.
function w3g_add(_G,_name,_x,_y,_rot=0,_sx=1,_z=0,_sy=undefined,_sz=undefined,_flag=-1) {
    if(!variable_struct_exists(_G.info,_name))return false;
    var sy=is_undefined(_sy) ? _sx : _sy,sz=is_undefined(_sz) ? _sx : _sz,P=_G.info[$ _name];
    array_push(_G.place,[_name,_x,_y,_z,_rot,_sx,sy,sz,_flag]);
    if(variable_struct_exists(P,"marks") && array_length(P.marks)>0) {
        var c=dcos(_rot),s=dsin(_rot);
        for(var i=0;i<array_length(P.marks);i++) {
            var m=P.marks[i],lx=_x+m[2]*_sx*c+m[3]*sy*s,ly=_y-m[2]*_sx*s+m[3]*sy*c,h=m[4]*sz-_z;
            array_push(_G.lights,[m[0],lx,ly,h]);if(m[1]>=0)array_push(_G.flames,[m[1],lx,ly,h]);
        }
    }
    return true;
}
/// Size [x, y, z] of a piece (zero when the kit lacks it) and the radius that blocks feet.
function w3g_size(_G,_name) {return variable_struct_exists(_G.info,_name) ? _G.info[$ _name].size : [0,0,0];}
function w3g_solid_r(_G,_name) {return variable_struct_exists(_G.info,_name) && variable_struct_exists(_G.info[$ _name],"solid") ? _G.info[$ _name].solid : 0;}
/// A round island that blocks feet (and throws a moon shadow) in the floor plan of the generated map.
function w3g_circle(_G,_x,_y,_r,_h) {if(_r>0)array_push(_G.circles,[_x,_y,_r,_h,2,0]);}
/// Distance from a point to the nearest path (its middle line).
function w3g_pdist(_G,_x,_y) {
    var best=100000,P=_G.paths;
    for(var i=0;i<array_length(P);i++){var e=P[i],d=boss_point_segment_distance(_x,_y,e[0],e[1],e[2],e[3]);if(d<best)best=d;}
    return best;
}
/// Is a spot of radius _r free of clearings, the boss block and the rim?
function w3g_spot_ok(_G,_x,_y,_r,_path=true) {
    var b=_G.block,m=W3G_RIM+_r+20;
    if(_x<m || _y<m || _x>W3G_SIZE-m || _y>W3G_SIZE-m)return false;
    if(_x>b[0]-60-_r && _x<b[2]+60+_r && _y>b[1]-60-_r && _y<b[3]+60+_r)return false;
    for(var i=0;i<array_length(_G.clear);i++){var c=_G.clear[i];if(point_distance(_x,_y,c[0],c[1])<c[2]+_r)return false;}
    if(_path && w3g_pdist(_G,_x,_y)<W3G_PATH*.5+_r+24)return false;
    return true;
}
/// Near a wall line of the zones (they keep their own pieces)?
function w3g_near_wall(_x,_y,_d) {
    var fx=_x mod W3G_Z,fy=_y mod W3G_Z;
    return min(fx,W3G_Z-fx)<_d || min(fy,W3G_Z-fy)<_d;
}
function w3g_solid_ok(_G,_x,_y,_r) {
    var S=_G.solids;
    for(var i=0;i<array_length(S);i++){var e=S[i];if(abs(e[0]-_x)<e[2]+_r && point_distance(_x,_y,e[0],e[1])<e[2]+_r)return false;}
    return true;
}

/// The world data of a generated map in the form of w3_world_data, with gen: the plan the kit loader builds from.
function w3g_world(_key) {
    var base=w3_world_data(_key),fn=working_directory+"world3d/"+_key+"/kit.json";
    if(!file_exists(fn))return base;
    var b=buffer_load(fn),kj=json_parse(buffer_read(b,buffer_text));buffer_delete(b);
    var info={};for(var i=0;i<array_length(kj.pieces);i++){var p=kj.pieces[i];info[$ p.name]=p;}
    var seed=(variable_global_exists("w3g_seed_override") && !is_undefined(global.w3g_seed_override)) ? global.w3g_seed_override : run_progress().seed; // tests fix it
    var stage=w3g_stage(),S=W3G_SIZE,Z=W3G_Z,st=w3g_style(_key);
    var G={key:_key,seed:seed,stage:stage,rng:max(1,(seed+stage*7919+string_length(_key)*104729) mod 2147483646),info:info,kit:kj,style:st,
        place:[],lights:[],flames:[],paint:[],paths:[],clear:[],sites:[],events:[],portal:undefined,circles:[],boxes:[],solids:[],links:{},
        src:[0,0,0,0],dx:0,dy:0,block:[0,0,0,0],bc:0,sc:0,hubs:array_create(9,undefined),zone_of_start:0,doors:[]};
    repeat(3)w3g_rand(G);
    // ---- zones and the maze
    var bc=floor(w3g_rand(G)*3),sc=floor(w3g_rand(G)*3);G.bc=bc;G.sc=sc;G.zone_of_start=6+sc;
    var seen=array_create(9,false),stack=[6+sc];seen[6+sc]=true;
    while(array_length(stack)>0) {
        var z=stack[array_length(stack)-1],c=z mod 3,nb=[];
        if(c>0 && !seen[z-1])array_push(nb,z-1);
        if(c<2 && !seen[z+1])array_push(nb,z+1);
        if(z>=3 && !seen[z-3])array_push(nb,z-3);
        if(z<6 && !seen[z+3])array_push(nb,z+3);
        if(array_length(nb)==0){array_pop(stack);continue;}
        var n=w3g_pick(G,nb);seen[n]=true;w3g_link(G,z,n);array_push(stack,n);
    }
    var added=0;
    for(var t=0;t<60 && added<2;t++) {
        var z=floor(w3g_rand(G)*9),right=w3g_rand(G)<.5,n=right ? ((z mod 3)<2 ? z+1 : -1) : (z<6 ? z+3 : -1);
        if(n<0 || w3g_linked(G,z,n))continue;
        w3g_link(G,z,n);added++;
    }
    // ---- the boss block: arena, the piece before it and a margin, from the floor plan into the boss zone
    var a=base.arena,hf=array_length(base.front)==4,m=min(300,(Z-40-(a[2]-a[0]))*.5);
    var sx0=max(0,a[0]-m),sx1=min(4096,a[2]+m),sy0=hf ? 0 : max(0,a[1]-m),sy1=min(4096,a[3]+(hf ? 240 : m));
    var dx=round(bc*Z+Z*.5-(a[0]+a[2])*.5),dy=hf ? 0 : round(max(W3G_RIM+20,(Z-(sy1-sy0))*.5)-sy0);
    G.src=[sx0,sy0,sx1,sy1];G.dx=dx;G.dy=dy;G.block=[sx0+dx,sy0+dy,sx1+dx,sy1+dy];
    var boxes=[[0,0,S,W3G_RIM,240,0,0],[0,S-W3G_RIM,S,S,72,0,1],[0,W3G_RIM,W3G_RIM,S-W3G_RIM,192,0,0],[S-W3G_RIM,W3G_RIM,S,S-W3G_RIM,192,0,0]];
    for(var i=0;i<array_length(base.boxes);i++) {
        var e=base.boxes[i];if(e[2]<=sx0 || e[0]>=sx1 || e[3]<=sy0 || e[1]>=sy1)continue;
        array_push(boxes,[max(e[0],sx0)+dx,max(e[1],sy0)+dy,min(e[2],sx1)+dx,min(e[3],sy1)+dy,e[4],e[5],e[6]]);
    }
    for(var i=0;i<array_length(base.circles);i++){var e=base.circles[i];if(e[0]>=sx0 && e[0]<=sx1 && e[1]>=sy0 && e[1]<=sy1)array_push(G.circles,[e[0]+dx,e[1]+dy,e[2],e[3],e[4],e[5]]);}
    var gates=[],gw=undefined,ge=undefined,gs=undefined;
    for(var i=0;i<array_length(base.gates);i++) {
        var g=base.gates[i],q=[g[0]+dx,g[1]+dy,g[2],g[3]];array_push(gates,q);
        if(g[3]=="W")gw=q;else if(g[3]=="O")ge=q;else if(g[3]=="S")gs=q;
    }
    var rooms=[];
    for(var i=0;i<array_length(base.rooms);i++){var e=base.rooms[i];if(e[2]<=sx0 || e[0]>=sx1 || e[3]<=sy0 || e[1]>=sy1)continue;array_push(rooms,[max(e[0],sx0)+dx,max(e[1],sy0)+dy,min(e[2],sx1)+dx,min(e[3],sy1)+dy]);}
    G.boxes=boxes;
    // ---- openings between the zones and the walls
    var hubs=G.hubs,opens=array_create(9);for(var z=0;z<9;z++)opens[z]=[];
    for(var z=0;z<9;z++){var zc=z mod 3,zr=z div 3;hubs[z]=[zc*Z+Z*.5+w3g_range(G,-300,300),zr*Z+Z*.5+w3g_range(G,-280,280)];}
    var bz=bc;hubs[bz]=undefined;
    for(var r=0;r<3;r++)for(var c=0;c<3;c++) {
        var z=r*3+c;
        if(c<2) { // the line between z and its east neighbour
            var lx=(c+1)*Z,y0=r==0 ? W3G_RIM : r*Z,y1=r==2 ? S-W3G_RIM : (r+1)*Z,gaps=[];
            if(w3g_linked(G,z,z+1)) {
                var oy=(z==bz && is_array(ge)) ? ge[1] : ((z+1==bz && is_array(gw)) ? gw[1] : (r*Z+Z*.5+w3g_range(G,-480,480)));
                oy=clamp(oy,y0+W3G_DOOR,y1-W3G_DOOR);array_push(gaps,[oy-W3G_DOOR*.5,oy+W3G_DOOR*.5]);
                array_push(opens[z],[lx,oy,1,0]);array_push(opens[z+1],[lx,oy,-1,0]);array_push(G.doors,[lx,oy,true]);
            }
            w3g_wall(G,lx,y0,lx,y1,gaps,false);
        }
        if(r<2) { // the line between z and its south neighbour
            var ly=(r+1)*Z,x0=c==0 ? W3G_RIM : c*Z,x1=c==2 ? S-W3G_RIM : (c+1)*Z,gaps=[];
            if(w3g_linked(G,z,z+3)) {
                var ox=(z==bz && is_array(gs)) ? gs[0] : (c*Z+Z*.5+w3g_range(G,-480,480));
                ox=clamp(ox,x0+W3G_DOOR,x1-W3G_DOOR);array_push(gaps,[ox-W3G_DOOR*.5,ox+W3G_DOOR*.5]);
                array_push(opens[z],[ox,ly,0,1]);array_push(opens[z+3],[ox,ly,0,-1]);array_push(G.doors,[ox,ly,false]);
            }
            w3g_wall(G,x0,ly,x1,ly,gaps,false);
        }
    }
    // the rim of the map; the boss block keeps its own north rim
    var bb=G.block;
    w3g_wall(G,0,88,S,88,bb[1]<=W3G_RIM ? [[bb[0]+30,bb[2]-30]] : [],true);
    w3g_wall(G,0,S-88,S,S-88,[],true);
    w3g_wall(G,88,0,88,S,[],true);
    w3g_wall(G,S-88,0,S-88,S,[],true);
    // ---- paths: from every opening a short way straight out, then to the middle of the zone; in the boss zone to
    // the gate that faces the opening
    for(var z=0;z<9;z++) {
        var O=opens[z];
        for(var i=0;i<array_length(O);i++) {
            var o=O[i],nx=-o[2],ny=-o[3],px=o[0]+nx*220,py=o[1]+ny*220; // into the zone
            array_push(G.clear,[o[0],o[1],250]);
            if(z==bz) {
                var tg=o[3]>0 ? gs : (o[2]<0 ? gw : ge);if(!is_array(tg))continue;
                // from the opening to the point before the gate (dwp_prepare_fixed: 200 outside)
                var tx=tg[0]+(tg[3]=="W" ? -200 : (tg[3]=="O" ? 200 : 0)),ty=tg[1]+(tg[3]=="S" ? 200 : 0);
                array_push(G.paths,[o[0],o[1],tx,ty,W3G_PATH,true]);continue;
            }
            var h=hubs[z];
            array_push(G.paths,[o[0],o[1],px,py,W3G_PATH,false]);
            var mx=(px+h[0])*.5+w3g_range(G,-160,160),my=(py+h[1])*.5+w3g_range(G,-160,160);
            array_push(G.paths,[px,py,mx,my,W3G_PATH,false],[mx,my,h[0],h[1],W3G_PATH,false]);
        }
        if(z!=bz)array_push(G.clear,[hubs[z][0],hubs[z][1],200]);
    }
    // start: near the south rim of the start zone, a path to its middle
    var sz0=6+sc,hs=hubs[sz0],stx=round(sc*Z+Z*.5+w3g_range(G,-360,360)),sty=S-470;
    array_push(G.paths,[stx,sty,hs[0],hs[1],W3G_PATH,false]);array_push(G.clear,[stx,sty,380]);
    // ---- events, the way down and the places of the run: clearings off the paths
    w3g_places(G,bz,sz0);
    // ---- clutter, lights along the paths, floor tiles
    w3g_lamps(G);
    for(var z=0;z<9;z++)if(z!=bz)w3g_scatter(G,z);
    w3g_tiles(G);
    // ---- the floor plan
    var L={key:_key,size:S,boxes:G.boxes,circles:G.circles,bowls:[],arena:[a[0]+dx,a[1]+dy,a[2]+dx,a[3]+dy,a[4]],boss:[base.boss[0]+dx,base.boss[1]+dy],miniboss:[base.miniboss[0]+dx,base.miniboss[1]+dy],
        spawns:[],gates:gates,front:hf ? [base.front[0]+dx,base.front[1]+dy,base.front[2]+dx,base.front[3]+dy] : [],walk:[W3G_RIM,W3G_RIM,S-W3G_RIM,S-W3G_RIM],start:[stx,sty],
        water:base.water,pools:base.pools,rooms:rooms,gen:G};
    G.solids=[];
    return L;
}

/// One wall line (axis-aligned) in the look of the world, without the openings _gaps ([from, to] along the line). Its
/// feet block as boxes; lines that run east-west are low (the camera looks north over them), the others high. The
/// rim is thicker. A frame of the kit stands in every opening.
function w3g_wall(_G,_x0,_y0,_x1,_y1,_gaps,_rim) {
    var st=_G.style,vert=_x0==_x1,a0=vert ? _y0 : _x0,a1=vert ? _y1 : _x1,low=!vert && (!_rim || _y0>W3G_SIZE*.5),runs=[],from=a0;
    for(var i=0;i<array_length(_gaps);i++){var g=_gaps[i];if(g[0]>from)array_push(runs,[from,g[0]]);from=max(from,g[1]);}
    if(a1>from)array_push(runs,[from,a1]);
    var th=_rim ? W3G_RIM*.5 : 70,rot=vert ? 90 : 0;
    for(var i=0;i<array_length(runs);i++) {
        var r=runs[i],len=r[1]-r[0];if(len<20)continue;
        if(!_rim)array_push(_G.boxes,vert ? [_x0-th,r[0],_x0+th,r[1],low ? 60 : 192,0,low ? 1 : 0] : [r[0],_y0-th,r[1],_y0+th,low ? 60 : 192,0,low ? 1 : 0]);
        if(st.wall=="trees")w3g_wall_trees(_G,vert,vert ? _x0 : _y0,r[0],r[1],_rim,low);
        else w3g_wall_pieces(_G,vert,vert ? _x0 : _y0,r[0],r[1],_rim,low);
    }
    if(!_rim)for(var i=0;i<array_length(_gaps);i++) { // the frame of the opening
        var g=_gaps[i],cx=vert ? _x0 : (g[0]+g[1])*.5,cy=vert ? (g[0]+g[1])*.5 : _y0,f=st.frame_s;
        w3g_add(_G,st.frame,cx,cy,rot,f[0],0,f[1],f[2]);
    }
}
/// A wall of pieces: segments fitted to the run, posts at its ends and every third joint.
function w3g_wall_pieces(_G,_vert,_line,_a,_b,_rim,_low) {
    var st=_G.style,nm=_low ? st.wall_lo : ((_rim && variable_struct_exists(st,"rim")) ? st.rim : st.wall),sz=w3g_size(_G,nm),len=_b-_a;
    if(sz[0]<=0)return;
    var n=max(1,round(len/sz[0])),k=len/(n*sz[0]),sy=_low ? (variable_struct_exists(st,"wall_lo_sy") ? st.wall_lo_sy : 1) : (variable_struct_exists(st,"wall_sy") ? st.wall_sy : 1);
    if(_rim)sy*=1.3;
    for(var i=0;i<n;i++) {
        var p=_a+(i+.5)*len/n;
        if(_vert)w3g_add(_G,nm,_line,p,90,k,0,sy,1);else w3g_add(_G,nm,p,_line,0,k,0,sy,1);
    }
    if(st.post!="" && !_low) {
        var ps=st.post_s;
        for(var i=0;i<=n;i++) {
            if(i>0 && i<n && (i mod 3)!=0)continue;
            var p=_a+i*len/n;
            if(_vert)w3g_add(_G,st.post,_line,p,0,ps[0],0,ps[1],ps[2]);else w3g_add(_G,st.post,p,_line,0,ps[0],0,ps[1],ps[2]);
        }
    }
}
/// A wall of the forest: two rows of trees with roots between them and ferns at their feet.
function w3g_wall_trees(_G,_vert,_line,_a,_b,_rim,_low) {
    var st=_G.style,p=_a+w3g_range(_G,20,60),side=1;
    while(p<_b-30) {
        var off=side*w3g_range(_G,22,62)+(_rim ? (_line<W3G_SIZE*.5 ? -30 : 30) : 0),s=w3g_range(_G,.78,1.04);
        var tx=_vert ? _line+off : p,ty=_vert ? p : _line+off;
        w3g_tree(_G,tx,ty,s,false);
        if(w3g_rand(_G)<.5){var fo=-side*w3g_range(_G,60,95);w3g_add(_G,"farn_gross",_vert ? _line+fo : p+w3g_range(_G,-30,30),_vert ? p+w3g_range(_G,-30,30) : _line+fo,w3g_range(_G,0,360),w3g_range(_G,.6,.85));}
        p+=w3g_range(_G,78,112);side=-side;
    }
    // roots along the line, in the gaps between the trunks
    var nm=_low ? st.wall_lo : st.wall_hi,sz=w3g_size(_G,nm);
    if(sz[0]>0){var n=max(1,round((_b-_a)/(sz[0]*.85))),k=(_b-_a)/(n*sz[0]);
        for(var i=0;i<n;i++){var q=_a+(i+.5)*(_b-_a)/n;if(_vert)w3g_add(_G,nm,_line,q,90,k,0,.65,.96);else w3g_add(_G,nm,q,_line,0,k,0,.65,.96);}}
}
/// A tree of the forest: trunk and crown (the crown fades round the hero), a random species and turn.
function w3g_tree(_G,_x,_y,_s,_solid=true) {
    var T=w3g_wpick_tree(_G),rot=w3g_range(_G,0,360);
    if(!w3g_add(_G,T[0]+"_stamm",_x,_y,rot,_s))return false;
    w3g_add(_G,T[0]+"_krone",_x,_y,rot,_s,T[1]*_s);
    if(_solid){var r=w3g_solid_r(_G,T[0]+"_stamm")*_s;w3g_circle(_G,_x,_y,r,200*_s);array_push(_G.solids,[_x,_y,r+30]);}
    return true;
}
function w3g_wpick_tree(_G) {
    var A=_G.style.trees,s=0;for(var i=0;i<array_length(A);i++)s+=A[i][2];
    var r=w3g_rand(_G)*s;for(var i=0;i<array_length(A);i++){r-=A[i][2];if(r<=0)return A[i];}
    return A[0];
}
/// A piece of the clutter: solid ones block feet with the radius of the kit.
function w3g_piece(_G,_e,_x,_y,_solid) {
    var s=w3g_range(_G,_e[2],_e[3]),rot=w3g_range(_G,0,360);
    if(!w3g_add(_G,_e[0],_x,_y,rot,s,0))return false;
    if(_solid){var r=w3g_solid_r(_G,_e[0])*s,sz=w3g_size(_G,_e[0]);w3g_circle(_G,_x,_y,r,sz[2]*s);array_push(_G.solids,[_x,_y,max(r,20)+26]);}
    return true;
}

/// Events, the way down and the places of a run on clearings off the paths. Zones: the boss zone keeps none; the
/// start zone only places of the run. Two arenas and two wave circles in four other zones (as many as fit), the way
/// down in the zone farthest from the start.
function w3g_places(_G,_bz,_sz) {
    var Z=W3G_Z,pool=[];
    for(var z=0;z<9;z++)if(z!=_bz && z!=_sz)array_push(pool,z);
    for(var k=array_length(pool)-1;k>0;k--){var j=floor(w3g_rand(_G)*(k+1)),t=pool[k];pool[k]=pool[j];pool[j]=t;}
    // the way down: the zone with most links between it and the start (breadth first over the maze)
    var dist=array_create(9,-1),q=[_sz];dist[_sz]=0;
    for(var i=0;i<array_length(q);i++){var z=q[i],c=z mod 3,nb=[];
        if(c>0)array_push(nb,z-1);if(c<2)array_push(nb,z+1);if(z>=3)array_push(nb,z-3);if(z<6)array_push(nb,z+3);
        for(var j=0;j<array_length(nb);j++){var n=nb[j];if(dist[n]<0 && w3g_linked(_G,z,n)){dist[n]=dist[z]+1;array_push(q,n);}}}
    var pz=-1,pd=-1;for(var i=0;i<array_length(pool);i++){var z=pool[i];if(dist[z]>pd){pd=dist[z];pz=z;}}
    if(pz>=0){var s=w3g_site(_G,pz,140,460,220);if(is_array(s)){_G.portal=[s[0],s[1]];array_push(_G.clear,[s[0],s[1],230]);w3g_portal_build(_G,s[0],s[1]);}}
    // two arenas first (they need the most room), then two wave circles; one event a zone. An arena that finds no room
    // in a zone tries a smaller ring there (W3G_ARENA_R down to 350).
    var plan=["arena","arena","wave","wave"],taken=array_create(9,false);
    for(var e=0;e<4;e++) {
        for(var i=0;i<array_length(pool);i++) {
            var z=pool[i],s=undefined,R=W3G_ARENA_R;if(taken[z])continue;
            if(plan[e]=="arena"){while(R>=350){s=w3g_site(_G,z,R+170,R+560,R+110);if(is_array(s))break;R-=40;}}
            else s=w3g_site(_G,z,420,780,330);
            if(!is_array(s))continue;
            if(plan[e]=="arena")w3g_arena_build(_G,s[0],s[1],R);else w3g_wave_build(_G,s[0],s[1]);
            taken[z]=true;break;
        }
    }
    // places of the run: up to three per zone (also the start zone)
    for(var z=0;z<9;z++) {
        if(z==_bz)continue;
        for(var k=0;k<3;k++){var s=w3g_site(_G,z,170,640,200);if(!is_array(s))break;array_push(_G.sites,[round(s[0]),round(s[1])]);array_push(_G.clear,[s[0],s[1],210]);}
    }
}
/// A free spot in zone _z between _d0 and _d1 from the nearest path, clear of every clearing by _r; undefined if none.
function w3g_site(_G,_z,_d0,_d1,_r) {
    var Z=W3G_Z,x0=(_z mod 3)*Z,y0=(_z div 3)*Z,m=_r+110;
    for(var t=0;t<260;t++) {
        var xx=x0+w3g_range(_G,m,Z-m),yy=y0+w3g_range(_G,m,Z-m),d=w3g_pdist(_G,xx,yy);
        if(d<_d0 || d>_d1 || !w3g_spot_ok(_G,xx,yy,_r,false))continue;
        return [xx,yy];
    }
    return undefined;
}
/// The point of the paths nearest to (_x, _y).
function w3g_path_near(_G,_x,_y) {
    var best=100000,bx=_x,by=_y,P=_G.paths;
    for(var i=0;i<array_length(P);i++) {
        var e=P[i],vx=e[2]-e[0],vy=e[3]-e[1],l2=max(1,vx*vx+vy*vy),t=clamp(((_x-e[0])*vx+(_y-e[1])*vy)/l2,0,1),qx=e[0]+vx*t,qy=e[1]+vy*t,d=point_distance(_x,_y,qx,qy);
        if(d<best){best=d;bx=qx;by=qy;}
    }
    return [bx,by];
}
/// Arena (K73): a ring of wall with one door toward the nearest path; the door closes while its guardian fights
/// (scripts/map_events). The ring blocks feet as a chain of islands; a short path leads from the door to the path.
function w3g_arena_build(_G,_x,_y,_R=W3G_ARENA_R) {
    var st=_G.style,R=_R,near=w3g_path_near(_G,_x,_y),dd=point_direction(_x,_y,near[0],near[1]),half=radtodeg(165/R);
    // the segments fill the ring from one door post to the other
    var sz=w3g_size(_G,st.ring_hi),slen=max(120,sz[0]*st.ring_s[0]),arc=360-2*half,n=max(10,round(degtorad(arc)*R/slen)),seg=arc/n,k=(degtorad(seg)*R)/max(1,sz[0]);
    for(var i=0;i<n;i++) {
        var ang=dd+half+(i+.5)*seg;
        var px=_x+lengthdir_x(R,ang),py=_y+lengthdir_y(R,ang),south=lengthdir_y(1,ang)>.25,nm=south ? st.ring_lo : st.ring_hi;
        w3g_add(_G,nm,px,py,ang+90,k,0,st.ring_s[1],st.ring_s[2]);
    }
    for(var a=0;a<360;a+=7) { // islands along the ring, the door left open
        if(abs(angle_difference(a,dd))<half)continue;
        w3g_circle(_G,_x+lengthdir_x(R,a),_y+lengthdir_y(R,a),46,lengthdir_y(1,a)>.25 ? 60 : 140); // height only for the moon shadow
    }
    for(var s=-1;s<=1;s+=2){var pa=dd+s*half,px=_x+lengthdir_x(R,pa),py=_y+lengthdir_y(R,pa);w3g_add(_G,st.door_post,px,py,0,1);w3g_circle(_G,px,py,30,150);}
    if(st.seal!="")w3g_add(_G,st.seal,_x,_y,0,1,-.6);
    var fx=_x+lengthdir_x(R,dd),fy=_y+lengthdir_y(R,dd);
    array_push(_G.paths,[fx,fy,near[0],near[1],W3G_PATH*.8,false]);
    array_push(_G.clear,[_x,_y,R+150]);
    array_push(_G.events,{kind:"arena",x:_x,y:_y,r:R,door:dd,dx:fx,dy:fy,half:half});
    var f=st.fire;w3g_add(_G,f,_x+lengthdir_x(R-90,dd+90),_y+lengthdir_y(R-90,dd+90),0,.9);w3g_add(_G,f,_x+lengthdir_x(R-90,dd-90),_y+lengthdir_y(R-90,dd-90),0,.9);
}
/// Wave circle (K73): stones in a ring round a clearing; standing in it calls three waves (scripts/map_events).
function w3g_wave_build(_G,_x,_y) {
    var st=_G.style,R=300;
    for(var i=0;i<8;i++){var a=i*45+22.5,px=_x+lengthdir_x(R,a),py=_y+lengthdir_y(R,a);w3g_add(_G,st.stone,px,py,a+90,st.stone_s);w3g_circle(_G,px,py,24,90);}
    array_push(_G.clear,[_x,_y,R+60]);
    array_push(_G.events,{kind:"wave",x:_x,y:_y,r:R});
}
/// The way down to the next stage: an arch of the kit facing south; it wakes when the tasks of the stage are done.
function w3g_portal_build(_G,_x,_y) {
    var st=_G.style,sz=w3g_size(_G,st.portal),hw=max(90,sz[0]*.5-26);
    w3g_add(_G,st.portal,_x,_y,0,1);
    w3g_circle(_G,_x-hw,_y,26,150);w3g_circle(_G,_x+hw,_y,26,150);
}
/// Lamps along the paths, at alternating sides.
function w3g_lamps(_G) {
    var st=_G.style,P=_G.paths,side=1,ls=variable_struct_exists(st,"lamp_s") ? st.lamp_s : [1,1,1],acc=w3g_range(_G,100,400);
    for(var i=0;i<array_length(P);i++) {
        var e=P[i],len=point_distance(e[0],e[1],e[2],e[3]);if(e[5] || len<1)continue;
        var ux=(e[2]-e[0])/len,uy=(e[3]-e[1])/len,t=acc;
        while(t<len) {
            var off=W3G_PATH*.5+34,lx=e[0]+ux*t-uy*off*side,ly=e[1]+uy*t+ux*off*side;
            if(w3g_spot_ok(_G,lx,ly,20,false) && !w3g_near_wall(lx,ly,120) && w3g_pdist(_G,lx,ly)>W3G_PATH*.5+10){
                w3g_add(_G,st.lamp,lx,ly,0,ls[0],0,ls[1],ls[2]);w3g_circle(_G,lx,ly,max(12,w3g_solid_r(_G,st.lamp)*ls[0]),90);array_push(_G.solids,[lx,ly,40]);side=-side;}
            t+=st.lamp_gap;
        }
        acc=t-len;
        // flat pieces along the path (stone slabs of the forest)
        if(array_length(st.pathdecals)>0)for(var d=w3g_range(_G,40,160);d<len;d+=w3g_range(_G,120,260)) {
            var o=w3g_range(_G,-W3G_PATH*.45,W3G_PATH*.45),px=e[0]+ux*d-uy*o,py=e[1]+uy*d+ux*o,pe=w3g_wpick(_G,st.pathdecals);
            if(w3g_spot_ok(_G,px,py,0,false))w3g_add(_G,pe[0],px,py,w3g_range(_G,0,360),w3g_range(_G,pe[2],pe[3]),-.5);
        }
    }
}
/// Clutter of one zone: groves and single trees, solid pieces, plants and flat pieces, off the paths and clearings;
/// patches of the ground map.
function w3g_scatter(_G,_z) {
    var st=_G.style,Z=W3G_Z,x0=(_z mod 3)*Z,y0=(_z div 3)*Z,mg=110;
    // groves: a few trees round a centre
    for(var g=0;g<st.groves;g++) {
        var cx=x0+w3g_range(_G,mg,Z-mg),cy=y0+w3g_range(_G,mg,Z-mg),n=3+floor(w3g_rand(_G)*5);
        for(var i=0;i<n;i++){var tx=cx+w3g_range(_G,-230,230),ty=cy+w3g_range(_G,-180,180),s=w3g_range(_G,.78,1.04);
            if(w3g_spot_ok(_G,tx,ty,70) && !w3g_near_wall(tx,ty,150) && w3g_solid_ok(_G,tx,ty,60))w3g_tree(_G,tx,ty,s);}
    }
    var i=0;
    for(var t=0;i<st.tree_n && t<st.tree_n*6;t++){var tx=x0+w3g_range(_G,mg,Z-mg),ty=y0+w3g_range(_G,mg,Z-mg),s=w3g_range(_G,.76,1.04);
        if(w3g_spot_ok(_G,tx,ty,70) && !w3g_near_wall(tx,ty,150) && w3g_solid_ok(_G,tx,ty,60)){w3g_tree(_G,tx,ty,s);i++;}}
    i=0;
    for(var t=0;i<st.solid_n && t<st.solid_n*8;t++){var e=w3g_wpick(_G,st.solids),r=max(24,w3g_solid_r(_G,e[0])*e[3]),px=x0+w3g_range(_G,mg,Z-mg),py=y0+w3g_range(_G,mg,Z-mg);
        if(w3g_spot_ok(_G,px,py,r+20) && !w3g_near_wall(px,py,140) && w3g_solid_ok(_G,px,py,r)){w3g_piece(_G,e,px,py,true);i++;}}
    i=0;
    for(var t=0;i<st.plant_n && t<st.plant_n*4;t++){var e=w3g_wpick(_G,st.plants),px=x0+w3g_range(_G,60,Z-60),py=y0+w3g_range(_G,60,Z-60);
        if(w3g_spot_ok(_G,px,py,20)){w3g_piece(_G,e,px,py,false);i++;}}
    i=0;
    for(var t=0;i<st.decal_n && t<st.decal_n*3;t++){var e=w3g_wpick(_G,st.decals),px=x0+w3g_range(_G,60,Z-60),py=y0+w3g_range(_G,60,Z-60);
        if(w3g_spot_ok(_G,px,py,0,false)){w3g_add(_G,e[0],px,py,w3g_range(_G,0,360),w3g_range(_G,e[2],e[3]),-.5);i++;}}
    for(var p=0;p<array_length(st.patches);p++) { // patches of the ground map: [channel, count per zone, radius min, max, strength]
        var e=st.patches[p],n=e[1];
        for(var i=0;i<n;i++)array_push(_G.paint,[e[0],x0+w3g_range(_G,0,Z),y0+w3g_range(_G,0,Z),w3g_range(_G,e[2],e[3]),e[4]]);
    }
}
/// Floor tiles of the sunken temple over the whole map except the boss block (its own tiles are copied).
function w3g_tiles(_G) {
    var T=_G.style.tiles;if(array_length(T)==0)return;
    var b=_G.block,c=96,n=ceil(W3G_SIZE/c),tot=0;for(var i=0;i<array_length(T);i++)tot+=T[i][1];
    for(var r=0;r<n;r++)for(var q=0;q<n;q++) {
        var xx=q*c+c*.5,yy=r*c+c*.5;
        if(xx>b[0]-c*.5 && xx<b[2]+c*.5 && yy>b[1]-c*.5 && yy<b[3]+c*.5)continue;
        var w=w3g_rand(_G)*tot,nm=T[0][0];for(var i=0;i<array_length(T);i++){w-=T[i][1];if(w<=0){nm=T[i][0];break;}}
        array_push(_G.place,[nm,xx,yy,5.8,floor(w3g_rand(_G)*4)*90,1,1,1,0]);
    }
}

// ---------------- Kit loader of a generated map (w3_kit_load) ----------------
/// The placements of a generated map in the 9-number form of kit.json: those of the boss block moved into the boss
/// zone, then the generated ones (by name). Lights, flames, closures of the gates, openings and deep water of the
/// block move with it.
function w3g_kit_place(_k,_out,_G) {
    var P=_k.place,n=array_length(P) div 9,X=_G.src,dx=_G.dx,dy=_G.dy,Q=[];
    for(var i=0;i<n;i++) {
        var o=i*9,xx=P[o+1],yy=P[o+2];if(xx<X[0] || xx>X[2] || yy<X[1] || yy>X[3])continue;
        array_push(Q,P[o],xx+dx,yy+dy,P[o+3],P[o+4],P[o+5],P[o+6],P[o+7],P[o+8]);
    }
    var flags={};for(var i=0;i<n;i++)flags[$ string(P[i*9])]=P[i*9+8];
    for(var i=0;i<array_length(_G.place);i++) {
        var e=_G.place[i];if(!variable_struct_exists(_out.idx,e[0]))continue;
        var pc=_out.idx[$ e[0]],f=e[8];
        if(f<0)f=variable_struct_exists(flags,string(pc)) ? flags[$ string(pc)] : (string_pos("_krone",e[0])>0 ? 2 : (w3g_size(_G,e[0])[2]<3 ? 0 : 1));
        array_push(Q,pc,e[1],e[2],e[3],e[4],e[5],e[6],e[7],f);
    }
    return Q;
}
/// Lights or flames of the block (4 numbers each) moved, then the generated ones.
function w3g_kit_marks(_src,_G,_gen) {
    var X=_G.src,out=[];
    for(var i=0;i+3<array_length(_src);i+=4){var xx=_src[i+1],yy=_src[i+2];if(xx<X[0] || xx>X[2] || yy<X[1] || yy>X[3])continue;array_push(out,[_src[i],xx+_G.dx,yy+_G.dy,_src[i+3]]);}
    for(var i=0;i<array_length(_gen);i++)array_push(out,_gen[i]);
    return out;
}
/// The ground map of a generated map (2048 texels over the map): the block copied from the map of Codex, patches and
/// paths painted into the channels of the world's layers. Returns the sprite (owned by the kit).
function w3g_ground(_out,_dir,_g,_G) {
    var res=2048,k=res/W3G_SIZE,sf=surface_create(res,res),mp=_out.spr[$ _g.map],ms=4096/max(1,sprite_get_width(mp)),X=_G.src;
    var tf=gpu_get_texfilter();
    surface_set_target(sf);draw_clear_alpha(c_black,1);
    gpu_set_texfilter(true);
    gpu_set_blendmode(bm_max);
    var st=_G.style,b=_G.block;
    for(var i=0;i<array_length(_G.paint);i++) {
        var e=_G.paint[i];if(e[1]+e[3]>b[0] && e[1]-e[3]<b[2] && e[2]+e[3]>b[1] && e[2]-e[3]<b[3])continue;
        var v=round(255*e[4]);gpu_set_colorwriteenable(e[0]==0,e[0]==1,e[0]==2,false);
        draw_circle_colour(e[1]*k,e[2]*k,e[3]*k,make_color_rgb(v,v,v),c_black,false);
    }
    // the clearings of the events and places: the bare base under them
    gpu_set_blendmode_ext(bm_zero,bm_inv_src_alpha);gpu_set_colorwriteenable(true,true,true,false);
    for(var i=0;i<array_length(_G.events);i++){var e=_G.events[i];draw_circle_colour(e.x*k,e.y*k,(e.r+40)*k,c_white,c_white,false);}
    gpu_set_blendmode(bm_max);
    // the block, as it is in the map of Codex (all four layers)
    gpu_set_colorwriteenable(true,true,true,true);gpu_set_blendenable(false);
    draw_sprite_part_ext(mp,0,X[0]/ms,X[1]/ms,(X[2]-X[0])/ms,(X[3]-X[1])/ms,(X[0]+_G.dx)*k,(X[1]+_G.dy)*k,ms*k,ms*k,c_white,1);
    gpu_set_blendenable(true);gpu_set_blendmode(bm_max);
    if(st.path_ch>=0) { // the paths: soft discs along each
        gpu_set_colorwriteenable(st.path_ch==0,st.path_ch==1,st.path_ch==2,false);
        for(var i=0;i<array_length(_G.paths);i++) {
            var e=_G.paths[i],len=point_distance(e[0],e[1],e[2],e[3]),r=e[4]*.62,steps=max(1,ceil(len/24));
            for(var j=0;j<=steps;j++){var t=j/steps;draw_circle_colour(lerp(e[0],e[2],t)*k,lerp(e[1],e[3],t)*k,r*k,c_white,c_black,false);}
        }
    }
    gpu_set_colorwriteenable(true,true,true,true);gpu_set_blendmode(bm_normal);gpu_set_texfilter(tf);
    surface_reset_target();
    var spr=sprite_create_from_surface(sf,0,0,res,res,false,false,0,0);surface_free(sf);
    return spr;
}
