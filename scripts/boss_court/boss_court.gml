/// Five campaign finales. Each entry describes its own actions, audio and written fight.
/// Damage profiles refer to the end boss formerly in the slot. There is no second damage table.
function court_def(_id,_name,_level,_element,_rad,_height,_rows,_titles,_orders) {
    var moves=[],phases=[],prefix="spr_boss_court_"+_id;
    for(var i=0;i<9;i++){
        var row=_rows[i],basis=dragon_encounter_config(row[4]);
        array_push(moves,{id:i+1,key:row[0],name:row[1],mechanic:row[0],warning:row[2],active:row[3],
            damage:basis.damage,radius:basis.radius,cue:row[5],implemented:true});
    }
    for(var p=0;p<4;p++){
        var steps=[{a:"say",text:"Phase "+string(p+1)+" - "+_titles[p],phase:true}],restart=1;
        for(var j=0;j<array_length(_orders[p]);j++){
            var n=_orders[p][j];
            if(n==0){array_push(steps,{a:"rest",t:1.15});continue;}
            if(n==10){restart=array_length(steps);continue;} // one-time opening
            var s={a:"attack",k:moves[abs(n)-1].key};
            if(n<0)s.cut=.3; // the following cast starts over the remaining effects
            array_push(steps,s);
        }
        array_push(phases,{loop:restart,steps:steps});
    }
    return {id:_id,kind:_id,name:_name,court_level:_level,order_only:true,implemented:true,base_hp:9200,
        abilities:moves,phases:phases,el:_element,rad:_rad,tall:_height,required_sprite:prefix,parts:prefix+"_parts",fx:prefix+"_fx"};
}
function court_roster(){
    static roster=[
        court_def("silk","Die Seidenkoenigin",1,5,62,174,[
            ["silk_cut","Fadenschnitt",1.25,1.3,"beam","w_bow_shot+f_strahl"],
            ["silk_fang","Doppelstich",1.05,1.1,"arc","w_sword_swing+w_arrow_hit"],
            ["silk_jump","Kronensprung",1.55,.65,"slam","w_heavy_hit+e_earth_hit"],
            ["silk_pearl","Perlenfaecher",1.1,1.25,"volley","f_geschoss+e_light_cast"],
            ["silk_loom","Webstuhl",1.4,1.75,"beam","w_bow_shot+f_geschoss"],
            ["silk_back","Rueckstich",1.55,.55,"arc","w_crossbow+f_schritt"],
            ["silk_swing","Pendelkokon",1.25,2.4,"stomp","w_heavy_swing+e_wind_cast"],
            ["silk_veil","Schleiersaum",1.4,1.65,"vortex","f_wirbel+e_wind_cast"],
            ["silk_crown","Kronennetz",1.55,3.8,"beam","f_geschoss+e_light_big"]
        ],["Der erste Faden","Am Webstuhl","Unter dem Schleier","Die Krone reisst"],
        [[1,2,3,0],[4,-5,3,0,6],[7,10,7,1,8,0,6],[9,10,-9,3,0,-4,5]]),
        court_def("glass","Die Glasheilige",3,5,45,190,[
            ["glass_prism","Prisma",1.3,.55,"beam","e_light_cast+e_ice_hit"],
            ["glass_wing","Fluegelschlag",1.1,1.3,"volley","f_faecher+e_ice_cast"],
            ["glass_rose","Fensterrose",1.5,1.7,"vortex","f_nova+e_light_cast"],
            ["glass_split","Brechung",1.2,1.5,"beam","f_strahl+e_light_hit"],
            ["glass_rain","Scherbenfall",1.35,1.9,"meteor","f_regen+e_ice_hit"],
            ["glass_mirror","Spiegelgang",1.5,2,"beam","e_ice_big+f_strahl"],
            ["glass_halo","Sonnenkranz",1.25,2.2,"vortex","f_wirbel+e_light_cast"],
            ["glass_gate","Bleifenster",1.4,1.9,"arc","f_schild+e_ice_cast"],
            ["glass_dawn","Morgenlicht",1.6,3,"beam","e_light_big+f_faecher"]
        ],["Erstes Licht","Gebrochene Fluegel","Das leere Fenster","Morgenlicht"],
        [[1,2,3],[4,2,5,0,3],[6,10,7,1,8,0,4],[9,0,-2,6,7,5]]),
        court_def("grave","Der Grabastronom",4,6,50,182,[
            ["grave_moon","Steinmond",1.35,3.4,"stomp","e_earth_cast+f_wirbel"],
            ["grave_sling","Steinschleuder",1.2,1.8,"meteor","w_heavy_swing+e_earth_hit"],
            ["grave_star","Sternenstaub",1.1,1.2,"volley","e_light_cast+f_geschoss"],
            ["grave_axis","Polachse",1.4,2.3,"beam","f_strahl+e_earth_cast"],
            ["grave_crater","Mondkrater",1.5,1.65,"slam","e_earth_big+w_heavy_hit"],
            ["grave_twin","Doppelgestirn",1.4,3.8,"stomp","e_earth_big+f_wirbel"],
            ["grave_eclipse","Finsternis",1.55,2.1,"void","e_dark_big+f_nova"],
            ["grave_tail","Kometenschweif",1.4,2.6,"meteor","f_regen+e_earth_cast"],
            ["grave_fall","Himmelssturz",1.6,3.8,"slam","w_heavy_ring+e_earth_big"]
        ],["Erste Bahn","Schiefe Achse","Kein Tageslicht","Das letzte Gestirn"],
        [[1,2,3],[4,5,1,0,2],[7,10,-6,3,0,8,4],[9,0,7,-1,3,2,5]]),
        court_def("ash","Die Aschebraut",5,1,39,164,[
            ["ash_step","Erster Schritt",1.3,1.3,"arc","f_schritt+e_fire_cast"],
            ["ash_turn","Pirouette",1.3,1.7,"vortex","f_wirbel+e_fire_cast"],
            ["ash_bloom","Rosenwurf",1.1,1.2,"volley","f_faecher+e_fire_hit"],
            ["ash_train","Schleppe",1.5,2,"beam","f_strahl+e_fire_cast"],
            ["ash_waltz","Walzerschritt",1.4,2.4,"arc","f_schritt+e_fire_hit"],
            ["ash_coal","Kohleregen",1.4,2.2,"meteor","f_regen+e_fire_cast"],
            ["ash_kiss","Glutkuss",1.25,2.1,"void","e_dark_cast+e_fire_hit"],
            ["ash_ribbon","Flammenband",1.5,2.8,"vortex","f_wirbel+e_fire_big"],
            ["ash_vow","Letzter Schwur",1.7,3.8,"slam","f_nova+e_fire_big"]
        ],["Einladung","Drei Schritte","Die schwarze Rose","Letzter Tanz"],
        [[1,2,3],[5,4,0,3,1],[6,10,7,5,8,0,2],[9,0,4,-3,8,7]]),
        court_def("masks","Die Maskenprozession",6,7,57,184,[
            ["masks_tear","Trauerzug",1.4,1.8,"meteor","f_regen+e_dark_cast"],
            ["masks_gold","Goldurteil",1.25,.9,"beam","e_light_hit+f_strahl"],
            ["masks_cry","Klageschrei",1.35,1.8,"vortex","e_dark_cast+f_nova"],
            ["masks_dirge","Totenlied",1.1,1.25,"volley","e_dark_hit+f_faecher"],
            ["masks_court","Thronsaal",1.45,2.3,"beam","f_schild+e_light_cast"],
            ["masks_echo","Echo",1.45,2.4,"void","f_nova+e_dark_hit"],
            ["masks_chain","Klageband",1.45,2,"arc","f_geschoss+e_dark_cast"],
            ["masks_law","Richterspruch",1.5,2.4,"stomp","e_light_big+w_heavy_ring"],
            ["masks_three","Dreiklang",1.6,4.2,"arc","e_dark_big+e_light_big"]
        ],["Drei Stimmen","Wechselgesang","Unter dem Mantel","Dreiklang"],
        [[1,2,3],[4,2,5,6,0],[7,10,7,8,3,0,4],[9,0,-4,5,7,6,8]])
    ];
    return roster;
}
function court_for_level(_level){
    var r=court_roster();
    for(var i=0;i<array_length(r);i++)if(r[i].court_level==_level)return r[i].id;
    return "";
}
function court_assets_ready(_d){
    if(sprite_get_number(asset_get_index(_d.required_sprite))!=4)return false;
    var parts=asset_get_index(_d.parts),fx=asset_get_index(_d.fx);
    if(!sprite_exists(parts) || !sprite_exists(fx) || sprite_get_number(parts)!=4 || sprite_get_number(fx)!=4)return false;
    for(var i=0;i<9;i++)if(array_length(fg_cue_layers(_d.abilities[i].cue))!=2)return false;
    return true;
}
function court_init(_b,_d){
    _b.court={def:_d,body:asset_get_index(_d.required_sprite),parts:asset_get_index(_d.parts),fx:asset_get_index(_d.fx),
        face:1,lead:1,last_lead:1,start:0,walk:0,hop:0,accent:0,anchors:[],flights:[],path:[],run:false,rage:false,
        drop:false,opening:true,spin:0,phase:1,cast:0,far:0,
        dmg:_d.abilities[0].damage*_b.v2_scaling.damage,warn:_d.abilities[0].warning,cue:_d.abilities[0].cue};
    var P=court_paint_sprites(_d.id);if(is_struct(P)){_b.court.body=P.body;_b.court.parts=P.parts;_b.court.fx=P.fx;_b.court.painted=true;} // painted pictures of the temple delivery (scripts/painted_art)
    _b.v2_attack=0;_b.v2_profile=_d.abilities[0];
    _b.visual_height=_d.tall;_b.body_radius=_d.rad;_b.contact_radius=_d.rad;
    _b.mask_index=boss_body_mask(_b.body_radius,_b.visual_height);
}
function court_test_place(_b,_side=1){
    if(!w3_on())return;
    var q=w3_level().boss,p=ObjectPlayer;
    _b.x=q[0];_b.y=q[1];
    // Side by side keeps the full silhouette and feet visible on the player camera.
    for(var i=0;i<4;i++){
        var xx=q[0]+[190,-190,0,0][i]*_side,yy=q[1]+[32,32,-190,190][i];
        if(!w3_blocked(xx,yy,24)){p.x=xx;p.y=yy;break;}
    }
    p.xprevious=p.x;p.yprevious=p.y;
    _b.v2_last_x=_b.x;_b.v2_last_y=_b.y;
}
/// Only after dwp_spawn_boss / test placement. The first four temple columns frame the nave.
function court_anchors(_b){
    var C=_b.court;
    if(array_length(C.anchors)>0)return C.anchors;
    var cx=_b.x,cy=_b.y,rx=320,ry=210;
    if(w3_on() && w3_level().key=="tempel"){
        var hall=w3_level().arena;
        if(point_in_rectangle(cx,cy,hall[0],hall[1],hall[2],hall[3])){
            cx=(hall[0]+hall[2])*.5;cy=(hall[1]+hall[3])*.5;rx=432;ry=288;
        }
    }
    C.anchors=[[cx-rx,cy-ry],[cx+rx,cy-ry],[cx+rx,cy+ry],[cx-rx,cy+ry]];
    return C.anchors;
}
function court_enrage(_b){
    _b.court.rage=true;dult_say(_b.court.def.abilities[8].name,true);
    fg_sfx("boss_phase");
}
function court_destination(_b,_x,_y){
    var d=_b.body_radius;
    if(!w3_on())return [_x,_y];
    for(var i=0;i<=24;i++){
        var r=ceil(i/8)*56,a=i*135;
        var xx=_x+lengthdir_x(r,a),yy=_y+lengthdir_y(r,a);
        if(!w3_blocked(xx,yy,d))return [xx,yy];
    }
    return [_b.x,_b.y];
}
function court_begin(_b,_n){
    if(!instance_exists(ObjectPlayer) || _b.hp<=0 || !boss_v2_has(_b,_n))return;
    var C=_b.court,p=C.def.abilities[_n-1],pl=ObjectPlayer;
    _b.v2_target_x=pl.x;_b.v2_target_y=pl.y-10;_b.v2_attack=_n;_b.v2_profile=p;_b.boss_cast=p.name;
    _b.v2_angle=point_direction(_b.x,_b.y,pl.x,pl.y-10);
    _b.v2_warning=p.warning;_b.v2_active=p.active;_b.v2_attack_age=0;
    boss_encounter_state(_b,"windup",p.warning);boss_v2_note(_b,_n);
    C.cast=_n;C.start=_b.v2_clock;C.run=false;C.drop=false;C.path=[];C.hop=0;
    C.face=pl.x<_b.x ? -1 : 1;C.last_lead=C.lead;
    C.lead=_n==9 ? 0 : (_n-1) mod 3;
    C.dmg=p.damage*_b.v2_scaling.damage;C.warn=p.warning;C.cue=p.cue;
    C.ox=_b.x;C.oy=_b.y;C.tx=pl.x;C.ty=pl.y-10;C.dir=_b.v2_angle;
    if(C.phase!=_b.boss_phase){C.phase=_b.boss_phase;bv2_clear_owner(_b);C.flights=[];}
    fg_sfx(p.cue);
    switch(_b.v2_kind){
        case "silk":court_silk(_b,C,_n);break;
        case "glass":court_glass(_b,C,_n);break;
        case "grave":court_grave(_b,C,_n);break;
        case "ash":court_ash(_b,C,_n);break;
        case "masks":court_masks(_b,C,_n);break;
    }
    if(C.rage && _n!=9){
        var h=court_ring(_b,C.tx,C.ty,310,28,C.warn+.5,2.25,C.dir+180,95);
        h.expand_from=310;h.expand_to=65;h.ring_width=28;
    }
}
/// Motion and volleys use the same monotonically advancing time as the hazards.
function court_step(_b,_dt){
    var C=_b.court,t=_b.v2_clock-C.start,pl=ObjectPlayer;
    if(_b.v2_kind=="silk")court_anchors(_b);
    if(_b.boss_state=="transition"){
        if(C.phase!=_b.boss_phase){C.phase=_b.boss_phase;bv2_clear_owner(_b);C.flights=[];C.run=false;C.hop=0;}
        return;
    }
    if(C.run)court_motion(_b,C,t);
    if(_b.v2_kind=="masks" && C.cast==9 && t>C.warn+1.9)C.lead=2;
    if(_b.v2_kind=="silk" && C.cast==7){
        var lift=clamp(min(t,C.warn+3.1-t)/.62,0,1);
        C.hop=lift*lift*(3-2*lift)*82;
    }
    for(var i=array_length(C.flights)-1;i>=0;i--){
        var f=C.flights[i];if(_b.v2_clock<f.at)continue;
        for(var j=0;j<f.count;j++){
            var a=f.dir+(j-(f.count-1)*.5)*f.delta;
            var shot=bv2_bullet(_b,f.key,f.xx,f.yy,a,f.vel,f.dmg,10);
            if(is_struct(shot)){shot.bp=C.def.el;shot.curve=f.bend;}
        }
        array_delete(C.flights,i,1);bp_sound();
    }
    if(_b.boss_state=="recovery" && !C.run){
        var dist=point_distance(_b.x,_b.y,pl.x,pl.y),a=point_direction(_b.x,_b.y,pl.x,pl.y);
        if(dist>160){
            var v=min(dist-160,lerp(85,300,clamp((dist-250)/320,0,1))*_dt);
            for(var k=0;k<5;k++){
                var turn=a+court_turn(k),xx=_b.x+lengthdir_x(v,turn),yy=_b.y+lengthdir_y(v,turn);
                if(!w3_on() || !w3_blocked(xx,yy,_b.body_radius)){_b.x=xx;_b.y=yy;C.walk+=v*.085;break;}
            }
        }
        if(abs(pl.x-_b.x)>40)C.face=sign(pl.x-_b.x);
    }
}
function court_turn(_i){static turns=[0,43,-43,86,-86];return turns[_i];}
