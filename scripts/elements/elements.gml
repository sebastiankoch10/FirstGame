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
        save_file:"firstgame_elements.ini",
        save_interval:20,        // seconds between two saves while particles keep coming in
        dev_stock:5000,          // test mode and review scenarios start with this much of every ready element (never saved)
        boss_big:{mini:10,main:24},   // large particles a defeated boss scatters
        boss_value:{mini:6,main:10},  // elemental value of one large particle (new, untested design values)
        hud_seconds:4            // how long a counter stays highlighted after a pickup
    };
    return cfg;
}
function element_index(_id) {var d=element_definitions();for(var i=0;i<ELEMENT_COUNT;i++)if(d[i].id==_id)return i;return -1;}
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
    ini_open(element_config().save_file);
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
    ini_open(element_config().save_file);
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
    if(spr>=0){_c.sprite_index=spr;_c.image_index=st.spawn_n;_c.image_speed=1.4;}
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
    var s=element_state(),i=clamp(_c.element,0,ELEMENT_COUNT-1),v=max(0,_c.elem_value);
    s.total[i]+=v;s.run[i]+=v;s.pulse[i]=1;s.dirty=true;run_totals().particles+=v;
    if(!s.seen[i]){s.seen[i]=true;feedback_toast_add("Neues Element entdeckt: "+element_name(i),element_color(i,1));}
}
function element_stock(_i) {return element_state().total[clamp(_i,0,ELEMENT_COUNT-1)];}
/// Spend from the permanent stock (only elemental versions of large nodes call this).
function element_spend(_i,_amount) {
    var s=element_state();if(_i<0 || _i>=ELEMENT_COUNT || s.total[_i]<_amount)return false;
    s.total[_i]-=_amount;s.dirty=true;return true;
}
/// Counter text of the HUD: from 10 000 on in thousands, so that seven counters never reach the ability slots.
function element_hud_text(_n) {return _n>=10000 ? string(_n div 1000)+"k" : string(_n);}
/// Left edge of the counter row (for the layout test).
function element_hud_left() {
    var s=element_state(),xx=hud_corner().right;draw_set_font(-1);
    for(var i=ELEMENT_COUNT-1;i>=0;i--)if(s.seen[i])xx-=string_width(element_hud_text(s.total[i]))+26;
    return xx+8;
}
/// HUD: the stock of every discovered element, bottom right above the experience bar. A counter lights up on pickup.
function element_hud_draw() {
    if(global.game_paused || !instance_exists(ObjectPlayer))return;
    var s=element_state(),hc=hud_corner(),xx=hc.right,yy=hc.el_y; // below the life line, left of the minimap (draft G, 29.11.2026)
    draw_set_font(-1);draw_set_valign(fa_middle);draw_set_halign(fa_right);
    for(var i=ELEMENT_COUNT-1;i>=0;i--) {
        if(!s.seen[i])continue;
        var txt=element_hud_text(s.total[i]),tw=string_width(txt),p=s.pulse[i],spr=element_sprite(i,false);
        if(p>0){draw_set_alpha(.25*p);draw_set_color(element_color(i,2));draw_rectangle(xx-tw-20,yy-9,xx+2,yy+9,false);}
        draw_set_alpha(.7);draw_set_color(c_black);draw_text(xx+1,yy+1,txt);
        draw_set_alpha(1);draw_set_color(merge_color(make_color_rgb(221,233,230),element_color(i,2),p));draw_text(xx,yy,txt);
        if(spr>=0)draw_sprite_ext(spr,(current_time div 140) mod 6,xx-tw-10,yy+1,.8+.25*p,.8+.25*p,0,c_white,1);
        xx-=tw+26;
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
