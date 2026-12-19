"use strict";
let d=document,one=s=>d.querySelector(s),last=0;
function setButtons(sel,k){d.querySelectorAll(sel+' button').forEach((el,i)=>el.setAttribute('aria-pressed',String(i===k)))}
function state(){
 d.body.classList.toggle('feet',view>=2);
 setButtons('#modes',mode);setButtons('#views',view);
 one('#slow').setAttribute('aria-pressed',speed<1);one('#pins').setAttribute('aria-pressed',marker);
 one('#play').textContent=playing?'Ⅱ':'▶';one('#play').setAttribute('aria-label',playing?'Pause':'Abspielen');paint();
}
function reset(){
 scale=1;theta=view==2?1.445:view==1?.68:view==3?.268:mode==1||mode==2?1.06:mode==3?.76:.39;
 alpha=view==1?.9075:view==2?.155:view==3?.086:.203;
}
one('#play').onclick=()=>{playing=!playing;state()};one('#slow').onclick=()=>{speed=speed==1?.25:1;state()};
one('#step').onclick=()=>{playing=false;time+=1/60;state()};one('#pins').onclick=()=>{marker=!marker;state()};
one('#reset').onclick=()=>{reset();state()};
d.querySelectorAll('#views button').forEach((el,i)=>el.onclick=()=>{view=i;marker=i===2;reset();state()});
d.querySelectorAll('#modes button').forEach((el,i)=>el.onclick=()=>{mode=i;time=0;playing=true;reset();state()});
let drag=null;
canvas.onpointerdown=e=>{drag=[e.clientX,e.clientY,theta,alpha];canvas.setPointerCapture(e.pointerId)};
canvas.onpointermove=e=>{if(!drag)return;theta=drag[2]+(e.clientX-drag[0])*.009;alpha=Math.min(1.48,Math.max(.055,drag[3]+(e.clientY-drag[1])*.007));paint()};
canvas.onpointerup=()=>{drag=null};
canvas.onpointercancel=()=>drag=null;
canvas.addEventListener('wheel',e=>{e.preventDefault();scale=Math.min(3.1,Math.max(.57,scale*Math.exp(-e.deltaY*.001)));paint()},{passive:false});
window.onkeydown=e=>{
 if(e.target.tagName=='BUTTON'&&e.code=='Space')return;
 if(e.code=='Space'){e.preventDefault();one('#play').click()}
 if(e.code=='Escape'){reset();state()}

 if(e.key=='ArrowRight')one('#step').click()
};
function tick(ts){if(playing&&last){time+=Math.min(.06,(ts-last)/1000)*speed;paint()}last=ts;requestAnimationFrame(tick)}
window.onresize=paint;view=Number(query.get('cam')||0);reset();if(query.has('yaw'))theta=+query.get('yaw');if(query.has('t'))time=+query.get('t');state();requestAnimationFrame(tick);
