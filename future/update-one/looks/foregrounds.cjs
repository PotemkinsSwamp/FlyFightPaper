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
// Hold the wire still and pull the entire dressed plane over its last turn.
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
 const pose='translate('+tip.join(' ')+') rotate(-32) scale(-.67 .51)'
 const band=hat.replace('HAT_POSE','translate('+bx+' '+(by-6)+') rotate('+pitch+') scale(.89)')
 return coil+'<g transform="translate(62 9)">'+dart(pose)+band+
  '<g transform="translate('+tip.join(' ')+')"><circle r="38" fill="url(#red)" stroke="#980822" stroke-width="5"/>'+
  '<path d="M-22 -6 Q-17 -24 0 -24" fill="none" stroke="#fff3bb" stroke-width="9" stroke-linecap="round"/></g></g>'
}
function crystal(){
 // Positions are the points where the crystal roots break through the paper.
 const roots=[[50,316],[360,246],[89,647],[367,654]]
 const gem=(i,x,y,a,s)=>{
  const [u,v]=roots[i]
  return `<g transform="translate(${x} ${y}) rotate(${a}) scale(${s}) translate(${-u} ${-v})" clip-path="url(#cut${i})"><use xlink:href="#quartz"/></g>`
 }
 const flash=(x,y,r)=>`<g transform="translate(${x} ${y}) scale(${r})">
  <circle r="1.55" fill="url(#shine)"/>
  <path fill="#fff" d="M0 -1Q.06 -.08 .78 0Q.06 .05 0 1Q-.08 .07 -.78 0Q-.06 -.05 0 -1Z"/></g>`
 const paper=`<defs>
  <g id="quartz">${image('art/crystals.png',680,680)}</g>
  ${roots.map((_,i)=>`<clipPath id="cut${i}"><rect x="${i%2*340}" y="${i>1?340:0}" width="340" height="340"/></clipPath>`).join('')}
  <clipPath id="page"><rect width="1000" height="480"/></clipPath>
  <clipPath id="strip"><rect width="360" height="480"/></clipPath>
  <g id="grain" clip-path="url(#strip)">${image('art/flight-layers.png',1024,1536,'translate(-23 -520)')}</g>
  <radialGradient id="shine"><stop stop-color="#fff"/><stop offset=".36" stop-color="#6bfaff" stop-opacity=".65"/><stop offset="1" stop-color="#55eaff" stop-opacity="0"/></radialGradient>
  <radialGradient id="aura" cx=".55" cy=".5" r=".6">
   <stop stop-color="#b3fcff"/><stop offset=".46" stop-color="#468aff" stop-opacity=".72"/>
   <stop offset="1" stop-color="#7534ef" stop-opacity=".27"/>
  </radialGradient>
  <linearGradient id="ice"><stop stop-color="#75ecff" stop-opacity="0"/>
   <stop offset=".5" stop-color="#3ceaff" stop-opacity=".68"/><stop offset="1" stop-color="#9e55ff" stop-opacity=".86"/>
  </linearGradient>
 </defs>
 <g clip-path="url(#page)">
  <use xlink:href="#grain"/><use xlink:href="#grain" transform="translate(720 0) scale(-1 1)"/>
  <use xlink:href="#grain" x="720"/>
  <rect width="1000" height="480" fill="url(#aura)"/>
 </g>`
 const burst=gem(0,510,261,20,1.055)+gem(1,537,258,25,1.155)+
  gem(3,860,121,24,.225)+gem(3,274,118,8,.16)+gem(3,657,402,76,.18)+
  gem(3,871,317,61,.22)+gem(3,190,389,14,.095)+gem(3,863,188,36,.19)
 const plane=dart('translate(42 252) rotate(-27) scale(-1.03 .565)')
 // Transparent facets follow the folds. Leave the nose and star visible.
 const frost=`<path fill="url(#ice)" d="M189 212L703 68L569 190L564 285L494 267L354 445L188 342Z"/>
  <path fill="#1c4ec7" opacity=".5" d="M289 233L568 190L454 223L564 285L343 265L420 253Z M410 328L494 267L354 445Z"/>
  <path fill="#fff" opacity=".64" d="M286 187L700 69L464 166Z M398 248L568 191L451 255Z M350 308L494 267L411 325Z"/>
  <path fill="#a9ffff" opacity=".68" d="M317 220L464 166L500 200Z M356 309L417 320L354 443Z"/>
  <path fill="none" stroke="#337fc2" stroke-width="8" d="M487 237L389 242L341 224L294 240L233 223M393 241L358 267L301 273L267 303"/>
  <path fill="none" stroke="#efffff" stroke-width="5" d="M487 234L389 239L341 221L294 237L233 220M392 238L358 264L301 270L267 300M341 221L330 195L367 163M358 264L368 299L411 324L394 363"/>`
 const growth=gem(2,405,212,-39,.59)+gem(0,433,243,5,.79)+
  gem(1,451,247,9,.99)+gem(2,417,259,91,.66)+gem(3,362,272,61,.34)+
  gem(2,369,330,52,.405)
 return paper+'<g clip-path="url(#page)">'+burst+plane+frost+growth+flash(369,330,19)+flash(429,247,50)+flash(363,272,22)+
  flash(636,83,29)+flash(836,287,31)+flash(215,130,25)+flash(582,410,18)+'</g>'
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
