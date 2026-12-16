// Artwork is drawn directly in the model's UV islands. No projected concept pixels.
const fs=require('node:fs'),path=require('node:path')
const {Resvg}=require('@resvg/resvg-js'),{PNG}=require('pngjs')
let s='<svg xmlns="http://www.w3.org/2000/svg" width="2048" height="2048" viewBox="0 0 1024 1024">'
let detail=s+'<rect width="1024" height="1024" fill="#808080"/>'
const box=(x,y,w,h,c,r=0)=>s+='<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+c+'"/>'
const dot=(x,y,r,c)=>s+='<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'"/>'
const line=(d,c,w=1,fill='none')=>s+='<path d="'+d+'" stroke="'+c+'" stroke-width="'+w+'" stroke-linecap="round" stroke-linejoin="round" fill="'+fill+'"/>'
function ramp(id,col,across=false){
 s+='<defs><linearGradient id="'+id+'" x2="'+(across?1:0)+'" y2="'+(across?0:1)+'">'
 col.forEach((c,i)=>s+='<stop offset="'+i/(col.length-1)+'" stop-color="#'+c+'"/>')
 s+='</linearGradient></defs>'
 return 'url(#'+id+')'
}
const c=['93bb16','b8d323','547912','ecad15','f86c0c','b52c0c','e83f1b','ffdf49','341012','fff0c4','291e14','edb43c','b36d16','f9d879','b1b4ad','784018']
box(0,0,1024,1024,'#708f20')
c.forEach((v,i)=>box(i*64,960,64,64,'#'+v))
const tin=ramp('tin',['f8ee6a','bed62b','a4c318','8caa0b','6b9111','41610b'])
const gold=ramp('gold',['885012','efad22','f9d46b','c98e29','a8650b','e9a636','ffdd87','ac7109','7c4513'],true)
const panel=ramp('wing',['6c971d','8bb935','91bc34','749d30','58842a'])
const stripe=ramp('flame',['ffce56','ff7506','ff4804','ce2507'])
function riv(x,y,r=2.5){
 r*=1.28;
 detail+='<circle cx="'+x+'" cy="'+y+'" r="'+(r+1.15)+'" fill="#393939"/><circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="#c8c8c8"/><circle cx="'+x+'" cy="'+y+'" r="'+r*.66+'" fill="#ffffff"/>'
 dot(x+.7,y+1.4,r+1.1,'#442507ad');dot(x,y,r,'#925221');dot(x-.16*r,y-.22*r,r*.86,'#d79135');dot(x-.38*r,y-.5*r,r*.55,'#fff9ce')
}
function screw(x,y,r){
 detail+='<path d="M'+(x-.52*r)+' '+y+'h'+r*1.04+' M'+x+' '+(y-r*.52)+'v'+r*1.04+'" stroke="#0e0e0e" stroke-width="'+r*.26+'"/>'
 dot(x+2,y+4,r+4,'#20172555');dot(x+1,y+3,r+2,'#20172599');dot(x,y,r+1,'#372a22');dot(x,y-1,r,'#938575');dot(x,y-2,r*.85,'#e0d9c5');line('M'+(x-r*.82)+' '+y+'q2 '+(-r*.8)+' '+(r*.86)+' '+(-r*.8),'#fffcde',r*.12)
 line('M'+(x-r*.55)+' '+(y-2)+'h'+r*1.1+'M'+x+' '+(y-2-r*.55)+'v'+r*1.1,'#3c2a1a',r*.3)
}
function seam(x,y,w,h){
 detail+='<path d="M'+x+' '+y+'l'+w+' '+h+'" stroke="#202020" stroke-width="3"/>'
 line('M'+x+' '+y+'l'+w+' '+h,'#32170140',5);line('M'+(x+1.5)+' '+(y+1.5)+'l'+w+' '+h,'#fff999a8',2)
 line('M'+x+' '+y+'l'+w+' '+h,'#594e26',1.7)
}
function trim(x,y,w,h,step){
 for(let i=x+9;i<x+w-6;i+=step)for(let j of [y+6,y+h-7])riv(i,j,2.1)
}
// Wing seen from above. The long direction in the atlas runs from root to tip.
box(0,0,464,466,panel)
// Three strokes taper along the chord. Rip each edge, then drag the last flecks.
for (const [x,y,span,lean] of [[230,130,270,-99],[300,188,227,-86],[365,260,167,-68]]) {
 const edge=(i,side)=>{
  const t=i/50,w=(.38+.62*Math.sin(t*2.9))*(1-.28*t)
  const k=x+t*lean+side*22*w-7*Math.sin(4*t)+[0,-2,1,-3,0,3,2,-1][(i+(side+1)*3)%8]
  return [k,y+t*span]
 }
 let a=[]
 for(let j=0;j<=50;j++)a.push(edge(j,1))
 for(let j=50;j>=0;j--)a.push(edge(j,-1))
 line('M'+a.join('L')+'Z','#ffd30a',1.5,'#ffce04')
 for(let i=0;i<8;i++){
  const [u,v]=edge(i*5+4,-1)
  line('M'+(u-4)+' '+v+'l-1 4','#ffe419',1.2)
 }
}
seam(77,35,0,344);seam(10,246,66,0)
line('M20 31 L424 443M11 379 L416 447','#593300',3)
line('M20 35 L426 447 M9 376 L431 446','#ffe881',3)
for(let i=0;i<17;i++){riv(18+22*i,41+22.6*i,2.45);riv(18+22*i,371+3.85*i,2.55)}

