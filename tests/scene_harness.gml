/// Scene recorder harness (prefix sc, tag SCENE), driven by tests/tools/record_scene.py.
/// The recorder prepends the macros SC_SCENE, SC_CLASS, SC_LEVEL_INDEX, SC_SPELL, SC_SPELL_LEVEL, SC_BOSS, SC_MINUTE,
/// SC_ABILITY (forced boss ability, -1 = rotation), SC_START,
/// SC_FRAMES and SC_EVERY, and replaces delta_time with a fixed 60 Hz step, so every saved frame is one game frame.
/// Scenes: walk, combat, spell, boss, horde (and the sheets below). This is a capture tool, not a test: it only reports how many frames it saved.

// Scripted input: global.sc_move is a screen direction in degrees (-1 = stand), global.sc_press one key for one frame.
function gp_key_down(_key) {
    if(!variable_global_exists("sc_move") || global.sc_move<0)return false;
    var dx=lengthdir_x(1,global.sc_move),dy=lengthdir_y(1,global.sc_move);
    if(_key==ord("D"))return dx>.38;
    if(_key==ord("A"))return dx<-.38;
    if(_key==ord("S"))return dy>.38;
    if(_key==ord("W"))return dy<-.38;
    return false;
}
function gp_key_pressed(_key) {return variable_global_exists("sc_press") && global.sc_press==_key;}
function gp_mouse_down(_button) {return false;}
function gp_mouse_pressed(_button) {return false;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x+200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return -100;}
function gp_gui_y(_device) {return -100;}
function sc_show_error(_msg,_abort=false) {show_debug_message("SCENE_EXCEPTION show_error "+string(_msg));throw string(_msg);}
function sc_gui_capture_begin() {}
function sc_gui_capture_end() {}
function sc_world_capture() {
    if(!variable_global_exists("sc_shot") || global.sc_shot<0)return; // the video saves world and GUI together
    if(global.sc_saved==0)show_debug_message("SCENE app surface "+string(surface_get_width(application_surface))+"x"+string(surface_get_height(application_surface))+" window "+string(window_get_width())+"x"+string(window_get_height())+" view port "+string(view_wport[0])+"x"+string(view_hport[0])+" room "+room_get_name(room));
    var fn="sccapture-"+string_replace_all(string_format(global.sc_shot,4,0)," ","0")+".png";
    if(w3_on())w3_capture(fn,SC_FULL);else render_capture(fn); // 3D level: world plus the layer of figures and effects (scripts/world3d)
    global.sc_saved++;global.sc_shot=-1;
}
function sc_class_index() {return SC_CLASS=="Mage" ? 1 : (SC_CLASS=="Ranger" ? 2 : (SC_CLASS=="Samurai" ? 3 : 0));}
function sc_menu_tick() {
    if(!variable_global_exists("sc_stage")){global.sc_stage=0;global.sc_frame=0;global.sc_shot=-1;global.sc_move=-1;global.sc_press=-1;global.sc_saved=0;global.sc_dummies=[];}
    if(global.sc_stage!=0)return;
    global.sc_stage=1;menu_mode="main";
    if(SC_SCENE=="boss"){boss_test_start(SC_BOSS,15,SC_CLASS,1337,SC_ABILITY,false,1,9,0,SC_LEVEL_INDEX>0 ? SC_LEVEL_INDEX : -1);return;} // --level n (n > 0): the boss in that level // unlock stage 9 fixed: every ability can be filmed at the calibrated minute-15 scaling
    if(SC_SCENE=="techfoe"){boss_test_start(SC_BOSS,SC_MINUTE,SC_CLASS,1337,-1,false,1,9);return;} // K46: the main boss --boss (behemoth, twins) at --minute
    if(SC_SCENE=="dragonult" && SC_BOSS=="hydra"){boss_test_start("hydra",30,SC_CLASS,1337,-1,false,1,9);return;} // the hydra's written fight (end boss of level 3)
    if(SC_SCENE=="dragonsheet" || SC_SCENE=="dragonfilm" || SC_SCENE=="dragonult" || SC_SCENE=="techboss"){boss_test_start("storm_warden",30,SC_CLASS,1337,-1,false,1,9);return;} // the dragon at its own minute (end boss, minute 30)
    if(SC_CLASSIC)player_look_set(SC_CLASS,false); // --classic: the classic look of the class (K77)
    run_resume_delete();menu_activate(0);menu_activate(sc_class_index());menu_activate(SC_LEVEL_INDEX); // a new run, not the kept one (K74)
}
// Enemy from the level's own pool that stays alive and harmless (hit reactions stay visible).
function sc_dummy(_x,_y,_move,_tough=true) {
    var e=population_spawn_enemy_base(_x,_y);if(!instance_exists(e))return noone;
    e.damage=0;e.foe_heavy_on=false;if(_tough){e.hp=999999;e.max_hp=999999;}if(!_move)e.base_move_speed=0; // dummies never strike heavily (scripts/foe_heavy)
    array_push(global.sc_dummies,e);return e;
}
/// Enemies for the ownsheet scene of form _form with element _el (K62); the Flaeche has its own group in the scene.
function sc_own_dummies(_form,_el) {
    var hx=global.sc_cx,hy=global.sc_cy,pl=ObjectPlayer;pl.hp=pl.max_hp;
    switch(_form) {
        case 505: // Wall: enemies that walk to the hero, touch and strike him
            for(var i=0;i<7;i++){var px=hx+lengthdir_x(58+(i mod 3)*18,i*51+15),py=hy+lengthdir_y(48+(i mod 3)*14,i*51+15),e=sc_dummy(px,py,true);if(instance_exists(e))e.damage=3;}
            break;
        case 504: // Schritt: enemies round the hero, in the way of his three rolls; for the Frostbild they walk (the image lures them)
            for(var i=0;i<8;i++){var px=hx+lengthdir_x(46+(i mod 2)*30,i*45+10),py=hy+lengthdir_y(40+(i mod 2)*24,i*45+10);sc_dummy(px,py,_el==1);}
            break;
        case 503: // Begleiter: enemies that walk to the hero from two sides; for the Blitzwiesel they strike him
            for(var i=0;i<6;i++){var px=hx+lengthdir_x(96+(i mod 3)*24,i*60+20),py=hy+lengthdir_y(70+(i mod 3)*18,i*60+20),e=sc_dummy(px,py,true);if(instance_exists(e) && _el==2)e.damage=3;}
            break;
        case 502: // Schild: enemies that walk to the hero and strike, so the shell takes hits and breaks; two that shoot nothing but stand in front
            for(var i=0;i<6;i++){var px=hx+lengthdir_x(54+(i mod 2)*20,i*60+10),py=hy+lengthdir_y(46+(i mod 2)*16,i*60+10),e=sc_dummy(px,py,true);if(instance_exists(e))e.damage=3;}
            break;
        case 501: // Aura: enemies that walk to the hero from all sides; a strong one for the eye, weak ones that die for the wreath
            for(var i=0;i<7;i++){var px=hx+lengthdir_x(70+(i mod 3)*26,i*51+15),py=hy+lengthdir_y(60+(i mod 3)*22,i*51+15);sc_dummy(px,py,true);}
            var strong=sc_dummy(hx+52,hy-30,false);if(instance_exists(strong)){strong.sc_pin=[hx+52,hy-30];strong.hp=1999999;strong.max_hp=1999999;}
            if(_el==6)for(var i=0;i<4;i++){var wk=sc_dummy(hx+lengthdir_x(40,i*90+30),hy+lengthdir_y(34,i*90+30),false,false);if(instance_exists(wk)){wk.max_hp=4;wk.hp=4;}}
            break;
        case 409: // Welle: a group spread through the arc ahead of the hero; the Mitreisser carries them, so they are not pinned there
            {var Q=[[70,0],[110,-40],[120,36],[160,-10],[175,60],[190,-70],[225,20],[240,-40]];
            for(var i=0;i<8;i++){var px=hx+Q[i][0],py=hy+Q[i][1],e=sc_dummy(px,py,false);
                if(instance_exists(e) && _el!=3)e.sc_pin=[px,py];}}
            break;
        case 408: // Wirbel: a group round the place it turns at (wider for the devil that wanders and the rose that shoots far); for the Dynamo they stand round the hero, for the Felsenmonde one of them is the strongest
            {var Q=[[0,0],[36,-20],[-30,24],[50,32],[-46,-30],[8,50],[84,-4],[-78,10]],wd=(_el==0 || _el==1) ? 1.4 : 1;
            for(var i=0;i<8;i++){var px=_el==2 ? hx+lengthdir_x(40+(i mod 3)*16,i*45+10) : hx+150+Q[i][0]*wd,py=_el==2 ? hy+lengthdir_y(30+(i mod 3)*12,i*45+10) : hy+Q[i][1]*wd,e=sc_dummy(px,py,false);
                if(!instance_exists(e))continue;
                e.sc_pin=[px,py];if(_el==4 && i==1){e.hp=1999999;e.max_hp=1999999;}}}
            break;
        case 406: // Regen: a group round the place the rain falls on; for the storm cloud they stand round the hero instead
            {var Q=[[0,0],[34,-22],[-30,26],[52,30],[-44,-34],[10,52],[78,-6],[-80,8]],free=_el==1 || _el==3 || _el==4 || _el==6; // they slip on the hail, are pushed by sickles and rocks, drawn in by the moon
            for(var i=0;i<8;i++){var px=_el==2 ? hx+lengthdir_x(62+(i mod 3)*14,i*45+10) : hx+170+Q[i][0],py=_el==2 ? hy+lengthdir_y(46+(i mod 3)*10,i*45+10) : hy+Q[i][1],e=sc_dummy(px,py,false);
                if(instance_exists(e) && !free)e.sc_pin=[px,py];}}
            break;
        case 404: // Kette: a loose zigzag the chain can wander along, two more for the higher ranks, one far behind the hero
            {var Q=[[90,0],[160,50],[235,-10],[290,60],[240,-100],[150,-90],[-110,30]];
            for(var i=0;i<7;i++){var e=sc_dummy(hx+Q[i][0],hy+Q[i][1],false);if(instance_exists(e) && _el!=3)e.sc_pin=[hx+Q[i][0],hy+Q[i][1]];}} // the gust throws them: no pin
            break;
        case 403: // Strahl: a row along the line, two beside it, four around (the mirrored beam), two weak ones for the scythe
            for(var i=0;i<6;i++){var px=hx+70+i*42,py=hy+((i mod 3)-1)*5,free=_el==4,e=sc_dummy(px,py,false);
                if(instance_exists(e)){if(!free)e.sc_pin=[px,py];if(_el==6 && (i==2 || i==4)){e.max_hp=20;e.hp=20;}}} // the rift draws them in; the scythe fells the weak
            for(var i=0;i<2;i++){var px=hx+150+i*120,py=hy-70+i*140,e=sc_dummy(px,py,false);if(instance_exists(e))e.sc_pin=[px,py];}
            var Q=[[-150,-100],[200,120],[-220,90],[100,-130]];
            for(var i=0;i<4;i++){var e=sc_dummy(hx+Q[i][0],hy+Q[i][1],false);if(instance_exists(e))e.sc_pin=[hx+Q[i][0],hy+Q[i][1]];}
            if(_el==6)pl.hp=max(1,pl.max_hp*.5); // the souls have something to heal
            break;
        case 402: // Faecher: a group close in front of the hero (claws, crystals, cone), a row farther off (knives, swallows, rocks, scissors), two that walk in (stars)
            for(var i=0;i<3;i++){var px=hx+46+i*6,py=hy-26+i*26,e=sc_dummy(px,py,false);if(instance_exists(e))e.sc_pin=[px,py];}
            for(var i=0;i<5;i++){var ang=-36+i*18,px=hx+lengthdir_x(120+(i mod 2)*24,ang),py=hy+lengthdir_y(120+(i mod 2)*24,ang),e=sc_dummy(px,py,false);if(instance_exists(e))e.sc_pin=[px,py];}
            for(var i=0;i<2;i++)sc_dummy(hx+250+i*20,hy-50+i*100,true);
            if(_el==6)pl.hp=max(1,pl.max_hp*.5); // the claws have something to heal
            break;
        case 401: // Geschoss: a row ahead of the hero (stone, maw, gust), a strong one apart (blade, bolt), three that walk in
            for(var i=0;i<5;i++){var px=hx+90+i*40,py=hy+(i mod 2)*8,free=_el==1 || (_el==3 && i==0),e=sc_dummy(px,py,free);
                if(instance_exists(e) && !free)e.sc_pin=[px,py];} // the first one is free for the gust to throw; the flower needs enemies that walk
            var strong=sc_dummy(hx+150,hy-80,false);if(instance_exists(strong)){strong.sc_pin=[hx+150,hy-80];strong.hp=1999999;strong.max_hp=1999999;}
            if(_el==6)for(var i=0;i<2;i++){var wk=sc_dummy(hx+110+i*80,hy+4,false,false);if(instance_exists(wk)){wk.sc_pin=[hx+110+i*80,hy+4];wk.max_hp=12;wk.hp=12;}}
            for(var i=0;i<3;i++)sc_dummy(hx+300+i*20,hy-60+i*60,true);
            if(_el==5 || _el==6)pl.hp=max(1,pl.max_hp*.5); // the spark and the maw have something to heal
            break;
        case 405: // Nova: cast round the hero; eight stand round him, four walk in from outside (cage and carousel: all walk)
            for(var i=0;i<8;i++){var px=hx+lengthdir_x(104,i*45+10),py=hy+lengthdir_y(80,i*45+10),e=sc_dummy(px,py,_el==2 || _el==3);
                if(instance_exists(e) && !(_el==2 || _el==3))e.sc_pin=[px,py];} // the level's own enemies walk on their own: these stay where they stand
            for(var i=0;i<4;i++)sc_dummy(hx+lengthdir_x(210,i*90+40),hy+lengthdir_y(150,i*90+40),true);
            if(_el==6)pl.hp=max(1,pl.max_hp*.5); // the souls have something to heal
            break;
        case 410: // Beschwoerung: a dense group that stands, a strong one apart, weak ones for the worm and the ravens, three that walk in
            for(var i=0;i<5;i++){var px=hx+120+lengthdir_x(22,i*72),py=hy+lengthdir_y(22,i*72),e=sc_dummy(px,py,false);if(instance_exists(e))e.sc_pin=[px,py];}
            var big=sc_dummy(hx-110,hy-30,false);if(instance_exists(big)){big.sc_pin=[hx-110,hy-30];big.hp=1999999;big.max_hp=1999999;}
            if(_el==4 || _el==6)for(var i=0;i<3;i++){var wk=sc_dummy(hx+120+lengthdir_x(40,i*120+40),hy+lengthdir_y(40,i*120+40),false,false);if(instance_exists(wk)){wk.max_hp=_el==4 ? 90 : 12;wk.hp=wk.max_hp;}}
            for(var i=0;i<3;i++)sc_dummy(hx+lengthdir_x(230,i*120+20),hy+lengthdir_y(160,i*120+20),true);
            if(_el==5)pl.hp=max(1,pl.max_hp*.5); // the crane has something to heal
            break;
    }
}
function sc_setup() {
    var pl=ObjectPlayer;
    if(SC_AT_X>=0){pl.x=SC_AT_X;pl.y=SC_AT_Y;} // --at X,Y: the scene plays at this place of the level (3D level: pillars, gates, hall)
    global.sc_cx=pl.x;global.sc_cy=pl.y;
    // elemental weapon core for the recording (--element 0 fire, 1 ice, 2 lightning): owned and active, nothing is saved
    // passives for the recording (--passives N: level of Splitterschild, Hirschgeist and Lichtfee; 0 = none)
    // an active ability that casts on its own (--learn, 05.12.2026): its states and the reactions of the finishers on film
    if(SC_LEARN>0){global.active_spells=[];repeat(SC_SPELL_LEVEL)learn_spell(SC_LEARN);apply_passives(pl);}
    // --build ID,ID,...: the abilities the hero carries at --spell-level (actives and passives); --fuse takes the fusion the game offers (K78)
    var sb=SC_BUILD;if(array_length(sb)>0){global.active_spells=[];global.passive_spells=[];var fused=false;
        for(var q=0;q<array_length(sb);q++){repeat(SC_SPELL_LEVEL)learn_spell(sb[q]);
            if(SC_FUSE && !fused){var so=rx_offers();for(var w=0;w<array_length(so);w++)if(so[w].type=="fusion"){rx_take(so[w]);fused=true;break;}}} // the fusion frees a place for the next active
        apply_passives(pl);}
    if(SC_PASSIVES>0){global.passive_spells=[];var pids=[302,305,306];for(var q=0;q<3;q++)repeat(SC_PASSIVES)learn_spell(pids[q]);apply_passives(pl);}
    // auto hits for the recording (--hits 3|6|9): ranks of the large nodes as the feature suite sets them
    if(SC_HITS>=3){var hp=talent_class_key()=="Mage" ? "m" : (talent_class_key()=="Ranger" ? "r" : (talent_class_key()=="Samurai" ? "k" : "s"));
        global.talent_ranks[$ hp+"_core"]=2;if(SC_HITS>=6){global.talent_ranks[$ hp+"_flow"]=1;global.talent_ranks[$ hp+"_form2"]=2;}if(SC_HITS>=9)global.talent_ranks[$ hp+"_form3"]=2;
        talent_rebuild_cache();apply_passives(pl);}
    if(SC_ELEMENT>=0){var core=talent_core_id();if(core!=""){element_state().owned[$ talent_big_key(core,SC_ELEMENT)]=true;talent_big_set_active(core,SC_ELEMENT);apply_passives(pl);}}
    // element of the second large node (hits 4-6, --element2): every node colours its own hits (03.12.2026)
    if(SC_ELEMENT2>=0){var flow=talent_big_for_hit(4);if(flow!="" && flow!=talent_core_id()){element_state().owned[$ talent_big_key(flow,SC_ELEMENT2)]=true;talent_big_set_active(flow,SC_ELEMENT2);apply_passives(pl);}}
    if(SC_SCENE!="boss" && SC_SCENE!="horde")with(ObjectMonster)instance_destroy();
    // combat: six approaching enemies, every third one can die (death and remains on film)
    if(SC_SCENE=="combat")for(var i=0;i<6;i++)sc_dummy(pl.x+lengthdir_x(170+(i mod 2)*60,i*60+15),pl.y+lengthdir_y(150+(i mod 2)*50,i*60+15),true,i mod 3!=0);
    if(SC_SCENE=="guardian"){var g=run_progress_spawn_guard(pl.x+200,pl.y+60);global.sc_guard=g;pl.weapon_cooldown=99999;with(ObjectMonster)damage=0;if(instance_exists(g))g.damage=4;} // the guard place of the level, its escorts harmless
    if(SC_SCENE=="heavy"){sc_dummy(pl.x+90,pl.y,false);sc_dummy(pl.x+120,pl.y-40,false);sc_dummy(pl.x+110,pl.y+45,false);pl.weapon_seq=0;pl.weapon_cooldown=0;}
    if(SC_SCENE=="spell"){global.vfx_band_override=vfx_band(SC_SPELL_LEVEL);for(var i=0;i<3;i++)sc_dummy(pl.x+170+i*55,pl.y-50+i*50,false);}
    if(SC_SCENE=="formsheet"){for(var i=0;i<3;i++)sc_dummy(pl.x+120+i*40,pl.y-30+i*30,false);} // K54: the forms, targets inside the crop
    if(SC_SCENE=="spellsheet"){global.vfx_band_override=vfx_band(SC_SPELL_LEVEL);for(var i=0;i<3;i++)sc_dummy(pl.x+120+i*40,pl.y-30+i*30,false);} // targets inside the 560x315 crop
    if(SC_SCENE=="techplate"){var D=sc_plate_spots();for(var i=0;i<array_length(D);i++)sc_dummy(pl.x+D[i][0],pl.y+D[i][1],false);} // far target, links of the chain; the near one is out of the flight line
    if(SC_SCENE=="techbook"){var D=sc_tech_spots();for(var i=0;i<array_length(D);i++)sc_dummy(pl.x+D[i][0],pl.y+D[i][1],false);} // far target, auto-hit target, links of the chain
    if(SC_SCENE=="techrx"){var D=sc_rx_spots();for(var i=0;i<array_length(D);i++)sc_dummy(pl.x+D[i][0],pl.y+D[i][1],false);} // the target and its neighbours (soul flames jump 80 px)
    if(SC_SCENE=="horde"){global.round_seconds=SC_MINUTE*60;if(instance_exists(ObjectSpawner))ObjectSpawner.population_timer=0;}
}
function sc_cast(_t) {
    if(_t!=10 && _t!=110 && _t!=210)return;
    var pl=ObjectPlayer,target=noone;
    for(var i=0;i<array_length(global.sc_dummies);i++)if(instance_exists(global.sc_dummies[i])){target=global.sc_dummies[i];break;}
    global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];
    cast_spell({id:SC_SPELL,level:SC_SPELL_LEVEL,cooldown:0,cooldown_timer:0},target);
}
function sc_drive(_t) {
    var pl=ObjectPlayer;global.sc_move=-1;
    if(SC_SCENE=="walk") {
        // right, diagonal, left with a dodge roll, stop (settle), jump while walking up, stop
        if(_t<60)global.sc_move=0;else if(_t<100)global.sc_move=315;else if(_t<160)global.sc_move=180;
        else if(_t>=190 && _t<240)global.sc_move=90;
        if(_t==125)global.sc_press=vk_control;
        if(_t==192)global.sc_press=vk_space;
    } else if(SC_SCENE=="skill3d") {
        // K68: consecutive real casts with fresh targets. The fire travels, the lotus grows, the blades close.
        pl.weapon_cooldown=99999;pl.class_pending=0;
        var block=_t div 112,tick=_t mod 112,sids=[630,601,612];
        if(block>=array_length(sids))return;
        if(_t==0)global.sc_impact=[-1,-1,-1];
        if(tick==0){
            fm_reset();global.active_spells=[];global.passive_spells=[];
            with(ObjectMonster)instance_destroy();
            global.sc_dummies=[];
            sc_dummy(pl.x+98,pl.y-10,false);
            sc_dummy(pl.x+146,pl.y+22,false);
            sc_dummy(pl.x+185,pl.y-22,false);
            if(block==0)sc_dummy(pl.x+221,pl.y+11,false);
            if(block==2){sc_dummy(pl.x+72,pl.y+38,false);sc_dummy(pl.x+75,pl.y-56,false);}
        }
        if(tick==7 && array_length(global.sc_dummies)>0 && instance_exists(global.sc_dummies[0]))
            cast_spell({id:sids[block],level:SC_SPELL_LEVEL,cooldown:0,cooldown_timer:0},global.sc_dummies[0]);
        // Record the simulation step of the first real impact, independently of capture cadence.
        if(global.sc_impact[block]<0){
            var live=fm_state().fx;
            for(var j=0;j<array_length(live);j++){
                var cast=live[j];if(!variable_struct_exists(cast,"sid") || cast.sid!=sids[block])continue;
                if((block==0 && array_length(cast.pops)>0) || (block==1 && cast.st==2) || (block==2 && cast.snapped))
                    global.sc_impact[block]=_t;
            }
        }
    } else if(SC_SCENE=="spell") {
        pl.weapon_cooldown=99999;pl.class_pending=0;sc_cast(_t);
    } else if(SC_SCENE=="spellsheet") {
        // the 8 active abilities of before (SPELL_SHEET in record_scene.py) at SC_SPELL_LEVEL, one per 90 frames: cleared at 0, cast at 5
        pl.weapon_cooldown=99999;pl.class_pending=0;
        static ids=[101,103,104,113,114,118,119,123];
        var k=_t div 90,o=_t mod 90;if(k>=array_length(ids))return;
        if(o==0){global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];global.spell_particles=[];with(ObjectFireball)instance_destroy();with(ObjectLightningball)instance_destroy();}
        if(o==5){var target=noone;for(var i=0;i<array_length(global.sc_dummies);i++)if(instance_exists(global.sc_dummies[i])){target=global.sc_dummies[i];break;}
            cast_spell({id:ids[k],level:SC_SPELL_LEVEL,cooldown:0,cooldown_timer:0},target);}
    } else if(SC_SCENE=="formsheet") {
        // K54: the 15 forms (FORM_SHEET in record_scene.py), one per 90 frames: learned alone at 0 with the element of
        // --element (the form keeps its own look, no swap to a Fassung), actives cast at 5, Schritt rolls at 10
        pl.weapon_cooldown=99999;pl.class_pending=0;
        static fids=[401,402,403,404,405,406,407,408,409,410,501,502,503,504,505];
        var k=_t div 90,o=_t mod 90;if(k>=array_length(fids))return;
        if(o==0){global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];global.spell_particles=[];fm_reset();global.active_spells=[];global.passive_spells=[];
            repeat(SC_SPELL_LEVEL)learn_spell(fids[k]);var fe=spell_entry(fids[k]);if(is_struct(fe) && SC_ELEMENT>=0)fe.els=[SC_ELEMENT];apply_passives(pl);}
        var target=noone;for(var i=0;i<array_length(global.sc_dummies);i++)if(instance_exists(global.sc_dummies[i])){target=global.sc_dummies[i];break;}
        if(o==5 && fids[k]<500)cast_spell({id:fids[k],level:SC_SPELL_LEVEL,cooldown:0,cooldown_timer:0},target);
        if(fids[k]==504){if(o>=8 && o<40)global.sc_move=0;if(o==10)global.sc_press=vk_control;}
    } else if(SC_SCENE=="ownsheet" || SC_SCENE=="skillbook") {
        // K62: the abilities of their own of one form (--ability = id of the form, default 407 Flaeche): the form without an
        // element, then one per element. Four moments each, SC_EVERY frames apart: enemies fresh at 0 (a group that walks
        // to the hero, three weak ones for the fire and the pit), cast at 5
        pl.weapon_cooldown=99999;pl.class_pending=0;
        var book=SC_SCENE=="skillbook",idx=_t div SC_EVERY,ff=idx div 8;
        if(book && idx>=120)return;
        var form=book ? (ff<10 ? 401+ff : 501+ff-10) : (SC_ABILITY>0 ? SC_ABILITY : 407);
        var oid=[form];for(var i=0;i<7;i++){var fs=fm_fassung(form,i);if(fs>0 && (book || fm_own(fs)))array_push(oid,fs);}
        var per=book ? SC_EVERY : SC_EVERY*4,k=book ? idx mod 8 : _t div per,o=_t mod per;if(k>=array_length(oid))return;
        if(o==0){global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];global.spell_particles=[];fm_reset();global.active_spells=[];global.passive_spells=[];
            if(book){
                if(idx==0){global.sc_seen={};global.sc_ids=[];}
                global.sc_expected=oid[k];array_push(global.sc_ids,oid[k]);
                show_debug_message("SKILL "+string(idx)+" sid "+string(oid[k]));
                pl.x=global.sc_cx;pl.y=global.sc_cy;pl.dodge_timer=0;pl.pv3=undefined;
                global.chain_segments=[];global.combat_effects=[];ab3_reset();
                with(ObjectFireball)instance_destroy();
                if(form<500)global.active_spells=[fm_entry_init({id:oid[k],name:GetSpellData(oid[k]).name,type:"active",level:SC_SPELL_LEVEL,cooldown:99999,cooldown_timer:99999})];
            }
            with(ObjectMonster)instance_destroy();with(ObjectElementParticle)instance_destroy();global.sc_dummies=[];
            var gx=global.sc_cx+150,gy=global.sc_cy,el=book ? k-1 : (fm_own(oid[k]) ? GetSpellData(oid[k]).form_el : -1),mv=el==1 || el==3 || el==4 || el==6;
            if(book && oid[k]==101){
                // Aim at the first contact, sample the projectile in transit to the last.
                for(var j=0;j<5;j++)sc_dummy(pl.x+82+60*j,pl.y,false);
            }else if(book && oid[k]==630){
                // Keep the entire ignition chain within the sampled time window.
                sc_dummy(pl.x+98,pl.y-10,false);sc_dummy(pl.x+146,pl.y+22,false);
                sc_dummy(pl.x+185,pl.y-22,false);sc_dummy(pl.x+221,pl.y+11,false);
            }else if(form!=407)sc_own_dummies(form,el);else {sc_dummy(gx,gy,mv && el!=1); // frost, cage, sand and pit show on enemies that walk; one stays for the frost to close on
            for(var i=0;i<6;i++)sc_dummy(gx+lengthdir_x(46,i*60+20),gy+lengthdir_y(46,i*60+20),mv);
            sc_dummy(gx+150,gy-40,true);sc_dummy(gx+140,gy+50,true); // two that arrive from outside
            if(el==0 || el==6)for(var i=0;i<3;i++){var wk=sc_dummy(gx+lengthdir_x(el==0 ? 62 : 24,i*120+80),gy+lengthdir_y(el==0 ? 62 : 24,i*120+80),false,false);if(instance_exists(wk)){wk.max_hp=el==0 ? 10 : 18;wk.hp=wk.max_hp;}}}} // the fire fells them at once, the pit swallows them
        if(o==5 && form>=500){var pd=GetSpellData(oid[k]);global.passive_spells=[fm_entry_init({id:oid[k],name:pd.name,type:"passive",level:SC_SPELL_LEVEL,cooldown:0,cooldown_timer:0})];apply_passives(pl);} // a passive form is carried, not cast
        else if(o==5 && array_length(global.sc_dummies)>0 && instance_exists(global.sc_dummies[0]))cast_spell({id:oid[k],level:SC_SPELL_LEVEL,cooldown:0,cooldown_timer:0},global.sc_dummies[0]);
        if(book && o==(oid[k]==722 ? 33 : 14) && array_length(global.sc_dummies)>0 && instance_exists(global.sc_dummies[0])){
            // Exercise contact, a shield break and a counterattack via the same events as real enemies.
            var foe=global.sc_dummies[0],sid=oid[k];
            if(form==505)spell_event_touch(pl,foe);
            if(sid==716 || sid==712 || sid==722 || sid==740 || sid==742 || sid==745){
                fm_hit_by(foe);fm_absorb(pl,form==502 ? fm_state().shield.max : 1);
            }
        }
        if(form==504){var rn=o div 32,ro=o mod 32; // Schritt: three rolls, each in another direction (three stars make a triangle); a roll through a blow arms the Riposte
            if(rn<3 && ro>=8 && ro<16)global.sc_move=rn*120;if(rn<3 && ro==10){pl.dodge_cooldown=0;global.sc_press=vk_control;}
            if(o==14 && !fm_own(oid[k]))spell_event_perfect_dodge(pl);}
        // pinned dummies stay where they stand; one that an ability pushed away stays at its new place
        with(ObjectMonster)if(variable_instance_exists(id,"sc_pin")){if(variable_instance_exists(id,"knock_vx") && (knock_vx!=0 || knock_vy!=0)){sc_pin[0]=x;sc_pin[1]=y;}else {x=sc_pin[0];y=sc_pin[1];}}
    } else if(SC_SCENE=="world") {
        // world progression of a 3D level in fast motion (SC_MINUTE = time factor): wait, walk back into the mist,
        // then follow the way of this run into the boss place, where the boss awakens
        if(_t==0){for(var i=0;i<BOSS_SLOT_FINAL;i++)global.boss_spawned[i]=true;global.round_seconds=DWP_T_TRANSITION-1;global.dwp_time_scale=SC_MINUTE;}
        var s=global.dwp;if(s.phase=="open" || s.phase=="done")return;
        var to_gate=point_direction(pl.x,pl.y,s.out_x,s.out_y);
        var wait=SC_ABILITY>0 ? 600 : 240; // --ability 1: linger until the mist is close
        if(_t<wait)global.sc_move=-1;
        else if(_t<wait+240)global.sc_move=to_gate+180;
        else if(dwp_in_court(pl.x,pl.y)){global.round_seconds=max(global.round_seconds,DWP_T_BOSS-2);global.sc_move=point_distance(pl.x,pl.y,s.cx,s.cy)>260 ? point_direction(pl.x,pl.y,s.cx,s.cy) : -1;}
        else {var rt=dwp_route(pl.x,pl.y);global.sc_move=point_direction(pl.x,pl.y,rt.x,rt.y);} // round the boss place to the gate of this run
    } else if(SC_SCENE=="heavy") {
        // 0-869 the heavy hits on the dummies; when the last one has ended, a skeleton guard strikes twice: the first blow
        // hits, the second is dodged at the last moment (roll 3 frames before the cut) and the Samurai answers with a counter
        if(_t>=870 && !variable_global_exists("sc_guard") && !heavy_active(pl)) {
            for(var i=0;i<array_length(global.sc_dummies);i++)if(instance_exists(global.sc_dummies[i]))instance_destroy(global.sc_dummies[i]);
            global.sc_dummies=[];var g=sc_dummy(pl.x+62,pl.y-4,false);global.sc_roll_t=-99; // inside 85 % of its reach (78), the start condition
            if(instance_exists(g)){g.skeleton_role="guard";g.monster_scale=1.65;g.damage=6;foe_heavy_enable(g);g.fh_cd=.2;global.sc_guard=g;}
            pl.weapon_cooldown=99999;global.foe_heavy_m=undefined;foe_heavy_metrics();global.sc_strike=0;
        }
        if(variable_global_exists("sc_guard") && instance_exists(global.sc_guard)) {
            var g=global.sc_guard,S=g.fh_state;
            if(is_struct(S) && S.stage==0 && S.t<.05 && !variable_struct_exists(S,"sc")){S.sc=true;global.sc_strike++;}
            if(!is_struct(S) && global.sc_strike==1){g.fh_cd=min(g.fh_cd,.3);global.foe_heavy_m.next=0;}
            if(is_struct(S) && global.sc_strike==2 && S.stage==0 && S.t>=S.C.wind-.05 && !variable_struct_exists(S,"rolled")){S.rolled=true;global.sc_press=vk_control;global.sc_roll_t=_t;}
            if(_t<global.sc_roll_t+14)global.sc_move=180; // the roll leads away from the guard
            if(global.sc_strike>=2 && !is_struct(S))g.fh_cd=99;
        }
    } else if(SC_SCENE=="guardian") {
        // 0-89 the group rests; at 90 one blow on the guardian wakes the group and it rises; it walks to the hero and
        // strikes, its heavy strike comes from 150 on; at 560 it falls (death strip)
        var g=global.sc_guard;pl.weapon_cooldown=99999;global.sc_move=-1;
        if(instance_exists(g)){if(_t==90)g.hp-=1;if(_t==150)g.fh_cd=1.2;if(_t==560)g.hp=0;}
    } else if(SC_SCENE=="boss" || SC_SCENE=="horde") {
        // Circle-strafe: around the boss at ~300 px, in the horde around the start point.
        var cx=global.sc_cx,cy=global.sc_cy,r=SC_SCENE=="boss" ? SC_ORBIT : 160;
        if(SC_SCENE=="boss"){if(!instance_exists(global.active_boss))return;cx=global.active_boss.x;cy=global.active_boss.y;
            if(variable_instance_exists(global.active_boss,"hyd")){cy+=200;r=min(r,140);}} // the hydra: in the half circle in front of its pool
        var a=point_direction(cx,cy,pl.x,pl.y),dist=point_distance(cx,cy,pl.x,pl.y);
        global.sc_move=a+90+60*clamp((dist-r)/80,-1,1);
    }
}
function sc_controller_tick() {
    if(!variable_global_exists("sc_stage") || !instance_exists(ObjectPlayer))return;
    global.sc_frame++;var f=global.sc_frame,pl=ObjectPlayer;global.sc_press=-1;
    var hp0=pl.hp;pl.hp=max(pl.hp,pl.max_hp*.9);if(variable_instance_exists(pl,"heal_token"))pl.heal_seen+=pl.hp-hp0; // the top-up of the recorder is no heal (heal_numbers_step, K78)
    if(SC_SCENE=="techmini"){sc_mini_tick(f);return;}
    if(SC_SCENE=="dragonsheet" || SC_SCENE=="dragonfilm" || SC_SCENE=="dragonult" || SC_SCENE=="techboss" || SC_SCENE=="techfoe"){if(variable_global_exists("boss_test") && is_struct(global.boss_test))global.boss_test.invulnerable=true;if(SC_SCENE=="dragonfilm")sc_film_tick(f);else if(SC_SCENE=="dragonult" && SC_BOSS=="hydra")sc_hult_tick(f);else if(SC_SCENE=="dragonult")sc_ult_tick(f);else sc_dragon_tick(f);return;}
    // --boss-hp: start the boss in a later phase (phase follows HP), once
    if(SC_BOSS_HP<1 && instance_exists(global.active_boss) && !variable_global_exists("sc_hp_set")){global.sc_hp_set=true;global.active_boss.hp=global.active_boss.max_hp*SC_BOSS_HP;}
    if(SC_SCENE=="boss"){if(variable_global_exists("boss_test") && is_struct(global.boss_test))global.boss_test.invulnerable=true;}
    else {
        global.next_levelup_time=1000000000;
        if(SC_SCENE!="horde" && !(SC_SCENE=="w3tour" && SC_MINUTE>=1) && instance_exists(ObjectSpawner))ObjectSpawner.population_timer=999;
    }
    if(f==20)sc_setup();
    if(f>20)sc_drive(f-21);
    if(SC_SCENE=="techplate"){sc_plate_tick(f);return;}
    if(SC_SCENE=="techbook"){sc_tech_tick(f);return;}
    if(SC_SCENE=="techrx"){sc_rx_tick(f);return;}
    if(SC_SCENE=="w3tour"){sc_w3tour_tick(f);return;}
    if(SC_SCENE=="w3gates"){sc_w3gates_tick(f);return;}
    var t=f-21-SC_START;
    global.sc_shot=(t>=0 && t<SC_FRAMES*SC_EVERY && t mod SC_EVERY==0) ? t div SC_EVERY : -1;
    if(SC_SCENE=="skillbook" && t>=0){
        // Each cast has a different peak, e.g. a projectile in flight vs. a delayed column.
        var samples=[11,16,45,24,14,23,14,21,12,24,12,39,12,28,30,17,16,18,13,69,24,29,21,14,19,73,49,14,22,28,54,29,17,24,19,23,30,27,19,22,51,68,42,32,34,41,19,69,34,38,47,38,37,44,43,43,26,38,49,50,29,39,39,40,19,72,25,25,25,49,25,29,39,41,49,56,47,60,52,47,27,62,27,30,35,34,34,42,13,13,13,20,13,66,13,23,27,29,27,38,25,45,31,37,16,17,17,14,17,17,20,20,23,21,20,19,29,29,29,23];
        var idx=t div SC_EVERY;
        global.sc_shot=idx<120 && t mod SC_EVERY==samples[idx] ? idx : -1;
        if(t>=SC_FRAMES*SC_EVERY+2){
            var missed=[];
            for(var i=0;i<array_length(global.sc_ids);i++){
                var sid=global.sc_ids[i];
                if(!variable_struct_exists(global.sc_seen,string(sid)))array_push(missed,sid);
            }
            // Verify the live icon lookup, including the neutral form, after all casts.
            if(!shader_is_compiled(sh_skill3d))array_push(missed,"shader");
            for(var i=0;i<120;i++){
                var sid=global.sc_ids[i],pic=spell_icon_source(sid);
                var expected=asset_get_index("icon_form_"+fm_key(fm_form_of(sid)));
                if(!is_array(pic) || pic[0]!=expected || pic[1]!=i mod 8 || sprite_get_number(expected)!=8)
                    array_push(missed,"icon "+string(sid));
            }
            if(sprite_get_number(icon_fusion)!=21 || sprite_get_width(icon_fusion)!=640 || sprite_get_height(icon_fusion)!=640)
                array_push(missed,"fusion atlas");
            var ok=global.sc_saved==120 && array_length(variable_struct_get_names(global.sc_seen))==120 && array_length(missed)==0;
            show_debug_message("SCENE_RESULT "+json_stringify({passed:ok,checks:242,failures:missed,
                metrics:{frames:global.sc_saved,scene:SC_SCENE,ids:global.sc_ids}}));
            game_end();return;
        }
    }
    if(t>=SC_FRAMES*SC_EVERY+2) {
        if(SC_SCENE=="skill3d"){
            var complete=global.sc_saved==SC_FRAMES && !array_contains(global.sc_impact,-1);
            show_debug_message("SCENE_RESULT "+json_stringify({passed:complete,checks:3,failures:complete ? [] : ["missing cast or frame"],
                metrics:{frames:global.sc_saved,scene:SC_SCENE,first_impacts:global.sc_impact}}));
            game_end();return;
        }
        show_debug_message("SCENE_RESULT "+json_stringify({passed:global.sc_saved>0,checks:1,failures:[],metrics:{frames:global.sc_saved,scene:SC_SCENE,reactions:run_stats_get(-4).casts,seen:variable_struct_get_names(global.rx.seen),
            heavy:variable_global_exists("foe_heavy_m") ? global.foe_heavy_m : 0,sword:global.sword_combo_metrics}}));
        game_end();
    }
}

