// Run after layer.cjs. Extract the art only. UI, names, prizes and stats stay live.
const fs=require('node:fs'),path=require('node:path'),{PNG}=require('pngjs'),{Resvg}=require('@resvg/resvg-js')
const review=process.argv[2]||path.resolve(__dirname,'../../../../../Vault/WeatherRewards')
const album=path.dirname(__dirname)
const png=(f)=>PNG.sync.read(fs.readFileSync(f))
const out=(f,p)=>fs.writeFileSync(path.join(album,f+'.png'),PNG.sync.write(p))
const img=(src,w,h)=>`<image xlink:href="data:image/png;base64,${PNG.sync.write(src).toString('base64')}" width="${w}" height="${h}" preserveAspectRatio="none"/>`
function draw(w,h,svg){
    return PNG.sync.read(new Resvg(`<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="${w}" height="${h}">${svg}</svg>`).render().asPng())
}
function crop(p,x,y,width,height){
    const pic=new PNG({width,height});PNG.bitblt(p,pic,x,y,width,height,0,0);return pic
}
function clear(p,backdrop){
    const {width:w,height:h,data}=p
    const visited=new Uint8Array(w*h), q=[0]
    while(q.length){
        const n=q.pop()
        if(visited[n])continue
        visited[n]=1
        const j=n*4
        if(!backdrop(data[j],data[j+1],data[j+2]))continue
        data[j+3]=0
        if(n>=w)q.push(n-w)
        if(n<w*(h-1))q.push(n+w)
        if(n%w)q.push(n-1)
        if(n%w<w-1)q.push(n+1)
    }
    // Clip away the thin mixed fringe where paper meets its matte.
    for(let n=0;n<w*h;n++){
        if(visited[n] && data[n*4+3] && [n-w,n-1,n+1,n+w].some(k=>visited[k] && backdrop(data[k*4],data[k*4+1],data[k*4+2])))data[n*4+3]=0
    }
    return p
}
const backs=png(path.join(__dirname,'sources/Backs.png'))
const banners=png(path.join(review,'PilotBanners-Review.png'))
const atlas=png(path.join(review,'Stamps-Review.png'))
const subjects=[
  ['snack',2,612,40,359,'M51 199L114 154L133 112L168 120L194 108L248 113L284 104L294 113Q356 50 366 151L362 166L401 156L397 179L421 221L407 242L477 271L411 290L425 311L363 320L337 348L284 344L253 365L228 354L172 373L156 343L111 322L96 330L69 312L80 298L51 279L76 265L75 214Z M421 178Q446 120 482 129Q467 183 421 178 M462 211Q472 167 530 170Q523 214 462 211','translate(-3 225) scale(.594 .58)'],
  ['cold',622,625,407,359,'M297 695L327 629L375 561L502 467L555 466L472 641L388 676L419 689L365 689L396 705L285 704L234 703L272 683L208 683L213 656L171 647L209 631L196 601L269 628L240 601L303 634L287 598L315 620Z M487 631L518 628L536 605L500 615Z M330 594L326 572L348 552L343 573Z M140 481L348 514L182 587L173 545L137 545L163 520Z M140 660L197 655L164 685Z','translate(-54 -5) scale(.624 .625)'],
  ['storm',1252,626,771,353,'M134 866L171 849L150 846L227 838Q295 827 270 883L230 905L242 892L169 889L196 881Z M287 851L318 846L292 863Z','translate(-47 -296) scale(.653 .691)']
]
for(const [name,x,w,y,h,cut,pose] of subjects){
    const panel=clear(crop(backs,x,0,w,836),(r,g,b)=>r>140 && g<122 && b>133 && Math.min(r,b)-g>56)
    const dart=png(path.join(__dirname,'../../../../assets/ui/mainmenu/ready/plane.png'))
    const storm=name==='storm'?`<g transform="translate(293 287) rotate(-29) scale(.285 .255) rotate(46) translate(-654 -3)">${img(dart,680,589)}</g>`:''
    const scene=draw(1520,2036,`<g transform="scale(2)">${img(panel,760,1018)}
       <defs><clipPath id="feature"><path d="${cut}"/></clipPath></defs>
       <g transform="${pose}"><g clip-path="url(#feature)">${img(banners,1374,1145)}</g></g>${storm}</g>`)
    fs.writeFileSync(path.join(review,name+'-Master.png'),PNG.sync.write(scene))
    out('worlds/'+name,draw(760,1018,img(scene,760,1018)))
    const strip=clear(crop(banners,0,y,1374,h),(r,g,b)=>r>128&&r>=g&&r>=b&&g>=b-8)
    const banner=draw(760,190,img(strip,760,190))
    out('banners/'+name,banner)
}
// Recover the scalloped ivory rims using their inner edges and an outward margin.
const sheet=new PNG({width:768,height:512})
for(const [i,[x,y]] of [[270,252],[766,252],[1260,252],[489,736],[1029,736]].entries()){
    const radius=[]
    for(let a=0;a<720;a++){
        const angle=a*Math.PI/360
        let r=218
        for(;r>168;r--){
            const p=(Math.round(x+r*Math.cos(angle))+atlas.width*Math.round(y+r*Math.sin(angle)))*4
            const [R,G,B]=atlas.data.subarray(p,p+3)
            if(!(R>173&&G>139&&B>105&&R>=G&&G>=B))break
        }
        radius.push(r+24)
    }
    const points=radius.map((_,a)=>{
        let r=0
        for(let i=-5;i<=5;i++)r+=radius[(a+i+720)%720]/11
        const angle=a*Math.PI/360
        return [x+r*Math.cos(angle),y+r*Math.sin(angle)].join(',')
    })
    const disc=draw(252,252,`<defs><clipPath id="rim"><polygon points="${points.join(' ')}"/></clipPath></defs><g transform="translate(126 126) scale(.51) translate(${-x} ${-y})"><g clip-path="url(#rim)">${img(atlas,1536,1024)}</g></g>`)
    PNG.bitblt(disc,sheet,0,0,252,252,2+256*(i%3),2+256*Math.floor(i/3))
}
out('Weather',sheet)
