/// The dragon's attacks as real 3D bodies (Boss-Design E2a, user 10.12.2026; built 11.12.2026 from the concepts of
/// Codex chosen that evening: FirstGame_ArtPack/bosses/dragon_3d_concepts_2026-12-10/). Damage, hit shapes, times and
/// the course of the fight stay as they are: every body is read each frame from the running hazard (global.bv2_hazards,
/// on the dragon's clock v2_clock), its shot (global.hostile_bullets) or its cage, so what burns is what is shown.
/// Each attack has three stages as on the boards: a pale, smaller precursor of the same matter (no marking on the
/// floor, Boss-Design B2), the strong body, and a collapse that drifts away after the hazard ended (dragon3d_frame
/// keeps the finished hazards for that). Bodies come from the basic techniques of scripts/boss3d (streams with core and
/// sheath, waves, whirls, eruptions, projectile bodies, shards); differences come from shape, motion and composition.
/// The old 2D looks of an attack drawn here are skipped (dragon3d_owns in scripts/hazard_looks).

/// The dragon whose bodies are drawn (one at a time).
function dragon3d_owner() {
    with(ObjectBossMonster)if(variable_instance_exists(id,"dragon_enabled") && dragon_enabled && !variable_instance_exists(id,"hyd"))return id;
    return noone;
}
function dragon3d_state() {
    if(!variable_global_exists("d3") || !is_struct(global.d3))global.d3={seen:[],fx:[],owner:noone,storm:0,sid:0};
    return global.d3;
}
/// Hazard kinds drawn as 3D bodies here (their 2D looks and impact particles are skipped).
function dragon3d_kinds() {
    static K={dragon_beam:.7,dragon_beam_line:.7,dragon_arc:.8,dragon_cone:.8,dragon_slam:.7,dragon_dive:.8,dragon_fire_ring:.6,dragon_vortex:.6,
        dragon_magma:1.6,dragon_twister:.5,dragon_meteor:1.4,dragon_meteor_ring:.6,dragon_meteor_cell:.1,dragon_burn_cell:.6,
        dragon_bite:.6,dragon_tail:.6}; // kind: seconds of its collapse
    return K;
}
/// Is this hazard shown as a 3D body (so its 2D look, its pixel particles and its painted impact are skipped)? True in
/// every 3D level, also in the step (ignition), not only while the pixel layer is drawn.
function dragon3d_owns(_h) {return w3_on() && is_struct(_h) && is_string(_h.kind) && variable_struct_exists(dragon3d_kinds(),_h.kind);}
/// Once per frame (b3d_present): hazards of the dragon that ended after their hit leave a collapsing body behind.
function dragon3d_frame() {
    var D=dragon3d_state(),b=dragon3d_owner();
    if(b!=D.owner){D.seen=[];D.fx=[];D.owner=b;D.storm=0;}
    if(b==noone)return;
    // Himmelsbrand (board 16, variant C): while the dragon flies out of reach every body of the field boils and pulses
    var air=variable_instance_exists(b,"ult") && is_struct(b.ult) && b.ult.air;D.storm=clamp(D.storm+(air ? 1 : -1)*delta_time/1000000/1.2,0,1);
    var now=[],L=global.bv2_hazards,KD=dragon3d_kinds(),t=b.v2_clock;
    for(var i=0;i<array_length(L);i++){var h=L[i];if(h.owner==b && variable_struct_exists(KD,h.kind))array_push(now,h);}
    // the collapse starts where the hit window ended (a hazard stays listed 0.35 s longer, dragon3d_draw runs it on)
    for(var i=0;i<array_length(D.seen);i++){var h=D.seen[i];if(h.activated && array_get_index(now,h)<0){var t0=t-max(0,h.age-h.warning-h.active);array_push(D.fx,{h:h,t0:t0,te:t0+KD[$ h.kind]});}}
    D.seen=now;
    for(var i=array_length(D.fx)-1;i>=0;i--)if(t>D.fx[i].te || t<D.fx[i].t0-1)array_delete(D.fx,i,1);
}
/// Colours: the fire ramp of the style rules (Techniken & Farben 4) for the hot core, a darker one for the sheath.
function dragon3d_ramps() {
    static R=undefined;
    if(is_undefined(R)){var f=style_ramp(1,0);R={fire:f,sheath:[f[1],f[2],f[3],make_color_rgb(42,16,10)],pale:[f[1],f[2],merge_color(f[3],make_color_rgb(70,52,44),.4),make_color_rgb(40,30,28)],
        smoke:make_color_rgb(62,54,50),ember:f[1],dust:make_color_rgb(150,128,98),dust_lit:make_color_rgb(96,84,68),earth:make_color_rgb(104,78,54),earth_dark:make_color_rgb(66,50,36),
        crust:make_color_rgb(58,40,34),air:make_color_rgb(200,242,236),air_hi:make_color_rgb(130,225,211)};
        // bands lying on the floor (rings, whirls): their coolest parts are ember red, not black (visual-qa 11.12.: black bars)
        R.bed=[f[1],f[2],f[3],make_color_rgb(124,36,14)];R.pale_bed=[f[1],f[2],merge_color(f[3],make_color_rgb(70,52,44),.4),make_color_rgb(112,72,54)];
        R.wind=[make_color_rgb(240,255,252),R.air,R.air_hi,make_color_rgb(34,92,96)];
        var v=style_ramp(4,1);R.void=v;R.void_sheath=[v[1],v[2],v[3],make_color_rgb(20,8,30)];R.void_core=make_color_rgb(26,12,40);}
    return R;
}
/// Every body of the dragon in one pass (b3d_present / b3d_depth): 0 depth, 1 solid, 2 blended, 3 added.
function dragon3d_draw(_K,_pass) {
    var b=dragon3d_owner();if(b==noone)return;
    _K.time=b.v2_clock;
    var st=dragon3d_state().storm;_K.turb=1+.7*st;_K.pulse=1+.22*st*sin(_K.time*11); // Himmelsbrand: turbulent, pulsing
    var L=global.bv2_hazards,n=array_length(L),D=dragon3d_state();
    var KD=dragon3d_kinds();
    for(var i=0;i<n;i++){var h=L[i];if(h.owner!=b || !variable_struct_exists(KD,h.kind))continue;var e=h.age-h.warning-h.active; // past its hit window: already collapsing
        dragon3d_body(_K,_pass,b,h,e>0 && h.activated ? min(1,e/KD[$ h.kind]) : -1);}
    for(var i=0;i<array_length(D.fx);i++){var F=D.fx[i];dragon3d_body(_K,_pass,b,F.h,clamp((b.v2_clock-F.t0)/max(.01,F.te-F.t0),0,1));}
    dragon3d_mouth(_K,_pass,b);
    dragon3d_shots(_K,_pass,b);
    var A=dult_arena();if(is_struct(A) && A.owner==b)dragon3d_cage(_K,_pass,b,A);
}
/// One hazard: _q < 0 while it runs, 0..1 through its collapse after it ended.
function dragon3d_body(_K,_pass,_b,_h,_q) {
    switch(_h.kind) {
        case "dragon_beam":case "dragon_beam_line":dragon3d_beam(_K,_pass,_b,_h,_q);break;
        case "dragon_arc":dragon3d_arc(_K,_pass,_b,_h,_q);break;
        case "dragon_cone":dragon3d_cone(_K,_pass,_b,_h,_q);break;
        case "dragon_slam":dragon3d_slam(_K,_pass,_b,_h,_q);break;
        case "dragon_dive":dragon3d_dive(_K,_pass,_b,_h,_q);break;
        case "dragon_fire_ring":dragon3d_fire_ring(_K,_pass,_b,_h,_q);break;
        case "dragon_vortex":dragon3d_vortex(_K,_pass,_b,_h,_q);break;
        case "dragon_magma":dragon3d_magma(_K,_pass,_b,_h,_q);break;
        case "dragon_twister":dragon3d_twister(_K,_pass,_b,_h,_q);break;
        case "dragon_meteor":dragon3d_meteor(_K,_pass,_b,_h,_q);break;
        case "dragon_meteor_ring":dragon3d_meteor_ring(_K,_pass,_b,_h,_q);break;
        case "dragon_meteor_cell":dragon3d_meteor_cell(_K,_pass,_b,_h,_q);break;
        case "dragon_burn_cell":dragon3d_burn_cell(_K,_pass,_b,_h,_q);break;
        case "dragon_bite":dragon3d_bite(_K,_pass,_b,_h,_q);break;
        case "dragon_tail":dragon3d_tail(_K,_pass,_b,_h,_q);break;
    }
}

