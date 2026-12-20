// Compile the Looks page from the artist sheets, original skin swatches and
// the existing paper crease and fibre layers. No labels are baked into the art.
const fs = require("node:fs")
const path = require("node:path")
const { PNG } = require("pngjs")
const here = __dirname
const repo = path.resolve(here,"../../..")
const masks = path.join(repo,".planning/skins/catalog/layers")
const plans = JSON.parse(fs.readFileSync(path.join(here,"prints.json")))
const load = p => PNG.sync.read(fs.readFileSync(p))
const creases = load(path.join(masks,"wide-creases.png"))
const edge = load(path.join(masks,"wide-edge.png"))
const w=336,h=168,pad=2,stepX=340,stepY=172
const clamp = x => Math.min(255,Math.max(0,Math.round(x)))
const cream = [246,240,226]
const median=[]
for (let i=0;i<edge.data.length;i+=4) if(edge.data[i]>250) median.push(creases.data[i])
const mid=median.sort((a,b)=>a-b)[median.length>>1]
// Supersample the card's real paper outline. Keep the border at its
// original weight even for a high resolution source or an unusual crop.
const paper=[]
for(let y=0;y<h;y++) for(let x=0;x<w;x++){
 const u=Math.floor((x+.5)*edge.width/w),v=Math.floor((y+.5)*edge.height/h)
 const i=(v*edge.width+u)*4
 let a=0,inner=0
 for(let dy=-1;dy<=1;dy++)for(let dx=-1;dx<=1;dx++){
  if(u+dx<0||u+dx>=edge.width||v+dy<0||v+dy>=edge.height)continue
  a+=edge.data[i+4*(dx+dy*edge.width)]/9
  let min=255
  for(let k=0;k<12;k++){
   const nu=u+dx+Math.round(4.15*Math.cos(k*Math.PI/6)),nv=v+dy+Math.round(4.15*Math.sin(k*Math.PI/6))
   min=Math.min(min,nu<0||nv<0||nu>=edge.width||nv>=edge.height||edge.data[(nv*edge.width+nu)*4]<200?0:255)
  }
  inner+=min/9
 }
 paper.push({a:clamp(a),rim:.85*Math.max(0,a-inner)/255,light:1+.7*(creases.data[i]/mid-1)})
}
const compose = require("./foregrounds.cjs")
const cache = new Map()
function place(out,index,[file,x0,y0,x1,y1,quarterTurn],pitch=stepY,topPad=pad){
 if(!cache.has(file))cache.set(file,load(path.resolve(here,file)))
 const src=cache.get(file)
 if(x0<0||y0<0||x1>src.width||y1>src.height||x1<=x0||y1<=y0)throw Error(file)
 const left=(index%3)*stepX+pad,top=Math.floor(index/3)*pitch+topPad
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  let {a,rim,light}=paper[y*w+(index%2?w-x-1:x)]
  const o=((top+y)*out.width+left+x)*4
  // Map the image to the paper rather than its outer shadow. Bleed
  // the last texel into the fibre edge. Keep details inside the tear.
  const sum=[0,0,0]
  for(let sy=0;sy<4;sy++)for(let sx=0;sx<4;sx++){
   const fx=Math.max(0,Math.min(.99999,(x-10+(sx+.5)/4)/(w-20)))
   const fy=Math.max(0,Math.min(.99999,(y-5+(sy+.5)/4)/(h-21)))
   const u=x0+Math.floor((quarterTurn?1-fy:fx)*(x1-x0)),v=y0+Math.floor((quarterTurn?fx:fy)*(y1-y0))
   const i=(v*src.width+u)*4
   for(let k=0;k<3;k++)sum[k]+=src.data[i+k]/16
  }
  for(let k=0;k<3;k++){
   const c=sum[k]
   const lit=light<1?c*light:c+(255-c)*(light-1)/3
   out.data[o+k]=clamp(lit*(1-rim)+cream[k]*rim)
  }
  out.data[o+3]=a
 }
}
module.exports = function strip(sources) {
 const atlas=new PNG({width:1024,height:stepY})
 sources.forEach((src,i)=>{
  const key="source"+i
  cache.set(key,src)
  place(atlas,i,[key,0,0,src.width,src.height])
  cache.delete(key)
 })
 return PNG.sync.write(atlas)
}
if(require.main===module){
cache.set("layers",compose("layers"))
cache.set("flights",compose("flights"))
for(const [name,items] of Object.entries(plans)){
 // Fit six rows on one sheet. The original sheets keep their exact cell positions.
 const skin=name==="SkinPrints"
 const atlas=new PNG({width:1024,height:skin?1024:Math.ceil(Object.keys(items).length/3)*stepY})
 if(skin && Object.keys(items).length>18)throw Error("Skin print sheet full")
 Object.values(items).forEach((row,i)=>place(atlas,i,row,skin?170:stepY,skin?3:pad))
 fs.writeFileSync(path.join(here,name+".png"),PNG.sync.write(atlas))
}
}
