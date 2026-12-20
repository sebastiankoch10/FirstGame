/// Element reactions, fusion and duo cards (user answers 02.12.2026 evening, docs/Design/Progression & Builds.md
/// "Elemente der Zauber, Reaktionen, Fusion, Duo-Karten"). Every spell leaves the state of its element on what it hits
/// (since K57 the element a container gave it, scripts/forms); a spell hit of another element (since 15.12.2026, rx_mark)
/// or a finisher with the element of its large node sets the reaction of the pair off and uses the state up. A fusion (two actives on rank 9; K54-K57 a second orb, back since K58)
/// shares one place and sets its own pair off;
/// a gift ("Gabe", until 03.12.2026 "duo card"; internal type "duo") makes one reaction stronger, at most one per run. Elements: 0 fire, 1 ice, 2 lightning, 3 wind, 4 earth, 5 light, 6 dark
/// (element_definitions). Pictures are first versions of the agent; numbers first values.
/// Forms of Codex (delivery 05.12.2026, FirstGame_ArtPack/vfx/stil_2026-12/reaktionen): the ignition (four columns, column
/// 3 is the ignition) and the reaction forms, sprites spr_tech_rx_* (tests/tools/vfx/import_techniques.py). Lasting forms
/// play their phase in and out (four columns each) in RX_HOLD_IO seconds, the loop at 10 images a second.
#macro RX_IGNITE_DUR 0.36
#macro RX_HOLD_IO 0.32
#macro RX_SPELL_GAP 1.5 // shortest time between two reactions set off by spells on one enemy (15.12.2026, a first value, not measured in play)
#macro RX_SPELL_QUEUE 40 // spells set reactions off only while fewer wait (rx_ignite drops the oldest at 48)
global.rx={labels:[],duo:{},fused:[],seen:{},pending:[],bodies:[],jumps:[],sparks:[],bolts:[]};
function rx_reset() {
    if(variable_global_exists("rx") && variable_struct_exists(global.rx,"bodies"))for(var i=0;i<array_length(global.rx.bodies);i++){var b=global.rx.bodies[i];if(b.back && instance_exists(b.inst))b.inst.rx_fx_n=0;}
    global.rx={labels:[],duo:{},fused:[],seen:{},pending:[],bodies:[],jumps:[],sparks:[],bolts:[],lures:[],wings_until:0,goal_until:0}; // lures, wings, goal: K72; bolts: K78
    global.fmc_echo=[];global.fmc_fx=[];global.fmc_cache_t=-1; // queued echoes of the forms and fusions (K72)
}
/// Name of an element in the sheets of Codex (rows of the ignition).
function rx_el_key(_el) {static N=["feuer","eis","blitz","wind","erde","licht","dunkel"];return N[clamp(_el,0,6)];}
/// Element of an ability (-1 none): since K54 (10.12.2026) the first element the orbs gave its entry; a classic Fassung
/// outside the build answers with its own (catalog field form_el; before, a fixed table here).
function rx_spell_element(_sid) {return fm_el(_sid);}
/// Name and short line of the reaction of two elements (unordered); undefined for pairs without one yet. The line reads
/// like a collectible card (user 08.12.2026, Progression & Builds "Lesbar wie eine Sammelkarte"): a few words, the
/// picture of the reaction explains the rest.
function rx_pair(_a,_b) {
    static T=undefined;
    if(is_undefined(T)){T={};
        T[$ "0_1"]={name:"Dampf",text:"Wolke, bremst und schadet."};
        T[$ "0_2"]={name:"Ueberladung",text:"Explodiert, trifft Nachbarn."};
        T[$ "1_2"]={name:"Splitter",text:"Zerspringt, Splitter fliegen."};
        T[$ "0_3"]={name:"Feuersturm",text:"Feuertornado zieht durch."};
        T[$ "1_3"]={name:"Blizzard",text:"Schneesturm wandert, bremst."};
        T[$ "2_3"]={name:"Gewitterwolke",text:"Wolke folgt dir, wirft Blitze."};
        T[$ "0_4"]={name:"Magma",text:"Boden wird zu Lava."};
        T[$ "1_4"]={name:"Gletscher",text:"Eisstacheln halten fest."};
        T[$ "2_4"]={name:"Erdung",text:"Ring betaeubt kurz."};
        T[$ "0_5"]={name:"Sonnenfeuer",text:"Brand heilt dich."};
        T[$ "1_5"]={name:"Prisma",text:"Strahl bricht sich dreifach."};
        T[$ "2_5"]={name:"Richtspruch",text:"Blitz auf alle Markierten."};
        T[$ "0_6"]={name:"Seelenbrand",text:"Schwarze Flammen springen beim Tod ueber."};
        T[$ "1_6"]={name:"Seelenfrost",text:"Gefrorene kaempfen fuer dich."};
        T[$ "2_6"]={name:"Leerenblitz",text:"Zieht Gegner zusammen."};
        // K72 (user 17.12.2026: "Jedes Element reagiert mit jedem anderen"): the six pairs of wind, earth, light and
        // darkness as designed on 11.12.2026 (docs/Design/Formen & Elemente.md section 5)
        T[$ "3_4"]={name:"Sandhose",text:"Schleudert Gegner in ihre Nachbarn."};
        T[$ "3_5"]={name:"Lichtschwingen",text:"Du wirst schneller, Treffer markieren."};
        T[$ "3_6"]={name:"Spuk",text:"Gegner in der Naehe fliehen."};
        T[$ "4_5"]={name:"Bergkristall",text:"Lockt Gegner, zerspringt in Licht."};
        T[$ "4_6"]={name:"Erdgrab",text:"Verschlingt schwer verletzte Gegner."};
        T[$ "5_6"]={name:"Finsternis",text:"Gegner nehmen mehr, du weniger Schaden."};
    }
    var k=string(min(_a,_b))+"_"+string(max(_a,_b));return variable_struct_exists(T,k) ? T[$ k] : undefined;
}
/// What the hero can set off now (element window of the spells tab, user 04.12.2026): spell[e] true when an ability he
/// carries leaves element e, weapon[e] true when one of his auto hits carries e (large talent nodes, as weapon_element),
/// pairs the reactions he can set off: two of his spell elements (since 15.12.2026), an auto hit on a spell state, the
/// pairs of his fusions ([a, b] with a < b).
function rx_owned() {
    var spell=array_create(7,false),weapon=array_create(7,false),pairs=[],fus=[],lists=[global.active_spells,global.passive_spells];
    for(var g=0;g<2;g++)for(var i=0;i<array_length(lists[g]);i++){var e=lists[g][i];if(!is_struct(e))continue;
        var el=rx_spell_element(e.id);if(el>=0)spell[el]=true;
        var fp=g==0 ? spell_fused_partner(e.id) : -1; // a fusion (K58) sets its pair off by itself
        if(fp>0){var ef=rx_spell_element(fp);if(ef>=0){spell[ef]=true;if(el>=0 && ef!=el)array_push(fus,[min(el,ef),max(el,ef)]);}}}
    for(var k=1;k<=9;k++){var node=talent_big_for_hit(k);if(node!="" && talent_big_reached(node)){var we=talent_big_active(node);if(we>=0 && we<7)weapon[we]=true;}}
    for(var a=0;a<7;a++)for(var b=a+1;b<7;b++) {
        if(!is_struct(rx_pair(a,b)))continue;
        var on=(spell[a] && spell[b]) || (weapon[a] && spell[b]) || (weapon[b] && spell[a]);
        for(var f=0;f<array_length(fus);f++)if(fus[f][0]==a && fus[f][1]==b)on=true;
        if(on)array_push(pairs,[a,b]);
    }
    return {spell:spell,weapon:weapon,pairs:pairs};
}
function rx_key(_a,_b) {return string(min(_a,_b))+"_"+string(max(_a,_b));}
/// A spell hit leaves the state of its element (apply_attack_damage, spells only). Since 15.12.2026 (user: "die
/// Elementreaktionen soll es immer geben ... nicht an Knoten geknuepft ... nur 'ne Grundmechanik") a spell hit on the
/// state of another element sets the reaction of the pair off, like the finisher of the weapon (rx_weapon_hit) and with
/// the damage of the hit; the reaction uses the state up (rx_spend). One enemy reacts to spells at most every
/// RX_SPELL_GAP s (the gap of a fused pair, rx_fused_pair) and while the queue of waiting reactions has room; otherwise
/// the hit only leaves its state. Pairs without a reaction (wind, earth, light, dark among each other) leave theirs.
function rx_mark(_t,_sid,_dmg=0) {
    if(_sid<=0 || !instance_exists(_t))return;
    var el=rx_spell_element(_sid);if(el<0)return;
    var now=global.round_seconds,se=variable_instance_exists(_t,"rx_el") ? _t.rx_el : -1;
    if(se>=0 && se!=el && _t.rx_until>=now && is_struct(rx_pair(el,se)) && array_length(global.rx.pending)<RX_SPELL_QUEUE
        && !(variable_instance_exists(_t,"rx_spell_t") && _t.rx_spell_t>now)){
        _t.rx_spell_t=now+RX_SPELL_GAP;rx_spend(_t);rx_ignite(el,se,_t,_dmg);return;
    }
    _t.rx_el=el;_t.rx_until=now+4;
}
/// Element the auto hit number _k carries: the active version of the large node that owns it (-1 plain).
function rx_hit_element(_k) {var node=_k>0 ? talent_big_for_hit(_k) : "";return (node=="" || !talent_big_reached(node)) ? -1 : talent_big_active(node);}
/// Marks a shot or a delayed hit area of the weapon with the number and element of the auto hit that made it, so it
/// still knows them when it lands after the sequence went on (projectiles, star, nova and arrow rain land late).
function rx_hit_stamp(_s) {
    if(!instance_exists(ObjectPlayer))return;
    var k=variable_instance_exists(ObjectPlayer,"weapon_seq") ? ObjectPlayer.weapon_seq : 0;
    if(is_struct(_s)){_s.ah_k=k;_s.ah_el=rx_hit_element(k);}else if(instance_exists(_s)){_s.ah_k=k;_s.ah_el=rx_hit_element(k);}
}
/// Number and element of the auto hit landing now: the stamp of the shot, of the hit area being dealt (global.rx_hit,
/// class_effects_step) or else the hit the sequence stands on (melee hits land while it still points at them).
function rx_hit_info(_src) {
    if(!is_struct(_src) && _src!=noone && instance_exists(_src) && variable_instance_exists(_src,"ah_k"))return [_src.ah_k,_src.ah_el];
    if(variable_global_exists("rx_hit") && is_struct(global.rx_hit) && variable_struct_exists(global.rx_hit,"ah_k"))return [global.rx_hit.ah_k,global.rx_hit.ah_el];
    var pl=ObjectPlayer;return [variable_instance_exists(pl,"weapon_seq") ? pl.weapon_seq : 0,variable_instance_exists(pl,"weapon_element") ? pl.weapon_element : -1];
}
/// The finishing hit of a large node (user 05.12.2026: "der Dreier oder der Sechser, der Endabschluss"): 3, 6 and 9.
function rx_is_finisher(_k) {return _k>0 && _k mod 3==0;}
/// An auto hit lands (apply_attack_damage, _sid 0). Since 05.12.2026 (user) only the finishing hit of a large node
/// (3, 6, 9) sets a state off: with its element on a state of another element the reaction of the pair goes off and
/// the state is used up. Other hits and hits without an element leave the state on (it runs out after 4 s).
function rx_weapon_hit(_t,_dmg,_src=noone) {
    if(!instance_exists(ObjectPlayer) || !instance_exists(_t))return;
    if(rx_wings_on() && (!variable_instance_exists(_t,"rx_el") || _t.rx_el<0 || _t.rx_until<global.round_seconds)){_t.rx_el=5;_t.rx_until=global.round_seconds+4;return;} // Lichtschwingen: the weapon marks (K72)
    if(!variable_instance_exists(_t,"rx_el") || _t.rx_el<0 || _t.rx_until<global.round_seconds)return;
    var h=rx_hit_info(_src),we=h[1];if(!rx_is_finisher(h[0]) || we<0 || _t.rx_el==we)return;
    var se=_t.rx_el;rx_spend(_t);
    rx_ignite(we,se,_t,_dmg);
}
/// The reaction eats the state (user 08.12.2026: "der Mob hat den Zustand nicht mehr", "die Faerbung soll raus"): the
/// state of the spell and everything elemental that came with it (burn, slow, shock, freeze, also what the finishing hit
/// itself just left: weapon_element_hit runs before rx_weapon_hit) end with the reaction, and with them every colour of
/// the body. A frozen body thaws; the reaction itself may slow or burn again afterwards (Dampf, Feuersturm).
function rx_spend(_t) {
    var now=global.round_seconds;
    if((variable_instance_exists(_t,"elem_frozen_until") && _t.elem_frozen_until>now) || _t.rx_el==1)_t.hit_stun=min(_t.hit_stun,.1);
    _t.rx_until=0;_t.burn_time=0;_t.slow_time=0;_t.slow_factor=1;_t.shock_time=0;
    if(variable_instance_exists(_t,"elem_frozen_until"))_t.elem_frozen_until=0;
    if(variable_instance_exists(_t,"elem_frost"))_t.elem_frost=0;
}
/// A finisher (or the hit of a fusion) sets a state off (Codex 05.12.2026: "kleiner Zuendmoment am Gegner, danach die
/// eigentliche Reaktion"). The ignition starts on the body at once; at its third column (RX_IGNITE_DUR/2) the form of
/// the reaction starts (rx_react), and the reaction itself (rx_fire: damage, fields, light, sound) follows on the damage
/// frame of that form. The numbers of the reactions stay as they were.
function rx_ignite(_a,_b,_t,_base,_fusion=false) {
    if(!instance_exists(_t))return;
    rx_trigger_fx(_t,_a,_b);
    var P=global.rx.pending;if(array_length(P)>=48)array_delete(P,0,1);
    array_push(P,{kind:0,a:_a,b:_b,art:rx_k72_art(rx_key(_a,_b)),fusion:_fusion,t:_t,x:_t.x,y:_t.y,base:_base,age:0,due:RX_IGNITE_DUR*.5});
}
/// The moment the finishing hit uses a state up (user 05.12.2026: "eine kleine Animation"): the body flashes white
/// into the colour of its state and swells for 0.22 s (enemy_draw), the ignition of Codex in the colour of the state
/// breaks out of it (rx_zuend_<state>; its far layer behind the body), one sound at most every 0.08 s. Its light comes
/// on the ignition frame (rx_react). Until 05.12.2026 a small spell_fx_burst stood in for the ignition.
/// Bosses and minibosses take the large ignition of Codex (addendum of 05.12.2026, drawn for a body of 120 x 140; the
/// small one is drawn for 40 x 70 and was lost on them).
function rx_trigger_fx(_t,_we,_se) {
    _t.rx_pop=global.round_seconds+.22;_t.rx_pop_el=_se; // end time of the flash (stops with the game when paused)
    var v=_se==6 ? "void" : element_vfx(_se),b=rx_body_add(_t,(boss_is_actor(_t) ? "rx_zuend_gross_" : "rx_zuend_")+rx_el_key(_se),[v,v,v],RX_IGNITE_DUR,false); // shadows wisp apart: dark matter, not violet light
    b.px=1;b.el=_se;b.big=boss_is_actor(_t); // K78: drawn as a burst of fine pixels (rx_ignite_px), the sheet of Codex is no longer shown
    if(!variable_global_exists("rx_sfx_t") || abs(global.round_seconds-global.rx_sfx_t)>.08){global.rx_sfx_t=global.round_seconds;fg_sfx("magic_hit");}
}
/// Ignition frame of a waiting reaction: a small light of the state, then the one-shot form of the reaction starts at
/// its first column. Returns the seconds to its damage frame (column 3, tech_fx_lead), 0 for reactions without such a
/// form (fields bring their own phase in; Feuersturm, Gletscher, Erdung and Seelenfrost keep their pictures).
function rx_react(_p) {
    var t=_p.t,big=false;if(instance_exists(t)){_p.x=t.x;_p.y=t.y;big=boss_is_actor(t);}
    spell_impact_light(_p.x,_p.y-(big ? 60 : 24),big ? 60 : 24,element_vfx(_p.b),0);
    switch(rx_key(_p.a,_p.b)) {
        case "0_2":return rx_once("rx_ueberladung",_p.x,_p.y,[1,1,3],.6);
        case "1_2":if(instance_exists(t)){rx_body_add(t,"rx_zerspringen",[2,2,3],.64,false);return tech_fx_lead(.64);}return rx_once("rx_zerspringen",_p.x,_p.y,[2,2,3],.64);
        case "1_5":return rx_once("rx_prisma",_p.x,_p.y,[2,2,7],.5);
        case "2_5":{_p.targets=rx_verdict_targets(t);for(var i=0;i<array_length(_p.targets);i++){var e=_p.targets[i];rx_once("rx_richtspruch",e.x,e.y,[3,7,7],.56);}return tech_fx_lead(.56);}
        case "2_6":return rx_once("rx_leerenriss",_p.x,_p.y+48,["void","void","voidspark"],.8); // ground ellipse: its anchor is the front edge (r 160 * .3)
    }
    return 0;
}
/// A one-shot reaction form from its first column, own side, one pixel size; returns the seconds to its damage frame.
/// _els: element per layer [f, k, n] (vfx index of style_colors).
function rx_once(_key,_x,_y,_els,_dur) {tech_fx_add(_key,_x,_y,_els,0,_dur,0,1,1,0,0);return tech_fx_lead(_dur);}
/// Enemies the Richtspruch strikes: marked ones in view and the one that set it off.
function rx_verdict_targets(_t) {
    var r=combat_view_rect(0),L=[],tid=instance_exists(_t) ? _t.id : noone;
    with(ObjectMonster)if(hp>0 && point_in_rectangle(x,y,r.left,r.top,r.right,r.bottom) && ((variable_instance_exists(id,"mark_until") && mark_until>global.round_seconds) || id==tid))array_push(L,id);
    return L;
}
/// Sound and light of a reaction on its damage frame (Techniken & Farben: hit, damage and sound together). Light only
/// for the strikes and bursts; lasting fields glow by their core layer.
function rx_contact(_key,_x,_y) {
    switch(_key) {
        case "0_1":fg_sfx("ice");break;
        case "0_2":fg_sfx("explosion");spell_impact_light(_x,_y-24,80,1,2);break;
        case "1_2":fg_sfx("ice_hit");spell_impact_light(_x,_y-20,30,2,1);break;
        case "1_3":fg_sfx("ice");break;
        case "2_3":fg_sfx("lightning");break;
        case "0_4":fg_sfx("fireball");break;
        case "0_5":fg_sfx("heal_cast");spell_impact_light(_x,_y-24,40,7,1);break;
        case "1_5":fg_sfx("ice_hit");spell_impact_light(_x,_y-24,40,7,1);break;
        case "2_5":fg_sfx("lightning");break; // lights per target in rx_fire
        case "0_6":fg_sfx("arcane_hit");break;
        case "2_6":fg_sfx("arcane_hit");spell_impact_light(_x,_y-10,100,4,2);break;
        case "3_4":fg_sfx("fireball");break;
        case "3_5":fg_sfx("heal_cast");spell_impact_light(_x,_y-20,60,7,1);break;
        case "3_6":fg_sfx("arcane_hit");break;
        case "4_5":fg_sfx("ice_hit");spell_impact_light(_x,_y-24,50,7,1);break;
        case "4_6":fg_sfx("arcane_hit");break;
        case "5_6":fg_sfx("arcane_hit");spell_impact_light(_x,_y-20,70,7,1);break;
    }
}
/// A bolt of the storm cloud at the target, the damage a tenth of a second after it starts. _f: the field of the cloud.
/// K78 (user 09.12. and 20.12.2026): the cloud hangs clearly higher than before (RX_CLOUD_H over the hero), lets the
/// fight show through (RX_CLOUD_A, a cloud of fine pixels) and throws no shadow.
#macro RX_CLOUD_H 165
#macro RX_CLOUD_A .9
/// K78 (user 20.12.2026): the bolt is a thin jagged line of single pixels from the underside of the cloud to the
/// target (fm_rg_bolt, scripts/form_regen): a faint leader on the way down, bright on the frame of its damage, gone a
/// quarter second later. Without a cloud it comes straight from above. The drawings of Codex (rx_gewitterwolke_schlag,
/// rx_blitz_0..6) are no longer shown. Returns the bolt {t, x, y: target; cx, cy, h: its upper end over the ground}.
function rx_strike(_t,_dmg,_f=undefined) {
    var lead=tech_fx_lead(.4),R=global.rx,b={t:_t,x:_t.x,y:_t.y,cx:_t.x,cy:_t.y,h:150,age:0,lead:lead,seed:floor(abs(_t.x)*7+abs(_t.y)*13+array_length(R.pending)*31) mod 997};
    if(is_struct(_f)){b.cx=_f.x+clamp(_t.x-_f.x,-50,50);b.cy=_f.y+10;b.h=RX_CLOUD_H-14;_f.struck=variable_struct_exists(_f,"age") ? _f.age : 0;} // the belly of the cloud lights up (rx_fx_draw)
    if(array_length(R.bolts)>=24)array_delete(R.bolts,0,1);
    array_push(R.bolts,b);
    var P=R.pending;if(array_length(P)>=48)array_delete(P,0,1);
    array_push(P,{kind:2,t:_t,dmg:_dmg,age:0,due:lead});
    return b;
}
function rx_pending_run(_p) {
    switch(_p.kind) {
        case 0:{var lead=rx_react(_p);if(lead<=0)rx_fire(_p.a,_p.b,_p.t,_p.base,_p);else{_p.kind=1;_p.age=0;_p.due=lead;array_push(global.rx.pending,_p);}break;}
        case 1:rx_fire(_p.a,_p.b,_p.t,_p.base,_p);break;
        case 2:if(instance_exists(_p.t) && _p.t.hp>0){apply_attack_damage(_p.t,_p.dmg,ObjectPlayer,-4);spell_impact_light(_p.t.x,_p.t.y-12,24,3,0);fg_sfx("shock_hit");}break;
    }
}
/// State of an enemy that its whole body shows (user 05.12.2026: "komplett blau ... dass ich sehe, der Mob ist
/// eingefroren"): the element of the spell state, ice while it is frozen in place. -1 none. Monster fields are set
/// in ObjectMonster Create (the draw runs for hundreds of enemies, no existence checks there).
function rx_frozen(_e) {var now=global.round_seconds;return _e.elem_frozen_until>now || (_e.hit_stun>0 && (_e.slow_time>0 || (_e.rx_el==1 && _e.rx_until>now)));}
/// The look of ice on the whole body: a frozen enemy or one with the frost state while a hit holds it. A slow alone
/// (Dampf, a lance tip, an aura) no longer paints the body as ice (user 08.12.2026); rx_frozen keeps the wider rule
/// for what a frozen enemy may not do (foe_heavy, guardians).
function rx_frozen_look(_e) {var now=global.round_seconds;return _e.elem_frozen_until>now || (_e.hit_stun>0 && _e.rx_el==1 && _e.rx_until>now);}
function rx_status_el(_e) {return rx_frozen_look(_e) ? 1 : (_e.rx_until>global.round_seconds ? _e.rx_el : -1);}
/// Brightening of the whole-body look over time: lightning twitches (on and off, steady with reduced light flashes),
/// fire breathes, ice stands still (frozen), the others pulse softly. -1: draw the plain body this frame.
function rx_status_pulse(_el,_phase=0) {
    switch(_el){case 1:return 0;case 2:{var f=((current_time div 70)+_phase) mod 4;return light_flash_reduced() ? .2 : (f==0 ? -1 : (f==1 ? .7 : .25));}case 0:return .2+.2*sin(current_time/140+_phase);}
    return .12+.12*sin(current_time/220+_phase);
}
/// Ramp of the whole-body look: fire, wind and light lifted one tone (glowing), ice, lightning, earth and darkness in
/// their own ramp, so ice reads light blue and not white, and lightning (blue-white in "Sternlicht") differs from it by
/// its twitching, not by its colour alone.
function rx_status_ramp(_el) {
    static cache=array_create(ELEMENT_COUNT,undefined);
    var e=clamp(_el,0,ELEMENT_COUNT-1);
    if(is_undefined(cache[e])){var r=style_ramp(element_vfx(e),0);cache[e]=(e==0 || e==3 || e==5) ? [c_white,r[0],r[1],r[2]] : [r[0],r[1],r[2],r[3]];}
    return cache[e];
}
/// The same ramp on the CPU for shapes drawn without a texture (the training dummy of the test room): colour _c through
/// the whole-body look of element _el.
function rx_status_color(_c,_el) {
    var r=rx_status_ramp(_el);
    var l=(color_get_red(_c)*.299+color_get_green(_c)*.587+color_get_blue(_c)*.114)/255;
    if(l<.22)return merge_color(merge_color(r[3],c_black,.7),r[3],l/.22);
    if(l<.5)return merge_color(r[3],r[2],(l-.22)/.28);
    if(l<.8)return merge_color(r[2],r[1],(l-.5)/.3);
    return merge_color(r[1],r[0],(l-.8)/.2);
}
/// Whole-body look of a state: the sprite through the ramp of its element (rx_status_ramp); the dark foot keeps the
/// outline. _pulse 0..1 brightens towards the core, -1 leaves the body plain this frame (the twitch of lightning).
/// Returns true when the shader is on.
function rx_status_shader_begin(_el,_pulse=0) {
    if(_pulse<0 || !shader_is_compiled(sh_fx_ramp))return false;
    var c=rx_status_ramp(_el),r=_pulse>0 ? [c[0],merge_color(c[1],c[0],_pulse*.5),merge_color(c[2],c[1],_pulse*.5),c[3]] : c;
    return style_ramp_set(sh_fx_ramp,r,true);
}
/// The reaction of elements _a and _b at target _t; _base is the damage it scales from. _p: the waiting reaction of
/// rx_ignite (its place, and the targets the forms were drawn on); without it (tests, direct calls) it goes off at _t.
/// Lasting fields start with their phase in: their first tick waits RX_HOLD_IO and they last that much longer, so the
/// number of ticks stays.
function rx_fire(_a,_b,_t,_base,_p=undefined) {
    var P=rx_pair(_a,_b),alive=instance_exists(_t),hasp=is_struct(_p);if(!is_struct(P) || (!alive && !hasp))return;
    var key=rx_key(_a,_b),duo=variable_struct_exists(global.rx.duo,key),k=duo ? 1.25 : 1,pl=ObjectPlayer; // gift x1.25 (x1.5 until 03.12.2026, user: weaker)
    var dmg=max(4,round((_base*2+pl.player_power*2)*k*fmc_fus_factor(key))),x0=hasp ? _p.x : _t.x,y0=(hasp ? _p.y : _t.y)-10,boss=alive && boss_is_actor(_t),io=RX_HOLD_IO;
    var kz=k*fmc_fus_size(key),echo=hasp && variable_struct_exists(_p,"echo"); // the ranks and choices of a fusion of this pair (scripts/form_choices, K72)
    var art=rx_k72_art(key),fusing=hasp && variable_struct_exists(_p,"fusion") && _p.fusion;
    global.rx.seen[$ key]=true;
    rx_label(x0,y0-30,P.name,_a,_b);run_stats_cast(-4);rx_contact(key,x0,y0+10);
    global.rx_firing=true; // the damage meter books blasts (combo_area, -3) of a reaction to the reactions (run_stats_damage)
    switch(key) {
        case "0_1":spell_field_add(-4,"cx_steam",x0,y0,70*kz,max(1,round(dmg*.25)),3+io,1,{el:-1,next:io,rxf:"dampf",rxg:duo});break;
        case "0_2":combo_area(x0,y0,80*kz,dmg);fx_shock(x0,y0,80*kz,3);break;
        case "1_2":combo_area(x0,y0,30,dmg);for(var s=0;s<6;s++){var a=s*60;spell_field_add(-4,"cx_shard",x0,y0,10,max(1,round(dmg*.5)),.5,2,{angle:a,el:-1,rxf:"eissplitter"});}break;
        case "0_3":spell_field_add(-4,"cx_twist",x0,y0,46*kz,max(1,round(dmg*.3)),3,0,{el:0,angle:point_direction(pl.x,pl.y,x0,y0)});break;
        case "1_3":spell_field_add(-4,"cx_twist",x0,y0,60*kz,max(1,round(dmg*.2)),4+io,2,{el:1,angle:point_direction(pl.x,pl.y,x0,y0),next:io,rxf:"schneesturm",rxg:duo});break;
        case "2_3":spell_field_add(-4,"cx_cloud",pl.x,pl.y-10,180*fmc_fus_size(key),max(1,round(dmg*.5)),4*k+io,3,{el:2,next:io,rxf:"gewitterwolke"});break;
        case "0_4":spell_field_add(-4,"cx_burn",x0,y0,70*kz,max(1,round(dmg*.2)),4+io,1,{el:0,next:io,rxf:"magma",rxg:duo});break;
        case "1_4":{var v=spell_targets(x0,y0,90*kz);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],dmg*.6,pl,-4);if(!boss_is_actor(v[i]))v[i].hit_stun=max(v[i].hit_stun,1.5);}spell_pillars_add(x0,y0+10,60*kz);tech_crest_burst("welle_eis",x0,y0+10,60*kz,2,1); // ice crests break out (K46 Bodenwelle)
            break;}
        case "2_4":{var v=spell_targets(x0,y0,120*kz);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],dmg*.5,pl,-4);if(!boss_is_actor(v[i]))v[i].hit_stun=max(v[i].hit_stun,1);}fx_shock(x0,y0,120*kz,3);tech_fx_add("ring_nova",x0,y0+10,3,1,.55,2,tech_fill("ring_nova",1,120*kz),1,0,0);break;} // discharge ring (K46 Nova-Ring)
        case "0_5":{if(alive)apply_attack_damage(_t,dmg,pl,-4);if(instance_exists(_t))rx_body_add(_t,"rx_sonnenfeuer",[1,7,7],1.4,true); // the heal flies to the hero (rx_step)
            var S=global.rx.sparks;if(array_length(S)<16)array_push(S,{x:x0,y:y0-14,age:0,dur:.45,heal:max(1,dmg*.15),done:false});break;}
        case "1_5":{if(alive)apply_attack_damage(_t,dmg,pl,-4);var v=spell_targets(x0,y0,260),n=0;for(var i=0;i<array_length(v) && n<3*k;i++)if(v[i]!=_t){apply_attack_damage(v[i],dmg*.7,pl,-4);spell_link(x0,y0,v[i].x,v[i].y-12,7);n++;}break;} // beams in light (until 05.12.2026 index 5, earth)
        case "2_5":{var L=hasp && variable_struct_exists(_p,"targets") ? _p.targets : rx_verdict_targets(_t);for(var i=0;i<array_length(L);i++)if(instance_exists(L[i]) && L[i].hp>0){var e=L[i];if(i<3)spell_impact_light(e.x,e.y-30,40,7,1);apply_attack_damage(e,dmg,pl,-4);}break;}
        case "0_6":{if(alive)apply_attack_damage(_t,dmg,pl,-4);if(instance_exists(_t)){_t.soulburn=true;_t.burn_time=max(_t.burn_time,180);_t.burn_dps=max(_t.burn_dps,dmg*.15);rx_soul_attach(_t);}break;}
        case "1_6":{if(!alive)break;apply_attack_damage(_t,dmg,pl,-4);if(instance_exists(_t)){_t.soulfrost=true;if(!boss)_t.hit_stun=max(_t.hit_stun,1.5);}break;}
        case "2_6":{if(alive)apply_attack_damage(_t,dmg,pl,-4);if(!boss)with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,x0,y0+10)<160*fmc_fus_size(key)){var a=point_direction(x,y,x0,y0+10);knock_vx=lengthdir_x(260,a);knock_vy=lengthdir_y(260,a);}break;}
        // K72: the six pairs of wind, earth, light and darkness as designed on 11.12.2026 (Formen & Elemente section 5),
        // drawn simply by the agent (user 17.12.2026: "einfach animiert"); Codex reworks the forms later
        // (FirstGame_ArtPack/AUFTRAG_CODEX_REAKTIONEN_K72_2026-12.md). Control never works on bosses and elites.
        case "3_4":spell_field_add(-4,"cx_sandhose",x0,y0,52*kz,max(1,round(dmg*.2)),4,5,{rxart:art,fusion:fusing,el:4,angle:point_direction(pl.x,pl.y,x0,y0),next:0,grab:.15,slam:max(1,round(dmg*.6)),hurls:[],thrown:0});break; // Sandhose: hurls normal enemies into their neighbours
        case "3_5":{if(alive)apply_attack_damage(_t,dmg*.6,pl,-4);var wd=4*kz;global.rx.wings_until=max(global.rx.wings_until,global.round_seconds+wd);
            spell_field_add(-4,"cx_wings",pl.x,pl.y,20,0,wd,7,{rxart:art,fusion:fusing,el:5});light_own_flash(pl.x,pl.y-24,90,make_color_rgb(255,240,190),1.2,.35);break;} // Lichtschwingen: faster, the weapon marks (rx_move_factor, rx_weapon_hit)
        case "3_6":{if(alive)apply_attack_damage(_t,dmg*.6,pl,-4);var fr=150*kz,fu=global.round_seconds+3,v=spell_targets(x0,y0,fr);
            for(var i=0;i<array_length(v);i++){var e=v[i];if(e!=_t)apply_attack_damage(e,dmg*.25,pl,-4);if(instance_exists(e) && e.hp>0 && !boss_is_actor(e) && !elite_is(e)){e.rx_fear_until=fu;e.rx_fear_x=x0;e.rx_fear_y=y0+10;}}
            global.rx.goal_until=max(global.rx.goal_until,fu);spell_field_add(-4,"cx_spook",x0,y0,fr,0,3,4,{rxart:art,fusion:fusing,el:6});break;} // Spuk: normal enemies near flee (rx_enemy_goal)
        case "4_5":{if(alive)apply_attack_damage(_t,dmg*.4,pl,-4);var cx=x0,cy=y0+10;if(alive && !boss){var a=point_direction(pl.x,pl.y,x0,y0);cx+=lengthdir_x(26,a);cy+=lengthdir_y(26,a);}
            spell_field_add(-4,"cx_crystal",cx,cy-10,110*kz,max(1,round(dmg*1.2)),5,7,{rxart:art,fusion:fusing,el:5,wear:0,lure:170*kz});global.rx.goal_until=max(global.rx.goal_until,global.round_seconds+5);break;} // Bergkristall: lures, shatters in light
        case "4_6":{var gr=100*kz,v=spell_targets(x0,y0,gr);for(var i=0;i<array_length(v);i++)apply_attack_damage(v[i],dmg*.6,pl,-4);
            for(var i=0;i<array_length(v);i++){var e=v[i];if(instance_exists(e) && e.hp>0 && !boss_is_actor(e) && !elite_is(e) && e.hp<e.max_hp*.3){tech_fx_add("rx_sandhose_aufschlag",e.x,e.y,5,0,.32,0,1,.65,0,0);apply_attack_damage(e,e.hp+1,pl,-4);}}
            spell_field_add(-4,"cx_grave",x0,y0,gr,0,1.3,4,{rxart:art,fusion:fusing,el:4});fx_shock(x0,y0,gr,2);break;} // Erdgrab: swallows the badly hurt; dust at each swallowed target
        case "5_6":{if(alive)apply_attack_damage(_t,dmg*.6,pl,-4);spell_field_add(-4,"cx_eclipse",x0,y0+10,110*kz,0,4,4,{rxart:art,fusion:fusing,el:6,next:0});break;} // Finsternis: more damage taken inside, less for the hero (rx_damage_taken)
    }
    global.rx_firing=false;
    fmc_fus_after(key,_a,_b,_t,_base,x0,y0,echo); // healing, slowing, a jump, an echo of the fusion (scripts/form_choices)
}
/// Death of an enemy (spell_event_kill): soul burn jumps on (a soul flame of Codex flies in an arc to each neighbour and
/// sets it alight where it lands, rx_step), soul frost rises for a moment.
function rx_on_death(_e) {
    fm_on_death(_e); // souls of darkness on the forms (scripts/forms)
    if(variable_instance_exists(_e,"soulburn") && _e.soulburn){var n=spell_targets(_e.x,_e.y-10,80),J=global.rx.jumps;for(var i=0;i<min(3,array_length(n));i++)if(n[i]!=_e && array_length(J)<24)array_push(J,{x:_e.x,y:_e.y,t:n[i],tx:n[i].x,ty:n[i].y,age:0,dur:.42,dps:_e.burn_dps});}
    if(variable_instance_exists(_e,"soulfrost") && _e.soulfrost && array_length(global.spell_fields)<90)spell_field_add(-4,"cx_ally",_e.x,_e.y,60,max(4,round(ObjectPlayer.weapon.damage)),5,1,{style:"knight",every:.6,el:1});
}
/// Record of a reaction that went off (name, place, the two element colours) for 1.2 s, read by the tests. Since
/// 06.12.2026 it is not drawn: no reaction shows its name as text, it is seen in its effect (user, play test 4 and 17;
/// until then rx_draw wrote it over the enemy). One finisher through a group sets the same reaction off on several
/// enemies side by side: a record within 90 px and younger than 0.4 s stands for them all.
function rx_label(_x,_y,_name,_a,_b) {
    var L=global.rx.labels;for(var i=0;i<array_length(L);i++)if(L[i].name==_name+"!" && L[i].age<.4 && point_distance(L[i].x,L[i].y,_x,_y)<90)return;
    if(array_length(L)>=12)array_delete(L,0,1);
    array_push(L,{x:_x,y:_y,name:_name+"!",age:0,c1:element_color(_a,2),c2:element_color(_b,2)});
}
/// Records, waiting reactions (rx_ignite, rx_strike), forms on bodies, soul flames in flight and the heal of the sun fire.
function rx_step(_dt) {
    fmc_step(_dt); // echoes of the forms and fusions (K72, scripts/form_choices)
    var LU=global.rx.lures;for(var i=array_length(LU)-1;i>=0;i--)if(LU[i].until<global.round_seconds)array_delete(LU,i,1); // Bergkristall (K72)
    var R=global.rx,L=R.labels;for(var i=array_length(L)-1;i>=0;i--){L[i].age+=_dt;if(L[i].age>1.2)array_delete(L,i,1);}
    for(var i=array_length(R.pending)-1;i>=0;i--){var p=R.pending[i];p.age+=_dt;if(p.age<p.due)continue;array_delete(R.pending,i,1);rx_pending_run(p);}
    for(var i=array_length(R.bodies)-1;i>=0;i--){var b=R.bodies[i],on=instance_exists(b.inst);b.age+=_dt;if(on){b.x=b.inst.x;b.y=b.inst.y;}
        if(!b.hold){if(b.age>=b.dur)rx_body_remove(i);continue;}
        // a lasting form ends when its time runs out (sun fire) or its state ends (soul flame: soul burn), at once when the body is gone
        if(b.ending<0 && !(on && b.inst.hp>0 && (b.dur>=0 ? b.age<b.dur-RX_HOLD_IO : (b.inst.soulburn && b.inst.burn_time>0))))b.ending=b.age;
        if(b.ending>=0 && b.age>=b.ending+RX_HOLD_IO)rx_body_remove(i);
    }
    for(var i=array_length(R.jumps)-1;i>=0;i--){var j=R.jumps[i];j.age+=_dt;if(instance_exists(j.t)){j.tx=j.t.x;j.ty=j.t.y;}
        if(j.age<j.dur)continue;array_delete(R.jumps,i,1);var e=j.t;
        if(instance_exists(e) && e.hp>0){e.soulburn=true;e.burn_time=max(e.burn_time,180);e.burn_dps=max(e.burn_dps,j.dps);rx_soul_attach(e);}}
    for(var i=array_length(R.bolts)-1;i>=0;i--){var b=R.bolts[i];b.age+=_dt;if(instance_exists(b.t)){b.x=b.t.x;b.y=b.t.y;}if(b.age>=b.lead+.25)array_delete(R.bolts,i,1);}
    var pl=ObjectPlayer;
    for(var i=array_length(R.sparks)-1;i>=0;i--){var s=R.sparks[i];s.age+=_dt;
        if(!s.done && s.age>=s.dur){s.done=true;if(instance_exists(pl) && pl.hp>0){var b0=pl.hp;pl.hp=min(pl.max_hp,pl.hp+s.heal);run_stats_heal(-4,pl.hp-b0);fx_heal_motes(pl,pl.hp-b0);}}
        if(s.age>=s.dur+.12)array_delete(R.sparks,i,1);}
}
/// A form that sits on a body (ignition, shattering shell, sun fire, soul flame): it follows the enemy and keeps its last
/// place when the enemy is gone. Its far layer draws behind the body (ObjectMonster and ObjectBossMonster Draw: rx_body_draw) while the body is
/// there, core and near layer in front of it (rx_fx_draw). _dur: seconds of a one-shot or of a lasting form (_hold;
/// -1: while its state lasts).
function rx_body_add(_t,_key,_els,_dur,_hold) {
    var B=global.rx.bodies;if(array_length(B)>=40)rx_body_remove(0);
    var back=_t.object_index==ObjectMonster || _t.object_index==ObjectBossMonster;if(back)_t.rx_fx_n+=1; // bosses too since 05.12.2026 (ObjectBossMonster Draw)
    static sn=0;sn=(sn+1) mod 997;
    var b={inst:_t,x:_t.x,y:_t.y,key:_key,els:_els,dur:_dur,hold:_hold,age:0,ending:-1,back:back,seed:sn,px:0};
    array_push(B,b);return b;
}
function rx_body_remove(_i) {var b=global.rx.bodies[_i];if(b.back && instance_exists(b.inst))b.inst.rx_fx_n=max(0,b.inst.rx_fx_n-1);array_delete(global.rx.bodies,_i,1);}
/// Soul flame on an enemy that burns with soul burn (once per enemy).
function rx_soul_attach(_t) {
    var B=global.rx.bodies;for(var i=0;i<array_length(B);i++)if(B[i].inst==_t && B[i].key=="rx_seelenflamme" && B[i].ending<0)return;
    rx_body_add(_t,"rx_seelenflamme",["soulfire","soulfire","soulember"],-1,true);
}
/// One column of a reaction sheet layer in element _el (vfx index), one pixel size, own side; turned forms that point
/// left are mirrored vertically so their upper edge stays up (as tech_loop_draw).
/// _fy: the ground under a form that hangs or flies (3D level: it stands upright over that point, scripts/world3d).
function rx_sheet_draw(_key,_layer,_col,_x,_y,_el,_turn=0,_alpha=1,_fy=undefined) {
    var spr=tech_sprite(_key,_layer);if(spr<0)return;
    var on=style_ramp_any(_el,0),up=w3_fx_up(_x,is_undefined(_fy) ? _y : _fy);
    draw_sprite_ext(spr,clamp(_col,0,sprite_get_number(spr)-1),px_snap(_x),px_snap(_y),1,(_turn>90 && _turn<270) ? -1 : 1,_turn,c_white,_alpha);
    style_ramp_end(on);w3_fx_end(up);
}
/// A lasting form: phase in (sheet _an), the loop at 10 images a second, phase out (sheet _aus) from _end on (-1: not yet).
function rx_hold_draw(_key,_layer,_x,_y,_el,_age,_end,_alpha=1,_fy=undefined) {
    if(_end>=0 && _age>=_end)rx_sheet_draw(_key+"_aus",_layer,floor((_age-_end)/RX_HOLD_IO*4),_x,_y,_el,0,_alpha,_fy);
    else if(_age<RX_HOLD_IO)rx_sheet_draw(_key+"_an",_layer,floor(_age/RX_HOLD_IO*4),_x,_y,_el,0,_alpha,_fy);
    else rx_sheet_draw(_key,_layer,floor((_age-RX_HOLD_IO)*10) mod 8,_x,_y,_el,0,_alpha,_fy);
}
/// K78: sun fire in fine pixels (Faehigkeiten, VFX & Audio 3 "Feine Pixel statt Flaechen"): in the first quarter
/// second a star of short light rays flies apart from the body, then embers rise from it while it burns (fire: rising
/// pixels that cool) with a glint of light now and then. All of it in the near layer, in front of the body; fewer
/// embers when many bodies burn. The sheets of Codex (rx_sonnenfeuer) are no longer shown.
function rx_sunfire_px(_b,_li) {
    if(_li!=2)return;
    var F=fm_ramp(0),L=fm_ramp(5),t=current_time/1000,sd=_b.seed,a=_b.ending>=0 ? clamp(1-(_b.age-_b.ending)/RX_HOLD_IO,0,1) : 1;
    var ms=(instance_exists(_b.inst) && variable_instance_exists(_b.inst,"monster_scale")) ? _b.inst.monster_scale : 1,ww=9*ms,hh=30*ms,cx=_b.x,by=_b.y,up=w3_fx_up(cx,by);
    fm_pb();
    if(_b.age<.25){var u=_b.age/.25,cy=by-hh*.55,ra=(1-u*u)*a;
        for(var i=0;i<12;i++){var ang=i*30+fm_h(i,sd)*22,r0=5+u*(18+fm_h(i+12,sd)*14),r1=r0+2+3*(1-u),c=dcos(ang),s=-dsin(ang);
            fm_line(cx+c*r0,cy+s*r0*.8,cx+c*r1,cy+s*r1*.8,L[(i mod 3)==0 ? 0 : 1],ra);}
        fm_q(cx,cy,L[0],ra);fm_q(cx-1,cy,L[1],ra);fm_q(cx+1,cy,L[1],ra);fm_q(cx,cy-1,L[1],ra);fm_q(cx,cy+1,L[1],ra);}
    var ne=array_length(global.rx.bodies)>12 ? 6 : 10;
    for(var i=0;i<ne;i++){var h=fm_h(i,sd+3),life=frac(h*7.3+t*1.2),px=cx+(fm_h(i+16,sd+3)-.5)*2*ww+sin(t*7+h*40)*1.2,py=by-2-fm_h(i+32,sd+3)*hh*.8-life*12;
        fm_q(px,py,F[life<.2 ? 0 : (life<.6 ? 1 : 2)],(1-life*.7)*a);if(life<.35)fm_q(px,py+1,F[1],.5*(1-life)*a);}
    for(var i=0;i<2;i++){var tw=floor(t*6+fm_h(i,sd+5)*11) mod 3;if(tw==2)continue;
        var px=round(cx+(fm_h(i+3,sd+5)-.5)*2*ww),py=round(by-4-fm_h(i+6,sd+5)*hh*.8),al=(tw==0 ? 1 : .6)*a;
        fm_q(px,py,L[0],al);fm_q(px-1,py,L[1],.6*al);fm_q(px+1,py,L[1],.6*al);fm_q(px,py-1,L[1],.6*al);fm_q(px,py+1,L[1],.6*al);}
    fm_pe();w3_fx_end(up);draw_set_alpha(1);draw_set_color(c_white);
}
/// K78: the ignition in fine pixels: a burst in the element of the state out of the body (fm_burst_px, scripts/forms),
/// gone with RX_IGNITE_DUR; wider and with more pixels on bosses and minibosses. Near layer only.
function rx_ignite_px(_b,_li) {
    if(_li!=2)return;
    var big=_b.big,up=w3_fx_up(_b.x,_b.y);
    fm_pb();fm_burst_px(_b.x,_b.y-(big ? 46 : 20),_b.el,big ? 42 : 18,clamp(_b.age/_b.dur,0,1),big ? 44 : 20,_b.seed,1);fm_pe();
    w3_fx_end(up);draw_set_alpha(1);draw_set_color(c_white);
}
function rx_body_layer(_b,_layer,_li) {
    if(_b.px==1){rx_ignite_px(_b,_li);return;}
    if(_b.key=="rx_sonnenfeuer"){rx_sunfire_px(_b,_li);return;}
    if(_b.hold){rx_hold_draw(_b.key,_layer,_b.x,_b.y,_b.els[_li],_b.age,_b.ending);return;}
    var spr=tech_sprite(_b.key,_layer);if(spr>=0)rx_sheet_draw(_b.key,_layer,floor(_b.age/_b.dur*sprite_get_number(spr)),_b.x,_b.y,_b.els[_li]);
}
/// Far layer of the forms on one enemy, behind its body (ObjectMonster Draw, only while rx_fx_n > 0).
function rx_body_draw(_inst,_layer) {var B=global.rx.bodies;for(var i=0;i<array_length(B);i++)if(B[i].back && B[i].inst==_inst)rx_body_layer(B[i],_layer,0);}
/// Element per layer [f, k, n] of the lasting ground forms: far and core carry the material, near the sparks.
function rx_form_els(_name) {static E={dampf:["steam","steam","steam"],magma:["crust","crust","crust"],schneesturm:[2,2,2]};return E[$ _name];}
/// Reaction forms of one layer (ObjectController Draw End): "f" before the world light, "k" and "n" after it. Forms on
/// bodies draw their far layer behind the body instead while it is there. Ground forms (steam, magma, snow band) are
/// flat ellipses whose anchor is their front edge: drawn 0.3 radius below the middle of the field. Matter takes the
/// world light (drawn in the "f" pass): steam with all three layers, magma and snow band with their far layer; glowing
/// cracks and snow glints stay self-luminous. Dark matter takes the ramps of style_material (storm, void, soul fire, crust). The storm cloud is a
/// cloud of fine pixels in the storm colours since K78 (near pass), high over the fight and without a shadow. Soul flames fly in an arc of their own height with a small shadow; the sparks of the
/// sun fire fly to the hero.
function rx_fx_draw(_layer) {
    if(!variable_global_exists("rx") || !variable_struct_exists(global.rx,"bodies"))return;
    static GW=[[-50,5,15],[-32,-3,19],[-10,-7,22],[13,-6,22],[35,-2,19],[52,5,14],[-18,8,16],[20,9,16]]; // puffs of the Gewitterwolke (fm_cloud_px)
    var R=global.rx,li=_layer=="f" ? 0 : (_layer=="k" ? 1 : 2);
    for(var i=0;i<array_length(R.bodies);i++){var b=R.bodies[i];if(li==0 && b.back && instance_exists(b.inst))continue;rx_body_layer(b,_layer,li);}
    var F=global.spell_fields;
    // Use the last half of ignition for columns 1 and 2. Column 3 and damage share the existing clock.
    var lead=tech_fx_lead(RX_HOLD_IO,4);
    for(var i=0;i<array_length(R.pending);i++){
        var p=R.pending[i];if(p.kind!=0 || !variable_struct_exists(p,"art") || !is_array(p.art) || p.age<p.due-lead)continue;
        var target=p.art[0]=="rx_lichtschwingen" ? ObjectPlayer : p.t;
        var gx=instance_exists(target) ? target.x : p.x,gy=instance_exists(target) ? target.y : p.y;
        if(p.art[0]=="rx_bergkristall" && instance_exists(target) && !boss_is_actor(target)){
            var dir=point_direction(ObjectPlayer.x,ObjectPlayer.y,gx,gy-10);gx+=lengthdir_x(26,dir);gy+=lengthdir_y(26,dir);
        }
        rx_sheet_draw(p.art[0]+(p.fusion ? "_fusion" : "_an"),_layer,floor((p.age-p.due+lead)*2/lead),gx,gy,p.art[1+li],0,.82);
    }
    // K78: the Gewitterwolke is a cloud of fine pixels (fm_cloud_px, scripts/form_regen), high over the fight and without
    // a shadow; its belly lights up when it strikes (rx_strike). Clouds follow the hero and end up at the same place,
    // where they added up to a dark slab: one picture per place, as strong as the cloud that shows most.
    if(li==2){var GC=[];
        for(var i=0;i<array_length(F);i++){var f=F[i];if(!variable_struct_exists(f,"rxf") || f.rxf!="gewitterwolke")continue;
            var gy=f.y+10,ca=clamp(min(f.age,f.duration-f.age)/RX_HOLD_IO,0,1)*RX_CLOUD_A,hot=variable_struct_exists(f,"struck") ? clamp(1-(f.age-f.struck)/.2,0,1) : 0,q=0;
            for(q=0;q<array_length(GC);q++)if(point_distance(GC[q][0],GC[q][1],f.x,gy)<24)break;
            if(q<array_length(GC)){GC[q][2]=max(GC[q][2],ca);GC[q][3]=max(GC[q][3],hot);} else array_push(GC,[f.x,gy,ca,hot]);}
        for(var q=0;q<array_length(GC);q++){var g=GC[q],up=w3_fx_up(g[0],g[1]);
            fm_pb();fm_cloud_px(g[0],g[1]-RX_CLOUD_H+round(sin(current_time*.0017)*2),GW,220,3,current_time/1000,g[2],g[3],1);fm_pe();w3_fx_end(up);}
        draw_set_alpha(1);draw_set_color(c_white);}
    var fear=false;
    for(var i=0;i<array_length(F);i++){
        var f=F[i];
        if(variable_struct_exists(f,"rxart")){
            rx_field_draw_k72(f,_layer,li,lead);
            if(!fear && f.kind=="cx_spook"){
                fear=true;
                var now=global.round_seconds,col=floor(now*10) mod 8;
                with(ObjectMonster)if(hp>0 && variable_instance_exists(id,"rx_fear_until") && rx_fear_until>now)
                    rx_sheet_draw("rx_spuk_zeichen",_layer,col,x,y-58,li==1 ? "void" : 4,0,.96,y);
            }
            continue;
        }
        if(!variable_struct_exists(f,"rxf"))continue;
        switch(f.rxf) {
            case "eissplitter":{var c=floor(f.age*10) mod 6;rx_sheet_draw("rx_eissplitter",_layer,c<4 ? c : 6-c,f.x,f.y,2,f.angle);break;}
            case "gewitterwolke":break; // K78: drawn once per place before this loop (GC)
            default:{var big=variable_struct_exists(f,"rxg") && f.rxg,nm="rx_"+f.rxf+(big ? "_gross" : ""); // with the gift the area is 1.25 times as wide: its own, larger drawing of Codex (never a scaled one)
                var r=(f.rxf=="schneesturm" ? 60 : 70)*(big ? 1.25 : 1),lit=f.rxf=="dampf" ? "fkn" : "f",E=rx_form_els(f.rxf),fy=f.y+round(r*.3),e=f.duration-RX_HOLD_IO,al=f.rxf=="dampf" ? .75 : 1; // steam lets the bodies show through
                if(li==0){for(var l=0;l<3;l++){var L=string_char_at("fkn",l+1);if(string_pos(L,lit)>0)rx_hold_draw(nm,L,f.x,fy,E[l],f.age,e,al);}}
                else if(string_pos(_layer,lit)==0)rx_hold_draw(nm,_layer,f.x,fy,E[li],f.age,e,al);}
        }
    }
    for(var i=0;i<array_length(R.jumps);i++){var j=R.jumps[i],p=clamp(j.age/j.dur,0,1),h=18+point_distance(j.x,j.y,j.tx,j.ty)*.25,gx=lerp(j.x,j.tx,p),gy=lerp(j.y,j.ty,p),py=gy-20-sin(p*pi)*h;
        var a=point_direction(0,0,j.tx-j.x,(j.ty-j.y)-h*pi*cos(p*pi)),ly=(a>90 && a<270) ? 12 : -12; // turn around the middle of the flame, not its base line
        if(li==0){draw_set_alpha(.22);draw_set_color(c_black);draw_ellipse(gx-6,gy-2,gx+6,gy+2,false);draw_set_alpha(1);draw_set_color(c_white);}
        rx_sheet_draw("rx_seelenflamme_sprung",_layer,floor(p*8),gx-ly*dsin(a),py-ly*dcos(a),li==2 ? "soulember" : "soulfire",a,1,gy);}
    if(li==2 && array_length(R.bolts)>0){var BR=fm_ramp(2),w3=w3_on(),tt=current_time/1000;
        for(var i=0;i<array_length(R.bolts);i++){var b=R.bolts[i],hit=b.age>=b.lead,ba=hit ? clamp(1-(b.age-b.lead)/.25,0,1) : .3,u=hit ? 1 : .35+.65*b.age/b.lead;
            // the leader reaches part of the way down; the bolt changes its kinks twenty times a second
            fm_rg_bolt(b.cx,b.cy,b.h,lerp(b.cx,b.x,u),lerp(b.cy,b.y,u),lerp(b.h,14,u),BR,b.seed+floor(tt*20)*.1,ba,w3);
            if(hit){if(w3)w3_up(b.x,b.y);fm_pb();fm_gs_star(b.x,b.y-14,BR,1-ba);fm_pe();}}
        if(w3)w3_ground();draw_set_alpha(1);draw_set_color(c_white);}
    if(li==2 && array_length(R.sparks)>0 && instance_exists(ObjectPlayer)){var pl=ObjectPlayer,c=style_ramp(7);
        for(var i=0;i<array_length(R.sparks);i++){var s=R.sparks[i];
            for(var q=0;q<3;q++){var p=clamp((s.age-q*.05)/s.dur,0,1);if(p<=0 || p>=1)continue;
                var hx=round(lerp(s.x,pl.x,p)+(q-1)*10*sin(p*pi)),hy=round(lerp(s.y,pl.y-18,p)-sin(p*pi)*(26+q*6));
                draw_set_alpha(.6);draw_set_color(c[1]);draw_rectangle(hx-1,hy-1,hx+2,hy+2,false);draw_set_alpha(1);draw_set_color(c[0]);draw_rectangle(hx,hy,hx+1,hy+1,false);}}
        draw_set_alpha(1);draw_set_color(c_white);}
}
/// Fields of the reactions (kinds "cx_steam", "cx_shard", "cx_twist", "cx_cloud"; through combo_field_step / _draw).
function rx_field_step(_f,_dt) {
    var pl=ObjectPlayer;
    switch(_f.kind) {
        case "cx_steam":if(_f.age>=_f.next){_f.next=_f.age+.4;var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],_f.damage,pl,-4);v[i].slow_time=max(v[i].slow_time,30);v[i].slow_factor=min(v[i].slow_factor,boss_is_actor(v[i]) ? .9 : .6);}}return true;
        case "cx_shard":{var ox=_f.x,oy=_f.y;_f.x+=lengthdir_x(340*_dt,_f.angle);_f.y+=lengthdir_y(340*_dt,_f.angle);var v=spell_targets(_f.x,_f.y,14);for(var i=0;i<array_length(v);i++)if(!array_contains(_f.hit_ids,v[i].id)){array_push(_f.hit_ids,v[i].id);apply_attack_damage(v[i],_f.damage,pl,-4);}return true;}
        case "cx_sandhose":case "cx_wings":case "cx_spook":case "cx_crystal":case "cx_grave":case "cx_eclipse":return rx_field_step_k72(_f,_dt);
        case "cx_twist":{_f.x+=lengthdir_x(80*_dt,_f.angle);_f.y+=lengthdir_y(80*_dt,_f.angle);if(_f.age>=_f.next){_f.next=_f.age+.25;var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],_f.damage,pl,-4);if(_f.el==1){v[i].slow_time=max(v[i].slow_time,30);v[i].slow_factor=min(v[i].slow_factor,.5);}else v[i].burn_time=max(v[i].burn_time,60);}}return true;}
        case "cx_cloud":{_f.x=lerp(_f.x,pl.x,.1);_f.y=lerp(_f.y,pl.y-10,.1);if(_f.age>=_f.next){_f.next=_f.age+.35;var t=combat_nearest(pl,_f.radius);if(instance_exists(t))rx_strike(t,_f.damage,_f);}return true;} // the bolt of Codex from the cloud to the target, damage on its frame
    }
    return false;
}
/// Steam, shards and the storm cloud are drawn by their forms of Codex (rx_fx_draw, since 05.12.2026; the circles and the
/// triangle before were stand-ins). The twist stays the vortex of Feuersturm; the Schneesturm lays its snow band round it.
function rx_field_draw(_f,_k) {
    switch(_f.kind) {
        case "cx_steam":case "cx_shard":case "cx_cloud":return true;
        case "cx_twist":hzd_tornado(_f.x,_f.y,_f.radius,100,_f.age,0,_k,_f.x*.3,_f.el==1 ? hzd_palette("wind") : vfx_palette(1),hzd_quality(),_f.el==0);return true;
        case "cx_sandhose":case "cx_wings":case "cx_spook":case "cx_crystal":case "cx_grave":case "cx_eclipse":return true; // Three layers in rx_fx_draw.
    }
    return false;
}

