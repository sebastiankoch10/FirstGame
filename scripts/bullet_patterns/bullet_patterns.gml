/// Bullet hell (playtest 09.12.2026, docs/Design/Kampf & Begegnungen.md 7 "Geschosse und Schussmuster"): one base shot
/// for every enemy (the "Perle", user 10.12.2026, coloured by the family of the shooter), a library of named patterns and
/// emitters that fire them wave by wave. The shots live in global.hostile_bullets with the field bp (their colour
/// family); boss_hazards_step moves them (bp_move) and hits the small core of the hero (player_core_hit). Every shot flies
/// PLAYER_CORE_H above the ground (spawned that high above its shooter's feet, aimed at the hero's core). Rares of the
/// forest and elites fire the large patterns, the ordinary enemies short salvos and fans with pauses (mix by rank, user
/// 10.12.2026, bp_crowd_step); the main bosses keep their own written attacks. All numbers are first, untested design
/// values (balancing only after the user's playtest).
#macro BP_RADIUS 7       // radius of a shot (the Perle is 13 px; the hero is hit only within 4 px of his core)
#macro BP_CAP 300        // shots alive at once, all shooters together (600 until K61, 11.12.2026: at least 30 fps)
#macro BP_MUZZLE 12      // a shot starts this far ahead of its shooter's middle, clear of the body (visual-qa 10.12.2026)
#macro BP_GUARD .5       // seconds after a shot hit in which further shots fly through the hero (no stacking)
#macro BP_QUIET_FROM 20  // shots within 400 px of the hero from which own effects grow quieter (G5)
#macro BP_QUIET_FULL 120 // ... and with which they are fully damped (style_ramp_begin)
/// The library. shape: fan, ring, spiral, wave, grid, salvo, flower. n: shots of one wave; spread: width of a fan
/// (degrees) or the distance of the shots of a grid (px); speed px/s; waves, gap: number of waves and seconds between
/// them; turn: degrees the pattern turns from wave to wave; hole: open lane of a ring (degrees) or of a grid (shots);
/// curve: degrees per second a shot of a flower bends (every second one the other way); wob, wob_hz: sideways swing of
/// a wave (px, per second); aim: towards the hero (else a free start angle). rest: pause of the shooter afterwards (s).
function bp_defs() {
    static d={
        fan:{shape:"fan",n:5,spread:50,speed:150,waves:1,gap:0,turn:0,aim:true,rest:2.6},
        fan_small:{shape:"fan",n:3,spread:28,speed:140,waves:1,gap:0,turn:0,aim:true,rest:0},
        fan_wide:{shape:"fan",n:9,spread:110,speed:135,waves:2,gap:.45,turn:0,aim:true,rest:3.2},
        ring:{shape:"ring",n:16,speed:120,waves:1,gap:0,turn:0,hole:40,aim:false,rest:3},
        ring_double:{shape:"ring",n:18,speed:115,waves:2,gap:.5,turn:10,hole:36,aim:false,rest:3.6},
        spiral:{shape:"spiral",n:3,speed:125,waves:14,gap:.11,turn:17,aim:false,rest:3.8},
        wave:{shape:"wave",n:3,spread:30,speed:120,waves:4,gap:.35,turn:0,wob:22,wob_hz:1.6,aim:true,rest:3.2},
        grid:{shape:"grid",n:7,spread:44,speed:105,waves:3,gap:.6,turn:0,hole:1,aim:true,rest:3.6},
        salvo:{shape:"salvo",n:1,speed:190,waves:3,gap:.16,turn:0,aim:true,rest:2.4},
        flower:{shape:"flower",n:12,speed:95,waves:2,gap:.7,turn:15,curve:48,aim:false,rest:3.8}
    };
    return d;
}
/// The Rares of the forest fire about half the shots of the library pattern (K61, user 10.12.2026: the frame rate broke
/// down under their salvos; the agent's recommendation accepted in the plan): the flower six instead of twelve a wave,
/// the spiral every second wave with twice the turn (the same sweep and time). The ring keeps its sixteen, its lane
/// must stay the one way through (with eight every gap was as wide as the lane, visual-qa 11.12.2026): the wisp fires it
/// half as often instead (forest_enemies). The salvo of the snake keeps its three shots. Elites keep the full patterns.
/// First values, untested.
function bp_rare_mods(_name) {
    static M={flower:{n:6},spiral:{waves:7,gap:.22,turn:34}};
    return variable_struct_exists(M,_name) ? M[$ _name] : undefined;
}
/// Colour family of a shooter: an element ramp of the style system (never steel: enemy shots are never grey or white).
/// Skeletons and their elites: arcane (the dark ball of the dragon); creatures of the forest: blood (8, since K70 on
/// 17.12.2026, before nature green; user: the green balls looked bad); wisps: lightning.
function bp_family(_e) {
    if(!instance_exists(_e))return 4;
    if(variable_instance_exists(_e,"bp_fam"))return _e.bp_fam;
    if(variable_instance_exists(_e,"forest_role") && _e.forest_role!="")return string_pos("wisp",_e.forest_role)==1 ? 3 : 8;
    return 4;
}
function bp_list() {if(!variable_global_exists("bp_emitters") || !is_array(global.bp_emitters))global.bp_emitters=[];return global.bp_emitters;}
function bp_reset() {global.bp_emitters=[];global.bp_sound_t=-1;global.bp_near=0;global.bp_crowd_budget=0;global.bp_quiet=0;}
/// Starts pattern _name at _src (the shooter: the emitter follows it and stops when it dies). _owner owns the shots
/// (the spawner for ordinary enemies and elites, so their shots fly on after a kill; the boss for bosses); _dmg: damage
/// of one shot; _mods: values that replace those of the library; _charge: seconds the shooter glows at its muzzle
/// before the first wave (the visible wind-up, Kampf & Begegnungen 7). Returns the emitter.
function bp_fire(_src,_owner,_name,_dmg,_mods=undefined,_charge=.4) {
    var D=bp_defs(),def=variable_struct_exists(D,_name) ? D[$ _name] : D.fan;
    if(is_struct(_mods)){def=variable_clone(def);var k=variable_struct_get_names(_mods);for(var i=0;i<array_length(k);i++)def[$ k[i]]=_mods[$ k[i]];}
    var pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone,aim=instance_exists(pl) ? point_direction(_src.x,_src.y,pl.x,pl.y) : 270; // at core height: the ground direction
    var em={src:_src,owner:_owner,def:def,name:_name,aim:aim,free:irandom(359),wave:0,t:_charge,charge:_charge,dmg:_dmg,fam:bp_family(_src)};
    array_push(bp_list(),em);
    return em;
}
/// Emitters (ObjectController Step through boss_world_step): every wave on its time.
function bp_step(_dt) {
    var L=bp_list();bp_crowd_step(_dt);
    for(var i=array_length(L)-1;i>=0;i--) {
        var em=L[i];
        if(!instance_exists(em.src) || em.src.hp<=0 || !instance_exists(em.owner)){array_delete(L,i,1);continue;}
        em.t-=_dt;
        while(em.t<=0 && em.wave<em.def.waves){bp_wave(em);em.wave++;em.t+=max(.02,em.def.gap);}
        if(em.wave>=em.def.waves)array_delete(L,i,1);
    }
    // the core of the hero shows while shots are near (Leitbild G4): 0..1; own effects grow quieter with the number of
    // shots around the hero (G5, plan 09.12.2026: BP_QUIET_FROM shots start it, BP_QUIET_FULL give the full damping)
    var near=0,cnt=0;
    if(instance_exists(ObjectPlayer) && array_length(global.hostile_bullets)>0){var c=player_core(ObjectPlayer);
        for(var j=0;j<array_length(global.hostile_bullets);j++){var b=global.hostile_bullets[j],d=abs(b.x-c.x)+abs(b.y-c.y);if(d<170)near=max(near,1-d/170);if(d<400)cnt++;}}
    global.bp_near=lerp(variable_global_exists("bp_near") ? global.bp_near : 0,near,1-exp(-10*_dt));
    global.bp_quiet=lerp(variable_global_exists("bp_quiet") ? global.bp_quiet : 0,clamp((cnt-BP_QUIET_FROM)/(BP_QUIET_FULL-BP_QUIET_FROM),0,1),1-exp(-4*_dt));
}
/// One wave of emitter _em.
function bp_wave(_em) {
    var D=_em.def,o=_em.src,ox=o.x,oy=o.y-PLAYER_CORE_H,pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    if(D.aim && instance_exists(pl) && (D.shape=="salvo" || D.shape=="wave" || D.shape=="grid"))_em.aim=point_direction(ox,oy,pl.x,pl.y-PLAYER_CORE_H); // aimed patterns follow the hero
    var base=(D.aim ? _em.aim : _em.free)+D.turn*_em.wave;
    switch(D.shape) {
        case "fan": case "wave": case "salvo":
            for(var k=0;k<D.n;k++){var a=D.n>1 ? base+(k/(D.n-1)-.5)*D.spread : base;
                bp_shot(_em,ox,oy,a,D.speed,0,D.shape=="wave" ? D.wob*((k mod 2) ? -1 : 1) : 0,D.shape=="wave" ? D.wob_hz : 0);}
            break;
        case "ring": case "spiral": case "flower":
            var hole=variable_struct_exists(D,"hole") ? D.hole : 0,lane=_em.free+D.turn*_em.wave;
            for(var k=0;k<D.n;k++){var a=base+k*360/D.n;if(hole>0 && abs(angle_difference(a,lane))<hole*.5)continue;
                bp_shot(_em,ox,oy,a,D.speed,D.shape=="flower" ? D.curve*((k mod 2) ? -1 : 1) : 0,0,0);}
            break;
        case "grid":
            var side=base+90,skip=(_em.wave*3+1) mod D.n; // the open lane wanders from wave to wave
            for(var k=0;k<D.n;k++){if(abs(k-skip)<D.hole)continue;var off=(k-(D.n-1)*.5)*D.spread;bp_shot(_em,ox+lengthdir_x(off,side),oy+lengthdir_y(off,side),base,D.speed,0,0,0);}
            break;
    }
    bp_sound();
}
function bp_shot(_em,_x,_y,_dir,_speed,_curve,_wob,_wob_hz) {
    if(array_length(global.hostile_bullets)>=BP_CAP)return undefined;
    _x+=lengthdir_x(BP_MUZZLE,_dir);_y+=lengthdir_y(BP_MUZZLE,_dir);
    var b={owner:_em.owner,x:_x,y:_y,px:_x,py:_y,vx:lengthdir_x(_speed,_dir),vy:lengthdir_y(_speed,_dir),radius:BP_RADIUS,age:0,life:5,damage:_em.dmg,
        bp:_em.fam,curve:_curve,wob:_wob,wob_hz:_wob_hz};
    array_push(global.hostile_bullets,b);
    return b;
}
/// Flight of a pattern shot: bend (flower), path, sideways swing (wave). Called by boss_hazards_step instead of the
/// straight step of the other shots.
function bp_move(_b,_dt) {
    if(_b.curve!=0){var sp=point_distance(0,0,_b.vx,_b.vy),dir=point_direction(0,0,_b.vx,_b.vy)+_b.curve*_dt;_b.vx=lengthdir_x(sp,dir);_b.vy=lengthdir_y(sp,dir);}
    _b.px+=_b.vx*_dt;_b.py+=_b.vy*_dt;
    if(_b.wob!=0){var s=sin((_b.age+_dt)*_b.wob_hz*2*pi)*_b.wob,sp=max(1,point_distance(0,0,_b.vx,_b.vy));_b.x=_b.px-_b.vy/sp*s;_b.y=_b.py+_b.vx/sp*s;}
    else{_b.x=_b.px;_b.y=_b.py;}
}
/// One shared sound for shots (user 09.12.2026: "ein gemeinsamer Ton fuer Geschosse, vorerst bei allen"), at most every
/// 0.12 s however many shooters fire.
function bp_sound() {
    var t=variable_global_exists("round_seconds") ? global.round_seconds : 0;
    if(!variable_global_exists("bp_sound_t") || t<global.bp_sound_t || t-global.bp_sound_t>=.12){global.bp_sound_t=t;fg_sfx("dragon_void");}
}
/// Melee cuts hostile shots (Kampf & Begegnungen 7 (3)): every shot in the sector around (_x,_y) between the angles
/// _a0 and _a1 (degrees, unwrapped: _a1-_a0 is the swept width, up to a full turn) within _r is gone with a spark. Held (ObjectSwordHitbox) and Samurai (heavy_sweep).
function bp_cut_sector(_x,_y,_r,_a0,_a1) {
    if(!variable_global_exists("hostile_bullets"))return 0;
    var L=global.hostile_bullets,n=0,mid=(_a0+_a1)*.5,half=abs(_a1-_a0)*.5+6,full=half>=180; // no wrap: a sweep of 180 degrees and more stays itself
    for(var i=array_length(L)-1;i>=0;i--){var b=L[i];
        if(abs(b.x-_x)>_r+8 || abs(b.y-_y)>_r+8 || point_distance(_x,_y,b.x,b.y)>_r+8 || (!full && abs(angle_difference(point_direction(_x,_y,b.x,b.y),mid))>half))continue;
        if(variable_struct_exists(b,"bv2_kind") && b.bv2_kind=="swamp_spit")continue; // the spit of the swamp lands as an area
        array_delete(L,i,1);n++;
        if(n<=6)impact_add(b.x,b.y,"sword",point_direction(_x,_y,b.x,b.y));
    }
    if(n>0){var T=run_totals();T.shots_cut=(variable_struct_exists(T,"shots_cut") ? T.shots_cut : 0)+n;}
    return n;
}
function bp_cut_arc(_x,_y,_dir,_half,_r) {return bp_cut_sector(_x,_y,_r,_dir-_half,_dir+_half);}
/// Crowd fire (user 10.12.2026, mix by rank): ordinary enemies near the hero fire short salvos and fans with pauses. A
/// budget of volleys per second, rising with the minute, picks one shooter at a time: on screen, within reach, its own
/// pause over; elites, rares of the forest, dummies without damage and bosses never. First, untested design values.
function bp_crowd_config() {static c={rate0:.8,rate30:2.4,reach:380,near:60,pause:5,pause_rand:2,names:["fan_small","salvo"]};return c;}
function bp_crowd_step(_dt) {
    if(!instance_exists(ObjectPlayer) || global.game_paused || (variable_global_exists("bp_crowd_off") && global.bp_crowd_off))return;
    var c=bp_crowd_config(),t=variable_global_exists("round_seconds") ? global.round_seconds : 0,rate=lerp(c.rate0,c.rate30,clamp(t/1800,0,1));
    global.bp_crowd_budget=min(1.5,(variable_global_exists("bp_crowd_budget") ? global.bp_crowd_budget : 0)+rate*_dt);
    if(global.bp_crowd_budget<1)return;
    var pl=ObjectPlayer,best=noone,bs=1000000,px=pl.x,py=pl.y;
    with(ObjectMonster) {
        if(hp<=0 || damage<=0 || (variable_instance_exists(id,"elite") && elite) || (variable_instance_exists(id,"forest_role") && forest_role!=""))continue;
        if(variable_instance_exists(id,"bp_next") && t<bp_next)continue;
        var d=point_distance(x,y,px,py);if(d>c.reach || d<c.near)continue;
        var sc=d+random(160);if(sc<bs){bs=sc;best=id;}
    }
    if(!instance_exists(best) || !combat_target_visible(best)){if(instance_exists(best))best.bp_next=t+1;global.bp_crowd_budget=1;return;}
    var own=elite_owner();if(!instance_exists(own))return;
    global.bp_crowd_budget-=1;best.bp_next=t+c.pause+random(c.pause_rand);
    var k=variable_instance_exists(best,"bp_shots") ? best.bp_shots : 0;best.bp_shots=k+1;
    bp_fire(best,own,c.names[k mod array_length(c.names)],best.damage);
}
/// The shots of the bullet hell (the "Perle", user 10.12.2026): first every glow (added light in the colour of its
/// family), then the shots family by family through its ramp (spr_fx_en_shot is grey: 56 shadow, 128 body, 204 light,
/// 255 core). The core breathes (four pictures), the shot never turns. In the 3D level each stands upright at its place.
function bp_draw_all() {
    bp_charge_draw(); // the wind-up shows even while no shot flies
    var L=global.hostile_bullets,n=array_length(L);if(n==0)return;
    if(global.w3_fx){bp_draw_batched(L,n);return;} // the 3D level: a few batches (K61)
    var fams=[];
    gpu_set_blendmode(bm_add);
    for(var i=0;i<n;i++){var b=L[i];if(!variable_struct_exists(b,"bp"))continue;if(!array_contains(fams,b.bp))array_push(fams,b.bp);
        var up=w3_fx_up(b.x,b.y+PLAYER_CORE_H),pulse=.8+.2*sin(b.age*12);draw_sprite_ext(spr_fx_en_shot_glow,0,round(b.x),round(b.y),1,1,0,style_ramp(b.bp,1)[2],.22*pulse);w3_fx_end(up);}
    gpu_set_blendmode(bm_normal);
    for(var f=0;f<array_length(fams);f++){var on=style_ramp_begin(fams[f],1,true);
        for(var i=0;i<n;i++){var b=L[i];if(!variable_struct_exists(b,"bp") || b.bp!=fams[f])continue;
            var up=w3_fx_up(b.x,b.y+PLAYER_CORE_H);draw_sprite(spr_fx_en_shot,floor(b.age*10) mod 4,round(b.x),round(b.y));w3_fx_end(up);}
        style_ramp_end(on);}
}
/// The shots of the 3D level in a few draw calls (K61, at least 30 fps under the salvos of many Rares): the glows in
/// one vertex buffer, the Perlen in one per colour family, every shot upright at its core height like w3_fx_up
/// (w3_anchor once per shot, w3_anchor_quad per picture). The same picture and the same order as the single path above
/// (glows, then the families as they first appear, each in the order of the list: the newest shot on top), which set
/// two matrices per shot and so broke the batch twice per shot. Should the frames of the Perle lie on different texture
/// pages, each family is split by frame (then overlapping shots of one family stack by frame, visual-qa 11.12.2026).
function bp_draw_batched(_L,_n) {
    static st=undefined;
    if(is_undefined(st)) {
        var inf=sprite_get_info(spr_fx_en_shot),one=true;
        for(var f=1;f<array_length(inf.frames);f++)if(inf.frames[f].texture!=inf.frames[0].texture)one=false;
        st={q:[],g:bp_quad_of(spr_fx_en_shot_glow,0),gvb:vertex_create_buffer(),vb:array_create(72,-1),one:one};
        for(var f=0;f<sprite_get_number(spr_fx_en_shot);f++)array_push(st.q,bp_quad_of(spr_fx_en_shot,f));
    }
    var fmt=w3_vformat(),G=st.gvb,g=st.g,nq=array_length(st.q),gcol=array_create(9,-1),bucket=array_create(72,0),keys=[],d3=b3d_any();
    vertex_begin(G,fmt);
    for(var i=0;i<_n;i++){var b=_L[i],fam=b[$ "bp"];if(is_undefined(fam))continue;fam=clamp(fam,0,8); // style_ramp clamps the same way
        if(d3 && !is_undefined(b[$ "dragon_void"]))continue; // the dragon's shots are 3D bodies (scripts/dragon3d)
        var key=st.one ? fam*8 : fam*8+(floor(b.age*10) mod nq),bx=round(b.x),by=round(b.y),ay=b.y+PLAYER_CORE_H;
        if(!is_array(bucket[key])){bucket[key]=[];array_push(keys,key);}array_push(bucket[key],b);
        if(gcol[fam]<0)gcol[fam]=style_ramp(fam,1)[2];
        w3_anchor(b,b.x,ay);
        w3_anchor_quad(G,b,b.x,ay,bx+g.x0,by+g.y0,bx+g.x1,by+g.y1,g.u0,g.v0,g.u1,g.v1,gcol[fam],.22*(.8+.2*sin(b.age*12)));}
    vertex_end(G);
    if(array_length(keys)==0)return true;
    w3_camera_set();matrix_set(matrix_world,matrix_build_identity());
    gpu_set_blendmode(bm_add);vertex_submit(G,pr_trianglelist,sprite_get_texture(spr_fx_en_shot_glow,0));gpu_set_blendmode(bm_normal);
    if(!st.one)array_sort(keys,true); // split by frame: the families in a fixed order, each with its frames
    for(var k=0;k<array_length(keys);k++){var key=keys[k],B=bucket[key];
        if(st.vb[key]==-1)st.vb[key]=vertex_create_buffer();
        var V=st.vb[key];vertex_begin(V,fmt);
        for(var i=0;i<array_length(B);i++){var b=B[i],q=st.q[floor(b.age*10) mod nq],bx=round(b.x),by=round(b.y);
            w3_anchor_quad(V,b,b.x,b.y+PLAYER_CORE_H,bx+q.x0,by+q.y0,bx+q.x1,by+q.y1,q.u0,q.v0,q.u1,q.v1,c_white,1);}
        vertex_end(V);
        var on=style_ramp_begin(key div 8,1,true);vertex_submit(V,pr_trianglelist,sprite_get_texture(spr_fx_en_shot,st.one ? 0 : key mod 8));style_ramp_end(on);}
    w3_ground(); // the state w3_fx_end leaves
    return true;
}
/// Picture rectangle of a sprite frame around its origin (trimmed on its texture page) and its texture coordinates.
function bp_quad_of(_spr,_f) {
    var uv=sprite_get_uvs(_spr,_f),x0=uv[4]-sprite_get_xoffset(_spr),y0=uv[5]-sprite_get_yoffset(_spr);
    return {x0:x0,y0:y0,x1:x0+sprite_get_width(_spr)*uv[6],y1:y0+sprite_get_height(_spr)*uv[7],u0:uv[0],v0:uv[1],u1:uv[2],v1:uv[3]};
}
/// The wind-up of a pattern: the muzzle of the shooter glows in its family colour, brighter until the first wave.
function bp_charge_draw() {
    var E=bp_list();
    gpu_set_blendmode(bm_add);
    for(var i=0;i<array_length(E);i++){var em=E[i];if(em.wave>0 || em.charge<=0 || em.t<=0 || !instance_exists(em.src))continue;
        var q=1-em.t/em.charge,up=w3_fx_up(em.src.x,em.src.y);
        draw_sprite_ext(spr_fx_en_shot_glow,0,round(em.src.x),round(em.src.y-PLAYER_CORE_H),1,1,0,style_ramp(em.fam,1)[1],.25+.55*q);w3_fx_end(up);}
    gpu_set_blendmode(bm_normal);
}
/// The core of the hero as a bright point while shots are near (Leitbild G4): white with a dark rim, 3 px.
function bp_core_draw() {
    if(!instance_exists(ObjectPlayer) || !variable_global_exists("bp_near") || global.bp_near<.05)return;
    var c=player_core(ObjectPlayer),up=w3_fx_up(ObjectPlayer.x,ObjectPlayer.y);
    draw_sprite_ext(spr_fx_en_core,0,round(c.x),round(c.y),1,1,0,c_white,global.bp_near);w3_fx_end(up);
}