// ---------------------------------------------------------------- w3gates (3D levels, 06.12.2026)
// The ways into the boss place from minute 25 on (user: a different one from run to run). The course of the level
// starts with the seed of the recording (--ability N, default 4242) while the hero waits at the start; then he stands
// in front of every gate in turn and at last in the middle of the place, a picture at each. The gate of this run
// stands open, the others are closed. The mist waits (time scale 0), no enemies.
function sc_w3gates_tick(_f) {
    var pl=ObjectPlayer,t=_f-21;if(t<0)return;
    if(!variable_global_exists("sc_wg")) {
        global.sc_wg={shots:[],end_:false};
        for(var i=0;i<BOSS_SLOT_FINAL;i++)global.boss_spawned[i]=true;
        global.dwp_seed_override=SC_ABILITY>0 ? SC_ABILITY : 4242;global.dwp_time_scale=0;dwp_debug_skip("transition");
    }
    var D=global.sc_wg,s=global.dwp,n=array_length(s.gates),i=t div 60-1,q=t mod 60;if(D.end_)return;
    with(ObjectMonster)instance_destroy();
    pl.hp=pl.max_hp;pl.weapon_cooldown=99999;pl.class_pending=0;global.active_spells=[];global.sc_shot=-1;global.sc_move=-1;
    if(i<0)return; // a second at the start: the gates out of view close
    if(i>n){D.end_=true;show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(D.shots)>0,checks:1,failures:[],metrics:{frames:array_length(D.shots),scene:SC_SCENE,shots:D.shots,fights:[]}}));game_end();return;}
    if(q==0){if(i<n){var g=s.gates[i];pl.x=g.x+(g.ox-g.x)*1.3;pl.y=g.y+(g.oy-g.y)*1.3;}else{pl.x=s.cx;pl.y=s.cy;}}
    if(q==50){global.sc_shot=array_length(D.shots);array_push(D.shots,{i:global.sc_shot,label:i<n ? dwp_gate_name(i) : "mitte",moment:i<n ? (i==s.gate_open ? "offen" : (s.gates[i].shut ? "zu" : "noch offen")) : "bossplatz",t:0,phase:0,state:"-"});}
}

