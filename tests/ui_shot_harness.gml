/// UI capture tool (prefix us, tag UISHOT), driven by `python tests/tools/run_native_harness.py uishot`.
/// Captures the talent tab of the pause menu for all four classes in five states: no talents, act 1 with the pointer on
/// the weapon core (info field), act 3 with an element on the core, act 3 with the pointer on a node of the right half
/// (the window at the left edge), act 3 zoomed in, the element ring of the core (K59). With the first class it also captures the drag menu of the element
/// containers (K57): ice held over the Aura (preview Frosthauch) and over the Feuerball (the swap), then the spells tab
/// with the first row chosen and under the pointer (tooltip), the fusion (K58: level-up card, spells tab, drag menu),
/// the run HUD and the death recap. A capture tool, not a
/// test: it only reports how many pictures it took. Pictures land in the work folder of the run
/// (uscapture-talents-<state>-<class>.png, uscapture-elements-drag*.png, uscapture-spells-row*.png, uscapture-*-fusion*.png,
/// uscapture-spells-line-hover.png: the pointer on an own reaction line, uscapture-hud-run*.png, ...).
function gp_key_down(_key) {return false;}
function gp_key_pressed(_key) {return global.us_press_key==_key;}
function gp_mouse_down(_button) {return false;}
function gp_mouse_pressed(_button) {return false;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x+200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return global.us_mx;}
function gp_gui_y(_device) {return global.us_my;}
function us_show_error(_msg,_abort=false) {show_debug_message("UISHOT_EXCEPTION show_error "+string(_msg));throw string(_msg);}
function us_init() {
    if(variable_global_exists("us_ready"))return;
    global.us_ready=true;global.us_classes=["Sword","Mage","Ranger","Samurai"];global.us_class=0;global.us_stage=0;global.us_frame=0;
    global.us_press_key=-1;global.us_mx=-100;global.us_my=-100;global.us_shot="";global.us_count=0;global.us_done=false;
}
function us_menu_tick() {
    us_init();global.us_press_key=-1;
    if(global.us_done){show_debug_message("UISHOT_RESULT "+json_stringify({passed:true,checks:global.us_count,failures:[]}));game_end();return;}
    if(global.us_stage!=0)return;
    menu_mode="main";run_resume_delete();menu_activate(0);menu_activate(global.us_class); // a new run, not the kept one (K74)
    global.us_stage=1;global.us_frame=0;menu_activate(0);
}
/// Mouse on a node of the talent map (screen position, also when zoomed).
function us_point_at(_id) {var L=talent_menu_layout(),p=talent_node_pos(L,talent_find(_id));global.us_mx=p.x;global.us_my=p.y;}
function us_controller_tick() {
    us_init();global.us_press_key=-1;
    if(!instance_exists(ObjectPlayer) || global.us_stage!=1)return;
    var cls=global.us_classes[global.us_class],f=++global.us_frame;
    ObjectPlayer.hp=ObjectPlayer.max_hp;global.next_levelup_time=999999;
    if(f==20){with(ObjectMonster)instance_destroy();global.us_press_key=ord("T");}
    if(f==24){talent_respec();global.us_mx=-100;global.us_my=-100;
        // node data for layout work outside the game: field, and per node of the net its talent, size, place and links
        var L=talent_menu_layout(),ns=tv3_nodes(L),out=[];
        for(var i=0;i<array_length(ns);i++){var n=ns[i],ad=[];for(var k=0;k<array_length(n.adj);k++)array_push(ad,ns[n.adj[k]].id);
            array_push(out,{id:n.id,talent:n.grp,name:n.d.name,area:talent_area(n.grp),size:n.size,big:n.big,mid:n.mid,hub:n.hub,x:n.x,y:n.y,r:n.r,links:ad,tree:n.d.tree});}
        show_debug_message("UISHOT_NODES "+json_stringify({cls:cls,fx:L.fx,fy:L.fy,fw:L.fw,fh:L.fh,nodes:out}));}
    if(f==28)global.us_shot="talents-0-"+cls;
    if(f==32){talent_test_preset(1);us_point_at(talent_core_id());}
    if(f==40)global.us_shot="talents-1-hover-"+cls;
    if(f==44){talent_test_preset(3);var core=talent_core_id();element_state().owned[$ talent_big_key(core,1)]=true;talent_big_set_active(core,1);global.us_mx=-100;global.us_my=-100;} // an owned version (K59)
    if(f==48)global.us_shot="talents-3-"+cls;
    // the window of a node in the right half moves to the left edge of the field (06.12.2026): the rightmost medium node;
    // the bar at its fullest: every element found with a four-digit stock (K59 as before K54), keys of the talent tab
    if(f==49){var L=talent_menu_layout(),ns=tv3_nodes(L),b=undefined;for(var i=0;i<array_length(ns);i++)if(ns[i].mid && (!is_struct(b) || ns[i].x>b.x))b=ns[i];if(is_struct(b)){global.us_mx=b.x;global.us_my=b.y;}
        var s=element_state();global.us_el_keep=json_stringify({seen:s.seen,total:s.total});for(var e=0;e<ELEMENT_COUNT;e++){s.seen[e]=true;s.total[e]=1234+e*1111;}}
    if(f==51)global.us_shot="talents-3-right-"+cls;
    if(f==52){global.us_mx=-100;global.us_my=-100;var s=element_state(),k=json_parse(global.us_el_keep);s.seen=k.seen;s.total=k.total;var L=talent_menu_layout(),p=talent_node_pos(L,talent_find(talent_core_id()));tv3_zoom_at(L,p.x,p.y,2);}
    if(f==56)global.us_shot="talents-3-zoom-"+cls;
    // the element ring of the weapon core (K59): all seven elements, the window shows wind (archetype of the forms) and its price
    // (every element found with a four-digit stock)
    if(f==57){tv3_zoom_reset();var S=tv3_state();S.radial=talent_core_id();S.el=3;S.confirm=-1;global.us_mx=-100;global.us_my=-100;
        var s=element_state();global.us_el_keep=json_stringify({seen:s.seen,total:s.total,owned:s.owned,active:s.active});for(var e=0;e<ELEMENT_COUNT;e++){s.seen[e]=true;s.total[e]=1234+e*1111;}
        s.seen[6]=false;s.owned[$ talent_big_key(S.radial,0)]=true;s.active[$ S.radial]="fire";} // fire active, ice owned, darkness not found yet ("?")
    if(f==59)global.us_shot="talents-ring-"+cls;
    if(f==60){tv3_state().radial="";var s=element_state(),k=json_parse(global.us_el_keep);s.seen=k.seen;s.total=k.total;s.owned=k.owned;s.active=k.active;}
    if(global.us_class==0)us_fusion_tick(f);
    if(f==(global.us_class==0 ? 136 : 60)){tv3_zoom_reset();global.us_stage=0;global.us_class++;if(global.us_class>=array_length(global.us_classes))global.us_done=true;round_end_to_title();}
}
/// Drag menu and spells tab captures (first class only, K57): Geschoss with fire (the Feuerball), Kette and Aura without
/// an element; the full ice container is held over the Aura (Frosthauch), then over the Feuerball (fire is replaced).
function us_fusion_tick(_f) {
    if(_f==60){tv3_zoom_reset();talent_menu_close();rx_reset();element_reset_run();global.us_mx=-100;global.us_my=-100;global.active_spells=[];global.passive_spells=[];
        learn_spell(401);learn_spell(404);learn_spell(501);var e=spell_entry(401);fm_give(e,0);e.level=9;spell_entry(404).level=5;}
    if(_f==62){var s=element_state();s.orb_full[1]=true;s.orb_full[2]=false;s.orb_n[1]=2;s.drain[3]=ELEMENT_DRAIN_S*.5; // K71: charges instead of filling
        edrag_open(1,false);var q=edrag_layout().slots[3];global.us_mx=q.x+52;global.us_my=q.y+30;} // the pointer moves onto the Aura
    if(_f==66)global.us_shot="elements-drag";
    if(_f==67){var q=edrag_layout().slots[0];global.us_mx=q.x+48;global.us_my=q.y+34;}
    if(_f==70)global.us_shot="elements-drag-swap";
    if(_f==71){edrag_link(edrag_layout(),3);global.us_mx=-100;global.us_my=-100;}
    if(_f==72)talent_menu_open();
    if(_f==74){pause_tab_set(PAUSE_TAB_SPELLS);global.mv3_spell_sel=0;}
    if(_f==78)global.us_shot="spells-row";
    if(_f==80){var L=mv3_layout(),r=mv3_spell_row_rect(mv3_spell_geometry(L),L,0);global.mv3_spell_sel=1;global.us_mx=r.x+r.w*.6;global.us_my=r.y+r.h/2;}
    if(_f==84)global.us_shot="spells-row-hover";
    // the pointer on the middle of the first own reaction line (09.12.2026): its window stands in the text area
    if(_f==86){var L=mv3_layout(),S=mv3_spell_geometry(L),G=mv3_element_geo(S.ex,L.ay,S.ew,L.ah),O=rx_owned();global.mv3_spell_sel=0;
        if(array_length(O.pairs)>0){var pa=mv3_element_pos(G,O.pairs[0][0]),pb=mv3_element_pos(G,O.pairs[0][1]);global.us_mx=(pa[0]+pb[0])*.5;global.us_my=(pa[1]+pb[1])*.5;}}
    if(_f==90)global.us_shot="spells-line-hover";
    // the fusion (K58): two actives of different elements on rank 9, the level-up offers it, the spells tab shows the
    // new ability, the drag menu refuses it an element
    if(_f==91){talent_menu_close();rx_reset();global.us_mx=-100;global.us_my=-100;
        global.active_spells=[{id:101,name:GetSpellData(101).name,type:"active",level:9,cooldown:0,cooldown_timer:0},{id:103,name:GetSpellData(103).name,type:"active",level:9,cooldown:0,cooldown_timer:0},
            {id:104,name:GetSpellData(104).name,type:"active",level:5,cooldown:0,cooldown_timer:0}];}
    if(_f==92){spell_choices_v2("levelup");for(var i=0;i<array_length(global.spell_options);i++)if(global.spell_options[i].type=="fusion")global.selected_spell_index=i;}
    if(_f==96)global.us_shot="levelup-fusion";
    if(_f==97){var offs=rx_offers();for(var i=0;i<array_length(offs);i++)if(offs[i].type=="fusion"){rx_take(offs[i]);break;}
        global.levelup_active=false;global.game_paused=false;global.spell_options=[];}
    if(_f==98)talent_menu_open();
    if(_f==100){pause_tab_set(PAUSE_TAB_SPELLS);global.mv3_spell_sel=0;}
    if(_f==104)global.us_shot="spells-fusion";
    if(_f==105){var L=mv3_layout(),r=mv3_spell_row_rect(mv3_spell_geometry(L),L,0);global.mv3_spell_sel=1;global.us_mx=r.x+r.w*.6;global.us_my=r.y+r.h/2;}
    if(_f==108)global.us_shot="spells-fusion-hover";
    if(_f==109){global.us_mx=-100;global.us_my=-100;talent_menu_close();}
    if(_f==110){var s=element_state();s.orb_full[1]=true;edrag_open(1,false);var q=edrag_layout().slots[0];global.us_mx=q.x+48;global.us_my=q.y+34;}
    if(_f==114)global.us_shot="elements-drag-fusion";
    if(_f==115)edrag_close();
    // damage meter (K70): some damage and healing, the Status tab with the large meter; the HUD and the end card show it too
    if(_f==115){run_stats_damage(0,4200);run_stats_damage(-3,900);global.rx_firing=true;run_stats_damage(-3,650);global.rx_firing=false;run_stats_damage(406,2600);run_stats_damage(103,1400);run_stats_heal(502,340);
        talent_menu_open();pause_tab_set(PAUSE_TAB_STATUS);}
    if(_f==117)global.us_shot="pause-status";
    // the run HUD over the world (base for HUD concept pictures, K57): six abilities, orbs at different fills
    if(_f==118){global.us_mx=-100;global.us_my=-100;talent_menu_close();var upl=ObjectPlayer;learn_spell(406);learn_spell(502);learn_spell(503);var s=element_state();for(var i=0;i<ELEMENT_COUNT;i++){s.orb_full[i]=(i==1);s.orb_n[i]=0;s.total[i]=[312,288,251,140,97,121,75][i];} // account 1284 like the concept
        // a few harmless enemies and particles around the hero
        for(var i=0;i<9;i++){var a=i*40+15,d=150+(i mod 3)*60,e=population_spawn_enemy_base(upl.x+lengthdir_x(d,a),upl.y+lengthdir_y(d*.7,a));if(instance_exists(e)){e.damage=0;e.base_move_speed=0;e.foe_heavy_on=false;}}
        for(var i=0;i<14;i++){var a=i*26,d=130+(i mod 4)*40;element_drop(upl.x+lengthdir_x(d,a),upl.y+lengthdir_y(d*.7,a),i mod ELEMENT_COUNT,false,1,1);}}
    if(_f==118){global.us_tp_keep=global.talent_points;global.talent_points=max(2,global.talent_points);} // unspent points: the hint "Talentpunkte [T]" (also in a run since K60)
    if(_f==119)global.us_shot="hud-run";
    if(_f==120)global.talent_points=global.us_tp_keep;
    // death recap (playtest 09.12.2026): a lethal hit with lives left (pause head), then with the last life (end card)
    var pl=ObjectPlayer;
    if(_f==120){run_lives_reset();global.hurt_log=[];global.hurt_lethal=undefined;pl.last_stand_used=true;pl.guard_time=0;
        pl.hp=pl.max_hp;player_receive_damage(pl,pl.max_hp*.3,"all",0,"Gegner im Nahkampf");player_receive_damage(pl,pl.max_hp*.25,"all",0,"Geschoss");
        player_receive_damage(pl,pl.max_hp*1.4,"all",0,hurt_hazard_name({kind:"forest_fairy"},false));} // the name the game gives a hazard
    if(_f==123)global.us_shot="life-lost";
    if(_f==124){global.game_paused=false;global.normal_pause_active=false;run_life_resume_step();pause_tab_set(0);}
    // the longest line (boss name, attack, hits before, lives) must fit the card (visual-qa 10.12.2026)
    if(_f==126){global.run_lives=1;pl.guard_time=0;pl.hp=pl.max_hp;player_receive_damage(pl,pl.max_hp*.3,"all",0,"Gegner im Nahkampf");player_receive_damage(pl,pl.max_hp*.25,"all",0,"Geschoss");
        player_receive_damage(pl,pl.max_hp*1.4,"all",hurt_config().boss_strike,"Hueter des Versunkenen Tempels: Flutwelle der sieben Koepfe");}
    if(_f==128){if(variable_global_exists("run_summary") && is_struct(global.run_summary))global.run_summary.t=9;}
    if(_f==132)global.us_shot="game-over";
}
function us_gui_capture_begin() {
    if(!variable_global_exists("us_shot") || global.us_shot=="")return;
    global.us_surface=surface_create(display_get_gui_width(),display_get_gui_height());
    surface_set_target(global.us_surface);draw_clear_alpha(c_black,1);
    // run HUD and drag menu shots: the world under the GUI (3D level: world surface plus pixel layer, as w3_capture)
    var hud=string_pos("hud",global.us_shot)==1;
    if(hud || string_pos("elements",global.us_shot)==1){var gw=display_get_gui_width(),gh=display_get_gui_height();
        if(w3_on() && surface_exists(global.w3.out))draw_surface_stretched(global.w3.out,0,0,gw,gh);
        gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);draw_surface_stretched(application_surface,0,0,gw,gh);gpu_set_blendmode(bm_normal);
        // the world alone (concept pictures paint over parts of the HUD), then the run HUD (drawn by ObjectOverlay in the game)
        if(hud){surface_save(global.us_surface,"uscapture-"+global.us_shot+"-world.png");hud_draw();}}
}
function us_gui_capture_end() {
    if(!variable_global_exists("us_shot") || global.us_shot=="" || !surface_exists(global.us_surface))return;
    surface_reset_target();surface_save(global.us_surface,"uscapture-"+global.us_shot+".png");
    draw_surface(global.us_surface,0,0);surface_free(global.us_surface);global.us_shot="";global.us_count++;
}
function us_world_capture() {}
