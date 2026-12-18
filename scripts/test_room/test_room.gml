/// Test room (user 02.12.2026: "ich will einen Testraum, in dem ich alles testen kann. Eine Puppe, so wie die
/// Trainingspuppe in WoW, dann will ich unendlich skillen koennen, Level hoch und runter, Monster spawnen lassen usw.").
/// A free scene in the forest (test menu, mode "Testraum", development builds) where time stands still: no horde, no
/// boss schedule, no closing forest. Key P opens the test room menu (the game pauses meanwhile):
///   - training dummy: never dies, stands still, measures the damage it takes (per second over 5 s, total, the
///     largest hit) and shows it above itself;
///   - run level up and down, talent points without limit (the talent tab is editable here), equipment of every
///     rarity, protection and one-hit test helpers;
///   - spawning: skeleton warrior, scout, guard, forest fairy, snake, wisp (also elite), the minibosses and the main
///     bosses (all nine abilities); the game minute sets the strength of what is spawned.
/// The abilities come from a list of all 120 at the left edge while the game runs (user 16.12.2026, troom_list_*).
/// Hooks: boss_test_menu_* (mode "room"), scene_test_pending_start (set-up), test_restart, boss_test_end (reset),
/// ObjectController Step (input, frozen world, dummy) and Draw GUI (menu, damage box), ObjectMonster Draw (the dummy's
/// look), dwp_level_enabled (no temple, no closing forest), hud_draw and hud_click_hit (the list).
function troom_active() {return variable_global_exists("test_room") && is_struct(global.test_room) && global.test_room.active && variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active;}
function troom() {return global.test_room;}
/// From the test menu: a free scene in the forest at the chosen minute, empty build, no enemies, then the set-up.
function troom_start(_s) {
    if(!boss_test_enabled())return false;
    var actor=_s.class_name;if(actor=="random"){var classes=["Sword","Mage","Ranger","Samurai"];actor=classes[irandom(3)];}
    var existing=variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active;
    var again=json_parse(json_stringify(_s));again.class_name=actor;global.test_restart_request={kind:"room",s:again};
    global.boss_test_pending={scene:true,room:true,level:_s.level,minute:_s.room_minute,class_name:actor,seed:_s.seed,build:0,spell:-1,spell_level:1,gear:0,enemies:1,talents:0,
        restore_character:existing ? global.boss_test.restore_character : global.selected_character,restore_level:existing ? global.boss_test.restore_level : global.selected_level};
    global.selected_character=actor;global.selected_level=_s.level;global.menu_transition_lock=true;
    reset_round();room_goto(level_room(_s.level));return true;
}
/// Second half of the set-up (end of scene_test_pending_start).
function troom_setup(_minute) {
    global.test_room={active:true,minute:_minute,panel:false,dummy:noone,count:1,meter:{total:0,first:-1,maxhit:0,hist:[],last_hp:0,clock:0},note:"",note_t:0,
        list:{show:true,scroll:0,sel:{g:0,i:0},rank:1,mode:"",row:-1,px:0,py:0,scroll0:0}};
    global.boss_test.unlock=9; // main bosses with all nine abilities
    troom_minute(_minute);troom_dummy_spawn();
    feedback_toast_add("Testraum: links alle Faehigkeiten (L), P oeffnet das Testmenue",make_color_rgb(238,207,133));
}
function troom_note(_t) {var T=troom();T.note=_t;T.note_t=2.5;}

// ---------------------------------------------------------------- the frozen world
/// Per frame (ObjectController Step, before the pause logic). True while the menu owns the frame.
function troom_step() {
    if(!troom_active())return false;
    var T=troom(),dt=clamp(delta_time/1000000,0,.1);
    T.note_t=max(0,T.note_t-dt);
    global.round_seconds=T.minute*60;for(var i=0;i<array_length(global.boss_spawned);i++)global.boss_spawned[i]=true;
    if(instance_exists(ObjectSpawner))ObjectSpawner.population_timer=1000000000;
    var key=keyboard_check_pressed(ord("P")) || pad_pressed("map"); // pad: the view button (the map is not needed here)
    if(T.panel) {
        if(key || keyboard_check_pressed(vk_escape) || pad_pressed("back")){troom_panel(false);return true;}
        troom_menu_step();return true;
    }
    if(key && !global.game_paused && !global.game_over){troom().list.mode="";troom_panel(true);return true;}
    troom_list_step();
    return false;
}
function troom_panel(_open) {
    var T=troom();T.panel=_open;global.game_paused=_open;global.normal_pause_active=false;global.talent_mouse_armed=false;
    fg_sfx(_open ? "ui_click" : "ui_back");
}
function troom_minute(_m) {
    var T=troom();T.minute=clamp(_m,0,30);global.round_seconds=T.minute*60;
    global.monster_hp_multiplier=global.base_monster_hp_multiplier*(1+T.minute*.07);global.monster_damage_multiplier=global.base_monster_damage_multiplier*(1+T.minute*.06);
}