// ---------------- Helpers ----------------
function dragon3d_ease(_x) {var k=clamp(_x,0,1);return k*k*(3-2*k);}
/// The ball mesh for a body of radius _r: big ones (bursts, clouds) take the fine one, so their outline shows no facets.
function dragon3d_ball(_K,_r) {return _r>11 ? _K.ball_hi : _K.ball;}
/// The mouth of the dragon in the world: the origin of a breath on the dragon's picture (b3d_fig).
function dragon3d_mouth_at(_b,_x,_y) {return b3d_fig(_b.x,_b.y,_x,_y);}
/// Point of a breath at distance _d along its line on the floor (origin _gx,_gy, angle _ang): it leaves the mouth _P0
/// and sinks to the height _hb over the floor within its first 150 units.
function dragon3d_path(_P0,_gx,_gy,_ang,_d,_hb) {
    var c=dcos(_ang),s=-dsin(_ang),gx=_gx+c*_d,gy=_gy+s*_d,k=dragon3d_ease(_d/150);
    return [lerp(_P0[0]+c*_d,gx,k),lerp(_P0[1]+s*_d,gy,k),lerp(_P0[2],w3_floor_z(gx,gy)-_hb,k)];
}
/// A stream along a breath line from _d0 to _d1 in _n pieces: radius _r across, _rv up.
function dragon3d_stream(_K,_P0,_gx,_gy,_ang,_d0,_d1,_n,_hb,_r,_rv,_mode,_col,_a,_heat,_soft,_fade,_roil,_roll,_seed) {
    var p=dragon3d_path(_P0,_gx,_gy,_ang,_d0,_hb);
    for(var j=1;j<=_n;j++){var d=lerp(_d0,_d1,j/_n),q=dragon3d_path(_P0,_gx,_gy,_ang,d,_hb);
        b3d_put(_K,_K.stream,b3d_seg(p[0],p[1],p[2],q[0],q[1],q[2],_r,_rv),_mode,_col,_a,_heat,_soft,j==_n ? _fade : 0,0,_roil,_roll,_seed+j*7);p=q;}
}

// ---------------- Fire beam (board 01, variant C: a pulsing stream with densities rolling forward) ----------------
/// Precursor: a thin, pale stream that reaches out along the aim. Hit: a dense core in a ragged sheath, thickenings roll
/// from the mouth to the end and the whole stream pulses. Collapse: it breaks into smoke and embers along the line.
function dragon3d_beam(_K,_pass,_b,_h,_q) {
    if(_pass==0 || _pass==1)return;
    var g=_h.g,R=dragon3d_ramps(),len=min(g.radius,variable_instance_exists(_b,"dragon_beam_length") ? _b.dragon_beam_length : 1300),P0=dragon3d_mouth_at(_b,g.x,g.y);
    var w=max(30,g.width),hb=20,a=_h.age-_h.warning,seed=round(g.x*.31+g.y*.17) mod 97;
    if(_q>=0) { // collapse: the stream breaks into smoke that drifts up and spreads, embers rise out of it
        if(_pass==2){b3d_ramp(_K,R.sheath);dragon3d_stream(_K,P0,g.x,g.y,g.angle,0,len,4,hb+14*_q,w*(.5+.5*_q),w*(.35+.3*_q),2,R.smoke,.55*(1-_q),.5,.7,.1,6,0,seed);}
        else {b3d_ramp(_K,R.fire);for(var j=0;j<10;j++){var d=len*(j+.5)/10+20*vfx_hash(j,seed),p=dragon3d_path(P0,g.x,g.y,g.angle,d,hb+40*_q*(.6+.4*abs(vfx_hash(j,seed+3)))),rr=3.2*(1-_q);
            b3d_put(_K,_K.ball,b3d_m(p[0]+vfx_hash(j,seed+5)*w*.5,p[1],p[2],rr,0,0,0,rr,0,0,0,rr),1,c_white,1-_q,1.1,.2,0,0,0,0,seed+j);}}
        return;
    }
    if(a<0) { // precursor: shown during the last 1.2 s of the warning (later passes of a sweep wait longer)
        var pr=clamp(1-(-a)/min(1.2,_h.warning),0,1);if(pr<=0 || _pass!=2)return;
        b3d_ramp(_K,R.pale);
        dragon3d_stream(_K,P0,g.x,g.y,g.angle,0,len*min(1,.15+pr*1.4),5,hb,3+5*pr,3+5*pr,1,c_white,.28+.4*pr,.55+.25*pr,.6,.25,1.5,9,seed);
        return;
    }
    var kin=clamp(a/.06,0,1)*clamp((_h.active-a)/.15,0,1),pulse=1+.14*sin(_K.time*15+seed);if(kin<=0)return;
    if(_pass==2){b3d_ramp(_K,R.sheath);dragon3d_stream(_K,P0,g.x,g.y,g.angle,0,len,5,hb,w*.56*kin*pulse,w*.42*kin*pulse,1,c_white,.9,.8,.7,.06,6,16,seed);return;}
    b3d_ramp(_K,R.fire);
    dragon3d_stream(_K,P0,g.x,g.y,g.angle,0,len,5,hb,w*.27*kin*pulse,w*.24*kin*pulse,1,c_white,1,1.15,.4,.05,3,22,seed+3);
    // thickenings rolling forward from the mouth
    var nb=max(3,floor(len/150)),c=dcos(g.angle),s=-dsin(g.angle);
    for(var j=0;j<nb;j++){var ph=frac(_K.time*.85+j/nb),d=ph*len,p=dragon3d_path(P0,g.x,g.y,g.angle,d,hb),rr=w*(.36+.14*abs(vfx_hash(j,seed)))*kin*min(1,ph*6)*(1-ph*.25);
        b3d_put(_K,dragon3d_ball(_K,rr),b3d_m(p[0],p[1],p[2],c*rr*1.5,s*rr*1.5,0,-s*rr,c*rr,0,0,0,rr*.8),1,c_white,.95,1.1,.45,0,0,3,0,seed+j*11);}
    b3d_put(_K,dragon3d_ball(_K,w*.34),b3d_m(P0[0],P0[1],P0[2],w*.34*kin,0,0,0,w*.34*kin,0,0,0,w*.34*kin),1,c_white,1,1.2,.4,0,0,3,0,seed+5); // muzzle
}

// ---------------- Fire arc (board 02, variant C: a dense stream low over the floor, its front curls up) ----------------
/// Precursor: a soft fan of smoke lit from inside fills the fan, low pale tongues at its rim. Hit: the stream shoots out
/// to the rim within a moment, a dense low sheet of fire with a wall at its front that rolls over outward. Collapse: the
/// front sinks, the sheet turns to smoke.
function dragon3d_arc(_K,_pass,_b,_h,_q) {
    if(_pass==0 || _pass==1)return;
    var g=_h.g,R=dragon3d_ramps(),fz=w3_floor_z(g.x,g.y),a=_h.age-_h.warning,seed=round(g.x*.23+g.y*.41) mod 97,sec=b3d_sector(_K,g.span);
    var rf,al,heat,hi;
    if(_q>=0){rf=g.radius;al=1-_q;heat=.75*(1-_q*.6);hi=1-_q;}
    else if(a<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1);rf=g.radius*(.6+.4*dragon3d_ease(pr));al=.3+.35*pr;heat=.5;hi=pr;}
    else {rf=g.radius*min(1,a/.12);al=clamp((_h.active-a)/.12+.4,0,1);heat=.9;hi=1;}
    if(rf<4)return;
    if(_q<0 && a<0) { // precursor (board 02 C): a soft fan of smoke lit from inside fills the fan, low pale tongues at its rim
        if(_pass==2)b3d_put(_K,sec,b3d_flat(g.x,g.y,fz-3,rf,g.angle),2,R.smoke,al,.55,.3,0,0,4,0,seed,R.fire[2],.35);
        if(_pass==3) {
            b3d_ramp(_K,R.pale);var nf=max(8,round(g.span/8));
            for(var j=0;j<nf;j++){var ang=g.angle-g.span*.5+g.span*(j+.5)/nf+vfx_hash(j,seed)*2,px=g.x+lengthdir_x(rf,ang),py=g.y+lengthdir_y(rf,ang),hh=(5+9*abs(vfx_hash(j,seed+4)))*(1+.25*sin(_K.time*7+j));
                b3d_put(_K,_K.column,b3d_up(px,py,w3_floor_z(px,py)-1,6,6,hh,0),1,c_white,.35+.3*hi,.55,.4,0,1,3,0,seed+j*5);}
        }
        return;
    }
    if(_pass==2) {
        if(_q>=0){b3d_put(_K,sec,b3d_flat(g.x,g.y,fz-4-10*_q,rf,g.angle),2,R.smoke,.5*al,.6,.3,0,0,4,0,seed);}
        else {b3d_ramp(_K,R.sheath);b3d_put(_K,sec,b3d_flat(g.x,g.y,fz-3,rf,g.angle),1,c_white,al,heat*.8,.3,0,0,5,0,seed,c_black,0,dragon3d_sc(g.radius,9));}
    } else if(_q<0 && a>=0) {
        b3d_ramp(_K,R.fire);b3d_put(_K,sec,b3d_flat(g.x,g.y,fz-6,rf*.96,g.angle),1,c_white,.7*al,heat,.3,0,0,4,0,seed+3);
    }
    // the front: one wall of fire along the rim of the fan that rolls over outward like a breaking wave (b3d_curl; the
    // crest leans out by half its height), its streaks roll up and over; it sinks while the sheet dies down
    if(_pass==3 || (_pass==2 && _q<0)) {
        var hh=(_q>=0 ? 44*(1-_q) : 44)*(.55+.45*hi)*(1+.08*sin(_K.time*9+seed)),cu=b3d_curl(_K,g.span),sc=dragon3d_sc(2*pi*rf*g.span/360,8);
        if(hh>=3) {
            if(_pass==2){b3d_ramp(_K,R.sheath);b3d_put(_K,cu,b3d_up(g.x,g.y,fz+1,rf*.985,rf*.985,hh*1.12,g.angle),1,c_white,.85*al,.8,.35,-.3,1,5,0,seed,c_black,0,sc,0,hh*.6/max(1,rf));}
            else {b3d_ramp(_K,R.fire);b3d_put(_K,cu,b3d_up(g.x,g.y,fz+1,rf*.97,rf*.97,hh*.9,g.angle),1,c_white,.9*al,heat,.35,-.4,1,4,0,seed+3,c_black,0,sc,0,hh*.5/max(1,rf));}
        }
    }
}

