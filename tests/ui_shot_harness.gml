/// UI capture tool (prefix us, tag UISHOT), driven by `python tests/tools/run_native_harness.py uishot`.
/// Captures the talent tab of the pause menu for all four classes in four states: no talents, act 1 with the pointer on
/// the weapon core (info field), act 3 with an element on the core, act 3 zoomed in. A capture tool, not a test: it only
/// reports how many pictures it took. Pictures land in the work folder of the run (talents-<state>-<class>.png).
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
    if(f==52){var L=talent_menu_layout(),p=talent_node_pos(L,talent_find(talent_core_id()));tv3_zoom_at(L,p.x,p.y,2);}
    if(f==56)global.us_shot="talents-3-zoom-"+cls;
    if(f==60){tv3_zoom_reset();global.us_stage=0;global.us_class++;if(global.us_class>=array_length(global.us_classes))global.us_done=true;round_end_to_title();}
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
