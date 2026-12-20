/// HUD of the run (K75, user 18.12.2026: concept B, dark stone, bronze and gold; docs/Systeme/UI, HUD & Menues.md).
/// All ratios read live gameplay state; drawing never advances simulation. The HUD is drawn in the design pixels of the
/// interface kit (scripts/ui_kit: a 1920 x 1080 canvas over the picture of the game). HUD_W x HUD_H is that canvas,
/// hud_map maps it to the GUI. The test helpers and the tooltip of an ability stay on the GUI (GUI_W x GUI_H).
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
    // the part of its life a boss has just lost stays behind its bar for a moment
    if(variable_global_exists("active_boss") && instance_exists(global.active_boss)) {
        var b=global.active_boss;
        if(!variable_instance_exists(b,"hud_trail")){b.hud_trail=b.hp;b.hud_seen=b.hp;b.hud_hold=0;}
        if(b.hp<b.hud_seen)b.hud_hold=.5;
        b.hud_seen=b.hp;b.hud_hold=max(0,b.hud_hold-_dt);
        if(b.hp>=b.hud_trail)b.hud_trail=b.hp;else if(b.hud_hold<=0)b.hud_trail=max(b.hp,b.hud_trail-_dt*b.max_hp*.35);
    }
    hud_cheat_step();hud_minimap_step();dmeter_step(); // key M: damage meter (K70)
}
#macro HUD_W UK_W
#macro HUD_H UK_H
#macro HUD_INK make_color_rgb(14,12,20)
#macro HUD_GOLD make_color_rgb(232,184,74)
#macro HUD_TEXT make_color_rgb(221,233,230)
/// HUD pixels -> GUI: {x, y, sx, sy} and s = screen pixels per HUD pixel (1 at 1080p).
function hud_map() {var U=uk_map();return {x:U.x,y:U.y,sx:U.sx,sy:U.sy,s:U.k};}
function hud_gx(_x) {var M=uk_map();return M.x+_x*M.sx;}
function hud_gy(_y) {var M=uk_map();return M.y+_y*M.sy;}
/// The pointer (mouse or pad) in HUD pixels.
function hud_mouse() {return {x:uk_mx(),y:uk_my()};}
/// Layout (concept B): a stone plate at the bottom middle with the abilities (actives left, passives right of a seam),
/// the experience along its upper edge and the level in a medallion on it, the auto-hit sequence above; the life globe
/// on its left end, the element globe with the seven containers on an arc around it on its right end; the time at the
/// top middle with the boss under it, the map top right, the damage meter top left.
function hud_layout() {
    var na=spell_slot_limit(true),np=spell_slot_limit(false),size=72,pitch=84,pw=68+(na+np)*size+(na+np-2)*(pitch-size)+52;
    var px0=round((HUD_W-pw)*.5),py0=954,ax=px0+34,qx=px0+pw-34-size-(np-1)*pitch;
    return {size:size,icon:64,pitch:pitch,na:na,np:np,active_x:ax,passive_x:qx,y:py0+16,x0:ax,x1:qx+(np-1)*pitch+size,
        px0:px0,py0:py0,px1:px0+pw,py1:py0+104,pw:pw,xp_x0:px0+18,xp_x1:px0+pw-18,xp_y:py0-3,combo_y:py0-48,
        gx:px0-86,gy:968,gr:78,ring:98,ex:px0+pw+86,ey:968,orb_r:19,arc_r:128,arc_a0:158,arc_step:31,timer_y:14};
}
/// Every ability place: HUD rect, list entry (undefined when empty), group (0 active, 1 passive).
function hud_slots(_ui) {
    var out=[];
    for(var g=0;g<2;g++){var L=g==0 ? global.active_spells : global.passive_spells,n=g==0 ? _ui.na : _ui.np;
        for(var i=0;i<n;i++)array_push(out,{x:(g==0 ? _ui.active_x : _ui.passive_x)+i*_ui.pitch,y:_ui.y,g:g,e:i<array_length(L) ? L[i] : undefined});}
    return out;
}
/// Dark veils at the upper and the lower edge, so the HUD reads over every ground (deeper while a boss stands).
function hud_veils() {
    var boss=variable_global_exists("active_boss") && instance_exists(global.active_boss),v=uk_hex($040306);
    uk_fade(0,0,HUD_W,boss ? 210 : 110,v,boss ? .62 : .42,0);uk_fade(0,HUD_H-250,HUD_W,250,v,0,.72);
}
/// First free line under the top block of the HUD (HUD pixels): below the time, or below the boss and its attack.
function hud_top() {
    if(variable_global_exists("active_boss") && instance_exists(global.active_boss))return 188;
    return (variable_global_exists("boss_victory_time") && global.boss_victory_time>0) ? 112 : 66;
}
function hud_top_gui() {return hud_gy(hud_top());}
/// Where the stack of messages starts (HUD pixels): under the line of the temple's way (dwp_hud_draw), if it shows.
function hud_stack_y() {return hud_top()+((variable_global_exists("hud_dwp_line") && global.hud_dwp_line) ? 48 : 0);}
/// A box that fades out to the left and the right (18 % on each side).
function hud_hfade(_x,_y,_w,_h,_c,_a) {
    var e=_w*.18;uk_grad(_x,_y,e,_h,0,_c,0,_c,_a,1);uk_rect(_x+e,_y,_w-2*e,_h,0,_c,_a);uk_grad(_x+_w-e,_y,e,_h,0,_c,_a,_c,0,1);
}
/// A message under the top block (concept B): a dark band fading to both sides between two fine gold lines, the text in
/// its middle. _y its top (HUD pixels). Returns its height.
function hud_band(_y,_t,_c,_a=1,_px=19,_face=UKF_HUDB) {
    if(_a<=0)return 0;
    var h=max(40,round(_px*1.9)),w=uk_text_w(_t,_face,_px)+140,x0=HUD_W*.5-w*.5,gl=uk_hex($d6a955);
    hud_hfade(x0,_y,w,h,uk_hex($0f0c11),.9*_a);hud_hfade(x0,_y,w,1,gl,.5*_a);hud_hfade(x0,_y+h-1,w,1,gl,.5*_a);
    uk_textm_sh(HUD_W*.5,_y+h*.5,_t,_face,_px,_c,_a,1);
    return h;
}
/// The plate of the abilities: stone, the experience along its upper edge, the level in its medallion, the places.
function hud_bar_draw(_ui,_slots) {
    draw_sprite_ext(spr_uk_plate,0,_ui.px0,_ui.py0,.5*_ui.pw/600,.5,0,c_white,1);
    var x0=_ui.xp_x0,w=_ui.xp_x1-x0,y0=_ui.xp_y,f=clamp(global.xp/max(1,global.xp_needed),0,1),mid=HUD_W*.5;
    uk_rect(x0-2,y0-2,w+4,11,0,UK_VOID,1);uk_rect(x0-1,y0-1,w+2,9,0,UK_BRONZE,1);uk_rect(x0,y0,w,7,0,UK_VOID,1);
    if(f>0){uk_shadow(x0,y0,w*f,7,2,6,UK_GOLD_HI,.35);uk_fill(2,x0,y0,w*f,7);}
    uk_piece(spr_uk_medal,0,mid,_ui.py0);
    uk_textm_sh(mid,_ui.py0,string(global.current_level),UKF_SERIFB,20,UK_GOLD_HI,1,1,0,UK_GOLD_LO);
    var seam=(_ui.active_x+(_ui.na-1)*_ui.pitch+_ui.size+_ui.passive_x)*.5-.5,sc=uk_hex($c9a45c);
    uk_grad(seam,_ui.py0+30,1,29,0,sc,0,sc,1,0);uk_grad(seam,_ui.py0+59,1,29,0,sc,1,sc,0,0);
    for(var i=0;i<array_length(_slots);i++)uk_piece(spr_uk_slot,0,_slots[i].x,_slots[i].y);
}
/// The symbols in their places with the clock of the cooldown, the flash of a ready ability and the rank in its
/// diamond. Returns the entry under the pointer (for the tooltip), or undefined.
function hud_icons_draw(_ui,_slots) {
    var hovered=undefined,mx=uk_mx(),my=uk_my(),isz=_ui.icon,o=(_ui.size-isz)*.5;
    for(var i=0;i<array_length(_slots);i++){var s=_slots[i];if(!is_struct(s.e))continue;
        var sid=name_to_spell_id(s.e.name),ix=s.x+o,iy=s.y+o;
        spell_ui_icon(sid,ix,iy,isz);
        if(s.g==0){
            var full_cd=variable_struct_exists(s.e,"cooldown") ? s.e.cooldown : spell_values(sid,s.e.level).cooldown,f=clamp(s.e.cooldown_timer/max(1,full_cd),0,1);
            if(f>0){uk_pie(ix,iy,isz,isz,0,uk_hex($050408),.8,1-f,f); // the dark part opens clockwise from twelve o'clock
                if(full_cd>=90 && s.e.cooldown_timer>=6)uk_textm_sh(ix+isz*.5,iy+isz*.5,string_replace(string_format(s.e.cooldown_timer/60,0,1),".",","),UKF_SERIFB,22,c_white,1,1);}
            if(variable_struct_exists(s.e,"ready_flash") && s.e.ready_flash>0){var rf=clamp(s.e.ready_flash/8,0,1);
                uk_shadow(s.x,s.y,_ui.size,_ui.size,0,8,uk_hex($f4eab1),.5*rf);uk_frame(s.x,s.y,_ui.size,_ui.size,0,2,uk_hex($f4eab1),rf);}
        }
        var rx=s.x+_ui.size-4,ry=s.y+_ui.size-4;uk_piece(spr_uk_rank,0,rx,ry);uk_textm(rx,ry,string(s.e.level),UKF_SERIFB,14,UK_GOLD_HI,1,1);
        if(mx>=s.x && my>=s.y && mx<s.x+_ui.size && my<s.y+_ui.size)hovered=s.e;}
    return hovered;
}
/// Life as a red globe in a bronze ring: the part just lost in gold behind the liquid, a red light when low, a flash
/// when hit; the shields of the passives as arcs around the ring; the lives above it.
function hud_globe_draw(_ui) {
    var pl=ObjectPlayer,cx=_ui.gx,cy=_ui.gy,r=_ui.gr,part=clamp(pl.hp/max(1,pl.max_hp),0,1),low=part<=.3,t=current_time/1000;
    var trail=clamp((variable_instance_exists(pl,"hud_hp_trail") ? pl.hud_hp_trail : pl.hp)/max(1,pl.max_hp),0,1);
    var flash=variable_instance_exists(pl,"hud_hit_flash") ? clamp(pl.hud_hit_flash/.2,0,1) : 0,pulse=low ? .5+.5*sin(current_time/110) : 0;
    if(low || flash>0)uk_shadow(cx-_ui.ring,cy-_ui.ring,_ui.ring*2,_ui.ring*2,_ui.ring,14,uk_hex($ff3a30),max(flash*.6,pulse*.45));
    uk_piece(spr_uk_globe,0,cx,cy);
    if(trail>part)uk_liquid(cx,cy,r,trail,uk_hex($f6dc9a),uk_hex($d6a955),uk_hex($8f6a2c),t*2,3);
    if(part>0)uk_liquid(cx,cy,r,part,uk_hex($ff5a48),uk_hex($c01c22),uk_hex($4a050a),t*2.6,4);
    if(flash>0)uk_disc(cx,cy,r,c_white,.3*flash);
    uk_piece(spr_uk_globe,1,cx,cy);
    // shields of the passives: an arc from the top, clockwise, as long as their share of the life
    if(variable_instance_exists(pl,"pv3") && is_struct(pl.pv3)) {
        var sh=[[pl.pv3.burst,4],[pl.pv3.life,6]];
        for(var i=0;i<2;i++){var s=sh[i][0];if(s.max<=0)continue;
            var pal=vfx_palette(sh[i][1]),rr=_ui.ring+7+i*8,len=clamp(s.max/max(1,pl.max_hp),0,1),on=len*clamp(s.cur/s.max,0,1);
            uk_ring(cx,cy,rr,4,pal[0],.35,0,len);if(on>0)uk_ring(cx,cy,rr,4,pal[1],1,0,on);}
    }
    uk_textm_sh(cx,cy-10,string(ceil(pl.hp)),UKF_SERIFB,40,merge_color(uk_hex($fff6e2),c_white,flash),1,1);
    uk_textm_sh(cx,cy+21,"VON "+string(ceil(pl.max_hp)),UKF_SERIFB,13,uk_hex($f1c9b8),1,1,.12);
    run_lives_hud(cx,cy-_ui.ring-24); // the lives of the run (scripts/run_lives)
}
/// Round time at the top middle, a fine line with a diamond under it.
function hud_time_draw(_ui) {
    uk_textm_sh(HUD_W*.5,_ui.timer_y+11,format_round_time(global.round_seconds),UKF_SERIF,21,uk_hex($e9dcc0),1,1,.2);
    uk_piece(spr_uk_divider,0,HUD_W*.5,40);
}
/// Shares of its life at which boss _b changes its phase (marks on the bar), read once from the rule of its fight.
function hud_boss_marks(_b) {
    if(variable_instance_exists(_b,"hud_marks"))return _b.hud_marks;
    var out=[];
    if(variable_instance_exists(_b,"v2_enabled") && _b.v2_enabled) {
        var probe={hp:1,max_hp:1,v2_kind:variable_instance_exists(_b,"v2_kind") ? _b.v2_kind : ""},last=boss_encounter_phase(probe);
        for(var f=.99;f>0;f-=.01){probe.hp=f;var ph=boss_encounter_phase(probe);if(ph!=last){array_push(out,round((f+.005)*100)/100);last=ph;}}
    } else if(_b.boss_data.main || _b.boss_data.tier>=1)out=[.5]; // the classic fight turns at half its life
    _b.hud_marks=out;return out;
}
/// The boss under the time: its name in gold, its life between two jewelled ends with a mark at every change of phase
/// and the part just lost behind it, below the attack it is casting.
function hud_boss_draw() {
    var cx=HUD_W*.5,bw=860,bx=cx-bw*.5,by=107,bh=22;
    if(!variable_global_exists("active_boss") || !instance_exists(global.active_boss)) {
        if(variable_global_exists("boss_victory_time") && global.boss_victory_time>0)uk_textm_sh(cx,84,"BESIEGT: "+string_upper(global.boss_victory_name),UKF_SERIFB,26,uk_hex($fbeab8),1,1,.16,uk_hex($b98e47));
        return;
    }
    var b=global.active_boss,ratio=clamp(b.hp/max(1,b.max_hp),0,1),trail=clamp((variable_instance_exists(b,"hud_trail") ? b.hud_trail : b.hp)/max(1,b.max_hp),0,1);
    uk_textm_sh(cx,72,string_upper(b.boss_data.name),UKF_SERIFB,31,uk_hex($fbeab8),1,1,.2,uk_hex($b98e47));
    uk_shadow(bx,by+6,bw,bh,0,9,c_black,.6);
    uk_rect(bx-3,by-3,bw+6,bh+6,0,UK_VOID,1);uk_rect(bx-2,by-2,bw+4,bh+4,0,UK_BRONZE,1);uk_rect(bx-1,by-1,bw+2,bh+2,0,UK_VOID,1);
    uk_grad(bx,by,bw,bh,0,uk_hex($050406),1,uk_hex($17121a),1,0);
    if(trail>ratio)uk_fill(1,bx,by,bw*trail,bh);
    if(ratio>0){uk_fill(0,bx,by,bw*ratio,bh);if(ratio<.985)uk_grad(bx+bw*ratio,by,7,bh,0,uk_hex($ff785a),.6,uk_hex($ff785a),0,1);}
    var marks=hud_boss_marks(b);
    for(var i=0;i<array_length(marks);i++){var px=bx+bw*marks[i];uk_rect(px-1,by-4,2,bh+8,0,UK_VOID,1);uk_diamond(px,by-5,5.5,uk_hex($f0d28c),1,1,UK_VOID,1);}
    uk_textm_sh(bx+bw-10,by+bh*.5,string(ceil(ratio*100))+" %",UKF_SERIFB,15,uk_hex($fff3d8),1,2);
    uk_piece(spr_uk_bosscap,0,bx-54,99);draw_sprite_ext(spr_uk_bosscap,0,bx+bw+54,99,-.5,.5,0,c_white,1);
    var label=b.boss_state=="transition" ? "Phasenwechsel" : (b.boss_state=="windup" ? string(b.boss_cast) : "");
    if(b.dragon_enabled && b.boss_state=="windup")label=dragon_pattern_label(b.boss_cast);
    if(label!=""){var lw=uk_textm_sh(cx,150,label,UKF_HUDI,22,uk_hex($ffb38a),1,1),g1=uk_hex($f6dc9a),g2=uk_hex($b98e47);
        uk_diamond(cx-lw*.5-18,150,5,g1,1,1,uk_hex($120e12),1,g2);uk_diamond(cx+lw*.5+18,150,5,g1,1,1,uk_hex($120e12),1,g2);}
}
/// Element containers (Progression & Builds "Elementarbehaeltnisse, Elementarkonto und Fusion"): the element globe on
/// the right end of the plate shows the account total, the seven containers stand on an arc around it. Each: bronze
/// ring, dark glass, the element's liquid up to its fill, the sign in the middle; a full one has a ring and a light in
/// its colour and opens the drag menu on a click (scripts/element_drag).
function hud_orbs(_ui) {
    var out=[];
    for(var i=0;i<ELEMENT_COUNT;i++){var st=element_orb_state(i),a=_ui.arc_a0-i*_ui.arc_step;
        array_push(out,{el:i,x:_ui.ex+dcos(a)*_ui.arc_r,y:_ui.ey-dsin(a)*_ui.arc_r,fill:st.fill,full:st.full});}
    return out;
}
/// Index of the container under HUD point (_hx, _hy), or -1.
function hud_orb_at(_ui,_hx,_hy) {
    var O=hud_orbs(_ui);for(var i=0;i<array_length(O);i++)if(point_distance(_hx,_hy,O[i].x,O[i].y)<=_ui.orb_r+5)return O[i].el;
    return -1;
}
/// One container at (_cx, _cy). _held: its element is out in the drag menu (an empty socket with a dashed rim).
function hud_orb_draw(_el,_cx,_cy,_r,_fill,_full,_held=false) {
    var R=style_base(element_vfx(_el)),col=R[2],deep=merge_color(R[3],c_black,.45);
    if(_full && !_held)uk_shadow(_cx-25,_cy-25,50,50,25,7,col,.3+.12*sin(current_time/260));
    uk_piece(spr_uk_phial,0,_cx,_cy);
    if(_held){for(var a=0;a<8;a++)uk_ring(_cx,_cy,_r-3,1.6,col,.9,a/8,1/16);return;}
    if(_full || _fill>0)uk_liquid(_cx,_cy,_r,_full ? 1.2 : _fill,merge_color(deep,col,.35),deep,deep,0,0);
    if(_full)uk_ring(_cx,_cy,_r,2,col,1);
    var lit=_full || _fill>0;
    if(lit)uk_glyph(_el,_cx,_cy+1,21,c_black,.7);
    uk_glyph(_el,_cx,_cy,20,lit ? (_full ? R[1] : col) : uk_hex($8f8778),lit ? 1 : .32);
    uk_piece(spr_uk_phial,1,_cx,_cy);
    if(_full)for(var a=45;a<360;a+=90){var tw=.5+.5*sin(current_time/140+a);uk_diamond(_cx+dcos(a)*(_r+9),_cy-dsin(a)*(_r+9),1.5+1.5*tw,R[0],.5+.5*tw);}
}
/// Short form of the account total: thousands set apart, from ten thousand on in k and M.
function hud_account_text(_n) {
    if(_n>=1000000)return string_replace(string_format(_n/1000000,0,1),".",",")+" M";
    if(_n>=10000)return string_replace(string_format(_n/1000,0,1),".",",")+" k";
    return _n>=1000 ? string(_n div 1000)+" "+string_replace_all(string_format(_n mod 1000,3,0)," ","0") : string(_n);
}
/// The element globe with the account total, then the seven containers. _held: element out in the drag menu.
function hud_orbs_draw(_ui,_held=-1) {
    var cx=_ui.ex,cy=_ui.ey,r=_ui.gr;
    uk_piece(spr_uk_globe,0,cx,cy);
    uk_liquid(cx,cy,r,1.2,uk_hex($2b2140),uk_hex($1d1630),uk_hex($0a0810),0,0);
    draw_sprite_ext(spr_uk_motes,0,cx,cy+6,.5,.5,current_time/260,c_white,.9);draw_sprite_ext(spr_uk_motes,0,cx,cy+2,.4,.4,-current_time/170,c_white,.55);
    uk_piece(spr_uk_globe,1,cx,cy);
    uk_textm_sh(cx,cy-10,hud_account_text(round(element_account_total())),UKF_SERIFB,34,uk_hex($fff6e2),1,1);
    uk_textm_sh(cx,cy+21,"PARTIKEL",UKF_SERIFB,13,uk_hex($cfc0e6),1,1,.12);
    var O=hud_orbs(_ui);
    for(var i=0;i<array_length(O);i++){var o=O[i];hud_orb_draw(o.el,o.x,o.y,_ui.orb_r,o.fill,o.full,o.el==_held);
        var cn=element_orb_count(o.el);if(cn>1 && o.el!=_held)uk_textm_sh(o.x+_ui.orb_r+2,o.y+_ui.orb_r-2,string(cn),UKF_SERIFB,15,UK_GOLD_HI,1,1);} // charges (K71)
    var F=element_orbs_full();
    if(_held<0 && array_length(F)>0 && pad_in_use()){var o=O[F[0]];hud_key(o.x-_ui.orb_r-34,o.y-12,"X");} // pad: X opens the drag menu
}
/// Key cap of the HUD (dark glass, a bronze line). Returns its width.
function hud_key(_x,_y,_t) {
    var w=max(26,uk_text_w(_t,UKF_SERIFB,15)+16);
    uk_panel(_x,_y,w,24,3,uk_hex($0a080a),.8,1,UK_BRONZE,1);uk_textm(_x+w*.5,_y+12,_t,UKF_SERIFB,15,uk_hex($f0d9a0),1,1);return w;
}
/// A left click here belongs to the HUD and the hero stays (ObjectPlayer): minimap, containers, test buttons.
function hud_click_hit() {
    var mh=hud_mouse(),mx=ui_mx(),my=ui_my();
    if(hud_minimap_hit(mh.x,mh.y) || (level_actor_room() && hud_orb_at(hud_layout(),mh.x,mh.y)>=0) || troom_list_hit(mx,my))return true; // test room: its list and the places of the bar
    var m=hud_cheat_menu(),R=[m.btn];
    if(m.open)array_push(R,{x:m.px,y:m.py,w:m.pw,h:m.ph});else{array_push(R,hud_levelup_rect());var P=hud_particle_rects();for(var i=0;i<array_length(P);i++)array_push(R,P[i]);}
    for(var i=0;i<array_length(R);i++)if(point_in_rectangle(mx,my,R[i].x,R[i].y,R[i].x+R[i].w,R[i].y+R[i].h))return true;
    return false;
}
/// Pointer over a container: its name and fill, and what a click does when it is full.
function hud_orb_tip(_ui) {
    var mh=hud_mouse(),el=hud_orb_at(_ui,mh.x,mh.y);if(el<0)return;
    var st=element_orb_state(el),o=hud_orbs(_ui)[el],col=style_base(element_vfx(el))[2];
    var txt=element_name(el)+(st.full ? ": voll - "+pad_hint("Klick","X")+" zum Einsetzen" : ": "+string(floor(st.fill*100))+" %");
    var w=uk_text_w(txt,UKF_HUD,19)+28,h=34,x1=min(HUD_W-12,o.x+w*.5),y1=o.y-_ui.orb_r-12;
    uk_shadow(x1-w,y1-h+4,w,h,2,8,c_black,.5);uk_panel(x1-w,y1-h,w,h,2,uk_hex($0f0c11),.94,1,col,.9);
    uk_textm(x1-w*.5,y1-h*.5,txt,UKF_HUD,19,uk_hex($f3ead8),1,1);
}
/// Auto-hit sequence above the plate (user 01.12.2026: "mega cool"): the unlocked hits as slanted bars, the done ones
/// gold, the current one bright and raised; a red blink when damage has just broken the flow (large talent nodes,
/// talents.gml). Only unlocked hits get a bar (user 04.12.2026), the row stays centred with the charges right of it
/// (combo_hud_draw, scripts/combo_charges). The Samurai (user 08.12.2026): her charge points stand in the gaps between
/// the combos, one point per charge, lit from the left: two before combo 2 (charges 1-2), one before the finale (3).
function hud_combo_draw(_ui) {
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,n=weapon_hits_unlocked();if(n<=1)return;
    var segs=n>=9 ? 9 : 6,sam=talent_class_key()=="Samurai" && n>=6,sw=34,gap=6,bg=sam ? 40 : gap,hh=8,yy=_ui.combo_y;
    var k=variable_instance_exists(pl,"weapon_seq") ? pl.weapon_seq : 0,flow=n>=6 && k>=4,shown=min(n,segs),groups=ceil(shown/3);
    var cw=combo_hud_w(),wide=shown*sw+(shown-1)*gap+(groups-1)*(bg-gap),bx=HUD_W*.5-(wide+(cw>0 ? 16+cw : 0))*.5;
    var broken=variable_instance_exists(pl,"weapon_seq_broken") && global.round_seconds-pl.weapon_seq_broken<.8;
    if(sam)for(var b=1;b<groups;b++) { // the charge points in the gap after combo b: charges c0+1 .. c0+cnt
        var c0=b==1 ? 0 : 2,cnt=b==1 ? 2 : 1,gx=bx+3*b*(sw+gap)+(b-1)*(bg-gap)-gap+bg*.5,ch=global.combo.charge,ready=ch>=c0+cnt;
        for(var j=0;j<cnt;j++)hud_charge(gx+(j-(cnt-1)*.5)*15,yy+hh*.5,c0+j<ch,ready);
    }
    for(var i=1;i<=shown;i++) {
        var x0=bx+(i-1)*(sw+gap)+(sam ? floor((i-1)/3)*(bg-gap) : 0),cur=i==k,done=i<k,lift=cur ? 2 : 0;
        var hi=cur ? (flow ? uk_hex($fff1c4) : c_white) : uk_hex($fff1c4),lo=cur ? (flow ? uk_hex($f6c95a) : uk_hex($f3e6c4)) : uk_hex($d6a955);
        if(i>=7 && done)lo=uk_hex($e8b84a);
        if(broken){hi=merge_color(hi,uk_hex($e64646),.7);lo=merge_color(lo,uk_hex($a01c1c),.7);}
        if(cur || done){
            if(cur)uk_shadow(x0,yy-lift,sw,hh,0,6,flow ? uk_hex($f6dc9a) : c_white,.55);
            uk_slant(x0,yy-lift,sw,hh,.445,hi,done ? .85 : 1,lo,done ? .85 : 1,1,UK_VOID,1);
        } else uk_slant(x0,yy,sw,hh,.445,uk_hex($120e12),.9,uk_hex($120e12),.9,1,broken ? uk_hex($7a2a2a) : uk_hex($6b5431),1);
    }
    if(cw>0)combo_hud_draw(bx+wide+16,yy+hh*.5); // charges and flawless charges (scripts/combo_charges)
}
/// One charge point: a small diamond, lit in pale blue (brighter when the next combo is ready).
function hud_charge(_x,_y,_on,_ready=false) {
    if(_on)uk_shadow(_x-5,_y-5,10,10,5,5,uk_hex($5fb6ff),.6);
    draw_sprite_ext(spr_uk_charge,_on ? (_ready ? 2 : 1) : 0,round(_x),round(_y),1,1,0,_on ? uk_hex($B2E2FF) : uk_hex($6585A4),1);
}
/// Corner of the HUD: the minimap top right in its stone frame (fx, fy: the frame, 236 wide; mx, my: the map, a square
/// of 220 inside it, HUD pixels). Under it the line of the stage (stage_y, its middle: mev_hud_draw), below that the
/// button of the test helpers at the right edge and the test level-up left of it; both are GUI rects (they open GUI
/// menus). Without the map the line and the buttons move up to the corner.
function hud_corner() {
    var map=variable_global_exists("minimap_visible") && global.minimap_visible,fx=HUD_W-28-236,fy=28,M=uk_map(),bw=30,sy=map ? fy+256 : 40,by=sy+22;
    return {map:map,fx:fx,fy:fy,fw:236,mx:fx+8,my:fy+8,size:220,stage_y:sy,btn:{x:M.x+(HUD_W-28-bw)*M.sx,y:M.y+by*M.sy,w:bw*M.sx,h:bw*M.sy}};
}
/// Test level-up (user 05.12.2026: "ein Ding fuer ein Level-Up ... 3 verschiedene Sachen vorgeschlagen"): a button left
/// of the test helpers fills the experience bar and runs the real level-up (progression_try_level), with its three
/// cards, fusions and gifts. Every game mode, like the test helpers; never in the pause, the level-up or game over.
function hud_levelup_rect() {var b=hud_corner().btn;return {x:b.x-b.w-6,y:b.y,w:b.w,h:b.h};}
function hud_test_levelup() {
    if(global.game_paused || global.game_over || !instance_exists(ObjectPlayer))return false;
    global.xp=max(global.xp,global.xp_needed);global.next_levelup_time=min(global.next_levelup_time,global.round_seconds);
    return progression_try_level();
}
/// Test particles (playtest 10.12.2026, K56): a row of seven small buttons below the test buttons, one per element; a
/// click gives HUD_TEST_PARTICLES particles of its element as if they were collected (element_gain) and one charge of
/// its container. Hidden while the test helpers menu is open, like the test level-up.
#macro HUD_TEST_PARTICLES 100
function hud_particle_rects() {
    var b=hud_corner().btn,s=round(b.h*.8),g=4,y0=b.y+b.h+6,x1=b.x+b.w,out=[];
    for(var i=0;i<ELEMENT_COUNT;i++)array_push(out,{x:x1-(ELEMENT_COUNT-i)*s-(ELEMENT_COUNT-1-i)*g,y:y0,w:s,h:s,el:i});
    return out;
}
function hud_test_particles(_el) {
    if(global.game_paused || global.game_over || !instance_exists(ObjectPlayer))return false;
    element_gain(_el,HUD_TEST_PARTICLES);element_orb_grant(_el,false);return true; // since K71 also one element orb (particles no longer fill containers)
}
/// Test helpers in every game mode (user order 29.11.2026): a button below the minimap opens a small menu with two
/// switches, "Kein Schaden" and "Ein-Treffer-Kill". Both can be changed at any time during the run; no debug build and
/// no key combination is needed. The same switches stand in the options tab of the pause menu (dev_cheats).
function hud_cheat_menu() {
    var c=hud_corner(),b=c.btn,pw=196,ph=64,py=b.y+b.h+6;
    return {btn:b,open:variable_global_exists("hud_cheat_open") && global.hud_cheat_open,px:b.x+b.w-pw,py:py,pw:pw,ph:ph,
        rows:[{key:"god",label:"Kein Schaden",y:py+8},{key:"oneshot",label:"Ein-Treffer-Kill",y:py+34}]};
}
function hud_cheat_step() {
    if(global.game_paused || !instance_exists(ObjectPlayer))return;
    if(!variable_global_exists("hud_cheat_open"))global.hud_cheat_open=false;
    if(!mouse_check_button_pressed(mb_left))return;
    var m=hud_cheat_menu(),mx=ui_mx(),my=ui_my();
    if(point_in_rectangle(mx,my,m.btn.x,m.btn.y,m.btn.x+m.btn.w,m.btn.y+m.btn.h)){global.hud_cheat_open=!global.hud_cheat_open;fg_sfx("ui_click");return;}
    if(!m.open){var lr=hud_levelup_rect();if(point_in_rectangle(mx,my,lr.x,lr.y,lr.x+lr.w,lr.y+lr.h)){fg_sfx("ui_click");hud_test_levelup();return;}
        var P=hud_particle_rects();for(var i=0;i<array_length(P);i++)if(point_in_rectangle(mx,my,P[i].x,P[i].y,P[i].x+P[i].w,P[i].y+P[i].h)){fg_sfx("ui_click");hud_test_particles(P[i].el);return;}}
    if(!m.open)return;
    for(var i=0;i<array_length(m.rows);i++)if(point_in_rectangle(mx,my,m.px,m.rows[i].y,m.px+m.pw,m.rows[i].y+22)){var c=dev_cheats();c[$ m.rows[i].key]=!c[$ m.rows[i].key];fg_sfx("ui_click");return;}
    if(!point_in_rectangle(mx,my,m.px,m.py,m.px+m.pw,m.py+m.ph))global.hud_cheat_open=false; // a click elsewhere closes the menu
}
/// Small square button of the test helpers (GUI units): dark glass, a bronze line, lit under the pointer or when on.
function hud_test_button(_r,_hot,_on=false) {
    uk_panel(_r.x,_r.y,_r.w,_r.h,3,uk_hex($0f0c11),_hot ? .92 : .72,1,_on ? uk_hex($ffaa78) : (_hot ? UK_GOLD_HI : UK_BRONZE),1);
}
function hud_cheat_draw() {
    var m=hud_cheat_menu(),c=dev_cheats(),b=m.btn,on=c.god || c.oneshot,line=uk_hex($d6cdb9),warm=uk_hex($ffaa78);
    var mx=ui_mx(),my=ui_my(),hot=point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h);
    uk_begin(true);
    if(!m.open){ // the test level-up left of it: an arrow up; its name shows on hover
        var lr=hud_levelup_rect(),lh=point_in_rectangle(mx,my,lr.x,lr.y,lr.x+lr.w,lr.y+lr.h);
        hud_test_button(lr,lh);uk_arrow(lr.x+lr.w*.5,lr.y+lr.h*.5,3,lr.h*.5,lh ? c_white : line,1,1.4);
        // the test particles below (K56): the element's sign in a small box
        var P=hud_particle_rects(),tip=lh ? "Stufenaufstieg (Test)" : "",ty=P[0].y+P[0].h+5;
        for(var i=0;i<array_length(P);i++){var p=P[i],ph=point_in_rectangle(mx,my,p.x,p.y,p.x+p.w,p.y+p.h);
            hud_test_button(p,ph);uk_glyph(p.el,p.x+p.w*.5,p.y+p.h*.5,p.w*.66,style_base(element_vfx(p.el))[2],ph ? 1 : .85);
            if(ph)tip="+"+string(HUD_TEST_PARTICLES)+" "+element_name(p.el)+" und eine Kugel (Test)";}
        if(tip!="")uk_text_sh(b.x+b.w,ty,tip,UKF_HUD,13,c_white,1,2); // below the buttons
    }
    hud_test_button(b,hot,on);
    // sign: a small shield; a square in it for "Kein Schaden", a stroke through it for "Ein-Treffer-Kill"
    var sx=b.x+b.w*.5,sy=b.y+b.h*.5,u=b.w/20,sc=on ? warm : (hot ? c_white : line);
    uk_line(sx-6*u,sy-6*u,sx+6*u,sy-6*u,1.2,sc);uk_line(sx-6*u,sy-6*u,sx-6*u,sy+1*u,1.2,sc);uk_line(sx+6*u,sy-6*u,sx+6*u,sy+1*u,1.2,sc);
    uk_line(sx-6*u,sy+1*u,sx,sy+7*u,1.2,sc);uk_line(sx+6*u,sy+1*u,sx,sy+7*u,1.2,sc);
    if(c.god)uk_rect(sx-3*u,sy-3.5*u,6*u,5*u,1,sc,1);
    if(c.oneshot)uk_line(sx-8*u,sy+8*u,sx+8*u,sy-8*u,1.4,sc);
    if(c.points>0)uk_textm_sh((m.open ? b.x : hud_levelup_rect().x)-6,b.y+b.h*.5,"+"+string(c.points)+" Punkte",UKF_HUD,13,c_white,1,2);
    if(m.open) {
        uk_shadow(m.px,m.py+4,m.pw,m.ph,2,8,c_black,.5);uk_panel(m.px,m.py,m.pw,m.ph,2,uk_hex($0f0c11),.94,1,UK_BRONZE,1);
        for(var i=0;i<array_length(m.rows);i++) {
            var r=m.rows[i],v=c[$ r.key],rh=point_in_rectangle(mx,my,m.px,r.y,m.px+m.pw,r.y+22);
            if(rh)uk_rect(m.px+2,r.y,m.pw-4,22,2,c_white,.1);
            uk_frame(m.px+10,r.y+4,14,14,2,1,v ? warm : line,1);if(v)uk_rect(m.px+13,r.y+7,8,8,1,warm,1);
            uk_textm(m.px+34,r.y+11,r.label,UKF_HUD,13.5,v ? c_white : line);
            uk_textm(m.px+m.pw-10,r.y+11,v ? "AN" : "AUS",UKF_SERIFB,10.5,v ? warm : uk_hex($93897a),1,2,.1);
        }
    }
    uk_end();
}
function hud_draw() {
    if(global.game_paused || !instance_exists(ObjectPlayer)) return;
    hc_edges_draw(); // K76: arcs of hits on the hero and the red edge of low life, under the HUD (scripts/hud_cues)
    damage_numbers_draw(); // K76: damage numbers in the GUI, under the HUD (scripts/combat_feedback)
    var ui=hud_layout(),S=hud_slots(ui);
    uk_begin();
    hud_veils();
    hud_bar_draw(ui,S);hud_combo_draw(ui);
    var hovered=hud_icons_draw(ui,S);
    hud_globe_draw(ui);hud_orbs_draw(ui);
    hud_time_draw(ui);hud_boss_draw();hud_minimap();dmeter_hud_draw(); // damage meter top left (K70)
    buff_hud_draw(); // K78: buffs and debuffs left of the map (scripts/buffs)
    talent_hud_draw();hud_orb_tip(ui);
    uk_end();
    hud_cheat_draw();map_marker_hud_draw();move_ready_draw();hc_marks_draw();dwp_goal_arrow_draw(); // K76: the arc of the roll (gameplay_polish), usable things and the boss gate (hud_cues, world_progression)
    troom_list_draw(); // test room: the list of all abilities and its targets on the bar (scripts/test_room)
    if(is_struct(hovered))spell_tooltip(name_to_spell_id(hovered.name),hovered.level,12,94,min(420,display_get_gui_width()-24),hud_gy(ui.py0-64),false);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
