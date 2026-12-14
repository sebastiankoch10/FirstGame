/// The dragon's final fight as a scripted "ultimate" (user 02.12.2026: "designe mir einen Bosskampf ... wie ein Final
/// Fantasy 14 Ultimate Fight ... nicht die Attacke an sich veraendern, sondern das Drumherum ... hier und da eingekesselt
/// mit einer kurzen Arena, waehrend anderen Attacken, nicht bei allen ... Sachen interessant kombiniert"; free hand).
/// The nine attacks stay as they are. What is new is around them:
///   - a written timeline per HP phase (dult_timeline) instead of the rotation: fixed, learnable order;
///   - combinations: an attack whose hazards run on their own (rings, meteors, magma, board, tornados, slam, beam
///     passes) is "cut" after a few seconds, the next attack starts while its hazards still burn;
///   - the cauldron (Kessel): a wall of fire closes round the dragon and the player for some attacks; the player cannot
///     leave it, touching the wall burns; it may shrink;
///   - an intermission at half life (Himmelsbrand): the dragon rises out of reach while the field burns, then lands;
///   - an enrage in the last phase: after DULT_ENRAGE seconds the cauldron closes completely (Weltenbrand);
///   - the name of every mechanic and phase on screen like a cast bar (dult_say).
/// Only the dragon with all nine abilities (the end boss), the behemoth, the twins and the hydra (since 08.12.2026: its
/// steps in hydra_timeline, the storm flood as lift and land, steps "heads" and "shrink" of its own, combinations cut in
/// its wind-up); off with global.dult_off. Hooks: boss_encounter_next and
/// boss_encounter_flow (scripts/boss_framework_v2), bc_complex (scripts/boss_choreo: form of an attack chosen by the
/// step), apply_attack_damage (scripts/spell: out of reach while it flies), ObjectController Draw End and Draw GUI.
#macro DULT_ENRAGE 150      // seconds of the last phase before the cauldron closes (first value)
#macro DULT_WALL_SHARE .08  // damage of one touch of the cauldron wall as a share of the figure's life (first value)
function dult_enabled(_b) {
    if(variable_global_exists("dult_off") && global.dult_off)return false;
    if(!instance_exists(_b) || !variable_instance_exists(_b,"v2_kind") || !variable_instance_exists(_b,"v2_unlocked"))return false;
    if(variable_instance_exists(_b,"court"))return _b.v2_unlocked>=9;
    if(_b.v2_kind=="dragon")return _b.v2_unlocked>=9;
    return _b.v2_kind=="behemoth" || _b.v2_kind=="twins" || _b.v2_kind=="hydra"; // written fights of the other main bosses since 02.12.2026 (Boss-Design E3), the hydra since 08.12. (E4)
}
function dult_timeline_for(_b,_phase) {
    if(variable_instance_exists(_b,"court"))return _b.court.def.phases[_phase-1];
    return _b.v2_kind=="dragon" ? dult_timeline(_phase) : (_b.v2_kind=="hydra" ? hydra_timeline(_phase) : dult_timeline_kind(_b.v2_kind,_phase));
}
/// Written fights of the other main bosses (order 02.12.2026, Boss-Design E3; first version of the agent): the same
/// steps as the dragon's. Attacks a boss has not unlocked yet are skipped (3 / 6 / 9 after its encounters); cauldrons
/// come from 6 unlocked abilities on, the enrage only with all nine. Behemoth: 70 / 40 / 10 %; twins 75 / 50 / 25 %.
function dult_timeline_kind(_kind,_phase) {
    static bh={p1:{loop:1,steps:[
            {a:"say",text:"Phase 1 - Brodelnder Sumpf",phase:true},
            {a:"attack",k:"poison_spit"},
            {a:"attack",k:"grasping_roots",cut:1.5,say:"Wurzelgriff"},
            {a:"arena",r:360,dur:16,say:"Moorkessel"},
            {a:"attack",k:"growing_mushrooms",cut:3},
            {a:"attack",k:"ground_shockwave"},
            {a:"rest",t:1.2},
            {a:"attack",k:"acid_pools",cut:2,say:"Saeureregen"},
            {a:"attack",k:"travelling_mud_wave"},
            {a:"rest",t:1.2}]},
        p2:{loop:1,steps:[
            {a:"say",text:"Phase 2 - Verfaulter Grund",phase:true},
            {a:"attack",k:"bounded_brood"},
            {a:"attack",k:"poison_breath"},
            {a:"arena",r:340,dur:16,say:"Sporenkessel"},
            {a:"attack",k:"growing_mushrooms",cut:2.5},
            {a:"attack",k:"acid_pools",cut:2},
            {a:"attack",k:"ground_shockwave"},
            {a:"rest",t:1.2},
            {a:"attack",k:"travelling_mud_wave",cut:2,say:"Schlammflut"},
            {a:"attack",k:"poison_breath"},
            {a:"rest",t:1.2}]},
        p3:{loop:1,steps:[
            {a:"say",text:"Phase 3 - Verfallsbluete",phase:true},
            {a:"attack",k:"decay_bloom",cut:3},
            {a:"attack",k:"grasping_roots"},
            {a:"arena",r:330,dur:18,to:260,say:"Ertrinkender Kessel"},
            {a:"attack",k:"acid_pools",cut:2},
            {a:"attack",k:"travelling_mud_wave",cut:2},
            {a:"attack",k:"bounded_brood"},
            {a:"rest",t:1},
            {a:"attack",k:"decay_bloom",cut:2.5,say:"Doppelte Bluete"},
            {a:"attack",k:"growing_mushrooms"},
            {a:"rest",t:1.2}]},
        p4:{loop:2,steps:[
            {a:"say",text:"Phase 4 - Moorgrab",phase:true},
            {a:"arena",r:400,dur:DULT_ENRAGE,to:230,keep:true},
            {a:"attack",k:"decay_bloom",cut:2,say:"Letzte Bluete"},
            {a:"attack",k:"travelling_mud_wave",cut:1.5},
            {a:"attack",k:"poison_breath"},
            {a:"attack",k:"growing_mushrooms",cut:2},
            {a:"attack",k:"ground_shockwave"},
            {a:"attack",k:"acid_pools",cut:1.5},
            {a:"attack",k:"poison_spit"},
            {a:"rest",t:1}]}};
    static tw={p1:{loop:1,steps:[
            {a:"say",text:"Phase 1 - Zwei Flammen",phase:true},
            {a:"attack",k:"dual_salvo"},
            {a:"attack",k:"element_ring",cut:3,say:"Ring der Gegensaetze"},
            {a:"attack",k:"paired_rain"},
            {a:"rest",t:1},
            {a:"attack",k:"moving_link"},
            {a:"rest",t:1.2}]},
        p2:{loop:1,steps:[
            {a:"say",text:"Phase 2 - Kreuzfeuer",phase:true},
            {a:"arena",r:360,dur:16,say:"Kessel aus Feuer und Eis"},
            {a:"attack",k:"counter_spirals",cut:3},
            {a:"attack",k:"cross_beams"},
            {a:"attack",k:"paired_flood",cut:2},
            {a:"attack",k:"dual_salvo"},
            {a:"rest",t:1.2},
            {a:"attack",k:"element_ring",cut:2.5},
            {a:"attack",k:"moving_link",say:"Gebundene Zwillinge"},
            {a:"rest",t:1.2}]},
        p3:{loop:1,steps:[
            {a:"say",text:"Phase 3 - Vereinigung",phase:true},
            {a:"attack",k:"burning_frost",cut:2.5,say:"Brennender Frost"},
            {a:"attack",k:"paired_rain"},
            {a:"arena",r:340,dur:18,to:270,say:"Sonnenwende"},
            {a:"attack",k:"counter_spirals",cut:2.5},
            {a:"attack",k:"cross_beams",cut:2},
            {a:"attack",k:"three_stage_nova"},
            {a:"rest",t:1},
            {a:"attack",k:"paired_flood",cut:2},
            {a:"attack",k:"element_ring"},
            {a:"rest",t:1.2}]},
        p4:{loop:2,steps:[
            {a:"say",text:"Phase 4 - Ewige Zwillinge",phase:true},
            {a:"arena",r:400,dur:DULT_ENRAGE,to:230,keep:true},
            {a:"attack",k:"three_stage_nova",cut:2,say:"Doppelte Nova"},
            {a:"attack",k:"cross_beams",cut:1.5},
            {a:"attack",k:"burning_frost"},
            {a:"attack",k:"counter_spirals",cut:2},
            {a:"attack",k:"paired_flood",cut:1.5},
            {a:"attack",k:"moving_link"},
            {a:"attack",k:"dual_salvo"},
            {a:"rest",t:1}]}};
    var S=_kind=="behemoth" ? bh : tw;
    switch(_phase){case 2:return S.p2;case 3:return S.p3;case 4:return S.p4;}
    return S.p1;
}