// ---------------- Split breath (board 13, variant B: three cones of wound streams) ----------------
/// Precursor (last 1.3 s): two thin pale strands reach along the coming cone. Hit: three strands wind round the axis of
/// the cone, low over the floor, and widen with it; a faint sheath fills the cone, so the whole sector reads as fire.
function dragon3d_cone(_K,_pass,_b,_h,_q) {
    if(_pass==0 || _pass==1)return;
    var g=_h.g,R=dragon3d_ramps(),a=_h.age-_h.warning,P0=dragon3d_mouth_at(_b,g.x,g.y),seed=round(g.angle*3.1) mod 97,hw=dtan(g.span*.5),len=g.radius;
    if(_q>=0){if(_pass!=2)return;b3d_put(_K,_K.cone,dragon3d_cone_m(g,P0,len,hw,22*(1+_q)),2,R.smoke,.45*(1-_q),.5,.6,0,0,5,0,seed);return;}
    if(a<0) {
        var pr=clamp(_h.age/max(.1,_h.warning),0,1);if(_pass!=2)return;
        b3d_ramp(_K,R.pale);b3d_put(_K,_K.cone,dragon3d_cone_m(g,P0,len*(.4+.6*pr),hw,10),1,c_white,.12+.2*pr,.45,.7,.15,0,4,8,seed);
        for(var k=-1;k<=1;k+=2)dragon3d_stream(_K,P0,g.x,g.y,g.angle+k*g.span*(.46+.02*sin(_K.time*3+k)),0,len*(.4+.6*pr),5,10,2.5+3*pr,2.5+3*pr,1,c_white,.25+.35*pr,.55,.6,.2,1.5,0,seed+k);
        return;
    }
    var kin=clamp(a/.1,0,1)*clamp((_h.active-a)/.2,0,1);if(kin<=0)return;
    if(_pass==2){b3d_ramp(_K,R.sheath);b3d_put(_K,_K.cone,dragon3d_cone_m(g,P0,len*kin,hw,22),1,c_white,.8*kin,.8,.7,.1,0,6,14,seed);}
    else {b3d_ramp(_K,R.fire);b3d_put(_K,_K.cone,dragon3d_cone_m(g,P0,len*kin*.92,hw*.8,12),1,c_white,.3*kin,.75,.7,.15,0,5,10,seed+7);}
    b3d_ramp(_K,_pass==3 ? R.fire : R.sheath);
    var c=dcos(g.angle),s=-dsin(g.angle),N=8;
    for(var st=0;st<2;st++) { // two streams twined round the axis of the cone (they stay inside it)
        var pv=P0;
        for(var j=1;j<=N;j++){var d=len*kin*j/N,ph=st*pi+d*.011-_K.time*6.5,wid=d*hw*.3,px=g.x+c*d-s*wid*sin(ph),py=g.y+s*d+c*wid*sin(ph),pz=w3_floor_z(px,py)-(10+min(22,d*.035))*(1+.45*cos(ph));
            var rr=(2.5+d*.009)*(_pass==2 ? 1.6 : 1);
            b3d_put(_K,_K.stream,b3d_seg(pv[0],pv[1],pv[2],px,py,pz,rr,rr*.8),1,c_white,_pass==2 ? .75 : .7,_pass==2 ? .75 : .9,.45,j==N ? .2 : 0,0,3,18,seed+st*13+j);pv=[px,py,pz];}
    }
}
/// Matrix of the sheath of a cone: tip at the mouth, flat (_hv up at its end), as wide as the sector.
function dragon3d_cone_m(_g,_P0,_len,_hw,_hv) {
    var c=dcos(_g.angle),s=-dsin(_g.angle),ex=_g.x+c*_len,ey=_g.y+s*_len,ez=w3_floor_z(ex,ey)-14,w=_len*_hw;
    return b3d_m(_P0[0],_P0[1],_P0[2],ex-_P0[0],ey-_P0[1],ez-_P0[2],-s*w,c*w,0,0,0,-_hv);
}

// ---------------- Fire gathering in the mouth ----------------
/// Before a breath (beam, arc, sweep) fire gathers in the dragon's mouth: a small ball that grows and boils. Before the
/// shots their own matter gathers there the same way (Die Attacke ist die Warnung): void for orbs and salvos, a ball of
/// clear air for the wing storm.
function dragon3d_mouth(_K,_pass,_b) {
    if(_pass<2 || _b.boss_state!="windup" || _b.dragon_dying || !variable_instance_exists(_b,"enc_cfg"))return;
    var k=_b.boss_cast,el=(k=="beam" || k=="arc" || k=="sweep") ? 1 : ((k=="void" || k=="volley") ? 4 : (k=="wind" ? 2 : 0));if(el==0)return;
    var m=dragon_mouth(_b,false),P=dragon3d_mouth_at(_b,m.x,m.y),pr=clamp(_b.v2_state_age/max(.1,_b.enc_cfg.warning),0,1),rr=4+13*pr*(1+.12*sin(_K.time*30)),R=dragon3d_ramps();
    if(el==2){rr*=1.3;b3d_put(_K,_K.ball,b3d_m(P[0],P[1],P[2],rr,0,0,0,rr,0,0,0,rr),3,R.air,(_pass==2 ? .9 : .4)*(.4+.6*pr),1,.3,0,0,2,0,7,R.air_hi,1,1.4);return;}
    if(_pass!=3)return;
    b3d_ramp(_K,el==4 ? R.void : R.fire);
    b3d_put(_K,_K.ball,b3d_m(P[0],P[1],P[2],rr,0,0,0,rr,0,0,0,rr),1,c_white,.6+.4*pr,.8+.4*pr,.35,0,0,2,0,7);
}

