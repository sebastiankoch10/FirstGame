/// Talent screen in the layout of Codex (29.11.2026, talente_orb_interaktion_v2 and talente_arkanistin_*_v5):
/// - a field of orbs around the hero in four areas (Kampf, Magie, Bewegung, Ueberleben, scripts/talents talent_area);
///   nodes are plain pearl orbs, their symbol shows on hover and focus; bought nodes are sapphires, locked ones grey;
/// - the detail card on the right: name, effect, one endlessly looping preview of the effect (drawn in the engine, no
///   step numbers or timeline), talent points and costs, and the action button;
/// - clicking the element node dims the field and opens a ring of element orbs (unfound elements: grey "?");
///   Escape or a click outside closes it.
/// Logic stays in scripts/talents (talent_invest, talent_big_buy, talent_big_set_active, talent_respec).

/// Shared layout of the talent and the equipment tab.
function talent_menu_layout(_local=false) {
    var L=mv3_layout(),hero_w=min(250,L.aw*.21),eq_w=min(320,L.aw*.29),fw=floor(L.aw*.56);
    return {w:L.w,h:L.h,ax:L.ax,ay:L.ay,aw:L.aw,ah:L.ah,
        hero_x:L.ax,hero_w:hero_w,eq_x:L.ax+hero_w+12,eq_y:L.ay,eq_w:eq_w,eq_h:L.ah,bag_x:L.ax+hero_w+eq_w+24,bag_w:L.aw-hero_w-eq_w-24,
        fx:L.ax,fy:L.ay,fw:fw,fh:L.ah-46,cx:L.ax+fw+12,cw:L.aw-fw-12,px:L.ax,py:L.ay+L.ah-38,pw:L.aw,ph:38};
}
function tv3_state() {
    if(!variable_global_exists("tv3"))global.tv3={focus:"",sel:"",radial:"",el:-1,hover_el:-2};
    return global.tv3;
}
/// Nodes of the current class with positions: [{id, d, big, area, depth, lane, x, y, r}]. Every area fills its quarter of
/// the field as a small grid that starts at the hero: a path (requirements inside the area) runs outwards in one row,
/// parallel paths take the next rows; spacing shrinks with the number of nodes, so every orb stays inside the field.
function tv3_nodes(_L) {
    var cls=talent_class_key(),defs=talent_definitions(),bigs=talent_big_definitions(),list=[];
    for(var i=0;i<array_length(defs);i++)if(talent_applies(defs[i]))array_push(list,{id:defs[i].id,d:defs[i],big:false});
    for(var i=0;i<array_length(bigs);i++)if(bigs[i].tree==cls)array_push(list,{id:bigs[i].id,d:bigs[i],big:true});
    var cx=_L.fx+_L.fw/2,cy=_L.fy+_L.fh/2,areas=["fight","magic","move","survive"],dirs=[[-1,-1],[1,-1],[-1,1],[1,1]];
    var qw=_L.fw/2-70,qh=_L.fh/2-58;
    for(var a=0;a<4;a++) {
        var nodes=[];for(var i=0;i<array_length(list);i++)if(talent_area(list[i].id)==areas[a])array_push(nodes,list[i]);
        var lanes=0,maxdep=0,taken=[];
        for(var i=0;i<array_length(nodes);i++) {
            var n=nodes[i],dep=0,lane=-1;
            for(var k=0;k<array_length(n.d.req);k++)for(var j=0;j<i;j++)if(nodes[j].id==n.d.req[k][0] && nodes[j].depth+1>dep){dep=nodes[j].depth+1;lane=nodes[j].lane;}
            if(lane<0 || array_contains(taken,string(lane)+":"+string(dep))){lane=0;while(array_contains(taken,string(lane)+":"+string(dep)))lane++;}
            lanes=max(lanes,lane+1);maxdep=max(maxdep,dep);
            array_push(taken,string(lane)+":"+string(dep));
            n.depth=dep;n.lane=lane;n.area=areas[a];
            n.r=n.big ? 17 : ((n.d.max==1 && array_length(n.d.req)>=1) ? 13 : 10);
        }
        var colw=min(74,qw/(maxdep+1)),rowh=min(56,qh/max(1,lanes));
        for(var i=0;i<array_length(nodes);i++) {
            var n=nodes[i];
            n.x=round(cx+dirs[a][0]*(46+(n.depth+.5)*colw));
            n.y=round(cy+dirs[a][1]*(26+(n.lane+.5)*rowh));
        }
    }
    return list;
}
function talent_node_pos(_L,_d) {var n=tv3_nodes(_L);for(var i=0;i<array_length(n);i++)if(n[i].id==_d.id)return {x:n[i].x,y:n[i].y};return {x:-9999,y:-9999};}
function tv3_node_state(_n) {
    if(_n.big){var el=talent_big_active(_n.id);return el>=0 ? 3 : (talent_big_reached(_n.id) ? 1 : 0);}
    if(talent_rank(_n.id)>0)return 2;
    return talent_requirements_met(_n.id) ? 1 : 0;
}
function tv3_icon(_d) {return asset_get_index(_d.icon);}
function tv3_radial_pos(_n,_k,_count) {var a=90+_k*360/_count;return {x:_n.x+lengthdir_x(46,a),y:_n.y+lengthdir_y(46,a)};}
/// Elements of the ring: the ones with a version, then one grey "?" for the rest.
function tv3_radial_elements() {var e=talent_big_elements(),out=[];for(var i=0;i<array_length(e);i++)array_push(out,e[i]);array_push(out,-1);return out;}
function tv3_find(_L,_id) {var n=tv3_nodes(_L);for(var i=0;i<array_length(n);i++)if(n[i].id==_id)return n[i];return undefined;}
function tv3_button_rect(_L) {return {x:_L.cx+_L.cw-236,y:_L.fy+_L.fh-48,w:220,h:38};}

