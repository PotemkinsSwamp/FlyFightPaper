// Rebuild the three paper prints using the shared Looks paper edge and crease layers.
const { Resvg } = require('@resvg/resvg-js')
const { PNG } = require('pngjs')
const fs = require('node:fs'), path = require('node:path')
const strip = require('../looks/pack.cjs')
const uri = file => 'data:image/png;base64,'+fs.readFileSync(path.resolve(__dirname,file)).toString('base64')
const plane=uri('../../../assets/ui/mainmenu/ready/plane.png')
const sheet=uri('../../../../Vault/Shredder/stock.png')
const range=(n,f)=>Array.from({length:n},(_,i)=>f(i)).join('')
function print(defs,group,seed){
 const svg='<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1264" height="588" viewBox="0 0 632 294"><defs>'+defs+'</defs>'+group+'</svg>'
 const pic=PNG.sync.read(new Resvg(svg).render().asPng())
 // Pencil tooth and short intersecting strokes at twice the drawing size.
 const random=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296)
 for(let y=0;y<pic.height;y++) for(let x=0;x<pic.width;x++){
  const i=4*(y*pic.width+x),p=pic.data
  const grain=34*(random()-.5)+6*Math.sin(.33*x+.55*y+Math.sin(x*.068))+5*Math.sin(.97*y-.54*x)+ (random()>.967?40:0)
  for(let c=0;c<3;c++) p[i+c]=Math.min(255,Math.max(0,p[i+c]+grain))
 }
 return pic
}
const grad=(id,a,b,c)=>`<linearGradient id="${id}" x2="0" y2="1"><stop stop-color="${a}"/><stop offset=".44" stop-color="${b}"/><stop offset="1" stop-color="${c}"/></linearGradient>`
const gold=grad("gold","#fff289","#ffc125","#df7511")
const steel=grad("metal","#8ba1bb","#fff9ed","#445775")
const bg=(id)=>'<rect width="632" height="294" fill="url(#'+id+')" />'
const burst=(x,y,color)=>`<g transform="translate(${x} ${y})" fill="${color}">${range(22,i=>`<path transform="rotate(${i*16.36})" d="M ${35+i%4*24} 0 L 620 -60 L 640 60 Z"/>`)}</g>`
const bolt=(x,y,r)=>`<g transform="translate(${x} ${y}) scale(${r/20})"><circle r="24" fill="#1b161e"/><circle r="20" fill="url(#metal)" stroke="#f6efd6" stroke-width="2"/><path d="M-9 -8 L9 8 M9 -8 L-9 8" stroke="#2f2a32" stroke-width="6"/></g>`
function roll(n){
 return range(n,i=>`<g transform="translate(${i*34} 0)"><path fill="url(#metal)" stroke="#31253d" stroke-width="3" d="M0 0L11 -12H30L25 -3V38L20 47L0 47Z"/><path fill="#34445d" d="M20 9L32 -2V33L20 48Z"/><path fill="#fcfded" d="M2 2L12 -9H23L14 1Z"/></g>`)
}
const stock=`<image width="1024" height="1024" xlink:href="${sheet}"/>`
const skin=print(steel+gold+'<clipPath id="stripe"><rect x="-200" y="-64" width="1112" height="94"/></clipPath>',
 `<g transform="rotate(-15 316 147)"><g transform="translate(-150 -100) scale(1.02)">${stock}</g>
 <rect x="-100" y="66" width="850" height="168" rx="10" fill="#121223" stroke="#ffc123" stroke-width="13"/>
 <g transform="translate(-98 94)">${roll(25)}</g><g transform="translate(-83 166)">${roll(25)}</g>
 <g transform="translate(0 270)" clip-path="url(#stripe)"><g transform="translate(-180 -514)">${stock}</g></g>
 <path stroke="#ffd848" stroke-width="9" d="M-80 217H760"/>
 ${bolt(158,30,19)}${bolt(305,26,17)}</g>`,9)
function shred(x,y,a,w,h,wing=false){
 const shape=wing?'M-40 20L45 -22L18 14L5 9L-3 22L-17 15Z':'M-44 -14L-24 -17L-2 -9L44 -19L39 14L8 20L-23 12L-44 19Z'
 return `<g transform="translate(${x} ${y}) rotate(${a}) scale(${w/90} ${h/40})">
 <path d="${shape}" transform="translate(2 6)" fill="#12234e" opacity=".65"/>
 <path d="${shape}" fill="#fffbed" stroke="#fff" stroke-width="2"/>
 <path d="${wing?'M-40 20L45 -22L5 9L-3 22L-17 15Z':'M-24 -17L-2 -9L8 20L-23 12Z'}" fill="#a8bddb"/>
 <path d="${wing?'M-17 15L45 -22L5 9Z':'M-2 -9L44 -19L8 20Z'}" fill="#e7e2db"/></g>`
}
const gust=range(16,i=>`<path d="M-12 ${69+i*12}Q176 ${-50+18*i} 299 ${146+i*6} T660 ${-20+21*i}" fill="none" stroke="${i%4?'#83eefa':'#ebffff'}" stroke-width="${2+i%4}" opacity=".48"/>`)
const scraps=print(grad('sea','#113779','#0488be','#075680'),bg('sea')+gust+
 [[61,178,21,30,16],[62,73,-37,60,29],[91,141,-24,66,44,1],[126,231,20,90,46],[177,108,24,133,72],[214,40,-22,57,36],[227,184,-29,58,31],[252,244,-6,84,39],[320,92,23,71,30],[365,150,4,140,80,1],[435,45,15,69,41],[480,103,-30,69,35],[490,250,20,66,38],[538,193,-21,113,52],[559,57,33,76,51,1],[602,239,-51,40,31]].map(s=>shred(...s)).join(''),17)
const machine=`<g transform="translate(91 188) rotate(-4 225 0) scale(1 .79)">
 <rect y="-29" width="450" height="90" rx="13" fill="#26192c" stroke="#ffc226" stroke-width="8"/>
 <g transform="translate(23 -28)">${roll(12)}</g>
 <rect x="-5" y="8" width="460" height="61" fill="#181420" stroke="#ffc01a" stroke-width="6"/>
 ${range(7,i=>`<path d="M${i*60+1} 64l28 -50h29l-28 50Z" fill="url(#gold)"/>`)}
 ${bolt(17,37,9)}${bolt(430,37,9)}
 </g>`
const cut=print(steel+gold+grad('red','#711639','#e0382e','#8b1642'),bg('red')+burst(300,142,'#f35726')+
 '<path d="M73 127L8 99L78 104L61 52L133 107L151 28L177 117L426 93L479 17L479 77L596 40L565 102L631 93L530 172L76 194Z" fill="#ffcc1a"/>'+
 '<image xlink:href="'+plane+'" width="215" height="186" transform="translate(312 16) scale(1.53 .83) rotate(-39) translate(-207 -1)"/>'+
 machine+[[97,267,-26,73,26],[172,266,16,70,31],[266,258,-24,60,27],[333,262,-12,64,34],[413,260,22,70,29],[494,250,-47,63,27],[571,241,14,49,27]].map(s=>shred(...s)).join(''),27)
fs.writeFileSync(path.join(__dirname,'ShredderPrints.png'),strip([skin,scraps,cut]))
