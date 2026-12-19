"use strict";
const {make,pose,roles,norm,cross,mul,sub,vadd,dot,rot,eul,qm,frac}=Studie;
const canvas=document.querySelector('canvas'), gl=canvas.getContext('webgl2',{alpha:false,antialias:true,preserveDrawingBuffer:true,stencil:true});
if(!gl) {document.body.classList.add('fallback');throw Error('WebGL 2 fehlt');}
const programs={};
function program(key,v,f){
 let p=gl.createProgram();
 for(let [source,type] of [[v,gl.VERTEX_SHADER],[f,gl.FRAGMENT_SHADER]]){
  let s=gl.createShader(type);gl.shaderSource(s,'#version 300 es\nprecision highp float; precision highp int;\n'+source);
  gl.compileShader(s);if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(s));
  gl.attachShader(p,s);
 }
 gl.linkProgram(p);if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));
 return programs[key]=p;
}
const tex=gl.createTexture();gl.activeTexture(gl.TEXTURE0);gl.bindTexture(gl.TEXTURE_2D,tex);
gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,1,1,0,gl.RGBA,gl.UNSIGNED_BYTE,new Uint8Array([249,164,119,255]));
gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR);
const portrait=new Image();portrait.src=gesicht;
portrait.onload=()=>{gl.bindTexture(gl.TEXTURE_2D,tex);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,portrait);gl.generateMipmap(gl.TEXTURE_2D);paint()};
const common=`uniform vec3 rightV,upV,eye,center;uniform float span,aspect;
uniform vec3 accent;uniform vec2 size;
uniform vec4 spin; uniform float zoom;
vec3 turn(vec4 q,vec3 p){return p+2.*cross(q.xyz,cross(q.xyz,p)+q.w*p);}
vec4 project(vec3 p){
 vec3 d=p-center;
 return vec4(2.*dot(d,rightV)/span/aspect,2.*dot(d,upV)/span,-.125*dot(d,eye),1.);
}
`;
const stage=program('stage',`
out vec2 uv;
void main(){
 vec2 p=gl_VertexID==0?vec2(-1,-1):gl_VertexID==1?vec2(3,-1):vec2(-1,3);
 gl_Position=vec4(p,1,1);uv=p;
}`,common+`
in vec2 uv;out vec4 col;
uniform vec2 aFoot,bFoot;uniform vec2 weights,contact;uniform vec2 pace;
uniform float mark,clock,detail;
float hsh(vec2 p){return fract(sin(dot(mod(p,1024.),vec2(17.37,63.73)))*4375.55);}
float edge(float d,float w){return 1.-smoothstep(w,w+fwidth(d)*1.12+.00001,abs(d));}
vec2 rotate(vec2 p,float a){return mat2(cos(a),-sin(a),sin(a),cos(a))*p;}
void main(){
 vec2 q=uv*vec2(aspect,1.);
 vec3 diff=vec3(.046,.135,.139),base=vec3(.009,.027,.046);
 float h=length(q*vec2(1.,.84)-vec2(0.,.11));
 vec3 bg=base+diff*max(0.,1.16-h*.7)+vec3(.13,.221,.214)*.556*exp(-h*h*2.7);
 vec2 arc=vec2(q.x,q.y-.254);
 float aa=atan(arc.y,arc.x);
 float rad=length(arc),u=arc.y<0.?abs(arc.x):rad;
 float light=exp(-pow(rad*1.41,2.));
 if(detail<.5){
   float trim=edge(u-.452,.0012)+edge(u-.477,.0009)+edge(u-.49,.002);
   float star=pow(abs(cos(aa*24.)),38.)*smoothstep(.338,.45,rad)*step(rad,.45)*step(0.,arc.y);
   float art=edge(rad-.317,.001)+edge(rad-.31,.0004);
   art+=smoothstep(.202,.28,rad)*step(rad,.317)*pow(max(0.,cos(aa*48.)),22.)*.69;
   bg+=accent*(trim*.097+star*.22+art*.16)*max(0.,1.+arc.y);
   bg+=accent*.037*(1.-smoothstep(.44,.45,u));
   bg+=accent*.033*pow(max(0.,cos(aa*24.)),4.)*light;
   bg+=vec3(.09,.052,.025)*exp(-rad*rad*7.);
 }
 float fog=0.;
 vec3 ray=center+span*.5*(uv.x*aspect*rightV+uv.y*upV);
 vec3 g=ray-eye*(ray.y/eye.y);
 vec3 pp=turn(vec4(-spin.xyz,spin.w),g);
 vec2 pt=pp.xz;
 float d=length(pt*vec2(.94,1.)),z=pt.y;
 vec2 travel=pt+vec2(0.,pace.x);
 vec2 tile=travel/vec2(.69,.496);
 tile.x+=.5*mod(floor(tile.y),2.);
 float noise=hsh(floor(tile)),l=length(pt);
 vec2 tileD=abs(fract(tile)-.5);
 float cut=max(tileD.x,tileD.y);
 vec3 floorC=mix(vec3(.05,.074,.095),vec3(.135,.179,.172),noise*.31+exp(-d*.9)*.74);
 floorC-=edge(cut-.496,.003)*.052;
 floorC+=edge(cut-.483,.002)*.021;
 float wheel=length(vec2(pt.x,mod(travel.y+1.55,3.10)-1.55));
 float gold=edge(wheel-1.11,.005)+edge(wheel-1.144,.003);
 gold+=.52*edge(wheel-.816,.004)+.53*edge(wheel-.84,.003);
 floorC+=vec3(.15,.102,.049)*gold;
 floorC+=accent*exp(-d*d*.85)*.066;
 floorC+=vec3(.12,.068,.015)*edge(abs(pt.x)-.662,.005);
 floorC+=.115*accent*step(.4,abs(pt.x))*step(abs(pt.x),.508)*edge(fract(travel.y/.248)-.5,.008);
 float ao=exp(-dot(pt,pt*vec2(6.,13.)))*.55+.81*exp(-dot(pt-vec2(.634,0.),(pt-vec2(.634,0.))*vec2(38.,13.)));
 for(int i=0;i<2;i++){
   vec2 f=i==0?aFoot:bFoot;float weight=i==0?weights.x:weights.y;
   vec2 foot=pt-f;ao+=exp(-dot(foot,foot*vec2(108.,42.)))*weight*.80;
   if(mark>.5 && (i==0?contact.x:contact.y)>.5){float ring=length(foot*vec2(1.,.71));floorC+=accent*(edge(ring-.149,.006)*.93+edge(ring-.169,.002)*.47);}
 }
 floorC*=max(.15,1.-ao);
 float behind=dot(g,rightV),front=dot(g,normalize(vec3(eye.x,0,eye.z)));
 float vis=smoothstep(-3.11,-.72,front)*(1.-smoothstep(1.85,4.5,d));
 if(detail>.5)vis=smoothstep(-4.4,-1.7,front);
 if(detail>1.5)vis=1.;if(detail>2.5)vis=0.;
 vec3 c=mix(bg,floorC,vis);
 for(int j=0;j<25;j++){
  float i=float(j);
  vec2 p=vec2(hsh(vec2(i,41.))-.5,hsh(vec2(31.,i))-.5)*vec2(1.59,1.75);
  p.y+=.036*sin(i+clock*2.);
  float r=length((q-p)*vec2(1.,.8));
  c+=accent*.56*(.46+.33*sin(i*7.+clock*2.))*(1.-smoothstep(.0008,.0048,r));
 }
 c*=1.-.33*pow(abs(uv.x),2.6)-.28*pow(abs(uv.y),3.);
 c+=vec3((hsh(gl_FragCoord.xy)-.5)*.021);
 col=vec4(c,1.);
}`);
const actor=program('actor',common+`
layout(location=0) in vec3 point;
layout(location=1) in vec3 normal;
layout(location=2) in vec3 colour;
layout(location=3) in float kind;
out vec3 N,C,P;flat out float K;
uniform vec4 rotation;uniform vec3 pivot;
uniform int pass;
void main(){
 vec3 p=turn(spin,pivot+turn(rotation,point));
 P=p;N=turn(spin,turn(rotation,normal));C=colour;K=kind;
 if(pass==1){p.x+=.47*p.y;p.z-=.46*p.y;p.y=.001;}
 if(pass==2){p+=N*min(.0034,.00145*span);}
 gl_Position=project(p);
}`,common+`
in vec3 N,C,P;flat in float K;uniform int pass;uniform sampler2D faceMap;out vec4 col;
void main(){
 if(pass==1){col=vec4(.023,.026,.067,.58);return;}
 if(pass==2){col=vec4(.044,.027,.073,1.);return;}
 vec3 n=normalize(N);if(dot(n,eye)<0.)n=-n;
 vec3 L=normalize(vec3(-.57,.82,.872)),view=normalize(eye);
 float t=dot(n,L),f=abs(dot(n,view)),rim=pow(max(0.,1.-f),2.1);
 float shine=max(0.,dot(n,normalize(L+view))),met=K==1.?1.:0.,locks=K==4.?1.:0.;
 vec3 back=normalize(vec3(.71,.95,-.53)),cool=normalize(vec3(-.85,.35,-.65));
 vec3 base=C;
 if(K==3.)base=mix(vec3(.979,.653,.475),texture(faceMap,C.xy).rgb,C.z);
 vec3 shadow=base*vec3(.399,.366,.509)+vec3(.028,.014,.038);
 float soft=smoothstep(-.78,1.26,t);if(K==4.)soft*=.869;
 if(K==3.)soft=.62+.386*soft;
 vec3 c=mix(shadow,base*vec3(1.19,1.108,1.047),soft);
 c+=vec3(.128,.182,.238)*pow(max(0.,dot(n,cool)),2.0);
 c+=vec3(1.,.658,.315)*(rim*.61+.21)*pow(max(0.,dot(n,back)),2.);
 c+=vec3(.65,.93,.92)*rim*.2*max(0.,dot(n,vec3(-1.,.1,-.38)));
 c+=vec3(1.,.865,.681)*((.042+locks*.139)*pow(shine,20.)+met*(.8*pow(shine,32.)+.45*rim));
 if(K==1.)c+=vec3(.29,.145,.023)*pow(abs(dot(n,vec3(.03,.94,.331))),4.);
 if(K==2.)c=base*(1.042+.29*t)+vec3(.098);
 if(K==0.)c*=1.+.017*sin(P.x*819.+P.y*286.)*cos(P.z*1151.-P.y*649.);
 c*=.802+.198*smoothstep(.0,.32,P.y);
 col=vec4(c,1.);
}`);
const geo=roles.map((_,id)=>Object.entries(make(id)).map(([bone,m])=>{
 let vao=gl.createVertexArray();gl.bindVertexArray(vao);
 for(let [i,list] of [m.p,m.n,m.c,m.t].entries()){
  let buffer=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,buffer);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array(list),gl.STATIC_DRAW);
  gl.enableVertexAttribArray(i);gl.vertexAttribPointer(i,i===3?1:3,gl.FLOAT,false,0,0);
 }
 return {bone,vao,n:m.t.length};
}));
const query=new URLSearchParams(location.search);
let selected=0,view=0,mode=Number(query.get('m')??0),theta=.39,alpha=.218,scale=1,
    time=0,speed=1,playing=!query.has("still"),marker=false;