// ---------------- Shared pieces: burning ground, embers, the earth wave ----------------
/// Low flames on a burning area (user 11.12.2026: low 3D flames, dense on the rim and sparse inside, nothing painted
/// flat): one field of thin tongues (b3d_patch_mesh) as a dark sheath and a hot core; every tongue flickers and sways on
/// its own and its tip licks out (the vertex shader, _inner -1). _k strength 0..1 (height and heat sink
/// with it while it dies down), _hgt height of the tallest tongue.
function dragon3d_flames(_K,_pass,_x,_y,_r,_hgt,_k,_seed,_hot=1,_sq=false) {
    if(_k<=.02 || _r<4 || (_pass!=2 && _pass!=3))return;
    var R=dragon3d_ramps(),z=w3_floor_z(_x,_y)+1,rot=_sq ? 0 : _seed*47,P=_sq ? _K.patch_sq : _K.patch;
    if(_pass==2){b3d_ramp(_K,R.sheath);b3d_put(_K,P,b3d_up(_x,_y,z,_r*(_sq ? 1 : 1.04),_r*(_sq ? 1 : 1.04),_hgt*(.35+.65*_k)*1.25,rot),1,c_white,.8*min(1,_k*1.5),.8*_k+.12,.45,-.45,1,1,0,_seed,c_black,0,1,-1);}
    else {b3d_ramp(_K,R.fire);b3d_put(_K,P,b3d_up(_x,_y,z,_r,_r,_hgt*(.3+.7*_k)*1.1,rot),1,c_white,min(1,_k*1.6)*_hot,(.92*_k+.1)*_hot,.4,-.6,1,1,0,_seed,c_black,0,1,-1);}
}
/// Glowing embers rising from a dying area (pass 3).
function dragon3d_embers(_K,_pass,_x,_y,_r,_k,_seed,_n) {
    if(_pass!=3 || _k<=.02)return;
    b3d_ramp(_K,dragon3d_ramps().fire);
    for(var i=0;i<_n;i++){var a=(i*137.5+_seed*31) mod 360,d=_r*(.25+.7*abs(vfx_hash(i,_seed))),p=frac(_K.time*(.45+.25*abs(vfx_hash(i,_seed+2)))+i*.37),px=_x+lengthdir_x(d,a),py=_y+lengthdir_y(d,a),rr=1.6+1.2*abs(vfx_hash(i,_seed+4));
        b3d_put(_K,_K.ball,b3d_m(px,py,w3_floor_z(px,py)-4-36*p,rr,0,0,0,rr,0,0,0,rr),1,c_white,_k*(1-p),1.15,.2,0,0,0,0,_seed+i);}
}
/// Streak scale for a long wall or band (the noise of sh_boss3d counts per mesh, a big ring needs more streaks).
function dragon3d_sc(_len,_freq) {return max(.4,_len/(_freq*40));}
/// A compact pressure wave of dust with a core of earth (board 05, variant C): at radius _rc a low ridge of churned
/// earth with clods hopping over its crest, a dense wall of dust on it and a softer billow outside; the ground inside
/// stays empty. _hk height 0..1, _al alpha of the dust, _q >= 0 while it settles (dust rises and thins, clods sink).
function dragon3d_earth_wave(_K,_pass,_x,_y,_rc,_hk,_al,_q,_seed,_n) {
    if(_rc<4)return;
    var R=dragon3d_ramps(),fz=w3_floor_z(_x,_y),sink=max(0,_q);
    if(_pass==2) {
        if(_al<=.01)return;
        b3d_put(_K,_K.cyl,b3d_up(_x,_y,fz+1,_rc,_rc,(38+30*sink)*_hk,_seed*13),2,R.dust,.95*_al,.85,.25,-.5,0,5,0,_seed,R.dust_lit,1);
        b3d_put(_K,_K.cyl,b3d_up(_x,_y,fz+1,_rc+16,_rc+16,(20+26*sink)*_hk,_seed*7),2,R.dust,.55*_al,.5,.25,-.6,0,6,0,_seed+5,R.dust_lit,.8);
        return;
    }
    if(_pass>1)return;
    // clods: pass 0 writes their depth into the pixel layer, pass 1 draws them lit
    for(var i=0;i<_n;i++){var a=i*360/_n+12*vfx_hash(i,_seed),d=_rc+8*vfx_hash(i,_seed+1),px=_x+lengthdir_x(d,a),py=_y+lengthdir_y(d,a),ph=frac(_K.time*1.6+abs(vfx_hash(i,_seed+2)));
        var up=_q>=0 ? -4*sink : (6+20*sin(ph*pi))*_hk,sz=(4+3.5*abs(vfx_hash(i,_seed+3)))*(1-.6*sink)*(.5+.5*_hk),rot=_K.time*200+i*67,c=dcos(rot),s=dsin(rot);
        b3d_put(_K,_K.ball,b3d_m(px,py,w3_floor_z(px,py)-up,c*sz,s*sz,0,-s*sz*.8,c*sz*.8,0,0,0,sz*.7),0,R.earth,1);}
    if(_pass==1)b3d_put(_K,_K.cyl,b3d_up(_x,_y,fz+1+6*sink,_rc,_rc,10*_hk*(1-sink),_seed),0,R.earth_dark,1); // the ridge of churned earth
}

// ---------------- Ground slam (board 05, variant C: a compact dust pressure wave with a core of earth) ----------------
/// Precursor (last second of its warning): dust stirs at the dragon's feet, a small pale ring with trembling clods. Hit:
/// the ring of the hit test (hz_ring_at: the one formula of the step and the oracle) as the pressure wave, in its first
/// moment a burst of dust at the centre (the core hit). Collapse: the dust rises and thins, the clods sink.
function dragon3d_slam(_K,_pass,_b,_h,_q) {
    var o=_h.ring_origin,a=_h.age-_h.warning,sd=round(o.x*.37+o.y*.71) mod 97;
    if(_q>=0){var rq=hz_ring_at(_h,_h.active);dragon3d_earth_wave(_K,_pass,o.x,o.y,rq.radius-14,1,1-_q,_q,sd,14);return;}
    if(a<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1);if(pr>0)dragon3d_earth_wave(_K,_pass,o.x,o.y,26+22*pr,.25+.35*pr,.3+.4*pr,-1,sd,6);return;}
    var ring=hz_ring_at(_h,a),k=clamp((_h.active-a)/.12,0,1);
    dragon3d_earth_wave(_K,_pass,o.x,o.y,ring.radius-14,1,k,-1,sd,16);
    if(_pass==2 && a<.3){var p=a/.3,rr=30+60*p;b3d_put(_K,_K.ball_hi,b3d_m(o.x,o.y,w3_floor_z(o.x,o.y)-rr*.3,rr,0,0,0,rr,0,0,0,rr*.55),2,dragon3d_ramps().dust,.9*(1-p),.85,.5,0,0,6,0,sd,dragon3d_ramps().dust_lit,1);}
}
/// The dragon's dive onto the hero (catch-up, scripts/boss_choreo): dust gathers where it will land; on landing the
/// pressure wave runs out over the landing circle.
function dragon3d_dive(_K,_pass,_b,_h,_q) {
    var g=_h.g,a=_h.age-_h.warning,sd=round(g.x*.37+g.y*.71) mod 97;
    if(_q>=0){dragon3d_earth_wave(_K,_pass,g.x,g.y,g.radius-10,1,1-_q,_q,sd,12);return;}
    if(a<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1);dragon3d_earth_wave(_K,_pass,g.x,g.y,g.radius*(.2+.25*pr),.2+.3*pr,.2+.45*pr,-1,sd,5);return;}
    dragon3d_earth_wave(_K,_pass,g.x,g.y,max(8,(g.radius-10)*dragon3d_ease(a/.25)),1,1,-1,sd,14);
}

