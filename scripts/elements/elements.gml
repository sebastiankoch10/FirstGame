/// Elements (user order 28.11.2026): the elemental particles that replaced the coins. One pickup gives run experience
/// exactly as the coin did and fills the orb of its element. Since K54 (10.12.2026) elements live in the run only: a full
/// orb goes at a level up onto a form or a reached large talent node (element_orb_options); until then the particles
/// were a lasting stock that bought node versions. Design: docs/Design/Progression & Builds.md, "Formen und
/// Elementkugeln". The pickup object keeps its technical name ObjectElementParticle (culling, magnet, telemetry).
/// Index order = tests/tools/art/build_elements.py (sprites spr_elem_<id>, spr_elem_<id>_big) and the reactions (rx_*).
#macro ELEMENT_COUNT 7
function element_definitions() {
    // vfx: palette index of scripts/spell_vfx (vfx_palette). ready: has its own weapon version (weapon_element_definitions).
    static defs=[
        {id:"fire",name:"Feuer",vfx:1,ready:true},
        {id:"ice",name:"Eis",vfx:2,ready:true},
        {id:"lightning",name:"Blitz",vfx:3,ready:true},
        {id:"wind",name:"Wind",vfx:6,ready:false},
        {id:"earth",name:"Erde",vfx:5,ready:false},
        {id:"light",name:"Licht",vfx:7,ready:false},
        {id:"dark",name:"Dunkelheit",vfx:4,ready:false}
    ];
    return defs;
}
function element_config() {
    static cfg={
        boss_big:{mini:10,main:24},   // large particles a defeated boss scatters
        boss_value:{mini:6,main:10},  // elemental value of one large particle (new, untested design values)
        hud_seconds:4            // how long a counter stays highlighted after a pickup
    };
    return cfg;
}
function element_index(_id) {var d=element_definitions();for(var i=0;i<ELEMENT_COUNT;i++)if(d[i].id==_id)return i;return -1;}
/// What an element does, for the element window of the spells tab (user 04.12.2026: "das einem erklaert, was jedes Element
/// macht"). The themes of the abilities that carry it (rx_spell_element).
function element_role_text(_i) {
    static T=["Brennt und explodiert: Schaden ueber Zeit und in der Flaeche (Feuerball, Glutspur).",
        "Verlangsamt und friert ein: haelt Gegner auf Abstand (Frostnova, Frostlanze, Frosthauch).",
        "Springt von Ziel zu Ziel: trifft viele schnell hintereinander (Kettenblitz, Sturmtotem).",
        "Schneidet und wirbelt: Klingen ziehen durch die Gegner (Klingenwirbel).",
        "Bricht den Boden auf: schwere Treffer, haelt fest (Bebenschritt).",
        "Richtet von oben und schuetzt: Saeulen, Sterne und Heilung (Sternenfall, Sonnenurteil, Lichtfee).",
        "Zieht zusammen und frisst Seelen: Sog und Seelen der Toten (Gravitationsbrunnen, Seelenernte)."];
    return T[clamp(_i,0,6)];
}
function element_name(_i) {return element_definitions()[clamp(_i,0,ELEMENT_COUNT-1)].name;}
function element_vfx(_i) {return element_definitions()[clamp(_i,0,ELEMENT_COUNT-1)].vfx;}
function element_color(_i,_tone=1) {return vfx_palette(element_vfx(_i))[_tone];}
function element_sprite(_i,_big=false) {
    static small=undefined,large=undefined;
    if(is_undefined(small)){small=array_create(ELEMENT_COUNT,-1);large=array_create(ELEMENT_COUNT,-1);var d=element_definitions();
        for(var k=0;k<ELEMENT_COUNT;k++){small[k]=asset_get_index("spr_elem_"+d[k].id);large[k]=asset_get_index("spr_elem_"+d[k].id+"_big");}}
    return _big ? large[clamp(_i,0,ELEMENT_COUNT-1)] : small[clamp(_i,0,ELEMENT_COUNT-1)];
}
/// State: total = permanent stock, run = collected in this run, seen = discovered at least once.
function element_state() {
    if(!variable_global_exists("elem") || !is_struct(global.elem)) {
        global.elem={run:array_create(ELEMENT_COUNT,0),pulse:array_create(ELEMENT_COUNT,0),orb_p:array_create(ELEMENT_COUNT,0),orb_full:array_create(ELEMENT_COUNT,false),
            orbs_done:0,rng:90211,spawn_n:0,node_els:{}};
    }
    return global.elem;
}
/// Element orbs (Progression & Builds "Formen und Elementkugeln", user 09.12.2026; shown since K55, 10.12.2026): every
/// particle also fills the orb of its element; a full orb stays full and glows until the level-up step of K54 spends
/// it. The need grows with every orb of the run (first design values: the first orb after about 2.5 minutes, about
/// eight per run, measured with bots in K54).
function element_orb_config() {static c={first:60,grow:1.8};return c;} // estimate from the bot rates of 01.12. (about 300 kills a minute)
function element_orb_need() {var c=element_orb_config();return round(c.first*power(c.grow,element_state().orbs_done));}
function element_orb_state(_i) {var s=element_state(),i=clamp(_i,0,ELEMENT_COUNT-1);return {fill:s.orb_full[i] ? 1 : clamp(s.orb_p[i]/element_orb_need(),0,1),full:s.orb_full[i]};}
function element_orb_add(_i,_v) {
    var s=element_state(),i=clamp(_i,0,ELEMENT_COUNT-1);if(s.orb_full[i] || _v<=0)return false;
    s.orb_p[i]+=_v;if(s.orb_p[i]<element_orb_need())return false;
    s.orb_full[i]=true;s.orb_p[i]=0;s.orbs_done++;fg_sfx("ui_click");return true;
}
/// New run: counters, orbs and the elements of the large nodes start empty (K54: elements live in the run only).
function element_reset_run() {
    var s=element_state();
    for(var i=0;i<ELEMENT_COUNT;i++){s.run[i]=0;s.pulse[i]=0;s.orb_p[i]=0;s.orb_full[i]=false;}s.orbs_done=0;s.node_els={};
    s.rng=90211+(variable_global_exists("selected_level") ? global.selected_level*7919 : 0);
}
function element_step(_dt) {
    var s=element_state();
    for(var i=0;i<ELEMENT_COUNT;i++)if(s.pulse[i]>0)s.pulse[i]=max(0,s.pulse[i]-_dt/element_config().hud_seconds);
}
/// Orb step (K54, Progression & Builds "Formen und Elementkugeln", 10.12.2026): after the card of a level up every full
/// orb asks "Wohin geht das Element?", one card per target: each entry of the build that can take the element
/// (fm_can_take: a form without element, or a second element with a reaction = fusion) and each reached large node of
/// the class (talent_big_block_reason). There is no skip; an orb without a target stays full and waits, the next full
/// orb is asked instead.
function element_orb_options() {
    var s=element_state(),out=[];
    for(var el=0;el<ELEMENT_COUNT;el++) {
        if(!s.orb_full[el])continue;
        for(var g=0;g<2;g++){var L=g==0 ? global.active_spells : global.passive_spells;
            for(var i=0;i<array_length(L);i++){var e=L[i];if(!fm_can_take(e,el))continue;
                var pv=fm_preview(e,el);array_push(out,{type:"orb",el:el,id:e.id,target:"spell",name:pv.name,level:e.level,pv:pv});}}
        var nodes=talent_big_definitions();
        for(var n=0;n<array_length(nodes);n++) {
            var d=nodes[n];if(talent_big_block_reason(d.id,el)!="")continue;
            var E=talent_big_els(d.id),P=array_length(E)==1 ? rx_pair(E[0],el) : undefined,fu=is_struct(P);
            var txt=fu ? P.text : (is_struct(weapon_element_def(el)) ? weapon_element_def(el).desc : fm_el_text(el,true));
            array_push(out,{type:"orb",el:el,id:-2,target:"node",node:d.id,name:d.name,level:0,pv:{id:-2,name:fu ? P.name : d.name+" ("+element_name(el)+")",fusion:fu,text:txt}});
        }
        if(array_length(out)>0)return out;
    }
    return out;
}
/// Takes orb card _o: the element goes onto its target and the orb starts empty again.
function element_orb_take(_o) {
    var s=element_state(),el=clamp(_o.el,0,ELEMENT_COUNT-1);if(!s.orb_full[el])return false;
    var ok=false;
    if(_o.target=="node")ok=talent_big_give(_o.node,el);
    else {var e=spell_entry(_o.id);ok=is_struct(e) && fm_give(e,el);}
    if(!ok)return false;
    s.orb_full[el]=false;s.orb_p[el]=0;fg_sfx("spell_upgrade");
    feedback_toast_add((_o.pv.fusion ? "Fusion: " : element_name(el)+": ")+_o.pv.name,element_color(el,1));
    return true;
}
/// Dominant elements of the current level: [[id, weight], ...] in level_definitions (field elements).
function element_level_weights() {
    var d=level_def();
    return variable_struct_exists(d,"elements") ? d.elements : [["fire",1]];
}
/// Element of the particle an ordinary enemy leaves. Own generator: the global random stream stays as it was.
function element_roll() {
    var s=element_state(),w=element_level_weights(),sum=0,n=array_length(w);
    for(var i=0;i<n;i++)sum+=w[i][1];
    s.rng=(s.rng*16807) mod 2147483647;
    var r=s.rng/2147483647*sum;
    for(var i=0;i<n;i++){r-=w[i][1];if(r<=0)return max(0,element_index(w[i][0]));}
    return max(0,element_index(w[0][0]));
}
/// Elements a boss scatters when it falls (its identity; otherwise the level's elements).
function element_boss_elements(_boss_id) {
    switch(_boss_id) {
        case "storm_warden":return [0];          // dragon: fire
        case "twins":return [0,1];               // fire and ice witch
        case "mini_warden":return [2];           // rune guardian: lightning
    }
    var w=element_level_weights(),out=[];
    for(var i=0;i<array_length(w);i++)array_push(out,max(0,element_index(w[i][0])));
    return out;
}
/// Turn a pickup instance into a particle of an element. _xp is the run experience it gives (the old coin value).
function element_particle_setup(_c,_el,_big=false,_value=1,_xp=1) {
    _c.element=clamp(_el,0,ELEMENT_COUNT-1);_c.elem_big=_big;_c.elem_value=_value;_c.xp_value=_xp;
    var spr=element_sprite(_c.element,_big);
    // start frame from a running counter (instance ids are references, no arithmetic on them): neighbours do not pulse in step
    var st=element_state();st.spawn_n=(st.spawn_n+1) mod 6;
    if(spr>=0){_c.sprite_index=spr;_c.image_index=st.spawn_n;_c.image_speed=0;}
    // Since 29.11.2026 a particle is a small cloud of glowing points, not a symbol (user order): the instance itself
    // is not drawn, element_clouds_draw shows all clouds in one batch. cloud_n: points, cloud_r: radius.
    _c.visible=false;_c.cloud_n=_big ? 14 : 5;_c.cloud_r=4+sqrt(_c.cloud_n)*2.2;_c.cloud_seed=st.spawn_n*1.37+random(3);_c.cloud_pulse=0;
    _c.cloud_c1=element_color(_c.element,1);_c.cloud_c2=merge_color(element_color(_c.element,2),c_white,.5);
}
/// Clouds of the same element that lie close together become one larger cloud (user order 29.11.2026: "with many
/// defeated enemies they gather into larger clouds"). Called once per particle on its first step; experience and
/// element count add up, nothing is lost. Boss particles, flying and pulled particles keep to themselves.
function element_cloud_merge(_c) {
    if(_c.elem_big || _c.burst_time>0 || _c.magnetized)return false;
    var host=noone,best=30,el=_c.element,cx=_c.x,cy=_c.y,me=_c.id;
    with(ObjectElementParticle) {
        if(id==me || element!=el || elem_big || magnetized || particle_collected || burst_time>0 || cloud_n>=36)continue;
        var dd=point_distance(x,y,cx,cy);if(dd<best){best=dd;host=id;}
    }
    if(!instance_exists(host))return false;
    host.xp_value+=_c.xp_value;host.elem_value+=_c.elem_value;host.cloud_n=min(40,host.cloud_n+_c.cloud_n);host.cloud_r=4+sqrt(host.cloud_n)*2.2;host.cloud_pulse=1;
    with(_c)instance_destroy();
    return true;
}
/// All elemental clouds in view (ObjectController Draw_73, with the self-luminous effects): every cloud is a handful of
/// glowing points that turn in slow, opposite circles. A cloud inside the pickup radius streams to the player: first
/// single points run ahead, the nearer it comes the more of them follow, close by all of them rush in.
function element_clouds_draw() {
    if(!instance_exists(ObjectElementParticle))return;
    var r=combat_view_rect(-40),t=current_time/1000,px=0,py=0,pr=16,have=instance_exists(ObjectPlayer),budget=1500,batch=0;
    if(have){px=ObjectPlayer.x;py=ObjectPlayer.y-14;pr=max(16,ObjectPlayer.pickup_radius);}
    gpu_set_blendmode(bm_add);
    // soft halo of the larger clouds
    with(ObjectElementParticle)if(cloud_n>=10 && x>r.left && x<r.right && y>r.top && y<r.bottom)hz_soft_glow(x,y-6,cloud_r*2.2,cloud_c1,.16+.2*cloud_pulse);
    draw_primitive_begin(pr_trianglelist);
    with(ObjectElementParticle) {
        if(x<r.left || x>r.right || y<r.top || y>r.bottom)continue;
        cloud_pulse=max(0,cloud_pulse-.04);
        var n=cloud_n,pull=0;
        if(have){var dist=point_distance(x,y,px,py);pull=magnetized ? 1 : (dist<=pr ? clamp(1-(dist-16)/max(1,pr-16),.08,1) : 0);}
        for(var k=0;k<n;k++) {
            var h1=cloud_seed+k*.618,turn=((k mod 2)*2-1)*(24+26*frac(h1*7.3)),rr=cloud_r*(.2+.8*frac(h1*3.7))*(1+.12*sin(t*2.1+k)+.5*cloud_pulse);
            var qx=x+lengthdir_x(rr,h1*360+t*turn),qy=y-6+lengthdir_y(rr*.7,h1*360+t*turn);
            if(pull>0){var lead=clamp(pull*1.7-k/n,0,1);lead=lead*lead*.9;qx=lerp(qx,px,lead);qy=lerp(qy,py,lead);}
            var sz=(k mod 3==0) ? 2 : 1,col=(k mod 4==0) ? cloud_c2 : cloud_c1;
            qx=round(qx);qy=round(qy);
            draw_vertex_colour(qx,qy,col,1);draw_vertex_colour(qx+sz,qy,col,1);draw_vertex_colour(qx,qy+sz,col,1);
            draw_vertex_colour(qx+sz,qy,col,1);draw_vertex_colour(qx+sz,qy+sz,col,1);draw_vertex_colour(qx,qy+sz,col,1);
        }
        // small batches: one primitive with many thousand vertices made the runner crash on exit (regression and world
        // suites, 29.11.2026: all checks passed, then an access violation while the process shut down)
        batch+=n*6;if(batch>=480){draw_primitive_end();draw_primitive_begin(pr_trianglelist);batch=0;}
        budget-=n;if(budget<=0)break;
    }
    draw_primitive_end();
    gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
}
/// Small cloud as the sign of an element in the HUD (five points in its colours, no symbol).
function element_cloud_icon(_x,_y,_el,_scale=1) {
    var c1=element_color(_el,1),c2=merge_color(element_color(_el,2),c_white,.5),t=current_time/1000;
    for(var k=0;k<6;k++){var a=k*60+t*30*((k mod 2)*2-1),rr=(2+2.4*frac(k*.618+.3))*_scale;draw_set_color(k mod 3==0 ? c2 : c1);draw_rectangle(round(_x+lengthdir_x(rr,a)),round(_y+lengthdir_y(rr,a)),round(_x+lengthdir_x(rr,a))+1,round(_y+lengthdir_y(rr,a))+1,false);}
    draw_set_color(c_white);
}
function element_drop(_x,_y,_el=-1,_big=false,_value=1,_xp=1) {
    var c=instance_create_layer(_x,_y,"Instances",ObjectElementParticle);
    element_particle_setup(c,_el<0 ? element_roll() : _el,_big,_value,_xp);
    return c;
}
/// A defeated boss bursts into large particles that fly out and settle around it (collected like every particle).
function element_boss_burst(_b) {
    if(!instance_exists(_b) || !is_struct(_b.boss_data))return 0;
    var cfg=element_config(),main=_b.boss_data.main,n=main ? cfg.boss_big.main : cfg.boss_big.mini,val=main ? cfg.boss_value.main : cfg.boss_value.mini;
    var els=element_boss_elements(_b.boss_id),cy=_b.y-_b.visual_height*.35;
    for(var i=0;i<n;i++) {
        var a=i*360/n+(i mod 2)*11,r=(main ? 70 : 46)+((i*37) mod 5)*(main ? 26 : 16);
        var tx=clamp(_b.x+lengthdir_x(r,a),24,room_width-24),ty=clamp(_b.y+lengthdir_y(r*.62,a),24,room_height-24);
        var c=element_drop(_b.x,cy,els[i mod array_length(els)],true,val,0); // no experience: the boss reward stays as it was
        c.burst_time=.55+((i*13) mod 7)*.03;c.burst_age=0;c.burst_x0=_b.x;c.burst_y0=cy;c.burst_x1=tx;c.burst_y1=ty;
    }
    fx_boss_dissolve(_b,els);
    return n;
}
/// Pickup: the particle's element value goes where every particle goes (element_gain).
function element_collect(_c) {
    spell_event_mote(); // Partikelheilung (choice rank of Erneuerung)
    element_gain(_c.element,_c.elem_value);
}
/// _v particles of element _i arrive: run counter, credit at the end of the run (run_totals) and the orb of the element.
/// Also the test buttons of the HUD (hud_test_particles, K56).
function element_gain(_i,_v) {
    var s=element_state(),i=clamp(_i,0,ELEMENT_COUNT-1),v=max(0,_v);
    s.run[i]+=v;s.pulse[i]=1;run_totals().particles+=v;element_orb_add(i,v);
}