function talent_map_step(_T,_mx,_my) {
    var L=talent_menu_layout(),S=tv3_state(),nodes=tv3_nodes(L),click=mouse_check_button_pressed(mb_left) && global.talent_mouse_armed;
    if(keyboard_check_pressed(ord("R"))){if(talent_respec()){fg_sfx("spell_upgrade");feedback_toast_add("Talente zurueckgesetzt - Punkte erstattet",make_color_rgb(242,206,120));}}
    S.focus="";S.hover_el=-2;
    if(S.radial!="") {
        var n=tv3_find(L,S.radial);if(!is_struct(n)){S.radial="";return;}
        var els=tv3_radial_elements(),hit=false;S.focus=S.radial;
        for(var k=0;k<array_length(els);k++){var p=tv3_radial_pos(n,k,array_length(els));if(point_distance(_mx,_my,p.x,p.y)<=17){S.hover_el=els[k];hit=true;if(click && els[k]>=0){S.el=els[k];fg_sfx("ui_click");}}}
        var b=tv3_button_rect(L);
        if(click && point_in_rectangle(_mx,_my,b.x,b.y,b.x+b.w,b.y+b.h)){tv3_action(L);global.talent_mouse_armed=false;return;}
        if(keyboard_check_pressed(vk_escape) || (click && !hit && point_distance(_mx,_my,n.x,n.y)>n.r+4 && point_in_rectangle(_mx,_my,L.fx,L.fy,L.fx+L.fw,L.fy+L.fh))){S.radial="";fg_sfx("ui_back");}
        return;
    }
    for(var i=0;i<array_length(nodes);i++)if(point_distance(_mx,_my,nodes[i].x,nodes[i].y)<=nodes[i].r+4)S.focus=nodes[i].id;
    if(click && S.focus!="") {
        S.sel=S.focus;global.talent_mouse_armed=false;fg_sfx("ui_click");
        var n=tv3_find(L,S.focus);if(n.big && talent_big_reached(n.id)){S.radial=n.id;S.el=max(0,talent_big_active(n.id));}
        return;
    }
    var b=tv3_button_rect(L);
    if(click && point_in_rectangle(_mx,_my,b.x,b.y,b.x+b.w,b.y+b.h)){tv3_action(L);global.talent_mouse_armed=false;}
}
/// Button of the detail card: invest a point, or buy / switch the element version in the ring.
function tv3_action(_L) {
    var S=tv3_state(),nid=S.radial!="" ? S.radial : S.sel;if(nid=="")return;
    var n=tv3_find(_L,nid);if(!is_struct(n))return;
    if(n.big) {
        if(S.el<0)return;
        if(talent_big_owned(nid,S.el)){talent_big_set_active(nid,talent_big_active(nid)==S.el ? -1 : S.el);fg_sfx("ui_click");}
        else if(talent_big_buy(nid,S.el)){fg_sfx("spell_upgrade");feedback_toast_add(n.d.name+": "+element_name(S.el)+" erlernt",element_color(S.el,1));}
        else fg_sfx("ui_back");
        return;
    }
    if(talent_block_reason(nid)=="" && talent_invest(nid))fg_sfx("spell_upgrade");else fg_sfx("ui_back");
}