// ---------------- Fire rings (board 14, variant B: a turbulent fire wall streaming sideways in a ring band) ----------------
/// The band of the hit test (radius, inner edge, opening at gap_angle) burns low, a dark wall of fire stands on each of its
/// edges and a hot one in its middle; their streaks run sideways round the ring. The middle stays empty. Precursor (last
/// 1.2 s): a pale low wall at the start radius. Collapse: smoke.
function dragon3d_fire_ring(_K,_pass,_b,_h,_q) {
    if(_pass<2)return;
    var g=_h.g,R=dragon3d_ramps(),a=_h.age-_h.warning,sd=(round(_h.birth_clock*17)+round(_h.gap_angle)) mod 97,span=360-_h.gap_width,rot=_h.gap_angle+180;
    var ro=g.radius,ri=geo_inner(g),mid=(ro+ri)*.5,fz=w3_floor_z(g.x,g.y),hw=26+max(8,ro-ri)*.35,arc=b3d_arc(_K,span),sc=dragon3d_sc(2*pi*mid*span/360,9);
    if(_q>=0){if(_pass==2)b3d_put(_K,arc,b3d_up(g.x,g.y,fz+1,mid,mid,hw*(1+.6*_q),rot),2,R.smoke,.5*(1-_q),.5,.25,-.6,0,6,0,sd);return;}
    if(a<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1);if(_pass!=2)return;b3d_ramp(_K,R.pale_bed);
        dragon3d_ring_pre(_K,g.x,g.y,fz,ro,ri,span,rot,pr,sd,sc);return;}
    var k=clamp(a/.1,0,1)*clamp((_h.active-a)/.2,0,1);if(k<=0)return;
    dragon3d_band(_K,_pass,g.x,g.y,fz,ro,ri,span,rot,k,sd,dragon3d_sc(2*pi*ro/4,9));
    if(_pass==2){b3d_ramp(_K,R.sheath); // the walls glow as hulls (dragon3d_band leaves its bed ramp set)
        b3d_put(_K,arc,b3d_up(g.x,g.y,fz+1,ro-3,ro-3,hw*k,rot),1,c_white,.85*k,.85,.25,-.5,0,5,0,sd+1,c_black,0,sc);
        b3d_put(_K,arc,b3d_up(g.x,g.y,fz+1,ri+3,ri+3,hw*.7*k,rot),1,c_white,.8*k,.8,.25,-.5,0,4,0,sd+2,c_black,0,sc);
        return;}
    b3d_ramp(_K,R.fire);b3d_put(_K,arc,b3d_up(g.x,g.y,fz+1,mid,mid,hw*.85*k,rot),1,c_white,.85*k,1.05,.25,-.45,0,4,0,sd+3,c_black,0,sc);
}
/// The expanding ring of the fire whirl from phase 2 (the hit test's ring, hz_ring_at): a band of fire whirling round the
/// dragon, its streaks wound like the twister's. Precursor: a pale low whirl at the start radius. Collapse: smoke.
function dragon3d_vortex(_K,_pass,_b,_h,_q) {
    if(_pass<2)return;
    var o=_h.ring_origin,R=dragon3d_ramps(),a=_h.age-_h.warning,sd=round(o.x*.37+o.y*.71) mod 97,fz=w3_floor_z(o.x,o.y),rot=-_K.time*40;
    var ring=hz_ring_at(_h,clamp(a,0,_h.active)),ro=ring.radius,ri=ring.inner,mid=(ro+ri)*.5,sc=dragon3d_sc(2*pi*mid,9);
    if(_q>=0){if(_pass==2)b3d_put(_K,_K.wind_a,b3d_up(o.x,o.y,fz+1,mid,mid,30+30*_q,rot),2,R.smoke,.5*(1-_q),.5,.25,-.6,0,6,0,sd);return;}
    if(a<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1);if(_pass!=2)return;b3d_ramp(_K,R.pale_bed);
        b3d_put(_K,_K.wind_a,b3d_up(o.x,o.y,fz+1,mid,mid,6+14*pr,rot),1,c_white,.3+.4*pr,.6,.25,0,0,2,0,sd,c_black,0,sc);return;}
    var k=clamp(a/.08,0,1)*clamp((_h.active-a)/.15,0,1);if(k<=0)return;
    dragon3d_band(_K,_pass,o.x,o.y,fz,ro,ri,360,rot,k,sd,dragon3d_sc(2*pi*ro/4,9));
    if(_pass==2){b3d_ramp(_K,R.sheath);b3d_put(_K,_K.wind_a,b3d_up(o.x,o.y,fz+1,ro-3,ro-3,34*k,rot),1,c_white,.85*k,.85,.25,-.5,0,5,0,sd+1,c_black,0,sc);return;}
    b3d_ramp(_K,R.fire);b3d_put(_K,_K.wind_b,b3d_up(o.x,o.y,fz+1,mid,mid,28*k,rot*1.3),1,c_white,.85*k,1.05,.25,-.45,0,4,0,sd+2,c_black,0,sc);
}

// ---------------- Magma eruption (board 03, variant A: a bundle of vertical magma jets) ----------------
/// Precursor (last 1.2 s): the ground in the middle bulges as glowing crust, short pale jets bubble up. Hit: seven jets
/// shoot up at once, the middle one highest, lumps of crust fly out; the circle burns low. Collapse: the jets fall back,
/// a pool of cooling crust stays with low flames and embers, smoke rises.
function dragon3d_magma(_K,_pass,_b,_h,_q) {
    var g=_h.g,R=dragon3d_ramps(),a=_h.age-_h.warning,sd=round(g.x*.37+g.y*.71) mod 97,r=g.radius,fz=w3_floor_z(g.x,g.y),hj,kj,hot,pool;
    if(_q>=0){var fall=clamp(1-_q*3,0,1);hj=fall*fall;kj=fall;hot=1-_q;pool=1;}
    else if(a<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1),pj=clamp(1-(-a)/min(1.2,_h.warning),0,1);hj=.12*pj;kj=.5*pj;hot=.15+.35*pr;pool=pr;}
    else {hj=dragon3d_ease(a/.08);kj=1;hot=1;pool=1;}
    if(_pass==1){var rr=r*(.55+.4*pool);b3d_ramp(_K,R.fire);b3d_put(_K,_K.ball_hi,b3d_m(g.x,g.y,fz+2,rr,0,0,0,rr,0,0,0,3+4*pool),4,R.crust,1,hot,.35,0,0,0,0,sd);} // the pool of crust
    if(_pass<=1 && a>=0) { // lumps of crust thrown out of the jets (solid: depth and lit)
        var tt=_q>=0 ? _h.active+_q*1.6 : a;b3d_ramp(_K,R.fire);
        for(var j=0;j<6;j++){var ang=j*60+sd*11,v=70+50*abs(vfx_hash(j,sd+5)),vz=260+90*abs(vfx_hash(j,sd+6)),px=g.x+lengthdir_x(v*tt,ang),py=g.y+lengthdir_y(v*tt,ang),z=-vz*tt+600*tt*tt;
            if(z>0)continue;var rr=3+2*abs(vfx_hash(j,sd+7));b3d_put(_K,_K.ball,b3d_m(px,py,w3_floor_z(px,py)+z,rr,0,0,0,rr,0,0,0,rr),4,R.crust,1,1,.35,0,0,0,0,sd+j);}
    }
    if(_pass<2)return;
    if(hj>.01) {
        b3d_ramp(_K,_pass==3 ? (a<0 ? R.pale : R.fire) : R.sheath);
        for(var j=0;j<7;j++){var ang=j*60+sd*7,d=j==0 ? 0 : r*.42*(.8+.2*vfx_hash(j,sd)),px=g.x+lengthdir_x(d,ang),py=g.y+lengthdir_y(d,ang),
            hh=(j==0 ? 230 : 120+60*abs(vfx_hash(j,sd+1)))*hj*(1+.06*sin(_K.time*13+j)),rr=(j==0 ? r*.17 : r*.1)*(_pass==2 ? 1.7 : 1)*(.6+.4*kj);
            if(_pass==2)b3d_put(_K,_K.column,b3d_up(px,py,w3_floor_z(px,py)+1,rr,rr,hh*1.04,0),1,c_white,.8*kj,.8,.3,0,1,5,0,sd+j);
            else b3d_put(_K,_K.column,b3d_up(px,py,w3_floor_z(px,py)+1,rr,rr,hh,0),1,c_white,.75*kj,.9*kj,.3,0,1,3,0,sd+j*3);}
    }
    if(a>=0 || _q>=0)dragon3d_flames(_K,_pass,g.x,g.y,r*.9,26,_q>=0 ? .9*max(0,1-_q*3) : .9,sd);
    if(_q>=0){dragon3d_embers(_K,_pass,g.x,g.y,r*.8,1-_q,sd,7);if(_pass==2)b3d_put(_K,_K.column,b3d_up(g.x,g.y,fz,r*.45*(1+_q),r*.45*(1+_q),150+90*_q,0),2,R.smoke,.45*(1-_q),.6,.5,-.5,0,6,0,sd);}
}

// ---------------- Fire whirl (board 08, variant A: a coherent spiral funnel) ----------------
/// Each roaming tornado over its moving hit circle: a funnel of fire whose streaks wind up round it and turn, a hot inner
/// funnel, fire whirling on the ground at its foot, embers carried up the spiral. Precursor (its whole warning): a thin
/// pale funnel forms and grows on the spot. Collapse: it lifts off the ground and thins to smoke.
function dragon3d_twister(_K,_pass,_b,_h,_q) {
    if(_pass<2)return;
    var g=_h.g,R=dragon3d_ramps(),a=_h.age-_h.warning,sd=(round(_h.birth_clock*13)+round(g.radius)) mod 97,fz=w3_floor_z(g.x,g.y),rt=g.radius*1.35,H=230,rot=-_K.time*300-sd*20;
    if(_q>=0){if(_pass==2)b3d_put(_K,_K.funnel,b3d_up(g.x,g.y,fz-40*_q,rt*(1+.3*_q),rt*(1+.3*_q),H*(1+.2*_q),rot),2,R.smoke,.5*(1-_q),.5,.3,-.5,0,7,0,sd);return;}
    if(a<0){if(_pass!=2)return;var p=clamp(_h.age/max(.1,_h.warning),0,1);b3d_ramp(_K,R.pale);
        b3d_put(_K,_K.funnel,b3d_up(g.x,g.y,fz+1,rt*(.35+.65*p),rt*(.35+.65*p),H*(.15+.85*p*p),rot),1,c_white,.25+.45*p,.55+.25*p,.3,-.4,0,3,0,sd);return;}
    var k=clamp(a/.15,0,1)*clamp((_h.active-a)/.2,0,1);if(k<=0)return;
    if(_pass==2){b3d_ramp(_K,R.sheath);
        b3d_put(_K,_K.funnel,b3d_up(g.x,g.y,fz+1,rt,rt,H,rot),1,c_white,.85*k,.85,.3,-.4,0,5,0,sd);
        dragon3d_band(_K,_pass,g.x,g.y,fz,g.radius*1.05,g.radius*.32,360,rot,k,sd,.6);return;}
    dragon3d_band(_K,_pass,g.x,g.y,fz,g.radius*1.05,g.radius*.32,360,rot,k,sd,.6);
    b3d_ramp(_K,R.fire);
    b3d_put(_K,_K.funnel,b3d_up(g.x,g.y,fz+1,rt*.6,rt*.6,H*.93,rot*1.25),1,c_white,.85*k,1.05,.3,-.4,0,3,0,sd+3);
    for(var j=0;j<6;j++){var p=frac(_K.time*.7+j/6),ang=-_K.time*400+j*60,rr=rt*(.16+.84*power(p,1.35))*1.02,px=g.x+lengthdir_x(rr,ang),py=g.y+lengthdir_y(rr,ang);
        b3d_put(_K,_K.ball,b3d_m(px,py,fz-H*p,2.2,0,0,0,2.2,0,0,0,2.2),1,c_white,k*(1-p*.7),1.2,.2,0,0,0,0,sd+j);}
}