// ---------------------------------------------------------------- w3tour (sunken temple, 05.12.2026)
// One recording, sixteen pictures: eight places of the 3D level (start, south gate with its fire bowls, hall, a pillar
// of the hall, colonnade, arch, rocks, north gate) with a fight at each: five enemies of the level's pool come at the
// hero, who fights with what the recording gave him (--hits, --learn). Every place lasts 90 frames; a picture of the
// fight on frame 45 and one on frame 80. With --minute N from 1 on the horde of that minute runs as well, and at
// minute 5, 10, ... the boss of that minute comes at the first place. After the eight fixed places: the hero behind a
// tall wall in the south-east (his silhouette), then one place of the run per kind (kit pieces, scripts/run_progress).
/// The castle Nebelgrat (--level 3, 08.12.2026): gatehouse, castle court, the south gate and the middle of the upper
/// court, the keep, the four rooms, the west court, the supply court, the wall walk and the east court.
function sc_w3tour_spots() {
    if(w3_level().key=="nebelgrat")return [[2048,3632,"torhaus"],[2144,2528,"burghof"],[2048,1664,"suedtor"],[2048,1088,"oberer_hof"],[2048,704,"bergfried"],[584,728,"schlafsaal"],[560,2288,"wachstube"],[704,1184,"westhof"],[3488,704,"lager"],[800,3296,"versorgungshof"],[3776,2288,"wehrgang"],[3488,1808,"osthof"]];
    return [[2048,3200,"start"],[2048,2940,"suedtor"],[2048,2330,"saal"],[1600,2560,"saal_saeule"],[3260,900,"kolonnade"],[760,3260,"bogen"],[1110,3660,"felsen"],[2048,1180,"nordtor"]];
}
function sc_w3tour_tick(_f) {
    var S=sc_w3tour_spots(),t=_f-21,pl=ObjectPlayer;if(t<0)return;
    if(!variable_global_exists("sc_w3")){global.sc_w3={shots:[],end_:false,more:undefined};global.run_progress_force=true;}
    var D=global.sc_w3,i=t div 90,q=t mod 90;if(D.end_)return;
    if(is_undefined(D.more) && i>=array_length(S)) {
        D.more=[w3_level().key=="nebelgrat" ? [560,1700,"hinter_mauer"] : [3300,2966,"hinter_mauer"]];var rp=run_progress(),seen={}; // the castle: north of the wall of the guard room
        for(var k=0;k<array_length(rp.pois);k++){var o=rp.pois[k];if(run_progress_explore_kind(o.kind) && !variable_struct_exists(seen,o.kind)){seen[$ o.kind]=true;array_push(D.more,[o.x,o.y+120,"ort_"+o.kind]);}}
    }
    if(!is_undefined(D.more))for(var k=0;k<array_length(D.more);k++)array_push(S,D.more[k]);
    if(i>=array_length(S)){D.end_=true;show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(D.shots)>0,checks:1,failures:[],metrics:{frames:array_length(D.shots),scene:SC_SCENE,shots:D.shots,fights:[]}}));game_end();return;}
    if(q==0) {
        if(SC_MINUTE<1)with(ObjectMonster)instance_destroy();
        global.sc_dummies=[];pl.x=S[i][0];pl.y=S[i][1];global.sc_cx=pl.x;global.sc_cy=pl.y;
        if(i==0 && SC_MINUTE>=1){global.round_seconds=SC_MINUTE*60-1;if(instance_exists(ObjectSpawner))ObjectSpawner.population_timer=0;}
        if(string_pos("ort_",S[i][2])!=1)for(var k=0;k<5;k++)sc_dummy(pl.x+lengthdir_x(120+(k mod 2)*50,k*72+20),pl.y+lengthdir_y(100+(k mod 2)*40,k*72+20),true,k!=0); // a place of the run is pictured without a fight
    }
    if(q==45 || q==80){global.sc_shot=array_length(D.shots);array_push(D.shots,{i:global.sc_shot,label:S[i][2],moment:q==45 ? "kampf" : "ort",t:round(q/6)/10,phase:0,state:"-"});}
}

