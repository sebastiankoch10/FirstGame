/// K68. The form simulations own ALL events and clocks. A recipe only reads their anchors.
/// A layer names its source, mesh, material, motion, count, size (in radius units), opacity and animation.
/// Pass 0: on the floor under actors. 1/2: illuminated body and near fragments, below enemy telegraphs.
/// K78 (user 20.12.2026, version A "Nur feine Pixel"): the bodies are not drawn any more, the pixel pictures of the
/// forms stand alone again. The draw paths below return at once; s3d_hit keeps the shock of an impact.
#macro S3D_BODIES false
function s3d_layer(_src,_pass,_mesh,_mat,_move,_n,_w,_d,_h,_alpha,_spin=0,_bias=0,_lift=0,_bend=0) {
    return {src:_src,pass:_pass,mesh:_mesh,mat:_mat,move:_move,n:_n,w:_w,d:_d,h:_h,alpha:_alpha,spin:_spin,bias:_bias,lift:_lift,bend:_bend};
}
function s3d_recipes() {
    static list=[
        {sid:630,el:0,bind:"chain",gather:"track",release:"head",effect:"impact",after:"embers",tail:.30,shock:1.55,heat:.68,layers:[
            s3d_layer("track",0,"strip",4,"span",1,1,.085,1,.33),
            s3d_layer("head",1,"flame",1,"pulse",1,.19,.16,.68,.98,195,0,0,.8),
            s3d_layer("on",1,"flame",1,"pulse",1,.14,.14,.48,.92,135,0,.36,.8),
            s3d_layer("impact",0,"disc",0,"burst",1,1,1,1,.33),
            s3d_layer("impact",1,"crown",1,"burst",1,1,1,.56,.58,62),
            s3d_layer("impact",1,"flame",1,"spray",7,.26,.23,1.96,.97,40,0,0,.65),
            s3d_layer("impact",1,"flame",1,"burst",1,.43,.45,2.38,.95,-65,0,0,1.4),
            s3d_layer("impact",2,"shell",1,"flash",1,.59,.56,1.06,1),
            s3d_layer("embers",2,"shard",5,"launch",14,.035,.034,.195,.98,165)
        ]},
        {sid:601,el:1,bind:"payload",gather:"bud",release:"flight",effect:"root",after:"break",tail:.45,shock:1.05,heat:0,layers:[
            s3d_layer("flight",1,"shard",2,"tip",1,.085,.085,.45,.98,0,0,.2),
            s3d_layer("trail",1,"strip",4,"span",1,1,.11,1,.78,0,0,.2),
            s3d_layer("bud",1,"shell",2,"pulse",1,.12,.12,.24,.84,145,0,.11),
            s3d_layer("root",0,"disc",0,"field",1,1,1,1,.32,-8),
            s3d_layer("root",1,"leaf",2,"unfold",7,.79,.34,.49,.95,0,17),
            s3d_layer("root",1,"leaf",2,"unfold",5,.53,.27,.68,.94,0,47),
            s3d_layer("root",1,"shard",2,"lift",5,.12,.12,.54,.91,12),
            s3d_layer("root",2,"shell",2,"pulse",1,.135,.135,.41,.88,96,0,.07),
            s3d_layer("break",1,"crown",2,"burst",1,1,1,.48,.73,0,8),
            s3d_layer("break",2,"shard",2,"launch",17,.071,.074,.32,.96,192)
        ]},
        {sid:612,el:2,bind:"sweep",gather:"windup",release:"edges",effect:"cut",after:"arcs",tail:.25,shock:.85,heat:0,layers:[
            s3d_layer("windup",1,"shell",3,"pulse",1,.055,.055,.12,.85,0,0,.08),
            s3d_layer("edges",0,"strip",4,"span",1,1,.105,1,.27),
            s3d_layer("edges",1,"bolt",6,"span",1,1,.056,.042,.65,0,0,.085,.65),
            s3d_layer("edges",1,"bolt",3,"span",1,1,.013,.017,.99,0,0,.085,2.8),
            s3d_layer("edges",2,"bolt",3,"branch",2,1,.005,.006,.84,0,0,.085,3.8),
            s3d_layer("cut",1,"bolt",6,"span",1,1,.042,.036,.68,0,0,.085,1.28),
            s3d_layer("cut",1,"bolt",6,"cross",2,1.85,.084,.063,.49,0,0,.35,.42),
            s3d_layer("cut",2,"bolt",3,"cross",2,1.85,.025,.02,.89,0,0,.35,1.64),
            s3d_layer("cut",2,"shell",3,"flash",1,.21,.21,.32,.61,0,0,.12),
            s3d_layer("arcs",2,"shard",3,"launch",8,.03,.046,.38,.88,245)
        ]}
    ];
    return list;
}
/// One immutable buffer per Blender mesh. Raw vertex layout: xyz, normal, rgba8, uv.
function s3d_kit() {
    static cache=undefined;
    if(is_struct(cache))return cache;
    var sh=sh_skill3d,names=["disc","flame","shell","leaf","shard","bolt","strip","crown","arc","wing","spires","sun","vortex","veil","fault","rotor","fangs","wisp","cloud","rock","blade","bow","hoop","wake"],meshes={},uniforms={};
    vertex_format_begin();vertex_format_add_position_3d();vertex_format_add_normal();vertex_format_add_colour();vertex_format_add_texcoord();
    var fmt=vertex_format_end();
    for(var i=0;i<array_length(names);i++){
        var raw=buffer_load("skill3d/"+names[i]+".vbuf"),vb=vertex_create_buffer_from_buffer(raw,fmt);
        buffer_delete(raw);vertex_freeze(vb);meshes[$ names[i]]=vb;
    }
    var keys=["motion","shape","sun","eye","hero","core","lit","body","dark","choices","fusion","partner"];
    for(var i=0;i<array_length(keys);i++)uniforms[$ keys[i]]=shader_get_uniform(sh,"u_"+keys[i]);
    var sp=sprite_add("skill3d/flow.png",1,false,false,0,0);
    cache={slot:{pass:1,mesh:"",mat:0,bend:0},fmt:fmt,mesh:meshes,u:uniforms,spr:sp,tex:sprite_get_texture(sp,0)};
    return cache;
}
function s3d_rgb(_loc,_col) {shader_set_uniform_f(_loc,color_get_red(_col)/255,color_get_green(_col)/255,color_get_blue(_col)/255);}
/// Draw a single copy. z points down. The local z axis is pitched outward, so leaves can hinge open.
function s3d_mesh(_k,_l,_x,_y,_z,_ang,_pitch,_sx,_sy,_sz,_time,_seed,_alpha,_erode,_hot) {
    if(_alpha<.012 || min(_sx,_sy,_sz)<.001)return;
    var cx=dcos(_ang),cy=-dsin(_ang),ct=dcos(_pitch),st=dsin(_pitch);
    var mat=[cx*ct*_sx,cy*ct*_sx,st*_sx,0,-cy*_sy,cx*_sy,0,0,-cx*st*_sz,-cy*st*_sz,ct*_sz,0,_x,_y,_z,1];
    if(_l.pass==0)_alpha=min(.35,_alpha);
    matrix_set(matrix_world,mat);
    shader_set_uniform_f(_k.u.motion,_time,_seed,_l.bend,_k.flat);
    shader_set_uniform_f(_k.u.shape,_l.mat,_alpha,_erode,_hot);
    vertex_submit(_k.mesh[$ _l.mesh],pr_trianglelist,_k.tex);
}
/// Spatial grammars are shared across recipes. u is local progress, never wall time.
function s3d_emit(_k,_l,_x,_y,_r,_dir,_u,_age,_a,_seed,_hot=0) {
    if(_r<.01 || _a<=0)return;
    var z0=(_k.flat ? 0 : w3_floor_z(_x,_y))-.88-_l.lift*_r;
    for(var i=0;i<_l.n;i++){
        var sd=_seed+i*3.71,v=fm_h(i,_seed),u=clamp(_u,0,1);
        var ang=_dir+_l.bias+360*i/_l.n+_l.spin*_age,tilt=0,ox=0,oy=0,oz=0;
        var sx=_l.w*_r,sy=_l.d*_r,sz=_l.h*_r,op=_a*_l.alpha,erosion=0,hot=_hot;
        switch(_l.move){
            case "span":ang=_dir;break;
            case "cross":{
                var sg=i==0 ? 1 : -1;
                ang=_dir+sg*(48-29*u);sx*=1-.42*u;
                ox=-lengthdir_x(sx*.5,ang);oy=-lengthdir_y(sx*.5,ang);op*=1-u;
                break;
            }
            case "branch":{
                var p=.22+v*.34,sg=i==0 ? 1 : -1;
                ox=lengthdir_x(_r*p,_dir);oy=lengthdir_y(_r*p,_dir);
                ang=_dir+sg*(8+10*v);sx*=(1-p)*.71;break;
            }
            case "tip":tilt=90;ox=-lengthdir_x(sz*.5,_dir);oy=-lengthdir_y(sz*.5,_dir);break;
            case "pulse":sz*=1+.09*sin(17*_age+sd);hot+=.32+.25*sin(8*_age+sd);break;
            case "field":sx*=u;sy*=u;op*=.86+.12*sin(6*_age);break;
            case "unfold":{
                var g=clamp((u-.09*v)/.91,0,1),open=g*g*(3-2*g);
                tilt=-34*(1-open);sx*=.17+.83*open;sy*=.11+.89*g;sz*=.19+.81*g;
                oz=_r*.043*open*sin(_age*3+sd);hot+=.18*open;break;
            }
            case "lift":sx*=u;sy*=u;sz*=u*(.73+.32*v);tilt=16+v*9;break;
            case "burst":
            case "spray":{
                var grow=1-power(1-min(1,u*2.7),3),side=_l.move=="spray";
                if(side){
                    ang+=(v-.5)*22;tilt=14+v*11+7*u;sz*=.59+.42*fm_h(i+3,_seed);
                    ox=lengthdir_x(_r*.16*grow,ang);oy=lengthdir_y(_r*.16*grow,ang);
                }
                sx*=.21+.79*grow;sy*=.21+.79*grow;sz*=(.15+.85*grow)*(1-.28*u);
                oz=_r*u*u*.38;hot+=1-u;erosion=max(0,(u-.32)*1.46);op*=min(1,(1-u)*4);break;
            }
            case "flash":{
                var f=max(0,1-u*2.7);
                op*=f*_k.flash;sx*=1.35-f*.65;sy*=1.35-f*.65;hot+=1;break;
            }
            case "launch":{
                var theta=_dir+i*360/_l.n+v*19,rad=(1-sqr(1-u))*(.48+.51*v)*_r;
                ox=lengthdir_x(rad,theta);oy=lengthdir_y(rad,theta);
                oz=_r*(.16*(1-u)+4*u*(1-u)*(.15+.65*fm_h(i+1,_seed)));
                tilt=25+u*(74+v*127);sz*=.58+v*.7;op*=min(1,3*(1-u));erosion=max(0,3*u-2);break;
            }
        }
        s3d_mesh(_k,_l,_x+ox,_y+oy,z0-oz,ang,tilt,sx,sy,sz,_age,sd,op,erosion,hot);
    }
}
/// Binders expose points, segments and event lists from the existing form state. Never advance the simulation here.
function s3d_bind(_k,_r,_l,_f) {
    var from=_l.src,px=_f.x,py=_f.y,age=_f.age,sd=_f.seed,tm=_f.t;
    switch(_r.bind){
        case "chain":{
            var rad=fm_kette_cfg().fuse_r,n=array_length(_f.pts),a=fm_fade(_f,.018,_r.tail);
            if(from==_r.gather){
                for(var j=1;j<n+(_f.st==0);j++){
                    var p=_f.pts[j-1],q=j<n ? _f.pts[j] : [px,py];
                    var dim=(_f.st==9 || (_f.st==1 && j<=_f.k)) ? .24 : 1;
                    s3d_emit(_k,_l,p[0],p[1],point_distance(p[0],p[1],q[0],q[1]),point_direction(p[0],p[1],q[0],q[1]),1,age,a*dim,sd+j);
                }
            }else if(from==_r.release){
                if(_f.st==0)s3d_emit(_k,_l,px,py,rad,_f.dir,1,age,a,sd);
            }else if(from=="on"){
                if(_f.st<2)for(var j=(_f.st==1 ? _f.k : 0);j<array_length(_f.linked);j++){
                    var e=_f.linked[j];if(instance_exists(e))s3d_emit(_k,_l,e.x,e.y,rad,90,1,age,a,sd+j);
                }
            }else if(from==_r.effect || from==_r.after){
                for(var j=0;j<array_length(_f.pops);j++){
                    var p=_f.pops[j],u=p.age/_r.tail;
                    s3d_emit(_k,_l,p.x,p.y,rad,0,u,p.age,1,sd+floor(p.x)*.007);
                    if(_l.pass==0 && _r.heat>0 && !_k.flat)fx_heat_disc(p.x,p.y,rad,_r.heat*max(0,1-u));
                }
            }
            break;
        }
        case "payload":{
            var cfg=fm_geschoss_cfg(),rad=cfg.bloom_slow_r;
            if(_f.st==0){
                if(from==_r.gather || from==_r.release)s3d_emit(_k,_l,px,py,rad,_f.dir,1,age,1,sd);
                if(from=="trail")s3d_emit(_k,_l,px,py,min(rad*.7,point_distance(_f.sx,_f.sy,px,py)),_f.dir+180,1,age,.85,sd);
            }else if(from==_r.effect){
                var g=_f.st==1 ? min(1,tm/cfg.bloom_grow) : 1;
                var a=_f.st==1 ? 1 : max(0,1-tm/(_f.st==2 ? .11 : .4));
                s3d_emit(_k,_l,px,py,rad,0,g,age,a,sd);
            }else if(_f.st==2 && from==_r.after)s3d_emit(_k,_l,px,py,_f.br,0,tm/_r.tail,tm,1,sd);
            break;
        }
        case "sweep":{
            var cfg=fm_faecher_cfg(),len=_f.len,aim=_f.aim,a=fm_fade(_f,.045,_r.tail);
            var u=_f.pulse/_r.tail,flash=_f.snapped ? max(0,1-u) : 0;
            if(from==_r.release || from==_r.gather){
                var charge=clamp(tm/cfg.shear_wait,0,1);
                for(var j=-1;j<=1;j+=2){
                    var dir=aim+j*_f.pa,head=from==_r.gather;
                    if(head && charge>=1)continue;
                    var edge_op=_f.snapped && !_f.pierce ? flash : 1;
                    if(j==1 && _f.pa<.01)continue;
                    s3d_emit(_k,_l,px+(head ? lengthdir_x(len,dir) : 0),py+(head ? lengthdir_y(len,dir) : 0),
                        len,dir,charge,age,a*edge_op*(.22+.78*charge),sd+j,.24*flash);
                }
            }else if(flash>0 && (from==_r.effect || from==_r.after)){
                var is_span=_l.move=="span",offset=is_span ? 0 : len*.59;
                s3d_emit(_k,_l,px+lengthdir_x(offset,aim),py+lengthdir_y(offset,aim),is_span ? len : len*.32,aim,u,_f.pulse,flash,sd,flash);
            }
            break;
        }
    }
}
/// Keep depth testing against scenery and earlier actors, never write translucent effects into depth.
function s3d_draw(_f,_w3,_g,_up) {
    if(!S3D_BODIES)return;
    var book=s3d_recipes(),r=undefined;
    for(var i=0;i<array_length(book);i++)if(book[i].sid==_f.sid){r=book[i];break;}
    if(is_undefined(r))return;
    var k=s3d_open(r.el,_w3,_f.x,_f.y,r.sid);k.row=r;
    for(var j=0;j<array_length(r.layers);j++){
        var l=r.layers[j];
        if(l.pass==0 ? _g : _up)s3d_bind(k,r,l,_f);
    }
    s3d_close(k);
}
/// Zero below the threshold, A by default as in spell_var and fmc_fus_on.
function s3d_choice(_key,_level,_rank){
    if(_level<_rank)return 0;
    return fmc_pick(_key,_rank)=="b" ? -1 : 1;
}
/// Resolve the two component spells symmetrically, including a partner outside the active list.
function s3d_choices(_un,_sid){
    var lv=spell_level(_sid),key=lv>=3 ? fmc_variant_key(_sid) : "";
    shader_set_uniform_f(_un.choices,s3d_choice(key,lv,3),s3d_choice(key,lv,6),s3d_choice(key,lv,9));
    if(!variable_global_exists("rx") || array_length(global.rx.fused)==0){
        shader_set_uniform_f(_un.fusion,0,0,0,0);
        return;
    }
    var A=global.active_spells;
    for(var i=0;i<array_length(A);i++){
        var e=A[i];
        if(!variable_struct_exists(e,"fused") || (e.id!=_sid && e.fused!=_sid))continue;
        var ea=rx_spell_element(_sid),eb=rx_spell_element(e.id==_sid ? e.fused : e.id);
        if(ea<0 || eb<0 || ea==eb)continue;
        var fk="x"+rx_key(ea,eb),fr=variable_struct_exists(e,"frank") ? e.frank : 1;
        s3d_rgb(_un.partner,fm_ramp(eb)[1]);
        shader_set_uniform_f(_un.fusion,s3d_choice(fk,fr,3),s3d_choice(fk,fr,6),s3d_choice(fk,fr,9),fr);
        return;
    }
    shader_set_uniform_f(_un.fusion,0,0,0,0);
}
function s3d_open(_el,_w3,_x,_y,_sid){
    var k=s3d_kit(),un=k.u,cols=fm_ramp(_el),prev=matrix_get(matrix_world),old_write=gpu_get_zwriteenable(),old_filter=gpu_get_texfilter();
    k.flat=!_w3;k.flash=fx_flash_k();
    gpu_set_zwriteenable(false);gpu_set_texfilter(true);
    shader_set(sh_skill3d);
    s3d_choices(un,_sid);
    if(_w3){
        var b=global.w3.basis,sun=global.w3.sun;
        shader_set_uniform_f(un.eye,b.cx,b.cy,b.cz);
        if(instance_exists(ObjectPlayer)){
            var pl=ObjectPlayer,hc=b3d_fig(pl.x,pl.y,pl.x,pl.y-PLAYER_CORE_H);
            shader_set_uniform_f(un.hero,hc[0],hc[1],hc[2],1);
        }else shader_set_uniform_f(un.hero,0,0,0,0);
        shader_set_uniform_f(un.sun,sun[0],sun[1],sun[2],k.flash);
    }else{
        shader_set_uniform_f(un.hero,0,0,0,0);
        shader_set_uniform_f(un.eye,_x,_y+500,-900);
        shader_set_uniform_f(un.sun,.55,-.4,-.73,k.flash);
    }
    s3d_rgb(un.core,cols[0]);s3d_rgb(un.lit,cols[1]);s3d_rgb(un.body,cols[2]);s3d_rgb(un.dark,cols[3]);
    k.prev=prev;k.old_filter=old_filter;k.old_write=old_write;
    return k;
}
function s3d_close(_k){
    shader_reset();matrix_set(matrix_world,_k.prev);gpu_set_texfilter(_k.old_filter);gpu_set_zwriteenable(_k.old_write);
}
/// One shot per simulation event, independent of render passes.
function s3d_hit(_sid,_x,_y,_r) {
    var list=s3d_recipes();
    for(var i=0;i<array_length(list);i++)if(list[i].sid==_sid){
        var row=list[i];
        fx_shock(_x,_y,_r,row.shock*fx_flash_k(),row.tail);
        return;
    }
}