// ---------------- The cauldron (board 12, variant C) and the enrage (board 17, variant B) ----------------
/// The wall of the cauldron (global.dult_cage, scripts/dragon_ultimate) at its radius: four ribbons of fire braided into
/// each other run all round over a low glow, a closed wall; it rises and sinks with the cage (dult_arena_rise). The enrage (lethal): a wall
/// of upright streams that pushes inward until it closes, tongues on its inner side lean into the middle.
function dragon3d_cage(_K,_pass,_b,_A) {
    if(_pass<2)return;
    var rise=dult_arena_rise(_A),r=dult_arena_radius(_A);if(rise<=0 || r<6)return;
    var R=dragon3d_ramps(),fz=w3_floor_z(_A.x,_A.y),sd=_A.seed mod 97,sc=dragon3d_sc(2*pi*r,7);
    if(!_A.lethal) { // four ribbons of fire braided round the ring (b3d_braid_mesh), they stream round and the braid turns
        var H=130*rise,rot=_K.time*7,sb=clamp(2*pi*r/2200,.3,2);
        if(_pass==2){b3d_ramp(_K,R.sheath);
            b3d_put(_K,_K.cyl,b3d_up(_A.x,_A.y,fz+1,r,r,H*.55,0),1,c_white,.45,.6,.2,-.7,1,4,0,sd+5,c_black,0,sc); // a low glow behind: the wall stays closed
            b3d_put(_K,_K.braid,b3d_up(_A.x,_A.y,fz+1,r,r,H,rot),1,c_white,.95,.85,.3,0,0,4,0,sd,c_black,0,sb);return;}
        b3d_ramp(_K,R.fire);b3d_put(_K,_K.braid_core,b3d_up(_A.x,_A.y,fz+1,r,r,H,rot),1,c_white,.95,1.1,.3,0,0,3,0,sd+9,c_black,0,sb);
        return;
    }
    var H=150*rise;
    if(_pass==2){b3d_ramp(_K,R.sheath);b3d_put(_K,_K.cyl,b3d_up(_A.x,_A.y,fz+1,r+4,r+4,H,0),1,c_white,.95,.95,.2,-.45,1,7,0,sd,c_black,0,sc);return;}
    b3d_ramp(_K,R.fire);b3d_put(_K,_K.cyl,b3d_up(_A.x,_A.y,fz+1,r,r,H*.85,0),1,c_white,.85,1.1,.2,-.45,1,5,0,sd+3,c_black,0,sc);
    var n=clamp(round(r*2*pi/45),8,40);
    for(var j=0;j<n;j++){var ang=j*360/n,px=_A.x+lengthdir_x(r-2,ang),py=_A.y+lengthdir_y(r-2,ang),hh=(34+22*abs(vfx_hash(j,sd)))*rise*(1+.15*sin(_K.time*8+j)),lx=lengthdir_x(.45,ang),ly=lengthdir_y(.45,ang);
        b3d_put(_K,_K.column,b3d_m(px,py,w3_floor_z(px,py)+1,7,0,0,0,7,0,lx*hh,ly*hh,hh),1,c_white,.5,.7,.4,0,1,4,0,sd+j);}
}

