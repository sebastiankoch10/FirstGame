/// K78 (user 20.12.2026): what works on the hero right now, as a row of signs top right like in World of Warcraft
/// (version A of the concept pictures, chosen by the user): timed and charged buffs in a bronze frame, a clock darkens
/// the sign, the time stands under it and stacks or points in the corner; lasting ones of abilities, talents and
/// equipment in a grey frame behind them; debuffs in a red frame in a second row. The status page of the pause shows
/// the same signs under the hero and explains the one under the pointer. Prefix buff_.
/// An entry: key, kind (0 timed or charged, 1 lasting, 2 debuff), name, text, src (where it comes from), icon
/// [sprite, frame], t seconds left (-1 none), d its full time (0: the longest t seen counts), n stacks or points.
#macro BUFF_SIZE 46
#macro BUFF_GAP 12
#macro BUFF_ROW 8          // signs per row before the next row starts
#macro BUFF_GOLD $3E779A   // frame of a buff (GameMaker BGR: #9A773E)
#macro BUFF_GREY $4C585F   // frame of a lasting buff (#5F584C)
#macro BUFF_RED $2E38D2    // frame of a debuff (#D2382E)
function buff_make(_key,_kind,_name,_text,_src,_icon,_t=-1,_d=0,_n=0) {return {key:_key,kind:_kind,name:_name,text:_text,src:_src,icon:_icon,t:_t,d:_d,n:_n};}
/// The middle nodes of the talents: the nodes with a behaviour of their own (the rest are plain values of the status page).
function buff_mid_talents() {
    static M=undefined;
    if(is_undefined(M)){M=[];var d=talent_definitions();for(var i=0;i<array_length(d);i++)if(variable_struct_exists(d[i],"mid") && d[i].mid)array_push(M,d[i]);}
    return M;
}
/// Sign of the first worn item that carries stat _key.
function buff_item_icon(_key) {
    var s=equipment_slots();
    for(var i=0;i<array_length(s);i++){var it=global.equipment[$ s[i]];
        if(is_struct(it) && variable_struct_exists(it.stats,_key)){var ic=equipment_item_icon(it);return [ic.spr,ic.frame];}}
    return [spr_eqi_ring,0];
}
/// A sign set from outside for _seconds (marks of a boss, K79): _frame of spr_buff_glyph (0 Gift, 1 Wurzeln,
/// 2 Verlangsamt, 3 Brennen, 4 Markierung). The same key again renews it.
function buff_mark(_key,_kind,_name,_text,_src,_frame,_seconds,_n=0) {
    if(!variable_global_exists("buff_marks"))global.buff_marks=[];
    var M=global.buff_marks,o=buff_make(_key,_kind,_name,_text,_src,[spr_buff_glyph,_frame],_seconds,_seconds,_n);o.until=global.round_seconds+_seconds;
    for(var i=0;i<array_length(M);i++)if(M[i].key==_key){M[i]=o;return;}
    array_push(M,o);
}
/// Everything that works on the hero now, in the order of the bar: timed and charged, lasting, debuffs.
function buff_list() {
    static seen={};
    var out=[],pl=ObjectPlayer;if(!instance_exists(pl))return out;
    var now=global.round_seconds,low=ab3_desperate(pl);
    // abilities carried as passives: lasting, charged while their shield stands, active while their condition holds
    var P=variable_global_exists("passive_spells") ? global.passive_spells : [],sh=fm_state().shield,A=fm_pv_on(502);
    var pv=(variable_instance_exists(pl,"pv3") && is_struct(pl.pv3)) ? pl.pv3 : undefined;
    for(var i=0;i<array_length(P);i++) {
        var sid=P[i].id,pts=0,d=GetSpellData(sid),ic=spell_icon_source(sid),key="p"+string(sid);
        if(!is_undefined(A) && A[1]==sid)pts=sh.cur;
        else if(is_struct(pv) && sid==302)pts=pv.burst.cur;
        else if(is_struct(pv) && sid==303)pts=pv.life.cur;
        if(pts>=1)array_push(out,buff_make(key,0,spell_title(sid),"Faengt die naechsten "+string(ceil(pts))+" Schaden ab.","Faehigkeit",ic,-1,0,ceil(pts)));
        else array_push(out,buff_make(key,(sid==AB3_DESPAIR && low) ? 0 : 1,spell_title(sid),is_struct(d) ? d.desc : "","Faehigkeit",ic));
    }
    var S=ab3_pv_state();
    if(is_struct(S) && S.wind_until>now)array_push(out,buff_make("wind",0,"Zweiter Atem","Du laeufst 15 % schneller.","Kriegeratem",spell_icon_source(AB3_BREATH),S.wind_until-now,2));
    if(rx_wings_on())array_push(out,buff_make("wings",0,"Lichtschwingen","Du laeufst 25 % schneller.","Reaktion aus Wind und Licht",[spr_uk_elem,5],global.rx.wings_until-now));
    if(variable_instance_exists(pl,"guard_time") && pl.guard_time>0)array_push(out,buff_make("guard",0,"Unverwundbar","Kein Treffer schadet dir.","Ueberlebenswille",[icon_v2_215,0],pl.guard_time,1.5));
    // talents: the middle nodes; Notwehr counts as active below its line of life, a spent Ueberlebenswille is gone
    var M=buff_mid_talents();
    for(var i=0;i<array_length(M);i++) {
        var def=M[i],rank=talent_rank(def.id);if(rank<=0)continue;
        if(def.id=="g_last" && variable_instance_exists(pl,"last_stand_used") && pl.last_stand_used)continue;
        array_push(out,buff_make("t"+def.id,(def.id=="g_despair" && low) ? 0 : 1,def.name,string_replace(talent_effect_text(def,rank),"Mittlerer Knoten. ",""),"Talent",[asset_get_index(def.icon),0]));
    }
    if(variable_instance_exists(pl,"regen_rate") && pl.regen_rate>0)array_push(out,buff_make("regen",1,"Regeneration","+"+uk_num(pl.regen_rate,2)+" Leben pro Sekunde.","Talente und Ausruestung",[icon_v2_215,0]));
    var heal=equipment_stat("heal_pct");
    if(heal>0)array_push(out,buff_make("eqheal",1,"Heilkraft","Heilungen deiner Faehigkeiten wirken "+uk_num(heal*100,1)+" % staerker.","Ausruestung",buff_item_icon("heal_pct")));
    // debuffs: poison and roots of the bosses, marks set from outside
    var boss=(variable_global_exists("active_boss") && instance_exists(global.active_boss) && is_struct(global.active_boss.boss_data)) ? global.active_boss.boss_data.name : "Gegner";
    if(variable_instance_exists(pl,"boss_poison_time") && pl.boss_poison_time>0)array_push(out,buff_make("poison",2,"Gift","Du verlierst "+uk_num(pl.boss_poison_dps,1)+" Leben pro Sekunde.",boss,[spr_buff_glyph,0],pl.boss_poison_time));
    if(variable_instance_exists(pl,"boss_root_time") && pl.boss_root_time>0)array_push(out,buff_make("root",2,"Wurzeln","Du bewegst dich nur mit einem Viertel deines Tempos.",boss,[spr_buff_glyph,1],pl.boss_root_time));
    if(variable_global_exists("buff_marks")){var K=global.buff_marks;
        for(var i=array_length(K)-1;i>=0;i--){if(K[i].until<=now){array_delete(K,i,1);continue;}K[i].t=K[i].until-now;array_push(out,K[i]);}}
    // the full time of a sign that names none: the longest time seen while it stands
    var keep={};
    for(var i=0;i<array_length(out);i++){var o=out[i];if(o.t<=0)continue;
        if(o.d<=0)o.d=variable_struct_exists(seen,o.key) ? max(seen[$ o.key],o.t) : o.t;
        keep[$ o.key]=o.d;}
    seen=keep;
    array_sort(out,function(_a,_b){return _a.kind-_b.kind;}); // stable enough: the kinds in the order of the bar
    return out;
}
/// The list for the HUD: built ten times a second, the times run on in between.
function buff_cached() {
    static C={at:-1000,list:[],token:-1};
    var token=variable_global_exists("run_token") ? global.run_token : 0;
    if(current_time-C.at>=100 || current_time<C.at || C.token!=token){C.at=current_time;C.list=buff_list();C.token=token;}
    return C;
}
function buff_time_text(_t) {return _t>=3 ? string(round(_t)) : uk_num(_t,1);}
/// One sign with its frame, clock, number and time (inside uk_begin). _late: seconds since the list was built.
function buff_sign(_o,_x,_y,_size,_late=0,_time=true) {
    var bad=_o.kind==2,col=bad ? BUFF_RED : (_o.kind==1 ? BUFF_GREY : BUFF_GOLD),k=_size/BUFF_SIZE,rim=(bad ? 3 : 2)*k;
    if(bad)uk_shadow(_x-rim,_y-rim,_size+rim*2,_size+rim*2,0,7*k,BUFF_RED,.5);
    uk_rect(_x-rim-k,_y-rim-k,_size+(rim+k)*2,_size+(rim+k)*2,0,UK_VOID,1);
    uk_rect(_x-rim,_y-rim,_size+rim*2,_size+rim*2,0,col,1);
    uk_rect(_x-k,_y-k,_size+k*2,_size+k*2,0,UK_VOID,1);
    if(is_array(_o.icon) && sprite_exists(_o.icon[0]))uk_icon(_o.icon[0],_o.icon[1],_x,_y,_size);
    var t=_o.t>0 ? max(0,_o.t-_late) : -1;
    if(t>=0 && _o.d>0){var gone=1-clamp(t/_o.d,0,1);if(gone>0)uk_pie(_x,_y,_size,_size,0,UK_VOID,.72,0,gone);} // the part already gone is dark, clockwise from twelve
    if(_o.n>0)uk_text(_x+_size-1*k,_y+_size-15*k,string(_o.n),UKF_NUM,19*k,c_white,1,2);
    if(_time && t>=0)uk_textm(_x+_size*.5,_y+_size+14*k,buff_time_text(t),UKF_NUM,17*k,bad ? uk_hex($ffb4a8) : uk_hex($f0e4c4),1,1);
}
/// The bar in the HUD (hud_draw, inside uk_begin): from the map to the left, buffs in the first rows, debuffs below.
function buff_hud_draw() {
    var C=buff_cached(),L=C.list,n=array_length(L);if(n==0)return;
    var late=(current_time-C.at)/1000,corner=hud_corner(),x1=(corner.map ? corner.fx-18 : HUD_W-28),xx=x1,yy=30,col=0,rowh=58,prev=-1;
    for(var i=0;i<n;i++) {
        var o=L[i];
        if(o.kind==2 && prev!=2){if(i>0)yy+=rowh+(BUFF_GAP-4);xx=x1;col=0;rowh=58;} // debuffs start their own row
        else if(col>=BUFF_ROW){yy+=rowh+(BUFF_GAP-4);xx=x1;col=0;rowh=58;}
        else if(o.kind==1 && prev==0)xx-=10; // a small gap before the lasting ones
        if(o.t>0)rowh=84; // a row with times needs room for them
        xx-=BUFF_SIZE;buff_sign(o,xx,yy,BUFF_SIZE,late);xx-=BUFF_GAP;col++;prev=o.kind;
    }
}
/// Status page of the pause (mv3_status_draw, GUI pixels): the signs under the hero in rows. Returns the entry under
/// the pointer with its place, for buff_tip_draw.
function buff_menu_draw(_x,_y,_w) {
    var L=buff_list(),n=array_length(L),hit=undefined;if(n==0)return hit;
    var size=30,gap=9,per=max(1,floor((_w+gap)/(size+gap))),xx=_x,yy=_y+30,col=0,prev=-1;
    mv3_ribbon(_x,_y,_w,"Wirkt auf dich",24);
    uk_begin(true);
    for(var i=0;i<n;i++) {
        var o=L[i];
        if((o.kind==2 && prev!=2 && i>0) || col>=per){yy+=size+gap+2;xx=_x;col=0;}
        buff_sign(o,xx,yy,size,0,false);
        if(mv3_hover(xx-3,yy-3,size+6,size+6))hit={o:o,x:xx,y:yy+size+10};
        xx+=size+gap;col++;prev=o.kind;
    }
    uk_end();
    return hit;
}
/// The hint of one sign: name, what it does, where it comes from and how long it still lasts.
function buff_tip_draw(_hit) {
    if(!is_struct(_hit))return;
    var o=_hit.o,w=300,pad=14,src=o.src+(o.kind==1 ? " | dauerhaft" : (o.t>0 ? " | noch "+buff_time_text(o.t)+" s" : ""))+(o.n>0 && o.kind!=0 ? " | "+string(o.n)+" Stapel" : "");
    uk_begin(true);
    var th=uk_para_h(o.text,UKF_BODY,15,20,w-pad*2),h=pad+22+th+8+16+pad,xx=clamp(_hit.x,8,display_get_gui_width()-w-8),yy=min(_hit.y,display_get_gui_height()-h-8);
    uk_card(xx,yy,w,h,8,.98);
    uk_text(xx+pad,yy+pad,o.name,UKF_BOLD,17,o.kind==2 ? uk_hex($ff9d8e) : UK_GOLD_HI,1);
    uk_para(xx+pad,yy+pad+24,o.text,UKF_BODY,15,20,w-pad*2,UK_TX2,1);
    uk_text(xx+pad,yy+pad+24+th+8,src,UKF_BODY,13,UK_MU,1);
    uk_end();
}