/// Anchor source and two coordinated mesh roles. Each row has its own proportions, attack and tail.
/// A recipe draws on the existing timeline. No separate animation clock, balance value or hit area.
function s3d_style(_sid,_el,_bind,_body,_near,_unit,_w,_d,_h,_rise,_tail) {
    return {sid:_sid,el:_el,bind:_bind,gather:"disc",release:_body,effect:_near,after:"erosion",
        unit:_unit,w:_w,d:_d,h:_h,rise:_rise,tail:_tail};
}
function s3d_styles(){
    static styles=[
        s3d_style(401,-1,"missile","blade","wisp",24,2.38,0.39,0.49,0.08,0.23),
        s3d_style(101,0,"fireball","flame","shell",26,1.02,0.96,1.74,0.09,0.33),
        s3d_style(602,2,"thunder","bolt","sun",21,1,0.7,5.2,0.1,0.29),
        s3d_style(603,3,"missile","vortex","bow",19,1,0.89,1.9,0.09,0.3),
        s3d_style(604,4,"boulder","rock","wisp",14,1,1,1.84,0.1,0.39),
        s3d_style(605,5,"missile","sun","wing",11,1,1,0.89,0.06,0.22),
        s3d_style(606,6,"jaws","fangs","wisp",15,1,1,1.33,0.1,0.28),
        s3d_style(402,-1,"shots","blade","arc",17,2.34,0.35,0.42,0.03,0.18),
        s3d_style(610,0,"cone","wake","flame",12,1,1,0.27,0.12,0.3),
        s3d_style(611,1,"shots","shard","spires",11,0.46,0.36,2.35,0.05,0.23),
        s3d_style(613,3,"shots","wing","arc",10,1.25,1,0.56,0.05,0.22),
        s3d_style(614,4,"stones","rock","crown",13,1,1,1.74,0.11,0.23),
        s3d_style(615,5,"stars","sun","wisp",15,1,1,0.95,0.16,0.27),
        s3d_style(616,6,"claw","arc","fangs",12,1,1,0.24,0.04,0.17),
        s3d_style(403,-1,"ray","blade","strip",13,1,1.34,1.75,0.06,0.19),
        s3d_style(620,0,"ray","strip","flame",11,1,1.25,1.24,0.18,0.3),
        s3d_style(123,1,"lance","blade","shard",18,2.25,0.42,0.49,0.08,0.24),
        s3d_style(622,2,"ray","bolt","strip",11,1,1.15,0.76,0.07,0.33),
        s3d_style(623,3,"cuts","bow","wing",16,0.83,1,0.43,0.08,0.19),
        s3d_style(624,4,"fault","fault","strip",17,1,1,2.25,0.32,0.35),
        s3d_style(625,5,"bounce","strip","sun",8,1,0.85,1,0.04,0.32),
        s3d_style(626,6,"ray","strip","arc",10,1,1,1.16,0.2,0.32),
        s3d_style(404,-1,"chain","blade","arc",21,2.05,0.43,0.57,0.02,0.18),
        s3d_style(631,1,"bridge","fault","spires",11,1,0.84,2.26,0.08,0.38),
        s3d_style(103,2,"links","bolt","strip",8,1,0.52,0.38,0.02,0.2),
        s3d_style(633,3,"chain","vortex","wisp",19,0.8,0.88,1.55,0.04,0.24),
        s3d_style(634,4,"chain","rock","crown",16,1,1,1.8,0.08,0.25),
        s3d_style(635,5,"chart","sun","strip",12,1,1,0.96,0.09,0.29),
        s3d_style(636,6,"tether","strip","fangs",10,1,0.66,0.33,0.05,0.31),
        s3d_style(405,-1,"nova","rotor","blade",1,1,1,0.19,0.11,0.23),
        s3d_style(640,0,"wheel","wake","flame",1,1,1,0.21,0.15,0.23),
        s3d_style(104,1,"icewave","spires","disc",1,1,1,0.48,0.2,0.38),
        s3d_style(642,2,"cage","veil","bolt",1,1,1,0.48,0.21,0.23),
        s3d_style(643,3,"cage","wisp","wing",1,1,1,0.38,0.22,0.33),
        s3d_style(644,4,"quake","crown","spires",1,1,1,0.29,0.13,0.22),
        s3d_style(645,5,"nova","sun","veil",1,1,1,0.53,0.19,0.25),
        s3d_style(646,6,"inward","vortex","wisp",1,1,1,0.63,0.39,0.21),
        s3d_style(406,-1,"blades","blade","wing",14,0.37,0.48,4.7,0.05,0.24),
        s3d_style(650,0,"meteor","rock","flame",1,0.43,0.43,0.93,0.19,0.45),
        s3d_style(651,1,"hail","shard","crown",11,0.58,0.55,1.96,0.1,0.24),
        s3d_style(652,2,"storm","cloud","bolt",1,0.84,0.68,0.35,0.24,0.32),
        s3d_style(653,3,"sickles","arc","wing",16,1,1,0.57,0.07,0.21),
        s3d_style(654,4,"scree","rock","spires",13,1,1,1.88,0.06,0.31),
        s3d_style(113,5,"sky","sun","shard",1,0.46,0.46,1.12,0.08,0.27),
        s3d_style(656,6,"eclipse","shell","vortex",1,0.46,0.46,0.93,0.31,0.45),
        s3d_style(407,-1,"pool","rotor","disc",1,0.96,0.96,0.18,0.13,0.33),
        s3d_style(660,0,"pool","flame","crown",1,0.33,0.33,0.78,0.09,0.42),
        s3d_style(661,1,"pool","spires","leaf",1,0.95,0.95,0.27,0.23,0.4),
        s3d_style(662,2,"pool","disc","bolt",1,1,1,0.06,0.1,0.31),
        s3d_style(663,3,"pool","wisp","veil",1,1,1,0.36,0.18,0.32),
        s3d_style(664,4,"pool","vortex","rock",1,0.98,0.98,0.26,0.26,0.39),
        s3d_style(118,5,"judgment","sun","shell",1,1,1,0.32,0.19,0.31),
        s3d_style(666,6,"pool","fangs","vortex",1,0.92,0.92,0.49,0.14,0.35),
        s3d_style(408,-1,"orbit","arc","blade",1,1,1,0.17,0.12,0.28),
        s3d_style(670,0,"orbit","vortex","flame",1,0.89,0.89,2.6,0.19,0.34),
        s3d_style(671,1,"rose","rotor","leaf",1,0.95,0.95,0.51,0.15,0.32),
        s3d_style(672,2,"orbit","wisp","bolt",1,1,1,0.09,0.09,0.28),
        s3d_style(119,3,"whirlwind","blade","arc",12,1.61,0.34,0.39,0.05,0.17),
        s3d_style(674,4,"orbit","wisp","rock",1,1,1,0.19,0.24,0.39),
        s3d_style(675,5,"orbit","sun","wisp",1,0.56,0.56,0.32,0.14,0.23),
        s3d_style(114,6,"gravity","vortex","veil",1,0.92,0.92,0.72,0.28,0.47),
        s3d_style(409,-1,"front","bow","arc",1,1,1,0.12,0.05,0.21),
        s3d_style(680,0,"front","bow","flame",1,1,1,0.27,0.1,0.33),
        s3d_style(681,1,"front","bow","shard",1,1,1,0.29,0.14,0.48),
        s3d_style(682,2,"steps","bolt","sun",1,1,0.58,0.24,0.03,0.23),
        s3d_style(683,3,"front","bow","wing",1,1,1,0.21,0.12,0.28),
        s3d_style(684,4,"front","bow","rock",1,1,1,0.23,0.18,0.32),
        s3d_style(685,5,"front","bow","wisp",1,1,1,0.16,0.08,0.38),
        s3d_style(686,6,"riders","wisp","wing",16,0.91,0.94,2.84,0.1,0.38),
        s3d_style(410,-1,"spirit","veil","arc",30,1,1,0.81,0.14,0.34),
        s3d_style(690,0,"spirit","crown","flame",18,1,1,0.42,0.13,0.27),
        s3d_style(691,1,"pack","spires","wisp",14,0.9,0.84,0.67,0.09,0.32),
        s3d_style(692,2,"spirit","wisp","bolt",17,1,0.98,0.16,0.07,0.23),
        s3d_style(693,3,"flight","wing","arc",23,0.76,1.21,0.59,0.13,0.28),
        s3d_style(694,4,"spirit","spires","rock",25,1,1,0.94,0.24,0.32),
        s3d_style(695,5,"spirit","sun","wing",19,1,1,0.44,0.17,0.44),
        s3d_style(696,6,"flock","wisp","wing",12,1,1,1.44,0.08,0.35),
        s3d_style(501,-1,"aura","disc","blade",1,1,1,0.13,0.14,0.23),
        s3d_style(700,0,"sparks","crown","flame",1,1,1,0.25,0.08,0.33),
        s3d_style(304,1,"frost","disc","spires",1,1,1,0.11,0.19,0.39),
        s3d_style(702,2,"aura","disc","bolt",1,1,1,0.09,0.06,0.26),
        s3d_style(703,3,"aura","wisp","arc",1,1,1,0.18,0.16,0.35),
        s3d_style(704,4,"stonesign","rock","shard",1,1,1,0.66,0.22,0.39),
        s3d_style(705,5,"aura","sun","wisp",1,1,1,0.11,0.18,0.31),
        s3d_style(706,6,"aura","vortex","fangs",1,1,1,0.21,0.21,0.39),
        s3d_style(502,-1,"shield","veil","strip",29,1,0.76,1.6,0.15,0.32),
        s3d_style(710,0,"shield","wisp","flame",29,1,0.81,1.76,0.09,0.38),
        s3d_style(302,1,"guard","spires","shell",31,1,0.81,1.58,0.15,0.28),
        s3d_style(712,2,"shield","strip","bolt",27,1,0.87,0.19,0.06,0.21),
        s3d_style(713,3,"shield","arc","wing",28,1,0.84,1.55,0.09,0.27),
        s3d_style(310,4,"guard","veil","rock",30,1,0.85,1.13,0.21,0.32),
        s3d_style(303,5,"guard","shell","sun",28,1,0.87,2.25,0.16,0.48),
        s3d_style(716,6,"double","wisp","vortex",27,1,0.86,2.1,0.09,0.42),
        s3d_style(503,-1,"pet","wisp","wing",18,1,0.85,0.62,0.07,0.28),
        s3d_style(720,0,"pet","wing","flame",11,0.93,1,0.92,0.06,0.22),
        s3d_style(721,1,"pet","wisp","spires",12,1,0.84,0.63,0.16,0.33),
        s3d_style(722,2,"pet","bolt","sun",15,1,0.73,0.91,0.05,0.19),
        s3d_style(305,3,"ally","wing","wisp",19,1,1,0.74,0.15,0.39),
        s3d_style(311,4,"ally","spires","rock",18,1,1,0.66,0.21,0.37),
        s3d_style(306,5,"ally","sun","wing",12,1,1,0.82,0.14,0.26),
        s3d_style(726,6,"pet","fangs","wisp",13,1,0.8,0.96,0.11,0.35),
        s3d_style(504,-1,"dodge","wing","wing",32,1,1,0.46,0.06,0.19),
        s3d_style(730,0,"trail","flame","crown",11,0.82,0.76,2.11,0.09,0.27),
        s3d_style(731,1,"dodge","spires","leaf",26,1,0.92,1.35,0.12,0.28),
        s3d_style(732,2,"dodge","bolt","wisp",19,1,0.63,0.82,0.05,0.21),
        s3d_style(733,3,"dodge","vortex","wing",24,1,0.88,1.82,0.08,0.32),
        s3d_style(734,4,"dodge","rock","spires",23,1,0.91,1.74,0.12,0.29),
        s3d_style(735,5,"dodge","sun","blade",21,1,1,0.62,0.04,0.31),
        s3d_style(307,6,"ally","wisp","shell",20,1,0.93,1.65,0.1,0.41),
        s3d_style(505,-1,"wall","rotor","blade",1,1,1,0.54,0.11,0.28),
        s3d_style(740,0,"wall","crown","flame",1,1,1,0.6,0.08,0.33),
        s3d_style(741,1,"wall","spires","shard",1,1,1,0.81,0.12,0.36),
        s3d_style(742,2,"wall","wisp","bolt",1,1,1,0.17,0.05,0.22),
        s3d_style(743,3,"wall","vortex","wing",1,1,1,0.72,0.09,0.29),
        s3d_style(308,4,"thorn","spires","arc",24,1,1,0.67,0.12,0.31),
        s3d_style(745,5,"wall","sun","veil",1,1,1,0.35,0.13,0.29),
        s3d_style(746,6,"wall","wisp","fangs",1,1,1,0.63,0.17,0.43)
    ];
    return styles;
}
function s3d_recipe(_id) {
    static by_id=undefined;
    if(is_undefined(by_id)){
        by_id=array_create(747,undefined);
        var book=s3d_styles();
        for(var i=0;i<array_length(book);i++)by_id[book[i].sid]=book[i];
    }
    return _id>0 && _id<array_length(by_id) ? by_id[_id] : undefined;
}

