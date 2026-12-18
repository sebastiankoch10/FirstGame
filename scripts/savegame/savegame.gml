/// Save games (user decisions 30.11.2026, Leitbild "Kampagne als Spielstand"): three slots, saved automatically, no
/// save button. A slot holds the experience of the account (all classes share it), the talents of every class and the
/// elemental stock. Everything collected counts, however a run ends (win, death, back to the title, Alt+F4): the account
/// is updated while the run goes on and written every few seconds, the end of the run only shows what came in.
/// A run that is left (title, Alt+F4) is kept and can be resumed (K74, scripts/run_resume); it counts once it ends.
/// One talent point per account level; talents are spent between runs in the title menu (scripts/title_menu).
/// Test builds, test mode and review scenarios keep the account in memory and never read or write a file.
/// All numbers are first, untested design values.
#macro SAVE_SLOTS 3
function savegame_config() {
    static cfg={
        level_base:1500,   // experience for the first account level (a death near minute 10 of the first level: one point)
        level_step:400,    // every further level costs this much more (a full first-level run: about eight points)
        save_interval:20   // seconds between two writes while something changed
    };
    return cfg;
}
function savegame_persistent() {
    if(variable_global_exists("save_persist_override"))return global.save_persist_override;
    if(dev_session_active())return false;
    return game_project_name=="FirstGame";
}
function savegame_file(_slot) {return "firstgame_slot"+string(_slot)+".ini";}
function savegame_element_file() {return "firstgame_slot"+string(savegame_state().slot)+"_elements.ini";} // the element account (K57)
function savegame_talent_file() {return "firstgame_slot"+string(savegame_state().slot)+"_talents.ini";}
function savegame_gear_file() {return "firstgame_slot"+string(savegame_state().slot)+"_gear_"+string_lower(talent_class_key())+".json";} // one file per class
function savegame_blank(_slot) {
    return {slot:_slot,xp:0,runs:0,seconds:0,bonus:0,legacy:0,cleared:0,created:"",last:"",dirty:false,timer:0,
        run_open:false,run_xp:0,run_level:0,run_counts:false};
}
function savegame_state() {
    if(!variable_global_exists("save") || !is_struct(global.save))global.save=savegame_blank(1);
    return global.save;
}
/// Experience the account needs for level _n in total (level 0 = 0).
function savegame_level_total(_n) {var c=savegame_config();return _n*c.level_base+c.level_step*_n*(_n-1)/2;}
function savegame_level_of(_xp) {var n=0;while(savegame_level_total(n+1)<=_xp)n++;return n;}
function savegame_level() {return savegame_level_of(savegame_state().xp);}
/// {level, into, need}: experience inside the current level and its size, for bars.
function savegame_progress(_xp) {
    var n=savegame_level_of(_xp),t0=savegame_level_total(n);
    return {level:n,into:_xp-t0,need:savegame_level_total(n+1)-t0};
}
/// Talent points the account has earned so far (each class spends them on its own tree).
function savegame_points_total() {var s=savegame_state();return savegame_level_of(s.xp)+s.bonus+s.legacy;}
function savegame_stamp() {return date_datetime_string(date_current_datetime());}
/// What the title shows for a slot without loading it: {exists, level, runs, seconds, last}.
function savegame_peek(_slot) {
    var out={exists:false,level:0,runs:0,seconds:0,last:"",cleared:0};
    if(!savegame_persistent()){var s=savegame_state();if(s.slot==_slot && s.created!=""){out.exists=true;out.level=savegame_level_of(s.xp);out.runs=s.runs;out.seconds=s.seconds;out.last=s.last;out.cleared=s.cleared;}return out;}
    if(!file_exists(savegame_file(_slot)))return out;
    ini_open(savegame_file(_slot));
    out.exists=true;out.level=savegame_level_of(ini_read_real("account","xp",0));out.runs=ini_read_real("account","runs",0);
    out.seconds=ini_read_real("account","seconds",0);out.last=ini_read_string("account","last","");out.cleared=ini_read_real("account","cleared",0);
    ini_close();
    return out;
}
function savegame_write() {
    var s=savegame_state();s.dirty=false;s.timer=0;
    equipment_save(); // the gear of the class in play (only when it changed, scripts/equipment)
    if(!savegame_persistent())return false;
    s.last=savegame_stamp();if(s.created=="")s.created=s.last;
    ini_open(savegame_file(s.slot));
    ini_write_real("account","xp",s.xp);ini_write_real("account","runs",s.runs);ini_write_real("account","seconds",s.seconds);
    ini_write_real("account","bonus",s.bonus);ini_write_real("account","legacy",s.legacy);ini_write_real("account","cleared",s.cleared);ini_write_string("account","created",s.created);ini_write_string("account","last",s.last);
    ini_close();
    return true;
}
/// Make _slot the active save game and load it (an empty slot starts a new game). The saves from before the slots
/// (firstgame_talents.ini, firstgame_elements.ini) become slot 1 once: the files are copied, the talent points spent
/// and left there are kept as bonus points, because points now come from the account level.
function savegame_select(_slot) {
    var old=savegame_state();
    if(old.dirty)savegame_write();
    element_save();
    var s=savegame_blank(clamp(_slot,1,SAVE_SLOTS));global.save=s;
    if(savegame_persistent()) {
        if(!file_exists(savegame_file(s.slot))) {
            if(s.slot==1)savegame_adopt_old(s);
            s.created=savegame_stamp();savegame_write();
        } else {
            ini_open(savegame_file(s.slot));
            s.xp=ini_read_real("account","xp",0);s.runs=ini_read_real("account","runs",0);s.seconds=ini_read_real("account","seconds",0);
            s.bonus=ini_read_real("account","bonus",0);s.legacy=ini_read_real("account","legacy",0);s.cleared=ini_read_real("account","cleared",0);s.created=ini_read_string("account","created","");s.last=ini_read_string("account","last","");
            ini_close();
        }
    } else s.created=savegame_stamp();
    element_state().loaded="";element_load(); // the element account of this slot
    return s;
}
function savegame_adopt_old(_s) {
    if(file_exists("firstgame_elements.ini") && !file_exists(savegame_element_file()))file_copy("firstgame_elements.ini",savegame_element_file());
    if(file_exists("firstgame_talents.ini") && !file_exists(savegame_talent_file())) {
        file_copy("firstgame_talents.ini",savegame_talent_file());
        var most=0,classes=["Sword","Mage","Ranger","Samurai"];
        ini_open("firstgame_talents.ini");
        for(var i=0;i<array_length(classes);i++)most=max(most,ini_read_real(classes[i],"meta_points",0)+ini_read_real(classes[i],"meta_spent",0));
        ini_close();
        _s.legacy=most; // kept apart from the test points (bonus), which the title can take back
    }
}
/// Delete a slot for good (only from the title menu, after the player confirmed it).
function savegame_delete(_slot) {
    if(!savegame_persistent())return false;
    var files=[savegame_file(_slot),"firstgame_slot"+string(_slot)+"_talents.ini","firstgame_slot"+string(_slot)+"_elements.ini",run_resume_file(_slot)];
    var gear_classes=["sword","mage","ranger","samurai"];for(var i=0;i<array_length(gear_classes);i++)array_push(files,"firstgame_slot"+string(_slot)+"_gear_"+gear_classes[i]+".json");
    for(var i=0;i<array_length(files);i++)if(file_exists(files[i]))file_delete(files[i]);
    run_resume_forget(); // the saved run of the slot went with it (K74)
    if(savegame_state().slot==_slot){global.save=savegame_blank(_slot);element_state().loaded="";}
    return true;
}
/// Experience of a collected particle goes to the account at once (shown at the end of the run). Test mode and review
/// scenarios never change an account.
function savegame_xp_add(_xp) {
    if(_xp<=0 || dev_session_active())return;
    var s=savegame_state();if(!s.run_open)return;
    var gain=_xp*level_def().xp_mult; // later levels of the campaign give more experience (campaign_config)
    var n0=savegame_level_of(s.xp);s.xp+=gain;s.run_xp+=gain;s.dirty=true;
    // a new account level is a talent point at once: talents are spent at any time, also in a run (K60)
    var n1=savegame_level_of(s.xp);if(n1<=n0)return;
    talent_account_sync();global.talent_flash=3;fg_sfx("spell_upgrade");
    feedback_toast_add("Kontostufe "+string(n1)+": +"+string(n1-n0)+" Talentpunkt"+(n1-n0>1 ? "e" : "")+"  [T]",make_color_rgb(242,206,120));
}
function savegame_step(_dt) {
    run_resume_step(_dt); // the saved run (K74)
    var s=savegame_state();if(!s.dirty)return;
    s.timer+=_dt;if(s.timer>=savegame_config().save_interval)savegame_write();
}
function savegame_run_begin() {
    var s=savegame_state();
    // renamed test and simulation builds: every run starts from an empty account in memory, so runs stay reproducible
    // (a harness that plays a whole save game sets global.save_keep and carries the account itself)
    if(game_project_name!="FirstGame" && !(variable_global_exists("save_keep") && global.save_keep)){s.xp=0;s.bonus=0;s.legacy=0;s.runs=0;s.seconds=0;s.cleared=0;}
    s.run_open=true;s.run_xp=0;s.run_level=savegame_level_of(s.xp);s.run_counts=!dev_session_active();
    global.run_summary=undefined;
}
/// Close the run, however it ended ("death", "victory", "abort", "quit", "suspend"): count it, write the save and return
/// what the end screen shows. "suspend" keeps the run for "Spiel fortsetzen" (K74) and does not count it yet; every other
/// end removes the saved run. Returns {reason, xp, level0, level1, points, elements[], seconds, kills, run_level, t}. Returns undefined
/// when no run was open (so every exit path may call it).
function savegame_run_end(_reason) {
    var s=savegame_state();if(!s.run_open)return undefined;
    s.run_open=false;
    // a round reset that never became a run (double reset at room start, reset on the way to the title) is no run
    if((variable_global_exists("round_seconds") ? global.round_seconds : 0)<1 && s.run_xp<=0)return undefined;
    if(_reason!="suspend")run_resume_delete(); // the run is over: nothing to resume (K74)
    var e=element_state(),gains=array_create(ELEMENT_COUNT,0);for(var i=0;i<ELEMENT_COUNT;i++)gains[i]=e.run[i];
    var opened=_reason=="victory" && campaign_level_cleared();
    var sum={reason:_reason,opened:opened,xp:s.run_xp,level0:s.run_level,level1:savegame_level_of(s.xp),points:0,elements:gains,
        seconds:variable_global_exists("round_seconds") ? global.round_seconds : 0,kills:variable_global_exists("run_kills") ? global.run_kills : 0,
        run_level:variable_global_exists("current_level") ? global.current_level : 1,xp0:s.xp-s.run_xp,xp1:s.xp,t:0,counts:s.run_counts};
    sum.points=sum.level1-sum.level0;
    if(s.run_counts && _reason!="suspend"){s.runs++;s.seconds+=sum.seconds;s.dirty=true;} // a kept run counts when it ends
    element_save();talent_account_sync();if(talent_persistent())talent_save();
    savegame_write();
    global.run_summary=sum;
    return sum;
}
/// Closing the window or Alt+F4 (Game End event): the running run is kept (K74; a run that cannot be kept counts like a
/// death), everything is written.
function savegame_flush() {
    if(savegame_state().run_open){if(!run_resume_suspend())savegame_run_end("quit");}
    else {element_save();equipment_save();if(savegame_state().dirty)savegame_write();}
}
/// Test helper (title talent screen): extra talent points for trying builds; -1 takes all of them back again.
function savegame_bonus(_amount) {
    var s=savegame_state();
    if(_amount<0){talent_respec();s.bonus=0;}else s.bonus+=_amount;
    s.dirty=true;talent_account_sync();if(talent_persistent())talent_save();savegame_write();
}
/// Play time as "3 h 12 min".
function savegame_time_text(_seconds) {var m=floor(_seconds/60);return m>=60 ? string(m div 60)+" h "+string(m mod 60)+" min" : string(m)+" min";}

