/// Choice ranks 3, 6 and 9 (user order 02.12.2026): on each the card offers two changes of the ability; the pick holds for
/// the run. Rank 6 stays the big step and rank 9 the Haki stage, the pick sets their form; the other ranks raise values.
/// Without a pick (bots, tests, test room) the first change counts: that is the behaviour before 02.12.2026.
/// Draft and wording: docs/Design/Progression & Builds.md, "Faehigkeiten, Wahlraenge und Kombo-Ladungen".
/// Row per choice rank: [key A, title A, text A, key B, title B, text B]. UI texts without umlauts.
function spell_variant_defs(_sid) {
    static D=undefined;
    if(is_undefined(D)) {
        D={};
        // actives (pool since 28.11.)
        D[$ "101"]=[["ground","Glutboden","Die Explosion laesst 3 s brennenden Boden zurueck.","twins","Zwillinge","Zwei kleinere Kugeln auf die zwei dichtesten Gruppen."],
                    ["pierce","Durchschlag","Fliegt durch alle Gegner und explodiert am Ziel riesig.","meteor","Meteor","Faellt vom Himmel: groesster Radius, normale Gegner taumeln."],
                    ["core","Glutkern","Nach der Explosion springen drei kleine Kugeln zu nahen Gruppen.","sun","Kleine Sonne","Die Kugel bleibt 3 s als Sonne stehen, zieht Gegner an und brennt sie."]];
        D[$ "103"]=[["fork","Gabelung","Jeder Sprung teilt sich einmal: mehr Ziele, weniger Schaden je Ziel.","ladder","Leiter","Springt zuerst auf brennende, verlangsamte oder markierte Gegner und trifft sie doppelt."],
                    ["net","Sturmnetz","Etwa 30 Ziele, doppelte Sprungweite, an jedem Ziel ein Flaechentreffer.","cell","Gewitterzelle","Eine Wolke ueber der dichtesten Gruppe wirft 4 s lang Blitze."],
                    ["ball","Kugelblitz","Am letzten Ziel entsteht ein Kugelblitz, der 3 s zum naechsten Pulk rollt.","sky","Himmelsschlag","Jeder dritte Kettenblitz endet in einer grossen Blitzsaeule."]];
        D[$ "104"]=[["shards","Splitter","Eingefrorene zerspringen beim Tod und treffen ihre Nachbarn.","shock","Schockwelle","Stoesst weit zurueck statt einzufrieren."],
                    ["age","Eiszeit","Der Ring reicht etwa ueber das halbe Bild.","prison","Eisgefaengnis","Kleiner Ring, aber normale Gegner 3 s und Eliten 1,5 s eingefroren."],
                    ["perma","Permafrost","Der Boden bleibt 4 s gefroren, alles darin ist langsam.","pillars","Eissaeulen","Sechs Saeulen bleiben 5 s als Waende stehen."]];
        D[$ "113"]=[["shower","Schauer","Doppelt so viele Splitter, halb so stark.","comet","Komet","Ein grosser Einschlag statt vieler kleiner."],
                    ["sky","Himmelszelt","Die Splitter fallen auf die Gegner im ganzen Bild.","ring","Sternenkreis","Die Splitter fallen als Ring um dich; wer hindurchlaeuft, wird getroffen."],
                    ["rain","Sternenregen","Das Muster faellt 5 s lang immer wieder.","polar","Polarstern","Ein Stern bleibt 6 s ueber dir und schiesst auf das staerkste Ziel."]];
        D[$ "114"]=[["implode","Implosion","Zum Schluss eine Explosion in der Mitte.","curse","Fluch","Gegner im Sog nehmen 20 % mehr Schaden von allem."],
                    ["maw","Schlund","Der Brunnen wird doppelt so gross.","pair","Zwillingsbrunnen","Zwei Brunnen, zwischen ihnen ein Strahl."],
                    ["hole","Schwarzes Loch","Verschlingt normale Gegner unter 25 % Leben.","repel","Gegenpol","Zum Schluss schleudert er alle nach aussen, sie taumeln 1 s."]];
        D[$ "118"]=[["mark","Markierung","Getroffene sind 4 s markiert und nehmen 15 % mehr Schaden von allem.","echo","Echo","Die Saeule schlaegt 1 s spaeter noch einmal ein."],
                    ["wrath","Sonnenzorn","Die Saeule wird viel groesser und staerker.","wander","Wandernde Saeule","Die Saeule zieht 3 s eine Linie durch den Pulk."],
                    ["doom","Juengstes Gericht","Nach dem Einschlag fallen kleine Saeulen auf die fuenf staerksten Gegner im Bild.","holy","Heiliger Boden","Um die Saeule ein Lichtkreis, der dich 4 s heilt, solange du darin stehst."]];
        // passives (survival)
        D[$ "301"]=[["calm","Ruhe","Dreifache Heilung schon nach 2,5 s ohne Schaden.","battle","Kampfheilung","Immer 50 % mehr Heilung, aber nie dreifach."],
                    ["over","Ueberfluss","Heilung ueber volles Leben wird Schild (bis 20 % des Lebens).","motes","Partikelheilung","Jeder eingesammelte Partikel heilt ein wenig."],
                    ["tough","Zaehigkeit","Unter 30 % Leben doppelte Heilung.","spring","Lebensquelle","Alle 20 s entsteht unter dir eine Quelle, die 4 s stark heilt."]];
        D[$ "302"]=[["quick","Schneller Kristall","Laedt nach 4 statt 7 s.","burst","Grosser Bruch","Die Explosion ist doppelt so gross."],
                    ["hail","Splitterhagel","Die Explosion schiesst Splitter weit hinaus.","layers","Zwei Schichten","Zwei Schichten, jede explodiert."],
                    ["rain","Kristallregen","Solange er haelt, fallen alle 2 s Splitter auf nahe Gegner.","body","Kristallkoerper","Zerbricht er, bist du 1,5 s unverwundbar."]];
        D[$ "303"]=[["quick","Schnell","Laedt nach 6 statt 10 s.","roots","Tiefe Wurzeln","Halber Schild, doppelte Heilung."],
                    ["thorns","Dornenschild","Nimmt der Schild einen Treffer, nehmen Gegner in deiner Naehe Schaden.","weaken","Schwaechung","Zerbricht er, machen nahe Gegner 3 s 30 % weniger Schaden."],
                    ["phoenix","Phoenixschild","Zerbricht er, lodert 3 s ein Feuerkreis um dich.","combo","Kombo-Schild","Jeder Kombo-Abschluss laedt ihn sofort wieder."]];
        D[$ "304"]=[["wide","Weite Kaelte","Groesserer Kreis.","trail","Frostfaehrte","Deine Rolle hinterlaesst ein Eisfeld."],
                    ["freeze","Einfrieren","Der Frostpuls friert normale Gegner 1 s ein.","armor","Eispanzer","Je verlangsamtem Gegner in der Naehe 2 % weniger Schaden (hoechstens 20 %)."],
                    ["storm","Schneesturm","Die Kaelte schadet laufend.","chain","Kaeltekette","Verlangsamte verlangsamen ihre Nachbarn."]];
        D[$ "305"]=[["guard","Hueter","Bleibt bei dir und stoesst zurueck, wer zu nahe kommt.","double","Doppelsturm","Zwei Sturmlaeufe nacheinander."],
                    ["herd","Herde","Ein zweiter Hirsch.","thorns","Dornenfaehrte","Der Sturmlauf laesst Ranken zurueck, die festhalten."],
                    ["great","Grosser Hirsch","Sturmlauf durch das ganze Bild.","pact","Geisterpakt","Steht er neben dir, nimmst du 20 % weniger Schaden."]];
        D[$ "306"]=[["care","Fuersorge","Heilt doppelt unter 40 % Leben.","fight","Kampffee","Schiesst immer, heilt halb so oft."],
                    ["second","Zweite Fee","Eine zweite Fee begleitet dich.","shield","Lichtschild","Gibt alle 15 s einen Schild."],
                    ["circle","Lichtkreis","Jede Heilung hinterlaesst 3 s einen Kreis, in dem Gegner langsamer sind.","band","Sternenband","Ein Lichtstrahl zwischen ihr und dir trifft alles, was ihn kreuzt."]];
        // new abilities of 02.12.2026 (scripts/abilities_v3)
        D[$ "119"]=[["wide","Weiter Kreis","Grosser, langsamer Kreis.","tight","Enger Kreis","Dicht und schnell, fuer den Nahkampf."],
                    ["boomerang","Bumerang","Der Kombo-Abschluss wirft die Klingen durchs halbe Bild und zurueck.","catcher","Geschossfaenger","Die Klingen zerstoeren Geschosse normaler Gegner."],
                    ["twister","Wirbelsturm","Jeder dritte Kombo-Abschluss macht aus ihnen einen Tornado, der 3 s durch die Gegner zieht.","veil","Schleier","Bei jeder Rolle ziehen die Klingen eine Schneise hinter dir her."]];
        D[$ "120"]=[["after","Nachbeben","Der Boden bricht 0,6 s spaeter ein zweites Mal.","stone","Steinhaut","Nach der Rolle 2 s 25 % weniger Schaden."],
                    ["trench","Graben","Erdstacheln stehen 3 s auf der Strecke.","crater","Einschlag","Am Ende der Rolle ein grosser Krater."],
                    ["quake","Erdbeben","Jede dritte Rolle laesst alle normalen Gegner im Bild 1 s taumeln.","fist","Golemfaust","Wo du losgerollt bist, schlaegt eine Steinfaust ein und trifft deine Verfolger."]];
        D[$ "121"]=[["hunger","Hunger","Schon bei 8 Seelen.","thread","Lebensfaden","Jede Seele heilt ein wenig."],
                    ["three","Drei Schwaerme","Der Schwarm teilt sich auf drei Ziele.","shield","Seelenschild","Jede Seele gibt einen Punkt Schild (hoechstens 30)."],
                    ["curse","Fluchkreis","Wo der Schwarm einschlaegt, nehmen Gegner 5 s 20 % mehr Schaden.","raise","Totenruf","Eine getoetete Elite kaempft 8 s als Geist fuer dich."]];
        D[$ "122"]=[["fuse","Zuendschnur","Die Spur explodiert, wenn sie erlischt.","veil","Hitzeschleier","Auf deiner eigenen Spur bist du 15 % schneller."],
                    ["wall","Flammenwand","Die Spur steigt als Feuerwand auf, Gegner darin werden langsam.","circle","Feuerkreis","Schliesst du mit der Spur einen Kreis, brennt die ganze Flaeche darin."],
                    ["feathers","Phoenixfedern","Aus der Spur steigen Feuervoegel auf nahe Gegner.","inferno","Inferno","Nach 4 s Laufen ohne Halt entzuendet sich die ganze Spur auf einmal."]];
        D[$ "123"]=[["tip","Frostspitze","Jeder Getroffene ist danach verlangsamt.","return","Rueckkehr","Die Lanze fliegt zu dir zurueck und trifft erneut."],
                    ["glacier","Gletscher","Die Lanze laesst eine Eisspur zurueck, die verlangsamt.","trident","Dreizack","Drei Lanzen im Faecher."],
                    ["shatter","Zersplittern","Wen sie toetet, zerspringt in Splitter, die weiterfliegen.","wall","Eiswand","Die Lanze bleibt am Ende 4 s als Eiswand stehen."]];
        D[$ "124"]=[["two","Zwei Pfaehle","Zwei gleichzeitig, zwischen ihnen ein Blitzbogen.","overload","Ueberladung","Nahe am Pfahl springen deine Auto-Hits auf ein zweites Ziel."],
                    ["fence","Blitzzaun","Boegen zwischen allen Pfaehlen und dir.","dome","Donnerkuppel","Wer in die Kuppel um den Pfahl laeuft, ist 1 s gelaehmt."],
                    ["column","Gewittersaeule","Der Pfahl endet mit einem grossen Einschlag.","magnet","Magnetpfahl","Zieht normale Gegner und Partikel an."]];
        D[$ "307"]=[["counter","Konter","Nach perfektem Ausweichen 2 s 30 % mehr Schaden.","image","Nachbild","Ein Nachbild bleibt 2 s stehen und zieht normale Gegner auf sich."],
                    ["rift","Zeitriss","Perfektes Ausweichen verlangsamt 1 s alle normalen Gegner und Eliten.","double","Zweite Rolle","Du kannst zweimal hintereinander rollen."],
                    ["strike","Gegenschlag","Perfektes Ausweichen gibt eine Kombo-Ladung.","phantom","Phantom","Perfektes Ausweichen macht dich 1,5 s unverwundbar."]];
        D[$ "308"]=[["sharp","Spitze Dornen","Doppelter Schaden.","far","Weiter Stoss","Doppelter Rueckstoss, sie taumeln."],
                    ["vines","Ranken","Wer dich beruehrt, haengt 1,5 s fest.","poison","Gift","Gift ueber 4 s, springt beim Tod ueber."],
                    ["wave","Dornenwelle","Alle 8 s eine Dornenwelle um dich.","mirror","Spiegeldornen","Geschosse normaler Gegner, die dich treffen, fliegen als Dornen zurueck."]];
        D[$ "309"]=[["deep","Tiefer Atem","Bis zu 12 Gegner zaehlen.","wind","Zweiter Wind","Jeder Kombo-Abschluss gibt 2 s 15 % mehr Lauftempo."],
                    ["blood","Blutrausch","Unter 50 % Leben doppelte Heilung.","calm","Ruhiger Atem","Jeder Kombo-Abschluss macht die Rolle 0,5 s frueher bereit."],
                    ["cry","Kampfschrei","Der Kombo-Abschluss stoesst nahe Gegner zurueck.","flawless","Makelloser Atem","Solange du Makellos-Ladungen hast, heilt jeder Abschluss doppelt."]];
        D[$ "310"]=[["quick","Schnell fest","Wirkt schon nach 0,3 s.","wander","Wanderndes Bollwerk","Die halbe Wirkung auch im Gehen."],
                    ["wall","Wall","Solange du stehst, prallen Geschosse normaler Gegner ab.","ground","Erdung","Stehen heilt laufend."],
                    ["rock","Fels","Nach 3 s Stehen stoesst eine Erdwelle alle nahen Gegner weg.","burst","Ausbruch","Laeufst du nach mindestens 1 s Stehen los, rollt eine Erdwelle in Laufrichtung."]];
        D[$ "311"]=[["bark","Dicke Rinde","Doppeltes Leben.","thornbark","Dornenrinde","Wer ihn schlaegt, nimmt Schaden."],
                    ["second","Zweiter Golem","Ein zweiter Golem auf der anderen Seite.","stones","Steinregen","Faellt er, zerbricht er in Steine, die Gegner treffen."],
                    ["ancient","Uralter Golem","Gross; Wurzeln halten Gegner um ihn fest.","throw","Felswurf","Wirft alle 5 s einen Felsen auf die dichteste Gruppe."]];
        D[$ "312"]=[["early","Frueher Alarm","Schon unter 50 % Leben.","adrenaline","Adrenalin","Beim Eintreten 1,5 s unverwundbar (hoechstens alle 30 s)."],
                    ["air","Zweite Luft","Beim Eintreten heilt dich 15 % (hoechstens alle 60 s).","frenzy","Raserei","30 % mehr Schaden."],
                    ["spark","Letzter Funke","Beim Eintreten eine Flammenexplosion, normale Gegner fliehen 2 s.","honor","Blut und Ehre","In Notwehr gibt jeder Kombo-Abschluss zwei Ladungen."]];
    }
    var k=string(_sid);return variable_struct_exists(D,k) ? D[$ k] : undefined;
}
function spell_variant_rank(_level) {return _level==3 || _level==6 || _level==9;}
function spell_variant_reset() {global.spell_variant={};}
/// "a", "b" or "" (no pick yet) for ability _sid at choice rank _rank (3, 6 or 9).
function spell_variant_pick(_sid,_rank) {
    if(!variable_global_exists("spell_variant") || !is_struct(global.spell_variant))return "";
    var e=global.spell_variant[$ string(_sid)];return is_array(e) ? e[clamp(_rank div 3-1,0,2)] : "";
}
function spell_variant_set(_sid,_rank,_ab) {
    if(!variable_global_exists("spell_variant") || !is_struct(global.spell_variant))spell_variant_reset();
    var k=string(_sid),e=global.spell_variant[$ k];if(!is_array(e))e=["","",""];
    e[clamp(_rank div 3-1,0,2)]=_ab;global.spell_variant[$ k]=e;
}
/// True when ability _sid has reached the choice rank of change _k and that change is the one in force (picked, or the
/// first one without a pick). Never in the legacy mode.
function spell_var(_sid,_k) {
    if(spell_legacy())return false;
    var defs=spell_variant_defs(_sid);if(!is_array(defs))return false;
    var lv=spell_level(_sid);
    for(var r=0;r<3;r++) {
        var row=defs[r];if(row[0]!=_k && row[3]!=_k)continue;
        if(lv<(r+1)*3)return false;
        return spell_variant_pick(_sid,(r+1)*3)=="b" ? row[3]==_k : row[0]==_k;
    }
    return false;
}
/// Title of the change in force at choice rank _rank ("" below it).
function spell_variant_title(_sid,_rank) {
    var defs=spell_variant_defs(_sid);if(!is_array(defs) || spell_level(_sid)<_rank)return "";
    var row=defs[clamp(_rank div 3-1,0,2)];return spell_variant_pick(_sid,_rank)=="b" ? row[4] : row[1];
}
/// The two cards of a choice rank: replaces the offer in the level-up window after the ability card was taken.
function spell_variant_options(_sid,_rank,_type) {
    var defs=spell_variant_defs(_sid);if(!is_array(defs))return undefined;
    var row=defs[clamp(_rank div 3-1,0,2)],out=[];
    for(var i=0;i<2;i++)array_push(out,{id:_sid,name:row[i*3+1],type:_type,level:_rank-1,rank:_rank,variant:i==0 ? "a" : "b",vtext:row[i*3+2],vkey:row[i*3]});
    return out;
}

