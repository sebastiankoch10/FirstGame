/// K54 forms (user 09. and 10.12.2026, docs/Design/Progression & Builds.md "Formen und Elementkugeln"): ten active and
/// five passive neutral forms are the only offers. A full element container (scripts/element_drag, K57) gives a form
/// its element: with the element of its classic Fassung the form turns into that ability (Geschoss + Feuer = Feuerball,
/// the rank stays; catalog fields form, form_el, fassung), with any other element it keeps its own engine and every hit
/// takes the element's archetype (fm_el_hit). One element per ability (K57, agent's rule in the plan of 10.12.2026
/// evening): a new one replaces the old, the entry goes back to its form first. Before K57 a second element made a
/// fusion (rx_fused_hit, entries with two elements). Look (user 10.12.2026, concept boards K54): technique "Kern mit Schwarm", a bright core carries the
/// form, a pixel swarm around it shows the element (fire rises and flickers, ice stands in a grid with cold breath,
/// lightning jumps, wind curls, earth sinks in grains, light twinkles in place, darkness is pulled in); steel without one.
/// Values: catalog (tests/tools/build_spell_v2_catalog.py), fm_pv_values and fm_el_cfg; first values, untested.
/// K62 (user 12.12.2026, docs/Design/Formen & Elemente.md): every form and every pair of form and element becomes an
/// ability of its own with its own name and behaviour, built form by form in scripts/form_<key> (ids 600-799, catalog
/// field own; fm_own). An own ability does what its text says: the shared element extras (fm_el_hit) are not added.
#macro FM_FX_MAX 72
#macro FM_SHOTS_MAX 48

// ---------------- data ----------------
function fm_reset() {
    global.fm={fx:[],shots:[],souls:[],proc:false,arc_t:-1,light_t:-9,light_sum:0,seed:0,aura_t:0,stepn:0,
        shield:{cur:0,max:0,calm:99,flash:0,fill:0},wisp:{x:0,y:0,t:0,on:false},roll:{x:0,y:0,on:false}};
}
function fm_state() {if(!variable_global_exists("fm") || !is_struct(global.fm))fm_reset();return global.fm;}
function fm_is(_sid) {return (_sid>=401 && _sid<=410) || (_sid>=501 && _sid<=505);}
/// An own ability of a form (K62): its behaviour lives in scripts/form_<key>, the shared element extras do not apply.
function fm_own(_sid) {var d=GetSpellData(_sid);return is_struct(d) && variable_struct_exists(d,"own") && d.own;}
function fm_key(_sid) {var d=GetSpellData(_sid);return (is_struct(d) && variable_struct_exists(d,"form_key")) ? d.form_key : "";}
/// The form an ability belongs to: itself for a form, the form of a classic Fassung, -1 for the rest.
function fm_form_of(_sid) {if(fm_is(_sid))return _sid;var d=GetSpellData(_sid);return (is_struct(d) && variable_struct_exists(d,"form")) ? d.form : -1;}
/// The classic Fassung of form _form with element _el (ability id) or -1.
function fm_fassung(_form,_el) {var d=GetSpellData(_form);return (is_struct(d) && variable_struct_exists(d,"fassung") && _el>=0 && _el<7) ? d.fassung[_el] : -1;}
/// New entry of the build (learn_spell): its form and the elements it starts with (a Fassung learned directly, as the
/// tests do, carries its own).
function fm_entry_init(_e) {var d=GetSpellData(_e.id);_e.form=fm_form_of(_e.id);_e.els=(is_struct(d) && variable_struct_exists(d,"form_el")) ? [d.form_el] : [];return _e;}
/// The entry that holds form _form (also after it turned into a Fassung), or undefined.
function fm_entry_of_form(_form) {
    for(var g=0;g<2;g++){var L=g==0 ? global.active_spells : global.passive_spells;
        for(var i=0;i<array_length(L);i++){var e=L[i];if(e.id==_form || fm_form_of(e.id)==_form)return e;}} // also entries made without fm_entry_init (test room, tests)
    if(variable_global_exists("rx")){var F=global.rx.fused;for(var i=0;i<array_length(F);i++){var e=F[i];if(e.id==_form || fm_form_of(e.id)==_form)return e;}} // the partner of a fusion (K58): never offered again
    return undefined;
}
/// Elements of ability _sid in the build (order of scripts/reactions: 0 fire ... 6 dark); a Fassung outside the build
/// answers with its own element.
function fm_els(_sid) {
    var e=spell_entry(_sid);if(!is_struct(e))e=spell_fused_entry(_sid); // a fused partner left the lists (K58)
    if(is_struct(e) && variable_struct_exists(e,"els"))return e.els;
    var d=GetSpellData(_sid);return (is_struct(d) && variable_struct_exists(d,"form_el")) ? [d.form_el] : [];
}
function fm_el(_sid) {var E=fm_els(_sid);return array_length(E)>0 ? E[0] : -1;}
/// Can entry _e take element _el? Every ability that comes from a form, unless it carries exactly this element already
/// (one element per ability, K57). The value passives of before (301, 309, 312) have no form.
function fm_can_take(_e,_el) {
    if(!is_struct(_e) || _el<0 || _el>6 || fm_form_of(_e.id)<=0 || variable_struct_exists(_e,"fused"))return false; // a fusion keeps its elements (K58)
    var E=variable_struct_exists(_e,"els") ? _e.els : [];
    return !(array_length(E)==1 && E[0]==_el);
}
/// What entry _e becomes with element _el (preview of the drag menu): {id, name, fusion, text, old} where old is the
/// element it carries now and loses (-1 none).
function fm_preview(_e,_el) {
    var E=variable_struct_exists(_e,"els") ? _e.els : [],old=array_length(E)>0 ? E[0] : -1,form=fm_form_of(_e.id),f=fm_fassung(form,_el);
    if(f>0)return {id:f,name:spell_title(f),fusion:false,text:GetSpellData(f).desc,old:old};
    return {id:form,name:spell_title(form)+" ("+element_name(_el)+")",fusion:false,text:fm_el_text(_el),old:old};
}
/// Sets the id of entry _e (form or Fassung) and its name; an active one takes the cooldown of the new id (the running
/// cooldown never grows).
function fm_entry_set(_e,_sid) {
    var d=GetSpellData(_sid);if(!is_struct(d))return;
    _e.id=_sid;_e.name=d.name;
    if(d.type==1){var v=spell_values(_sid,_e.level);_e.cooldown=v.cooldown;_e.cooldown_timer=min(_e.cooldown_timer,v.cooldown);}
}
/// Element _el goes to entry _e (K57): an element it carries is replaced, the entry goes back to its form, then the form
/// turns into its Fassung of the new element where one exists (the rank and the running cooldown stay). Returns false
/// when _e cannot take it.
function fm_give(_e,_el) {
    if(!fm_can_take(_e,_el))return false;
    if(!variable_struct_exists(_e,"form"))_e.form=fm_form_of(_e.id);
    if(_e.id!=_e.form)fm_entry_set(_e,_e.form);
    _e.els=[_el];
    var f=fm_fassung(_e.form,_el);if(f>0)fm_entry_set(_e,f);
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}