// ---------------------------------------------------------------- end of a run
/// The end screen shows what the run brought in (user 30.11.2026, model: the end of a Vampire Survivors run): the
/// particles of the run fill the crystals of their elements (the element account, again since K57); then the experience bar of the account runs up and shows the talent points won. Placeholder look built from the menu blocks; a click skips the animation.
function run_end_step() {
    var sum=variable_global_exists("run_summary") ? global.run_summary : undefined;if(!is_struct(sum))return;
    sum.t+=clamp(delta_time/1000000,0,.1);
    if(sum.t<3.6 && sum.t>.3 && (mouse_check_button_pressed(mb_left) || pad_pressed("confirm") || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)))sum.t=3.6;
    var R=run_end_meter_rect();if(R.w>0)dmeter_menu_step(R.x+16,R.y+44,R.w-32,ui_mx(),ui_my());
}
/// The damage meter beside the menu of the end (K70, user 17.12.2026), right of the centred buttons; w 0 when there is no room.
function run_end_meter_rect() {
    var gw=display_get_gui_width(),gh=display_get_gui_height(),rw=min(380,gw-(gw+420)/2-46),ry=16+208+12,rh=gh-ry-20; // at least 34 px from the buttons in the middle
    return (rw>=260 && rh>=120) ? {x:gw-rw-12,y:ry,w:rw,h:rh} : {x:0,y:0,w:0,h:0};
}
function run_end_draw() {
    var sum=variable_global_exists("run_summary") ? global.run_summary : undefined;
    if(!is_struct(sum) || !sum.counts)return;
    var gw=display_get_gui_width(),gh=display_get_gui_height(),w=min(780,gw-80),x0=(gw-w)/2,y0=16,h=208,t=sum.t;
    draw_set_font(-1);draw_set_alpha(clamp(t/.35,0,1));
    mv3_card(x0,y0,w,h);
    mv3_ribbon(x0+14,y0+12,250,"Lauf beendet",26);
    var secs=floor(sum.seconds);
    mv3_text(x0+w-22,y0+17,"Zeit "+string(secs div 60)+":"+string_replace(string_format(secs mod 60,2,0)," ","0")+"   Stufe "+string(sum.run_level)+"   Gegner "+mv3_number(sum.kills),mv3_col("ink_soft"),.9,fa_right);
    // particles of the run fly into their crystals
    var k=clamp((t-.4)/1.6,0,1),ke=1-power(1-k,3),shown=[];
    for(var i=0;i<ELEMENT_COUNT;i++)if(sum.elements[i]>0)array_push(shown,i);
    var n=array_length(shown),cell=min(150,(w-60)/max(1,n));
    for(var j=0;j<n;j++) {
        var el=shown[j],cx=x0+30+j*cell+cell/2,cy=y0+74,col=element_color(el,1);
        mv3_crystal(cx,cy,20,merge_color(col,c_black,.6));
        if(ke>0)mv3_crystal(cx,cy,20*(.3+.7*ke),col);
        if(k>0 && k<1)for(var p=0;p<7;p++) {
            var u=frac(k*2.4+p/7+j*.13),sx=gw/2+(p-3)*46+j*18,sy=gh+8,px=lerp(sx,cx,u),py=lerp(sy,cy,1-power(1-u,2));
            draw_set_alpha(.35+.65*u);draw_set_color(merge_color(col,c_white,.3));draw_rectangle(round(px)-1,round(py)-1,round(px)+1,round(py)+1,false);
        }
        draw_set_alpha(clamp(t/.35,0,1));
        mv3_text(cx,cy+23,"+"+mv3_number(round(sum.elements[el]*ke)),mv3_col("ink"),1,fa_center);
        mv3_text(cx,cy+41,element_name(el),mv3_col("ink_soft"),.75,fa_center);
    }
    if(n==0)mv3_text(x0+w/2,y0+70,"Keine Elementarpartikel gesammelt",mv3_col("ink_soft"),1,fa_center);
    // experience of the account
    var kx=clamp((t-2.1)/1.3,0,1),kxe=1-power(1-kx,3),pr=savegame_progress(lerp(sum.xp0,sum.xp1,kxe)),bx=x0+30,bw=w-60,by=y0+158;
    mv3_text(bx,by-22,"Kontostufe "+string(pr.level),mv3_col("ink"),1.1);
    mv3_text(bx+bw,by-20,"+"+mv3_number(round(sum.xp*kxe))+" Erfahrung",mv3_col("ink_soft"),.9,fa_right);
    mv3_rect(bx,by,bw,12,make_color_rgb(200,192,170));mv3_rect(bx,by,bw*clamp(pr.into/max(1,pr.need),0,1),12,mv3_col("blue"));mv3_line_rect(bx,by,bw,12,mv3_col("gold"));
    if(kx>=1) {
        if(sum.points>0){draw_set_alpha(.7+.3*sin(current_time/140));mv3_text(x0+w/2,by+22,"+"+string(sum.points)+" Talentpunkt"+(sum.points>1 ? "e" : "")+"  -  im Titelmenue unter Talente verteilen",mv3_col("blue"),1.05,fa_center);}
        else mv3_text(x0+w/2,by+22,"Naechste Kontostufe in "+mv3_number(pr.need-pr.into)+" Erfahrung",mv3_col("ink_soft"),.95,fa_center);
    }
    // death recap: what ended the run, and how many lives it had (playtest 09.12.2026)
    if(!sum.opened && !global.level_complete && hurt_lethal_text()!="") {
        // 6 : 1 on the card (visual-qa 09.12.2026). Too long for one line (10.12.): the lives move to a second line, then the
        // hits before go, then the small cut of the type ladder (ui_font_for: the pixel type has fixed sizes)
        var lv_txt=run_lives_active() ? string(run_deaths_total())+" von "+string(run_lives_config().lives)+" Leben verloren" : "",ds=.8,dw=w-44,dc=make_color_rgb(160,40,36);
        var dt="Toedlich: "+hurt_lethal_text()+(lv_txt!="" ? "  -  "+lv_txt : "");
        if(ui_text_w(dt,ds)<=dw)mv3_text(x0+w-22,y0+38,dt,dc,ds,fa_right);
        else {
            dt="Toedlich: "+hurt_lethal_text();
            if(ui_text_w(dt,ds)>dw)dt="Toedlich: "+hurt_lethal_text(true);
            if(ui_text_w(dt,ds)>dw)ds=.72;
            mv3_text(x0+w-22,y0+38,dt,dc,ds,fa_right);
            if(lv_txt!="")mv3_text(x0+w-22,y0+52,lv_txt,dc,.8,fa_right);
        }
    }
    if(sum.opened && t>.6)mv3_text(x0+w-22,y0+38,"Neu frei: "+level_def(global.selected_level+1).label,mv3_col("green"),.95,fa_right);
    var R=run_end_meter_rect();if(R.w>0){mv3_card(R.x,R.y,R.w,R.h);mv3_ribbon(R.x+12,R.y+10,R.w-24,"Schadensmesser",24);dmeter_menu_draw(R.x+16,R.y+44,R.w-32,R.h-56,dmeter_mode());}
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