function talent_map_draw(_T) {
    var L=talent_menu_layout(),S=tv3_state(),nodes=tv3_nodes(L),t=current_time/1000;
    var cx=L.fx+L.fw/2,cy=L.fy+L.fh/2;
    mv3_card(L.fx,L.fy,L.fw,L.fh,true);
    // area labels in the corners
    var labels=[["Kampf",L.fx+18,L.fy+16],["Magie",L.fx+L.fw-150,L.fy+16],["Bewegung",L.fx+18,L.fy+L.fh-44],["Ueberleben",L.fx+L.fw-150,L.fy+L.fh-44]];
    for(var i=0;i<4;i++)mv3_button(labels[i][1],labels[i][2],132,26,labels[i][0],0,.85);
    // paths
    for(var i=0;i<array_length(nodes);i++) {
        var n=nodes[i],st=tv3_node_state(n),from=[];
        for(var k=0;k<array_length(n.d.req);k++){var q=tv3_find(L,n.d.req[k][0]);if(is_struct(q) && q.area==n.area)array_push(from,q);} // across areas the card names the requirement
        if(array_length(from)==0 && n.depth==0)array_push(from,{x:cx,y:cy});
        for(var k=0;k<array_length(from);k++){draw_set_color(st>=2 ? mv3_col("gold_light") : (st==1 ? mv3_col("gold") : make_color_rgb(70,72,84)));draw_line_width(from[k].x,from[k].y,n.x,n.y,st>=1 ? 3 : 2);}
    }
    // hero in the middle
    draw_set_color(mv3_col("gold"));draw_circle(cx,cy,30,false);draw_set_color(mv3_col("navy"));draw_circle(cx,cy,27,false);
    var spr=asset_get_index("spr_fg_"+player_actor(talent_class_key())+"_idle_down");
    if(sprite_exists(spr))draw_sprite_ext(spr,0,cx,cy+21,.5,.5,0,c_white,1); // 40 px figure inside the 27 px ring
    // orbs
    for(var i=0;i<array_length(nodes);i++) {
        var n=nodes[i],st=tv3_node_state(n),focus=S.focus==n.id || S.sel==n.id,col=n.big && talent_big_active(n.id)>=0 ? element_color(talent_big_active(n.id),1) : c_white;
        mv3_orb(n.x,n.y,n.r,st,col,tv3_icon(n.d),focus);
        if(!n.big && n.d.max>1){var rk=talent_rank(n.id);for(var p=0;p<n.d.max;p++){draw_set_color(p<rk ? mv3_col("gold_light") : make_color_rgb(70,72,84));draw_circle(n.x-(n.d.max-1)*4+p*8,n.y+n.r+7,2.2,false);}}
    }
    if(S.radial!="") {
        var n=tv3_find(L,S.radial);
        if(is_struct(n)) {
            draw_set_alpha(.62);draw_set_color(make_color_rgb(8,12,26));draw_rectangle(L.fx+4,L.fy+4,L.fx+L.fw-4,L.fy+L.fh-4,false);draw_set_alpha(1);
            mv3_orb(n.x,n.y,n.r+3,tv3_node_state(n),talent_big_active(n.id)>=0 ? element_color(talent_big_active(n.id),1) : c_white,tv3_icon(n.d),true);
            var els=tv3_radial_elements();
            for(var k=0;k<array_length(els);k++) {
                var p=tv3_radial_pos(n,k,array_length(els)),el=els[k],seen=el>=0 && element_state().seen[el];
                draw_set_color(mv3_col("gold"));draw_line_width(n.x,n.y,p.x,p.y,2);
                mv3_orb(p.x,p.y,15,seen ? 3 : 0,seen ? element_color(el,1) : c_white,-1,S.el==el || S.hover_el==el);
                if(!seen){mv3_text(p.x,p.y-8,"?",c_white,1.2,fa_center);}
                else{mv3_crystal(p.x,p.y,8,merge_color(element_color(el,1),c_white,.4));if(talent_big_owned(n.id,el)){draw_set_color(mv3_col("gold_light"));draw_circle(p.x,p.y,18,true);}}
            }
            mv3_rect(L.fx+L.fw/2-230,L.fy+L.fh-40,460,28,mv3_col("navy_dark"));mv3_line_rect(L.fx+L.fw/2-230,L.fy+L.fh-40,460,28,mv3_col("gold"));
            mv3_text(L.fx+L.fw/2,L.fy+L.fh-34,"Esc oder ausserhalb klicken, um die Auswahl zu schliessen.",mv3_col("ivory"),.85,fa_center);
        }
    }
    tv3_card_draw(L);
    // talent points along the bottom
    mv3_rect(L.px,L.py,L.pw,L.ph,mv3_col("ivory"));mv3_line_rect(L.px,L.py,L.pw,L.ph,mv3_col("gold"));
    mv3_text(L.px+18,L.py+10,"Talentpunkte",mv3_col("ink"),1);
    var pts=global.talent_points;for(var p=0;p<min(10,max(7,pts));p++){draw_set_color(p<pts ? mv3_col("blue") : make_color_rgb(200,192,170));draw_circle(L.px+150+p*18,L.py+19,6,false);draw_set_color(mv3_col("gold"));draw_circle(L.px+150+p*18,L.py+19,6,true);}
    if(pts>10)mv3_text(L.px+340,L.py+10,"+"+string(pts-10),mv3_col("ink"),1);
    mv3_text(L.px+L.pw-18,L.py+11,"Klick: auswaehlen   Knopf: freischalten   [R] zuruecksetzen",mv3_col("ink_soft"),.8,fa_right);
}
function tv3_card_draw(_L) {
    var S=tv3_state(),nid=S.radial!="" ? S.radial : (S.focus!="" ? S.focus : S.sel),x0=_L.cx,y0=_L.fy,w=_L.cw,h=_L.fh;
    mv3_card(x0,y0,w,h);
    var n=nid!="" ? tv3_find(_L,nid) : undefined;
    if(!is_struct(n)){mv3_text(x0+w/2,y0+h/2-20,"Fahre ueber einen Talent-Orb,\num ihn anzusehen.",mv3_col("ink_soft"),1,fa_center);return;}
    var d=n.d,el=n.big ? (S.hover_el>=0 ? S.hover_el : S.el) : -1,el_seen=el>=0 && element_state().seen[el];
    mv3_orb(x0+44,y0+44,24,n.big && el_seen ? 3 : 2,el_seen ? element_color(el,1) : c_white,tv3_icon(d),true);
    var title=n.big && el_seen ? d.name+": "+element_name(el) : d.name;
    mv3_rect(x0+80,y0+26,w-100,38,mv3_col("navy"));mv3_line_rect(x0+80,y0+26,w-100,38,mv3_col("gold"));
    mv3_text(x0+80+(w-100)/2,y0+36,title,mv3_col("ivory"),1.15,fa_center);
    var desc=n.big ? (el_seen ? weapon_element_def(el).desc : d.desc) : talent_effect_text(d,max(1,talent_rank(n.id)+(talent_rank(n.id)<d.max ? 1 : 0)));
    if(!n.big && d.max>1)desc+="\nRang "+string(talent_rank(n.id))+" / "+string(d.max);
    var need="";for(var k=0;k<array_length(d.req);k++){var rq=talent_find(d.req[k][0]);if(is_struct(rq) && talent_rank(rq.id)<d.req[k][1])need+=(need=="" ? "" : ", ")+rq.name+(d.req[k][1]>1 ? " (Rang "+string(d.req[k][1])+")" : "");}
    if(need!="")desc+="\nBraucht: "+need;
    draw_set_color(mv3_col("ink"));draw_text_ext_transformed(x0+20,y0+78,desc,18,(w-40)/.95,.95,.95,0);
    var ly=y0+78+min(80,string_height_ext(desc,18,(w-40)/.95)*.95)+10;
    draw_set_color(mv3_col("ink_soft"));draw_line(x0+20,ly,x0+w-20,ly);mv3_diamond(x0+w/2,ly,4,mv3_col("ink"));
    var ph=min(140,h-(ly-y0)-150);
    tv3_preview_draw(x0+20,ly+10,w-40,ph,n,el);
    // costs
    var by=ly+20+ph,bw=(w-52)/2;
    mv3_rect(x0+20,by,bw,74,make_color_rgb(246,240,224));mv3_line_rect(x0+20,by,bw,74,mv3_col("gold"));
    mv3_rect(x0+32+bw,by,bw,74,make_color_rgb(246,240,224));mv3_line_rect(x0+32+bw,by,bw,74,mv3_col("gold"));
    if(n.big) {
        var stock=el>=0 ? element_stock(el) : 0,cost=d.cost;
        mv3_ribbon(x0+26,by-10,bw-12,el_seen ? element_name(el)+"-Partikel" : "Partikel",20);
        mv3_crystal(x0+48,by+44,13,el_seen ? element_color(el,1) : make_color_rgb(150,150,156));
        mv3_text(x0+70,by+26,"Verfuegbar:",mv3_col("ink"),.85);mv3_text(x0+70,by+44,el_seen ? string(floor(stock)) : "-",mv3_col("ink"),1.2);
        mv3_ribbon(x0+38+bw,by-10,bw-12,"Kosten fuer "+(el_seen ? element_name(el) : "?"),20);
        if(el_seen && talent_big_owned(n.id,el))mv3_text(x0+44+bw,by+30,talent_big_active(n.id)==el ? "Aktiv" : "Erlernt",mv3_col("green"),1.1);
        else {
            mv3_text(x0+44+bw,by+20,"Kosten:  "+string(cost),mv3_col("ink"),.85);mv3_text(x0+44+bw,by+38,"Verfuegbar:  "+(el_seen ? string(floor(stock)) : "-"),mv3_col("ink"),.85);
            mv3_text(x0+44+bw,by+56,"Fehlend:  "+(el_seen ? string(max(0,ceil(cost-stock))) : "-"),mv3_col("red"),.85);
        }
    } else {
        var rk=talent_rank(n.id),pts=global.talent_points;
        mv3_ribbon(x0+26,by-10,bw-12,"Talentpunkte",20);
        draw_set_color(mv3_col("gold"));mv3_diamond(x0+48,by+44,13,mv3_col("gold"));mv3_diamond(x0+48,by+44,6,mv3_col("gold_light"));
        mv3_text(x0+70,by+26,"Verfuegbar:",mv3_col("ink"),.85);mv3_text(x0+70,by+44,string(pts),mv3_col("ink"),1.2);
        mv3_ribbon(x0+38+bw,by-10,bw-12,string_width("KOSTEN FUER "+string_upper(d.name))*.95<bw-48 ? "Kosten fuer "+d.name : "Kosten",20);
        if(rk>=d.max)mv3_text(x0+44+bw,by+30,"Voll ausgebaut",mv3_col("green"),1.05);
        else {mv3_text(x0+44+bw,by+20,"Kosten:  1",mv3_col("ink"),.85);mv3_text(x0+44+bw,by+38,"Verfuegbar:  "+string(pts),mv3_col("ink"),.85);mv3_text(x0+44+bw,by+56,"Fehlend:  "+string(max(0,1-pts)),mv3_col("red"),.85);}
    }
    // action
    var b=tv3_button_rect(_L),label,state,reason="";
    if(n.big) {
        if(S.radial==""){label=talent_big_reached(n.id) ? "Element waehlen" : "Gesperrt";state=talent_big_reached(n.id) ? 0 : 3;if(!talent_big_reached(n.id))reason="Erst Auto-Hit 4 freischalten";}
        else if(el<0){label="Element waehlen";state=3;}
        else if(talent_big_owned(n.id,el)){label=talent_big_active(n.id)==el ? "Ausschalten" : "Aktivieren";state=0;}
        else {reason=talent_big_block_reason(n.id,el);label="Element freischalten";state=reason=="" ? 2 : 3;}
    } else {
        reason=talent_block_reason(n.id);
        label=talent_rank(n.id)>=d.max ? "Erlernt" : (talent_rank(n.id)>0 ? "Rang erhoehen" : "Talent freischalten");
        state=reason=="" ? 2 : 3;
    }
    mv3_button(b.x,b.y,b.w,b.h,label,state);
    if(reason!="" && state==3)mv3_text(b.x+b.w,b.y-20,reason,mv3_col("red"),.75,fa_right);
}