// ---------------- element archetypes (forms without a Fassung, auto hits of a large node with wind, earth, light, dark) ----------------
/// First values, untested: fire burns, ice chills and the third hit freezes, lightning arcs on, wind throws back, earth
/// staggers and hits harder, light heals the hero a little, darkness marks a soul that jumps on when the enemy dies.
/// Bosses are never frozen, thrown or staggered (nothing skips a boss mechanic).
function fm_el_cfg() {
    static c={burn_s:3,burn_part:.12,chill_s:2.5,chill:.6,chill_boss:.85,freeze_hits:3,freeze_s:1,freeze_lock:3.5,
        arc_range:150,arc_part:.5,arc_gap:.12,push:140,stagger:.3,earth_dmg:.2,light_part:.04,light_cap:2,soul_s:3,soul_part:.6,soul_range:220};
    return c;
}
/// _weapon: the text on the hits of the weapon (big talent node), where earth only staggers (fm_damage_factor counts forms).
function fm_el_text(_el,_weapon=false) {
    if(_weapon && _el==4)return "Treffer lassen normale Gegner taumeln.";
    static T=["Treffer entzuenden den Gegner.","Treffer verlangsamen, der dritte friert normale Gegner kurz ein.","Jeder Treffer springt auf einen weiteren Gegner ueber.",
        "Treffer stossen normale Gegner zurueck.","Schwere Treffer: mehr Schaden, normale Gegner taumeln.","Treffer heilen dich ein wenig.",
        "Getroffene tragen eine Seele: Stirbt der Gegner, springt sie auf den naechsten ueber."];
    return T[clamp(_el,0,6)];
}
/// Damage factor of a form's hits (apply_attack_damage): earth hits harder.
function fm_damage_factor(_sid) {return (fm_is(_sid) && fm_el(_sid)==4) ? 1+fm_el_cfg().earth_dmg : 1;}
/// A form hit landed (apply_attack_damage, spells): the archetype of its element.
function fm_hit(_t,_sid,_dmg) {if(fm_is(_sid)){var el=fm_el(_sid);if(el>=0)fm_el_hit(_t,_dmg,el,_sid);}}
function fm_el_hit(_t,_dmg,_el,_sid) {
    var S=fm_state();if(S.proc || !instance_exists(_t) || !instance_exists(ObjectPlayer) || _el<0)return;
    var C=fm_el_cfg(),actor=boss_is_actor(_t),now=global.round_seconds,pl=ObjectPlayer;
    S.proc=true;
    switch(_el) {
        case 0:_t.burn_time=max(_t.burn_time,C.burn_s*room_speed);_t.burn_dps=max(_t.burn_dps,_dmg*C.burn_part);_t.burn_spell_id=_sid;_t.burn_quiet=true;break;
        case 1:
            _t.slow_time=max(_t.slow_time,C.chill_s*room_speed);_t.slow_factor=actor ? min(_t.slow_factor,C.chill_boss) : min(_t.slow_factor,C.chill);
            if(actor || (variable_instance_exists(_t,"elem_freeze_lock") && now<_t.elem_freeze_lock))break;
            if(!variable_instance_exists(_t,"elem_frost") || !variable_instance_exists(_t,"elem_frost_until") || now>_t.elem_frost_until)_t.elem_frost=0;
            _t.elem_frost++;_t.elem_frost_until=now+C.chill_s;
            if(_t.elem_frost>=C.freeze_hits){_t.elem_frost=0;_t.elem_frozen_until=now+C.freeze_s;_t.elem_freeze_lock=now+C.freeze_lock;_t.hit_stun=max(_t.hit_stun,C.freeze_s);}
            break;
        case 2:{
            if(S.arc_t>now)break;S.arc_t=now+C.arc_gap;
            var best=noone,bd=C.arc_range,tx=_t.x,ty=_t.y,me=_t.id;
            with(ObjectMonster)if(hp>0 && id!=me){var dd=point_distance(x,y,tx,ty);if(dd<bd){bd=dd;best=id;}}
            if(instance_exists(best)){fm_fx_add({kind:"arc",x:tx,y:ty,bx:best.x,by:best.y,dur:.2,el:2});apply_attack_damage(best,_dmg*C.arc_part,pl,_sid);}
            break;}
        case 3:if(!actor){var a=point_direction(pl.x,pl.y,_t.x,_t.y);_t.knock_vx=lengthdir_x(C.push,a);_t.knock_vy=lengthdir_y(C.push,a);}break;
        case 4:if(!actor)_t.hit_stun=max(_t.hit_stun,C.stagger);break;
        case 5:{
            if(now>S.light_t+1){S.light_t=now;S.light_sum=0;}
            var h=min(_dmg*C.light_part,C.light_cap-S.light_sum);
            if(h>0 && pl.hp<pl.max_hp){var b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+h);S.light_sum+=pl.hp-b;run_stats_heal(_sid,pl.hp-b);}
            break;}
        case 6:_t.fm_soul_until=now+C.soul_s;_t.fm_soul_dmg=_dmg;_t.fm_soul_sid=_sid;break;
    }
    S.proc=false;
}
/// An enemy died (rx_on_death): a soul of darkness on it jumps to the nearest other enemy.
function fm_on_death(_e) {
    fm_flaeche_death(_e); // Flaechenbrand: who dies in the fire leaves a new one (scripts/form_flaeche)
    if(!variable_instance_exists(_e,"fm_soul_until") || _e.fm_soul_until<global.round_seconds)return;
    var S=fm_state(),C=fm_el_cfg();if(array_length(S.souls)>=24)return;
    var best=noone,bd=C.soul_range,ex=_e.x,ey=_e.y,me=_e.id;
    with(ObjectMonster)if(hp>0 && id!=me){var dd=point_distance(x,y,ex,ey);if(dd<bd){bd=dd;best=id;}}
    with(ObjectBossMonster)if(hp>0){var db=point_distance(x,y,ex,ey);if(db<bd){bd=db;best=id;}}
    if(instance_exists(best))array_push(S.souls,{x:ex,y:ey,t:best,dmg:_e.fm_soul_dmg*C.soul_part,sid:_e.fm_soul_sid,age:0,seed:S.seed++});
    _e.fm_soul_until=0;
}

// ---------------- active forms ----------------
function fm_fx_add(_f) {var S=fm_state();if(array_length(S.fx)>=FM_FX_MAX)array_delete(S.fx,0,1);_f.age=0;_f.seed=S.seed++;if(!variable_struct_exists(_f,"el"))_f.el=-1;array_push(S.fx,_f);return _f;}
function fm_shot(_sid,_x,_y,_dir,_range,_dmg,_pierce,_lv,_core=2) {
    var S=fm_state();if(array_length(S.shots)>=FM_SHOTS_MAX)return;
    var d=GetSpellData(_sid);array_push(S.shots,{sid:_sid,x:_x,y:_y,sx:_x,sy:_y,dir:_dir,spd:(is_struct(d) && variable_struct_exists(d,"projectile_speed")) ? d.projectile_speed : 9,left:_range,dmg:_dmg,pierce:_pierce,lv:_lv,hit:[],el:fm_el(_sid),core:_core,seed:S.seed++});
}
/// Up to _n targets around (_x,_y) within _range, nearest first, the aimed one first.
function fm_targets_near(_x,_y,_range,_n,_first) {
    var out=[_first],L=[];
    with(ObjectMonster)if(hp>0 && id!=_first.id){var dd=point_distance(x,y,_x,_y);if(dd<=_range)array_push(L,[dd,id]);}
    array_sort(L,function(a,b){return a[0]-b[0];});
    for(var i=0;i<array_length(L) && array_length(out)<_n;i++)array_push(out,L[i][1]);
    return out;
}
/// Casts active form _spell at _target (cast_spell). Areas lie at the height of the bodies (y - 10) as the other spells.
function fm_cast(_spell,_target,_v) {
    var sid=_spell.id,k=fm_key(sid),pl=ObjectPlayer,d=GetSpellData(sid),lv=_spell.level,el=fm_el(sid),dmg=_v.damage;
    if(!instance_exists(_target) && k!="nova")return false;
    var ox=pl.x,oy=pl.y,tx=instance_exists(_target) ? _target.x : ox,ty=instance_exists(_target) ? _target.y : oy,aim=point_direction(ox,oy,tx,ty);
    var share=spell_final_share(d,lv),cue="magic_projectile";
    switch(k) {
        case "geschoss":{var T=fm_targets_near(ox,oy,_v.range,_v.stages,_target);for(var i=0;i<array_length(T);i++)fm_shot(sid,ox,oy,point_direction(ox,oy,T[i].x,T[i].y),_v.range,dmg,_v.pierce,lv,2);break;}
        case "faecher":{var n=max(2,_v.stages);for(var i=0;i<n;i++)fm_shot(sid,ox,oy,aim+(i-(n-1)*.5)*60/(n-1),_v.range,dmg,_v.pierce,lv,1);break;}
        case "strahl":{
            var len=_v.range*(share>0 ? d.final.range : 1),w=max(4,_v.radius),ex=ox+lengthdir_x(len,aim),ey=oy+lengthdir_y(len,aim);
            spell_v2_line(ox,oy-10,ex,ey-10,w,dmg,sid,lv);fm_fx_add({kind:"strahl",x:ox,y:oy-10,bx:ex,by:ey-10,w:w,dur:.45,el:el});cue="magic_hit";break;}
        case "kette":{
            var n=d.chain_base+floor((lv-1)/3)+round(d.final.chain*share),cur=_target,P=[[ox,oy-12]],taken=[];
            repeat(n+1){if(!instance_exists(cur))break;var cx=cur.x,cy=cur.y;array_push(taken,cur.id);array_push(P,[cx,cy-12]);spell_v2_hit(cur,dmg,sid,lv);
                var best=noone,bd=_v.chain_range;
                with(ObjectMonster)if(hp>0 && !array_contains(taken,id)){var dd=point_distance(x,y,cx,cy);if(dd<bd){bd=dd;best=id;}}
                cur=best;}
            fm_fx_add({kind:"kette",x:ox,y:oy-12,pts:P,dur:.45,el:el});cue="arcane_hit";break;}
        case "nova":cue=fm_nova_cast(sid,el,ox,oy,aim,_v,lv);break; // seven abilities of their own (scripts/form_nova)
        case "regen":{
            var n=_v.stages,D=[],L=spell_targets(tx,ty-10,140);
            for(var i=0;i<n;i++){var px=tx,py=ty;
                if(array_length(L)>0){var e=L[(i*7+3) mod array_length(L)];if(instance_exists(e)){px=e.x;py=e.y;}}
                if(i>=array_length(L)){px+=lengthdir_x(30+20*(i mod 3),i*137);py+=lengthdir_y(30+20*(i mod 3),i*137);}
                array_push(D,{x:px,y:py,at:.3+i*.15,done:false});}
            fm_fx_add({kind:"regen",x:tx,y:ty,drops:D,r:_v.radius,dmg:dmg,sid:sid,lv:lv,dur:.3+n*.15+.45,el:el});cue="skill_113";break;}
        case "flaeche":cue=fm_flaeche_cast(sid,el,tx,ty,_v,lv);break; // seven abilities of their own (scripts/form_flaeche)
        case "wirbel":fm_fx_add({kind:"wirbel",x:tx,y:ty,r:_v.radius,dmg:dmg,sid:sid,lv:lv,tick:.25,next:.1,dur:_v.duration,el:el});cue="skill_114";break;
        case "welle":fm_fx_add({kind:"welle",x:ox,y:oy,dir:aim,r:_v.radius,span:50,dmg:dmg,sid:sid,lv:lv,hit:[],dur:.55,el:el});cue="nova_cast";break;
        case "beschwoerung":fm_fx_add({kind:"pillar",x:ox+(lengthdir_x(1,aim)>=0 ? -22 : 22),y:oy-4,r:_v.radius,n:_v.stages,dmg:dmg,sid:sid,lv:lv,tick:.6,next:.3,zaps:[],dur:_v.duration,el:el});cue="magic_hit";break;
        default:return false;
    }
    run_stats_cast(sid);fg_sfx(cue);_spell.cooldown=_v.cooldown;_spell.cooldown_timer=_v.cooldown;
    return true;
}