function dult_state(_b) {
    if(!variable_instance_exists(_b,"ult") || !is_struct(_b.ult))_b.ult={phase:0,idx:0,cut:-1,air:false,hp_lock:0,form:-1,p4_t:0,enraged:false,looped:false};
    return _b.ult;
}
/// Steps: say (name on screen; phase: true for a phase title), attack (k key, form 0 simple / 1 complex, cut seconds
/// of its active state before the next step may start, say), arena (r, dur, to: shrink to, keep: stays into the next
/// phase), rest (t), lift and land (the intermission). loop: index where the timeline repeats.
function dult_timeline(_phase) {
    static p1={loop:1,steps:[
        {a:"say",text:"Phase 1 - Glutherz",phase:true},
        {a:"attack",k:"beam"},
        {a:"attack",k:"stomp",form:0},
        {a:"arena",r:360,dur:17,say:"Glutkessel"},
        {a:"attack",k:"vortex",form:0,cut:3},
        {a:"attack",k:"arc",form:0},
        {a:"rest",t:1.2},
        {a:"attack",k:"meteor",form:0,cut:2.5,say:"Sternenfall"},
        {a:"attack",k:"slam"},
        {a:"rest",t:1.2}]};
    static p2={loop:1,steps:[
        {a:"say",text:"Phase 2 - Aschenring",phase:true},
        {a:"attack",k:"vortex",form:1,cut:3,say:"Labyrinth der Flammen"},
        {a:"attack",k:"void"},
        {a:"rest",t:1},
        {a:"attack",k:"beam",form:0},
        {a:"attack",k:"stomp",form:1,cut:1.2,say:"Brennendes Brett"},
        {a:"attack",k:"beam",form:0},
        {a:"arena",r:330,dur:16,say:"Sturmkessel"},
        {a:"attack",k:"vortex",form:0,cut:2.5},
        {a:"attack",k:"wind"},
        {a:"rest",t:1.2}]};
    static p3={loop:10,steps:[
        {a:"lift",say:"Himmelsbrand"},
        {a:"arena",r:430,dur:24,to:300},
        {a:"attack",k:"meteor",form:1,cut:3},
        {a:"attack",k:"vortex",form:0,cut:3},
        {a:"attack",k:"vortex",form:1,cut:4},
        {a:"attack",k:"meteor",form:1},
        {a:"land"},
        {a:"attack",k:"slam",say:"Landung"},
        {a:"rest",t:1.5},
        {a:"say",text:"Phase 3 - Sturmfluegel",phase:true},
        {a:"attack",k:"meteor",form:0,cut:2,say:"Geteilter Himmel"},
        {a:"attack",k:"arc",form:1},
        {a:"arena",r:340,dur:16,say:"Void-Kessel"},
        {a:"attack",k:"stomp",form:0,cut:2},
        {a:"attack",k:"volley"},
        {a:"rest",t:1},
        {a:"attack",k:"beam",form:1},
        {a:"attack",k:"vortex",form:0,cut:2,say:"Doppelsturm"},
        {a:"attack",k:"slam",cut:3},
        {a:"attack",k:"wind"},
        {a:"rest",t:1.2}]};
    static p4={loop:2,steps:[
        {a:"say",text:"Phase 4 - Weltenbrand",phase:true},
        {a:"arena",r:400,dur:DULT_ENRAGE,to:230,keep:true},
        {a:"attack",k:"vortex",form:1,cut:3,say:"Letzter Ring"},
        {a:"attack",k:"arc",form:1},
        {a:"attack",k:"stomp",form:1,cut:1.2,say:"Gluehendes Brett"},
        {a:"attack",k:"beam",form:1},
        {a:"attack",k:"vortex",form:0,cut:2,say:"Feuersturm"},
        {a:"attack",k:"void"},
        {a:"attack",k:"meteor",form:1,cut:2,say:"Sternenbrand"},
        {a:"attack",k:"slam"},
        {a:"rest",t:1}]};
    switch(_phase){case 2:return p2;case 3:return p3;case 4:return p4;}
    return p1;
}
/// Chooses the next step when the dragon would choose its next attack. True: the timeline handled it.
function dult_next(_b) {
    if(!dult_enabled(_b))return false;
    var U=dult_state(_b);
    if(U.phase!=_b.boss_phase){U.phase=_b.boss_phase;U.idx=0;U.looped=false;dult_arena_phase_end();}
    var hydra=_b.v2_kind=="hydra";
    if(hydra && !hydra_ready(_b)){boss_encounter_state(_b,"recovery",.3);return true;} // the hydra watches until the hall is closed
    if(!U.air && variable_instance_exists(_b,"dragon_melee_cd") && dragon_melee_try(_b))return true; // a bite or the tail when the player stands at its jaws, between two steps
    var T=dult_timeline_for(_b,U.phase);
    for(var guard=0;guard<16;guard++) {
        if(U.idx>=array_length(T.steps)){U.idx=T.loop;U.looped=true;}
        var s=T.steps[U.idx];U.idx++;
        switch(s.a) {
            case "say":dult_say(s.text,variable_struct_exists(s,"phase"));continue;
            case "arena":if(_b.v2_kind=="dragon" || _b.v2_unlocked>=6)dult_arena_start(_b,s);continue; // cauldrons from six abilities on
            case "rest":boss_encounter_state(_b,"recovery",s.t);return true;
            case "lift":U.air=true;U.hp_lock=_b.hp;if(variable_struct_exists(s,"say"))dult_say(s.say,true);fg_sfx(hydra ? "hydra_roar" : "dragon_roar");continue;
            case "land":U.air=false;continue;
            case "heads":hydra_heads(_b,s.keep);if(variable_struct_exists(s,"say"))dult_say(s.say,false);boss_encounter_state(_b,"recovery",s.t);return true; // the hydra
            case "shrink":hydra_arena_shrink(_b,s.to,s.dur);continue;
            case "attack": {
                if(variable_struct_exists(s,"say"))dult_say(s.say,false);
                U.form=variable_struct_exists(s,"form") ? s.form : -1;U.cut=variable_struct_exists(s,"cut") ? s.cut : -1;
                if(hydra)hydra_attack_begin(_b,boss_v2_key_index(_b,s.k),false,s);else boss_encounter_begin_key(_b,s.k);U.form=-1;
                if(_b.boss_state!="windup"){U.cut=-1;continue;} // refused (locked or dying): the next step
                return true;
            }
        }
    }
    return false;
}
/// Per frame of the dragon's flow: cutting a combined attack, the flight of the intermission, the cauldron, the enrage.
function dult_step(_b,_dt) {
    if(!dult_enabled(_b))return;
    var U=dult_state(_b);
    if(U.cut>=0 && _b.v2_kind!="hydra" && _b.boss_state=="active" && _b.v2_state_age>=U.cut){U.cut=-1;if(_b.v2_kind=="dragon")dragon_encounter_finish(_b);boss_encounter_state(_b,"recovery",.2);} // its hazards keep running
    if(U.cut>=0 && _b.v2_kind=="hydra" && _b.boss_state=="windup" && _b.v2_attack_age>=U.cut){U.cut=-1;boss_encounter_state(_b,"recovery",.05);} // the hydra's attack runs on in its own schedule
    if(_b.boss_state!="active" && _b.boss_state!="windup")U.cut=-1;
    // intermission: out of reach high above the field
    _b.bc_lift=lerp(variable_instance_exists(_b,"bc_lift") ? _b.bc_lift : 0,U.air ? 150 : 0,clamp(_dt*2.5,0,1));
    if(U.air){_b.hp=max(_b.hp,U.hp_lock);_b.bc_far_time=0;} // out of reach, and no leap after a far player while it flies
    // the last phase has a clock: when it runs out the cauldron closes completely
    var clock_on=_b.v2_kind=="hydra" ? hydra_enrage_clock_on(_b) : _b.boss_phase>=4 && _b.v2_unlocked>=9; // the hydra: three phases, the clock from its shrinking arena on
    if(clock_on && !U.air){U.p4_t+=_dt;if(U.p4_t>=DULT_ENRAGE && !U.enraged){U.enraged=true;if(variable_instance_exists(_b,"court"))court_enrage(_b);else if(_b.v2_kind=="hydra")hydra_enrage(_b);else dult_enrage(_b);}}
    dult_arena_step(_b,_dt);
}
function dult_untargetable(_t) {
    if(!instance_exists(_t))return false;
    if(variable_instance_exists(_t,"hyd") && hydra_shielded(_t))return true; // the hydra: no damage from a hero outside its arena (scripts/hydra_attacks)
    return variable_instance_exists(_t,"ult") && is_struct(_t.ult) && _t.ult.air;
}
function dult_end(_b) {if(variable_global_exists("dult_cage") && is_struct(global.dult_cage) && global.dult_cage.owner==_b)global.dult_cage=undefined;}
/// After a lost life the fight starts over (run_lives): no cauldron, the timeline from its beginning.
function dult_reset_all() {global.dult_cage=undefined;with(ObjectBossMonster)if(variable_instance_exists(id,"ult"))ult=undefined;}

