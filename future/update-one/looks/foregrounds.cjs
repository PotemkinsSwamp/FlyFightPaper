// Foreground art in local card coordinates. The plane is the menu sprite.
// Each chain has a rear section, a turn around the wing and a lit front section.
const {Resvg}=require('@resvg/resvg-js')
const {PNG}=require('pngjs')
const path=require('node:path'),fs=require('node:fs')
const image=(file,w,h,transform='')=>'<image xlink:href="data:image/png;base64,'+
 fs.readFileSync(path.resolve(__dirname,file)).toString('base64')+'" width="'+w+'" height="'+h+
 '" transform="'+transform+'"/>'
const dart=pose=>image('../../../assets/ui/mainmenu/ready/plane.png',680,589,pose+' translate(-654 -3)')
const defs=`<defs>
<radialGradient id="red" cx=".32" cy=".25" r=".75"><stop stop-color="#ff938b"/><stop offset=".43" stop-color="#ff342b"/><stop offset=".86" stop-color="#ce1124"/><stop offset="1" stop-color="#950d2b"/></radialGradient>
<linearGradient id="gold" x2=".3" y2="1"><stop stop-color="#fff592"/><stop offset=".6" stop-color="#ffc108"/><stop offset="1" stop-color="#e7800b"/></linearGradient>
<linearGradient id="iron" x2=".23" y2="1"><stop stop-color="#efeec9"/><stop offset=".4" stop-color="#a4c0c1"/><stop offset="1" stop-color="#59647a"/></linearGradient>
</defs>`
const hat=`<g transform="HAT_POSE" stroke-linejoin="round" stroke-linecap="round">
 <path d="M-72 5 Q-110 -97 -173 -41 Q-110 -186 -1 -84 Q80 -185 140 -70 Q73 -107 66 9Z" fill="#471833" opacity=".32" transform="translate(4 9)"/>
 <path d="M-74 4 Q-110 -97 -174 -37 C-130 -181 -23 -125 11 -61 L-4 10Z" fill="url(#red)" stroke="#960d24" stroke-width="5"/>
 <path d="M-148 -74 Q-105 -142 -48 -96" fill="none" stroke="#ffac77" stroke-width="7"/>
 <path d="M-6 7 C-22 -69 73 -206 152 -65 Q80 -96 66 10Z" fill="url(#gold)" stroke="#c26815" stroke-width="5"/>
 <path d="M9 -35 Q43 -131 106 -99" fill="none" stroke="#fff4a5" stroke-width="9"/>
 <path d="M-88 -14 Q-17 -39 83 -12 L77 20 Q-8 -1 -81 19Z" fill="url(#gold)" stroke="#b46213" stroke-width="5"/>
 <path d="M-77 -8 Q2 -29 72 -7" stroke="#fff184" stroke-width="7" fill="none"/>
 <g fill="url(#gold)" stroke="#b35f11" stroke-width="4"><circle cx="-171" cy="-39" r="22"/><circle cx="150" cy="-65" r="22"/></g>
 <path d="M-182 -43 l6 -7 M139 -69 l7 -8" fill="none" stroke="#ffffae" stroke-width="7"/>
</g>`
// A coiled wire curves into the open box. Derive the wire endpoint
// and the collar from the back of the same dart fold, not a wing tip.
function jack(){
 const angle=-32*Math.PI/180
 const tip=[67,199]
 const fold=(x,y)=>[tip[0]-.67*(x-654)*Math.cos(angle)-.51*(y-3)*Math.sin(angle),
                    tip[1]-.67*(x-654)*Math.sin(angle)+.51*(y-3)*Math.cos(angle)]
 const [x,y]=fold(217,475)
 const [bx,by]=fold(379,252)
 const pitch=Math.atan2(y-tip[1],x-tip[0])*180/Math.PI
 const stroke=(d,front)=>'<g fill="none" stroke-linejoin="round" stroke-linecap="round">'+
   '<path d="'+d+'" stroke="#30324e" stroke-width="23"/>'+
   '<path d="'+d+'" stroke="'+(front?'#bdc9e1':'#74829f')+'" stroke-width="16"/>'+
   '<path d="'+d+'" transform="translate(-2 -3)" stroke="'+(front?'#ffffee':'#a5b7cb')+'" stroke-width="6"/></g>'
 // Half coils alternate across the bent axis. Draw the back halves first.
 const turns=[
   'M'+x+' '+y+' C478 256 512 207 515 163',
   'M515 163 C520 115 453 140 471 218',
   'M471 218 C488 294 582 209 574 141',
   'M574 141 C563 82 491 144 533 210',
   'M533 210 C578 281 670 181 634 127',
   'M634 127 C601 81 555 174 612 200',
   'M612 200 C694 237 743 155 691 146',
   'M691 146 C635 137 624 204 662 231',
   'M662 231 Q705 257 697 310'
 ]
 let coil='<clipPath id="rim"><path d="M300 0H800V277L546 269V455H300Z"/></clipPath><g clip-path="url(#rim)">'
 for(const i of [7,5,3,1,8,6,4,2,0])coil+=stroke(turns[i],i%2===0)
 coil+='</g>'
 const socket='<g transform="translate('+x+' '+y+') rotate('+pitch+')">'+
  '<path d="M-51 -13L16 -21Q27 -2 20 18L-51 13Z" fill="url(#iron)" stroke="#25324d" stroke-width="5"/>'+
  '<ellipse cx="9" rx="9" ry="21" fill="url(#gold)" stroke="#753f13" stroke-width="4"/></g>'
 const pose='translate('+tip.join(' ')+') rotate(-32) scale(-.67 .51)'
 const band=hat.replace('HAT_POSE','translate('+bx+' '+(by-6)+') rotate('+pitch+') scale(.89)')
 return coil+socket+dart(pose)+band+
  '<g transform="translate('+tip.join(' ')+')"><circle r="38" fill="url(#red)" stroke="#980822" stroke-width="5"/>'+
  '<path d="M-22 -6 Q-17 -24 0 -24" fill="none" stroke="#fff3bb" stroke-width="9" stroke-linecap="round"/></g>'
}
function crystal(){
 // The back cluster is part of the purple paper. A cutout from that same
 // print grows through the near fold, leaving the star and nose legible.
 const stones=image('art/flight-layers.png',1024,1536,'translate(-12 -520)')
 const crystalEdge='M485 282L517 269L578 306L577 265L636 221L672 241L645 372L711 326L785 346L807 368L668 461L592 463L489 349Z'
 const layer='<clipPath id="prisms"><path d="'+crystalEdge+'"/></clipPath>'+
  '<g clip-path="url(#prisms)">'+stones+'</g>'
 const glint=(x,y,r)=>'<path transform="translate('+x+' '+y+') scale('+r+')" fill="#fff" d="M0 -1Q.06 -.08 .78 0Q.06 .05 0 1Q-.08 .07 -.78 0Q-.06 -.05 0 -1Z"/>'
 return dart('translate(51 244) rotate(-29) scale(-.92 .615)')+
  `<defs><linearGradient id="spill"><stop stop-color="#4fdeff" stop-opacity="0"/><stop offset="1" stop-color="#7b71ff" stop-opacity=".68"/></linearGradient></defs>
   <path d="M171 211L649 82L544 302L497 300L365 455L186 336Z" fill="url(#spill)"/>
   <path d="M484 268L399 268L369 252L314 259L276 232L312 248L376 241L404 257L475 249Z" fill="#57cce8"/>
   <path d="M490 260L402 263L372 246L313 253L276 232" stroke="#f8ffff" fill="none" stroke-width="6"/>`+
  '<g transform="translate(473 271) rotate(-17) scale(.70 .88) translate(-592 -463)">'+layer+'</g>'+
  '<clipPath id="cyan"><path d="M669 246L764 101L881 13L842 197L688 322L659 363Z"/></clipPath>'+
  '<g transform="translate(535 268) rotate(166) scale(.53 .55) translate(-661 -361)" clip-path="url(#cyan)">'+stones+'</g>'+
  glint(462,259,34)+glint(821,204,26)+glint(222,150,23)
}
function tractor(){
 // The small dart sits in the beam, with the nearest ring crossing in front.
 return dart('translate(335 349) rotate(-23) scale(-.46 .258)')+
  '<path d="M339 432C336 460 662 462 649 431" fill="none" stroke="#ecffe2" stroke-width="7" stroke-linecap="round"/>'
}
function mint(){
 const film=`<path d="M208 129 H528 L498 147 H179Z M230 163 H386 L359 175 H213Z
 M781 170 L608 379 H655 L826 170Z M827 202 L697 360 H718 L843 212Z" fill="#ffffff" opacity=".26"/>`
 return dart('translate(178 163) scale(1.24 .85) rotate(-26) scale(-.69 .69)')+
 film+image('../fold-effects/mint/Label.png',314,108,'translate(640 351) rotate(-8)')
}
function chain(points,sz=1){
 let pieces=''
 for(let k=1;k<points.length;k++){
  let [a,b]=points[k-1], [c,d]=points[k]
  const angle=Math.atan2(d-b,c-a)*180/Math.PI, dist=Math.hypot(d-b,c-a)
  const n=Math.max(1,Math.round(dist/(27*sz)))
  for(let i=0;i<n;i++){
   let t=(i+.5)/n,x=a+t*(c-a),y=b+t*(d-b),w=dist/n*.72,h=i%2?4.6*sz:11.7*sz
   pieces+=`<g transform="translate(${x} ${y}) rotate(${angle})" fill="none" stroke-linecap="round">
    <ellipse rx="${w}" ry="${h}" cy="3" stroke="#10202f" stroke-width="${15*sz}"/>
    <ellipse rx="${w}" ry="${h}" stroke="url(#iron)" stroke-width="${9*sz}"/>
    <path d="M-11 -${h} h13" stroke="#edfff1" stroke-width="${3*sz}"/>
   </g>`
  }
 }
 return pieces
}
function snare(){
 const lower=chain([[469,429],[391,304],[312,136]],.80)+chain([[529,432],[580,261]],.85)
 const back=chain([[496,428],[395,67]],.63)+chain([[518,426],[556,46]],.65)
 const front=chain([[312,136],[390,114],[483,83],[557,45]],.92)+chain([[396,65],[468,119],[517,193],[585,261]],.95)
 return back+dart('translate(756 35) rotate(10) scale(.75 .52)')+lower+front
}
module.exports=function build(sheet){
 const art=defs+(sheet==='flights'?
  image('art/flight-layers.png',1024,1536)+
  '<g transform="translate(12 14)">'+jack()+'</g>'+
  '<g transform="translate(12 520)">'+crystal()+'</g>'+
  '<g transform="translate(12 1020)">'+tractor()+'</g>':
  image('art/backgrounds.png',1024,1536)+
  '<g transform="translate(12 523)">'+mint()+'</g>'+
  '<g transform="translate(12 1021)">'+snare()+'</g>')
 const svg='<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1024" height="1536">'+art+'</svg>'
 return PNG.sync.read(new Resvg(svg).render().asPng())
}