/// Shared casting vocabulary. The same recipe works at a projectile, a summon or an impact.
function s3d_material(_mesh,_el) {
    switch(_mesh){
        case "disc":return 0;
        case "strip":return 4;
        case "bolt":return 3;
        case "flame":return 1;
        case "rock":return 9;
        case "cloud":return 10;
        case "wisp":case "vortex":case "wing":return 8;
    }
    switch(_el){
        case -1:return 7;
        case 0:return 1;
        case 1:return 2;
        case 2:return 6;
        case 3:return 8;
        case 4:return 9;
        default:return 10;
    }
}
function s3d_begin(_r,_w3,_x,_y,_t,_a,_pulse,_sd){
    var k=s3d_open(_r.el,_w3,_x,_y,_r.sid);
    k.row=_r;k.clock=_t;k.amplitude=_a;k.seed=_sd;k.hit=clamp(_pulse,0,1)*k.flash;
    k.submits=0;
    return k;
}
/// Keep the near pieces soft. The main body always uses the extent supplied by the form.
function s3d_piece(_k,_mesh,_x,_y,_z,_dir,_tilt,_w,_d,_h,_alpha,_erode=0,_seed=0,_mat=-1){
    if(_alpha<=.01 || min(_w,_d,_h)<.01 || _k.submits>=48)return;
    var l=_k.slot;
    l.mesh=_mesh;l.mat=_mat<0 ? s3d_material(_mesh,_k.row.el) : _mat;
    l.pass=(_mesh=="disc" || (_z<1 && _h<=1) || _k.row.bind=="pool" && _z==0) ? 0 : 1;
    l.bend=l.mat==3 || l.mat==6 ? 1.65 : (_mesh=="flame" ? .79 : (_mesh=="wake" ? .06 : .52));
    if(_mesh=="bow" && _k.row.bind=="front" && _k.row.el==4)l.bend=-_k.arc_half;
    var gz=(_k.flat ? 0 : w3_floor_z(_x,_y))-.91;
    s3d_mesh(_k,l,_x,_y,gz-_z,_dir,_tilt,_w,_d,_h,_k.clock,_k.seed+_seed,
        _alpha*_k.amplitude,clamp(_erode,0,1),_k.hit);
    _k.submits++;
}
function s3d_body(_k,_x,_y,_z,_dir,_r,_a=1,_tilt=0,_erode=0,_i=0){
    var def=_k.row;
    s3d_piece(_k,def.release,_x,_y,_z,_dir,_tilt,_r*def.w,_r*def.d,_r*def.h,_a,_erode,_i);
}
function s3d_accent(_k,_x,_y,_z,_dir,_r,_a,_i=0){
    var m=_k.row.effect;
    switch(m){
        case "blade":case "bolt":s3d_piece(_k,m,_x,_y,_z,_dir,0,_r*1.52,_r*.121,_r*.103,_a,0,_i);break;
        case "shard":case "leaf":case "flame":s3d_piece(_k,m,_x,_y,_z,_dir,22,_r*.38,_r*.33,_r*1.7,_a,0,_i);break;
        case "hoop":case "arc":s3d_piece(_k,m,_x,_y,_z,_dir,0,_r,_r,_r*.28,_a,0,_i);break;
        case "strip":s3d_piece(_k,m,_x,_y,_z,_dir,0,_r*1.7,_r*.32,1,_a,0,_i);break;
        default:s3d_piece(_k,m,_x,_y,_z,_dir,0,_r,_r,_r*.92,_a,0,_i);break;
    }
}
/// A band between real live anchors, lifted at both ends. The slope is carried in the world matrix.
function s3d_segment(_k,_m,_x,_y,_h,_tx,_ty,_th,_w,_a,_i=0){
    var run=point_distance(_x,_y,_tx,_ty),ang=point_direction(_x,_y,_tx,_ty);
    var sz=point_distance(0,_h,run,_th),pitch=point_direction(0,_h,run,_th);
    if(sz<1)return;
    s3d_piece(_k,_m,_x,_y,_h,ang,pitch,sz,_w,_w*.8,_a,0,_i);
}
function s3d_trace(_k,_x,_y,_tx,_ty,_w,_a,_i=0){
    var r=_k.row,dm=r.release;
    s3d_segment(_k,dm,_x,_y,7,_tx,_ty,7,_w*r.d,_a,_i);
    if(dm=="bolt")s3d_segment(_k,dm,_x,_y,7,_tx,_ty,7,_w*r.d*1.95,.24*_a,_i+.1);
    else if(r.effect=="strip")s3d_segment(_k,"strip",_x,_y,6,_tx,_ty,6,_w*1.45,.52*_a,_i);
    else s3d_accent(_k,_tx,_ty,6,_k.clock*95,_w*1.8,_a,_i);
}
function s3d_fly(_k,_x,_y,_z,_dir,_r,_a,_i=0){
    var m=_k.row.release,tx=_x,ty=_y;
    if(m=="blade"){
        tx-=lengthdir_x(_k.row.w*_r*.74,_dir);ty-=lengthdir_y(_k.row.w*_r*.74,_dir);
    }
    var tilt=(m=="shard" || m=="vortex") ? 92 : 0;
    s3d_piece(_k,"strip",_x,_y,_z,_dir+180,0,_r*2.76,_r*.52,1,.6*_a,0,_i);
    if(_k.row.el<0){
        for(var j=-1;j<=1;j+=2){
            var off=_r*.27*j;
            s3d_piece(_k,"strip",_x+lengthdir_x(off,_dir+90),_y+lengthdir_y(off,_dir+90),_z,
                _dir+180+j*4,0,_r*3.6,_r*.21,1,.65*_a,0,_i+j);
        }
    }
    s3d_body(_k,tx,ty,_z,_dir,_r,_a,tilt,0,_i);
    s3d_accent(_k,_x,_y,_z,_dir+_k.clock*178,_r*.72,.74*_a,_i+2);
}
function s3d_stamp(_k,_x,_y,_r,_dir,_a,_z=0,_i=0){
    var turn=_k.clock*72+_dir;
    s3d_body(_k,_x,_y,_z,_dir,_r,_a,0,0,_i);
    s3d_accent(_k,_x,_y,_z+1,turn,_r*(.58+.29*_k.hit),_a*(.36+.5*_k.hit),_i);
}
function s3d_flare(_k,_x,_y,_r,_u,_i=0){
    if(_u<0 || _u>=1)return;
    var extent=_r*(.23+.77*(1-sqr(1-_u)));
    s3d_piece(_k,"crown",_x,_y,0,83*_u,0,extent,extent,_r*(1.12-.87*_u),.78*(1-_u),_u*.81,_i);
    s3d_accent(_k,_x,_y,_r*_u*.67,79*_u,_r*(1-.38*_u),1-_u,_i);
}
/// A row of raised crests normal to a travelling sector. Use the actual sector limits.
function s3d_front(_k,_f,_rad,_a){
    if(_rad<2 || _a<=.01)return;
    var span=_f.mode==4 ? fm_wl_rock_span(_f,fm_welle_cfg()) : _f.span,ds=_f.dir;
    _k.arc_half=degtorad(span);
    var el=_k.row.el;
    s3d_body(_k,_f.x,_f.y,0,ds,_rad,_a);
    if(el==0 || el==4){
        var breadth=2*_rad*degtorad(span),n=clamp(ceil(breadth/19),5,24);
        var size=min(1,_rad/93),wide=clamp(breadth/n,9,38)*size;
        // The wall grows sideways along the actual moving sector. Stagger crests and wakes.
        for(var j=0;j<n;j++){
            var h=fm_h(j,_k.seed),u=(j+.5)/n;
            var ang=ds+span*(u*2-1),dist=_rad-size*(4+9*h);
            var px=_f.x+lengthdir_x(dist,ang),py=_f.y+lengthdir_y(dist,ang);
            var crest=size*(.72+.57*h+.14*sin(_k.clock*12+j*4.3))*(.7+.3*sin(pi*u));
            if(el==0){
                s3d_piece(_k,"flame",px,py,1,ang,19,wide,wide*1.17,154*crest,_a,0,j);
                if(j mod 2==0)s3d_piece(_k,"flame",px,py,3,ang,-8,wide*.7,wide*.83,83*crest,_a,0,j+43);
            }else{
                s3d_piece(_k,"rock",px,py,1,ang,12*sin(j*4+_k.clock*9),wide,wide*.9,72*crest,_a,0,j);
                if(j mod 2==0)s3d_piece(_k,"strip",px,py,3,ang+180,-22,105*crest,wide*1.9,22,.86*_a,0,j,11);
            }
        }
        return;
    }
    if(el<0)s3d_piece(_k,"bow",_f.x,_f.y,7,ds,0,_rad*.9,_rad*.9,26,.76*_a,0,1);
    for(var i=0;i<7;i++){
        var ang=ds+span*(i-3)/3.35,rr=_rad*.93;
        s3d_accent(_k,_f.x+lengthdir_x(rr,ang),_f.y+lengthdir_y(rr,ang),2,ang,
            min(el<0 ? 32 : 16,rr*(el<0 ? .25 : .116))*(.84+.2*dsin(_k.clock*400+i*77)),_a,i);
    }
}
/// Stable anchors for a scatter of objects. Their simulation owns every position and trigger.
function s3d_bodies(_k,_arr,_rad,_alt,_a){
    for(var i=0;i<array_length(_arr);i++){
        var b=_arr[i];
        if(!is_struct(b) || !variable_struct_exists(b,"x") || !variable_struct_exists(b,"y"))continue;
        if(variable_struct_exists(b,"t") && b.t<0)continue;
        var ht=variable_struct_exists(b,"h") ? b.h : _alt;
        s3d_stamp(_k,b.x,b.y,_rad,_k.clock*66+i*121,_a,ht,i);
    }
}