// ---------------------------------------------------------------- the cauldron
function dult_arena() {return (variable_global_exists("dult_cage") && is_struct(global.dult_cage)) ? global.dult_cage : undefined;}
function dult_arena_start(_b,_s) {
    if(!instance_exists(ObjectPlayer))return;
    var A=dult_arena();if(is_struct(A) && A.keep && !A.closing)return; // the permanent cauldron of the last phase stays
    var pl=ObjectPlayer,cx=lerp(_b.x,pl.x,.55),cy=lerp(_b.y-10,pl.y,.55),r=max(_s.r,point_distance(cx,cy,pl.x,pl.y)+90,point_distance(cx,cy,_b.x,_b.y)+70);
    var to=variable_struct_exists(_s,"to") ? r*_s.to/_s.r : r;
    global.dult_cage={owner:_b,x:cx,y:cy,r0:r,r1:to,born:_b.v2_clock,dur:_s.dur,keep:variable_struct_exists(_s,"keep") && _s.keep,closing:false,close_at:0,tick:0,lethal:false,seed:round(cx*.3+cy*.7),kind:_b.v2_kind};
    if(variable_struct_exists(_s,"say"))dult_say(_s.say,false);
    fg_sfx("dragon_wall");light_pulse(cx,cy,r*1.2,make_color_rgb(255,120,50),.9,.6);
}
function dult_arena_phase_end() {var A=dult_arena();if(is_struct(A) && !A.keep && !A.closing){A.closing=true;A.close_at=A.owner.v2_clock;}}
function dult_arena_age(_A) {return _A.owner.v2_clock-_A.born;}
function dult_arena_radius(_A) {return lerp(_A.r0,_A.r1,clamp(dult_arena_age(_A)/max(.01,_A.dur),0,1));}
/// 0..1: how far the wall stands (rises in 0.9 s, falls in 0.8 s when it ends).
function dult_arena_rise(_A) {
    var a=clamp(dult_arena_age(_A)/.9,0,1);
    if(_A.closing)a*=clamp(1-(_A.owner.v2_clock-_A.close_at)/.8,0,1);
    return a;
}
function dult_arena_step(_b,_dt) {
    var A=dult_arena();if(!is_struct(A))return;
    if(!instance_exists(A.owner)){global.dult_cage=undefined;return;}
    if(A.owner!=_b)return;
    if(!A.closing && dult_arena_age(A)>=A.dur && !A.lethal){A.closing=true;A.close_at=_b.v2_clock;}
    if(A.closing && _b.v2_clock-A.close_at>=.8){global.dult_cage=undefined;return;}
    A.tick=max(0,A.tick-_dt);
    if(A.closing || dult_arena_rise(A)<1 || !instance_exists(ObjectPlayer))return;
    var r=dult_arena_radius(A),pl=ObjectPlayer,d=point_distance(A.x,A.y,pl.x,pl.y),lim=max(0,r-10);
    // the wall holds the figure in; touching it burns
    if(d>lim){var f=d>0 ? lim/d : 0;pl.x=A.x+(pl.x-A.x)*f;pl.y=A.y+(pl.y-A.y)*f;
        if(A.tick<=0){A.tick=.6;if(player_receive_damage(pl,max(4,pl.max_hp*(A.lethal ? .34 : DULT_WALL_SHARE)),"all",0,"Endangriff des Drachen")){fg_sfx("player_hit");fx_shock(pl.x,pl.y-10,90,2,.25);}}}
    // the dragon stays inside too
    var db=point_distance(A.x,A.y,_b.x,_b.y),bl=max(0,r-90);if(db>bl && db>0){_b.x=A.x+(_b.x-A.x)*bl/db;_b.y=A.y+(_b.y-A.y)*bl/db;}
}
function dult_enrage(_b) {
    dult_say(_b.v2_kind=="behemoth" ? "Moorgrab" : (_b.v2_kind=="twins" ? "Ewige Sonnenwende" : "Weltenbrand"),true);fg_sfx(_b.v2_kind=="dragon" ? "dragon_roar" : "boss_phase");
    var A=dult_arena(),cx=_b.x,cy=_b.y-10,r=420;if(is_struct(A)){cx=A.x;cy=A.y;r=dult_arena_radius(A);}
    global.dult_cage={owner:_b,x:cx,y:cy,r0:r,r1:0,born:_b.v2_clock-1,dur:9,keep:true,closing:false,close_at:0,tick:0,lethal:true,seed:round(cx*.3+cy*.7),kind:_b.v2_kind};
}
/// The wall of fire: the land outside darkens, flames stand along the circle on two depth layers (the far half small and
/// dim, the near half large and bright), embers rise in turning columns, and fire tornados turn on the wall.
function dult_arena_draw() {
    var A=dult_arena();if(!is_struct(A) || !instance_exists(A.owner))return;
    hz_act_budget(0);global.hzd_mask_boss=true;
    var rise=dult_arena_rise(A);if(rise<=0)return;
    var r=dult_arena_radius(A),t=current_time/1000,age=dult_arena_age(A),pal=vfx_palette(1),q=hzd_quality(),v=combat_view_rect();
    var kind=variable_struct_exists(A,"kind") ? A.kind : "dragon",pal_ice=vfx_palette(2);
    if(kind=="behemoth")pal=[make_color_rgb(40,70,24),make_color_rgb(140,210,70),make_color_rgb(230,255,190)];
    if(A.lethal)pal=kind=="behemoth" ? [make_color_rgb(70,30,60),make_color_rgb(170,230,80),c_white] : [make_color_rgb(190,40,24),make_color_rgb(255,170,60),c_white];
    // darkened land outside the cauldron
    draw_set_color(make_color_rgb(10,4,2));draw_primitive_begin(pr_trianglestrip);
    for(var i=0;i<=48;i++){var a=i*7.5;draw_vertex_colour(A.x+lengthdir_x(r+18,a),A.y+lengthdir_y(r+18,a),make_color_rgb(10,4,2),.38*rise);draw_vertex_colour(A.x+lengthdir_x(r+1600,a),A.y+lengthdir_y(r+1600,a),make_color_rgb(10,4,2),.5*rise);}
    draw_primitive_end();draw_set_alpha(1);
    if(kind=="dragon"){draw_set_color(c_white);return;} // the dragon's wall is a 3D body (scripts/dragon3d)
    gpu_set_blendmode(bm_add);for(var i=0;i<16;i++){var a=i*22.5;hz_soft_glow(A.x+lengthdir_x(r,a),A.y+lengthdir_y(r,a)-10,46,pal[1],.16*rise);}gpu_set_blendmode(bm_normal);
    var n=round(clamp(r*2*pi/9,30,300)*q);
    for(var pass=0;pass<2;pass++) {
        for(var i=0;i<n;i++) {
            var a=i*360/n,dn=lengthdir_y(1,a);if((dn>=0)!=(pass==1))continue;
            var gx=A.x+lengthdir_x(r,a),gy=A.y+lengthdir_y(r,a);if(gx<v.left-30 || gx>v.right+30 || gy<v.top-20 || gy>v.bottom+60)continue;
            var h=vfx_hash(i,A.seed)*.5+.5,s=(pass==1 ? 1.1+.7*h : .6+.4*h)*rise*(.85+.15*sin(t*7+i));
            var pa=(kind=="twins" && lengthdir_x(1,a)<0) ? pal_ice : pal; // the twins: fire on one half, ice on the other
            hz_act_flame(gx+(h-.5)*4,gy,s,rise*(pass==1 ? 1 : .7),pa,pass==1 && h>.85,t,h);
            // embers rising from the wall in small turning columns
            if(h>.6){var p=frac(t*(.8+.6*h)+h*3),ex=gx+lengthdir_x(6,t*240+h*360),ey=gy-14-60*p*rise;hzd_ember(ex,ey,ex,ey+5,pass==1 ? 3 : 2,p<.3 ? pal[2] : pal[1],pal[0],rise*sin(p*pi)*(pass==1 ? 1 : .6));}
        }
        // fire tornados standing on the wall, turning slowly round the cauldron
        for(var j=0;j<6;j++){var a=j*60+age*9,dn=lengthdir_y(1,a);if((dn>=0)!=(pass==1))continue;
            var tx=A.x+lengthdir_x(r,a),ty=A.y+lengthdir_y(r,a);if(tx<v.left-60 || tx>v.right+60 || ty<v.top-40 || ty>v.bottom+120)continue;
            hzd_tornado(tx,ty,18,(70+20*(pass==1))*rise,age+j,0,rise*(pass==1 ? 1 : .7),A.seed+j*31,pal,.32);}
    }
    draw_set_alpha(1);draw_set_color(c_white);gpu_set_blendmode(bm_normal);
}