// ---------------- passive forms ----------------
function fm_pv_values(_sid,_lv) {
    var lv=clamp(_lv,1,9),pw=instance_exists(ObjectPlayer) ? ObjectPlayer.player_power : 0;
    switch(_sid) {
        case 501:return {radius:70+5*lv,every:1,damage:round(3+2*lv+pw*.4)};
        case 502:return {capacity:8+5*lv,recharge:7,radius:100,damage:round(12+8*lv+pw*1.2)};
        case 503:return {every:1.6-.08*lv,damage:round(6+3*lv+pw*.8),range:300};
        case 504:return {damage:round(10+6*lv+pw*1.2),width:24};
        case 505:return {damage:round(5+3*lv+pw*.6),push:120,every:1};
    }
    return {};
}
function fm_pv_values_text(_sid,_lv) {
    var v=fm_pv_values(_sid,_lv);
    switch(_sid) {
        case 501:return "Radius: "+string(v.radius)+"\nJede Sekunde "+string(v.damage)+" Schaden an allen Gegnern darin";
        case 502:return "Schild: "+string(v.capacity)+" Schaden\nAufladung nach "+string(v.recharge)+" s ohne Treffer\nZerbricht er: "+string(v.damage)+" Schaden (Radius "+string(v.radius)+")";
        case 503:return "Schuss alle "+string_format(v.every,0,2)+" s: "+string(v.damage)+" Schaden\nReichweite "+string(v.range);
        case 504:return "Nach jeder Rolle: "+string(v.damage)+" Schaden an allen Gegnern auf der Rollstrecke";
        case 505:return "Beruehrung: "+string(v.damage)+" Schaden und Rueckstoss (je Gegner 1 s)";
    }
    return "";
}
function fm_pv_level(_sid) {return spell_level(_sid);}
/// Lines of a form for cards and tooltips (spell_values_text): counts of the active forms and the element it carries.
/// Numbers of the forms that are built as abilities of their own (scripts/form_<key>, K62); "" for the others.
function fm_key_text(_k,_sid,_v) {
    switch(_k) {
        case "flaeche":return fm_flaeche_text(_sid,_v);
        case "nova":return fm_nova_text(_sid,_v);
    }
    return "";
}
function fm_values_text(_sid,_v) {
    if(fm_own(_sid))return fm_key_text(fm_key(_sid),_sid,_v); // own abilities name their own numbers
    if(!fm_is(_sid))return "";
    var d=GetSpellData(_sid),k=fm_key(_sid),out="",lv=_v.level,el=fm_el(_sid);
    if(el<0){var own=fm_key_text(k,_sid,_v);if(own!="")return own;} // the form without an element is an ability of its own too
    if(k=="geschoss" || k=="faecher")out+="\nGeschosse: "+string(_v.stages);
    else if(k=="regen")out+="\nEinschlaege: "+string(_v.stages);
    else if(k=="kette")out+="\nSpruenge: "+string(d.chain_base+floor((lv-1)/3)+round(d.final.chain*spell_final_share(d,lv)))+" | Sprungweite: "+string(round(_v.chain_range));
    else if(k=="flaeche" || k=="wirbel" || k=="beschwoerung")out+="\nWirkdauer: "+string_format(_v.duration,0,1)+" Sekunden";
    if(el>=0)out+="\nElement "+element_name(el)+": "+fm_el_text(el);
    else out+="\nOhne Element: farblos wie Stahl. Eine volle Elementkugel gibt ihr eines.";
    return out;
}
/// Shield of the form (pv3_absorb, after the shields of the Fassungen). Returns what is left.
function fm_absorb(_pl,_dmg) {
    var S=fm_state(),sh=S.shield;sh.calm=0;if(_dmg<=0 || sh.cur<=0)return _dmg;
    var take=min(sh.cur,_dmg);sh.cur-=take;_dmg-=take;sh.flash=.25;run_stats_get(502).blocked+=take;
    if(sh.cur<=0){var lv=fm_pv_level(502);if(lv>0){var v=fm_pv_values(502,lv);spell_v2_area(_pl.x,_pl.y-10,v.radius,v.damage,502,lv);
        fm_fx_add({kind:"burst",x:_pl.x,y:_pl.y-10,r:v.radius,dur:.4,el:fm_el(502)});fg_sfx("explosion");run_stats_cast(502);}}
    return _dmg;
}
/// The hero rolls (spell_event_roll) and the roll ends (fm_step): the path of the roll hits.
function fm_on_roll(_pl) {if(fm_pv_level(504)>0){var R=fm_state().roll;R.x=_pl.x;R.y=_pl.y;R.on=true;}}
/// An enemy touches the hero (spell_event_touch): the spikes of the wall.
function fm_touch(_pl,_e) {
    var lv=fm_pv_level(505);if(lv<=0 || boss_is_actor(_e))return;
    if(variable_instance_exists(_e,"fm_wall_next") && _e.fm_wall_next>global.round_seconds)return;
    var v=fm_pv_values(505,lv);_e.fm_wall_next=global.round_seconds+v.every;
    apply_attack_damage(_e,v.damage,_pl,505);
    if(instance_exists(_e) && fm_el(505)!=3){var a=point_direction(_pl.x,_pl.y,_e.x,_e.y);_e.knock_vx=lengthdir_x(v.push,a);_e.knock_vy=lengthdir_y(v.push,a);}
}
function fm_pv_step(_pl,_dt) {
    var S=fm_state(),now=global.round_seconds;
    // Aura: a ring on the ground hits once a second
    var la=fm_pv_level(501);if(la>0){var va=fm_pv_values(501,la);S.aura_t+=_dt;if(S.aura_t>=va.every){S.aura_t=0;if(spell_v2_area(_pl.x,_pl.y-10,va.radius,va.damage,501,la)>0)run_stats_cast(501);}}
    // Schild: fills again after some seconds without a hit
    var ls=fm_pv_level(502),sh=S.shield;sh.flash=max(0,sh.flash-_dt);
    if(ls>0){var vs=fm_pv_values(502,ls);if(vs.capacity>sh.max)sh.cur+=vs.capacity-sh.max;sh.max=vs.capacity;sh.calm+=_dt;if(sh.calm>=vs.recharge)sh.cur=min(sh.max,sh.cur+sh.max*_dt);sh.cur=min(sh.cur,sh.max);}
    else {sh.cur=0;sh.max=0;}
    // Begleiter: a light beside the hero shoots at the nearest enemy
    var lb=fm_pv_level(503),W=S.wisp;
    if(lb>0){var vb=fm_pv_values(503,lb),s=fm_hero_k(),gx=_pl.x+22*s,gy=_pl.y+4;
        if(!W.on){W.x=gx;W.y=gy;W.on=true;}W.x=lerp(W.x,gx,min(1,_dt*4));W.y=lerp(W.y,gy,min(1,_dt*4));W.t+=_dt;
        if(W.t>=vb.every){var tg=combat_nearest(_pl,vb.range);if(instance_exists(tg)){W.t=0;fm_shot(503,W.x,W.y-26*s,point_direction(W.x,W.y,tg.x,tg.y),vb.range+60,vb.damage,false,lb,1);run_stats_cast(503);}}}
    else W.on=false;
    // Schritt: when the roll is over, its path hits
    var R=S.roll;
    if(R.on && !(variable_instance_exists(_pl,"dodge_timer") && _pl.dodge_timer>0)){R.on=false;var lr=fm_pv_level(504);
        if(lr>0){var vr=fm_pv_values(504,lr),ex=_pl.x,ey=_pl.y;
            if(point_distance(R.x,R.y,ex,ey)>=12){spell_v2_line(R.x,R.y-10,ex,ey-10,vr.width,vr.damage,504,lr);run_stats_cast(504);
                fm_fx_add({kind:"schritt",x:R.x,y:R.y,bx:ex,by:ey,dur:.6,el:fm_el(504),spr:variable_instance_exists(_pl,"fx_draw") && is_struct(_pl.fx_draw) ? _pl.fx_draw : undefined});}}}
}

