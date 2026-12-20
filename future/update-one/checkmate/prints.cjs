// Rebuild the hand-drawn checker prints and the unchanged Captured Pieces drawing, printed with the same edge and crease masks as Paper Shredder.
const {Resvg}=require('@resvg/resvg-js')
const {PNG}=require('pngjs')
const fs=require('node:fs'), path=require('node:path')
const pack=require('../looks/pack.cjs')
const repeat=(n,f)=>Array.from({length:n},(_,i)=>f(i)).join('')
const grad=(id,colors,x=1,y=0)=>'<linearGradient id="'+id+'" x2="'+x+'" y2="'+y+'">'+colors.split(' ').map((c,i,a)=>'<stop stop-color="#'+c+'" offset="'+i/(a.length-1)+'"/>').join('')+'</linearGradient>'
const defs=grad('jade','05303b 069d6d 024749 071937',.45,1)+grad('cream','ca8c49 fff3c3 fffde3 f6cb81 d08f45')
const star=(x,y,z)=>'<path transform="translate('+x+' '+y+') scale('+z+')" d="M0 -19 Q2 -2 16 0 Q2 2 0 19 Q-2 3 -16 0 Q-2 -2 0 -19" fill="#fff7a2" stroke="#ffc745" stroke-width="2"/>'
const rect=id=>'<rect width="632" height="294" fill="url(#'+id+')"/>'
const base='<path d="M-43 0Q0 14 43 0L41 -12L32 -22H-32L-41 -12Z" fill="url(#cream)"/><path d="M-42 -13Q0 -3 42 -13M-33 -23Q0 -15 33 -23" fill="none" stroke="#ac6f33" stroke-width="4"/>'
const horse=`<path d="M-31 -22Q-34 -45 -9 -64L-4 -82L-35 -63L-51 -75L-43 -89L-23 -111L-16 -126L-7 -119L-1 -138L8 -125Q34 -119 42 -77L35 -71L43 -63L32 -57L36 -45L26 -42L32 -22Z" fill="url(#cream)"/>
<path d="M8 -117Q41 -90 22 -53M0 -88Q13 -69 -14 -49" fill="none" stroke="#be8045" stroke-width="5"/><circle cx="-21" cy="-99" r="4" fill="#241c38"/>`+base
const pawn='<path d="M-31 -20Q-9 -31 -13 -63Q-29 -66 -24 -74H24Q29 -66 13 -63Q9 -31 31 -20Z" fill="url(#cream)"/><circle cy="-91" r="24" fill="url(#cream)"/>'+base
const rook='<path d="M-31 -20L-23 -70L-35 -80V-111H-18V-96H-8V-111H8V-96H18V-111H35V-80L23 -70L31 -20Z" fill="url(#cream)"/><path d="M-29 -79H29" stroke="#a16135" stroke-width="6"/>'+base
const trail=rect('jade')+repeat(23,i=>'<path d="M-35 '+(209+i*4)+' C 240 '+(-78+i*5)+' 410 '+(390-i*6)+' 672 '+(i*4-45)+'" stroke="'+['#36faa0','#00a88c','#77ffac','#09b078'][i%4]+'" opacity=".49" stroke-width="'+(4+(i%4)*4)+'" fill="none"/>')+
 '<path d="M-9 175C300 -34 412 296 653 2M-20 290C247 89 361 420 655 97" stroke="#ffe555" fill="none" stroke-width="4"/>'+
 [[52,68,33],[109,228,-20],[260,79,10],[585,183,30],[399,227,37],[307,198,-15],[454,64,12]].map(([x,y,r],i)=>'<path d="M-22 -22H22V22H-22Z" transform="translate('+x+' '+y+') rotate('+r+')" fill="'+['#fff6cf','#211734','#035141'][i%3]+'" stroke="#ffc039" stroke-width="5"/>').join('')+
 [[173,199,-16,1.17,horse],[319,257,13,1,pawn],[487,179,23,1.12,rook]].map(([x,y,r,k,shape])=>'<g stroke="#2f1c33" stroke-linejoin="round" stroke-width="4" transform="translate('+x+' '+y+') rotate('+r+') scale('+k+')">'+shape+'</g>').join('')+
 star(84,134,.92)+star(224,220,.84)+star(372,96,1.29)+star(540,224,.81)+star(593,64,.83)
function draw(body,seed){
 const svg='<svg xmlns="http://www.w3.org/2000/svg" width="1264" height="588" viewBox="0 0 632 294"><defs>'+defs+'</defs>'+body+'</svg>'
 const pic=PNG.sync.read(new Resvg(svg).render().asPng())
 const rnd=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296)
 for(let y=0;y<pic.height;y++)for(let x=0;x<pic.width;x++){
   const i=4*(y*pic.width+x)
   const tooth=43*(rnd()-.5)+7*Math.sin(.51*x+.54*y+Math.sin(x*.073))+6*Math.sin(.93*y-.44*x)+(rnd()>.963?49:0)
   for(let c=0;c<3;c++)pic.data[i+c]=Math.min(255,Math.max(0,pic.data[i+c]+tooth))
 }
 return pic
}
const art=PNG.sync.read(fs.readFileSync(path.join(__dirname,'ChessArt.png')))
function panel(y){
 const half=Math.floor(art.height/2)
 const out=new PNG({width:art.width,height:half-2})
 PNG.bitblt(art,out,0,y*half+1,art.width,half-2,0,0)
 return out
}
const file=path.join(__dirname,'CheckmatePrints.png')
const result=pack([panel(0),draw(trail,6),panel(1)])
if(fs.existsSync(file)){
 const a=PNG.sync.read(fs.readFileSync(file)),b=PNG.sync.read(result)
 for(let y=0;y<172;y++){
  const row=p=>p.data.subarray((y*p.width+340)*4,(y*p.width+680)*4)
  if(!row(a).equals(row(b)))throw Error('Changed Captured Pieces print')
 }
}
fs.writeFileSync(file,result)