// ---------------------------------------------------------------- dragonsheet (user 02.12.2026)
// "ein screenshot von jeder Attacke des drachen": every attack of the dragon (and the later-phase forms that look
// different) is forced one after the other and pictured four times: announcement, start, middle and late part of its
// effect. The dragon keeps the life of that phase, the player stands still beside it, unhurt and without own attacks
// (they would cover the dragon's effects). Then four timed fights of 60 s against the dragon (sc_dragon_fights): its
// life is raised a hundredfold for the window, so it never dies and stays in phase 1; the damage dealt gives the damage
// per second and the time the real dragon would last.
// ---------------------------------------------------------------- techmini (K46 Technikbuch)
// The three minibosses one after another, each attacking ten seconds on its own rotation (lightning, lob, fan, charge,
// ring, thorns, cage); a picture every 40 frames, the figure unhurt and without own attacks.
function sc_mini_tick(_f) {
    var pl=ObjectPlayer;
    if(!variable_global_exists("sc_mn"))global.sc_mn={shots:[],end_:false};
    var D=global.sc_mn,M=[["mini_sentinel","Waldwaechter"],["mini_warden","Runenwaechter"],["mini_thornkeeper","Dornenhueter"]];global.sc_shot=-1;global.sc_move=-1;
    if(_f==20)game_set_speed(240,gamespeed_fps);
    if(_f<120 || D.end_)return;
    pl.hp=pl.max_hp;global.next_levelup_time=1000000000;pl.weapon_cooldown=99999;pl.class_pending=0;global.active_spells=[];
    if(instance_exists(ObjectSpawner))ObjectSpawner.population_timer=999;
    var t=_f-120,k=t div 720,q=t mod 720;
    if(k>=3){D.end_=true;troom_clear_boss();show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(D.shots)>0,checks:1,failures:[],metrics:{frames:array_length(D.shots),scene:SC_SCENE,shots:D.shots,fights:[]}}));game_end();return;}
    if(q==0){with(ObjectMonster)if(!boss_is_actor(id))instance_destroy();troom_clear_boss();var b=boss_spawn(M[k][0]);if(instance_exists(b)){b.x=clamp(pl.x+240,64,room_width-64);b.y=clamp(pl.y-10,64,room_height-64);}}
    if(q>=90 && (q mod 40)==10){var b=global.active_boss,st=instance_exists(b) ? string(b.boss_state) : "-";global.sc_shot=array_length(D.shots);
        array_push(D.shots,{i:global.sc_shot,label:M[k][1],moment:string(round(q/6)/10)+" s "+st,t:0,phase:0,state:st});}
}
function sc_dragon_plan() {
    // techfoe (K46 Technikbuch): the nine abilities of the boss at --minute, phase 1, in their order
    if(SC_SCENE=="techfoe"){var bb=global.active_boss,dd=instance_exists(bb) ? boss_v2_definition(bb.boss_id) : undefined,PP=[];if(is_struct(dd))for(var i=0;i<min(9,array_length(dd.abilities));i++)array_push(PP,[string(i+1)+" "+dd.abilities[i].name,i+1,1]);
        if(is_struct(dd) && array_length(dd.abilities)>5 && dd.abilities[5].mechanic=="bounded_brood")array_push(PP,["6 "+dd.abilities[5].name+" ab Phase 3",6,3]);return PP;} // the brood's closing poison ring (K46)
    // [label, ability 1-9, phase]
    // techboss (K46 Technikbuch): one example of each technique the dragon shows, no fights afterwards
    if(SC_SCENE=="techboss")return [["Strahl - Feuerstrahl",1,1],["Strahl gefaechert - Feuerbogen",2,1],["Flaeche - Magmaeruption",3,1],["Fall - Meteoritenregen",4,1],
        ["Einschlag, Staubkranz - Bodeneinschlag",5,1],["Welle - Fluegelsturm",6,1],["Flug feindlich - Void-Kugeln",7,1],["Wirbel - Feuerwirbel",8,1],["Ring - Feuerringe",8,2],["Flug Salve - Void-Salven",9,1]];
    static p=[["1 Feuerstrahl",1,1],["1 Feuerstrahl ab Phase 3",1,3],["2 Feuerbogen",2,1],["2 Geteilter Atem ab Phase 3",2,3],
        ["3 Magmaeruption",3,1],["3 Flammenlabyrinth ab Phase 2",3,2],["4 Meteoritenregen",4,1],["4 Meteoritenregen ab Phase 3",4,3],
        ["5 Bodeneinschlag",5,1],["6 Fluegelsturm",6,1],["7 Void-Kugeln",7,1],["8 Feuerwirbel",8,1],["8 Feuerringe ab Phase 2",8,2],["9 Void-Salven",9,1]];
    return p;
}
function sc_dragon_fights() {
    // [label, minute, talent preset of the test menu (0 none, 1 end of act 1, 4 all), orbit radius of the player]
    static p=[["Aufnahme-Szene (Minute 15, keine Talente, Abstand 300)",15,0,300],["Minute 30, keine Talente",30,0,130],
        ["Minute 30, Talente Ende Akt 1",30,1,130],["Minute 30, alle Talente (Standard im Testmenue)",30,4,130]];
    return p;
}
function sc_talent_spent() {var s=0;if(!variable_global_exists("talent_ranks") || !is_struct(global.talent_ranks))return 0;var n=variable_struct_get_names(global.talent_ranks);for(var i=0;i<array_length(n);i++)s+=global.talent_ranks[$ n[i]];return s;}
function sc_items() {var k=0;if(!variable_global_exists("equipment") || !is_struct(global.equipment))return 0;var s=equipment_slots();for(var i=0;i<array_length(s);i++)if(is_struct(global.equipment[$ s[i]]))k++;return k;}
function sc_skills() {
    var out="",lists=[global.active_spells,global.passive_spells];
    for(var l=0;l<2;l++)for(var i=0;i<array_length(lists[l]);i++){var d=GetSpellData(lists[l][i].id);out+=(out=="" ? "" : ", ")+(is_struct(d) ? d.name : string(lists[l][i].id))+" "+string(lists[l][i].level);}
    return out;
}
function sc_dragon_tick(_f) {
    var pl=ObjectPlayer,b=global.active_boss;
    if(!variable_global_exists("sc_ds"))global.sc_ds={stage:0,v:0,t0:150,fa:-1,w:0,a:0,shots:[],fights:[],fi:0,real:1,hp0:0,sd0:0,ad0:0};
    var D=global.sc_ds;global.sc_shot=-1;global.sc_move=-1;
    if(_f==20){game_set_speed(240,gamespeed_fps);global.next_levelup_time=1000000000;} // the frame time is fixed: faster only saves waiting
    if(D.stage==2 || _f<150)return; // the dragon's intro
    if(D.stage==0) {
        if(!instance_exists(b))return;
        pl.weapon_cooldown=99999;pl.class_pending=0;global.active_spells=[];global.spell_fields=[];global.spell_bursts=[];global.next_levelup_time=1000000000;
        var P=sc_dragon_plan();
        if(D.v>=array_length(P) && (SC_SCENE=="techboss" || SC_SCENE=="techfoe")){D.stage=2;show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(D.shots)>0,checks:1,failures:[],metrics:{frames:array_length(D.shots),scene:SC_SCENE,shots:D.shots,fights:[]}}));game_end();return;}
        if(D.v>=array_length(P)){bv2_clear_owner(b);global.hostile_bullets=[];D.stage=1;D.fi=0;D.t0=_f;return;}
        if(SC_SCENE=="techboss")global.dult_off=true;
        var v=P[D.v],ph=v[2];b.boss_phase=ph;b.hp=b.max_hp*[1,.7,.45,.2][ph-1];
        if(D.fa<0) {
            if(_f-D.t0==1){bv2_clear_owner(b);global.hostile_bullets=[];pl.x=clamp(b.x+300,64,room_width-64);pl.y=clamp(b.y+30,64,room_height-64);}
            if(_f-D.t0>=60){global.boss_test.ability=-1;if(boss_v2_force_attack(b,v[1])){D.fa=_f;D.w=b.v2_warning;D.a=b.v2_active;}else{show_debug_message("SCENE dragon ability "+string(v[1])+" refused");D.v++;D.t0=_f;}}
            return;
        }
        var t=(_f-D.fa)/60,moments=[D.w*.75,D.w+max(.35,D.a*.12),D.w+D.a*.4,D.w+D.a*.72],names=["Ankuendigung","Beginn","Mitte","spaet"];
        for(var k=0;k<4;k++)if(_f-D.fa==round(moments[k]*60) && global.sc_shot<0){global.sc_shot=array_length(D.shots);array_push(D.shots,{i:global.sc_shot,label:v[0],moment:names[k],t:round(moments[k]*10)/10,phase:ph,state:b.boss_state,burn:b.burn_time,shock:b.shock_time,slow:b.slow_time,flashes:variable_global_exists("light_flashes") ? array_length(global.light_flashes) : 0,cast:b.boss_cast,ang:b.dragon_angle,bx:b.x,by:b.y,geo:(b.boss_state=="active" ? dragon_attack_geometry(b) : 0),beams:fx_fire_beams(),pulses:variable_global_exists("light_pulses") ? array_length(global.light_pulses) : 0,hz:sc_hz_list()});}
        if(t>=D.w+D.a+.4){D.v++;D.t0=_f;D.fa=-1;}
        return;
    }
    var F=sc_dragon_fights();
    if(D.fi>=array_length(F)) {
        D.stage=2;
        show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(D.shots)>0,checks:1,failures:[],metrics:{frames:array_length(D.shots),scene:SC_SCENE,shots:D.shots,fights:D.fights}}));
        game_end();return;
    }
    var c=F[D.fi],ft=_f-D.t0;
    if(ft==1) {
        var rq=boss_test_request("storm_warden",c[1],SC_CLASS,1337,-1,false,1,9);
        rq.talents=c[2];rq.restore_character=global.boss_test.restore_character;rq.restore_level=global.boss_test.restore_level;
        global.boss_test_pending=rq;boss_test_pending_start();pl.weapon_cooldown=0;global.next_levelup_time=1000000000;
        if(instance_exists(global.active_boss)){pl.x=clamp(global.active_boss.x+c[3],64,room_width-64);pl.y=clamp(global.active_boss.y,64,room_height-64);}
        return;
    }
    if(!instance_exists(b))return;
    var a=point_direction(b.x,b.y,pl.x,pl.y),dist=point_distance(b.x,b.y,pl.x,pl.y);global.sc_move=a+90+60*clamp((dist-c[3])/80,-1,1);
    global.next_levelup_time=1000000000;
    if(ft==150){D.real=b.max_hp;b.max_hp*=100;b.hp=b.max_hp;D.hp0=b.hp;var T=run_totals();D.sd0=T.spell_damage;D.ad0=T.auto_damage;}
    if(ft==150+3600) {
        var T=run_totals(),dmg=D.hp0-b.hp,dps=dmg/60,sd=T.spell_damage-D.sd0,ad=T.auto_damage-D.ad0;
        array_push(D.fights,{label:c[0],minute:c[1],talent_points:sc_talent_spent(),items:sc_items(),level:global.current_level,skills:sc_skills(),
            dragon_hp:round(D.real),dps:round(dps),seconds:dps>0 ? round(D.real/dps*10)/10 : -1,spell_damage:round(sd),auto_damage:round(ad),max_hp_player:round(pl.max_hp)});
        b.max_hp=D.real;b.hp=D.real;D.fi++;D.t0=_f;
    }
}

