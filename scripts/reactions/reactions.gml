/// Element reactions, fusion and duo cards (user answers 02.12.2026 evening, docs/Design/Progression & Builds.md
/// "Elemente der Zauber, Reaktionen, Fusion, Duo-Karten"). Every spell has a fixed element (its theme) and leaves that
/// state on what it hits; only an auto hit with the element of its large node sets the reaction of the pair off and
/// uses the state up. A fusion (two actives on rank 9 of different elements) shares one place and sets its own pair off;
/// a gift ("Gabe", until 03.12.2026 "duo card"; internal type "duo") makes one reaction stronger, at most one per run. Elements: 0 fire, 1 ice, 2 lightning, 3 wind, 4 earth, 5 light, 6 dark
/// (element_definitions). Pictures are first versions of the agent; numbers first values.
global.rx={labels:[],duo:{},fused:[],seen:{}};
function rx_reset() {global.rx={labels:[],duo:{},fused:[],seen:{}};}
/// Fixed element of an ability (-1 none).
function rx_spell_element(_sid) {
    switch(_sid) {
        case 101:case 122:return 0;
        case 104:case 123:case 304:return 1;
        case 103:case 124:return 2;
        case 119:return 3;
        case 120:return 4;
        case 113:case 118:case 306:return 5;
        case 114:case 121:return 6;
    }
    return -1;
}
/// Name and short text of the reaction of two elements (unordered); undefined for pairs without one yet.
function rx_pair(_a,_b) {
    static T=undefined;
    if(is_undefined(T)){T={};
        T[$ "0_1"]={name:"Dampf",text:"Eine Wolke bremst und schadet einige Sekunden."};
        T[$ "0_2"]={name:"Ueberladung",text:"Der Gegner explodiert und trifft seine Nachbarn."};
        T[$ "1_2"]={name:"Splitter",text:"Der Gegner zerspringt, Splitter fliegen weiter."};
        T[$ "0_3"]={name:"Feuersturm",text:"Ein Feuertornado zieht durch die Gegner."};
        T[$ "1_3"]={name:"Blizzard",text:"Ein wandernder Schneesturm verlangsamt alles darin."};
        T[$ "2_3"]={name:"Gewitterwolke",text:"Eine Wolke folgt dir einige Sekunden und wirft Blitze."};
        T[$ "0_4"]={name:"Magma",text:"Der Boden wird einige Sekunden zu Lava."};
        T[$ "1_4"]={name:"Gletscher",text:"Eisstacheln brechen im Kreis hervor und halten fest."};
        T[$ "2_4"]={name:"Erdung",text:"Ein Entladungsring betaeubt normale Gegner kurz."};
        T[$ "0_5"]={name:"Sonnenfeuer",text:"Der Brand heilt dich, solange er brennt."};
        T[$ "1_5"]={name:"Prisma",text:"Lichtstrahlen brechen sich zu drei weiteren Gegnern."};
        T[$ "2_5"]={name:"Richtspruch",text:"Ein Blitz springt auf jeden markierten Gegner im Bild."};
        T[$ "0_6"]={name:"Seelenbrand",text:"Schwarze Flammen springen beim Tod auf Nachbarn."};
        T[$ "1_6"]={name:"Seelenfrost",text:"Gefrorene kaempfen nach dem Tod kurz fuer dich."};
        T[$ "2_6"]={name:"Leerenblitz",text:"Der Blitz zieht die Gegner um das Ziel zusammen."};
    }
    var k=string(min(_a,_b))+"_"+string(max(_a,_b));return variable_struct_exists(T,k) ? T[$ k] : undefined;
}
/// What the hero can set off now (element window of the spells tab, user 04.12.2026): spell[e] true when an ability he
/// carries leaves element e, weapon[e] true when one of his auto hits carries e (large talent nodes, as weapon_element),
/// pairs the reactions his auto hits can set off on those states plus the pairs of his fusions ([a, b] with a < b).
function rx_owned() {
    var spell=array_create(7,false),weapon=array_create(7,false),pairs=[],fus=[],lists=[global.active_spells,global.passive_spells];
    for(var g=0;g<2;g++)for(var i=0;i<array_length(lists[g]);i++){var e=lists[g][i];if(!is_struct(e))continue;
        var el=rx_spell_element(e.id);if(el>=0)spell[el]=true;
        var fp=g==0 ? spell_fused_partner(e.id) : -1;
        if(fp>0){var ef=rx_spell_element(fp);if(ef>=0){spell[ef]=true;if(el>=0 && ef!=el)array_push(fus,[min(el,ef),max(el,ef)]);}}}
    if(!spell_legacy())for(var k=1;k<=9;k++){var node=talent_big_for_hit(k);if(node!="" && talent_big_reached(node)){var we=talent_big_active(node);if(we>=0 && we<7)weapon[we]=true;}}
    for(var a=0;a<7;a++)for(var b=a+1;b<7;b++) {
        if(!is_struct(rx_pair(a,b)))continue;
        var on=(weapon[a] && spell[b]) || (weapon[b] && spell[a]);
        for(var f=0;f<array_length(fus);f++)if(fus[f][0]==a && fus[f][1]==b)on=true;
        if(on)array_push(pairs,[a,b]);
    }
    return {spell:spell,weapon:weapon,pairs:pairs};
}
function rx_key(_a,_b) {return string(min(_a,_b))+"_"+string(max(_a,_b));}
/// Name of the state an element leaves on an enemy (Progression & Builds, "Zustaende").
function rx_state_name(_el) {static N=["Brand","Frost","Schock","Aufwind","Erschuetterung","Markierung","Fluch"];return N[clamp(_el,0,6)];}
/// What the hero brings to the reaction of _a and _b (window of a connection line, user 05.12.2026). spells[k]: titles
/// of his abilities that leave element E[k] (fused partners included); hits[k]: his finishing hits (3, 6, 9) that carry
/// it; how: one line on how he sets it off now ("" when he cannot); fused: [ability, partner] of his fusion of the pair;
/// cand: two of his actives that could fuse into it; example: two abilities of the pool that would make the fusion.
function rx_pair_sources(_a,_b) {
    var E=[_a,_b],out={spells:[[],[]],sids:[[],[]],hits:[[],[]],how:"",fused:[-1,-1],cand:[-1,-1],example:""},lists=[global.active_spells,global.passive_spells];
    for(var g=0;g<2;g++)for(var i=0;i<array_length(lists[g]);i++){var e=lists[g][i];if(!is_struct(e))continue;
        var ids=[e.id],fp=g==0 ? spell_fused_partner(e.id) : -1;if(fp>0)array_push(ids,fp);
        for(var q=0;q<array_length(ids);q++){var el=rx_spell_element(ids[q]);for(var k=0;k<2;k++)if(el==E[k]){array_push(out.spells[k],spell_title(ids[q]));array_push(out.sids[k],ids[q]);}}
        if(fp>0){var e1=rx_spell_element(e.id),e2=rx_spell_element(fp);if((e1==_a && e2==_b) || (e1==_b && e2==_a))out.fused=[e.id,fp];}}
    if(!spell_legacy()){var n=weapon_hits_unlocked();for(var k=3;k<=9;k+=3)if(n>=k){var we=rx_hit_element(k);for(var j=0;j<2;j++)if(we==E[j])array_push(out.hits[j],k);}}
    for(var j=0;j<2 && out.how=="";j++)if(array_length(out.sids[j])>0 && array_length(out.hits[1-j])>0)
        out.how="Aktiv: "+out.spells[j][0]+" hinterlaesst "+rx_state_name(E[j])+", dein Hit "+string(out.hits[1-j][0])+" mit "+element_name(E[1-j])+" zuendet.";
    if(out.fused[0]<0){var A=global.active_spells,ca=-1,cb=-1;
        for(var i=0;i<array_length(A);i++){var e=A[i];if(!is_struct(e) || variable_struct_exists(e,"fused"))continue;var el=rx_spell_element(e.id);if(el==_a && ca<0)ca=e.id;else if(el==_b && cb<0)cb=e.id;}
        if(ca>0 && cb>0)out.cand=[ca,cb];}
    var cat=spell_catalog(),xa="",xb="";
    for(var i=0;i<array_length(cat);i++){var d=cat[i];if(!d.implemented || d.type!=1 || !spell_in_pool(d))continue;var el=rx_spell_element(d.id);if(el==_a && xa=="")xa=spell_title(d.id);else if(el==_b && xb=="")xb=spell_title(d.id);}
    if(xa!="" && xb!="")out.example=xa+" + "+xb;
    return out;
}
/// A spell hit leaves the state of its element (apply_attack_damage, spells only).
function rx_mark(_t,_sid) {
    if(spell_legacy() || _sid<=0)return;
    var el=rx_spell_element(_sid);if(el<0)return;
    _t.rx_el=el;_t.rx_until=global.round_seconds+4;
}
/// Element the auto hit number _k carries: the active version of the large node that owns it (-1 plain).
function rx_hit_element(_k) {var node=_k>0 ? talent_big_for_hit(_k) : "";return (node=="" || !talent_big_reached(node)) ? -1 : talent_big_active(node);}
/// Marks a shot or a delayed hit area of the weapon with the number and element of the auto hit that made it, so it
/// still knows them when it lands after the sequence went on (projectiles, star, nova and arrow rain land late).
function rx_hit_stamp(_s) {
    if(spell_legacy() || !instance_exists(ObjectPlayer))return;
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
    if(spell_legacy() || !instance_exists(ObjectPlayer) || !instance_exists(_t))return;
    if(!variable_instance_exists(_t,"rx_el") || _t.rx_el<0 || _t.rx_until<global.round_seconds)return;
    var h=rx_hit_info(_src),we=h[1];if(!rx_is_finisher(h[0]) || we<0 || _t.rx_el==we)return;
    var se=_t.rx_el;_t.rx_until=0;
    rx_trigger_fx(_t,we,se);
    rx_fire(we,se,_t,_dmg);
}
/// The moment the finishing hit uses a state up (user 05.12.2026: "eine kleine Animation"): the body flashes white
/// into the colour of its state and swells for 0.22 s (enemy_draw), a small burst of the state's element breaks off it
/// (spell_fx_burst at its smallest band, with its own soft light), one sound at most every 0.08 s. The body aura of
/// Codex was tried first: drawn for the hero (about 110 px), it covered her on a skeleton.
function rx_trigger_fx(_t,_we,_se) {
    _t.rx_pop=global.round_seconds+.22;_t.rx_pop_el=_se; // end time of the flash (stops with the game when paused)
    spell_fx_burst(_t.x,_t.y-14,22,element_vfx(_se),.25,0);
    if(!variable_global_exists("rx_sfx_t") || abs(global.round_seconds-global.rx_sfx_t)>.08){global.rx_sfx_t=global.round_seconds;fg_sfx("magic_hit");}
}
/// State of an enemy that its whole body shows (user 05.12.2026: "komplett blau ... dass ich sehe, der Mob ist
/// eingefroren"): the element of the spell state, ice while it is frozen in place. -1 none. Monster fields are set
/// in ObjectMonster Create (the draw runs for hundreds of enemies, no existence checks there).
function rx_frozen(_e) {var now=global.round_seconds;return _e.elem_frozen_until>now || (_e.hit_stun>0 && (_e.slow_time>0 || (_e.rx_el==1 && _e.rx_until>now)));}
function rx_status_el(_e) {return rx_frozen(_e) ? 1 : (_e.rx_until>global.round_seconds ? _e.rx_el : -1);}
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
/// The reaction of elements _a and _b at target _t; _base is the damage it scales from.
function rx_fire(_a,_b,_t,_base) {
    var P=rx_pair(_a,_b);if(!is_struct(P) || !instance_exists(_t))return;
    var key=rx_key(_a,_b),duo=variable_struct_exists(global.rx.duo,key),k=duo ? 1.25 : 1,pl=ObjectPlayer; // gift x1.25 (x1.5 until 03.12.2026, user: weaker)
    var dmg=max(4,round((_base*2+pl.player_power*2)*k)),x0=_t.x,y0=_t.y-10,boss=boss_is_actor(_t);
    global.rx.seen[$ key]=true;
    rx_label(x0,y0-30,P.name,_a,_b);run_stats_cast(-4);
    switch(key) {
        case "0_1":spell_field_add(-4,"cx_steam",x0,y0,70*k,max(1,round(dmg*.25)),3,1,{el:-1});break;
        case "0_2":combo_area(x0,y0,80*k,dmg);fxp_impact(x0,y0,1,.6);fx_shock(x0,y0,80*k,3);break;
        case "1_2":combo_area(x0,y0,30,dmg);for(var s=0;s<6;s++){var a=s*60;spell_field_add(-4,"cx_shard",x0,y0,10,max(1,round(dmg*.5)),.5,2,{angle:a,el:-1});}break;
        case "0_3":spell_field_add(-4,"cx_twist",x0,y0,46*k,max(1,round(dmg*.3)),3,0,{el:0,angle:point_direction(pl.x,pl.y,x0,y0)});break;
        case "1_3":spell_field_add(-4,"cx_twist",x0,y0,60*k,max(1,round(dmg*.2)),4,2,{el:1,angle:point_direction(pl.x,pl.y,x0,y0)});break;
        case "2_3":spell_field_add(-4,"cx_cloud",pl.x,pl.y-10,180,max(1,round(dmg*.5)),4*k,3,{el:2});break;
        case "0_4":spell_field_add(-4,"cx_burn",x0,y0,70*k,max(1,round(dmg*.2)),4,1,{el:0});break;
        case "1_4":{var v=spell_targets(x0,y0,90*k);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],dmg*.6,pl,-4);if(!boss_is_actor(v[i]))v[i].hit_stun=max(v[i].hit_stun,1.5);}spell_pillars_add(x0,y0+10,60*k);tech_crest_burst("welle_eis",x0,y0+10,60*k,2,1); // ice crests break out (K46 Bodenwelle)
            break;}
        case "2_4":{var v=spell_targets(x0,y0,120*k);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],dmg*.5,pl,-4);if(!boss_is_actor(v[i]))v[i].hit_stun=max(v[i].hit_stun,1);}fx_shock(x0,y0,120*k,3);tech_fx_add("ring_nova",x0,y0+10,3,1,.55,2,tech_fit("ring_nova",1,120*k),1,0,0);break;} // discharge ring (K46 Nova-Ring)
        case "0_5":{apply_attack_damage(_t,dmg,pl,-4);var b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+max(1,dmg*.15));run_stats_heal(-4,pl.hp-b);fx_heal_motes(pl,pl.hp-b);break;}
        case "1_5":{apply_attack_damage(_t,dmg,pl,-4);var v=spell_targets(x0,y0,260),n=0;for(var i=0;i<array_length(v) && n<3*k;i++)if(v[i]!=_t){apply_attack_damage(v[i],dmg*.7,pl,-4);spell_link(x0,y0,v[i].x,v[i].y-12,5);n++;}break;}
        case "2_5":{var r=combat_view_rect(0);with(ObjectMonster)if(hp>0 && point_in_rectangle(x,y,r.left,r.top,r.right,r.bottom) && ((variable_instance_exists(id,"mark_until") && mark_until>global.round_seconds) || id==_t.id)){apply_attack_damage(id,dmg,pl,-4);chain_segment_add(x-18,y-240,x,y-12,2,true);}break;}
        case "0_6":{apply_attack_damage(_t,dmg,pl,-4);_t.soulburn=true;_t.burn_time=max(_t.burn_time,180);_t.burn_dps=max(_t.burn_dps,dmg*.15);break;}
        case "1_6":{apply_attack_damage(_t,dmg,pl,-4);_t.soulfrost=true;if(!boss)_t.hit_stun=max(_t.hit_stun,1.5);break;}
        case "2_6":{apply_attack_damage(_t,dmg,pl,-4);if(!boss)with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,x0,y0+10)<160){var a=point_direction(x,y,x0,y0+10);knock_vx=lengthdir_x(260,a);knock_vy=lengthdir_y(260,a);}spell_fx_burst(x0,y0,160,4,.4,2);break;}
    }
}
/// Death of an enemy (spell_event_kill): soul burn jumps on, soul frost rises for a moment.
function rx_on_death(_e) {
    if(variable_instance_exists(_e,"soulburn") && _e.soulburn){var n=spell_targets(_e.x,_e.y-10,80);for(var i=0;i<min(3,array_length(n));i++)if(n[i]!=_e){n[i].soulburn=true;n[i].burn_time=max(n[i].burn_time,180);n[i].burn_dps=max(n[i].burn_dps,_e.burn_dps);}}
    if(variable_instance_exists(_e,"soulfrost") && _e.soulfrost && array_length(global.spell_fields)<90)spell_field_add(-4,"cx_ally",_e.x,_e.y,60,max(4,round(ObjectPlayer.weapon.damage)),5,1,{style:"knight",every:.6,el:1});
}
/// Name of a reaction over the enemy. One finisher through a group sets the same reaction off on several enemies side
/// by side: a name that already stands within 90 px and is younger than 0.4 s stands for them all (05.12.2026, the
/// names ran into each other).
function rx_label(_x,_y,_name,_a,_b) {
    var L=global.rx.labels;for(var i=0;i<array_length(L);i++)if(L[i].name==_name+"!" && L[i].age<.4 && point_distance(L[i].x,L[i].y,_x,_y)<90)return;
    if(array_length(L)>=12)array_delete(L,0,1);
    array_push(L,{x:_x,y:_y,name:_name+"!",age:0,c1:element_color(_a,2),c2:element_color(_b,2)});
}
function rx_step(_dt) {var L=global.rx.labels;for(var i=array_length(L)-1;i>=0;i--){L[i].age+=_dt;if(L[i].age>1.2)array_delete(L,i,1);}}
/// Names of the reactions over the enemies (two colours: the elements that met).
function rx_draw() {
    var L=global.rx.labels;if(array_length(L)==0)return;
    draw_set_font(world_font());draw_set_halign(fa_center);draw_set_valign(fa_bottom);
    // The world font has digits and capitals only (combat_feedback world_font): until 05.12.2026 only the first letter of
    // a name showed ("D" of "Dampf!"). Capitals without "!"; the name pops in at twice its size for 0.12 s (whole
    // factors keep the pixel grid; user 05.12.2026: the moment of the reaction must be seen), then rises and fades.
    for(var i=0;i<array_length(L);i++){var l=L[i],a=clamp(1.4-l.age,0,1),yy=round(l.y-l.age*22),sc=l.age<.12 ? 2 : 1,t=string_upper(string_replace_all(l.name,"!",""));
        draw_set_alpha(a*.8);draw_set_color(c_black);draw_text_transformed(round(l.x)+sc,yy+sc,t,sc,sc,0);
        draw_set_alpha(a);draw_set_color(merge_color(l.c1,l.c2,.5+.5*sin(l.age*12)));draw_text_transformed(round(l.x),yy,t,sc,sc,0);}
    draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
/// Fields of the reactions (kinds "cx_steam", "cx_shard", "cx_twist", "cx_cloud"; through combo_field_step / _draw).
function rx_field_step(_f,_dt) {
    var pl=ObjectPlayer;
    switch(_f.kind) {
        case "cx_steam":if(_f.age>=_f.next){_f.next=_f.age+.4;var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],_f.damage,pl,-4);v[i].slow_time=max(v[i].slow_time,30);v[i].slow_factor=min(v[i].slow_factor,boss_is_actor(v[i]) ? .9 : .6);}}return true;
        case "cx_shard":{var ox=_f.x,oy=_f.y;_f.x+=lengthdir_x(340*_dt,_f.angle);_f.y+=lengthdir_y(340*_dt,_f.angle);var v=spell_targets(_f.x,_f.y,14);for(var i=0;i<array_length(v);i++)if(!array_contains(_f.hit_ids,v[i].id)){array_push(_f.hit_ids,v[i].id);apply_attack_damage(v[i],_f.damage,pl,-4);}return true;}
        case "cx_twist":{_f.x+=lengthdir_x(80*_dt,_f.angle);_f.y+=lengthdir_y(80*_dt,_f.angle);if(_f.age>=_f.next){_f.next=_f.age+.25;var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],_f.damage,pl,-4);if(_f.el==1){v[i].slow_time=max(v[i].slow_time,30);v[i].slow_factor=min(v[i].slow_factor,.5);}else v[i].burn_time=max(v[i].burn_time,60);}}return true;}
        case "cx_cloud":{_f.x=lerp(_f.x,pl.x,.1);_f.y=lerp(_f.y,pl.y-10,.1);if(_f.age>=_f.next){_f.next=_f.age+.35;var t=combat_nearest(pl,_f.radius);if(instance_exists(t)){apply_attack_damage(t,_f.damage,pl,-4);chain_segment_add(_f.x,_f.y-150,t.x,t.y-12,2,true);}}return true;}
    }
    return false;
}
function rx_field_draw(_f,_k) {
    switch(_f.kind) {
        case "cx_steam":for(var i=0;i<9;i++){var a=i*40+_f.age*20,r=_f.radius*(.3+.5*((i*3) mod 7)/7),px=_f.x+lengthdir_x(r,a),py=_f.y+lengthdir_y(r*.5,a)-((_f.age*20+i*9) mod 30);draw_set_alpha(.35*_k);draw_set_color(make_color_rgb(225,230,235));draw_circle(px,py,10+(i mod 3)*4,false);}return true;
        case "cx_shard":draw_set_alpha(_k);draw_set_color(make_color_rgb(220,245,255));draw_triangle(_f.x+lengthdir_x(8,_f.angle),_f.y+lengthdir_y(8,_f.angle),_f.x+lengthdir_x(3,_f.angle+120),_f.y+lengthdir_y(3,_f.angle+120),_f.x+lengthdir_x(3,_f.angle-120),_f.y+lengthdir_y(3,_f.angle-120),false);return true;
        case "cx_twist":hzd_tornado(_f.x,_f.y,_f.radius,100,_f.age,0,_k,_f.x*.3,_f.el==1 ? hzd_palette("wind") : vfx_palette(1),hzd_quality(),_f.el==0);return true;
        case "cx_cloud":for(var i=0;i<6;i++){var a=i*60+_f.age*40,cx=_f.x+lengthdir_x(40,a),cy=_f.y-150+lengthdir_y(10,a);draw_set_alpha(.7*_k);draw_set_color(make_color_rgb(50,58,88));draw_circle(cx,cy,22,false);}draw_set_alpha(.2*_k);draw_set_color(c_black);draw_ellipse(_f.x-50,_f.y-12,_f.x+50,_f.y+12,false);return true;
    }
    return false;
}