// ---------------------------------------------------------------- training dummy
function troom_dummy_spawn() {
    var T=troom();if(instance_exists(T.dummy) || !instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,e=population_spawn_enemy_base(pl.x+170,pl.y,"test");
    e.troom_dummy=true;e.max_hp=1000000000;e.hp=e.max_hp;e.damage=0;e.base_move_speed=0;e.monster_scale=1;e.anchor_x=e.x;e.anchor_y=e.y;e.dummy_hit=0;
    T.dummy=e;T.meter.last_hp=e.hp;troom_meter_reset();
}
function troom_dummy_remove() {var T=troom();if(instance_exists(T.dummy))with(T.dummy)instance_destroy();T.dummy=noone;}
function troom_meter_reset() {var M=troom().meter;M.total=0;M.first=-1;M.maxhit=0;M.hist=[];if(instance_exists(troom().dummy))M.last_hp=troom().dummy.hp;}
/// Pins the dummy to its place, keeps its life far from zero and counts what it takes (ObjectMonster Step, before death).
function troom_dummy_step(_dt) {
    var T=troom(),M=T.meter,e=T.dummy;M.clock+=_dt;
    if(!instance_exists(e))return;
    e.x=e.anchor_x;e.y=e.anchor_y;e.damage=0;
    var dmg=max(0,M.last_hp-e.hp);
    if(dmg>0){if(M.first<0)M.first=M.clock;M.total+=dmg;M.maxhit=max(M.maxhit,dmg);array_push(M.hist,[M.clock,dmg]);e.dummy_hit=.25;}
    while(array_length(M.hist)>0 && M.hist[0][0]<M.clock-5)array_delete(M.hist,0,1);
    if(e.hp<e.max_hp*.5)e.hp=e.max_hp;M.last_hp=e.hp;e.dummy_hit=max(0,e.dummy_hit-_dt);
}
/// Damage per second over the last five seconds (or since the first hit, if that is shorter).
function troom_dps() {
    var M=troom().meter;if(M.first<0)return 0;
    var s=0;for(var i=0;i<array_length(M.hist);i++)s+=M.hist[i][1];
    return s/max(.5,min(5,M.clock-M.first));
}
/// The dummy's look: a straw puppet on a post with a target on its chest, it sways when hit (ObjectMonster Draw).
function troom_dummy_draw(_e) {
    var x0=round(_e.x),y0=round(_e.y),w=round(sin(current_time/40)*2*(_e.dummy_hit/.25));
    master_shadow_draw(x0,y0,16,6,.4);
    // post, arms, straw, straw edge, head, target, legs; a spell state or the freeze colours the whole puppet like every
    // enemy (user 05.12.2026), the finishing hit that uses it up flashes it (rx_status_color, the CPU form of the ramp)
    var C=[make_color_rgb(92,62,36),make_color_rgb(120,82,46),make_color_rgb(196,164,92),make_color_rgb(150,118,60),make_color_rgb(206,176,104),make_color_rgb(190,40,36),make_color_rgb(120,90,50)];
    var now=global.round_seconds,sd=rx_status_el(_e),pop=_e.rx_pop>now ? (_e.rx_pop-now)/.22 : 0;if(pop>0 && sd<0)sd=_e.rx_pop_el;
    var lift=sd>=0 ? (pop>0 ? pop : rx_status_pulse(sd)) : -1;
    if(lift>=0)for(var i=0;i<array_length(C);i++){C[i]=rx_status_color(C[i],sd);if(lift>0)C[i]=merge_color(C[i],c_white,lift*.35);}
    draw_set_color(C[0]);draw_rectangle(x0-2,y0-44,x0+2,y0,false);                                         // post
    draw_set_color(C[1]);draw_rectangle(x0-18+w,y0-40,x0+18+w,y0-36,false);                                // arms
    draw_set_color(C[2]);draw_ellipse(x0-11+w,y0-46,x0+11+w,y0-18,false);                                  // straw body
    draw_set_color(C[3]);draw_ellipse(x0-11+w,y0-46,x0+11+w,y0-18,true);
    draw_set_color(C[4]);draw_circle(x0+w,y0-54,7,false);                                                     // head
    draw_set_color(C[3]);draw_circle(x0+w,y0-54,7,true);
    draw_set_color(C[5]);draw_circle(x0+w,y0-32,6,true);draw_circle(x0+w,y0-32,3,false);                    // target
    draw_set_color(C[6]);draw_line(x0-5+w,y0-26,x0-9+w,y0-20);draw_line(x0+5+w,y0-26,x0+9+w,y0-20);
    var M=troom().meter;draw_set_font(-1);draw_set_halign(fa_center);draw_set_valign(fa_bottom);
    draw_set_color(c_black);ui_text(x0+1,y0-63,"DPS "+string(round(troom_dps())),.5);
    draw_set_color(make_color_rgb(255,226,150));ui_text(x0,y0-64,"DPS "+string(round(troom_dps())),.5);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(c_white);
}

// ---------------------------------------------------------------- the list of all 120 abilities (user 16.12.2026)
// "Testraum mit Liste aller 120 Faehigkeiten": a narrow list at the left edge while the game runs (key L hides it), one
// row per ability with the number 001-120 of Codex' image sheets, icon and name. A click puts the ability on place 1 of
// its group (active or passive), a drag to the right carries it onto place 1, 2 or 3 of the bar (the real places of
// hud_slots; the fitting ones light up, the others dim), a drag up or down and the wheel scroll. Below: the rank 1-9 of
// the chosen place (a click on a place of the bar chooses it, default place 1), A/B for its choice ranks 3, 6, 9 (start
// A) and "Plaetze leeren". An ability is made as the game makes it (fm_entry_init: its form and element). The drag
// follows the pattern of scripts/element_drag (a held state, a hit test on the places, the targets lit).
#macro TROOM_LIST_RH 34

/// The first twenty image numbers of Codex' skill book (tests/tools/record_scene.py, skill_pages "first"); the docs suite
/// (tests/tools/vault_check.py) checks that both lists match.
function troom_book_first() {static F=[630,601,612,624,686,118,693,640,671,652,631,606,610,625,406,704,716,722,730,741];return F;}
/// All 120 abilities in the order of Codex' image numbers 001-120: the twenty above, then the walk of the skill book
/// (each of the ten active and the five passive forms, then its seven Fassungen fire ... dark).
function troom_book() {
    static B=[];
    if(array_length(B)!=120){
        var F=troom_book_first(),walk=[];B=[];
        for(var ff=0;ff<15;ff++){var form=ff<10 ? 401+ff : 491+ff;array_push(walk,form);for(var el=0;el<7;el++){var fs=fm_fassung(form,el);if(fs>0)array_push(walk,fs);}}
        for(var i=0;i<array_length(F);i++)array_push(B,F[i]);
        for(var i=0;i<array_length(walk);i++)if(!array_contains(F,walk[i]))array_push(B,walk[i]);
    }
    return B;
}
/// Image number (1-120) of ability _sid, 0 when it is not in the list; as text with three digits.
function troom_book_no(_sid) {var B=troom_book();for(var i=0;i<array_length(B);i++)if(B[i]==_sid)return i+1;return 0;}
function troom_no_text(_n) {return string_replace_all(string_format(_n,3,0)," ","0");}
/// Geometry of the list (GUI 1280x720): panel, rows and the controls below them; it ends above the two lines of the
/// test scene (boss_test_draw_gui).
function troom_list_layout() {
    var x0=8,y0=8,w=264,rh=TROOM_LIST_RH,top=y0+76,vis=13,bottom=top+vis*rh,fy=bottom+6,cw=floor((w-24)/9);
    return {x:x0,y:y0,w:w,h:fy+118-y0,rh:rh,top:top,vis:vis,bottom:bottom,fy:fy,
        rank:{x:x0+12+floor((w-24-cw*9)/2),y:fy+20,w:cw*9,h:22,cw:cw},ab_y:fy+50,ab_w:floor((w-24-12)/3),clear:{x:x0+12,y:fy+82,w:floor((w-30)/2),h:26},fuse:{x:x0+18+floor((w-30)/2),y:fy+82,w:floor((w-30)/2),h:26}};
}
/// Scrolls the list by _px (wheel, drag); whole rows are drawn.
function troom_list_scroll(_px) {var L=troom().list;L.scroll=clamp(L.scroll+_px,0,max(0,(array_length(troom_book())-troom_list_layout().vis)*TROOM_LIST_RH));}
function troom_list_first() {return round(troom().list.scroll/TROOM_LIST_RH);}
/// Index in troom_book of the row under GUI point _x/_y, -1 outside the rows.
function troom_list_row_at(_G,_x,_y) {
    if(!point_in_rectangle(_x,_y,_G.x,_G.top,_G.x+_G.w-8,_G.bottom-1))return -1;
    var i=troom_list_first()+floor((_y-_G.top)/_G.rh);return i<array_length(troom_book()) ? i : -1;
}
/// The ability places of the bar in GUI coordinates: {x, y, s, g (0 active, 1 passive), i (place 0-2), e (entry)}.
function troom_slots_gui() {
    var ui=hud_layout(),S=hud_slots(ui),M=hud_map(),out=[],n=[0,0];
    for(var k=0;k<array_length(S);k++){var s=S[k];array_push(out,{x:M.x+s.x*M.sx,y:M.y+s.y*M.sy,s:ui.size*M.sx,g:s.g,i:n[s.g],e:s.e});n[s.g]+=1;}
    return out;
}
/// The place under GUI point _x/_y (a margin of 3 px), or undefined.
function troom_slot_at(_x,_y) {
    var S=troom_slots_gui();
    for(var k=0;k<array_length(S);k++){var q=S[k];if(point_in_rectangle(_x,_y,q.x-3,q.y-3,q.x+q.s+3,q.y+q.s+3))return q;}
    return undefined;
}
/// Place (0-2) that holds ability _sid, -1 when it is on none.
function troom_slot_of(_sid) {
    var lists=[global.active_spells,global.passive_spells];
    for(var g=0;g<2;g++)for(var i=0;i<array_length(lists[g]);i++)if(lists[g][i].id==_sid)return i;
    return -1;
}
/// The entry on the chosen place (rank, A/B), or undefined when it is empty.
function troom_list_entry() {var L=troom().list,list=L.sel.g==0 ? global.active_spells : global.passive_spells;return L.sel.i<array_length(list) ? list[L.sel.i] : undefined;}
/// True when GUI point _x/_y lies on the list or on a place of the bar: the hero does not walk there (hud_click_hit).
function troom_list_hit(_x,_y) {
    if(!troom_active() || !troom().list.show)return false;
    var G=troom_list_layout();return point_in_rectangle(_x,_y,G.x,G.y,G.x+G.w,G.y+G.h) || is_struct(troom_slot_at(_x,_y));
}
/// What ability _sid left in the world when it leaves its place (a creature would stay out for good).
function troom_fx_drop(_sid) {
    if(!variable_global_exists("fm") || !is_struct(global.fm))return;
    var F=global.fm.fx;for(var k=array_length(F)-1;k>=0;k--)if(variable_struct_exists(F[k],"sid") && F[k].sid==_sid)array_delete(F,k,1);
}
/// Puts ability _sid on place _i (0-2) of its group at the rank of the slider, made as the game makes it (fm_entry_init:
/// form and element). The ability on that place goes. An empty place takes it on the first free one (the bar has no
/// gaps); another place with the same form gives it up (one Fassung per form, as in the game). Choice ranks start at A.
/// The place becomes the chosen one. Returns the place it went to, -1 for an unknown ability.
function troom_list_put(_sid,_i) {
    var d=GetSpellData(_sid);if(!is_struct(d))return -1;
    var L=troom().list,act=d.type==1,list=act ? global.active_spells : global.passive_spells,form=fm_form_of(_sid),msg="";
    _i=clamp(_i,0,spell_slot_limit(act)-1);
    for(var k=array_length(list)-1;k>=0;k--){var o=list[k].id;if(k==_i || !(o==_sid || (form>0 && fm_form_of(o)==form)))continue;
        msg=spell_title(o)+" von Platz "+string(k+1)+" genommen (je Form nur eine Fassung)";troom_fx_drop(o);troom_unfuse(list[k]);array_delete(list,k,1);if(k<_i)_i--;}
    var e=fm_entry_init({id:_sid,name:d.name,type:act ? "active" : "passive",level:L.rank,cooldown:act ? spell_values(_sid,L.rank).cooldown : 0,cooldown_timer:0});
    if(_i<array_length(list)){troom_fx_drop(list[_i].id);troom_unfuse(list[_i]);list[_i]=e;}
    else {if(_i>array_length(list))msg="Die Leiste hat keine Luecken: "+spell_title(_sid)+" liegt auf Platz "+string(array_length(list)+1);_i=array_length(list);array_push(list,e);}
    if(is_array(spell_variant_defs(_sid)))for(var r=3;r<=9;r+=3)spell_variant_set(_sid,r,"a");
    if(act)global.active_spells=list;else global.passive_spells=list;
    L.sel={g:act ? 0 : 1,i:_i};
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    if(msg!="")troom_note(msg);
    fg_sfx("spell_select");
    return _i;
}
/// Rank _lv (1-9) of the chosen place, at once; abilities put on a place take this rank too.
function troom_list_rank(_lv) {
    var L=troom().list;L.rank=clamp(_lv,1,9);var e=troom_list_entry();if(!is_struct(e) || e.level==L.rank)return;
    e.level=L.rank;if(L.sel.g==0){e.cooldown=spell_values(e.id,e.level).cooldown;e.cooldown_timer=min(e.cooldown_timer,e.cooldown);}
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
}
/// Switches choice rank _r (3, 6 or 9) of the chosen place between A and B; the note names the change now in force.
function troom_list_variant(_r) {
    var e=troom_list_entry();if(!is_struct(e))return;
    var fk=troom_fusion_key(e);if(fk!=""){var D=fmc_fusion_defs(fk),b=fmc_pick("x"+fk,_r)!="b",dd=D[clamp(_r div 3-1,0,2)];fmc_set("x"+fk,_r,b ? "b" : "a");troom_note("Fusion Rang "+string(_r)+" "+(b ? "B" : "A")+": "+(b ? dd[4] : dd[1]));return;} // a fused place: the choices of its fusion (K72)
    var defs=spell_variant_defs(e.id);if(!is_array(defs))return;
    var b=spell_variant_pick(e.id,_r)!="b",dd=defs[clamp(_r div 3-1,0,2)];spell_variant_set(e.id,_r,b ? "b" : "a");
    troom_note("Rang "+string(_r)+" "+(b ? "B" : "A")+": "+(b ? dd[4] : dd[1]));
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
}
/// Letters of the choice ranks 3, 6, 9 of ability _sid ("ABA"), empty without choice ranks.
function troom_list_picks(_sid) {
    if(!is_array(spell_variant_defs(_sid)))return "";
    var s="";for(var r=3;r<=9;r+=3)s+=spell_variant_pick(_sid,r)=="b" ? "B" : "A";return s;
}
/// A place leaves the bar: the partner of its fusion stops casting (K72).
function troom_unfuse(_e) {
    if(!is_struct(_e) || !variable_struct_exists(_e,"fused"))return;
    var F=global.rx.fused;for(var i=array_length(F)-1;i>=0;i--)if(F[i].id==_e.fused)array_delete(F,i,1);
}
/// Pair key of the fusion a place carries ("" without one, K72).
function troom_fusion_key(_e) {
    if(!is_struct(_e) || !variable_struct_exists(_e,"fused"))return "";
    var a=rx_spell_element(_e.id),b=rx_spell_element(_e.fused);return (a>=0 && b>=0 && a!=b && is_array(fmc_fusion_defs(rx_key(a,b)))) ? rx_key(a,b) : "";
}
/// Button "Fusion" (K72): the chosen active place fuses with the first other active one whose element reacts with its
/// own; both stand on rank 9, the fusion on rank 9 with its three choices on A (A/B then switch them).
function troom_list_fuse() {
    var L=troom().list,e=troom_list_entry();
    if(!is_struct(e) || L.sel.g!=0){troom_note("Fuer eine Fusion einen aktiven Platz waehlen");return;}
    if(variable_struct_exists(e,"fused")){troom_note("Dieser Platz traegt schon eine Fusion");return;}
    var ea=rx_spell_element(e.id),A=global.active_spells;
    for(var i=0;i<array_length(A);i++){var o=A[i];if(o==e || variable_struct_exists(o,"fused"))continue;var eb=rx_spell_element(o.id),P=(ea>=0 && eb>=0 && ea!=eb) ? rx_pair(ea,eb) : undefined;if(!is_struct(P))continue;
        e.level=9;o.level=9;rx_take({type:"fusion",fa:e.id,fb:o.id,rname:P.name});e.frank=9;
        for(var r=3;r<=9;r+=3)fmc_set("x"+rx_key(ea,eb),r,"a");
        for(var k=0;k<array_length(global.active_spells);k++)if(global.active_spells[k]==e)L.sel.i=k;
        if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
        troom_note("Fusion: "+P.name+" (Rang 9, Wahl A/A/A)");return;}
    troom_note("Kein zweiter aktiver Platz mit einem Element, das mit diesem reagiert");
}
/// Empties all six places, with what their abilities left in the world.
function troom_list_clear() {
    global.active_spells=[];global.passive_spells=[];global.rx.fused=[]; // the partners of fusions too (K72)
    global.spell_fields=[];fm_reset();ab3_reset();with(ObjectFireball)instance_destroy();
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    troom().list.sel={g:0,i:0};troom_note("Alle Plaetze leer");
}
/// Buttons below the rank: A/B for the three choice ranks (only when the chosen ability has them) and "Plaetze leeren".
function troom_list_buttons(_G) {
    var out=[],e=troom_list_entry();
    if(is_struct(e) && (troom_fusion_key(e)!="" || is_array(spell_variant_defs(e.id))))for(var r=0;r<3;r++)array_push(out,{id:"ab",r:(r+1)*3,x:_G.x+12+r*(_G.ab_w+6),y:_G.ab_y,w:_G.ab_w,h:22});
    array_push(out,{id:"clear",r:0,x:_G.clear.x,y:_G.clear.y,w:_G.clear.w,h:_G.clear.h});
    array_push(out,{id:"fuse",r:0,x:_G.fuse.x,y:_G.fuse.y,w:_G.fuse.w,h:_G.fuse.h}); // K72
    return out;
}
/// Per frame while the game runs (troom_step): key L, the wheel, clicks and drags on the list, the rank, A/B, the button
/// and the places of the bar.
function troom_list_step() {
    var L=troom().list;
    if(keyboard_check_pressed(ord("L")) && !global.game_paused){L.show=!L.show;L.mode="";fg_sfx(L.show ? "ui_click" : "ui_back");}
    if(!L.show || global.game_paused || global.game_over){L.mode="";return;}
    var e=troom_list_entry();if(is_struct(e))L.rank=e.level;
    var G=troom_list_layout(),mx=ui_mx(),my=ui_my(),down=mouse_check_button(mb_left),inside=point_in_rectangle(mx,my,G.x,G.y,G.x+G.w,G.y+G.h);
    if(inside){if(mouse_wheel_down())troom_list_scroll(3*G.rh);if(mouse_wheel_up())troom_list_scroll(-3*G.rh);}
    if(mouse_check_button_pressed(mb_left)) {
        L.mode="";
        var q=troom_slot_at(mx,my);if(is_struct(q)){L.sel={g:q.g,i:q.i};fg_sfx("ui_click");return;}
        if(!inside)return;
        var row=troom_list_row_at(G,mx,my);
        if(row>=0){L.mode="wait";L.row=row;L.px=mx;L.py=my;L.scroll0=L.scroll;return;}
        if(point_in_rectangle(mx,my,G.rank.x,G.rank.y,G.rank.x+G.rank.w,G.rank.y+G.rank.h)){L.mode="rank";troom_list_rank(1+clamp(floor((mx-G.rank.x)/G.rank.cw),0,8));return;}
        var B=troom_list_buttons(G);
        for(var k=0;k<array_length(B);k++)if(point_in_rectangle(mx,my,B[k].x,B[k].y,B[k].x+B[k].w,B[k].y+B[k].h)){fg_sfx("ui_click");if(B[k].id=="clear")troom_list_clear();else if(B[k].id=="fuse")troom_list_fuse();else troom_list_variant(B[k].r);}
        return;
    }
    switch(L.mode) {
        case "wait": // a press on a row: released in place it is a click, a move to the right carries, up or down scrolls
            if(!down){L.mode="";troom_list_put(troom_book()[L.row],0);break;}
            var dx=mx-L.px,dy=my-L.py;
            if((dx>10 && dx>=abs(dy)*.6) || mx>G.x+G.w)L.mode="drag";else if(abs(dy)>6)L.mode="scroll";
            break;
        case "scroll":if(!down)L.mode="";else {L.scroll=L.scroll0;troom_list_scroll(L.py-my);}break;
        case "drag":
            if(down)break;
            L.mode="";var sid=troom_book()[L.row],act=GetSpellData(sid).type==1,q=troom_slot_at(mx,my);
            if(!is_struct(q))break;
            if(q.g!=(act ? 0 : 1)){fg_sfx("ui_back");troom_note(act ? "Aktive nur auf die drei linken Plaetze" : "Passive nur auf die drei rechten Plaetze");break;}
            troom_list_put(sid,q.i);
            break;
        case "rank":if(!down)L.mode="";else troom_list_rank(1+clamp(floor((mx-G.rank.x)/G.rank.cw),0,8));break;
    }
}
/// The list, drawn by hud_draw over the bar and before the tooltip of a place: panel, rows, rank, A/B, the button; the
/// chosen place framed; while dragging the fitting places light up with their number, the others dim, and the icon
/// hangs at the pointer.
function troom_list_draw() {
    if(!troom_active() || troom().panel || !troom().list.show)return;
    var L=troom().list,G=troom_list_layout(),B=troom_book(),mx=ui_mx(),my=ui_my(),e=troom_list_entry(),sel=is_struct(e) ? e.id : -1,drag=L.mode=="drag";
    var teal=make_color_rgb(130,210,200),dim=make_color_rgb(185,178,165);
    draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);
    mv3_rect(G.x,G.y,G.w,G.h,make_color_rgb(12,10,18),.86);mv3_line_rect(G.x,G.y,G.w,G.h,mv3_col("gold"));
    // head: what the chosen place holds, big: number, rank, choice ranks
    mv3_text(G.x+10,G.y+6,"FAEHIGKEITEN",mv3_col("gold"),.72);mv3_text(G.x+G.w-10,G.y+6,"L: ausblenden",dim,.72,fa_right);
    var where="Platz "+string(L.sel.i+1)+(L.sel.g==0 ? " aktiv" : " passiv");
    if(!is_struct(e))mv3_text(G.x+10,G.y+22,where+" leer",mv3_col("gold_light"),1.6);
    else {var parts=[troom_no_text(troom_book_no(sel)),"Rang "+string(e.level),troom_list_picks(sel)],xx=G.x+10; // the font has no middle dot: a drawn one
        for(var k=0;k<3;k++){if(parts[k]=="")continue;if(k>0){mv3_rect(xx+6,G.y+33,3,3,mv3_col("gold"));xx+=17;}mv3_text(xx,G.y+22,parts[k],mv3_col("gold_light"),1.6);xx+=ui_text_w(parts[k],1.6);}}
    mv3_text(G.x+10,G.y+50,is_struct(e) ? spell_title(sel)+" - "+where : "Klick: Platz 1, Ziehen: Platz 1-3",c_white,.75);
    draw_set_color(mv3_col("gold"));draw_line(G.x+6,G.top-5,G.x+G.w-6,G.top-5);
    // rows
    var first=troom_list_first();
    for(var k=0;k<G.vis;k++){var i=first+k;if(i>=array_length(B))break;
        var sid=B[i],ry=G.top+k*G.rh,act=GetSpellData(sid).type==1,slot=troom_slot_of(sid),hv=!drag && point_in_rectangle(mx,my,G.x+3,ry,G.x+G.w-8,ry+G.rh-1);
        if(sid==sel){mv3_rect(G.x+3,ry+1,G.w-12,G.rh-3,make_color_rgb(84,64,22),.95);mv3_line_rect(G.x+3,ry+1,G.w-12,G.rh-3,mv3_col("gold_light"));}
        else if(slot>=0)mv3_rect(G.x+3,ry+1,G.w-12,G.rh-3,make_color_rgb(30,40,72),.95);
        else if(hv || (drag && i==L.row))mv3_rect(G.x+3,ry+1,G.w-12,G.rh-3,make_color_rgb(44,40,62),.95);
        mv3_text(G.x+9,ry+11,troom_no_text(i+1),act ? mv3_col("gold_light") : teal,.8);
        spell_ui_icon(sid,G.x+38,ry+1,32,true);
        mv3_text(G.x+76,ry+11,spell_title(sid),c_white,.8);
        if(!act)mv3_text(G.x+G.w-(slot>=0 ? 36 : 14),ry+12,"passiv",teal,.72,fa_right);
        if(slot>=0){var bx=G.x+G.w-32;mv3_rect(bx,ry+9,16,16,mv3_col("gold"));mv3_text(bx+8,ry+9,string(slot+1),mv3_col("ink"),.8,fa_center);}
    }
    // scroll bar
    var n=array_length(B),th=max(16,(G.bottom-G.top)*G.vis/n),ty=G.top+(G.bottom-G.top-th)*first/max(1,n-G.vis);
    mv3_rect(G.x+G.w-5,G.top,2,G.bottom-G.top,make_color_rgb(40,38,52));mv3_rect(G.x+G.w-6,ty,4,th,mv3_col("gold"));
    // rank of the chosen place, A/B, empty all places
    mv3_text(G.x+12,G.fy+4,"Rang fuer "+where,mv3_col("gold"),.72);
    for(var r=0;r<9;r++){var cx=G.rank.x+r*G.rank.cw,on=r<L.rank,cur=r==L.rank-1;
        mv3_rect(cx,G.rank.y,G.rank.cw-2,G.rank.h,cur ? mv3_col("blue") : (on ? make_color_rgb(40,58,112) : make_color_rgb(30,28,40)));
        mv3_line_rect(cx,G.rank.y,G.rank.cw-2,G.rank.h,cur ? mv3_col("gold_light") : mv3_col("navy_line"));
        mv3_text(cx+(G.rank.cw-2)/2,G.rank.y+5,string(r+1),cur ? c_white : (on ? make_color_rgb(200,210,240) : make_color_rgb(120,120,130)),.8,fa_center);}
    var Bt=troom_list_buttons(G);
    if(array_length(Bt)==2)mv3_text(G.x+12,G.ab_y+6,is_struct(e) ? "Keine Wahlraenge" : "",dim,.75);
    var tfk=troom_fusion_key(e);
    for(var k=0;k<array_length(Bt);k++){var b=Bt[k],hv=point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h),pb=b.id=="ab" && (tfk!="" ? fmc_pick("x"+tfk,b.r)=="b" : spell_variant_pick(sel,b.r)=="b");
        mv3_button(b.x,b.y,b.w,b.h,b.id=="ab" ? (tfk!="" ? "Fusion " : "Rang ")+string(b.r)+": "+(pb ? "B" : "A") : (b.id=="fuse" ? "Fusion" : "Plaetze leeren"),hv ? 1 : (pb ? 2 : 0),.75,b.id!="ab");}
    // the places of the bar: the chosen one framed; while dragging the fitting ones lit with their number, the others dim
    var S=troom_slots_gui(),want=drag ? (GetSpellData(B[L.row]).type==1 ? 0 : 1) : -1,p=.6+.4*sin(current_time/120);
    for(var k=0;k<array_length(S);k++){var q=S[k];
        if(!drag){if(q.g==L.sel.g && q.i==L.sel.i){draw_set_color(mv3_col("blue_light"));draw_rectangle(q.x-2,q.y-2,q.x+q.s+1,q.y+q.s+1,true);draw_rectangle(q.x-3,q.y-3,q.x+q.s+2,q.y+q.s+2,true);}continue;}
        if(q.g!=want){mv3_rect(q.x,q.y,q.s,q.s,c_black,.62);continue;}
        mv3_rect(q.x,q.y,q.s,q.s,mv3_col("gold_light"),.1+.12*p); // a fitting place glows, more under the pointer
        if(point_in_rectangle(mx,my,q.x-3,q.y-3,q.x+q.s+3,q.y+q.s+3))mv3_rect(q.x,q.y,q.s,q.s,c_white,.3);
        draw_set_alpha(p);draw_set_color(mv3_col("gold_light"));draw_rectangle(q.x-2,q.y-2,q.x+q.s+1,q.y+q.s+1,true);draw_rectangle(q.x-3,q.y-3,q.x+q.s+2,q.y+q.s+2,true);draw_set_alpha(1);
        mv3_rect(q.x+q.s/2-8,q.y-20,16,14,make_color_rgb(12,10,18),.85);mv3_text(q.x+q.s/2,q.y-19,string(q.i+1),mv3_col("gold_light"),.8,fa_center);}
    if(drag){var sid=B[L.row];spell_ui_icon(sid,mx-16,my-16,32,true);mv3_line_rect(mx-17,my-17,33,33,mv3_col("gold_light"));
        mv3_rect(mx-14,my+19,28,14,make_color_rgb(12,10,18),.85);mv3_text(mx,my+20,troom_no_text(L.row+1),mv3_col("gold_light"),.8,fa_center);}
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------------------------------------------------------- level, gear
function troom_level(_delta) {
    global.current_level=max(1,global.current_level+_delta);global.xp=0;global.xp_needed=progression_cost(global.current_level);
    if(instance_exists(ObjectPlayer)){apply_passives(ObjectPlayer);ObjectPlayer.hp=ObjectPlayer.max_hp;}
}
function troom_gear(_rarity) {
    if(_rarity<0){var s=equipment_slots();for(var i=0;i<array_length(s);i++)global.equipment[$ s[i]]=undefined;equipment_rebuild_cache();} // the cached stats go with the gear
    else equipment_equip(equipment_generate(equipment_random_slot(),_rarity,equipment_item_level()+_rarity));
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
}

