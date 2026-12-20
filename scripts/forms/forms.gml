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
    global.fm={fx:[],shots:[],souls:[],lures:[],proc:false,arc_t:-1,light_t:-9,light_sum:0,seed:0,stepn:0,
        shield:{cur:0,max:0,calm:99,flash:0,fill:0,el:-1,twin:undefined,zaps:[]},hit_by:noone,hit_by_t:-9};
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
    fm_wesen_death(_e); // Nachtraben: a cursed enemy that dies becomes a raven (scripts/form_beschwoerung)
    fm_aura_death(_e); // Totenkranz: who dies in the circle leaves its soul (scripts/form_aura)
    fm_wall_death(_e); // Suehne: who dies under its mark gives the hero his life back (scripts/form_wall)
    fm_strahl_death(_e); // Schnitter: who dies under its curse gives up a soul (scripts/form_strahl)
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
/// Enemies in reach of (_x,_y), the strongest first: bosses, then elites, then by life. [[key, enemy], ...]
function fm_strong(_x,_y,_r) {
    var T=spell_targets(_x,_y-10,_r),L=[];
    for(var i=0;i<array_length(T);i++){var e=T[i];array_push(L,[(boss_is_actor(e) ? 2000000000 : (elite_is(e) ? 1000000000 : 0))+e.hp,e]);}
    array_sort(L,function(_p,_q){return _q[0]>_p[0] ? 1 : (_q[0]<_p[0] ? -1 : 0);});
    return L;
}
/// The enemy in reach of (_x,_y) with the most others within _near: the middle of the densest group. _k: take the
/// k-th best (a second creature picks another group). noone if nobody is in reach.
function fm_dense(_x,_y,_r,_near,_k) {
    var T=spell_targets(_x,_y-10,_r),n=array_length(T);if(n==0)return noone;
    var L=[],stp=max(1,ceil(n/14));
    for(var i=0;i<n;i+=stp){var e=T[i],c=boss_is_actor(e) ? 3 : 0;for(var j=0;j<n;j++)if(point_distance(e.x,e.y,T[j].x,T[j].y)<=_near)c++;array_push(L,[c,e]);}
    array_sort(L,function(_p,_q){return _q[0]-_p[0];});
    return L[min(_k,array_length(L)-1)][1];
}
/// Casts active form _spell at _target (cast_spell). Areas lie at the height of the bodies (y - 10) as the other spells.
function fm_cast(_spell,_target,_v,_echo=false) { // _echo: the cast again of the choice "Nachhall" (K72, scripts/form_choices)
    var sid=_spell.id,k=fm_key(sid),pl=ObjectPlayer,d=GetSpellData(sid),lv=_spell.level,el=fm_el(sid),dmg=_v.damage;
    if(!instance_exists(_target) && k!="nova")return false;
    var ox=pl.x,oy=pl.y,tx=instance_exists(_target) ? _target.x : ox,ty=instance_exists(_target) ? _target.y : oy,aim=point_direction(ox,oy,tx,ty);
    var share=spell_final_share(d,lv),cue="magic_projectile";
    switch(k) {
        case "geschoss":cue=fm_geschoss_cast(sid,el,ox,oy,aim,_target,_v,lv);break; // seven abilities of their own (scripts/form_geschoss)
        case "faecher":cue=fm_faecher_cast(sid,el,ox,oy,aim,_target,_v,lv);break; // eight abilities of their own (scripts/form_faecher)
        case "strahl":{var len=_v.range*(share>0 ? d.final.range : 1);cue=fm_strahl_cast(sid,el,ox,oy,aim,_v,lv,len,max(4,_v.radius));break;} // seven abilities of their own (scripts/form_strahl)
        case "kette":cue=fm_kette_cast(sid,el,ox,oy,_target,_v,lv,d.chain_base+floor((lv-1)/3)+round(d.final.chain*share)+equipment_form_extra(sid)+fmc_chain_extra(sid));break; // seven abilities of their own (scripts/form_kette)
        case "nova":cue=fm_nova_cast(sid,el,ox,oy,aim,_v,lv);break; // seven abilities of their own (scripts/form_nova)
        case "regen":cue=fm_regen_cast(sid,el,ox,oy,tx,ty,aim,_v,lv);break; // seven abilities of their own (scripts/form_regen)
        case "flaeche":cue=fm_flaeche_cast(sid,el,tx,ty,_v,lv);break; // seven abilities of their own (scripts/form_flaeche)
        case "wirbel":cue=fm_wirbel_cast(sid,el,ox,oy,tx,ty,_target,_v,lv);break; // six abilities of their own (scripts/form_wirbel)
        case "welle":cue=fm_welle_cast(sid,el,ox,oy,aim,_v,lv);break; // eight abilities of their own (scripts/form_welle)
        case "beschwoerung":cue=fm_wesen_cast(sid,el,ox,oy,aim,_v,lv);break; // eight creatures of their own (scripts/form_beschwoerung)
        default:return false;
    }
    fg_sfx(fg_form_cue(k,el,sid,cue));
    if(_echo)return true; // an echo is no cast of its own and leaves the cooldown alone
    run_stats_cast(sid);_spell.cooldown=_v.cooldown;_spell.cooldown_timer=_v.cooldown;
    if(fmc_on(sid,"f_echo"))fmc_echo_add(_spell,_target,_v);
    return true;
}