// ---------------------------------------------------------------- dragonfilm (user 02.12.2026)
// Films of the dragon attacks as 3D bodies (scripts/dragon3d, 11.12.2026): each one forced from its announcement to
// its end, every fourth frame (15 pictures per second), the figure standing still beside the dragon, unhurt.
// --ability N picks one group of the plan (the parts of the build, 1-4), -1 films all.
function sc_film_plan() {
    // [label, ability 1-9 (-1 the cauldron, -2 the enrage, -3 bite, -4 tail sweep, -5 Himmelsbrand, -6 the dive onto the
    // hero with its landing: started directly), phase,
    // seconds from the start, group]
    static all_=[["1 Feuerstrahl",1,1,8,1],["2 Feuerbogen",2,1,3.6,1],["2 Geteilter Atem ab Phase 3",2,3,8,1],
        ["5 Bodeneinschlag",5,1,5.6,2],["3 Magmaeruption",3,1,5,2],["8 Feuerwirbel",8,1,10,2],["8 Feuerringe ab Phase 2",8,2,13,2],["0 Landung",-6,1,4.5,2],["0 Feuerkessel",-1,2,5,2],["0 Enrage",-2,3,6,2],
        ["4 Meteoritenregen",4,1,7,3],["4 Meteoritenregen ab Phase 3",4,3,8,3],["3 Schachbrett ab Phase 2",3,2,5,3],["7 Void-Kugeln",7,1,6,3],["9 Void-Salven",9,1,6,3],["6 Fluegelsturm",6,1,6,3],
        ["0 Biss",-3,1,1.6,4],["0 Schweif",-4,1,1.8,4],["0 Himmelsbrand",-5,3,12,4]];
    static p=undefined;
    if(is_undefined(p)){p=[];for(var i=0;i<array_length(all_);i++)if(SC_ABILITY<=0 || all_[i][4]==SC_ABILITY)array_push(p,all_[i]);}
    return p;
}
function sc_film_tick(_f) {
    var pl=ObjectPlayer,b=global.active_boss;
    if(!variable_global_exists("sc_fm"))global.sc_fm={v:0,t0:150,fa:-1,shots:[]};
    var D=global.sc_fm,P=sc_film_plan();global.sc_shot=-1;global.sc_move=-1;
    if(_f==20){game_set_speed(240,gamespeed_fps);global.next_levelup_time=1000000000;}
    if(D.v>=99 || _f<150 || !instance_exists(b))return;
    pl.weapon_cooldown=99999;pl.class_pending=0;global.active_spells=[];global.spell_fields=[];global.spell_bursts=[];global.next_levelup_time=1000000000;
    if(D.v>=array_length(P)){D.v=99;show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(D.shots)>0,checks:1,failures:[],metrics:{frames:array_length(D.shots),scene:SC_SCENE,shots:D.shots}}));game_end();return;}
    var e=P[D.v],ph=e[2];b.boss_phase=ph;b.hp=b.max_hp*[1,.7,.45,.2][ph-1];
    if(D.fa<0) {
        if(_f-D.t0==1){bv2_clear_owner(b);global.hostile_bullets=[];global.dult_cage=undefined;pl.x=clamp(b.x+300,64,room_width-64);pl.y=clamp(b.y+30,64,room_height-64);}
        if(_f-D.t0>=60 && e[1]==-1){dult_arena_start(b,{r:300,dur:e[3]-1.2});D.fa=_f;return;}
        if(_f-D.t0>=60 && e[1]==-2){dult_enrage(b);D.fa=_f;return;}
        if(_f-D.t0>=60 && (e[1]==-3 || e[1]==-4)){pl.x=clamp(b.x+b.dragon_facing*(e[1]==-3 ? 170 : -170),64,room_width-64);pl.y=clamp(b.y-20,64,room_height-64);
            b.dragon_melee_cd=0;b.dragon_close_t=99;b.dragon_melee_n=e[1]==-3 ? 0 : 1;if(dragon_melee_try(b))D.fa=_f;else{show_debug_message("SCENE film refused "+e[0]);D.v++;D.t0=_f;}return;}
        if(_f-D.t0>=60 && e[1]==-6){if(!variable_instance_exists(b,"bc_far_time"))bc_catchup_init(b);dult_state(b).air=false;boss_encounter_state(b,"recovery",3);b.bc_catch=undefined;b.bc_far_time=999;b.bc_catch_cd=0; // started here, not left to the flow
            if(bc_catchup_step(b,"dragon",1/60))D.fa=_f;else{show_debug_message("SCENE film refused "+e[0]+" state "+b.boss_state+" far "+string(b.bc_far_time)+" cd "+string(b.bc_catch_cd));D.v++;D.t0=_f;}return;}
        if(_f-D.t0>=60 && e[1]==-5){dult_state(b).air=true;dult_arena_start(b,{r:430,dur:11,to:300});global.boss_test.ability=-1;boss_v2_force_attack(b,8);D.fa=_f;return;}
        if(_f-D.t0>=60){global.boss_test.ability=-1;if(boss_v2_force_attack(b,e[1]))D.fa=_f;else{show_debug_message("SCENE film refused "+e[0]);D.v++;D.t0=_f;}}
        return;
    }
    var fr=_f-D.fa;
    if((fr mod 4)==0 && fr<e[3]*60){global.sc_shot=array_length(D.shots);array_push(D.shots,{i:global.sc_shot,label:e[0],t:round(fr/60*100)/100});}
    if(e[1]==-1 || e[1]==-2){if(b.boss_state!="recovery")boss_encounter_state(b,"recovery",99);b.boss_timer=99;} // the cage alone: the dragon attacks nothing else
    if(e[1]==-6 && fr==30)show_debug_message("SCENE film dive "+string(is_struct(b.bc_catch))+" state "+b.boss_state+" lift "+string(b.bc_lift)); // the landing must be in flight
    if(e[1]==-5 && fr==round(e[3]*30)){global.boss_test.ability=-1;boss_v2_force_attack(b,4);} // Himmelsbrand: the meteors after the tornados
    if(fr>=e[3]*60){D.v++;D.t0=_f;D.fa=-1;global.dult_cage=undefined;if(e[1]==-5)dult_state(b).air=false;}
}