function uniforms(p,opts){
 gl.useProgram(p);
 for(let [k,v] of Object.entries(opts)){
  let u=gl.getUniformLocation(p,k);
  if(u==null)continue;
  if(k=="pass")gl.uniform1i(u,v);
  else if(typeof v=="number")gl.uniform1f(u,v);
  else gl['uniform'+v.length+'fv'](u,v);
 }
}
function drawSlot(id,left,width,height){
 let r=roles[id],u=time/(mode==0?3.4:mode==3?1.52:mode==1?r.beat:r.beat*.665);
 let info=pose(id,mode,u),M=info.M,aspect=width/height;
 let rightV=[1,0,0],upV=[0,Math.cos(alpha),-Math.sin(alpha)],eye=[0,Math.sin(alpha),Math.cos(alpha)];
 let span=[2.52,4.56,1.26,.905][view]/scale;
 span=Math.max(span,(view===3?.79:view===2?1.57:2.24)/aspect/scale);
 let cy=[1.007,.643,.415,1.656][view],dx=view==3?.003:view==2?0:.18*Math.cos(theta);
 let spin=eul(0,theta),opts={rightV,upV,eye,center:[dx,cy,0],spin,span,aspect,accent:Studie.rgb(r.col.slice(1))};
 gl.viewport(left,0,width,height);gl.scissor(left,0,width,height);
 gl.clear(gl.DEPTH_BUFFER_BIT|gl.STENCIL_BUFFER_BIT);
 gl.disable(gl.CULL_FACE);gl.disable(gl.DEPTH_TEST);gl.disable(gl.BLEND);
 let heels=info.feet.map(f=>[f.x,f.z+.054]);
 uniforms(stage,{...opts,aFoot:heels[0],bFoot:heels[1],weights:info.feet.map(f=>f.ground?1:Math.max(.05,1-7*f.rise)),contact:info.feet.map(f=>+f.ground),pace:[info.D*u,0],clock:time,mark:+marker,detail:view});
 gl.bindVertexArray(null);gl.drawArrays(gl.TRIANGLES,0,3);
 function draw(pass){
  uniforms(actor,{...opts,pass});
  let q=gl.getUniformLocation(actor,'rotation'),p=gl.getUniformLocation(actor,'pivot');
  for(let {bone,vao,n} of geo[id]){
    if(view==2&&/^(fox|vixen|forepaw|brush|paw|ankle)/.test(bone))continue;
    gl.uniform4fv(q,M[bone].q);gl.uniform3fv(p,M[bone].p);
    gl.bindVertexArray(vao);gl.drawArrays(gl.TRIANGLES,0,n);
  }
 }
 gl.enable(gl.STENCIL_TEST);gl.stencilFunc(gl.EQUAL,0,255);gl.stencilOp(gl.KEEP,gl.KEEP,gl.INCR);
 gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA);
 if(view!=3)draw(1);gl.disable(gl.BLEND);gl.disable(gl.STENCIL_TEST);
 gl.enable(gl.DEPTH_TEST);
 draw(0);
}
function paint(){
 let box=canvas.getBoundingClientRect(),dpr=window.batchFilm?1:Math.min(2,Math.max(1.35,devicePixelRatio)),W=Math.round(box.width*dpr),H=Math.round(box.height*dpr);
 if(canvas.width!==W||canvas.height!==H){canvas.width=W;canvas.height=H}
 gl.enable(gl.SCISSOR_TEST);
 drawSlot(0,0,W,H);
}
window.frameAt=(opts={})=>{
 if('id'in opts)selected=opts.id;if('m'in opts)mode=opts.m;if('t'in opts)time=opts.t;if('yaw'in opts)theta=opts.yaw;if('pitch'in opts)alpha=opts.pitch;if('cam'in opts)view=opts.cam;
 if('zoom'in opts)scale=opts.zoom;if('pins'in opts)marker=opts.pins;
 paint();
};
paint();