// ---------------- Effects of the choice ranks of the six active abilities ----------------
global.spell_pillars=[];
/// A small field of a choice rank (burning ground, frost ground, storm cell, ball lightning, holy ground, little sun):
/// one more entry in global.spell_fields, stepped by spell_v2_step and drawn by spell_v2_draw. child: casts no choice
/// rank effects of its own.
function spell_field_add(_sid,_kind,_x,_y,_radius,_damage,_duration,_element,_extra=undefined) {
    if(!variable_global_exists("spell_fields") || array_length(global.spell_fields)>=96)return undefined;
    var f={sid:_sid,level:max(1,spell_level(_sid)),kind:_kind,element:_element,x:_x,y:_y,sx:_x,sy:_y,ex:_x,ey:_y,age:0,next:0,ticks:0,
        radius:_radius,damage:_damage,duration:_duration,count:1,angle:0,hit_ids:[],return_done:false,gap:.35,child:true};
    if(is_struct(_extra)){var ks=variable_struct_get_names(_extra);for(var i=0;i<array_length(ks);i++)f[$ ks[i]]=_extra[$ ks[i]];}
    array_push(global.spell_fields,f);return f;
}
/// Extra damage a target takes while marked by Sonnenurteil (+15 %) or held in the curse of the gravity well (+20 %).
function spell_mark_factor(_t) {
    var f=1,s=variable_global_exists("round_seconds") ? global.round_seconds : 0;
    if(variable_instance_exists(_t,"mark_until") && _t.mark_until>s)f*=1.15;
    if(variable_instance_exists(_t,"curse_until") && _t.curse_until>s)f*=1.2;
    return f;
}
function spell_status_on(_t) {return _t.burn_time>0 || _t.slow_time>0 || (variable_instance_exists(_t,"hit_stun") && _t.hit_stun>0) || (variable_instance_exists(_t,"mark_until") && _t.mark_until>global.round_seconds);}
/// Damage factor a boss takes from the rank-6 alternative of an ability (bosses take no extra from the big step, 01.12.).
function spell_variant_boss_factor(_sid) {if(ab3_is(_sid) && spell_level(_sid)>=6)return 1/1.4;return (_sid==101 && spell_var(101,"meteor")) ? 1/1.5 : 1;}
/// A second group for the twin fireballs: the nearest enemy in range that stands clear of the first explosion.
function spell_second_target(_first,_radius,_range) {
    var pl=ObjectPlayer,best=noone,bd=_range;
    with(ObjectMonster)if(hp>0 && point_distance(x,y,_first.x,_first.y)>_radius*1.5){var d=point_distance(x,y,pl.x,pl.y);if(d<bd && combat_target_visible(id)){bd=d;best=id;}}
    return instance_exists(best) ? best : _first;
}
/// Fireball, after its explosion: burning ground, three small balls or a little sun.
function spell_fireball_variants(_x,_y,_radius,_damage) {
    if(spell_legacy() || spell_level(101)<3)return;
    if(spell_var(101,"ground"))spell_field_add(101,"field",_x,_y,_radius*.7,max(1,round(_damage*.2)),3,1);
    if(spell_var(101,"core")) {
        var pts=[],c=spell_targets(_x,_y,_radius*2.6);
        for(var i=0;i<array_length(c) && array_length(pts)<3;i++){var e=c[i];if(point_distance(e.x,e.y-10,_x,_y)>_radius*.6)array_push(pts,{x:e.x,y:e.y-10});}
        if(array_length(pts)>0)spell_field_add(101,"meteor",_x,_y,_radius*.45,max(1,round(_damage*.5)),.35+array_length(pts)*.15,1,{points:pts,count:array_length(pts),gap:.15});
    }
    if(spell_var(101,"sun"))spell_field_add(101,"gravity",_x,_y,_radius*.8,max(1,round(_damage*.25)),3,1,{sun:true});
}
/// One strike of the storm cell: the ladder doubles it on a target with a status, the fork splits it once.
function spell_lightning_strike(_e,_damage,_from_x,_from_y) {
    if(!instance_exists(_e) || _e.hp<=0)return;
    var dmg=_damage*((spell_var(103,"ladder") && spell_status_on(_e)) ? 2 : 1);
    apply_attack_damage(_e,dmg,ObjectPlayer,103);_e.shock_time=max(_e.shock_time,round(GetSpellData(103).shock_time));
    chain_segment_add(_from_x,_from_y,_e.x,_e.y-12,vfx_spell_band(103),true);impact_add(_e.x,_e.y-12,"lightning");
    light_own(_e.x,_e.y-12,130,style_ramp(3)[1],.5,.2);
    if(spell_var(103,"fork")){var n=spell_targets(_e.x,_e.y-12,90);for(var i=0;i<array_length(n);i++)if(n[i]!=_e){apply_attack_damage(n[i],dmg*.5,ObjectPlayer,103);chain_segment_add(_e.x,_e.y-12,n[i].x,n[i].y-12,1);break;}}
}
/// After a lightning cast (chain or storm cell): a ball lightning at the end, every third cast a column from the sky.
function spell_lightning_after(_x,_y,_target,_damage) {
    if(spell_var(103,"ball"))spell_field_add(103,"orb",_x,_y,60,max(1,round(_damage*.5)),3,3);
    if(spell_var(103,"sky")) {
        if(!variable_global_exists("sky_strikes"))global.sky_strikes=0;
        global.sky_strikes++;
        var tx=instance_exists(_target) ? _target.x : _x,ty=instance_exists(_target) ? _target.y-10 : _y;
        if(global.sky_strikes mod 3==0) {
            spell_v2_area(tx,ty,120,round(_damage*2.5),103,spell_level(103));
            chain_segment_add(tx-30,ty-280,tx,ty,2,true);chain_segment_add(tx+18,ty-260,tx,ty,2,true);spell_fx_burst(tx,ty,120,3,.45,2);spell_impact_light(tx,ty,120,3,2,true);fg_sfx("lightning");
        }
    }
}
/// Frost nova of a choice rank: freeze or push, shards on death, frozen ground, ice pillars.
function spell_nova_variants(_pl,_radius,_damage,_freeze) {
    var shock=spell_var(104,"shock"),prison=spell_var(104,"prison"),shards=spell_var(104,"shards");
    var victims=spell_targets(_pl.x,_pl.y-10,_radius);
    for(var i=0;i<array_length(victims);i++) {
        var e=victims[i];if(!instance_exists(e) || boss_is_actor(e))continue;
        if(shock){var a=point_direction(_pl.x,_pl.y,e.x,e.y);e.knock_vx=lengthdir_x(320,a);e.knock_vy=lengthdir_y(320,a);e.hit_stun=max(e.hit_stun,.25);}
        else e.hit_stun=max(e.hit_stun,prison ? (elite_is(e) ? 1.5 : 3) : _freeze);
        if(shards){e.shatter_until=global.round_seconds+max(e.hit_stun,.8)+.3;e.shatter_dmg=max(1,round(_damage*.5));}
    }
    if(spell_var(104,"perma"))spell_field_add(104,"frost",_pl.x,_pl.y-10,_radius*.8,max(1,round(_damage*.1)),4,2);
    if(spell_var(104,"pillars"))spell_pillars_add(_pl.x,_pl.y,max(70,_radius*.7));
}
/// A frozen enemy of the nova bursts into shards when it dies (Monster Step, death).
function spell_shatter(_e) {
    var ss=variable_instance_exists(_e,"shatter_sid") ? _e.shatter_sid : 104;
    spell_v2_area(_e.x,_e.y-10,62,_e.shatter_dmg,ss,max(1,spell_level(ss)));spell_fx_burst(_e.x,_e.y-10,62,2,.35,1);fxp_impact(_e.x,_e.y-10,2,.35);
}
function spell_pillars_add(_x,_y,_r) {
    for(var i=0;i<6;i++){var a=i*60+15;array_push(global.spell_pillars,{x:_x+lengthdir_x(_r,a),y:_y+lengthdir_y(_r*.8,a),t:5});}
    while(array_length(global.spell_pillars)>18)array_delete(global.spell_pillars,0,1);
}
function spell_pillars_step(_dt) {for(var i=array_length(global.spell_pillars)-1;i>=0;i--){global.spell_pillars[i].t-=_dt;if(global.spell_pillars[i].t<=0)array_delete(global.spell_pillars,i,1);}}
/// Ice pillars are walls: an enemy inside one is pushed out (enemy_pursue, only while pillars stand).
function spell_pillars_push(_e) {
    for(var i=0;i<array_length(global.spell_pillars);i++) {
        var p=global.spell_pillars[i],d=point_distance(p.x,p.y,_e.x,_e.y),r=20+_e.contact_radius;
        if(d<r){var a=d>.01 ? point_direction(p.x,p.y,_e.x,_e.y) : 90;_e.x=p.x+lengthdir_x(r,a);_e.y=p.y+lengthdir_y(r,a);}
    }
}
/// Ice pillars with height (3D like the dragon's attacks): shadow, a tall crystal body with a lit face, a pointed top.
function spell_pillars_draw() {
    for(var i=0;i<array_length(global.spell_pillars);i++) {
        var p=global.spell_pillars[i],k=clamp(min(p.t,5-p.t)/.3,0,1),h=round(46*min(1,(5-p.t)/.25+.2));
        draw_set_alpha(.35*k);draw_set_color(make_color_rgb(10,20,40));draw_ellipse(p.x-18,p.y-5,p.x+18,p.y+5,false);
        draw_set_alpha(.85*k);draw_set_color(style_ramp(2)[2]);draw_rectangle(p.x-9,p.y-h,p.x+9,p.y,false);
        draw_set_color(style_ramp(2)[1]);draw_rectangle(p.x-9,p.y-h,p.x-2,p.y,false);
        draw_set_color(style_ramp(2)[0]);draw_triangle(p.x-9,p.y-h,p.x+9,p.y-h,p.x,p.y-h-12,false);
        draw_set_alpha(.5*k);draw_line(p.x-6,p.y-h+4,p.x-6,p.y-4);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Gravity well at its end: implosion, black hole or the opposite pole.
function spell_gravity_end(_f) {
    if(_f.sid!=114 || variable_struct_exists(_f,"sun"))return;
    var pl=ObjectPlayer,v=spell_targets(_f.x,_f.y,_f.radius);
    if(spell_var(114,"implode")){spell_v2_area(_f.x,_f.y,_f.radius,_f.damage*2,114,_f.level);spell_fx_burst(_f.x,_f.y,_f.radius,4,.45,2);spell_impact_light(_f.x,_f.y,_f.radius,4,2);}
    for(var i=0;i<array_length(v);i++) {
        var e=v[i];if(!instance_exists(e) || boss_is_actor(e) || e.hp<=0)continue;
        if(spell_var(114,"hole") && !elite_is(e) && e.hp<e.max_hp*.25){apply_attack_damage(e,e.hp*4+10,pl,114);continue;}
        if(spell_var(114,"repel")){var a=point_direction(_f.x,_f.y,e.x,e.y);e.knock_vx=lengthdir_x(300,a);e.knock_vy=lengthdir_y(300,a);e.hit_stun=max(e.hit_stun,1);}
    }
    if(spell_var(114,"repel"))spell_fx_burst(_f.x,_f.y,_f.radius*1.2,4,.4,2);
}
/// Sonnenurteil, after the strike of its column: marks, little columns on the five strongest, holy ground.
function spell_verdict_variants(_f) {
    if(_f.sid!=118)return;
    if(spell_var(118,"mark")){var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++)v[i].mark_until=global.round_seconds+4;}
    if(variable_struct_exists(_f,"child"))return;
    if(spell_var(118,"doom")) {
        var list=[],r=combat_view_rect(24);
        with(ObjectMonster)if(hp>0 && point_in_rectangle(x,y,r.left,r.top,r.right,r.bottom))array_push(list,{e:id,hp:max_hp});
        array_sort(list,function(_a,_b){return _b.hp-_a.hp;});
        for(var i=0;i<min(5,array_length(list));i++){var e=list[i].e;spell_field_add(118,"verdict",e.x,e.y-10,_f.radius*.5,max(1,round(_f.damage*.6)),1.5,_f.element);}
    }
    if(spell_var(118,"holy"))spell_field_add(118,"holy",_f.x,_f.y,90,0,4,7);
}
/// Steps of the new field kinds (from spell_v2_step); the field ends by its duration.
function spell_variant_field_step(_f,_dt) {
    var pl=ObjectPlayer;
    switch(_f.kind) {
        case "cell": // storm cell: a bolt every quarter second on an enemy under the cloud
            if(_f.age>=_f.next){_f.next=_f.age+.25;var v=spell_targets(_f.x,_f.y,_f.radius);if(array_length(v)>0){var e=v[_f.ticks mod array_length(v)];spell_lightning_strike(e,_f.damage,_f.x-20,_f.y-190);_f.ticks++;}}
            if(_f.age+_dt>=_f.duration && !variable_struct_exists(_f,"ended")){_f.ended=true;spell_lightning_after(_f.x,_f.y,noone,_f.damage/.6);}
            break;
        case "orb": // ball lightning rolls to the nearest enemy and crackles
            var best=noone,bd=420,fx0=_f.x,fy0=_f.y;with(ObjectMonster)if(hp>0){var d=point_distance(x,y-10,fx0,fy0);if(d<bd){bd=d;best=id;}}
            if(instance_exists(best) && bd>8){var a=point_direction(_f.x,_f.y,best.x,best.y-10);_f.x+=lengthdir_x(min(bd,110*_dt),a);_f.y+=lengthdir_y(min(bd,110*_dt),a);}
            if(_f.age>=_f.next){_f.next=_f.age+.3;spell_v2_area(_f.x,_f.y,_f.radius,_f.damage,_f.sid,_f.level);light_own(_f.x,_f.y,110,style_ramp(3)[1],.45,.2);}
            break;
        case "vines": // vines of the stag's run: normal enemies that step in are held once
            if(_f.age>=_f.next){_f.next=_f.age+.25;var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++){var e=v[i];if(boss_is_actor(e) || array_contains(_f.hit_ids,e.id))continue;array_push(_f.hit_ids,e.id);e.hit_stun=max(e.hit_stun,.8);}}
            break;
        case "frost":case "lightcircle": // frozen ground (and the fairy's circle of light): everything inside is slow, a little damage each second
            if(_f.age>=_f.next){_f.next=_f.age+.25;_f.ticks++;var v=spell_targets(_f.x,_f.y,_f.radius);
                for(var i=0;i<array_length(v);i++){var e=v[i];e.slow_time=max(e.slow_time,round(room_speed*.5));e.slow_factor=min(e.slow_factor,boss_is_actor(e) ? .9 : .5);if(_f.ticks mod 4==0 && _f.damage>0)apply_attack_damage(e,_f.damage,pl,_f.sid);}}
            break;
        case "holy": // holy ground: heals the hero while he stands in it
            if(_f.age>=_f.next){_f.next=_f.age+.25;if(point_distance(pl.x,pl.y,_f.x,_f.y+10)<=_f.radius && pl.hp<pl.max_hp){var b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+pl.max_hp*.0075);run_stats_heal(_f.sid,pl.hp-b);}}
            break;
        default:ab3_field_step(_f,_dt); // field kinds of the new abilities
    }
}
/// Pictures of the new field kinds (from spell_v2_draw); false for kinds drawn elsewhere.
function spell_variant_field_draw(_f,_fa) {
    var k=clamp(min(_f.age/.2,(_f.duration-_f.age)/.3),0,1)*_fa;
    switch(_f.kind) {
        case "cell": // a dark cloud high above its shadow
            draw_set_alpha(.25*k);draw_set_color(make_color_rgb(10,14,30));draw_ellipse(_f.x-_f.radius,_f.y-_f.radius*.35,_f.x+_f.radius,_f.y+_f.radius*.35,false);
            for(var i=0;i<7;i++){var a=i*51+_f.age*20,cx=_f.x+lengthdir_x(_f.radius*.55,a),cy=_f.y-190+lengthdir_y(18,a);draw_set_alpha(.75*k);draw_set_color(make_color_rgb(40,48,78));draw_circle(cx,cy,30,false);draw_set_color(make_color_rgb(70,82,120));draw_circle(cx-6,cy-8,18,false);}
            return true;
        case "orb":
            var r=9+2*sin(_f.age*30);draw_set_alpha(.35*k);draw_set_color(make_color_rgb(10,20,40));draw_ellipse(_f.x-10,_f.y+18,_f.x+10,_f.y+24,false);
            draw_set_alpha(.5*k);draw_set_color(style_ramp(3)[2]);draw_circle(_f.x,_f.y,r+6,false);draw_set_alpha(.95*k);draw_set_color(style_ramp(3)[0]);draw_circle(_f.x,_f.y,r,false);
            for(var i=0;i<3;i++){var a=_f.age*700+i*120;draw_line(_f.x,_f.y,_f.x+lengthdir_x(r+10,a),_f.y+lengthdir_y(r+10,a));}
            return true;
        case "frost":
            draw_set_alpha(.22*k);draw_set_color(style_ramp(2)[1]);draw_ellipse(_f.x-_f.radius,_f.y-_f.radius*.7,_f.x+_f.radius,_f.y+_f.radius*.7,false);
            for(var i=0;i<8;i++){var a=i*45+15,xx=_f.x+lengthdir_x(_f.radius*.6,a),yy=_f.y+lengthdir_y(_f.radius*.42,a);vfx_pixel_shard(xx,yy,10,style_ramp(2)[0],.8*k);}
            return true;
        case "vines":
            for(var i=0;i<10;i++){var a=i*36+_f.x,xx=_f.x+lengthdir_x(_f.radius*(.4+.5*((i*7) mod 5)/5),a),yy=_f.y+6+lengthdir_y(_f.radius*.5,a);draw_set_alpha(.85*k);draw_set_color(style_ramp(6)[3]);draw_line(xx,yy,xx+3,yy-9);draw_set_color(style_ramp(6)[1]);draw_rectangle(xx+2,yy-10,xx+3,yy-9,false);}
            return true;
        case "lightcircle":case "holy":
            draw_set_alpha(.18*k);draw_set_color(style_ramp(7)[1]);draw_ellipse(_f.x-_f.radius,_f.y-_f.radius*.6+10,_f.x+_f.radius,_f.y+_f.radius*.6+10,false);
            for(var i=0;i<6;i++){var a=i*60+_f.age*40,xx=_f.x+lengthdir_x(_f.radius*.7,a),yy=_f.y+10+lengthdir_y(_f.radius*.42,a)-((_f.age*40+i*13) mod 40);draw_set_alpha(.8*k);draw_set_color(style_ramp(7)[0]);draw_rectangle(xx,yy,xx+1,yy+1,false);}
            return true;
    }
    return ab3_field_draw(_f,k); // field kinds of the new abilities
}