// ---------------- Meteor rain (board 04, variant C: a dense falling stream of fire with a visible rock core) ----------------
/// The falling rock _p 0..1 of the way (1 = it strikes): it comes slanted out of the sky and drags a dense stream of fire
/// behind it; high up it is small and pale (the precursor), it grows and heats on the way down. _lite: the boards (one
/// rock per cell), a thinner stream.
function dragon3d_meteor_fall(_K,_pass,_x,_y,_p,_seed,_lite) {
    if(_p<=0 || _p>1)return;
    var R=dragon3d_ramps(),H=520,ox=-.32*H,oy=-.1*H,px=_x+ox*(1-_p),py=_y+oy*(1-_p),pz=w3_floor_z(_x,_y)-H*(1-_p)-6,rk=(_lite ? 8 : 9)*(.65+.35*_p),L=(_lite ? 100 : 120)*(.5+.5*_p),dl=sqrt(ox*ox+oy*oy+H*H);
    var tx=px+ox/dl*L,ty=py+oy/dl*L,tz=pz-H/dl*L;
    if(_pass<=1){b3d_ramp(_K,R.fire);b3d_put(_K,_K.ball,b3d_m(px,py,pz,rk,0,0,0,rk,0,0,0,rk),4,R.crust,1,.6+.4*_p,.35,0,0,0,0,_seed,R.fire[1],1.2);return;}
    if(_pass==2){b3d_ramp(_K,_p<.5 ? R.pale : R.sheath);b3d_put(_K,_K.stream,b3d_seg(px,py,pz,tx,ty,tz,rk*1.7),1,c_white,.85,.8,.5,.55,0,2,10,_seed);return;}
    b3d_ramp(_K,_p<.5 ? R.pale : R.fire);
    b3d_put(_K,_K.stream,b3d_seg(px,py,pz,tx,ty,tz,rk*.9),1,c_white,1,.7+.45*_p,.4,.5,0,1,14,_seed+3);
    b3d_put(_K,_K.ball,b3d_m(px,py,pz,rk*1.5,0,0,0,rk*1.5,0,0,0,rk*1.5),1,c_white,.7,1,.3,0,0,0,0,_seed+5);
}
/// The strike _e 0..1 over its first moments: a ball of fire bursts, splinters of rock fly out on their arcs, a ring of
/// dust runs over the ground.
function dragon3d_meteor_hit(_K,_pass,_x,_y,_r,_a,_seed,_lite) {
    var R=dragon3d_ramps(),fz=w3_floor_z(_x,_y),e=dragon3d_ease(_a/.15),fade=clamp(1-_a/.45,0,1);
    if(_pass<=1){if(_a>.6)return;b3d_ramp(_K,R.fire);
        for(var j=0;j<(_lite ? 5 : 6);j++){var ang=j*360/(_lite ? 5 : 6)+_seed*13,v=90+60*abs(vfx_hash(j,_seed+5)),vz=220+80*abs(vfx_hash(j,_seed+6)),px=_x+lengthdir_x(v*_a,ang),py=_y+lengthdir_y(v*_a,ang),z=-vz*_a+700*_a*_a;
            if(z>0)continue;var rr=(_lite ? 3.5 : 2.5)+2.5*abs(vfx_hash(j,_seed+7)),c=dcos(_a*500+j*60),s=dsin(_a*500+j*60);
            b3d_put(_K,_K.spike,b3d_m(px,py,fz+z,c*rr,s*rr,0,-s*rr,c*rr,0,s*rr*.5,0,rr*1.6),4,R.crust,1,1-_a,.35,0,0,0,0,_seed+j);}
        return;}
    if(fade<=0)return;
    var rb=_r*(.3+.7*e);
    if(_pass==2){b3d_ramp(_K,R.sheath);b3d_put(_K,dragon3d_ball(_K,rb),b3d_m(_x,_y,fz-rb*.25,rb*1.1,0,0,0,rb*1.1,0,0,0,rb*.7),1,c_white,.85*fade,.85,.9,0,0,6,0,_seed);
        if(!_lite)b3d_put(_K,_K.cyl,b3d_up(_x,_y,fz+1,_r*(.4+.9*e),_r*(.4+.9*e),18*fade,0),2,R.dust,.75*fade,.75,.35,-.7,0,4,0,_seed,R.dust_lit,.9);return;}
    b3d_ramp(_K,R.fire);b3d_put(_K,dragon3d_ball(_K,rb),b3d_m(_x,_y,fz-rb*.2,rb*.8,0,0,0,rb*.8,0,0,0,rb*.55),1,c_white,fade,1.2,.75,0,0,4,0,_seed+3);
}
/// One meteor of the rain (also the marching line bursts): it falls in the last 0.9 s of its warning and strikes with the
/// hit; the spot then burns low and dies down with embers (its collapse).
function dragon3d_meteor(_K,_pass,_b,_h,_q) {
    var g=_h.g,a=_h.age-_h.warning,sd=round(g.x*.37+g.y*.71) mod 97;
    if(_q>=0){dragon3d_flames(_K,_pass,g.x,g.y,g.radius*.7,22,.85*max(0,1-_q*3),sd);dragon3d_embers(_K,_pass,g.x,g.y,g.radius*.6,1-_q,sd,5);
        if(_pass==1){var R=dragon3d_ramps();b3d_ramp(_K,R.fire);b3d_put(_K,_K.ball_hi,b3d_m(g.x,g.y,w3_floor_z(g.x,g.y)+2,g.radius*.45,0,0,0,g.radius*.45,0,0,0,4),4,R.crust,1,.8*(1-_q),.35,0,0,0,0,sd);}
        return;}
    if(a<0){dragon3d_meteor_fall(_K,_pass,g.x,g.y,_h.age/max(.1,_h.warning),sd,false);return;}
    dragon3d_meteor_hit(_K,_pass,g.x,g.y,g.radius,a,sd,false);
    dragon3d_flames(_K,_pass,g.x,g.y,g.radius*.7,22,.85*clamp((a-.08)/.12,0,1),sd);
}
/// The in-and-out of the meteor rain in phase 3 (bc_in_out, kind dragon_meteor_ring): the core circle is struck by a
/// meteor, the ring around it burns as a band of fire that streams round (like the fire rings, without an opening).
function dragon3d_meteor_ring(_K,_pass,_b,_h,_q) {
    var g=_h.g;
    if(g.shape!="ring"){dragon3d_meteor(_K,_pass,_b,_h,_q);return;}
    if(_pass<2)return;
    var R=dragon3d_ramps(),a=_h.age-_h.warning,sd=round(g.x*.37+g.y*.71+g.radius) mod 97,ro=g.radius,ri=geo_inner(g),mid=(ro+ri)*.5,fz=w3_floor_z(g.x,g.y),sc=dragon3d_sc(2*pi*mid,9);
    if(_q>=0){dragon3d_ring_band(_K,_pass,g.x,g.y,fz,ro,ri,360,0,R.smoke,.5*(1-_q),20*(1+_q),sd,2);return;}
    if(a<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1);if(_pass!=2)return;b3d_ramp(_K,R.pale_bed);
        dragon3d_ring_pre(_K,g.x,g.y,fz,ro,ri,360,0,pr,sd,sc);return;}
    var k=clamp(a/.08,0,1)*clamp((_h.active-a)/.15,0,1);if(k<=0)return;
    dragon3d_band(_K,_pass,g.x,g.y,fz,ro,ri,360,0,k,sd,dragon3d_sc(2*pi*ro/4,9));
    if(_pass==2){b3d_ramp(_K,R.sheath);
        b3d_put(_K,_K.cyl,b3d_up(g.x,g.y,fz+1,ro-3,ro-3,30*k,0),1,c_white,.85*k,.85,.25,0,0,5,0,sd+1,c_black,0,sc);
        b3d_put(_K,_K.cyl,b3d_up(g.x,g.y,fz+1,ri+3,ri+3,24*k,0),1,c_white,.8*k,.8,.25,0,0,4,0,sd+2,c_black,0,sc);return;}
    b3d_ramp(_K,R.fire);b3d_put(_K,_K.cyl,b3d_up(g.x,g.y,fz+1,mid,mid,26*k,0),1,c_white,k,1.1,.25,0,0,4,0,sd+3,c_black,0,sc);
}
/// The burning band of a ring on the floor (b3d_band; ring of the hit test from _ri to _ro, opening as the arc _span
/// round _rot): pass 2 a bed of fire whose coolest parts glow ember red, pass 3 a faint added glow with other gaps, so
/// the band reads as burning ground without dark holes. Lifted 2 units off the floor: lying in it, the floor won the
/// depth test line by line (visual-qa 11.12.: black bars across the band). Leaves the ramp of its pass set.
function dragon3d_band(_K,_pass,_x,_y,_fz,_ro,_ri,_span,_rot,_a,_sd,_sc) {
    if(_a<=.01)return;var R=dragon3d_ramps(),bd=b3d_band(_K,_span),m=b3d_up(_x,_y,_fz-2,_ro,_ro,1,_rot),inn=_ri/max(1,_ro);
    if(_pass==2){b3d_ramp(_K,R.bed);b3d_put(_K,bd,m,1,c_white,.85*_a,1.25,.3,0,0,0,0,_sd,c_black,0,_sc,inn);}
    else if(_pass==3){b3d_ramp(_K,R.fire);b3d_put(_K,bd,m,1,c_white,.35*_a,.75,.3,0,0,0,0,_sd+4,c_black,0,_sc,inn);}
}
/// Precursor of a band of fire (pass 2, pale ramp set): the band itself faint and low, its two edges a little higher.
function dragon3d_ring_pre(_K,_x,_y,_fz,_ro,_ri,_span,_rot,_pr,_sd,_sc) {
    var arc=b3d_arc(_K,_span);
    b3d_put(_K,b3d_band(_K,_span),b3d_up(_x,_y,_fz-2,_ro,_ro,1,_rot),1,c_white,.18+.27*_pr,.5,.3,0,0,0,0,_sd,c_black,0,dragon3d_sc(2*pi*_ro/4,9),_ri/max(1,_ro));
    b3d_put(_K,arc,b3d_up(_x,_y,_fz+1,_ro-2,_ro-2,3+9*_pr,_rot),1,c_white,.3+.35*_pr,.55,.25,0,0,2,0,_sd+1,c_black,0,_sc);
    b3d_put(_K,arc,b3d_up(_x,_y,_fz+1,_ri+2,_ri+2,3+7*_pr,_rot),1,c_white,.3+.35*_pr,.55,.25,0,0,2,0,_sd+2,c_black,0,_sc);
}
/// Smoke of a ring band dying down (pass 2).
function dragon3d_ring_band(_K,_pass,_x,_y,_fz,_ro,_ri,_span,_rot,_col,_a,_hgt,_seed,_mode) {
    if(_pass!=2 || _a<=.01)return;
    b3d_put(_K,_K.cyl,b3d_up(_x,_y,_fz+1,(_ro+_ri)*.5,(_ro+_ri)*.5,_hgt,_rot),_mode,_col,_a,.5,.25,-.6,0,6,0,_seed);
}

// ---------------- Meteor board (board 15, variant B: splintering meteors, dense streaming flames on alternating cells) ----------------
/// Every burning cell of the board (the cells of the hit test in view, geo_checker_cells) gets its meteor: it falls in
/// the last 0.75 s of the warning and splinters on the hit. The burning that follows (dragon_burn_cell) is dense low fire
/// in exactly these cells; the other colour stays dark and safe.
function dragon3d_meteor_cell(_K,_pass,_b,_h,_q) {
    if(_q>=0)return; // the burning cells take over
    var g=_h.g,cells=geo_checker_cells(g),c=g.radius,a=_h.age-_h.warning;
    for(var i=0;i<array_length(cells);i++){var cx=cells[i][0]+c*.5,cy=cells[i][1]+c*.5,sd=round(cx*.37+cy*.71) mod 97;
        if(a<0)dragon3d_meteor_fall(_K,_pass,cx,cy,_h.age/max(.1,_h.warning),sd,true);else dragon3d_meteor_hit(_K,_pass,cx,cy,c*.42,a,sd,true);}
}
function dragon3d_burn_cell(_K,_pass,_b,_h,_q) {
    if(_pass<2)return;
    var g=_h.g,cells=geo_checker_cells(g),c=g.radius,a=_h.age-_h.warning,k;
    if(_q>=0)k=.8*(1-_q);else if(a<0)return;else k=clamp(a/.1,0,1);
    for(var i=0;i<array_length(cells);i++){var cx=cells[i][0]+c*.5,cy=cells[i][1]+c*.5,sd=round(cx*.37+cy*.71) mod 97;
        dragon3d_flames(_K,_pass,cx,cy,c*.5,30,k,sd,.75,true); // hotter than .6: the slim tongues lost their dark core (visual-qa 12.12.)
        if(_q>=0)dragon3d_embers(_K,_pass,cx,cy,c*.4,1-_q,sd,3);}
}

