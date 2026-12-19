"use strict";
// Metres, right-handed, Y up. Local +Z points forward. All artwork is built from geometry.
const Studie=(()=>{
const PI=Math.PI, tau=2*PI, {sin,cos,sqrt,abs,min,max,pow}=Math;
const vadd=(a,b)=>a.map((x,i)=>x+b[i]), sub=(a,b)=>a.map((x,i)=>x-b[i]), mul=(a,k)=>a.map(x=>x*k),
 dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0), len=a=>sqrt(dot(a,a)), norm=a=>mul(a,1/(len(a)||1)),
 cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a], mix=(a,b,t)=>vadd(mul(a,1-t),mul(b,t)),
 clamp=x=>min(1,max(0,x)), smooth=x=>clamp(x)**2*(3-2*clamp(x)), frac=x=>x-Math.floor(x),
 Q=[0,0,0,1],X=a=>[sin(a/2),0,0,cos(a/2)],Y=a=>[0,sin(a/2),0,cos(a/2)],Z=a=>[0,0,sin(a/2),cos(a/2)],
 qm=([x,y,z,w],[a,b,c,d])=>[w*a+x*d+y*c-z*b,w*b+y*d+z*a-x*c,w*c+z*d+x*b-y*a,w*d-x*a-y*b-z*c],
 rot=(q,v)=>{let uv=cross(q,v);return vadd(v,mul(vadd(mul(uv,q[3]),cross(q,uv)),2))},
 eul=(x=0,y=0,z=0)=>qm(Y(y),qm(X(x),Z(z))), down=v=>{let u=norm(v);return norm([-u[2],0,u[0],1-u[1]])},
 at=(m,p)=>vadd(m.p,rot(m.q,p)), local=(m,p,q=Q)=>({p:at(m,p),q:qm(m.q,q)});