// ---------------------------------------------------------------- looping preview
/// One endlessly looping scene of the effect, drawn with the game's own figures: the hero on the left, a slime on the
/// right. No step numbers, no storyboard tiles, no timeline (concept note of Codex).
function tv3_preview_draw(_x,_y,_w,_h,_n,_el) {
    if(_h<60)return;
    mv3_rect(_x,_y,_w,_h,make_color_rgb(24,42,34));
    draw_set_color(make_color_rgb(34,60,44));draw_rectangle(_x,_y+_h*.62,_x+_w,_y+_h,false);
    for(var g=0;g<14;g++){var gx=_x+((g*53+17) mod max(1,_w)),gy=_y+_h*.66+((g*29) mod max(1,round(_h*.3)));draw_set_color(make_color_rgb(54,92,58));draw_line(gx,gy,gx+2,gy-3);}
    var t=(current_time/1000) mod 2.4,actor=player_actor(talent_class_key()),feet=_y+_h-14,hx=_x+_w*.22,mx=_x+_w*.78,kind="stat",d=_n.d;
    if(_n.big)kind="element";else if(variable_struct_exists(d,"hit"))kind="hit";else kind=_n.area;
    var col=_el>=0 && element_state().seen[_el] ? element_color(_el,1) : make_color_rgb(250,220,140);
    // the slime
    var slime=asset_get_index("spr_fg_slime_idle"),hit_t=(t mod .6)>.32 && (t mod .6)<.44;
    if(sprite_exists(slime))draw_sprite_ext(slime,floor(t*6) mod sprite_get_number(slime),mx,feet,1,1,0,hit_t && kind!="move" && kind!="survive" ? make_color_rgb(255,190,180) : c_white,1);
    // the hero
    var act=kind=="move" ? "run" : ((kind=="survive") ? "idle" : "attack"),stage=1;
    if(kind=="hit")stage=clamp(floor(t/.6)+1,1,4);
    var hero_x=hx;if(kind=="move")hero_x=_x+_w*(.12+.5*((t mod 1.2)/1.2));
    var a=player_visual_asset(actor,act,"right",stage);
    if(sprite_exists(a.sprite)){var fr=act=="attack" ? floor((t mod .6)/.6*sprite_get_number(a.sprite)) : floor(t*8);draw_sprite_ext(a.sprite,fr mod sprite_get_number(a.sprite),round(hero_x),feet,a.mirror,1,0,c_white,1);}
    switch(kind) {
        case "hit": {
            var k=floor(t/.6)+1,p=(t mod .6)/.6,strong=k==d.hit || (k==4 && d.hit==4),big_r=strong ? 1 : .55;
            if(p>.3){var q=(p-.3)/.7,px=lerp(hx+20,mx-8,q),py=feet-36;draw_set_alpha(1-q*.4);draw_set_color(strong ? col : make_color_rgb(200,200,210));
                if(actor=="swordsman"){draw_set_alpha(1-q);draw_circle(hx+24,feet-30,(strong && k>=3 ? 34 : 22)*big_r+q*8,true);draw_circle(hx+24,feet-30,(strong && k>=3 ? 33 : 21)*big_r+q*8,true);}
                else draw_circle(px,py,(strong ? 6 : 3)+(strong && k==4 ? 4 : 0),false);
                draw_set_alpha(1);}
            break;
        }
        case "element": {
            var p=(t mod 1.2)/1.2;
            if(p<.55){var px=lerp(hx+20,mx-6,p/.55);draw_set_color(col);draw_circle(px,feet-34,6,false);draw_set_color(c_white);draw_circle(px,feet-34,2,false);}
            else {var q=(p-.55)/.45;draw_set_alpha(1-q);draw_set_color(col);draw_circle(mx,feet-20,10+q*26,false);draw_set_alpha(1);
                for(var s=0;s<8;s++){var ang=s*45+q*40;draw_set_color(merge_color(col,c_white,.4));draw_point(mx+lengthdir_x(12+q*30,ang),feet-20+lengthdir_y(12+q*20,ang));}}
            break;
        }
        case "magic": {var p=(t mod 1.2)/1.2;draw_set_alpha(.8*(1-p));draw_set_color(make_color_rgb(170,120,255));draw_ellipse(mx-30-p*10,feet-8-p*4,mx+30+p*10,feet+6+p*4,true);draw_ellipse(mx-20,feet-5,mx+20,feet+3,true);draw_set_alpha(1);break;}
        case "move": {for(var g=1;g<=3;g++){var gx=hero_x-g*14;if(sprite_exists(a.sprite)){gpu_set_fog(true,make_color_rgb(150,205,255),0,0);draw_sprite_ext(a.sprite,0,round(gx),feet,a.mirror,1,0,c_white,.35/g);gpu_set_fog(false,c_white,0,0);}}break;}
        case "survive": {var p=(t mod 1.2)/1.2;draw_set_alpha(.25+.25*sin(t*5));draw_set_color(make_color_rgb(120,190,255));draw_circle(hx,feet-38,34,false);draw_set_alpha(1);
            draw_set_color(make_color_rgb(110,220,120));var py=feet-60-p*24;draw_rectangle(hx+16,py-6,hx+18,py+6,false);draw_rectangle(hx+11,py-1,hx+23,py+1,false);break;}
        default: {var p=(t mod .6)/.6;if(p>.3){var q=(p-.3)/.7;draw_set_color(make_color_rgb(250,220,140));draw_set_alpha(1-q);draw_circle(mx,feet-22,6+q*14,true);draw_set_alpha(1);}}
    }
    mv3_line_rect(_x,_y,_w,_h,mv3_col("gold"));mv3_line_rect(_x+1,_y+1,_w-2,_h-2,mv3_col("gold_light"));
    draw_set_alpha(1);draw_set_color(c_white);
}
