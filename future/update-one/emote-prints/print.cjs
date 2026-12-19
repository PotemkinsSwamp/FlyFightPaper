// Print original cutouts with the same paper stock as the skin cards.
// Draw oversize so the crayon edges survive small phone thumbnails.
const fs=require('node:fs'), path=require('node:path')
const {Resvg}=require('@resvg/resvg-js')
const {PNG}=require('pngjs')
const svg=fs.readFileSync(path.join(__dirname,'props.svg'),'utf8')
const paper=PNG.sync.read(fs.readFileSync(path.join(__dirname,'../../../.planning/skins/catalog/layers/square-creases.png')))
const cell=200, count=5, ss=3
const src=PNG.sync.read(new Resvg(svg,{fitTo:{mode:'width',value:count*cell*ss}}).render().asPng())
const atlas=new PNG({width:count*cell,height:cell})
let rng=143617
const random=()=>((rng=Math.imul(1664525,rng)+1013904223>>>0)/4294967296)
const grain=Float32Array.from({length:65536},()=>random()-.5)
const lookup=(x,y)=>grain[(x&255)+256*(y&255)]
const mix=(a,b,t)=>a+(b-a)*t
function noise(x,y){
 const u=Math.floor(x),v=Math.floor(y)
 return mix(mix(lookup(u,v),lookup(u+1,v),x-u),mix(lookup(u,v+1),lookup(u+1,v+1),x-u),y-v)
}
const clip=x=>Math.min(255,Math.max(0,Math.round(x)))
for(let y=0;y<atlas.height;y++)for(let x=0;x<atlas.width;x++){
 const n=4*(x+y*atlas.width)
 const tile=Math.floor(x/cell)
 const px=Math.floor((.1+(x%cell)/cell*.8)*paper.width),py=Math.floor((.1+y/cell*.8)*paper.height)
 const fold=paper.data[(px+py*paper.width)*4]
 let sum=0,r=0,g=0,b=0
 for(let j=0;j<ss;j++)for(let i=0;i<ss;i++){
  const u=x+i/ss,v=y+j/ss
  const jitter=1.95*noise(.6*u,.6*v)+1.1*noise(.18*u,.18*v)
  const sx=Math.round(ss*(u+jitter+(random()-.5)*1.45))
  const sy=Math.round(ss*(v+1.8*noise(.65*u,.7*v+30)+(random()-.5)*1.45))
  if(sy<0||sy>=src.height||Math.floor(sx/ss/cell)!==tile)continue
  const q=4*(sx+sy*src.width),a=src.data[q+3]/255
  sum+=a
  r+=a*src.data[q];g+=a*src.data[q+1];b+=a*src.data[q+2]
 }
 if(!sum)continue
 const u=x*.81-y*.58,v=y*.81+x*.58
 const wax=noise(u*.102,v*.84)+.64*noise(u*.37,v*1.47)
 const tooth=(fold-227)*.82+14*(random()-.5)+wax*44
 const scuff=Math.max(0,wax-.21)*.69
 for(const [k,c] of [r,g,b].entries()){
  const color=c/sum
  atlas.data[n+k]=clip(color+tooth*(.48+color/330)+(255-color)*scuff)
 }
 atlas.data[n+3]=clip(255*sum/(ss*ss))
}
for(let tile=0;tile<count;tile++){
 let left=cell,top=cell,right=cell,bottom=cell
 for(let x=0;x<cell;x++)for(let y=0;y<cell;y++)if(atlas.data[4*(y*atlas.width+tile*cell+x)+3]){
  left=Math.min(left,x);right=Math.min(right,cell-1-x)
  top=Math.min(top,y);bottom=Math.min(bottom,cell-1-y)
 }
 console.log(tile,left,top,right,bottom)
 if(Math.min(left,top,right,bottom)<3||left===cell)throw Error('Review the paper margin in cell '+tile)
}
// A single prop revision must preserve the exact pencil marks on its neighbours.
const output=path.join(__dirname,'Props.png')
const prop=process.argv[2]
if(prop){
 const tile=['BearHug','YoYoPro','RobotMode','WindMeUp','JackAttack'].indexOf(prop)
 if(tile<0)throw Error('Unknown prop: '+prop)
 const current=PNG.sync.read(fs.readFileSync(output))
 if(current.width!==atlas.width||current.height!==atlas.height)throw Error('Sheet size changed')
 PNG.bitblt(atlas,current,tile*cell,0,cell,cell,tile*cell,0)
 fs.writeFileSync(output,PNG.sync.write(current))
}else fs.writeFileSync(output,PNG.sync.write(atlas))