// ---------------------------------------------------------------- dragonult (user 02.12.2026)
// The dragon's written fight (scripts/dragon_ultimate) from the start to the enrage in five minutes: the figure circles
// the dragon unhurt and deals no damage; the life of the dragon is set to the next phase at fixed times (70, 140, 230 s),
// the clock of the last phase is set close to the enrage. Pictures four times a second; every name on screen is logged.
function sc_ult_tick(_f) {
    var pl=ObjectPlayer,b=global.active_boss;
    if(!variable_global_exists("sc_ut"))global.sc_ut={t0:-1,shots:[],says:[],last:"",stage:0,enr:false};
    var D=global.sc_ut;global.sc_shot=-1;global.sc_move=-1;
    if(_f==20){game_set_speed(240,gamespeed_fps);global.next_levelup_time=1000000000;}
    if(_f<150 || !instance_exists(b) || D.stage>=9)return;
    if(D.t0<0){D.t0=_f;pl.x=clamp(b.x+260,64,room_width-64);pl.y=clamp(b.y+40,64,room_height-64);}
    var t=(_f-D.t0)/60;
    pl.weapon_cooldown=99999;pl.class_pending=0;global.active_spells=[];global.spell_fields=[];global.spell_bursts=[];global.next_levelup_time=1000000000;
    var a=point_direction(b.x,b.y,pl.x,pl.y),dist=point_distance(b.x,b.y,pl.x,pl.y);global.sc_move=a+90+60*clamp((dist-230)/80,-1,1);
    if(t>=70 && D.stage==0){D.stage=1;b.hp=b.max_hp*.74;}
    if(t>=140 && D.stage==1){D.stage=2;b.hp=b.max_hp*.49;}
    if(t>=230 && D.stage==2){D.stage=3;b.hp=b.max_hp*.24;}
    if(D.stage==3 && t>=280 && !D.enr){D.enr=true;if(variable_instance_exists(b,"ult") && is_struct(b.ult))b.ult.p4_t=DULT_ENRAGE-3;}
    if(variable_global_exists("dult_banner") && is_struct(global.dult_banner) && global.dult_banner.text!=D.last){D.last=global.dult_banner.text;array_push(D.says,{t:round(t*10)/10,text:D.last});}
    if(((_f-D.t0) mod 15)==0){global.sc_shot=array_length(D.shots);array_push(D.shots,{i:global.sc_shot,t:round(t*10)/10,phase:b.boss_phase,say:D.last,arena:variable_global_exists("dult_cage") && is_struct(global.dult_cage)});}
    if(t>=300){D.stage=9;show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(D.shots)>0,checks:1,failures:[],metrics:{frames:array_length(D.shots),scene:SC_SCENE,shots:D.shots,says:D.says}}));game_end();}
}

// ---------------------------------------------------------------- dragonult --boss hydra (Boss-Design E4, part 3, 08.12.2026)
// The hydra's written fight (hydra_timeline) from the start to the enrage: the figure circles in the half circle in front
// of the pool, unhurt and without damage; the life is set to the next phase at 40 and 95 s, the enrage clock 25 s after
// the arena begins to shrink. Pictures four times a second; every name on screen is logged.
function sc_hult_tick(_f) {
    var pl=ObjectPlayer,b=global.active_boss;
    if(!variable_global_exists("sc_ut"))global.sc_ut={t0:-1,shots:[],says:[],last:"",stage:0,enr:false,shrink_t:-1};
    var D=global.sc_ut;global.sc_shot=-1;global.sc_move=-1;
    if(_f==20){game_set_speed(240,gamespeed_fps);global.next_levelup_time=1000000000;}
    if(_f<150 || !instance_exists(b) || !variable_instance_exists(b,"hyd") || D.stage>=9)return;
    var A=b.hyd.arena;
    if(D.t0<0){D.t0=_f;pl.x=A.cx;pl.y=A.cy+150;}
    var t=(_f-D.t0)/60;
    pl.weapon_cooldown=99999;pl.class_pending=0;global.active_spells=[];global.spell_fields=[];global.spell_bursts=[];global.next_levelup_time=1000000000;
    var a=point_direction(A.cx,A.cy+150,pl.x,pl.y),dist=point_distance(A.cx,A.cy+150,pl.x,pl.y);global.sc_move=a+90+60*clamp((dist-90)/80,-1,1);
    if(t>=40 && D.stage==0){D.stage=1;b.hp=b.max_hp*.69;}
    if(t>=95 && D.stage==1){D.stage=2;b.hp=b.max_hp*.34;}
    if(D.stage==2 && D.shrink_t<0 && is_struct(A.shrink))D.shrink_t=t;
    if(D.shrink_t>=0 && t>=D.shrink_t+25 && !D.enr){D.enr=true;if(variable_instance_exists(b,"ult") && is_struct(b.ult))b.ult.p4_t=DULT_ENRAGE-3;}
    if(variable_global_exists("dult_banner") && is_struct(global.dult_banner) && global.dult_banner.text!=D.last){D.last=global.dult_banner.text;array_push(D.says,{t:round(t*10)/10,text:D.last});}
    if(((_f-D.t0) mod 15)==0){global.sc_shot=array_length(D.shots);array_push(D.shots,{i:global.sc_shot,t:round(t*10)/10,phase:b.boss_phase,say:D.last,arena:A.on});}
    if((D.enr && t>=D.shrink_t+42) || t>=260){D.stage=9;show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(D.shots)>0,checks:1,failures:[],metrics:{frames:array_length(D.shots),scene:SC_SCENE,shots:D.shots,says:D.says}}));game_end();}
}

