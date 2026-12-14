// Original artwork for the local lab. Render with Node, @resvg/resvg-js and Comic Sans MS.
const {Resvg}=require('@resvg/resvg-js')
const fs=require('node:fs')
const ink='#172743', white='#fffbec', shine='#fff3ad'
const path=(d,c='none',s=ink,w=1.5)=>'<path d="'+d+'" fill="'+c+'" stroke="'+s+'" stroke-width="'+w+'"/>'
const dot=(x,y,r,c,s='none')=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'" stroke="'+s+'"/>'
const text=(x,y,size,t,c=ink)=>'<text x="'+x+'" y="'+y+'" text-anchor="middle" font-weight="bold" font-family="Comic Sans MS" font-size="'+size+'" fill="'+c+'">'+t+'</text>'
const group=(transform,inner)=>'<g transform="'+transform+'">'+inner+'</g>'
const repeat=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('')
const star=(x,y,r,c)=>group('translate('+x+' '+y+') scale('+r/20+')',path('M0 -20L5 -6 20 -5 9 5 12 19 0 12 -12 19 -9 5 -20 -5 -5 -6Z',c,'#bd680e',1.2)+path('M0 -18L0 0 -5 -6M18 -5L0 0 9 5M11 17L0 0 0 11M-11 17L0 0 -9 5M-18 -5L0 0 -5 -6',shine,'none'))
const icons=[
 path('M23 2Q14 14 6 26A18 18 0 1 0 41 27Q34 14 23 2Z','#15adff')+path('M11 30Q12 25 17 21','none',white,4),
 path('M21 33Q33 42 21 49M20 33L16 37H25L22 33','#ec711b')+path('M20 34C1 30 1 1 22 1C45 2 37 33 20 34Z','#ffca0e')+path('M10 16Q10 9 17 7','none',white,3),
 group('rotate(21 24 24)',path('M18 7V2H29V7M9 8Q23 4 38 8V43Q24 49 9 43Z','#233f66')+path('M9 8Q24 12 38 8V20Q25 24 9 20Z','#ffd400')+path('M20 15H27M23.5 11.5V18.5','none',ink,2)+path('M24 24L16 34H22L21 42 31 30H25L29 24Z','#ffea46','none')),
 path('M3 15L14 5H35L46 16 40 37 18 44 4 34Z','#008955')+path('M3 15L14 5 21 13 10 22ZM35 5L46 16 36 20 28 12ZM18 44L15 34 33 30 40 37Z','#a4ef99','none')+path('M10 22L20 12 30 12 37 22 33 31 16 35Z','#46cd89','#117552'),
 path('M15 3H33V8H30V20L46 43Q46 46 41 46H7Q2 46 3 43L19 19V8H15Z','#c8e8ef')+path('M14 29Q23 24 34 29L43 43H6Z','#21aff0','#1681ae')+path('M21 10V21L11 37','none',white,2)+dot(26,34,2,white)+dot(31,39,1.2,white),
 path('M2 17L14 4H35L47 17 24 45Z','#84e0f3')+path('M3 17H46M14 4L24 45 35 4M12 17L23 4 35 17','#e0faff'),
 path('M9 38C-3 38 1 20 11 21C12 6 31 4 34 18C49 13 52 38 40 38Z','#e2f4ff')+path('M5 32Q16 38 27 33T44 32','none','#9cc2ed',3),
 group('rotate(-18 24 25)',path('M19 9V3H29V9M12 36L12 16Q12 8 24 8T36 16V36Q36 44 24 44T12 36Z','#28a7e7')+path('M12 20H36V32H12Z',white)+text(24,29,10,'O2')),
 group('rotate(-28 24 23)',path('M17 7H30V45Q23 49 17 45Z','#50cbb3')+path('M17 8H31V18H17Z','#f8fbfc')+path('M20 6H30M20 10H30M20 14H30','none','#196ea3',2)+path('M20 23V39','none',white,2)),
 star(24,23,21,'#ffe03f'),
 path('M3 21H45L39 45H9Z','#88c4ec')+path('M5 21L11 12 16 15 23 3 29 13 34 10 43 21Z',white)+path('M13 31H34','none',white,3),
 repeat(6,i=>group('rotate('+60*i+' 24 24)',path('M24 2L26 15 22 15Z','#fff352','#e69225')))+dot(24,24,8,white,'#e69225'),
 group('rotate(15 24 24)',path('M10 5Q24 0 38 5L36 9 39 13V39L36 44Q24 48 12 44L9 40V13L12 9Z','#9aaabe')+path('M15 12V38M10 6Q24 10 38 6','none',white,3)+path('M22 12V40','none','#60758e',3)),
 path('M9 9H39V39H9Z','#195749')+path('M16 16H32V32H16Z','#9bded6')+repeat(4,i=>group('rotate('+90*i+' 24 24)',repeat(4,j=>path('M'+(15+6*j)+' 3v7','none','#ffd928',3)))),
 path('M4 43L27 20 32 25 10 47Z','#ffcc73')+path('M26 25Q13 14 30 5L31 13 39 1Q50 27 33 30Z','#ff5820')+path('M28 24L35 13 36 26Z','#ffde28','none'),
 path('M2 34L9 17 21 16 25 7 38 14 46 32 34 43 13 42Z','#ffcb0c')+path('M9 17L22 23 13 42M22 23L38 14 34 43M25 7L22 23','#fff173','#ed9e17'),
 path('M2 24H46V42H2Z','#29b7ed')+path('M12 28V10Q12 2 18 7M26 28V10Q26 2 32 7M12 13H26M12 19H26','none',ink,3)+path('M3 32q5 -6 10 0t10 0t10 0t10 0','none',white,3),
 path('M17 29C-12 -6 58 -6 30 29L29 42 24 46 17 42Z','#ffdc34')+path('M17 32H30V42H17Z','#adc1d2')+path('M14 16Q14 10 20 9','none',white,3)+path('M17 36H30M17 40H30M22 32L19 20 25 24 29 20 26 32')
]
const symbols='H He Li Be B C N O F Ne Na Mg Al Si P S Cl Ar'.split(' ')
const names='Hydrogen Helium Lithium Beryllium Boron Carbon Nitrogen Oxygen Fluorine Neon Sodium Magnesium Aluminum Silicon Phosphorus Sulfur Chlorine Argon'.split(' ')
const dyes=['159664','833dae','de3027','1276b8','ffbe08','199c55','119e98','008eae','87b625','9a36b3','e43c2b','057bbc','eb7625','ffc20c','109563','049692','83b51c','9d3faa']
let seed=57
const rnd=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296)
function card(i){
 const c='#'+dyes[i]
 let body=path('M0 0H204V204H0Z','#fff3cf','none')
 body+=path('M7 39L196 38 197 166 8 168Z',c,'none')
 body+=repeat(420,j=>{
  const x=6+rnd()*190,y=41+rnd()*122
  return path('M'+x+' '+y+'l'+Math.min(197-x,rnd()*26)+' -'+Math.min(y-37,1+rnd()*8),'none',j%3?'#fff9da35':'#63263e20',rnd()*1.8+.66)
 })
 body+=text(23,30,24,i+1)+text(86,132,symbols[i].length===2?79:95,symbols[i],[4,13].includes(i)?ink:white)+text(102,193,20,names[i])
 const outline=icons[i].replace(/stroke="[^"]+"/g,'stroke="#fffbea"').replace(/stroke-width="[^"]+"/g,'stroke-width="5.5"')
 return body+group('translate(143 114) rotate(7 24 24)',outline+icons[i])
}
// The five former butterfly slots now hold the layered warning.
const cone=path('M7 177L41 148 71 105 77 89Q107 82 137 93L147 115 195 172 180 181 102 188 21 184Z','#814427','#fff7db',9)
 +path('M7 177L41 148 71 105 77 89Q107 82 137 93L147 115 195 172 180 181 102 188 21 184Z','#b76637','#472231',4)
 +path('M10 176L61 159 79 122 73 148 89 129 66 178 129 171 114 119 157 157 149 132 193 171 155 182 90 185Z','#743c32','none')
 +path('M54 128Q75 102 76 89Q105 80 138 91L163 135Q152 137 137 119L141 145Q132 157 122 132L108 111 92 154Q79 165 81 145L87 111 71 131Q57 138 54 128Z','#ff431b','#98231e',3)
 +path('M79 93Q103 80 136 94Q117 102 101 99L86 143 92 101 64 127Z','#ffd337','none')
 +path('M80 94Q105 86 132 94','#ff7032','#ffed72',4)
