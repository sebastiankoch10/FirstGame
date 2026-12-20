/// Native feature checks (talents, equipment, spell VFX, character screen) for all three classes.
/// Injected only into the isolated copy built by tests/tools/run_feature_smoke.py.
function gp_key_down(_key) {return global.ft_hold_key==_key;}
function gp_key_pressed(_key) {return global.ft_press_key==_key;}
function gp_mouse_down(_button) {return global.ft_mouse_hold==_button;}
function gp_mouse_pressed(_button) {return global.ft_mouse_press==_button;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x+200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return global.ft_mx;}
function gp_gui_y(_device) {return global.ft_my;}
function ft_check(_ok,_msg) {
    global.ft_checks++;
    var tag=global.ft_classes[global.ft_class];
    if(!_ok){global.ft_failed=true;array_push(global.ft_failures,tag+" "+_msg);show_debug_message("FEATURE FAIL "+tag+" "+_msg);}
    else show_debug_message("FEATURE PASS "+tag+" "+_msg);
}
function ft_init() {
    if(variable_global_exists("ft_ready"))return;
    global.ft_ready=true;global.ft_checks=0;global.ft_failed=false;global.ft_failures=[];global.ft_metrics={};
    global.bp_crowd_off=true; // the crowd fire of the bullet hell only runs in its own check (10.12.2026)
    global.ft_classes=["Sword","Mage","Ranger","Samurai"];global.ft_class=0;global.ft_stage=0;global.ft_frame=0;
    global.ft_hold_key=-1;global.ft_press_key=-1;global.ft_mouse_press=-1;global.ft_mouse_hold=-1;global.ft_mx=-100;global.ft_my=-100;
    global.ft_shot="";global.ft_world_shot="";global.ft_done=false;
}
function ft_show_error(_msg,_abort=false) {show_debug_message("FEATURE_EXCEPTION show_error "+string(_msg));throw string(_msg);}
function ft_menu_tick() {
    ft_init();
    global.ft_press_key=-1;global.ft_hold_key=-1;global.ft_mouse_press=-1;
    if(global.ft_done){show_debug_message("FEATURE_RESULT "+json_stringify({passed:!global.ft_failed,checks:global.ft_checks,failures:global.ft_failures,metrics:global.ft_metrics}));game_end();return;}
    if(global.ft_stage!=0)return;
    menu_mode="main";run_resume_delete();menu_activate(0);menu_activate(global.ft_class); // a new run, not the kept one (K74)
    global.ft_stage=1;global.ft_frame=0;menu_activate(0);
}
function ft_clear() {with(ObjectMonster)instance_destroy();with(ObjectBossMonster)instance_destroy();with(ObjectElementParticle)instance_destroy();with(ObjectChest)instance_destroy();with(ObjectMagnetOrb)instance_destroy();global.active_boss=noone;global.boss_exists=false;var _es=element_state();for(var _i=0;_i<ELEMENT_COUNT;_i++){_es.orb_full[_i]=false;_es.orb_p[_i]=0;} // K54: no orb step opens after a test's level-up
}
/// A spot of the 3D level where nothing blocks within _r px, searched in rings around the start (movement tests need
/// open ground; the floor plan has walls, pillars, trees and the pieces of the places).
function ft_free_spot(_r) {
    var s=w3_level().start;
    for(var d=0;d<2400;d+=48)for(var a=0;a<360;a+=30){var xx=s[0]+lengthdir_x(d,a),yy=s[1]+lengthdir_y(d,a);if(!scenery_point_blocked(xx,yy-6,_r))return [xx,yy];}
    return [s[0],s[1]];
}
function ft_spawn_dummy(_x,_y) {var e=instance_create_layer(_x,_y,"Instances",ObjectMonster);e.hp=99999;e.max_hp=99999;e.damage=0;e.base_move_speed=0;return e;}
function ft_count(_obj) {return instance_number(_obj);}
function ft_controller_tick() {
    ft_init();
    global.ft_press_key=-1;global.ft_mouse_press=-1;
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,cls=global.ft_classes[global.ft_class];
    global.ft_frame++;
    if(global.ft_stage!=13 && !global.game_over)pl.hp=pl.max_hp; // keep the bot alive: these are feature checks, not survival runs
    global.next_levelup_time=999999; // no automatic level-up popups during the feature stages
    switch(global.ft_stage) {
        case 1:
            if(global.ft_frame<20)return;
            ft_clear();
            ft_check(global.selected_character==cls,"class selected");
            ft_check(global.talent_points==0 && global.talent_spent==0,"run starts with 0 talent points");
            var eq_empty=true,s=equipment_slots();for(var i=0;i<6;i++)if(is_struct(global.equipment[$ s[i]]))eq_empty=false;
            ft_check(eq_empty && array_length(global.equipment_backpack)==0,"run starts without equipment");
            ft_check(pl.armor_flat==0 && pl.weapon_damage_mult==1,"no gear: armor 0, weapon multiplier 1");
            global.ft_base_hp=pl.max_hp;global.ft_base_speed=pl.moveSpeed;global.ft_base_power=pl.player_power;
            global.ft_stage=2;global.ft_frame=0;break;
        case 2: // talent points and rules
            // since 30.11.2026 a run gives no talent points; they come from the account level (scripts/savegame)
            var sv=savegame_state();
            ft_check(sv.run_open && sv.xp==0 && savegame_points_total()==0,"a test run starts with an empty account in memory");
            ft_check(savegame_level_of(savegame_level_total(1)-1)==0 && savegame_level_of(savegame_level_total(1))==1 && savegame_level_of(savegame_level_total(3))==3 && savegame_level_total(2)>2*savegame_level_total(1),"account levels follow the experience curve and cost more each time");
            global.talent_flash=0;savegame_xp_add(savegame_level_total(3)); // no talent_account_sync: the points arrive at once (K60)
            ft_check(savegame_level()==3 && global.talent_points==3 && global.talent_points_meta==3 && global.talent_flash>0,"experience raises the account: three levels give three talent points at once, also in a run (K60)");
            var own=cls=="Sword" ? "s_edge" : (cls=="Mage" ? "m_power" : (cls=="Samurai" ? "k_edge" : "r_tips")),foreign=cls=="Sword" ? "m_power" : "s_edge";
            var gated=talent_core_id(); // the first large node: in the net it hangs on the second node of the class value (15.12.2026: the old cost)
            ft_check(talent_block_reason(foreign)!="" && !talent_invest(foreign),"other class talent "+foreign+" is rejected");
            ft_check(!talent_invest(gated) && talent_rank(gated)==0,"locked talent "+gated+" cannot be bought early");
            ft_check(talent_invest(own) && talent_rank(own)==1 && global.talent_points==2 && !talent_requirements_met(gated),"invest "+own+": the node beside the compass; "+gated+" is not reached yet");
            ft_check(talent_invest(own) && talent_rank(own)==2,"invest "+own+" rank 2: the next node of the net");
            ft_check(talent_requirements_met(gated),"requirement of "+gated+" fulfilled after 2 ranks (it is a neighbour of the second node)");
            ft_check(talent_invest(gated) && talent_rank(gated)==1 && global.talent_points==0,"invest gated talent "+gated);
            ft_check(!talent_invest("g_vigor"),"no investment without points");
            talent_grant(3);
            ft_check(talent_invest("g_vigor") && talent_invest("g_vigor"),"general talent g_vigor x2");
            apply_passives(pl);
            ft_check(pl.max_hp==global.ft_base_hp+12,"g_vigor rank 2 adds 12 max HP ("+string(pl.max_hp)+")");
            ft_check(talent_invest("g_stride"),"general talent g_stride");apply_passives(pl);
            ft_check(abs(pl.moveSpeed-global.ft_base_speed*1.03)<.001,"g_stride rank 1 = +3% speed");
            if(cls=="Sword")ft_check(abs(talent_stat("sword_dmg_pct")-.12)<.0001 && talent_stat("power")==0,"sword talent stats only");
            if(cls=="Mage"){ft_check(talent_stat("power")==2 && talent_stat("sword_dmg_pct")==0,"mage talent stats only");ft_check(pl.player_power==global.ft_base_power+2,"m_power adds power");}
            if(cls=="Ranger")ft_check(abs(talent_stat("ranger_dmg_pct")-.16)<.0001 && talent_stat("sword_dmg_pct")==0,"ranger talent stats only");
            var maxed=talent_find(own);while(talent_rank(own)<maxed.max){talent_grant(1);talent_invest(own);}
            talent_grant(1);ft_check(!talent_invest(own) && talent_block_reason(own)=="Maximaler Rang erreicht","max rank enforced");
            // Talents persist between runs in the real game only (decision 25.11.2026); renamed test builds stay per run.
            ft_check(!talent_persistent(),"test build keeps talents per run (no ini side effects)");
            // Points of the account are spent first and are permanent; points granted inside a session are not.
            ft_check(global.talent_spent_meta==3 && talent_rank_meta(own)==2 && talent_rank_meta(gated)==1,"the account points were spent first and are permanent");
            global.talent_persist_override=true;file_delete(savegame_talent_file());
            var keep_meta=talent_rank_meta(own),keep_mp=global.talent_points_meta,keep_ms=global.talent_spent_meta;
            talent_save();talent_reset_run();
            ft_check(talent_rank(own)==keep_meta && talent_rank(gated)==talent_rank_meta(gated) && global.talent_points==keep_mp && global.talent_spent==keep_ms,"only talents bought with account points survive a new run");
            ft_check(talent_respec() && talent_rank(own)==0 && global.talent_spent==0 && global.talent_points_meta==keep_mp+keep_ms,"respec refunds the permanent points");
            talent_reset_run();ft_check(talent_rank(own)==0 && global.talent_points==keep_mp+keep_ms,"respec is saved for the next run");
            // the net (15.12.2026): a save of the tree before it gets every point back once and loses its ranks per talent
            file_delete(savegame_talent_file());ini_open(savegame_talent_file());ini_write_real(cls,"meta_spent",3);ini_write_real(cls,"m_"+own,3);ini_close();
            talent_reset_run();ini_open(savegame_talent_file());var nv=ini_read_real(cls,"net",-1),old_key=ini_key_exists(cls,"m_"+own);ini_close();
            ft_check(global.talent_spent_meta==0 && talent_rank(own)==0 && global.talent_points==savegame_points_total() && nv==talent_net().version && !old_key,"a save of the old tree gets its points back once and is written as a net (version "+string(nv)+")");
            // learning and unlearning along the net: a node in the middle of a way stays, its end goes back; the large
            // nodes keep their order
            talent_invest(own);talent_invest(own);talent_invest(own);
            ft_check(talent_node_refund_block_reason(own)!="" && !talent_node_refund(own) && talent_node_refund(own+"/3") && talent_rank(own)==2,"unlearn: the rest must stay tied to the compass, the end of a way goes back");
            var fl=talent_big_definitions(),flow_id="";for(var i=0;i<array_length(fl);i++)if(fl[i].tree==cls && array_contains(fl[i].hits,4))flow_id=fl[i].id;
            talent_grant(40);talent_learn_to(gated,1);
            ft_check(talent_rank(gated)==1 && string_pos("Erst",talent_node_block_reason(flow_id))==1 && !talent_learn_to(flow_id,1),"the second large node waits until the first one has all its nodes ("+talent_node_block_reason(flow_id)+")");
            ft_check(talent_learn_to(gated,2) && talent_learn_to(flow_id,1) && weapon_hits_unlocked()==6 && talent_node_refund_block_reason(gated+"/2")!="","with the first large node complete the second one is learned; the first one cannot lose a part under it");
            talent_respec();talent_reset_run();
            file_delete(savegame_talent_file());global.talent_persist_override=false;savegame_state().xp=0;talent_reset_run(); // the further stages start without account points
            // Weapon levels are gone (order 28.11.): no card in the offers, the weapon look stays on tier 1.
            var offered=false;repeat(40){spell_choices_v2("chest");for(var oi=0;oi<array_length(global.spell_options);oi++)if(global.spell_options[oi].id==-2 || global.spell_options[oi].type=="weapon")offered=true;global.game_paused=false;global.chest_collected=false;}
            ft_check(!offered && !learn_spell(-2) && weapon_visual_tier()==1,"no weapon upgrade card in 40 offers; the weapon look stays on tier 1");
            // rank 9 (user order 05.12.2026: the Haki stage is gone, rank 9 is not stronger): a complete build gets the
            // information card, never an empty choice; rank 9 deals what its values say, no extra factor
            var keep_a=global.active_spells,keep_p=global.passive_spells,cat=spell_catalog();global.active_spells=[];global.passive_spells=[];
            for(var ci=0;ci<array_length(cat);ci++){var cd=cat[ci];if(!cd.implemented || !spell_in_pool(cd))continue;var act=cd.type==SPELL_TYPE.ACTIVE;if(array_length(act ? global.active_spells : global.passive_spells)>=spell_slot_limit(act))continue;repeat(9)learn_spell(cd.id);}
            spell_choices_v2("levelup");
            ft_check(array_length(global.active_spells)==3 && array_length(global.passive_spells)==3 && array_length(global.spell_options)==1 && array_contains(["info","fusion","duo"],global.spell_options[0].type),"a complete build gets the information card, no awakening cards ("+string(array_length(global.active_spells))+"/"+string(array_length(global.passive_spells))+"/"+string(array_length(global.spell_options))+")");
            var aw_id=global.active_spells[0].id,aw_e=spell_entry(aw_id),aw_dummy=ft_spawn_dummy(pl.x+300,pl.y),aw_hp=aw_dummy.hp,aw_keep=pl.crit_chance;pl.crit_chance=0;
            aw_e.level=8;apply_attack_damage(aw_dummy,100,pl,aw_id);var aw_plain=aw_hp-aw_dummy.hp;aw_hp=aw_dummy.hp;aw_e.level=9;
            apply_attack_damage(aw_dummy,100,pl,aw_id);
            ft_check(!learn_spell(aw_id) && abs((aw_hp-aw_dummy.hp)-aw_plain)<=1 && !variable_global_exists("spell_awake_fx_frame") && !script_exists(asset_get_index("spell_awake")),"rank 9 has no Haki stage: the same hit deals the same damage on rank 8 and 9 ("+string(aw_plain)+" -> "+string(aw_hp-aw_dummy.hp)+")");
            var aw_p=global.passive_spells[0].id,aw_pe=spell_entry(aw_p);aw_pe.level=8;var aw_v8=json_stringify(pv3_values(aw_p,9));aw_pe.level=9;
            ft_check(json_stringify(pv3_values(aw_p,9))==aw_v8 && tech_row(9)==tech_row(6) && asset_get_index("spr_tech_haki_n")<0,"a passive on rank 9 works with its rank-9 values only; rank 9 shows the form of rank 6, no Haki ring");
            // damage numbers stay readable (visual-qa 09.12.2026: two 22 read as "222", numbers on the health bar): two at
            // once on one target stand a line apart above its health bar, a flurry adds up instead of covering the field
            var dn=ft_spawn_dummy(pl.x+200,pl.y+80),dn_keep=global.damage_labels,dn_mode=gf_dmg_mode();global.damage_labels=[];global.gf_dmg_lv=0; // "Alle" (K76)
            damage_number_add(dn,22,0);damage_number_add(dn,22,0);
            var dn_a=global.damage_labels[0],dn_b=global.damage_labels[1],dn_gap=damage_label_y(dn_a)-damage_label_y(dn_b);
            repeat(20)damage_number_add(dn,5,0);
            var dn_n=array_length(global.damage_labels),dn_sum=0;for(var di=0;di<dn_n;di++)dn_sum+=global.damage_labels[di].amount;
            ft_check(dn_gap>=DMG_LINE && dn_a.y<dn.y-40*dn.monster_scale-2 && dn_n<=1+DMG_STACK/DMG_LINE && dn_sum==144,"damage numbers on one target: two at once stand a line apart above its health bar, a flurry adds up ("+string(dn_gap)+" px, "+string(dn_n)+" numbers, sum "+string(dn_sum)+")");
            // K76: "Zusammengefasst" adds the hits of one target into one number, a crit stays its own amber number; "Aus" adds none
            global.damage_labels=[];global.gf_dmg_lv=1;damage_number_add(dn,22,0);damage_number_add(dn,22,0);damage_number_add(dn,30,0,false,true);
            var dn_sum1=array_length(global.damage_labels)==2 && global.damage_labels[0].amount==44 && global.damage_labels[1].crit && global.damage_labels[1].color==DMG_CRIT_COL;
            global.damage_labels=[];global.gf_dmg_lv=2;damage_number_add(dn,22,0);var dn_off=array_length(global.damage_labels)==0;
            ft_check(dn_sum1 && dn_off,"K76: summed-up damage numbers add per target, a crit stays its own amber number, Aus shows none");
            global.gf_dmg_lv=dn_mode;global.damage_labels=dn_keep;instance_destroy(dn);
            // K78: heal numbers follow the life of the hero. Heals in quick succession grow one number, a larger maximum is
            // no heal, "Alle" gives each heal its own number, "Aus" shows none
            var hn_keep=variable_global_exists("heal_labels") ? global.heal_labels : [],hn_mode=gf_dmg_mode(),hn_hp=pl.hp,hn_max=pl.max_hp;
            global.heal_labels=[];global.gf_dmg_lv=1;pl.hp=max(1,pl.max_hp-60);heal_numbers_step(1/60);heal_numbers_step(1/60);
            pl.hp+=7;heal_numbers_step(1/60);pl.hp+=5;heal_numbers_step(1/60);
            var hn_one=array_length(global.heal_labels)==1 && global.heal_labels[0].amount==12;
            pl.max_hp+=10;pl.hp+=10;heal_numbers_step(1/60);var hn_grow=array_length(global.heal_labels)==1 && global.heal_labels[0].amount==12;
            pl.max_hp=hn_max;pl.hp=max(1,pl.max_hp-60);heal_numbers_step(1/60);
            global.heal_labels=[];global.gf_dmg_lv=0;pl.hp+=4;heal_numbers_step(1/60);pl.hp+=4;heal_numbers_step(1/60);var hn_all=array_length(global.heal_labels)==2;
            global.heal_labels=[];global.gf_dmg_lv=2;pl.hp+=4;heal_numbers_step(1/60);var hn_off=array_length(global.heal_labels)==0;
            ft_check(hn_one && hn_grow && hn_all && hn_off,"K78: quick heals grow one green number, a larger maximum is no heal, Alle gives each its own, Aus none (one "+string(hn_one)+", grow "+string(hn_grow)+", all "+string(hn_all)+", off "+string(hn_off)+")");
            global.gf_dmg_lv=hn_mode;global.heal_labels=hn_keep;pl.hp=hn_hp;heal_numbers_step(1/60);
            // K78: the list behind the buff bar: the poison of a boss is a debuff with its time left, a mark from outside
            // carries its stacks, debuffs stand behind everything else
            var bf_has=variable_instance_exists(pl,"boss_poison_time"),bf_pt=bf_has ? pl.boss_poison_time : 0,bf_pd=bf_has ? pl.boss_poison_dps : 0,bf_marks=variable_global_exists("buff_marks") ? global.buff_marks : [];
            global.buff_marks=[];pl.boss_poison_time=3;pl.boss_poison_dps=4;buff_mark("ft_mark",2,"Probe","Probe","Test",4,5,3);
            var bf_L=buff_list(),bf_poison=false,bf_mark=false,bf_order=true,bf_seen=false;
            for(var bi=0;bi<array_length(bf_L);bi++){var bo=bf_L[bi];
                if(bo.kind==2)bf_seen=true;else if(bf_seen)bf_order=false;
                if(bo.key=="poison" && bo.kind==2 && bo.t>0)bf_poison=true;
                if(bo.key=="ft_mark" && bo.kind==2 && bo.n==3 && bo.t>0)bf_mark=true;}
            ft_check(bf_poison && bf_mark && bf_order,"K78: the buff list shows the poison of a boss and a mark from outside as debuffs behind the buffs (poison "+string(bf_poison)+", mark "+string(bf_mark)+", order "+string(bf_order)+", n "+string(array_length(bf_L))+")");
            pl.boss_poison_time=bf_pt;pl.boss_poison_dps=bf_pd;global.buff_marks=bf_marks;
            // K4 (1.12.2026): with everything awakened the levels go on, without a choice
            global.game_paused=false;global.levelup_active=false;global.spell_options=[];
            var lv_a=global.current_level,nx_a=global.next_levelup_time;global.next_levelup_time=0;global.xp=global.xp_needed;
            ft_check(progression_try_level() && global.current_level==lv_a+1 && !global.levelup_active && !global.game_paused,"a complete, awakened build keeps levelling without a choice (level growth only)");
            global.current_level=lv_a;global.xp=0;global.xp_needed=progression_cost(lv_a);global.next_levelup_time=nx_a;apply_passives(pl);
            pl.crit_chance=aw_keep;instance_destroy(aw_dummy);
            global.game_paused=false;global.levelup_active=false;global.spell_options=[];global.active_spells=keep_a;global.passive_spells=keep_p;apply_passives(pl);
            // HUD (concept A, user 10.12.2026, K55): on the grid of the world; the bar of the abilities centred at the bottom,
            // the time at the top middle, life globe left of the bar, element orbs right of it, the map top right.
            var hl=hud_layout(),hc=hud_corner(),hm=hud_map(),gw=display_get_gui_width();
            ft_check(abs((hl.x0+hl.x1)*.5-HUD_W*.5)<=1 && hl.y+hl.size<=HUD_H-12 && hl.py1<HUD_H && hl.timer_y<20 && hl.size==72 && hl.icon==64,"the ability bar is centred at the bottom of the HUD canvas, the round time at the top middle (K75: places of 72, symbols of 64; "+string(hl.x0)+"-"+string(hl.x1)+" of "+string(HUD_W)+")");
            ft_check(hl.passive_x>hl.active_x+(hl.na-1)*hl.pitch+hl.size && hl.xp_y<hl.y && hl.xp_y>=hl.py0-4 && hl.combo_y+8<hl.xp_y-4 && 9*34+8*6<=hl.pw,"actives, a seam, passives on one plate; experience along its upper edge, the auto-hit sequence above it (K75: nine hits fit over the plate)");
            var hO=hud_orbs(hl),hin=true,hclear=true;for(var i=0;i<array_length(hO);i++){var o=hO[i];if(o.x+hl.orb_r+2>HUD_W || o.y+hl.orb_r+2>HUD_H || o.y-hl.orb_r-2<hc.my+hc.size)hin=false;if(o.x-hl.orb_r<=hl.x1 && o.y+hl.orb_r>=hl.xp_y-4)hclear=false;}
            ft_check(hl.gx+hl.gr+2<hl.px0 && hl.ex-hl.gr-2>hl.x1 && hclear && hin && hc.mx+hc.size<=HUD_W-6 && hc.my<=40,"life globe on the left end of the plate, the element globe on its right end with the arc of containers clear of the places, inside the HUD and below the map, the map top right (K75)");
            ft_check(abs(hud_gx(HUD_W)-hud_gx(0)-HUD_W*hm.sx)<.01 && abs(hud_gx(0)-hm.x)<.01 && hm.sx>0,"HUD pixels map onto the picture of the game (K75: the canvas of the interface kit)");
            var hW=element_level_weights(),hgap=99;for(var i=1;i<array_length(hO);i++)hgap=min(hgap,point_distance(hO[i].x,hO[i].y,hO[i-1].x,hO[i-1].y));
            ft_check(array_length(hO)==ELEMENT_COUNT && hgap>=2*hl.orb_r+2 && hud_orb_at(hl,hO[1].x,hO[1].y)==1,"all seven containers on the arc, none overlapping, the pointer finds them (K57, closest "+string(round(hgap))+")");
            // K71: an element orb gives its container a charge; charges add up, the drag menu spends one at a time
            var hes=element_state(),hel=element_index(hW[0][0]),hn0=hes.orb_n[hel],hf0=hes.orb_full[hel],hd0=hes.orbs_done;
            hes.orb_n[hel]=0;hes.orb_full[hel]=false;var empty=element_orb_state(hel);element_orb_grant(hel,false);var one=element_orb_state(hel);element_orb_grant(hel,false);var two=element_orb_state(hel);
            element_orb_spend(hel);var back=element_orb_state(hel);
            ft_check(!empty.full && empty.fill==0 && one.full && one.fill==1 && two.n==2 && back.n==1 && back.full && hes.orbs_done==hd0+2,"an element orb gives its container a charge, charges add up, the drag menu spends one at a time (K71)");
            hes.orb_n[hel]=hn0;hes.orb_full[hel]=hf0;hes.orbs_done=hd0;hes.drain[hel]=0;
            draw_set_font(-1);
            ft_check(64+uk_text_w("99 Talentpunkte",UKF_HUDB,20)+14+30<hl.gx-hl.ring,"the talent hint stays clear of the life globe (HUD pixels, K75)");
            // Player figures (order 29.11., hero and Arkanistin since 03.12.): the delivered designs are the only models. Every
            // state exists in the five drawn directions with one frame count per state; the three right-hand directions are
            // mirrors. A canvas may be wider or taller than 160 for poses that reach far; the origin stays on the body axis
            // (middle) and one row below the feet (15 px above the bottom), as in the 160 px cells (80/145).
            var pm_actor=player_actor(cls),pm_acts=player_actions(pm_actor),pm_drawn=["down","down_left","left","up_left","up"],pm_ok=true,pm_bad="";
            for(var pa_i=0;pa_i<array_length(pm_acts);pa_i++) {
                var pm_n=-1;
                for(var pd=0;pd<5;pd++) {
                    var pm_s=asset_get_index("spr_fg_"+pm_actor+"_"+pm_acts[pa_i]+"_"+pm_drawn[pd]);
                    if(!sprite_exists(pm_s) || sprite_get_width(pm_s)<160 || sprite_get_height(pm_s)<160 || sprite_get_xoffset(pm_s)*2!=sprite_get_width(pm_s) || sprite_get_yoffset(pm_s)!=sprite_get_height(pm_s)-15 || (pm_n>=0 && sprite_get_number(pm_s)!=pm_n)){pm_ok=false;pm_bad=pm_acts[pa_i]+"_"+pm_drawn[pd];}
                    else pm_n=sprite_get_number(pm_s);
                }
            }
            ft_check(pm_ok && array_length(pm_acts)==((cls=="Sword" || cls=="Mage" || cls=="Samurai") ? 21 : 18),"figure "+pm_actor+": every state in the five drawn directions, cells of at least 160 px, origin on the body axis one row below the feet, one frame count per state"+(pm_bad!="" ? " (first fault "+pm_bad+")" : ""));
            var pm_dirs=["right","up_right","up","up_left","left","down_left","down","down_right"],pm_mirror=0,pm_set={},pm_pairs=true;
            for(var pd=0;pd<8;pd++) {
                var pa=player_visual_asset(pm_actor,"walk",pm_dirs[pd],1);
                if(pa.mirror<0)pm_mirror++;
                if(sprite_exists(pa.sprite))pm_set[$ sprite_get_name(pa.sprite)]=1;
            }
            pm_pairs=player_visual_asset(pm_actor,"walk","right",1).sprite==player_visual_asset(pm_actor,"walk","left",1).sprite && player_visual_asset(pm_actor,"hurt","up_right",1).sprite==player_visual_asset(pm_actor,"hurt","up_left",1).sprite && player_visual_asset(pm_actor,"death","down_right",1).sprite==player_visual_asset(pm_actor,"death","down_left",1).sprite;
            ft_check(pm_mirror==3 && array_length(variable_struct_get_names(pm_set))==5 && pm_pairs,"eight directions from five drawn sprites, the right-hand three mirrored ("+string(pm_mirror)+" mirrored, "+string(array_length(variable_struct_get_names(pm_set)))+" sprites)");
            // auto-hit poses (Codex 03.12.2026): hero and Arkanistin have a sheet for every hit, since 07.12.2026 the Samurai too
            // (her heavy hits); the Waldlaeufer for 7-9, his other hits play the attack pose of the chain stage
            var hp_all=pm_actor=="hero" || pm_actor=="arcanist" || pm_actor=="samurai";
            if(hp_all)ft_check(sprite_get_name(player_visual_asset(pm_actor,"attack","down",1,7).sprite)=="spr_fg_"+pm_actor+"_hit7_down" && sprite_get_name(player_visual_asset(pm_actor,"attack","down",2,0).sprite)=="spr_fg_"+pm_actor+"_hit2_down" && player_visual_asset(pm_actor,"attack","down",1,9).hit==9,"hits 1-9 of "+pm_actor+" play their own pose sheets (legacy: the stage picks hit 1-4)");
            else ft_check(sprite_get_name(player_visual_asset(pm_actor,"attack","down",1,8).sprite)=="spr_fg_"+pm_actor+"_hit8_down" && sprite_get_name(player_visual_asset(pm_actor,"attack","down",2,5).sprite)=="spr_fg_"+pm_actor+"_attack2_down" && sprite_get_name(player_visual_asset(pm_actor,"attack","down",3,0).sprite)=="spr_fg_"+pm_actor+"_attack3_down","hits 7-9 of "+pm_actor+" play their own sheets, 1-6 the attack pose of the chain stage");
            var hc_ok=true,hc_bad="";
            for(var hk=1;hk<=9;hk++){if(!player_hit_has(pm_actor,hk))continue;var hcn=-1,hcc=player_hit_contact(pm_actor,hk);
                for(var pd=0;pd<5;pd++){var hs=asset_get_index("spr_fg_"+pm_actor+"_hit"+string(hk)+"_"+pm_drawn[pd]);if(!sprite_exists(hs) || (hcn>=0 && sprite_get_number(hs)!=hcn)){hc_ok=false;hc_bad="hit"+string(hk)+"_"+pm_drawn[pd];}else hcn=sprite_get_number(hs);}
                if(hcc<0 || hcc>=hcn){hc_ok=false;hc_bad="contact of hit"+string(hk);}}
            ft_check(hc_ok,"every own hit sheet of "+pm_actor+" exists in five directions and names its contact frame inside it"+(hc_bad!="" ? " (first fault "+hc_bad+")" : ""));
            ft_check(player_hit_frame(6,3,0,10,30)==0 && player_hit_frame(6,3,9.9,10,30)==2 && player_hit_frame(6,3,10,10,30)==3 && player_hit_frame(6,3,29,10,30)==5 && player_hit_frame(4,0,0,4,16)==0,"the contact frame of a hit sheet shows exactly when the blow lands (wind-up before, follow-through after)");
            var sw=atl_stage_window(atl_get("sword_chain"),3);ft_check(sw.tw==34 && sw.tc==42 && sw.te==56,"chain stage window of the timeline: windup, blow, end ("+string(sw.tw)+"/"+string(sw.tc)+"/"+string(sw.te)+")");
            // bands of the auto hits (K52, user 10.12.2026; scripts/hit_bands): every hit leaves its bands in their narrow width,
            // shots none (they pull their band in flight); the boards of Codex are gone
            if(cls!="Samurai") {
                var hbL=[],hb_bad="",hb_want=cls=="Sword" ? [1,1,2,1,2,2,2,2,2] : (cls=="Mage" ? [0,1,2,1,0,3,1,3,1] : [0,0,0,14,0,18,0,0,22]);
                for(var hk=1;hk<=9;hk++) {
                    var hn0=array_length(hbL);
                    if(cls=="Sword")hb_sword_hit(hk,100,100,0,58,116,1,master_hit_shape(hk,116,58).wave,0,hbL);
                    else {var hm=weapon_move_numbers(cls)[hk-1];hb_class_hit(cls=="Mage",hk,100,100,0,300,100,hm.radius,hm.waves,0,hbL);}
                    if(array_length(hbL)-hn0!=hb_want[hk-1])hb_bad+=string(hk)+":"+string(array_length(hbL)-hn0)+" ";
                    for(var hi=hn0;hi<array_length(hbL);hi++){var hf=hbL[hi];if(hf.w<4 || hf.w>12 || hf.cpp<=1 || hf.el!=0)hb_bad+=string(hk)+"w ";}
                }
                ft_check(hb_bad=="" && asset_get_index("spr_fx_atk_sword_hit1")<0,"every auto hit of "+cls+" leaves its bands, 5-10 px wide and steel without an element; no board of Codex is left"+(hb_bad!="" ? " ("+hb_bad+")" : ""));
                var wl=[];hb_ring(0,0,4,20,12,0,wl,60);repeat(60)heavy_fx_age(wl,1,false,false);var wa0=wl[0].age;heavy_fx_age(wl,1,false,false);
                ft_check(wa0==0 && wl[0].age==1,"a band waits for the moment of its impact, then runs (ring of a star after 60 frames)");
                if(cls=="Ranger"){var rr=weapon_move_numbers(cls)[3],rl=[],rn=0;hb_class_hit(false,4,100,100,0,300,100,rr.radius,rr.waves,0,rl);for(var ri=0;ri<array_length(rl);ri++)if(rl[ri].kind=="wave" && rl[ri].r1>=rr.radius-.5)rn++;
                    ft_check(rn==1,"the rain shows one ring on its radius, each arrow only a small mark (visual-qa 10.12.2026: no net of circles) ("+string(rn)+")");}
                ft_check(fx_hit_element(0)==heavy_ramp_el(weapon_element()) && (weapon_element()>=0 || fx_hit_element(0)==0),"the hit sparks of "+cls+" are steel without an element (K52: the Arkanistin no longer arcane)");
            }
            if(cls=="Mage") { // her fox: follows, leaps in hit 2, gestures in hit 6, visual only
                with(pl){fox_init();attack_hit=2;fox_prev_timer=0;attack_timer=30;fox_step();}
                var fox_leap=pl.fox_role=="leap" && pl.fox_state=="leap";
                with(pl){repeat(40)fox_step();attack_hit=6;fox_prev_timer=0;attack_timer=30;fox_step();}
                ft_check(fox_leap && pl.fox_role=="cast" && sprite_exists(asset_get_index("spr_fg_fox_cast_left")) && sprite_exists(asset_get_index("spr_fg_fox_run_up_left")),"the fox leaps in hit 2 and gestures with its tail in hit 6; its sprites exist");
                with(pl){attack_timer=0;fox_init();}
            }
            global.ft_stage=3;global.ft_frame=0;break;
        case 3: // equipment
            // K71: only values that change the build (equipment_stat_info), none of the base values of before
            var chest=equipment_generate("chest",2,5),info=equipment_stat_info(),okk=true,ck=variable_struct_get_names(chest.stats);
            for(var i=0;i<array_length(ck);i++)if(!variable_struct_exists(info,ck[i]))okk=false;
            ft_check(is_struct(chest) && array_length(chest.order)==3 && chest.order[0]=="heal_pct" && okk && !variable_struct_exists(info,"armor") && !variable_struct_exists(info,"max_hp"),"rare chest has 3 values with healing first; no armour or life any more");
            ft_check(equipment_receive(chest) && global.equipment.chest==chest,"first chest is auto-equipped");
            apply_passives(pl);
            var hp_keep=pl.hp;pl.hp=max(1,pl.max_hp-60);var hb=equipment_heal_bonus(20);pl.hp=hp_keep;
            ft_check(abs(hb-20*chest.stats.heal_pct)<.01 && pl.armor_flat==0,"the healing of the chest adds to every heal ("+string(hb)+"), no armour");
            var chest2=equipment_generate("chest",0,1);
            ft_check(equipment_receive(chest2) && array_length(global.equipment_backpack)==1 && global.equipment.chest==chest,"second chest goes to the backpack");
            equipment_equip(chest2);array_delete(global.equipment_backpack,0,1);
            ft_check(global.equipment.chest==chest2 && array_length(global.equipment_backpack)==1 && global.equipment_backpack[0]==chest,"swap puts the old item into the backpack");
            var weapon=equipment_generate("weapon",1,3);equipment_receive(weapon);apply_passives(pl);
            ft_check(weapon.order[0]=="fin_pct" && abs(equipment_stat("fin_pct")-weapon.stats.fin_pct)<.0001 && pl.weapon_damage_mult==1,"the weapon raises the finishing hit (3, 6, 9), not every auto hit");
            global.rx_firing=true;var hrx=equipment_hit_bonus(-3,noone);global.rx_firing=false;
            ft_check(abs(hrx-equipment_stat("rx_pct"))<.0001 && equipment_hit_bonus(-3,noone)==0,"the reaction bonus counts on the blast of a reaction, not on a discharge");
            var pj=undefined;repeat(80){var hi=equipment_generate("hands",3,9);var hk=variable_struct_get_names(hi.stats);for(var i=0;i<array_length(hk);i++)if(string_pos("pj_",hk[i])==1)pj=[hk[i],hi.stats[$ hk[i]]];}
            ft_check(is_array(pj) && pj[1]==1 && string_pos("+1 ",equipment_stat_text(pj[0],pj[1]))==1,"gloves can give one more projectile of a form (+1, "+(is_array(pj) ? pj[0] : "none")+")");
            var drops0=array_length(global.equipment_drops);
            // K71: the end boss always, the main bosses of minutes 10 and 20 now and then, minibosses never
            var mainn=0;repeat(40)if(equipment_boss_drop({x:pl.x+400,y:pl.y,boss_data:{main:true}}))mainn++;
            ft_check(mainn>=3 && mainn<=20 && array_length(global.equipment_drops)==drops0+mainn,"a main boss leaves an item now and then ("+string(mainn)+" of 40)");
            array_resize(global.equipment_drops,drops0);
            var minin=0;repeat(20)if(equipment_boss_drop({x:pl.x+400,y:pl.y,boss_data:{main:false}}))minin++;
            ft_check(minin==0 && array_length(global.equipment_drops)==drops0,"a miniboss leaves no item");
            equipment_boss_drop({x:pl.x+400,y:pl.y,boss_data:{main:true},dwp_final:true});
            ft_check(array_length(global.equipment_drops)==drops0+1,"the end boss of a level always leaves one item");
            array_resize(global.equipment_drops,drops0);
            var lvl_keep=global.selected_level,white=true,high=0,il0=0,il8=0;
            global.selected_level=0;repeat(60)if(equipment_roll_rarity(0)!=0)white=false;il0=equipment_item_level();
            global.selected_level=8;repeat(200)high=max(high,equipment_roll_rarity(0));il8=equipment_item_level();
            global.selected_level=lvl_keep;
            ft_check(white && high>=2 && il8==il0+8*equipment_config().ilvl_per_level,"the first level gives white finds only, late levels yellow and legendary ones; the item level rises with the level");
            var weak=equipment_generate("weapon",0,1),strong=equipment_generate("weapon",3,33);
            ft_check(strong.stats.fin_pct>weak.stats.fin_pct*2 && equipment_rarity_name(3)=="Legendaer" && equipment_config().boss_chance<.5,"a late legendary weapon is several times as strong as an early white one; finds stay rare");
            ft_check(!equipment_item_valid({slot:"chest",stats:{armor:4}}) && equipment_item_valid(weak),"items of the old base values are no longer valid (taken from the save game)");
            // gear stays in the save game per class (file of the test copy)
            global.talent_persist_override=true;file_delete(savegame_gear_file());global.equipment_saved="";
            var bag_n=array_length(global.equipment_backpack),chest_name=global.equipment.chest.name,weapon_val=global.equipment.weapon.stats.fin_pct;
            ft_check(equipment_save() && !equipment_save(),"gear is written when it changed, not again when it did not");
            equipment_reset_run();
            ft_check(is_struct(global.equipment.chest) && global.equipment.chest.name==chest_name && is_struct(global.equipment.weapon) && abs(global.equipment.weapon.stats.fin_pct-weapon_val)<.0001 && array_length(global.equipment_backpack)==bag_n && bag_n>=1,"gear and backpack come back from the save game at the start of a run (chest "+string(is_struct(global.equipment.chest) ? global.equipment.chest.name : "-")+" / "+chest_name+", weapon "+string_format(is_struct(global.equipment.weapon) ? global.equipment.weapon.stats.fin_pct : -1,0,9)+" / "+string_format(weapon_val,0,9)+", bag "+string(array_length(global.equipment_backpack))+" / "+string(bag_n)+")");
            file_delete(savegame_gear_file());global.talent_persist_override=false;global.equipment_saved="";
            var feet=equipment_generate("feet",1,2);equipment_drop(pl.x+10,pl.y,feet);
            global.ft_drop_count=array_length(global.equipment_drops);
            global.ft_stage=4;global.ft_frame=0;break;
        case 4: // walking over a drop picks it up
            if(global.ft_frame<4)return;
            ft_check(array_length(global.equipment_drops)==global.ft_drop_count-1 && global.equipment.feet!=undefined,"drop near the player is picked up and equipped");
            global.ft_world_shot="world-loot-"+cls;
            with(ObjectPlayer){x+=300;}
            equipment_drop(pl.x+60,pl.y+20,equipment_generate("head",3,9));equipment_drop(pl.x-70,pl.y+30,equipment_generate("trinket",2,9));
            global.ft_stage=5;global.ft_frame=0;break;
        case 5: // vfx: cast some effects for a world capture
            if(global.ft_frame==1) {
                // Effect quality (graphics option): particle share, pool size, secondary motion; restored afterwards.
                var q0=vfx_quality(),cnt=[];
                for(var q=0;q<=2;q++){global.vfx_quality_level=q;global.vfx_particle_n=0;spell_vfx_reset();repeat(40)spell_particle(0,0,0,0,1,1,c_white);array_push(cnt,array_length(global.spell_particles));}
                global.vfx_quality_level=0;var low_ok=spell_vfx_cap()==150 && !vfx_secondary_motion();
                global.vfx_quality_level=1;var mid_ok=spell_vfx_cap()==280 && vfx_secondary_motion();
                global.vfx_quality_level=q0;repeat(3)vfx_quality_cycle();
                ft_check(cnt[0]==14 && cnt[1]==26 && cnt[2]==40 && low_ok && mid_ok && vfx_quality()==q0,"effect quality keeps 35/65/100 % of particles, smaller pool and no secondary motion on Niedrig");
                // Graphics overhaul (26.11.): pools and post effects per quality, flash setting, gameplay RNG untouched.
                var fq=[];for(var q=0;q<=2;q++){global.vfx_quality_level=q;array_push(fq,{cap:fxp_cap(),rate:fxp_rate(),f:fx_quality_flags()});}
                global.vfx_quality_level=q0;
                ft_check(fq[0].cap==420 && fq[1].cap==1000 && fq[2].cap==1800 && fq[0].rate==.3 && fq[2].rate==1,"overhaul particle pool 420/1000/1800 and rate 30/60/100 % per effect quality");
                ft_check(!fq[0].f.bloom && !fq[0].f.dof && !fq[0].f.heat && fq[1].f.bloom && fq[1].f.heat && !fq[1].f.dof && fq[2].f.dof && fq[2].f.wide && fq[2].f.ca,"post effects per quality: Niedrig grading only, Mittel plus glow and heat, Hoch everything");
                var fr0=light_flash_reduced();global.flash_reduced_level=true;fx_init();global.fx.tint.k=0;global.fx.tint.life=0;fx_scene_tint(c_white,.5,.3);
                ft_check(abs(fx_flash_k()-.35)<.001 && abs(global.fx.tint.k-.175)<.001,"Lichtblitze reduced scales the scene colour shift to 35 %");
                global.flash_reduced_level=fr0;global.fx.tint.k=0;global.fx.tint.life=0;
                repeat(6)fx_shock(pl.x,pl.y,80,3,.3);
                ft_check(array_length(global.fx.shocks)<=FX_MAX_SHOCKS,"shock rings are capped at "+string(FX_MAX_SHOCKS));
                // 3D level (17.12.2026): the four post effects reach the screen at the right place (fx_post_build)
                if(w3_on()) {
                    global.fx.shocks=[];global.fx.heats=[];global.fx.ca.life=0;var pe0=fx_post_build();
                    fx_shock(pl.x,pl.y,80,3,.3);fx_scene_tint(c_red,.5,.3);var pe1=fx_post_build(),pp=w3_project(pl.x,pl.y,w3_floor_z(pl.x,pl.y));
                    ft_check(!pe0.active && pe1.active && abs(pe1.shock[0]*VIEW_W-pp[0])<2 && abs(pe1.shock[1]*VIEW_H-pp[1])<2 && pe1.shock[3]>0 && pe1.tint[3]>0 && pe1.squash>.2 && pe1.squash<=1,"3D level: shock ring and colour shift reach the screen at the hero, nothing without an effect");
                    global.fx.shocks=[];global.fx.tint.k=0;global.fx.tint.life=0;global.fx.post=undefined;
                } else ft_check(false,"the post effect check needs the 3D level");
                random_set_seed(4242);var rr1=random(1000);random_set_seed(4242);
                fxp_reset();fxp_impact(pl.x+60,pl.y,1,1);fxp_impact(pl.x-60,pl.y,2,1);fxp_flame_line(pl.x,pl.y,0,300,40,1);fxp_trail(pl.x,pl.y,0,1);atmos_fill();
                var rr2=random(1000);
                ft_check(rr1==rr2,"overhaul effects never touch the gameplay random generator");
                var kinds=[0,0,0,0,0,0];for(var i=0;i<array_length(global.fxp);i++)kinds[global.fxp[i].kind]++;
                ft_check(kinds[FXP_FLASH]>=2 && kinds[FXP_STREAK]>=10 && kinds[FXP_SHARD]>0 && kinds[FXP_PUFF]>0 && array_length(global.fxp_decals)>=2,"impacts build core flash, speed lines, ice shards, smoke and ground marks ("+string(array_length(global.fxp))+" particles)");
                spell_vfx_reset();
                var d=ft_spawn_dummy(pl.x+140,pl.y);
                spell_fx_burst(pl.x+140,pl.y,60,1);spell_fx_burst(pl.x-120,pl.y+40,70,2);spell_fx_burst(pl.x,pl.y-110,60,3);
                ft_check(array_length(global.spell_particles)>0,"spell bursts emit particles");
                array_push(global.spell_fields,{sid:107,level:5,kind:"field",element:1,x:pl.x-150,y:pl.y-40,sx:pl.x,sy:pl.y,ex:pl.x,ey:pl.y,age:0,next:99,ticks:0,radius:70,damage:0,duration:3,count:1,angle:0,hit_ids:[],return_done:false});
            }
            if(global.ft_frame==24){global.ft_world_shot="world-vfx-"+cls;ft_check(array_length(global.spell_particles)>5,"active field keeps emitting ("+string(array_length(global.spell_particles))+")");}
            if(global.ft_frame==26) {
                ft_check(w3_on() && shader_is_compiled(sh_w3_world) && shader_is_compiled(sh_w3_post),"the 3D level draws with its compiled world and post shaders");
                ft_check(variable_global_exists("atmos") && array_length(global.atmos.motes)>0,"level atmosphere motes exist ("+string(array_length(global.atmos.motes))+")");
            }
            if(global.ft_frame<30)return;
            ft_clear();global.ft_stage=6;global.ft_frame=0;break;
        case 6: // T opens the pause menu on the talent tab: buy a node with the mouse, drag the map, switch the tabs, capture them
            talent_grant(2);
            global.ft_press_key=ord("T");
            global.ft_stage=7;global.ft_frame=0;break;
        case 7:
            if(global.ft_frame==2) {
                ft_check(global.talent_menu_active && global.game_paused && global.normal_pause_active && pause_tab_get()==PAUSE_TAB_TALENTS,"T opens the pause menu on the talent tab and pauses");
                var rl=round_menu_labels();ft_check(array_length(rl)==5 && rl[0]=="Weiter" && rl[1]=="Neues Spiel","five actions, no separate entry for talents ("+string(array_length(rl))+" entries)");
                var TL=pause_tabs_layout(),b0=pause_button_rect(0,5),b4=pause_button_rect(4,5);
                ft_check(array_length(pause_tab_names())==5 && pause_tab_names()[0]=="Status" && pause_tab_names()[3]=="Talente" && b0.y>TL.ay+TL.ah && b4.x>b0.x && TL.aw>=display_get_gui_width()*.85,"five tabs over the full width, the actions in a bar below the content");
            }
            if(global.ft_frame==3){var L0=talent_menu_layout(),p0=talent_node_pos(L0,talent_find("g_focus"));global.ft_mx=p0.x;global.ft_my=p0.y;global.ft_before=talent_rank("g_focus");global.ft_mouse_press=mb_left;}
            if(global.ft_frame==4) {
                // talents are spent at any time, also in a run (K60; until then the tab of a run was an overview)
                ft_check(talent_rank("g_focus")==global.ft_before+1,"a click in the talent tab of a run learns the talent (K60)");
                talent_refund("g_focus");
                var L=talent_menu_layout(),node=talent_find("g_focus"),p=talent_node_pos(L,node);
                global.ft_mx=p.x;global.ft_my=p.y;global.ft_before=talent_rank("g_focus");
                // every node of the class lies inside the field (no dragging any more)
                var nodes=tv3_nodes(L),inside=true;for(var k=0;k<array_length(nodes);k++)if(nodes[k].x<L.fx+8 || nodes[k].x>L.fx+L.fw-8 || nodes[k].y<L.fy+8 || nodes[k].y>L.fy+L.fh-8)inside=false;
                // tree for three acts (30.11.2026): large nodes are auto-hit stages, medium nodes a mechanic, small ones values
                var bigs=0,mids=0,parts=0,points=talent_tree_total(),sizes_ok=true,apart=true;
                for(var k=0;k<array_length(nodes);k++) {
                    var nk=nodes[k];
                    if(nk.bigpart){parts++;if(nk.r<=9 || nk.r>=16 || array_length(nk.adj)!=1 || nk.hub)sizes_ok=false;}
                    else if(nk.big){bigs++;if(nk.r<16 || !(variable_struct_exists(nk.d.fx,"weapon_hit") || variable_struct_exists(nk.d.fx,"weapon_flow") || variable_struct_exists(nk.d.fx,"combo_charge") || variable_struct_exists(nk.d.fx,"weapon_nine")))sizes_ok=false;} // Ladung and Kombo 7-9 since 02.12.2026
                    else if(nk.mid){mids++;if(nk.r<=9 || nk.r>=16 || nk.d.max!=1)sizes_ok=false;}
                    else if(nk.r>10 || variable_struct_exists(nk.d.fx,"weapon_hit"))sizes_ok=false;
                    for(var j=0;j<k;j++)if(point_distance(nk.x,nk.y,nodes[j].x,nodes[j].y)<nk.r+nodes[j].r+2)apart=false;
                }
                ft_check(bigs==4 && mids==6 && parts==3 && sizes_ok,"four large medallions (auto-hit stages) with three further parts beside them, six medium nodes (a mechanic), the rest small value nodes");
                ft_check(points>=120 && points<=170 && points==array_length(nodes),"the net of a class holds clearly more than a save game earns: one node per point ("+string(points)+" for about 75)");
                ft_check(inside && apart && array_length(nodes)>=45,"all "+string(array_length(nodes))+" talent orbs lie inside the field and do not overlap");
            }
            // order 29.11.2026 (review picture 1): a left click learns at once, a right click takes the rank back, no button
            if(global.ft_frame==6)global.ft_mouse_press=mb_left;
            if(global.ft_frame==8)ft_check(talent_rank("g_focus")==global.ft_before+1,"a left click on an orb learns the talent at once ("+string(global.ft_before)+" -> "+string(talent_rank("g_focus"))+")");
            if(global.ft_frame==10)global.ft_mouse_press=mb_right;
            if(global.ft_frame==12) {
                ft_check(talent_rank("g_focus")==global.ft_before,"a right click on a learned orb takes the rank back and returns the point");
                var L2=talent_menu_layout();ft_check(L2.sw>=150 && L2.sw+12+L2.fw>=L2.aw-1 && !variable_global_exists("ft_never"),"the value column and the talent field share the whole content width ("+string(L2.sw)+" + "+string(L2.fw)+" of "+string(L2.aw)+")");
                ft_check(L2.fy+L2.fh<L2.py && L2.py+L2.ph<=L2.ay+L2.ah && L2.ph>=50 && sprite_exists(asset_get_index("spr_ui_particle")),"the bar under the talent field has two rows (points and experience, particles with the pearl of Codex) and stays inside the card (play test 15)");
                // zoom (user 02.12.2026): around the pointer, the map point under it stays; the map always covers the field
                var Lz=talent_menu_layout(),pz=talent_node_pos(Lz,talent_find("g_focus")),ax=pz.x+20,ay=pz.y-10;
                tv3_zoom_at(Lz,ax,ay,2);var Sz=tv3_state(),mz=tv3_to_map(Lz,ax,ay),sz=tv3_to_screen(Lz,pz.x,pz.y);
                var zok=abs(Sz.z-2)<.001 && abs(mz.x-ax)<.01 && abs(mz.y-ay)<.01 && abs(point_distance(sz.x,sz.y,ax,ay)-2*point_distance(pz.x,pz.y,ax,ay))<.5;
                Sz.px=99999;Sz.py=-99999;tv3_zoom_clamp(Lz);var c0=tv3_to_map(Lz,Lz.fx,Lz.fy),c1=tv3_to_map(Lz,Lz.fx+Lz.fw,Lz.fy+Lz.fh);
                var cover=c0.x>=Lz.fx-.01 && c0.y>=Lz.fy-.01 && c1.x<=Lz.fx+Lz.fw+.01 && c1.y<=Lz.fy+Lz.fh+.01;
                tv3_zoom_at(Lz,ax,ay,9);var zmax=Sz.z;tv3_zoom_at(Lz,ax,ay,.2);
                ft_check(zok && cover && abs(zmax-TV3_ZOOM_MAX)<.001 && Sz.z==1 && Sz.px==0 && Sz.py==0,"talent map zoom: around the pointer, held inside the field, from the whole tree to "+string(TV3_ZOOM_MAX)+"-fold");
                tv3_zoom_reset();
            }
            // the element ring of the weapon core (back since K59): reached after the auto-hit path, opened with a click, closed with Escape
            if(global.ft_frame==13){global.ft_saved_ranks=json_stringify({nodes:global.talent_nodes,p:global.talent_points,pm:global.talent_points_meta,s:global.talent_spent,sm:global.talent_spent_meta});
                var core=talent_core_id();talent_learn_to(core,1,true);global.talent_points=max(global.talent_points,2); // the medallion is learned, its second part beside it is not
                var p=talent_node_pos(talent_menu_layout(),{id:core+"/2"});global.ft_mx=p.x;global.ft_my=p.y;}
            if(global.ft_frame==14)global.ft_mouse_press=mb_left;
            if(global.ft_frame==16){ft_check(talent_rank(talent_core_id())==talent_find(talent_core_id()).max && tv3_state().radial=="","a click on the second part beside the large node learns it, no element ring opens");
                var p=talent_node_pos(talent_menu_layout(),{id:talent_core_id()});global.ft_mx=p.x;global.ft_my=p.y;global.ft_mouse_press=mb_left;}
            if(global.ft_frame==18){ft_check(tv3_state().radial==talent_core_id(),"one more click on the complete large node opens the element ring");global.ft_shot="talents-ring-"+cls;}
            if(global.ft_frame==19){var S=tv3_state();global.ft_press_key=vk_escape;
                var Lw=talent_menu_layout(),B=S.box,P=S.pv_rect,edge=is_struct(B) && (abs(B.x-(Lw.fx+8))<1 || abs(B.x+B.w-(Lw.fx+Lw.fw-8))<1);
                ft_check(is_struct(B) && is_struct(P) && edge && tv3_overlap(B,S.pv_keep)==0 && P.x>=B.x && P.y>=B.y && P.x+P.w<=B.x+B.w && P.y+P.h<=B.y+B.h && B.y+B.h<=Lw.fy+Lw.fh,"the window of the node (text, live preview below it) stands at an edge of the field and leaves the node and its element ring free (play test 14, 06.12.2026)");}
            if(global.ft_frame==21){ft_check(tv3_state().radial=="" && global.game_paused,"Escape closes the element ring first, the menu stays open");
                var sv=json_parse(global.ft_saved_ranks);global.talent_nodes=sv.nodes;global.talent_points=sv.p;global.talent_points_meta=sv.pm;global.talent_spent=sv.s;global.talent_spent_meta=sv.sm;talent_net_sync();var p=talent_node_pos(talent_menu_layout(),talent_find("g_focus"));global.ft_mx=p.x;global.ft_my=p.y;}
            if(global.ft_frame==23)global.ft_shot="talents-"+cls;
            if(global.ft_frame==25){pause_tab_set(PAUSE_TAB_EQUIPMENT);var L=talent_menu_layout(),G=equipment_panel_geometry(L),r=equipment_bag_rect(G,0);global.ft_mx=r.x+5;global.ft_my=r.y+5;
                var r5=equipment_slot_rect(G,5),rv=equipment_bag_rect(G,G.bag_rows*G.bag_cols-1),hid=equipment_bag_rect(G,equipment_config().backpack_size-1);
                equipment_bag_show(L,equipment_config().backpack_size-1);var G2=equipment_panel_geometry(L),rb=equipment_bag_rect(G2,equipment_config().backpack_size-1),top=equipment_bag_rect(G2,0);global.equipment_bag_scroll=0;
                ft_check(pause_tab_get()==PAUSE_TAB_EQUIPMENT && r5.x+r5.w<L.bag_x && rv.vis && rv.x+rv.w<=L.bag_x+L.bag_w && rv.y+rv.h<=L.ay+L.ah && G.bar_x+5<=L.bag_x+L.bag_w && G.bag_cols>=6 && L.bag_x+L.bag_w-(G.bar_x+5)<G.bag_cell+30,"equipment tab: slots in the middle, the visible inventory rows fit their card without an empty strip");
                ft_check(equipment_config().backpack_size==99 && G.bag_max_scroll>0 && !hid.vis && rb.vis && rb.y+rb.h<=L.ay+L.ah && !top.vis,"backpack: 99 places, the rows beyond the card scroll into view (user 03.12.2026)");}
            if(global.ft_frame==27)global.ft_shot="equipment-tab-"+cls;
            if(global.ft_frame==29){global.run_progress_force=true;run_progress_reset();run_progress_place();var rp=run_progress();for(var k=0;k<array_length(rp.explored) div 3;k++)rp.explored[k]=true;
                run_totals().spell_damage=1234;run_totals().auto_damage=5678;pause_tab_set(PAUSE_TAB_STATUS);global.ft_mx=-100;global.ft_my=-100;
                ft_check(pause_tab_get()==PAUSE_TAB_STATUS && run_progress_total_damage()==6912 && array_length(rp.goals)==2,"status tab: run totals and two optional goals");}
            if(global.ft_frame==31)global.ft_shot="pause-status-"+cls;
            if(global.ft_frame==33){pause_tab_set(PAUSE_TAB_SPELLS);global.mv3_spell_sel=0;}
            if(global.ft_frame==35)global.ft_shot="pause-spells-"+cls;
            if(global.ft_frame==37)pause_tab_set(PAUSE_TAB_OPTIONS);
            if(global.ft_frame==39){global.ft_shot="pause-options-"+cls;ft_check(array_length(mv3_option_rows())==9 && mv3_option_rows()[7][0]=="Bildschirmwackeln" && mv3_option_rows()[8][0]=="Schadenszahlen","options tab lists the nine settings of the one list (K76: Bildschirmwackeln, Schadenszahlen)");} // eighth since 04.12.2026: Darstellung (HD-2D probe)
            if(global.ft_frame==41)global.ft_press_key=vk_escape;
            if(global.ft_frame==45){ft_check(!global.talent_menu_active && !global.game_paused,"Escape closes the menu and resumes");global.ft_press_key=vk_tab;map_marker_add(pl.x+420,pl.y-260);map_marker_add(pl.x-500,pl.y+380);}
            if(global.ft_frame==47)ft_check(world_map_active() && global.game_paused && !global.normal_pause_active,"Tab opens the world map and pauses the run (no pause menu)");
            if(global.ft_frame==49)global.ft_shot="world-map-"+cls;
            if(global.ft_frame==51)global.ft_press_key=vk_tab;
            if(global.ft_frame==53){ft_check(!world_map_active() && !global.game_paused,"Tab closes the world map and resumes");global.map_marker_state=undefined;global.run_progress_force=false;run_progress_reset();global.ft_stage=30;global.ft_frame=0;}
            break;
        case 30: // inventory: drag and drop, swap, invalid slot, cancel, right-click unequip, full backpack, Shift comparison
            var L=talent_menu_layout(),G=equipment_panel_geometry(L),f=global.ft_frame;
            var at=function(_r){global.ft_mx=_r.x+_r.w*.5;global.ft_my=_r.y+_r.h*.5;};
            if(f==1)global.ft_press_key=ord("T");
            if(f==2){pause_tab_set(PAUSE_TAB_EQUIPMENT);L=talent_menu_layout();G=equipment_panel_geometry(L);} // the inventory lives on the equipment tab
            if(f==3) {
                equipment_reset_run();
                global.ft_inv={a:equipment_generate("chest",1,5),b:equipment_generate("chest",3,6),c:equipment_generate("head",2,5),d:equipment_generate("feet",1,5),w:equipment_generate("weapon",1,5)};
                equipment_equip(global.ft_inv.a);equipment_equip(global.ft_inv.w);
                global.equipment_backpack=[global.ft_inv.b,global.ft_inv.c,global.ft_inv.d];equipment_rebuild_cache();apply_passives(pl);
                global.ft_inv_count=equipment_item_count();
            }
            // 1) drag backpack chest B onto the chest slot: swap, A takes B's backpack cell
            if(f==5){at(equipment_bag_rect(G,0));}
            if(f==6){global.ft_mouse_press=mb_left;global.ft_mouse_hold=mb_left;}
            if(f>=7 && f<=9){global.ft_mouse_hold=mb_left;var r=equipment_slot_rect(G,2);global.ft_mx=lerp(global.ft_mx,r.x+r.w*.5,.6);global.ft_my=lerp(global.ft_my,r.y+r.h*.5,.6);}
            if(f==10){at(equipment_slot_rect(G,2));global.ft_mouse_hold=mb_left;}
            if(f==11)global.ft_mouse_hold=-1;
            if(f==13) {
                ft_check(global.equipment.chest==global.ft_inv.b && global.equipment_backpack[0]==global.ft_inv.a,"drag bag->slot swaps the items in place");
                ft_check(equipment_item_count()==global.ft_inv_count,"drag keeps the item count (no loss, no duplicate)");
                var ok=true,s=equipment_slots(),sum={};
                for(var i=0;i<6;i++){var it=global.equipment[$ s[i]];if(!is_struct(it))continue;var k=variable_struct_get_names(it.stats);for(var j=0;j<array_length(k);j++)sum[$ k[j]]=(variable_struct_exists(sum,k[j]) ? sum[$ k[j]] : 0)+it.stats[$ k[j]];}
                var ks=variable_struct_get_names(sum);for(var j=0;j<array_length(ks);j++)if(abs(equipment_stat(ks[j])-sum[$ ks[j]])>.0001)ok=false;
                ft_check(ok,"stat cache equals the equipped items after the swap");
            }
            // 2) drag head C to the head slot and capture mid-drag (highlight + item at the cursor)
            if(f==15){at(equipment_bag_rect(G,1));}
            if(f==16){global.ft_mouse_press=mb_left;global.ft_mouse_hold=mb_left;}
            if(f>=17 && f<=21){global.ft_mouse_hold=mb_left;var r=equipment_slot_rect(G,1);global.ft_mx=lerp(global.ft_mx,r.x+r.w*.5+40,.35);global.ft_my=lerp(global.ft_my,r.y+r.h*.5+30,.35);}
            if(f==20)global.ft_shot="inventory-drag-"+cls;
            if(f==22){at(equipment_slot_rect(G,1));global.ft_mouse_hold=mb_left;}
            if(f==23)global.ft_mouse_hold=-1;
            if(f==25)ft_check(global.equipment.head==global.ft_inv.c && equipment_item_count()==global.ft_inv_count,"drag into an empty slot equips");
            // 3) invalid target: feet D onto the weapon slot is refused, nothing changes
            if(f==27){var k=-1;for(var i=0;i<array_length(global.equipment_backpack);i++)if(global.equipment_backpack[i]==global.ft_inv.d)k=i;global.ft_inv_k=k;at(equipment_bag_rect(G,k));}
            if(f==28){global.ft_mouse_press=mb_left;global.ft_mouse_hold=mb_left;}
            if(f==29 || f==30){global.ft_mouse_hold=mb_left;at(equipment_slot_rect(G,0));global.ft_mx+=(f==29 ? -30 : 0);}
            if(f==31)global.ft_mouse_hold=-1;
            if(f==33)ft_check(global.equipment.weapon==global.ft_inv.w && array_contains(global.equipment_backpack,global.ft_inv.d) && equipment_item_count()==global.ft_inv_count,"invalid slot refused, state unchanged");
            // 4) cancel: drop outside every cell
            if(f==35){at(equipment_bag_rect(G,0));}
            if(f==36){global.ft_mouse_press=mb_left;global.ft_mouse_hold=mb_left;global.ft_inv_snap=json_stringify(global.equipment_backpack);}
            if(f==37 || f==38){global.ft_mouse_hold=mb_left;global.ft_mx=L.w*.5;global.ft_my=L.h-60;}
            if(f==39)global.ft_mouse_hold=-1;
            if(f==41)ft_check(json_stringify(global.equipment_backpack)==global.ft_inv_snap && equipment_item_count()==global.ft_inv_count,"drop outside cancels without changes");
            // 5) right click on an equipped item unequips into the backpack
            if(f==43){at(equipment_slot_rect(G,1));}
            if(f==44)global.ft_mouse_press=mb_right;
            if(f==46)ft_check(!is_struct(global.equipment.head) && array_contains(global.equipment_backpack,global.ft_inv.c) && equipment_item_count()==global.ft_inv_count,"right click unequips into the backpack");
            // 6) full backpack: right click on the weapon is refused, nothing lost
            if(f==48){while(!equipment_bag_full())array_push(global.equipment_backpack,equipment_generate("hands",0,1));global.ft_inv_count=equipment_item_count();at(equipment_slot_rect(G,0));}
            if(f==49)global.ft_mouse_press=mb_right;
            if(f==51)ft_check(global.equipment.weapon==global.ft_inv.w && equipment_item_count()==global.ft_inv_count,"full backpack: unequip refused, nothing lost");
            // 7) backpack move (swap two cells)
            if(f==53){var x0=global.equipment_backpack[0],x1=global.equipment_backpack[1];equipment_tx_bag_move(0,1);ft_check(global.equipment_backpack[0]==x1 && global.equipment_backpack[1]==x0,"backpack cells swap");}
            // 8) tooltip with Shift comparison: hover backpack chest A while chest B is equipped
            if(f==55){var k=0;for(var i=0;i<array_length(global.equipment_backpack);i++)if(global.equipment_backpack[i]==global.ft_inv.a)k=i;at(equipment_bag_rect(G,k));global.ft_hold_key=vk_shift;}
            if(f==57){
                var lines=equipment_tooltip_lines(global.ft_inv.a,global.equipment.chest),diff=false;
                for(var i=0;i<array_length(lines);i++)if(string_pos("   (",lines[i].t)>0 || string_pos("entfaellt",lines[i].t)>0 || string_pos("(neu)",lines[i].t)>0)diff=true;
                ft_check(diff,"comparison marks stat differences");
                global.ft_shot="inventory-compare-"+cls;
            }
            if(f==60){global.ft_hold_key=-1;global.ft_press_key=vk_escape;}
            if(f==63){ft_check(!global.talent_menu_active,"screen closed after the inventory checks");global.ft_stage=8;global.ft_frame=0;}
            break;
        case 8: // class mechanics with talents
            if(global.ft_frame==1) {
                // values and mechanics of the nodes of acts 2 and 3
                var kr=json_stringify(global.talent_ranks),kc=pl.crit_chance,sp=global.active_spells;global.active_spells=[];
                apply_passives(pl);var wm0=pl.weapon_damage_mult,cd0=pl.crit_damage;pl.crit_chance=0;
                var d8=ft_spawn_dummy(pl.x+300,pl.y),h8=d8.hp;
                apply_attack_damage(d8,100,pl,101);var plain_spell=h8-d8.hp;h8=d8.hp;
                global.talent_ranks[$ "g_spell"]=3;global.talent_ranks[$ "g_arms"]=3;global.talent_ranks[$ "g_exec"]=1;global.talent_ranks[$ "g_critd"]=2;talent_rebuild_cache();apply_passives(pl);pl.crit_chance=0;
                apply_attack_damage(d8,100,pl,101);var with_spell=h8-d8.hp;h8=d8.hp;
                ft_check(abs(with_spell-plain_spell-12)<=1,"Zauberkraft rank 3: spells deal 12 % more damage ("+string(plain_spell)+" -> "+string(with_spell)+")");
                apply_attack_damage(d8,100,pl,0);ft_check(h8-d8.hp==100,"a weapon hit takes no spell bonus");
                d8.hp=d8.max_hp*.2;h8=d8.hp;apply_attack_damage(d8,100,pl,0);
                ft_check(h8-d8.hp==125,"Hinrichtung: +25 % against a normal enemy below 30 % life ("+string(h8-d8.hp)+")");
                ft_check(abs(pl.weapon_damage_mult-wm0-.12)<.0001 && abs(pl.crit_damage-cd0-.16)<.0001,"Waffenkunde raises every auto hit, Toedliche Praezision the critical damage");
                instance_destroy(d8);global.active_spells=sp;
                // Windschritt: pace after a dodge roll
                global.talent_ranks[$ "g_rush"]=1;talent_rebuild_cache();pl.rush_time=0;apply_passives(pl);var ms0=pl.moveSpeed;
                pl.rush_time=2;apply_passives(pl);
                ft_check(abs(pl.moveSpeed-ms0*1.25)<.0001,"Windschritt: +25 % pace while the two seconds after a roll run");
                pl.rush_time=0;
                // Ueberlebenswille: one lethal hit per run leaves 1 life, then a short time without damage
                global.talent_ranks[$ "g_last"]=1;talent_rebuild_cache();pl.last_stand_used=false;pl.guard_time=0;pl.dodge_timer=0;
                var took=player_receive_damage(pl,99999,"all");
                ft_check(took && pl.hp==1 && !global.game_over && pl.guard_time>0 && !player_receive_damage(pl,99999,"all"),"Ueberlebenswille: a lethal hit leaves 1 life and a moment without damage");
                ft_check(pl.last_stand_used && talent_big_block_reason(talent_class_key()=="Mage" ? "m_form2" : (talent_class_key()=="Ranger" ? "r_form2" : (talent_class_key()=="Samurai" ? "k_form2" : "s_form2")),0)!="","the save works once per run; a placeholder stage takes no elemental version");
                pl.guard_time=0;pl.last_stand_used=false;pl.hp=pl.max_hp;pl.crit_chance=kc;
                global.talent_ranks=json_parse(kr);talent_rebuild_cache();apply_passives(pl);
            }
            ft_clear();
            { // auto-hit sequence of the large nodes (order 29.11.2026, second version)
                var pre=cls=="Mage" ? "m" : (cls=="Ranger" ? "r" : (cls=="Samurai" ? "k" : "s")),core=pre+"_core",flow=pre+"_flow",keep8=json_stringify(global.talent_ranks),seq="";
                global.talent_ranks={};talent_rebuild_cache();pl.weapon_seq=0;
                ft_check(talent_block_reason(flow)!="" && !talent_big_reached(core),"the second large node is locked, the first takes no element before it is bought");
                if(cls=="Samurai") { // three combos (user 08.12.2026, scripts/samurai_heavy): charges lead from combo 1 to combo 2 and the finale
                    combo_reset();
                    ft_check(weapon_hits_unlocked()==1 && heavy_seq_next(pl)==1 && heavy_seq_next(pl)==1,"Samurai without a large node: hit 1 only");
                    global.talent_ranks[$ core]=2;talent_rebuild_cache();pl.weapon_seq=0;
                    seq="";repeat(4)seq+=string(heavy_seq_next(pl));
                    ft_check(weapon_hits_unlocked()==3 && seq=="1231","Samurai, first large node rank 2: combo 1 repeats ("+seq+")");
                    pl.weapon_seq=2;weapon_seq_break(pl);ft_check(pl.weapon_seq==0,"Samurai: damage sets combo 1 back to its first hit");
                    global.talent_ranks[$ flow]=1;talent_rebuild_cache();pl.weapon_seq=0;combo_reset();
                    seq="";repeat(3)seq+=string(heavy_seq_next(pl));var c2a=heavy_seq_peek(pl);global.combo.charge=2;
                    repeat(4)seq+=string(heavy_seq_next(pl));
                    ft_check(weapon_hits_unlocked()==6 && c2a==1 && seq=="1234561" && global.combo.charge==0,"Samurai, second large node: combo 2 follows combo 1 only with two charges; without the finale leaving combo 2 spends them ("+seq+")");
                    pl.weapon_seq=5;weapon_seq_break(pl);var b5=pl.weapon_seq;pl.weapon_seq=6;weapon_seq_break(pl);
                    ft_check(b5==3 && pl.weapon_seq==6,"Samurai: damage sets only the running combo back (hit 5 to the start of combo 2), a finished combo stays ("+string(b5)+")");
                    global.talent_ranks[$ pre+"_form3"]=1;talent_rebuild_cache();
                    pl.weapon_seq=6;global.combo.charge=2;var rep=heavy_seq_next(pl);
                    pl.weapon_seq=6;global.combo.charge=3;seq="";repeat(4)seq+=string(heavy_seq_next(pl));var spent=global.combo.charge==0;
                    pl.weapon_seq=8;weapon_seq_break(pl);
                    ft_check(weapon_hits_unlocked()==9 && rep==4 && seq=="7891" && spent && pl.weapon_seq==8,"Samurai, fourth large node: after combo 2 the finale with three charges (it spends them, then combo 1), combo 2 again with two; damage does not break the finale ("+seq+")");
                    combo_reset();pl.weapon_seq=3;spell_event_combo(pl);pl.weapon_seq=6;repeat(3)spell_event_combo(pl);var ch3=global.combo.charge;
                    global.spell_fields=[];pl.weapon_seq=9;spell_event_combo(pl);
                    ft_check(ch3==3 && global.combo.charge==3 && global.combo.flawless==0 && array_length(global.spell_fields)==0,"Samurai: Combo-Hits of combos 1 and 2 load up to three charges, the finale gives none, nothing discharges by itself");
                    combo_reset();pl.weapon_seq=3;repeat(4)spell_event_combo(pl);var ch_c1=global.combo.charge;pl.weapon_seq=6;spell_event_combo(pl);
                    ft_check(ch_c1==2 && global.combo.charge==3,"Samurai: combo 1 loads at most two charges, only Combo-Hit 6 gives the third (playtest 09.12.2026)");
                    variable_struct_remove(global.talent_ranks,pre+"_form3");talent_rebuild_cache();combo_reset();
                } else {
                ft_check(weapon_hits_unlocked()==1 && weapon_seq_advance(pl)==1 && weapon_seq_advance(pl)==1,"without a large node the sequence is hit 1 only");
                global.talent_ranks[$ core]=1;talent_rebuild_cache();pl.weapon_seq=0;
                seq="";repeat(4)seq+=string(weapon_seq_advance(pl));
                ft_check(weapon_hits_unlocked()==2 && seq=="1212","first large node rank 1: hits 1-2 repeat ("+seq+")");
                global.talent_ranks[$ core]=2;talent_rebuild_cache();pl.weapon_seq=0;
                seq="";repeat(4)seq+=string(weapon_seq_advance(pl));
                ft_check(weapon_hits_unlocked()==3 && seq=="1231","first large node rank 2: hits 1-2-3 repeat ("+seq+")");
                weapon_seq_break(pl);ft_check(pl.weapon_seq==1,"without the second large node damage does not reset the sequence");
                global.talent_ranks[$ flow]=1;talent_rebuild_cache();pl.weapon_seq=0;
                seq="";repeat(10)seq+=string(weapon_seq_advance(pl));
                ft_check(weapon_hits_unlocked()==6 && seq=="1234564564","second large node: 1-6, then 4-5-6 repeat ("+seq+")");
                weapon_seq_break(pl);seq="";repeat(4)seq+=string(weapon_seq_advance(pl));
                ft_check(seq=="1234","damage breaks the flow: the sequence starts again at hit 1 ("+seq+")");
                }
                pl.weapon_seq=5;pl.dodge_timer=0;var hp8=pl.hp;player_receive_damage(pl,3,"all");
                ft_check(pl.hp<hp8 && pl.weapon_seq==(cls=="Samurai" ? 3 : 0),"a real hit on the player resets the sequence (the Samurai: the running combo) ("+string(hp8-pl.hp)+")");
                pl.hp=pl.max_hp;
                var kd=ft_spawn_dummy(pl.x+40,pl.y);apply_attack_damage(kd,5,pl,0);
                ft_check(kd.knock_vx==0 && kd.knock_vy==0 && kd.hp<kd.max_hp,"a hit of the auto attack pushes no enemy back (user 07.12.2026, all classes)");instance_destroy(kd);
                var mvs=weapon_moves(cls);ft_check(array_length(mvs)==9 && mvs[8].name!="","the class has nine named auto hits (02.12.2026)");
                if(cls=="Samurai") { // one heavy hit per attack (07.12.2026, scripts/samurai_heavy)
                    var d=ft_spawn_dummy(pl.x+60,pl.y),dx0=d.x,dy0=d.y,h0=d.hp,fin0=global.sword_combo_metrics.finishers;pl.weapon_seq=0;heavy_reset(pl);
                    with(pl){weapon_cooldown=0;heavy_auto_step(false);weapon_cooldown=99;repeat(100)heavy_auto_step(false);}
                    ft_check(pl.weapon_seq==1 && !pl.heavy.on && d.hp<h0 && d.hit_stun>0 && d.knock_vx==0 && d.knock_vy==0 && d.x==dx0 && d.y==dy0,"Samurai hit 1 is one heavy hit: it lands, the enemy staggers in place, no knockback ("+string(h0-d.hp)+" damage)");
                    ft_check(global.sword_combo_metrics.finishers==fin0,"hit 1 is no finisher");
                    combo_reset();global.combo.charge=1;
                    pl.weapon_seq=2;with(pl){weapon_cooldown=0;heavy_auto_step(false);weapon_cooldown=99;repeat(120)heavy_auto_step(false);}
                    ft_check(pl.weapon_seq==3 && global.sword_combo_metrics.finishers==fin0+1 && global.combo.charge==2,"hit 3 is a Combo-Hit: it calls the combo finish once and gives a charge");
                    var h1=d.hp;pl.heavy_counter_until=global.round_seconds+2;
                    with(pl){weapon_cooldown=99;heavy_auto_step(false);}
                    var ctr=pl.heavy.on && pl.heavy.counter && pl.heavy_counter_until<0;
                    with(pl){repeat(40){heavy_auto_step(false);weapon_cooldown=99;}} // no further hit starts
                    ft_check(ctr && d.hp<h1 && pl.weapon_seq==4 && global.sword_combo_metrics.finishers==fin0+2,"after a perfect dodge the next hit comes at once as a counter (in the cooldown), keeps the sequence (combo 2 with two charges) and counts as a Combo-Hit");
                    // an enemy's heavy strike (scripts/foe_heavy): a roll that meets the blow is a perfect dodge
                    var g=ft_spawn_dummy(pl.x+50,pl.y);g.damage=5;foe_heavy_enable(g);g.fh_cd=0;global.foe_heavy_m=undefined;var M=foe_heavy_metrics();
                    var hp9=pl.hp,began=foe_heavy_step(g,1/60);
                    repeat(round(foe_heavy_config(g).wind*60)-3)foe_heavy_step(g,1/60);
                    var wound=is_struct(g.fh_state) && g.fh_state.stage==0 && g.x==pl.x+50; // still winding up, standing
                    pl.dodge_timer=.2;repeat(12)foe_heavy_step(g,1/60);pl.dodge_timer=0; // the roll starts in the last moment
                    ft_check(began && wound && M.strikes==1 && M.perfect==1 && M.hits==0 && pl.hp==hp9 && g.hit_stun>=1,"a roll that meets an enemy's heavy strike is a perfect dodge: no damage, the enemy staggers ("+string(M.perfect)+" perfect)");
                    ft_check(pl.heavy_counter_until>global.round_seconds,"the perfect dodge gives the Samurai a counter");
                    g.fh_state=undefined;g.fh_cd=0;g.hit_stun=0;M.next=0;pl.heavy_counter_until=-10;
                    foe_heavy_step(g,1/60);repeat(round(foe_heavy_config(g).wind*60)+12)foe_heavy_step(g,1/60);
                    ft_check(M.strikes==2 && M.hits==1 && pl.hp<hp9 && pl.weapon_seq==3,"a heavy strike that is not dodged hits the hero and sets her running combo back");
                    g.fh_state=undefined;g.fh_cd=0;g.hit_stun=0;M.next=0;
                    var b3=foe_heavy_step(g,1/60);repeat(10)foe_heavy_step(g,1/60);g.hit_stun=.4;foe_heavy_step(g,1/60);var armour=is_struct(g.fh_state);
                    g.elem_frozen_until=global.round_seconds+2;foe_heavy_step(g,1/60);
                    ft_check(b3 && armour && !is_struct(g.fh_state) && M.strikes==3 && M.hits==1,"a short stagger does not break an enemy's wind-up, a freeze does");
                    g.elem_frozen_until=0;g.hit_stun=0;
                    pl.hp=pl.max_hp;instance_destroy(g);global.foe_heavy_fx=[];heavy_reset(pl);
                    // combo 2 (user 08.12.2026): three cuts all around her in about half a second, also behind her
                    var d2=ft_spawn_dummy(pl.x-50,pl.y),h2=d2.hp,hd=d.hp,c2t=-1;pl.weapon_seq=3;global.combo.charge=2;pl.heavy_counter_until=-10;
                    with(pl){weapon_cooldown=0;for(var s=0;s<70;s++){heavy_auto_step(false);if(c2t<0 && weapon_seq==6 && !heavy.on)c2t=s;}}
                    ft_check(c2t>0 && c2t<=40 && d2.hp<h2 && d.hp<hd && global.combo.charge==3,"Samurai combo 2: three cuts all around her in about half a second hit the enemies before and behind her, the Combo-Hit gives the third charge ("+string(c2t)+" frames)");
                    // the finale (fourth large node): two quick blows, two seconds of charging, the cut all around her, three
                    // sword circles out to 400 px (ten in five seconds until 17.12.2026); damage on her does not break it
                    global.talent_ranks[$ pre+"_form3"]=1;talent_rebuild_cache();heavy_reset(pl);
                    var d3=ft_spawn_dummy(pl.x+300,pl.y),h3=d3.hp,hb=d2.hp;
                    with(pl){weapon_cooldown=0;repeat(70)heavy_auto_step(false);}
                    var charging=pl.weapon_seq==9 && pl.heavy.on && pl.heavy.clock<pl.heavy.starts[3],fin_spent=global.combo.charge==0;
                    pl.dodge_timer=0;pl.guard_time=0;player_receive_damage(pl,1);weapon_seq_break(pl);var kept=pl.weapon_seq==9 && pl.heavy.on;pl.hp=pl.max_hp;
                    with(pl){repeat(130)heavy_auto_step(false);}
                    var cut=d2.hp<hb && is_struct(pl.heavy_rings) && d3.hp==h3;
                    with(pl){repeat(330){heavy_auto_step(false);weapon_cooldown=99;}}
                    ft_check(charging && fin_spent && kept && cut && !is_struct(pl.heavy_rings) && d3.hp<h3,"Samurai finale: hits 7 and 8, then she charges (the charges are spent), a hit does not break it, the cut all around her starts the sword circles, they reach 300 px and end after three");
                    variable_struct_remove(global.talent_ranks,pre+"_form3");talent_rebuild_cache();combo_reset();heavy_reset(pl);instance_destroy(d2);instance_destroy(d3);
                } else if(cls=="Sword") {
                    var d=ft_spawn_dummy(pl.x+60,pl.y);pl.weapon_seq=0;
                    with(pl){sword_combo_active=false;weapon_cooldown=0;master_sword_start(d);repeat(80){sword_combo_clock+=1;if(sword_combo_active)master_sword_step();}}
                    ft_check(pl.weapon_seq==3 && pl.sword_chain_base==0,"the first chain plays hits 1-3 ("+string(pl.weapon_seq)+")");
                    global.class_effects=[];
                    with(pl){sword_combo_active=false;weapon_cooldown=0;master_sword_start(d);repeat(80){sword_combo_clock+=1;if(sword_combo_active)master_sword_step();}}
                    var waves=0;for(var i=0;i<array_length(global.class_effects);i++)if(global.class_effects[i].kind=="sword_wave")waves++;
                    ft_check(pl.weapon_seq==6 && pl.sword_chain_base==3 && waves==2,"the next chain plays hits 4-6 with the pressure waves of the class ("+string(waves)+" waves)");
                    weapon_seq_break(pl);
                    with(pl){sword_combo_active=false;weapon_cooldown=0;master_sword_start(d);repeat(80){sword_combo_clock+=1;if(sword_combo_active)master_sword_step();}}
                    ft_check(pl.sword_chain_base==0 && pl.weapon_seq==3,"after damage the chain starts at hit 1 again");
                    global.talent_ranks={};talent_rebuild_cache();pl.weapon_seq=0;var sw0=global.sword_combo_metrics.swings;
                    with(pl){sword_combo_active=false;weapon_cooldown=0;master_sword_start(d);repeat(80){sword_combo_clock+=1;if(sword_combo_active)master_sword_step();}}
                    ft_check(global.sword_combo_metrics.swings-sw0==1 && !pl.sword_combo_active,"without a large node a chain is one single hit");
                } else if(cls=="Mage") {
                    pl.class_target_x=pl.x+200;pl.class_target_y=pl.y;pl.attack_direction=0;
                    var n0=instance_number(ObjectLightningball);class_move_release(pl,5);
                    ft_check(instance_number(ObjectLightningball)-n0==3,"hit 5 (Sternenfaecher) fires three bolts");
                    class_move_release(pl,6);var f6=global.class_effects[array_length(global.class_effects)-1];
                    ft_check(f6.kind=="mage_star_nova","hit 6 is the supernova");
                    class_move_release(pl,4);f6=global.class_effects[array_length(global.class_effects)-1];
                    ft_check(f6.kind=="mage_star" && abs(f6.radius-170*pl.spell_area)<.5,"hit 4 is the star orb ("+string(f6.radius)+")");
                } else {
                    var counts=[1,3,5,0,7,0],okc=true;pl.attack_direction=0;pl.class_target_x=pl.x+200;pl.class_target_y=pl.y;global.class_effects=[];
                    for(var k=1;k<=6;k++){var n0=instance_number(ObjectLightningball);class_move_release(pl,k);if(instance_number(ObjectLightningball)-n0!=counts[k-1])okc=false;}
                    ft_check(okc,"arrows per hit: 1, 3, 5, hail, 7, hail");
                    var rf=undefined;for(var ri=0;ri<array_length(global.class_effects);ri++)if(global.class_effects[ri].kind=="ranger_rain")rf=global.class_effects[ri]; // the last hail (an own look of the hit follows it, 01.12.2026)
                    ft_check(is_struct(rf) && rf.waves==7,"hit 6 is the big hail with seven waves");
                }
                with(ObjectLightningball)instance_destroy();global.class_effects=[];
                global.talent_ranks=json_parse(keep8);talent_rebuild_cache();apply_passives(pl);pl.weapon_seq=0;
            }
            global.ft_stage=12;global.ft_frame=0;break;
        case 12: { // elemental particles, large nodes, elemental weapon cores (order 28.11.)
            ft_clear();global.hostile_bullets=[];
            var es=element_state(),lw=element_level_weights(),now=global.round_seconds;
            // --- particles replace the coins: one per enemy, experience and element
            var e0=ft_spawn_dummy(pl.x+240,pl.y);e0.hp=0;with(e0)event_perform(ev_step,ev_step_normal);
            var shard=instance_find(ObjectElementParticle,0);
            ft_check(instance_number(ObjectElementParticle)==1 && instance_exists(shard) && !instance_exists(e0),"a dying enemy leaves exactly one elemental particle");
            if(instance_exists(shard)) {
                ft_check(shard.element>=0 && shard.element<ELEMENT_COUNT && shard.sprite_index==element_sprite(shard.element,false) && shard.elem_value==1,"the particle has an element and that element's sprite");
                var xp0=global.xp,sel=shard.element,run0=es.run[sel],orb0=element_orb_count(sel);
                shard.x=pl.x;shard.y=pl.y;with(shard)event_perform(ev_collision,ObjectPlayer);
                ft_check(global.xp==xp0+1,"picking it up gives run experience exactly like the coin");
                ft_check(es.run[sel]==run0+1 && element_orb_count(sel)==orb0,"and counts for its element (run counter); the container stays as it was (K71: orbs fill it)");
                ft_check(!instance_exists(shard),"the particle is consumed on pickup");
            }
            // K71 (user 17.12.2026): all seven elements fall alike in every level
            var rolls=array_create(ELEMENT_COUNT,0);repeat(1400)rolls[element_roll()]++;
            var lo=9999,hi=0;for(var i=0;i<ELEMENT_COUNT;i++){lo=min(lo,rolls[i]);hi=max(hi,rolls[i]);}
            ft_check(lo>=140 && hi<=260,"every element falls about as often as the others ("+string(lo)+" to "+string(hi)+" of 1400)");
            // elites leave large particles of random elements
            ft_clear();with(ObjectElementParticle)instance_destroy();
            var ee=population_spawn_enemy_base(pl.x+140,pl.y),nb=element_elite_drop(ee),ok9=true,n9=0;
            with(ObjectElementParticle){n9++;if(elem_value!=element_config().elite_value || elem_orb)ok9=false;}
            ft_check(nb==element_config().elite_big && n9==nb && ok9,"an elite leaves "+string(nb)+" large particles");
            with(ObjectElementParticle)instance_destroy();ft_clear();
            // the account: every collected particle counts for its element, the HUD shows the sum
            var t9=es.total[2],a9=element_account_total();element_gain(2,5);
            ft_check(es.total[2]==t9+5 && element_account_total()==a9+5,"collected particles count on the element account");
            ft_check(sprite_exists(element_sprite(3,false)) && sprite_exists(element_sprite(6,true)),"all seven elements have small and large particle sprites");
            // --- bosses dissolve into large particles of their element
            ft_clear();
            var mb=boss_spawn("mini_warden");
            if(instance_exists(mb)) {
                var xp1=global.xp;boss_complete(mb);global.gf_freeze_until=0; // K76: the short stop of the kill would hold the steps below
                var big=0,ok_el=true,flying=0,one=noone,orb=noone;with(ObjectElementParticle){if(elem_orb)orb=id;else if(elem_big){big++;one=id;if(element!=2 || elem_value!=element_config().boss_value.mini || xp_value!=0)ok_el=false;if(burst_time>0)flying++;}}
                ft_check(big==element_config().boss_big.mini && ok_el,"a fallen miniboss scatters "+string(big)+" large lightning particles (no extra experience)");
                ft_check(flying==big,"they fly out in an arc first");
                if(instance_exists(one)){with(one)event_perform(ev_collision,ObjectPlayer);ft_check(instance_exists(one),"a particle in flight cannot be collected yet");
                    one.burst_age=one.burst_time;with(one)event_perform(ev_step,ev_step_normal);var st1=es.run[2];one.x=pl.x;one.y=pl.y;with(one)event_perform(ev_collision,ObjectPlayer);
                    ft_check(es.run[2]==st1+element_config().boss_value.mini,"once landed it is worth "+string(element_config().boss_value.mini)+" of its element");}
                // K71: every boss leaves one element orb of a random element; picking it up gives its container a charge
                ft_check(instance_exists(orb) && orb.burst_time>0 && orb.elem_big && !orb.elem_choice,"the boss leaves one element orb, flying out first");
                if(instance_exists(orb)){var oel=orb.element,on0=element_orb_count(oel);orb.burst_age=orb.burst_time;with(orb)event_perform(ev_step,ev_step_normal);orb.x=pl.x;orb.y=pl.y;with(orb)event_perform(ev_collision,ObjectPlayer);
                    ft_check(element_orb_count(oel)==on0+1 && !instance_exists(orb),"picked up, the orb gives a charge to the container of "+element_name(oel));
                    es.orb_n[oel]=on0;es.orb_full[oel]=on0>0;}
            } else ft_check(false,"miniboss spawns for the burst test");
            var de=element_boss_elements("storm_warden"),te=element_boss_elements("twins");
            ft_check(array_length(de)==1 && de[0]==0 && array_length(te)==2,"dragon drops fire, the twins fire and ice");
            ft_clear();
            // --- large node: reach, buy with particles of the element, own for ever, switch for free (back since K59)
            var core=talent_core_id(),bd=talent_big_find(core);
            ft_check(is_struct(bd) && bd.tree==cls,"the class has a large weapon node ("+core+")");
            global.talent_ranks={};talent_rebuild_cache();es.owned={};es.active={};
            for(var i=0;i<ELEMENT_COUNT;i++)es.total[i]=0;
            ft_check(talent_big_block_reason(core,0)=="Erst alle Raenge des Knotens erlernen" && !talent_big_buy(core,0),"a large node without its ranks takes no element");
            if(bd.max>1){global.talent_ranks[$ core]=bd.max-1;talent_rebuild_cache();ft_check(!talent_big_reached(core) && !talent_big_buy(core,0),"one rank short the node still takes no element (the ranks come first)");global.talent_ranks={};talent_rebuild_cache();}
            for(var i=0;i<array_length(bd.req);i++)global.talent_ranks[$ bd.req[i][0]]=bd.req[i][1];
            global.talent_ranks[$ core]=bd.max;talent_rebuild_cache();
            ft_check(talent_big_reached(core) && string_pos("Zu wenig",talent_big_block_reason(core,0))==1,"reached, but without particles the fire version stays locked");
            es.total[1]=bd.cost*3;
            ft_check(!talent_big_buy(core,0),"ice particles do not pay for the fire version");
            es.total[0]=bd.cost+40;
            ft_check(talent_big_buy(core,0) && es.total[0]==40 && talent_big_owned(core,0),"the fire version is bought with fire particles ("+string(bd.cost)+")");
            ft_check(talent_big_active(core)==0,"the first version is active at once");
            ft_check(talent_big_buy(core,1) && talent_big_owned(core,1) && talent_big_active(core)==0,"a second version (ice) is owned too; the active one does not change by itself");
            var ice0=es.total[1];
            ft_check(talent_big_set_active(core,1) && talent_big_active(core)==1 && es.total[1]==ice0 && talent_big_owned(core,0),"switching to ice is free and keeps the fire version");
            ft_check(!talent_big_set_active(core,2) && talent_big_active(core)==1,"a version that is not owned cannot be activated");
            var pts0=global.talent_points;global.talent_points=1;var ice1=es.total[1],small_ok=talent_invest(cls=="Sword" ? "s_edge" : (cls=="Mage" ? "m_power" : (cls=="Samurai" ? "k_edge" : "r_tips")));
            ft_check(small_ok && es.total[1]==ice1,"small nodes cost talent points, never particles");
            global.talent_points=pts0;
            talent_respec();
            ft_check(!talent_big_reached(core) && talent_big_owned(core,0) && talent_big_owned(core,1) && talent_big_active(core)==1,"after a respec the owned versions and the active one remain; the node itself needs its rank again");
            pl.weapon_seq=1;ft_check(weapon_element()==-1,"without a rank the owned element does nothing");
            global.talent_ranks[$ core]=bd.max;talent_rebuild_cache(); // the element mechanics below need the node
            es.total[3]=bd.cost;ft_check(talent_big_buy(core,3) && talent_big_owned(core,3) && talent_big_active(core)==1 && es.total[3]==0,"wind has a version too (since K54 all seven elements; it plays the archetype of the forms)");
            ft_check(talent_big_block_reason(core,3)=="Bereits erworben" && !talent_big_buy(core,3),"an owned version is not bought twice");
            talent_big_set_active(core,3);var hd=talent_hit_detail(1),hl=hd.lines[array_length(hd.lines)-1];talent_big_set_active(core,1);
            ft_check(string_pos(element_name(3)+": ",hl)==1 && string_pos(fm_el_text(3,true),hl)>0,"the hit details name the wind version by its archetype ("+hl+")");
            element_reset_run();es=element_state();
            ft_check(talent_big_active(core)==1 && talent_big_owned(core,0) && talent_big_owned(core,3),"a new run keeps the bought versions and the active one (they live in the account)");
            // --- persistence of stock, owned versions and the active one
            global.talent_persist_override=true;file_delete(savegame_element_file());
            es.loaded="none";es.total[2]=77;es.seen[2]=true;
            ft_check(!element_save(),"a state that was not loaded from the save is never written to it (test stock stays out of the real progress)");
            es.loaded="save";es.dirty=true;element_save();
            global.elem=undefined;var es2=element_state();element_load();
            ft_check(es2.total[2]==77 && es2.total[1]==ice1 && talent_big_owned(core,0) && talent_big_owned(core,1) && talent_big_active(core)==1,"stock, owned versions and the active version survive a restart");
            talent_big_set_active(core,-1);global.elem=undefined;element_state();element_load();
            ft_check(talent_big_active(core)==-1 && talent_big_owned(core,1),"a switched-off node stays off after a restart");
            // a development session after the real game: clean state with the test stock, the save is untouched
            es=element_state();global.boss_test_pending={};
            global.talent_persist_override=false;element_load();
            ft_check(element_state().total[0]==element_config().dev_stock && element_state().loaded=="dev","test mode starts from its own stock, not from the save");
            global.boss_test_pending=undefined;global.talent_persist_override=true;element_load();
            ft_check(element_state().loaded=="save" && element_state().total[2]==77 && element_state().total[0]!=element_config().dev_stock,"back in the real game the save is read again; no test stock leaks in");
            file_delete(savegame_element_file());global.talent_persist_override=false;
            es=element_state();
            // --- elemental weapon cores change the automatic attack
            talent_big_set_active(core,-1);apply_passives(pl);
            var haste0=pl.weapon_haste,mult0=pl.weapon_damage_mult;
            ft_check(pl.weapon_element==-1,"no active version: plain weapon");
            var d1=ft_spawn_dummy(pl.x+60,pl.y),d2=ft_spawn_dummy(pl.x+100,pl.y),far=ft_spawn_dummy(pl.x+520,pl.y);
            apply_attack_damage(d1,10,pl,0);
            ft_check(d1.burn_time<=0 && d2.hp==d2.max_hp && d1.hit_stun<1,"plain weapon hits have no elemental effect");
            // fire: slow and heavy, ignites, every fourth hit explodes
            es.owned[$ talent_big_key(core,0)]=true;talent_big_set_active(core,0);apply_passives(pl);
            var fd=weapon_element_def(0);
            ft_check(pl.weapon_element==0 && abs(pl.weapon_haste-(haste0+fd.haste))<.0001 && abs(pl.weapon_damage_mult-mult0*(1+fd.dmg))<.0001,"fire core: slower ("+string(fd.haste)+") and heavier (x"+string(1+fd.dmg)+")");
            pl.elem_hit_count=0;d2.hp=d2.max_hp;
            apply_attack_damage(d1,10,pl,0);
            ft_check(d1.burn_time>0 && d2.hp==d2.max_hp,"fire core: a hit ignites the enemy");
            repeat(3)apply_attack_damage(d1,10,pl,0);
            ft_check(d2.hp<d2.max_hp && far.hp==far.max_hp,"fire core: the fourth hit explodes onto neighbours, not across the field");
            // ice: chill, third hit freezes, a hit on a frozen enemy shatters it; bosses are never frozen
            talent_big_set_active(core,1);apply_passives(pl);
            var idf=weapon_element_def(1);d1.slow_time=0;d1.slow_factor=1;d1.hit_stun=0;
            apply_attack_damage(d1,10,pl,0);
            ft_check(pl.weapon_element==1 && d1.slow_time>0 && d1.slow_factor<=idf.chill_factor && d1.hit_stun<idf.freeze_seconds,"ice core: a hit chills");
            apply_attack_damage(d1,10,pl,0);apply_attack_damage(d1,10,pl,0);
            ft_check(d1.hit_stun>=idf.freeze_seconds-.01 && d1.elem_frozen_until>now,"ice core: the third hit freezes the enemy");
            var hp_f=d1.hp;apply_attack_damage(d1,10,pl,0);
            ft_check(hp_f-d1.hp>=18 && d1.elem_frozen_until==0,"ice core: hitting a frozen enemy shatters it for about double damage ("+string(hp_f-d1.hp)+")");
            repeat(3)apply_attack_damage(d1,10,pl,0);
            ft_check(d1.elem_frozen_until==0,"ice core: no second freeze right after (lockout)");
            var fb=boss_spawn("mini_sentinel");
            if(instance_exists(fb)){fb.hp=fb.max_hp;repeat(4)apply_attack_damage(fb,10,pl,0);ft_check(fb.slow_time>0 && fb.slow_factor>=idf.chill_boss-.001 && !variable_instance_exists(fb,"elem_frozen_until"),"ice core: a boss is only slowed slightly, never frozen");with(fb)instance_destroy();boss_cleanup(fb);}
            // lightning: every hit arcs on to two more enemies
            es.owned[$ talent_big_key(core,2)]=true;talent_big_set_active(core,2);apply_passives(pl);
            d1.hp=d1.max_hp;d2.hp=d2.max_hp;far.hp=far.max_hp;var d3=ft_spawn_dummy(pl.x+140,pl.y+30),d4=ft_spawn_dummy(pl.x+90,pl.y-40);
            apply_attack_damage(d1,20,pl,0);
            var arced=(d2.hp<d2.max_hp ? 1 : 0)+(d3.hp<d3.max_hp ? 1 : 0)+(d4.hp<d4.max_hp ? 1 : 0);
            ft_check(pl.weapon_element==2 && arced==2 && far.hp==far.max_hp,"lightning core: a hit arcs to exactly two nearby enemies ("+string(arced)+")");
            ft_check(d1.shock_time>0,"lightning core: targets are shocked");
            talent_big_set_active(core,-1);es.owned={};es.active={};apply_passives(pl);ft_clear();
            // --- the element belongs to the node that owns the hit: hits 1-3 the first large node, 4-6 the second
            {
                var pre2=cls=="Mage" ? "m" : (cls=="Ranger" ? "r" : (cls=="Samurai" ? "k" : "s")),keep_ranks=json_stringify(global.talent_ranks);
                global.talent_ranks[$ pre2+"_core"]=2;global.talent_ranks[$ pre2+"_flow"]=1;talent_rebuild_cache();
                es.owned[$ talent_big_key(pre2+"_core",0)]=true;es.active[$ pre2+"_core"]="fire";es.owned[$ talent_big_key(pre2+"_flow",1)]=true;es.active[$ pre2+"_flow"]="ice";
                pl.weapon_seq=2;var e_low=weapon_element();pl.weapon_seq=5;var e_high=weapon_element();
                ft_check(e_low==0 && e_high==1,"fire on hits 1-3 and ice on hits 4-6 at the same time ("+string(e_low)+", "+string(e_high)+")");
                global.talent_ranks[$ pre2+"_core"]=0;global.talent_ranks[$ pre2+"_flow"]=0;talent_rebuild_cache();pl.weapon_seq=1;
                ft_check(weapon_element()==-1,"an element of a node without a rank does nothing");
                es.owned={};es.active={};pl.weapon_seq=0;global.talent_ranks=json_parse(keep_ranks);talent_rebuild_cache();apply_passives(pl);
            }
            // --- run totals (status page, world map)
            run_progress_reset();var tt=run_totals();
            run_stats_damage(0,40);run_stats_damage(SPELL.FIREBALL,25);run_stats_damage(0,5,false);run_stats_heal(SPELL.FIREBALL,7);run_stats_cast(SPELL.FIREBALL);
            ft_check(tt.auto_damage==45 && tt.auto_hits==1 && tt.spell_damage==25 && tt.healing==7 && tt.casts==1,"run totals split auto and spell damage, count hits, heals and triggers");
            ft_check(!run_progress_enabled(),"places and goals stay off in test builds unless a test switches them on");
                        global.run_progress_force=true;run_progress_reset();run_progress_place();var rp=run_progress(),ok=array_length(rp.pois)==12,far=true;
            for(var k=0;k<array_length(rp.pois);k++){if(point_distance(rp.pois[k].x,rp.pois[k].y,pl.x,pl.y)<run_progress_config().start_gap)far=false;for(var q=k+1;q<array_length(rp.pois);q++)if(point_distance(rp.pois[k].x,rp.pois[k].y,rp.pois[q].x,rp.pois[q].y)<run_progress_config().gap)far=false;}
            var rp_kinds={};for(var k=0;k<array_length(rp.pois);k++)rp_kinds[$ rp.pois[k].kind]=true;
            ft_check(ok && far && array_length(rp.goals)==2 && array_length(variable_struct_get_names(rp_kinds))==7,"twelve places of seven kinds lie all over the map, away from the start and from each other; two goals");
            // a place is explored by standing in it: the altar blesses, the camp leaves a potion and a bomb (01.12.2026)
            var rp_alt=undefined,rp_camp=undefined;for(var k=0;k<array_length(rp.pois);k++){if(rp.pois[k].kind=="altar")rp_alt=rp.pois[k];if(rp.pois[k].kind=="camp")rp_camp=rp.pois[k];}
            var rp_h0=pl.weapon_haste,rp_n0=instance_number(ObjectRunPickup),rp_both=is_struct(rp_alt) && is_struct(rp_camp);if(rp_both){run_progress_explored(rp_alt);run_progress_explored(rp_camp);}apply_passives(pl);
            ft_check(rp_both && pl.weapon_haste>rp_h0+.2 && instance_number(ObjectRunPickup)==rp_n0+2,"an altar blesses with tempo, a camp leaves a potion and a bomb");
            global.run_blessing_until=0;with(ObjectRunPickup)instance_destroy();apply_passives(pl);
            var first=json_stringify(rp.pois),seed=rp.seed;
                        run_progress_reset();global.run_progress.seed=seed;global.run_progress.rng=seed;run_progress_place();
            ft_check(json_stringify(run_progress().pois)==first,"the places follow the seed of the run");
            var ruin=undefined;for(var k=0;k<array_length(run_progress().pois);k++)if(run_progress().pois[k].kind=="ruin")ruin=run_progress().pois[k];
            ft_check(is_struct(ruin) && !scenery_point_blocked(ruin.x,ruin.y,100),"the ruin lies on free ground of the floor plan, clear of walls and pillars"); // the spot run_progress_spot_free tested (6 px higher failed now and then, 08.12.)
            
            global.run_progress_force=false;run_progress_reset();ft_clear();
            // --- movement talents (order 28.11.): jump distance, landing recovery, dodge distance
            var mcfg=movement_config(),step_of=function(_pl,_jump) {
                _pl.motion_state=player_motion_state.grounded;_pl.dodge_timer=0;_pl.mobility_cooldown=0;_pl.dodge_cooldown=0;_pl.jump_time=0;_pl.boss_root_time=0;
                var sx=_pl.x,sy=_pl.y;
                movement_step(_pl,1/60,true,0,_pl.moveSpeed,_jump,!_jump); // starts the jump or the roll and moves one frame
                var moved=point_distance(sx,sy,_pl.x,_pl.y);
                _pl.x=sx;_pl.y=sy;_pl.motion_state=player_motion_state.grounded;_pl.dodge_timer=0;_pl.jump_time=0;_pl.jump_height=0;_pl.mobility_cooldown=0;_pl.dodge_cooldown=0;
                return moved;
            };
            global.talent_ranks={};talent_rebuild_cache();apply_passives(pl);
            var jump0=step_of(pl,true),roll0=step_of(pl,false);
            global.talent_ranks[$ "g_leap"]=3;global.talent_ranks[$ "g_roll"]=3;talent_rebuild_cache();apply_passives(pl);
            var jump1=step_of(pl,true),roll1=step_of(pl,false);
            ft_check(jump0>0 && abs(jump1/jump0-1.18)<.01,"Weiter Sprung 3: +18% jump distance per frame ("+string(jump1/max(.001,jump0))+")");
            ft_check(roll0>0 && abs(roll1/roll0-1.18)<.01,"Gewandte Rolle 3: +18% dodge distance per frame ("+string(roll1/max(.001,roll0))+")");
            pl.motion_state=player_motion_state.falling;pl.jump_time=mcfg.jump_duration-.001;pl.jump_direction=0;pl.jump_second_used=true;movement_step(pl,1/60,false,0,0,false,false);
            ft_check(pl.motion_state==player_motion_state.grounded && abs(pl.mobility_cooldown-mcfg.landing_recovery*(1-.24))<.02,"Weiter Sprung 3: landing recovery 24% shorter ("+string(pl.mobility_cooldown)+")");
            pl.mobility_cooldown=0;global.talent_ranks={};talent_rebuild_cache();apply_passives(pl);
            // --- order 28.11.: shorter roll cooldown and landing pause, wide dive window, afterimages of the dash, burst cap
            ft_check(abs(mcfg.dodge_cooldown-1.1)<.001 && abs(mcfg.landing_recovery-.2)<.001,"roll cooldown 1.1 s and landing pause 0.2 s");
            var dive_at=function(_pl,_share,_early) {
                var c=movement_config(),sx=_pl.x,sy=_pl.y,guard=0;
                _pl.motion_state=player_motion_state.grounded;_pl.jump_height=0;_pl.jump_time=0;_pl.mobility_cooldown=0;_pl.dodge_timer=0;_pl.boss_root_time=0;
                movement_step(_pl,1/60,true,0,_pl.moveSpeed,true,false);
                if(_early)movement_step(_pl,1/60,true,0,_pl.moveSpeed,true,false); // a press right after take-off must not use up the dive
                while(_pl.jump_time<c.jump_duration*_share && guard<80){movement_step(_pl,1/60,true,0,_pl.moveSpeed,false,false);guard++;}
                movement_step(_pl,1/60,true,0,_pl.moveSpeed,true,false);
                var dived=_pl.motion_state==player_motion_state.diving;
                _pl.x=sx;_pl.y=sy;_pl.motion_state=player_motion_state.grounded;_pl.jump_height=0;_pl.jump_time=0;_pl.dive_time=0;_pl.slide_iframe_time=0;_pl.mobility_cooldown=0;_pl.jump_second_used=false;
                return dived;
            };
            ft_check(dive_at(pl,.25,false) && dive_at(pl,.5,false) && dive_at(pl,.8,false),"the dive starts at 25 %, 50 % and 80 % of the jump");
            ft_check(!dive_at(pl,.08,false) && !dive_at(pl,.92,false),"no dive right after take-off or right before landing");
            ft_check(dive_at(pl,.5,true),"a too early press costs nothing: the dive still starts afterwards");
            // --- K76 (19.12.2026): input buffer 0.15 s, the roll cuts the landing and slide recovery, never in the air, ready flash
            var k76_reset=function(_pl){_pl.motion_state=player_motion_state.grounded;_pl.dodge_timer=0;_pl.dodge_cooldown=0;_pl.mobility_cooldown=0;_pl.jump_time=0;_pl.jump_height=0;_pl.dodge_buffer=0;_pl.jump_buffer=0;_pl.boss_root_time=0;};
            var kx=pl.x,ky=pl.y;k76_reset(pl);pl.mobility_cooldown=movement_config().slide_recovery;
            movement_step(pl,1/60,true,0,pl.moveSpeed,false,true);
            ft_check(pl.dodge_timer>0 && pl.mobility_cooldown<=0,"K76: the roll cuts the recovery after a slide");
            k76_reset(pl);pl.motion_state=player_motion_state.rising;pl.jump_time=.1;movement_step(pl,1/60,true,0,pl.moveSpeed,false,true);
            ft_check(pl.dodge_timer<=0,"K76: no roll in the air");
            k76_reset(pl);pl.dodge_cooldown=.1;movement_step(pl,1/60,true,0,pl.moveSpeed,false,true);var k_wait=pl.dodge_timer<=0;
            repeat(7)if(pl.dodge_timer<=0)movement_step(pl,1/60,true,0,pl.moveSpeed,false,false);
            ft_check(k_wait && pl.dodge_timer>0,"K76: a roll pressed 0.1 s before it is ready starts by itself");
            k76_reset(pl);pl.dodge_cooldown=.3;movement_step(pl,1/60,true,0,pl.moveSpeed,false,true);repeat(20)movement_step(pl,1/60,true,0,pl.moveSpeed,false,false);
            ft_check(pl.dodge_timer<=0,"K76: a press 0.3 s too early is forgotten");
            k76_reset(pl);pl.mobility_cooldown=.1;movement_step(pl,1/60,true,0,pl.moveSpeed,true,false);var j_wait=pl.motion_state==player_motion_state.grounded;
            repeat(7)if(pl.motion_state==player_motion_state.grounded)movement_step(pl,1/60,true,0,pl.moveSpeed,false,false);
            ft_check(j_wait && pl.motion_state==player_motion_state.rising,"K76: a jump pressed during the landing pause starts when it ends");
            k76_reset(pl);pl.dodge_cooldown=1/120;pl.dodge_was_ready=false;pl.dodge_ready_flash=0;movement_step(pl,1/60,false,0,0,false,false);
            ft_check(pl.dodge_ready_flash>.9,"K76: the roll flashes when it is ready again");
            k76_reset(pl);pl.dodge_ready_flash=0;pl.x=kx;pl.y=ky;
            // --- K76 package 2: hit pause for every class, crits and heavy spell hits; short stop at most 60 ms; one shake with a cap
            var hk=instance_create_layer(pl.x+70,pl.y,"Instances",ObjectMonster),hk_keep=global.selected_character;global.selected_character="Mage";
            hit_reaction(hk,pl,0);var hk_w=abs(hk.hitstop_t-HITSTOP_FRAMES/60)<.001 && hk.twitch_t>0;hk.hitstop_t=-1;
            hit_reaction(hk,pl,101,false,1);var hk_light=hk.hitstop_t<=0;
            hit_reaction(hk,pl,101,false,hk.max_hp*.3);var hk_heavy=abs(hk.hitstop_t-HITSTOP_FRAMES_HEAVY/60)<.001;hk.hitstop_t=-1;
            hit_reaction(hk,pl,101,true,1);var hk_crit=abs(hk.hitstop_t-HITSTOP_FRAMES_HEAVY/60)<.001;
            ft_check(hk_w && hk_light && hk_heavy && hk_crit,"K76: hit pause for the arcanist's weapon too, for crits and heavy spell hits, not for light spell hits");
            var gc=array_length(global.gf_corpses);gf_corpse_add(hk);ft_check(array_length(global.gf_corpses)==gc+1,"K76: a slain enemy leaves a falling picture");
            global.selected_character=hk_keep;with(hk)instance_destroy();
            gf_freeze(1);var fz_ok=global.gf_freeze_until-current_time<=60 && gf_frozen();global.gf_freeze_until=0;
            ft_check(fz_ok && !gf_frozen(),"K76: the short stop lasts at most 60 ms");
            var sh_lv=gf_shake_level();global.gf_shake_lv=2;gf_shake_add(3);var sh_cap=global.gf_shake.t==1;global.gf_shake.t=0;
            global.gf_shake_lv=0;gf_shake_add(.5);var sh_off=global.gf_shake.t==0;global.gf_shake_lv=sh_lv;
            ft_check(sh_cap && sh_off,"K76: the shake is capped at full trauma and silent when set to Aus");
            var st=settings_rows(),st_ok=array_length(st)==9 && st[7][0]=="Bildschirmwackeln" && st[8][0]=="Schadenszahlen";for(var i=0;i<array_length(st);i++)if(st[i][1]=="" || string_pos(":",st[i][1])>0)st_ok=false;
            ft_check(st_ok && menu_labels("settings")[array_length(st)]=="Zurueck zum Titelbildschirm","K76: one settings list with values for title, pause and options");
            // --- K77: steps on the ground, only for the classic Samurai and the new Arkanistin with her fox (user 19.12.2026)
            var sy_sam=step_sync_sheet("spr_fg_samurai_run_left"),sy_arc=step_sync_sheet("spr_alt_arcanist_run_down_left");
            var sy_ok=is_struct(sy_sam) && is_struct(sy_arc) && is_struct(step_sync_sheet("spr_alt_fox_run_up")) && is_undefined(step_sync_sheet("spr_alt_hero_run_left"))
                && is_undefined(step_sync_sheet("spr_fg_arcanist_run_left")) && array_length(sy_arc.ox)==sy_arc.n && player_look_painted("arcanist");
            with(pl){
                var sy_keep=[visual_step,visual_step_phase,visual_action_now,visual_sprite_index,visual_size],sn=sy_arc.n;
                visual_step=sy_arc;visual_step_phase=0;visual_size=ALT_SCALE;
                var sy_len=sy_arc.len*player_scale*visual_size,sy_f0=player_step_advance(0,sn),sy_seq=true;
                for(var sy_i=1;sy_i<=sn;sy_i++){var sy_f=player_step_advance(sy_len/sn*1.001,sn);sy_seq=sy_seq && sy_f==(sy_f0+sy_i) mod sn;}
                sy_ok=sy_ok && sy_f0==round(sy_arc.p0*sn) mod sn && sy_seq && abs(frac(visual_step_phase+.5)-.5)<.01 && player_step_advance(0,sn)==sy_f0;
                visual_sprite_index=asset_get_index("spr_alt_arcanist_run_down_left");visual_action_now="run";var sy_o=player_step_ox(visual_sprite_index,2);
                visual_action_now="idle";sy_ok=sy_ok && sy_o==sy_arc.ox[2] && player_step_ox(visual_sprite_index,2)==0;
                visual_step=sy_keep[0];visual_step_phase=sy_keep[1];visual_action_now=sy_keep[2];visual_sprite_index=sy_keep[3];visual_size=sy_keep[4];
            }
            ft_check(sy_ok,"K77: walk and run frames of the classic Samurai and the new Arkanistin advance by distance, one frame per eighth of the stride, and stand on the body; every other look keeps its old timing");
            // --- K76 package 6: "Neu wuerfeln" three times a run in the level-up, never at a chest
            var rr_keep=global.reroll_left,rr_rng=global.choice_rng;global.reroll_left=REROLL_PER_RUN;spell_choices_v2("levelup");
            var rr_ok=spell_reroll_can(),rr_n=0;while(spell_reroll())rr_n++;
            rr_ok=rr_ok && rr_n==REROLL_PER_RUN && spell_reroll_left()==0 && !spell_reroll_can() && global.levelup_active && array_length(global.spell_options)>0;
            global.reroll_left=1;global.levelup_active=false;spell_choices_v2("chest");var rr_chest=!spell_reroll_can() && !spell_reroll();
            ft_check(rr_ok && rr_chest && global.reroll_left==1,"K76: three new draws of cards in a level-up, none at a chest ("+string(rr_n)+" draws)");
            global.reroll_left=rr_keep;global.choice_rng=rr_rng;global.game_paused=false;global.levelup_active=false;global.chest_collected=false;global.spell_options=[];global.choice_open=false;
            // --- K76 package 4: a hit on the hero leaves a red arc toward its source for a moment; low life beats
            global.hc_hurt=[];global.hc_hit_from=[pl.x+200,pl.y,current_time];hc_hurt_add(pl);
            var hu_ok=array_length(global.hc_hurt)==1 && abs(angle_difference(global.hc_hurt[0].a,0))<25;hc_step(HC_HURT_TIME+.05);hu_ok=hu_ok && array_length(global.hc_hurt)==0;
            var hb_hp=pl.hp;pl.hp=pl.max_hp*.2;global.hc_beat_t=0;hc_step(1/60);var hb_on=global.hc_beat_t>0;pl.hp=pl.max_hp;hc_step(1/60);var hb_off=global.hc_beat_t==0;pl.hp=hb_hp;
            ft_check(hu_ok && hb_on && hb_off,"K76: a hit leaves a red arc toward its source that fades, low life starts the heartbeat");
            if(variable_instance_exists(pl,"fx_draw") && is_struct(pl.fx_draw)) {
                var gx=pl.x,gy=pl.y;pl.dodge_cooldown=0;pl.mobility_cooldown=0;fx_char_step(1/60);
                movement_step(pl,1/60,true,0,pl.moveSpeed,false,true);
                var ghost_max=0;for(var gf=0;gf<9;gf++){fx_char_step(1/60);ghost_max=max(ghost_max,array_length(pl.fx_dash));if(pl.dodge_timer>0)movement_step(pl,1/60,true,0,pl.moveSpeed,false,false);}
                ft_check(ghost_max>=3 && pl.fx_dash_from.t>0 && point_distance(gx,gy,pl.x,pl.y)>60,"the roll leaves afterimages and speed lines ("+string(ghost_max)+" afterimages, "+string(round(point_distance(gx,gy,pl.x,pl.y)))+" px)");
                repeat(40)fx_char_step(1/60);
                ft_check(array_length(pl.fx_dash)==0 && pl.fx_dash_from.t<=0,"afterimages fade completely");
                pl.x=gx;pl.y=gy;pl.dodge_timer=0;pl.dodge_cooldown=0;pl.mobility_cooldown=0;
            } else ft_check(false,"the player was drawn before the dash test (fx_draw)");
            var bc_paused=global.game_paused,bc_cfg=loot_config(),bc_t=global.round_seconds;global.game_paused=false;
            pl.hp=pl.max_hp;pl.contact_burst_until=-1;pl.motion_state=player_motion_state.grounded;pl.dodge_timer=0;
            var crowd=[];for(var ce=0;ce<20;ce++){var en=ft_spawn_dummy(pl.x+10,pl.y);en.damage=pl.max_hp*.1;en.skeleton_strike=true;en.hit_stun=0;array_push(crowd,en);}
            var bc_hits=0;for(var ce=0;ce<20;ce++)if(player_contact(pl,crowd[ce]))bc_hits++;
            var bc_lost=pl.max_hp-pl.hp;
            ft_check(bc_hits>=2 && bc_hits<=4 && bc_lost>0 && bc_lost<=pl.max_hp*bc_cfg.contact_burst_share+.01,"a crowd of 20 touching at once takes at most "+string(round(bc_cfg.contact_burst_share*1000)/10)+" % of the life per window ("+string(bc_hits)+" hits, "+string(bc_lost)+" of "+string(pl.max_hp)+")");
            global.round_seconds+=bc_cfg.contact_burst_window*.5;var bc_mid=0;for(var ce=0;ce<20;ce++)if(player_contact(pl,crowd[ce]))bc_mid++;
            ft_check(bc_mid==0,"no further touch damage inside the window");
            var bc_hp=pl.hp;player_receive_damage(pl,pl.max_hp*.2,"all");
            ft_check(pl.hp<bc_hp,"attacks and hazards are not capped");
            global.round_seconds+=bc_cfg.contact_burst_window*.6;pl.hp=pl.max_hp;var bc_next=0;for(var ce=0;ce<20;ce++)if(player_contact(pl,crowd[ce]))bc_next++;
            ft_check(bc_next>=2 && pl.max_hp-pl.hp<=pl.max_hp*bc_cfg.contact_burst_share+.01,"the next window lets the crowd hit again ("+string(bc_next)+" hits)");
            // since 17.12.2026 (user) a jump no longer protects against the touch of ordinary enemies, only roll and slide do
            global.round_seconds+=bc_cfg.contact_burst_window*1.1;pl.hp=pl.max_hp;pl.contact_burst_until=-1;pl.motion_state=player_motion_state.rising;
            for(var ce=0;ce<20;ce++)crowd[ce].contact_next=-1;var bc_jump=0;for(var ce=0;ce<20;ce++)if(player_contact(pl,crowd[ce]))bc_jump++;
            ft_check(bc_jump>=1 && pl.hp<pl.max_hp,"a jump does not protect against the touch of a crowd ("+string(bc_jump)+" hits)");
            pl.motion_state=player_motion_state.grounded;pl.dodge_timer=.1;pl.hp=pl.max_hp;pl.contact_burst_until=-1;global.round_seconds+=bc_cfg.contact_burst_window*1.1;
            for(var ce=0;ce<20;ce++)crowd[ce].contact_next=-1;var bc_roll=0;for(var ce=0;ce<20;ce++)if(player_contact(pl,crowd[ce]))bc_roll++;
            ft_check(bc_roll==0 && pl.hp==pl.max_hp,"the roll still protects ("+string(bc_roll)+" hits)");pl.dodge_timer=0;
            for(var ce=0;ce<20;ce++)instance_destroy(crowd[ce],false);
            global.round_seconds=bc_t;global.game_paused=bc_paused;pl.hp=pl.max_hp;pl.contact_burst_until=-1;pv3_after_damage(pl);
            // --- damage meter (K70, 17.12.2026): weapon, discharges and reactions book their damage, a fusion is one row of both
            var dm_keep=global.run_spell_stats,dm_act=global.active_spells;run_stats_reset();
            run_stats_damage(0,100);run_stats_damage(-3,40);global.rx_firing=true;run_stats_damage(-3,10);global.rx_firing=false;
            global.active_spells=[{id:101,level:9,fused:103,name:spell_title(101),cooldown_timer:0}];run_stats_damage(101,30);run_stats_damage(103,20);run_stats_heal(301,15);
            var dm=dmeter_rows(0),dm_w=0,dm_e=0,dm_r=0,dm_f=0,dm_n=0;
            for(var q=0;q<array_length(dm.rows);q++){var r=dm.rows[q];if(r.name=="Waffe")dm_w=r.amount;else if(r.name=="Entladungen")dm_e=r.amount;else if(r.name=="Reaktionen")dm_r=r.amount;else if(r.sid==101){dm_f=r.amount;dm_n++;}else if(r.sid==103)dm_n++;}
            ft_check(dm_w==100 && dm_e==40 && dm_r==10 && dm_f==50 && dm_n==1 && dm.total==200 && dm.rows[0].name=="Waffe","the damage meter books weapon, discharges, reactions and a fusion as one row ("+string(dm_w)+"/"+string(dm_e)+"/"+string(dm_r)+"/"+string(dm_f)+", total "+string(dm.total)+")");
            var dh=dmeter_rows(1);ft_check(array_length(dh.rows)==1 && dh.rows[0].amount==15,"the healing page lists the healing of a passive");
            global.run_spell_stats=dm_keep;global.active_spells=dm_act;
            // --- bullet hell (K53, 09.12.2026): library, emitters, the core of the hero, the guard after a hit, melee cuts
            {
                var bpk=global.game_paused,bpx=pl.x,bpy=pl.y;global.game_paused=false;global.hostile_bullets=[];bp_reset();global.bp_crowd_off=true; // the crowd fire is checked on its own below
                var bsrc=ft_spawn_dummy(pl.x+100,pl.y);
                bp_fire(bsrc,bsrc,"ring",10,undefined,0);bp_step(1/60);var ring_n=array_length(global.hostile_bullets);
                global.hostile_bullets=[];bp_fire(bsrc,bsrc,"spiral",10,undefined,0);for(var s=0;s<150;s++)bp_step(1/60);var spiral_n=array_length(global.hostile_bullets);
                global.hostile_bullets=[];bp_fire(bsrc,bsrc,"grid",10,undefined,0);bp_step(1/60);var grid_n=array_length(global.hostile_bullets);
                ft_check(ring_n>=13 && ring_n<=15 && spiral_n==42 && grid_n==6 && array_length(bp_list())==1,"bullet patterns: a ring leaves an open lane ("+string(ring_n)+" of 16), a spiral fires 14 waves of 3 ("+string(spiral_n)+"), a grid leaves one lane ("+string(grid_n)+" of 7) and keeps its emitter for the next waves");
                // the Rares fire about half (K61): the spiral 7 waves of 3, the flower 6 a wave; the ring is not thinned
                global.hostile_bullets=[];bp_reset();bp_fire(bsrc,bsrc,"spiral",10,bp_rare_mods("spiral"),0);for(var s=0;s<150;s++)bp_step(1/60);var rsp_n=array_length(global.hostile_bullets);
                global.hostile_bullets=[];bp_reset();bp_fire(bsrc,bsrc,"flower",10,bp_rare_mods("flower"),0);bp_step(1/60);var rfl_n=array_length(global.hostile_bullets);
                ft_check(rsp_n==21 && rfl_n==6 && is_undefined(bp_rare_mods("ring")) && BP_CAP==300,"the Rares fire about half the shots: spiral "+string(rsp_n)+" of 42, flower "+string(rfl_n)+" of 12 a wave, the ring whole; at most 300 shots (K61)");
                global.hostile_bullets=[];bp_reset();
                bsrc.elite_bp_t=0;bsrc.elite_bp_n=0;bsrc.damage=10;elite_bp_step(bsrc,1/60,bsrc);
                ft_check(array_length(bp_list())==1 && bp_list()[0].name=="ring_double" && bsrc.elite_bp_t>3,"an elite fires the first pattern of its list, then rests");
                global.hostile_bullets=[];bp_reset();pl.hp=pl.max_hp;pl.bullet_guard_until=-1;pl.jump_height=0;
                var bc0=player_core(pl);
                array_push(global.hostile_bullets,{owner:bsrc,x:bc0.x-30,y:bc0.y+12,px:bc0.x-30,py:bc0.y+12,vx:600,vy:0,radius:7,age:0,life:5,damage:5,bp:4,curve:0,wob:0,wob_hz:0});
                boss_hazards_step(.1);var core_miss=pl.bullet_guard_until<global.round_seconds; // 12 px under the core: hit the old body, misses now
                array_push(global.hostile_bullets,{owner:bsrc,x:bc0.x-30,y:bc0.y,px:bc0.x-30,py:bc0.y,vx:600,vy:0,radius:7,age:0,life:5,damage:5,bp:4,curve:0,wob:0,wob_hz:0});
                boss_hazards_step(.1);var core_hit=pl.bullet_guard_until>global.round_seconds;
                array_push(global.hostile_bullets,{owner:bsrc,x:bc0.x-30,y:bc0.y,px:bc0.x-30,py:bc0.y,vx:600,vy:0,radius:7,age:0,life:5,damage:5,bp:4,curve:0,wob:0,wob_hz:0});
                boss_hazards_step(.1);var guarded=array_length(global.hostile_bullets)==2;
                ft_check(core_miss && core_hit && guarded,"shots hit only the small core of the hero (12 px below it is a miss), and the next shot flies through for a moment (miss "+string(core_miss)+", hit "+string(core_hit)+", through "+string(guarded)+")");
                // in a jump the core column from the standing core up to the raised one counts (G4: jumping dodges nothing)
                global.hostile_bullets=[];pl.bullet_guard_until=-1;pl.jump_height=40;
                array_push(global.hostile_bullets,{owner:bsrc,x:bc0.x-30,y:bc0.y,px:bc0.x-30,py:bc0.y,vx:600,vy:0,radius:7,age:0,life:5,damage:5,bp:4,curve:0,wob:0,wob_hz:0});
                boss_hazards_step(.1);var jump_hit=pl.bullet_guard_until>global.round_seconds;pl.bullet_guard_until=-1;
                array_push(global.hostile_bullets,{owner:bsrc,x:bc0.x-30,y:bc0.y-60,px:bc0.x-30,py:bc0.y-60,vx:600,vy:0,radius:7,age:0,life:5,damage:5,bp:4,curve:0,wob:0,wob_hz:0});
                boss_hazards_step(.1);var jump_over=pl.bullet_guard_until<global.round_seconds;pl.jump_height=0;pl.bullet_guard_until=-1;
                ft_check(jump_hit && jump_over,"in a jump a shot at the standing core still hits, one 20 px above the raised core passes (hit "+string(jump_hit)+", over "+string(jump_over)+")");
                global.hostile_bullets=[];
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x+40,y:pl.y-10,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x-40,y:pl.y-10,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x+200,y:pl.y-10,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                var bcut=bp_cut_arc(pl.x,pl.y-10,0,60,80);
                ft_check(bcut==1 && array_length(global.hostile_bullets)==2,"a melee arc cuts the shots inside it only ("+string(bcut)+" cut)");
                // a round sweep of 360 degrees cuts all around, a swept half from 0 to 180 only the shots on that side
                global.hostile_bullets=[];
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x+40,y:pl.y-10,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x-40,y:pl.y-10,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x,y:pl.y+30,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                var bround=bp_cut_sector(pl.x,pl.y-10,80,-180,180);
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x+40,y:pl.y-10,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x,y:pl.y-60,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                array_push(global.hostile_bullets,{owner:bsrc,x:pl.x,y:pl.y+30,vx:0,vy:0,radius:7,age:0,life:5,damage:5});
                var bhalf=bp_cut_sector(pl.x,pl.y-10,80,0,180);
                ft_check(bround==3 && bhalf==2 && array_length(global.hostile_bullets)==1,"a round sweep cuts every shot around, a half sweep of 180 degrees only its side (round "+string(bround)+", half "+string(bhalf)+")");
                // crowd fire (mix by rank, 10.12.2026): an ordinary enemy in reach fires a small fan after its charge; elites never
                global.bp_crowd_off=false;global.hostile_bullets=[];bp_reset();
                var cm=ft_spawn_dummy(pl.x+150,pl.y);cm.damage=10;global.bp_crowd_budget=1;bsrc.damage=0;
                bp_crowd_step(1/60);var crowd_n=array_length(bp_list()),crowd_fan=crowd_n==1 && bp_list()[0].src==cm && bp_list()[0].name=="fan_small" && bp_list()[0].t>.3;
                bp_reset();cm.bp_next=-1;cm.elite=true;global.bp_crowd_budget=1;bp_crowd_step(1/60);var crowd_elite=array_length(bp_list());
                ft_check(crowd_fan && crowd_elite==0,"crowd fire: an ordinary enemy in reach fires a small fan after a charge, an elite is left to its own patterns ("+string(crowd_n)+", elite "+string(crowd_elite)+")");
                instance_destroy(cm,false);global.bp_crowd_off=true;
                instance_destroy(bsrc,false);global.hostile_bullets=[];bp_reset();pl.bullet_guard_until=-1;pl.hp=pl.max_hp;pl.x=bpx;pl.y=bpy;global.game_paused=bpk;
            }
            ft_check(talent_find("g_leap").tree=="general" && talent_find("g_roll").req[0][0]=="g_breath","movement talents are small nodes of the general tree");
            // --- hit rules (order 28.11.): no hit heights; flying attacks against the visible body, ground areas against the feet
            {
                pl.x=2000;pl.y=2000;pl.motion_state=player_motion_state.grounded;pl.jump_height=0;pl.dodge_timer=0;pl.slide_iframe_time=0;
                ft_check(player_body_hit(pl,1900,1960,2100,1960,10),"an orb flying through the upper body hits (was a miss: only the foot point counted)");
                ft_check(player_body_hit(pl,1900,1992,2100,1992,10) && player_body_hit(pl,1975,1900,1975,1950,10)==false,"an orb at the feet hits, an orb 25 px beside the body misses");
                ft_check(!player_body_hit(pl,1900,1905,2100,1905,10) && player_body_hit(pl,2012,1940,2012,1941,10),"an orb above the head misses, an orb touching the side of the torso hits");
                pl.jump_height=60;
                ft_check(player_body_hit(pl,1900,1985,2100,1985,10) && player_body_hit(pl,1900,1890,2100,1890,10),"jumping dodges nothing: the column from the ground to the lifted head is hit");
                pl.jump_height=0;
                // a safe checkerboard field stays safe although the head reaches into the dangerous field above it
                var cg=telegraph_make("checker",0,0,160,1,0,0,160);cg.parity=0;cg.bounds=[0,0,room_width,room_height];
                var cc=floor(2000/160),cr=floor(2000/160),safe_par=((cc+cr) mod 2+2) mod 2;cg.parity=1-safe_par; // the cell of the player is safe
                pl.x=cc*160+80;pl.y=cr*160+16; // feet just below the upper edge: the sprite's body lies in the dangerous cell above
                var feet_safe=!telegraph_contains(cg,pl.x,pl.y-10),head_in=telegraph_contains(cg,pl.x,pl.y-PLAYER_BODY_TOP);
                ft_check(feet_safe && head_in,"safe checkerboard field: the feet stand in the safe field, the head overlaps the dangerous one, no hit (feet "+string(feet_safe)+", head in danger "+string(head_in)+")");
                // protection: only the roll and the start of a slide; the jump protects from nothing
                var hpz=pl.hp;pl.motion_state=player_motion_state.rising;pl.jump_height=40;player_receive_damage(pl,5,"ground");
                ft_check(pl.hp<hpz,"a jump no longer protects from a ground attack");
                hpz=pl.hp;pl.motion_state=player_motion_state.sliding;pl.jump_height=0;pl.slide_iframe_time=0;player_receive_damage(pl,5,"high");
                ft_check(pl.hp<hpz,"a slide no longer slips under a 'high' attack");
                hpz=pl.hp;pl.slide_iframe_time=movement_config().slide_iframes;player_receive_damage(pl,5,"all");
                ft_check(pl.hp==hpz,"the start of a slide is invulnerable");
                pl.slide_iframe_time=0;pl.motion_state=player_motion_state.grounded;pl.dodge_timer=.1;player_receive_damage(pl,5,"all");
                ft_check(pl.hp==hpz,"the dodge roll is invulnerable");pl.dodge_timer=0;
                // the real movement sets the slide frames: jump, second press at the apex, dive, slide
                pl.hp=pl.max_hp;pl.mobility_cooldown=0;pl.dodge_cooldown=0;pl.jump_time=0;var mc2=movement_config(),sl_start=-1,sl_frames=0;
                movement_step(pl,1/60,true,0,pl.moveSpeed,true,false);
                for(var f2=0;f2<90;f2++){var press=abs(pl.jump_time-mc2.jump_duration*.5)<=1/120 && pl.motion_state!=player_motion_state.diving && pl.motion_state!=player_motion_state.sliding;movement_step(pl,1/60,true,0,pl.moveSpeed,press,false);
                    if((pl.motion_state==player_motion_state.sliding || pl.slide_iframe_time>0) && sl_start<0)sl_start=f2;if(pl.slide_iframe_time>0)sl_frames++;if(sl_start>=0 && pl.motion_state==player_motion_state.grounded && pl.slide_iframe_time<=0)break;} // a slide cut short in its first step still counts its frames (flaky 11.12.)
                ft_check(sl_start>=0 && sl_frames>=8 && sl_frames<=11,"a real slide gives about "+string(round(mc2.slide_iframes*60))+" invulnerable frames (counted "+string(sl_frames)+")");
                pl.motion_state=player_motion_state.grounded;pl.jump_height=0;pl.jump_time=0;pl.slide_iframe_time=0;pl.mobility_cooldown=0;pl.hp=pl.max_hp;
            }
            // pictures for the visual check: all seven particles (small and large) on the ground and the orbs in the HUD
            for(var ei=0;ei<ELEMENT_COUNT;ei++){element_drop(pl.x-150+ei*50,pl.y+150,ei);element_drop(pl.x-150+ei*50,pl.y+190,ei,true,6,0);}
            es.drain[0]=ELEMENT_DRAIN_S*.5;es.orb_n[2]=2;es.orb_full[2]=true;es.pulse[2]=1;element_orb_drop(pl.x+60,pl.y+240,3); // K71: a draining container, one with two charges, an orb on the ground
            global.ft_world_shot="world-elements-"+cls;
            global.ft_stage=10;global.ft_frame=0;break;
        }
        case 10: { // abilities since 28.11.: six + six pool, three + three slots, casting by key, new passives, level-up curve
            ft_clear();global.hostile_bullets=[];global.class_effects=[];
            with(ObjectFireball)instance_destroy();with(ObjectLightningball)instance_destroy();
            global.active_spells=[];global.passive_spells=[];global.spell_fields=[];
            global.talent_ranks={};talent_rebuild_cache();pl.hp=pl.max_hp;
            {var es=equipment_slots();for(var i=0;i<array_length(es);i++)global.equipment[$ es[i]]=undefined;equipment_rebuild_cache();} // the gear of the equipment tests (heal, area, element: K71) must not change the abilities measured here
            // --- pool and slots
            ft_check(!variable_global_exists("spell_legacy_mode") && spell_slot_limit(true)==3 && spell_slot_limit(false)==3,"three active and three passive slots (04.12.2026, four since 02.12.)");
            var pool_a=0,pool_p=0,own_n=0,cat=spell_catalog();for(var i=0;i<array_length(cat);i++){if(fm_own(cat[i].id))own_n++;if(spell_in_pool(cat[i])){if(cat[i].type==1)pool_a++;else pool_p++;}}
            ft_check(pool_a==10 && pool_p==5 && array_length(cat)==35+own_n && own_n>=12,"the pool offers the ten active and five passive forms (K54, 10.12.2026); 21 abilities of before stay as their Fassungen, the rest are abilities of their own (K62, "+string(own_n)+")");
            global.choice_rng=4711;var outside=0,seen_ids=[];
            repeat(60){spell_choices_v2("chest");for(var i=0;i<array_length(global.spell_options);i++){var oid=global.spell_options[i].id;if(oid>0){if(!spell_in_pool(GetSpellData(oid)))outside++;if(!array_contains(seen_ids,oid))array_push(seen_ids,oid);}}}
            global.game_paused=false;global.chest_collected=false;global.levelup_active=false;global.spell_options=[];
            ft_check(outside==0 && array_length(seen_ids)==15,"60 offers contain only forms, all 15 appear ("+string(array_length(seen_ids))+")");
            ft_check(learn_spell(101) && learn_spell(103) && learn_spell(104) && !learn_spell(113) && array_length(global.active_spells)==3,"a fourth active ability is refused (three places since 04.12.2026)");
            ft_check(spell_title(101)=="Feuerball" && spell_title(118)=="Sonnenurteil" && GetSpellData(305).name=="Hirschgeist","German display names; ids 301-306 resolve");
            global.choice_rng=99;var fresh_active=0;repeat(30){spell_choices_v2("chest");for(var i=0;i<array_length(global.spell_options);i++){var o=global.spell_options[i];if(o.type=="active" && o.level==0)fresh_active++;}}
            global.game_paused=false;global.chest_collected=false;global.spell_options=[];
            ft_check(fresh_active==0,"with three active abilities no further active one is offered");
            // --- automatic casting (user decision 28.11. after the first play test: no key press, replaces casting by key)
            for(var i=0;i<3;i++){global.active_spells[i].cooldown_timer=0;}
            var balls0=instance_number(ObjectFireball);
            auto_spells_step();
            ft_check(instance_number(ObjectFireball)==balls0 && global.active_spells[0].cooldown_timer==0 && global.active_spells[1].cooldown_timer==0 && global.active_spells[2].cooldown_timer==0,"no enemy in range: nothing is cast and no cooldown is spent");
            var da=ft_spawn_dummy(pl.x+200,pl.y+10),db=ft_spawn_dummy(pl.x-60,pl.y),hp_b=db.hp;
            global.ft_hold_key=-1;auto_spells_step();
            ft_check(instance_number(ObjectFireball)==balls0+1 && global.active_spells[0].cooldown_timer>0,"slot 1 casts on its own, no key held (Feuerball)");
            ft_check(global.active_spells[1].cooldown_timer>0 && db.hp<hp_b,"slot 2 casts on its own at the nearest enemy (Kettenblitz)");
            ft_check(global.active_spells[2].cooldown_timer>0,"slot 3 casts on its own (Frostnova, enemy inside its radius)");
            with(da)instance_destroy();with(db)instance_destroy();
            var dn=ft_spawn_dummy(pl.x+70,pl.y),bn=boss_spawn("mini_sentinel");
            if(instance_exists(bn)){bn.x=pl.x-90;bn.y=pl.y+20;}
            global.active_spells[2].cooldown_timer=0;dn.hit_stun=0;var bn_stun=instance_exists(bn) && variable_instance_exists(bn,"hit_stun") ? bn.hit_stun : 0;auto_spells_step();
            ft_check(global.active_spells[2].cooldown_timer>0 && dn.hit_stun>=GetSpellData(104).freeze_time-.01 && dn.slow_time>0,"Frostnova freezes and slows ordinary enemies");
            ft_check(!instance_exists(bn) || !variable_instance_exists(bn,"hit_stun") || bn.hit_stun<=bn_stun,"Frostnova never freezes a boss");
            if(instance_exists(bn)){with(bn)instance_destroy();boss_cleanup(bn);}
            with(dn)instance_destroy();with(ObjectFireball)instance_destroy();
            // --- big step at rank 6 (user order 01.12.2026, before ranks 7-9): long chains with splash, piercing fireball,
            // half the screen, stars all over the screen, bosses spared
            {
                var v6=spell_values(103,5),v9=spell_values(103,6),n6=spell_values(104,5),n9=spell_values(104,6),fb6=spell_values(101,5),fb7=spell_values(101,6),fb9=spell_values(101,9);
                ft_check(v9.chain_targets>=v6.chain_targets+20 && v9.chain_range>=v6.chain_range*1.8 && v9.splash>0 && v6.splash==0,"Kettenblitz rank 6 jumps much further and more often and strikes the area at every target ("+string(v6.chain_targets)+" -> "+string(v9.chain_targets)+" targets, "+string(round(v6.chain_range))+" -> "+string(round(v9.chain_range))+" px, splash "+string(v9.splash)+")");
                ft_check(spell_values(101,1).pierce && fb6.pierce && fb7.pierce && fb9.pierce && fb7.radius>fb6.radius*2,"Feuerball pierces from rank 1 and bursts much wider at rank 6 ("+string(round(fb6.radius))+" -> "+string(round(fb7.radius))+" px)");
                var half=pi*n9.radius*n9.radius/(960*540);
                ft_check(half>=.45 && half<=.7,"Frostnova rank 6 covers about half the screen ("+string(round(n6.radius))+" -> "+string(round(n9.radius))+" px, "+string(round(half*100))+" % of 960x540)");
                ft_check(spell_values(113,6).stages>=spell_values(113,5).stages+10 && spell_values(113,6).spread && !spell_values(113,5).spread && spell_values(118,6).radius>spell_values(118,5).radius*1.6 && spell_values(114,6).radius>spell_values(114,5).radius*1.8,"Sternenfall (whole screen), Sonnenurteil and Gravitationsbrunnen take their big step at rank 6");
                // late dense group: 50 skeletons of minute 25 with the real spawn values, hero level of the minute-25 preset
                var keep_t=global.round_seconds,keep_hp=global.monster_hp_multiplier,keep_lv=global.current_level,keep_crit=pl.crit_chance;
                global.round_seconds=1500;global.monster_hp_multiplier=global.base_monster_hp_multiplier*(1+25*.07);global.current_level=boss_test_preset(25).level;apply_passives(pl);pl.crit_chance=0;
                var grp=[],roles={warrior:0,scout:0,guard:0};
                for(var gi=0;gi<50;gi++){var ga=gi*137.5,gr=18*sqrt(gi),ge=noone;
                    repeat(30){ge=population_spawn_enemy_base(pl.x+230+lengthdir_x(gr,ga),pl.y+lengthdir_y(gr*.8,ga));if(!forest_enemy_is(ge))break;with(ge)instance_destroy();} // a group of skeletons: fairy, snake and wisp are drawn again
                    ge.base_move_speed=0;array_push(grp,ge);roles[$ ge.skeleton_role]++;}
                var kills=[0,0],ranks=[5,9];
                for(var rk=0;rk<2;rk++) {
                    global.active_spells[1].level=ranks[rk];var cv=spell_values(103,ranks[rk]);
                    cast_chain_lightning(grp[0],cv.damage,cv.chain_targets,cv.chain_range,pl,cv.splash);
                    for(var gi=0;gi<50;gi++){if(grp[gi].hp<=0)kills[rk]++;grp[gi].hp=grp[gi].max_hp;}
                }
                var share=kills[1]/50,dmg9=spell_values(103,9).damage;
                ft_check(share>=.5 && kills[1]>kills[0],"one Kettenblitz of rank 9 takes out at least half of a late dense group ("+string(kills[1])+" of 50; rank 5: "+string(kills[0])+"; damage "+string(dmg9)+" against "+string(round(78*global.monster_hp_multiplier))+" hp of a warrior; "+string(roles.warrior)+" warriors, "+string(roles.scout)+" scouts, "+string(roles.guard)+" guards)");
                global.ft_metrics[$ cls+"_chain"]={kills6:kills[0],kills9:kills[1],damage9:dmg9,level:global.current_level,power:pl.player_power};
                for(var gi=0;gi<50;gi++)with(grp[gi])instance_destroy();
                // bosses: a cast of rank 9 harms a boss as much as without the final-rank growth
                var bb=boss_spawn("mini_sentinel");
                if(instance_exists(bb)) {
                    bb.x=pl.x+200;bb.y=pl.y;var bh=bb.hp,cv9=spell_values(103,9);
                    cast_chain_lightning(bb,cv9.damage,cv9.chain_targets,cv9.chain_range,pl);
                    var bk=GetSpellData(103).boss,took=bh-bb.hp,hk=spell_hi_k(GetSpellData(103),9),plain=cv9.damage*bk/(GetSpellData(103).final.damage*hk); // no Haki factor since 05.12.2026; boss: balancing of 15.12.2026 (damage per second of before); hi_k: bot bench of 16.12.2026, not for bosses
                    ft_check(bk<1 && abs(spell_boss_factor(103)-bk/(GetSpellData(103).final.damage*hk))<.001 && took>0 && took<=plain*1.05+1,"a boss takes the Kettenblitz without the big step of rank 6 ("+string(round(took))+" of "+string(cv9.damage)+", expected "+string(round(plain))+")");
                    with(bb)instance_destroy();boss_cleanup(bb);
                }
                // Test automatic aim at the first enemy as well as manual aim at the last one.
                for(var test_rank=1;test_rank<=9;test_rank+=8){
                    global.active_spells[0].level=test_rank;global.active_spells[0].cooldown_timer=0;
                    var row=[];for(var ri=0;ri<5;ri++)array_push(row,ft_spawn_dummy(pl.x+80+ri*60,pl.y));
                    cast_spell(global.active_spells[0],row[test_rank==1 ? 0 : 4]);
                    var ball=instance_exists(ObjectFireball) ? instance_find(ObjectFireball,instance_number(ObjectFireball)-1) : noone,flew=0;
                    repeat(90){if(!instance_exists(ball))break;with(ball)spell_projectile_step();flew++;}
                    var burnt=0;for(var ri=0;ri<5;ri++)if(row[ri].hp<row[ri].max_hp)burnt++;
                    ft_check(burnt==5 && !instance_exists(ball) && flew>18,"Feuerball rank "+string(test_rank)+" crosses the row ("+string(burnt)+" of 5 hit, "+string(flew)+" steps)");
                    for(var ri=0;ri<5;ri++)with(row[ri])instance_destroy();with(ObjectFireball)instance_destroy();
                }
                global.active_spells[0].level=1;global.active_spells[1].level=1;global.active_spells[0].cooldown_timer=0;
                global.round_seconds=keep_t;global.monster_hp_multiplier=keep_hp;global.current_level=keep_lv;pl.crit_chance=keep_crit;apply_passives(pl);
            }
            // --- new passives
            global.passive_spells=[];
            ft_check(learn_spell(301) && learn_spell(302) && learn_spell(303) && !learn_spell(304) && array_length(global.passive_spells)==3,"a fourth passive ability is refused (three places since 04.12.2026)");
            apply_passives(pl);pl.armor_flat=0;pl.damage_reduction=0;
            var st=pv3_state(pl),v2=pv3_values(302,1),v3=pv3_values(303,1);
            ft_check(st.burst.max==v2.capacity && st.burst.cur==v2.capacity && st.life.cur==v3.capacity,"shields start full ("+string(st.burst.cur)+" + "+string(st.life.cur)+")");
            var near=ft_spawn_dummy(pl.x+50,pl.y),hp0=pl.hp;
            player_receive_damage(pl,v2.capacity-4,"all");
            ft_check(pl.hp==hp0 && st.burst.cur==4 && near.hp==near.max_hp,"Splitterschild absorbs the hit completely");
            pl.hp=pl.max_hp-30;hp0=pl.hp;player_receive_damage(pl,4+v3.capacity+5,"all");
            ft_check(st.burst.cur==0 && near.hp<near.max_hp,"a broken Splitterschild explodes against enemies nearby");
            ft_check(st.life.cur==0 && abs(pl.hp-(hp0-5+v3.heal))<.01,"Lebensschild takes the rest, breaks and heals ("+string(pl.hp-hp0)+")");
            repeat(round(v2.recharge*60)-30)pv3_step(1/60);
            ft_check(st.burst.cur==0,"no refill before the pause without hits is over");
            repeat(60)pv3_step(1/60);
            ft_check(st.burst.cur==st.burst.max && st.life.cur==0,"Splitterschild refills after "+string(v2.recharge)+" s without a hit, Lebensschild needs longer");
            pl.hp=pl.max_hp-40;st.calm=0;st.regen_acc=0;hp0=pl.hp;repeat(180)pv3_step(1/60);var slow_gain=pl.hp-hp0;
            st.calm=99;st.regen_acc=0;hp0=pl.hp;repeat(180)pv3_step(1/60);var calm_gain=pl.hp-hp0;
            ft_check(slow_gain>=1 && calm_gain>=slow_gain*2,"Erneuerung heals every second and clearly faster without recent damage ("+string(slow_gain)+" vs "+string(calm_gain)+" in 3 s)");
            with(near)instance_destroy();
            global.passive_spells=[];learn_spell(304);learn_spell(305);learn_spell(306);apply_passives(pl);st=pv3_state(pl);
            var v4=pv3_values(304,1),v5=pv3_values(305,1),v6=pv3_values(306,1);
            var c1=ft_spawn_dummy(pl.x+50,pl.y),c2=ft_spawn_dummy(pl.x+420,pl.y);c1.slow_time=0;c1.slow_factor=1;c2.slow_time=0;c2.slow_factor=1;
            st.stag.t=99;st.fairy.t=99;st.aura_tick=0;st.pulse_t=0;pv3_step(1/60);
            ft_check(c1.slow_time>0 && c1.slow_factor<=v4.slow+.001 && c2.slow_time==0,"Frosthauch slows enemies inside its radius only");
            c1.knock_vx=0;st.aura_tick=0;st.pulse_t=99;pv3_step(1/60);
            ft_check(c1.knock_vx>0 && st.pulse_t<1,"the frost pulse pushes ordinary enemies away from the hero");
            var fb2=boss_spawn("mini_sentinel");
            if(instance_exists(fb2)){fb2.x=pl.x-60;fb2.y=pl.y;fb2.slow_time=0;fb2.slow_factor=1;st.aura_tick=0;pv3_step(1/60);ft_check(fb2.slow_time>0 && fb2.slow_factor>=v4.boss_slow-.001,"a boss is only slowed slightly by Frosthauch");with(fb2)instance_destroy();boss_cleanup(fb2);}
            c1.hp=c1.max_hp;c1.slow_time=0;st.stag.t=0;st.fairy.t=99;st.aura_tick=99;pv3_step(1/60);
            ft_check(st.stag.active && st.stag.state==1,"Hirschgeist starts a charge at an enemy in range");
            repeat(40)pv3_step(1/60);
            ft_check(c1.hp<c1.max_hp && c1.slow_time>0 && st.stag.state==0,"the charge hurts and slows what it runs through, then the stag returns");
            pl.hp=pl.max_hp-30;hp0=pl.hp;st.fairy.t=0;st.stag.t=99;st.calm=0;pv3_step(1/60);
            ft_check(abs(pl.hp-(hp0+v6.heal))<.01,"Lichtfee heals the hurt hero ("+string(pl.hp-hp0)+")");
            pl.hp=pl.max_hp;c1.hp=c1.max_hp;st.fairy.t=0;pv3_step(1/60);
            ft_check(c1.hp<c1.max_hp,"at full life the fairy shoots at an enemy instead");
            ft_check(string_length(pv3_values_text(302,3))>20 && string_pos("Leben",spell_values_text(301,1))>0,"cards and tooltips show the values of the new passives");
            with(c1)instance_destroy();with(c2)instance_destroy();
            // --- fewer, bigger level-ups
            var sum_new=0,sum_old=0;for(var i=1;i<=59;i++)sum_new+=progression_cost_normal(i);for(var i=1;i<=113;i++)sum_old+=progression_cost_base(i);
            ft_check(progression_cost(1)==progression_cost_base(1) && abs(sum_new-sum_old*progression_config().scale)<=30,"59 level-ups cost what 113 cost before, times the scale of the curve (first one unchanged): "+string(sum_new));
            // quick first levels: since 03.12.2026 only the first minute (user playtest), three cheap levels and a bridge of three
            var first3=0,same_late=true;for(var i=1;i<=3;i++)first3+=progression_cost(i);
            for(var i=7;i<=59;i++)if(progression_cost(i)!=progression_cost_normal(i))same_late=false;
            var ease=progression_cost(6)==progression_cost_normal(6);for(var i=1;i<=6;i++)if(progression_cost(i)>progression_cost_normal(i) || (i>1 && progression_cost(i)<progression_cost(i-1)))ease=false;
            ft_check(first3<=40 && same_late && ease,"only the first minute is quick: the first three level-ups cost "+string(first3)+" particles, levels 4-6 ease into the usual curve, from 7 on it is unchanged");
            var keep_as=global.active_spells,keep_ps=global.passive_spells,keep_lv=global.current_level;
            global.active_spells=[];global.passive_spells=[];global.current_level=2;var fresh2=0;
            repeat(20){spell_choices_v2("levelup");for(var oi=0;oi<array_length(global.spell_options);oi++)if(global.spell_options[oi].level==0)fresh2++;global.game_paused=false;global.levelup_active=false;}
            global.active_spells=[{id:101,level:1,cooldown_timer:0,cooldown:60}];global.current_level=2;var mix_ok=true;
            repeat(20){spell_choices_v2("levelup");var nf=0,nu=0;for(var oi=0;oi<array_length(global.spell_options);oi++){if(global.spell_options[oi].level==0)nf++;else nu++;}if(nf<2 || nu<1)mix_ok=false;global.game_paused=false;global.levelup_active=false;}
            global.active_spells=keep_as;global.passive_spells=keep_ps;global.current_level=keep_lv;global.spell_options=[];
            ft_check(fresh2==60 && mix_ok,"in the first six level-ups two of three cards are new abilities, the third an upgrade when one exists ("+string(fresh2)+"/60)");
            // horde of the open phase and pickups of the run (user order 01.12.2026)
            var keep_rs=global.round_seconds,keep_ec=variable_global_exists("elite_counter") ? global.elite_counter : 0;
            var keep_en=variable_global_exists("elite_next") ? global.elite_next : 0;global.elite_run=global.run_token;global.elite_next=1000000000; // no elite in between
            global.elite_counter=1;global.round_seconds=0;var hz0=population_spawn_enemy(pl.x+900,pl.y,"scout");
            global.elite_counter=1;global.round_seconds=400;var hz1=population_spawn_enemy(pl.x+900,pl.y,"scout");
            ft_check(hz0.skeleton_role=="scout" && hz0.max_hp==hz1.max_hp && global.horde_speed_k==horde_config().speed && horde_config().speed>1,"skeletons have their full life from the start and every enemy is faster (user 03.12.2026: "+string(round(hz0.max_hp))+" / "+string(round(hz1.max_hp))+")");
            with(hz0)instance_destroy();with(hz1)instance_destroy();
            with(ObjectMonster)ft_old=true;
            var hz_made=horde_event_spawn("ring",16),hz_vr=combat_view_rect(),hz_in=0,hz_a=[];
            with(ObjectMonster)if(!variable_instance_exists(id,"ft_old")){if(point_in_rectangle(x,y,hz_vr.left,hz_vr.top,hz_vr.right,hz_vr.bottom))hz_in++;array_push(hz_a,point_direction(pl.x,pl.y,x,y));}
            array_sort(hz_a,true);var hz_gap=0;for(var i=0;i<array_length(hz_a);i++)hz_gap=max(hz_gap,(i+1<array_length(hz_a) ? hz_a[i+1] : hz_a[0]+360)-hz_a[i]);
            ft_check(hz_made>=4 && hz_made==array_length(hz_a) && hz_in==0 && hz_gap>=horde_config().ring_gap-1,"a ring of the horde comes from outside the view and keeps its gap ("+string(hz_made)+" enemies, gap "+string(round(hz_gap))+" degrees)");
            with(ObjectMonster)if(!variable_instance_exists(id,"ft_old"))instance_destroy();
            // more enemies (user order 02.12.2026): denser stock, swarm waves as a double ring
            var sw_made=horde_event_spawn("swarm",20),sw_r=[];
            with(ObjectMonster)if(!variable_instance_exists(id,"ft_old"))array_push(sw_r,point_distance(pl.x,pl.y,x,y));
            array_sort(sw_r,true);
            ft_check(sw_made>=8 && array_length(sw_r)==sw_made && sw_r[sw_made-1]-sw_r[0]>=horde_config().swarm_depth*.8,"a swarm wave comes as a double ring outside the view ("+string(sw_made)+" enemies)");
            with(ObjectMonster)if(!variable_instance_exists(id,"ft_old"))instance_destroy();
            ft_check(population_profile(0).minimum==72 && population_profile(60).minimum==108 && population_profile(300).minimum==200 && population_profile(1800).minimum==260 && population_profile_tuned(1800).minimum==150,"the open forest holds many early (72 at the start since 09.12.2026, 108 at minute 1, 200 at minute 5) and 260 at minute 30, the temple waves keep 150");
            var hz_sp=instance_find(ObjectSpawner,0),hz_flow=-1;
            if(instance_exists(hz_sp)){hz_flow=0;repeat(25)hz_flow+=horde_inflow(hz_sp,{minimum:60},{alive:0},0);}
            ft_check(hz_flow>=0 && (instance_exists(ObjectBossMonster) ? hz_flow==0 : abs(hz_flow-25)<=1),"new enemies keep coming: 5 s at a stock of 60 bring "+string(hz_flow)+" (a boss fight keeps the refill only)");
            var hz_kb=-1;if(instance_exists(hz_sp)){horde_reset(hz_sp);hz_sp.kill_seen=global.run_kills-20;hz_kb=horde_kill_bonus(hz_sp,{minimum:100});var hz_kb2=horde_kill_bonus(hz_sp,{minimum:200});horde_reset(hz_sp);}
            ft_check(instance_exists(ObjectBossMonster) ? hz_kb==0 : (hz_kb==50 && hz_kb2==54),"fast killing raises the stock (20 kills in a tick: +"+string(hz_kb)+" on 100, capped at half; a tick later without kills +"+string(hz_kb2)+" on 200 instead of 60)");
            run_pickup_reset();pl.hp=pl.max_hp*.5;var hz_hp=pl.hp;run_pickup_take("heal",pl);
            ft_check(abs(pl.hp-hz_hp-pl.max_hp*run_pickup_config().heal_share)<.01,"the potion heals a quarter of the life");
            pl.hp=pl.max_hp;
            var hz_en=population_spawn_enemy(pl.x+60,pl.y,"scout"),hz_el=population_spawn_enemy_base(pl.x-60,pl.y);elite_force(hz_el,[]);var hz_elhp=hz_el.hp;
            run_pickup_take("bomb",pl);
            ft_check(hz_en.hp<=0 && hz_el.hp>0 && hz_el.hp<hz_elhp,"the bomb fells ordinary enemies in view and wounds elites");
            with(hz_en)instance_destroy();with(ObjectChest)ft_old=true;with(ObjectMagnetOrb)ft_old=true;
            var hz_c0=instance_number(ObjectChest),hz_p0=instance_number(ObjectRunPickup)+instance_number(ObjectMagnetOrb);
            run_pickup_drop(hz_el);var hz_c1=instance_number(ObjectChest);run_pickup_drop(hz_el);
            ft_check(hz_c1==hz_c0+1 && instance_number(ObjectChest)==hz_c1 && instance_number(ObjectRunPickup)+instance_number(ObjectMagnetOrb)==hz_p0+1,"an elite leaves a chest, at most one a minute, otherwise a potion, bomb or magnet");
            with(hz_el)instance_destroy();with(ObjectChest)if(!variable_instance_exists(id,"ft_old"))instance_destroy();with(ObjectMagnetOrb)if(!variable_instance_exists(id,"ft_old"))instance_destroy();
            with(ObjectRunPickup)instance_destroy();with(ObjectMonster)if(hp<=0)instance_destroy();
            // elites in a rhythm with traits (user order 02.12.2026)
            var ec=elite_config();
            ft_check(abs(elite_gap(0)-ec.gap_start)<.01 && abs(elite_gap(1800)-ec.gap_end)<.01,"an elite comes every 55 s at the start of the run and every 40 s at minute 30");
            global.round_seconds=130;global.elite_next=125;
            var el_a=population_spawn_enemy(pl.x+700,pl.y,"scout"),el_b=population_spawn_enemy(pl.x+720,pl.y,"scout");
            ft_check(elite_is(el_a) && !elite_is(el_b) && array_length(el_a.elite_traits)==1 && global.elite_next>170,"the clock makes the next enemy an elite with one trait, the one after it stays normal");
            with(el_a)instance_destroy();with(el_b)instance_destroy();
            global.round_seconds=1000;global.elite_next=900;var el_c=population_spawn_enemy(pl.x+700,pl.y,"scout");
            ft_check(elite_is(el_c) && array_length(el_c.elite_traits)==2 && el_c.elite_traits[0]!=el_c.elite_traits[1],"from minute 15 an elite carries two different traits ("+string(el_c.elite_traits)+")");
            with(el_c)instance_destroy();global.elite_next=1000000000;
            var el_s=population_spawn_enemy_base(pl.x+700,pl.y);elite_force(el_s,["shield"]);var s_hp=el_s.hp,s_sh=el_s.elite_shield;
            apply_attack_damage(el_s,s_sh*.2,pl,0);var s_ok1=el_s.hp==s_hp && el_s.elite_shield<s_sh;
            apply_attack_damage(el_s,s_sh*1.2,pl,0);
            ft_check(s_sh>0 && s_ok1 && el_s.elite_shield<=0 && el_s.hp<s_hp,"the shield trait takes the first third of the life, then the life suffers");
            var el_g=population_spawn_enemy_base(pl.x+700,pl.y+300);elite_force(el_g,["guard"]);
            var g_n=population_spawn_enemy_base(pl.x+760,pl.y+300),g_far=population_spawn_enemy_base(pl.x+700,pl.y+700);elite_guards_refresh();
            ft_check(elite_guard_factor(g_n)==ec.guard_factor && elite_guard_factor(g_far)==1 && elite_guard_factor(el_g)==1,"a guarding elite halves the damage of its neighbours, not of far enemies or itself");
            var el_f=population_spawn_enemy_base(pl.x+700,pl.y-300),f_base=el_f.base_move_speed;elite_force(el_f,["fast"]);
            ft_check(abs(el_f.base_move_speed/f_base-ec.fast_mult)<.01,"the fast trait runs 60 % faster");
            var el_k=population_spawn_enemy_base(pl.x+220,pl.y+120);elite_force(el_k,["caller","frost"]);el_k.elite_call_t=0;el_k.elite_frost_t=0;
            var k_n0=instance_number(ObjectMonster),k_fr=0;elite_traits_step(el_k,.016,elite_owner());
            for(var i=0;i<array_length(global.bv2_hazards);i++)if(global.bv2_hazards[i].kind=="elite_frost")k_fr++;
            ft_check(instance_exists(elite_owner()) && instance_number(ObjectMonster)>k_n0 && k_fr>=1,"the caller calls skeletons and the frost trail leaves an announced ice patch ("+string(instance_number(ObjectMonster)-k_n0)+" called)");
            // user 08.12.2026: the leap winds up where the elite stands (glint, a lane to the landing place, no damage of its
            // own), the landing place carries the full warning for wind-up and flight together
            var el_l=population_spawn_enemy_base(pl.x+200,pl.y);elite_force(el_l,[]);el_l.elite_ability="leap";el_l.elite_timer=0;
            var lx=el_l.x,ly=el_l.y,l_go=elite_step(el_l,.016),l_zone=undefined,l_lane=false;
            for(var i=0;i<array_length(global.bv2_hazards);i++){var h=global.bv2_hazards[i];if(h.kind=="elite_slam")l_zone=h;if(h.kind=="elite_slam_path" && h.damage==0 && h.active==0)l_lane=true;}
            elite_step(el_l,.3);var l_stood=el_l.x==lx && el_l.y==ly;
            ft_check(l_go && is_struct(l_zone) && abs(l_zone.warning-(ec.leap_windup+ec.leap_warning))<.001 && l_lane && l_stood,"an elite winds up before its leap: a lane to the landing place, the full warning for wind-up and flight, it stands meanwhile (user 08.12.2026)");
            // user 08.12.2026: the horde blocks the way. Walking into an enemy stops at its body, sideways the hero slides
            // along, a roll passes through; an enemy stops at his body. Only heavy hits stagger, elites never.
            var fs=ft_free_spot(160);pl.x=fs[0];pl.y=fs[1]; // open ground of the 3D level: walls and pillars must not stop the walk
            var hx0=pl.x,hy0=pl.y,eb=population_spawn_enemy_base(pl.x+30,pl.y);eb.damage=0;eb.max_hp=50000;eb.hp=50000;
            var hR=horde_block_r(pl,eb);pl.dodge_timer=0;pl.mobility_cooldown=0;
            repeat(20)movement_step(pl,1/60,true,0,pl.moveSpeed,false,false);
            var h_stop=pl.x<=eb.x-hR+.5 && pl.x>hx0;
            var hy1=pl.y;repeat(10)movement_step(pl,1/60,true,90,pl.moveSpeed,false,false);var h_slide=pl.y<hy1-5;
            pl.x=eb.x-hR-1;pl.y=eb.y;pl.dodge_cooldown=0;pl.mobility_cooldown=0;movement_step(pl,1/60,true,0,pl.moveSpeed,false,true);
            repeat(12)movement_step(pl,1/60,true,0,pl.moveSpeed,false,false);var h_roll=pl.x>eb.x+hR;
            ft_check(h_stop && h_slide && h_roll,"the horde blocks the way: walking into an enemy stops at its body, sideways the hero slides along, a roll passes through (user 08.12.2026)");
            pl.x=hx0;pl.y=hy0;pl.dodge_timer=0;pl.mobility_cooldown=0;pl.dodge_cooldown=0;
            var ew=population_spawn_enemy_base(pl.x-hR-40,pl.y+120);ew.damage=0;ew.max_hp=50000;ew.hp=50000;ew.x=pl.x-hR-40;ew.y=pl.y;
            var ewR=horde_block_r(pl,ew),ew0=point_distance(ew.x,ew.y,pl.x,pl.y);with(ew)repeat(120)enemy_pursue();
            var ew1=point_distance(ew.x,ew.y,pl.x,pl.y),ew_touch=point_distance(pl.x,pl.y-10,ew.x,ew.y-10)<=pl.contact_radius+ew.contact_radius;
            ft_check(ew0-ew1>30 && ew1>=ewR-1 && ew_touch,"an enemy walks up and stops at the hero's body: it still touches him but does not walk into him ("+string(ew0)+" -> "+string(ew1)+", stop "+string(ewR)+")");
            // far walkers (perf 15.12.2026): outside the drawing area a plain walker steps every second frame twice as far
            var fcr=global.enemy_cull,fsd=pl.x>room_width/2 ? -1 : 1,fx0=fsd>0 ? fcr.right+300 : fcr.left-300,fgoal=global.ab3_goal_on;global.ab3_goal_on=false;
            // one walker, the same start and state for both runs (the spawn picks a role and speed; scenery and the way
            // field depend on the place); an odd separation_phase is the case a doubled step once kept from the way field
            var fa=population_spawn_enemy_base(fx0,pl.y),fk0=-1,fk1=-1,fk_el=-1,fxa=0,fya=0;
            with(fa){damage=0;forest_role="";foe_heavy_on=false;fk0=enemy_step_k();fk1=enemy_step_k();self.elite=true;fk_el=enemy_step_k();self.elite=false;
                x=fx0;y=pl.y;chase_vx=0;chase_vy=0;sep_x=0;sep_y=0;separation_phase=1;nav_t=0;nav_dir=-1;repeat(60)enemy_pursue(1);fxa=x;fya=y;
                x=fx0;y=pl.y;chase_vx=0;chase_vy=0;sep_x=0;sep_y=0;separation_phase=1;nav_t=0;nav_dir=-1;repeat(30)enemy_pursue(2);}
            var fda=point_distance(fx0,pl.y,fxa,fya),fdb=point_distance(fx0,pl.y,fa.x,fa.y),fgap=point_distance(fxa,fya,fa.x,fa.y);with(fa)instance_destroy();global.ab3_goal_on=fgoal;
            ft_check(fk0+fk1==2 && fk0*fk1==0 && fk_el==1 && fda>20 && fgap<fda*.1,"far walkers: outside the drawing area a plain walker rests one frame and moves two the next, an elite every frame; 60 frames end at the same place ("+string(fda)+" / "+string(fdb)+", apart "+string(fgap)+")");
            var es=population_spawn_enemy_base(pl.x-220,pl.y);es.damage=0;es.max_hp=50000;es.hp=50000;
            var kseq=pl.weapon_seq,kwe=pl.weapon_element,sam=global.selected_character=="Samurai";global.rx_hit=undefined;pl.weapon_element=-1;
            pl.weapon_seq=1;es.stun_lockout=0;es.hit_stun=0;apply_attack_damage(es,1,pl,0);var st_plain=es.hit_stun;
            es.stun_lockout=0;es.hit_stun=0;apply_attack_damage(es,1,pl,101);var st_spell=es.hit_stun;
            pl.weapon_seq=3;es.stun_lockout=0;es.hit_stun=0;apply_attack_damage(es,1,pl,0);var st_fin=es.hit_stun;
            var ee=population_spawn_enemy_base(pl.x-220,pl.y+90);elite_force(ee,[]);ee.damage=0;ee.max_hp=50000;ee.hp=50000;ee.stun_lockout=0;ee.hit_stun=0;apply_attack_damage(ee,1,pl,0);var st_el=ee.hit_stun;
            pl.weapon_seq=kseq;pl.weapon_element=kwe;
            ft_check((st_plain==0 || sam) && st_spell==0 && st_fin>0 && st_el==0,"only heavy hits stagger: a plain hit and a spell do not hold an enemy, a finisher does, an elite never staggers (user 08.12.2026)");
            with(ObjectMonster)if(!variable_instance_exists(id,"ft_old"))instance_destroy();elite_guards_refresh();
            for(var i=array_length(global.bv2_hazards)-1;i>=0;i--)if(string_pos("elite_",global.bv2_hazards[i].kind)==1)array_delete(global.bv2_hazards,i,1);
            global.elite_next=keep_en;
            global.round_seconds=keep_rs;global.elite_counter=keep_ec;
            // three lives (user order 01.12.2026): a lethal hit with a life left pauses on the talent tab, the figure
            // stands up again on the spot with full life, close enemies are gone; with one life left a death ends the run
            var lv_ls=variable_instance_exists(pl,"last_stand_used") ? pl.last_stand_used : false;pl.last_stand_used=true;pl.guard_time=0;
            run_lives_reset();var lv_en=population_spawn_enemy(pl.x+80,pl.y,"scout");pl.hp=5;global.hurt_log=[];global.hurt_lethal=undefined;player_receive_damage(pl,pl.max_hp*3,"ground",0,"Testhieb");
            var lv_cause=hurt_lethal_text(); // death recap (playtest 09.12.2026)
            var lv_paused=global.game_paused && !global.game_over && run_lives_left()==2 && run_life_pending() && pause_tab_get()==PAUSE_TAB_TALENTS;
            global.game_paused=false;global.normal_pause_active=false;run_life_resume_step();
            ft_check(lv_paused && pl.hp==pl.max_hp && pl.guard_time>0 && !instance_exists(lv_en) && !run_life_pending(),"a death with a life left pauses on the talent tab, then the figure stands up on the spot with full life and close enemies are gone");
            global.run_lives=1;ft_check(!run_life_lost(pl) && run_lives_left()==1,"with the last life a death ends the run");
            ft_check(string_pos("Testhieb (",lv_cause)==1 && string_pos(" % der Lebenspunkte)",lv_cause)>0,"the death recap names the lethal attack and its share of the life: "+lv_cause);
            run_lives_reset();pl.guard_time=0;pl.last_stand_used=lv_ls;pl.hp=pl.max_hp;pause_tab_set(0);
            // talent window and test presets (user order 01.12.2026)
            var tk_r=json_stringify(global.talent_nodes),tk_rm="",tk_p=global.talent_points,tk_pm=global.talent_points_meta,tk_s=global.talent_spent,tk_sm=global.talent_spent_meta;
            talent_test_preset(1);var tk_a1=global.talent_spent,tk_core=talent_rank(talent_core_id())>=talent_find(talent_core_id()).max;
            talent_test_preset(4);var tk_sp4=global.talent_spent,tk_all=global.talent_spent==talent_tree_total() && weapon_hits_unlocked()==9;
            var tk_tot=talent_stat_totals(),tk_hd=talent_hit_detail(5);
            ft_check(tk_a1==talent_act_points()[0] && tk_core && tk_all && array_length(tk_tot)>=5 && array_length(tk_hd.lines)>=3,"talent presets spend the points of act 1 ("+string(tk_a1)+", first large node complete "+string(tk_core)+") or every node ("+string(tk_sp4)+" of "+string(talent_tree_total())+", hits "+string(weapon_hits_unlocked())+", left "+string(global.talent_points)+"); the value column lists "+string(array_length(tk_tot))+" values; the details of auto hit 5 name damage and conditions");
            // the shift window of auto hits 7, 8 and 9 explains that hit (until 15.12.2026 it showed hit 6 except for the Samurai)
            var tk_h9=true,tk_msg="",tk_seq=talent_class_key()=="Samurai",tk_dmg=true;
            for(var k=7;k<=9;k++){var hdk=talent_hit_detail(k),mvk=weapon_moves(talent_class_key())[k-1],dk=false;
                if(hdk.title!="Auto-Hit "+string(k)+": "+mvk.name){tk_h9=false;tk_msg+=" "+hdk.title;}
                for(var i=0;i<array_length(hdk.lines);i++){if(string_pos("Schaden: ",hdk.lines[i])==1)dk=true;if(k==9 && string_pos("7-8-9",hdk.lines[i])>0)tk_seq=true;}
                tk_dmg=tk_dmg && dk;}
            ft_check(tk_h9 && tk_dmg && tk_seq,"the window of auto hits 7, 8 and 9 explains that hit with its damage and the 7-8-9 loop ("+tk_msg+")");
            // talent tree editor (Codex handover 01.12.2026): layout only, the live tree and the talents stay as they are
            var ed_defs=json_stringify(talent_definitions()),ed_ranks=json_stringify(global.talent_ranks),ed_dr=tte_template("Samurai"),ed_ids=variable_struct_get_names(ed_dr.nodes),ed_big=0,ed_links=array_length(ed_dr.links);
            for(var i=0;i<array_length(ed_ids);i++)if(ed_dr.nodes[$ ed_ids[i]].s==TT4_BIG)ed_big++;
            var ed_small=ed_big==4 && ed_links==array_length(talent_net_data("Samurai").links)+array_length(talent_net_data("Samurai").hub); // the draft starts as the net of the game (15.12.2026)
            var ed_on=tte_link_toggle(ed_dr,"k_edge","k_core"),ed_off=tte_link_toggle(ed_dr,"k_core","k_edge");tte_link_toggle(ed_dr,"k_edge","k_core");ed_dr.nodes[$ "k_core"].s=TT4_BIG;ed_dr.nodes[$ "k_core"].x=.25;
            global.tte=undefined;var ed_s=tte_state();ed_s.drafts[$ "Samurai"]=ed_dr;var ed_saved=tte_save("ft_talent_layout.json");
            global.tte=undefined;var ed_loaded=tte_load("ft_talent_layout.json"),ed_s2=tte_state(),ed_back=variable_struct_exists(ed_s2.drafts,"Samurai") && ed_s2.drafts[$ "Samurai"].nodes[$ "k_core"].s==TT4_BIG && array_length(ed_s2.drafts[$ "Samurai"].links)==ed_links+1;
            var ed_h=json_parse(json_stringify(tte_handover_data())),ed_t=array_length(ed_h.trees)>0 ? ed_h.trees[0] : {};
            var ed_ok=is_struct(ed_t) && variable_struct_exists(ed_t,"nodes") && ed_t[$ "class"]=="Samurai" && array_length(ed_t.nodes)==array_length(ed_ids) && array_length(ed_t.connections)==ed_links+1 && ed_h.version==2;
            ft_check(array_length(ed_ids)==array_length(talent_net("Samurai").nodes) && ed_small && ed_on && !ed_off && ed_saved && ed_loaded && ed_back && ed_ok && string_pos("\"class\"",tte_handover_text())>0 && json_stringify(talent_definitions())==ed_defs && json_stringify(global.talent_ranks)==ed_ranks,"talent editor: a template with every node once and small, links only on request, a draft saved and loaded apart from the live tree, a handover with version, class, nodes and links; the talents stay untouched");
            file_delete("ft_talent_layout.json");global.tte=undefined;
            var ed_L=talent_menu_layout(),ed_nodes=tv3_nodes(ed_L),ed_in=true,ed_sizes=[0,0,0];for(var i=0;i<array_length(ed_nodes);i++){var en=ed_nodes[i];ed_sizes[en.size]++;if(en.x-en.r<ed_L.fx || en.x+en.r>ed_L.fx+ed_L.fw || en.y-en.r<ed_L.fy || en.y+en.r>ed_L.fy+ed_L.fh)ed_in=false;}
            ft_check(ed_in && ed_sizes[2]>=2 && ed_sizes[0]>ed_sizes[2],"the star-map tree keeps every node inside its field, large nodes drawn large ("+string(ed_sizes[0])+" small, "+string(ed_sizes[1])+" medium, "+string(ed_sizes[2])+" large)");
            global.talent_nodes=json_parse(tk_r);talent_net_sync();global.talent_points=tk_p;global.talent_points_meta=tk_pm;global.talent_spent=tk_s;global.talent_spent_meta=tk_sm;talent_rebuild_cache();apply_passives(pl);
            var fillq=[101,103,104,113,114,118,301,302,303,304,305,306];for(var q=0;q<12;q++)if(spell_level(fillq[q])==0)learn_spell(fillq[q]); // three places each (04.12.2026)
            for(var i=0;i<array_length(global.active_spells);i++)global.active_spells[i].level=9;for(var i=0;i<array_length(global.passive_spells);i++)global.passive_spells[i].level=9;
            ft_check(array_length(global.active_spells)==3 && array_length(global.passive_spells)==3 && spell_build_complete(),"three + three abilities at level 9 complete the build");
            for(var i=0;i<3;i++){global.active_spells[i].level=1;global.passive_spells[i].level=1;}
            var lv_keep=global.current_level;global.current_level=1;apply_passives(pl);var pw1=pl.player_power,hpm1=pl.max_hp,hs1=pl.weapon_haste;
            global.current_level=11;apply_passives(pl);
            ft_check(abs(pl.player_power-pw1-1.5)<.001 && pl.max_hp==hpm1+12 && abs(pl.weapon_haste-hs1-.03)<.0001,"ten levels add 1.5 power, 12 life and 3% weapon tempo (level growth)");
            global.current_level=lv_keep;
            // picture of the HUD: three + three slots with key labels, element stock
            global.active_spells[0].cooldown_timer=60;global.active_spells[0].cooldown=180;
            if(global.ft_class==0){run_pickup_spawn("heal",pl.x-48,pl.y+4,true);run_pickup_spawn("bomb",pl.x+48,pl.y+4,true);} // placeholder pickups in the picture
            global.ft_shot="hud-abilities-"+cls;
            global.ft_stage=11;global.ft_frame=0;break;
        }
        case 11: // one frame for the HUD picture, then restore a clean state
            if(global.ft_frame<3)return;
            global.active_spells=[];global.passive_spells=[];global.spell_fields=[];apply_passives(pl);pl.hp=pl.max_hp;
            with(ObjectRunPickup)instance_destroy();
            ft_clear();
            global.ft_stage=14;global.ft_frame=0;break;
        case 14: { // gamepad (order 30.11.2026): a fake pad through global.pad_fake, read by pad_step in the Begin Step
            if(global.ft_class!=0){global.ft_stage=13;global.ft_frame=0;break;} // device input is the same for every class
            var f=global.ft_frame,P=pad_state();
            if(f==1){var fs=ft_free_spot(200);pl.x=fs[0];pl.y=fs[1];global.ft_pad_x=pl.x;global.ft_pad_y=pl.y;global.pad_fake={held:[],lx:1,ly:0,rx:0,ry:0};}
            if(f==14){ft_check(point_distance(pl.x,pl.y,global.ft_pad_x,global.ft_pad_y)>20 && pad_in_use() && pad_hint("k","p")=="p","pad: the left stick moves the figure and hints show pad buttons ("+string(point_distance(pl.x,pl.y,global.ft_pad_x,global.ft_pad_y))+" px)");global.pad_fake.lx=.5;}
            if(f==16){var mv=pad_move();ft_check(mv.amount>.3 && mv.amount<.7,"pad: half tilt walks slower ("+string(mv.amount)+")");global.pad_fake.lx=0;}
            if(f==18)global.pad_fake.held=["a"];
            if(f==21){ft_check(pl.motion_state!=player_motion_state.grounded,"pad: A jumps");global.pad_fake.held=[];}
            if(f==110)global.pad_fake.held=["b"];
            if(f==112){ft_check(pl.dodge_timer>0,"pad: B dodges");global.pad_fake.held=[];}
            if(f==130){talent_grant(1);global.pad_fake.held=["y"];}
            if(f==132){ft_check(global.game_paused && pause_tab_get()==PAUSE_TAB_TALENTS,"pad: Y opens the talent tab");global.pad_fake.held=[];
                // the pad has its own pointer (user 02.12.2026): it rests on an orb while the mouse pointer is far away
                var tp=talent_node_pos(talent_menu_layout(),talent_find("g_focus"));pad_pointer_set(tp.x,tp.y);tv3_state().pad_node="g_focus";global.ft_mx=-100;global.ft_my=-100;global.ft_pad_rank=talent_rank("g_focus");}
            if(f==134)global.pad_fake.held=["a"];
            if(f==136){ft_check(talent_rank("g_focus")==global.ft_pad_rank+1 && ui_mx()==P.cursor_x,"pad: A learns the orb under the pad's own pointer, the mouse pointer stays elsewhere");global.pad_fake.held=[];}
            if(f==138)global.pad_fake.held=["x"];
            if(f==140){ft_check(talent_rank("g_focus")==global.ft_pad_rank,"pad: X takes the rank back (right click)");global.pad_fake.held=[];
                var n0=tv3_find(talent_menu_layout(),"g_focus");global.ft_pad_nx=n0.x;global.pad_fake.lx=n0.x<display_get_gui_width()*.6 ? 1 : -1;global.ft_pad_dir=global.pad_fake.lx;}
            if(f==142){var S=tv3_state(),n1=tv3_find(talent_menu_layout(),S.pad_node);
                ft_check(is_struct(n1) && S.pad_node!="g_focus" && sign(n1.x-global.ft_pad_nx)==global.ft_pad_dir && abs(P.cursor_x-n1.x)<1 && abs(P.cursor_y-n1.y)<1,"pad: a flick of the left stick jumps to the next orb in that direction and the pointer rests on it ("+S.pad_node+")");
                global.pad_fake.lx=0;global.ft_pad_node=S.pad_node;global.pad_fake.held=["rt"];}
            if(f==176){var S=tv3_state(),Lp=talent_menu_layout(),n2=tv3_find(Lp,S.pad_node),p2=tv3_to_screen(Lp,n2.x,n2.y);
                ft_check(S.z>1.3 && S.pad_node==global.ft_pad_node && abs(P.cursor_x-p2.x)<1.5 && abs(P.cursor_y-p2.y)<1.5,"pad: RT zooms the talent map in and the selected orb stays under the pointer (zoom "+string(S.z)+")");
                global.pad_fake.held=[];global.ft_pad_rank=talent_node_learned(S.pad_node) ? 1 : 0;global.ft_pad_block=talent_node_block_reason(S.pad_node);}
            if(f==178)global.pad_fake.held=["a"];
            if(f==180){var S=tv3_state();ft_check(global.ft_pad_block!="" || (talent_node_learned(S.pad_node) ? 1 : 0)==global.ft_pad_rank+1,"pad: A learns the selected orb on the zoomed map ("+(global.ft_pad_block!="" ? "blocked: "+global.ft_pad_block : "learned")+")");global.pad_fake.held=[];
                if(talent_node_learned(S.pad_node) && global.ft_pad_rank==0)talent_node_refund(S.pad_node);tv3_zoom_reset();
                global.ft_pad_cx=P.cursor_x;global.ft_pad_px=pl.x;global.pad_fake.rx=P.cursor_x<display_get_gui_width()/2 ? 1 : -1;}
            if(f==190){ft_check(abs(P.cursor_x-global.ft_pad_cx)>40 && pl.x==global.ft_pad_px,"pad: the right stick moves the pad's pointer freely, not the figure ("+string(P.cursor_x-global.ft_pad_cx)+" px)");
                global.pad_fake.rx=0;global.ft_pad_tab=pause_tab_get();global.pad_fake.held=["rb"];}
            if(f==192){ft_check(pause_tab_get()==(global.ft_pad_tab+1) mod array_length(pause_tab_names()),"pad: RB switches to the next tab");global.pad_fake.held=[];}
            if(f==194)global.pad_fake.held=["b"];
            if(f==196){ft_check(!global.game_paused,"pad: B closes the pause");global.pad_fake.held=[];}
            if(f==200){ft_check(pl.dodge_timer<=0,"pad: closing the pause with B does not dodge");global.pad_fake.held=["start"];}
            if(f==202){ft_check(global.game_paused && global.normal_pause_active,"pad: Start opens the pause");global.pad_fake.held=[];}
            if(f==204)global.pad_fake.held=["start"];
            if(f==206){ft_check(!global.game_paused,"pad: Start closes the pause");global.pad_fake.held=["view"];}
            if(f==208){ft_check(world_map_active(),"pad: View opens the world map");global.pad_fake.held=[];}
            if(f==210)global.pad_fake.held=["b"];
            if(f==212){ft_check(!world_map_active() && !global.game_paused,"pad: B closes the world map");global.pad_fake.held=["a"];spell_choices_v2("chest");}
            // the choice opens while A is held (the player jumps): nothing is picked until a fresh press after 0.35 s
            if(f==216)global.pad_fake.held=[];
            if(f==218)global.pad_fake.held=["a"];
            if(f==220){ft_check(global.chest_collected && global.game_paused,"pad: A right after the choice opened picks nothing");global.pad_fake.held=[];}
            if(f==250){global.ft_pad_sel=global.selected_spell_index;global.pad_fake.held=["down"];}
            if(f==252){ft_check(array_length(global.spell_options)<2 || global.selected_spell_index!=global.ft_pad_sel,"pad: the d-pad moves the selection ("+string(array_length(global.spell_options))+" cards)");global.pad_fake.held=[];}
            if(f==254)global.pad_fake.held=["a"];
            if(f==256){ft_check(!global.chest_collected && !global.game_paused,"pad: A confirms the choice after the lock");global.pad_fake.held=[];}
            if(f==258){global.pad_fake=undefined;global.ft_mx=-100;global.ft_my=-100;}
            if(f==260){ft_check(!pad_enabled() && !pad_held("confirm"),"pad: test copies switch real pads off (global.pad_off)");ft_clear();global.ft_stage=15;global.ft_frame=0;}
            break;
        }
        case 15: { // test room (user 02.12.2026, scripts/test_room): set-up as from the test menu, dummy, abilities, figure, spawning, menu
            var f=global.ft_frame;
            if(f==1){
                global.ft_tr_keep={secs:global.round_seconds,hpm:global.monster_hp_multiplier,dmm:global.monster_damage_multiplier,spawned:[],lv:global.current_level,sel:global.selected_level};
                for(var i=0;i<array_length(global.boss_spawned);i++)array_push(global.ft_tr_keep.spawned,global.boss_spawned[i]);
                scene_test_pending_start({scene:true,room:true,level:0,minute:10,class_name:cls,seed:11,build:0,spell:-1,spell_level:1,gear:0,enemies:1,talents:0,restore_character:cls,restore_level:global.selected_level});
                var T=troom();global.ft_tr_hpm=global.monster_hp_multiplier;
                ft_check(troom_active() && instance_exists(T.dummy) && ft_count(ObjectMonster)==1 && global.round_seconds==600,"test room: starts at minute 10 with only the training dummy");
                ft_check(!dwp_level_enabled(),"test room: no temple and no closing forest");
                global.ft_tr_dx=T.dummy.x;apply_attack_damage(T.dummy,100,pl,0);
            }
            if(f==3){
                var T=troom(),M=T.meter;
                ft_check(M.total>=100 && M.maxhit>=100 && troom_dps()>0,"test room: the dummy counts the damage ("+string(M.total)+", DPS "+string(round(troom_dps()))+")");
                dev_cheats().oneshot=true;apply_attack_damage(T.dummy,1,pl,0);global.ft_world_shot="world-test-room-"+cls;
            }
            if(f==4)global.ft_shot="test-room-hud-"+cls;
            if(f==5){
                var T=troom();dev_cheats().oneshot=false;
                ft_check(instance_exists(T.dummy) && T.dummy.hp>T.dummy.max_hp*.4 && T.dummy.x==global.ft_tr_dx,"test room: the dummy survives every hit (also one-hit) and stays in place");
                var lv0=global.current_level;troom_level(10);var up=global.current_level;troom_level(-1000);
                ft_check(up==lv0+10 && global.current_level==1,"test room: level up and down ("+string(lv0)+" > "+string(up)+" > "+string(global.current_level)+")");
                var tp0=global.talent_points;talent_test_points(100);ft_check(global.talent_points==tp0+100,"test room: talent points without limit");
                var s=equipment_slots(),any=false,none=true;troom_gear(3);for(var i=0;i<array_length(s);i++)if(is_struct(global.equipment[$ s[i]]))any=true;
                troom_gear(-1);for(var i=0;i<array_length(s);i++)if(is_struct(global.equipment[$ s[i]]))none=false;
                ft_check(any && none,"test room: equipment on and off");
                troom_minute(20);ft_check(global.round_seconds==1200 && global.monster_hp_multiplier>global.ft_tr_hpm,"test room: a later minute makes the monsters stronger");
                var n=troom_spawn("fairy",5),e1=troom_spawn("elite",1),fair=0,el=0;
                with(ObjectMonster){if(variable_instance_exists(id,"forest_role") && forest_role=="fairy")fair++;if(elite_is(id))el++;}
                ft_check(n==5 && e1==1 && fair==5 && el==1,"test room: spawns forest fairies and an elite");
                troom_clear_enemies();ft_check(ft_count(ObjectMonster)==1 && instance_exists(troom().dummy),"test room: clearing the monsters keeps the dummy");
                var ok=troom_boss("storm_warden");
                ft_check(ok && instance_exists(ObjectBossMonster) && ObjectBossMonster.v2_unlocked>=9 && dult_enabled(ObjectBossMonster),"test room: the dragon comes with all nine abilities and its written fight");
                troom_boss("twins");ft_check(instance_number(ObjectBossMonster)==1 && ObjectBossMonster.v2_kind=="twins","test room: a new boss replaces the old one");
                troom_clear_boss();var tw=0;with(ObjectMonster)if(variable_instance_exists(id,"boss_twin") && boss_twin)tw++;
                ft_check(!instance_exists(ObjectBossMonster) && tw==0 && !global.boss_exists,"test room: removing the boss also removes the second witch");
                global.ft_press_key=ord("P"); // opens the menu in this frame's test room step
            }
            if(f==6){
                ft_check(troom().panel && global.game_paused,"test room: P opens the test menu and pauses the game");global.ft_shot="test-room-menu-"+cls;
                var B=troom_buttons(),gw=display_get_gui_width(),gh=display_get_gui_height(),inside=true,overlap="";
                for(var i=0;i<array_length(B);i++){var b=B[i];if(b.x<0 || b.y<0 || b.x+b.w>gw || b.y+b.h>gh)inside=false;
                    for(var j=i+1;j<array_length(B);j++){var c=B[j];if(b.x<c.x+c.w && c.x<b.x+b.w && b.y<c.y+c.h && c.y<b.y+b.h)overlap=b.id+"/"+c.id;}}
                ft_check(inside && overlap=="","test room: all "+string(array_length(B))+" buttons on screen, none overlapping ("+overlap+")");
                global.ft_tr_lv=global.current_level;
                for(var i=0;i<array_length(B);i++)if(B[i].id=="lv+1"){global.ft_mx=B[i].x+B[i].w/2;global.ft_my=B[i].y+B[i].h/2;global.ft_mouse_press=mb_left;}
            }
            if(f==7){ft_check(global.current_level==global.ft_tr_lv+1,"test room: a click on Stufe +1 in the menu raises the level");global.ft_mx=-100;global.ft_my=-100;global.ft_press_key=ord("P");}
            if(f==8)ft_check(!troom().panel && !global.game_paused,"test room: P closes the menu and the game goes on");
            if(f>=9 && f<=30)ft_tr_list(f-8,pl,cls); // the list of all 120 abilities (user 16.12.2026)
            if(f==31){
                // back to the run of the other feature stages
                global.ft_mx=-100;global.ft_my=-100;global.ft_mouse_hold=-1;if(variable_global_exists("ft_tl") && global.ft_tl.iv>=0)for(var r=3;r<=9;r+=3)spell_variant_set(troom_book()[global.ft_tl.iv],r,"a"); // the picture left a B
                var K=global.ft_tr_keep;troom_clear_boss();ft_clear();global.active_spells=[];global.passive_spells=[];dev_cheat_points(-1);
                boss_test_end();global.round_seconds=K.secs;global.monster_hp_multiplier=K.hpm;global.monster_damage_multiplier=K.dmm;
                for(var i=0;i<array_length(K.spawned);i++)global.boss_spawned[i]=K.spawned[i];
                global.current_level=K.lv;global.xp=0;global.xp_needed=progression_cost(K.lv);global.selected_level=K.sel;apply_passives(pl);pl.hp=pl.max_hp;
                ft_check(!troom_active() && ft_count(ObjectMonster)==0,"test room: leaving the test mode ends the test room");
                global.ft_stage=16;global.ft_frame=0;
            }
            break;
        }
        case 16: { // choice ranks 3/6/9 (user order 02.12.2026, scripts/spell_variants): the window, then every change of the six actives
            var f=global.ft_frame,SIDS=[101,103,104,113,114,118];
            if(f==1){
                ft_clear();global.active_spells=[];global.passive_spells=[];spell_variant_reset();dev_cheats().god=true;
                learn_spell(101);learn_spell(101);
                var found=undefined;
                repeat(40){spell_choices_v2("levelup");for(var i=0;i<array_length(global.spell_options);i++){var o=global.spell_options[i];if(o.id==101 && variable_struct_exists(o,"variants"))found=o;}if(is_struct(found))break;}
                ft_check(is_struct(found) && array_length(found.variants)==2 && found.variants[1].variant=="b" && found.variants[0].rank==3,"choice rank: the card of an ability on rank 2 carries its two changes of rank 3");
                if(is_struct(found)){global.spell_options=[found];global.selected_spell_index=0;}
                var r=spell_choice_rect(0);global.ft_mx=r.x+r.w*.5;global.ft_my=r.y+r.h*.5; // the cards of the level-up (K75)
            }
            if(f==3)global.ft_mouse_press=true;
            if(f==5){
                var o=global.spell_options;
                ft_check(global.levelup_active && array_length(o)==2 && variable_struct_exists(o[0],"variant") && spell_level(101)==2,"choice rank: taking the card opens its two changes in the same window, the level waits");
                var r=spell_choice_rect(1);global.ft_mx=r.x+r.w*.5;global.ft_my=r.y+r.h*.5;global.ft_shot="levelup-choice-rank";
            }
            if(f==7)global.ft_mouse_press=true;
            if(f==9){
                ft_check(!global.levelup_active && spell_level(101)==3 && spell_variant_pick(101,3)=="b" && spell_var(101,"twins") && !spell_var(101,"ground"),"choice rank: the second change is taken and in force (Zwillinge)");
                ft_check(spell_slot_limit(true)==3 && spell_slot_limit(false)==3,"three active and three passive places (04.12.2026)");
                global.ft_vc=0;global.ft_vf=0;global.ft_vfail="";global.ft_vmark=false;
            }
            // every change: rank and pick set, eight sturdy enemies, one cast, about 4.5 s of game time, damage and its own trace
            if(f>=10) {
                var c=global.ft_vc;
                if(c>=36){ft_check(global.ft_vfail=="","choice ranks: all 36 changes of the six actives cast, hit and show their trace"+(global.ft_vfail=="" ? "" : " (missing: "+global.ft_vfail+")"));
                    ft_clear();global.active_spells=[];spell_variant_reset();global.spell_pillars=[];global.spell_fields=[];dev_cheats().god=false;pl.hp=pl.max_hp;global.ft_stage=17;global.ft_frame=0;break;}
                var sid=SIDS[c div 6],rank=3*((c mod 6) div 2+1),ab=(c mod 2)==0 ? "a" : "b",vf=global.ft_vf;
                if(vf==0){
                    ft_clear();global.spell_fields=[];global.spell_pillars=[];spell_variant_reset();
                    var d=GetSpellData(sid);global.active_spells=[{id:sid,name:d.name,type:"active",level:rank,cooldown:0,cooldown_timer:0}];
                    spell_variant_set(sid,rank,ab);global.ft_vmark=false;
                    var cx=pl.x+(sid==104 ? 0 : 170),cy=pl.y;
                    for(var k=0;k<8;k++){var e=population_spawn_enemy_base(cx+lengthdir_x(30+(k mod 4)*28,k*45),cy+lengthdir_y(30+(k mod 4)*22,k*45));e.max_hp=50000;e.hp=e.max_hp;e.damage=0;}
                    var tg=combat_nearest(pl,600);cast_spell(global.active_spells[0],instance_exists(tg) ? tg : undefined);
                }
                repeat(2)spell_v2_step(.05);
                // the trace of each change (scripts/spell_variants)
                var F=global.spell_fields,mk=false,key=spell_variant_defs(sid)[rank div 3-1][ab=="a" ? 0 : 3];
                var nf=0,sid_f=[];for(var i=0;i<array_length(F);i++)if(F[i].sid==sid){nf++;array_push(sid_f,F[i]);}
                var hasf=function(_a,_kind,_field){for(var i=0;i<array_length(_a);i++)if(_a[i].kind==_kind && (_field=="" || variable_struct_exists(_a[i],_field)))return true;return false;};
                switch(key) {
                    case "ground":mk=hasf(sid_f,"field","");break;
                    case "twins":mk=instance_number(ObjectFireball)>=2 || vf>0 && global.ft_vmark;break;
                    case "pierce":with(ObjectFireball)if(variable_instance_exists(id,"pierce") && pierce)mk=true;break;
                    case "meteor":mk=hasf(sid_f,"meteor","rock");break;
                    case "core":for(var i=0;i<array_length(sid_f);i++)if(sid_f[i].kind=="meteor" && !variable_struct_exists(sid_f[i],"rock"))mk=true;break;
                    case "sun":mk=hasf(sid_f,"gravity","sun");break;
                    case "cell":mk=hasf(sid_f,"cell","");break;
                    case "ball":mk=hasf(sid_f,"orb","");break;
                    case "sky":mk=sid==103 ? (variable_global_exists("sky_strikes") && global.sky_strikes>0) : hasf(sid_f,"meteor","points");break;
                    case "shards":with(ObjectMonster)if(variable_instance_exists(id,"shatter_until"))mk=true;break;
                    case "shock":with(ObjectMonster)if(knock_vx!=0 || knock_vy!=0)mk=true;break;
                    case "prison":with(ObjectMonster)if(hit_stun>=2)mk=true;break;
                    case "perma":mk=hasf(sid_f,"frost","");break;
                    case "pillars":mk=array_length(global.spell_pillars)>=6;break;
                    case "ring":mk=hasf(sid_f,"meteor","points");break;
                    case "rain":mk=hasf(sid_f,"meteor","rain");break;
                    case "polar":mk=hasf(sid_f,"summon","strongest");break;
                    case "curse":with(ObjectMonster)if(variable_instance_exists(id,"curse_until") && curse_until>global.round_seconds)mk=true;break;
                    case "pair":mk=nf>=2;break;
                    case "repel":with(ObjectMonster)if(hit_stun>=.8)mk=true;break;
                    case "mark":with(ObjectMonster)if(variable_instance_exists(id,"mark_until") && mark_until>global.round_seconds)mk=true;break;
                    case "echo":for(var i=0;i<array_length(sid_f);i++)if(sid_f[i].kind=="verdict" && sid_f[i].duration>=2.5)mk=true;break;
                    case "wander":mk=hasf(sid_f,"verdict","wander");break;
                    case "doom":mk=nf>=2;break;
                    case "holy":mk=hasf(sid_f,"holy","");break;
                    default:mk=true; // changes without an own trace (fork, ladder, net, age, shower, comet, sky of Sternenfall, implode, maw, hole, wrath): their damage counts
                }
                if(mk)global.ft_vmark=true;
                global.ft_vf++;
                if(global.ft_vf>=45){
                    var dealt=0;with(ObjectMonster)dealt+=max_hp-hp;
                    if(!global.ft_vmark || dealt<=0)global.ft_vfail+=string(sid)+" "+key+(dealt<=0 ? " (kein Schaden)" : "")+", ";
                    global.ft_vc++;global.ft_vf=0;
                }
            }
            break;
        }
        case 17: { // eight abilities of 02.12.2026 (scripts/abilities_v3; Bebenschritt 120, Seelenernte 121, Glutspur 122 and Sturmtotem 124 are gone since K62): every change of every choice rank, with its own trigger
            var f=global.ft_frame,SIDS=[119,123,307,308,309,310,311,312];
            if(f==1){
                var kept=true;for(var i=0;i<array_length(SIDS);i++)if(!is_struct(GetSpellData(SIDS[i])))kept=false;
                var pool=[0,0],cat=spell_catalog();for(var i=0;i<array_length(cat);i++)if(cat[i].implemented && spell_in_pool(cat[i]))pool[cat[i].type==1 ? 0 : 1]+=1;
                ft_check(kept && pool[0]==10 && pool[1]==5,"eight abilities of 02.12.2026 stay as Fassungen; the pool holds the 10 + 5 forms (K54)");
                global.ft_nc=0;global.ft_nf=0;global.ft_nfail="";global.ft_nmark=false;global.ft_nx=pl.x;global.ft_ny=pl.y;dev_cheats().god=false;
            }
            if(f>=2) {
                var c=global.ft_nc;
                if(c>=48){ft_check(global.ft_nfail=="","new abilities: all 48 changes work with their trigger and leave their trace"+(global.ft_nfail=="" ? "" : " (missing: "+global.ft_nfail+")"));
                    ft_clear();global.active_spells=[];global.passive_spells=[];spell_variant_reset();ab3_reset();global.spell_fields=[];global.spell_pillars=[];pl.x=global.ft_nx;pl.y=global.ft_ny;pl.hp=pl.max_hp;dev_cheats().god=false;
                    global.ft_stage=18;global.ft_frame=0;break;}
                var sid=SIDS[c div 6],rank=3*((c mod 6) div 2+1),ab=(c mod 2)==0 ? "a" : "b",vf=global.ft_nf,act=sid<300;
                var key=spell_variant_defs(sid)[rank div 3-1][ab=="a" ? 0 : 3];
                if(vf==0){
                    ft_clear();global.spell_fields=[];global.spell_pillars=[];spell_variant_reset();ab3_reset();pl.x=global.ft_nx;pl.y=global.ft_ny;pl.hp=pl.max_hp;pl.dodge_timer=0;pl.dodge_cooldown=0;
                    var d=GetSpellData(sid),e0={id:sid,name:d.name,type:act ? "active" : "passive",level:rank,cooldown:0,cooldown_timer:0};
                    global.active_spells=act ? [e0] : [];global.passive_spells=act ? [] : [e0];spell_variant_set(sid,rank,ab);apply_passives(pl);global.ft_nmark=false;
                    // a ring of sturdy enemies to the right and around
                    for(var k=0;k<10;k++){var e=population_spawn_enemy_base(pl.x+40+(k mod 5)*22,pl.y-40+(k div 5)*60);e.max_hp=50000;e.hp=e.max_hp;e.damage=1;}
                    var el=population_spawn_enemy_base(pl.x+120,pl.y);elite_force(el,[]);el.max_hp=50000;el.hp=el.max_hp;el.damage=1;
                    if(act){var tg=combat_nearest(pl,600);cast_spell(global.active_spells[0],instance_exists(tg) ? tg : noone);}
                }
                // the triggers of the abilities that do not wait for a target
                if(vf==2 || vf==20){spell_event_roll(pl);pl.dodge_timer=0;}
                if(sid==119)global.ab3.whirl_t=max(global.ab3.whirl_t,2); // the blades keep turning through the combo finishes
                if(vf==4 || vf==8 || vf==12 || vf==16 || vf==24 || vf==28){spell_event_combo(pl);}
                // passives: the enemies stand at the hero and hit her; the golem slams around itself (50 px), so for it they
                // stand at the golem wherever its own spot is (the kinds of the spawned enemies are random, so were their paths)
                if(!act && vf>=6 && vf<=40 && vf mod 6==0){var stx=pl.x+20,sty=pl.y;if(sid==311){var gls=ab3_pv_state().golems;if(array_length(gls)>0 && gls[0].hp>0){stx=round(gls[0].x);sty=round(gls[0].y);}}
                    with(ObjectMonster)if(point_distance(x,y,pl.x,pl.y)<200){x=stx;y=sty;}player_receive_damage(pl,4);}
                if(sid==307 && vf==10){pl.dodge_timer=.2;player_receive_damage(pl,6);pl.dodge_timer=0;}
                if(sid==312 && vf==5)pl.hp=pl.max_hp*.2;
                repeat(2)spell_v2_step(.05);
                var F=global.spell_fields,A=global.ab3,mk=false,hasf=function(_kind){for(var i=0;i<array_length(global.spell_fields);i++)if(global.spell_fields[i].kind==_kind)return true;return false;};
                switch(key) {
                    case "twister":mk=hasf("twister");break;
                    case "trident":var n=0;for(var i=0;i<array_length(F);i++)if(F[i].kind=="flance")n++;if(n>=3)mk=true;break;
                    case "glacier":mk=hasf("frost") || hasf("flance");break;
                    case "second":mk=sid==311 ? array_length(ab3_pv_state().golems)==2 : true;break;
                    default:mk=true;
                }
                if(mk)global.ft_nmark=true;
                global.ft_nf++;
                if(global.ft_nf>=48){
                    var dealt=0;with(ObjectMonster)if(max_hp>1)dealt+=max_hp-hp;
                    var need_dmg=act || array_contains([308,310,311],sid);
                    if(!global.ft_nmark || (need_dmg && dealt<=0 && !array_contains([308,310],sid)))global.ft_nfail+=string(sid)+" "+key+(dealt<=0 ? " (kein Schaden)" : "")+", ";
                    global.ft_nc++;global.ft_nf=0;
                }
            }
            break;
        }
        case 18: { // combo charges (scripts/combo_charges): nodes, hits 7-9, charges, flawless, every discharge of every class and element
            var f=global.ft_frame;
            if(f==1){
                global.ft_cc_keep=json_stringify(global.talent_ranks);ft_clear();global.active_spells=[];global.passive_spells=[];combo_reset();dev_cheats().god=false;pl.hp=pl.max_hp;pl.dodge_timer=0;pl.guard_time=0;
                var bd=talent_big_definitions(),f2=undefined,f3=undefined;for(var i=0;i<array_length(bd);i++){if(bd[i].id=="s_form2")f2=bd[i];if(bd[i].id=="s_form3")f3=bd[i];}
                ft_check(is_struct(f2) && is_struct(f3) && f2.name=="Ladung" && array_length(f3.hits)==3 && f3.hits[0]==7 && !variable_struct_exists(f2,"no_element"),"the third and fourth large nodes are Ladung and Kombo 7-9 und Makellos and take an element");
                global.talent_ranks[$ "s_core"]=2;global.talent_ranks[$ "s_flow"]=1;global.talent_ranks[$ "s_form2"]=2;global.talent_ranks[$ "s_form3"]=2;talent_rebuild_cache();apply_passives(pl);
                ft_check(weapon_hits_unlocked()==9 && talent_big_for_hit(8)=="s_form3" && talent_big_for_hit(5)=="s_flow" && talent_big_for_hit(1)=="s_core","with the fourth node the auto hits run to 9; hits 7-9 belong to it");
                pl.weapon_seq=9;var nx=weapon_seq_advance(pl);pl.weapon_seq=6;var n6=weapon_seq_advance(pl);
                ft_check(nx==7 && n6==7,"after hit 9 the sequence loops 7-8-9, after 6 it goes on to 7");
                // charges: two finishes, a hit keeps them, the third discharges
                combo_reset();pl.weapon_seq=6;spell_event_combo(pl);spell_event_combo(pl);var c2=global.combo.charge;
                player_receive_damage(pl,1);var c2h=global.combo.charge;pl.hp=pl.max_hp;
                global.spell_fields=[];spell_event_combo(pl);var storm=false;for(var i=0;i<array_length(global.spell_fields);i++)if(global.spell_fields[i].kind=="cx_storm")storm=true;
                ft_check(c2==2 && c2h==2 && global.combo.charge==0 && storm,"every combo finish gives a charge, a hit keeps them, three discharge (Kettensturm)");
                // flawless: two hits 9, a hit clears them; three in a row discharge big
                combo_reset();pl.weapon_seq=9;spell_event_combo(pl);spell_event_combo(pl);var fl2=global.combo.flawless;player_receive_damage(pl,1);pl.hp=pl.max_hp;
                var fl0=global.combo.flawless,lost=global.combo.lost>0;global.spell_fields=[];pl.weapon_seq=9; // the hit broke the sequence
                spell_event_combo(pl);spell_event_combo(pl);spell_event_combo(pl);var titan=false;for(var i=0;i<array_length(global.spell_fields);i++)if(global.spell_fields[i].kind=="cx_titan")titan=true;
                ft_check(fl2==2 && fl0==0 && lost && titan,"each hit 9 without a hit gives a flawless charge, a hit clears them, three discharge big (Titanenball)");
                combo_reset();global.combo.charge=2;global.combo.flawless=1;global.ft_shot="hud-combo-charges";
                global.ft_cc=0;global.ft_ccf=0;global.ft_ccfail="";global.ft_ccnob="";global.ft_ccx=pl.x;global.ft_ccy=pl.y;
            }
            if(f>=4) {
                var c=global.ft_cc,CLS=["Sword","Mage","Ranger"]; // the Samurai spends her charges in her finale (08.12.2026)
                if(c>=24){ft_check(global.ft_ccfail=="","all 24 discharges (three classes, plain and three elements, charge and flawless) hit"+(global.ft_ccfail=="" ? "" : " (missing: "+global.ft_ccfail+")"));
                    ft_check(global.ft_ccnob=="","every discharge shows its bands (K52, scripts/hit_bands)"+(global.ft_ccnob=="" ? "" : " (none: "+global.ft_ccnob+")"));
                    ft_clear();global.spell_fields=[];combo_reset();global.talent_ranks=json_parse(global.ft_cc_keep);talent_rebuild_cache();apply_passives(pl);pl.x=global.ft_ccx;pl.y=global.ft_ccy;pl.hp=pl.max_hp;
                    global.ft_stage=19;global.ft_frame=0;break;}
                var cls=CLS[c div 8],el=((c mod 8) div 2)-1,fl=(c mod 2)==1,vf=global.ft_ccf;
                if(vf==0){ft_clear();global.spell_fields=[];combo_reset();pl.x=global.ft_ccx;pl.y=global.ft_ccy;pl.hp=pl.max_hp;dev_cheats().god=true;
                    for(var k=0;k<8;k++){var e=population_spawn_enemy_base(pl.x+60+(k mod 4)*30,pl.y-30+(k div 4)*60);e.max_hp=50000;e.hp=e.max_hp;e.damage=0;}
                    global.heavy_fx=[];combo_discharge(pl,fl,cls,el);global.ft_ccth=global.combo.thunder>0;
                    if(array_length(global.heavy_fx)==0)global.ft_ccnob+=cls+(fl ? " makellos " : " ladung ")+string(el)+", ";}
                repeat(2)spell_v2_step(.05);
                global.ft_ccf++;
                if(global.ft_ccf>=50){var dealt=0;with(ObjectMonster)dealt+=max_hp-hp;
                    if(dealt<=0 && !(cls=="Sword" && fl && el==2 && global.ft_ccth))global.ft_ccfail+=cls+(fl ? " makellos " : " ladung ")+string(el)+", ";
                    global.ft_cc++;global.ft_ccf=0;dev_cheats().god=false;}
            }
            break;
        }
        case 19: { // reactions (scripts/reactions): the weapon sets the state of a spell off, all 21 pairs, fusion, duo, choice ranks (K72)
            var f=global.ft_frame;
            if(f==1){
                ft_clear();global.active_spells=[];global.passive_spells=[];rx_reset();global.spell_fields=[];dev_cheats().god=true;
                var all_el=true,cat=spell_catalog();for(var i=0;i<array_length(cat);i++)if(cat[i].type==1 && !fm_is(cat[i].id) && rx_spell_element(cat[i].id)<0)all_el=false;
                ft_check(all_el && rx_spell_element(401)==-1,"every active Fassung has its fixed element (02.12.2026); a form has none until an orb gives it one (K54)");
                // a lightning state, a fire auto hit: Ueberladung
                var e0=population_spawn_enemy_base(pl.x+80,pl.y);e0.max_hp=50000;e0.hp=e0.max_hp;e0.damage=0;
                var e1=population_spawn_enemy_base(pl.x+110,pl.y);e1.max_hp=50000;e1.hp=e1.max_hp;e1.damage=0;
                global.active_spells=[{id:103,name:GetSpellData(103).name,type:"active",level:1,cooldown:0,cooldown_timer:0}];
                apply_attack_damage(e0,5,pl,103);var marked=variable_instance_exists(e0,"rx_el") && e0.rx_el==2;
                // since 05.12.2026 (user) only the finishing hit of a large node (3, 6, 9) uses the state up
                var keep_we=pl.weapon_element,keep_seq=pl.weapon_seq;global.rx_hit=undefined;
                pl.weapon_element=0;pl.weapon_seq=2;apply_attack_damage(e0,5,pl,0);
                var kept=array_length(global.rx.labels)==0 && e0.rx_until>global.round_seconds;
                pl.weapon_seq=3;var h1=e1.hp,nb=array_length(global.spell_bursts);apply_attack_damage(e0,5,pl,0);pl.weapon_element=keep_we;pl.weapon_seq=keep_seq;
                // Codex 05.12.2026: the ignition on the body first (state lightning), the form of the reaction on its third
                // column, the damage on the damage frame of the form; the burst that stood in for the ignition is gone
                var zb=false;for(var i=0;i<array_length(global.rx.bodies);i++)if(global.rx.bodies[i].inst==e0 && global.rx.bodies[i].key=="rx_zuend_blitz" && global.rx.bodies[i].back)zb=true;
                var waits=zb && e0.rx_fx_n>0 && array_length(global.rx.labels)==0 && e1.hp==h1 && array_length(global.rx.pending)==1 && array_length(global.spell_bursts)==nb;
                rx_step(.2);var tf=false;for(var i=0;i<array_length(global.tech_fx);i++)if(global.tech_fx[i].key=="rx_ueberladung" && is_array(global.tech_fx[i].el) && global.tech_fx[i].from==0)tf=true;
                var formed=tf && e1.hp==h1 && array_length(global.rx.labels)==0;rx_step(.2);
                var lab=array_length(global.rx.labels)>0 && global.rx.labels[0].name=="Ueberladung!";
                ft_check(marked && kept && waits && formed && lab && e1.hp<h1 && e0.rx_until==0,"a spell leaves its element; hit 2 keeps it, the fire finisher (hit 3) ignites it on the body, Ueberladung starts on the ignition frame and hits on its damage frame ("+string(waits)+string(formed)+string(lab)+")");
                ft_check(e0.rx_pop>global.round_seconds && e0.rx_pop_el==2 && rx_status_el(e0)<0,"the moment the state is used up: the body flashes in its colour, the state look ends");
                // user 08.12.2026: the reaction eats the state, with its slow, freeze and colour; the burn the fire finisher
                // itself left goes too. A slow alone is no ice.
                var e3=population_spawn_enemy_base(pl.x+90,pl.y+60);e3.max_hp=50000;e3.hp=e3.max_hp;e3.damage=0;rx_reset();
                var now3=global.round_seconds;e3.rx_el=1;e3.rx_until=now3+4;e3.slow_time=90;e3.slow_factor=.5;e3.hit_stun=1;e3.elem_frozen_until=now3+1;
                var was_ice=rx_status_el(e3)==1;pl.weapon_element=0;pl.weapon_seq=3;apply_attack_damage(e3,5,pl,0);pl.weapon_element=keep_we;pl.weapon_seq=keep_seq;
                var eaten=array_length(global.rx.pending)==1 && e3.slow_time==0 && e3.slow_factor==1 && e3.elem_frozen_until==0 && e3.burn_time==0 && e3.shock_time==0 && e3.hit_stun<=combat_config().stun+.001; // the freeze ends, only the stagger of the hit stays
                ft_check(was_ice && eaten && rx_status_el(e3)<0 && element_tint(e3)==c_white,"the reaction eats the state: frost, slow, freeze and the burn of the finisher end, the body has no colour left (user 08.12.2026)");
                var e4=population_spawn_enemy_base(pl.x+90,pl.y-60);e4.max_hp=50000;e4.hp=e4.max_hp;e4.damage=0;e4.slow_time=90;e4.slow_factor=.6;e4.hit_stun=.5;
                ft_check(rx_status_el(e4)==-1 && rx_frozen(e4),"a slow alone does not paint the body as ice (Dampf, lance tip), it still holds a heavy attack (rx_frozen)");
                rx_reset();instance_destroy(e3);instance_destroy(e4);
                // without a weapon element nothing happens, also on a finisher
                rx_reset();apply_attack_damage(e0,5,pl,103);pl.weapon_element=-1;pl.weapon_seq=6;apply_attack_damage(e0,5,pl,0);pl.weapon_element=keep_we;pl.weapon_seq=keep_seq;
                ft_check(array_length(global.rx.labels)==0 && array_length(global.rx.pending)==0 && rx_status_el(e0)==2,"a finisher without element leaves the state on (user 05.12.2026)");
                // since 15.12.2026 (user: the reactions are a base mechanic, not tied to nodes) a spell of another element sets
                // the state off; the same element keeps it, one enemy reacts to spells at most every RX_SPELL_GAP s; since K72
                // (18.12.2026) every pair reacts, also earth on wind (Sandhose)
                var sf=-1,sw=-1,sea=-1;for(var i=0;i<array_length(cat);i++)if(cat[i].type==1 && !fm_is(cat[i].id)){var elx=rx_spell_element(cat[i].id);if(elx==0 && sf<0)sf=cat[i].id;if(elx==3 && sw<0)sw=cat[i].id;if(elx==4 && sea<0)sea=cat[i].id;}
                e0.rx_spell_t=0;apply_attack_damage(e0,5,pl,103);var same=array_length(global.rx.pending)==0 && e0.rx_el==2 && e0.rx_until>global.round_seconds;
                apply_attack_damage(e0,5,pl,sf);var sp=array_length(global.rx.pending)==1 && global.rx.pending[0].a==0 && global.rx.pending[0].b==2 && e0.rx_until==0;
                apply_attack_damage(e0,5,pl,103);apply_attack_damage(e0,5,pl,sf);var gap=array_length(global.rx.pending)==1 && e0.rx_el==0;
                rx_reset();e0.rx_spell_t=0;e0.rx_until=0;apply_attack_damage(e0,5,pl,sw);apply_attack_damage(e0,5,pl,sea);var pair34=array_length(global.rx.pending)==1 && global.rx.pending[0].a==4 && global.rx.pending[0].b==3;
                ft_check(sf>0 && sw>0 && sea>0 && same && sp && gap && pair34,"a spell of another element sets the state off (15.12.2026), the same element keeps it, one enemy reacts to spells at most every "+string(RX_SPELL_GAP)+" s, earth on wind reacts since K72 ("+string(same)+string(sp)+string(gap)+string(pair34)+")");
                rx_reset();e0.rx_spell_t=0;e0.rx_until=0;
                // a shot or a late hit area keeps the number of its auto hit (stamp), whatever the sequence does meanwhile
                rx_reset();apply_attack_damage(e0,5,pl,103);pl.weapon_seq=4;global.rx_hit={ah_k:6,ah_el:0};apply_attack_damage(e0,5,pl,0);global.rx_hit=undefined;
                var stamped=array_length(global.rx.pending)>0;var st={};pl.weapon_seq=3;rx_hit_stamp(st);pl.weapon_seq=keep_seq; // the reaction waits for its ignition frame (05.12.2026)
                ft_check(stamped && st.ah_k==3 && rx_is_finisher(6) && rx_is_finisher(9) && !rx_is_finisher(4),"a late hit of auto hit 6 sets the state off although the sequence stands on 4; stamps carry the hit number");
                // the whole body shows the state; a frozen enemy is ice
                var e2=population_spawn_enemy_base(pl.x-90,pl.y);e2.max_hp=50000;e2.hp=e2.max_hp;e2.damage=0;
                var none=rx_status_el(e2);apply_attack_damage(e2,1,pl,101);var fire=rx_status_el(e2);e2.elem_frozen_until=global.round_seconds+1;var ice=rx_status_el(e2);e2.elem_frozen_until=0;
                ft_check(none==-1 && fire==0 && ice==1 && rx_status_color(make_color_rgb(200,200,200),1)!=make_color_rgb(200,200,200),"the whole body shows the state (fire), a frozen enemy is ice (user 05.12.2026)");
                // window of a connection line: the pair under the mouse; since 08.12.2026 it shows the equation and a short line
                global.active_spells=[{id:103,name:GetSpellData(103).name,type:"active",level:4,cooldown:0,cooldown_timer:0},{id:101,name:GetSpellData(101).name,type:"active",level:2,cooldown:0,cooldown_timer:0}];
                var G={cx:400,cy:300,R:100},pa=mv3_element_pos(G,0),pb=mv3_element_pos(G,2),hit=mv3_element_line_at(G,rx_owned(),(pa[0]+pb[0])*.5,(pa[1]+pb[1])*.5),far=mv3_element_line_at(G,rx_owned(),pa[0]+2,pa[1]);
                ft_check(is_array(hit) && hit[0]==0 && hit[1]==2 && is_undefined(far),"a connection line answers the mouse (not over a circle)");
                // short lines like a collectible card (user 08.12.2026): few words, no hit numbers; the equation is as wide as its parts
                var rx_long="",rx_n=0;for(var ra=0;ra<7;ra++)for(var rb=ra+1;rb<7;rb++){var rP=rx_pair(ra,rb);if(!is_struct(rP))continue;rx_n++;if(string_length(rP.text)>42 || string_pos("Hit",rP.text)>0)rx_long+=rP.name+" ";}
                var eqw=mv3_rx_equation(0,1,0,0,c_black,.85,false);
                ft_check(rx_n==21 && rx_long=="" && eqw>=32+ui_text_w("Dampf",.85),"the 21 reactions have a short line of a few words ("+rx_long+"), the equation measures both symbols and the name");
                global.active_spells=[{id:103,name:GetSpellData(103).name,type:"active",level:1,cooldown:0,cooldown_timer:0}];
                // test room: spawn count in steps of ten (user 05.12.2026)
                ft_check(troom_count_step(1,2)==10 && troom_count_step(10,2)==20 && troom_count_step(100,2)==100 && troom_count_step(100,1)==1 && troom_count_step(10,-1)==1 && troom_count_step(30,-1)==20,"spawn count: 1, 10, 20 ... 100, minus back down");
                // test level-up above the test helpers: a real level-up with its cards (user 05.12.2026)
                var lv0=global.current_level,xp0=global.xp,need0=global.xp_needed,next0=global.next_levelup_time;global.spell_options=[];
                var up=hud_test_levelup(),opened=global.levelup_active && global.game_paused && array_length(global.spell_options)>=2,lr=hud_levelup_rect(),cb=hud_corner().btn;
                global.game_paused=false;global.levelup_active=false;global.spell_options=[];global.current_level=lv0;global.xp=xp0;global.xp_needed=need0;global.next_levelup_time=next0;
                ft_check(up && opened && lr.x+lr.w<cb.x && lr.y==cb.y,"the button left of the test helpers gives a real level-up with cards");
                // test particles below the test buttons (K56): one button per element, a click gives that element's container a charge (K71) and counts for the run
                var PR=hud_particle_rects(),es=element_state(),n0=es.orb_n[4],f0=es.orb_full[4],r0=es.run[4],t0=run_totals().particles,o3=element_orb_count(3),od=es.orbs_done;
                es.orb_full[4]=false;es.orb_n[4]=0;es.orbs_done=0;var gave=hud_test_particles(4),okp=element_orb_count(4)==1 && es.run[4]==r0+HUD_TEST_PARTICLES && run_totals().particles==t0+HUD_TEST_PARTICLES && element_orb_count(3)==o3;
                es.orb_full[4]=f0;es.orb_n[4]=n0;es.run[4]=r0;run_totals().particles=t0;es.orbs_done=od;
                ft_check(gave && okp && array_length(PR)==ELEMENT_COUNT && PR[0].y>cb.y+cb.h && PR[ELEMENT_COUNT-1].x+PR[ELEMENT_COUNT-1].w<=cb.x+cb.w+.5,"seven test particle buttons below the test buttons; one gives its element's container a charge and counts for the run");
                // K71: the orb of an event opens a choice of three elements; the chosen one is a charge of its container
                var c4=element_orb_count(5),cok=element_choice_open(5) && echoice_active() && global.game_paused,E3=echoice_state().els;
                var cd=array_length(E3)==3 && E3[0]==5 && E3[1]!=E3[0] && E3[2]!=E3[0] && E3[2]!=E3[1],cpick=E3[1],cp0=element_orb_count(cpick);
                echoice_take(1);
                ft_check(cok && cd && !echoice_active() && !global.game_paused && element_orb_count(cpick)==cp0+1 && element_orb_count(5)==c4,"an event orb offers three different elements, its own first; the chosen one fills its container");
                es.orb_n[cpick]=cp0;es.orb_full[cpick]=cp0>0;es.drain[cpick]=0;
                // all 21 pairs (the six of wind, earth, light and darkness since K72)
                var pairs=[[0,1],[0,2],[1,2],[0,3],[1,3],[2,3],[0,4],[1,4],[2,4],[0,5],[1,5],[2,5],[0,6],[1,6],[2,6],[3,4],[3,5],[3,6],[4,5],[4,6],[5,6]],ok=0;
                rx_reset();for(var i=0;i<array_length(pairs);i++){var hb=e0.hp+e1.hp;rx_fire(pairs[i][0],pairs[i][1],e0,30);if(array_length(global.rx.labels)>=min(12,i+1))ok++;}
                ft_check(ok==21 && variable_struct_names_count(global.rx.seen)==21,"all 21 reactions go off ("+string(ok)+")");
                // K72: choice ranks 3, 6 and 9 of all 15 forms; the 20 abilities with rows of their own keep them
                var fmn=0,FI=[401,402,403,404,405,406,407,408,409,410,501,502,503,504,505];
                for(var i=0;i<15;i++){var D=fmc_form_defs(FI[i]);if(is_array(D) && array_length(D)==3 && array_length(D[0])==6 && array_length(D[1])==6 && array_length(D[2])==6 && D[0][0]!=D[0][3] && D[2][1]!="")fmn++;}
                ft_check(fmn==15 && is_array(spell_variant_defs(101,true)) && spell_variant_defs(101)==spell_variant_defs(101,true) && is_undefined(spell_variant_defs(601,true)) && spell_variant_defs(601)==fmc_form_defs(401) && fmc_variant_key(601)=="f401" && fmc_variant_key(101)=="101",
                    "every form has choice ranks 3, 6 and 9 with two changes; the 20 abilities with rows of their own keep them, the others take those of their form ("+string(fmn)+")");
                var AS0=global.active_spells;spell_variant_reset();global.active_spells=[{id:601,name:GetSpellData(601).name,type:"active",level:3,cooldown:0,cooldown_timer:0}];
                fmc_set("f401",3,"a");global.fmc_cache_t=-1;var fca=spell_v2_values(601,3).cooldown,ffa=fmc_factor(601,e0);
                fmc_set("f401",3,"b");global.fmc_cache_t=-1;var fcb=spell_v2_values(601,3).cooldown,ffb=fmc_factor(601,e0);
                ft_check(ffa>1.25 && ffb==1 && fcb<fca && fcb<=fca*.8+1 && spell_variant_pick(602,3)=="b","a choice of a form works on its abilities (Wucht hits harder, Schnellfeuer loads faster) and holds for the whole form ("+string(fca)+" -> "+string(fcb)+")");
                // K72: a fusion rises from rank 1 to 9, ranks 3, 6 and 9 are choices
                global.active_spells=[{id:101,name:GetSpellData(101).name,type:"active",level:9,cooldown:0,cooldown_timer:0,fused:103}];
                var FO=fmc_fusion_offers(),fo1=array_length(FO)==1 ? FO[0] : undefined;
                var fr1=is_struct(fo1) && fo1.fkey=="0_2" && fo1.level==1 && !variable_struct_exists(fo1,"variants") && spell_choice_badge(fo1)=="FUSION";
                if(is_struct(fo1))fmc_fusion_take(fo1);FO=fmc_fusion_offers();var fo2=array_length(FO)==1 ? FO[0] : undefined,fr2=is_struct(fo2) && fo2.level==2 && variable_struct_exists(fo2,"variants") && array_length(fo2.variants)==2;
                if(fr2)fmc_fusion_take(fo2.variants[1]);
                ft_check(fr1 && fr2 && fmc_fusion_rank("0_2")==3 && fmc_fus_size("0_2")>1.3 && abs(fmc_fus_factor("0_2")-1.16)<.001 && fmc_fus_gap("0_2")==RX_SPELL_GAP && is_array(fmc_fusion_defs("5_6")),
                    "a fusion rises by level-up cards, 8 % per rank; rank 3 offers two changes and the pick holds (Weite: larger reaction)");
                global.active_spells=AS0;spell_variant_reset();global.fmc_cache_t=-1;
                // forms of Codex (05.12.2026): every sheet imported, the lasting fields carry their form and start with their phase in
                var need=["rx_zuend_feuer","rx_zuend_eis","rx_zuend_blitz","rx_zuend_wind","rx_zuend_erde","rx_zuend_licht","rx_zuend_dunkel","rx_dampf","rx_dampf_an","rx_dampf_aus","rx_magma","rx_schneesturm","rx_gewitterwolke","rx_gewitterwolke_schlag","rx_sonnenfeuer","rx_seelenflamme","rx_seelenflamme_sprung","rx_ueberladung","rx_zerspringen","rx_eissplitter","rx_prisma","rx_richtspruch","rx_leerenriss"],miss="";
                for(var i=0;i<array_length(need);i++)if(tech_sprite(need[i],"k")<0)miss+=need[i]+" ";
                var rf={};for(var i=0;i<array_length(global.spell_fields);i++){var f=global.spell_fields[i];if(variable_struct_exists(f,"rxf") && f.sid==-4)rf[$ f.rxf]=f.next>=RX_HOLD_IO-.001 || f.rxf=="eissplitter";}
                var allf=true,fk=["dampf","magma","schneesturm","gewitterwolke","eissplitter"];for(var i=0;i<array_length(fk);i++)if(!variable_struct_exists(rf,fk[i]) || !rf[$ fk[i]])allf=false;
                var sun=false,soul=false;for(var i=0;i<array_length(global.rx.bodies);i++){var b=global.rx.bodies[i];if(b.key=="rx_sonnenfeuer")sun=true;if(b.key=="rx_seelenflamme" && b.dur<0)soul=true;}
                ft_check(miss=="" && allf && sun && soul && array_length(global.rx.sparks)>0,"reaction forms: all sheets there ("+miss+"), fields with their form wait for their phase in, sun fire and soul flame on the body, heal sparks fly");
                // addendum of Codex (05.12.2026): slanted bolts of the storm cloud, the large ignition, the larger forms of a gift
                var need2=["rx_blitz_0","rx_blitz_1","rx_blitz_2","rx_blitz_3","rx_blitz_4","rx_blitz_5","rx_blitz_6","rx_zuend_gross_feuer","rx_zuend_gross_eis","rx_zuend_gross_blitz","rx_zuend_gross_wind","rx_zuend_gross_erde","rx_zuend_gross_licht","rx_zuend_gross_dunkel",
                    "rx_dampf_gross","rx_dampf_gross_an","rx_dampf_gross_aus","rx_magma_gross","rx_magma_gross_an","rx_magma_gross_aus","rx_schneesturm_gross","rx_schneesturm_gross_an","rx_schneesturm_gross_aus","w3_flamme","w3_ringe","w3_nebel"],miss2="";
                for(var i=0;i<array_length(need2);i++)if(tech_sprite(need2[i],"k")<0)miss2+=need2[i]+" ";
                ft_check(miss2=="","addendum sheets imported: bolts, large ignition, gift forms, pixel effects of level 2 ("+miss2+")");
                // K78: the bolt is a line of fine pixels from the underside of the cloud to the target; it leaves the cloud on the
                // side of the target (at most 50 from its middle), the cloud lights up, each bolt has its damage waiting
                var cf={x:e0.x,y:e0.y-10,age:2},x0=e0.x,y0=e0.y,pn=array_length(global.rx.pending),bn=array_length(global.rx.bolts);
                e0.y=y0+30;var b0=rx_strike(e0,1,cf);e0.y=y0;
                e0.x=x0+150;var b1=rx_strike(e0,1,cf);e0.x=x0-150;var b2=rx_strike(e0,1,cf);e0.x=x0;
                ft_check(is_struct(b0) && b0.h==RX_CLOUD_H-14 && abs(b0.cx-x0)<1 && abs(b0.cy-y0)<1 && abs(b1.cx-(x0+50))<1 && abs(b2.cx-(x0-50))<1 && abs(b1.x-(x0+150))<1 && cf.struck==2
                    && array_length(global.rx.bolts)==bn+3 && array_length(global.rx.pending)==pn+3 && global.rx.pending[pn].kind==2,
                    "bolts of the storm cloud: fine pixels from the underside of the cloud to the target, the cloud lights up, each with its damage waiting ("+(is_struct(b1) ? string(b1.cx-x0)+" "+string(b1.h) : "none")+")");
                global.tech_fx=[];array_resize(global.rx.bolts,bn);array_resize(global.rx.pending,pn);
                // a gift draws the larger form of the same reaction
                global.spell_fields=[];global.rx.duo[$ "0_1"]=true;rx_fire(0,1,e0,30);var gf=false;for(var i=0;i<array_length(global.spell_fields);i++){var f=global.spell_fields[i];if(variable_struct_exists(f,"rxf") && f.rxf=="dampf" && f.rxg && abs(f.radius-87.5)<.01)gf=true;}
                variable_struct_remove(global.rx.duo,"0_1");
                ft_check(gf,"with its gift the steam is 1.25 times as wide and carries the larger drawing");
                // K57 (10.12.2026 evening): a full container goes to an ability through the drag menu: a form takes its element
                // (Geschoss + fire = Feuerball), another element replaces it (one per ability); no fusion through a container
                ft_clear();global.spell_fields=[];rx_reset();global.active_spells=[];global.passive_spells=[];element_reset_run();
                global.game_paused=false;global.levelup_active=false;global.chest_collected=false;
                learn_spell(401);var ge=spell_entry(401),es=element_state();
                ft_check(is_struct(ge) && fm_form_of(401)==401 && array_length(fm_els(401))==0,"a form starts without an element (Geschoss)");
                var pv=fm_preview(ge,0);
                ft_check(pv.id==101 && pv.old==-1 && !pv.fusion,"the preview of fire on the Geschoss shows the Feuerball (its Fassung)");
                es.orb_full[0]=true;es.orb_n[0]=0;
                ft_check(edrag_open(0,false) && edrag_active() && global.game_paused,"a full container opens the drag menu and pauses the run");
                var DL=edrag_layout();
                ft_check(array_length(DL.slots)==6 && DL.slots[0].e==ge && edrag_state().sel==0,"the menu shows the six places, the Geschoss first and chosen");
                ft_check(edrag_link(DL,0) && !edrag_active() && !global.game_paused && spell_entry(101)==ge && ge.form==401 && fm_el(101)==0 && ge.level==1 && !es.orb_full[0],
                    "linked: the entry is the Feuerball now, rank kept, the container empty, the run goes on");
                pv=fm_preview(ge,2);
                ft_check(pv.old==0 && !pv.fusion,"lightning on the Feuerball shows the swap (fire is replaced)");
                ft_check(fm_give(ge,2) && array_length(ge.els)==1 && ge.els[0]==2 && ge.form==401 && !spell_is_fusion(ge.id),"and replaces it: one element per ability, no fusion through a container");
                ft_check(!fm_can_take(ge,2),"the same element again is refused");
                es.orb_full[2]=true;edrag_open(2,false);DL=edrag_layout();var e5=DL.slots[5];
                ft_check(!edrag_link(DL,5) && edrag_active() && es.orb_full[2] && !is_struct(e5.e),"an empty place takes nothing, the menu stays open");
                edrag_close();
                ft_check(!edrag_active() && es.orb_full[2] && !global.game_paused,"closed without a link the container stays full");
                learn_spell(402);global.choice_rng=7;spell_choices_v2("levelup");var anyorb=false;for(var i=0;i<array_length(global.spell_options);i++)if(global.spell_options[i].type=="orb")anyorb=true;
                ft_check(array_length(global.spell_options)>0 && !anyorb,"a level up offers cards only, even with a full container");
                global.game_paused=false;global.levelup_active=false;global.spell_options=[];
                // K58 (10.12.2026 evening): the fusion as before K54, only from two actives of different elements on rank 9
                ft_clear();global.spell_fields=[];rx_reset();global.passive_spells=[];element_reset_run();
                global.active_spells=[{id:101,name:GetSpellData(101).name,type:"active",level:9,cooldown:0,cooldown_timer:0},{id:103,name:GetSpellData(103).name,type:"active",level:9,cooldown:0,cooldown_timer:0}];
                var offs=rx_offers(),fus=undefined;for(var i=0;i<array_length(offs);i++)if(offs[i].type=="fusion")fus=offs[i];
                ft_check(is_struct(fus) && fus.rname=="Ueberladung" && fus.name=="Ueberladung" && spell_choice_badge(fus)=="FUSION","two actives of different elements on rank 9 offer their fusion, by the name of its reaction");
                if(is_struct(fus))rx_take(fus);
                ft_check(array_length(global.active_spells)==1 && array_length(global.rx.fused)==1 && spell_level(103)==9 && fm_el(103)==2,"the fusion frees a place; the partner keeps its rank and its element");
                var FL=spell_fusion_lines(101);
                ft_check(spell_fused_partner(101)==103 && spell_is_fusion(101) && !spell_is_fusion(103) && FL.name=="Ueberladung" && FL.text==rx_pair(0,2).text && FL.ea==0 && FL.eb==2 && string_pos(spell_title(101),FL.origin)>0 && string_pos(spell_title(103),FL.origin)>0,
                    "a fusion is a new ability: name and line of its reaction, its equation, the two old abilities as origin");
                ft_check(!fm_can_take(spell_entry(101),1) && !edrag_ok({e:spell_entry(101)},1),"a fusion takes no element from a container");
                var found=false,again=false,pf=fm_form_of(103);repeat(20){spell_choices_v2("levelup");for(var i=0;i<array_length(global.spell_options);i++){var o=global.spell_options[i];if(o.type=="fusion")found=true;if(o.id==103 || (pf>0 && o.id==pf))again=true;}global.game_paused=false;global.levelup_active=false;}
                global.spell_options=[];
                ft_check(!found,"a fused pair is not offered again");
                ft_check(!again && fm_entry_of_form(pf)==spell_fused_entry(103),"the form of the partner is not offered again in the freed place ("+string(pf)+")");
                var fz=population_spawn_enemy_base(pl.x+120,pl.y);fz.max_hp=50000;fz.hp=fz.max_hp;fz.damage=0;apply_attack_damage(fz,10,pl,103);
                ft_check(variable_instance_exists(fz,"rx_fuse_t") && fz.rx_fuse_t>global.round_seconds,"a hit of the fused partner sets off the reaction of the pair");
                instance_destroy(fz);
                global.active_spells=[{id:101,name:GetSpellData(101).name,type:"active",level:9,cooldown:0,cooldown_timer:0},{id:104,name:GetSpellData(104).name,type:"active",level:9,cooldown:0,cooldown_timer:0}];rx_reset();
                var shown=false;spell_choices_v2("levelup");for(var i=0;i<array_length(global.spell_options);i++)if(global.spell_options[i].type=="fusion")shown=true;global.game_paused=false;global.levelup_active=false;global.spell_options=[];
                ft_check(shown,"a possible fusion is always among the cards of a level-up");
                var g9=spell_entry(101);g9.level=8;offs=rx_offers();var low=false;for(var i=0;i<array_length(offs);i++)if(offs[i].type=="fusion")low=true;g9.level=9;
                ft_check(!low,"below rank 9 nothing fuses");
                global.active_spells=[];global.passive_spells=[];element_reset_run();rx_reset(); // the gift check below measures with an empty build
                // duo: the same reaction hits harder
                global.spell_options=[];ft_clear();rx_reset();var d0=population_spawn_enemy_base(pl.x+80,pl.y);d0.max_hp=50000;d0.hp=d0.max_hp;
                var cc0=pl.crit_chance;pl.crit_chance=0; // a critical first hit would hide the gift (crit x1.6 against gift x1.25)
                rx_fire(0,2,d0,30);var plain=d0.max_hp-d0.hp;d0.hp=d0.max_hp;rx_take({type:"duo",key:"0_2"});rx_fire(0,2,d0,30);var strong=d0.max_hp-d0.hp;pl.crit_chance=cc0;
                ft_check(strong>plain*1.15 && strong<plain*1.4,"a gift makes its reaction a little stronger ("+string(round(plain))+" -> "+string(round(strong))+")");
                var gifts=0,offs2=rx_offers();for(var i=0;i<array_length(offs2);i++)if(offs2[i].type=="duo")gifts++;
                ft_check(gifts==0 && spell_choice_badge({type:"duo"})=="GABE","after one gift no further gift is offered (one per run, user 03.12.2026)");
            }
            if(f==3){ // the fused partner goes on casting (K58)
                ft_clear();rx_reset();global.spell_fields=[];
                global.active_spells=[{id:101,name:GetSpellData(101).name,type:"active",level:9,cooldown:0,cooldown_timer:0,fused:103}];
                array_push(global.rx.fused,{id:103,name:GetSpellData(103).name,type:"active",level:9,cooldown:0,cooldown_timer:0});
                for(var k=0;k<6;k++){var e=population_spawn_enemy_base(pl.x+60+k*20,pl.y);e.max_hp=50000;e.hp=e.max_hp;e.damage=0;}
                global.ft_rx_cast=run_stats_get(103).casts;
            }
            if(f==40){
                ft_check(run_stats_get(103).casts>global.ft_rx_cast,"the partner of a fusion casts on its own clock");
                ft_w3_checks(); // the camera of the 3D level 2 (scripts/world3d)
                ft_clear();global.active_spells=[];rx_reset();global.spell_fields=[];pl.weapon_cooldown=max(pl.weapon_cooldown,90); // no new blow of the hero
            }
            // the guard place comes a second later: a blow the hero had already wound up was released into the next stage and
            // felled two resting escorts (it showed when the abilities stage became shorter, K62)
            if(f==100){dev_cheats().god=false;global.ft_stage=20;global.ft_frame=0;}
            break;
        }
        case 20: { // guard places (scripts/guardians), life of the bosses and elites (07.12.2026); once, not per class
            if(global.ft_class!=0){global.ft_stage=13;global.ft_frame=0;break;}
            var f=global.ft_frame;pl.weapon_cooldown=max(pl.weapon_cooldown,30); // the hero must not wake them by her own blows
            if(f==1) {
                ft_clear();global.active_spells=[];
                var mb=boss_spawn("mini_sentinel");
                ft_check(abs(mb.max_hp-BOSS_HP_FACTOR*4400*global.monster_hp_multiplier*tough_level_factor())<1,"a mini boss has six times its life ("+string(round(mb.max_hp))+")");
                ft_clear();
                ft_check(elite_config().life_seconds==20 && elite_life(1800)>elite_life(660) && elite_life(660)>elite_life(120) && abs(elite_life(2400)-elite_life(1800))<1,"elite life follows the damage per second of its minute, for 20 s");
                var e0=population_spawn_enemy_base(pl.x+400,pl.y+200,"guardian"),e1=population_spawn_enemy_base(pl.x+440,pl.y+200,"scout");elite_make(e0,2,[]);elite_make(e1,3,["shield"]);var L=elite_life(global.round_seconds);
                ft_check(abs(e0.max_hp-L)<1 && abs(e1.max_hp+e1.elite_shield_max-L)<1,"every elite has the same life, whatever enemy it was, its shield included ("+string(round(L))+")");
                instance_destroy(e0);instance_destroy(e1);
                var g=run_progress_spawn_guard(pl.x+320,pl.y);global.ft_guard=g;global.ft_guard_x=g.x;global.ft_guard_y=g.y; // far enough that it still walks at frame 170 (it stops 90 px off)
                var esc=0,rest=0;with(ObjectMonster)if(guardian_of==g){esc++;if(self.dormant)rest++;}
                var kind=guardian_level_kind(),nm=sprite_get_name(g.sprite_index);
                ft_check(g.guardian_kind==kind && g.dormant && g.run_guard && elite_is(g) && array_length(g.elite_traits)==0 && g.elite_ability=="" && string_pos("spr_en_guardian_"+kind+"_idle",nm)==1,"a guard place holds a resting guardian of the level ("+kind+", "+nm+")");
                ft_check(esc==3 && rest==3,"its three escorts rest with it ("+string(rest)+"/"+string(esc)+")");
            }
            var g=global.ft_guard;
            if(f==60) {
                ft_check(instance_exists(g) && g.dormant && g.x==global.ft_guard_x && g.y==global.ft_guard_y && g.guardian_wake_t<0,"a resting guardian stands still and does not attack ("+(instance_exists(g) ? string(g.dormant)+" "+string(g.guardian_wake_t)+" "+string(g.x-global.ft_guard_x)+" "+string(g.y-global.ft_guard_y)+" hp "+string(g.hp-g.rest_hp)+" stun "+string(g.hit_stun)+" slow "+string(g.slow_time)+" shock "+string(g.shock_time)+" burn "+string(g.burn_time) : "gone")+")");
                with(ObjectMonster)if(guardian_of==g){hp-=1;break;} // one blow on an escort
            }
            if(f==64) {
                var awake=0;with(ObjectMonster)if(guardian_of==g && !self.dormant)awake++;
                ft_check(awake==3 && g.dormant && g.guardian_wake_t>0 && string_pos("_awaken_down",sprite_get_name(g.sprite_index))>0,"a blow on one of the group wakes all: the escorts at once, the guardian rises ("+string(awake)+")");
            }
            if(f==125)ft_check(!g.dormant && g.guardian_wake_t<0,"after rising the guardian is awake");
            if(f==170) {
                ft_check(point_distance(g.x,g.y,pl.x,pl.y)<point_distance(global.ft_guard_x,global.ft_guard_y,pl.x,pl.y)-10 && string_pos("_walk_",sprite_get_name(g.sprite_index))>0,"the awake guardian walks to the hero");
                with(ObjectMonster)if(id!=g)instance_destroy();
                var cr=global.enemy_cull,sd=pl.x>room_width/2 ? -1 : 1;g.x=sd>0 ? cr.right+60 : cr.left-60;g.y=pl.y; // out of sight
                g.guardian_post={x:g.x+sd*1000,y:pl.y};global.ft_guard_x=g.guardian_post.x;g.fh_state=undefined;g.skeleton_attacking=false;
            }
            if(f==172) {
                ft_check(g.dormant && g.x==global.ft_guard_x && g.guardian_wake_t<0,"a guardian left far behind stands at its post again, resting, out of sight");
                // the plain blow, stepped here in one frame: nothing else moves either body meanwhile (passives of the
                // earlier stages may push enemies away from the hero)
                g.dormant=false;g.x=pl.x+40;g.y=pl.y;g.fh_cd=99;g.contact_next=0;g.hit_stun=0;g.skeleton_attacking=false;
                pl.contact_burst_until=-1;pl.dodge_timer=0;var st=0,started=false;
                with(g)repeat(40){guardian_step(1/60);if(skeleton_attacking)started=true;if(skeleton_strike)st++;hit_stun=0;}
                ft_check(started && st>0 && g.contact_next>0,"its plain blow (eight frames, contact in the fifth) reaches the hero 40 px away (strike frames "+string(st)+")");
                g.hp=0;
            }
            if(f==175) {
                var rem=false;with(ObjectSkeletonRemains)if(string_pos("spr_en_guardian_",sprite_get_name(sprite_index))==1)rem=true;
                ft_check(!instance_exists(g) && rem,"a fallen guardian plays its death strip");
                ft_clear();with(ObjectSkeletonRemains)instance_destroy();
                var g2=run_progress_spawn_guard(pl.x-300,pl.y);global.ft_guard=g2;with(ObjectMonster)if(guardian_of==g2){hp=0;break;} // one escort felled in one blow
            }
            if(f==178) {
                ft_check(instance_exists(g) && g.guardian_wake_t>=0,"a resting escort felled in one blow wakes its guardian");
                ft_clear();with(ObjectSkeletonRemains)instance_destroy();global.foe_heavy_fx=[];global.ft_stage=21;global.ft_frame=0;
            }
            break;
        }
        case 21: { // map markers and the minimap (scripts/map_markers, user play test 22 and 23, 07.12.2026); once
            var f=global.ft_frame;
            if(f==1) {
                global.map_marker_state=undefined;var M=map_markers();
                ft_check(array_length(M)==0,"a run starts without map markers");
                for(var i=0;i<6;i++)map_marker_add(pl.x+100*i,pl.y);
                M=map_markers();var cols=0;for(var i=0;i<array_length(M);i++)cols|=1<<M[i].col;
                ft_check(array_length(M)==5 && cols==31 && M[0].x==pl.x+100,"five markers at most, each in its own colour; a sixth takes the place of the oldest");
                ft_check(map_marker_remove_near(pl.x+210,pl.y+5,20) && array_length(map_markers())==4 && !map_marker_remove_near(pl.x+210,pl.y,20),"a right click removes the marker under it, only that one");
                // the world map: a left click on the land sets one, a right click removes it, the legend takes none
                global.map_marker_state=undefined;
                if(world_map_open()) {
                    var L=world_map_layout();global.ft_mx=L.ox+L.dw/2;global.ft_my=L.oy+L.dh/2;
                    global.ft_mouse_press=mb_left;world_map_step();var n1=array_length(map_markers());
                    global.ft_mouse_press=mb_right;world_map_step();var n2=array_length(map_markers());
                    global.ft_mx=L.legend.x+20;global.ft_my=L.legend.y+20;global.ft_mouse_press=mb_left;world_map_step();var n3=array_length(map_markers());
                    global.ft_mouse_press=-1;
                    ft_check(n1==1 && n2==0 && n3==0 && world_map_active(),"world map: a left click on the land sets a marker, a right click removes it, the legend takes none ("+string(n1)+string(n2)+string(n3)+")");
                    world_map_close();
                } else ft_check(false,"world map: it opens for the marker test");
                // the minimap
                var G=hud_minimap_geometry();global.ft_mx=hud_gx(G.ox+G.dw/2);global.ft_my=hud_gy(G.oy+G.dh/2); // the map lies on the HUD grid since K55
                global.ft_mouse_press=mb_left;pl.mouse_move_armed=true;hud_minimap_step();
                var M2=map_markers(),ok=array_length(M2)==1 && abs(M2[0].x-map_land_w()/2)<2/G.k && abs(M2[0].y-map_land_h()/2)<2/G.k && !pl.mouse_move_armed;
                global.ft_mouse_press=mb_right;hud_minimap_step();global.ft_mouse_press=-1;
                ft_check(ok && array_length(map_markers())==0,"minimap: a left click sets a marker at that place of the level (the hero does not walk there), a right click removes it");
                // the arrow at the edge of the screen, the level the markers belong to
                var S=map_marker_screen(),t=map_marker_edge((S.l+S.r)/2,(S.t+S.b)/2,1,0,S);
                ft_check(abs((S.l+S.r)/2+t-S.r)<.01,"the arrow of a marker off screen sits on the edge of the free screen");
                var hH=S.hole,hcx=(S.l+S.r)/2,hcy=(S.t+S.b)/2,ha=point_direction(hcx,hcy,S.r,S.t),hdx=lengthdir_x(1,ha),hdy=lengthdir_y(1,ha),ht=map_marker_edge(hcx,hcy,hdx,hdy,S);
                ft_check(!point_in_rectangle(hcx+hdx*(ht-1),hcy+hdy*(ht-1),hH.x0,hH.y0,hH.x1,hH.y1) && ht<point_distance(hcx,hcy,S.r,S.t)-20 && hH.x0<hud_gx(hud_corner().mx),"an arrow towards the corner top right stops before the minimap and its buttons (HUD since K55)");
                map_marker_add(pl.x,pl.y);global.map_marker_state.tag="elsewhere";ft_check(array_length(map_markers())==0,"markers belong to the level they were set in");
                map_marker_add(pl.x+2400,pl.y-700);map_marker_add(pl.x+180,pl.y+60); // one off screen, one on it: for the picture of the HUD
            }
            if(f==4)global.ft_shot="hud-markers";
            if(f==6){global.map_marker_state=undefined;global.ft_stage=22;global.ft_frame=0;}
            break;
        }
        case 22: // K62, the abilities of their own of the forms (scripts/form_<key>), one form per frame; once
            if(global.ft_frame==1){ft_pv_k_check(pl);ft_own_pin(true);ft_flaeche_checks(pl);} // rank-1 geometry from before the balancing (ft_own_pin)
            if(global.ft_frame==2)ft_nova_checks(pl);
            if(global.ft_frame==3)ft_wesen_checks(pl);
            if(global.ft_frame==4)ft_geschoss_checks(pl);
            if(global.ft_frame==5)ft_faecher_checks(pl);
            if(global.ft_frame==6)ft_strahl_checks(pl);
            if(global.ft_frame==7)ft_kette_checks(pl);
            if(global.ft_frame==8)ft_regen_checks(pl);
            if(global.ft_frame==9)ft_wirbel_checks(pl);
            if(global.ft_frame==10)ft_welle_checks(pl);
            if(global.ft_frame==11)ft_aura_checks(pl);
            if(global.ft_frame==12)ft_schild_checks(pl);
            if(global.ft_frame==13)ft_begleiter_checks(pl);
            if(global.ft_frame==14)ft_schritt_checks(pl);
            if(global.ft_frame==15){ft_wall_checks(pl);ft_own_pin(false);global.ft_stage=13;global.ft_frame=0;}
            break;
        case 13: // test helpers of the options tab, then the end of the run
            if(global.ft_frame==1) {
                var ch=dev_cheats();
                ch.god=true;pl.hp=5;pl.dodge_timer=0;
                ft_check(!player_receive_damage(pl,500,"all") && pl.hp==5 && !global.game_over,"test helper: invulnerable blocks a lethal hit");
                ch.god=false;ch.oneshot=true;
                var cd=ft_spawn_dummy(pl.x+300,pl.y);apply_attack_damage(cd,1,pl,0);
                ft_check(!instance_exists(cd) || cd.hp<=0,"test helper: every hit kills");
                ch.oneshot=false;
                var cd2=ft_spawn_dummy(pl.x+300,pl.y);apply_attack_damage(cd2,1,pl,0);
                ft_check(instance_exists(cd2) && cd2.hp>0,"test helper off: a weak hit does not kill");
                ft_clear();
                // HUD button of the test helpers (order 29.11.2026): a click opens the small menu, both switches work on their own
                var cm=hud_cheat_menu(),cmap=hud_corner();
                global.hud_cheat_open=false;global.ft_mx=cm.btn.x+cm.btn.w/2;global.ft_my=cm.btn.y+cm.btn.h/2;global.ft_mouse_press=mb_left;hud_cheat_step();
                ft_check(global.hud_cheat_open && cm.btn.x+cm.btn.w<=display_get_gui_width() && (!cmap.map || (cm.btn.y>=hud_gy(cmap.my+cmap.size) && cm.btn.x>=hud_gx(cmap.mx))) && cm.py+cm.ph<=display_get_gui_height(),"test helpers: the HUD button sits below the minimap and opens its menu");
                cm=hud_cheat_menu();global.ft_mx=cm.px+20;global.ft_my=cm.rows[0].y+10;hud_cheat_step();
                ft_check(dev_cheats().god && !dev_cheats().oneshot,"test helpers: Kein Schaden switches on by itself");
                global.ft_my=cm.rows[1].y+10;hud_cheat_step();
                ft_check(dev_cheats().god && dev_cheats().oneshot,"test helpers: Ein-Treffer-Kill switches on independently");
                global.ft_my=cm.rows[0].y+10;hud_cheat_step();global.ft_my=cm.rows[1].y+10;hud_cheat_step();
                ft_check(!dev_cheats().god && !dev_cheats().oneshot,"test helpers: both switch off again during the run");
                global.ft_mx=40;global.ft_my=40;hud_cheat_step();
                ft_check(!global.hud_cheat_open,"test helpers: a click elsewhere closes the menu");
                global.ft_mouse_press=-1;global.ft_mx=-100;global.ft_my=-100;
                var tp0=global.talent_points,spent0=global.talent_spent;dev_cheat_points(100);
                ft_check(global.talent_points==tp0+100,"test helper: +100 talent points");
                talent_invest("g_stride");dev_cheat_points(-1);
                ft_check(global.talent_points==tp0+spent0 && dev_cheats().points==0 && global.talent_spent==0,"test helper: taking the points back refunds everything and removes the test points ("+string(global.talent_points)+")");
            }
            if(global.ft_frame==120) {
                var acc0=savegame_state().xp;savegame_xp_add(500);
                global.run_lives=1; // three lives since 01.12.2026: the run ends with the death of the last life
                player_receive_damage(pl,500,"all");
                ft_check(global.game_over,"second lethal hit later ends the run");
                var rs=global.run_summary;
                ft_check(is_struct(rs) && rs.reason=="death" && rs.counts && rs.xp1==acc0+500 && rs.xp>=500 && !savegame_state().run_open && savegame_state().runs==1,"the end of the run closes it in the save game and reports what it brought in");
                global.ft_metrics[$ cls+"_particles_peak"]=array_length(global.spell_particles);
            }
            if(global.ft_frame<130)return;
            global.ft_stage=0;global.ft_class++;
            if(global.ft_class>=array_length(global.ft_classes))global.ft_done=true;
            round_end_to_title();break;
    }
}
function ft_gui_capture_begin() {
    if(!variable_global_exists("ft_shot") || global.ft_shot=="")return;
    global.ft_surface=surface_create(display_get_gui_width(),display_get_gui_height());
    surface_set_target(global.ft_surface);draw_clear_alpha(c_black,1);
}
function ft_gui_capture_end() {
    if(!variable_global_exists("ft_shot") || global.ft_shot=="" || !surface_exists(global.ft_surface))return;
    if(string_pos("hud-",global.ft_shot)==1)hud_draw(); // the HUD belongs to another object: draw it into the picture
    surface_reset_target();surface_save(global.ft_surface,"ftcapture-"+global.ft_shot+".png");
    if(string_pos("hud-",global.ft_shot)==1) { // K55: the HUD as a 1080p screen shows it (GUI 1280x720 scaled by 1.5)
        var big=surface_create(1920,1080);surface_set_target(big);draw_clear_alpha(c_black,1);
        matrix_set(matrix_world,matrix_build(0,0,0,0,0,0,1920/display_get_gui_width(),1080/display_get_gui_height(),1));hud_draw();matrix_set(matrix_world,matrix_build_identity());
        surface_reset_target();surface_save(big,"ftcapture-"+global.ft_shot+"-1080.png");surface_free(big);
    }
    draw_surface(global.ft_surface,0,0);surface_free(global.ft_surface);global.ft_shot="";
}
function ft_world_capture() {
    if(!variable_global_exists("ft_world_shot") || global.ft_world_shot=="")return;
    if(surface_exists(application_surface))surface_save(application_surface,"ftcapture-"+global.ft_world_shot+".png");
    global.ft_world_shot="";
}

// 3D level (scripts/world3d): the camera math and the matrices GameMaker draws with agree (orientation, billboard foot)
function ft_w3_checks() {
    var keep=variable_global_exists("w3") ? global.w3 : undefined,kd=variable_global_exists("w3_draw") && global.w3_draw;
    global.w3={on:false,fx:2048,fy:2048,basis:w3_basis(2048,2048),view:w3_view_matrix(2048,2048),pid:matrix_build_identity()};
    var c=w3_project(2048,2048,0);
    ft_check(abs(c[0]-VIEW_W*.5)<.01 && abs(c[1]-VIEW_H*.5)<.01,"w3: the focus point lies in the middle of the picture");
    var worst=0,pts=[[1900,1850],[2300,2200],[2048,2400],[1700,1700]];
    for(var i=0;i<4;i++){var q=w3_project(pts[i][0],pts[i][1],0),g=w3_unproject(q[0],q[1]);worst=max(worst,point_distance(g[0],g[1],pts[i][0],pts[i][1]));}
    ft_check(worst<.5,"w3: ground -> picture -> ground is exact (error "+string(worst)+")");
    var e=w3_project(2148,2048,0),n=w3_project(2048,1948,0);
    ft_check(e[0]>VIEW_W*.5+50 && n[1]<VIEW_H*.5-50,"w3: east is right and north is up in the camera math");
    var s=surface_create(VIEW_W,VIEW_H),ov=matrix_get(matrix_view),op=matrix_get(matrix_projection),ow=matrix_get(matrix_world);
    surface_set_target(s);draw_clear_alpha(c_black,0);
    matrix_set(matrix_view,w3_view_matrix(2048,2048));matrix_set(matrix_projection,matrix_build_identity());
    global.w3_draw=true;
    w3_ground();draw_set_color(c_red);draw_rectangle(2144,1940,2152,1948,false); // a mark on the ground 100 east, 104 north
    w3_up(1950,2200);draw_set_color(c_lime);draw_rectangle(1947,2157,1953,2163,false); // 40 pixels above a foot in the south-west
    draw_set_color(c_white);global.w3_draw=kd;
    matrix_set(matrix_view,ov);matrix_set(matrix_projection,op);matrix_set(matrix_world,ow);surface_reset_target();
    var r=w3_project(2148,1944,w3_floor_z(2048,2048)),u=w3_project(1950,2200,w3_floor_z(1950,2200));
    var pr=surface_getpixel(s,round(r[0]),round(r[1])),pu=surface_getpixel(s,round(u[0]),round(u[1])-40);
    var mx=surface_getpixel(s,round(VIEW_W-r[0]),round(r[1])),my=surface_getpixel(s,round(r[0]),round(VIEW_H-r[1]));
    surface_free(s);
    ft_check(pr==c_red,"w3: a ground mark lands where the camera math puts it (pixel "+string(pr)+", mirrored x "+string(mx)+", mirrored y "+string(my)+")");
    ft_check(pu==c_lime,"w3: a billboard stands upright at its foot, one art pixel per picture pixel (pixel "+string(pu)+")");
    // blending of the pixel layer: true coverage in alpha while it is drawn, GameMaker's own factors everywhere else
    var s2=surface_create(8,8);surface_set_target(s2);draw_clear_alpha(c_black,0);
    global.w3_draw=true;gpu_set_blendmode(bm_normal);var bmi=gpu_get_blendmode_ext_sepalpha();
    draw_set_alpha(.5);draw_set_color(c_black);draw_rectangle(0,0,8,8,false);draw_set_alpha(1);draw_set_color(c_white);
    global.w3_draw=false;gpu_set_blendmode(bm_normal);var bmo=gpu_get_blendmode_ext_sepalpha();
    surface_reset_target();
    var cov=(surface_getpixel_ext(s2,4,4)>>24)&255;surface_free(s2);global.w3_draw=kd;
    ft_check(abs(cov-128)<=2,"w3: a half transparent shadow leaves half coverage on the pixel layer (alpha "+string(cov)+")");
    ft_check(bmi[2]==bm_one && bmi[3]==bm_inv_src_alpha,"w3: normal blending keeps coverage in alpha while the pixel layer is drawn ("+string(bmi)+")");
    ft_check(bmo[0]==bm_src_alpha && bmo[1]==bm_inv_src_alpha && bmo[2]!=bm_one,"w3: outside the pixel layer blending is GameMaker's own ("+string(bmo)+")");
    global.w3=keep;
}
/// K62, package Flaeche (scripts/form_flaeche): the seven abilities of the form, each with what its text promises. The
/// simulation is stepped by hand (fm_step); the steps of the enemies do not run in between, so a death is reported the
/// way their step reports it (spell_event_kill).
function ft_flaeche_checks(_pl) {
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,s=ft_free_spot(220),sx=s[0],sy=s[1];
    _pl.crit_chance=0;
    var cast=function(_el,_t){ // a fresh Flaeche of element _el (-1 the Dornenfeld) at enemy _t; returns its effect
        fm_reset();global.active_spells=[];learn_spell(407);var en=spell_entry(407);if(_el>=0)fm_give(en,_el);en.cooldown_timer=0;
        ObjectPlayer.crit_chance=0; // learning applies the passives again: the hero's chance for a critical hit is back
        return cast_spell(en,_t) ? fm_state().fx[0] : undefined;};
    var run=function(_sec){ObjectPlayer.crit_chance=0;repeat(round(_sec/.05)){global.round_seconds+=.05;fm_step(.05);}};
    // --- catalogue, entry, card
    var FA=[660,661,662,663,664,118,666],okf=true;for(var i=0;i<7;i++)if(fm_fassung(407,i)!=FA[i])okf=false;
    ft_check(okf && fm_own(660) && fm_own(666) && !fm_own(407) && !fm_own(118) && is_undefined(GetSpellData(122)) && is_undefined(GetSpellData(665)) && spell_title(407)=="Dornenfeld" && spell_title(663)=="Windkaefig",
        "Flaeche: every element has an ability of its own (Sonnenurteil stays for light), Glutspur is gone");
    ft_clear();fm_reset();global.active_spells=[];global.passive_spells=[];
    learn_spell(407);learn_spell(407);var e=spell_entry(407),pv=fm_preview(e,1);
    ft_check(is_struct(e) && pv.id==661 && pv.name=="Winterkreis" && fm_give(e,0) && e.id==660 && e.name==GetSpellData(660).name && e.level==2 && fm_el(660)==0 && spell_entry(660)==e && fm_give(e,1) && e.id==661 && fm_el(661)==1,
        "Flaeche: an element turns the Dornenfeld into its ability (rank kept), another element into the next one");
    var saw=false,again=false;global.choice_rng=11;
    repeat(40){spell_choices_v2("levelup");for(var i=0;i<array_length(global.spell_options);i++){var o=global.spell_options[i];if(o.id==661)saw=true;if(o.id==407)again=true;}global.game_paused=false;global.levelup_active=false;}
    global.spell_options=[];
    ft_check(saw && !again && learn_spell(661) && e.level==3,"Flaeche: a level up offers the next rank of the ability the entry has become, never the form again");
    var ic0=spell_icon_source(407,-1),ic1=spell_icon_source(662),vt=spell_values_text(662,1);
    ft_check(is_array(ic0) && is_array(ic1) && ic0[1]==0 && ic1[1]==3 && string_pos("Wirkdauer",vt)>0 && string_pos("Element ",vt)==0,"Flaeche: an own ability shows the icon of its element and its own numbers, not the shared element line");
    // --- Dornenfeld
    ft_clear();var a=ft_spawn_dummy(sx,sy),b=ft_spawn_dummy(sx+50,sy),c=ft_spawn_dummy(sx+200,sy),f=cast(-1,a);
    run(.15);var d1=99999-a.hp;run(3.2);
    ft_check(is_struct(f) && f.mode==-1 && d1>0 && 99999-a.hp==6*d1 && b.hp==a.hp && c.hp==99999 && array_length(fm_state().fx)==0 && a.rx_el==-1,
        "Dornenfeld: six hits in three seconds for everyone inside, none outside, no element ("+string(d1)+", "+string(99999-a.hp)+")");
    // --- Flaechenbrand
    ft_clear();a=ft_spawn_dummy(sx,sy);f=cast(0,a);var r0=f.r,w=ft_spawn_dummy(sx+round(r0*.8),sy);w.hp=1;w.max_hp=1;b=ft_spawn_dummy(w.x,sy);run(.15);
    ft_check(f.mode==0 && w.hp<=0 && a.burn_time>0 && a.burn_spell_id==660 && a.rx_el==0,"Flaechenbrand: the fire hits, sets its enemies alight and marks them with fire");
    var wx=w.x;spell_event_kill(w);instance_destroy(w);var F=fm_state().fx;
    ft_check(array_length(F)==2 && F[1].gen==1 && abs(F[1].r-r0*.7)<.01 && F[1].x==wx,"Flaechenbrand: who dies in the fire leaves a new, smaller fire at that place");
    var hits=0,last=b.hp;repeat(40){global.round_seconds+=.05;fm_step(.05);if(b.hp<last){hits++;last=b.hp;}} // b stands in both fires
    ft_check(hits>=3 && hits<=4,"Flaechenbrand: overlapping fires burn as one, one hit per half second ("+string(hits)+" in two seconds)");
    var w2=ft_spawn_dummy(sx+r0+14,sy);spell_event_kill(w2);instance_destroy(w2); // inside the new fire only
    var w3=ft_spawn_dummy(sx+r0*1.5+14,sy);spell_event_kill(w3);instance_destroy(w3); // inside the third fire only
    F=fm_state().fx;
    ft_check(array_length(F)==3 && F[2].gen==2 && abs(F[2].r-r0*.49)<.01,"Flaechenbrand: a new fire spreads once more, then the blaze ends ("+string(array_length(F))+" fires)");
    ft_clear();a=ft_spawn_dummy(sx,sy);f=cast(0,a);run(.1);
    for(var i=0;i<12;i++){var wk=ft_spawn_dummy(sx+lengthdir_x(f.r*.9,i*30),sy+lengthdir_y(f.r*.9,i*30));spell_event_kill(wk);instance_destroy(wk);}
    ft_check(f.kids==8 && array_length(fm_state().fx)==9,"Flaechenbrand: at most eight new fires per cast ("+string(f.kids)+")");
    // --- Winterkreis
    ft_clear();a=ft_spawn_dummy(sx,sy);b=ft_spawn_dummy(sx+70,sy);f=cast(1,a);run(.7);var bh=99999-b.hp;
    ft_check(f.mode==1 && bh>0 && b.slow_time>0 && b.slow_factor==.6 && a.hp==99999 && b.rx_el==1,"Winterkreis: the frost comes from the rim: the outer enemy is hit and slowed, the one in the middle not yet");
    run(f.hold-.7+.1);
    ft_check(f.done && a.hp<99999 && a.elem_frozen_until>global.round_seconds+1.5 && a.hit_stun>=1.9 && a.elem_freeze_lock>a.elem_frozen_until && 99999-b.hp>bh*4,
        "Winterkreis: as the circle closes everyone inside is hit hard and frozen ("+string(bh)+", "+string(99999-b.hp)+")");
    // --- Spannungsfeld
    ft_clear();a=ft_spawn_dummy(sx,sy);f=cast(2,a);run(.15);var one=99999-a.hp;
    ft_clear();var Q=[];for(var i=0;i<6;i++)array_push(Q,ft_spawn_dummy(sx+lengthdir_x(40,i*60),sy+lengthdir_y(40,i*60)));f=cast(2,Q[0]);run(.15);var six=99999-Q[0].hp;
    ft_check(f.mode==2 && one>0 && six>=one*4 && six<=one*5+2 && 99999-Q[4].hp==six && Q[3].shock_time>0 && array_length(f.arcs)==6 && Q[1].rx_el==2,
        "Spannungsfeld: the more enemies stand in it, the more damage for each, up to five times ("+string(one)+" alone, "+string(six)+" among six; "+string(99999-Q[4].hp)+" shock "+string(Q[3].shock_time)+" arcs "+string(array_length(f.arcs))+" el "+string(Q[1].rx_el)+")");
    // --- Windkaefig
    ft_clear();a=ft_spawn_dummy(sx,sy);b=ft_spawn_dummy(sx+130,sy);f=cast(3,a);var rr=f.r;run(.05);
    a.x=sx+rr+5;b.x=sx+rr-30;var ah=a.hp;run(.05);
    ft_check(f.mode==3 && abs(a.x-(sx+rr-8))<.01 && abs(b.x-(sx+rr+8))<.01,"Windkaefig: who was inside cannot leave, who was outside cannot enter ("+string(a.x-sx)+", "+string(b.x-sx)+")");
    var c2=ft_spawn_dummy(sx+20,sy);run(.5);
    ft_check(a.hp<ah && b.hp<99999 && c2.hp==99999 && a.rx_el==3,"Windkaefig: who touches the wall is hit, who stays away from it is not");
    run(f.dur);a.x=sx+rr+40;run(.1);
    ft_check(array_length(fm_state().fx)==0 && abs(a.x-(sx+rr+40))<.01,"Windkaefig: when the wind is gone the way is free again");
    // --- Treibsand
    ft_clear();a=ft_spawn_dummy(sx+30,sy);b=ft_spawn_dummy(sx+220,sy);f=cast(4,a);run(.05);a.x+=10;b.x+=10;run(.05);
    ft_check(f.mode==4 && abs(a.x-(sx+33))<.01 && abs(b.x-(sx+230))<.01 && a.slow_time<=0 && array_length(f.sunk)==1,"Treibsand: who stands in the sand keeps a third of every step, without the mark of frost ("+string(a.x-sx)+")");
    run(2.5);var mid=a.hp;run(f.hold-2.6+.1);
    ft_check(mid==99999 && f.done && a.hp<99999 && a.hit_stun>=.5 && a.rx_el==4 && b.hp==99999,"Treibsand: no damage while it holds, then the sand closes with one heavy blow that staggers ("+string(99999-a.hp)+")");
    // --- Abgrund
    ft_clear();a=ft_spawn_dummy(sx,sy);f=cast(6,a);var weak=f.dmg*1.5;w=ft_spawn_dummy(sx+30,sy);w.hp=weak;w.max_hp=weak;
    var el=ft_spawn_dummy(sx-30,sy);elite_force(el,[]);el.max_hp=99999;el.hp=weak;
    run(.5);
    ft_check(f.mode==6 && abs(f.r0*.6+6-f.r)<.01 && f.eaten==1 && w.hp<=0 && el.hp>0 && el.x==sx-30 && a.hp<99999 && !variable_instance_exists(a,"fm_pit") && a.rx_el==6,
        "Abgrund: a weak normal enemy is swallowed and the pit grows; an elite and a strong enemy only take its damage ("+string(f.eaten)+", "+string(f.r)+")");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;apply_passives(_pl);
}
/// K62 test helpers of the abilities of their own: a fresh entry of form _form with element _el (-1 none), cast at _t;
/// returns its newest effect. ft_own_run steps the forms by hand (the steps of the enemies do not run in between).
function ft_own_cast(_form,_el,_t) {
    fm_reset();global.active_spells=[];learn_spell(_form);var en=spell_entry(_form);if(_el>=0)fm_give(en,_el);en.cooldown_timer=0;
    ObjectPlayer.crit_chance=0; // learning applies the passives again: the hero's chance for a critical hit is back
    if(!cast_spell(en,_t))return undefined;
    var F=fm_state().fx;return array_length(F)>0 ? F[array_length(F)-1] : undefined;
}
/// A spot of the 3D level with a free lane of _len px to the right of it (_pad px to both sides), searched in rings
/// round the start: checks that push, roll or carry things need open ground (the floor plan has walls and pillars).
function ft_free_lane(_len,_pad) {
    var s=w3_level().start;
    for(var d=0;d<2400;d+=48)for(var a=0;a<360;a+=30){var xx=s[0]+lengthdir_x(d,a),yy=s[1]+lengthdir_y(d,a),ok=true;
        for(var k=-16;k<=_len;k+=16)if(scenery_point_blocked(xx+k,yy-6,_pad)){ok=false;break;}
        if(ok)return [xx,yy];}
    return [s[0],s[1]];
}
function ft_own_run(_sec) {ObjectPlayer.crit_chance=0;repeat(round(_sec/.05)){global.round_seconds+=.05;fm_step(.05);}}
/// The rules checks of the forms (K62, ft_*_checks) place their enemies for the reach, radius and jumps of rank 1 as
/// they were before the balancing of 15.12.2026. _on pins those numbers on each form and its own abilities (6xx; the
/// older Fassungen keep theirs), false gives the catalog's back: the checks test the rules, balancing moves the numbers.
/// The damage factors of the passives (`pv_k`, bot bench of 16.12.2026) are pinned to 1 the same way (ft_pv_k_check tests them).
function ft_own_pin(_on) {
    static ref={f401:{target_range:480},f402:{target_range:300},f403:{explosion_radius:8},f404:{chain_range:170,chain_base:3},f405:{explosion_radius:140},
        f406:{explosion_radius:40,radius_per_level:1,target_range:360},f407:{explosion_radius:80,radius_per_level:2},f408:{explosion_radius:70,radius_per_level:2},f410:{explosion_radius:200,radius_per_level:6}};
    static kept=[];
    global.fmc_rules_test=_on; // K72: the choice ranks of the forms stay out of these rule checks (form_choices, fmc_flags)
    if(!_on){for(var i=array_length(kept)-1;i>=0;i--){var k=kept[i],dk=k[0];dk[$ k[1]]=k[2];}kept=[];return;}
    for(var fm=401;fm<=410;fm++){var key="f"+string(fm);if(!variable_struct_exists(ref,key))continue;var R=ref[$ key],names=variable_struct_get_names(R),ids=[fm];
        for(var el=0;el<7;el++){var s=fm_fassung(fm,el);if(s>=600)array_push(ids,s);}
        for(var j=0;j<array_length(ids);j++){var d=GetSpellData(ids[j]);for(var n=0;n<array_length(names);n++){array_push(kept,[d,names[n],d[$ names[n]]]);d[$ names[n]]=R[$ names[n]];}}}
    var all_d=spell_catalog();for(var i=0;i<array_length(all_d);i++)if(variable_struct_exists(all_d[i],"pv_k")){array_push(kept,[all_d[i],"pv_k",all_d[i].pv_k]);all_d[i].pv_k=1;}
}
/// Bot bench of 16.12.2026: a passive form strikes with the factor `pv_k` of the ability carried in it (fm_pv_k), an older
/// Fassung with its own in pv3_values (pv3_k). Ratios only: the factors themselves are balancing.
function ft_pv_k_check(_pl) {
    var keep_p=global.passive_spells,keep_c=_pl.crit_chance,ks=ft_pvk(501),ke=ft_pvk(702);
    ft_own_carry(501,-1);var d0=fm_pv_values(501,5).damage,k0=fm_pv_k(501);ft_own_carry(501,2);var d2=fm_pv_values(501,5).damage,k2=fm_pv_k(501);
    var b3=spell_variant_pv3(305,pv3_values_base(305,3)),v3=pv3_values(305,3),old=!variable_struct_exists(b3,"damage") || v3.damage==round(b3.damage*ft_pvk(305));
    fm_reset();global.passive_spells=keep_p;_pl.crit_chance=keep_c;apply_passives(_pl);
    ft_check(k0==ks && k2==ke && abs(d2-d0*ke/ks)<=ke/ks+1 && old,"passives: a form strikes with the factor of the ability carried in it, an older one with its own (Stahlkreis "+string(d0)+", Elmsfeuer "+string(d2)+", factors "+string([ks,ke])+")");
}
/// Test room list (user 16.12.2026, scripts/test_room troom_list_*): the 120 numbers, a click, drags onto the places of
/// the bar (also refused and into a gap), the same form, the rank, A/B, scrolling, key L, the button; the hero stays.
/// _k: frame 1-22 of the sequence; mouse input as the menu checks give it (press, hold, pointer in GUI pixels).
function ft_tr_list(_k,_pl,_cls) {
    var L=troom().list,G=troom_list_layout(),Bk=troom_book();
    switch(_k) {
        case 1: {
            var na=0,uniq=true,first=true,walk=true,F=troom_book_first(),seen={};
            for(var i=0;i<array_length(Bk);i++){var d=GetSpellData(Bk[i]);if(!is_struct(d) || variable_struct_exists(seen,string(Bk[i])))uniq=false;else if(d.type==1)na++;seen[$ string(Bk[i])]=true;}
            for(var i=0;i<20;i++)if(Bk[i]!=F[i])first=false;
            for(var ff=0;ff<15;ff++){var form=ff<10 ? 401+ff : 491+ff;if(troom_book_no(form)==0)walk=false;for(var el=0;el<7;el++)if(troom_book_no(fm_fassung(form,el))==0)walk=false;}
            ft_check(array_length(Bk)==120 && uniq && na==80 && first && walk && troom_book_no(630)==1 && troom_no_text(7)=="007","test room list: all 120 abilities with Codex' numbers 001-120 (80 active, 40 passive)");
            troom_list_clear();L.rank=1;L.scroll=0;
            // an active one, an active one of another form with a second Fassung of that form, a passive one
            var ia=-1,ib=-1,ic=-1,ip=-1;
            for(var i=0;i<120;i++){var a=GetSpellData(Bk[i]).type==1;if(a && ia<0)ia=i;else if(a && ib<0 && fm_form_of(Bk[i])!=fm_form_of(Bk[ia]))ib=i;if(!a && ip<0)ip=i;}
            for(var i=0;i<120;i++)if(i!=ib && fm_form_of(Bk[i])==fm_form_of(Bk[ib]))ic=i;
            global.ft_tl={ia:ia,ib:ib,ic:ic,ip:ip,x:_pl.x,y:_pl.y};
            var r=ft_tr_row(ia);global.ft_mx=r[0];global.ft_my=r[1];global.ft_mouse_press=mb_left;global.ft_mouse_hold=-1; // a click
            break;}
        case 3: {
            var S=global.ft_tl,A=global.active_spells,e=array_length(A)>0 ? A[0] : undefined;
            ft_check(is_struct(e) && e.id==Bk[S.ia] && e.level==1 && variable_struct_exists(e,"form") && variable_struct_exists(e,"els") && L.sel.g==0 && L.sel.i==0,"test room list: a click puts the ability on place 1 as the game makes it (form and element)");
            var r=ft_tr_row(S.ib);global.ft_mx=r[0];global.ft_my=r[1];global.ft_mouse_press=mb_left;global.ft_mouse_hold=mb_left; // a drag ...
            break;}
        case 4: {var q=ft_tr_slot(0,1);global.ft_mx=q[0];global.ft_my=q[1];if(_cls=="Sword")global.ft_shot="hud-test-room-list-"+_cls;break;} // ... to place 2
        case 5: {ft_check(L.mode=="drag","test room list: a move to the right carries the ability");global.ft_mouse_hold=-1;break;}
        case 6: {
            var S=global.ft_tl,A=global.active_spells;
            ft_check(array_length(A)==2 && A[1].id==Bk[S.ib] && A[0].id==Bk[S.ia] && L.sel.i==1,"test room list: dragged onto place 2 it lies there, place 1 keeps its ability");
            ft_check(abs(_pl.x-S.x)<1 && abs(_pl.y-S.y)<1,"test room list: the hero does not walk while clicking and dragging on the list");
            global.ft_mx=G.rank.x+G.rank.cw*8.5;global.ft_my=G.rank.y+G.rank.h/2;global.ft_mouse_press=mb_left; // rank 9 for the chosen place 2
            break;}
        case 7: {
            var A=global.active_spells;
            ft_check(A[1].level==9 && A[0].level==1,"test room list: the rank acts at once on the chosen place only ("+string(A[0].level)+", "+string(A[1].level)+")");
            var q=ft_tr_slot(0,0);global.ft_mx=q[0];global.ft_my=q[1];global.ft_mouse_press=mb_left; // a click on place 1 chooses it
            break;}
        case 8: {
            ft_check(L.sel.g==0 && L.sel.i==0,"test room list: a click on a place of the bar chooses it for the rank");
            var r=ft_tr_row(global.ft_tl.ip);global.ft_mx=r[0];global.ft_my=r[1];global.ft_mouse_press=mb_left;global.ft_mouse_hold=mb_left; // a passive one ...
            break;}
        case 9: {ft_check(L.rank==1,"test room list: the rank follows the chosen place");var q=ft_tr_slot(0,2);global.ft_mx=q[0];global.ft_my=q[1];break;} // ... onto an active place
        case 10: {global.ft_mouse_hold=-1;break;}
        case 11: {
            ft_check(array_length(global.active_spells)==2 && array_length(global.passive_spells)==0 && string_pos("Passive",troom().note)>0,"test room list: a passive ability is refused on an active place");
            var r=ft_tr_row(global.ft_tl.ip);global.ft_mx=r[0];global.ft_my=r[1];global.ft_mouse_press=mb_left;global.ft_mouse_hold=mb_left;
            break;}
        case 12: {var q=ft_tr_slot(1,2);global.ft_mx=q[0];global.ft_my=q[1];break;} // passive place 3 while 1 and 2 are empty
        case 13: {global.ft_mouse_hold=-1;break;}
        case 14: {
            var P=global.passive_spells;
            ft_check(array_length(P)==1 && P[0].id==Bk[global.ft_tl.ip] && string_pos("Luecken",troom().note)>0,"test room list: onto an empty place 3 it goes to the first free place, with a note");
            var r=ft_tr_row(global.ft_tl.ic);global.ft_mx=r[0];global.ft_my=r[1];global.ft_mouse_press=mb_left;global.ft_mouse_hold=-1; // the same form as place 2
            break;}
        case 16: {
            var A=global.active_spells;
            ft_check(array_length(A)==1 && A[0].id==Bk[global.ft_tl.ic] && string_pos("genommen",troom().note)>0,"test room list: a second Fassung of a form takes the first one off its place");
            var iv=-1;for(var i=0;i<120;i++)if(iv<0 && GetSpellData(Bk[i]).type==1 && is_array(spell_variant_defs(Bk[i])))iv=i;
            var ok=iv>=0;global.ft_tl.iv=iv;
            if(ok){troom_list_put(Bk[iv],0);var nb=array_length(troom_list_buttons(G));troom_list_variant(6);var b6=spell_variant_pick(Bk[iv],6)=="b" && spell_variant_pick(Bk[iv],3)!="b";
                troom_list_put(Bk[iv],0);ok=nb==5 && b6 && spell_variant_pick(Bk[iv],6)=="a" && troom_list_picks(Bk[iv])=="AAA";}
            ft_check(ok,"test room list: A/B switches a choice rank, a new ability starts at A");
            L.scroll=0;troom_list_scroll(5*G.rh);var f5=troom_list_first();troom_list_scroll(99999);
            ft_check(f5==5 && troom_list_first()==120-G.vis,"test room list: scrolls by rows and stops at the last one");
            L.scroll=0;global.ft_tl.n=array_length(global.active_spells);
            global.ft_mx=G.x+120;global.ft_my=G.top+6*G.rh+G.rh/2;global.ft_mouse_press=mb_left;global.ft_mouse_hold=mb_left; // a drag upwards ...
            break;}
        case 17: {global.ft_my-=3*G.rh;break;}
        case 19: {
            ft_check(troom_list_first()==3 && L.mode=="scroll","test room list: dragging up scrolls ("+string(troom_list_first())+" rows)");
            global.ft_mouse_hold=-1;global.ft_press_key=ord("L");
            break;}
        case 20: {
            ft_check(!L.show && !troom_list_hit(G.x+20,G.top+20) && array_length(global.active_spells)==global.ft_tl.n,"test room list: key L hides the list, the scroll put nothing on a place");
            global.ft_press_key=ord("L");
            break;}
        case 21: {ft_check(L.show,"test room list: key L shows it again");global.ft_mx=G.clear.x+G.clear.w/2;global.ft_my=G.clear.y+G.clear.h/2;global.ft_mouse_press=mb_left;break;}
        case 22: {
            ft_check(array_length(global.active_spells)==0 && array_length(global.passive_spells)==0,"test room list: Plaetze leeren empties all six places");
            global.ft_mx=-100;global.ft_my=-100;
            var iv=global.ft_tl.iv;if(iv<0 || _cls!="Sword")break; // a picture of a chosen ability with choice ranks, a passive one beside it
            troom_list_put(Bk[global.ft_tl.ip],0);troom_list_put(Bk[iv],0);troom_list_rank(9);troom_list_variant(6);ft_tr_row(max(0,iv-3));
            global.ft_shot="hud-test-room-list-chosen-"+_cls;
            break;}
    }
}
/// Test room list: scrolls row _i into view (as the top row) and gives its centre in GUI pixels.
function ft_tr_row(_i) {var L=troom().list,G=troom_list_layout();L.scroll=0;troom_list_scroll(_i*G.rh);var k=_i-troom_list_first();return [G.x+120,G.top+k*G.rh+G.rh/2];}
/// Centre of place _i of group _g (0 active, 1 passive) of the bar in GUI pixels.
function ft_tr_slot(_g,_i) {var S=troom_slots_gui();for(var k=0;k<array_length(S);k++)if(S[k].g==_g && S[k].i==_i)return [S[k].x+S[k].s/2,S[k].y+S[k].s/2];return [-100,-100];}
function ft_pvk(_sid) {var d=GetSpellData(_sid);return is_struct(d) && variable_struct_exists(d,"pv_k") ? d.pv_k : 1;}
/// K62, form Nova (scripts/form_nova): catalogue and card, then what each of the seven abilities does.
function ft_nova_checks(_pl) {
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_nova_cfg();
    _pl.crit_chance=0;
    var FA=[640,104,642,643,644,645,646],okf=true;for(var i=0;i<7;i++)if(fm_fassung(405,i)!=FA[i])okf=false;
    var ic=spell_icon_source(642),vt=spell_values_text(644,1);
    ft_check(okf && fm_own(640) && fm_own(646) && !fm_own(405) && !fm_own(104) && spell_title(405)=="Klingenkranz" && spell_title(643)=="Karussell" && is_array(ic) && ic[1]==3 && string_pos("Drei Ringe",vt)>0,
        "Nova: every element has an ability of its own (Frostnova stays for ice), with its icon and its numbers");
    // --- Klingenkranz
    ft_clear();var a=ft_spawn_dummy(hx+60,hy),b=ft_spawn_dummy(hx+400,hy),f=ft_own_cast(405,-1,a);
    ft_own_run(.6);var d1=99999-a.hp;
    ft_check(is_struct(f) && f.mode==-1 && d1>0 && b.hp==99999 && a.rx_el==-1 && array_length(fm_state().fx)==0,"Klingenkranz: the ring hits everyone in the circle once, no element ("+string(d1)+")");
    // --- Feuerrad
    ft_clear();a=ft_spawn_dummy(hx+70,hy);b=ft_spawn_dummy(hx+400,hy);f=ft_own_cast(405,0,a);
    var hits=0,last=a.hp;repeat(round((C.wheel_turn+.3)/.05)){ft_own_run(.05);if(a.hp<last){hits++;last=a.hp;}}
    ft_check(f.mode==0 && hits>=7 && hits<=9 && a.burn_time>0 && a.burn_spell_id==640 && a.rx_el==0 && b.hp==99999 && array_length(fm_state().fx)==0,
        "Feuerrad: the eight spokes sweep an enemy one after the other, each one hits and burns ("+string(hits)+" hits, "+string(99999-a.hp)+")");
    // --- Blitzkaefig
    ft_clear();a=ft_spawn_dummy(hx+10,hy);f=ft_own_cast(405,2,a);b=ft_spawn_dummy(hx+f.cr,hy);var c=ft_spawn_dummy(hx+f.cr+60,hy);ft_own_run(.05);var b0=b.hp==99999;ft_own_run(.3);var bh=99999-b.hp;
    ft_check(f.mode==2 && abs(f.cr-f.r*C.cage_r)<.01 && b0 && bh>0 && b.hit_stun>=C.cage_stun && b.knock_vx>0 && b.shock_time>0 && c.hp==99999 && b.rx_el==2
        && a.hp<99999 && abs(point_distance(hx,hy,a.x,a.y)-f.cr)<1,
        "Blitzkaefig: the ring runs out and sweeps who stood inside along; who touches it is hit, stunned and thrown outward; outside nothing happens ("+string(bh)+", "+string(a.x-hx)+")");
    b.knock_vx=0;ft_own_run(.6);var same=99999-b.hp==bh && b.knock_vx>0;ft_own_run(.3);
    ft_check(same && 99999-b.hp==2*bh,"Blitzkaefig: the ring throws an enemy back at every touch but hits it again only after a while ("+string(99999-b.hp)+")");
    _pl.x+=40;ft_own_run(.05);var moved=f.x==_pl.x;_pl.x=hx;ft_own_run(C.cage_s);
    ft_check(moved && array_length(fm_state().fx)==0,"Blitzkaefig: the ring walks with the hero and ends after three seconds");
    // --- Karussell
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+400,hy);f=ft_own_cast(405,3,a);ft_own_run(.4);var g1=99999-a.hp;
    ft_check(f.mode==3 && g1>0 && array_length(f.held)==1 && a.hit_stun>0 && b.hp==99999 && a.rx_el==3,"Karussell: the ring hits and grabs the enemies it passes ("+string(g1)+")");
    ft_own_run(.6);var da=point_distance(hx,hy,a.x,a.y),aa=point_direction(hx,hy,a.x,a.y);
    ft_check(abs(da-f.cr)<6 && abs(angle_difference(aa,0))>60,"Karussell: the grabbed ride on its ring round the hero ("+string(da)+", "+string(aa)+")");
    ft_own_run(f.dur-1+.1);
    ft_check(99999-a.hp>g1*2 && point_distance(0,0,a.knock_vx,a.knock_vy)>C.car_throw-1 && array_length(fm_state().fx)==0,"Karussell: at the end they are hit again and fly away ("+string(99999-a.hp)+")");
    // --- Dreibeben
    ft_clear();a=ft_spawn_dummy(hx+10,hy);f=ft_own_cast(405,4,a);var rq=f.r;a.x=hx+rq*.3;b=ft_spawn_dummy(hx+rq*.6,hy);c=ft_spawn_dummy(hx+rq,hy);var far=ft_spawn_dummy(hx+rq*1.2+40,hy);
    ft_own_run(.4);var q1=99999-a.hp,ok1=q1>0 && b.hp==99999 && c.hp==99999;
    ft_own_run(.5);var q2=99999-b.hp,ok2=q2>q1 && c.hp==99999 && 99999-a.hp==q1;
    ft_own_run(.5);var q3=99999-c.hp;
    ft_check(f.mode==4 && ok1 && ok2 && q3>q2 && c.hit_stun>=C.quake_stagger && far.hp==99999 && 99999-b.hp==q2 && c.rx_el==4,
        "Dreibeben: three bands break one after the other, each farther out and heavier; the third staggers ("+string(q1)+", "+string(q2)+", "+string(q3)+")");
    // --- Strahlenkranz
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx-60,hy);c=ft_spawn_dummy(hx+60,hy+24);f=ft_own_cast(405,5,a);ft_own_run(.4);
    var marked=array_length(f.marks)==3 && a.hp==99999 && b.hp==99999;
    ft_own_run(.3);var first=a.hp<99999 && b.hp==99999;
    ft_own_run(.8);var sa=99999-a.hp,sb=99999-b.hp,sn=99999-c.hp;
    ft_check(f.mode==5 && marked && first && sb>0 && sa>sb && sn==sa && a.rx_el==5 && array_length(fm_state().fx)==0,
        "Strahlenkranz: the ring only marks; then the strikes fall in turn and reach a little round their target ("+string(sb)+" alone, "+string(sa)+" side by side)");
    // --- Seelensog
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx-60,hy);f=ft_own_cast(405,6,a);_pl.hp=max(1,_pl.max_hp-5);var h0=_pl.hp;ft_own_run(.2);var ds=99999-a.hp;
    var took=ds>0 && 99999-b.hp==ds && array_length(f.souls)==2 && a.rx_el==6;
    ft_own_run(1.7);
    ft_check(f.mode==6 && took && abs(_pl.hp-(h0+2*C.soul_heal))<.01 && array_length(fm_state().fx)==0,"Seelensog: the ring takes life from everyone, the soul lights fly back and heal the hero ("+string(ds)+", "+string(_pl.hp-h0)+")");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;apply_passives(_pl);
}
/// K62, form Beschwoerung (scripts/form_beschwoerung): catalogue and card, then what each of the eight creatures does.
function ft_wesen_checks(_pl) {
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_wesen_cfg();
    _pl.crit_chance=0;
    var okf=true;for(var i=0;i<7;i++)if(fm_fassung(410,i)!=690+i)okf=false;
    var ic=spell_icon_source(692),vt=spell_values_text(694,1);
    ft_check(okf && fm_own(690) && fm_own(696) && !fm_own(410) && is_undefined(GetSpellData(124)) && is_undefined(GetSpellData(121)) && spell_title(410)=="Eisenwaechter" && spell_title(692)=="Donnerluchs"
        && is_array(ic) && ic[1]==3 && string_pos("Ausbruch",vt)>0,
        "Beschwoerung: every element has a creature of its own, with its icon and its numbers; Sturmtotem and Seelenernte are gone");
    var M=wesen_maps(),names=["waechter","kroete","wolf","luchs","falke","wurm","kranich","rabe"],okm=true;
    for(var i=0;i<array_length(names);i++){var fg=M[$ names[i]];if(!is_struct(fg) || array_length(fg.frames)<2 || array_length(wesen_runs(names[i],0))<10)okm=false;}
    ft_check(okm,"Beschwoerung: the eight figures have their tone maps with at least two frames each");
    // --- Eisenwaechter
    ft_clear();var a=ft_spawn_dummy(hx+60,hy),b=ft_spawn_dummy(hx+150,hy),c=ft_spawn_dummy(hx+400,hy),el=ft_spawn_dummy(hx+150,hy+20);elite_force(el,[]);
    var f=ft_own_cast(410,-1,a);ft_own_run(.05);
    var gb=spell_enemy_goal(b),gc=spell_enemy_goal(c),ge=spell_enemy_goal(el);
    ft_check(is_struct(f) && f.mode==-1 && abs(f.x-(hx+C.guard_ahead))<.01 && fm_lure_on() && is_struct(gb) && gb.x==f.x && is_undefined(gc) && is_undefined(ge),
        "Eisenwaechter: stands ahead of the hero; normal enemies near it go for it, far ones and elites do not");
    var hits=0,last=a.hp;repeat(66){ft_own_run(.05);if(a.hp<last){hits++;last=a.hp;}}
    ft_check(hits>=2 && hits<=3 && b.hp==99999 && a.rx_el==-1,"Eisenwaechter: a heavy blow every 1.2 seconds to everyone in its reach, no element ("+string(hits)+" blows, "+string(99999-a.hp)+")");
    ft_own_run(5.5);
    ft_check(array_length(fm_state().fx)==0 && !fm_lure_on(),"Eisenwaechter: it goes after its time and lures no more");
    // --- Lavakroete
    ft_clear();a=ft_spawn_dummy(hx+150,hy);ft_spawn_dummy(hx+170,hy);ft_spawn_dummy(hx+150,hy+20);b=ft_spawn_dummy(hx-150,hy);
    f=ft_own_cast(410,0,a);ft_own_run(.6);var fly=array_length(f.blobs)==1 && a.hp==99999;ft_own_run(.55);
    ft_check(f.mode==0 && fly && array_length(f.puds)==1 && a.hp<99999 && a.burn_time>0 && a.burn_spell_id==690 && a.rx_el==0 && b.hp==99999,
        "Lavakroete: it spits into the densest group; the puddle harms and ignites who stands in it ("+string(99999-a.hp)+")");
    _pl.x+=260;ft_own_run(.5);var near=point_distance(f.x,f.y,_pl.x,_pl.y)<50;_pl.x=hx;ft_own_run(12);
    ft_check(near && array_length(fm_state().fx)==0,"Lavakroete: it hops after the hero; it and its puddles end");
    // --- Winterwoelfe
    ft_clear();a=ft_spawn_dummy(hx+70,hy+40);b=ft_spawn_dummy(hx+80,hy);b.hp=500000;b.max_hp=500000;
    f=ft_own_cast(410,1,a);ft_own_run(.3);var first=f.tgt==b.id;ft_own_run(.6);var held=b.hit_stun>0 && b.hp<500000;ft_own_run(1.6);
    ft_check(f.mode==1 && array_length(f.wolves)==C.wolf_n && first && held && b.elem_frozen_until>global.round_seconds-.5 && b.rx_el==1 && a.hp==99999,
        "Winterwoelfe: the pack hunts the strongest enemy, holds it and freezes it after some bites ("+string(500000-b.hp)+")");
    b.hp=1;ft_own_run(.7);var dead=b.hp<=0;ft_own_run(.6);
    ft_check(dead && f.tgt==a.id,"Winterwoelfe: when the prey is dead the pack takes the next one");
    // --- Donnerluchs
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx+120,hy+40);c=ft_spawn_dummy(hx+60,hy+90);
    f=ft_own_cast(410,2,a);var E=[a,b,c],H=[99999,99999,99999],seq=[],twice=false;
    repeat(140){ft_own_run(.05);for(var i=0;i<3;i++)if(E[i].hp<H[i]){H[i]=E[i].hp;if(array_length(seq)>0 && seq[array_length(seq)-1]==i)twice=true;array_push(seq,i);}}
    ft_check(f.mode==2 && array_length(seq)>=11 && array_length(seq)<=13 && !twice && a.hp<99999 && b.hp<99999 && c.hp<99999 && a.shock_time>0 && a.rx_el==2,
        "Donnerluchs: a jump every 0.6 seconds, each one a hit, never the same enemy twice in a row ("+string(array_length(seq))+" jumps)");
    ft_clear();a=ft_spawn_dummy(hx+60,hy);f=ft_own_cast(410,2,a);ft_own_run(.5);var p1x=f.x,p1y=f.y;ft_own_run(.6);
    ft_check(99999-a.hp>0 && (f.x!=p1x || f.y!=p1y) && f.jumps==2,"Donnerluchs: with one enemy alone it still lands at another place every time");
    // --- Sturmfalke
    ft_clear();a=ft_spawn_dummy(hx+90,hy);a.hp=200000;a.max_hp=200000;b=ft_spawn_dummy(hx+112,hy);c=ft_spawn_dummy(hx+400,hy);
    f=ft_own_cast(410,3,a);ft_own_run(1.3);var d1=200000-a.hp,up=a.fm_lift>0 && a.hit_stun>0 && b.hp==99999;ft_own_run(.7);
    ft_check(f.mode==3 && d1>0 && up && a.fm_lift==0 && 200000-a.hp>d1 && b.hp<99999 && c.hp==99999 && a.rx_el==3,
        "Sturmfalke: it stoops on the strongest enemy, carries it up and lets it fall; the fall harms it and who stands beside ("+string(d1)+", "+string(200000-a.hp)+")");
    // --- Sandwurm
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+115,hy+10);var w=ft_spawn_dummy(hx+105,hy-12);el=ft_spawn_dummy(hx+90,hy+12);elite_force(el,[]);
    f=ft_own_cast(410,4,a);w.hp=f.dmg*C.worm_part+2;w.max_hp=w.hp;el.max_hp=99999;el.hp=f.dmg*C.worm_part+2;
    ft_own_run(.6);var warn=f.st==1 && a.hp==99999;ft_own_run(.3);
    ft_check(f.mode==4 && warn && a.hp<99999 && b.hp<99999 && a.hit_stun>=.3 && (a.knock_vx!=0 || a.knock_vy!=0) && a.rx_el==4 && w.hp<=0 && variable_instance_exists(w,"fm_swallowed") && el.hp>0,
        "Sandwurm: the ground warns, then the burst hits all round it and throws them back; one weak normal enemy is swallowed, an elite is not ("+string(99999-a.hp)+")");
    var h1=a.hp;ft_own_run(2);
    ft_check(a.hp<h1,"Sandwurm: it dives and bursts out again");
    // --- Lichtkranich
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx-220,hy);_pl.hp=max(1,_pl.max_hp*.5);var h0=_pl.hp; // the crane stands 44 px beside the hero, away from the aim: a is the nearer one
    f=ft_own_cast(410,5,a);ft_own_run(.8);var one=a.hp<99999 && b.hp==99999 && array_length(f.marks)==1 && a.rx_el==5;ft_own_run(.9);
    ft_check(f.mode==5 && one && b.hp<99999 && _pl.hp>h0 && _pl.hp<=h0+1.5,
        "Lichtkranich: its circle heals the hero; a feather harms and marks the nearest enemy, the next one flies to one without the mark ("+string(_pl.hp-h0)+")");
    _pl.x+=300;var h2=_pl.hp;ft_own_run(.5);var out=_pl.hp==h2;_pl.x=hx;
    ft_check(out,"Lichtkranich: outside its circle the hero is not healed");
    // --- Nachtraben
    ft_clear();a=ft_spawn_dummy(hx+80,hy);w=ft_spawn_dummy(hx+80,hy+50);f=ft_own_cast(410,6,a);ft_own_run(1.2);
    var both=a.hp<99999 && w.hp<99999 && a.rx_el==6 && w.fm_raven_until>global.round_seconds;
    w.hp=1;apply_attack_damage(w,50,_pl,-4);spell_event_kill(w);instance_destroy(w); // the death as ObjectMonster Step handles it
    ft_check(f.mode==6 && both && array_length(f.birds)==C.raven_n+1,"Nachtraben: the flock spreads over the enemies, pecks and curses; a cursed enemy that dies becomes one more raven ("+string(array_length(f.birds))+")");
    while(array_length(f.birds)<f.cap)array_push(f.birds,fm_ws_bird(hx,hy,array_length(f.birds),9));
    ft_own_run(.7);var cur=a.fm_raven_until>global.round_seconds;a.hp=1;apply_attack_damage(a,50,_pl,-4);spell_event_kill(a);instance_destroy(a);
    ft_check(cur && array_length(f.birds)==f.cap,"Nachtraben: the flock grows to eight ravens at most");
    // --- rank 6: two creatures (choice B; since K72 choice A of the form, Rudel, adds one more)
    var k410=fmc_variant_key(410);fmc_set(k410,6,"b");
    ft_clear();a=ft_spawn_dummy(hx+60,hy);fm_reset();global.active_spells=[];repeat(6)learn_spell(410);var en=spell_entry(410);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    ft_check(array_length(fm_state().fx)==2 && fm_state().fx[1].idx==1,"Beschwoerung: from rank 6 two creatures appear");
    fmc_set(k410,6,"a");global.fmc_rules_test=false;ft_clear();a=ft_spawn_dummy(hx+60,hy);fm_reset();global.active_spells=[];repeat(6)learn_spell(410);en=spell_entry(410);en.cooldown_timer=0;cast_spell(en,a);
    ft_check(array_length(fm_state().fx)==3,"Beschwoerung: choice rank 6 A (Rudel) brings one creature more (K72; "+string(array_length(fm_state().fx))+")");fmc_set(k410,6,"");global.fmc_rules_test=true;
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=hx;_pl.y=hy;apply_passives(_pl);
}
/// K62, form Geschoss (scripts/form_geschoss): catalogue and card, then what each of the seven abilities does.
function ft_geschoss_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(340,56);_pl.x=lane[0];_pl.y=lane[1]; // open ground for what pushes, rolls and carries
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_geschoss_cfg();
    _pl.crit_chance=0;
    var FA=[101,601,602,603,604,605,606],okf=true;for(var i=0;i<7;i++)if(fm_fassung(401,i)!=FA[i])okf=false;
    var ic=spell_icon_source(602),vt=spell_values_text(604,1);
    ft_check(okf && fm_own(601) && fm_own(606) && !fm_own(401) && !fm_own(101) && spell_title(401)=="Spuerklinge" && spell_title(603)=="Rammwind" && is_array(ic) && ic[1]==3 && string_pos("Fels",vt)>0,
        "Geschoss: every element has an ability of its own, with its icon and its numbers; Feuer stays the Feuerball");
    // --- Spuerklinge
    ft_clear();var a=ft_spawn_dummy(hx+80,hy),b=ft_spawn_dummy(hx+200,hy),c=ft_spawn_dummy(hx+140,hy+4);b.hp=500000;b.max_hp=500000;
    var f=ft_own_cast(401,-1,a);ft_own_run(1.5);
    ft_check(is_struct(f) && f.mode==-1 && b.hp<500000 && a.hp==99999 && c.hp==99999 && b.rx_el==-1,
        "Spuerklinge: the blade seeks the strongest enemy and strikes it alone, whoever was aimed at ("+string(500000-b.hp)+")");
    ft_own_run(2);
    ft_clear();a=ft_spawn_dummy(hx+80,hy);b=ft_spawn_dummy(hx+200,hy);b.hp=500000;b.max_hp=500000;
    fm_reset();global.active_spells=[];repeat(6)learn_spell(401);var en=spell_entry(401);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    var nb=array_length(fm_state().fx);ft_own_run(3);
    ft_check(nb==2 && b.hp<500000 && a.hp<99999 && array_length(fm_state().fx)==0,"Spuerklinge: two blades from rank 5; from rank 6 each flies on to the next strongest ("+string(nb)+", "+string(99999-a.hp)+")");
    // --- Eisblume
    ft_clear();a=ft_spawn_dummy(hx+150,hy);b=ft_spawn_dummy(hx+190,hy);c=ft_spawn_dummy(hx+400,hy);
    f=ft_own_cast(401,1,a);ft_own_run(.45);var planted=f.mode==1 && f.st==1 && a.hp<99999 && b.hp==99999;
    a.x=hx+260;var ha=a.hp;ft_own_run(.8);
    ft_check(planted && f.st==1 && b.slow_time>0 && b.slow_factor<=C.bloom_chill && b.hp==99999 && a.rx_el==1,
        "Eisblume: the shot strikes and grows into a flower that stays and slows who is near it ("+string(99999-a.hp)+")");
    b.x=f.x+4;ft_own_run(.1);
    ft_check(f.st==2 && b.hp<99999 && b.elem_frozen_until>global.round_seconds && a.hp==ha && c.hp==99999,"Eisblume: it bursts when an enemy walks into it: those round it are hit and frozen ("+string(99999-b.hp)+")");
    ft_own_run(.6);var gone=array_length(fm_state().fx)==0;
    ft_clear();a=ft_spawn_dummy(hx+150,hy);f=ft_own_cast(401,1,a);ft_own_run(.45);a.x=hx+300;ha=a.hp;ft_own_run(C.bloom_s+1.2);
    ft_check(gone && a.hp==ha && array_length(fm_state().fx)==0,"Eisblume: with nobody walking in it melts after its time");
    // --- Donnerkeil
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx+220,hy);b.hp=500000;b.max_hp=500000;c=ft_spawn_dummy(hx+240,hy);
    f=ft_own_cast(401,2,a);ft_own_run(.05);var held=b.hp==500000;ft_own_run(.15);var d1=500000-b.hp;
    ft_check(f.mode==2 && held && d1>0 && b.hit_stun>=C.keil_stun && b.shock_time>0 && a.hp==99999 && c.hp==99999 && b.rx_el==2,
        "Donnerkeil: one bolt falls on the strongest enemy at once and stuns it; nobody else is hit ("+string(d1)+")");
    ft_own_run(.6);
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx+220,hy);b.hp=500000;b.max_hp=500000;c=ft_spawn_dummy(hx+240,hy);
    fm_reset();global.active_spells=[];repeat(9)learn_spell(401);en=spell_entry(401);fm_give(en,2);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    nb=array_length(fm_state().fx);ft_own_run(.3);
    ft_check(nb==1 && 500000-b.hp>d1*2 && c.hp<99999 && 500000-b.hp>99999-c.hp,"Donnerkeil: at rank 9 it is still one bolt, three times as heavy; from rank 6 it strikes those beside too ("+string(500000-b.hp)+", "+string(99999-c.hp)+")");
    // --- Rammwind
    ft_clear();a=ft_spawn_dummy(hx+80,hy);b=ft_spawn_dummy(hx+170,hy+6);c=ft_spawn_dummy(hx+80,hy+120);
    f=ft_own_cast(401,3,a);ft_own_run(.25);var grabbed=f.mode==3 && f.st==1 && a.hp<99999 && a.x>hx+80;ha=a.hp;ft_own_run(.8);
    ft_check(grabbed && abs(a.x-(hx+80+C.ram_dist))<2 && a.hp<ha && b.hp<99999 && (b.knock_vx!=0 || b.knock_vy!=0) && c.hp==99999 && a.rx_el==3,
        "Rammwind: the gust grabs the first enemy and hurls it on; it strikes and pushes aside who is in its way and lands hard ("+string(a.x-hx)+", "+string(99999-b.hp)+")");
    ft_own_run(.6);gone=array_length(fm_state().fx)==0;
    // --- Walzstein
    ft_clear();a=ft_spawn_dummy(hx+70,hy);b=ft_spawn_dummy(hx+200,hy+8);c=ft_spawn_dummy(hx+70,hy+90);
    f=ft_own_cast(401,4,a);ft_own_run(.6);var first=f.mode==4 && a.hp<99999 && b.hp==99999 && a.hit_stun>=C.roll_stun;ha=a.hp;ft_own_run(2.2);
    ft_check(gone && first && a.hp==ha && b.hp<99999 && c.hp==99999 && f.st==1 && abs(point_distance(f.sx,f.sy,f.x,f.y)-C.roll_dist)<1 && a.rx_el==4,
        "Walzstein: the stone rolls slowly straight on and hits everyone in its way once; then it lies as a rock ("+string(99999-a.hp)+")");
    var d=ft_spawn_dummy(f.x+4,f.y);ft_own_run(.1);var pushed=d.knock_vx!=0 && d.hp==99999;ft_own_run(C.roll_rock_s+.6);
    ft_check(pushed && array_length(fm_state().fx)==0,"Walzstein: the rock pushes normal enemies off it and crumbles after four seconds");
    // --- Pilgerlicht
    ft_clear();a=ft_spawn_dummy(hx+150,hy);_pl.hp=max(1,_pl.max_hp*.5);var h0=_pl.hp;
    f=ft_own_cast(401,5,a);ft_own_run(.45);var struck=f.mode==5 && a.hp<99999 && f.st==1 && _pl.hp==h0;ft_own_run(.9);
    ft_check(struck && abs(_pl.hp-(h0+C.pil_heal))<.01 && a.rx_el==5 && array_length(fm_state().fx)==0,
        "Pilgerlicht: the light strikes its target and comes back to the hero as a spark that heals him ("+string(_pl.hp-h0)+")");
    // --- Seelenfresser
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx+110,hy);var w=ft_spawn_dummy(hx+160,hy);w.hp=1;w.max_hp=1;c=ft_spawn_dummy(hx+60,hy+90);_pl.hp=max(1,_pl.max_hp*.5);h0=_pl.hp;
    f=ft_own_cast(401,6,a);ft_own_run(1.2);var da=99999-a.hp,db=99999-b.hp;
    ft_check(f.mode==6 && da>0 && db>da && f.bites==3 && w.hp<=0 && variable_instance_exists(w,"fm_swallowed") && c.hp==99999 && abs(_pl.hp-(h0+3*C.maw_heal))<.01 && a.rx_el==6,
        "Seelenfresser: the maw bites everyone in its row once; every bite makes it stronger and gives the hero some life; a weak enemy is eaten ("+string(da)+", "+string(db)+", "+string(_pl.hp-h0)+")");
    ft_own_run(1.6);gone=array_length(fm_state().fx)==0;
    ft_clear();a=ft_spawn_dummy(hx+150,hy);fm_reset();global.active_spells=[];repeat(5)learn_spell(401);en=spell_entry(401);fm_give(en,6);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    var F=fm_state().fx;
    ft_check(gone && array_length(F)==2 && F[0].dir!=F[1].dir,"Seelenfresser: it ends after its way; from rank 5 two maws fly side by side");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, form Faecher (scripts/form_faecher): catalogue and card, then what each of the eight abilities does.
function ft_faecher_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(340,56);_pl.x=lane[0];_pl.y=lane[1]; // open ground for what pushes, rolls and carries
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_faecher_cfg();
    _pl.crit_chance=0;
    var FA=[610,611,612,613,614,615,616],okf=true;for(var i=0;i<7;i++)if(fm_fassung(402,i)!=FA[i])okf=false;
    var ic=spell_icon_source(612),vt=spell_values_text(614,1);
    ft_check(okf && fm_own(610) && fm_own(616) && !fm_own(402) && spell_title(402)=="Klingenfaecher" && spell_title(613)=="Schwalbenflug" && is_array(ic) && ic[1]==3 && string_pos("Brocken",vt)>0,
        "Faecher: every element has an ability of its own, with its icon and its numbers");
    // --- Klingenfaecher
    ft_clear();var a=ft_spawn_dummy(hx+60,hy),b=ft_spawn_dummy(hx+140,hy),c=ft_spawn_dummy(hx+lengthdir_x(100,30),hy+lengthdir_y(100,30));
    var f=ft_own_cast(402,-1,a);var n1=is_struct(f) ? array_length(f.shots) : 0;ft_own_run(1.1);
    ft_check(is_struct(f) && f.mode==-1 && n1==4 && a.hp<99999 && c.hp<99999 && b.hp==99999 && a.rx_el==-1 && array_length(fm_state().fx)==0,
        "Klingenfaecher: four knives in a fan, each strikes the first enemy on its way and ends there ("+string(99999-a.hp)+", "+string(99999-c.hp)+")");
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx+140,hy);
    fm_reset();global.active_spells=[];repeat(6)learn_spell(402);var en=spell_entry(402);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    var F=fm_state().fx,n2=array_length(F)>0 ? array_length(F[0].shots) : 0;ft_own_run(1.1);
    ft_check(n2==5 && a.hp<99999 && b.hp<99999,"Klingenfaecher: five knives from rank 5; from rank 6 they fly through normal enemies ("+string(n2)+", "+string(99999-b.hp)+")");
    // --- Glutodem
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx-100,hy);c=ft_spawn_dummy(hx,hy+100);
    f=ft_own_cast(402,0,a);ft_own_run(.2);var d1=99999-a.hp;ft_own_run(.9);
    ft_check(f.mode==0 && d1>0 && 99999-a.hp>=d1*3 && a.burn_time>0 && a.rx_el==0 && b.hp==99999 && c.hp==99999,
        "Glutodem: the cone of fire strikes all in it again and again and sets them on fire; nobody beside or behind it ("+string(d1)+", "+string(99999-a.hp)+")");
    var ha=a.hp;ft_own_run(.4);
    ft_check(a.hp==ha && array_length(fm_state().fx)==0,"Glutodem: after its breath the cone is gone");
    // --- Kristallfaecher
    ft_clear();var far=ft_spawn_dummy(hx+280,hy);a=ft_spawn_dummy(hx+24,hy);
    f=ft_own_cast(402,1,far);var n3=array_length(f.shots);ft_own_run(.5);
    var near_ok=n3==4+C.cry_more && a.elem_frozen_until>global.round_seconds && a.rx_el==1 && far.hp==99999;
    ft_clear();far=ft_spawn_dummy(hx+280,hy);b=ft_spawn_dummy(hx+lengthdir_x(100,10),hy+lengthdir_y(100,10));
    f=ft_own_cast(402,1,far);ft_own_run(.5);
    ft_check(f.mode==1 && near_ok && b.hp<99999 && b.slow_time>0 && b.slow_factor<=C.cry_chill && !(b.elem_frozen_until>global.round_seconds),
        "Kristallfaecher: who stands near takes several crystals and freezes; farther off one crystal only slows ("+string(n3)+", "+string(99999-b.hp)+")");
    // --- Blitzschere
    ft_clear();a=ft_spawn_dummy(hx+120,hy);b=ft_spawn_dummy(hx+lengthdir_x(120,30),hy+lengthdir_y(120,30));c=ft_spawn_dummy(hx+lengthdir_x(120,80),hy+lengthdir_y(120,80));
    f=ft_own_cast(402,2,a);ft_own_run(.1);var open=a.hp==99999 && b.hp==99999;ft_own_run(.5);
    ft_check(f.mode==2 && open && f.snapped && a.hp<99999 && 99999-a.hp==99999-b.hp && c.hp==99999 && a.hit_stun>=C.shear_stun && a.shock_time>0 && a.rx_el==2,
        "Blitzschere: the bolts stand open, then close: each strikes whom it sweeps over once; where they meet the enemy is stunned; nobody outside ("+string(99999-a.hp)+")");
    ft_clear();a=ft_spawn_dummy(hx+120,hy);b=ft_spawn_dummy(hx+lengthdir_x(120,30),hy+lengthdir_y(120,30));
    fm_reset();global.active_spells=[];repeat(6)learn_spell(402);en=spell_entry(402);fm_give(en,2);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    ft_own_run(C.shear_wait+C.shear_close+.02);var dm=99999-b.hp;ft_own_run(C.shear_close+.4);
    ft_check(dm>0 && 99999-b.hp>dm && 99999-b.hp<dm*2 && array_length(fm_state().fx)==0,"Blitzschere: from rank 6 the scissors open again and strike a second time, weaker ("+string(dm)+", "+string(99999-b.hp)+")");
    // --- Schwalbenflug
    ft_clear();a=ft_spawn_dummy(hx+80,hy);b=ft_spawn_dummy(hx+150,hy);a.knock_vx=0;
    f=ft_own_cast(402,3,a);var n4=array_length(f.shots);ft_own_run(1.1);
    ft_check(f.mode==3 && n4==4+C.swal_more && a.hp<99999 && b.hp<99999 && a.knock_vx>0 && a.rx_el==3 && array_length(fm_state().fx)==0,
        "Schwalbenflug: many swallows fly through all enemies and push each one back ("+string(n4)+", "+string(99999-a.hp)+", "+string(99999-b.hp)+")");
    ft_clear();a=ft_spawn_dummy(hx+80,hy);
    fm_reset();global.active_spells=[];repeat(6)learn_spell(402);en=spell_entry(402);fm_give(en,3);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    F=fm_state().fx;var rg=F[0].range;ft_own_run(rg/C.swal_speed-.05);var d2=99999-a.hp;ft_own_run(rg/C.swal_speed+.4);
    ft_check(d2>0 && 99999-a.hp>d2,"Schwalbenflug: from rank 6 the swallows turn round and fly through once more ("+string(d2)+", "+string(99999-a.hp)+")");
    // --- Geroellwurf
    ft_clear();a=ft_spawn_dummy(hx+115,hy);b=ft_spawn_dummy(hx+200,hy);c=ft_spawn_dummy(hx-90,hy);
    f=ft_own_cast(402,4,a);ft_own_run(.3);var air=a.hp==99999 && array_length(f.rocks)==3;ft_own_run(.3);var landed=a.hp<99999 && b.hp==99999;ft_own_run(.8);
    ft_check(f.mode==4 && air && landed && b.hp<99999 && 99999-b.hp<99999-a.hp && b.hit_stun>=C.rock_stun && c.hp==99999 && a.rx_el==4,
        "Geroellwurf: three rocks fly, land hard and roll on; who they roll over is struck less and staggers ("+string(99999-a.hp)+", "+string(99999-b.hp)+")");
    ft_own_run(1.5);
    ft_check(array_length(fm_state().fx)==0,"Geroellwurf: the rocks break at the end of their way");
    // --- Sternensaat
    ft_clear();far=ft_spawn_dummy(hx+280,hy);b=ft_spawn_dummy(hx-200,hy);
    f=ft_own_cast(402,5,far);ft_own_run(1);var lies=f.mode==5 && array_length(f.stars)==4 && f.stars[0].st==1 && far.hp==99999 && b.hp==99999;
    b.x=f.stars[0].x;b.y=f.stars[0].y;ft_own_run(.1);
    ft_check(lies && b.hp<99999 && b.rx_el==5 && f.stars[0].st==3 && f.stars[1].st==1,
        "Sternensaat: the stars lie and wait; an enemy that steps on one makes a pillar of light rise, the star is spent ("+string(99999-b.hp)+")");
    var hb=b.hp;ft_own_run(C.star_s+1);
    ft_check(b.hp==hb && array_length(fm_state().fx)==0,"Sternensaat: a spent star does not rise again; after their time all stars go out");
    ft_clear();far=ft_spawn_dummy(hx+280,hy);b=ft_spawn_dummy(hx-200,hy);
    fm_reset();global.active_spells=[];repeat(6)learn_spell(402);en=spell_entry(402);fm_give(en,5);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,far);
    f=fm_state().fx[0];ft_own_run(1);b.x=f.stars[0].x;b.y=f.stars[0].y;ft_own_run(.1);var d3=99999-b.hp;ft_own_run(C.star_again+.2);
    ft_check(array_length(f.stars)==5 && d3>0 && abs(99999-b.hp-d3*2)<.01,"Sternensaat: five stars from rank 5; from rank 6 every star rises twice ("+string(d3)+", "+string(99999-b.hp)+")");
    // --- Nachtkrallen
    ft_clear();a=ft_spawn_dummy(hx+50,hy);b=ft_spawn_dummy(hx+130,hy);c=ft_spawn_dummy(hx-50,hy);_pl.hp=max(1,_pl.max_hp*.5);var h0=_pl.hp;
    f=ft_own_cast(402,6,a);ft_own_run(.05);var r1=99999-a.hp;ft_own_run(.5);
    ft_check(f.mode==6 && r1>0 && abs(99999-a.hp-r1*3)<.01 && b.hp==99999 && c.hp==99999 && a.rx_el==6 && _pl.hp>h0 && _pl.hp<=h0+C.claw_heal_cap+.001,
        "Nachtkrallen: three rips close in front of the hero; each takes life and gives him a little ("+string(99999-a.hp)+", "+string(_pl.hp-h0)+")");
    ft_own_run(.3);
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, form Strahl (scripts/form_strahl): catalogue and card, then what each of the seven abilities does.
function ft_strahl_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(340,56);_pl.x=lane[0];_pl.y=lane[1]; // open ground for what pushes, rolls and carries
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_strahl_cfg();
    _pl.crit_chance=0;
    var FA=[620,123,622,623,624,625,626],okf=true;for(var i=0;i<7;i++)if(fm_fassung(403,i)!=FA[i])okf=false;
    var ic=spell_icon_source(622),vt=spell_values_text(624,1);
    ft_check(okf && fm_own(620) && fm_own(626) && !fm_own(403) && !fm_own(123) && spell_title(403)=="Stahllanze" && spell_title(625)=="Spiegelstrahl" && is_array(ic) && ic[1]==3 && string_pos("Spalte",vt)>0,
        "Strahl: every element has an ability of its own, with its icon and its numbers; Eis stays the Frostlanze");
    // --- Stahllanze
    ft_clear();var a=ft_spawn_dummy(hx+100,hy),b=ft_spawn_dummy(hx+380,hy),c=ft_spawn_dummy(hx+100,hy+60);
    var f=ft_own_cast(403,-1,a);
    ft_check(is_struct(f) && f.mode==-1 && a.hp<99999 && 99999-a.hp==99999-b.hp && c.hp==99999 && a.rx_el==-1,
        "Stahllanze: the lance strikes everyone on the whole line at once, nobody beside it ("+string(99999-a.hp)+")");
    ft_own_run(.6);var gone=array_length(fm_state().fx)==0;
    // --- Flammenpeitsche
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+380,hy);c=ft_spawn_dummy(hx+100,hy+60);
    f=ft_own_cast(403,0,a);ft_own_run(.3);var d1=99999-a.hp,lash=d1>0 && 99999-b.hp==d1 && f.st==1;ft_own_run(1.1);
    ft_check(gone && f.mode==0 && lash && 99999-a.hp>d1 && a.burn_time>0 && a.rx_el==0 && c.hp==99999,
        "Flammenpeitsche: the lash strikes the line once; then the strip burns and strikes who stands on it again and again ("+string(d1)+", "+string(99999-a.hp)+")");
    ft_own_run(C.whip_s);var ha=a.hp;ft_own_run(.6);
    ft_check(a.hp==ha && array_length(fm_state().fx)==0,"Flammenpeitsche: after three seconds the strip is burnt out");
    // --- Blitzschneise
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+560,hy);c=ft_spawn_dummy(hx+100,hy+60);
    f=ft_own_cast(403,2,a);ft_own_run(C.gash_wait-.1);var waits=f.mode==2 && f.st==0 && a.hp==99999 && b.hp==99999;ft_own_run(.2);
    ft_check(waits && f.st==1 && a.hp<99999 && b.hp<99999 && a.hit_stun>=C.gash_stun && a.shock_time>0 && c.hp==99999 && a.rx_el==2,
        "Blitzschneise: the thin line waits a second, then the strike falls far along it and stuns ("+string(99999-a.hp)+")");
    ft_own_run(.5);
    // --- Schnittwind
    ft_clear();a=ft_spawn_dummy(hx+200,hy);c=ft_spawn_dummy(hx+200,hy+60);a.knock_vx=0;
    f=ft_own_cast(403,3,a);ft_own_run(.1);d1=99999-a.hp;ft_own_run(1.2);
    ft_check(f.mode==3 && d1>0 && abs(99999-a.hp-d1*C.cut_n)<.01 && a.knock_vx>0 && c.hp==99999 && a.rx_el==3 && array_length(fm_state().fx)==0,
        "Schnittwind: ten cuts race along the line, each a small hit that pushes ("+string(d1)+", "+string(99999-a.hp)+")");
    // --- Erdspalte
    ft_clear();var t0=ft_spawn_dummy(hx+300,hy);a=ft_spawn_dummy(hx+150,hy+7);c=ft_spawn_dummy(hx+150,hy+70);a.hit_stun=0;
    f=ft_own_cast(403,4,t0);ft_own_run(.4);d1=99999-a.hp;var fell=d1>0 && array_length(f.held)==2 && a.hit_stun>0;ft_own_run(.6);var drawn=abs(a.y-hy)<1.5;ft_own_run(.4);
    ft_check(f.mode==4 && fell && drawn && f.st==1 && 99999-a.hp>d1*3 && c.hp==99999 && a.rx_el==4,
        "Erdspalte: who stands on the line falls in, is held and drawn to the middle; then the rift closes with a heavy blow ("+string(d1)+", "+string(99999-a.hp)+")");
    ft_own_run(.5);
    // --- Spiegelstrahl
    ft_clear();a=ft_spawn_dummy(hx+120,hy-40);b=ft_spawn_dummy(hx-250,hy+140);
    f=ft_own_cast(403,5,a);var S1=f.segs[1];b.x=(S1[0]+S1[2])*.5;b.y=(S1[1]+S1[3])*.5;var S0=f.segs[0],edge=abs(abs(S0[2]-hx)-C.mir_w)<1 || abs(abs(S0[3]-hy)-C.mir_h)<1;ft_own_run(.5);
    ft_check(f.mode==5 && array_length(f.segs)==C.mir_n && edge && a.hp<99999 && b.hp<99999 && a.rx_el==5,
        "Spiegelstrahl: the beam runs to the edge of the picture and comes back at a new angle; every piece strikes who stands on it ("+string(99999-a.hp)+", "+string(99999-b.hp)+")");
    ft_clear();a=ft_spawn_dummy(hx+120,hy-40);fm_reset();global.active_spells=[];repeat(6)learn_spell(403);var en=spell_entry(403);fm_give(en,5);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    var F=fm_state().fx;
    ft_check(array_length(F)==1 && array_length(F[0].segs)==C.mir_n+C.mir_more,"Spiegelstrahl: from rank 6 it is mirrored once more");
    ft_own_run(1);
    // --- Schnitter
    ft_clear();a=ft_spawn_dummy(hx+100,hy);var wk=ft_spawn_dummy(hx+200,hy);wk.hp=20;wk.max_hp=20;c=ft_spawn_dummy(hx+100,hy+60);_pl.hp=max(1,_pl.max_hp*.5);var h0=_pl.hp;
    f=ft_own_cast(403,6,a);ft_own_run(.3);
    var reaped=f.mode==6 && wk.hp<=0 && a.hp<99999 && a.hp>0 && a.fm_reap_until>global.round_seconds && array_length(f.cursed)==1 && c.hp==99999 && a.rx_el==6;
    spell_event_kill(wk);instance_destroy(wk);var souls=0;F=fm_state().fx;for(var i=0;i<array_length(F);i++)if(F[i].mode==60)souls++;
    ft_own_run(1.5);
    ft_check(reaped && souls==1 && _pl.hp>h0 && _pl.hp<=h0+C.reap_heal+.001,
        "Schnitter: weak normal enemies die at once, the others are cursed; the soul of the dead flies to the hero and heals him ("+string(99999-a.hp)+", "+string(_pl.hp-h0)+")");
    ft_own_run(C.reap_curse_s);
    ft_check(array_length(fm_state().fx)==0,"Schnitter: the curse ends after its time");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, form Kette (scripts/form_kette): catalogue and card, then what each of the seven abilities does.
function ft_kette_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(340,56);_pl.x=lane[0];_pl.y=lane[1]; // open ground for what pushes, rolls and carries
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_kette_cfg();
    _pl.crit_chance=0;
    var FA=[630,631,103,633,634,635,636],okf=true;for(var i=0;i<7;i++)if(fm_fassung(404,i)!=FA[i])okf=false;
    var ic=spell_icon_source(634),vt=spell_values_text(634,1);
    ft_check(okf && fm_own(630) && fm_own(636) && !fm_own(404) && !fm_own(103) && spell_title(404)=="Sprungklinge" && spell_title(635)=="Sternzeichen" && is_array(ic) && ic[1]==5 && string_pos("Aufprall",vt)>0,
        "Kette: every element has an ability of its own, with its icon and its numbers; Blitz stays the Kettenblitz");
    // --- Sprungklinge
    ft_clear();var a=ft_spawn_dummy(hx+100,hy),b=ft_spawn_dummy(hx+200,hy),c=ft_spawn_dummy(hx+300,hy),d=ft_spawn_dummy(hx+400,hy),e=ft_spawn_dummy(hx+500,hy),z=ft_spawn_dummy(hx+100,hy+250);
    var f=ft_own_cast(404,-1,a),none=is_struct(f) && f.mode==-1 && a.hp==99999;ft_own_run(.25);var first=a.hp<99999 && b.hp==99999;ft_own_run(1);
    ft_check(none && first && abs((99999-a.hp)-(99999-d.hp))<.01 && abs((99999-b.hp)-(99999-c.hp))<.01 && b.hp<99999 && e.hp==99999 && z.hp==99999 && a.rx_el==-1,
        "Sprungklinge: the blade flies to the first enemy and bounces on to three more; each is struck alike, nobody else ("+string(99999-a.hp)+")");
    ft_own_run(.5);var gone=array_length(fm_state().fx)==0;
    fm_reset();global.active_spells=[];repeat(6)learn_spell(404);var en=spell_entry(404);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    var F=fm_state().fx,more=array_length(F)>0 && F[array_length(F)-1].left>5;
    ft_check(gone && more,"Sprungklinge: it is gone after its last hit; from rank 6 on it bounces far more often");
    // --- Lunte
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+200,hy);c=ft_spawn_dummy(hx+300,hy);d=ft_spawn_dummy(hx+400,hy);var s=ft_spawn_dummy(hx+400,hy+30);z=ft_spawn_dummy(hx+100,hy+250);
    f=ft_own_cast(404,0,a);ft_own_run(1);var creep=f.mode==0 && f.st==0 && a.hp==99999 && array_length(f.linked)>=2;ft_own_run(1.6);
    ft_check(creep && a.hp<99999 && abs((99999-a.hp)-(99999-d.hp))<.01 && abs((99999-b.hp)-(99999-c.hp))<.01 && abs((99999-s.hp)/(99999-d.hp)-C.fuse_splash/C.fuse_part)<.02 && a.burn_time>0 && s.burn_time>0 && z.hp==99999 && a.rx_el==0,
        "Lunte: the fuse creeps from enemy to enemy and strikes nobody; at its end all it linked go up, those beside them take a part, and all burn ("+string(99999-a.hp)+", "+string(99999-s.hp)+")");
    ft_own_run(.6);gone=array_length(fm_state().fx)==0;
    // --- Kaeltebruecke
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+200,hy);c=ft_spawn_dummy(hx+300,hy);d=ft_spawn_dummy(hx+400,hy);z=ft_spawn_dummy(hx+100,hy+250);
    f=ft_own_cast(404,1,a);ft_own_run(1.3);
    var grown=f.mode==1 && f.st==1 && array_length(f.walls)==3 && a.hp<99999 && abs((99999-a.hp)-(99999-d.hp))<.01 && a.slow_time>0 && a.slow_factor<=C.ice_chill && z.hp==99999 && a.rx_el==1;
    var w=ft_spawn_dummy(hx+250,hy+4),q=ft_spawn_dummy(hx+250,hy+90);ft_own_run(.1);
    ft_check(gone && grown && w.hp==99999 && abs(w.knock_vy)>1 && w.slow_time>0 && q.knock_vy==0 && q.slow_time<=0,
        "Kaeltebruecke: the frost strikes and slows each enemy of its chain; between them a wall of ice stands that pushes back who touches it, without striking ("+string(99999-a.hp)+")");
    ft_own_run(C.ice_wall_s+.6);
    ft_check(array_length(fm_state().fx)==0,"Kaeltebruecke: the wall is gone after its time");
    // --- Boeenwurf
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+200,hy);c=ft_spawn_dummy(hx+300,hy);d=ft_spawn_dummy(hx+400,hy);z=ft_spawn_dummy(hx+100,hy+250);
    f=ft_own_cast(404,3,a);ft_own_run(.3);var one=99999-a.hp,thrown=f.mode==3 && one>0 && b.hp==99999;ft_own_run(1.5);
    ft_check(thrown && a.x>hx+150 && b.x>hx+250 && c.x>hx+350 && d.x>=hx+400 && abs((99999-a.hp)-2*one)<.01 && abs((99999-d.hp)-2*one)<.01 && abs((99999-b.hp)-(99999-c.hp))<.01 && z.hp==99999 && a.rx_el==3,
        "Boeenwurf: the gust strikes the first enemy and throws it at the second, that one at the third; everyone is struck as the gust reaches him and as he lands ("+string(one)+", "+string(99999-a.hp)+")");
    ft_own_run(.5);gone=array_length(fm_state().fx)==0;
    // --- Prellstein
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+200,hy);c=ft_spawn_dummy(hx+300,hy);d=ft_spawn_dummy(hx+400,hy);s=ft_spawn_dummy(hx+400,hy+40);z=ft_spawn_dummy(hx+100,hy+250);
    f=ft_own_cast(404,4,a);ft_own_run(1.7);var ra=99999-a.hp;
    ft_check(gone && f.mode==4 && f.hops==4 && ra>0 && abs((99999-b.hp)/ra-(C.rock_part+C.rock_grow)/C.rock_part)<.02 && abs((99999-c.hp)/ra-(C.rock_part+C.rock_grow*2)/C.rock_part)<.02 && abs((99999-s.hp)/ra-C.rock_end_part/C.rock_part)<.02 && d.hit_stun>=C.rock_stun && z.hp==99999 && a.rx_el==4,
        "Prellstein: the rock strikes harder with every bounce; its last impact strikes and staggers all round it ("+string(ra)+", "+string(99999-b.hp)+", "+string(99999-s.hp)+")");
    ft_own_run(.6);gone=array_length(fm_state().fx)==0;
    // --- Sternzeichen
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+220,hy);c=ft_spawn_dummy(hx+220,hy+120);d=ft_spawn_dummy(hx+100,hy+120);z=ft_spawn_dummy(hx+100,hy+330);
    f=ft_own_cast(404,5,a);var guard=0;while(f.st==0 && guard<60){ft_own_run(.05);guard++;}
    var star=99999-a.hp,whole=f.mode==5 && f.st==1 && star>0 && abs((99999-d.hp)-star)<.01 && array_length(f.hull)==4;
    var m=ft_spawn_dummy(hx+160,hy+60),o=ft_spawn_dummy(hx+310,hy+60);ft_own_run(.5);
    ft_check(gone && whole && f.st==2 && m.hp<99999 && o.hp==99999 && z.hp==99999 && abs((99999-a.hp)/(99999-m.hp)-(C.sign_part+C.sign_field)/C.sign_field)<.02 && a.rx_el==5,
        "Sternzeichen: the lines link the struck into a sign; then the field between them flares and strikes all in it, nobody outside ("+string(star)+", "+string(99999-m.hp)+")");
    ft_own_run(.7);gone=array_length(fm_state().fx)==0;
    // --- Schicksalsband
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+180,hy);c=ft_spawn_dummy(hx+260,hy);d=ft_spawn_dummy(hx+340,hy);e=ft_spawn_dummy(hx+420,hy);z=ft_spawn_dummy(hx+100,hy+250);
    f=ft_own_cast(404,6,a);var tied=is_struct(f) && f.mode==6 && array_length(f.links)==5 && a.hp<99999 && abs((99999-a.hp)-(99999-e.hp))<.01 && z.hp==99999 && a.rx_el==6;
    ft_own_run(.1);var ha=a.hp,hb=b.hp,he=e.hp;a.hp-=100;ft_own_run(.05);var lb=hb-b.hp,le=he-e.hp,a1=a.hp;ft_own_run(.3);
    ft_check(gone && tied && lb>0 && abs(lb-le)<.01 && lb<100 && a1==ha-100 && a.hp==a1 && abs((hb-b.hp)-lb)<.01 && z.hp==99999,
        "Schicksalsband: what one of the linked loses, the others lose in part, once and not back and forth ("+string(lb)+" of 100)");
    ft_own_run(C.band_s+.5);var hb2=b.hp;a.hp-=100;ft_own_run(.1);
    ft_check(array_length(fm_state().fx)==0 && b.hp==hb2,"Schicksalsband: the band ends after its time");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, form Regen (scripts/form_regen): catalogue and card, then what each of the seven abilities does.
function ft_regen_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(340,56);_pl.x=lane[0];_pl.y=lane[1]; // open ground for what pushes, rolls and carries
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_regen_cfg();
    _pl.crit_chance=0;
    var FA=[650,651,652,653,654,113,656],okf=true;for(var i=0;i<7;i++)if(fm_fassung(406,i)!=FA[i])okf=false;
    var ic=spell_icon_source(654),vt=spell_values_text(650,1);
    ft_check(okf && fm_own(650) && fm_own(656) && !fm_own(406) && !fm_own(113) && spell_title(406)=="Klingenregen" && spell_title(656)=="Neumond" && is_array(ic) && ic[1]==5 && string_pos("Krater",vt)>0,
        "Regen: every element has an ability of its own, with its icon and its numbers; Licht stays the Sternenfall");
    // --- Klingenregen
    ft_clear();var a=ft_spawn_dummy(hx+150,hy),b=ft_spawn_dummy(hx+200,hy),z=ft_spawn_dummy(hx+150,hy+250);
    var f=ft_own_cast(406,-1,a),none=is_struct(f) && f.mode==-1 && array_length(f.drops)==3 && a.hp==99999;ft_own_run(1);
    ft_check(none && b.hp<99999 && abs((99999-a.hp)-2*(99999-b.hp))<.01 && z.hp==99999 && a.rx_el==-1,
        "Klingenregen: three blades fall one after the other, each on one enemy round the target ("+string(99999-a.hp)+", "+string(99999-b.hp)+")");
    ft_own_run(.7);var gone=array_length(fm_state().fx)==0;
    fm_reset();global.active_spells=[];repeat(9)learn_spell(406);var en=spell_entry(406);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    var F=fm_state().fx,more=array_length(F)>0 && array_length(F[array_length(F)-1].drops)>=9;
    ft_check(gone && more,"Klingenregen: it is gone after its last blade; on high ranks far more blades fall");
    // --- Feuerstern
    ft_clear();a=ft_spawn_dummy(hx+150,hy);b=ft_spawn_dummy(hx+220,hy);z=ft_spawn_dummy(hx+150,hy+250);
    f=ft_own_cast(406,0,a);ft_own_run(1);var warn=f.mode==0 && f.st==0 && a.hp==99999;ft_own_run(.3);var blast=99999-a.hp;
    var struck=f.st==1 && blast>0 && abs((99999-b.hp)-blast)<.01 && z.hp==99999 && a.burn_time>0 && a.rx_el==0;ft_own_run(1.2);
    ft_check(warn && struck && 99999-a.hp>blast+.01,
        "Feuerstern: the shadow warns for more than a second; then one blast strikes everyone in the wide circle, and the crater burns on ("+string(blast)+", "+string(99999-a.hp)+")");
    ft_own_run(C.star_burn_s);var ha=a.hp;ft_own_run(.6);
    ft_check(a.hp==ha && array_length(fm_state().fx)==0,"Feuerstern: the crater is burnt out after three seconds");
    // --- Hagelschlag
    ft_clear();a=ft_spawn_dummy(hx+150,hy);z=ft_spawn_dummy(hx+150,hy+250);
    f=ft_own_cast(406,1,a);ft_own_run(3);
    ft_check(f.mode==1 && array_length(f.drops)==3*C.hail_per && a.hp<99999 && a.slow_time>0 && a.slow_factor<=C.hail_slow && (a.knock_vx!=0 || a.knock_vy!=0) && z.hp==99999 && z.slow_time<=0 && a.rx_el==1,
        "Hagelschlag: many small stones fall on the place and strike who stands there; the ground is slick: slowed hard and slipping ("+string(99999-a.hp)+")");
    ft_own_run(C.hail_ice_s+.6);
    ft_check(array_length(fm_state().fx)==0,"Hagelschlag: the ice is gone after its time");
    // --- Sturmwolke
    ft_clear();a=ft_spawn_dummy(hx+60,hy);z=ft_spawn_dummy(hx+250,hy);
    f=ft_own_cast(406,2,a);ft_own_run(.5);var d1=99999-a.hp,one=f.mode==2 && d1>0 && a.hit_stun>=C.cloud_stun && a.shock_time>0;ft_own_run(1);
    var two=abs((99999-a.hp)-2*d1)<.01 && z.hp==99999;ha=a.hp;_pl.x=hx+90+f.R;ft_own_run(1.2); // the first enemy is out of the circle now, the far one in it
    ft_check(one && two && f.x==_pl.x && a.hp==ha && z.hp<99999 && a.rx_el==2,
        "Sturmwolke: the cloud hangs over the hero and goes with him; who is near gets a bolt, the same enemy again only after a moment ("+string(d1)+")");
    _pl.x=hx;ft_own_run(C.cloud_s);
    ft_check(array_length(fm_state().fx)==0,"Sturmwolke: the cloud is gone after six seconds");
    // --- Schraegregen
    ft_clear();a=ft_spawn_dummy(hx+150,hy);b=ft_spawn_dummy(hx+250,hy);var s=ft_spawn_dummy(hx+300,hy+62),c=ft_spawn_dummy(hx+250,hy-60);z=ft_spawn_dummy(hx+150,hy-250);
    f=ft_own_cast(406,3,a);var air=f.mode==3 && array_length(f.drops)==3 && a.hp==99999;ft_own_run(1.3);var sh=99999-s.hp,da=99999-a.hp;
    ft_check(air && sh>0 && (abs(da-sh)<.01 || abs(da-2*sh)<.01) && b.hp<99999 && c.hp==99999 && z.hp==99999 && s.knock_vx>0 && a.rx_el==3,
        "Schraegregen: the sickles touch down before the target and glide on; each strikes everyone on its line, nobody beside it ("+string(sh)+", "+string(da)+")");
    ft_own_run(.5);gone=array_length(fm_state().fx)==0;
    // --- Geroellhalde
    ft_clear();a=ft_spawn_dummy(hx+200,hy);var e=ft_spawn_dummy(hx+112,hy-14);z=ft_spawn_dummy(hx+200,hy-250);
    f=ft_own_cast(406,4,a);ft_own_run(1.6);var roll=99999-a.hp;
    ft_check(gone && f.mode==4 && roll>0 && abs((99999-e.hp)-f.dmg*C.scree_part)<=1 && abs(roll-f.dmg*C.scree_roll_part)<=1 && a.hit_stun>=C.scree_stun && a.knock_vx>0 && z.hp==99999 && a.rx_el==4,
        "Geroellhalde: the rocks fall at the near rim and strike who stands there; then they roll across the place and roll over the rest ("+string(99999-e.hp)+", "+string(roll)+")");
    ft_own_run(1.2);gone=array_length(fm_state().fx)==0;
    // --- Neumond
    ft_clear();a=ft_spawn_dummy(hx+200,hy);b=ft_spawn_dummy(hx+300,hy);z=ft_spawn_dummy(hx+200,hy+250);
    f=ft_own_cast(406,6,a);ft_own_run(1);var drawn=f.mode==6 && b.x<hx+299 && a.hp==99999 && b.hp==99999;ft_own_run(1.4);
    ft_check(gone && drawn && a.hp<99999 && abs((99999-a.hp)-(99999-b.hp))<.01 && z.hp==99999 && z.y==hy+250 && a.rx_el==6,
        "Neumond: the sinking moon draws the enemies under it, then it strikes everyone there at once ("+string(99999-a.hp)+", drawn to "+string(round(b.x-hx))+")");
    ft_own_run(.8);
    ft_check(array_length(fm_state().fx)==0,"Neumond: it is gone after its impact");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, form Wirbel (scripts/form_wirbel): catalogue and card, then what each of the six abilities does.
function ft_wirbel_checks(_pl) {
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_wirbel_cfg();
    _pl.crit_chance=0;
    var FA=[670,671,672,119,674,675,114],okf=true;for(var i=0;i<7;i++)if(fm_fassung(408,i)!=FA[i])okf=false;
    var ic=spell_icon_source(674),vt=spell_values_text(675,1);
    ft_check(okf && fm_own(670) && fm_own(675) && !fm_own(408) && !fm_own(119) && !fm_own(114) && spell_title(408)=="Klingenkreisel" && spell_title(672)=="Dynamo" && is_array(ic) && ic[1]==5 && string_pos("Sterne",vt)>0,
        "Wirbel: five elements have an ability of their own, with its icon and its numbers; Wind stays the Klingenwirbel, Dunkelheit the Gravitationsbrunnen");
    // --- Klingenkreisel
    ft_clear();var a=ft_spawn_dummy(hx+150,hy),b=ft_spawn_dummy(hx+190,hy),z=ft_spawn_dummy(hx+150,hy+250);
    var f=ft_own_cast(408,-1,a),r1=f.r,spins=is_struct(f) && f.mode==-1 && abs(f.x-a.x)<1 && a.hp==99999;ft_own_run(1);var da=99999-a.hp;
    ft_check(spins && da>0 && abs(da-(99999-b.hp))<.01 && z.hp==99999 && a.rx_el==-1,
        "Klingenkreisel: the top turns at the target and strikes everyone in its circle again and again ("+string(da)+")");
    a.x=hx+500;var ha=a.hp;ft_own_run(1);var drift=abs(f.x-b.x)<5 && a.hp==ha && 99999-b.hp>da+.01;ft_own_run(1.6);var gone=array_length(fm_state().fx)==0;
    fm_reset();global.active_spells=[];repeat(9)learn_spell(408);var en=spell_entry(408);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,b);
    var F=fm_state().fx,wide=array_length(F)>0 && F[array_length(F)-1].r>r1*1.9;
    ft_check(drift && gone && wide,"Klingenkreisel: it drifts to the nearest enemy; it is gone after its time; from rank 6 its circle is twice as wide ("+string(drift)+string(gone)+string(wide)+")");
    // --- Feuerteufel
    ft_clear();a=ft_spawn_dummy(hx+150,hy);b=ft_spawn_dummy(hx+230,hy);z=ft_spawn_dummy(hx+150,hy+300);
    f=ft_own_cast(408,0,a);ft_own_run(.2);var d1=99999-a.hp,at_a=f.mode==0 && d1>0 && b.hp==99999 && a.burn_time>0;ft_own_run(.6);
    ft_check(at_a && b.hp<99999 && f.x>hx+190 && array_length(f.trail)>0 && z.hp==99999 && a.rx_el==0,
        "Feuerteufel: the column strikes and sets alight who it touches, then wanders on to the next enemy and drags a trail ("+string(d1)+")");
    ft_own_run(2.3);var over=f.st==1,hb=b.hp;ha=a.hp;ft_own_run(.6);var smoulder=over && (a.hp<ha || b.hp<hb);ft_own_run(2.2);
    ft_check(smoulder && array_length(fm_state().fx)==0,"Feuerteufel: its trail burns on after the column is gone and strikes who stands on it; then it is burnt out");
    // --- Splitterrose
    ft_clear();a=ft_spawn_dummy(hx+150,hy);b=ft_spawn_dummy(hx+230,hy);z=ft_spawn_dummy(hx+150,hy+260);
    f=ft_own_cast(408,1,a);ft_own_run(.1);var calm=f.mode==1 && a.hp==99999;ft_own_run(.45);d1=99999-a.hp;var db=99999-b.hp;
    ft_check(calm && d1>0 && db>0 && abs(db/d1-C.rose_part/C.rose_near_part)<.02 && b.slow_time>0 && b.slow_factor<=C.rose_chill && a.slow_time>0 && z.hp==99999 && a.rx_el==1,
        "Splitterrose: with every turn it strikes who stands at it and shoots splinters far beyond itself; who they pass is struck and slowed ("+string(d1)+", "+string(db)+")");
    ft_own_run(2.6);var turns=f.turns==4 && abs((99999-a.hp)-4*d1)<.01;ft_own_run(1.2);
    ft_check(turns && array_length(fm_state().fx)==0,"Splitterrose: four turns in its time ("+string(f.turns)+"), then it is gone with its last splinter");
    // --- Dynamo
    ft_clear();a=ft_spawn_dummy(hx+50,hy);b=ft_spawn_dummy(hx,hy-50);z=ft_spawn_dummy(hx+250,hy);
    f=ft_own_cast(408,2,a);ft_own_run(.45);d1=99999-a.hp;
    ft_check(f.mode==2 && d1>0 && abs((99999-b.hp)-d1)<.01 && a.hit_stun>=C.dyn_stun && a.shock_time>0 && z.hp==99999 && f.x==_pl.x && a.rx_el==2,
        "Dynamo: the bar of lightning goes through the hero and sweeps round; everyone it passes is struck and twitches ("+string(d1)+", "+string(99999-b.hp)+")");
    ft_own_run(.4);var again=99999-a.hp>d1+.01;ha=a.hp;_pl.x=hx+200;ft_own_run(.8);
    var with_hero=f.x==_pl.x && z.hp<99999 && a.hp==ha;_pl.x=hx;ft_own_run(1.8);
    ft_check(again && with_hero && array_length(fm_state().fx)==0,"Dynamo: the same enemy is struck again when the bar comes round; it goes with the hero and is gone after its time");
    // --- Felsenmonde
    ft_clear();a=ft_spawn_dummy(hx+100,hy);var s=ft_spawn_dummy(hx+200,hy);s.hp=500000;s.max_hp=500000;b=ft_spawn_dummy(hx+230,hy);z=ft_spawn_dummy(hx+200,hy+250);
    f=ft_own_cast(408,4,a);ft_own_run(1);var ds=500000-s.hp;db=99999-b.hp;
    ft_check(f.mode==4 && instance_exists(f.e) && f.e.id==s.id && ds>0 && db>0 && abs(db/ds-C.moon_near_part/C.moon_part)<.02 && a.hp==99999 && z.hp==99999 && s.rx_el==4,
        "Felsenmonde: the rocks circle the strongest enemy round the target, hammer on it and grind who stands near it ("+string(ds)+", "+string(db)+")");
    spell_event_kill(s);instance_destroy(s);ft_own_run(.8);var moved=instance_exists(f.e) && f.e.id==a.id && a.hp<99999 && abs(f.x-a.x)<2;ft_own_run(1.6);
    ft_check(moved && array_length(fm_state().fx)==0,"Felsenmonde: when their enemy dies they fly to the next strongest; they are gone after their time");
    // --- Sternenreigen
    ft_clear();a=ft_spawn_dummy(hx+150,hy);b=ft_spawn_dummy(hx+230,hy);z=ft_spawn_dummy(hx+150,hy+250);
    f=ft_own_cast(408,5,a);ft_own_run(.4);var round0=f.mode==5 && array_length(f.stars)==C.reel_n && a.hp==99999;ft_own_run(.55);d1=99999-a.hp;var one=d1>0 && b.hp==99999;ft_own_run(.6);
    ft_check(round0 && one && abs((99999-b.hp)-d1)<.01 && abs((99999-a.hp)-d1)<.01 && z.hp==99999 && a.rx_el==5,
        "Sternenreigen: the stars circle first; then one after the other stoops, each on an enemy no star has struck yet ("+string(d1)+")");
    ft_own_run(2.3);
    ft_check(abs((99999-a.hp)-3*d1)<.01 && abs((99999-b.hp)-2*d1)<.01 && array_length(fm_state().fx)==0,
        "Sternenreigen: five stars in all; when everyone was struck once the round starts anew; it is gone after the last one ("+string(99999-a.hp)+", "+string(99999-b.hp)+")");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=hx;_pl.y=hy;apply_passives(_pl);
}
/// K62, form Welle (scripts/form_welle): catalogue and card, then what each of the eight abilities does.
function ft_welle_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(340,56);_pl.x=lane[0];_pl.y=lane[1]; // open ground for what pushes, rolls and carries
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_welle_cfg();
    _pl.crit_chance=0;
    var FA=[680,681,682,683,684,685,686],okf=true;for(var i=0;i<7;i++)if(fm_fassung(409,i)!=FA[i])okf=false;
    var ic=spell_icon_source(683),vt=spell_values_text(686,1);
    ft_check(okf && fm_own(680) && fm_own(686) && !fm_own(409) && spell_title(409)=="Doppelwoge" && spell_title(684)=="Lawine" && is_array(ic) && ic[1]==4 && string_pos("Krieger",vt)>0,
        "Welle: every element has an ability of its own, with its icon and its numbers; the Lawine has taken the place of the Bebenschritt");
    // --- Doppelwoge
    ft_clear();var a=ft_spawn_dummy(hx+100,hy),b=ft_spawn_dummy(hx+200,hy+60),z=ft_spawn_dummy(hx-100,hy),w=ft_spawn_dummy(hx+100,hy+200);
    var f=ft_own_cast(409,-1,a),r1=f.r,two=is_struct(f) && f.mode==-1 && a.hp==99999;ft_own_run(.2);var d1=99999-a.hp,first=d1>0 && b.hp==99999;ft_own_run(.5);
    ft_check(two && first && abs((99999-a.hp)-2*d1)<.01 && abs((99999-b.hp)-2*d1)<.01 && z.hp==99999 && w.hp==99999 && a.rx_el==-1,
        "Doppelwoge: two fronts run out one behind the other; each strikes everyone in the arc once, nobody behind the hero or beside the arc ("+string(d1)+", "+string(99999-a.hp)+")");
    ft_own_run(.4);var gone=array_length(fm_state().fx)==0;
    fm_reset();global.active_spells=[];repeat(9)learn_spell(409);var en=spell_entry(409);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    var F=fm_state().fx,far=array_length(F)>0 && F[array_length(F)-1].r>r1*1.5;
    ft_check(gone && far,"Doppelwoge: it is gone after its run; from rank 6 it runs much farther");
    // --- Flammenwoge
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx+200,hy);z=ft_spawn_dummy(hx-100,hy);
    f=ft_own_cast(409,0,a);ft_own_run(.8);d1=99999-a.hp;var wall=f.mode==0 && d1>0 && b.hp==99999 && a.burn_time>0;ft_own_run(1.2);
    ft_check(wall && 99999-a.hp>d1+.01 && b.hp<99999 && z.hp==99999 && a.rx_el==0,
        "Flammenwoge: the wall rolls slowly and sets alight who it reaches; the ground behind it glows on and burns who stays there ("+string(d1)+", "+string(99999-a.hp)+")");
    var still=array_length(fm_state().fx)==1;ft_own_run(f.r/C.fire_speed+C.fire_glow_s+.4-2);
    ft_check(still && array_length(fm_state().fx)==0,"Flammenwoge: the glow is burnt out some seconds after the wall");
    // --- Erstarrte Woge
    ft_clear();a=ft_spawn_dummy(hx+100,hy);z=ft_spawn_dummy(hx-100,hy);
    f=ft_own_cast(409,1,a);ft_own_run(.5);d1=99999-a.hp;
    var held=f.mode==1 && f.st==1 && d1>0 && array_length(f.caught)==1 && a.elem_frozen_until>global.round_seconds+1 && a.hit_stun>=C.ice_s;ft_own_run(2.1);
    ft_check(held && f.st==2 && abs((99999-a.hp)-d1*(1+C.ice_break/C.ice_part))<.01 && z.hp==99999 && a.rx_el==1,
        "Erstarrte Woge: the wave strikes and freezes who it reaches; when the ice breaks it strikes them once more ("+string(d1)+", "+string(99999-a.hp)+")");
    ft_own_run(.6);gone=array_length(fm_state().fx)==0;f=ft_own_cast(409,1,a);ft_own_run(.5);
    ft_check(gone && array_length(f.caught)==0 && a.hp<99999-d1*2,"Erstarrte Woge: who was frozen a moment ago is struck by the next wave, not frozen again");
    // --- Donnerschritt
    ft_clear();fm_reset();a=ft_spawn_dummy(hx+40,hy);b=ft_spawn_dummy(hx+230,hy);z=ft_spawn_dummy(hx-100,hy);
    f=ft_own_cast(409,2,a);ft_own_run(.15);d1=99999-a.hp;var jump1=f.mode==2 && f.k==1 && d1>0 && b.hp==99999 && a.hit_stun>=C.step_stun && a.shock_time>0;ft_own_run(.9);
    ft_check(jump1 && f.k==C.step_n && abs((99999-b.hp)-d1)<.01 && abs((99999-a.hp)-d1)<.01 && z.hp==99999 && a.rx_el==2,
        "Donnerschritt: the front advances in four jumps; at each a row of bolts strikes who stands in that band, everyone once ("+string(d1)+")");
    ft_own_run(.5);gone=array_length(fm_state().fx)==0;
    // --- Mitreisser
    ft_clear();var c=ft_spawn_dummy(hx+160,hy);a=ft_spawn_dummy(hx+80,hy-30);b=ft_spawn_dummy(hx+120,hy+40);z=ft_spawn_dummy(hx-100,hy);
    f=ft_own_cast(409,3,c);ft_own_run(.3);var lifted=f.mode==3 && a.hp<99999 && point_distance(hx,hy,a.x,a.y)>100 && a.fm_lift>0;ft_own_run(.6);
    ft_check(gone && lifted && point_distance(a.x,a.y,hx+f.r,hy)<20 && point_distance(b.x,b.y,hx+f.r,hy)<20 && point_distance(c.x,c.y,hx+f.r,hy)<20 && a.fm_lift==0 && abs((99999-a.hp)-(99999-b.hp))<.01 && a.hit_stun>=C.gust_stun && z.hp==99999 && z.x==hx-100 && a.rx_el==3,
        "Mitreisser: the wave lifts the enemies and carries them along; at the end of its way they all fall on one heap and are struck once more ("+string(99999-a.hp)+", "+string(round(a.x-hx))+")");
    ft_own_run(.5);gone=array_length(fm_state().fx)==0;
    // --- Lawine
    ft_clear();a=ft_spawn_dummy(hx+200,hy);var n=ft_spawn_dummy(hx+40,hy+30);w=ft_spawn_dummy(hx+200,hy+150);z=ft_spawn_dummy(hx-100,hy);
    f=ft_own_cast(409,4,a);ft_own_run(f.r/C.rock_speed+.1);d1=99999-a.hp;
    ft_check(gone && f.mode==4 && f.st==1 && d1>0 && abs((99999-w.hp)-d1)<.01 && n.hp==99999 && a.hit_stun>=C.rock_stun && a.knock_vx>0 && z.hp==99999 && a.rx_el==4,
        "Lawine: the rocks roll out and the front widens: who stands wide at its end is rolled over, who stands beside its narrow start is not ("+string(d1)+")");
    var r=ft_spawn_dummy(hx+f.r-2,hy);ft_own_run(.3);var rubble=r.slow_time>0 && r.slow_factor<=C.rock_slow && r.hp==99999;ft_own_run(C.rock_s+.4);
    ft_check(rubble && array_length(fm_state().fx)==0,"Lawine: the rocks stay lying as rubble and slow who climbs over them; after three seconds they are gone");
    // --- Gnadenwoge
    ft_clear();a=ft_spawn_dummy(hx+100,hy);b=ft_spawn_dummy(hx+200,hy);z=ft_spawn_dummy(hx-100,hy);
    f=ft_own_cast(409,5,a);_pl.hp=max(1,_pl.max_hp-3);var hp0=_pl.hp;ft_own_run(.5);d1=99999-a.hp;var out=f.mode==5 && f.st==1 && f.n==2 && d1>0 && abs((99999-b.hp)-d1)<.01 && _pl.hp==hp0;ft_own_run(.7);
    ft_check(out && f.st==2 && abs(_pl.hp-min(_pl.max_hp,hp0+2*C.grace_heal))<.001 && z.hp==99999 && a.rx_el==5,
        "Gnadenwoge: it runs out as damage and comes home as healing, more for every enemy it struck ("+string(d1)+", healed "+string(_pl.hp-hp0)+")");
    ft_own_run(.5);gone=array_length(fm_state().fx)==0;
    // --- Geisterritt
    ft_clear();a=ft_spawn_dummy(hx+120,hy);b=ft_spawn_dummy(hx+200,hy);c=ft_spawn_dummy(hx+150,hy+2*C.ride_gap);z=ft_spawn_dummy(hx+150,hy+150);
    f=ft_own_cast(409,6,a);var row=f.mode==6 && array_length(f.riders)==C.ride_n;ft_own_run(1);d1=99999-a.hp;
    ft_check(gone && row && d1>0 && abs((99999-c.hp)-d1)<.01 && b.hp==99999 && z.hp==99999 && a.rx_el==6,
        "Geisterritt: the warriors storm ahead side by side; each strikes the first enemy in its lane and fades, who stands behind that one is spared ("+string(d1)+")");
    ft_own_run(.5);gone=array_length(fm_state().fx)==0;
    fm_reset();global.active_spells=[];repeat(9)learn_spell(409);en=spell_entry(409);fm_give(en,6);en.cooldown_timer=0;_pl.crit_chance=0;cast_spell(en,a);
    F=fm_state().fx;
    ft_check(gone && array_length(F)>0 && array_length(F[array_length(F)-1].riders)==C.ride_n+C.ride_more,"Geisterritt: they are gone after their run; from rank 6 eight of them storm");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, passive forms: the hero carries form _form with element _el (-1 none) at rank _lv and no other passive.
function ft_own_carry(_form,_el,_lv=1) {
    fm_reset();global.passive_spells=[];repeat(_lv)learn_spell(_form);var en=spell_entry(_form);if(_el>=0)fm_give(en,_el);
    ObjectPlayer.crit_chance=0; // learning applies the passives again: the hero's chance for a critical hit is back
    return en;
}
/// K62, form Aura (scripts/form_aura): catalogue and card, then what each of the seven abilities does.
function ft_aura_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(200,90);_pl.x=lane[0];_pl.y=lane[1]; // open ground round the hero for what carries and pushes
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_aura_cfg();
    _pl.crit_chance=0;global.active_spells=[];
    var FA=[700,304,702,703,704,705,706],okf=true;for(var i=0;i<7;i++)if(fm_fassung(501,i)!=FA[i])okf=false;
    var ic=spell_icon_source(704),vt=spell_values_text(704,1),v1=fm_pv_values(501,1),R=v1.radius;
    ft_check(okf && fm_own(700) && fm_own(706) && !fm_own(501) && !fm_own(304) && GetSpellData(703).type==2 && spell_title(501)=="Stahlkreis" && spell_title(705)=="Himmelsauge" && is_array(ic) && ic[1]==5
        && string_pos("Steine",vt)>0 && string_pos("Brandherd",spell_values_text(700,1))>0 && string_pos("Seele",spell_values_text(706,1))>0 && pv3_values(704,3).radius==fm_pv_values(501,3).radius && fm_pv_values(501,9).radius>R,
        "Aura: every element has an ability of its own, with its icon and its numbers; Eis stays the Frosthauch");
    // --- Stahlkreis
    ft_clear();var a=ft_spawn_dummy(hx+40,hy),z=ft_spawn_dummy(hx+R+120,hy);
    var en=ft_own_carry(501,-1);ft_own_run(1.1);var la=99999-a.hp;ft_own_run(1);
    ft_check(en.id==501 && la>0 && abs((99999-a.hp)-2*la)<.01 && z.hp==99999 && a.rx_el==-1 && fm_au_state().mode==-1,
        "Stahlkreis: once a second everyone in the ring is struck, nobody outside ("+string(la)+")");
    // --- Funkenflug
    ft_clear();a=ft_spawn_dummy(hx+50,hy);z=ft_spawn_dummy(hx+R+120,hy);
    en=ft_own_carry(501,0);ft_own_run(.65);var U=fm_au_state(),fly=en.id==700 && array_length(U.sparks)==1 && array_length(U.fires)==0 && a.hp==99999;ft_own_run(.45);
    ft_check(fly && array_length(U.fires)>=1 && abs((99999-a.hp)-la*C.fire_part)<=.51 && a.burn_time>0 && a.rx_el==0 && z.hp==99999,
        "Funkenflug: a spark flies to an enemy near the hero; where it lands the ground burns and sets him on fire ("+string(99999-a.hp)+" of "+string(la)+", "+string([fly,array_length(U.fires),a.burn_time,a.rx_el])+")");
    ft_own_run(4);var cap=array_length(U.fires)>=2 && array_length(U.fires)<=C.fire_max && z.hp==99999;global.passive_spells=[];ft_own_run(.1);
    ft_check(cap && fm_au_state().mode==-9 && array_length(fm_au_state().fires)==0,"Funkenflug: the fires go out after their time; without the aura nothing is left");
    // --- Elmsfeuer
    ft_clear();a=ft_spawn_dummy(hx+40,hy);var b=ft_spawn_dummy(hx+130,hy),c=ft_spawn_dummy(hx+220,hy),d=ft_spawn_dummy(hx+310,hy);z=ft_spawn_dummy(hx,hy+R+200);
    en=ft_own_carry(501,2);ft_own_run(1.1);
    ft_check(en.id==702 && abs((99999-a.hp)-la*C.elm_part)<=.51 && abs((99999-a.hp)-(99999-b.hp))<.01 && abs((99999-b.hp)-(99999-c.hp))<.01 && d.hp==99999 && z.hp==99999 && a.shock_time>0 && c.rx_el==2,
        "Elmsfeuer: a spark jumps to an enemy in the circle and on to two more, also beyond the circle ("+string([la,99999-a.hp,99999-b.hp,99999-c.hp,99999-d.hp,99999-z.hp,a.shock_time,c.rx_el])+")");
    ft_clear();a=ft_spawn_dummy(hx+40,hy);b=ft_spawn_dummy(hx+130,hy);c=ft_spawn_dummy(hx+220,hy);d=ft_spawn_dummy(hx+310,hy);z=ft_spawn_dummy(hx+R+60,hy+140);
    en=ft_own_carry(501,2,4);ft_own_run(1.1);var four=d.hp<99999;a.x=hx+R+300;b.x=hx+R+390;c.x=hx+R+480;d.x=hx+R+570;var hz=z.hp,ha=a.hp;ft_own_run(2.2);
    ft_check(four && z.hp==hz && a.hp==ha,"Elmsfeuer: from rank 4 on it reaches a fourth enemy; with nobody in the circle it waits");
    // --- Windspiel
    ft_clear();a=ft_spawn_dummy(hx+R*C.wind_orbit,hy);z=ft_spawn_dummy(hx+R+160,hy);
    en=ft_own_carry(501,3);ft_own_run(.3);var up=en.id==703 && a.fm_lift>0 && abs((99999-a.hp)-la*C.wind_part)<=.51;ft_own_run(.7);
    var down=a.fm_lift==0 && point_distance(a.x,a.y,hx+R*C.wind_orbit,hy)>30 && abs(point_distance(a.x,a.y,hx,hy)-R*C.wind_orbit)<6 && a.hit_stun>=C.wind_stun,h1=a.hp;ft_own_run(1.4);
    ft_check(up && down && a.hp==h1 && a.rx_el==3 && z.hp==99999,"Windspiel: a whirl strikes an enemy, carries it along the circle and drops it elsewhere; it is not taken again at once ("+string(99999-h1)+")");
    // --- Grenzsteine
    var sx=hx+lengthdir_x(R*C.stone_orbit,45),sy=hy+lengthdir_y(R*C.stone_orbit,45);
    ft_clear();a=ft_spawn_dummy(sx+3,sy);z=ft_spawn_dummy(hx+R+160,hy+100);
    en=ft_own_carry(501,4);ft_own_run(.1);var out=en.id==704 && point_distance(a.x,a.y,sx,sy)>=C.stone_r+7 && abs((99999-a.hp)-la*C.stone_part)<=.51 && a.hit_stun>=C.stone_stun,h2=a.hp;ft_own_run(.5);
    var once=a.hp==h2,ax=a.x;repeat(10){_pl.x+=4;ft_own_run(.05);}
    ft_check(out && once && a.x>ax+30 && z.hp==99999 && a.rx_el==4,"Grenzsteine: a stone pushes an enemy out of its place, strikes it once a second and makes it stagger; the stones walk with the hero ("+string([la,99999-h2,out,once,a.x-ax,a.hit_stun,point_distance(a.x,a.y,sx,sy)])+")");
    _pl.x=hx;
    // --- Himmelsauge
    ft_clear();a=ft_spawn_dummy(hx+40,hy);b=ft_spawn_dummy(hx-40,hy);b.hp=199999;b.max_hp=199999;z=ft_spawn_dummy(hx+R+120,hy);z.hp=299999;z.max_hp=299999;
    en=ft_own_carry(501,5);ft_own_run(.3);var one=en.id==705 && abs((199999-b.hp)-la*C.eye_part)<=.51 && a.hp==99999;ft_own_run(1);var n5=(199999-b.hp)/(la*C.eye_part);
    b.x=hx+R+300;ft_own_run(.35);U=fm_au_state();
    ft_check(one && n5>=4 && n5<=6 && a.hp<99999 && instance_exists(U.eye) && U.eye.id==a.id && z.hp==299999 && b.rx_el==5,
        "Himmelsauge: the eye burns the strongest enemy in the circle four times a second and turns to the next when that one leaves ("+string(n5)+" hits, "+string([la,one,99999-a.hp,instance_exists(U.eye),b.rx_el])+")");
    // --- Totenkranz
    ft_clear();a=ft_spawn_dummy(hx+40,hy);z=ft_spawn_dummy(hx+R+120,hy);
    en=ft_own_carry(501,6);ft_own_run(1.1);var weak=en.id==706 && abs((99999-a.hp)-la*C.soul_base)<=.51;
    for(var i=0;i<3;i++){var w=ft_spawn_dummy(hx-30+i*10,hy+20);fm_on_death(w);instance_destroy(w);}
    fm_on_death(z);U=fm_au_state();var three=array_length(U.souls)==3,h3=a.hp;ft_own_run(1);
    ft_check(weak && three && abs((h3-a.hp)-la*(C.soul_base+3*C.soul_part))<=.51 && z.hp==99999 && a.rx_el==6,
        "Totenkranz: who dies in the circle leaves a soul, nobody outside; every soul makes the strike stronger ("+string([la,h3-a.hp,weak,three,array_length(U.souls)])+")");
    for(var i=0;i<10;i++)fm_on_death(a);var full=array_length(U.souls)==C.soul_max;global.round_seconds+=C.soul_s+1;ft_own_run(.1);
    ft_check(full && array_length(U.souls)==0,"Totenkranz: at most eight souls, and each fades after its time");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, form Schild (scripts/form_schild): catalogue and card, then what each of the five abilities does.
function ft_schild_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(200,90);_pl.x=lane[0];_pl.y=lane[1];
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,keep_f=_pl.facing_direction,hx=_pl.x,hy=_pl.y,C=fm_schild_cfg();
    _pl.crit_chance=0;global.active_spells=[];
    var FA=[710,302,712,713,310,303,716],okf=true;for(var i=0;i<7;i++)if(fm_fassung(502,i)!=FA[i])okf=false;
    var ic=spell_icon_source(713),v1=fm_pv_values(502,1),cap=v1.capacity;
    ft_check(okf && fm_own(710) && fm_own(716) && !fm_own(502) && !fm_own(302) && spell_title(502)=="Eisenhuelle" && spell_title(712)=="Blitzableiter" && is_array(ic) && ic[1]==4
        && string_pos("Geschosse",spell_values_text(713,1))>0 && string_pos("Schatten",spell_values_text(716,1))>0 && pv3_values(710,3).capacity==fm_pv_values(502,3).capacity,
        "Schild: fire, lightning, wind and darkness have an ability of their own, with icon and numbers; three Fassungen stay");
    // --- Eisenhuelle
    ft_clear();var a=ft_spawn_dummy(hx+50,hy),z=ft_spawn_dummy(hx+v1.radius+140,hy);
    var en=ft_own_carry(502,-1);ft_own_run(.1);var sh=fm_state().shield,full=sh.cur==cap && sh.max==cap;
    var r1=fm_absorb(_pl,5),part=r1==0 && sh.cur==cap-5 && a.hp==99999,r2=fm_absorb(_pl,cap),lb=99999-a.hp;
    ft_check(en.id==502 && full && part && r2==5 && sh.cur==0 && lb>0 && z.hp==99999,"Eisenhuelle: the shell takes hits until it is empty; when it breaks it strikes everyone near ("+string(lb)+")");
    ft_own_run(v1.recharge+1.3);
    ft_check(sh.cur==sh.max && sh.max==cap,"Eisenhuelle: after seven seconds without a hit it is full again");
    // --- Flammenschild
    ft_clear();a=ft_spawn_dummy(hx+50,hy);var b=ft_spawn_dummy(hx-50,hy);z=ft_spawn_dummy(hx+v1.radius+140,hy);
    en=ft_own_carry(502,0);ft_own_run(.1);sh=fm_state().shield;fm_hit_by(a);fm_absorb(_pl,3);
    var lit=en.id==710 && abs((99999-a.hp)-lb*C.fire_part)<=.51 && a.burn_time>0 && b.hp==99999 && a.rx_el==0,ha=a.hp;fm_hit_by(a);fm_absorb(_pl,99);
    ft_check(lit && abs((ha-a.hp)-lb*(1+C.fire_part))<=1.01 && abs((99999-b.hp)-lb)<.01 && b.burn_time>0 && z.hp==99999,"Flammenschild: who strikes the shell catches fire; when it breaks it sets everyone near on fire ("+string([lb,lit,ha-a.hp,99999-b.hp,b.burn_time,99999-z.hp])+")");
    // --- Blitzableiter
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx+150,hy);var c=ft_spawn_dummy(hx+240,hy),d=ft_spawn_dummy(hx+330,hy);
    en=ft_own_carry(502,2);ft_own_run(.1);sh=fm_state().shield;fm_hit_by(a);fm_absorb(_pl,3);
    var back=en.id==712 && abs((99999-a.hp)-lb*C.rod_part)<=.51 && abs((99999-a.hp)-(99999-c.hp))<.01 && b.hp<99999 && d.hp==99999 && a.shock_time>0 && array_length(sh.zaps)==3 && c.rx_el==2;
    ha=a.hp;ft_own_run(.1);fm_absorb(_pl,3);
    ft_check(back && a.hp<ha,"Blitzableiter: every hit the shell takes jumps back as a bolt to the attacker and two more; without an attacker to the nearest enemy");
    // --- Gegenwind
    ft_clear();a=ft_spawn_dummy(hx+50,hy);b=ft_spawn_dummy(hx-50,hy);
    en=ft_own_carry(502,3);ft_own_run(.1);sh=fm_state().shield;_pl.facing_direction=0;
    fm_hit_by(b);var rb=fm_absorb(_pl,4),behind=rb==4 && sh.cur==cap;fm_hit_by(a);var rf=fm_absorb(_pl,4);
    var bf={x:hx+30,y:hy-10,vx:-200,vy:0,damage:5,owner:a},bb={x:hx-30,y:hy-10,vx:200,vy:0,damage:5,owner:b};
    var sent=fm_schild_bullet(bf,_pl),kept=!fm_schild_bullet(bb,_pl),shots=array_length(fm_state().shots);ft_own_run(.4);
    ft_check(en.id==713 && behind && rf==0 && sent && kept && shots==1 && abs((99999-a.hp)-lb*C.wind_back)<=.51 && b.hp==99999,
        "Gegenwind: the wall takes what comes from the front, not from behind; a shot from the front flies back to its owner");
    ha=a.hp;fm_hit_by(a);fm_absorb(_pl,99);
    ft_check(abs((ha-a.hp)-lb*C.wind_gust)<=.51 && a.knock_vx>0 && b.knock_vx<0 && a.rx_el==3,"Gegenwind: when it breaks a gust strikes everyone near and pushes them away");
    // --- Schattenzwilling
    ft_clear();a=ft_spawn_dummy(hx+50,hy);
    en=ft_own_carry(502,6);ft_own_run(.1);sh=fm_state().shield;fm_absorb(_pl,99);var tw=is_struct(sh.twin) && sh.twin.x==hx;ft_own_run(.1);
    var lure=fm_lure_on() && is_struct(fm_lure_goal(a));ft_own_run(C.twin_s+.2);
    ft_check(en.id==716 && tw && lure && abs((99999-a.hp)-lb*C.twin_part)<=.51 && !is_struct(sh.twin) && !fm_lure_on(),"Schattenzwilling: when the shell breaks a shadow stays and draws the enemies to it for four seconds");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.facing_direction=keep_f;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, form Begleiter (scripts/form_begleiter): catalogue and card, then what each of the five companions does.
function ft_begleiter_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(260,90);_pl.x=lane[0];_pl.y=lane[1]; // open ground for the companions to run on
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,keep_f=_pl.facing_direction,hx=_pl.x,hy=_pl.y,C=fm_begleiter_cfg();
    _pl.crit_chance=0;global.active_spells=[];_pl.facing_direction=0;
    var FA=[720,721,722,305,311,306,726],okf=true;for(var i=0;i<7;i++)if(fm_fassung(503,i)!=FA[i])okf=false;
    var ic=spell_icon_source(722),vt=spell_values_text(720,1);
    ft_check(okf && fm_own(720) && fm_own(726) && !fm_own(503) && !fm_own(305) && GetSpellData(721).type==2 && spell_title(503)=="Eisenhund" && spell_title(726)=="Schattenkatze" && is_array(ic) && ic[1]==3
        && string_pos("brennt",vt)>0 && string_pos("friert",spell_values_text(721,1))>0 && string_pos("fest",spell_values_text(503,1))>0 && wesen_h("hund")>0 && wesen_h("katze")>0,
        "Begleiter: five companions of their own, each with its icon, its numbers and its figure; Wind, Erde and Licht stay Hirschgeist, Moosgolem and Lichtfee");
    // --- Eisenhund
    ft_clear();var a=ft_spawn_dummy(hx+80,hy),z=ft_spawn_dummy(hx+400,hy);
    ft_own_carry(503,-1);ft_own_run(1);var B=fm_bg_state(),d1=99999-a.hp;
    var bit=B.mode==-1 && B.st==2 && d1>0 && a.hit_stun>=C.hund_hold-.01 && z.hp==99999;ft_own_run(C.hund_hold+.2);
    ft_check(bit && B.st==0 && B.cd>0 && 99999-a.hp>d1 && a.rx_el==-1,
        "Eisenhund: it runs at the enemy nearest to the hero, bites and holds it fast; the held enemy is bitten on, then the dog rests ("+string(d1)+", "+string(99999-a.hp)+")");
    // --- Glutmotte
    ft_clear();a=ft_spawn_dummy(hx+120,hy);var b=ft_spawn_dummy(hx+142,hy+6);z=ft_spawn_dummy(hx+120,hy+200);
    ft_own_carry(503,0);ft_own_run(2.2);B=fm_bg_state();
    ft_check(B.mode==0 && B.st==2 && a.hp<99999 && a.burn_time>0 && a.burn_spell_id==720 && b.burn_time>0 && b.hp==99999 && z.burn_time<=0 && z.hp==99999 && a.rx_el==0,
        "Glutmotte: it sits on an enemy and makes it a torch: struck again and again and burning; who touches the torch burns too ("+string(99999-a.hp)+")");
    ft_own_run(C.motte_s-.5);
    ft_check(B.st==0 && B.cd>0,"Glutmotte: after four seconds it leaves its torch and looks for the next");
    // --- Schneehermelin
    ft_clear();a=ft_spawn_dummy(hx+100,hy);z=ft_spawn_dummy(hx+400,hy);
    ft_own_carry(503,1);ft_own_run(1);B=fm_bg_state();d1=99999-a.hp;
    var one=B.mode==1 && d1>0 && a.slow_time>0 && a.slow_factor<=C.herm_slow && a.fm_herm_n==1 && !(variable_instance_exists(a,"elem_frozen_until") && a.elem_frozen_until>global.round_seconds);
    ft_own_run(4);
    ft_check(one && abs((99999-a.hp)-3*d1)<.01 && variable_instance_exists(a,"elem_frozen_until") && a.elem_frozen_until>global.round_seconds && a.hit_stun>=C.herm_freeze_s-.01 && a.fm_herm_n==0 && z.hp==99999 && a.rx_el==1,
        "Schneehermelin: it darts to the nearest enemy and bites; every bite slows, the third freezes ("+string(d1)+", "+string(99999-a.hp)+")");
    // --- Blitzwiesel
    ft_clear();a=ft_spawn_dummy(hx+300,hy);z=ft_spawn_dummy(hx+60,hy);
    ft_own_carry(503,2);ft_own_run(.6);B=fm_bg_state();var idle=B.mode==2 && a.hp==99999 && z.hp==99999;
    fm_hit_by(a);fm_absorb(_pl,1);d1=99999-a.hp;var st1=a.hit_stun>=C.wiesel_stun-.01 && a.shock_time>0 && B.show>0;
    fm_hit_by(a);fm_absorb(_pl,1);var once=99999-a.hp==d1;ft_own_run(fm_pv_values(503,1).every+.1);fm_absorb(_pl,1);var none=z.hp==99999;fm_hit_by(z);fm_absorb(_pl,1);
    ft_check(idle && d1>0 && st1 && once && none && 99999-a.hp==d1 && z.hp<99999 && a.rx_el==2,
        "Blitzwiesel: unseen until the hero is struck; then it strikes and stuns who struck him, however far away, and only once in a while ("+string(d1)+")");
    // --- Schattenkatze
    ft_clear();a=ft_spawn_dummy(hx+100,hy);z=ft_spawn_dummy(hx+400,hy);
    ft_own_carry(503,6);_pl.hp=max(1,_pl.max_hp-30);var h0=_pl.hp;ft_own_run(1.2);B=fm_bg_state();
    ft_check(B.mode==6 && a.hp<99999 && variable_instance_exists(a,"curse_until") && a.curse_until>global.round_seconds && _pl.hp>h0 && z.hp==99999 && a.rx_el==6,
        "Schattenkatze: it prowls round the hero and leaps at the nearest enemy: struck and cursed, and the hero gets a little life ("+string(99999-a.hp)+", +"+string(_pl.hp-h0)+")");
    global.passive_spells=[];ft_own_run(.1);
    ft_check(fm_bg_state().mode==-9,"Begleiter: without the passive the companion is gone");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.facing_direction=keep_f;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, tests: the hero's roll begins (the Schritt hears it), runs _n steps of 8 pixels to the right and ends.
function ft_roll(_pl,_n=10) {
    _pl.dodge_direction=0;_pl.dodge_timer=.16;fm_on_roll(_pl);
    repeat(_n){if(_pl.dodge_timer<=.001)break;_pl.x+=8;ft_own_run(.05);}
    _pl.dodge_timer=0;ft_own_run(.05);
}
/// K62, form Schritt (scripts/form_schritt): catalogue and card, then what each of the seven abilities does.
function ft_schritt_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(260,130);_pl.x=lane[0];_pl.y=lane[1]; // open ground for the rolls
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,keep_d=_pl.dodge_timer,keep_i=_pl.slide_iframe_time,hx=_pl.x,hy=_pl.y,C=fm_schritt_cfg();
    _pl.crit_chance=0;global.active_spells=[];_pl.jump_height=0;
    var FA=[730,731,732,733,734,735,307],okf=true;for(var i=0;i<7;i++)if(fm_fassung(504,i)!=FA[i])okf=false;
    var ic=spell_icon_source(734),D=fm_pv_values(504,1).damage;
    ft_check(okf && fm_own(730) && fm_own(735) && !fm_own(504) && !fm_own(307) && GetSpellData(732).type==2 && spell_title(504)=="Riposte" && spell_title(735)=="Dreigestirn" && is_array(ic) && ic[1]==5
        && string_pos("Waffenhieb",spell_values_text(504,1))>0 && string_pos("Dreieck",spell_values_text(735,1))>0 && string_pos("Flammenspur",spell_values_text(730,1))>0,
        "Schritt: every element has an ability of its own, with its icon and its numbers; Dunkelheit stays the Geisterschritt");
    // --- Riposte
    ft_clear();var a=ft_spawn_dummy(hx+40,hy),z=ft_spawn_dummy(hx+40,hy+120);
    ft_own_carry(504,-1);ft_own_run(.05);var U=fm_sr_state(),k0=fm_schritt_factor(0,_pl);
    spell_event_perfect_dodge(_pl);var kk=C.rip_k+C.rip_k_lv,armed=U.rip>global.round_seconds && fm_schritt_factor(101,_pl)==1;
    apply_attack_damage(a,10,_pl,0);var d1=99999-a.hp,same=fm_schritt_factor(0,_pl)==kk;ft_own_run(.3);apply_attack_damage(z,10,_pl,0);
    spell_event_perfect_dodge(_pl);ft_own_run(C.rip_s+.2);
    ft_check(k0==1 && armed && d1>=round(10*kk)-1 && same && 99999-z.hp<d1 && U.rip==0 && fm_schritt_factor(0,_pl)==1,
        "Riposte: after a roll through a blow the next weapon blow is far stronger, for everyone this one blow strikes; then it is spent, and unused it is forgotten ("+string(d1)+", "+string(99999-z.hp)+")");
    // --- Glutrolle
    ft_clear();a=ft_spawn_dummy(hx+40,hy);z=ft_spawn_dummy(hx+40,hy+120);
    ft_own_carry(504,0);ft_roll(_pl);U=fm_sr_state();d1=99999-a.hp;var trail=array_length(U.trail);ft_own_run(.6);
    ft_check(U.mode==0 && d1>0 && a.burn_time>0 && trail>=4 && 99999-a.hp>d1 && z.hp==99999 && a.rx_el==0,
        "Glutrolle: who the hero rolls through is struck and burns; the flames behind him strike on ("+string(d1)+", "+string(99999-a.hp)+")");
    ft_own_run(C.glut_trail_s+.2);
    ft_check(array_length(U.trail)==0,"Glutrolle: the trail of flames is gone after a moment");
    _pl.x=hx;
    // --- Frostbild
    ft_clear();a=ft_spawn_dummy(hx-20,hy);var b=ft_spawn_dummy(hx+40,hy+30);z=ft_spawn_dummy(hx+40,hy+190);
    ft_own_carry(504,1);ft_roll(_pl);U=fm_sr_state();
    var img=is_struct(U.img) && U.img.x==hx && array_length(fm_state().lures)>0 && a.hp==99999;ft_own_run(C.frost_break+.1);
    ft_check(U.mode==1 && img && !is_struct(U.img) && a.hp<99999 && b.hp<99999 && a.hit_stun>=C.frost_freeze_s-.01 && a.elem_frozen_until>global.round_seconds && z.hp==99999 && a.rx_el==1,
        "Frostbild: an image of ice stays where the roll began and lures; struck at, it breaks: everyone round it is struck and frozen ("+string(99999-a.hp)+")");
    _pl.x=hx;
    // --- Kurzschluss
    ft_clear();a=ft_spawn_dummy(hx+40,hy+10);z=ft_spawn_dummy(hx+40,hy+120);
    ft_own_carry(504,2);_pl.slide_iframe_time=0;_pl.dodge_direction=0;_pl.dodge_timer=.16;fm_on_roll(_pl);U=fm_sr_state();
    var jump=_pl.x-hx,there=jump>=60 && _pl.dodge_timer<.01 && _pl.slide_iframe_time>=.15 && a.hp==99999;_pl.dodge_timer=0;ft_own_run(.05);
    ft_check(U.mode==2 && there && a.hp<99999 && a.shock_time>0 && z.hp==99999 && a.rx_el==2,
        "Kurzschluss: the hero is at the end of his roll at once and stays protected; the way discharges into who stands at it ("+string(round(jump))+" px, "+string(99999-a.hp)+")");
    _pl.x=hx;_pl.slide_iframe_time=0;
    // --- Luftsprung
    ft_clear();a=ft_spawn_dummy(hx+110,hy+10);z=ft_spawn_dummy(hx+80,hy+190);
    ft_own_carry(504,3);_pl.dodge_direction=0;_pl.dodge_timer=.16;fm_on_roll(_pl);U=fm_sr_state();
    var longer=abs(_pl.dodge_timer-C.luft_s)<.001;_pl.dodge_timer=C.luft_s*.5;_pl.x=hx+40;ft_own_run(.05);var high=_pl.jump_height>C.luft_h*.8 && a.hp==99999;
    _pl.x=hx+80;_pl.dodge_timer=0;ft_own_run(.05);
    ft_check(U.mode==3 && longer && high && _pl.jump_height==0 && a.hp<99999 && a.knock_vx>0 && z.hp==99999 && a.rx_el==3,
        "Luftsprung: the roll is a long, high leap; where the hero lands, a gust strikes everyone round him and sweeps them away ("+string(99999-a.hp)+")");
    _pl.x=hx;
    // --- Felskugel
    ft_clear();a=ft_spawn_dummy(hx+40,hy+8);z=ft_spawn_dummy(hx+40,hy+120);
    ft_own_carry(504,4);ft_roll(_pl);U=fm_sr_state();d1=99999-a.hp;
    ft_check(U.mode==4 && abs(d1-D*C.fels_part)<=1 && a.hit_stun>=C.fels_stun-.01 && a.knock_vx>0 && a.knock_vy>0 && z.hp==99999 && a.rx_el==4,
        "Felskugel: who the boulder meets is struck once, thrown aside and staggers ("+string(d1)+")");
    _pl.x=hx;
    // --- Dreigestirn
    ft_clear();a=ft_spawn_dummy(hx+60,hy+35);z=ft_spawn_dummy(hx+60,hy-70);
    ft_own_carry(504,5);U=fm_sr_state();
    _pl.dodge_timer=.16;fm_on_roll(_pl);_pl.dodge_timer=0;ft_own_run(.05);_pl.x=hx+120;_pl.dodge_timer=.16;fm_on_roll(_pl);_pl.dodge_timer=0;ft_own_run(.05);
    var two=array_length(U.stars)==2 && !is_struct(U.tri) && a.hp==99999;_pl.x=hx+60;_pl.y=hy+100;_pl.dodge_timer=.16;fm_on_roll(_pl);_pl.dodge_timer=0;ft_own_run(.05);
    var closed=is_struct(U.tri) && array_length(U.stars)==0 && a.hp==99999;ft_own_run(C.stern_wait+.1);
    ft_check(U.mode==5 && two && closed && abs((99999-a.hp)-D*C.stern_part)<=1 && z.hp==99999 && a.rx_el==5,
        "Dreigestirn: every roll leaves a star; the third closes the triangle, and everything in it is struck from above ("+string(99999-a.hp)+")");
    ft_own_run(.6);_pl.x=hx;_pl.y=hy;
    ft_check(!is_struct(U.tri) && array_length(U.stars)==0,"Dreigestirn: the triangle is gone after its strike");
    global.passive_spells=[];ft_own_run(.1);
    ft_check(fm_sr_state().mode==-9,"Schritt: without the passive the roll is a roll again");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.dodge_timer=keep_d;_pl.slide_iframe_time=keep_i;_pl.jump_height=0;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
/// K62, form Wall (scripts/form_wall): catalogue and card, then what each of the seven abilities does.
function ft_wall_checks(_pl) {
    var keep_x=_pl.x,keep_y=_pl.y,lane=ft_free_lane(260,90);_pl.x=lane[0];_pl.y=lane[1];
    var keep_a=global.active_spells,keep_p=global.passive_spells,keep_c=_pl.crit_chance,keep_t=global.round_seconds,keep_hp=_pl.hp,hx=_pl.x,hy=_pl.y,C=fm_wall_cfg();
    _pl.crit_chance=0;global.active_spells=[];
    var FA=[740,741,742,743,308,745,746],okf=true;for(var i=0;i<7;i++)if(fm_fassung(505,i)!=FA[i])okf=false;
    var ic=spell_icon_source(743),D=fm_pv_values(505,1).damage,ev=fm_pv_values(505,1).every;
    ft_check(okf && fm_own(740) && fm_own(746) && !fm_own(505) && !fm_own(308) && GetSpellData(742).type==2 && spell_title(505)=="Vergeltung" && spell_title(746)=="Seelenpfand" && is_array(ic) && ic[1]==4
        && string_pos("Klinge",spell_values_text(505,1))>0 && string_pos("Eisnadeln",spell_values_text(741,1))>0 && string_pos("Seelen",spell_values_text(746,1))>0,
        "Wall: every element has an ability of its own, with its icon and its numbers; Erde stays the Dornenwall");
    // --- Vergeltung
    ft_clear();var a=ft_spawn_dummy(hx+20,hy),b=ft_spawn_dummy(hx+60,hy),z=ft_spawn_dummy(hx+300,hy);
    ft_own_carry(505,-1);ft_own_run(.05);var U=fm_wl_state();
    fm_touch(_pl,a);fm_touch(_pl,a);var one=U.blades==1;repeat(3){global.round_seconds+=ev+.1;fm_touch(_pl,a);}
    var four=U.blades==4 && a.hp==99999;global.round_seconds+=ev+.1;fm_touch(_pl,a);
    ft_check(U.mode==-1 && one && four && U.blades==0 && U.whirl>0 && abs((99999-a.hp)-D*C.ven_part)<=1 && b.hp==a.hp && z.hp==99999 && a.rx_el==-1,
        "Vergeltung: every touch loads a blade, the same enemy only once in a while; the fifth lets them whirl and strikes everyone near ("+string(99999-a.hp)+")");
    // --- Stichflamme
    ft_clear();a=ft_spawn_dummy(hx+60,hy);b=ft_spawn_dummy(hx+120,hy);var c=ft_spawn_dummy(hx+60,hy+70);z=ft_spawn_dummy(hx+300,hy);
    ft_own_carry(505,0);ft_own_run(.05);U=fm_wl_state();fm_touch(_pl,a);var quiet=a.hp==99999;
    fm_hit_by(a);fm_absorb(_pl,3);var d1=99999-a.hp;fm_hit_by(a);fm_absorb(_pl,3);
    ft_check(U.mode==0 && quiet && d1>0 && 99999-a.hp==d1 && 99999-b.hp==d1 && a.burn_time>0 && b.burn_time>0 && c.hp==99999 && z.hp==99999 && array_length(U.jets)==1 && a.rx_el==0,
        "Stichflamme: who strikes the hero gets a jet of fire back; it goes through him and strikes who stands behind him, nobody beside ("+string(d1)+")");
    // --- Eisigel
    ft_clear();a=ft_spawn_dummy(hx+50,hy);b=ft_spawn_dummy(hx-50,hy);z=ft_spawn_dummy(hx+300,hy);
    ft_own_carry(505,1);ft_own_run(.05);U=fm_wl_state();fm_touch(_pl,a);var shot=array_length(U.needles)==C.igel_n && a.hp==99999;fm_touch(_pl,b);var lock=array_length(U.needles)==C.igel_n;
    ft_own_run(.6);
    ft_check(U.mode==1 && shot && lock && a.hp<99999 && b.hp==a.hp && a.slow_time>0 && a.slow_factor<=C.igel_slow && z.hp==99999 && array_length(U.needles)==0 && a.rx_el==1,
        "Eisigel: a touch sends needles of ice to all sides; each strikes and slows the first enemy in its way ("+string(99999-a.hp)+")");
    // --- Racheblitz
    ft_clear();a=ft_spawn_dummy(hx+400,hy);b=ft_spawn_dummy(hx+50,hy);z=ft_spawn_dummy(hx+50,hy+70);
    ft_own_carry(505,2);ft_own_run(.05);U=fm_wl_state();
    fm_hit_by(a);fm_absorb(_pl,3);d1=99999-a.hp;fm_hit_by(a);fm_absorb(_pl,3);var once=99999-a.hp==d1;fm_hit_by(b);fm_absorb(_pl,3);
    ft_check(U.mode==2 && d1>0 && once && a.shock_time>0 && a.hit_stun>=C.rache_stun-.01 && 99999-b.hp==d1 && z.hp==99999 && a.rx_el==2,
        "Racheblitz: who strikes the hero is struck by a bolt at once, however far away; the same enemy only once in a while ("+string(d1)+")");
    // --- Hebewind
    ft_clear();a=ft_spawn_dummy(hx+20,hy);z=ft_spawn_dummy(hx+300,hy);
    ft_own_carry(505,3);ft_own_run(.05);U=fm_wl_state();fm_touch(_pl,a);d1=99999-a.hp;var held=a.hit_stun>=C.hebe_s-.01 && array_length(U.lifted)==1;
    ft_own_run(.5);fm_touch(_pl,a);var up=a.fm_lift>C.hebe_h*.8 && 99999-a.hp==d1;ft_own_run(C.hebe_s);
    ft_check(U.mode==3 && d1>0 && held && up && a.fm_lift==0 && array_length(U.lifted)==0 && z.hp==99999 && a.rx_el==3,
        "Hebewind: who touches the hero is struck, lifted and hangs in the air for two seconds; then it comes down ("+string(d1)+")");
    // --- Suehne
    ft_clear();a=ft_spawn_dummy(hx+30,hy);b=ft_spawn_dummy(hx+60,hy);
    ft_own_carry(505,5);ft_own_run(.05);U=fm_wl_state();_pl.hp=max(1,_pl.max_hp-40);var h0=_pl.hp;
    fm_hit_by(a);var left=fm_absorb(_pl,12);fm_hit_by(a);fm_absorb(_pl,5);d1=99999-a.hp;var marked=left==12 && a.fm_suehne==17 && d1>0 && a.rx_el==5;
    b.hp=0;fm_on_death(b);ft_own_run(.05);var none=_pl.hp==h0;a.hp=0;fm_on_death(a);ft_own_run(.05); // the life comes back in the next step
    ft_check(U.mode==5 && marked && none && _pl.hp==h0+17 && array_length(U.motes)==1,
        "Suehne: who strikes the hero carries a mark; when he dies, the hero gets back the life he took, from nobody else ("+string(d1)+", +"+string(_pl.hp-h0)+")");
    // --- Seelenpfand
    ft_clear();a=ft_spawn_dummy(hx+20,hy);b=ft_spawn_dummy(hx+30,hy+10);
    ft_own_carry(505,6);ft_own_run(.05);U=fm_wl_state();
    fm_touch(_pl,a);fm_touch(_pl,b);var soul=U.souls==1 && a.hp<99999 && b.hp<99999;var l0=fm_absorb(_pl,9),l1=fm_absorb(_pl,9);
    var caught=l0==0 && l1==9 && U.souls==0;repeat(3){global.round_seconds+=C.pfand_every+.1;fm_touch(_pl,a);}
    ft_check(U.mode==6 && soul && caught && U.souls==C.pfand_max && a.rx_el==6,
        "Seelenpfand: who touches the hero is struck and loses a piece of its soul; a soul catches the next blow whole; at most two circle ("+string(99999-a.hp)+")");
    global.passive_spells=[];ft_own_run(.1);
    ft_check(fm_wl_state().mode==-9,"Wall: without the passive nothing answers");
    ft_clear();fm_reset();global.active_spells=keep_a;global.passive_spells=keep_p;_pl.crit_chance=keep_c;global.round_seconds=keep_t;_pl.hp=keep_hp;_pl.x=keep_x;_pl.y=keep_y;apply_passives(_pl);
}