/// New body pass for active forms. The original ground pass carries precise bounds, paths and shadows.
/// Keep special status markers, secondary targets and the drawn creatures in their existing passes.
function s3d_form(_f,_w3,_L){
    if(!S3D_BODIES)return false;
    if(_L==0 || !variable_struct_exists(_f,"sid"))return false;
    var r=s3d_recipe(_f.sid);
    if(is_undefined(r) || (_f.kind=="strahl" && _f.mode==60))return false;
    var px=_f.x,py=_f.y,age=_f.age,sd=_f.seed,tail=max(.01,r.tail),life=_f.dur;
    var a=fm_fade(_f,r.rise,tail),u=clamp(age/max(.01,life),0,1),rad=r.unit;
    var tick=variable_struct_exists(_f,"t") ? _f.t : age;
    var pulse=variable_struct_exists(_f,"pulse") ? _f.pulse : 9;
    var hit=clamp(1-pulse/tail,0,1),k=s3d_begin(r,_w3,px,py,age,a,hit,sd);
    var dir=variable_struct_exists(_f,"dir") ? _f.dir : (variable_struct_exists(_f,"aim") ? _f.aim : 0);
    var spin=age*114+sd*29,keep=false;
    switch(r.bind){
        case "missile":case "jaws":case "boulder":{
            if(r.bind=="boulder"){
                rad=_f.rr;s3d_body(k,px,py,1,spin,rad,1);
                s3d_accent(k,px,py,rad*.63,spin*2,rad,.69);
            }else if(r.bind=="jaws"){
                rad=fm_geschoss_cfg().maw_r+_f.bites*fm_geschoss_cfg().maw_grow;
                s3d_stamp(k,px,py,rad,dir,1,5);
            }else s3d_fly(k,px,py,10,dir,rad,1);
            if(hit>0)s3d_flare(k,px,py,rad*1.35,1-hit);
            break;
        }
        case "thunder":{
            var strike=age-fm_geschoss_cfg().keil_wait;
            if(strike<0)s3d_accent(k,px,py,0,spin,rad*.65,.82);
            else{
                s3d_segment(k,"bolt",px,py,rad*r.h,px,py,3,5,clamp(1-strike/tail,0,1));
                s3d_flare(k,px,py,rad,strike/tail);
            }
            break;
        }
        case "shots":{
            for(var i=0;i<array_length(_f.shots);i++){
                var h=_f.shots[i];
                if(h.on)s3d_fly(k,h.x,h.y,10,h.dir,rad,1,i);
                else s3d_flare(k,h.x,h.y,rad,h.off/tail,i);
            }
            break;
        }
        case "cone":{
            var reach=_f.len*min(1,tick/r.rise),half=_f.half;
            var wide=lengthdir_y(reach,-half),along=lengthdir_x(reach,half);
            s3d_piece(k,r.release,px,py,4,dir,0,along,wide,reach*r.h,.59);
            for(var i=0;i<9;i++){
                var ang=dir+half*(i-4)/4.3,d=reach*(.42+.48*frac(tick*2+fm_h(i,sd)));
                s3d_accent(k,px+lengthdir_x(d,ang),py+lengthdir_y(d,ang),1,ang,min(19,d*.24),.7,i);
            }
            break;
        }
        case "stones":s3d_bodies(k,_f.rocks,rad,0,.92);break;
        case "stars":s3d_bodies(k,_f.stars,rad,2,.81);keep=true;break;
        case "claw":{
            var c=fm_faecher_cfg();
            for(var i=0;i<c.claw_n;i++){
                var cut=tick-i*c.claw_gap;if(cut<0 || cut>tail)continue;
                var t0=cut/tail;
                s3d_body(k,px,py,9,dir+(i-1)*11+24*t0,_f.reach*(.8+.2*t0),1-t0,0,t0*.55,i);
                s3d_accent(k,px+lengthdir_x(_f.reach*.64,dir),py+lengthdir_y(_f.reach*.64,dir),4,dir,rad,1-t0,i);
            }
            keep=true;break;
        }
        case "ray":case "fault":{
            var c=fm_strahl_cfg(),progress=1,gain=1,w=max(2,_f.w);
            switch(r.el){
                case -1:progress=min(1,age/c.lance_out);break;
                case 0:progress=min(1,tick/c.whip_lash);w=c.whip_w;break;
                case 2:gain=tick<c.gash_wait ? .12+.21*tick/c.gash_wait : 1;w=clamp(w*.28,3.4,6.2);break;
                case 4:progress=min(1,tick/c.rift_open);w+=c.rift_w;break;
                case 6:progress=min(1,tick/c.reap_sweep);gain=clamp(1-(tick-c.reap_sweep)/.35,0,1);keep=true;break;
            }
            var ex=lerp(px,_f.bx,progress),ey=lerp(py,_f.by,progress);
            if(r.el==2 && tick>=c.gash_wait){
                var fade=clamp(1-(tick-c.gash_wait)/tail,0,1);
                for(var j=1;j<=6;j++){
                    var t0=j/7,sx=lerp(px,ex,t0),sy=lerp(py,ey,t0);
                    var off=_f.w*(j mod 2==0 ? 1 : -1);
                    s3d_segment(k,"bolt",sx,sy,7,sx+lengthdir_x(off,dir+90),sy+lengthdir_y(off,dir+90),26+fm_h(j,sd)*38,3.3,fade,j);
                }
            }
            if(r.bind=="fault"){
                // One moving seam with fine, lifted silt. Both layers follow the actual fissure.
                var extent=_f.len*progress,lift=_f.st==1 ? min(1,_f.pulse/.4) : 0;
                s3d_piece(k,"strip",px,py,1,dir,0,extent,w,4,.79,0,0,11);
                s3d_piece(k,"strip",px,py,2+lift*6,dir,0,extent,w*(.78+lift*.32),13+lift*14,.58,lift*.41,7,11);
            }else{
                s3d_trace(k,px,py,ex,ey,w,gain);
                if(r.el<0)s3d_piece(k,"wing",ex,ey,9,dir,0,27,22,18,.9*gain);
                if(r.el==0)for(var j=1;j<=7;j++){
                    var t0=frac(j/7+tick*2);
                    s3d_accent(k,lerp(px,ex,t0),lerp(py,ey,t0),3,dir,7+t0*6,.83,j);
                }
            }
            break;
        }
        case "cuts":{
            for(var i=0;i<array_length(_f.fr);i++){
                var d=_f.fr[i];if(d<=0 || d>=_f.len)continue;
                var off=(fm_h(i,sd)-.5)*_f.w*1.6;
                s3d_stamp(k,px+lengthdir_x(d,dir)+lengthdir_x(off,dir+90),py+lengthdir_y(d,dir)+lengthdir_y(off,dir+90),rad,dir,.92,6,i);
            }
            break;
        }
        case "bounce":{
            var c=fm_strahl_cfg();
            for(var i=0;i<_f.done;i++){
                var p=_f.segs[i],fade=clamp(1-(tick-i*c.mir_gap)/c.mir_s,0,1);
                s3d_trace(k,p[0],p[1],p[2],p[3],_f.w,fade,i);
            }
            break;
        }
        case "chain":case "bridge":case "chart":case "tether":{
            if(r.bind=="bridge"){
                for(var i=0;i<array_length(_f.walls);i++){
                    var wall=_f.walls[i],d=point_distance(wall[0],wall[1],wall[2],wall[3]);
                    var ang=point_direction(wall[0],wall[1],wall[2],wall[3]);
                    s3d_piece(k,"fault",wall[0],wall[1],0,ang,0,d,rad*r.d,rad*r.h*min(1,wall[4]/r.rise),.96,0,i);
                    s3d_accent(k,wall[2],wall[3],0,ang,rad,.77,i);
                }
                keep=true;
            }else if(r.bind=="tether"){
                for(var i=1;i<array_length(_f.links);i++){
                    var p=_f.links[i-1],q=_f.links[i];
                    s3d_trace(k,p.x,p.y,q.x,q.y,rad,.83,i);
                }
                keep=true;
            }else if(r.bind=="chart"){
                for(var i=1;i<array_length(_f.pts);i++){
                    var p=_f.pts[i];
                    s3d_stamp(k,p[0],p[1],rad,spin,.96,8,i);
                }
                keep=true;
            }else{
                var elevation=variable_struct_exists(_f,"h") ? _f.h : 9;
                if(variable_struct_exists(_f,"r"))rad=r.el<0 ? max(_f.r,r.unit) : _f.r;
                if(_f.st!=9)s3d_fly(k,px,py,elevation,dir,rad,1);
                keep=r.el==3;
            }
            break;
        }

        case "wheel":case "cage":case "nova":case "quake":case "inward":{
            var c=fm_nova_cfg(),reach=_f.r*min(1,age/c.grow);
            switch(r.bind){
                case "wheel":{
                    var len=_f.r*min(1,age/.15);
                    for(var i=0;i<c.wheel_spokes;i++){
                        var ang=_f.rot+i*360/c.wheel_spokes;
                        s3d_piece(k,"wake",px,py,1,ang,0,len,c.wheel_w*2,8+len*r.h,.43,0,i);
                        s3d_accent(k,px+lengthdir_x(len*.86,ang),py+lengthdir_y(len*.86,ang),2,ang,12,.68,i);
                    }
                    break;
                }
                case "quake":{
                    for(var i=0;i<3;i++){
                        var ph=(age-c.quake_at[i])/.5;if(ph<0 || ph>=1)continue;
                        rad=_f.r*c.quake_r[i];
                        s3d_body(k,px,py,0,i*37,rad,1-ph,0,ph*.66,i);
                        s3d_piece(k,r.effect,px,py,0,i*37,0,rad,rad,rad*.32*sin(pi*ph),1-ph,0,i);
                    }
                    break;
                }
                case "cage":{
                    rad=_f.cr*min(1,age/c.grow);
                    s3d_body(k,px,py,0,spin,rad,.35);
                    if(r.el==2)for(var j=0;j<7;j++){
                        var ang=j*360/7+17,tx=px+lengthdir_x(rad,ang),ty=py+lengthdir_y(rad,ang);
                        s3d_segment(k,"bolt",tx,ty,3,tx,ty,rad*.45,2.1,.69,j);
                    }
                    keep=true;break;
                }
                case "inward":s3d_stamp(k,px,py,max(1,_f.r*(1-u)),-spin,.83);keep=true;break;
                default:{
                    s3d_stamp(k,px,py,reach,spin,.69);
                    if(r.el<0)for(var j=0;j<8;j++){
                        var ang=spin+j*45;
                        s3d_piece(k,"blade",px,py,7,ang,-14,reach,reach*.11,reach*.13,.91,0,j);
                    }
                    keep=r.el==5;break;
                }
            }
            break;
        }
        case "blades":case "hail":case "sickles":case "scree":{
            var c=fm_regen_cfg();
            var fall=r.el==-1 ? c.blade_fall : (r.el==1 ? c.hail_fall : (r.el==3 ? c.sickle_fall : c.scree_fall));
            for(var i=0;i<array_length(_f.drops);i++){
                var d=_f.drops[i],ph=(tick-d.at)/fall;if(ph<0)continue;
                var rr=r.el==4 ? d.rad : rad;
                if(r.el==-1){
                    var fade=clamp(1-(ph-1)*fall/tail,0,1);
                    if(fade<=.01)continue;
                    var z=138*max(0,1-sqr(ph)),len=rad*r.h*(.82+.24*fm_h(i,sd)),ang=90+dsin(i*139)*24;
                    // Blade points down. Its tip and hot splash meet at the hit position.
                    s3d_piece(k,"strip",d.x,d.y,z,ang,-90,len*1.85,rad*.85,1,.66*fade,0,i,13);
                    s3d_piece(k,"blade",d.x,d.y,z+len,ang,90,len,rad*r.d,rad*r.w,.99*fade,0,i);
                    s3d_piece(k,"blade",d.x-rad,d.y,z+len*.85,0,0,rad*2,2.4,4,.96*fade,0,i);
                    if(ph>=1)s3d_flare(k,d.x,d.y,rad*1.87,1-fade,i);
                }else if(ph<=1){
                    var z=138*(1-sqr(ph));
                    s3d_body(k,d.x,d.y,z,dir+ph*70,rr,.96,0,0,i);
                }else if((r.el==3 || r.el==4) && d.st==1)s3d_body(k,d.x,d.y,2,dir+spin,rr,.91,0,0,i);
                else s3d_flare(k,d.x,d.y,rr*1.14,(ph-1)*fall/tail,i);
            }
            keep=r.el==1;break;
        }
        case "meteor":case "eclipse":{
            var c=fm_regen_cfg(),moon=r.bind=="eclipse",wait=moon ? c.moon_s : c.star_wait;
            var ph=clamp(tick/wait,0,1),rad=_f.R;
            if(tick<wait){
                var z=140*(1-sqr(ph));
                s3d_body(k,px,py,z,spin,rad,.95);
                s3d_accent(k,px,py,z+6,-spin,rad*.54,.76);
            }else{
                s3d_flare(k,px,py,rad,(tick-wait)/.5);
                if(!moon)s3d_piece(k,"crown",px,py,0,spin*.24,0,rad*.7,rad*.7,22,.58);
            }
            break;
        }
        case "storm":{
            var ht=fm_regen_cfg().cloud_h;
            s3d_body(k,px,py,ht,spin*.15,_f.R,.27);
            for(var i=0;i<array_length(_f.bolts);i++){
                var b=_f.bolts[i],fade=1-b.age/.22;
                s3d_segment(k,"bolt",px+clamp(b.x-px,-16,16),py,ht,b.x,b.y,6,3.8,fade,i);
                s3d_flare(k,b.x,b.y,13,1-fade,i);
            }
            break;
        }
        case "pool":{
            rad=_f.dr*min(1,age/r.rise);
            var active=.52+.22*hit;
            if(r.el<0){
                s3d_piece(k,"disc",px,py,0,0,0,rad,rad,1,.29);
                for(var j=0;j<6;j++){
                    var ang=spin*.26+j*60;
                    s3d_piece(k,"blade",px+lengthdir_x(rad*.58,ang),py+lengthdir_y(rad*.58,ang),
                        1,ang,-58,rad*(.44+.27*hit),rad*.09,rad*.11,.8,0,j);
                }
            }
            s3d_body(k,px,py,0,r.el==1 ? sd : spin*.26,rad,active);
            if(r.el==0){
                for(var j=0;j<5;j++){
                    var ang=j*72+sd*9;
                    s3d_piece(k,"flame",px+lengthdir_x(rad*.61,ang),py+lengthdir_y(rad*.61,ang),0,ang,6,
                        rad*.124,rad*.126,rad*(.32+.12*dsin(ang+age*380)),active*.68,0,j);
                }
            }else if(r.el==2){
                for(var j=0;j<4;j++){
                    var ang=j*90+spin;
                    s3d_segment(k,"bolt",px+lengthdir_x(rad,ang),py+lengthdir_y(rad,ang),4,
                        px+lengthdir_x(rad,ang+90),py+lengthdir_y(rad,ang+90),4,2,active,j);
                }
            }else s3d_accent(k,px,py,1,-spin*.38,rad*.74,active*.8);
            keep=true;break;
        }
        case "rose":case "orbit":{
            var c=fm_wirbel_cfg();rad=r.el==0 ? _f.rr : _f.r;
            if(r.el==-1)rad*=c.top_r;
            if(r.el==4)rad=c.moon_orbit;
            if(tick<_f.life)s3d_body(k,px,py,1,_f.rot,rad,r.bind=="rose" ? .2 : (r.el==2 ? .4 : .65));
            if(r.bind=="rose"){
                if(tick<_f.life)for(var i=0;i<c.rose_arms;i++){
                    var ang=_f.rot+i*360/c.rose_arms;
                    s3d_piece(k,"leaf",px,py,1,ang,0,rad*.79,rad*.13,rad*.28,.44,0,i);
                }
                for(var i=0;i<array_length(_f.shards);i++){
                    var q=_f.shards[i];s3d_piece(k,"shard",q.x,q.y,8,q.dir,90,5,4,16,.91,0,i);
                }
            }else if(r.el==-1){
                for(var i=0;i<4;i++){
                    var ang=_f.rot+i*90;
                    s3d_piece(k,"blade",px,py,8,ang,0,rad,rad*.185,rad*.18,.99,0,i);
                }
            }else if(r.el==2){
                var dx=lengthdir_x(rad,_f.rot),dy=lengthdir_y(rad,_f.rot);
                s3d_segment(k,"bolt",px-dx,py-dy,8,px+dx,py+dy,8,min(6,c.dyn_w*.52),.78);
            }else if(r.el==4){
                for(var i=0;i<c.moon_n;i++){
                    var ang=_f.rot+i*360/c.moon_n;
                    s3d_accent(k,px+lengthdir_x(rad,ang),py+lengthdir_y(rad,ang),8,ang,12,.92,i);
                }
            }else if(r.el==5){s3d_bodies(k,_f.stars,11,6,.86);keep=true;}
            else if(tick<_f.life)s3d_accent(k,px,py,3,-_f.rot,rad*.67,.8);
            keep=keep || r.el==0;break;
        }
        case "front":{
            s3d_front(k,_f,_f.rw,.83);
            if(r.el==-1)s3d_front(k,_f,_f.r2,.61);
            keep=r.el==0 || r.el==1 || r.el==3;break;
        }
        case "steps":{
            for(var i=0;i<array_length(_f.rows);i++){
                var row=_f.rows[i],fade=1-row.age/.33;if(fade<=0)continue;
                for(var j=0;j<array_length(row.pts);j++){
                    var p=row.pts[j];
                    s3d_segment(k,r.release,p[0],p[1],54,p[0],p[1],3,3,fade,j);
                    s3d_accent(k,p[0],p[1],0,j*54,11,fade,j);
                }
            }
            break;
        }
        case "riders":{
            for(var i=0;i<array_length(_f.riders);i++){
                var q=_f.riders[i],fade=q.st==0 ? 1 : clamp(1-q.t/.25,0,1);
                s3d_stamp(k,q.x,q.y,rad,dir,fade,4,i);
                s3d_piece(k,"strip",q.x,q.y,10,dir+180,0,rad*2.9,rad*.67,1,.6*fade,0,i);
            }
            keep=true;break;
        }
        case "spirit":case "flight":case "pack":case "flock":{
            if(r.bind=="pack" || r.bind=="flock")s3d_bodies(k,r.bind=="pack" ? _f.wolves : _f.birds,rad,r.bind=="pack" ? 1 : 22,.45+.37*hit);
            else if(r.bind=="flight"){
                s3d_body(k,px,py,_f.fz,_f.ang+90,rad*(1+.14*sin(age*12)),.68);
                s3d_accent(k,px,py,_f.fz*.86,_f.ang,rad*.86,.44);
            }else if(r.el==4){
                if(_f.st==1)s3d_piece(k,"fault",px,py,0,point_direction(px,py,_f.bx,_f.by),0,28,8,12,.58);
                if(_f.st==2){
                    var rr=fm_wesen_cfg().worm_r;
                    s3d_stamp(k,px,py,rr,spin*.38,.55+.37*hit);
                    s3d_flare(k,px,py,rr,_f.t/.4);
                }
            }else s3d_stamp(k,px,py,rad,spin*.38,r.el==5 ? .36+.29*hit : .57+.37*hit,_f.hz);
            keep=true;break;
        }
        default:keep=true;break;
    }
    if(!keep && variable_struct_exists(_f,"pops")){
        for(var j=0;j<array_length(_f.pops);j++){
            var p=_f.pops[j];if(is_struct(p) && variable_struct_exists(p,"age") && variable_struct_exists(p,"x"))
                s3d_flare(k,p.x,p.y,13,p.age/tail,j);
        }
    }
    s3d_close(k);
    if(_w3)w3_ground();
    return !keep;
}

