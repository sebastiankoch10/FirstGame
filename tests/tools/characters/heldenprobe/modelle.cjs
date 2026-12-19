// Rigid segmented glTF 2.0 animation. Sample the live IK solver; root motion is baked in metres.
'use strict';
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {roles,pose,make,dot,sub,len,at,frac}=require(path.resolve('arkana.js'));
const write=process.argv[2]==='export';
const names=['Stand','Gehen','Laufen','Angriff'];
const align=n=>Math.ceil(n/4)*4;
const linear=c=>c<=.04045?c/12.92:((c+.055)/1.055)**2.4;
function generate(id){
 const role=roles[id],model=make(id),p0=pose(id,0,0),bones=Object.keys(model);
 const doc={asset:{version:'2.0',generator:'FirstGame | Sternengärtnerin'},scenes:[{nodes:[0],name:role.name}],scene:0,
  nodes:[{name:role.name,children:bones.map((_,j)=>j+1)}],meshes:[],animations:[],accessors:[],bufferViews:[],buffers:[],
  materials:['Stoff','Metall','Licht'].map((name,k)=>({name,doubleSided:true,pbrMetallicRoughness:{metallicFactor:k===1?.44:0,roughnessFactor:k===1?.34:.78},...(k===2?{emissiveFactor:id===0?[.19,.046,.006]:[.017,.189,.151]}:{})}))};
 const img=Buffer.from(require(path.resolve('gesicht.js')).split(',')[1],'base64');
 const pad=Buffer.alloc(align(img.length));img.copy(pad);
 doc.bufferViews.push({buffer:0,byteLength:img.length});
 doc.images=[{mimeType:'image/png',bufferView:0}];doc.textures=[{source:0,sampler:0}];doc.samplers=[{wrapS:33071,wrapT:33071}];
 doc.materials.push({name:'Gesicht',doubleSided:true,pbrMetallicRoughness:{baseColorTexture:{index:0},metallicFactor:0,roughnessFactor:.83}});
 doc.materials.push({name:'Silberhaar',doubleSided:true,pbrMetallicRoughness:{metallicFactor:.04,roughnessFactor:.46}});
 let size=pad.length,bytes=[pad],total=0;
 function add(array,n,range=false,target=null){
  const indices=array instanceof Uint16Array||array instanceof Uint32Array;
  const data=indices?array:Float32Array.from(array),count=data.length/n;
  assert.ok(Number.isInteger(count)&&data.every(Number.isFinite));
  const b=Buffer.from(data.buffer,data.byteOffset,data.byteLength),buf=Buffer.alloc(align(b.length));b.copy(buf);
  let view=doc.bufferViews.push({buffer:0,byteOffset:size,byteLength:b.length,...(target?{target}:{})})-1;
  let a={bufferView:view,componentType:indices?(array.BYTES_PER_ELEMENT===4?5125:5123):5126,count,type:['','SCALAR','VEC2','VEC3','VEC4'][n]};
  if(range){
   a.min=Array(n).fill(Infinity);a.max=Array(n).fill(-Infinity);
   for(let j=0;j<data.length;j++){let i=j%n;a.min[i]=Math.min(a.min[i],data[j]);a.max[i]=Math.max(a.max[i],data[j])}
  }
  bytes.push(buf);size+=buf.length;return doc.accessors.push(a)-1;
 }
 for(let bone of bones){
  let g=model[bone],index=new Map(),positions=[],normals=[],colors=[],uvs=[],faces=[[],[],[],[],[]];
  total+=g.f.length/3;
  for(let i=0;i<g.t.length;i++){
    let p=g.p.slice(i*3,i*3+3),n=g.n.slice(i*3,i*3+3),c=g.c.slice(i*3,i*3+3);
    const key=p.concat(n,c).map(v=>Math.round(v*1e6)).join(':');
    if(!index.has(key)){
      index.set(key,index.size);positions.push(...p);normals.push(...n);if(g.t[i]===3){
        uvs.push(c[2]>.5?c[0]:.97,c[2]>.5?c[1]:.07);
        colors.push(1,1,1);
      }else{uvs.push(0,0);colors.push(...c.map(linear))}
      assert.ok(Math.abs(len(n)-1)<1e-4);
    }
    faces[g.t[i]].push(index.get(key));
  }
  const Idx=index.size<65535?Uint16Array:Uint32Array;
  let attributes={POSITION:add(positions,3,true,34962),NORMAL:add(normals,3,false,34962),COLOR_0:add(colors,3,false,34962)};
  if(faces[3].length)attributes.TEXCOORD_0=add(uvs,2,false,34962);
  let primitives=[];
  faces.forEach((f,material)=>{if(f.length)primitives.push({attributes,indices:add(new Idx(f),1,false,34963),material})});
  doc.nodes.push({name:bone,mesh:doc.meshes.length,translation:p0.M[bone].p,rotation:p0.M[bone].q});
  doc.meshes.push({name:bone,primitives});
 }
 let worst=0,height=0,drift=0,steps=0;
 for(let mode=0;mode<4;mode++){
   let animation={name:names[mode],channels:[],samplers:[]},seconds=[3.4,role.beat,role.beat*.665,1.52][mode];
   // Include exact heel contact and toe-off times even for frame rates that do not divide the step duration.
   let N=mode===0?102:120,cycle=pose(id,mode,0),times=Array.from({length:N+1},(_,i)=>i/N);
   if(mode===1||mode===2)for(let f of [0,.5])for(let u of [.17,.72,1])times.push(frac(f+cycle.df*u));
   times=Array.from(new Set(times)).sort((a,b)=>a-b);
   let frames=times.map(t=>pose(id,mode,t)),input=add(times.map(t=>t*seconds),1,true);
   const channel=(node,target,data)=>{
    animation.channels.push({target:{node,path:target},sampler:animation.samplers.length});
    animation.samplers.push({input,output:add(data,target==='rotation'?4:3),interpolation:'LINEAR'});
   };
   channel(0,'translation',times.flatMap(t=>[0,0,t*cycle.D]));
   bones.forEach((bone,j)=>{
     let tr=frames.map(f=>f.M[bone]);
     channel(j+1,'translation',tr.flatMap(m=>m.p));
     let previous=tr[0].q;
     channel(j+1,'rotation',tr.flatMap(({q})=>{
      if(dot(previous,q)<0)q=q.map(x=>-x);previous=q;return q;
     }));
   });
   doc.animations.push(animation);
   for(let j=0;j<=800;j++){
    const t=j/800,{feet,M,D,df}=pose(id,mode,t);
    for(let i=0;i<2;i++){
      let ankle=M['shoe'+i],knee=M['shin'+i],leg=M['thigh'+i];
      worst=Math.max(worst,len(sub(at(leg,[0,-role.L,0]),knee.p)),len(sub(at(knee,[0,-role.L,0]),ankle.p)));
      const f=feet[i],foot=at(ankle,[0,-.106,f.pivot]);
      if(f.ground){
        height=Math.max(height,Math.abs(foot[1]));steps++;
        if(D>0){
          let ideal=D*(df*.5+Math.floor(t+.5*i)-.5*i)+f.pivot;
          drift=Math.max(drift,Math.abs(foot[2]+t*D-ideal),Math.abs(foot[0]-f.x));
        }
      }
      for(let z of [-.077,.199])assert.ok(at(ankle,[0,-.106,z])[1]>-1e-6);
    }
   }
 }
 assert.ok(worst<.00001&&height<.00001&&drift<.00001);
 doc.buffers.push({byteLength:size});
 let json=Buffer.from(JSON.stringify(doc)),offset=20+align(json.length),out=Buffer.alloc(offset+8+size);
 out.write('glTF',0);out.writeUInt32LE(2,4);out.writeUInt32LE(out.length,8);out.writeUInt32LE(align(json.length),12);out.write('JSON',16);
 out.fill(32,20,offset);json.copy(out,20);out.writeUInt32LE(size,offset);out.write('BIN\0',offset+4);Buffer.concat(bytes).copy(out,offset+8);
 const file='Sternengaertnerin.glb';
 if(write)fs.writeFileSync(file,out);
 assert.ok(fs.readFileSync(file).equals(out),file+' does not match the live pose solver');
 console.log('PASS',role.name,total,'triangles,',names.length,'clips,',steps,'stance samples, foot drift / height / leg gap (mm):',...[drift,height,worst].map(v=>(v*1000).toFixed(5)));
}
generate(0);