// ---------------- passive forms ----------------
/// What the hero carries from passive form _form: [mode, id, rank] with mode -1 for the form itself or the element of
/// its ability of its own (K62); undefined when he has none or carries a Fassung of before (scripts/passives_v3,
/// scripts/abilities_v3).
function fm_pv_on(_form) {
    if(!variable_global_exists("passive_spells"))return undefined;
    var L=global.passive_spells;
    for(var i=0;i<array_length(L);i++){var e=L[i];
        if(e.id==_form)return [-1,_form,e.level];
        if(fm_own(e.id) && fm_form_of(e.id)==_form)return [GetSpellData(e.id).form_el,e.id,e.level];}
    return undefined;
}
/// Damage factor of the passive the hero carries in form _sid, or of ability _sid itself: `pv_k` in the catalog (bot bench of
/// 16.12.2026, the passives of one form about equally strong).
function fm_pv_k(_sid) {
    var s=_sid;if(!fm_own(_sid)){var A=fm_pv_on(_sid);if(is_array(A))s=A[1];}
    var d=GetSpellData(s);return is_struct(d) && variable_struct_exists(d,"pv_k") ? d.pv_k : 1;
}
/// Values of a passive form after the choice ranks of its form (K72, scripts/form_choices).
function fm_pv_values(_sid,_lv) {return fmc_pv(_sid,fm_pv_values_base(_sid,_lv));}
function fm_pv_values_base(_sid,_lv) {
    var k=fm_pv_k(_sid);
    if(fm_own(_sid))_sid=fm_form_of(_sid); // an ability of its own carries the values of its form (K62)
    var lv=clamp(_lv,1,9),pw=instance_exists(ObjectPlayer) ? ObjectPlayer.player_power : 0;
    switch(_sid) {
        case 501:return {radius:70+5*lv,every:1,damage:round((3+2*lv+pw*.4)*k)};
        case 502:return {capacity:8+5*lv,recharge:7,radius:100,damage:round((12+8*lv+pw*1.2)*k)};
        case 503:return {every:1.6-.08*lv,damage:round((6+3*lv+pw*.8)*k),range:300};
        case 504:return {damage:round((10+6*lv+pw*1.2)*k),width:24};
        case 505:return {damage:round((5+3*lv+pw*.6)*k),push:120,every:1};
    }
    return {};
}
/// Lines of the passive forms that are built as abilities of their own (scripts/form_<key>, K62); "" for the others.
function fm_pv_key_text(_sid,_lv) {
    switch(fm_key(_sid)) {
        case "aura":return fm_aura_text(_sid,_lv);
        case "schild":return fm_schild_text(_sid,_lv);
        case "begleiter":return fm_begleiter_text(_sid,_lv);
        case "schritt":return fm_schritt_text(_sid,_lv);
        case "wall":return fm_wall_text(_sid,_lv);
    }
    return "";
}
function fm_pv_values_text(_sid,_lv) {
    var own=fm_pv_key_text(_sid,_lv);if(own!="")return own;
    return "";
}
function fm_pv_level(_sid) {return spell_level(_sid);}
/// Lines of a form for cards and tooltips (spell_values_text): counts of the active forms and the element it carries.
/// Numbers of the forms that are built as abilities of their own (scripts/form_<key>, K62); "" for the others.
function fm_key_text(_k,_sid,_v) {
    switch(_k) {
        case "flaeche":return fm_flaeche_text(_sid,_v);
        case "nova":return fm_nova_text(_sid,_v);
        case "geschoss":return fm_geschoss_text(_sid,_v);
        case "faecher":return fm_faecher_text(_sid,_v);
        case "strahl":return fm_strahl_text(_sid,_v);
        case "kette":return fm_kette_text(_sid,_v);
        case "regen":return fm_regen_text(_sid,_v);
        case "wirbel":return fm_wirbel_text(_sid,_v);
        case "welle":return fm_welle_text(_sid,_v);
        case "beschwoerung":return fm_wesen_text(_sid,_v);
    }
    return "";
}
function fm_values_text(_sid,_v) {
    if(fm_own(_sid))return fm_key_text(fm_key(_sid),_sid,_v); // own abilities name their own numbers
    if(!fm_is(_sid))return "";
    var d=GetSpellData(_sid),k=fm_key(_sid),out="",lv=_v.level,el=fm_el(_sid);
    if(el<0){var own=fm_key_text(k,_sid,_v);if(own!="")return own;} // the form without an element is an ability of its own too
    if(k=="kette")out+="\nSpruenge: "+string(d.chain_base+floor((lv-1)/3)+round(d.final.chain*spell_final_share(d,lv)))+" | Sprungweite: "+string(round(_v.chain_range));
    else if(k=="flaeche" || k=="wirbel" || k=="beschwoerung")out+="\nWirkdauer: "+string_format(_v.duration,0,1)+" Sekunden";
    if(el>=0)out+="\nElement "+element_name(el)+": "+fm_el_text(el);
    else out+="\nOhne Element: farblos wie Stahl. Eine volle Elementkugel gibt ihr eines.";
    return out;
}
/// Who strikes the hero in this very moment (contact, heavy strike, shot): the shield answers its attacker
/// (scripts/form_schild). fm_hitter: that enemy, or noone when the blow has no sender.
function fm_hit_by(_e) {var S=fm_state();S.hit_by=_e;S.hit_by_t=global.round_seconds;}
function fm_hitter() {var S=fm_state(),e=S.hit_by;return (S.hit_by_t==global.round_seconds && instance_exists(e) && variable_instance_exists(e,"hp") && variable_instance_exists(e,"contact_radius")) ? e : noone;} // only an enemy: the owner of a bullet may be a spawner
/// Shield of the form (pv3_absorb, after the shields of the Fassungen). Returns what is left.
function fm_absorb(_pl,_dmg) {fm_begleiter_hurt(_pl);return fm_wall_hurt(_pl,fm_schild_absorb(_pl,_dmg));} // the Eisenhuelle and four abilities of their own (scripts/form_schild)
/// The hero rolls (spell_event_roll): the Riposte and six abilities of their own (scripts/form_schritt).
function fm_on_roll(_pl) {fm_schritt_roll(_pl);}
/// An enemy touches the hero (spell_event_touch): the Vergeltung and six abilities of their own (scripts/form_wall).
function fm_touch(_pl,_e) {fm_wall_touch(_pl,_e);}
function fm_pv_step(_pl,_dt) {
    var S=fm_state(),now=global.round_seconds;
    fm_aura_step(_pl,_dt); // Aura: the Stahlkreis and six abilities of their own (scripts/form_aura)
    fm_schild_step(_pl,_dt); // Schild (scripts/form_schild)
    fm_begleiter_step(_pl,_dt); // Begleiter: the Eisenhund and four companions of their own (scripts/form_begleiter)
    fm_schritt_step(_pl,_dt); // Schritt (scripts/form_schritt)
    fm_wall_step(_pl,_dt); // Wall (scripts/form_wall)
}