/// Existing passive states decide whether anything is present. Pulses are read, never generated by drawing.
function s3d_passive(_form,_el,_state,_pl,_time,_w3,_back,_L){
    if(!S3D_BODIES)return;
    if(_back || _L==0 || _el< -1)return;
    var sid=_el<0 ? _form : fm_fassung(_form,_el);
    var r=s3d_recipe(sid);
    if(is_undefined(r))return;
    if(_form==502 && _state.cur<=0 && !is_struct(_state.twin) && array_length(_state.zaps)==0)return;
    if(_form==504 && !_state.on && !is_struct(_state.img) && !is_struct(_state.zap) && array_length(_state.trail)==0 && array_length(_state.stars)==0 && _state.land<=0)return;
    var hx=_pl.x,hy=_pl.y,hero=fm_hero_k(),spin=_time*56,amt=.72;
    var k=s3d_begin(r,_w3,hx,hy,_time,amt,0,_form*.13),rad=r.unit;
    switch(_form){
        case 501:{
            var c=fm_aura_cfg();rad=_state.r;k.hit=clamp(_state.pulse/.25,0,1)*k.flash;
            if(r.bind=="stonesign"){
                for(var i=0;i<c.stone_n;i++){
                    var ang=45+i*360/c.stone_n;
                    s3d_stamp(k,hx+lengthdir_x(rad*c.stone_orbit,ang),hy+lengthdir_y(rad*c.stone_orbit,ang),
                        c.stone_r,ang,.91,1,i);
                }
            }else if(r.bind=="sparks"){
                for(var i=0;i<array_length(_state.fires);i++){
                    var p=_state.fires[i],fade=clamp(min(p.age/r.rise,(c.fire_s-p.age)/r.tail),0,1);
                    s3d_stamp(k,p.x,p.y,c.fire_r,spin,fade,0,i);
                }
                s3d_piece(k,"wisp",hx,hy,2,spin,0,rad,rad,12,.34);
            }else{
                s3d_body(k,hx,hy,1,spin,rad,.32+.43*k.hit);
                if(_el==5)s3d_accent(k,hx,hy,53*hero,spin,11,.86);
                else for(var j=0;j<4;j++){
                    var ang=j*90-spin;
                    if(_el==2)s3d_segment(k,"bolt",hx+lengthdir_x(rad*.89,ang),hy+lengthdir_y(rad*.89,ang),3,
                        hx+lengthdir_x(rad*.85,ang+33),hy+lengthdir_y(rad*.85,ang+33),8,2.4,.84+.15*k.hit,j);
                    else s3d_accent(k,hx+lengthdir_x(rad*.91,ang),hy+lengthdir_y(rad*.91,ang),3,ang+90,
                        (_el<0 ? min(25,rad*.28) : min(12,rad*.15)),.53+.32*k.hit,j);
                }
            }
            break;
        }
        case 502:{
            k.hit=clamp(_state.flash/.25,0,1)*k.flash;
            if(_state.cur>0){
                var ratio=clamp(_state.cur/max(1,_state.max),0,1);
                s3d_guard(k,hx,hy,hero,.62+.35*ratio);
            }
            for(var j=0;j<array_length(_state.zaps);j++){
                var zap=_state.zaps[j];if(zap.age<0)continue;
                s3d_segment(k,"bolt",zap.x0,zap.y0,zap.h0,zap.x1,zap.y1,zap.h1,3.8,1-zap.age/.22,j);
            }
            if(is_struct(_state.twin)){
                var tw=_state.twin;
                s3d_piece(k,"wisp",tw.x,tw.y,1,-spin,0,16*hero,12*hero,19*hero,.34*clamp(tw.left/r.tail,0,1));
            }
            break;
        }
        case 503:{
            var px=_state.x,py=_state.y,ht=_state.hz,ang=_state.face<0 ? 180 : 0;
            k.hit=clamp(_state.show/.2,0,1)*k.flash;
            if(_el==2){
                if(_state.show>0){
                    px=_state.zx;py=_state.zy;
                    var drop=clamp((_state.show-fm_begleiter_cfg().wiesel_show+.22)/.22,0,1);
                    s3d_segment(k,"bolt",px,py,150,px,py,3,4,drop);
                    s3d_accent(k,px,py,1,spin,18,k.hit);
                }else s3d_accent(k,hx+lengthdir_x(14,spin),hy+lengthdir_y(14,spin),3,spin,5,.64);
            }else s3d_stamp(k,px,py,rad,ang,.58+.35*k.hit,ht);
            break;
        }
        case 504:{
            if(_state.on && _pl.dodge_timer>0){
                var dir=_state.dir;
                if(_el<0)s3d_segment(k,"strip",_state.x,_state.y,2,hx,hy,11,rad*.78,.93);
                if(_el==2)s3d_segment(k,r.release,_state.x,_state.y,9,hx,hy,9,3.8,.89);
                else s3d_stamp(k,hx,hy,rad*hero,dir,.83,3);
            }
            if(is_struct(_state.img)){
                var im=_state.img;
                s3d_stamp(k,im.x,im.y,rad,spin*.3,clamp(im.left/.29,0,1));
            }
            if(is_struct(_state.zap)){
                var zap=_state.zap;
                s3d_segment(k,"bolt",zap.x0,zap.y0,16,zap.x1,zap.y1,16,5,1-zap.age/.25);
            }
            if(_state.land>0)s3d_flare(k,_state.px,_state.py,fm_schritt_cfg().luft_r,1-_state.land/.4);
            for(var i=0;i<array_length(_state.trail);i+=2){
                var p=_state.trail[i];s3d_stamp(k,p.x,p.y,rad,p.seed*90,clamp(p.left/.4,0,1),0,i);
            }
            for(var j=0;j<array_length(_state.stars);j++){
                var star=_state.stars[j];s3d_stamp(k,star.x,star.y,12,spin,clamp(star.left/.5,0,1),1,j);
            }
            break;
        }
        case 505:{
            var c=fm_wall_cfg();rad=c.ring*hero;k.hit=clamp(_state.flash/.3,0,1)*k.flash;
            // Launched thorns, counterattacks and lifted targets retain their gameplay positions.
            for(var j=0;j<array_length(_state.needles);j++){
                var n=_state.needles[j];
                s3d_piece(k,"shard",n.x,n.y,9,n.dir,90,3.1,3.1,17,.94,0,j);
            }
            for(var j=0;j<array_length(_state.jets);j++){
                var jet=_state.jets[j],fade=1-jet.age/.3;
                s3d_piece(k,"wake",jet.x,jet.y,7,jet.dir,0,jet.len,c.stich_w,19,fade,0,j);
                s3d_piece(k,"flame",jet.x+lengthdir_x(jet.len*.7,jet.dir),jet.y+lengthdir_y(jet.len*.7,jet.dir),1,jet.dir,42,12,10,52,fade,0,j);
            }
            for(var j=0;j<array_length(_state.bolts);j++){
                var b=_state.bolts[j];
                s3d_segment(k,"bolt",b.x,b.y,132,b.x,b.y,1,6,1-b.age/.25,j);
                s3d_flare(k,b.x,b.y,21,b.age/.25,j);
            }
            for(var j=0;j<array_length(_state.lifted);j++){
                var lift=_state.lifted[j];if(!instance_exists(lift.e))continue;
                s3d_piece(k,"vortex",lift.e.x,lift.e.y,0,spin,0,15,15,c.hebe_h,.74*(1-lift.t/c.hebe_s),0,j);
            }
            if(_el==6 && _state.flash>0)s3d_flare(k,hx,hy,rad*1.1,1-_state.flash/.3);
            var count=_el==6 ? _state.souls : 4;
            if(_el!=6 || count>0)s3d_body(k,hx,hy,1,_el==1 ? 12 : spin,rad,.48+.4*k.hit);
            for(var i=0;i<count;i++){
                var ang=i*360/count+(_el==1 ? 12 : spin);
                s3d_accent(k,hx+lengthdir_x(rad,ang),hy+lengthdir_y(rad,ang),3,ang,_el<0 ? 21 : 8,.78,i);
            }
            break;
        }
    }
    s3d_close(k);
    if(_w3)w3_ground();
}
/// Older elemental abilities have independent controllers. Pass their actual field, actor or flight segment here.
// The quiet centre stays clear of the animation. Both rims scale with the live hero.
function s3d_guard(_k,_x,_y,_scale,_a){
    var el=_k.row.el,ht=(62+3*dsin(_k.clock*168))*_scale;
    var gap=(31+_k.hit*3+el*.48)*_scale;
    for(var side=-1;side<=1;side+=2){
        var dir=side*90;
        s3d_piece(_k,"strip",_x,_y,2,dir,-90,ht,gap,1,_a+.2*_k.hit,0,side,14);
        var ph=frac(_k.clock*.64+side*.28);
        var tx=_x+side*gap*(.77+.22*sin(pi*ph));
        if(el==0)s3d_piece(_k,"flame",_x+side*gap*.79,_y,0,dir,0,6,6,ht*.41,.75,0,side);
        else if(el==2)s3d_piece(_k,"bolt",tx,_y,ph*ht*.73,dir,-90,ht*.21,1,1,.71,0,side);
        else s3d_piece(_k,el==4 ? "rock" : "shard",tx,_y,ph*ht*.87,dir,0,2.4,2.4,8+_k.hit*6,.78*sin(pi*ph),0,side);
    }
}
function s3d_legacy(_sid,_x,_y,_r,_dir,_t,_a,_h=0,_end_x=undefined,_end_y=undefined){
    if(!S3D_BODIES)return;
    if(_a<=.01)return;
    var r=s3d_recipe(_sid);if(is_undefined(r))return;
    var k=s3d_begin(r,w3_on(),_x,_y,_t,_a,0,_sid*.14);
    var rad=_r>0 ? _r : r.unit,spin=_t*90;
    switch(r.bind){
        case "links":s3d_trace(k,_x,_y,_end_x,_end_y,rad,1);break;
        case "fireball":{
            var tx=_x,ty=_y;
            var extent=rad*(1+.036*sin(_t*14));
            s3d_piece(k,"disc",tx,ty,0,_dir,0,extent*1.65,extent*1.26,1,.32,0,0,15);
            s3d_piece(k,"strip",tx,ty,rad,_dir+180,0,rad*4.4,rad,1,.74);
            for(var j=-2;j<=2;j++){
                var off=j*rad*.28;
                s3d_piece(k,"flame",tx+lengthdir_x(off,_dir+90),ty+lengthdir_y(off,_dir+90),
                    rad+sin(j*3.9)*rad*.34,_dir,86,rad*.66,rad*.6,rad*(3.74-.65*abs(j)),.94,0,j);
            }
            s3d_piece(k,"shell",tx,ty,1,_dir,0,extent,extent,extent*2,1,0,0,12);
            break;
        }
        case "lance":case "whirlwind":s3d_fly(k,_x,_y,_h,_dir,rad,1);break;
        case "icewave":s3d_body(k,_x,_y,0,_dir,rad,.56);s3d_accent(k,_x,_y,2,spin,rad,.41);break;
        case "sky":s3d_body(k,_x,_y,2,spin,rad,.61);s3d_piece(k,"shard",_x,_y,_h,0,0,rad*.31,rad*.31,rad,.93);break;
        case "judgment":{
            var impact=clamp(1-abs(_t-.72)/.28,0,1),reach=min(34,rad*.51);
            s3d_piece(k,"disc",_x,_y,0,0,0,rad,rad,1,.16+.15*impact);
            for(var j=0;j<7;j++){
                var ang=j*137.5+spin*.18,rr=reach*sqrt(j/6);
                var tx=_x+lengthdir_x(rr,ang),ty=_y+lengthdir_y(rr,ang);
                var ph=clamp((_t-.075*j)*4.3,0,1),ht=(78+53*fm_h(j,18))*(.5+.5*ph);
                var w=(j==0 ? 5 : 2.4)+impact*1.8;
                s3d_piece(k,"strip",tx,ty,2+(1-ph)*67,90,-89,ht,w,1,ph*(.73+.27*impact),0,j,13);
                s3d_piece(k,"disc",tx,ty,0,ang,0,2*w,2*w,1,ph*.31);
            }
            break;
        }
        case "gravity":s3d_body(k,_x,_y,0,-spin,rad,.4);s3d_accent(k,_x,_y,2,spin,rad*.38,.43);break;
        case "frost":s3d_body(k,_x,_y,1,spin,rad,.53);s3d_piece(k,"spires",_x,_y,0,-spin*.27,0,rad,rad,13,.61);break;
        case "guard":s3d_guard(k,_x,_y,fm_hero_k(),1);break;
        case "thorn":s3d_body(k,_x,_y,1,spin*.4,rad,.61);s3d_accent(k,_x,_y,4,spin,rad*.72,.39);break;
        case "ally":s3d_stamp(k,_x,_y,rad,_dir,.63,_h);break;
    }
    s3d_close(k);
}
function s3d_classic_passives(_pl,_st,_t){
    var px=_pl.x,py=_pl.y,sb=_st.burst,sl=_st.life;
    if(sb.cur>0 && sb.max>0)s3d_legacy(302,px,py,0,0,_t,.38+.46*sb.cur/sb.max);
    if(sl.cur>0 && sl.max>0)s3d_legacy(303,px,py,0,0,_t,.36+.42*sl.cur/sl.max);
    if(spell_level(308)>0)s3d_legacy(308,px,py,0,0,_t,.71);
    if(_st.stag.active)s3d_legacy(305,_st.stag.x,_st.stag.y,0,_st.stag.dir,_t,.81);
    if(_st.fairy.active)s3d_legacy(306,_st.fairy.x,_st.fairy.y,0,_t*55,_t,.93);
    if(variable_struct_exists(_st,"stag2") && is_struct(_st.stag2) && _st.stag2.active)s3d_legacy(305,_st.stag2.x,_st.stag2.y,0,_st.stag2.dir,_t,.81);
    if(variable_struct_exists(_st,"fairy2") && is_struct(_st.fairy2) && _st.fairy2.active)s3d_legacy(306,_st.fairy2.x,_st.fairy2.y,0,_t*55,_t,.93);
    var lv=spell_level(304);
    if(lv>0)s3d_legacy(304,px,py,pv3_values(304,lv).radius,0,_t,.72);
    if(!variable_struct_exists(_st,"ab3"))return;
    var other_state=_st.ab3;
    var lb=spell_level(310);
    if(lb>0 && other_state.still>=(spell_var(310,"quick") ? .3 : ab3_pv_values(310,lb).still))s3d_legacy(310,px,py,0,0,_t,.9);
    if(other_state.dodge_t>global.round_seconds){
        var left=clamp((other_state.dodge_t-global.round_seconds)*2,0,1);
        s3d_legacy(307,px,py,18+(1-left)*26,_pl.dodge_direction,_t,left,4+12*(1-left));
    }
    if(other_state.decoy.t>0)s3d_legacy(307,other_state.decoy.x,other_state.decoy.y,0,-_t*90,_t,clamp(other_state.decoy.t/.4,0,1));
    for(var i=0;i<array_length(other_state.golems);i++){
        var g=other_state.golems[i];if(g.hp>0)s3d_legacy(311,g.x,g.y,0,g.age*38,g.age,.88);
    }
}

