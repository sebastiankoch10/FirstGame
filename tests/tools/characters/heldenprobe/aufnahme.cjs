// Batch capture of our own WebGL scene into ffmpeg. Only the four local assets below are served.
'use strict';
const fs=require('node:fs'),http=require('node:http'),path=require('node:path');
const {spawn}=require('node:child_process'),os=require('node:os');
const width=1280,height=720,fps=24,seconds=10,frames=seconds*fps;
const dir=fs.mkdtempSync(path.join(os.tmpdir(),'FirstGame3D-'));
const endpoint='/'+require('node:crypto').randomUUID()+'/';
const chrome=process.env.CHROME||'C:/Program Files/Google/Chrome/Application/chrome.exe';
const ff=spawn('ffmpeg',['-hide_banner','-loglevel','error','-y','-f','image2pipe','-framerate',String(fps),'-vcodec','mjpeg','-i','-','-frames:v',String(frames),'-an','-vcodec','libx264','-preset','veryfast','-threads','3','-crf','15','-movflags','+faststart','-pix_fmt','yuv420p','Sternengaertnerin.mp4'],{stdio:['pipe','ignore','inherit'],windowsHide:true});
let proc,idx=0,ended=false;
function stop(error){
 if(ended)return;ended=true;clearTimeout(deadline);
 if(error){console.error(error);process.exitCode=1;ff.kill()}
 if(proc)proc.kill();server.close();
}
ff.on('error',stop);
ff.stdin.on('error',stop);
ff.on('exit',code=>{if(code||idx!==frames)stop('FAIL encoder '+code+' at '+idx);
 else{console.log('PASS '+idx+' frames');stop()}});
const deadline=setTimeout(()=>stop('FAIL timeout at '+idx),1800000);
const viewer=`<!doctype html><meta charset="utf-8"><style>*{margin:0}canvas{display:block;width:${width}px;height:${height}px}</style><canvas></canvas>
<script>window.batchFilm=true;window.onerror=msg=>{fetch('./error',{method:'POST',body:msg})}</script>
<script src="gesicht.js"></script><script src="arkana.js"></script><script src="buehne.js"></script><script>
(async()=>{
 const W=${width},H=${height},n=${frames},rate=${fps};
 let out=document.createElement('canvas');out.width=W;out.height=H;
 let ctx=out.getContext('2d',{alpha:false});
 function txt(t,x,y,size,colour,serif=false,align='center'){
  ctx.font=(serif?'normal ':'600 ')+size+'px '+(serif?'Georgia':'Segoe UI');
  ctx.fillStyle=colour;ctx.textAlign=align;ctx.fillText(t,x,y);
 }
 async function sendFrame(target){
  const blob=await new Promise(ok=>out.toBlob(ok,'image/jpeg',.965));
  const result=await fetch('./'+target,{method:'POST',body:blob});
  if(!result.ok)throw Error('capture '+result.status);
 }
 await portrait.decode();
 for(let i=0;i<n;i++){
  const t=i/rate;let m=0,cam=0,yaw=.48+.31*Math.sin(t*1.41),pitch=.19,tm=t,caption='Stand',pins=false,zoom=.92;
  if(t>1.5&&t<4.2){m=1;tm=t-1.5;yaw=.38-(t-1.5)*.696;caption='Gehen'}
  if(t>=4.2&&t<6.46){m=2;tm=t-4.2;yaw=-1.42+.45*Math.sin(tm*2);caption='Laufen'}
  if(t>=6.46&&t<8.5){m=1;tm=(t-6.46)*.5;cam=2;yaw=1.5;pitch=.166;pins=true;caption='Bodenkontakt   /   50 % Tempo'}
  if(t>=8.5){m=3;tm=t-8.5;yaw=.79;caption='Angriff';zoom=.86}
  window.frameAt({m,t:tm,yaw,pitch,cam,pins,zoom});
  ctx.drawImage(canvas,0,0,W,H);
  txt('F I R S T G A M E',31,43,15,'#edc789',false,'left');
  txt('Sternengärtnerin',30,79,31,'#fff0cf',true,'left');
  txt(caption,W-28,H-29,17,'#edc789',false,'right');
  if(i==0)await sendFrame('proof/'+i);
  await sendFrame('frame/'+i);
 }
})().catch(e=>window.onerror(String(e)));
</script>`;
const server=http.createServer((req,res)=>{
 function reply(status,body='',type='text/plain'){res.writeHead(status,{'Content-Type':type+'; charset=utf-8','Cache-Control':'no-store'});res.end(body)}
 if(!req.url.startsWith(endpoint))return reply(404);
 const file=req.url.slice(endpoint.length);
 if(req.method=='GET'){
   if(!file)return reply(200,viewer,'text/html');
   if(['gesicht.js','arkana.js','buehne.js'].includes(file))return reply(200,fs.readFileSync(file),'text/javascript');
   return reply(404);
 }
 if(req.method!='POST'||req.headers.origin!==origin||Number(req.headers['content-length'])>5000000)return reply(403);
 let chunks=[];req.on('data',data=>chunks.push(data));req.on('end',()=>{
  let buf=Buffer.concat(chunks);
  if(file=='error'){reply(200);stop(buf.toString());return}
  if(file==='proof/0'&&idx===0){fs.writeFileSync('Vorschau.jpg',buf);return reply(200)}
  if(file!='frame/'+idx||idx>=frames)return reply(409);
  ff.stdin.write(buf,()=>{idx++;if(idx%60==0)console.log(idx+'/'+frames);reply(200);if(idx===frames)ff.stdin.end()});
 });
});
let origin;
server.listen(0,'127.0.0.1',()=>{
 origin='http://127.0.0.1:'+server.address().port;
 proc=spawn(chrome,['--headless=new','--disable-extensions','--disable-background-networking','--no-default-browser-check','--no-first-run','--enable-unsafe-swiftshader','--use-angle=swiftshader','--force-device-scale-factor=1','--window-size='+width+','+height,'--user-data-dir='+dir,origin+endpoint],{stdio:'ignore',windowsHide:true});
 proc.on('error',stop);proc.on('exit',()=>{if(!ended&&idx<frames)stop('FAIL browser at '+idx)});
});
