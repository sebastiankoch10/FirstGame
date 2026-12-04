/// Elements (user order 28.11.2026): the elemental particles that replaced the coins. One pickup gives run experience
/// exactly as the coin did AND counts permanently for its element. The counters are no general currency: they only
/// buy elemental versions of large talent nodes (scripts/talents). Design: docs/Design/Progression & Builds.md,
/// section "Elementarsystem". The pickup object keeps its technical name ObjectElementParticle (culling, magnet, telemetry).
/// Index order = tests/tools/art/build_elements.py (sprites spr_elem_<id>, spr_elem_<id>_big) and the save file keys.
#macro ELEMENT_COUNT 7
function element_definitions() {
    // vfx: palette index of scripts/spell_vfx (vfx_palette). ready: has elemental versions of large nodes (prototype: three).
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
        save_interval:20,        // seconds between two saves while particles keep coming in
        dev_stock:5000,          // test mode and review scenarios start with this much of every ready element (never saved)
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
        global.elem={total:array_create(ELEMENT_COUNT,0),run:array_create(ELEMENT_COUNT,0),seen:array_create(ELEMENT_COUNT,false),
            pulse:array_create(ELEMENT_COUNT,0),rng:90211,spawn_n:0,dirty:false,save_timer:0,loaded:"",owned:{},active:{}};
    }
    return global.elem;
}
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
    if(mode=="dev"){for(var i=0;i<ELEMENT_COUNT;i++)if(d[i].ready){s.total[i]=element_config().dev_stock;s.seen[i]=true;}return false;}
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
/// New run: the run counters start at zero, the permanent stock stays.
function element_reset_run() {
    var s=element_state();
    for(var i=0;i<ELEMENT_COUNT;i++){s.run[i]=0;s.pulse[i]=0;}
    s.rng=90211+(variable_global_exists("selected_level") ? global.selected_level*7919 : 0);
    element_load();
}
function element_step(_dt) {
    var s=element_state();
    for(var i=0;i<ELEMENT_COUNT;i++)if(s.pulse[i]>0)s.pulse[i]=max(0,s.pulse[i]-_dt/element_config().hud_seconds);
    if(s.dirty){s.save_timer+=_dt;if(s.save_timer>=element_config().save_interval)element_save();}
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
/// element count add up, nothing is lost. Boss particles, flying and pulled particles keep to themselves; the legacy
/// suites keep one particle per kill.
function element_cloud_merge(_c) {
    if(spell_legacy() || _c.elem_big || _c.burst_time>0 || _c.magnetized)return false;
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
/// Pickup: permanent stock, run counter, first discovery.
function element_collect(_c) {
    spell_event_mote(); // Partikelheilung (choice rank of Erneuerung)
    var s=element_state(),i=clamp(_c.element,0,ELEMENT_COUNT-1),v=max(0,_c.elem_value);
    s.total[i]+=v;s.run[i]+=v;s.pulse[i]=1;s.dirty=true;run_totals().particles+=v;
    if(!s.seen[i]){s.seen[i]=true;feedback_toast_add("Neues Element entdeckt: "+element_name(i),element_color(i,1));}
}
/// Test modes (user order 01.12.2026): every element without limit and as found, so every elemental version can be
/// bought. The stock of a test session is never saved (element_persistent).
function element_unlimited() {return dev_session_active();}
function element_seen(_i) {return element_unlimited() || element_state().seen[clamp(_i,0,ELEMENT_COUNT-1)];}
function element_stock(_i) {if(element_unlimited())return 999999;return element_state().total[clamp(_i,0,ELEMENT_COUNT-1)];}
/// Spend from the permanent stock (only elemental versions of large nodes call this).
function element_spend(_i,_amount) {
    var s=element_state();if(_i<0 || _i>=ELEMENT_COUNT)return false;
    if(element_unlimited())return true;
    if(s.total[_i]<_amount)return false;
    s.total[_i]-=_amount;s.dirty=true;return true;
}
/// Counter text of the HUD: from 10 000 on in thousands, so that seven counters never reach the ability slots.
function element_hud_text(_n) {return _n>=10000 ? string(_n div 1000)+"k" : string(_n);}
/// Left edge of the counter row (for the layout test).
/// Left edge of the element counters: they wrap into a second row above before they reach the slot block
/// (element_hud_rows, four slots since 02.12.2026).
function element_hud_left() {
    var R=element_hud_rows(),left=hud_corner().right;
    for(var i=0;i<array_length(R);i++)left=min(left,R[i].x-R[i].w+8);
    return left;
}
/// Places of the counters: [{i, x (right edge), y, w}]; a new row starts 18 px higher when a counter would reach the slots.
function element_hud_rows() {
    var s=element_state(),hc=hud_corner(),xx=hc.right,yy=hc.el_y,limit=hud_layout().x1+14,out=[];draw_set_font(-1);
    for(var i=ELEMENT_COUNT-1;i>=0;i--) {
        if(!s.seen[i])continue;
        var w=string_width(element_hud_text(s.total[i]))+26;
        if(xx-w<limit && xx<hc.right){xx=hc.right;yy-=18;}
        array_push(out,{i:i,x:xx,y:yy,w:w});xx-=w;
    }
    return out;
}
/// HUD: the stock of every discovered element, bottom right above the experience bar. A counter lights up on pickup.
function element_hud_draw() {
    if(global.game_paused || !instance_exists(ObjectPlayer))return;
    var s=element_state(),R=element_hud_rows(); // below the life line, left of the minimap (draft G, 29.11.2026); second row when needed
    draw_set_font(-1);draw_set_valign(fa_middle);draw_set_halign(fa_right);
    for(var r=0;r<array_length(R);r++) {
        var i=R[r].i,xx=R[r].x,yy=R[r].y;
        var txt=element_hud_text(s.total[i]),tw=string_width(txt),p=s.pulse[i],spr=element_sprite(i,false);
        if(p>0){draw_set_alpha(.25*p);draw_set_color(element_color(i,2));draw_rectangle(xx-tw-20,yy-9,xx+2,yy+9,false);}
        draw_set_alpha(.7);draw_set_color(c_black);draw_text(xx+1,yy+1,txt);
        draw_set_alpha(1);draw_set_color(merge_color(make_color_rgb(221,233,230),element_color(i,2),p));draw_text(xx,yy,txt);
        // the element's symbol (the particle sprites of 28.11.2026; user 04.12.2026: "so ein Feuerding" instead of loose pixels)
        if(spr>=0){var sk=1+.3*p;draw_sprite_ext(spr,floor(current_time/110) mod sprite_get_number(spr),round(xx-tw-11),round(yy),sk,sk,0,c_white,1);}else element_cloud_icon(xx-tw-10,yy,i,1+.4*p);
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