// ---------------- step ----------------
function fm_step(_dt) {
    var S=fm_state();if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer;S.stepn++; // counts the steps, so effects can tell "the step before" (Treibsand)
    array_resize(S.lures,0); // the Eisenwaechter that stand set their lure anew in every step (fm_lure_goal)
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
        case "geschoss":fm_geschoss_step(_f,_dt);break;
        case "faecher":fm_faecher_step(_f,_dt);break;
        case "strahl":fm_strahl_step(_f,_dt);break;
        case "kette":fm_kette_step(_f,_dt);break;
        case "regen":fm_regen_step(_f,_dt);break;
        case "wirbel":fm_wirbel_step(_f,_dt);break;
        case "welle":fm_welle_step(_f,_dt);break;
        case "flaeche":fm_flaeche_step(_f,_dt);break;
        case "wesen":fm_wesen_step(_f,_dt);break;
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
    var ms=variable_instance_exists(_e,"monster_scale") ? _e.monster_scale : 1,art=monster_art_div(_e);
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
function fm_disc(_cx,_cy,_r,_c,_a) {
    // Keep tiny hard details (pupils, embers). Larger footprints share the ground batch.
    if(_r>=8 || _c==c_black){fm_wash(_cx,_cy,_r,_c,_a);return;}
    for(var yy=-floor(_r);yy<=floor(_r);yy++){var w=floor(sqrt(max(0,_r*_r-yy*yy)));fm_run(_cx-w,_cx+w,_cy+yy,_c,_a);}
}
function fm_line(_x0,_y0,_x1,_y1,_c,_a) {var n=max(1,ceil(max(abs(_x1-_x0),abs(_y1-_y0))));for(var i=0;i<=n;i++)fm_q(lerp(_x0,_x1,i/n),lerp(_y0,_y1,i/n),_c,_a);}
/// A core line: shadow below, body at the rim, light and core in the middle (_w pixels to each side). The width runs
/// along a pixel axis (vertical for flat lines, horizontal for steep ones): a normal at a slant left holes in the core.
function fm_bold(_x0,_y0,_x1,_y1,_R,_w,_a) {
    var n=max(1,ceil(max(abs(_x1-_x0),abs(_y1-_y0)))),flat=abs(_x1-_x0)>=abs(_y1-_y0),nx=flat ? 0 : 1,ny=flat ? 1 : 0;
    for(var i=0;i<=n;i++){var px=lerp(_x0,_x1,i/n),py=lerp(_y0,_y1,i/n);fm_q(px,py+_w+1,_R[3],.6*_a);
        for(var o=-_w-1;o<=_w+1;o++){var tone=abs(o)<=max(0,_w-1) ? 0 : (abs(o)<=_w ? 1 : 2);fm_q(px+nx*o,py+ny*o,_R[tone],_a);}}
}
// Feathered footprints share the primitive batch with the existing open attack arcs.
function fm_wash(_cx,_cy,_r,_c,_a,_aspect=1) {
    if(_a<.01 || _r<.5)return;
    static fan=undefined;
    if(is_undefined(fan)){
        fan=[];
        for(var j=1;j<=24;j++)array_push(fan,[dcos(j*15),-dsin(j*15)]);
    }
    _a=min(.35,_a);
    var stride=_r<16 ? 2 : 1,px=_cx+_r,py=_cy;
    if(global.fm_nv+72/stride>480){fm_pe();fm_pb();}
    for(var i=stride-1;i<24;i+=stride){
        var tx=_cx+_r*fan[i][0],ty=_cy+_r*fan[i][1]*_aspect;
        draw_vertex_colour(_cx,_cy,_c,_a);
        draw_vertex_colour(px,py,_c,0);draw_vertex_colour(tx,ty,_c,0);
        px=tx;py=ty;
    }
    global.fm_nv+=72/stride;
}
function fm_ring(_cx,_cy,_r,_c,_a,_a0=0,_a1=360,_dash=0,_ph=0) {
    if(abs(_a1-_a0)>=359){fm_wash(_cx,_cy,_r,_c,min(.16,_a*.16));return;}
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
/// K78, the shared pixel technique of an outbreak (inside fm_pb/fm_pe): _n fine pixels leave (_cx,_cy), move by their
/// element and reach _r; _u 0..1 through its life. Fire rises and cools, ice flies out straight on a coarse grid and
/// stands, lightning jumps and flickers, wind turns in a spiral, earth is thrown up and falls, light flies as short rays
/// that blink, darkness wisps apart as dark matter. Ignition of the reactions: rx_ignite_px (scripts/reactions).
function fm_burst_px(_cx,_cy,_el,_r,_u,_n,_sd,_a) {
    static V=undefined;if(is_undefined(V))V=style_material("void");
    var R=_el==6 ? V : fm_ramp(_el),e=1-sqr(1-_u),fa=(1-_u)*_a,tj=floor(_u*9),px=0,py=0,al=0;
    for(var i=0;i<_n;i++){var h=fm_h(i,_sd),k=.45+.55*fm_h(i+_n,_sd),ang=fm_h(i+2*_n,_sd)*360,c=dcos(ang),s=-dsin(ang);
        switch(_el) {
            case 0:px=_cx+c*_r*e*k*.8;py=_cy+s*_r*e*k*.45-_u*_r*(.4+.8*h);fm_q(px,py,R[_u<.25 ? 0 : (_u<.6 ? 1 : 2)],fa);if(h<.4)fm_q(px,py+1,R[1],.5*fa);break;
            case 1:{var q=round(ang/45)*45,d=_r*e*k;px=round((_cx+dcos(q)*d)/2)*2;py=round((_cy-dsin(q)*d*.8)/2)*2;al=(1-_u*_u)*_a;fm_q(px,py,R[h<.5 ? 0 : 1],al);fm_q(px-sign(dcos(q)),py+sign(dsin(q)),R[1],.6*al);break;}
            case 2:{var d=_r*k*min(1,(tj+1)/5);px=_cx+c*d+((tj*7+floor(h*13)) mod 3-1)*2;py=_cy+s*d*.8+((tj*5+floor(h*29)) mod 3-1)*2;fm_q(px,py,R[frac(h*3.1+tj*.37)<.4 ? 0 : 1],(frac(h*5.7+tj*.61)<.25 ? .4 : 1)*fa);break;}
            case 3:{var a2=ang+_u*150,d=_r*e*k;px=_cx+dcos(a2)*d;py=_cy-dsin(a2)*d*.6;fm_q(px,py,R[h<.6 ? 1 : 2],.9*fa);fm_q(px-dsin(a2),py-dcos(a2)*.6,R[2],.5*fa);break;}
            case 4:px=round((_cx+c*_r*k*_u*.8)/2)*2;py=round((_cy-_r*k*(1.7*_u-2*_u*_u))/2)*2;al=(1-_u*_u*_u)*_a;fm_q(px,py,R[2],al);fm_q(px,py+1,R[3],al);if(h<.5)fm_q(px,py-1,R[1],.6*al);break;
            case 5:{var d=_r*e*k,d1=d+2+h*2;fm_line(_cx+c*d,_cy+s*d*.8,_cx+c*d1,_cy+s*d1*.8,R[h<.35 ? 0 : 1],((floor(_u*12+h*11) mod 3)==2 ? .45 : 1)*fa);break;}
            default:px=_cx+c*_r*k*(.35+.65*e);py=_cy+s*_r*k*(.35+.65*e)*.7-_u*5;fm_q(px,py,R[h<.6 ? 2 : 3],.85*fa);if(h<.5)fm_q(px,py-1,R[3],.5*fa);break;
        }}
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
    if(_f.kind=="geschoss"){fm_geschoss_draw(_f,_t,_w3,_L);return;}
    if(_f.kind=="faecher"){fm_faecher_draw(_f,_t,_w3,_L);return;}
    if(_f.kind=="strahl"){fm_strahl_draw(_f,_t,_w3,_L);return;}
    if(_f.kind=="kette"){fm_kette_draw(_f,_t,_w3,_L);return;}
    if(_f.kind=="regen"){fm_regen_draw(_f,_t,_w3,_L);return;}
    if(_f.kind=="wirbel"){fm_wirbel_draw(_f,_t,_w3,_L);return;}
    if(_f.kind=="welle"){fm_welle_draw(_f,_t,_w3,_L);return;}
    if(_f.kind=="wesen"){fm_wesen_draw(_f,_t,_w3,_L);return;}
    var R=fm_ramp(_f.el),P=[],sd=_f.seed,a=fm_fade(_f),g=_L!=1,up=_L!=0;
    var gk=_f.kind=="arc" || _f.kind=="burst";
    if(gk ? !g : (_f.kind=="spark" && !up))return; // whole ground kinds / the upright sparks; regen and schritt split below
    switch(_f.kind) {
        case "spark":{var u=_f.age/_f.dur;for(var i=0;i<10;i++){var ang=fm_h(i,sd)*360,r=2+u*(5+fm_h(i+3,sd)*6);array_push(P,_f.x+lengthdir_x(r,ang),_f.y+lengthdir_y(r,ang));}
            fm_pb();fm_swarm(P,_f.x,_f.y,_f.el,_t,1-u,sd,0);if(u<.4)fm_dot(_f.x,_f.y,R,1,1-u*2);fm_pe();break;}
        case "arc":{var u=_f.age/_f.dur;fm_pb();var m=5,lx=_f.x,ly=_f.y-12,tz=floor(_t*20);
            for(var s=1;s<=m;s++){var jx=lerp(_f.x,_f.bx,s/m)+(s<m ? (fm_h(s,sd+tz)-.5)*8 : 0),jy=lerp(_f.y-12,_f.by-12,s/m)+(s<m ? (fm_h(s+5,sd+tz)-.5)*8 : 0);fm_bold(lx,ly,jx,jy,R,0,1-u);lx=jx;ly=jy;}fm_pe();break;}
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
    fm_aura_draw(_pl,_t,_w3,_back,_L); // Aura (scripts/form_aura)
    fm_schild_draw(_pl,_t,_w3,_back,_L); // Schild (scripts/form_schild)
    fm_begleiter_draw(_pl,_t,_w3,_back,_L); // Begleiter (scripts/form_begleiter)
    fm_schritt_draw(_pl,_t,_w3,_back,_L); // Schritt (scripts/form_schritt)
    fm_wall_draw(_pl,_t,_w3,_back,_L); // Wall (scripts/form_wall)
}
/// Far halves of the passive forms behind the figure (ObjectPlayer Draw, before the figure).
function fm_back_draw(_pl) {if(!variable_global_exists("fm"))return;var w3=w3_on();fm_pv_draw(_pl,current_time/1000,w3,true);if(w3)w3_ground();}