// ---------------------------------------------------------------- spawning
function troom_enemy_kinds() {static k=[["warrior","Skelettkrieger"],["scout","Skelettspaeher"],["guard","Skelettwache"],["fairy","Waldfee"],["snake","Waldschlange"],["wisp","Irrwisch"],["wisp_elite","Irrwisch (Elite)"],["elite","Elite-Krieger"]];return k;}
function troom_spawn(_kind,_n) {
    if(!instance_exists(ObjectPlayer))return 0;
    var pl=ObjectPlayer,made=0;
    for(var i=0;i<_n;i++) {
        var a=i*137.5+random(30),d=240+random(120),e=population_spawn_enemy_base(clamp(pl.x+lengthdir_x(d,a),40,room_width-40),clamp(pl.y+lengthdir_y(d,a),40,room_height-40),"test");
        if(!instance_exists(e))continue;
        switch(_kind) {
            case "scout":e.max_hp=50*global.monster_hp_multiplier;e.damage=8*global.monster_damage_multiplier;e.base_move_speed=1.55;e.monster_scale=1.25;e.skeleton_role="scout";break;
            case "guard":e.max_hp=165*global.monster_hp_multiplier;e.damage=15*global.monster_damage_multiplier;e.base_move_speed=.82;e.monster_scale=1.65;e.skeleton_role="guard";foe_heavy_enable(e);break; // with its heavy strike (scripts/foe_heavy)
            case "fairy":case "snake":case "wisp":case "wisp_elite":forest_enemy_setup(e,_kind);break;
            case "elite":elite_force(e);break;
        }
        e.hp=e.max_hp;made++;
    }
    return made;
}
function troom_clear_enemies() {var T=troom();with(ObjectMonster)if(id!=T.dummy && !(variable_instance_exists(id,"boss_twin") && boss_twin))instance_destroy();}
function troom_boss(_id) {
    troom_clear_boss();
    if(_id=="hydra" && !hydra_world_ok()){troom_note("Die Hydra lebt im Versunkenen Tempel (Level 3)");return false;}
    var b=boss_spawn(_id);if(!instance_exists(b)){troom_note("Dieser Boss laesst sich gerade nicht rufen");return false;}
    hydra_test_place(b); // the hero in front of the pool (no-op for other bosses)
    return true;
}
function troom_clear_boss() {
    with(ObjectBossMonster){bv2_clear_owner(id);instance_destroy();}
    with(ObjectMonster)if(variable_instance_exists(id,"boss_twin") && boss_twin)instance_destroy(); // the second witch
    global.active_boss=noone;global.boss_exists=false;global.hostile_bullets=[];global.dult_cage=undefined;
}