// ---------------- step ----------------
function fm_step(_dt) {
    var S=fm_state();if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer;S.stepn++; // counts the steps, so effects can tell "the step before" (Treibsand)
    for(var i=array_length(S.fx)-1;i>=0;i--){var f=S.fx[i];f.age+=_dt;fm_fx_step(f,_dt);if(f.age>=f.dur)array_delete(S.fx,i,1);}
    for(var i=array_length(S.shots)-1;i>=0;i--){var s=S.shots[i],stp=s.spd*_dt*60;s.x+=lengthdir_x(stp,s.dir);s.y+=lengthdir_y(stp,s.dir);s.left-=stp;
        var E=spell_targets(s.x,s.y-10,10),hit=noone;
        for(var k=0;k<array_length(E);k++)if(!array_contains(s.hit,E[k].id)){hit=E[k];break;}
        if(instance_exists(hit)){array_push(s.hit,hit.id);spell_v2_hit(hit,s.dmg,s.sid,s.lv);fm_fx_add({kind:"spark",x:s.x,y:s.y-10,dur:.22,el:s.el});
            if(!s.pierce || boss_is_actor(hit)){array_delete(S.shots,i,1);continue;}}
        if(s.left<=0)array_delete(S.shots,i,1);}
    for(var i=array_length(S.souls)-1;i>=0;i--){var o=S.souls[i];o.age+=_dt;
        if(!instance_exists(o.t) || o.t.hp<=0 || o.age>2){array_delete(S.souls,i,1);continue;}
        var a=point_direction(o.x,o.y,o.t.x,o.t.y),dd=point_distance(o.x,o.y,o.t.x,o.t.y),stp=min(dd,7*_dt*60);o.x+=lengthdir_x(stp,a);o.y+=lengthdir_y(stp,a);
        if(dd<=10){apply_attack_damage(o.t,o.dmg,pl,o.sid);fm_fx_add({kind:"spark",x:o.x,y:o.y-10,dur:.25,el:6});array_delete(S.souls,i,1);}}
    fm_pv_step(pl,_dt);
}
function fm_fx_step(_f,_dt) {
    switch(_f.kind) {
        case "nova":fm_nova_step(_f,_dt);break;
        case "regen":for(var i=0;i<array_length(_f.drops);i++){var dp=_f.drops[i];if(!dp.done && _f.age>=dp.at){dp.done=true;spell_v2_area(dp.x,dp.y-10,_f.r,_f.dmg,_f.sid,_f.lv);light_own(dp.x,dp.y,_f.r*1.6,fm_col(_f.el,1),.7,.2);}}break;
        case "flaeche":fm_flaeche_step(_f,_dt);break;
        case "wirbel":
            _f.next-=_dt;if(_f.next<=0 && _f.age<_f.dur-.1){_f.next+=_f.tick;spell_v2_area(_f.x,_f.y-10,_f.r,_f.dmg,_f.sid,_f.lv);}
            light_own(_f.x,_f.y,_f.r*1.3,fm_col(_f.el,1),.35,.12);break;
        case "welle":{var cr=16+(_f.r-16)*min(1,_f.age/.45),T=spell_targets(_f.x,_f.y-10,cr+14);
            for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id))continue;
                if(abs(point_distance(_f.x,_f.y,e.x,e.y)-cr)<=18 && abs(angle_difference(point_direction(_f.x,_f.y,e.x,e.y),_f.dir))<=_f.span){array_push(_f.hit,e.id);spell_v2_hit(e,_f.dmg,_f.sid,_f.lv);}}
            break;}
        case "pillar":{
            _f.next-=_dt;if(_f.next<=0 && _f.age<_f.dur-.1){_f.next+=_f.tick;var L=[],fx0=_f.x,fy0=_f.y,rr=_f.r;
                with(ObjectMonster)if(hp>0){var dd=point_distance(x,y,fx0,fy0);if(dd<=rr)array_push(L,[dd,id]);}
                with(ObjectBossMonster)if(hp>0){var db=point_distance(x,y,fx0,fy0);if(db<=rr)array_push(L,[db,id]);}
                array_sort(L,function(a,b){return a[0]-b[0];});
                for(var i=0;i<min(_f.n,array_length(L));i++){var e=L[i][1];if(!instance_exists(e))continue;array_push(_f.zaps,{x:e.x,y:e.y-12,age:0});spell_v2_hit(e,_f.dmg,_f.sid,_f.lv);}}
            for(var i=array_length(_f.zaps)-1;i>=0;i--){_f.zaps[i].age+=_dt;if(_f.zaps[i].age>.16)array_delete(_f.zaps,i,1);}
            light_own(_f.x,_f.y-40*fm_hero_k(),70,fm_col(_f.el,1),.45,.12);break;}
    }
}