// ---------------------------------------------------------------- techplate (K46, 04.12.2026)
// The techniques the user judged on the colour plate (04.12.2026, version B chosen): Flug and Einschlag (fireball rank
// 6), Kette (chain lightning rank 1 and 6), Welle/Ring (frost nova), Sog (gravity well) and the Schlagbogen of the class
// (--element, --element2, --hits), at fixed moments after the cast. Before 04.12. the scene was "styleplate" and
// compared the three versions of the colour table.
function sc_plate_spots() {static d=[[210,-30],[60,70],[150,-90],[280,40],[330,-60],[250,-120],[380,10]];return d;}
function sc_plate_list() {
    static e=[["Flug - Feuerball Rang 6",101,6,[[12,"Flug"],[28,"Einschlag 1"],[36,"Einschlag 2"],[46,"Einschlag 3"]]],["Kette - Kettenblitz Rang 1",103,1,[[12,"Kette"]]],
        ["Kette mit Einschlag - Kettenblitz Rang 6",103,6,[[12,"Kette"],[22,"spaet"]]],["Welle-Ring - Frostnova Rang 1",104,1,[[9,"Ring 1"],[15,"Ring 2"],[24,"Ring 3"],[38,"Ring 4"]]],
        ["Sog - Gravitationsbrunnen Rang 1",114,1,[[22,"Sog"]]]];
    return e;
}
/// Technikbuch (K46, 04.12.2026): one example of each player-side technique, pictured at five moments after the cast,
/// then the first auto hits (Schlagbogen) and the passives on the figure (Aura/Schild, Beschwoerung via --passives).
function sc_tech_spots() {static d=[[210,-30],[56,6],[150,-90],[280,40],[330,-60],[250,-120],[380,10]];return d;}
function sc_tech_list() {
    static e=[["Flug, Einschlag - Feuerball Rang 1",101,1],["Flug, Einschlag - Feuerball Rang 6",101,6],
        ["Kette - Kettenblitz Rang 1",103,1],["Kette mit Einschlag - Kettenblitz Rang 6",103,6],["Welle-Ring - Frostnova Rang 1",104,1],
        ["Fall - Sternenfall Rang 1",113,1],["Sog - Gravitationsbrunnen Rang 1",114,1],["Lichtsaeule - Sonnenurteil Rang 1",118,1],
        ["Flug - Frostlanze Rang 1",123,1],["Flug - Frostlanze Rang 6",123,6],
        ["Bodenwelle Eis - Frostnova Rang 6",104,6]]; // rank 9 = rank 6 since 05.12.2026 (Haki out)
    return e;
}
/// Reactions of Codex (05.12.2026): every reaction with a new form through its real entry rx_ignite (as the finisher
/// calls it: ignition on the body, the form on the ignition frame, the reaction on its damage frame), pictured at its
/// moments. The pairs are (finisher element, state element), so the seven rows of the ignition all show once. The soul
/// burn comes last: its target dies and the soul flames jump to the neighbours.
function sc_rx_spots() {static d=[[120,0],[175,35],[70,45],[185,-55],[60,-75]];return d;}
function sc_rx_list() {
    static e=[["Zuendung Blitz, Ueberladung",0,2,[[9,"Zuenden"],[16,"Zuendbild"],[26,"Kontakt"],[42,"Ausklang"]]],
        ["Zuendung Feuer, Dampf",1,0,[[16,"Zuendbild"],[28,"An"],[80,"Schleife"],[206,"Aus"]]],
        ["Zuendung Eis, Zerspringen, Eissplitter",2,1,[[16,"Zuendbild"],[27,"Kontakt"],[36,"Splitter"],[52,"Ausklang"]]],
        ["Zuendung Wind, Schneesturm (Wirbel unveraendert)",1,3,[[16,"Zuendbild"],[28,"An"],[90,"Schleife"],[266,"Aus"]]],
        ["Gewitterwolke, Schlag",2,3,[[28,"An"],[42,"Schlag"],[120,"Schleife"],[266,"Aus"]]],
        ["Zuendung Erde, Magma",0,4,[[16,"Zuendbild"],[28,"An"],[90,"Schleife"],[266,"Aus"]]],
        ["Zuendung Licht, Sonnenfeuer, Heilfunken",0,5,[[16,"Zuendbild"],[30,"Heilfunken"],[60,"Schleife"],[92,"Aus"]]],
        ["Prisma (Strahlen = Kette)",1,5,[[16,"Zuendbild"],[25,"Kontakt"],[38,"Ausklang"]]],
        ["Richtspruch (markierte Ziele)",2,5,[[20,"Abstieg"],[25,"Kontakt"],[42,"Ausklang"]]],
        ["Zuendung Dunkel, Leerenriss",2,6,[[16,"Zuendbild"],[22,"Sog"],[29,"Kontakt"],[48,"Ausklang"]]],
        // addendum of Codex (05.12.2026). Fifth entry: "bolts" one strike of the cloud at each of the five targets (both
        // contact points: under the cloud and on the target), "gift" the reaction with its gift (the larger drawing),
        // "boss" the large ignition on a boss in three states
        ["Gewitterwolke, schraege Schlaege",2,3,[[66,"Ziel 1"],[96,"Ziel 2"],[126,"Ziel 3"],[156,"Ziel 4"],[186,"Ziel 5"]],"bolts"],
        ["Gabe Dampf gross",1,0,[[28,"An"],[80,"Schleife"],[206,"Aus"]],"gift"],
        ["Gabe Magma gross",0,4,[[28,"An"],[90,"Schleife"],[266,"Aus"]],"gift"],
        ["Gabe Schneesturm gross",1,3,[[28,"An"],[90,"Schleife"],[266,"Aus"]],"gift"],
        // The six reactions of K72. --ability 72 also records their fusion openings.
        ["Sandhose",3,4,[[16,"Zuendbild"],[40,"An"],[120,"Schleife"],[220,"Spaet"]]],
        ["Lichtschwingen",3,5,[[16,"Zuendbild"],[40,"An"],[120,"Schleife"],[220,"Spaet"]]],
        ["Spuk",3,6,[[16,"Zuendbild"],[40,"An"],[120,"Schleife"],[200,"Aus"]]],
        ["Bergkristall",4,5,[[16,"Zuendbild"],[40,"An"],[150,"Schleife"],[280,"Spaet"]]],
        ["Erdgrab",4,6,[[12,"Zuendbild"],[30,"An"],[60,"Schleife"],[90,"Aus"]]],
        ["Finsternis",5,6,[[16,"Zuendbild"],[40,"An"],[120,"Schleife"],[220,"Spaet"]]],
        // the dummy dies in this one, so it comes after everything that ignites on it
        ["Seelenflamme, Sprung",0,6,[[28,"An"],[70,"Schleife"],[112,"Sprung"],[138,"Gelandet"]]],
        ["Grosse Zuendung am Boss",2,0,[[41,"Feuer"],[121,"Eis"],[201,"Dunkel"],[215,"Leerenblitz"]],"boss"]];
    if(SC_ABILITY==72){
        static pairs=[];
        if(array_length(pairs)==0)for(var j=0;j<array_length(e);j++){
            var entry=e[j];if(entry[1]<3)continue;
            var moments=[[11,"Anlauf"],[18,"Treffer"],[46,"Schleife"],[84,"Spaet"]];
            array_push(pairs,[entry[0],entry[1],entry[2],moments],[entry[0]+" Fusion",entry[1],entry[2],moments,"fusion"]);
        }
        return pairs;
    }
    return e;
}
function sc_rx_tick(_f) {
    var pl=ObjectPlayer;
    if(!variable_global_exists("sc_rb"))global.sc_rb={shots:[],done:false,verified:0,errors:[]};
    var S=global.sc_rb,E=sc_rx_list(),blk=SC_ABILITY==72 ? 110 : 300,n=array_length(E);global.sc_shot=-1;global.sc_move=-1;
    var t=_f-80;if(t<0 || S.done)return;
    global.next_levelup_time=1000000000;global.active_spells=[];pl.weapon_cooldown=99999;pl.class_pending=0;
    if(t>=n*blk){
        S.done=true;var ok=array_length(S.shots)>0;
        if(SC_ABILITY==72)ok=S.verified==12 && array_length(S.shots)==48 && array_length(S.errors)==0;
        show_debug_message("SCENE_RESULT "+json_stringify({passed:ok,checks:1+S.verified,failures:S.errors,metrics:{frames:array_length(S.shots),scene:SC_SCENE,shots:S.shots,fights:[],seen:variable_struct_get_names(global.rx.seen)}}));game_end();return;
    }
    var k=t div blk,q=t mod blk,e=E[k],D=sc_rx_spots(),mode=array_length(e)>4 ? e[4] : "";
    if(q==0){global.rx.duo={};if(mode=="gift")global.rx.duo[$ rx_key(e[1],e[2])]=true;}
    if(mode=="boss") {
        if(q==0){global.spell_fields=[];global.tech_fx=[];for(var j=0;j<array_length(global.sc_dummies);j++)if(instance_exists(global.sc_dummies[j])){global.sc_dummies[j].x=-4000;global.sc_dummies[j].y=-4000;}boss_spawn("behemoth");}
        var bo=instance_find(ObjectBossMonster,0);
        if(bo!=noone){bo.x=global.sc_cx+170;bo.y=global.sc_cy+10;bo.hp=bo.max_hp; // held in place: the ignition is the subject
            if(q==30)rx_ignite(2,0,bo,40);if(q==110)rx_ignite(2,1,bo,40);if(q==190)rx_ignite(2,6,bo,40);}
        for(var m=0;m<array_length(e[3]);m++)if(q==e[3][m][0]){global.sc_shot=array_length(S.shots);array_push(S.shots,{i:global.sc_shot,label:e[0],moment:e[3][m][1],t:0,phase:0,state:""});}
        return;
    }
    if(mode=="bolts" && q>=17) {
        // the cloud stops striking on its own; one strike per target, 30 frames apart
        var cf=undefined;for(var j=0;j<array_length(global.spell_fields);j++)if(global.spell_fields[j].kind=="cx_cloud")cf=global.spell_fields[j];
        if(is_struct(cf)){cf.next=99999;var bj=(q-60) div 30;if(q>=60 && (q-60) mod 30==0 && bj<array_length(global.sc_dummies) && instance_exists(global.sc_dummies[bj]))rx_strike(global.sc_dummies[bj],1,cf);}
    }
    if(q==0){global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];global.spell_links=[];
        for(var j=0;j<min(array_length(D),array_length(global.sc_dummies));j++)if(instance_exists(global.sc_dummies[j])){var dj=global.sc_dummies[j];dj.x=global.sc_cx+D[j][0];dj.y=global.sc_cy+D[j][1];dj.hp=999999;dj.mark_until=0;}}
    if(q==3 && e[2]==5 && e[1]==2)for(var j=0;j<array_length(global.sc_dummies);j++)if(instance_exists(global.sc_dummies[j]))global.sc_dummies[j].mark_until=global.round_seconds+20; // Richtspruch strikes the marked ones
    if(q==5 && instance_exists(global.sc_dummies[0])){
        if(mode=="fusion")rx_fused_pair(global.sc_dummies[0],[e[1],e[2]],80);
        else rx_ignite(e[1],e[2],global.sc_dummies[0],40);
    }
    if(SC_ABILITY==72 && q==20){
        var found=false,art=rx_k72_art(rx_key(e[1],e[2]));
        for(var j=0;j<array_length(global.spell_fields);j++){
            var field=global.spell_fields[j];
            if(variable_struct_exists(field,"rxart") && field.rxart[0]==art[0] && field.fusion==(mode=="fusion"))found=true;
        }
        if(found)S.verified++;else array_push(S.errors,e[0]);
    }
    if(q==100 && e[1]==0 && e[2]==6 && instance_exists(global.sc_dummies[0])){var d0=global.sc_dummies[0];d0.hp=1;apply_attack_damage(d0,50,pl,-4);} // the burning one dies: its soul flames jump on
    for(var m=0;m<array_length(e[3]);m++)if(q==e[3][m][0]){global.sc_shot=array_length(S.shots);array_push(S.shots,{i:global.sc_shot,label:e[0],moment:e[3][m][1],t:SC_ABILITY==72 ? round((q-5)*100/60)/100 : 0,phase:0,state:""});}
}
function sc_tech_tick(_f) {
    var pl=ObjectPlayer;
    if(!variable_global_exists("sc_tb"))global.sc_tb={shots:[],done:false,hits:0};
    var S=global.sc_tb,E=sc_tech_list(),blk=150,n=array_length(E);global.sc_shot=-1;global.sc_move=-1;
    var t=_f-80;if(t<0 || S.done)return;
    global.next_levelup_time=1000000000;global.active_spells=[];
    var shot=function(_S,_label,_mom){global.sc_shot=array_length(_S.shots);array_push(_S.shots,{i:global.sc_shot,label:_label,moment:_mom,t:0,phase:0,state:""});};
    if(t<n*blk) {
        pl.weapon_cooldown=99999;pl.class_pending=0;
        var k=t div blk,q=t mod blk,e=E[k];
        // the spell counts as learnt at its rank (spell_level drives the stage of the technique book);
        // the endless cooldown keeps it from casting by itself
        var sd=GetSpellData(e[1]);if(is_struct(sd) && sd.type==SPELL_TYPE.ACTIVE)global.active_spells=[{id:e[1],name:sd.name,type:"active",level:e[2],cooldown:99999,cooldown_timer:99999}];
        if(q==0){global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];with(ObjectFireball)instance_destroy();global.vfx_band_override=vfx_band(e[2]);
            var D=sc_tech_spots();for(var j=0;j<min(array_length(D),array_length(global.sc_dummies));j++)if(instance_exists(global.sc_dummies[j])){var dj=global.sc_dummies[j];dj.x=global.sc_cx+D[j][0];dj.y=global.sc_cy+D[j][1];dj.hp=999999;}}
        if(q==5 && instance_exists(global.sc_dummies[0]))cast_spell({id:e[1],level:e[2],cooldown:0,cooldown_timer:0},global.sc_dummies[0]);
        var M=[[12,"0,1 s"],[22,"0,3 s"],[36,"0,5 s"],[60,"0,9 s"],[100,"1,6 s"]];
        for(var m=0;m<5;m++)if(q==M[m][0])shot(S,e[0],M[m][1]);
        return;
    }
    var o=t-n*blk;
    // auto hits: the near dummy back in reach, then every new band (K52, scripts/hit_bands) once it is half through
    if(o==0){global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];with(ObjectFireball)instance_destroy();global.vfx_band_override=-1;
        if(instance_exists(global.sc_dummies[1])){var nd=global.sc_dummies[1];nd.x=pl.x+56;nd.y=pl.y+6;nd.hp=999999;}}
    if(o==6)pl.weapon_cooldown=0;
    if(o<360) {
        if(variable_global_exists("heavy_fx"))for(var i=0;i<array_length(global.heavy_fx);i++){var ce=global.heavy_fx[i];
            if(ce.kind!="band" || variable_struct_exists(ce,"sc_seen") || (variable_struct_exists(ce,"wait") && ce.wait>0) || ce.age<ce.dur*.5)continue;
            ce.sc_seen=true;S.hits++;shot(S,"Band - Held Hit "+string(pl.class_combo_index),"Treffer");break;}
        return;
    }
    pl.weapon_cooldown=99999;pl.class_pending=0;
    if(o==380 || o==420)shot(S,"Aura-Schild, Beschwoerung - Splitterschild, Hirschgeist, Lichtfee",o==380 ? "a" : "b");
    // figures of the technique book (K46): the companions of the discharges (no damage, no strikes)
    if(o==430){var xs=[-170,-100,100,170,0],ys=[50,70,70,50,-110],st=["golem","wolf","phoenix","eagle","falcon"],el=[1,1,0,2,-1];
        for(var i=0;i<5;i++)spell_field_add(-3,"cx_ally",pl.x+xs[i],pl.y+ys[i],80,0,2,1,{style:st[i],every:99,el:el[i]});}
    if(o==436)shot(S,"Beschwoerung - Erscheinen der Begleiter","0,1 s");
    if(o==470 || o==500)shot(S,"Beschwoerung - Begleiter der Entladungen",o==470 ? "a" : "b");
    if(o==540)shot(S,"Vergehen - Begleiter der Entladungen","Ende");
    // the rock of the Moosgolem (Fall, Einschlag, Staubkranz)
    if(o==560)spell_field_add(AB3_GOLEM,"fist",pl.x+90,pl.y+20,70,1,.9,5);
    if(o==584)shot(S,"Fall - Fels des Moosgolems","Fall");
    if(o==594)shot(S,"Einschlag, Staubkranz - Fels des Moosgolems","Einschlag");
    // second delivery of Codex (K46, 04.12.2026): the crack of the Bollwerk burst, Gletscher and Erdung, the nova ring of Notwehr,
    // the Eisgeist of Seelenfrost, the small slash of the skeletons and the body aura of the elites
    if(o==600){global.spell_fields=[];global.tech_fx=[];
        spell_field_add(AB3_BULWARK,"quake",pl.x-150,pl.y+80,24,1,.9,5,{ex:pl.x+120,ey:pl.y+80});
        spell_field_add(AB3_BULWARK,"quake",pl.x+170,pl.y-90,24,1,.9,5,{ex:pl.x+230,ey:pl.y+70});}
    if(o==606)shot(S,"Bodenwelle Erde - Riss des Bollwerks","Aufbau");
    if(o==614)shot(S,"Bodenwelle Erde - Riss des Bollwerks","Kontakt");
    if(o==660){global.spell_fields=[];global.tech_fx=[];if(instance_exists(global.sc_dummies[0]))rx_fire(1,4,global.sc_dummies[0],10);}
    if(o==665 || o==674)shot(S,"Bodenwelle Eis - Gletscher",o==665 ? "Aufbau" : "Kontakt");
    if(o==690){global.tech_fx=[];if(instance_exists(global.sc_dummies[3]))rx_fire(2,4,global.sc_dummies[3],10);}
    if(o==693 || o==702)shot(S,"Nova-Ring - Erdung",o==693 ? "Kontakt" : "Nachklang");
    if(o==720){global.tech_fx=[];tech_fx_add("ring_nova",pl.x,pl.y,1,0,.6,2,tech_fill("ring_nova",0,140),1,0,0);} // the line of Letzter Funke (Notwehr)
    if(o==723 || o==732)shot(S,"Nova-Ring - Notwehr Letzter Funke",o==723 ? "Kontakt" : "Nachklang");
    if(o==750){global.spell_fields=[];global.tech_fx=[];spell_field_add(-4,"cx_ally",pl.x+90,pl.y+30,60,1,5,1,{style:"knight",every:.6,el:1});}
    if(o==770 || o==800)shot(S,"Beschwoerung, Form - Eisgeist (Seelenfrost)",o==770 ? "a" : "b");
    if(o==810){global.spell_fields=[];global.tech_fx=[];pl.max_hp=99999;pl.hp=99999;var ks=["warrior","guard","elite","snake"],xs=[-60,60,-40,70],ys=[-20,-10,50,50];
        for(var i=0;i<4;i++){var e=population_spawn_enemy_base(pl.x+xs[i],pl.y+ys[i],"test");if(!instance_exists(e))continue;
            if(ks[i]=="guard"){e.monster_scale=1.65;e.skeleton_role="guard";}
            if(ks[i]=="snake"){forest_enemy_setup(e,"snake");elite_force(e);}
            if(ks[i]=="elite")elite_force(e);
            e.hp=e.max_hp*50;e.max_hp=e.hp;}}
    if(o==850 || o==880 || o==910)shot(S,"Schlagbogen klein, Koerperaura - Skelette und Eliten",string(o));
    if(o>=930){S.done=true;show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(S.shots)>0,checks:1,failures:[],metrics:{frames:array_length(S.shots),scene:SC_SCENE,shots:S.shots,fights:[]}}));game_end();}
}
function sc_plate_tick(_f) {
    var pl=ObjectPlayer;
    if(!variable_global_exists("sc_st"))global.sc_st={shots:[],done:false,cap:0};
    var S=global.sc_st,E=sc_plate_list(),n=array_length(E),blk=100;global.sc_shot=-1;global.sc_move=-1;
    var o=_f-80;if(o<0 || S.done)return;
    if(o>=n*blk+300){S.done=true;show_debug_message("SCENE_RESULT "+json_stringify({passed:array_length(S.shots)>0,checks:1,failures:[],metrics:{frames:array_length(S.shots),scene:SC_SCENE,shots:S.shots,fights:[]}}));game_end();return;}
    global.next_levelup_time=1000000000;global.active_spells=[];
    var shot=function(_S,_label,_mom){global.sc_shot=array_length(_S.shots);array_push(_S.shots,{i:global.sc_shot,label:_label,moment:_mom,t:0,phase:0,state:""});};
    if(o<n*blk) {
        pl.weapon_cooldown=99999;pl.class_pending=0;
        var k=o div blk,q=o mod blk,e=E[k];
        // q 0: clear and put the dummies back (explosions push them away)
        if(q==0){global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];with(ObjectFireball)instance_destroy();global.vfx_band_override=vfx_band(e[2]);
            var D=sc_plate_spots();for(var j=0;j<min(array_length(D),array_length(global.sc_dummies));j++)if(instance_exists(global.sc_dummies[j])){var dj=global.sc_dummies[j];dj.x=global.sc_cx+D[j][0];dj.y=global.sc_cy+D[j][1];dj.hp=999999;}}
        if(q==5 && instance_exists(global.sc_dummies[0]))cast_spell({id:e[1],level:e[2],cooldown:0,cooldown_timer:0},global.sc_dummies[0]);
        var M=e[3];for(var m=0;m<array_length(M);m++)if(q==M[m][0])shot(S,e[0],M[m][1]);
        return;
    }
    // band of a hit (K52, scripts/hit_bands): the near dummy back in reach, then the first band in an element once it is half through
    var a=o-n*blk;
    if(a==0){S.cap=0;global.spell_fields=[];global.spell_bursts=[];global.tech_fx=[];with(ObjectFireball)instance_destroy();global.vfx_band_override=-1;
        if(array_length(global.sc_dummies)>1 && instance_exists(global.sc_dummies[1])){var nd=global.sc_dummies[1];nd.x=pl.x+56;nd.y=pl.y+6;nd.hp=999999;}}
    if(a==6)pl.weapon_cooldown=0;
    if(S.cap>=1 || !variable_global_exists("heavy_fx"))return;
    for(var i=0;i<array_length(global.heavy_fx);i++){var ce=global.heavy_fx[i];
        if(ce.kind!="band" || ce.el<=0 || (variable_struct_exists(ce,"wait") && ce.wait>0) || ce.age<ce.dur*.5)continue; // steel: hit 1 without a node (K40)
        S.cap=1;shot(S,"Band - Auto-Hit","Treffer");break;}
}

/// Active boss hazards in short form for the shot metrics (diagnosis of light and looks per picture).
function sc_hz_list() {
    var out=[];if(!variable_global_exists("bv2_hazards"))return out;
    for(var i=0;i<array_length(global.bv2_hazards);i++){var h=global.bv2_hazards[i],g=h.g;array_push(out,{kind:h.kind,shape:g.shape,x:round(g.x),y:round(g.y),r:round(g.radius),ang:variable_struct_exists(g,"angle") ? round(g.angle) : 0,age:h.age,warn:h.warning,act:h.active,look:string_pos("dragon_",h.kind)==1 ? hz_dragon_look(h) : ""});}
    return out;
}