/// Read existing flight paths and pulse clocks. Drawing must not advance any simulation.
function s3d_classics(){
    if(!S3D_BODIES)return;
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,t=current_time*.001;
    if(variable_instance_exists(pl,"pv3") && is_struct(pl.pv3))s3d_classic_passives(pl,pl.pv3,t);
    with(ObjectFireball){
        if(spell_id==101 && (!variable_instance_exists(id,"class_weapon_v2") || !class_weapon_v2))
            s3d_legacy(101,x,y+10,0,direction,t,1,7);
    }
    if(variable_global_exists("chain_segments"))for(var i=0;i<array_length(global.chain_segments);i++){
        var e=global.chain_segments[i];
        if(!variable_struct_exists(e,"source_spell") || e.source_spell!=103)continue;
        s3d_legacy(103,e.ax,e.ay,0,0,t,clamp(e.life/e.total,0,1),0,e.bx,e.by);
    }
    if(variable_global_exists("combat_effects"))for(var i=0;i<array_length(global.combat_effects);i++){
        var e=global.combat_effects[i];
        if(e.style=="icewave"){
            var p=1-e.life/e.total;
            s3d_legacy(104,e.x,e.y+10,e.radius*min(1,p*2.7),0,p,1-p);
        }
    }
    var A=global.ab3;
    if(A.whirl_t>0 && spell_level(119)>0){
        var reach=ab3_whirl_radius(A);
        for(var j=0;j<3;j++){
            var ang=A.whirl_ang+j*120;
            s3d_legacy(119,pl.x+lengthdir_x(reach,ang),pl.y+lengthdir_y(reach*.75,ang),0,ang+90,t,.95,10);
        }
    }
    for(var i=0;i<array_length(global.spell_fields);i++){
        var f=global.spell_fields[i];
        if(f.sid!=114 && f.sid!=118 && f.sid!=123 && f.sid!=113)continue;
        var r=s3d_recipe(f.sid),a=min(1,f.age/r.rise)*clamp((f.duration-f.age)/r.tail,0,1);
        switch(f.kind){
            case "verdict":case "gravity":s3d_legacy(f.sid,f.x,f.y+10,f.radius,f.angle,f.age,a);break;
            case "flance":{
                var dir=f.back ? point_direction(f.x,f.y,pl.x,pl.y-10) : f.angle;
                s3d_legacy(123,f.x,f.y+10,f.radius,dir,f.age,a,10);break;
            }
            case "meteor":{
                if(f.ticks>=f.count)break;
                var pt=spell_meteor_point(f,f.ticks),gap=variable_struct_exists(f,"gap") ? f.gap : .35;
                var age=f.age-(variable_struct_exists(f,"cycle") ? f.cycle : 0);
                var fall=clamp((.28+f.ticks*gap-age)/max(.01,gap),0,1);
                s3d_legacy(113,pt[0],pt[1]+10,f.radius,0,f.age,a,160*fall);
                break;
            }
        }
    }
}