// ---------------- Fusion (rank 9, two actives of different elements) and duo cards ----------------
/// Offers of the level-up that belong to reactions: a fusion when two actives of different elements stand on rank 9, a
/// gift ("Gabe") for a reaction the build can set off (spell element A, weapon element B). Since 03.12.2026 (user: the
/// duo cards were too strong and too many) a run gets at most one gift; after it no gift is offered any more.
function rx_offers() {
    var out=[];if(spell_legacy())return out;
    var A=global.active_spells;
    for(var i=0;i<array_length(A);i++)for(var j=i+1;j<array_length(A);j++) {
        var a=A[i],b=A[j],ea=rx_spell_element(a.id),eb=rx_spell_element(b.id);
        if(a.level<9 || b.level<9 || ea<0 || eb<0 || ea==eb || variable_struct_exists(a,"fused") || variable_struct_exists(b,"fused"))continue;
        var P=rx_pair(ea,eb);if(!is_struct(P))continue;
        array_push(out,{id:-5,name:"Fusion: "+spell_title(a.id)+" + "+spell_title(b.id),type:"fusion",level:9,fa:a.id,fb:b.id,rname:P.name,rtext:P.text});
    }
    var we=[];for(var k=0;k<3;k++){var nid=combo_prefix()+["_core","_flow","_form3"][k];if(talent_big_reached(nid)){var e=talent_big_active(nid);if(e>=0 && !array_contains(we,e))array_push(we,e);}}
    if(array_length(variable_struct_get_names(global.rx.duo))>0)return out; // one gift per run
    var L=array_concat(global.active_spells,global.passive_spells);
    for(var i=0;i<array_length(L);i++){var es=rx_spell_element(L[i].id);if(es<0)continue;for(var w=0;w<array_length(we);w++){if(we[w]==es)continue;var P=rx_pair(es,we[w]),key=rx_key(es,we[w]);
        if(is_struct(P) && !variable_struct_exists(global.rx.duo,key)){var dup=false;for(var q=0;q<array_length(out);q++)if(out[q].type=="duo" && out[q].key==key)dup=true;if(!dup)array_push(out,{id:-6,name:"Gabe: "+P.name,type:"duo",level:0,key:key,rname:P.name,rtext:P.text});}}}
    return out;
}
/// Taking an offer: the fusion frees the place of the second ability, which goes on casting beside the first.
function rx_take(_o) {
    if(_o.type=="duo"){global.rx.duo[$ _o.key]=true;fg_sfx("spell_upgrade");if(variable_struct_exists(_o,"rname"))feedback_toast_add("Gabe: "+_o.rname,make_color_rgb(255,214,120));return;}
    if(_o.type!="fusion")return;
    var A=global.active_spells,keep=undefined,idx=-1;
    for(var i=0;i<array_length(A);i++){if(A[i].id==_o.fa)keep=A[i];if(A[i].id==_o.fb)idx=i;}
    if(!is_struct(keep) || idx<0)return;
    var partner=A[idx];array_delete(A,idx,1);keep.fused=partner.id;array_push(global.rx.fused,partner);
    fg_sfx("spell_upgrade");feedback_toast_add("Fusion: "+_o.rname,make_color_rgb(255,214,120));
}
/// The fused partners cast on their own clocks (auto_spells_step); their hits set the pair off by themselves.
function rx_fused_step() {
    var F=global.rx.fused,pl=ObjectPlayer;
    for(var i=0;i<array_length(F);i++){var s=F[i];if(s.cooldown_timer>0){s.cooldown_timer--;continue;}var v=spell_values(s.id,s.level);if(!is_struct(v))continue;
        if(ab3_auto(s,s.id,v,pl))continue;var t=auto_spell_target(s.id,v,pl);if(instance_exists(t) || s.id==104)cast_spell(s,t);}
}
/// A hit of a fused ability sets the pair off at once (apply_attack_damage).
function rx_fused_hit(_t,_sid,_dmg) {
    if(array_length(global.rx.fused)==0 || _sid<=0)return;
    var A=global.active_spells;
    for(var i=0;i<array_length(A);i++)if(variable_struct_exists(A[i],"fused") && (A[i].id==_sid || A[i].fused==_sid)) {
        if(variable_instance_exists(_t,"rx_fuse_t") && _t.rx_fuse_t>global.round_seconds)return;
        _t.rx_fuse_t=global.round_seconds+1.5;rx_fire(rx_spell_element(A[i].id),rx_spell_element(A[i].fused),_t,_dmg*.5);return;
    }
}