// ---------------- Shots: void orbs (board 07 A), void salvos (board 09 A), wing storm (board 06 A) ----------------
/// Every flying shot of the dragon (global.hostile_bullets, dragon_void) as a body at the height it flies at (the hero's
/// core, as its picture stood). The hit circle (radius 13) stays the one of the shot.
function dragon3d_shots(_K,_pass,_b) {
    if(_pass<1)return;
    var L=global.hostile_bullets;
    for(var i=0;i<array_length(L);i++){var s=L[i];if(s.owner==_b && !is_undefined(s[$ "dragon_void"]))dragon3d_shot(_K,_pass,s);}
}
function dragon3d_shot(_K,_pass,_s) {
    if(is_undefined(_s[$ "d3_seed"])){var D=dragon3d_state();D.sid=(D.sid+37) mod 97;_s.d3_seed=D.sid;} // fixed for its flight
    var P=b3d_fig(_s.x,_s.y+PLAYER_CORE_H,_s.x,_s.y),sp=max(1,point_distance(0,0,_s.vx,_s.vy)),ux=_s.vx/sp,uy=_s.vy/sp,R=dragon3d_ramps(),k=clamp(_s.age/.08,0,1),sd=_s.d3_seed;
    if(_s.wind) { // the wing storm: an arched body of clear air bulging forward with bright streaks of wind that light
        // themselves (so it reads at night too), dust dragged behind; gaps between the gusts
        if(_pass<2)return;
        var cx=P[0]-ux*26,cy=P[1]-uy*26,vx=-uy,vy=ux;
        b3d_put(_K,b3d_arc(_K,110),b3d_m(cx,cy,P[2]+10,ux*34,uy*34,0,-uy*34,ux*34,0,0,0,26),3,R.air,(_pass==2 ? 1 : .7)*k,1,.3,.25,0,2,0,sd,R.air_hi,_pass==2 ? 1.5 : 1.3,1.4);
        if(_pass==2){b3d_put(_K,_K.ball,b3d_m(P[0]-ux*6,P[1]-uy*6,P[2]+4,13,0,0,0,13,0,0,0,7),2,R.dust,.45*k,.6,.6,0,0,3,0,sd,R.dust_lit,.9);return;}
        b3d_ramp(_K,R.wind); // the leading edge and three streaks drawn out behind it
        b3d_put(_K,b3d_arc(_K,100),b3d_m(cx,cy,P[2]+6,ux*33,uy*33,0,-uy*33,ux*33,0,0,0,9),1,c_white,.8*k,.85,.35,-.5,0,1.5,0,sd+3,c_black,0,1.2);
        for(var j=-1;j<=1;j++){var ox=P[0]+vx*j*15-ux*4*abs(j),oy=P[1]+vy*j*15-uy*4*abs(j);
            b3d_put(_K,_K.stream,b3d_seg(ox,oy,P[2]+2+3*j,ox-ux*58+vx*j*8,oy-uy*58+vy*j*8,P[2]+4+3*j,2.6,2.2),1,c_white,.85*k,.9,.4,.7,0,1,0,sd+5+j);}
        return;
    }
    if(_s.volley) { // a salvo: a compact ball with a short sheath streaming behind it
        if(_pass==1){b3d_put(_K,_K.ball,b3d_m(P[0],P[1],P[2],5.5,0,0,0,5.5,0,0,0,5.5),0,R.void_core,1,1,.35,0,0,0,0,0,R.void[1],.9);return;}
        var tx=P[0]-ux*30,ty=P[1]-uy*30,rh=_pass==2 ? 11 : 12.5;b3d_ramp(_K,_pass==2 ? R.void_sheath : R.void);
        b3d_put(_K,_K.ball_hi,b3d_m(P[0],P[1],P[2],rh,0,0,0,rh,0,0,0,rh),1,c_white,(_pass==2 ? .8 : .45)*k,_pass==2 ? .8 : .7,.55,0,0,2,0,sd+3);
        b3d_put(_K,_K.stream,b3d_seg(P[0]-ux*6,P[1]-uy*6,P[2],tx,ty,P[2],_pass==2 ? 7 : 3.5),1,c_white,(_pass==2 ? .75 : .9)*k,_pass==2 ? .75 : 1,.45,.7,0,1.5,0,sd);
        return;
    }
    // void orb: a dark core in a violet sheath that keeps moving round it
    if(_pass==1){b3d_put(_K,_K.ball,b3d_m(P[0],P[1],P[2],6.5,0,0,0,6.5,0,0,0,6.5),0,R.void_core,1,1,.35,0,0,0,0,0,R.void[1],1);return;}
    var rot=_K.time*240+sd*20,c=dcos(rot),s=dsin(rot);b3d_ramp(_K,_pass==2 ? R.void_sheath : R.void);
    var rr=_pass==2 ? 13 : 15;
    b3d_put(_K,_K.ball_hi,b3d_m(P[0],P[1],P[2],c*rr,s*rr,0,-s*rr,c*rr,0,0,0,rr),1,c_white,(_pass==2 ? .85 : .5)*k,_pass==2 ? .85 : .7,.55,0,0,2,0,sd);
}

// ---------------- Bite (board 10, variant B: a compact dust burst at the real impact point) ----------------
/// The jaws strike in the middle of the hit sector: before it dust trembles at that point; on the hit a compact burst of
/// dust with clods bursts out of the ground there; then it settles.
function dragon3d_bite(_K,_pass,_b,_h,_q) {
    var g=_h.g,a=_h.age-_h.warning,d=g.radius*.62,px=g.x+lengthdir_x(d,g.angle),py=g.y+lengthdir_y(d,g.angle),sd=round(px*.37+py*.71) mod 97,R=dragon3d_ramps();
    if(_q>=0){dragon3d_earth_wave(_K,_pass,px,py,g.radius*.38,.6,.7*(1-_q),_q,sd,7);return;}
    if(a<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1);dragon3d_earth_wave(_K,_pass,px,py,10+16*pr,.2+.3*pr,.2+.4*pr,-1,sd,4);return;}
    var e=dragon3d_ease(a/.12);
    dragon3d_earth_wave(_K,_pass,px,py,max(6,g.radius*.38*e),.8,1,-1,sd,8);
    if(_pass==2){var rr=24+44*e;b3d_put(_K,_K.ball_hi,b3d_m(px,py,w3_floor_z(px,py)-rr*.35,rr,0,0,0,rr,0,0,0,rr*.7),2,R.dust,.95*(1-.4*a/_h.active),.9,.5,0,0,5,0,sd,R.dust_lit,1);}
}

// ---------------- Tail sweep (board 11, variant B: a body of dust dragged along the ground) ----------------
/// The tail sweeps the hit fan from one side to the other within its hit time; at its tip a body of dust is dragged over
/// the ground, the swept arc stays dusty behind it. Before it dust is kicked up where the sweep starts; afterwards the arc
/// settles.
function dragon3d_tail(_K,_pass,_b,_h,_q) {
    if(_pass!=2)return;
    var g=_h.g,a=_h.age-_h.warning,R=dragon3d_ramps(),sd=round(g.x*.37+g.y*.71) mod 97,sg=_b.dragon_facing>=0 ? 1 : -1,a0=g.angle-sg*g.span*.5,fz=w3_floor_z(g.x,g.y);
    var p=_q>=0 ? 1 : clamp(a/max(.05,_h.active*.45),0,1),fade=_q>=0 ? 1-_q : 1,n=9;
    if(a<0 && _q<0){var pr=clamp(_h.age/max(.1,_h.warning),0,1),px=g.x+lengthdir_x(g.radius*.7,a0),py=g.y+lengthdir_y(g.radius*.7,a0),rr=12+20*pr;
        b3d_put(_K,_K.ball_hi,b3d_m(px,py,fz-rr*.3,rr,0,0,0,rr,0,0,0,rr*.6),2,R.dust,.3+.4*pr,.7,.5,0,0,4,0,sd,R.dust_lit,.8);return;}
    // the swept arc stays dusty: puffs from the start to the tip, the older ones thinner
    for(var j=0;j<n;j++){var q=j/(n-1)*p,ang=a0+sg*g.span*q,d=g.radius*(.62+.12*vfx_hash(j,sd)),px=g.x+lengthdir_x(d,ang),py=g.y+lengthdir_y(d,ang),rr=22+12*abs(vfx_hash(j,sd+1));
        b3d_put(_K,_K.ball_hi,b3d_m(px,py,fz-rr*.3,rr*1.3,0,0,0,rr,0,0,0,rr*.6),2,R.dust,.8*fade*(.5+.5*q/max(.01,p)),.75,.5,0,0,5,0,sd+j,R.dust_lit,1);}
    if(_q>=0)return;
    // the body at the tip, stretched along its way
    var at=a0+sg*g.span*p,tx=g.x+lengthdir_x(g.radius*.72,at),ty=g.y+lengthdir_y(g.radius*.72,at),c=dcos(at+90*sg),s=-dsin(at+90*sg);
    b3d_put(_K,_K.ball_hi,b3d_m(tx,ty,fz-9,c*30,s*30,0,-s*16,c*16,0,0,0,16),2,R.dust,.95,.9,.5,0,0,6,0,sd+9,R.dust_lit,1);
}
