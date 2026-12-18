/// Capture tool of the new interface (K75; prefix uq, tag UIK75), driven by
/// `python tests/tools/run_native_harness.py uik75`. It draws each screen of the interface into a surface of
/// 1920 x 1080 (and some at 1280 x 720, the size of the default window) and saves it: the building blocks
/// (specimen), the title menu, the run HUD, the level-up choice and the pause menu. A capture tool, not a test: it
/// only reports how many pictures it took. Pictures land in the work folder of the run (<name>.png).
function gp_key_down(_key) {return false;}
function gp_key_pressed(_key) {return global.uq_press_key==_key;}
function gp_mouse_down(_button) {return false;}
function gp_mouse_pressed(_button) {return false;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x+200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return global.uq_mx;}
function gp_gui_y(_device) {return global.uq_my;}
function uq_show_error(_msg,_abort=false) {show_debug_message("UIK75_EXCEPTION show_error "+string(_msg));throw string(_msg);}
function uq_init() {
    if(variable_global_exists("uq_ready"))return;
    global.uq_ready=true;global.uq_stage=0;global.uq_frame=0;global.uq_press_key=-1;global.uq_mx=-100;global.uq_my=-100;
    global.uq_shot="";global.uq_count=0;global.uq_done=false;global.uq_surface=-1;
}
/// Capture target: a surface of _w x _h that the GUI is drawn into, scaled from the GUI size. _world: the game
/// picture under it (3D level: world surface plus pixel layer).
function uq_cap_begin(_w,_h,_world) {
    var s=surface_create(_w,_h);global.uq_surface=s;
    if(_world==2){ // the blurred backdrop of the menus (uk_backdrop_from), as render_present lays it down
        var t=surface_create(_w,_h);surface_set_target(t);draw_clear_alpha(c_black,1);uq_cap_world(_w,_h);surface_reset_target();
        surface_set_target(s);draw_clear_alpha(c_black,1);uk_backdrop_from(t,_w,_h);surface_free(t);
    } else {surface_set_target(s);draw_clear_alpha(c_black,1);if(_world)uq_cap_world(_w,_h);}
    global.uk_k_fix=_w/UK_W;matrix_set(matrix_world,matrix_build(0,0,0,0,0,0,_w/GUI_W,_h/GUI_H,1));
}
function uq_cap_world(_w,_h) {
    if(w3_on() && surface_exists(global.w3.out))draw_surface_stretched(global.w3.out,0,0,_w,_h);
    gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);draw_surface_stretched(application_surface,0,0,_w,_h);gpu_set_blendmode(bm_normal);
}
function uq_cap_end(_name) {
    matrix_set(matrix_world,matrix_build_identity());global.uk_k_fix=0;
    gpu_set_colorwriteenable(false,false,false,true);draw_set_alpha(1);draw_set_color(c_white);
    draw_rectangle(0,0,surface_get_width(global.uq_surface),surface_get_height(global.uq_surface),false);gpu_set_colorwriteenable(true,true,true,true);
    surface_reset_target();surface_save(global.uq_surface,"uqcapture-"+_name+".png");surface_free(global.uq_surface);global.uq_surface=-1;global.uq_count++;
}
/// Specimen of the building blocks: every face with its guide lines (capital top and baseline as the kit expects
/// them), the shapes of the shader and the blocks of the menus.
function uq_specimen() {
    uk_begin();
    uk_rect(0,0,UK_W,UK_H,0,uk_hex($10141c),1);
    var names=["Barlow Regular","Barlow SemiBold","Barlow Condensed SemiBold","Barlow Condensed Bold","Cinzel Regular","Cinzel Bold","Alegreya Sans Medium","Alegreya Sans Bold","Alegreya Sans Italic"];
    var yy=40;
    for(var f=0;f<9;f++){
        var F=uk_face(f),px=f==3 ? 54 : 30,cap=F.cap*px;
        uk_rect(40,yy,900,1,0,c_red,.5);uk_rect(40,yy+cap,900,1,0,c_lime,.5);
        var w=uk_text(40,yy,names[f]+" Hgxj 0123 ÄÖÜäöüß",f,px,UK_TX);uk_text(60+w,yy+cap-12.6,"18 px Grüße 186 von 240",f,18,UK_MU);
        uk_text(60+w+uk_text_w("18 px Grüße 186 von 240",f,18)+20,yy+cap-9.8,"14 PX LABEL",f,14,UK_AC,1,0,.12);
        var info=font_get_info(F.font);show_debug_message("UIK75_FONT "+names[f]+" em="+string(F.em)+" h="+string(string_height("H"))+" asc="+string(info[$ "ascender"])+" off="+string(info[$ "ascenderOffset"])+" size="+string(info[$ "size"])+" sdf="+string(info[$ "sdfEnabled"]));
        yy+=px+34;
    }
    uk_text(40,yy+10,"FIRSTGAME",UKF_HEAD,132,UK_TX,1,0,.015);
    uk_text(700,yy+30,"Aschenflügel",UKF_SERIFB,31,UK_GOLD_HI,1,0,.2,UK_GOLD_LO);
    uk_para(700,yy+90,"Kein Geschoss: Ein Kegel aus Feuer faucht einen Atemzug lang aus deiner Hand. Was im Kegel steht, brennt lichterloh.",UKF_BODY,19,27,350,UK_TX2);
    // shapes
    var xx=1000;yy=40;
    uk_card(xx,yy,300,150,12);uk_text(xx+20,yy+20,"Karte, Radius 12",UKF_BODY,18,UK_TX);
    uk_rect(xx+330,yy,120,60,10,UK_AC,1);uk_frame(xx+330,yy+80,120,60,10,2,UK_AC,1);uk_panel(xx+470,yy,120,60,30,UK_PN,.9,1,UK_AC,.65);
    uk_grad(xx+470,yy+80,120,60,8,uk_hex($c9333a),1,uk_hex($f0555a),1,1);uk_shadow(xx+640,yy+20,120,100,16,20,UK_AC,.5);uk_rect(xx+640,yy+20,120,100,16,UK_CARD,1);
    yy+=190;
    uk_disc(xx+40,yy+40,40,UK_HP,1);uk_ring(xx+140,yy+40,40,3,c_white,.2);uk_ring(xx+140,yy+40,40,3,UK_AC,1,0,.62);
    uk_diamond(xx+240,yy+40,30,uk_hex($2a2028),1,2,UK_GOLD,1,uk_hex($0e0b10));uk_diamond(xx+300,yy+40,8,UK_GOLD_HI,1);
    uk_rect(xx+340,yy+8,64,64,10,uk_hex($0b0d12),1);uk_pie(xx+340,yy+8,64,64,10,uk_hex($080a0e),.82,0,.4);
    for(var i=0;i<5;i++)uk_slant(xx+430+i*40,yy+30,34,8,.445,i<3 ? uk_hex($fff1c4) : uk_hex($120e12),1,i<3 ? uk_hex($d6a955) : uk_hex($120e12),1,1,i<3 ? UK_VOID : uk_hex($6b5431),1);
    uk_disc(xx+720,yy+40,60,uk_hex($0d080b),1);uk_liquid(xx+720,yy+40,60,.62,uk_hex($ff5a48),uk_hex($c01c22),uk_hex($4a050a),current_time/400,3);
    yy+=120;
    uk_line(xx,yy,xx+200,yy+40,2,UK_AC,1);uk_line(xx,yy+40,xx+200,yy,6,c_white,.3);uk_arrow(xx+240,yy+20,0,16,UK_TX);uk_arrow(xx+270,yy+20,1,16,UK_TX);uk_arrow(xx+300,yy+20,2,16,UK_TX);uk_arrow(xx+330,yy+20,3,16,UK_TX);
    var ic=asset_get_index("icon_form_faecher");
    if(ic>=0){uk_icon(ic,1,xx+380,yy-12,64,10);uk_icon(ic,3,xx+460,yy-28,96,14);uk_icon(ic,2,xx+570,yy-12,64,0);uk_icon(ic,4,xx+650,yy-4,48,8);}
    yy+=100;
    var cx=xx;cx+=uk_chip(cx,yy,"AKTIV")+8;cx+=uk_chip(cx,yy,"FÄCHER")+8;cx+=uk_chip(cx,yy,"FEUER",uk_hex($ff8a3c),uk_hex($ff8a3c),.13)+8;cx+=uk_chip(cx,yy,"2 PUNKTE FREI",UK_AC,UK_AC,.18)+8;
    yy+=50;
    uk_hints(xx,yy,[[["^","v"],"Wählen"],[["Enter"],"Bestätigen"],[["Esc"],"Zurück"]]);
    yy+=50;
    uk_button(xx,yy,350,46,"WÄHLEN",2);uk_button(xx+370,yy,200,46,"ZURÜCK",0);uk_button(xx+590,yy,200,46,"OPTIONEN",1);
    yy+=70;
    uk_bar(xx,yy,400,6,.44,UK_AC);uk_bar(xx,yy+20,400,20,.6,UK_HP,.67,uk_hex($ffd9a3));
    uk_end();
}
function uq_menu_capture() {
    uq_init();
    if(global.uq_shot=="specimen"){
        uq_cap_begin(1920,1080,false);uq_specimen();uq_cap_end("specimen-1080");
        uq_cap_begin(1280,720,false);uq_specimen();uq_cap_end("specimen-720");
        uq_cap_begin(2560,1440,false);uq_specimen();uq_cap_end("specimen-1440");
        global.uq_shot="";global.uq_stage=2;
    }
    if(string_pos("title-",global.uq_shot)==1){ // a title screen (concept C) at 1080p and at the 720p of the window
        var L=[[1920,1080],[1280,720]];
        for(var i=0;i<2;i++){uq_cap_begin(L[i][0],L[i][1],false);title_draw();uq_cap_end(global.uq_shot+"-"+string(L[i][1]));}
        global.uq_shot="";
    }
}
/// The title screens in turn: [screen, selected row, name of the shot].
function uq_title_shots() {
    return [["main",0,"main"],["slots",0,"slots"],["characters",1,"classes"],["levels",0,"levels"],["settings",2,"settings"],
        ["new_confirm",1,"confirm"],["credits",0,"credits"],["talents",0,"talents"],["boss_test",0,"testmode"],["review",0,"review"],["splash",0,"splash"]];
}
function uq_menu_tick() {
    uq_init();global.uq_press_key=-1;
    if(global.uq_done){show_debug_message("UIK75_RESULT "+json_stringify({passed:true,checks:global.uq_count,failures:[]}));game_end();return;}
    if(global.uq_stage==0 && ++global.uq_frame==20)global.uq_shot="specimen";
    if(global.uq_stage==2){global.uq_stage=10;global.uq_frame=0;}
    if(global.uq_stage==10){ // the building blocks are taken: the title screens, each after it settled
        var S=uq_title_shots(),f=++global.uq_frame,i=f div 8;title_state().splash=1;
        if(i>=array_length(S)){menu_mode="main";menu_index=0;global.uq_stage=11;}
        else if(f mod 8==1){if(S[i][0]=="talents")title_talents_open();else{if(S[i][0]=="review")review_center_open();if(S[i][0]=="boss_test")boss_test_settings();menu_mode=S[i][0];menu_index=S[i][1];}} // talents, review and test mode load their state first
        else if(f mod 8==5)global.uq_shot="title-"+S[i][2];
        return;}
    if(global.uq_stage==11){ // a run for the HUD (a new run, not a kept one)
        menu_mode="main";run_resume_delete();menu_activate(0);menu_activate(0);
        global.uq_stage=3;global.uq_frame=0;menu_activate(0);}
}
/// The run HUD over the world: six abilities (one cooling down), harmless foes around the hero, containers full, with
/// charges and draining, unspent talent points, the damage meter, a marker, messages; then a boss under the time
/// (its life lost in part) and last the hero low on life.
function uq_controller_tick() {
    uq_init();global.uq_press_key=-1;
    if(!instance_exists(ObjectPlayer) || global.uq_stage!=3)return;
    var pl=ObjectPlayer,f=++global.uq_frame;
    global.next_levelup_time=999999;if(f<204)pl.hp=pl.max_hp;
    if(f>10)global.xp=round(global.xp_needed*.62); // the harmless foes still die to the abilities: the rail stays at 62 %
    if(f==10){
        with(ObjectMonster)instance_destroy();
        talent_test_preset(3);global.talent_points=2;
        learn_spell(401);learn_spell(404);learn_spell(501);learn_spell(406);learn_spell(502);learn_spell(503);
        var e=spell_entry(401);if(is_struct(e)){fm_give(e,0);e.level=9;}e=spell_entry(404);if(is_struct(e))e.level=5;
        apply_passives(pl);
        var s=element_state();for(var i=0;i<ELEMENT_COUNT;i++){s.orb_full[i]=(i==1 || i==4);s.orb_n[i]=i==4 ? 3 : (i==1 ? 1 : 0);s.total[i]=[312,288,251,140,97,121,75][i];s.seen[i]=true;}
        global.current_level=14;global.xp_needed=progression_cost(14);global.xp=round(global.xp_needed*.62);
        if(!dmeter_on())dmeter_toggle();
        for(var i=0;i<9;i++){var a=i*40+15,d=150+(i mod 3)*60,en=population_spawn_enemy_base(pl.x+lengthdir_x(d,a),pl.y+lengthdir_y(d*.7,a));if(instance_exists(en)){en.damage=0;en.base_move_speed=0;en.foe_heavy_on=false;}}
        map_marker_add(pl.x+420,pl.y-160);
    }
    if(f==130){feedback_toast_add("Feuerball: Feuer verknuepft",element_color(0,1));feedback_toast_add("Reaktion: Dampf",element_color(1,1));
        pl.weapon_seq=4;var e=spell_entry(404);if(is_struct(e))e.cooldown_timer=max(e.cooldown_timer,150);}
    if(f==148 || f==196)element_state().drain[2]=ELEMENT_DRAIN_S*.7; // a container that is just being spent
    if(f==150)global.uq_shot="hud-calm";
    if(f==152){var b=boss_spawn("storm_warden");if(instance_exists(b)){b.x=pl.x+280;b.y=pl.y-60;b.hp=b.max_hp*.66;}}
    if(f==196){var b=global.active_boss;if(instance_exists(b)){b.hp=b.max_hp*.58;b.hud_hold=.5;}feedback_toast_add("Phase 2",c_white);}
    if(f==198)global.uq_shot="hud-boss";
    if(f==204){pl.hp=pl.max_hp*.22;pl.hud_hp_trail=pl.max_hp*.4;pl.hud_damage_hold=1;}
    if(f==206)global.uq_shot="hud-low";
    // the level-up (concept C): an upgrade to the big step, a new active, a passive; then the two changes of a choice
    // rank; then four cards (a fusion, a gift, a new passive, an upgrade)
    if(f==208){pl.hp=pl.max_hp;
        global.spell_options=[{id:404,name:spell_title(404),type:"active",level:5},{id:407,name:spell_title(407),type:"active",level:0},{id:502,name:spell_title(502),type:"passive",level:1}];
        global.selected_spell_index=1;global.chest_collected=false;global.levelup_active=true;global.game_paused=true;}
    if(f==212)global.uq_shot="levelup";
    if(f==214){var V=spell_variant_options(406,3,"active");if(is_array(V)){global.spell_options=V;global.selected_spell_index=0;}}
    if(f==216)global.uq_shot="levelup-wahl";
    if(f==218){var e=spell_entry(404);if(is_struct(e))fm_give(e,1);var P=rx_pair(0,1);
        global.spell_options=[{id:-5,name:P.name,type:"fusion",level:9,fa:401,fb:404,rname:P.name,rtext:P.text},{id:-6,name:"Gabe: "+P.name,type:"duo",level:0,key:"0_1",rtext:P.text},
            {id:504,name:spell_title(504),type:"passive",level:0},{id:406,name:spell_title(406),type:"active",level:1}];global.selected_spell_index=0;}
    if(f==220)global.uq_shot="levelup-mix";
    if(f==222){global.levelup_active=false;global.spell_options=[];global.uq_shot="pause";} // package 4: the pause, its menus, the run end
    if(f==226){global.levelup_active=false;global.game_paused=false;global.spell_options=[];global.uq_stage=4;global.uq_done=true;with(ObjectMonster)instance_destroy();round_end_to_title();}
}
/// A HUD shot: the world, the HUD (drawn by ObjectOverlay in the game) and the lines and messages of the controller,
/// at 1080p and at the 720p of the default window.
function uq_gui_capture_begin() {
    if(string_pos("levelup",global.uq_shot)==1){
        var L=[[1920,1080],[1280,720]];
        for(var i=0;i<2;i++){uq_cap_begin(L[i][0],L[i][1],2);spell_choices_draw();uq_cap_end(global.uq_shot+"-"+string(L[i][1]));}
        global.uq_shot="";return;}
    if(global.uq_shot=="pause"){uq_pause_shots();global.uq_shot="";return;}
    if(string_pos("hud",global.uq_shot)!=1)return;
    var S=[[1920,1080],[1280,720]];
    for(var i=0;i<2;i++){uq_cap_begin(S[i][0],S[i][1],true);hud_draw();dwp_hud_draw();mev_hud_draw();feedback_toast_draw();dult_banner_draw();uq_cap_end(global.uq_shot+"-"+string(S[i][1]));}
    global.uq_shot="";
}
/// Package 4: the five tabs of the pause, the drag menu, the choice of an element orb and the run end, each over the
/// blurred game. The states are set only around the drawing and restored at once (the run goes on as before).
function uq_pause_shots() {
    var L=[[1920,1080],[1280,720]],keep=[global.game_paused,global.normal_pause_active,global.game_over,global.pause_tab,global.settings_active];
    global.game_paused=true;global.settings_active=false;
    global.normal_pause_active=true;
    var names=["status","ausruestung","zauber","talente","optionen"];
    for(var t=0;t<5;t++){global.pause_tab=t;for(var i=0;i<2;i++){uq_cap_begin(L[i][0],L[i][1],2);round_menu_draw();uq_cap_end("pause-"+names[t]+"-"+string(L[i][1]));}}
    global.normal_pause_active=false;
    var D=edrag_state(),dk=[D.open,D.el,D.drag,D.sel];D.open=true;D.el=4;D.drag=false;D.sel=edrag_first(edrag_layout(),4);
    for(var i=0;i<2;i++){uq_cap_begin(L[i][0],L[i][1],2);edrag_draw();uq_cap_end("edrag-"+string(L[i][1]));}
    D.open=dk[0];D.el=dk[1];D.drag=dk[2];D.sel=dk[3];
    var C=echoice_state(),ck=[C.open,C.els,C.sel];C.open=true;C.els=[4,1,2];C.sel=1;
    for(var i=0;i<2;i++){uq_cap_begin(L[i][0],L[i][1],2);echoice_draw();uq_cap_end("echoice-"+string(L[i][1]));}
    C.open=ck[0];C.els=ck[1];C.sel=ck[2];
    var wm=variable_global_exists("world_map_open") && global.world_map_open;global.world_map_open=true; // package 5: the world map
    for(var i=0;i<2;i++){uq_cap_begin(L[i][0],L[i][1],2);world_map_draw();uq_cap_end("map-"+string(L[i][1]));}
    global.world_map_open=wm;
    var rs=variable_global_exists("run_summary") ? global.run_summary : undefined;global.game_over=true;
    global.run_summary={reason:"death",opened:false,xp:1840,level0:3,level1:4,points:1,elements:[124,86,0,45,0,31,0],seconds:1234,kills:2345,run_level:14,xp0:5200,xp1:7040,t:6,counts:true};
    for(var i=0;i<2;i++){uq_cap_begin(L[i][0],L[i][1],2);round_menu_draw();uq_cap_end("runend-"+string(L[i][1]));}
    global.run_summary=rs;
    global.game_paused=keep[0];global.normal_pause_active=keep[1];global.game_over=keep[2];global.pause_tab=keep[3];global.settings_active=keep[4];
}
function uq_gui_capture_end() {}
function uq_world_capture() {}