// Side and deck of the metal box
box(471,0,553,164,tin)
line('M481 104L515 61 549 102 585 57 620 97 652 53 684 100 714 55 737 90','#423610',26)
line('M481 104L515 61 549 102 585 57 620 97 652 53 684 100 714 55 737 90','#ffcb19',21)
for(const x of [535,668,812,915,985])seam(x,3,0,157)
trim(476,19,540,122,23)
box(471,170,553,192,ramp('deck',['80900f','dfed4f','acca1a','b4d614','a2c611','d6de40','798511']))
for(const x of [536,669,810,915,985]){seam(x,174,0,183);for(let y=181;y<356;y+=28)riv(x+8,y)}
trim(476,174,540,183,23)
seam(479,186,535,0);seam(479,346,535,0)
// Upper jaw and jaw rail
box(0,470,450,166,tin); trim(6,495,435,119,24)
for(let x of [401])seam(x,474,0,149)
line('M43 571Q44 541 83 545Q76 571 43 571','#d4dc3d',3,'#332812')
line('M45 565Q49 542 80 546','#584112',4)
box(0,644,450,100,ramp('jaw',['d98c0c','ffc422','e8a11d','ad6305']))
trim(6,653,438,79,30)
box(0,749,450,194,ramp('roof',['889f15','eff16c','b6d622','c4da26','aec818','e3e94e','7c9a14']));seam(230,754,0,184);seam(7,846,435,0)
for(let y of [788,904])seam(7,y,435,0)
trim(7,781,435,128,28)
for(let x of [236,414])for(let y=772;y<942;y+=21)riv(x,y)
// Fin inset, red clip plates, gold face and eye
box(469,371,261,241,tin)
seam(505,600,118,-214);seam(585,601,123,-192)
screw(516,564,7)
trim(476,381,245,220,30)
box(741,370,276,245,gold)
for(let x of [806.5,951.5])s+='<ellipse cx="'+x+'" cy="492.5" rx="30" ry="57" stroke="#945012" stroke-width="3.6" fill="none"/>'
line('M757 461Q795 345 866 417Q877 430 902 418Q970 350 1005 461','#ffedab',4)
box(468,621,252,156,ramp('clip',['ff6843','e13114','a11d10']))
trim(483,632,225,132,43)
box(729,621,145,148,'#281d11')
dot(801,695,61,'#ffefc9');dot(786,686,31,'#291a0a');dot(794,673,9,'#fff9df')
box(885,620,137,154,stripe)
box(466,786,176,161,gold);screw(554,867,61)
box(648,786,178,161,ramp('glass',['bb7323','f4c44a','fff4bd','f9ca5b','c07111']))
box(833,786,190,161,ramp('enamel',['a11f0e','f33819','ff6646','d8280e']))
screw(929,867,38)
// Rolled edges, shadows under the overlapping fittings, and a worn lacquer.
function shade(id,c){
 s+='<defs><radialGradient id="'+id+'"><stop stop-color="'+c+'"/><stop offset="1" stop-color="'+c+'" stop-opacity="0"/></radialGradient></defs>'
}
shade('shadow','#261608');shade('sheen','#fff5be')
function spill(x,y,rx,ry,a,id='shadow'){
 s+='<ellipse cx="'+x+'" cy="'+y+'" rx="'+rx+'" ry="'+ry+'" fill="url(#'+id+')" opacity="'+a+'"/>'
}
spill(23,267,55,156,.2)
spill(57,102,105,82,.15)
spill(443,552,64,73,.62)
spill(311,547,64,55,.63)
spill(404,616,59,45,.67)
spill(408,689,73,42,.76)
spill(702,265,68,55,.62)
for(const x of [503,561,828,875,923,970])spill(x,267,53,39,.73)
for(const y of [194,337])line('M475 '+y+'h540','#fff090',1)
line('M14 773H434M14 919H434M16 653H425M9 489H408','#fff393',3)
line('M11 628H437M9 732H433','#5f3612',4)
line('M474 595L579 379H720L679 567L474 595','#465417',4)
line('M480 591L581 383H716','#ebf985',3)
for(let i=0;i<9;i++){riv(572-i*10,402+i*20,2.7);riv(601+i*12,393,2.1)}
line('M490 775V633H709V765','#751304',5)
line('M491 751V635H706','#ffb473',3)
line('M751 489Q756 405 795 390 M809 390 Q850 397 860 432 M901 419 Q962 354 1007 444','#fff9c9',3)
for(const x of [806.5,951.5])s+='<ellipse cx="'+x+'" cy="492.5" rx="28.3" ry="55" stroke="#ffdfa1" stroke-width="3.3" fill="none"/>'
spill(795,408,58,39,.74,'sheen');spill(808,583,46,36,.52,'sheen')
spill(900,721,15,55,.72,'sheen')
for(const x of [905,1000])riv(x,750,2.6)
let z=421
const sample=()=>((z=Math.imul(z,1664525)+1013904223>>>0)/4294967296)
for(let i=0;i<2700;i++){
 const x=sample()*1024,y=sample()*950,h=sample()*4+1
 line('M'+x+' '+y+'l'+(sample()*9-4)+' '+h,i%3?'#43290730':'#fff6d34d',sample()*1.35+.4)
}
for(let [x,y] of [[52,174],[54,355],[399,420]])spill(x+2,y+3,25,22,.7)
for(let [x,y] of [[526,707],[660,707]])spill(x+3,y+5,47,50,.55)
line('M34 557Q47 529 91 541Q76 575 40 577Z','#ebde40',3,'#453208')
line('M36 556Q47 533 87 540','#231a04',6)
s+='</svg>'
// Coat the unique triangles, retaining original panel artwork and bolt locations.
// Physical height is independent of paint colour. Yellow claw marks stay flat.
function finish(){
 const dir=path.resolve(__dirname,'../../../../Vault/RexCheck')
 const b=fs.readFileSync(path.join(dir,'samples.bin'))
 const data=new Float32Array(b.buffer,b.byteOffset,b.byteLength/4)
 const paint=PNG.sync.read(new Resvg(s).render().asPng()).data
 const raised=PNG.sync.read(new Resvg(detail+'</svg>').render().asPng()).data
 const N=1024
 const col=new PNG({width:N,height:N}),normal=new PNG({width:N,height:N})
 const metal=new PNG({width:N,height:N}),rough=new PNG({width:N,height:N})
 const h=new Float32Array(N*N)
 const clamp=(x,hi=1)=>Math.max(0,Math.min(x,hi))
 const sq=x=>x*x
 const gauss=(x,width)=>Math.exp(-sq(x/width))
 const mix=(x,y,a)=>x*(1-a)+y*a
 function smooth(x){x=clamp(x);return x*x*(3-2*x)}
 function noise(x,y,z){
   const a=Math.sin(x*.47+y*.36+z*.57),b=Math.sin(y*.8-x*.18+z*.43)
   return .5*a*b+.28*Math.sin(x*2.6-y*.6+z*.33)+.22*Math.cos(z*4.4+x*.57-y*2.6)
 }
 for(let k=0;k<N*N;k++){
   const p=k*13,m=data[p],x=data[p+1],y=data[p+2],z=data[p+3]
   const nx=data[p+4],ny=data[p+5],nz=data[p+6],a=Math.abs(y)
   const U=data[p+7],V=data[p+8],ao=data[p+9],rim=data[p+10],fold=data[p+11]
   const u=clamp(Math.round(U*2048-.5),2047),v=clamp(Math.round(V*2048-.5),2047),j=(u+2048*v)*4
   const grain=noise(x,y,z),stipple=noise(y*5,x*4,z*6)
   const tool=raised[j]/255-.5
   const brass=[11,18,24,25,26,27,31,32].includes(m)
   const steel=m===12||m===33
   const ink=m===4||m===5||m===8
   const ivory=m===9||m===10
   const clip=[20,21,34,35,36].includes(m)
   const spine=m===15||m===16
   const red=clip||spine
   const polished=brass||steel
   const under=clamp(-nz)
   const abrasion=smooth((rim-.29+stipple*.31)*2)*(ink||ivory?0:.56)
   // A soft shadow from true neighbouring surfaces, with additional relief in
   // screw slots. Keep the enamel saturated in indirect light.
   const shade=clamp(1.04-1.44*ao-.35*fold,.99)
   const dark=Math.max(.27,shade)
   let light=(.81+.23*nz+.06*Math.abs(ny)-.035*nx)*dark
   let spec=0
   if(ink) light=.88+.19*dark
   if(ivory) light=.77+.29*dark+.10*nz
   if(!ink&&!ivory){
     // Long reflections across rolled shoulders and raised lips, interrupted
     // by contact shadows. Use local directions, not a line around the skin.
     const seam=1+.22*tool
     const glint=.57+.43*Math.sin(x*.089+y*.041+z*.118)
     light*=seam
     const across=x+.54*a+.33*z
     light+=.048*Math.sin(across*.086)+.018*grain+.02*stipple
     spec+=rim*(.19+.46*glint)*(.48+clamp(nz+.09))*(red?.83:1)
     spec+=Math.max(0,tool)*.65
     if(m===1||m===2||m===3||m===7||m===13||m===19||m===29){
       // Window streaks break over seams and recesses, strongest on curved metal.
       const q=x+.57*a-.24*z
       const stripe=q-128*Math.floor(q/128)-48
       const band=gauss(stripe,26)+.5*gauss(stripe-13,4)
       spec+=band*.105*clamp(nz+.14)
       spec+=(.08+.45*glint)*gauss(nz-.865,.083)
       if(m===1||m===13||m===7){
         const lineZ=m===1?[-1,21,26,31,38,41,40,32]:m===7?[-42,-38,-34,-27,-16,-7,-8,-10]:[29,33,35,36,37,37,37,36,35,34,31,26]
         const stations=m===1?[0,15,39,68,99,127,137,149]:m===7?[2,7,23,77,119,132,141,146]:[145,149,156,172,210,251,277,317,357,390,418,427]
         let t=1
         while(t<stations.length-1&&x>stations[t])t++
         const roof=mix(lineZ[t-1],lineZ[t],clamp((x-stations[t-1])/(stations[t]-stations[t-1])))
         const distance=roof-z
         const radius=m===13?12:m===7?2.4:3.8
         const edge=gauss(distance-.075*radius,.075*radius)
         spec+=edge*(.26+.48*glint)
         light+=.08*gauss(distance-radius*.52,radius*.4)-.12*gauss(distance-radius*2.85,radius*.84)
       }
       if(m===19){
         const root=gauss(a-43,22)
         light*=1-.25*root
         spec+=.19*gauss(z-.7+.014*(a-45),.54)*gauss(x-260,41)*gauss(a-109,29)
       }
     }
     if(spine||clip){
       light*=.97+.12*gauss(z-24,7)
       spec+=.44*rim*gauss(nz-.56,.48)
       if(spine){spec+=.14*gauss(a-5,2);light+=.13*dark}
     }
     if(polished){
       // Curved fittings pick up narrow bright and dark bands. Cut a second
       // specular lobe into the rolled brass instead of a flat yellow fill.
       const vertical=Math.atan2(ny,nx)
       const stripe=Math.cos(vertical*3.0+.28+z*.014)
       light=.88*dark+.04+.17*nz-.16*gauss(stripe+.5,.27)
       spec+=.52*gauss(stripe-.7,.24)*(1-Math.abs(nz))+.25*rim
       if(m===27&&Math.abs(nx)>.96){
         const r=Math.hypot(a-28,z-75)
         light=.88*dark+.18*Math.sin(.32*y-.10*z)+.06*grain
         spec=.48*gauss(r-22.5,.82)*clamp((z-67)/10)+.42*gauss(r-11.8,.75)*clamp((79-z)/7)
         spec+=.5*gauss(y-.46*z+49,6)+.19*gauss(y-.46*z+27,13)+.16*rim
       }
       if(m===24||m===25||m===26){
         const strip=x-262
         spec+=.53*gauss(strip+3.4,1.8)+.12*gauss(strip-5,2.6)
         light+=.12-.26*gauss(strip-1.2,2.3)
       }
       if(m===31||m===32){
         const radius=Math.hypot(y,z+2)
         spec+=.62*gauss(z-.7*y-8,4)+.42*gauss(radius-17,1)
         light+=.12-.28*gauss(radius-10,2)
       }
       if(steel){
          const radius=Math.hypot(U*1024-554,V*1024-867)
          spec=.55*gauss(V*1024+.41*U*1024-1076,7)+.35*rim
          light*=1.01-.15*gauss(radius-44,5)
          if(paint[j]<93)spec*=.08
       }
     }
   }
   spec=clamp(spec*dark*(1-.55*fold),.96)
   const wear=clamp(16*grain+10*stipple-12,7)
   for(let i=0;i<3;i++){
      const tint=paint[j+i]
      const pigment=mix(tint,[238,191,118][i],abrasion*.49)
      const base=pigment*light*(brass?[1.14,1.03,.79][i]:1)+7*grain+4*stipple-wear
      const value=base+(255-clamp(base,255))*spec*(brass?[1,.82,.48]:[1,.97,.83])[i]
      col.data[4*k+i]=clamp(Math.round(value),255)
      metal.data[4*k+i]=clamp(Math.round((steel?218:brass?186:ink?18:ivory?21:spine?74:clip?116:104)+abrasion*77-ao*50),255)
      rough.data[4*k+i]=clamp(Math.round((steel?62:brass?53:ink?111:ivory?101:red?68:64)+ao*74+grain*19+stipple*7-abrasion*45),255)
   }
   h[k]=tool*1.24+grain*.034+stipple*.012-.29*rim-.32*fold
   col.data[k*4+3]=metal.data[k*4+3]=rough.data[k*4+3]=255
 }
 for(let k=0;k<N*N;k++){
   const offset=d=>Math.abs((data[13*(k+d)+1]??1e6)-data[13*k+1])<3?h[k+d]:h[k]
   const u=(offset(-1)-offset(1))*.67,v=(offset(N)-offset(-N))*.67
   const a=127/Math.hypot(u,v,1)
   normal.data[4*k]=128+a*u;normal.data[4*k+1]=128+a*v;normal.data[4*k+2]=128+a;normal.data[4*k+3]=255
 }
 // Average the scalar material layers. Keep the relief and enamel at full resolution.
 for(let [name,o] of [['Tin',col],['Relief',normal],['Metal',metal],['Gloss',rough]]){
   if(o===metal||o===rough){
      const small=new PNG({width:512,height:512})
      for(let k=0;k<512*512;k++){
        const p=(Math.floor(k/512)*2048+k%512*2)*4
        const v=(o.data[p]+o.data[p+4]+o.data[p+4096]+o.data[p+4100])/4
        small.data[k*4]=small.data[k*4+1]=small.data[k*4+2]=v
        small.data[k*4+3]=255
      }
      o=small
   }
   fs.writeFileSync(path.join(__dirname,name+'.png'),PNG.sync.write(o))
 }
}
if(!process.argv.includes('--cards'))finish()
if(process.argv.includes('--cards')){
 const render=fs.readFileSync(path.resolve(__dirname,'../../../../Vault/RexCheck/hero.png')).toString('base64')
 for(const isCard of [true,false]){
  const h=isCard?256:512
  let scene='<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="512" height="'+h+'">'
  if(isCard)scene+='<rect width="512" height="256" fill="#aae0f2"/><path d="M0 187Q120 111 262 176T512 149V256H0Z" fill="#6cb95a"/><path d="M0 204Q130 135 308 204T512 190V256H0Z" fill="#bbd845"/>'
  scene+='<image xlink:href="data:image/png;base64,'+render+'" x="4" y="0" width="504" height="'+h+'"/></svg>'
  fs.writeFileSync(path.join(__dirname,isCard?'Card.png':'Icon.png'),new Resvg(scene).render().asPng())
 }
}
