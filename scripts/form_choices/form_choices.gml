/// Choice ranks 3, 6 and 9 of the forms and the fusions (K72, user 17.12.2026: "Wahlraenge auf Rang 3, 6 und 9 fuer jede
/// Faehigkeit, die noch keine hat ... je Form zwei Veraenderungen je Wahlrang ... jede Fusion bekommt eigene Wahlraenge").
/// Prefix fmc_. An ability that comes from a form and has no choice ranks of its own (the 20 of before stay, scripts/
/// spell_variants) takes those of its form; the element only tints what it does (the form draws in its element).
/// The changes work at central places, so every ability of a form follows them: fmc_values (spell_v2_values: cooldown,
/// area, range, count, duration), fmc_pv (fm_pv_values of the passive forms), fmc_factor and fmc_hit (apply_attack_damage:
/// damage, bosses, low life, double hits, slowing, healing), fmc_echo_add (fm_cast: the cast again at half damage).
/// A fusion (scripts/reactions) has ranks of its own from 1 to 9: every level-up may offer the next one, each rank makes
/// its reaction 8 % stronger, ranks 3, 6 and 9 are choices (fmc_fusion_defs, read in rx_fire and rx_fused_hit).
/// Keys start with "f_" so they never meet those of the 20 abilities of before. All numbers are first, untested values.
function fmc_config() {
    static c={dmg:1.3,boss:1.4,exec:1.6,exec_below:.35,crit_chance:.2,cd:.8,area:1.3,range:1.35,dur:1.4,p_fast:.75,p_area:1.3,p_cap:1.5,p_push:1.5,
        slow_frames:72,slow_factor:.65,heal_part:.004,heal_gap:.3,echo_delay:.4,echo_damage:.5,
        fus_rank:.08,fus_dmg:1.4,fus_big:1.35,fus_gap:.9,fus_echo:.5,fus_echo_delay:.5,fus_heal:.01,fus_slow_frames:120,fus_slow:.6,fus_slow_r:110,fus_chain:.6,fus_chain_r:160};
    return c;
}
/// Rows of a form: [[key A, name A, text A, key B, name B, text B] for ranks 3, 6, 9]; undefined for ids that are no form.
function fmc_form_defs(_form) {
    static D=undefined;
    if(is_undefined(D)) {
        var DMG="30 % mehr Schaden.",CD="Laedt 20 % schneller.",SLOW="Treffer verlangsamen normale Gegner 1,2 s um 35 %.",HEAL="Jeder Treffer heilt dich ein wenig.";
        var BOSS="40 % mehr Schaden gegen Bosse und Eliten.",EXEC="60 % mehr Schaden gegen normale Gegner unter 35 % Leben.",CRIT="Jeder Treffer trifft mit 20 % Chance doppelt.";
        var AREA="30 % groessere Wirkflaeche.",PFAST="Wirkt 25 % oefter.";
        D={};
        // active forms
        D[$ "401"]=[["f_dmg","Wucht",DMG,"f_cd","Schnellfeuer",CD],["f_n1","Zweites Geschoss","Ein Geschoss mehr je Wurf.","f_slow","Bremsgeschoss",SLOW],
                    ["f_echo","Nachhall","Wirft 0,4 s spaeter noch einmal mit halbem Schaden.","f_boss","Jaeger",BOSS]];
        D[$ "402"]=[["f_area","Weiter Faecher",AREA,"f_dmg","Scharfe Klingen",DMG],["f_n1","Dichter Faecher","Ein Geschoss mehr je Faecher.","f_exec","Gnadenstoss",EXEC],
                    ["f_echo","Doppelfaecher","0,4 s spaeter ein zweiter Faecher mit halbem Schaden.","f_crit","Wunde Stelle",CRIT]];
        D[$ "403"]=[["f_dmg","Brennglas",DMG,"f_range","Langer Strahl","35 % mehr Reichweite."],["f_slow","Bannstrahl",SLOW,"f_area","Breiter Strahl","30 % breiter."],
                    ["f_echo","Zweiter Strahl","0,4 s spaeter ein zweiter Strahl mit halbem Schaden.","f_boss","Durchbohren",BOSS]];
        D[$ "404"]=[["f_n1","Weite Kette","Springt zwei Ziele weiter.","f_dmg","Starke Kette",DMG],["f_cd","Schnelle Kette",CD,"f_slow","Laehmende Kette",SLOW],
                    ["f_echo","Rueckschlag","0,4 s spaeter springt eine zweite Kette mit halbem Schaden.","f_crit","Ueberschlag",CRIT]];
        D[$ "405"]=[["f_area","Grosse Nova","30 % groesserer Ring.","f_cd","Schnelle Nova",CD],["f_slow","Schockring",SLOW,"f_heal","Lebensring",HEAL],
                    ["f_echo","Doppelring","0,4 s spaeter ein zweiter Ring mit halbem Schaden.","f_exec","Ernte",EXEC]];
        D[$ "406"]=[["f_n1","Dichter Regen","Ein Einschlag mehr.","f_area","Breiter Regen","30 % groessere Einschlaege."],["f_dmg","Schwerer Regen",DMG,"f_cd","Haeufiger Regen",CD],
                    ["f_echo","Nachregen","0,4 s spaeter faellt der Regen noch einmal mit halbem Schaden.","f_slow","Lastender Regen",SLOW]];
        D[$ "407"]=[["f_area","Weites Feld","30 % groessere Flaeche.","f_dmg","Starkes Feld",DMG],["f_slow","Zaeher Boden",SLOW,"f_heal","Heilender Boden",HEAL],
                    ["f_dur","Langes Feld","Das Feld bleibt 40 % laenger.","f_exec","Verzehren",EXEC]];
        D[$ "408"]=[["f_dmg","Scharfer Wirbel",DMG,"f_area","Grosser Wirbel","30 % groesser."],["f_dur","Langer Wirbel","Wirbelt 40 % laenger.","f_slow","Sog",SLOW],
                    ["f_echo","Zwillingswirbel","0,4 s spaeter ein zweiter Wirbel mit halbem Schaden.","f_boss","Bohrer",BOSS]];
        D[$ "409"]=[["f_area","Breite Welle","30 % breiter.","f_range","Weite Welle","35 % mehr Reichweite."],["f_dmg","Brecher",DMG,"f_cd","Brandung",CD],
                    ["f_echo","Zweite Welle","0,4 s spaeter eine zweite Welle mit halbem Schaden.","f_crit","Sturzsee",CRIT]];
        D[$ "410"]=[["f_dmg","Starke Wesen",DMG,"f_dur","Ausdauer","Die Wesen bleiben 40 % laenger."],["f_n1","Rudel","Ein Wesen mehr.","f_heal","Lebensband",HEAL],
                    ["f_boss","Alpha",BOSS,"f_exec","Meute",EXEC]];
        // passive forms
        D[$ "501"]=[["f_parea","Weite Aura","30 % groesser.","f_dmg","Gluehende Aura",DMG],["f_pfast","Pulsierende Aura",PFAST,"f_slow","Schwere Luft",SLOW],
                    ["f_heal","Lebensaura",HEAL,"f_exec","Zehrende Aura",EXEC]];
        D[$ "502"]=[["f_pcap","Dicker Schild","Haelt 50 % mehr.","f_pfast","Schnelle Ladung","Laedt 25 % schneller."],["f_parea","Weiter Bruch","Der Bruch trifft 30 % weiter.","f_dmg","Harter Bruch",DMG],
                    ["f_slow","Kaelteschock",SLOW,"f_heal","Nachglut",HEAL]];
        D[$ "503"]=[["f_pfast","Flinker Begleiter","Greift 25 % oefter an.","f_dmg","Starker Begleiter",DMG],["f_parea","Weitsicht","30 % mehr Reichweite.","f_slow","Fesselbiss",SLOW],
                    ["f_boss","Bluthund",BOSS,"f_crit","Kehlbiss",CRIT]];
        D[$ "504"]=[["f_dmg","Harter Schritt",DMG,"f_parea","Breite Spur","30 % breiter."],["f_slow","Klebrige Spur",SLOW,"f_heal","Heilende Spur",HEAL],
                    ["f_exec","Zertreten",EXEC,"f_crit","Stampfen",CRIT]];
        D[$ "505"]=[["f_dmg","Dornenwall",DMG,"f_ppush","Prallwand","Stoesst 50 % weiter zurueck."],["f_pfast","Schneller Wall",PFAST,"f_slow","Zaeher Wall",SLOW],
                    ["f_boss","Bollwerk",BOSS,"f_heal","Lebender Wall",HEAL]];
    }
    var k=string(_form);return variable_struct_exists(D,k) ? D[$ k] : undefined;
}
/// Rows of ability _sid from its form (undefined when it has no form).
function fmc_defs_of(_sid) {return fmc_form_defs(fm_form_of(_sid));}
/// Is change _k in force for ability _sid (its choice rank reached; picked, or the first without a pick)? Read on every
/// hit (apply_attack_damage), so the changes in force are kept per ability for the current frame (fmc_flags).
function fmc_on(_sid,_k) {return _sid>0 && variable_struct_exists(fmc_flags(_sid),_k);}
function fmc_flags(_sid) {
    if(variable_global_exists("fmc_rules_test") && global.fmc_rules_test)return {}; // feature harness: the rule checks of the forms measure without choice ranks (ft_own_pin)
    if(!variable_global_exists("fmc_cache_t") || global.fmc_cache_t!=current_time){global.fmc_cache={};global.fmc_cache_t=current_time;}
    var k=string(_sid)+"_"+string(spell_level(_sid));if(variable_struct_exists(global.fmc_cache,k))return global.fmc_cache[$ k]; // a rank reached in the same frame counts at once
    var out={},D=is_array(spell_variant_defs(_sid,true)) ? undefined : fmc_defs_of(_sid); // the 20 abilities with rows of their own: spell_var
    if(is_array(D)){var lv=spell_level(_sid),key=fmc_variant_key(_sid);for(var r=0;r<3;r++){if(lv<(r+1)*3)break;var row=D[r];out[$ fmc_pick(key,(r+1)*3)=="b" ? row[3] : row[0]]=true;}}
    global.fmc_cache[$ k]=out;return out;
}