// ---------------- Fusion (rank 9, two actives of different elements; back since K58) and duo cards ----------------
/// Offers of the level-up that belong to reactions: a fusion when two actives of different elements stand on rank 9, a
/// gift ("Gabe") for a reaction the build can set off (spell element A, weapon element B). Since 03.12.2026 (user: the
/// duo cards were too strong and too many) a run gets at most one gift; after it no gift is offered any more.
function rx_offers() {
    var out=[],A=global.active_spells;
    for(var i=0;i<array_length(A);i++)for(var j=i+1;j<array_length(A);j++) {
        var a=A[i],b=A[j],ea=rx_spell_element(a.id),eb=rx_spell_element(b.id);
        if(a.level<9 || b.level<9 || ea<0 || eb<0 || ea==eb || variable_struct_exists(a,"fused") || variable_struct_exists(b,"fused"))continue;
        var P=rx_pair(ea,eb);if(!is_struct(P))continue;
        array_push(out,{id:-5,name:P.name,type:"fusion",level:9,fa:a.id,fb:b.id,rname:P.name,rtext:P.text}); // the new ability carries the name of its reaction (user 08.12.2026)
    }
    var we=[];for(var k=0;k<3;k++){var nid=combo_prefix()+["_core","_flow","_form3"][k];if(talent_big_reached(nid)){var e=talent_big_active(nid);if(e>=0 && !array_contains(we,e))array_push(we,e);}}
    if(array_length(variable_struct_get_names(global.rx.duo))>0)return out; // one gift per run
    var L=array_concat(global.active_spells,global.passive_spells);
    for(var i=0;i<array_length(L);i++){var es=rx_spell_element(L[i].id);if(es<0)continue;for(var w=0;w<array_length(we);w++){if(we[w]==es)continue;var P=rx_pair(es,we[w]),key=rx_key(es,we[w]);
        if(is_struct(P) && !variable_struct_exists(global.rx.duo,key)){var dup=false;for(var q=0;q<array_length(out);q++)if(out[q].type=="duo" && out[q].key==key)dup=true;if(!dup)array_push(out,{id:-6,name:"Gabe: "+P.name,type:"duo",level:0,key:key,rname:P.name,rtext:P.text});}}}
    return out;
}
/// Taking an offer: a gift, or the fusion: it frees the place of the second ability, which goes on casting beside the first.
function rx_take(_o) {
    if(_o.type=="duo"){global.rx.duo[$ _o.key]=true;fg_sfx("spell_upgrade");if(variable_struct_exists(_o,"rname"))feedback_toast_add("Gabe: "+_o.rname,make_color_rgb(255,214,120));return;}
    if(_o.type!="fusion")return;
    var A=global.active_spells,keep=undefined,idx=-1;
    for(var i=0;i<array_length(A);i++){if(A[i].id==_o.fa)keep=A[i];if(A[i].id==_o.fb)idx=i;}
    if(!is_struct(keep) || idx<0)return;
    var partner=A[idx];array_delete(A,idx,1);keep.fused=partner.id;keep.frank=1;array_push(global.rx.fused,partner); // frank: the rank of the fusion (K72, scripts/form_choices)
    fg_sfx("spell_upgrade");feedback_toast_add("Fusion: "+_o.rname,make_color_rgb(255,214,120));
}
/// The fused partners cast on their own clocks (auto_spells_step); their hits set the pair off by themselves.
function rx_fused_step() {
    var F=global.rx.fused,pl=ObjectPlayer;
    for(var i=0;i<array_length(F);i++){var s=F[i];if(s.cooldown_timer>0){s.cooldown_timer=max(0,s.cooldown_timer-1-ab3_cooldown_haste());continue;} /* Notwehr: twice as fast, as auto_spells_step */var v=spell_values(s.id,s.level);if(!is_struct(v))continue;
        if(ab3_auto(s,s.id,v,pl))continue;var t=auto_spell_target(s.id,v,pl);if(instance_exists(t) || s.id==104)cast_spell(s,t);}
}
/// A hit of a fusion (either of its two abilities) sets their pair off at once, on each enemy at most every 1.5 s
/// (apply_attack_damage). From K54 to K58 the weapon hits of a large node with two elements did the same.
function rx_fused_hit(_t,_sid,_dmg) {
    if(_sid<=0 || array_length(global.rx.fused)==0)return;
    var A=global.active_spells;
    for(var i=0;i<array_length(A);i++)if(variable_struct_exists(A[i],"fused") && (A[i].id==_sid || A[i].fused==_sid)){rx_fused_pair(_t,[rx_spell_element(A[i].id),rx_spell_element(A[i].fused)],_dmg);return;}
}
function rx_fused_pair(_t,_E,_dmg) {
    if(array_length(_E)<2 || !instance_exists(_t) || !is_struct(rx_pair(_E[0],_E[1])))return;
    if(variable_instance_exists(_t,"rx_fuse_t") && _t.rx_fuse_t>global.round_seconds)return;
    _t.rx_fuse_t=global.round_seconds+fmc_fus_gap(rx_key(_E[0],_E[1]));rx_ignite(_E[0],_E[1],_t,_dmg*.5,true); // 1.5 s, the choice "Takt" of a fusion shortens it (K72)
}

