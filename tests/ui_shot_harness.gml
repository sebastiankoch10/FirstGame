/// UI capture tool (prefix us, tag UISHOT), driven by `python tests/tools/run_native_harness.py uishot`.
/// Captures the talent tab of the pause menu for all four classes in five states: no talents, act 1 with the pointer on
/// the weapon core (info field), act 3 with an element on the core, act 3 with the pointer on a node of the right half
/// (the window at the left edge), act 3 zoomed in. With the first class it also captures a
/// fusion (03.12.2026): the level-up with the fusion card chosen, the spells tab with the fused row chosen, and the same
/// row under the pointer (tooltip). A capture tool, not a test: it only reports how many pictures it took. Pictures land in
/// the work folder of the run (uscapture-talents-<state>-<class>.png, uscapture-levelup-fusion.png, uscapture-spells-fusion*.png,
/// uscapture-spells-line-hover.png: the pointer on an own reaction line).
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
    global.forest_2d=true; // the 2D forest (Room1): this suite checks it until it is removed (level_room, 06.12.2026)
    menu_mode="main";menu_activate(0);menu_activate(global.us_class);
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
        // node data for layout work outside the game: field, and per node area, size, depth, lane, position, requirements
        var L=talent_menu_layout(),ns=tv3_nodes(L),out=[];
        for(var i=0;i<array_length(ns);i++){var n=ns[i],rq=[];for(var k=0;k<array_length(n.d.req);k++)array_push(rq,n.d.req[k][0]);
            array_push(out,{id:n.id,name:n.d.name,area:n.area,size:n.size,big:n.big,mid:n.mid,depth:n.depth,lane:n.lane,x:n.x,y:n.y,r:n.r,max:n.d.max,req:rq,tree:n.d.tree});}
        show_debug_message("UISHOT_NODES "+json_stringify({cls:cls,fx:L.fx,fy:L.fy,fw:L.fw,fh:L.fh,nodes:out}));}
    if(f==28)global.us_shot="talents-0-"+cls;
    if(f==32){talent_test_preset(1);us_point_at(talent_core_id());}
    if(f==40)global.us_shot="talents-1-hover-"+cls;
    if(f==44){talent_test_preset(3);var s=element_state(),core=talent_core_id();s.owned[$ talent_big_key(core,1)]=true;s.active[$ core]=element_definitions()[1].id;apply_passives(ObjectPlayer);global.us_mx=-100;global.us_my=-100;}
    if(f==48)global.us_shot="talents-3-"+cls;
    // the window of a node in the right half moves to the left edge of the field (06.12.2026): the rightmost medium node;
    // the bar at its fullest: every element found with a four-digit stock, keys of the title menu (edit mode)
    if(f==49){var L=talent_menu_layout(),ns=tv3_nodes(L),b=undefined;for(var i=0;i<array_length(ns);i++)if(ns[i].mid && (!is_struct(b) || ns[i].x>b.x))b=ns[i];if(is_struct(b)){global.us_mx=b.x;global.us_my=b.y;}
        var s=element_state();global.us_el_keep=json_stringify({seen:s.seen,total:s.total});for(var e=0;e<ELEMENT_COUNT;e++){s.seen[e]=true;s.total[e]=1234+e*1111;}global.talent_edit_override=true;}
    if(f==51)global.us_shot="talents-3-right-"+cls;
    if(f==52){global.us_mx=-100;global.us_my=-100;var s=element_state(),k=json_parse(global.us_el_keep);s.seen=k.seen;s.total=k.total;global.talent_edit_override=false;var L=talent_menu_layout(),p=talent_node_pos(L,talent_find(talent_core_id()));tv3_zoom_at(L,p.x,p.y,2);}
    if(f==56)global.us_shot="talents-3-zoom-"+cls;
    if(global.us_class==0)us_fusion_tick(f);
    if(f==(global.us_class==0 ? 112 : 60)){tv3_zoom_reset();global.us_stage=0;global.us_class++;if(global.us_class>=array_length(global.us_classes))global.us_done=true;round_end_to_title();}
}
/// Fusion captures (first class only): two actives on rank 9 of different elements, the level-up offers their fusion.
function us_fusion_tick(_f) {
    if(_f==60){tv3_zoom_reset();talent_menu_close();rx_reset();global.us_mx=-100;global.us_my=-100;
        global.active_spells=[{id:101,name:GetSpellData(101).name,type:"active",level:9,cooldown:0,cooldown_timer:0},{id:103,name:GetSpellData(103).name,type:"active",level:9,cooldown:0,cooldown_timer:0},
            {id:104,name:GetSpellData(104).name,type:"active",level:5,cooldown:0,cooldown_timer:0}];}
    if(_f==62){spell_choices_v2("levelup");for(var i=0;i<array_length(global.spell_options);i++)if(global.spell_options[i].type=="fusion")global.selected_spell_index=i;}
    if(_f==66)global.us_shot="levelup-fusion";
    if(_f==70){var offs=rx_offers();for(var i=0;i<array_length(offs);i++)if(offs[i].type=="fusion"){rx_take(offs[i]);break;}
        global.levelup_active=false;global.game_paused=false;global.spell_options=[];}
    if(_f==72)talent_menu_open();
    if(_f==74){pause_tab_set(PAUSE_TAB_SPELLS);global.mv3_spell_sel=0;}
    if(_f==78)global.us_shot="spells-fusion";
    if(_f==80){var L=mv3_layout(),r=mv3_spell_row_rect(mv3_spell_geometry(L),L,0);global.mv3_spell_sel=1;global.us_mx=r.x+r.w*.6;global.us_my=r.y+r.h/2;}
    if(_f==84)global.us_shot="spells-fusion-hover";
    // the pointer on the middle of the first own reaction line (09.12.2026): its window stands in the text area
    if(_f==86){var L=mv3_layout(),S=mv3_spell_geometry(L),G=mv3_element_geo(S.ex,L.ay,S.ew,L.ah),O=rx_owned();global.mv3_spell_sel=0;
        if(array_length(O.pairs)>0){var pa=mv3_element_pos(G,O.pairs[0][0]),pb=mv3_element_pos(G,O.pairs[0][1]);global.us_mx=(pa[0]+pb[0])*.5;global.us_my=(pa[1]+pb[1])*.5;}}
    if(_f==90)global.us_shot="spells-line-hover";
    if(_f==94){global.us_mx=-100;global.us_my=-100;talent_menu_close();}
    // death recap (playtest 09.12.2026): a lethal hit with lives left (pause head), then with the last life (end card)
    var pl=ObjectPlayer;
    if(_f==96){run_lives_reset();global.hurt_log=[];global.hurt_lethal=undefined;pl.last_stand_used=true;pl.guard_time=0;
        pl.hp=pl.max_hp;player_receive_damage(pl,pl.max_hp*.3,"all",0,"Gegner im Nahkampf");player_receive_damage(pl,pl.max_hp*.25,"all",0,"Geschoss");
        player_receive_damage(pl,pl.max_hp*1.4,"all",0,hurt_hazard_name({kind:"forest_fairy"},false));} // the name the game gives a hazard
    if(_f==99)global.us_shot="life-lost";
    if(_f==100){global.game_paused=false;global.normal_pause_active=false;run_life_resume_step();pause_tab_set(0);}
    // the longest line (boss name, attack, hits before, lives) must fit the card (visual-qa 10.12.2026)
    if(_f==102){global.run_lives=1;pl.guard_time=0;pl.hp=pl.max_hp;player_receive_damage(pl,pl.max_hp*.3,"all",0,"Gegner im Nahkampf");player_receive_damage(pl,pl.max_hp*.25,"all",0,"Geschoss");
        player_receive_damage(pl,pl.max_hp*1.4,"all",hurt_config().boss_strike,"Hueter des Versunkenen Tempels: Flutwelle der sieben Koepfe");}
    if(_f==104){if(variable_global_exists("run_summary") && is_struct(global.run_summary))global.run_summary.t=9;}
    if(_f==108)global.us_shot="game-over";
}
function us_gui_capture_begin() {
    if(!variable_global_exists("us_shot") || global.us_shot=="")return;
    global.us_surface=surface_create(display_get_gui_width(),display_get_gui_height());
    surface_set_target(global.us_surface);draw_clear_alpha(c_black,1);
}
function us_gui_capture_end() {
    if(!variable_global_exists("us_shot") || global.us_shot=="" || !surface_exists(global.us_surface))return;
    surface_reset_target();surface_save(global.us_surface,"uscapture-"+global.us_shot+".png");
    draw_surface(global.us_surface,0,0);surface_free(global.us_surface);global.us_shot="";global.us_count++;
}
function us_world_capture() {}
