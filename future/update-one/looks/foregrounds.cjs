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
const hat=`<g transform="translate(307 186) rotate(-6) scale(.96 .97)" stroke-linejoin="round" stroke-linecap="round">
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
function jack(){
 return dart('translate(74 219) rotate(-26) scale(-.66 .55)')+hat+
 `<circle cx="74" cy="220" r="40" fill="url(#red)" stroke="#980822" stroke-width="5"/>
 <path d="M51 213 Q56 196 71 196" fill="none" stroke="#fff3bb" stroke-width="9" stroke-linecap="round"/>`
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
module.exports=function build(){
 const art=defs+image('art/backgrounds.png',1024,1536)+
  '<g transform="translate(12 14)">'+jack()+'</g>'+
  '<g transform="translate(12 523)">'+mint()+'</g>'+
  '<g transform="translate(12 1021)">'+snare()+'</g>'
 const svg='<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1024" height="1536">'+art+'</svg>'
 return PNG.sync.read(new Resvg(svg).render().asPng())
}