// ---------------- drawing: "Kern mit Schwarm" ----------------
/// Scale of the figures (the hero is drawn at player_scale): passive shapes stand around him in his size.
function fm_hero_k() {return instance_exists(ObjectPlayer) && variable_instance_exists(ObjectPlayer,"player_scale") ? ObjectPlayer.player_scale : 1.3;}
/// Ramp [core, light, body, shadow] of element _el (-1 steel), own side (scripts/style_colors).
function fm_ramp(_el) {return style_ramp(_el<0 ? 0 : element_vfx(_el),0);}
function fm_col(_el,_tone) {return fm_ramp(_el)[_tone];}
function fm_h(_i,_s) {return frac(abs(sin(_i*12.9898+_s*78.233))*43758.5453);}
/// One list of 1 x 1 pixels in world units (art pixel = world unit, Visuelles Leitbild 8.3) per call; fm_q adds one.
/// The list is cut into small batches: the runner drops the vertices past about 1000 of one primitive (half rings and
/// fields, 10.12.2026), and primitives of many thousand vertices crashed it on exit (scripts/elements, 29.11.2026).
function fm_pb() {global.fm_nv=0;if(!variable_global_exists("fm_tall"))global.fm_tall=false;draw_primitive_begin(pr_trianglelist);}
function fm_pe() {draw_primitive_end();}
function fm_q(_x,_y,_c,_a) {
    if(global.fm_nv>=480){draw_primitive_end();draw_primitive_begin(pr_trianglelist);global.fm_nv=0;}
    global.fm_nv+=6;
    // flat on the ground of the 3D world a single pixel is drawn one and a half wide and two tall: seen at a slant and
    // from afar, lines of one pixel broke up into dashes, and dashes are the warning of the enemies (picture check 13.12.2026)
    var x0=floor(_x),y0=floor(_y),x1=x0+(global.fm_tall ? 1.5 : 1),y1=y0+(global.fm_tall ? 2 : 1);
    draw_vertex_colour(x0,y0,_c,_a);draw_vertex_colour(x1,y0,_c,_a);draw_vertex_colour(x0,y1,_c,_a);
    draw_vertex_colour(x1,y0,_c,_a);draw_vertex_colour(x1,y1,_c,_a);draw_vertex_colour(x0,y1,_c,_a);
}
/// Height for a sign over an enemy's head: above its picture (enemy_draw: the sprite stands on its origin, scaled by the
/// body scale; baked skeletons carry the scale in the picture) and clear of its life bar, which hangs 40 px times the
/// body scale over the feet, across the chest of a tall body.
function fm_head_y(_e) {
    var ms=variable_instance_exists(_e,"monster_scale") ? _e.monster_scale : 1,art=(variable_instance_exists(_e,"skeleton_baked") && _e.skeleton_baked) ? ms : 1;
    return _e.y-max(40*ms+11,sprite_get_yoffset(_e.sprite_index)*ms/art*abs(_e.image_yscale)+7);
}
/// A horizontal run of pixels from _x0 to _x1 (both drawn) in row _y as one quad, and a filled disc of such runs: for
/// whole areas (a pit, a sheet of ice), where single pixels would be tens of thousands of vertices. Inside fm_pb/fm_pe.
function fm_run(_x0,_x1,_y,_c,_a) {
    if(_x1<_x0)return;if(global.fm_nv>=480){fm_pe();fm_pb();}
    global.fm_nv+=6;var x0=floor(_x0),x1=floor(_x1)+1,y0=floor(_y);
    draw_vertex_colour(x0,y0,_c,_a);draw_vertex_colour(x1,y0,_c,_a);draw_vertex_colour(x0,y0+1,_c,_a);
    draw_vertex_colour(x1,y0,_c,_a);draw_vertex_colour(x1,y0+1,_c,_a);draw_vertex_colour(x0,y0+1,_c,_a);
}
function fm_disc(_cx,_cy,_r,_c,_a) {for(var yy=-floor(_r);yy<=floor(_r);yy++){var w=floor(sqrt(max(0,_r*_r-yy*yy)));fm_run(_cx-w,_cx+w,_cy+yy,_c,_a);}}
function fm_line(_x0,_y0,_x1,_y1,_c,_a) {var n=max(1,ceil(max(abs(_x1-_x0),abs(_y1-_y0))));for(var i=0;i<=n;i++)fm_q(lerp(_x0,_x1,i/n),lerp(_y0,_y1,i/n),_c,_a);}
/// A core line: shadow below, body at the rim, light and core in the middle (_w pixels to each side). The width runs
/// along a pixel axis (vertical for flat lines, horizontal for steep ones): a normal at a slant left holes in the core.
function fm_bold(_x0,_y0,_x1,_y1,_R,_w,_a) {
    var n=max(1,ceil(max(abs(_x1-_x0),abs(_y1-_y0)))),flat=abs(_x1-_x0)>=abs(_y1-_y0),nx=flat ? 0 : 1,ny=flat ? 1 : 0;
    for(var i=0;i<=n;i++){var px=lerp(_x0,_x1,i/n),py=lerp(_y0,_y1,i/n);fm_q(px,py+_w+1,_R[3],.6*_a);
        for(var o=-_w-1;o<=_w+1;o++){var tone=abs(o)<=max(0,_w-1) ? 0 : (abs(o)<=_w ? 1 : 2);fm_q(px+nx*o,py+ny*o,_R[tone],_a);}}
}
function fm_ring(_cx,_cy,_r,_c,_a,_a0=0,_a1=360,_dash=0,_ph=0) {
    var n=max(8,ceil(_r*degtorad(abs(_a1-_a0))));
    for(var i=0;i<=n;i++){if(_dash>0 && ((i+_ph) mod _dash)==0)continue;var a=lerp(_a0,_a1,i/n);fm_q(_cx+lengthdir_x(_r,a),_cy+lengthdir_y(_r,a),_c,_a);}
}
function fm_dot(_x,_y,_R,_r,_a=1) {for(var yy=-_r;yy<=_r;yy++)for(var xx=-_r;xx<=_r;xx++)if(abs(xx)+abs(yy)<=_r+1)fm_q(_x+xx,_y+yy,abs(xx)+abs(yy)<=max(1,_r-1) ? _R[0] : _R[1],_a);}
/// Soft glow around a core (light and glow are no effect shape, rule 8.3).
function fm_glow(_x,_y,_r,_c,_a) {gpu_set_blendmode(bm_add);draw_set_alpha(_a);draw_circle_colour(_x,_y,_r,_c,c_black,false);draw_set_alpha(1);gpu_set_blendmode(bm_normal);}
/// One loose pixel of the swarm (inside fm_pb/fm_pe): base point (_x,_y) round the core (_cx,_cy), hash _h, time _t.
function fm_sp(_x,_y,_cx,_cy,_el,_R,_h,_t,_a,_shift=1) {
    var px=_x,py=_y,tone=_h<.5 ? 1 : 2,al=1;
    switch(_el) {
        case 0:{var life=frac(_h*7.3+_t*1.7);py-=life*7;px+=sin(_t*9+_h*40)*1.2;tone=life<.15 ? 0 : (life<.55 ? 1 : 2);al=1-life*.55;break;}
        case 1:px=round(px/2)*2;py=round(py/2)*2;break;
        case 2:{var j=floor(_t*14+_h*9);px+=((j*7+floor(_h*13)) mod 3-1)*2;py+=((j*5+floor(_h*29)) mod 3-1)*2;tone=frac(_h*3.1+j*.37)<.3 ? 0 : 1;al=frac(_h*5.7+j*.61)<.25 ? .4 : 1;break;}
        case 3:{var a=arctan2(py-_cy,px-_cx)+pi*.5,k=1+3*frac(_h*4.1+_t*.9);px+=cos(a)*k;py+=sin(a)*k*.7;tone=_h<.6 ? 1 : 2;al=.5+.45*frac(_h*9.7);break;}
        case 4:py+=frac(_h*3.3+_t*.7)*3;px=round(px/2)*2;py=round(py/2)*2;tone=_h<.6 ? 2 : 1;break;
        case 5:{var tw=floor(_t*6+_h*11) mod 3;tone=_h<.35 ? 0 : 1;al=tw==0 ? 1 : (tw==1 ? .8 : .35);break;}
        case 6:{var p=frac(_h+_t*.6)*.5;px=lerp(px,_cx,p);py=lerp(py,_cy,p);tone=_h<.6 ? 2 : 3;al=.7+.3*_h;break;}
    }
    fm_q(px,py,_R[min(3,tone+_shift)],al*_a);
}
/// The swarm over the flat point list _P [x0, y0, x1, y1, ...] and the marks of the element (inside fm_pb/fm_pe).
function fm_swarm(_P,_cx,_cy,_el,_t,_a,_seed,_shift=1) {
    var R=fm_ramp(_el),n=array_length(_P) div 2;if(n<=0)return;
    for(var i=0;i<n;i++)fm_sp(_P[i*2],_P[i*2+1],_cx,_cy,_el,R,fm_h(i,_seed),_t,_a,_shift);
    var tk=floor(_t*12);
    switch(_el) {
        case 0:for(var i=0;i<6;i++){var k=floor(fm_h(i,_seed+tk*.01)*n),life=frac(fm_h(i,_seed)+_t*1.3);fm_q(_P[k*2]+(fm_h(i+9,_seed)-.5)*5,_P[k*2+1]-4-life*9,R[life<.4 ? 1 : 2],.9*(1-life)*_a);}break;
        case 1:for(var i=0;i<10;i++){var k=floor(fm_h(i,_seed)*n);fm_q(_P[k*2]+(fm_h(i+3,_seed)-.5)*10,_P[k*2+1]+3+frac(fm_h(i+5,_seed)+_t*.4)*6,make_colour_rgb(220,245,255),.22*_a);}
            for(var i=0;i<3;i++){var k=floor(fm_h(i+20,_seed)*n),px=round(_P[k*2]/2)*2,py=round(_P[k*2+1]/2)*2-2;fm_q(px,py,R[0],_a);fm_q(px-1,py,R[1],.6*_a);fm_q(px+1,py,R[1],.6*_a);fm_q(px,py-1,R[1],.6*_a);fm_q(px,py+1,R[1],.6*_a);}break;
        case 2:{var tz=floor(_t*12);for(var i=0;i<4;i++){var a=floor(fm_h(i,_seed+tz)*n),b=floor(fm_h(i+7,_seed+tz)*n),ax=_P[a*2],ay=_P[a*2+1],bx=_P[b*2],by=_P[b*2+1],dd=point_distance(ax,ay,bx,by);
            if(dd>6 && dd<24){var m=3,lx=ax,ly=ay;for(var s=1;s<=m;s++){var u=s/m,jx=lerp(ax,bx,u)+(s<m ? (fm_h(s+i,_seed+tz)-.5)*5 : 0),jy=lerp(ay,by,u)+(s<m ? (fm_h(s+i+3,_seed+tz)-.5)*5 : 0);fm_line(lx,ly,jx,jy,R[1],_a);lx=jx;ly=jy;}}}break;}
        case 3:for(var i=0;i<3;i++){var k=floor(fm_h(i,_seed)*n),r=4+fm_h(i+2,_seed)*4,a0=fm_h(i+4,_seed)*360+_t*160;for(var s=0;s<9;s++)fm_q(_P[k*2]+lengthdir_x(r,a0+s*16),_P[k*2+1]+lengthdir_y(r,a0+s*16)*.5,R[1],(.55+.05*s)*_a);}break;
        case 4:for(var i=0;i<6;i++){var k=floor(fm_h(i,_seed)*n),gx=round(_P[k*2]+(fm_h(i+1,_seed)-.5)*8),gy=round(_P[k*2+1]+fm_h(i+2,_seed)*6),w=fm_h(i+3,_seed)<.5 ? 2 : 3;
                for(var dx=0;dx<w;dx++){fm_q(gx+dx,gy,R[2],_a);fm_q(gx+dx,gy+1,R[3],_a);}fm_q(gx,gy-1,R[1],.5*_a);}
            for(var i=0;i<10;i++){var k=floor(fm_h(i+30,_seed)*n);fm_q(_P[k*2]+(fm_h(i+31,_seed)-.5)*16,_P[k*2+1]+4+fm_h(i+32,_seed)*6,make_colour_rgb(150,130,100),.25*_a);}break;
        case 5:for(var i=0;i<3;i++){var k=floor(fm_h(i,_seed+floor(_t*2))*n),px=_P[k*2],py=_P[k*2+1];fm_q(px,py,R[0],_a);for(var s=1;s<=2;s++){var al=(s==1 ? .8 : .4)*_a;fm_q(px-s,py,R[1],al);fm_q(px+s,py,R[1],al);fm_q(px,py-s,R[1],al);fm_q(px,py+s,R[1],al);}}break;
        case 6:for(var i=0;i<4;i++){var k=floor(fm_h(i,_seed)*n),len=2+floor(fm_h(i+1,_seed)*3+frac(_t*.8+fm_h(i+2,_seed))*2);for(var s=0;s<len;s++)fm_q(_P[k*2],_P[k*2+1]+s,R[s<2 ? 2 : 3],(.8-s*.12)*_a);}
            for(var yy=-8;yy<=8;yy+=2)for(var xx=-12;xx<=12;xx+=2){var d=sqrt(sqr(xx/12)+sqr(yy/8));if(d>.55 && d<1)fm_q(_cx+xx,_cy+yy,c_black,.3*(1-abs(d-.78)/.23)*_a);}break;
    }
}
function fm_fade(_f,_in=.08,_out=.25) {return clamp(min(_f.age/_in,(_f.dur-_f.age)/_out),0,1);}
/// The upright parts of the forms in the world layer (spell_v2_draw, after the light: self-luminous). In the 3D level
/// their ground parts lie under the figures (fm_ground_draw, Kampf & Begegnungen 8: the hero stays on top); without
/// that pass (2D) everything is drawn here. _L of the draw functions: 0 ground parts, 1 upright parts, 2 both.
function fm_draw() {
    var S=fm_state();if(!instance_exists(ObjectPlayer))return;
    var t=current_time/1000,w3=w3_on(),L=w3 ? 1 : 2;
    if(w3)w3_ground();
    for(var i=0;i<array_length(S.fx);i++)fm_fx_draw(S.fx[i],t,w3,L);
    for(var i=0;i<array_length(S.shots);i++){var s=S.shots[i];if(w3)w3_up(s.x,s.y);fm_shot_draw(s.x,s.y-10,s.dir,min(s.core==2 ? 30 : 18,point_distance(s.sx,s.sy,s.x,s.y)),s.el,s.core,t,s.seed);}
    for(var i=0;i<array_length(S.souls);i++){var o=S.souls[i];if(!instance_exists(o.t))continue;if(w3)w3_up(o.x,o.y);fm_shot_draw(o.x,o.y-12,point_direction(o.x,o.y,o.t.x,o.t.y),12,6,1,t,o.seed);}
    fm_pv_draw(ObjectPlayer,t,w3,false,L);
    if(w3)w3_ground();
    draw_set_alpha(1);draw_set_colour(c_white);
}
/// Ground parts of the forms (scripts/render_fx ground_fx_draw, 3D level): fields, rings, lines on the floor and the
/// swarms on them lie under every figure and its bar; they take the light of the place like the other ground marks.
function fm_ground_draw() {
    if(!variable_global_exists("fm") || !instance_exists(ObjectPlayer) || !w3_on())return;
    var S=fm_state(),t=current_time/1000;w3_ground();global.fm_tall=true;
    for(var i=0;i<array_length(S.fx);i++)fm_fx_draw(S.fx[i],t,true,0);
    fm_pv_draw(ObjectPlayer,t,true,false,0);
    global.fm_tall=false;w3_ground();draw_set_alpha(1);draw_set_colour(c_white);
}
/// A flying core with its tail (shots, souls): in the upright frame of the shot (3D), head at (_x,_y).
function fm_shot_draw(_x,_y,_dir,_len,_el,_core,_t,_seed) {
    var R=fm_ramp(_el),P=[],bx=-lengthdir_x(1,_dir),by=-lengthdir_y(1,_dir);
    for(var i=0;i<14+_core*4;i++){var a=fm_h(i,_seed)*360,r=abs(fm_h(i+40,_seed)-.5)*5+1.5;array_push(P,_x+lengthdir_x(r,a),_y+lengthdir_y(r,a)*.9);}
    for(var i=0;i<(_core==2 ? 26 : 14);i++){var u=power(fm_h(i+80,_seed),1.3),sp=(fm_h(i+120,_seed)-.5)*(2+u*5);array_push(P,_x+bx*(3+u*_len)-by*sp,_y+by*(3+u*_len)+bx*sp);}
    fm_glow(_x,_y,_core==2 ? 10 : 6,R[2],.5);
    fm_pb();fm_bold(_x+bx*_len*.7,_y+by*_len*.7,_x+bx*2,_y+by*2,R,0,.75);fm_swarm(P,_x,_y,_el,_t,1,_seed,0);fm_dot(_x,_y,R,_core);fm_pe();
}
function fm_fx_draw(_f,_t,_w3,_L=2) {
    if(_f.kind=="flaeche"){fm_flaeche_draw(_f,_t,_w3,_L);return;} // ground and upright parts of its own (scripts/form_flaeche)
    if(_f.kind=="nova"){fm_nova_draw(_f,_t,_w3,_L);return;}
    var R=fm_ramp(_f.el),P=[],sd=_f.seed,a=fm_fade(_f),g=_L!=1,up=_L!=0;
    var gk=_f.kind=="arc" || _f.kind=="strahl" || _f.kind=="kette" || _f.kind=="wirbel" || _f.kind=="welle" || _f.kind=="burst";
    if(gk ? !g : (_f.kind=="spark" && !up))return; // whole ground kinds / the upright sparks; regen, pillar and schritt split below
    switch(_f.kind) {
        case "spark":{var u=_f.age/_f.dur;for(var i=0;i<10;i++){var ang=fm_h(i,sd)*360,r=2+u*(5+fm_h(i+3,sd)*6);array_push(P,_f.x+lengthdir_x(r,ang),_f.y+lengthdir_y(r,ang));}
            fm_pb();fm_swarm(P,_f.x,_f.y,_f.el,_t,1-u,sd,0);if(u<.4)fm_dot(_f.x,_f.y,R,1,1-u*2);fm_pe();break;}
        case "arc":{var u=_f.age/_f.dur;fm_pb();var m=5,lx=_f.x,ly=_f.y-12,tz=floor(_t*20);
            for(var s=1;s<=m;s++){var jx=lerp(_f.x,_f.bx,s/m)+(s<m ? (fm_h(s,sd+tz)-.5)*8 : 0),jy=lerp(_f.y-12,_f.by-12,s/m)+(s<m ? (fm_h(s+5,sd+tz)-.5)*8 : 0);fm_bold(lx,ly,jx,jy,R,0,1-u);lx=jx;ly=jy;}fm_pe();break;}
        case "strahl":{
            var len=point_distance(_f.x,_f.y,_f.bx,_f.by),n=min(140,floor(len*.45)),dx=(_f.bx-_f.x)/max(1,len),dy=(_f.by-_f.y)/max(1,len),w=max(1,round(_f.w/8)),u=_f.age/_f.dur;
            for(var i=0;i<n;i++){var tt=fm_h(i,sd),s=(fm_h(i+200,sd)<.5 ? -1 : 1)*(w+2+abs(fm_h(i+400,sd)-.5)*6);array_push(P,_f.x+dx*len*tt-dy*s,_f.y+dy*len*tt+dx*s);}
            var la=u<.4 ? 1 : clamp((1-u)/.6,0,1);fm_glow(_f.x,_f.y,10,R[1],.55*la);fm_glow(_f.bx,_f.by,8,R[2],.4*la);
            fm_pb();fm_bold(_f.x,_f.y,_f.bx,_f.by,R,w,la);fm_swarm(P,(_f.x+_f.bx)/2,(_f.y+_f.by)/2,_f.el,_t,la,sd);fm_dot(_f.x,_f.y,R,2,la);fm_pe();break;}
        case "kette":{
            var Q=_f.pts,u=clamp((_f.dur-_f.age)/.2,0,1);fm_pb();
            for(var k=0;k<array_length(Q)-1;k++){if(_f.age<k*.04)break;var ax=Q[k][0],ay=Q[k][1],bx=Q[k+1][0],by=Q[k+1][1];fm_bold(ax,ay,bx,by,R,0,u);
                for(var i=0;i<12;i++){var tt=fm_h(i+k*20,sd);array_push(P,lerp(ax,bx,tt)+(fm_h(i+k*20+7,sd)-.5)*4,lerp(ay,by,tt)+(fm_h(i+k*20+11,sd)-.5)*4);}}
            fm_swarm(P,_f.x,_f.y,_f.el,_t,u,sd);for(var k=1;k<array_length(Q);k++)if(_f.age>=(k-1)*.04)fm_dot(Q[k][0],Q[k][1],R,1,u);fm_pe();break;}
        case "regen":{
            for(var i=0;i<array_length(_f.drops);i++){var dp=_f.drops[i],p=(_f.age-(dp.at-.3))/.3;
                if(p>=0 && p<1){if(!up)continue;if(_w3)w3_up(dp.x,dp.y);var hy=dp.y-10-(1-p)*120,Q=[];for(var s=0;s<8;s++)array_push(Q,dp.x+(fm_h(s+i*9,sd)-.5)*4,hy-fm_h(s+i*9+4,sd)*22);
                    fm_pb();fm_bold(dp.x,hy-24,dp.x,hy,R,0,.85);fm_swarm(Q,dp.x,hy,_f.el,_t,1,sd+i,0);fm_dot(dp.x,hy,R,1);fm_pe();}
                else if(p>=1 && p<2.2 && g){if(_w3)w3_ground();var u=(p-1)/1.2,rr=_f.r*min(1,.4+u*1.6),Q=[];
                    for(var s=0;s<20;s++){var ang=fm_h(s+i*30,sd)*360,r2=rr*(.3+.7*fm_h(s+i*30+5,sd));array_push(Q,dp.x+lengthdir_x(r2,ang),dp.y-10+lengthdir_y(r2,ang));}
                    fm_pb();fm_ring(dp.x,dp.y-10,rr,R[0],1-u);fm_ring(dp.x,dp.y-10,rr+1,R[2],.7*(1-u));fm_swarm(Q,dp.x,dp.y-10,_f.el,_t,1-u,sd+i);fm_pe();}}
            if(_w3)w3_ground();break;}
        case "wirbel":{
            var cx=_f.x,cy=_f.y-10,r=_f.r,rot=_f.age*200;fm_glow(cx,cy,r*.2,R[1],.22*a);fm_pb();
            for(var arm=0;arm<3;arm++)for(var i=0;i<110;i++){var u=i/110,ang=arm*120+u*240+rot,rr=4+u*(r-4),tone=u<.45 ? 0 : (u<.8 ? 1 : 2);fm_q(cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang),R[tone],(1-u*.5)*a);}
            for(var i=0;i<130;i++){var ang=fm_h(i,sd)*360+rot*.5,rr=8+(r-8)*fm_h(i+130,sd);array_push(P,cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang));}
            fm_swarm(P,cx,cy,_f.el,_t,.75*a,sd);fm_dot(cx,cy,R,2,a);fm_pe();break;}
        case "welle":{
            var cr=16+(_f.r-16)*min(1,_f.age/.45),u=clamp((_f.dur-_f.age)/.15,0,1),a0=_f.dir-_f.span,a1=_f.dir+_f.span,cx=_f.x,cy=_f.y-10;fm_pb();
            fm_ring(cx,cy,cr+1,R[1],.9*u,a0,a1);fm_ring(cx,cy,cr,R[0],u,a0,a1);fm_ring(cx,cy,cr-1,R[0],u,a0,a1);fm_ring(cx,cy,cr-2,R[1],u,a0,a1);fm_ring(cx,cy,cr-4,R[2],.8*u,a0,a1);
            fm_ring(cx,cy,cr-8,R[2],.35*u,a0,a1,3,0);fm_ring(cx,cy,cr-13,R[3],.2*u,a0,a1,2,1);
            for(var i=0;i<80;i++){var ang=lerp(a0,a1,fm_h(i,sd)),rr=cr-2-abs(fm_h(i+80,sd)-.5)*10;array_push(P,cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang));}
            fm_swarm(P,cx+lengthdir_x(cr,_f.dir),cy+lengthdir_y(cr,_f.dir),_f.el,_t,u,sd);fm_pe();break;}
        case "pillar":{
            var k=fm_hero_k(),hx=_f.x,hy=_f.y-34*k,top=_f.y-26*k;
            if(g){if(_w3)w3_ground();fm_pb();fm_ring(_f.x,_f.y,9,R[3],.6*a);fm_ring(_f.x,_f.y,10,R[2],.6*a);fm_pe();}
            if(!up)break;
            if(_w3)w3_up(_f.x,_f.y);fm_glow(hx,hy,10,R[1],.55*a);fm_pb();
            for(var yy=_f.y;yy>=top;yy--){var w=yy>top+5 ? 3 : 2;for(var o=-w;o<=w;o++)fm_q(hx+o,yy,abs(o)==w ? R[2] : (abs(o)==w-1 ? R[1] : R[0]),a);}
            for(var i=0;i<50;i++){var ang=fm_h(i,sd)*360+_t*40,rr=6+fm_h(i+50,sd)*9;array_push(P,hx+lengthdir_x(rr,ang),hy+lengthdir_y(rr,ang)*.8);}
            fm_swarm(P,hx,hy,_f.el,_t,.9*a,sd);fm_dot(hx,hy,R,3,a);fm_pe();
            if(_w3)w3_ground();fm_pb();for(var i=0;i<array_length(_f.zaps);i++){var z=_f.zaps[i],m=4,lx=hx,ly=hy,tz=floor(_t*20);
                for(var s=1;s<=m;s++){var jx=lerp(hx,z.x,s/m)+(s<m ? (fm_h(s+i,sd+tz)-.5)*6 : 0),jy=lerp(hy,z.y,s/m)+(s<m ? (fm_h(s+i+4,sd+tz)-.5)*6 : 0);fm_bold(lx,ly,jx,jy,R,0,1-z.age/.16);lx=jx;ly=jy;}
                fm_dot(z.x,z.y,R,1,1-z.age/.16);}fm_pe();break;}
        case "burst":{var u=_f.age/_f.dur,cr=_f.r*(.3+.7*min(1,u/.5));for(var i=0;i<60;i++){var ang=fm_h(i,sd)*360,rr=cr*(.6+.4*fm_h(i+60,sd));array_push(P,_f.x+lengthdir_x(rr,ang),_f.y+lengthdir_y(rr,ang));}
            fm_pb();fm_ring(_f.x,_f.y,cr,R[0],1-u);fm_ring(_f.x,_f.y,cr+1,R[2],.7*(1-u));fm_swarm(P,_f.x,_f.y,_f.el,_t,1-u,sd);fm_pe();break;}
        case "schritt":fm_afterimages(_f,_t,_w3,_L);break;
    }
}
/// Schritt: afterimages of the figure along the roll (afterimages of the figure are no effect shape, rule 8.3), each
/// with a foot ring and a little swarm, flat in the light tone of the element.
function fm_afterimages(_f,_t,_w3,_L=2) {
    var R=fm_ramp(_f.el),u=_f.age/_f.dur,D=_f.spr;
    for(var k=0;k<3;k++){var p=.15+k*.35,x0=lerp(_f.x,_f.bx,p),y0=lerp(_f.y,_f.by,p),al=(.18+.16*k)*(1-u);
        if(_L!=1){if(_w3)w3_ground();fm_pb();fm_ring(x0,y0,6,R[1],al*1.5);fm_ring(x0,y0,7,R[2],al);fm_pe();}
        if(_L==0)continue;
        if(_w3)w3_up(x0,y0);
        if(is_struct(D) && sprite_exists(D.spr)){gpu_set_fog(true,R[2],0,0);draw_sprite_ext(D.spr,D.frame,x0,y0,D.xs,D.ys,0,c_white,al);gpu_set_fog(false,c_white,0,0);}
        var P=[];for(var i=0;i<10;i++)array_push(P,x0+(fm_h(i+k*10,_f.seed)-.5)*12,y0-fm_h(i+k*10+5,_f.seed)*30*fm_hero_k());
        fm_pb();fm_swarm(P,x0,y0-12,_f.el,_t,al*1.6,_f.seed+k);fm_pe();}
    if(_w3)w3_ground();
}
/// Passive forms round the hero. _back: the far half behind the figure (ObjectPlayer Draw), else the rest after the light.
function fm_pv_draw(_pl,_t,_w3,_back,_L=2) {
    var S=fm_state(),k=fm_hero_k(),hx=_pl.x,hy=_pl.y,g=_L!=1,up=_L!=0;
    // Aura: a ring on the ground on the real radius, dashed and turning, the swarm inside
    var la=fm_pv_level(501);if(la>0 && !_back && g){var va=fm_pv_values(501,la),el=fm_el(501),R=fm_ramp(el),P=[],ph=floor(_t*10);
        if(_w3)w3_ground();for(var i=0;i<70;i++){var ang=fm_h(i,77)*360+_t*20,rr=va.radius*(.35+.65*fm_h(i+70,77));array_push(P,hx+lengthdir_x(rr,ang),hy+lengthdir_y(rr,ang)-fm_h(i+140,77)*8);}
        var pulse=1-clamp(S.aura_t/.25,0,1);fm_pb();fm_ring(hx,hy,va.radius,R[0],.75+.25*pulse,0,360,5,ph);fm_ring(hx,hy,va.radius+1,R[2],.5,0,360,4,ph);fm_swarm(P,hx,hy,el,_t,.8,77);fm_pe();}
    // Schild: an upright shell round the body, front bright, far half faint behind the figure
    var sh=S.shield;if(sh.max>0 && sh.cur>0 && up){var el=fm_el(502),R=fm_ramp(el),rx=26*k,ry=42*k,cy=hy-34*k,q=.45+.55*clamp(sh.cur/sh.max,0,1)+sh.flash;
        if(_w3)w3_up(hx,hy);fm_pb();var n=ceil(2*pi*ry);
        for(var i=0;i<n;i++){var ang=i/n*360,front=lengthdir_y(1,ang)<.2;if(front==_back)continue;var px=hx+lengthdir_x(rx,ang),py=cy-lengthdir_y(ry,ang);
            fm_q(px,py,front ? R[0] : R[2],(front ? .9 : .45)*q);fm_q(px+sign(px-hx),py,front ? R[1] : R[3],(front ? .7 : .35)*q);}
        if(!_back){var P=[];for(var i=0;i<60;i++){var ang=fm_h(i,55)*360,rr=1+(fm_h(i+60,55)-.5)*.08;array_push(P,hx+lengthdir_x(rx*rr,ang),cy-lengthdir_y(ry*rr,ang));}fm_swarm(P,hx,cy,el,_t,.85*q,55,0);}
        fm_pe();if(_w3)w3_ground();}
    // Begleiter: a glowing light beside the hero with a short tail
    var W=S.wisp;if(W.on && fm_pv_level(503)>0 && !_back){var el=fm_el(503),R=fm_ramp(el),wy=W.y-36*k+sin(_t*2.4)*3,P=[];
        if(g){if(_w3)w3_ground();fm_pb();fm_ring(W.x,W.y,6,R[3],.5);fm_ring(W.x,W.y,7,R[2],.4);fm_pe();}
        if(up){if(_w3)w3_up(W.x,W.y);fm_glow(W.x,wy,15,R[1],.5);
        for(var i=0;i<36;i++){var ang=fm_h(i,33)*360+_t*60,rr=6+fm_h(i+36,33)*7;array_push(P,W.x+lengthdir_x(rr,ang),wy+lengthdir_y(rr,ang));}
        for(var i=0;i<16;i++){var u=power(fm_h(i+60,33),1.5);array_push(P,W.x-6-u*14,wy+4+u*8+(fm_h(i+80,33)-.5)*2);}
        fm_pb();fm_swarm(P,W.x,wy,el,_t,.85,33);fm_dot(W.x,wy,R,4);fm_q(W.x-2,wy-1,make_colour_rgb(30,30,40),1);fm_q(W.x+2,wy-1,make_colour_rgb(30,30,40),1);fm_pe();if(_w3)w3_ground();}}
    // Wall: spikes standing on a ring round the feet; the far ones behind the figure
    var lw=fm_pv_level(505);if(lw>0){var el=fm_el(505),R=fm_ramp(el),rr=40*k;
        if(!_back && g){if(_w3)w3_ground();fm_pb();fm_ring(hx,hy,rr,R[2],.35);fm_pe();}
        for(var s=0;s<14 && up;s++){var ang=s/14*360+12,sx=hx+lengthdir_x(rr,ang),sy=hy+lengthdir_y(rr,ang);if((sy<hy)!=_back)continue;
            var h=11+(s mod 3)*3,al=_back ? .6 : 1;if(_w3)w3_up(sx,sy);fm_pb();
            for(var yy=0;yy<h;yy++){var w=max(0,floor(2.6*(1-yy/h)));for(var o=-w;o<=w;o++)fm_q(sx+o,sy-yy,(o==0 && yy>h*.4) ? R[0] : ((abs(o)<w || w==0) ? R[1] : R[2]),al);}
            fm_q(sx-3,sy+1,R[3],.5*al);fm_q(sx+3,sy+1,R[3],.5*al);
            if(!_back){var P=[];for(var i=0;i<4;i++)array_push(P,sx+(fm_h(i+s*4,91)-.5)*4,sy-fm_h(i+s*4+2,91)*h);fm_swarm(P,sx,sy-h*.5,el,_t,.8,91+s);}
            fm_pe();}
        if(_w3)w3_ground();}
}
/// Far halves of the passive forms behind the figure (ObjectPlayer Draw, before the figure).
function fm_back_draw(_pl) {if(!variable_global_exists("fm"))return;var w3=w3_on();fm_pv_draw(_pl,current_time/1000,w3,true);if(w3)w3_ground();}
