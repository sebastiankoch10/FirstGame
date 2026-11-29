/// Compact HUD. All ratios read live gameplay state; drawing never advances simulation.
function hud_step(_dt) {
    if(!instance_exists(ObjectPlayer)) return;
    var pl=ObjectPlayer;
    if(!variable_instance_exists(pl,"hud_hp_trail")) {
        pl.hud_hp_trail=pl.hp; pl.hud_damage_hold=0; pl.hud_hit_flash=0;
    }
    pl.health_visible_time=max(0,pl.health_visible_time-_dt);
    pl.hud_hit_flash=max(0,pl.hud_hit_flash-_dt);
    pl.hud_damage_hold=max(0,pl.hud_damage_hold-_dt);
    if(pl.hp>=pl.hud_hp_trail) pl.hud_hp_trail=pl.hp;
    else if(pl.hud_damage_hold<=0) pl.hud_hp_trail=max(pl.hp,pl.hud_hp_trail-_dt*pl.max_hp*0.65);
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
/// centred above the experience bar. x0..x1 / y0..y1 is the whole block.
function hud_layout() {
    var w=display_get_gui_width(),h=display_get_gui_height();
    var na=spell_slot_limit(true),np=spell_slot_limit(false),cols=max(na,np),gap=6,row_gap=6,size=min(44,floor((w-36)/max(8,cols*1.4)));
    var total=cols*size+(cols-1)*gap,x0=round((w-total)/2),yy=h-18-size;
    return {size:size,gap:gap,active_x:x0+round((cols-na)*(size+gap)/2),passive_x:x0+round((cols-np)*(size+gap)/2),y:yy,passive_y:yy-row_gap-size,
        x0:x0,x1:x0+total,y0:yy-row_gap-size,y1:h-18};
}
/// Auto-hit sequence above the slots: one pip per unlocked hit, the current one bright; gold while 4-5-6 repeat, a red
/// blink when damage has just broken the flow (large talent nodes, talents.gml).
function hud_combo_draw(_ui) {
    if(spell_legacy() || !instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,n=weapon_hits_unlocked();if(n<=1)return;
    var k=variable_instance_exists(pl,"weapon_seq") ? pl.weapon_seq : 0,cx=(_ui.x0+_ui.x1)/2,yy=_ui.y0-9,flow=n>=6 && k>=4;
    var broken=variable_instance_exists(pl,"weapon_seq_broken") && global.round_seconds-pl.weapon_seq_broken<.8;
    for(var i=1;i<=n;i++) {
        var xx=round(cx+(i-(n+1)/2)*12),col=i==k ? (flow ? make_color_rgb(255,214,120) : c_white) : (i<k ? make_color_rgb(150,160,170) : make_color_rgb(60,66,76));
        if(broken)col=merge_color(col,make_color_rgb(230,70,70),.7);
        draw_set_color(make_color_rgb(10,14,22));draw_rectangle(xx-5,yy-3,xx+4,yy+3,false);
        draw_set_color(col);draw_rectangle(xx-4,yy-2,xx+3,yy+2,false);
    }
    draw_set_color(c_white);
}
/// Small badge while a test helper of the options tab is on (never part of a normal run).
function hud_cheat_draw() {
    var c=dev_cheats();if(!c.god && !c.oneshot && c.points<=0)return;
    var text="TEST:"+(c.god ? " unverwundbar" : "")+(c.oneshot ? " ein-Treffer" : "")+(c.points>0 ? " +"+string(c.points)+" Punkte" : "");
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    draw_set_alpha(.7);draw_set_color(c_black);draw_rectangle(10,56,18+string_width(text)*.8,74,false);
    draw_set_alpha(1);draw_set_color(make_color_rgb(255,170,120));draw_text_transformed(14,58,text,.8,.8,0);draw_set_color(c_white);
}
/// Rectangle of the permanent life display (order 28.11.): bottom right, left of the minimap, above the elemental
/// counters; without the minimap it moves to the right edge.
function hud_health_rect() {
    var w=display_get_gui_width(),h=display_get_gui_height(),bw=200,bh=14;
    var x1=(variable_global_exists("minimap_visible") && global.minimap_visible) ? w-100-14-12 : w-14;
    return {x0:x1-bw,y0:h-36-bh,x1:x1,y1:h-36,w:bw,h:bh};
}
/// Life points always in view: bar with the damage trail, current / maximum as numbers, and the two shields of the
/// passives (Splitterschild, Lebensschild) as thin bars above it, each in the colour of its ring around the hero.
function hud_health_draw() {
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,r=hud_health_rect(),part=clamp(pl.hp/max(1,pl.max_hp),0,1),low=part<=.3;
    var trail=clamp((variable_instance_exists(pl,"hud_hp_trail") ? pl.hud_hp_trail : pl.hp)/max(1,pl.max_hp),0,1);
    var flash=variable_instance_exists(pl,"hud_hit_flash") ? clamp(pl.hud_hit_flash/.2,0,1) : 0;
    draw_set_alpha(.72);draw_set_color(make_color_rgb(12,17,24));draw_rectangle(r.x0-3,r.y0-3,r.x1+3,r.y1+3,false);
    draw_set_alpha(1);draw_set_color(merge_color(make_color_rgb(219,193,137),make_color_rgb(255,130,112),flash));draw_rectangle(r.x0-3,r.y0-3,r.x1+3,r.y1+3,true);
    draw_set_color(make_color_rgb(46,22,28));draw_rectangle(r.x0,r.y0,r.x1,r.y1,false);
    if(trail>part){draw_set_color(make_color_rgb(224,173,73));draw_rectangle(r.x0,r.y0,r.x0+r.w*trail,r.y1,false);}
    var pulse=low ? .75+.25*sin(current_time/110) : 1;
    draw_set_color(merge_color(make_color_rgb(120,30,44),make_color_rgb(213,64,82),pulse));
    if(part>0)draw_rectangle(r.x0,r.y0,r.x0+r.w*part,r.y1,false);
    draw_set_color(make_color_rgb(255,150,150));draw_set_alpha(.35);if(part>0)draw_rectangle(r.x0,r.y0,r.x0+r.w*part,r.y0+3,false);draw_set_alpha(1);
    // shields of the passives above the bar
    if(variable_instance_exists(pl,"pv3") && is_struct(pl.pv3)) {
        var sh=[[pl.pv3.burst,4],[pl.pv3.life,6]],sy=r.y0-5;
        for(var i=0;i<2;i++) {
            var s=sh[i][0];if(s.max<=0)continue;
            var pal=vfx_palette(sh[i][1]),sp=clamp(s.cur/s.max,0,1),sw=min(r.w,r.w*s.max/max(1,pl.max_hp));
            draw_set_color(make_color_rgb(12,17,24));draw_rectangle(r.x0-1,sy-4,r.x0+sw+1,sy,false);
            draw_set_color(pal[0]);draw_rectangle(r.x0,sy-3,r.x0+sw,sy-1,false);
            if(sp>0){draw_set_color(pal[1]);draw_rectangle(r.x0,sy-3,r.x0+sw*sp,sy-1,false);}
            sy-=5;
        }
    }
    draw_set_font(-1);draw_set_halign(fa_center);draw_set_valign(fa_middle);
    var txt=string(ceil(pl.hp))+" / "+string(round(pl.max_hp));
    draw_set_color(c_black);draw_set_alpha(.7);draw_text(r.x0+r.w*.5+1,r.y0+r.h*.5+2,txt);
    draw_set_alpha(1);draw_set_color(c_white);draw_text(r.x0+r.w*.5,r.y0+r.h*.5+1,txt);
    draw_set_halign(fa_right);draw_set_color(make_color_rgb(219,193,137));draw_text(r.x0-8,r.y0+r.h*.5+1,"LP");
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
function hud_draw() {
    if(global.game_paused || !instance_exists(ObjectPlayer)) return;
    var pl=ObjectPlayer,ui=hud_layout(),w=display_get_gui_width();
    draw_set_font(-1); draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_alpha(1);
    var xp_x=12,xp_y=display_get_gui_height()-12,xp_w=w-24;
    draw_set_color(make_color_rgb(65,87,94));draw_rectangle(xp_x,xp_y,xp_x+xp_w,xp_y+6,true);
    draw_set_alpha(0.45);draw_set_color(make_color_rgb(22,43,46));draw_rectangle(xp_x+1,xp_y+1,xp_x+xp_w-1,xp_y+5,false);draw_set_alpha(1);
    if(global.xp>0) {draw_set_color(make_color_rgb(105,211,217));draw_rectangle(xp_x+1,xp_y+1,xp_x+(xp_w-2)*clamp(global.xp/max(1,global.xp_needed),0,1),xp_y+5,false);}
    draw_set_color(make_color_rgb(221,233,230));draw_text(12,xp_y-19,"Lv "+string(global.current_level));
    draw_set_halign(fa_center);draw_text(w/2,10,format_round_time(global.round_seconds));draw_set_halign(fa_left);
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
        draw_text(xx+ui.size-3,yy+ui.size-1,string(entry.level));
        draw_set_halign(fa_left); draw_set_valign(fa_top);
        if(point_in_rectangle(device_mouse_x_to_gui(0),device_mouse_y_to_gui(0),xx,yy,xx+ui.size,yy+ui.size)) hovered=entry;
    }
    boss_hud_draw(12,34,w-24);
    hud_combo_draw(ui);hud_cheat_draw();
    talent_hud_draw();element_hud_draw();hud_health_draw();
    hud_minimap();
    if(is_struct(hovered)) spell_tooltip(name_to_spell_id(hovered.name),hovered.level,12,94,min(420,w-24),ui.y0-12,false);
    draw_set_alpha(1); draw_set_color(c_white); draw_set_halign(fa_left); draw_set_valign(fa_top);
}