const roles=[{name:'Sternengärtnerin',title:'Arkanistin',col:'#f7ce8c',L:.475,hip:.096,shoulder:.184,thigh:.092,arm:.076,face:1,walk:1.225,run:2.012,beat:1.03}];
function pose(id,mode,t){
 const r=roles[id],go=mode==1||mode==2, run=mode==2, attack=mode==3,
 D=go?(run?r.run:r.walk):0, df=run?.365:.603, u=frac(t), w=tau*u, next=(n)=>smooth(n),
 back=attack?next(u/.29)-next((u-.29)/.19):0,hit=attack?next((u-.29)/.19)-next((u-.6)/.4):0,
 recoil=attack?sin(PI*clamp((u-.48)/.25)):0,
 gait=go?(run?1:.64):0, sh=go?cos(w-.54):0, lean=.013+(run?.245:go?.077:0)+hit*.25-back*.12,
 yaw=sh*.19*gait+back*.59-hit*.62, sway=(go?sin(2*w-1.42)*.012:sin(w)*.009),
 lateral=go?sin(w-.32)*.033:(-.015+back*.075-hit*.075), feet=[], M={};
 let hipHeight=2*r.L+.076+(go?(run?.016:-.034):0)+sway-(run?.056*sin(w*2-.55):0)-back*.084-hit*.125;
 for(let i=0;i<2;i++){
  const s=i?1:-1, f=frac(u+i*.5), swing=f>=df, a=clamp((f-df)/(1-df));
  let x=s*(go?r.hip*(run?.72:.90):r.hip+.053),z=-s*.14;
  let roll=0,rise=0,angle=go?0:s*.15;
  if(go){
    const from=-D*df*.5,to=-from;
    z=swing?from+(to-from)*smooth(a)-D*(1-df)*a*(1-a)*(1-2*a):to-D*f;
    let toe=run?.84:.58,heel=run?.08:.18;
    roll=swing?toe*(1-smooth(a/.68))-heel*smooth((a-.6)/.4)+.20*sin(tau*a)
       :toe*smooth((f/df-.72)/.28)-heel*(1-smooth(f/df/.17));
    rise=swing?(run?.225:.086)*sin(PI*a)**2*(1+.48*cos(PI*a)):0;
    x+=s*(swing?.031*sin(PI*a):0);
  }
  // Roll around the heel or toe. The pivot stays in the same world location until lift-off.
  const pivot=roll>0?.199:-.077, q=qm(Y(angle),X(roll)), anchor=[0,-.106,pivot],
        p=vadd([x,.106+rise,z],sub(rot(Y(angle),anchor),rot(q,anchor)));
  feet.push({s,p,q,f,pivot,rise,x,z,ground:!go||!swing,heel:roll<0});
  let d=(p[0]-(lateral+s*r.hip))**2+(p[2]-(hit*.13-back*.09))**2;
  hipHeight=min(hipHeight,p[1]+sqrt(max(.02,(2*r.L-.015)**2-d))-.014);
 }
 const hips=M.hips={p:[lateral,hipHeight,hit*.13-back*.09],q:eul(0,-sh*.1*gait,go?.038*sin(w):.015)},
       body=M.body={p:hips.p,q:eul(lean,yaw,(go?-.045*sin(w):-.022)+hit*.08)},
       head=M.head=local(body,[0,.592,.006],eul(-lean*.8-.07+sin(w)*.022,-yaw*.84-.083+.06*sin(w),-.04));
 for(let i=0;i<2;i++){
  const {s,p,q}=feet[i],hip=at(hips,[s*r.hip,0,0]), delta=sub(p,hip), dir=norm(delta), kdir=[s*.105,0,1];
  const knee=vadd(mix(hip,p,.5),mul(norm(sub(kdir,mul(dir,dot(dir,kdir)))),sqrt(max(0,r.L*r.L-dot(delta,delta)/4))));
  M['thigh'+i]={p:hip,q:down(sub(knee,hip))};M['shin'+i]={p:knee,q:down(sub(p,knee))};M['shoe'+i]={p,q};
  const shoulder=at(body,[s*r.shoulder,.493,0]),c=go?s*cos(w-.37):0,L=.292,fore=.277;
  let aim=i?[.33,.27+.075*c+.016*cos(w),.304+.115*c]:[-.365,.04+.141*gait+.097*c,.132+c*.32];
  if(attack){
    aim=mix(aim,i?[.32,.42,-.146]:[-.215,.39,.39],back);
    aim=mix(aim,i?[.17,.515,.641]:[-.633,.277,-.266],hit);
  }
  const target=at(body,aim),V=sub(target,shoulder),axis=norm(V),reach=min(L+fore-.006,len(V)),
        side=[s*.72,-.55,-1], pole=norm(sub(side,mul(axis,dot(axis,side)))),
        along=(L*L-fore*fore+reach*reach)/(2*reach),
        elbow=vadd(vadd(shoulder,mul(axis,along)),mul(pole,sqrt(max(0,L*L-along*along)))),
        grip=vadd(shoulder,mul(axis,reach)),forearm=down(sub(grip,elbow));
  M['arm'+i]={p:shoulder,q:down(sub(elbow,shoulder))};
  M['brace'+i]={p:elbow,q:forearm};
  M['hand'+i]={p:grip,q:i?eul(.065+.42*gait+hit*1.169-back*.51,.056,-.177+hit*.082):qm(forearm,eul(-.08,.12,-.115))};
  const angle=Math.atan2(knee[2]-hip[2],hip[1]-knee[1]);
  M['hem'+i]=local(hips,[s*.135,.114,-.01],eul(-.93*max(0,angle)+.053*sin(w+i),0,s*(.064+.064*gait)));
  M['cape'+i]=local(body,[s*.117,.583,-.026],eul(.018+gait*.188-hit*s*.49+.047*cos(w+i),0,s*(.054+.11*gait+.047*sin(w))));
 }
 M.apron=local(hips,[0,.074,.072],eul(-max(.061,...feet.map((f,i)=>.86*Math.atan2(M['shin'+i].p[2]-hips.p[2],hips.p[1]-M['shin'+i].p[1]))),0,.028*sin(w)));
 M.skirt=local(hips,[0,.119,-.052],eul(.044+.28*gait+.13*hit+.037*sin(w),.088*sin(w),.053*sin(w)));
 M.braid=local(body,[-.14,.665,.049],eul(-.043-.095*gait-.051*cos(w*2),0,-.055+.064*sin(w)));
 M.tuft=local(head,[-.103,.143,-.138],eul(.13+.61*gait+.13*hit+.105*sin(w-.4),0,-.45+.16*cos(w)));
 // A separate quadruped gait, two trots per stride. Four planted paws and a counter-swinging tail.
 const fx=.634, fz=.013, cycle=2*t, wave=cycle*tau, py=.297+(go?.013*sin(2*wave):.005*cos(w));
 M.fox={p:[fx,py,fz],q:eul(.01*sin(wave),go?0:-.105,0)};
 M.brush=local(M.fox,[0,.034,-.184],eul(.011+.28*gait+.113*sin(wave-.8),-.54+.17*sin(w),.008));
 M.vixen=local(M.fox,[0,.107,.166],eul(go?.086*cos(wave):.31+.07*cos(w),go?-.114:-.969+.185*sin(w),.082*sin(w)));
 for(let j=0;j<4;j++){
    const side=j%2?1:-1,sign=j<2?1:-1,step=frac(cycle+((j==1||j==2)?.5:0)),duty=run?.358:.569,flight=clamp((step-duty)/(1-duty));
    let offset=D*.5*(duty*.5-step+smooth(flight));
    let foot=at(M.fox,[side*.063,-py+.031+(go?.077*sin(PI*flight)**2:0),sign*.143+offset]);
    let root=at(M.fox,[side*.061,-.023,sign*.134]);
    let mid=mix(root,foot,.48);mid[2]-=sign*(.031+.038*sin(PI*flight));
    M['forepaw'+j]={p:root,q:down(sub(mid,root))};
    M['ankle'+j]={p:foot,q:down(sub(foot,mid))};
    M['paw'+j]={p:foot,q:M.fox.q};
 }
 return {M,D,feet,df};
}
const ink='291729',brown='512e2c',cocoa='77402d',leather='754131',gold='dc9240',light='ffda87',brass='a45628',ivory='f7e1bc',silk='fff0d6',pearl='f5e5e9',grey='bda8bf',deep='103039',pine='184547',teal='285e58',jade='54e5d4',skin='ee996b',pale='ffc197';
const rgb=h=>[0,2,4].map(i=>parseInt(h.slice(i,i+2),16)/255);
function make(id=0){
 const r=roles[0];
 let groups={},mesh,scale=1;
 const use=n=>{mesh=groups[n]={p:[],n:[],c:[],t:[],f:[]};scale=1};
 // Flat and smooth normals can be mixed per surface for graphic cuts.
 function tri(a,b,c,col,k=0,ns){
   const f=norm(cross(sub(b,a),sub(c,a)));if(len(f)<.1)return;
   let j=mesh.p.length/3,colour=typeof col=='string'?rgb(col):col;
   for(let [i,p] of [a,b,c].entries()){
     let n=ns?ns[i]:f;
     mesh.p.push(...mul(p,scale));mesh.n.push(...n);mesh.c.push(...colour);mesh.t.push(k);
   }
   mesh.f.push(j,j+1,j+2);
 }
 function quad(a,b,c,d,col,k=0,ns){
  tri(a,b,c,col,k,ns&&[ns[0],ns[1],ns[2]]);tri(a,c,d,col,k,ns&&[ns[0],ns[2],ns[3]]);
 }
 // Rows: height, half-width, depth, forward offset, side offset.
 function form(rows,col,n=14,k=0,round=.8,phase=0){
  let rings=[],ns=[];
  for(let i=0;i<rows.length;i++){
    let [y,rx,rz,z=0,x=0]=rows[i],P=[],N=[];
    for(let j=0;j<n;j++){
     let a=tau*j/n+phase;
     P.push([x+rx*sin(a),y,z+rz*cos(a)]);
     let bot=rows[max(0,i-1)],top=rows[min(rows.length-1,i+1)];
     let tang=[rx*cos(a),0,-rz*sin(a)],axis=[(top[1]-bot[1])*sin(a)+(top[4]||0)-(bot[4]||0),top[0]-bot[0],(top[2]-bot[2])*cos(a)+(top[3]||0)-(bot[3]||0)];
     N.push(norm(cross(tang,axis)));
    }
    rings.push(P);ns.push(N);
    if(i>0)for(let j=0;j<n;j++){
      let m=(j+1)%n,src=typeof col=='function'?col(i,j,n):col;
      quad(rings[i-1][j],rings[i-1][m],P[m],P[j],src,k,round?[ns[i-1][j],ns[i-1][m],N[m],N[j]]:null);
    }
    if(i==0||i==rows.length-1)for(let j=0;j<n;j++){
      let m=(j+1)%n;tri([x,y,z],P[i?j:m],P[i?m:j],typeof col=='function'?col(i||1,j,n):col,k);
    }
  }
 }
 function ball(p,d,col,k=0,n=12,bands=8){
   let rows=[];for(let i=0;i<=bands;i++){let a=PI*(i/bands-.5);rows.push([p[1]+sin(a)*d[1],d[0]*max(.012,cos(a)),d[2]*max(.012,cos(a)),p[2],p[0]])}form(rows,col,n,k);
 }
 function strand(points,widths,col,k=0,n=8,depth=1){
  let P,N,side;
  for(let i=0;i<points.length;i++){
    let axis=norm(sub(points[min(i+1,points.length-1)],points[max(i-1,0)]));
    if(!side)side=norm(cross(abs(axis[2])>.89?[0,1,0]:[0,0,1],axis));
    let up=norm(cross(axis,side));side=norm(cross(up,axis));
    let p=[],ns=[];
    for(let j=0;j<n;j++){
      let a=tau*j/n,w=widths[i],v=vadd(mul(side,cos(a)),mul(up,sin(a)*depth));
      p.push(vadd(points[i],mul(v,w)));ns.push(norm(v));
    }
    if(i)for(let j=0;j<n;j++){
      let l=(j+1)%n;
      quad(P[j],P[l],p[l],p[j],col,k,[N[j],N[l],ns[l],ns[j]]);
    }
    if(i==0||i==points.length-1)for(let j=0;j<n;j++)tri(points[i],p[i?j:(j+1)%n],p[i?(j+1)%n:j],col,k);
    P=p;N=ns;
  }
 }
 const rod=(a,b,d,col,k=0,n=8)=>strand([a,b],[d,d],col,k,n);
 function gem(x,y,z,w,h,col,k=0,rel=.45){
  let o=[x,y,z+w*rel], f=[[x,y+h,z],[x-w,y,z],[x,y-h,z],[x+w,y,z]];
  for(let i=0;i<4;i++){tri(o,f[i],f[(i+1)%4],col,k);tri([x,y,z-.007],f[(i+1)%4],f[i],col,k)}
 }
 function fan(P,mid,col,k=0){
  for(let i=0;i<P.length;i++){
   let a=P[i],b=P[(i+1)%P.length],c=typeof col=='function'?col(i):col;
   tri(mid,a,b,c,k);
  }
 }
 function hoop(p,a,b,wire,col,k=0,start=0,end=tau,n=24){
   let pts=[];for(let i=0;i<=n;i++){let th=start+(end-start)*i/n;pts.push([p[0]+sin(th)*a,p[1]+cos(th)*b,p[2]])}
   strand(pts,pts.map(()=>wire),col,k,6);
 }
 function trim(y,a,b,h,col=gold,k=1,z=0){
  form([[y-h/2,a,b,z],[y,a+.004,b+.004,z],[y+h/2,a,b,z]],col,28,k);
 }
 function disc(p,d,h,col,k=1){
  strand([[p[0],p[1],p[2]-h],p,[p[0],p[1],p[2]+h]],[d*.87,d,d*.82],col,k,14);
 }
 const line=(P,d,col,k=0)=>strand(P,P.map(()=>d),col,k,6);

 // A smoothly swept strand with an oval cross section. The parallel frame in strand() prevents twisting.
 function spline(ctrl,t){
   let u=clamp(t)*(ctrl.length-1),i=min(ctrl.length-2,Math.floor(u)),f=u-i;
   const a=ctrl[max(0,i-1)],b=ctrl[i],c=ctrl[i+1],d=ctrl[min(i+2,ctrl.length-1)];
   return b.map((x,j)=>x+.5*f*((-a[j]+c[j])+f*((2*a[j]-5*x+4*c[j]-d[j])+f*(-a[j]+3*x-3*c[j]+d[j]))));
 }
 function sweep(ctrl,col,k=0,ratio=1,res=4,n=9){
  let P=[],R=[],N=res*(ctrl.length-1);
  for(let i=0;i<=N;i++){let p=spline(ctrl,i/N);P.push(p.slice(0,3));R.push(max(.00018,p[3]))}
  strand(P,R,col,k,n,ratio);
 }
 // Parametric fabric and sculpting patches, including curved normals and interpolated vertex tint.
 function surface(fun,tint,nu,nv,kind=0){
  let pts=[],ns=[],cs=[];
  for(let j=0;j<=nv;j++)for(let i=0;i<=nu;i++){
   let u=i/nu,v=j/nv;
   pts.push(fun(u,v));cs.push(typeof tint=='string'?rgb(tint):tint(u,v));
  }
  for(let j=0;j<=nv;j++)for(let i=0;i<=nu;i++){
   let k=j*(nu+1)+i;
   let a=sub(pts[i<nu?k+1:k],pts[i?k-1:k]),b=sub(pts[j<nv?k+nu+1:k],pts[j?k-nu-1:k]);ns.push(norm(cross(a,b)));
  }
  function triangle(i,j,k){
   if(len(cross(sub(pts[j],pts[i]),sub(pts[k],pts[i])))<1e-11)return;
   for(let p of [i,j,k]){mesh.p.push(...pts[p]);mesh.n.push(...ns[p]);mesh.c.push(...cs[p]);mesh.t.push(kind);mesh.f.push(mesh.f.length)}
  }
  for(let j=0;j<nv;j++)for(let i=0;i<nu;i++){let k=j*(nu+1)+i;triangle(k,k+1,k+nu+2);triangle(k,k+nu+2,k+nu+1)}
 }
 const tint=(a,b,t)=>mix(rgb(a),rgb(b),clamp(t));
 const rail=(f,d,c,k=1,n=22)=>line(Array.from({length:n+1},(_,i)=>f(i/n)),d,c,k);
 function leaf(a,b,size,col,k=1,z=.32){
   let v=sub(b,a),center=mix(a,b,.54);center[2]+=size*z;
   strand([a,center,b],[.00025,size,.0002],col,k,6,.27);
 }
 function star(p,w,c){
  gem(...p,w*.262,w,c,1);
  gem(p[0],p[1],p[2]+.001,w*.831,w*.213,c,1,.119);
 }
 function crescent(p,r,tilt,col){
  let points=[],sizes=[];
  for(let j=0;j<=22;j++){
   let a=.16*PI+j/22*1.54*PI+tilt;
   points.push([p[0]-sin(a)*r,p[1]+cos(a)*r,p[2]]);
   sizes.push(.0002+sin(PI*j/22)*r*.293);
  }strand(points,sizes,col,1,9,.7);
 }
 use('head');
 // Sculpt the face from jaw to brow. The albedo is mapped only on the facial surface.
 let skull=[[.004,.012,.026,.067],[.021,.048,.061,.042],[.054,.085,.081,.024],[.085,.106,.099,.009],[.117,.12,.111,.002],[.152,.125,.116,-.005],[.199,.127,.122,-.009],[.239,.124,.119,-.011],[.277,.102,.107,-.015],[.304,.051,.056,-.02],[.314,.003,.008,-.02]];
 const gauss=(x,s)=>Math.exp(-x*x/(s*s));
 const face=(u,v)=>{
   let a=(u-.5)*tau,[y,w,d,z]=spline(skull,v),x=w*sin(a),f=max(0,cos(a));
   let lift=.029*gauss(x,.018)*gauss(y-.098,.019)+.015*gauss(x,.017)*gauss(y-.126,.039)
    -.009*gauss(abs(x)-.046,.028)*gauss(y-.147,.019)+.007*gauss(abs(x)-.056,.04)*gauss(y-.112,.03)
    +.006*gauss(x,.035)*gauss(y-.059,.011)+.004*gauss(x,.03)*gauss(y-.023,.019);
   return [x,y,z+d*cos(a)+f*(lift+.016*sin(a)**2)];
 };
 surface(face,(u,v)=>{
   let [x,y]=face(u,v),vis=1-smooth((abs(u-.5)-.121)/.055);
   let U=.5+x/.194,V=1.038-y*4.52;
   let blend=smooth((abs(U-.5)-.487)/.034);
   return [clamp(U),clamp(V),vis*(1-blend)];
 },72,50,3);
 for(let s of [-1,1]){
  ball([s*.12,.117,-.004],[.023,.039,.017],skin,0,14,9);
  ball([s*.132,.12,.006],[.009,.022,.008],'cc6949');
  hoop([s*.135,.065,.016],.018,.027,.0047,gold,1);
  ball([s*.135,.091,.012],[.007,.008,.007],light,1);
 }
 const locks=['baa3b6','e8d1d6','f1d8da','fff0dd','ceb8ca','eadce9'];
 function lock(points,c,h=1){
   sweep(points,c,4,.83,5,11);
   const p=points.map(([x,y,z,r])=>[x-.16*r,y+.14*r,z+.762*r,.044*r*h]);
   sweep(p,'fff6e3',4,.54,4,5);
 }
 ball([0,.222,-.065],[.146,.117,.127],grey,4,24,16);
 ball([0,.164,-.111],[.155,.122,.115],grey,4,22,12);
 ball([-.087,.111,-.171],[.125,.083,.101],'b8a0b7',4,18,14);
 for(let i=0;i<11;i++){
   let a=i*tau/11,c=cos(a),s=sin(a);
   lock([[-.082,.107,-.141,.019],[-.092+.101*c,.115+.076*s,-.17,.029],[-.108+.089*c,.11+.066*s,-.224,.032],[-.077+.035*c,.108+.02*s,-.269,.014]],locks[(i+2)%6],.8);
 }
 for(let s of [-1,1])for(let i=0;i<6;i++){
   let t=i/5,level=.349-.093*t;
   lock([[.032,.256,.052-.098*t,.027],[.032+s*.047,level,.014-.087*t,.041],[s*(.12+.025*t),level-.045,-.061,.049],[s*.121,.187-.061*t,-.134,.034],[-.052,.102,-.207,.018]],locks[(i+1)%6]);
 }
 // Side part and asymmetrical curtain fringe.
 for(let s of [-1,1]){
  for(let i=0;i<4;i++){
    let t=i/3;
    lock([[.035,.285,.059,.022],[.036+s*.043,.315-.049*t,.091+.024*t,.032],[s*.091,.275-.066*t,.074+.045*t,.039],[s*.144,.211-.048*t,.044+.026*t,.031],[s*.158,.162-.029*t,-.068,.022],[s*.097,.114,-.139,.004]],locks[[3,4,2,1][i]]);
  }
  lock([[s*.094,.236,.071,.016],[s*.121,.19,.076,.02],[s*.117,.131,.058,.013],[s*.146,.106,.057,.006],[s*.156,.126,.055,.001]],'e5c9d0');
 }
 lock([[.047,.25,.115,.016],[.012,.272,.131,.031],[-.045,.23,.139,.028],[-.097,.203,.109,.024],[-.148,.206,.078,.012],[-.179,.227,.072,.0001]],'fff1e0');
 lock([[.035,.264,.098,.021],[.068,.246,.117,.023],[.103,.207,.102,.018],[.147,.176,.073,.014],[.174,.191,.054,.001]],'f2dce4');
 for(let i=0;i<5;i++){
  let a=.24+i*tau/5,x=-.133,y=.228;
  leaf([x,y,.135],[x+.057*cos(a),y+.059*sin(a),.13+.012*cos(a)],.016,i%2?brass:gold,1,.55);
  line([[x,y,.148],[x+.042*cos(a),y+.043*sin(a),.143+.011*cos(a)]],.00135,light,1);
 }
 ball([-.133,.228,.151],[.012,.012,.01],light,1);
 use('braid');
 const braid=t=>[-.014+.077*t-.027*sin(t*4.5),-.337*t,.002+.275*sin(t*1.67)];
 for(let j=0;j<3;j++){
   let P=[];for(let i=0;i<=41;i++){
     let t=i/41,q=j*tau/3+9.3*PI*t,p=braid(t),size=1.04-.37*t;
     P.push([p[0]+sin(q)*.024*size,p[1],p[2]+sin(2*q)*.017*size,.0214*size]);
   }
   sweep(P,['ffebde','ccb1c4','e7d0de'][j],4,1,1,8);
 }
 let tip=braid(1);rod(tip,vadd(tip,[0,-.026,0]),.031,gold,1,16);
 for(let j=-1;j<2;j++)lock([[...vadd(tip,[0,-.024,0]),.011],[...vadd(tip,[-.008+j*.017,-.057,.006]),.017],[...vadd(tip,[-.039+j*.011,-.091,.011]),.012],[...vadd(tip,[-.058,-.126+j*.009,.019]),.001]],locks[j+2]);
 use('tuft');
 for(let j=0;j<4;j++)lock([[0,0,-.006,.032],[-.026,-.058,-.088,.028],[-.018+j*.017,-.134,-.121,.023],[.026+j*.016,-.172-j*.017,-.193,.012],[j*.02,-.251,-.232,.001]],locks[j+1]);
 use('body');
 form([[.054,.167,.112],[.177,.133,.105],[.228,.122,.094],[.29,.135,.099],[.359,.164,.128,.004],[.408,.174,.144,.012],[.447,.178,.139,.004],[.48,.174,.116],[.524,.147,.079],[.553,.103,.071],[.58,.058,.052],[.667,.054,.049]],(i,j)=>i>=11?skin:pine,36);
 // Tailored bodice, with rolled edges and applied seams.
 const torso=[[.114,.144,.11,.00],[.219,.125,.096,.001],[.295,.14,.106,0],[.352,.166,.133,.004],[.405,.176,.148,.013],[.453,.18,.143,.003],[.50,.171,.111,.002],[.552,.108,.076,.001]];
 function bib(u,v){
   let [y,rx,rz,z]=spline(torso,v),a=(u-.5)*(.993+.34*v);
   return [(rx+.002)*sin(a),y+abs(2*u-1)*.025*v**3,z+(rz+.004)*cos(a)+.0023*cos(u*tau*5)];
 }
 surface(bib,(u,v)=>tint('c89871',silk,.519+.29*sin(u*tau*5)+.158*v),26,28);
 for(let s of [-1,1]){
   rail(t=>bib(s>0?1:0,t),.0058,gold);
   sweep([[s*.113,.539,.046,.017],[s*.084,.52,.094,.018],[s*.06,.492,.122,.014],[0,.468,.145,.006]],brown,0,.49);
   sweep([[s*.121,.542,.055,.018],[s*.137,.497,.09,.028],[s*.119,.439,.132,.029],[s*.094,.348,.12,.012],[s*.068,.257,.107,.002]],teal,0,.41);
 }
 form([[.526,.105,.087],[.537,.099,.087],[.598,.079,.068],[.617,.09,.075]],brown,28);
 trim(.616,.09,.076,.006,gold);star([0,.501,.13],.017,light);
 use('hips');
 form([[-.104,.152,.093],[-.031,.187,.134],[.063,.175,.119],[.131,.15,.117],[.176,.139,.109]],pine,26);
 function belt(upper){
  let f=(u,v)=>{let a=tau*u,y=upper?.172:.071,rx=upper?.147:.184,rz=upper?.124:.147;
   let mod=(v-.5)*.063;return [(rx-.107*mod)*sin(a),y+mod+(upper?.008:.053)*sin(a),rz*cos(a)]};
  surface(f,(u,v)=>tint('3d211f','875037',.7+.23*sin(15*u)+.12*cos(v*5)),52,5);
  for(let k of [.043,.953])rail(t=>f(t,k),.0029,'bd7643',0,48);
  for(let i=-5;i<8;i++){let p=f(i*.026,.5);ball([p[0],p[1],p[2]+.0007],[.0036,.0036,.0036],ink,0,6,4)}
  let x=upper?-.012:-.099,h=upper?.172:.043,z=upper?.137:.143;
  hoop([x,h,z],.037,.039,.0085,gold,1,1.08,5.206,22);
  rod([x-.039,h,z],[x+.007,h,z+.002],.004,light,1);
 }
 belt(false);belt(true);
 use('apron');
 const apron=(u,t)=>{
  let w=.09+.092*t,f=(u-.5)*2;
  return [.019+.041*t+w*f,.021-t*(.546+.091*(1-u))+.009*cos(u*9)*t,.087+.08*t+.046*sin(t*PI)+.015*sin(3*PI*u+t)*t];
 };
 surface(apron,(u,t)=>tint('be845f',silk,.67+.211*sin(3*PI*u+t)+.083*cos(u*19)),24,26);
 for(let i of [0,1])rail(t=>apron(i,t),.0049,brass);
 rail(t=>apron(t,.974),.005,brass);rail(t=>apron(t,.992),.004,light);
 crescent(vadd(apron(.558,.825),[0,0,.018]),.041,-.28,brass);
 use('skirt');
 const skirt=(u,v)=>{
  let a=(.287+u*.425)*tau,flutter=.017*sin(11*a-3*v)*v,rx=.147+.334*v+flutter,rz=.064+.305*v+flutter;
  return [rx*sin(a),.018-v*(.734+.19*sin(u*PI)+.037*cos(a*8)),rz*cos(a)-.138*v*v];
 };
 surface(skirt,(u,v)=>tint('092629','32736b',.58+.29*sin(11*tau*(.287+u*.425)-3*v)+.067*cos(u*33)),56,29);
 for(let t of [.966,.995])rail(u=>skirt(u,t),.0062,gold,1,54);
 for(let i=0;i<2;i++){
  let s=i?1:-1;use("hem"+i);
  const hem=(u,v)=>{
    let a=(.311+u*1.843+.28*v),w=.093+.225*v,d=.139+.134*v;
    let fold=.019*sin(PI*5*u-.91*v)*v;
    return [s*(sin(a)*(w+fold)-.026*(1-v)),.062-v*(.582+.234*u+.052*sin(PI*u*3)),cos(a)*(d+fold)-.144*u*v];
  };
  surface(hem,(u,v)=>tint('0e272e','306e64',.57+.261*sin(PI*5*u-v)+.157*cos(31*u+v)),32,26);
  for(let a of [0,1])rail(t=>hem(a,t),.005,gold);
  for(let a of [.961,.998])rail(t=>hem(t,a),.005,gold,1,32);
  rail(t=>hem(.05+.43*t,.88-.274*t+.021*sin(t*7)),.0049,gold);
  for(let j=0;j<7;j++){
    let f=j/7,u=.05+.43*f,v=.88-.274*f+.021*sin(f*7);
    leaf(hem(u,v),hem(u+(j%2?.003:.112),v+(j%2?-.078:.029)),.012,gold);
  }
  for(let j=0;j<3;j++)star(vadd(hem(.109+.157*j,.547+.059*j),[s*.006,0,.009]),.026,light);
  use("cape"+i);
  const cape=(u,t)=>{
   let a=(u-.47)*3.54,rad=.227*Math.sqrt(t)+.097+.014*t*cos(19*u+t);
   return [s*(cos(a)*rad-.05*(1-t)),.009-t*(.233+u*.162+.018*sin(u*12)),.014-sin(a)*rad-.067*u*t];
  };
  surface(cape,(u,t)=>tint('b38161','fff1d2',.657+.294*cos(19*u+t)+.041*sin(u*33)),35,19);
  for(let a of [.925,.996])rail(t=>cape(t,a),.0049,a>.95?light:brass,1,34);
  rail(t=>cape(.06+.785*t,.724-.183*sin(t*3.2)),.0046,brass,0,43);
  for(let j=0;j<12;j++){
    let t=(j+.316)/12,u=.06+.785*t,v=.724-.183*sin(t*3.2);
    leaf(cape(u,v),cape(u+.041,v+(j%2?.151:-.131)),.012,'a44d28',0);
  }
 }

 for(let i=0;i<2;i++){
   let s=i?1:-1,L=r.L;
   use("thigh"+i);
   form([[-L-.033,.054,.057,.003],[-L+.027,.069,.074,.006],[-.264,.081,.093,.017],[-.18,.096,.103],[-.062,.102,.107,-.013],[.048,.079,.086]],j=>j<3?skin:brown,20);
   use("shin"+i);
   ball([0,0,.005],[.065,.063,.071],skin,0,18,10);
   form([[-.281,.055,.067,-.007],[-.167,.075,.082,-.007],[-.075,.061,.071],[.008,.064,.071]],skin,18);
   form([[-L-.031,.055,.068,.007],[-L+.051,.056,.059,.002],[-L+.077,.069,.074],[-.367,.058,.068],[-.291,.065,.074,-.005],[-.228,.077,.089,-.006],[-.149,.092,.097,-.006],[-.134,.088,.096,-.006]],
     j=>j==6?cocoa:brown,24);
   for(let y of [-.22,-.144])trim(y,.087,.096,.009,'bc7543',0,-.006);
   trim(-.41,.066,.074,.032,cocoa,0);trim(-.415,.067,.076,.005,gold);star([0,-.18,.094],.02,gold);
   use("shoe"+i);
   form([[-.106,.063,.138,.061],[-.087,.072,.145,.061],[-.072,.075,.145,.059],[-.04,.073,.129,.054],[-.013,.064,.089,.023],[.022,.058,.067,.008],[.05,.05,.058]],j=>j==1?'24141c':j==2?'995834':brown,28);
   rail(t=>[.068*sin(tau*t),-.055,.051+.14*cos(tau*t)],.0028,cocoa,0);
   sweep([[-.061,-.036,.123,.002],[0,-.025,.123,.004],[.061,-.036,.123,.002]],brass);
   use("arm"+i);
   form([[-.321,.041,.046],[-.29,.061,.056],[-.257,.064,.062],[-.225,.059,.065],[-.142,.069,.077],[-.065,.083,.086],[.012,.082,.08],[.058,.042,.044]],teal,20);
   ball([0,0,0],[.077,.067,.078],pine,0,18,9);
   use("brace"+i);
   ball([0,0,0],[.065,.064,.064],teal,0,14,9);
   form([[-.262,.044,.046],[-.182,.059,.063],[-.117,.067,.071],[-.089,.061,.066],[-.044,.074,.073],[.013,.062,.059]],teal,20);
   form([[-.257,.071,.071],[-.249,.073,.072],[-.175,.068,.069],[-.167,.064,.063]],j=>j==2?ivory:gold,24);
   trim(-.181,.069,.07,.009,gold);
   use("hand"+i);
   ball([0,.01,0],[.044,.058,.038],skin,0,16,10);
   if(i){
    for(let j=0;j<4;j++)sweep([[.023,.04-j*.021,-.016,.013],[.04,.041-j*.022,.015,.013],[.024,.039-j*.022,.04,.011],[-.015,.036-j*.019,.041,.01],[-.024,.034-j*.019,.023,.006]],pale);
    sweep([[-.029,.023,-.01,.016],[-.043,.038,.024,.016],[-.009,.046,.048,.009]],skin);
    // Twisted walnut wand with two bronze vines and an aquamarine crown.
    sweep([[0,-.756,0,.007],[.004,-.599,.006,.014],[0,0,.014,.017],[0,.354,.009,.021],[.005,.506,.007,.027],[0,.531,0,.023]],brown,0,1,7,14);
    for(let k of [-1,1])rail(t=>[k*.018*sin(t*9),.121+.40*t,.007+k*.021*cos(t*9)],.006,k>0?gold:cocoa,1,30);
    for(let y of [-.719,.105,.487,.524])rod([0,y,.009],[0,y+.016,.009],y<0?.016:.031,gold,1,16);
    hoop([0,.593,0],.067,.06,.015,gold,1,1.116,5.167);
    form([[.568,.005,.004,0],[.653,.061,.052,0,.006],[.788,.002,.001,0,.023]],(j,k)=>['4ed2cc','267c8a','93ffed','32b6c4','9fffee','42daca'][k],6,2,0);
    for(let j=0;j<6;j++){
      let m=[.006+.061*sin(tau*j/6),.653,.052*cos(tau*j/6)];
      line([[0,.568,0],m,[.023,.788,0]],.00155,'c1fff1',2);
    }
   }else{
    for(let j=0;j<4;j++){
      let z=(j-1.5)*.019;
      sweep([[0,-.016,z,.012],[-.008,-.064,z*1.23,.011],[.009,-.092+.011*abs(j-1.3),z*1.48,.008],[.018,-.112+.015*abs(j-1.4),z*1.55,.004]],pale,0,1,3,7);
    }
    sweep([[.013,.012,.017,.017],[.024,-.024,.051,.014],[.027,-.062,.056,.007]],skin);
   }
 }
 // Fox. The paws have their own contact phases relative to the same moving ground.
 const russet='cb5727',copper='ed8031',cloud='ffefcf',umber='71312b';
 use("fox");
 ball([0,0,-.019],[.091,.108,.216],russet,0,20,12);
 ball([0,.023,.111],[.099,.129,.114],copper,0,20,12);
 ball([0,-.014,.159],[.083,.137,.072],cloud,0,18,12);
 for(let j=-3;j<=3;j++)sweep([[j*.019,.071,.172,.03],[j*.027,.001,.20,.027],[j*.025,-.155+.026*abs(j),.183,.0001]],j%2?ivory:cloud,0,.83,4,8);
 use('vixen');
 ball([0,.033,.004],[.107,.11,.099],copper,0,24,16);
 ball([0,-.001,.039],[.101,.073,.082],cloud,0,20,12);
 sweep([[0,.034,.052,.059],[0,.009,.112,.049],[0,.015,.162,.026]],cloud,0,.76,5,14);
 ball([0,.022,.168],[.024,.016,.016],ink,0,15,8);
 for(let s of [-1,1]){
  sweep([[s*.048,.077,-.004,.052],[s*.078,.131,.003,.052],[s*.122,.226,-.01,.002]],russet,0,.61,6,12);
  sweep([[s*.064,.106,.026,.031],[s*.089,.14,.026,.028],[s*.117,.206,.003,.001]],umber,0,.45);
  sweep([[s*.105,.177,.001,.018],[s*.122,.225,-.011,.001]],brown);
  sweep([[s*.016,.035,.092,.019],[s*.06,.047,.072,.03],[s*.102,.036,.023,.004]],copper);
  ball([s*.054,.054,.096],[.021,.022,.018],ink,0,16,9);
  ball([s*.058,.049,.107],[.012,.013,.009],'a44417');
  ball([s*.052,.06,.114],[.005,.006,.004],'fff8df',2,8,6);
  for(let j=0;j<3;j++)sweep([[s*.064,.037-.019*j,.056,.023],[s*.091,.025-.018*j,.039,.022],[s*(.146-.007*j),.052-.041*j,.009,.0001]],j==0?copper:cloud,0,.74);
  sweep([[s*.003,.007,.154,.002],[s*.031,-.002,.13,.002],[s*.051,.002,.107,.0001]],brown);
 }

 use('brush');
 let tail=[[0,0,0,.044],[.025,-.04,-.13,.08],[.041,.014,-.256,.112],[.032,.145,-.321,.128],[.022,.266,-.326,.092],[-.016,.382,-.299,.054],[-.054,.441,-.201,.001]];
 sweep(tail.slice(0,5),russet,0,.93,6,14);
 sweep(tail.slice(4),cloud,0,.91,6,14);
 for(let j=0;j<11;j++){
   let a=j/11*tau,x=sin(a),z=cos(a);
   sweep([[.025+.085*x,.015,-.26+.066*z,.038],[.034+.093*x,.147,-.32+.094*z,.033],[.022+.086*x,.259+.031*cos(a),-.325+.069*z,.0001]],j%2?copper:russet,0,.87,4,7);
   sweep([[.033+.097*x,.141+.041*cos(3*a),-.33+.103*z,.0001],[.022+.073*x,.264,-.332+.073*z,.031],[-.039+.046*x,.381,-.305+.053*z,.011],[-.051+.034*x,.432,-.218+.046*z,.0001]],j%2?ivory:cloud,0,.87,4,7);
 }
 for(let j=0;j<4;j++){
   use('forepaw'+j);
   form([[-.196,.021,.022],[-.104,.036,.036],[-.056,.054,.053],[.018,.034,.037]],russet,12);
   use('ankle'+j);
   form([[-.017,.022,.025],[.09,.025,.024],[.137,.029,.03],[.163,.015,.017]],k=>k===1?umber:russet,12);
   use('paw'+j);
   ball([0,-.006,.011],[.031,.025,.049],umber,0,14,8);
 }
 return groups;
}
return {make,pose,roles,rgb,rot,at,Q,local,qm,eul,norm,cross,mul,sub,vadd,dot,len,mix,frac};
})();
if(typeof module!='undefined')module.exports=Studie;