// ---------------------------------------------------------------- names on screen
/// Name of a mechanic under the boss bar like a cast bar; a phase title stands larger above it on its own line, so the
/// first mechanic of the phase does not replace it.
function dult_say(_text,_phase=false) {
    var B={text:_text,t:_phase ? 3.4 : 2.4,dur:_phase ? 3.4 : 2.4,phase:_phase};
    if(_phase)global.dult_phase_banner=B;else global.dult_banner=B;
}
function dult_banner_one(_name,_y,_sc) {
    if(!variable_global_exists(_name))return false;var B=variable_global_get(_name);if(!is_struct(B))return false;
    B.t-=delta_time/1000000;if(B.t<=0){variable_global_set(_name,undefined);return false;}
    var a=clamp(min(B.t/.4,(B.dur-B.t)/.25+.2),0,1),gw=display_get_gui_width();
    draw_set_font(-1);var w=ui_text_w(B.text,_sc)+48,h=round(22*_sc);
    draw_set_alpha(.78*a);draw_set_color(make_color_rgb(12,8,6));draw_rectangle(gw/2-w/2,_y,gw/2+w/2,_y+h,false);
    draw_set_alpha(a);draw_set_color(B.phase ? make_color_rgb(255,196,96) : make_color_rgb(255,226,170));draw_rectangle(gw/2-w/2,_y,gw/2+w/2,_y+h,true);
    draw_set_halign(fa_center);draw_set_valign(fa_middle);ui_text(gw/2,_y+h/2,B.text,_sc);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
    return true;
}
function dult_banner_draw() {
    if(global.game_paused && !global.game_over)return;
    var top=dult_banner_one("dult_phase_banner",56,1.5);
    dult_banner_one("dult_banner",top ? 96 : 58,1.15);
}