// ---------------------------------------------------------------- the menu
/// Buttons of the menu: {id, x, y, w, h, label, on} (on: a switch that is on). Rebuilt every frame (labels change).
function troom_buttons() {
    var out=[],T=troom(),x0=350,yy=88,bw=270,bh=24,gap=6; // two columns in the middle; the abilities are in the list (troom_list_*)
    var add=function(_out,_id,_x,_y,_w,_h,_label,_on=false){array_push(_out,{id:_id,x:_x,y:_y,w:_w,h:_h,label:_label,on:_on});};
    // column 1: dummy, figure, gear, game minute, protection
    add(out,"dummy",x0,yy,bw,bh,instance_exists(T.dummy) ? "Puppe entfernen" : "Puppe aufstellen");yy+=bh+gap;
    add(out,"meter",x0,yy,bw,bh,"Schadenszaehler zuruecksetzen");yy+=bh+gap*3+18;
    var tw=floor((bw-2*gap)/3);
    add(out,"lv-1",x0,yy,tw,bh,"Stufe -1");add(out,"lv+1",x0+tw+gap,yy,tw,bh,"Stufe +1");add(out,"lv+10",x0+2*(tw+gap),yy,tw,bh,"Stufe +10");yy+=bh+gap;
    add(out,"tp10",x0,yy,tw,bh,"+10 Punkte");add(out,"tp100",x0+tw+gap,yy,tw,bh,"+100 Punkte");add(out,"respec",x0+2*(tw+gap),yy,tw,bh,"Talente neu");yy+=bh+gap;
    add(out,"talents",x0,yy,bw,bh,"Talente verteilen (T)");yy+=bh+gap;
    add(out,"heal",x0,yy,bw,bh,"Voll heilen");yy+=bh+gap;
    add(out,"god",x0,yy,bw,bh,"Unverwundbar: "+(dev_cheats().god ? "an" : "aus"),dev_cheats().god);yy+=bh+gap;
    add(out,"oneshot",x0,yy,bw,bh,"Jeder Treffer toetet: "+(dev_cheats().oneshot ? "an" : "aus"),dev_cheats().oneshot);yy+=bh+gap*3+18;
    add(out,"gear1",x0,yy,tw,bh,"Magisch");add(out,"gear2",x0+tw+gap,yy,tw,bh,"Selten");add(out,"gear3",x0+2*(tw+gap),yy,tw,bh,"Legendaer");yy+=bh+gap;
    add(out,"gear0",x0,yy,bw,bh,"Ausruestung ablegen");yy+=bh+gap*3+18;
    add(out,"min-5",x0,yy,tw,bh,"Minute -5");add(out,"min-1",x0+tw+gap,yy,tw,bh,"Minute -1");add(out,"min+1",x0+2*(tw+gap),yy,tw,bh,"Minute +1");yy+=bh+gap;
    add(out,"min+5",x0,yy,tw,bh,"Minute +5");
    // column 2: spawning
    var x2=660,y2=88,sw=270,hw=floor((sw-gap)/2);
    var kinds=troom_enemy_kinds();
    for(var i=0;i<array_length(kinds);i++)add(out,"en:"+kinds[i][0],x2+(i mod 2)*(hw+gap),y2+(i div 2)*(bh+gap),hw,bh,kinds[i][1]);
    y2+=ceil(array_length(kinds)/2)*(bh+gap);
    // count in steps of ten (user 05.12.2026): 1, 10, 20 ... 100; minus and plus at both ends of the field
    add(out,"cnt-",x2,y2,26,bh,"-");add(out,"count",x2+28,y2,hw-56,bh,"Anzahl: "+string(T.count));add(out,"cnt+",x2+hw-26,y2,26,bh,"+");
    add(out,"clear",x2+hw+gap,y2,hw,bh,"Monster entfernen");y2+=bh+gap*3+18;
    var bosses=[["mini_sentinel","Waldwaechter"],["mini_warden","Runenwaechter"],["mini_thornkeeper","Dornenhueter"],["behemoth","Sumpfbehemoth"],["twins","Zwillingshexen"],["storm_warden","Drache (Ultimate)"],["hydra","Hydra (Level 3)"]];
    var roster=court_roster();
    for(var i=0;i<array_length(roster);i++)array_push(bosses,[roster[i].id,roster[i].name]);
    for(var i=0;i<array_length(bosses);i++)add(out,"boss:"+bosses[i][0],x2+(i mod 2)*(hw+gap),y2+(i div 2)*(bh+gap),hw,bh,bosses[i][1]);
    y2+=ceil(array_length(bosses)/2)*(bh+gap);add(out,"noboss",x2,y2,sw,bh,"Boss entfernen");
    add(out,"close",x2,640,sw,30,pad_hint("Zurueck ins Spiel (P)","Zurueck ins Spiel (B)"));
    return out;
}
function troom_menu_step() {
    var T=troom(),mx=ui_mx(),my=ui_my(),B=troom_buttons(),click=mouse_check_button_pressed(mb_left) || pad_pressed("click");
    if(!click)return;
    for(var i=0;i<array_length(B);i++){var b=B[i];if(!point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h))continue;fg_sfx("ui_click");troom_action(b.id);return;}
}
/// Next spawn count in steps of ten (user 05.12.2026): 1 -> 10 -> 20 ... 100; the middle field goes on from 100 to 1.
function troom_count_step(_n,_dir) {if(_dir<0)return _n<=10 ? 1 : _n-10;return _n<10 ? 10 : (_n>=100 ? (_dir>1 ? 100 : 1) : _n+10);}
function troom_action(_id) {
    var T=troom();
    switch(_id) {
        case "dummy":if(instance_exists(T.dummy))troom_dummy_remove();else troom_dummy_spawn();return;
        case "meter":troom_meter_reset();return;
        case "lv-1":troom_level(-1);return;case "lv+1":troom_level(1);return;case "lv+10":troom_level(10);return;
        case "tp10":talent_test_points(10);return;case "tp100":talent_test_points(100);return;
        case "respec":talent_respec();if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);troom_note("Talente zurueckgesetzt");return;
        case "talents":troom_panel(false);talent_menu_open();return;
        case "heal":if(instance_exists(ObjectPlayer))ObjectPlayer.hp=ObjectPlayer.max_hp;return;
        case "god":dev_cheats().god=!dev_cheats().god;return;
        case "oneshot":dev_cheats().oneshot=!dev_cheats().oneshot;return;
        case "gear1":troom_gear(1);return;case "gear2":troom_gear(2);return;case "gear3":troom_gear(3);return;case "gear0":troom_gear(-1);return;
        case "min-5":troom_minute(T.minute-5);return;case "min-1":troom_minute(T.minute-1);return;case "min+1":troom_minute(T.minute+1);return;case "min+5":troom_minute(T.minute+5);return;
        case "count":T.count=troom_count_step(T.count,1);return;
        case "cnt+":T.count=troom_count_step(T.count,2);return;
        case "cnt-":T.count=troom_count_step(T.count,-1);return;
        case "clear":troom_clear_enemies();return;
        case "noboss":troom_clear_boss();return;
        case "close":troom_panel(false);return;
    }
    var c=string_pos(":",_id);if(c==0)return;
    var head=string_copy(_id,1,c-1),arg=string_delete(_id,1,c);
    switch(head) {
        case "en":troom_spawn(arg,T.count);return;
        case "boss":troom_panel(false);troom_boss(arg);return;
    }
}
/// Draw GUI: the damage box in the corner, the hint, and the menu when it is open.
function troom_draw_gui() {
    if(!troom_active())return;
    var T=troom(),M=T.meter,gw=display_get_gui_width();
    // damage box (always)
    var bx=gw-250,by=150,dps=troom_dps(),secs=M.first<0 ? 0 : M.clock-M.first;
    mv3_rect(bx,by,230,82,make_color_rgb(12,10,18),.8);mv3_line_rect(bx,by,230,82,mv3_col("gold"));
    mv3_text(bx+10,by+6,"Trainingspuppe",mv3_col("gold_light"),.85);mv3_text(bx+220,by+8,"Minute "+string(T.minute),make_color_rgb(200,190,160),.72,fa_right);
    mv3_text(bx+10,by+26,"DPS (5 s): "+string(round(dps)),c_white,.8);
    mv3_text(bx+10,by+44,"Gesamt: "+string(round(M.total))+" in "+string_format(secs,0,1)+" s",c_white,.75);
    mv3_text(bx+10,by+60,"Groesster Treffer: "+string(round(M.maxhit)),c_white,.75);
    if(!T.panel){mv3_text(bx,by+90,pad_hint("P: Testmenue","View: Testmenue"),make_color_rgb(200,190,160),.75);}
    if(!T.panel){troom_note_draw(gw/2-280,572,560);return;} // above the bar of the abilities
    // menu
    draw_set_alpha(.82);draw_set_color(make_color_rgb(8,10,20));draw_rectangle(0,0,gw,display_get_gui_height(),false);draw_set_alpha(1);
    mv3_text(gw/2,24,"TESTRAUM",mv3_col("gold_light"),1.6,fa_center);
    mv3_text(gw/2,48,"Faehigkeiten: Liste am linken Rand im Spiel (L blendet sie aus und ein)",make_color_rgb(200,190,160),.75,fa_center);
    var mx=ui_mx(),my=ui_my(),B=troom_buttons();
    // a heading above the first button of every group
    var heads=[["dummy","Puppe"],["lv-1","Figur  (Stufe "+string(global.current_level)+", "+string(global.talent_points)+" Talentpunkte)"],["gear1","Ausruestung (ein Teil je Klick)"],
        ["min-5","Spielminute "+string(T.minute)+" (Staerke der Monster)"],["en:warrior","Monster rufen"],["boss:mini_sentinel","Bosse (alle Faehigkeiten)"]];
    for(var h=0;h<array_length(heads);h++)for(var i=0;i<array_length(B);i++)if(B[i].id==heads[h][0])mv3_text(B[i].x,B[i].y-22,heads[h][1],mv3_col("gold"),.9);
    // one cut per row of a column: when one label needs the regular cut, its whole row takes it (no bold next to regular)
    var tight={};for(var i=0;i<array_length(B);i++){var b=B[i];if(ui_text_w(string_upper(b.label),1)>b.w-10)tight[$ string(b.y)+"_"+string(b.x<640 ? 0 : 1)]=true;}
    for(var i=0;i<array_length(B);i++){var b=B[i],hv=point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h);
        mv3_button(b.x,b.y,b.w,b.h,b.label,hv ? 1 : (b.on ? 2 : 0),.75,!variable_struct_exists(tight,string(b.y)+"_"+string(b.x<640 ? 0 : 1)));}
    troom_note_draw(660,540,270); // the answer to the last click, below the bosses (inside their column)
}
/// Short answer to a click (full slots, a boss that cannot come), on a dark backing so it reads over the world.
function troom_note_draw(_x,_y,_w) {
    var T=troom();if(T.note_t<=0)return;
    draw_set_font(-1);var tw=(_w-16)/.85,h=ui_text_ext_h(T.note,16,tw,.85)+8;
    mv3_rect(_x,_y-4,_w,h,make_color_rgb(12,10,18),.85);
    draw_set_color(make_color_rgb(255,140,120));draw_set_halign(fa_center);draw_set_valign(fa_top);ui_text_ext(_x+_w/2,_y,T.note,16,tw,.85);
    draw_set_halign(fa_left);
}
