/// Compact HUD. All ratios read live gameplay state; drawing never advances simulation.
function hud_step(_dt) {
    if(!instance_exists(ObjectPlayer)) return;
    var pl=ObjectPlayer;
    if(!variable_instance_exists(pl,"hud_hp_trail")) {
        pl.hud_hp_trail=pl.hp; pl.hud_damage_hold=0; pl.hud_hit_flash=0;
    }
    pl.health_visible_time=max(0,pl.health_visible_time-_dt);
    pl.hud_hit_flash=max(0,pl.hud_hit_flash-_dt);
    if(variable_instance_exists(pl,"hurt_blink"))pl.hurt_blink=max(0,pl.hurt_blink-_dt);
    pl.hud_damage_hold=max(0,pl.hud_damage_hold-_dt);
    if(pl.hp>=pl.hud_hp_trail) pl.hud_hp_trail=pl.hp;
    else if(pl.hud_damage_hold<=0) pl.hud_hp_trail=max(pl.hp,pl.hud_hp_trail-_dt*pl.max_hp*0.65);
    hud_cheat_step();hud_minimap_step();
}
function hud_radial(_x,_y,_size,_remaining) {
    var fraction=clamp(_remaining,0,1);
    if(fraction<=0) return;
    var half=_size/2,cx=_x+half,cy=_y+half;
    var angle=(1-fraction)*360;
    draw_set_color(make_color_rgb(3,6,13)); draw_set_alpha(0.76);
    // Clip to the square icon, including every corner; reveal clockwise from twelve o'clock.
    while(angle<359.999) {
        var next_angle=min(360,angle+5,(floor((angle+0.0001)/45)+1)*45);
        var ax=dsin(angle),ay=-dcos(angle),bx=dsin(next_angle),by=-dcos(next_angle);
        var ascale=half/max(abs(ax),abs(ay)),bscale=half/max(abs(bx),abs(by));
        draw_triangle(cx,cy,cx+ax*ascale,cy+ay*ascale,cx+bx*bscale,cy+by*bscale,false);
        angle=next_angle;
    }
    draw_set_alpha(1); draw_set_color(c_white);
}
/// Ability slots (user order 29.11.2026): the three passives in a row above the three actives, a little larger,
/// centred at the bottom. x0..x1 / y0..y1 is the whole block. Since 01.12.2026 (user) the round time stands below the
/// slots at the very bottom (timer_y) and the auto-hit bar above them is about twice as wide as three slots (combo_*).
function hud_layout() {
    var w=display_get_gui_width(),h=display_get_gui_height();
    var na=spell_slot_limit(true),np=spell_slot_limit(false),cols=max(na,np),gap=6,row_gap=6,size=min(44,floor((w-36)/max(8,cols*1.4)));
    var total=cols*size+(cols-1)*gap,x0=round((w-total)/2),bottom=h-34,yy=bottom-size;
    var three=3*size+2*gap,cw=min(w-40,2*three),py=yy-row_gap-size;
    return {size:size,gap:gap,active_x:x0+round((cols-na)*(size+gap)/2),passive_x:x0+round((cols-np)*(size+gap)/2),y:yy,passive_y:py,
        x0:x0,x1:x0+total,y0:py,y1:bottom,timer_y:h-17,combo_x0:round(w/2-cw/2),combo_x1:round(w/2+cw/2),combo_y:py-20,combo_h:10};
}
/// Auto-hit sequence above the slots (user 01.12.2026: "mega cool", about twice as wide as three slots): six segments,
/// the unlocked ones lit, the current one bright and raised; gold while 4-5-6 repeat, a red blink when damage has just
/// broken the flow (large talent nodes, talents.gml). Locked hits stay dark outlines. The Samurai (user 08.12.2026):
/// her charge points stand in the gaps between the combos, two before combo 2 and three before the finale, so the bar
/// shows when the next combo comes.
function hud_combo_draw(_ui) {
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,n=weapon_hits_unlocked();if(n<=1)return;
    // only the unlocked hits get a bar (user 04.12.2026: "wenn ich nur 3 Auto-Hits geskillt habe ... nicht 6 Balken"); the bars
    // keep the width they have in the full row of six (nine with the fourth large node) and the row stays centred, so it
    // grows with every node
    var segs=n>=9 ? 9 : 6,sam=talent_class_key()=="Samurai" && n>=6,bg=sam ? 34 : 4; // bg: gap between the combos
    var k=variable_instance_exists(pl,"weapon_seq") ? pl.weapon_seq : 0,flow=n>=6 && k>=4,gap=4,yy=_ui.combo_y,hh=_ui.combo_h;
    var sw=(_ui.combo_x1-_ui.combo_x0-(segs-1)*gap-(segs div 3-1)*(bg-gap))/segs;
    var shown=min(n,segs),wide=shown*sw+(shown-1)*gap+(ceil(shown/3)-1)*(bg-gap),bx=_ui.combo_x0+(_ui.combo_x1-_ui.combo_x0-wide)*.5;
    var broken=variable_instance_exists(pl,"weapon_seq_broken") && global.round_seconds-pl.weapon_seq_broken<.8;
    if(sam)for(var b=1;b<ceil(shown/3);b++) { // the charge points in the gap after combo b (two before combo 2, three before the finale)
        var need=b+1,gx=bx+3*b*(sw+gap)+(b-1)*(bg-gap)-gap+bg*.5,ch=global.combo.charge,ready=ch>=need,cy=yy+hh*.5;
        for(var j=0;j<need;j++) {
            var cx=round(gx+(j-(need-1)*.5)*9),on=j<ch;
            draw_set_alpha(.8);draw_set_color(make_color_rgb(8,12,20));draw_triangle(cx,cy-6,cx+5,cy,cx,cy+6,false);draw_triangle(cx,cy-6,cx-5,cy,cx,cy+6,false);draw_set_alpha(1);
            draw_set_color(on ? (ready ? make_color_rgb(200,232,255) : make_color_rgb(140,200,255)) : make_color_rgb(60,70,90));
            draw_triangle(cx,cy-4,cx+3,cy,cx,cy+4,false);draw_triangle(cx,cy-4,cx-3,cy,cx,cy+4,false);
        }
    }
    for(var i=1;i<=shown;i++) {
        var x0=round(bx+(i-1)*(sw+gap)+(sam ? floor((i-1)/3)*(bg-gap) : 0)),x1=round(x0+sw),cur=i==k,lift=cur ? 2 : 0;
        draw_set_alpha(.7);draw_set_color(make_color_rgb(8,12,20));draw_rectangle(x0-1,yy-1-lift,x1+1,yy+hh+1,false);draw_set_alpha(1);
        var col=cur ? (flow ? make_color_rgb(255,214,120) : c_white) : (i<k ? make_color_rgb(150,160,176) : make_color_rgb(70,80,98));
        if(i>=4 && !cur)col=merge_color(col,make_color_rgb(190,150,80),.35); // 4-6: the second large node
        if(i>=7 && !cur)col=merge_color(col,make_color_rgb(255,214,120),.35); // 7-9: the fourth
        if(broken)col=merge_color(col,make_color_rgb(230,70,70),.7);
        draw_set_color(col);draw_rectangle(x0,yy-lift,x1,yy+hh,false);
        if(cur){draw_set_color(merge_color(col,c_white,.6));draw_rectangle(x0,yy-lift,x1,yy-lift,false);}
    }
    combo_hud_draw(_ui); // charges and flawless charges (scripts/combo_charges)
    draw_set_color(c_white);
}
/// Corner block of the HUD (draft G of Codex, chosen by the user 29.11.2026): the minimap sits square in the very
/// corner, experience and life are thin lines to its left, the element counters lie below them, the button of the test
/// helpers above the map. One geometry for drawing, clicks and the layout test.
function hud_corner() {
    var w=display_get_gui_width(),h=display_get_gui_height(),map=variable_global_exists("minimap_visible") && global.minimap_visible,size=112,mx=w-size-6,my=h-size-6;
    var right=map ? mx-12 : w-12,bw=230,bx1=right-84;
    return {map:map,mx:mx,my:my,size:size,right:right,bx0:bx1-bw,bx1:bx1,bw:bw,xp_y:h-82,hp_y:h-58,el_y:h-22,
        btn:{x:w-6-26,y:(map ? my : h-6)-32,w:26,h:26}};
}
/// Test level-up (user 05.12.2026: "ein Ding fuer ein Level-Up ... 3 verschiedene Sachen vorgeschlagen"): a button
/// above the test helpers fills the experience bar and runs the real level-up (progression_try_level), with its three
/// cards, fusions and gifts. Every game mode, like the test helpers; never in the pause, the level-up or game over.
function hud_levelup_rect() {var b=hud_corner().btn;return {x:b.x,y:b.y-32,w:b.w,h:b.h};}
function hud_test_levelup() {
    if(global.game_paused || global.game_over || !instance_exists(ObjectPlayer))return false;
    global.xp=max(global.xp,global.xp_needed);global.next_levelup_time=min(global.next_levelup_time,global.round_seconds);
    return progression_try_level();
}
/// Test helpers in every game mode (user order 29.11.2026): a button above the minimap opens a small menu with two
/// switches, "Kein Schaden" and "Ein-Treffer-Kill". Both can be changed at any time during the run; no debug build and
/// no key combination is needed. The same switches stand in the options tab of the pause menu (dev_cheats).
function hud_cheat_menu() {
    var c=hud_corner(),b=c.btn,pw=196,ph=64;
    return {btn:b,open:variable_global_exists("hud_cheat_open") && global.hud_cheat_open,px:b.x+b.w-pw,py:b.y-ph-6,pw:pw,ph:ph,
        rows:[{key:"god",label:"Kein Schaden",y:b.y-ph-6+8},{key:"oneshot",label:"Ein-Treffer-Kill",y:b.y-ph-6+34}]};
}
function hud_cheat_step() {
    if(global.game_paused || !instance_exists(ObjectPlayer))return;
    if(!variable_global_exists("hud_cheat_open"))global.hud_cheat_open=false;
    if(!mouse_check_button_pressed(mb_left))return;
    var m=hud_cheat_menu(),mx=ui_mx(),my=ui_my();
    if(point_in_rectangle(mx,my,m.btn.x,m.btn.y,m.btn.x+m.btn.w,m.btn.y+m.btn.h)){global.hud_cheat_open=!global.hud_cheat_open;fg_sfx("ui_click");return;}
    if(!m.open){var lr=hud_levelup_rect();if(point_in_rectangle(mx,my,lr.x,lr.y,lr.x+lr.w,lr.y+lr.h)){fg_sfx("ui_click");hud_test_levelup();return;}}
    if(!m.open)return;
    for(var i=0;i<array_length(m.rows);i++)if(point_in_rectangle(mx,my,m.px,m.rows[i].y,m.px+m.pw,m.rows[i].y+22)){var c=dev_cheats();c[$ m.rows[i].key]=!c[$ m.rows[i].key];fg_sfx("ui_click");return;}
    if(!point_in_rectangle(mx,my,m.px,m.py,m.px+m.pw,m.py+m.ph))global.hud_cheat_open=false; // a click elsewhere closes the menu
}
function hud_cheat_draw() {
    var m=hud_cheat_menu(),c=dev_cheats(),b=m.btn,on=c.god || c.oneshot,line=make_color_rgb(164,200,190),warm=make_color_rgb(255,170,120);
    var mx=ui_mx(),my=ui_my(),hot=point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h);
    if(!m.open){ // the test level-up above it: an arrow up; its name shows on hover
        var lr=hud_levelup_rect(),lh=point_in_rectangle(mx,my,lr.x,lr.y,lr.x+lr.w,lr.y+lr.h),ax=lr.x+lr.w*.5,ay=lr.y+lr.h*.5;
        draw_set_alpha(lh ? .75 : .45);draw_set_color(make_color_rgb(10,16,20));draw_rectangle(lr.x,lr.y,lr.x+lr.w,lr.y+lr.h,false);
        draw_set_alpha(1);draw_set_color(lh ? c_white : line);draw_rectangle(lr.x,lr.y,lr.x+lr.w,lr.y+lr.h,true);
        draw_triangle(ax,ay-8,ax-7,ay,ax+7,ay,false);draw_rectangle(ax-3,ay,ax+3,ay+7,false);
        if(lh){draw_set_halign(fa_right);draw_set_valign(fa_middle);ui_text(lr.x-6,ay,"Stufenaufstieg (Test)",.8);draw_set_halign(fa_left);draw_set_valign(fa_top);}
    }
    draw_set_alpha(on ? .75 : .45);draw_set_color(make_color_rgb(10,16,20));draw_rectangle(b.x,b.y,b.x+b.w,b.y+b.h,false);
    draw_set_alpha(1);draw_set_color(on ? warm : (hot ? c_white : line));draw_rectangle(b.x,b.y,b.x+b.w,b.y+b.h,true);
    // sign: a small shield
    var sx=b.x+b.w*.5,sy=b.y+b.h*.5;
    draw_line(sx-6,sy-7,sx+6,sy-7);draw_line(sx-6,sy-7,sx-6,sy+1);draw_line(sx+6,sy-7,sx+6,sy+1);draw_line(sx-6,sy+1,sx,sy+8);draw_line(sx+6,sy+1,sx,sy+8);
    if(c.god)draw_rectangle(sx-3,sy-4,sx+3,sy+1,false);
    if(c.oneshot){draw_line(sx-9,sy+9,sx+9,sy-9);}
    if(c.points>0){draw_set_halign(fa_right);draw_set_valign(fa_middle);ui_text(b.x-6,b.y+b.h*.5,"+"+string(c.points)+" Punkte",.8);}
    if(m.open) {
        draw_set_alpha(.86);draw_set_color(make_color_rgb(10,16,20));draw_rectangle(m.px,m.py,m.px+m.pw,m.py+m.ph,false);
        draw_set_alpha(1);draw_set_color(line);draw_rectangle(m.px,m.py,m.px+m.pw,m.py+m.ph,true);
        draw_set_halign(fa_left);draw_set_valign(fa_middle);
        for(var i=0;i<array_length(m.rows);i++) {
            var r=m.rows[i],v=c[$ r.key],rh=point_in_rectangle(mx,my,m.px,r.y,m.px+m.pw,r.y+22);
            if(rh){draw_set_alpha(.18);draw_set_color(c_white);draw_rectangle(m.px+2,r.y,m.px+m.pw-2,r.y+22,false);draw_set_alpha(1);}
            draw_set_color(v ? warm : line);draw_rectangle(m.px+10,r.y+4,m.px+24,r.y+18,true);
            if(v)draw_rectangle(m.px+13,r.y+7,m.px+21,r.y+15,false);
            draw_set_color(v ? c_white : make_color_rgb(200,214,210));ui_text(m.px+34,r.y+12,r.label);
            draw_set_halign(fa_right);draw_set_color(v ? warm : make_color_rgb(120,140,138));ui_text(m.px+m.pw-10,r.y+12,v ? "AN" : "AUS");draw_set_halign(fa_left);
        }
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
/// Rectangle of the permanent life line: left of the minimap (without the map at the right edge), above the element
/// counters. The numbers stand between the line and the map.
function hud_health_rect() {
    var c=hud_corner(),bh=6;
    return {x0:c.bx0,y0:c.hp_y,x1:c.bx1,y1:c.hp_y+bh,w:c.bw,h:bh};
}
/// Thin line with a dark track (draft G): _part filled in _col, optional paler trail behind it.
function hud_line(_x0,_y0,_x1,_h,_part,_col,_trail=-1,_trail_col=c_white) {
    draw_set_alpha(.55);draw_set_color(make_color_rgb(8,14,18));draw_rectangle(_x0-1,_y0-1,_x1+1,_y0+_h,false);
    draw_set_alpha(.8);draw_set_color(make_color_rgb(56,92,92));draw_rectangle(_x0,_y0+_h-1,_x1,_y0+_h-1,false);
    draw_set_alpha(1);
    if(_trail>_part){draw_set_color(_trail_col);draw_rectangle(_x0,_y0,_x0+(_x1-_x0)*_trail,_y0+_h-1,false);}
    if(_part>0){draw_set_color(_col);draw_rectangle(_x0,_y0,_x0+(_x1-_x0)*_part,_y0+_h-1,false);}
}
/// Life always in view (draft G): a heart, a thin red line with the damage trail, current / maximum as numbers beside
/// it, and the two shields of the passives as hairlines above it. Above them the experience line with the level.
function hud_health_draw() {
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,r=hud_health_rect(),c=hud_corner(),part=clamp(pl.hp/max(1,pl.max_hp),0,1),low=part<=.3;
    var trail=clamp((variable_instance_exists(pl,"hud_hp_trail") ? pl.hud_hp_trail : pl.hp)/max(1,pl.max_hp),0,1);
    var flash=variable_instance_exists(pl,"hud_hit_flash") ? clamp(pl.hud_hit_flash/.2,0,1) : 0,pale=make_color_rgb(226,236,232);
    // experience: diamond, thin violet line, level
    var xy=c.xp_y,dx=r.x0-14,dy=xy+1;
    draw_set_color(make_color_rgb(120,224,232));draw_line(dx-5,dy,dx,dy-5);draw_line(dx,dy-5,dx+5,dy);draw_line(dx+5,dy,dx,dy+5);draw_line(dx,dy+5,dx-5,dy);
    hud_line(r.x0,xy,r.x1,3,clamp(global.xp/max(1,global.xp_needed),0,1),make_color_rgb(206,120,244));
    draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_middle);draw_set_color(pale);ui_text(r.x1+10,xy+1,"Lv "+string(global.current_level));
    run_lives_hud(r.x1+14,xy-16); // three lives (scripts/run_lives)
    // life: heart, line, numbers
    var hx=r.x0-14,hy=r.y0+3,hc=merge_color(pale,make_color_rgb(255,130,112),max(flash,low ? .5+.5*sin(current_time/110) : 0));
    draw_set_color(hc);draw_line(hx-5,hy-2,hx-3,hy-4);draw_line(hx-3,hy-4,hx,hy-2);draw_line(hx,hy-2,hx+3,hy-4);draw_line(hx+3,hy-4,hx+5,hy-2);draw_line(hx+5,hy-2,hx,hy+4);draw_line(hx,hy+4,hx-5,hy-2);
    var pulse=low ? .75+.25*sin(current_time/110) : 1;
    hud_line(r.x0,r.y0,r.x1,r.h,part,merge_color(make_color_rgb(150,36,58),make_color_rgb(236,72,104),pulse),trail,make_color_rgb(224,173,73));
    // shields of the passives: hairlines above the life line, as long as the life they are worth
    if(variable_instance_exists(pl,"pv3") && is_struct(pl.pv3)) {
        var sh=[[pl.pv3.burst,4],[pl.pv3.life,6]],sy=r.y0-4;
        for(var i=0;i<2;i++) {
            var s=sh[i][0];if(s.max<=0)continue;
            var pal=vfx_palette(sh[i][1]),sp=clamp(s.cur/s.max,0,1),sw=min(r.w,r.w*s.max/max(1,pl.max_hp));
            draw_set_alpha(.6);draw_set_color(pal[0]);draw_rectangle(r.x0,sy-1,r.x0+sw,sy,false);draw_set_alpha(1);
            if(sp>0){draw_set_color(pal[1]);draw_rectangle(r.x0,sy-1,r.x0+sw*sp,sy,false);}
            sy-=4;
        }
    }
    draw_set_color(c_black);draw_set_alpha(.7);ui_text(r.x1+11,r.y0+4,string(ceil(pl.hp))+" / "+string(round(pl.max_hp)));
    draw_set_alpha(1);draw_set_color(merge_color(c_white,make_color_rgb(255,130,112),flash));ui_text(r.x1+10,r.y0+3,string(ceil(pl.hp))+" / "+string(round(pl.max_hp)));
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
function hud_draw() {
    if(global.game_paused || !instance_exists(ObjectPlayer)) return;
    var pl=ObjectPlayer,ui=hud_layout(),w=display_get_gui_width();
    draw_set_font(-1); draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_alpha(1);
    // experience and level stand beside the minimap since 29.11.2026 (hud_health_draw); the bar across the screen is gone
    draw_set_color(make_color_rgb(221,233,230));
    // round time at the very bottom below the slots (user 01.12.2026); the boss bar takes its place at the top
    draw_set_halign(fa_center);draw_set_valign(fa_middle);draw_set_color(c_black);draw_set_alpha(.7);ui_text(w/2+1,ui.timer_y+1,format_round_time(global.round_seconds));
    draw_set_alpha(1);draw_set_color(make_color_rgb(221,233,230));ui_text(w/2,ui.timer_y,format_round_time(global.round_seconds));draw_set_halign(fa_left);draw_set_valign(fa_top);
    var hovered=undefined;
    var slots_a=spell_slot_limit(true),slots_p=spell_slot_limit(false);
    for(var group=0;group<2;group++) for(var i=0;i<(group==0 ? slots_a : slots_p);i++) {
        var list=group==0 ? global.active_spells : global.passive_spells;
        var xx=(group==0 ? ui.active_x : ui.passive_x)+i*(ui.size+ui.gap),yy=group==0 ? ui.y : ui.passive_y;
        spell_ui_panel(xx,yy,ui.size,ui.size,false);
        if(i>=array_length(list)) continue;
        var entry=list[i],sid=name_to_spell_id(entry.name);
        spell_ui_icon(sid,xx+3,yy+3,ui.size-6);
        if(group==0) {
            var full_cooldown=variable_struct_exists(entry,"cooldown") ? entry.cooldown : spell_values(sid,entry.level).cooldown;
            hud_radial(xx+3,yy+3,ui.size-6,entry.cooldown_timer/max(1,full_cooldown));
            if(variable_struct_exists(entry,"ready_flash") && entry.ready_flash>0) {
                draw_set_color(make_color_rgb(244,234,177)); draw_rectangle(xx-1,yy-1,xx+ui.size+1,yy+ui.size+1,true);
            }
        }
        draw_set_color(c_white); draw_set_halign(fa_right); draw_set_valign(fa_bottom);
        ui_text(xx+ui.size-3,yy+ui.size-1,string(entry.level));
        draw_set_halign(fa_left); draw_set_valign(fa_top);
        if(point_in_rectangle(ui_mx(),ui_my(),xx,yy,xx+ui.size,yy+ui.size)) hovered=entry;
    }
    boss_hud_draw(round(w*.5-min(320,w*.36)),8,round(min(640,w*.72)));
    hud_combo_draw(ui);hud_cheat_draw();
    talent_hud_draw();element_hud_draw();hud_health_draw();
    map_marker_hud_draw();hud_minimap();
    if(is_struct(hovered)) spell_tooltip(name_to_spell_id(hovered.name),hovered.level,12,94,min(420,w-24),ui.y0-12,false);
    draw_set_alpha(1); draw_set_color(c_white); draw_set_halign(fa_left); draw_set_valign(fa_top);
}
