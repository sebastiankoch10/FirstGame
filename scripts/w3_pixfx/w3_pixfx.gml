/// Pixel effects of the 3D worlds (scripts/world3d): flames on the light carriers, rings on the water at the
/// feet and the banks of the mist at the edge of the closing level. The forms are the sheets of Codex (05.12.2026,
/// FirstGame_ArtPack/vfx/stil_2026-12/welt_level2; tests/tools/vfx/import_techniques.py world_plan writes them as
/// spr_tech_w3_<flamme|ringe|nebel>_<f|k|n>, frames row * 8 + column, one stored pixel = one world unit). This script
/// only places, times and colours them (ramps of scripts/style_colors: fire, the matters "water" and "mist").
///   flames  stand upright at the flame points of the kit (light markers of the pieces), in the depth order of the
///           figures and behind pillars; the calm loop, a flare every few seconds, the small loop for candles and lantern
///   rings   lie flat on the water surface and are projected by the camera; none on the dry floor of the hall
///   mist    banks stand at the water line along and beyond the edge of the zone; where the edge runs over one it builds up
/// Visual random numbers only (vfx_random, vfx_hash): the run stays the same with and without them.
#macro W3_RING_MAX 40
#macro W3_VEIL_CELL 210

/// w3_room_start: flame points of the kit sorted from north to south (the order figures are drawn in), no rings yet.
function w3_pix_start() {
    var W=global.w3,F=[],src=is_struct(W.kit) ? W.kit.flames : [];
    for(var i=0;i<array_length(src);i++) {
        var s=src[i]; // [kind (0 bowl, 1 candle, 2 lantern), x, y, height of the light marker]; the marker of a bowl floats a little above its rim
        array_push(F,{kind:s[0],x:s[1],y:s[2],z:-(s[3]-(s[0]==0 ? 4 : 0)),t0:-vfx_random(1),flare:-1,next:vfx_random_range(3,12)});
    }
    array_sort(F,function(_a,_b){return sign(_a.y-_b.y);});
    W.pix={flames:F,rings:[],step_t:0,tick:0,air:false,slide:false,still:0,foot:1,lx:0,ly:0};
}
/// A ring on the water at a ground point. _row: 0 step, 2 splash, 3 heavy step of a boss (row 1, the loop of standing,
/// is drawn under the hero directly).
function w3_pix_ring(_x,_y,_row,_alpha=1) {
    static D=[.5,.8,.7,.85],C=[6,8,8,8],RR=[22,18,51,102]; // RR: reach of the drawn ring per row, in units
    if(!w3_water_round(_x,_y,RR[_row]))return; // a dry world, the dry hall of the sunken temple, dry ground off the water map, the rim of a pool
    var R=global.w3.pix.rings;if(array_length(R)>=W3_RING_MAX)array_delete(R,0,1);
    array_push(R,{x:_x,y:_y,row:_row,age:0,dur:D[_row],cols:C[_row],a:_alpha});
}
/// w3_step: flames flare, rings run out; steps of the hero, a splash when he lands or begins a slide or a dodge, a few
/// steps of the horde per tick (a budget, not one per enemy), heavy steps of bosses, a splash where an enemy falls.
function w3_pix_step(_dt) {
    var W=global.w3,P=W.pix,t=W.time,F=P.flames,vr=W.vr;
    for(var i=0;i<array_length(F);i++) {
        var f=F[i];if(f.kind!=0)continue;
        if(f.flare>=0){if(t-f.flare>=.8){f.flare=-1;f.t0=t-1/9;f.next=t+vfx_random_range(7,12);}} // the flare ends in the first picture of the calm flame
        else if(t>=f.next && (floor((t-f.t0)*9) mod 8)==0)f.flare=t;
    }
    var R=P.rings;for(var i=array_length(R)-1;i>=0;i--){R[i].age+=_dt;if(R[i].age>=R[i].dur)array_delete(R,i,1);}
    var pl=instance_find(ObjectPlayer,0);
    if(pl!=noone && pl.hp>0) {
        var air=pl.motion_state!=player_motion_state.grounded && pl.motion_state!=player_motion_state.sliding,sl=pl.motion_state==player_motion_state.sliding || pl.dodge_timer>0;
        var mv=point_distance(pl.x,pl.y,P.lx,P.ly),dir=point_direction(P.lx,P.ly,pl.x,pl.y);P.lx=pl.x;P.ly=pl.y;
        if(P.air && !air)w3_pix_ring(pl.x,pl.y,2);
        else if(!P.slide && sl && !air)w3_pix_ring(pl.x,pl.y,2,.8);
        P.air=air;P.slide=sl;
        if(air || mv>.4)P.still=0;else P.still+=_dt;
        if(!air && mv>.4 && mv<60) {
            P.step_t-=_dt*(sl ? 2.2 : 1);
            if(P.step_t<=0){P.step_t=.26;P.foot=-P.foot;w3_pix_ring(pl.x+lengthdir_x(4*P.foot,dir+90),pl.y+lengthdir_y(3*P.foot,dir+90),0);}
        }
    } else P.still=0;
    P.tick-=_dt;
    if(P.tick<=0) {
        P.tick=.09;
        var n=instance_number(ObjectMonster);
        repeat(min(3,n)) {
            var e=instance_find(ObjectMonster,floor(vfx_random(n)));
            if(e!=noone && e.hp>0 && (e.x!=e.xprevious || e.y!=e.yprevious) && e.x>vr[0] && e.x<vr[2] && e.y>vr[1] && e.y<vr[3])w3_pix_ring(e.x,e.y,0,.85);
        }
    }
    with(ObjectBossMonster)if(hp>0 && (x!=xprevious || y!=yprevious)) {
        if(!variable_instance_exists(id,"w3_wade"))w3_wade=0;
        w3_wade-=_dt;if(w3_wade<=0){w3_wade=.55;w3_pix_ring(x,y,3,.9);}
    }
    var left=4;
    with(ObjectSkeletonRemains)if(!variable_instance_exists(id,"w3_wet")) {
        w3_wet=true;
        if(left>0 && x>vr[0] && x<vr[2] && y>vr[1] && y<vr[3]){left--;w3_pix_ring(x,y,2,.75);}
    }
}
/// w3_draw_instances, after the ground shadows and before any figure: the rings on the water, then the banks of the mist.
function w3_pix_under() {
    var W=global.w3,P=W.pix,R=P.rings,n=array_length(R),pl=instance_find(ObjectPlayer,0);
    var stand=pl!=noone && P.still>.35 && pl.hp>0 && w3_water_round(pl.x,pl.y,18);
    if(n>0 || stand) {
        var m=array_create(16,0);m[0]=1;m[5]=1;m[15]=1;m[14]=-W.water-.3;matrix_set(matrix_world,m); // flat, a hair above the surface
        var on=style_ramp_any("water");
        for(var l=0;l<2;l++) {
            var spr=tech_sprite("w3_ringe",l==0 ? "k" : "n");if(spr<0)continue;
            for(var i=0;i<n;i++){var r=R[i],k=r.age/r.dur;draw_sprite_ext(spr,r.row*8+min(r.cols-1,floor(k*r.cols)),r.x,r.y,1,1,0,c_white,r.a*(1-k*k*.6));}
            if(stand)draw_sprite_ext(spr,8+(floor(W.time*8) mod 8),pl.x,pl.y,1,1,0,c_white,.9*min(1,(P.still-.35)*3));
        }
        style_ramp_end(on);
    }
    w3_pix_mist(0);
}
/// One flame with its three layers, upright at its flame point (w3_draw_instances draws it between the figures north
/// and south of it; the depth of walls and pillars hides it like a figure).
function w3_pix_flame(_f) {
    var W=global.w3,vr=W.vr;if(_f.x<vr[0]-80 || _f.x>vr[2]+80 || _f.y<vr[1]-80 || _f.y>vr[3]+220)return;
    var t=W.time,fr;
    if(_f.kind!=0)fr=16+(floor((t-_f.t0)*8) mod 6);
    else if(_f.flare>=0)fr=8+min(7,floor((t-_f.flare)*10));
    else fr=floor((t-_f.t0)*9) mod 8;
    var on=style_ramp_any(1,0);
    w3_up(_f.x,_f.y,true,_f.z);
    for(var l=0;l<3;l++){var spr=tech_sprite("w3_flamme",string_char_at("fkn",l+1));if(spr>=0)draw_sprite(spr,fr,_f.x,_f.y);}
    style_ramp_end(on);
}
/// Banks of the mist on a fixed grid of the level, two per cell at most, each with its own form, phase and side. A bank
/// stands only near the edge of the zone and beyond it (deep in the mist the haze of the world covers everything,
/// sh_w3_world): where the edge has just run over its place it builds up (row 3 of the sheet), behind it one of the
/// three loops plays. A loop grows and thins out again, so each bank fades in and out with its own loop and the cell
/// never jumps. _pass 0: far and core layer (w3_pix_under, behind the figures), 1: the near wisps (Draw End, in front).
function w3_pix_mist(_pass) {
    var W=global.w3,Z=W.zone;if(Z[3]<=.01)return;
    var vr=W.vr,c=W3_VEIL_CELL,c0=floor((vr[0]-150)/c),c1=floor((vr[2]+150)/c),r0=floor((vr[1]-80)/c),r1=floor((vr[3]+280)/c),t=W.time;
    var on=style_ramp_any("mist"),n=_pass==0 ? 2 : 1;
    gpu_set_ztestenable(true);
    for(var l=0;l<n;l++) {
        var spr=tech_sprite("w3_nebel",_pass==0 ? (l==0 ? "f" : "k") : "n");if(spr<0)continue;
        var base=_pass==0 ? (l==0 ? .5 : .8) : .85;
        for(var r=r0;r<=r1;r++)for(var q=c0;q<=c1;q++)for(var v=0;v<2;v++) {
            var h1=vfx_hash(q*3+v*17,r*5+1)*.5+.5,h2=vfx_hash(q*7+3,r*11+v*29)*.5+.5,h3=vfx_hash(q*13+v,r*17+7)*.5+.5;
            if(v==1 && h3<.45)continue;
            var x0=(q+h1)*c,y0=(r+h2)*c,d=point_distance(x0,y0,Z[0],Z[1])-Z[2];
            if(d<-50)continue;
            var deep=base*Z[3]*lerp(1,.5,clamp((d-300)/220,0,1)),sx=h2>.5 ? 1 : -1; // deep in the mist the banks stay, thinner
            w3_up(x0,y0);
            if(d<60)draw_sprite_ext(spr,24+clamp(floor((d+50)/110*6),0,5),x0,y0,sx,1,0,c_white,deep*(1-clamp((d-30)/30,0,1)));
            if(d>30){var p=frac(t*.085+h1+v*.5),a=clamp(p*5,0,1)*clamp((1-p)*4,0,1)*clamp((d-30)/60,0,1);
                if(a>.02)draw_sprite_ext(spr,(floor(h3*3) mod 3)*8+floor(p*8),x0,y0,sx,1,0,c_white,deep*a);}
        }
    }
    gpu_set_ztestenable(_pass==0);
    style_ramp_end(on);w3_ground();
}
/// A flame added while the level runs (fire bowls and candles of the places, w3_place_fire); the list stays sorted by y.
function w3_pix_flame_add(_kind,_x,_y,_h) {
    var P=global.w3.pix;if(!is_struct(P))return;
    array_push(P.flames,{kind:_kind,x:_x,y:_y,z:-(_h-(_kind==0 ? 4 : 0)),t0:global.w3.time-vfx_random(1),flare:-1,next:global.w3.time+vfx_random_range(7,12)});
    array_sort(P.flames,function(_a,_b){return sign(_a.y-_b.y);});
}
/// ObjectController Draw End, before the light: the near wisps of the mist lie over the figures and take the light.
function w3_pix_over() {w3_pix_mist(1);}