/// Step for the six K72 fields. Art is drawn by rx_fx_draw on the same field clock.
function rx_field_step_k72(_f,_dt) {
    var pl=ObjectPlayer,now=global.round_seconds;
    switch(_f.kind) {
        case "cx_sandhose":{_f.x+=lengthdir_x(70*_dt,_f.angle);_f.y+=lengthdir_y(70*_dt,_f.angle);
            if(_f.age>=_f.next){_f.next=_f.age+.3;var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++)apply_attack_damage(v[i],_f.damage,pl,-4);}
            // grab a normal enemy in the funnel every 0.35 s (at most two in the air, five in all) and hurl it 70 px out
            _f.grab-=_dt;if(_f.grab<=0 && array_length(_f.hurls)<2 && _f.thrown<5 && _f.age<_f.duration-.6){_f.grab=.35;var best=noone,bd=_f.radius;
                with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && !elite_is(id) && !(variable_instance_exists(id,"rx_hurl_until") && rx_hurl_until>now)){var d=point_distance(x,y,_f.x,_f.y);if(d<bd){bd=d;best=id;}}
                if(instance_exists(best)){var a=point_direction(_f.x,_f.y,best.x,best.y)+random_range(-30,30);best.rx_hurl_until=now+.7;_f.thrown++;
                    array_push(_f.hurls,{e:best,t:0,x0:best.x,y0:best.y,tx:best.x+lengthdir_x(70,a),ty:best.y+lengthdir_y(70,a)*.8});}}
            for(var i=array_length(_f.hurls)-1;i>=0;i--){var h=_f.hurls[i];h.t+=_dt/.55;var u=min(1,h.t);
                if(instance_exists(h.e) && h.e.hp>0){h.e.x=lerp(h.x0,h.tx,u);h.e.y=lerp(h.y0,h.ty,u);h.e.fm_lift=sin(u*pi)*38;h.e.fm_lift_until=now+.1;h.e.hit_stun=max(h.e.hit_stun,.2);}
                if(u>=1){array_delete(_f.hurls,i,1);if(instance_exists(h.e))h.e.fm_lift=0;
                    var v=spell_targets(h.tx,h.ty,44);for(var j=0;j<array_length(v);j++){apply_attack_damage(v[j],_f.slam,pl,-4);if(instance_exists(v[j]) && !boss_is_actor(v[j]))v[j].hit_stun=max(v[j].hit_stun,.4);}
                    tech_fx_add("rx_sandhose_aufschlag",h.tx,h.ty+6,5,0,.4,0,1,.86,0,0);fx_shock(h.tx,h.ty,44,2,.25);}}
            return true;}
        case "cx_wings":if(instance_exists(pl)){_f.x=pl.x;_f.y=pl.y;}return true;
        case "cx_spook":return true;
        case "cx_crystal":{
            // normal enemies near go for the crystal (rx_enemy_goal); each one at it wears it down, it shatters after
            // about six seconds of blows or when its time is over: its light hits everyone around
            array_push(global.rx.lures,{x:_f.x,y:_f.y+10,r:_f.lure,until:now+.15});
            var n=0,cx=_f.x,cy=_f.y+10;with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,cx,cy)<26)n++;
            _f.wear+=min(3,n)*_dt;if(_f.wear>=6 && _f.age<_f.duration-.05)_f.duration=_f.age+.05;
            if(_f.age>=_f.duration-.05 && !variable_struct_exists(_f,"burst")){_f.burst=true;var v=spell_targets(cx,cy,_f.radius);for(var i=0;i<array_length(v);i++)apply_attack_damage(v[i],_f.damage,pl,-4);
                tech_fx_add("rx_bergkristall_aus",cx,cy,[5,7,7],0,RX_HOLD_IO,0,1,.95,0,0);fx_shock(cx,cy,_f.radius,3);light_own_flash(cx,cy-20,_f.radius*1.2,make_color_rgb(255,244,200),1.4,.4);tech_fx_add("ring_nova",cx,cy,7,1,.5,2,tech_fill("ring_nova",1,_f.radius),1,0,0);fg_sfx("ice_hit");}
            return true;}
        case "cx_grave":return true;
        case "cx_eclipse":if(_f.age>=_f.next){_f.next=_f.age+.25;var cx=_f.x,cy=_f.y,r=_f.radius;with(ObjectMonster)if(hp>0 && point_distance(x,y,cx,cy)<r)curse_until=max(variable_instance_exists(id,"curse_until") ? curse_until : 0,now+.4);}return true; // +20 % damage taken (spell_mark_factor)
    }
    return false;
}
/// Lichtschwingen in force (rx_move_factor, rx_weapon_hit).
function rx_wings_on() {return variable_global_exists("rx") && is_struct(global.rx) && variable_struct_exists(global.rx,"wings_until") && global.rx.wings_until>global.round_seconds;}
/// Pace of the hero from the reactions (spell_move_factor): the wings of light, 25 % faster.
function rx_move_factor() {return rx_wings_on() ? 1.25 : 1;}
/// Damage the hero takes from the reactions (ab3_damage_taken): 25 % less inside a Finsternis.
function rx_damage_taken(_pl) {
    if(!variable_global_exists("spell_fields") || !is_array(global.spell_fields))return 1;
    var F=global.spell_fields;for(var i=0;i<array_length(F);i++){var f=F[i];if(f.kind=="cx_eclipse" && f.age<f.duration && point_distance(_pl.x,_pl.y,f.x,f.y)<f.radius)return .75;}
    return 1;
}
/// Where a normal enemy walks while a Spuk or a Bergkristall steers it (spell_enemy_goal): away from the howl, to the crystal.
function rx_goal_on() {return variable_global_exists("rx") && is_struct(global.rx) && variable_struct_exists(global.rx,"goal_until") && global.rx.goal_until>global.round_seconds;}
function rx_enemy_goal(_e) {
    if(!rx_goal_on() || boss_is_actor(_e) || elite_is(_e))return undefined;
    var now=global.round_seconds;
    if(variable_instance_exists(_e,"rx_fear_until") && _e.rx_fear_until>now)return {x:_e.x*2-_e.rx_fear_x,y:_e.y*2-_e.rx_fear_y};
    var L=global.rx.lures;for(var i=0;i<array_length(L);i++){var g=L[i];if(g.until>=now && point_distance(_e.x,_e.y,g.x,g.y)<g.r)return g;}
    return undefined;
}
/// The same art descriptor is shared by the ignition and the live field, including detached echoes.
function rx_k72_art(_key) {
    static art=undefined;
    if(is_undefined(art)){
        art={};
        art[$ "3_4"]=["rx_sandhose",5,5,6];
        art[$ "3_5"]=["rx_lichtschwingen",6,7,7];
        art[$ "3_6"]=["rx_spuk","void",4,6];
        art[$ "4_5"]=["rx_bergkristall",5,7,7];
        art[$ "4_6"]=["rx_erdgrab","void",5,4];
        art[$ "5_6"]=["rx_finsternis","void","void",7];
    }
    return art[$ _key];
}
function rx_field_draw_k72(_f,_layer,_li,_lead) {
    var art=_f.rxart,key=art[0],gy=_f.y+((_f.kind=="cx_eclipse" || _f.kind=="cx_wings") ? 0 : 10);
    var col=0,age=_f.age,remaining=_f.duration-age;
    if(_f.kind=="cx_crystal" && variable_struct_exists(_f,"burst"))return; // Detached shatter survives field removal.
    if(age<_lead){key+=_f.fusion ? "_fusion" : "_an";col=2+floor(age*2/_lead);}
    else if(_f.kind!="cx_crystal" && remaining<RX_HOLD_IO){key+="_aus";col=floor((RX_HOLD_IO-remaining)*4/RX_HOLD_IO);}
    else col=floor((age-_lead)*10) mod 8;
    var opacity=_li==0 ? .68 : .89;
    if(_f.kind=="cx_wings")opacity*=.83;
    rx_sheet_draw(key,_layer,col,_f.x,gy,art[1+_li],0,opacity);
}