// ---------------- Casting, targets and the choice window of the choice ranks ----------------
/// Choice ranks that shape a cast of the field abilities (from spell_v2_cast, before the field is stored).
function spell_variant_cast(_f,_target,_v) {
    var pl=ObjectPlayer;
    if(_f.sid==113) {
        if(spell_var(113,"shower")){_f.count*=2;_f.damage=max(1,round(_f.damage*.5));_f.gap*=.6;}
        if(spell_var(113,"comet")){_f.radius*=2.2;_f.damage=round(_f.damage*_f.count*.8);_f.count=1;}
        if(spell_var(113,"ring")){_f.points=[];for(var k=0;k<_f.count;k++){var a=k*360/_f.count;array_push(_f.points,{x:pl.x+lengthdir_x(150,a),y:pl.y-10+lengthdir_y(110,a)});}_f.gap=.08;}
        _f.duration=.4+_f.count*_f.gap;
        if(spell_var(113,"rain")){_f.rain=true;_f.duration=5;}
        if(spell_var(113,"polar"))spell_field_add(113,"summon",pl.x,pl.y-45,300,max(1,round(_v.damage*.6)),6,7,{strongest:true});
    }
    if(_f.sid==114 && spell_var(114,"pair")) {
        var t2=spell_second_target(_target,_f.radius,_v.range);
        var g2=spell_field_add(114,"gravity",t2.x,t2.y-10,_f.radius,_f.damage,_f.duration,_f.element,{pair:true});
        if(is_struct(g2)){variable_struct_remove(g2,"child");_f.beam_to=g2;}
    }
    if(_f.sid==118) {
        if(spell_var(118,"echo"))_f.duration=max(_f.duration,2.6);
        if(spell_var(118,"wander")){_f.wander=point_direction(pl.x,pl.y-10,_f.x,_f.y);_f.duration=3.4;}
    }
}
/// The strongest enemy (most life) within _range of the hero: the target of the polar star.
function spell_strongest(_pl,_range) {
    var best=noone,bh=-1;
    with(ObjectMonster)if(hp>0 && max_hp>bh && point_distance(x,y,_pl.x,_pl.y)<=_range && combat_target_visible(id)){bh=max_hp;best=id;}
    with(ObjectBossMonster)if(hp>0 && point_distance(x,y,_pl.x,_pl.y)<=_range+body_radius && combat_target_visible(id)){best=id;bh=1000000000;}
    return best;
}
/// Detail card of one change of a choice rank (right side of the level-up window).
function spell_variant_detail_draw(_e,_x,_y,_w,_h) {
    var sid=_e.id,tw=_w-48,yy=_y+20,defs=spell_variant_defs(sid),row=defs[clamp(_e.rank div 3-1,0,2)],oth=_e.variant=="a" ? 3 : 0;
    mv3_rect(_x+20,yy,58,58,make_color_rgb(250,244,228));mv3_line_rect(_x+20,yy,58,58,mv3_col("gold"));spell_ui_icon(sid,_x+25,yy+5,48);
    mv3_text(_x+92,yy+2,spell_title(sid),mv3_col("ink"),1.35);
    mv3_text(_x+92,yy+34,"Wahlrang "+string(_e.rank)+(_e.rank==6 ? "  (Grosser Sprung)" : (_e.rank==9 ? "  (Haki-Stufe)" : "")),mv3_col("ink"),.95);
    yy+=70;draw_set_color(mv3_col("ink_soft"));draw_line(_x+20,yy,_x+_w-20,yy);yy+=12;
    var blocks=[[_e.name,_e.vtext],["Die andere Wahl: "+row[oth+1],row[oth+2]],["","Die Wahl gilt fuer den Rest des Laufs."]];
    for(var i=0;i<array_length(blocks);i++) {
        if(yy>_y+_h-50)break;
        if(blocks[i][0]!=""){mv3_ribbon(_x+20,yy,min(320,tw),blocks[i][0],22);yy+=30;}
        draw_set_color(i==1 ? mv3_col("ink_soft") : mv3_col("ink"));draw_text_ext_transformed(_x+24,yy,blocks[i][1],19,tw/.95,.95,.95,0);
        yy+=string_height_ext(blocks[i][1],19,tw/.95)*.95+16;
    }
}
/// Line of the chosen changes of an ability for menus and tooltips ("" without any).
/// The chosen choice ranks of an ability with their text, one line each ("Rang 3: Weiter Kreis - ..."); "" before rank 3.
/// For the tooltip over the HUD icons (user 04.12.2026: "drueber hovern ... was man da eigentlich ausgewaehlt hat").
function spell_variant_lines(_sid) {
    var defs=spell_variant_defs(_sid);if(!is_array(defs))return "";
    var s="";
    for(var r=3;r<=9;r+=3){if(spell_level(_sid)<r)break;var row=defs[r div 3-1],pk=spell_variant_pick(_sid,r);if(pk=="")continue;var b=pk=="b";
        s+=(s=="" ? "" : "\n")+"Rang "+string(r)+": "+(b ? row[4] : row[1])+" - "+(b ? row[5] : row[2]);}
    return s;
}
function spell_variant_summary(_sid) {
    var s="";for(var r=3;r<=9;r+=3){var t=spell_variant_title(_sid,r);if(t!="")s+=(s=="" ? "" : " | ")+t;}
    return s;
}