// ---------------- Effects of the forms ----------------
/// Values of an active ability after the choice ranks of its form (spell_v2_values).
function fmc_values(_sid,_v) {
    if(!is_struct(_v) || !is_array(fmc_defs_of(_sid)))return _v;
    var C=fmc_config();
    if(fmc_on(_sid,"f_cd"))_v.cooldown=max(18,round(_v.cooldown*C.cd));
    if(fmc_on(_sid,"f_area"))_v.radius*=C.area;
    if(fmc_on(_sid,"f_range")){_v.range*=C.range;_v.chain_range*=C.range;}
    if(fmc_on(_sid,"f_dur"))_v.duration*=C.dur;
    if(fmc_on(_sid,"f_n1") && fm_key(_sid)!="kette")_v.stages+=1;
    return _v;
}
/// More jumps of a chain (fm_cast "kette").
function fmc_chain_extra(_sid) {return fmc_on(_sid,"f_n1") ? 2 : 0;}
/// Values of a passive form after its choice ranks (fm_pv_values; _sid the ability the hero carries).
function fmc_pv(_sid,_v) {
    if(!is_struct(_v) || !is_array(fmc_defs_of(_sid)))return _v;
    var C=fmc_config();
    if(fmc_on(_sid,"f_pfast")){if(variable_struct_exists(_v,"every"))_v.every*=C.p_fast;if(variable_struct_exists(_v,"recharge"))_v.recharge*=C.p_fast;}
    if(fmc_on(_sid,"f_parea")){var ks=["radius","range","width"];for(var i=0;i<3;i++)if(variable_struct_exists(_v,ks[i]))_v[$ ks[i]]*=C.p_area;}
    if(fmc_on(_sid,"f_pcap") && variable_struct_exists(_v,"capacity"))_v.capacity=round(_v.capacity*C.p_cap);
    if(fmc_on(_sid,"f_ppush") && variable_struct_exists(_v,"push"))_v.push*=C.p_push;
    return _v;
}
/// Damage factor of a hit of ability _sid on _t (apply_attack_damage).
function fmc_factor(_sid,_t) {
    if(_sid<=0 || !is_array(fmc_defs_of(_sid)))return 1;
    var C=fmc_config(),f=1,actor=boss_is_actor(_t),elite=elite_is(_t);
    if(fmc_on(_sid,"f_dmg"))f*=C.dmg;
    if(fmc_on(_sid,"f_boss") && (actor || elite))f*=C.boss;
    if(fmc_on(_sid,"f_exec") && !actor && _t.hp<_t.max_hp*C.exec_below)f*=C.exec;
    if(fmc_on(_sid,"f_crit") && random(1)<C.crit_chance)f*=2;
    return f;
}
/// After a hit of ability _sid on _t: slowing and healing of the choice ranks (apply_attack_damage).
function fmc_hit(_sid,_t) {
    if(_sid<=0 || !is_array(fmc_defs_of(_sid)))return;
    var C=fmc_config();
    if(fmc_on(_sid,"f_slow") && instance_exists(_t) && !boss_is_actor(_t) && variable_instance_exists(_t,"slow_time")){_t.slow_time=max(_t.slow_time,C.slow_frames);_t.slow_factor=min(_t.slow_factor,C.slow_factor);}
    if(fmc_on(_sid,"f_heal") && instance_exists(ObjectPlayer)) {
        if(!variable_global_exists("fmc_heal_t") || !is_struct(global.fmc_heal_t))global.fmc_heal_t={};
        var k=string(_sid),now=global.round_seconds;
        if(!variable_struct_exists(global.fmc_heal_t,k) || now-global.fmc_heal_t[$ k]>=C.heal_gap) {
            global.fmc_heal_t[$ k]=now;var pl=ObjectPlayer;
            if(pl.hp>0 && pl.hp<pl.max_hp){var b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+max(1,pl.max_hp*C.heal_part));run_stats_heal(_sid,pl.hp-b);}
        }
    }
}
/// The cast again (f_echo): fm_cast queues it, fmc_step casts it after echo_delay at half damage (fm_cast with _echo).
function fmc_echo_add(_spell,_target,_v) {
    if(!variable_global_exists("fmc_echo") || !is_array(global.fmc_echo))global.fmc_echo=[];
    if(array_length(global.fmc_echo)>=12)return;
    var v={};var ks=variable_struct_get_names(_v);for(var i=0;i<array_length(ks);i++)v[$ ks[i]]=_v[$ ks[i]];
    v.damage=max(1,round(v.damage*fmc_config().echo_damage));
    array_push(global.fmc_echo,{spell:_spell,t:_target,v:v,age:0});
}
/// Every frame (rx_step): queued echoes and the steps of the fusions' extra blasts.
function fmc_step(_dt) {
    if(variable_global_exists("fmc_echo") && is_array(global.fmc_echo)) {
        var E=global.fmc_echo,C=fmc_config();
        for(var i=array_length(E)-1;i>=0;i--){var e=E[i];e.age+=_dt;if(e.age<C.echo_delay)continue;array_delete(E,i,1);
            if(!instance_exists(ObjectPlayer) || ObjectPlayer.hp<=0)continue;
            var t=e.t;if(!instance_exists(t) || t.hp<=0)t=fmc_nearest_foe();
            fm_cast(e.spell,t,e.v,true);}
    }
    if(variable_global_exists("fmc_fx") && is_array(global.fmc_fx)) {
        var F=global.fmc_fx;
        for(var i=array_length(F)-1;i>=0;i--){var f=F[i];f.age+=_dt;if(f.age<f.due)continue;array_delete(F,i,1);
            if(f.kind=="echo"){var tt=instance_exists(f.t) ? f.t : fmc_nearest_foe(f.x,f.y,140);if(instance_exists(tt))rx_fire(f.a,f.b,tt,f.base,{x:f.x,y:f.y+10,echo:true});}}
    }
}
function fmc_nearest_foe(_x=undefined,_y=undefined,_r=99999) {
    if(is_undefined(_x)){if(!instance_exists(ObjectPlayer))return noone;_x=ObjectPlayer.x;_y=ObjectPlayer.y;}
    var best=noone,bd=_r;with(ObjectMonster)if(hp>0){var d=point_distance(x,y,_x,_y);if(d<bd){bd=d;best=id;}}
    return best;
}

