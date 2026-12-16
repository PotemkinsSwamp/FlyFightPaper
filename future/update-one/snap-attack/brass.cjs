// Brushed brass on the trail particles and a hand-drawn sticker for the fold view.
const fs=require('node:fs'),path=require('node:path')
const {Resvg}=require('@resvg/resvg-js'),{PNG}=require('pngjs')
const save=(name,data)=>fs.writeFileSync(path.join(__dirname,name+'.png'),data)
const metal=new PNG({width:512,height:256})
const blend=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*Math.max(0,Math.min(1,t)))
const gaussian=x=>Math.exp(-x*x)
for(let y=0;y<256;y++)for(let x=0;x<512;x++){
 const i=4*(512*y+x),dx=(x-128)/116,dy=(y-128)/116
 const r=Math.hypot(dx,dy),a=Math.atan2(dy,dx)
 let v=.56+.23*Math.cos(3*a+.7)+.10*Math.cos(7*a-.8)
 if(r<.59)v=.68+.19*Math.cos(2*a)
 if(r<.25)v=.91+.17*Math.cos(3*a)-.64*gaussian((r-.19)*70)
 v+=.44*gaussian((r-.77)*58)-.4*gaussian((r-.808)*72)
 if(x>257)v=x<299?1:.13+.76*gaussian((y-70)/45)+.52*gaussian((y-191)/33)
 if(x>350)v=.14+.71*gaussian((y-62)/30)+.91*gaussian((y-207)/33)+.15*Math.cos(y*.12)
 const col=v>.79?blend([243,159,47],[255,249,177],(v-.79)*3.25):blend([92,38,10],[243,159,47],v/.79)
 metal.data.set([...col,255],i)
}
save('Brass',PNG.sync.write(metal))
const pathD=(d,c,w)=>'<path d="'+d+'" stroke="'+c+'" stroke-width="'+w+'" fill="none" stroke-linecap="round"/>'
function wheel(x,y,scale){
 let shape='<g transform="translate('+x+' '+y+') scale('+scale+') rotate(23)">'
 for(let i=0;i<14;i++)shape+='<rect x="-7" y="-69" width="14" height="20" rx="2" fill="#ffba28" stroke="#80350b" stroke-width="3" transform="rotate('+i*360/14+')"/>'
 for(const w of [22,15])shape+=pathD('M-49 0H49M0 -49V49',w>20?'#79351a':'#ffb71e',w)
 return shape+'<circle r="47" stroke="#7c3810" stroke-width="22" fill="none"/><circle r="47" stroke="#ffb61b" stroke-width="15" fill="none"/><circle r="18" fill="#ffda4a" stroke="#9c460b" stroke-width="5"/>'+pathD('M-46 -19Q-37 -42 -16 -45','#fff9ae',6)+'</g>'
}
let art=''
const swirl='M62 359C104 156 412 401 434 119'
for(const [c,w] of [['#276030',111],['#a5ce1b',99],['#e0f332',75],['#fffba1',25]])art+=pathD(swirl,c,w)
art+=pathD('M63 426 Q24 174 254 249T471 114','#ffc522',11)
for(let i=0;i<5;i++){
 const x=256+i*26
 art+='<ellipse cx="'+x+'" cy="'+(306+7*i)+'" rx="20" ry="44" transform="rotate(15 '+x+' '+(306+i*7)+')" fill="none" stroke="#713815" stroke-width="14"/>'
 art+='<ellipse cx="'+x+'" cy="'+(306+7*i)+'" rx="20" ry="44" transform="rotate(15 '+x+' '+(306+i*7)+')" fill="none" stroke="#ffcb46" stroke-width="7"/>'
}
art+=wheel(163,232,1.49)+wheel(395,136,.80)
for(const [x,y] of [[272,106],[451,252],[162,390]])art+='<path transform="translate('+x+' '+y+')" d="M0 -26L6 -6 23 0 6 6 0 26 -6 6 -23 0 -6 -6Z" fill="#fffbd4" stroke="#ffb820" stroke-width="4"/>'
save('Card',new Resvg('<svg xmlns="http://www.w3.org/2000/svg" width="512" height="256" viewBox="0 0 512 256"><rect width="512" height="256" fill="#304759"/><g transform="translate(98 -34) scale(.63)">'+art+'</g></svg>').render().asPng())