// ---------------- Choice ranks of the six passives (survival) and the events they listen to ----------------
/// Values of a passive after its choice ranks (pv3_values calls it).
function spell_variant_pv3(_sid,_v) {
    if(spell_legacy() || !is_struct(_v))return _v;
    switch(_sid) {
        case 301:if(spell_var(301,"calm"))_v.calm_seconds=2.5;if(spell_var(301,"battle")){_v.regen*=1.5;_v.calm_factor=1;}break;
        case 302:if(spell_var(302,"quick"))_v.recharge=4;if(spell_var(302,"burst"))_v.radius*=2;break;
        case 303:if(spell_var(303,"quick"))_v.recharge=6;if(spell_var(303,"roots")){_v.capacity=max(1,round(_v.capacity*.5));_v.heal*=2;}break;
        case 304:if(spell_var(304,"wide"))_v.radius=round(_v.radius*1.3);break;
        case 305:if(spell_var(305,"great")){_v.length*=3;_v.width*=1.5;}break;
    }
    return _v;
}
/// Damage the hero takes after the choice ranks: ice armour (slowed enemies close by), spirit pact (the stag beside him).
function spell_variant_damage_taken(_pl) {
    if(spell_legacy())return 1;
    var k=1;
    if(spell_var(304,"armor")){var v4=pv3_values(304,spell_level(304)),n=0,px=_pl.x,py=_pl.y,rr=v4.radius;with(ObjectMonster)if(hp>0 && slow_time>0 && point_distance(x,y,px,py)<=rr)n++;k*=1-min(.2,n*.02);}
    if(spell_var(305,"pact")){var st=pv3_state(_pl);if(st.stag.active && st.stag.state==0 && point_distance(st.stag.x,st.stag.y,_pl.x,_pl.y)<70)k*=.8;}
    return k*ab3_damage_taken(_pl); // stone skin, bulwark

}
/// Overflow shield (Ueberfluss) and the fairy's light shield take the hit first.
function spell_variant_absorb(_pl,_dmg) {
    var st=pv3_state(_pl);
    if(variable_struct_exists(st,"over") && st.over>0 && _dmg>0){var take=min(st.over,_dmg);st.over-=take;_dmg-=take;run_stats_get(301).blocked+=take;st.flash=.25;}
    if(variable_struct_exists(st,"fshield") && st.fshield>0 && _dmg>0){var take=min(st.fshield,_dmg);st.fshield-=take;_dmg-=take;run_stats_get(306).blocked+=take;st.flash=.25;}
    if(variable_struct_exists(st,"soul") && st.soul>0 && _dmg>0){var take=min(st.soul,_dmg);st.soul-=take;_dmg-=take;run_stats_get(121).blocked+=take;st.flash=.25;}
    return _dmg;
}
/// Thorn shield: the life shield answers a hit it takes with thorns around the hero.
function spell_variant_thorns(_pl,_take) {
    if(!spell_var(303,"thorns") || _take<=0)return;
    var v=spell_targets(_pl.x,_pl.y-10,70);for(var i=0;i<array_length(v);i++)apply_attack_damage(v[i],_take*2+10,_pl,303);
    spell_fx_burst(_pl.x,_pl.y-10,70,5,.25,1);
}
/// When a shield breaks: shard hail, a second layer, a crystal body; weakening, a ring of fire.
function spell_variant_shield_break(_pl,_sid,_v) {
    if(spell_legacy())return;
    var st=pv3_state(_pl);
    if(_sid==302) {
        if(spell_var(302,"hail"))for(var i=0;i<12;i++){var a=i*30,ex=_pl.x+lengthdir_x(260,a),ey=_pl.y-10+lengthdir_y(260,a);spell_v2_line(_pl.x,_pl.y-10,ex,ey,10,max(1,round(_v.damage*.5)),302,spell_level(302));spell_link(_pl.x,_pl.y-10,ex,ey,2);}
        if(spell_var(302,"layers") && !st.layer_used){st.layer_used=true;st.burst.cur=st.burst.max;}
        if(spell_var(302,"body"))_pl.guard_time=max(variable_instance_exists(_pl,"guard_time") ? _pl.guard_time : 0,1.5);
    } else {
        if(spell_var(303,"weaken")){var px=_pl.x,py=_pl.y;with(ObjectMonster)if(hp>0 && point_distance(x,y,px,py)<160)weak_until=global.round_seconds+3;spell_fx_burst(_pl.x,_pl.y-10,160,6,.35,1);}
        if(spell_var(303,"phoenix"))spell_field_add(303,"field",_pl.x,_pl.y-10,90,max(1,round(8+spell_level(303)*3+_pl.player_power)),3,1);
    }
}
/// The hero rolls (start of the dodge, movement_step).
function spell_event_roll(_pl) {
    if(spell_legacy())return;
    if(spell_var(304,"trail"))spell_field_add(304,"frost",_pl.x,_pl.y-6,52,0,3,2);
    ab3_on_roll(_pl); // Bebenschritt, blade veil (scripts/abilities_v3)
    if(spell_var(AB3_GHOST,"double")){var S=ab3_pv_state();if(S.roll_charge>0){S.roll_charge=0;S.roll_t=3;S.reset_pending=true;}}
}
/// An elemental particle was collected (element_collect).
function spell_event_mote() {
    if(spell_legacy() || !instance_exists(ObjectPlayer) || !spell_var(301,"motes"))return;
    var pl=ObjectPlayer;if(pl.hp>0 && pl.hp<pl.max_hp){var b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+.5);run_stats_heal(301,pl.hp-b);}
}
/// The highest unlocked auto hit was struck (weapon_seq_advance): the combo finish.
function spell_event_combo(_pl) {
    if(spell_legacy())return;
    if(spell_var(303,"combo")){var st=pv3_state(_pl);if(st.life.cur<st.life.max){st.life.cur=st.life.max;st.flash=.3;spell_fx_burst(_pl.x,_pl.y-10,26,6,.25,0);}}
    ab3_on_combo(_pl);ab3_breath_combo(_pl); // Klingenwirbel, Kriegeratem
    combo_on_finish(_pl); // charges and flawless charges (scripts/combo_charges)
}
/// Choice ranks of the passives that run over time (end of pv3_step).
function spell_variant_pv3_step(_pl,_st,_dt) {
    if(spell_legacy() || _pl.hp<=0)return;
    if(!variable_struct_exists(_st,"over")){_st.over=0;_st.fshield=0;_st.fshield_t=15;_st.layer_used=false;_st.rain_t=2;_st.spring_t=20;}
    var l1=spell_level(301);
    if(l1>0) {
        var v1=pv3_values(301,l1);
        if(spell_var(301,"over") && _pl.hp>=_pl.max_hp)_st.over=min(_pl.max_hp*.2,_st.over+v1.regen*(_st.calm>=v1.calm_seconds ? v1.calm_factor : 1)*_dt);
        if(spell_var(301,"tough") && _pl.hp<_pl.max_hp*.3)_st.regen_acc+=v1.regen*_dt; // twice the healing under 30 % life
        if(spell_var(301,"spring")){_st.spring_t-=_dt;if(_st.spring_t<=0){_st.spring_t=20;spell_field_add(301,"holy",_pl.x,_pl.y-10,70,0,4,6);}}
    }
    if(spell_level(302)>0) {
        var v2=pv3_values(302,spell_level(302));
        if(_st.layer_used && _st.calm>=v2.recharge)_st.layer_used=false;
        if(spell_var(302,"rain") && _st.burst.cur>0){_st.rain_t-=_dt;if(_st.rain_t<=0){_st.rain_t=2;var tg=spell_targets(_pl.x,_pl.y-10,200);for(var i=0;i<min(3,array_length(tg));i++){apply_attack_damage(tg[i],max(1,round(v2.damage*.4)),_pl,302);spell_link(_pl.x,_pl.y-30,tg[i].x,tg[i].y-12,2);spell_fx_burst(tg[i].x,tg[i].y-12,22,2,.25,1);}}}
    }
    if(spell_var(306,"shield")){_st.fshield_t-=_dt;if(_st.fshield_t<=0){_st.fshield_t=15;_st.fshield=_pl.max_hp*.12;_st.flash=.3;if(_st.fairy.active)spell_link(_st.fairy.x,_st.fairy.y,_pl.x,_pl.y-14,7);}}
}
/// Where a companion stands (user 04.12.2026: "die brauchen mehr Abstand ... der Hirsch muss nicht bei mir sein"): a spot of
/// its own round the hero at _rmin.._rmax px (the ground flattened to .7), never in front of him (below him on screen, where
/// it would hide his figure). While the hero stands the spot changes every 2.2-3.8 s, so the companion walks about by
/// itself; while he walks it keeps its spot and walks along, unless _always (the Hirschgeist roams all the time, user
/// 04.12.2026). Deterministic (hash of the spot number), no random number of the game, so seeded runs stay the same.
function companion_spot(_s,_hx,_hy,_dt,_seed,_rmin,_rmax,_always=false) {
    if(!variable_struct_exists(_s,"spot_i")){_s.spot_t=0;_s.spot_i=0;_s.spot_hx=_hx;_s.spot_hy=_hy;}
    var walking=point_distance(_hx,_hy,_s.spot_hx,_s.spot_hy)>40*max(_dt,.001);_s.spot_hx=_hx;_s.spot_hy=_hy;
    if(!walking || _always)_s.spot_t-=_dt;
    if(_s.spot_t<=0){_s.spot_i++;_s.spot_t=2.2+1.6*(vfx_hash(_s.spot_i,_seed+3)*.5+.5);}
    var a=(vfx_hash(_s.spot_i,_seed)*.5+.5)*360;if(lengthdir_y(1,a)>.5)a=360-a;
    var r=lerp(_rmin,_rmax,vfx_hash(_s.spot_i,_seed+1)*.5+.5);
    return [_hx+lengthdir_x(r,a),_hy+lengthdir_y(r*.7,a)];
}
/// Hirschgeist, one stag (_side 0 and 1: the second of the herd has a spot of its own).
function pv3_stag_step(_pl,_sg,_v5,_dt,_side) {
    if(!_sg.active){_sg.active=true;_sg.x=_pl.x+(_side ? 70 : -70);_sg.y=_pl.y-20;_sg.t=_v5.every*(.5+_side*.5);_sg.state=0;tech_summon(_sg.x,_sg.y,6,tech_row(spell_level(305)));} // appears (K46 Beschwoerung)
    _sg.age+=_dt;
    if(_sg.state==0) {
        var fd=(variable_instance_exists(_pl,"facing_direction") ? _pl.facing_direction : 0)+_side*180,k5=1-exp(-5*_dt);
        var gx=_pl.x-lengthdir_x(34,fd),gy=_pl.y-lengthdir_y(22,fd)+4;
        // roams by itself 80-150 px away all the time (user 04.12.2026: "weiter weg ... unabhaengig rumlaufen, die ganze Zeit");
        // Hueter keeps the old place behind the hero, guarding is its point
        if(!spell_var(305,"guard")){var sp=companion_spot(_sg,_pl.x,_pl.y+4,_dt,21+_side*7,80,150,true);gx=sp[0];gy=sp[1];k5=1-exp(-(point_distance(_sg.x,_sg.y,gx,gy)>170 ? 5 : 2.2)*_dt);}
        if(abs(gx-_sg.x)>2)_sg.face=gx>_sg.x ? 1 : -1;
        _sg.x=lerp(_sg.x,gx,k5);_sg.y=lerp(_sg.y,gy,k5);
        _sg.t-=_dt;
        if(_sg.t<=0) {
            var tg=combat_nearest(_pl,_v5.range);
            if(instance_exists(tg)){_sg.state=1;_sg.dir=point_direction(_sg.x,_sg.y,tg.x,tg.y);_sg.left=_v5.length;_sg.hit=[];_sg.t=_v5.every*(spell_var(305,"guard") ? 1.5 : 1);_sg.face=tg.x>=_sg.x ? 1 : -1;_sg.second=false;run_stats_cast(305);}
            else _sg.t=.5;
        }
        // Hueter (choice rank 3): stays by the hero and pushes back who comes too close
        if(spell_var(305,"guard")){if(!variable_struct_exists(_sg,"guard_t"))_sg.guard_t=0;_sg.guard_t-=_dt;if(_sg.guard_t<=0){_sg.guard_t=.5;var px=_pl.x,py=_pl.y,n=0;with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,px,py)<62){var ga=point_direction(px,py,x,y);knock_vx=lengthdir_x(240,ga);knock_vy=lengthdir_y(240,ga);n++;}if(n>0)spell_fx_burst(_pl.x,_pl.y-6,62,6,.25,0);}}
    } else {
        var run=min(_sg.left,_v5.length/.35*_dt*(spell_var(305,"great") ? 2 : 1));
        _sg.x+=lengthdir_x(run,_sg.dir);_sg.y+=lengthdir_y(run,_sg.dir);_sg.left-=run;
        var sx=_sg.x,sy=_sg.y,w=_v5.width,hit=_sg.hit,nh=array_length(hit);
        with(ObjectMonster)if(hp>0 && !array_contains(hit,id) && point_distance(x,y,sx,sy)<=w+contact_radius) {
            array_push(hit,id);slow_time=max(slow_time,_v5.slow_seconds*room_speed);slow_factor=min(slow_factor,_v5.slow);
            apply_attack_damage(id,_v5.damage,_pl,305);
        }
        with(ObjectBossMonster)if(hp>0 && !array_contains(hit,id) && point_distance(x,y-20,sx,sy)<=w+body_radius*.7){array_push(hit,id);apply_attack_damage(id,_v5.damage,_pl,305);}
        // the antler arc of the technique book on the strike (K46, second delivery), at most one every .15 s
        _sg.arc_t=(variable_struct_exists(_sg,"arc_t") ? _sg.arc_t : 0)-_dt;
        if(array_length(hit)>nh && _sg.arc_t<=0){_sg.arc_t=.15;tech_fx_add("schlag_hirsch",sx+lengthdir_x(12,_sg.dir),sy-11+lengthdir_y(8,_sg.dir),6,tech_row(spell_level(305)),.3,2,1,1,_sg.dir,0);}
        if(vfx_random(1)<.8*fxp_rate())fxp_add(_sg.x+vfx_random_range(-4,4),_sg.y-8+vfx_random_range(-6,6),-lengthdir_x(30,_sg.dir),-lengthdir_y(30,_sg.dir),vfx_random_range(.2,.4),6,1,FXP_EMBER,FXP_EMIT,0,2,0,.85);
        // Dornenfaehrte (choice rank 6): vines along the run hold enemies
        if(spell_var(305,"thorns")){_sg.vine_d=(variable_struct_exists(_sg,"vine_d") ? _sg.vine_d : 0)+run;if(_sg.vine_d>=60){_sg.vine_d=0;spell_field_add(305,"vines",_sg.x,_sg.y-6,40,0,2.5,6);}}
        if(_sg.left<=0) {
            // Doppelsturm (choice rank 3): a second run right after the first
            var tg2=(spell_var(305,"double") && !_sg.second) ? combat_nearest(_pl,_v5.range) : noone;
            if(instance_exists(tg2)){_sg.second=true;_sg.dir=point_direction(_sg.x,_sg.y,tg2.x,tg2.y);_sg.left=_v5.length;_sg.hit=[];_sg.face=tg2.x>=_sg.x ? 1 : -1;}
            else{_sg.state=0;if(variable_struct_exists(_sg,"spot_i"))_sg.spot_t=0;} // back to a new spot of its own
        }
    }
}
/// Lichtfee, one fairy (_side 1: the second fairy on the other side of the circle).
function pv3_fairy_step(_pl,_fy,_v6,_dt,_side) {
    var k6=1-exp(-6*_dt),fight=spell_var(306,"fight");
    if(!_fy.active){_fy.active=true;_fy.x=_pl.x+20;_fy.y=_pl.y-40;_fy.t=_v6.every*(.5+_side*.5);tech_summon(_fy.x,_fy.y+27,7,tech_row(spell_level(306)));} // appears (K46 Beschwoerung)
    _fy.age+=_dt;
    // hovers at a spot of its own 40-70 px away (user 04.12.2026: companions need more distance)
    var fsp=companion_spot(_fy,_pl.x,_pl.y,_dt,41+_side*7,40,70),kf=1-exp(-2.5*_dt);
    _fy.x=lerp(_fy.x,fsp[0],kf);_fy.y=lerp(_fy.y,fsp[1]-38+lengthdir_y(5,_fy.age*110),kf);
    _fy.t-=_dt;
    if(_fy.t<=0) {
        if(_pl.hp<_pl.max_hp*(fight ? .5 : .9)) {
            var amount=_v6.heal*((spell_var(306,"care") && _pl.hp<_pl.max_hp*.4) ? 2 : 1);
            var hb=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+amount);run_stats_heal(306,_pl.hp-hb);run_stats_cast(306);fx_heal_motes(_pl,_pl.hp-hb);
            spell_link(_fy.x,_fy.y,_pl.x,_pl.y-14,6);_fy.t=_v6.every*(fight ? 2 : 1);
            if(spell_var(306,"circle"))spell_field_add(306,"lightcircle",_pl.x,_pl.y-6,70,0,3,7);
        } else {
            var ft=combat_nearest(_pl,_v6.range);
            if(instance_exists(ft)){spell_link(_fy.x,_fy.y,ft.x,ft.y-12,7);apply_attack_damage(ft,_v6.damage,_pl,306);run_stats_cast(306);_fy.t=_v6.every*.5;_fy.zap_age=_fy.age;}
            else _fy.t=.5;
        }
    }
    // Sternenband (choice rank 9): a beam between the fairy and the hero hurts what crosses it
    if(spell_var(306,"band")){if(!variable_struct_exists(_fy,"band_t"))_fy.band_t=0;_fy.band_t-=_dt;if(_fy.band_t<=0){_fy.band_t=.3;spell_v2_line(_fy.x,_fy.y,_pl.x,_pl.y-14,10,max(1,round(_v6.damage*.5)),306,spell_level(306));}}
}
function pv3_stag_draw(_sg) {
    if(!_sg.active)return;
    var spr=asset_get_index("spr_comp_stag"),pg=vfx_palette(6),bob=_sg.state==0 ? round(sin(_sg.age*4)*1.5) : 0;
    vfx_glow_disc(_sg.x,_sg.y-7,_sg.state==1 ? 12 : 9,pg[1],_sg.state==1 ? .28 : .16); // two thirds since 04.12.2026
    // figure of the technique book (K46, Codex formen/hirschgeist): eight directions, walks, strikes
    var dir=tech_form_dir(_sg,_sg.face>0 ? 0 : 180),gk=1; // "Grosser Hirsch" no longer drawn at 1.5: one pixel size (04.12.2026), its run carries the choice
    if(tech_form_draw("hirschgeist",_sg.state==1 ? "angriff" : (_sg.fmove>0 ? "laufen" : "stehen"),_sg.x,_sg.y,dir,_sg.age,_sg.state==1 ? 1 : .92,gk))return;
    if(spr>=0)draw_sprite_ext(spr,floor(_sg.age*(_sg.state==1 ? 14 : 7)) mod 4,round(_sg.x),round(_sg.y)+bob,_sg.face,1,0,c_white,_sg.state==1 ? .95 : .8);
    else {vfx_px(_sg.x-4,_sg.y-12,8,pg[1],.8);vfx_px(_sg.x+_sg.face*5,_sg.y-17,4,pg[2],.9);}
}
function pv3_fairy_draw(_fy,_pl) {
    if(!_fy.active)return;
    var pf=vfx_palette(7),wing=(floor(_fy.age*14) mod 2)==0 ? 3 : 2;
    if(spell_var(306,"band")){vfx_glow_line(_fy.x,_fy.y,_pl.x,_pl.y-14,6,pf[1],.25);vfx_pixel_line(_fy.x,_fy.y,_pl.x,_pl.y-14,1,pf[2],.8);}
    vfx_glow_disc(_fy.x,_fy.y,8,pf[1],.22);
    // figure of the technique book (K46, Codex formen/lichtfee); it hovers, so its feet lie under its body
    var fz=variable_struct_exists(_fy,"zap_age") ? _fy.age-_fy.zap_age : 9;
    if(tech_form_draw("lichtfee",fz<.25 ? "angriff" : "laufen",_fy.x,_fy.y+27,tech_form_dir(_fy,_fy.x<_pl.x ? 0 : 180),_fy.age,1,1,fz<.25 ? (fz<.12 ? 0 : 1) : -1))return;
    vfx_px(_fy.x-1,_fy.y-1,3,pf[2],1);vfx_px(_fy.x-1-wing,_fy.y-2,2,pf[1],.85);vfx_px(_fy.x+2+wing-1,_fy.y-2,2,pf[1],.85);
    vfx_px(_fy.x,_fy.y+3,1,pf[1],.7);
}
/// Shields of the choice ranks around the hero: overflow (gold) and the fairy's light shield (pale).
function spell_variant_pv3_draw(_pl,_st) {
    if(!variable_struct_exists(_st,"over"))return;
    var cx=round(_pl.x),cy=round(_pl.y-26),t=current_time/1000;
    if(_st.over>0){var k=clamp(_st.over/(_pl.max_hp*.2),0,1);draw_set_alpha(.18+.3*k);draw_set_color(make_color_rgb(255,214,120));draw_ellipse(cx-21,cy-32,cx+21,cy+32,true);}
    if(_st.fshield>0){var k=clamp(_st.fshield/(_pl.max_hp*.12),0,1);for(var a=0;a<360;a+=30){draw_set_alpha(.5*k);draw_set_color(make_color_rgb(255,240,200));draw_rectangle(cx+lengthdir_x(23,a+t*60),cy+lengthdir_y(34,a+t*60),cx+lengthdir_x(23,a+t*60)+1,cy+lengthdir_y(34,a+t*60)+1,false);}}
    draw_set_alpha(1);
}