// ---------------- Fusions: ranks 1-9 and their choice ranks ----------------
/// Rows of the fusion of reaction pair _key ("a_b"): ranks 3, 6, 9, two changes each, picked from a few kinds that fit
/// the reaction (fields grow, bursts jump, strikes come again). The names read with the name of the reaction.
function fmc_fusion_defs(_key) {
    static D=undefined;
    if(is_undefined(D)) {
        var DMG="Die Reaktion macht 40 % mehr Schaden.",BIG="Die Reaktion wird 35 % groesser.",GAP="Die Fusion zuendet ihre Reaktion an einem Gegner alle 0,9 s statt alle 1,5 s.";
        var ECHO="0,5 s spaeter geht die Reaktion noch einmal mit halbem Schaden los.",HEAL="Jede Reaktion heilt dich um 1 % des Lebens.",SLOW="Normale Gegner um die Reaktion sind 2 s um 40 % langsamer.";
        var CHAIN="Die Reaktion springt auf einen nahen Gegner ueber (60 % Schaden).";
        var R=function(_a,_b,_c,_d,_e,_f){return [_a,_b,_c,_d,_e,_f];};
        // fields and clouds: size and time; bursts: jumps and echoes; strikes: damage and rhythm
        var field=[R("x_big","Ausbreitung",BIG,"x_dmg","Verdichtung",DMG),R("x_slow","Zaeher Grund",SLOW,"x_gap","Takt",GAP),R("x_echo","Nachhall",ECHO,"x_heal","Labsal",HEAL)];
        var burst=[R("x_dmg","Wucht",DMG,"x_big","Weite",BIG),R("x_chain","Ueberspringen",CHAIN,"x_gap","Takt",GAP),R("x_echo","Nachbeben",ECHO,"x_slow","Laehmung",SLOW)];
        var strike=[R("x_gap","Takt",GAP,"x_dmg","Wucht",DMG),R("x_chain","Ueberspringen",CHAIN,"x_heal","Labsal",HEAL),R("x_echo","Doppelschlag",ECHO,"x_big","Weite",BIG)];
        var K=["0_1",field,"0_2",burst,"1_2",burst,"0_3",field,"1_3",field,"2_3",field,"0_4",field,"1_4",burst,"2_4",burst,"0_5",strike,"1_5",strike,"2_5",strike,
            "0_6",strike,"1_6",strike,"2_6",burst,"3_4",field,"3_5",burst,"3_6",field,"4_5",field,"4_6",strike,"5_6",field];
        D={};for(var i=0;i<array_length(K);i+=2)D[$ K[i]]=K[i+1];
    }
    return variable_struct_exists(D,_key) ? D[$ _key] : undefined;
}
/// The fusion entry (global.active_spells) of reaction pair _key, undefined without one.
function fmc_fusion_entry(_key) {
    var A=global.active_spells;
    for(var i=0;i<array_length(A);i++)if(variable_struct_exists(A[i],"fused")){var ea=rx_spell_element(A[i].id),eb=rx_spell_element(A[i].fused);if(ea>=0 && eb>=0 && rx_key(ea,eb)==_key)return A[i];}
    return undefined;
}
function fmc_fusion_rank(_key) {var e=fmc_fusion_entry(_key);return is_struct(e) ? (variable_struct_exists(e,"frank") ? e.frank : 1) : 0;}
/// Is change _k of the fusion of pair _key in force? Picks are kept as "x<key>" in global.spell_variant.
function fmc_fus_on(_key,_k) {
    var D=fmc_fusion_defs(_key);if(!is_array(D))return false;var rk=fmc_fusion_rank(_key);if(rk<3)return false;
    for(var r=0;r<3;r++){var row=D[r];if(row[0]!=_k && row[3]!=_k)continue;if(rk<(r+1)*3)continue;
        var pk=fmc_pick("x"+_key,(r+1)*3);if(pk=="b" ? row[3]==_k : row[0]==_k)return true;}
    return false;
}
/// Damage factor of a reaction of pair _key from its fusion: 8 % per rank above 1 and "x_dmg".
function fmc_fus_factor(_key) {var rk=fmc_fusion_rank(_key);if(rk<=0)return 1;var C=fmc_config();return (1+C.fus_rank*(rk-1))*(fmc_fus_on(_key,"x_dmg") ? C.fus_dmg : 1);}
function fmc_fus_size(_key) {return fmc_fus_on(_key,"x_big") ? fmc_config().fus_big : 1;}
function fmc_fus_gap(_key) {return fmc_fus_on(_key,"x_gap") ? fmc_config().fus_gap : RX_SPELL_GAP;}
/// After a reaction of pair _key went off at x0, y0 (rx_fire): healing, slowing, the jump and the echo of its fusion.
function fmc_fus_after(_key,_a,_b,_t,_base,_x0,_y0,_echo) {
    if(fmc_fusion_rank(_key)<3)return;
    var C=fmc_config(),pl=ObjectPlayer;
    if(fmc_fus_on(_key,"x_heal") && instance_exists(pl) && pl.hp>0 && pl.hp<pl.max_hp){var b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+pl.max_hp*C.fus_heal);run_stats_heal(-4,pl.hp-b);fx_heal_motes(pl,pl.hp-b);}
    if(fmc_fus_on(_key,"x_slow"))with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,_x0,_y0+10)<C.fus_slow_r){slow_time=max(slow_time,C.fus_slow_frames);slow_factor=min(slow_factor,C.fus_slow);}
    if(_echo)return; // an echo or a jump makes no further ones
    if(!variable_global_exists("fmc_fx") || !is_array(global.fmc_fx))global.fmc_fx=[];
    if(array_length(global.fmc_fx)>=24)return;
    if(fmc_fus_on(_key,"x_echo"))array_push(global.fmc_fx,{kind:"echo",a:_a,b:_b,t:_t,x:_x0,y:_y0,base:_base*C.fus_echo,age:0,due:C.fus_echo_delay});
    if(fmc_fus_on(_key,"x_chain")){var n=noone,bd=C.fus_chain_r;with(ObjectMonster)if(hp>0 && id!=_t){var d=point_distance(x,y,_x0,_y0+10);if(d<bd){bd=d;n=id;}}
        if(instance_exists(n)){spell_link(_x0,_y0,n.x,n.y-12,element_vfx(_b));array_push(global.fmc_fx,{kind:"echo",a:_a,b:_b,t:n,x:n.x,y:n.y-10,base:_base*C.fus_chain,age:0,due:.12});}}
}
/// Level-up card of the next rank of each fusion (spell_choices_v2); at ranks 3, 6 and 9 its two changes follow.
function fmc_fusion_offers() {
    var out=[],A=global.active_spells;
    for(var i=0;i<array_length(A);i++){var e=A[i];if(!variable_struct_exists(e,"fused"))continue;
        var ea=rx_spell_element(e.id),eb=rx_spell_element(e.fused);if(ea<0 || eb<0 || ea==eb)continue;
        var key=rx_key(ea,eb),P=rx_pair(ea,eb),rk=variable_struct_exists(e,"frank") ? e.frank : 1;if(!is_struct(P) || rk>=9)continue;
        var o={id:e.id,name:"Fusion: "+P.name,type:"fusionrank",level:rk,fa:e.id,fb:e.fused,fkey:key,rname:P.name,rtext:P.text};
        if(spell_variant_rank(rk+1)){var D=fmc_fusion_defs(key);if(is_array(D)){var row=D[(rk+1) div 3-1];o.variants=[];
            for(var v=0;v<2;v++)array_push(o.variants,{id:e.id,name:row[v*3+1],type:"fusionrank",level:rk,rank:rk+1,variant:v==0 ? "a" : "b",vtext:row[v*3+2],vkey:row[v*3],vrow:row,fa:e.id,fb:e.fused,fkey:key,rname:P.name});}}
        array_push(out,o);}
    return out;
}
/// A fusion rank card was taken (ObjectController Step): the rank rises, a choice is kept.
function fmc_fusion_take(_o) {
    var e=fmc_fusion_entry(_o.fkey);if(!is_struct(e))return;
    e.frank=min(9,(variable_struct_exists(e,"frank") ? e.frank : 1)+1);
    if(variable_struct_exists(_o,"variant"))fmc_set("x"+_o.fkey,_o.rank,_o.variant);
    fg_sfx("spell_upgrade");
}
/// Picks of the choice ranks by key: an ability with rows of its own keeps them under its id, one that takes the rows of
/// its form under "f<form>" (so a pick stays when an element turns the form into another ability), a fusion under
/// "x<pair>" (spell_variant_pick and spell_variant_set read and write through these).
function fmc_variant_key(_sid) {
    if(is_string(_sid))return _sid;
    if(is_array(spell_variant_defs(_sid,true)))return string(_sid);
    var f=fm_form_of(_sid);return is_array(fmc_form_defs(f)) ? "f"+string(f) : string(_sid);
}
function fmc_pick(_key,_rank) {
    if(!variable_global_exists("spell_variant") || !is_struct(global.spell_variant))return "";
    var e=global.spell_variant[$ _key];return is_array(e) ? e[clamp(_rank div 3-1,0,2)] : "";
}
function fmc_set(_key,_rank,_ab) {
    if(!variable_global_exists("spell_variant") || !is_struct(global.spell_variant))spell_variant_reset();
    var e=global.spell_variant[$ _key];if(!is_array(e))e=["","",""];
    e[clamp(_rank div 3-1,0,2)]=_ab;global.spell_variant[$ _key]=e;global.fmc_cache_t=-1; // the changes in force are read again
}
/// Details of a fusion rank card (level-up, spell_choices_draw): its reaction, the rank, what a rank gives, the choices made.
function fmc_fusion_card_draw(_e,_x,_y,_w,_h) {
    var tw=_w-48,yy=_y+20,ks=string_split(_e.fkey,"_"),D=fmc_fusion_defs(_e.fkey);
    mv3_rect(_x+20,yy,58,58,make_color_rgb(250,244,228));mv3_line_rect(_x+20,yy,58,58,mv3_col("gold"));spell_fusion_pair_icon(_e.fa,_e.fb,_x+25,yy+5,48);
    mv3_text(_x+92,yy+2,"Fusion: "+_e.rname,mv3_col("ink"),1.35);
    mv3_text(_x+92,yy+34,"Rang "+string(_e.level)+" -> "+string(_e.level+1)+" / 9",mv3_col("ink"),.95);
    yy+=70;mv3_rx_equation(real(ks[0]),real(ks[1]),_x+24,yy,mv3_col("ink"),.95);yy+=34;
    var s=_e.rtext+"\n\nJeder Rang macht die Reaktion 8 % staerker. Auf Rang 3, 6 und 9 waehlst du eine von zwei Veraenderungen.";
    if(is_array(D))for(var r=3;r<=9;r+=3){if(_e.level<r)break;var row=D[r div 3-1],b=fmc_pick("x"+_e.fkey,r)=="b";s+="\nRang "+string(r)+": "+(b ? row[4] : row[1]);}
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(mv3_col("ink"));ui_text_ext(_x+24,yy,s,19,tw/.95,.95);
}
