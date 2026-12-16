// Artwork is drawn directly in the model's UV islands. No projected concept pixels.
const fs=require('node:fs'),path=require('node:path')
const {Resvg}=require('@resvg/resvg-js'),{PNG}=require('pngjs')
let s='<svg xmlns="http://www.w3.org/2000/svg" width="2048" height="2048" viewBox="0 0 1024 1024">'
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
 dot(x+.7,y+1.4,r+1.1,'#442507ad');dot(x,y,r,'#925221');dot(x-.16*r,y-.22*r,r*.86,'#d79135');dot(x-.38*r,y-.5*r,r*.55,'#fff9ce')
}
function screw(x,y,r){
 dot(x+2,y+4,r+4,'#20172555');dot(x+1,y+3,r+2,'#20172599');dot(x,y,r+1,'#372a22');dot(x,y-1,r,'#938575');dot(x,y-2,r*.85,'#e0d9c5');line('M'+(x-r*.82)+' '+y+'q2 '+(-r*.8)+' '+(r*.86)+' '+(-r*.8),'#fffcde',r*.12)
 line('M'+(x-r*.55)+' '+(y-2)+'h'+r*1.1+'M'+x+' '+(y-2-r*.55)+'v'+r*1.1,'#3c2a1a',r*.3)
}
function seam(x,y,w,h){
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
spill(23,267,55,156,.48)
spill(57,102,105,82,.54)
spill(443,552,64,73,.62)
spill(311,547,64,55,.63)
spill(404,616,59,45,.67)
spill(408,689,73,42,.76)
spill(736,265,62,52,.88)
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
let seed=68124
const rnd=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296)
let img=PNG.sync.read(new Resvg(s).render().asPng()),a=img.data
let o=new PNG({width:1024,height:1024})
for(let y=0;y<1024;y++)for(let x=0;x<1024;x++){
 const i=y*2048*8+8*x, j=(y*1024+x)*4
 const grain=(rnd()+rnd()-1)*17+2*Math.sin(x*.63-y*2.2)+3*Math.sin(x*.13+Math.sin(y*.18))+3.2*Math.cos(y*.09-x*.18)
 for(let b=0;b<3;b++)o.data[j+b]=Math.max(0,Math.min(255,Math.round((a[i+b]+a[i+4+b]+a[i+8192+b]+a[i+8196+b])*.25+grain)))
 o.data[j+3]=255
}
fs.writeFileSync(path.join(__dirname,'Tin.png'),PNG.sync.write(o))

// Printed stickers reuse the model render and the toy shelf's sky and paper edge.
// Material maps are smaller than the print. Highlights come from the room.
for (const key of ['Metal','Gloss','Relief']){
 const width=key==='Relief'?512:256, m=new PNG({width,height:width}),k=1024/width
 function value(x,y){const i=(Math.max(0,Math.min(1023,y))*1024+Math.max(0,Math.min(1023,x)))*4;return (o.data[i]+o.data[i+1]+o.data[i+2])/765}
 for(let j=0;j<width;j++) for(let i=0;i<width;i++){
   const x=i*k,y=j*k,t=(j*width+i)*4
   const brass=x>739&&y>368&&y<616||y>=960&&x>640||y>782&&x>=464&&x<830
   const enamel=y<470&&x<464||y<365||y<610&&x<730
   const ivory=y>960&&x>=576&&x<640
   const b=key==='Metal'?(ivory?9:brass?172:enamel?79:54):(ivory?125:brass?64:enamel?81:76)
   const r=b+Math.floor((value(x,y)-.5)*12)
   m.data[t]=m.data[t+1]=m.data[t+2]=r
   if(key==='Relief'){
    const u=(value(x-2,y)-value(x+2,y))*.62,v=(value(x,y-2)-value(x,y+2))*.62
    const a=126/Math.hypot(u,v,1)
    m.data[t]=128+a*u;m.data[t+1]=128-a*v;m.data[t+2]=128+a
   }
   m.data[t+3]=255
 }
 fs.writeFileSync(path.join(__dirname,key+'.png'),PNG.sync.write(m))
}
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
