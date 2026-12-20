/// Elements (user order 28.11.2026): the elemental particles that replaced the coins. One pickup gives run experience
/// exactly as the coin did and counts on the account of its element (lasting, in the save game; it buys the element
/// versions of large talent nodes). Since K71 (user 17.12.2026: "im Endeffekt hast du trotzdem immer nur genug fuer die
/// 2 oder 3 Elemente") particles fall in all seven elements alike and no longer fill the containers: every boss leaves
/// an element orb of a random element, events one of three to choose; an orb is one charge of the container of its
/// element (run only; a full one is dragged onto one of the six abilities, scripts/element_drag). Design: docs/Design/Progression &
/// Builds.md, "Elementarbehaeltnisse, Elementarkonto und Fusion". The pickup object keeps its technical name
/// ObjectElementParticle (culling, magnet, telemetry). Internal names: "orb" = container, "total" = account.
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
        save_interval:20,        // seconds between two saves of the account while particles keep coming in
        dev_stock:5000,          // test mode and review scenarios start with this much of every element (never saved)
        elite_big:3,elite_value:6, // large particles of random elements an elite leaves (K57 a foreign one; since K71 random)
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
    static T=["Brennt und explodiert: Schaden ueber Zeit und in der Flaeche (Feuerball, Flaechenbrand).",
        "Verlangsamt und friert ein: haelt Gegner auf Abstand (Frostnova, Frostlanze, Frosthauch).",
        "Springt von Ziel zu Ziel: trifft viele schnell hintereinander (Kettenblitz, Donnerluchs).",
        "Schneidet und wirbelt: Klingen ziehen durch die Gegner (Klingenwirbel).",
        "Bricht den Boden auf: schwere Treffer, haelt fest (Lawine).",
        "Richtet von oben und schuetzt: Saeulen, Sterne und Heilung (Sternenfall, Sonnenurteil, Lichtfee).",
        "Zieht zusammen und frisst Seelen: Sog und Seelen der Toten (Gravitationsbrunnen, Nachtraben)."];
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
/// State: total = the account (lasting), seen = elements found once (lasting), owned/active = the element versions of
/// the large nodes bought from the account and the one each node plays (lasting, K59 as before K54; keys
/// "<node>.<element id>"), run = collected in this run, orb_* = the containers of the run, drain = seconds left of a
/// container that empties after its element went onto an ability.
function element_state() {
    if(!variable_global_exists("elem") || !is_struct(global.elem)) {
        global.elem={total:array_create(ELEMENT_COUNT,0),seen:array_create(ELEMENT_COUNT,false),owned:{},active:{},run:array_create(ELEMENT_COUNT,0),pulse:array_create(ELEMENT_COUNT,0),orb_n:array_create(ELEMENT_COUNT,0),orb_full:array_create(ELEMENT_COUNT,false),
            drain:array_create(ELEMENT_COUNT,0),orbs_done:0,rng:90211,spawn_n:0,dirty:false,save_timer:0,loaded:""};
    }
    return global.elem;
}
/// Element orbs as charges of the containers (K71, user 17.12.2026): every boss leaves one element orb of a random
/// element (element_orb_drop from element_boss_burst), events one of three to choose (scripts/element_choice); picking
/// it up adds a charge to the container of its element (element_orb_grant). Each charge gives one ability its element
/// in the drag menu (element_orb_spend). Before K71 the particles filled the containers (60 particles, x1.8 per orb).
/// orb_full mirrors orb_n>0 for the readers (HUD, drag menu, tests).
#macro ELEMENT_DRAIN_S .7
function element_orb_count(_i) {var s=element_state(),i=clamp(_i,0,ELEMENT_COUNT-1);return max(s.orb_n[i],s.orb_full[i] ? 1 : 0);}
/// Fill 0..1, "full" and the number of charges of container _i; while it empties (drain) the liquid sinks.
function element_orb_state(_i) {
    var s=element_state(),i=clamp(_i,0,ELEMENT_COUNT-1),n=element_orb_count(i),f=n>0 ? 1 : 0;
    if(n==0 && s.drain[i]>0){var k=s.drain[i]/ELEMENT_DRAIN_S;f=k*k;}
    return {fill:f,full:n>0,drain:s.drain[i]>0,n:n};
}
/// One charge of element _i arrives (an orb picked up, a choice made, the test button).
function element_orb_grant(_i,_toast=true) {
    var s=element_state(),i=clamp(_i,0,ELEMENT_COUNT-1);
    s.orb_n[i]=element_orb_count(i)+1;s.orb_full[i]=true;s.orbs_done++;s.pulse[i]=1;fg_sfx("spell_upgrade");
    if(_toast)feedback_toast_add("Elementkugel: "+element_name(i),element_color(i,1));
    return true;
}
/// A charge of container _i went onto an ability (scripts/element_drag): the last one empties visibly.
function element_orb_spend(_i) {
    var s=element_state(),i=clamp(_i,0,ELEMENT_COUNT-1),n=element_orb_count(i);if(n<=0)return false;
    s.orb_n[i]=n-1;s.orb_full[i]=s.orb_n[i]>0;if(!s.orb_full[i])s.drain[i]=ELEMENT_DRAIN_S;return true;
}
/// Element of a boss orb: any of the seven alike (own generator).
function element_orb_roll() {return min(ELEMENT_COUNT-1,floor(element_rand()*ELEMENT_COUNT));}
/// Containers with at least one charge, in element order.
function element_orbs_full() {var out=[];for(var i=0;i<ELEMENT_COUNT;i++)if(element_orb_count(i)>0)array_push(out,i);return out;}
/// New run: counters and containers start empty; the account and the versions of the large nodes stay.
function element_reset_run() {
    var s=element_state();
    for(var i=0;i<ELEMENT_COUNT;i++){s.run[i]=0;s.pulse[i]=0;s.orb_n[i]=0;s.orb_full[i]=false;s.drain[i]=0;}s.orbs_done=0;
    if(variable_global_exists("edrag") && is_struct(global.edrag)){global.edrag.open=false;global.edrag.drag=false;} // a new run never starts in the drag menu
    element_load(); // test mode and review switch to their own stock, so their particles never reach the save
    s.rng=90211+(variable_global_exists("selected_level") ? global.selected_level*7919 : 0);
}
function element_step(_dt) {
    var s=element_state();
    for(var i=0;i<ELEMENT_COUNT;i++){if(s.pulse[i]>0)s.pulse[i]=max(0,s.pulse[i]-_dt/element_config().hud_seconds);s.drain[i]=max(0,s.drain[i]-_dt);}
    if(s.dirty){s.save_timer+=_dt;if(s.save_timer>=element_config().save_interval)element_save();}
}
// ---------------- the account (lasting, K57; the same file and rules as before K54; versions of the nodes since K59) ----------------
/// Same rule as the talents: only the real game reads and writes the save; test mode, review and renamed builds never do.
function element_persistent() {return talent_persistent();}
function element_write(_s) {
    var d=element_definitions();
    ini_open(savegame_element_file());
    for(var i=0;i<ELEMENT_COUNT;i++){ini_write_real("stock",d[i].id,_s.total[i]);ini_write_real("seen",d[i].id,_s.seen[i] ? 1 : 0);}
    var keys=variable_struct_get_names(_s.owned);
    for(var k=0;k<array_length(keys);k++)ini_write_real("owned",keys[k],1);
    var nodes=talent_big_definitions();
    for(var k=0;k<array_length(nodes);k++)ini_write_string("active",nodes[k].id,variable_struct_exists(_s.active,nodes[k].id) ? _s.active[$ nodes[k].id] : "");
    ini_close();
}
/// Writes only a state that was loaded from the save (loaded=="save"): the test stock of a development session or the
/// empty state of a renamed test build can never overwrite the real progress.
function element_save() {
    var s=element_state();s.save_timer=0;
    if(!element_persistent() || s.loaded!="save")return false;
    s.dirty=false;element_write(s);
    return true;
}
/// Load when the kind of session changes: "save" (real game), "dev" (test mode, review: own test stock, never saved),
/// "none" (renamed test and simulation builds: empty, never saved). Within one kind the state simply continues.
function element_load() {
    var s=element_state(),d=element_definitions(),mode=element_persistent() ? "save" : (dev_session_active() ? "dev" : "none");
    if(s.loaded==mode)return mode=="save";
    if(s.loaded=="save" && s.dirty)element_write(s); // leaving the real game (e.g. into test mode): keep what was collected
    for(var i=0;i<ELEMENT_COUNT;i++){s.total[i]=0;s.seen[i]=false;}
    s.owned={};s.active={};s.dirty=false;s.loaded=mode;
    if(mode=="dev"){for(var i=0;i<ELEMENT_COUNT;i++){s.total[i]=element_config().dev_stock;s.seen[i]=true;}return false;}
    if(mode=="none")return false;
    ini_open(savegame_element_file());
    for(var i=0;i<ELEMENT_COUNT;i++){s.total[i]=max(0,ini_read_real("stock",d[i].id,0));s.seen[i]=ini_read_real("seen",d[i].id,0)>0 || s.total[i]>0;}
    var nodes=talent_big_definitions();
    for(var n=0;n<array_length(nodes);n++) {
        for(var i=0;i<ELEMENT_COUNT;i++){var key=nodes[n].id+"."+d[i].id;if(ini_read_real("owned",key,0)>0)s.owned[$ key]=true;}
        var act=ini_read_string("active",nodes[n].id,"");if(act!="" && variable_struct_exists(s.owned,nodes[n].id+"."+act))s.active[$ nodes[n].id]=act;
    }
    ini_close();
    return true;
}
/// Test modes (user order 01.12.2026): every element without limit for buying; never saved (element_persistent).
function element_unlimited() {return dev_session_active();}
/// Found once (the ring of a large node shows unfound elements as a neutral "?"); test sessions know all.
function element_seen(_i) {return element_unlimited() || element_state().seen[clamp(_i,0,ELEMENT_COUNT-1)];}
/// Counter text of the talent tab: from 10 000 on in thousands.
function element_hud_text(_n) {return _n>=10000 ? string(_n div 1000)+"k" : string(_n);}
function element_stock(_i) {if(element_unlimited())return 999999;return element_state().total[clamp(_i,0,ELEMENT_COUNT-1)];}
/// Sum of the account over all elements (HUD next to the containers).
function element_account_total() {var s=element_state(),n=0;for(var i=0;i<ELEMENT_COUNT;i++)n+=s.total[i];return n;}
/// Spend from the account (element versions of large nodes).
function element_spend(_i,_amount) {
    var s=element_state();if(_i<0 || _i>=ELEMENT_COUNT)return false;
    if(element_unlimited())return true;
    if(s.total[_i]<_amount)return false;
    s.total[_i]-=_amount;s.dirty=true;return true;
}
/// Dominant elements of the current level: [[id, weight], ...] in level_definitions (field elements).
function element_level_weights() {
    var d=level_def();
    return variable_struct_exists(d,"elements") ? d.elements : [["fire",1]];
}
function element_rand() {var s=element_state();s.rng=(s.rng*16807) mod 2147483647;return s.rng/2147483647;}
/// Element of the particle an ordinary enemy leaves: since K71 (user 17.12.2026: "dass die Elementarpartikel einfach so
/// random zum Sammeln sind") all seven alike in every level; from K57 to K71 the elements of the level about 80 %.
/// Own generator: the global random stream stays as it was.
function element_roll() {return min(ELEMENT_COUNT-1,floor(element_rand()*ELEMENT_COUNT));}
/// An elite falls: a few large particles of random elements, flying out (K57: of one foreign element).
function element_elite_drop(_e) {
    var c=element_config();
    for(var i=0;i<c.elite_big;i++){var a=i*360/c.elite_big+30,d=element_drop(_e.x,_e.y-10,element_roll(),true,c.elite_value,0);
        d.burst_time=.45;d.burst_age=0;d.burst_x0=_e.x;d.burst_y0=_e.y-10;d.burst_x1=_e.x+lengthdir_x(34,a);d.burst_y1=_e.y+lengthdir_y(22,a);}
    return c.elite_big;
}
/// Colours of the large particles a boss scatters when it falls (its identity; otherwise the level's main elements).
/// Since K71 they only give experience and the account; the reward is the element orb of a random element
/// (element_boss_burst).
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
    _c.element=clamp(_el,0,ELEMENT_COUNT-1);_c.elem_big=_big;_c.elem_value=_value;_c.xp_value=_xp;_c.elem_orb=false;_c.elem_choice=false; // orb: a charge (K71)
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
/// K78: the kit of the clouds. One frozen template of 40 points (six vertices each: the corner of the quad and the
/// index of the point) and, per element, where its four pictures lie on the texture page (element small and large,
/// white small and large). one: the atlas is built and the shader compiled, so a cloud is a single draw call.
function element_cloud_kit() {
    static K=undefined;
    if(is_undefined(K)) {
        vertex_format_begin();vertex_format_add_position_3d();var fmt=vertex_format_end(),vb=vertex_create_buffer();
        vertex_begin(vb,fmt);
        for(var k=0;k<40;k++){vertex_position_3d(vb,0,0,k);vertex_position_3d(vb,1,0,k);vertex_position_3d(vb,0,1,k);vertex_position_3d(vb,1,0,k);vertex_position_3d(vb,1,1,k);vertex_position_3d(vb,0,1,k);}
        vertex_end(vb);vertex_freeze(vb);
        // An atlas of its own for the sixteen point pictures (4 x 4 cells): the points of one cloud take four pictures in
        // one draw call, and the packer spreads the frames of spr_probe_point over several texture pages (measured
        // 20.12.2026: the shader path never ran). Drawn once with every state that could bend it set aside.
        var s=spr_probe_point,w=sprite_get_width(s),h=sprite_get_height(s),ox=sprite_get_xoffset(s),oy=sprite_get_yoffset(s),UV=[],GEO=[];
        var mw=matrix_get(matrix_world),zt=gpu_get_ztestenable(),zw=gpu_get_zwriteenable(),cm=gpu_get_cullmode(),tf=gpu_get_texfilter(),sh=shader_current(),sf=surface_create(w*4,h*4),atlas=-1;
        if(surface_exists(sf)) { // no surface (out of video memory): the old path draws the clouds
        if(sh!=-1)shader_reset();
        matrix_set(matrix_world,matrix_build_identity());gpu_set_ztestenable(false);gpu_set_zwriteenable(false);gpu_set_cullmode(cull_noculling);gpu_set_texfilter(false);
        surface_set_target(sf);draw_clear_alpha(c_black,0);gpu_set_blendmode_ext(bm_one,bm_zero);
        for(var i=0;i<16;i++)draw_sprite_ext(s,i,(i mod 4)*w+ox,(i div 4)*h+oy,1,1,0,c_white,1);
        gpu_set_blendmode(bm_normal);surface_reset_target();
        atlas=sprite_create_from_surface(sf,0,0,w*4,h*4,false,false,0,0);surface_free(sf);
        matrix_set(matrix_world,mw);gpu_set_ztestenable(zt);gpu_set_zwriteenable(zw);gpu_set_cullmode(cm);gpu_set_texfilter(tf);if(sh!=-1)shader_set(sh);
        }
        var good=sprite_exists(atlas),tex=good ? sprite_get_texture(atlas,0) : -1,tu=good ? sprite_get_uvs(atlas,0) : [0,0,1,1],du=(tu[2]-tu[0])/4,dv=(tu[3]-tu[1])/4;
        for(var e=0;e<8;e++) {
            var uv=[],geo=[],pics=[e*2,e*2+1,14,15];
            for(var j=0;j<4;j++){var c=pics[j],u0=tu[0]+(c mod 4)*du,v0=tu[1]+(c div 4)*dv;
                array_push(uv,u0,v0,u0+du,v0+dv);array_push(geo,-ox*PAINT_K,-oy*PAINT_K,w*PAINT_K,h*PAINT_K);}
            array_push(UV,uv);array_push(GEO,geo);
        }
        K={vb:vb,tex:tex,atlas:atlas,one:good && shader_is_compiled(sh_cloud_points),UV:UV,GEO:GEO,u_cloud:shader_get_uniform(sh_cloud_points,"u_cloud"),u_seed:shader_get_uniform(sh_cloud_points,"u_seed"),
            u_hero:shader_get_uniform(sh_cloud_points,"u_hero"),u_uv:shader_get_uniform(sh_cloud_points,"u_uv"),u_geo:shader_get_uniform(sh_cloud_points,"u_geo")};
    }
    return K;
}
/// How far a cloud is drawn to the hero (0..1): all the way when a magnet pulls it, rising inside the pickup radius.
function element_cloud_pull(_c,_have,_px,_py,_pr) {
    if(!_have)return 0;if(_c.magnetized)return 1;
    var dist=point_distance(_c.x,_c.y,_px,_py);return dist<=_pr ? clamp(1-(dist-16)/max(1,_pr-16),.08,1) : 0;
}
/// All elemental clouds in view (ObjectController Draw_73, with the self-luminous effects): every cloud is a handful of
/// glowing points that turn in slow, opposite circles. A cloud inside the pickup radius streams to the player: first
/// single points run ahead, the nearer it comes the more of them follow, close by all of them rush in.
/// Since K78 the points move in the vertex shader sh_cloud_points: a cloud sets its values and submits the first
/// cloud_n points of the template (element_cloud_kit). The script path below it stays for a machine without the shader.
function element_clouds_draw() {
    if(!instance_exists(ObjectElementParticle))return;
    var r=combat_view_rect(-40),t=current_time/1000,px=0,py=0,pr=16,have=instance_exists(ObjectPlayer),budget=1500,K=element_cloud_kit();
    if(have){px=ObjectPlayer.x;py=ObjectPlayer.y-14;pr=max(16,ObjectPlayer.pickup_radius);}
    gpu_set_blendmode(bm_add);
    // soft halo of the larger clouds
    with(ObjectElementParticle)if(cloud_n>=10 && x>r.left && x<r.right && y>r.top && y<r.bottom)hz_soft_glow(x,y-6,cloud_r*2.2,cloud_c1,.16+.2*cloud_pulse);
    paint_begin(); // the painted light points of Codex (scripts/painted_art), filtered
    if(K.one) {
        var el=-1,vb=K.vb,tex=K.tex,uc=K.u_cloud,us=K.u_seed;
        shader_set(sh_cloud_points);shader_set_uniform_f(K.u_hero,px,py);
        with(ObjectElementParticle) {
            if(x<r.left || x>r.right || y<r.top || y>r.bottom)continue;
            cloud_pulse=max(0,cloud_pulse-.04);
            if(element!=el){el=element;shader_set_uniform_f_array(K.u_uv,K.UV[el]);shader_set_uniform_f_array(K.u_geo,K.GEO[el]);}
            shader_set_uniform_f(uc,x,y-6,cloud_r,cloud_pulse);shader_set_uniform_f(us,cloud_seed,cloud_n,element_cloud_pull(id,have,px,py,pr),t);
            vertex_submit_ext(vb,pr_trianglelist,tex,0,min(40,cloud_n)*6);
            budget-=cloud_n;if(budget<=0)break;
        }
        shader_reset();
    } else {
        paint_points_begin(); // textured triangles in batches
        with(ObjectElementParticle) {
            if(x<r.left || x>r.right || y<r.top || y>r.bottom)continue;
            cloud_pulse=max(0,cloud_pulse-.04);
            var n=cloud_n,pull=element_cloud_pull(id,have,px,py,pr);
            for(var k=0;k<n;k++) {
                var h1=cloud_seed+k*.618,turn=((k mod 2)*2-1)*(24+26*frac(h1*7.3)),rr=cloud_r*(.2+.8*frac(h1*3.7))*(1+.12*sin(t*2.1+k)+.5*cloud_pulse);
                var qx=x+lengthdir_x(rr,h1*360+t*turn),qy=y-6+lengthdir_y(rr*.7,h1*360+t*turn);
                if(pull>0){var lead=clamp(pull*1.7-k/n,0,1);lead=lead*lead*.9;qx=lerp(qx,px,lead);qy=lerp(qy,py,lead);}
                paint_point_add(qx,qy,(k mod 4==0) ? 7 : element,k mod 3==0); // every fourth point white like experience; filtered, so no px_snap
            }
            budget-=n;if(budget<=0)break;
        }
        paint_points_end();
    }
    paint_end();
    gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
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
    // K71 (user 17.12.2026: "alle 5 Minuten ein random Elementar von einem Boss"): every boss leaves one element orb of a
    // random element, in front of it (bosses come every five minutes: minibosses 5, 15, 25, main bosses 10, 20, 30)
    var o=element_orb_drop(_b.x,cy,element_orb_roll(),variable_instance_exists(_b,"mev_arena") && _b.mev_arena);o.burst_time=.7;o.burst_age=0;o.burst_x0=_b.x;o.burst_y0=cy;o.burst_x1=_b.x;o.burst_y1=min(room_height-24,_b.y+(main ? 64 : 44)); // the guardian of an arena: a choice of three (K73)
    fx_boss_dissolve(_b,els);
    return n;
}
/// Pickup: the particle's element value goes where every particle goes (element_gain).
function element_collect(_c) {
    if(_c.elem_orb){if(_c.elem_choice)element_choice_open(_c.element);else element_orb_grant(_c.element);return;} // an element orb (K71)
    spell_event_mote(); // Partikelheilung (choice rank of Erneuerung)
    element_gain(_c.element,_c.elem_value);
}
/// An element orb on the ground (K71): a large, dense cloud of its element that never merges; picking it up gives one
/// charge of its element (element_orb_grant) or, with _choice (events), opens the choice of three (scripts/element_choice).
function element_orb_drop(_x,_y,_el,_choice=false) {
    var c=element_drop(_x,_y,_el,true,0,0);
    c.elem_orb=true;c.elem_choice=_choice;hc_track_orb(c); // marked like everything usable (K76, scripts/hud_cues)
    c.cloud_n=34;c.cloud_r=4+sqrt(34)*2.6;c.cloud_c2=merge_color(element_color(c.element,2),c_white,.7);
    return c;
}
/// _v particles of element _i arrive: the account, the run counter and the credit at the end of the run (run_totals);
/// since K71 not the container (element orbs fill it).
/// Also the test buttons of the HUD (hud_test_particles, K56).
function element_gain(_i,_v) {
    var s=element_state(),i=clamp(_i,0,ELEMENT_COUNT-1),v=max(0,_v);
    s.total[i]+=v;s.dirty=true;s.run[i]+=v;s.pulse[i]=1;run_totals().particles+=v; // since K71 no longer the container (element orbs)
    if(v>0 && !s.seen[i]){s.seen[i]=true;feedback_toast_add("Neues Element entdeckt: "+element_name(i),element_color(i,1));} // as before K54
}
