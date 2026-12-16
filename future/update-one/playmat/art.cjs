// Original Toybox road print. Coordinates are pixels in First Fold's skin-sheet layout.
// Run with Node and @resvg/resvg-js + pngjs. The SVG symbols stay independently editable.
module.exports=function roadArt(dir){
const fs=require('node:fs'),path=require('node:path')
const {Resvg}=require('@resvg/resvg-js'),{PNG}=require('pngjs')
const save=(name,data)=>fs.writeFileSync(path.join(dir,name),data)
const routes=[
 [[366,425],[316,427,268,415,240,458],[212,501,238,543,164,553],[106,563,100,599,70,643]],
 [[366,425],[439,423,437,489,486,492],[545,497,566,522,575,572],[580,601,604,620,691,639]]
]
let seed=7559
const random=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296)
function png(file,s,w=1024,h=w,view='0 0 '+w+' '+h,paper=false) {
 const svg='<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="'+w+'" height="'+h+'" viewBox="'+view+'">'+s+'</svg>'
 const p=PNG.sync.read(new Resvg(svg).render().asPng())
 if(paper) for(let i=0;i<p.data.length;i+=4){
   const x=i/4%w,y=Math.floor(i/(4*w))
   const grain=(random()+random()+random()-1.5)*11+Math.sin(x*.61+y*1.2)*1.9+Math.sin(x*2.1-y*.48)*2.2
   for(let k=i;k<i+3;k++)p.data[k]=Math.max(0,Math.min(255,Math.round(p.data[k]+grain)))
 }
 save(file+'.png',PNG.sync.write(p))
}
const shape=(d,fill,outline='none',width=1)=>`<path d="${d}" fill="${fill}" stroke="${outline}" stroke-width="${width}" stroke-linejoin="round" stroke-linecap="round"/>`
const box=(x,y,w,h,color,r=0)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${color}"/>`
const oval=(x,y,w,h,c)=>`<ellipse cx="${x}" cy="${y}" rx="${w}" ry="${h}" fill="${c}"/>`
const pos=(art,x,y,k=1,a=0)=>`<g transform="translate(${x} ${y}) rotate(${a}) scale(${k})">${art}</g>`
const use=(id,...p)=>pos(`<use xlink:href="#${id}"/>`,...p)
function road(d,w=42,dashes=true){
 return shape(d,'none','#6a762c',w+5)+shape(d,'none','#fff0bf',w+3)+shape(d,'none','#494652',w)
  +shape(d,'none','#585460',w-3)+(dashes?`<path d="${d}" fill="none" stroke="#fff3ce" stroke-width="${w*.077}" stroke-dasharray="11 9"/>`:'')
}
function car(c,light,shade){
 const glass='#86daee',ink='#362631'
 return oval(1.7,3,14,21,'#1b13268c')+[-1,1].map(side=>[-11,10].map(y=>box(11*side-2.9,y-4.9,5.8,10,ink,2)).join('')).join('')
  +shape('M-12 -13Q-12 -21 -5 -21L5 -21Q12 -21 12 -13L12 14Q12 21 6 21H-6Q-12 21 -12 14Z',shade,ink,1.5)
  +box(-11,-20,21.3,38,c,6)+shape('M-9 -10Q0 -14 9 -10L7 -4H-7Z',glass,ink,1.3)
  +shape('M-7 7H7L9 12Q0 15 -9 12Z','#59a7c1',ink,1.1)
  +shape('M-8 -4L-10 -8L-10 10L-8 6Z M8 -4L10 -8L10 10L8 6Z',glass,ink,.8)
  +box(-6.9,-3.6,14,10,light,2.6)+box(-6.7,-2,13.8,8.4,c,2.6)
  +shape('M-9 -10L-6 -6L-1 -11Z M-3 9L-6 12L-2 12L1 9Z','#e3ffff')
  +box(-4,-20,8,1.7,ink,1)+box(-3,16,6,2.4,'#fff5c7',.9)
  +[-7.6,7.6].map(x=>oval(x,-17.3,2.5,2,'#fff3b4')+oval(x,-18,1.8,1.1,'white')+box(x-1.9,15,4,2.5,'#ffbf61',1)).join('')
  +shape('M-10 -14 Q-9 -18 -6 -19M-10 13L-9 15','none',light,1.4)
}
const cars=[car('#098dd5','#70ecfa','#105585'),car('#ee392a','#ff9655','#af211b')]
if(require.main!==module) return {car,cars,shape,pos,box,oval,png}
for(let i=0;i<2;i++) png(i?'Red':'Blue',pos(cars[i],512,512,2.25))
const tree=oval(3,15,14,3.6,'#38562166')+shape('M-3 16L-2 5L-8 -1L-7 -3L0 2L5 -4L7 -2L2 6L3 16Z','#99482a','#5b3721',1.3)+shape('M-4 5C-19 6 -17 -10 -9 -10C-11 -22 7 -24 8 -12C18 -13 18 5 8 5Q3 10 -4 5Z','#107448','#235439',1.6)+shape('M-12 -6Q-11 -11 -6 -10C-7 -21 5 -20 6 -12Q14 -10 11 -4Q7 -1 4 -3Q2 4 -4 1Q-12 2 -12 -6','#30984d')+oval(-3,-14,3,1.9,'#80b637')+oval(-8,-7,2,1.4,'#a7c744')
const house=oval(1,25,40,6,'#36572a69')+box(-31,-26,8,17,'#913823',1)+shape('M-34 -11 L34 -11 L34 24L-34 24Z','#ffcf4b','#7c4532',1.6)+box(-33,-10,66,7,'#da8831')+box(-32,-5,64,15,'#ffeb98')+shape('M-38 -8L-27 -27L24 -27L38 -8Z','#e73721','#9c3425',1.6)+shape('M-37 -9L-26 -26H23L21 -23H-23Z','#ff6334')+shape('M-25 -11L-20 -20M-13 -17L-11 -24M8 -12L7 -19M28 -11L24 -18','none','#af2d26',1.3)+box(-7,4,14,21,'#bf3022',1)+box(-4,6,8,7,'#3b93b7',.7)+oval(4,16,1.4,1.4,'#fff09f')+[-26,-16,16,26].map(x=>box(x-4,-4,8,9,'#277fb1',.6)+box(x-4,9,8,9,'#1b83b6',.6)+box(x-4,-4,8,2,'#6cd6eb')).join('')+box(-10,24,20,3,'#fff3c3')
const pond=shape('M-21 17C-25 6 -17 -9 -10 -23 Q0 -37 12 -21 C24 -2 27 20 12 26Q-14 33 -21 17Z','#14afcf','#fff0ad',4)+shape('M-17 16Q-19 7 -14 -7Q-2 -4 5 -10Q13 -13 17 3C22 25 -10 31 -17 16','#56ceed')+[-1,1].map(s=>shape('M-13 '+(s*8)+' q3 3 6 0 q3 3 6 0 M3 '+(s*8+6)+'q3 3 6 0q3 3 6 0','none','#fffbcd',1.9)).join('')
const defs='<defs><g id="tree">'+tree+'</g><g id="house">'+house+'</g><g id="pond">'+pond+'</g></defs>'
let field=box(0,0,1024,1024,'#a6cc32')
for(let i=0;i<290;i++) field+=oval(random()*1024,random()*1024,12+random()*48,12+random()*32,['#a1c728','#afd339','#b8d634','#97c737'][i%4])
for(let i=0;i<1390;i++)field+=pos(i%8?shape('M-3 -1L0 2L0 -2L3 -3','none','#649b34',1.6):oval(0,0,3,2,'#fff6b4')+oval(4,2,3,2,'#fce665'),random()*1024,random()*1024,.54+random()*.9,random()*60-30)
const pathOf=pts=>'M'+pts[0]+' C'+pts.slice(1).join(' ')
let top=field
for(const [x,y,s,a] of [[120,398,1,18],[478,551,1.06,-7],[303,372,.69,-5],[286,516,.90,9],[594,399,1,11],[427,372,.67,8],[94,594,.66,-11],[653,544,1,-5],[86,272,1,5],[295,638,.86,4],[527,665,.83,7]])top+=use('house',x,y,s,a)
for(const [x,y,k] of [[331,478,.82],[333,543,.91],[279,565,.81],[173,493,.89],[190,514,.79],[222,410,.83],[309,331,.72],[150,440,1],[128,516,.84],[404,380,.92],[472,427,.74],[430,524,.74],[419,562,.7],[462,586,.85],[530,557,1.15],[562,439,1.1],[627,585,.75],[685,488,.8],[210,600,.8],[360,242,.8],[319,275,.9],[413,264,1],[447,322,.7],[285,274,1],[406,625,.83],[551,627,1.23],[139,357,.8],[73,489,1.15],[49,448,.83],[100,455,1]])top+=use('tree',x,y,k,random()*25-13)
top+=use('pond',625,476,1.18,35)+use('pond',133,467,.91,28)
top+=road('M0 337Q101 294 184 356T190 473Q151 501 93 523T0 565',35)
top+=road('M724 341 C615 262 489 340 515 400 S712 431 729 488',37)
top+=road('M366 756C379 659 339 605 365 535 S361 395 365 351 Q365 278 365 268',30)
top+=road('M365 0V169C365 198 329 224 332 251 Q334 282 365 282 Q402 282 400 245 C398 210 365 197 365 169',20)
top+=use('pond',365.5,241,1.03)
top+=road('M365 447Q357 476 368 529T367 620',17,false)
top+=road('M70 643 C100 599 106 563 164 553 C238 543 212 501 240 458 C268 415 316 427 366 425 C'+routes[1].slice(1).join(' '),43)
top+=shape('M365 404V443','none','#585460',13)
top+=pos(cars[0],365,338,.82)
top+=use('tree',367,493,.61,8)+use('tree',375,579,.68,-8)
let side=field
for(let i=0;i<5;i++){
 const y=65+i*149
 side+=use('house',811,y,.74,-90)+use('tree',795,y+56,.98,-90)+use('tree',845,y+40,.8,-83)+use('tree',970,y+51,.95,-82)
}
side+=road('M864 -30 C759 41 973 127 875 194 S871 306 886 348 C925 458 802 453 867 539 S886 658 864 744',33)
side+=use('house',903,664,.92,-90)+use('tree',948,620,.89,-86)+use('tree',950,710,.86,-79)+use('pond',855,241,.76,-90)
side+=pos(cars[0],856,522,.7,-24)
let face=field+road('M-40 888C102 770 132 996 256 902S456 920 520 879S677 870 714 940S890 920 1080 903',37)
for(let i=0;i<8;i++){
 const x=40+i*132
 face+=use('tree',x,834,.9)+use('tree',x+41,939,.89)+use('house',x+66,805,.77)
}
face+=road('M339 706C284 768 351 806 353 852S322 933 404 1073',24)+use('tree',377,824,1)+use('house',373,865,.47,0)
const clip=(name,x,y,w,h,art)=>`<defs><clipPath id="${name}">${box(x,y,w,h,'white')}</clipPath></defs><g clip-path="url(#${name})">${art}</g>`
png('Playmat',defs+clip('top',0,0,723,728,top)+clip('side',723,0,301,728,side)+clip('face',0,728,1024,296,face),1024,1024,undefined,true)
// Standalone printed pilot silhouette for the reward shelf. All art reuses the live sheet's symbols.
const outline='M365 85L417 302L641 619L405 587L397 709L365 672L334 709L325 587L89 619L313 302Z'
const folded='<defs><clipPath id="jet">'+shape(outline,'white')+'</clipPath></defs>'+shape(outline,'#413329','#fff5d9',14)+'<g clip-path="url(#jet)">'+top+
 shape('M365 85L325 587L334 709L365 671Z','#2c231c55')+shape('M365 89L405 586L395 707L366 671Z','#fff3ad4d')+
 shape('M365 90L325 587L89 619M365 90L405 586L641 619','none','#593524',3)+
 shape('M365 90L338 707M365 90L394 707','none','#fff6cc',3)+pos(cars[1],467,485,1.3,-68)+pos(cars[0],252,445,1.3,51)+'</g>'
png('Icon',defs+pos(folded,-27,-31,1,26).replace('rotate(26)','rotate(26 365 400)'),512,512,'-120 -35 900 900',true)
png('Card',defs+box(0,0,512,256,'#53c1df')+shape('M0 145Q132 73 268 136T512 85V256H0Z','#a8d135')+road('M-15 225 Q363 19 544 226',32)+
 use('tree',45,148,1.8)+use('house',435,164,1.5)+use('tree',352,123,1.05)+pos(cars[1],108,171,1.2,65)+pos(folded,125,8,.32,-4),512,256,undefined,true)
save('tracks.json',JSON.stringify(routes,null,2)+'\n')
}
if(require.main===module) module.exports(__dirname)