const burst=path('M88 91L56 42 84 56 82 8 109 45 137 11 127 57 161 25 123 94Z','#ff6c15','#9f2417',4)
 +path('M98 94L81 57 101 66 97 37 114 60 134 51 117 96Z','#ffdf26','none')
 +path('M47 81L25 62M157 73L183 56M139 85L164 83M56 93L29 93','none','#9b3016',6)
 +dot(46,40,8,'#ff7e19',ink)+dot(161,16,6,'#ff5424',ink)+dot(179,91,5,'#d33114')
const note=path('M17 27L584 25 599 39 592 54 601 66 594 89 602 104 595 123 602 152 590 177 18 180 12 165 18 151 9 136 14 108 8 82 16 62 9 46Z','#49242180','none')
 +path('M15 22L86 24 192 19 331 22 470 18 592 21 586 36 598 44 589 61 597 74 590 95 597 112 590 128 598 147 586 168 468 166 345 171 222 168 99 172 18 168 10 151 17 130 9 120 16 100 9 85 17 67 10 55 17 39 10 31Z','#cc3420','#74221e',3)
 +path('M27 32L92 34 236 30 396 32 574 30 579 55 574 77 580 105 573 120 580 156 459 154 324 160 170 156 26 158 31 129 25 111 31 90 26 63Z','#ffe898','#fca726',4)
 +repeat(14,i=>path('M'+(160+i*22)+' 44l10 -1','none','#dd932e',2.5))
 +path('M145 131L441 127 437 134 153 137Z','#d95528','none')
 +dot(513,96,52,'#9f261c')+dot(511,93,51,'#e43c22')+dot(511,93,45,'#cd2c18','#ffe797')
 +path('M28 76L107 25 96 15 91 18 88 11 82 14 76 7 12 51 17 57 16 65Z','#fffcddc9','#b09b63a0')
 +path('M532 19L591 63 606 38 555 5Z','#fffbe4cf','#b09b63a0')
const plane=path('M7 74L198 17 89 170 75 124 40 145 45 105Z',white,'#b7a489',3)+path('M45 105L198 17 75 124 40 145Z','#b5a891','#968873')+path('M45 105L198 17 66 116 40 145Z','#e9dfc9','#c2b6a1')+path('M75 124L198 17 83 131Z','#e4dac8','none')
const html='<svg xmlns="http://www.w3.org/2000/svg" width="1020" height="1020" stroke-linejoin="round" stroke-linecap="round">'+repeat(25,i=>group('translate('+i%5*204+' '+Math.floor(i/5)*204+')',i<18?card(i):i===18?cone:i===19?burst:i===20?note:i<23?'':i===23?plane:star(102,99,92,'#ffc423')))+'</svg>'
const atlas=new Resvg(html,{font:{fontFiles:['C:/Windows/Fonts/comicbd.ttf'],loadSystemFonts:false}}).render()
fs.writeFileSync(__dirname+'/stationery.png',atlas.asPng())
