// Build the concept sheets and portable, layered SVGs using the actual menu art.
// All numbers below are positions on the approved sheets, not the game UI.
const fs = require('node:fs')
const path = require('node:path')
const {PNG} = require('pngjs')
const {Resvg} = require('@resvg/resvg-js')
const read = name => fs.readFileSync(path.join(__dirname, name))
const png = bytes => 'data:image/png;base64,' + bytes.toString('base64')
const out = process.argv[2] || path.resolve(__dirname,'../../../../../Vault/WeatherRewards')
fs.mkdirSync(out,{recursive:true})
const plane=read('../../../../assets/ui/mainmenu/ready/plane.png')
const colored=PNG.sync.read(plane)
if (colored.width!==680 || colored.height!==589) throw Error('Menu plane changed')
const rgb=colored.data
// Tint only the paper. Keep the pencil strokes, crease lighting and cast shadow.
for(let i=0;i<rgb.length;i+=4) {
    const [r,g,b]=rgb.subarray(i,i+3)
    const ink=Math.min(1,Math.max(0,(b-r-5)/68))
    const v=(r*.56+g*.36+b*.08)/245
    const tint=[255*v**1.25,63*v**2,69*v**1.65]
    for(let j=0;j<3;j++) rgb[i+j]=Math.min(255,Math.round(tint[j]*(1-ink)+rgb[i+j]*ink))
}
const dart=(name,x,y,angle,sx,sy,red=false)=>`<g id="${name}" transform="translate(${x} ${y}) rotate(${angle}) scale(${sx} ${sy}) rotate(46) translate(-654 -3)"><use xlink:href="#${red?'team-red':'menu-plane'}"/></g>`
function sheet(key,w,h,make){
    const data=read('sources/'+key+'.png')
    const base=read('sources/'+key+'Base.png')
    const img=(name,src,x,y)=>`<image id="${name}" width="${x}" height="${y}" xlink:href="${png(src)}"/>`
    let defs=img('approved',data,w,h)+img('clean',base,w,h)+img('menu-plane',plane,680,589)+img('team-red',PNG.sync.write(colored),680,589)
    function clip(name,d,src='clean',transform=''){
        if (['gold','vortex','flight-path','indigo','torn-hole','plane-hole','whiteout','fire-gap'].includes(name)){
            defs+=`<mask id="mask-${name}" maskUnits="userSpaceOnUse" x="0" y="0" width="${w}" height="${h}"><path fill="white" d="${d}"/>${[3,6,10,16,26,36,50].map(b=>`<path stroke="#fff" stroke-opacity=".22" stroke-width="${b}" stroke-linejoin="round" fill="none" d="${d}"/>`).join('')}</mask>`
            return `<g id="${name}" mask="url(#mask-${name})"><use xlink:href="#${src}"/></g>`
        }
        defs+=`<clipPath id="cut-${name}"><path d="${d}"/></clipPath>`
        return `<g id="${name}" transform="${transform}"><g clip-path="url(#cut-${name})"><use xlink:href="#${src}"/></g></g>`
    }
    const layers=make(clip,(id,data,width,height)=>{defs+=img(id,data,width,height)})
    const svg=`<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">
<defs>${defs}</defs>
<use xlink:href="#approved"/>
${layers.join('\n')}
</svg>`
    // Sample at three times output size to keep diagonals and pencil strokes smooth.
    // Composite onto the original at native size. Unchanged pixels are preserved.
    const factor=3
    const over=PNG.sync.read(new Resvg(svg.replace('<use xlink:href="#approved"/>',''),{fitTo:{mode:'zoom',value:factor}}).render().asPng())
    const original=PNG.sync.read(data)
    for(let y=0;y<h;y++)for(let x=0;x<w;x++){
        let p=4*(x+y*w),a=0,r=0,g=0,b=0
        for(let dy=0;dy<factor;dy++)for(let dx=0;dx<factor;dx++){
            const i=4*((y*factor+dy)*over.width+x*factor+dx)
            const alpha=over.data[i+3]
            a+=alpha;r+=alpha*over.data[i];g+=alpha*over.data[i+1];b+=alpha*over.data[i+2]
        }
        const n=factor*factor*255
        for(const c of [r,g,b]){original.data[p]=Math.round((c+original.data[p]*(n-a))/n);p++}
    }
    if(key==='Stamps'){
        const ref=PNG.sync.read(data)
        for (const [x1,y1,x2,y2] of [[0,0,510,490],[1030,0,1536,490],[175,500,755,1010]]) {
            for (let y=y1;y<y2;y++){
                const segment=img=>img.data.subarray(4*(w*y+x1),4*(w*y+x2))
                if(!segment(original).equals(segment(ref)))throw Error('Unrelated stamp modified')
            }
        }
    }
    const rendered=PNG.sync.write(original)
    fs.writeFileSync(path.join(out,key+'-Layers.svg'),svg)
    fs.writeFileSync(path.join(out,key+'-Review.png'),rendered)
    return rendered
}

sheet('PilotBanners',1374,1145,clip=>[
    clip('torn-hole','M208 234L249 216L309 222L357 206L387 210L411 228L483 212L477 302L407 312L359 339L241 317Z'),
    dart('snack',477,271,4.7,.335,.208,true),
    clip('muzzle','M219 213L268 178L350 190L352 218Q342 244 312 231Q279 258 249 225L217 252Z'),
    clip('paw','M297 335C297 304 334 287 355 312Q367 323 346 342L310 349Z'),
    clip('flight-path','M111 478L358 474L352 560L266 612L169 610L111 563Z'),
    dart('escaping',347,514,-7,.321,.194),
    clip('crash','M114 611L201 590L359 611L428 706L318 710L205 705L120 695Z'),
    dart('target',354,671,9,.284,.15,true),
    clip('ice-over-wing','M297 695L329 624L375 562L503 468L556 468L471 640Z'),
    clip('vortex','M217 913L339 887L441 850L571 845L530 908L430 996L334 1047L230 998Z'),
    dart('storm',557,858,-26,.399,.314),
    clip('fire-tips','M146 971L220 961L260 953L286 940L285 958L341 958L363 973L338 972L226 1011L159 1022Z')
])

const specs='M668 256L692 251Q689 222 724 216Q762 206 843 199Q873 193 886 224L898 223Q901 224 902 249L890 250C890 282 854 303 824 282Q804 264 797 269C789 268 782 308 741 306Q709 307 696 277L672 282Q669 281 668 256Z'
const pick='M968 786L1015 669L1067 594L1136 556L1175 565L1134 654L998 775Z'
const stamps=sheet('Stamps',1536,1024,clip=>[
    clip('gold','M615 175L620 131L655 89L700 76L731 96L781 123L919 128L932 146L862 368L768 434L666 420L600 354L569 296L572 249Z'),
    `<g id="crispy" transform="translate(920 148) matrix(.40 -.293 .207 .407 0 0) rotate(46) translate(-654 -3)"><use xlink:href="#menu-plane"/></g>`,
    clip('smoke','M629 212L622 150L633 120L674 109L684 85Q707 93 716 112L722 141L692 180L685 201L661 207L647 211L645 218L638 218L639 211Z','clean','translate(1 -10)'),
    clip('scorch','M584 266C589 262 600 259 600 242Q597 235 609 233Q610 219 615 222Q634 227 638 213L649 211Q664 232 622 252Q603 269 584 266Z','approved','translate(609 210) rotate(31) scale(.5) translate(-584 -266)'),
    clip('goggles',specs,'approved'),
    clip('indigo','M848 681L1009 615L1156 542L1191 552L1211 739L1211 830L1102 884L971 911L887 873Z'),
    clip('point-behind','M938 890L951 842L1001 823Z','approved'),
    dart('ice-target',1185,762,-1,.495,.381,true),
    clip('puncture',pick,'approved'),
    clip('shard','M964 696L983 706L987 735Z','approved')
])

sheet('MiniProfiles',1777,885,(clip,add)=>{
    add('stamps-finished',stamps,1536,1024)
    return [
        clip('plane-hole','M123 402L157 392L178 386L216 384L233 391L228 422L175 427L139 440L123 428Z'),
        dart('snack-bite',228,412,2,.156,.112,true),
        clip('cheeks','M99 386L125 354L159 349L174 368L186 383Q183 401 159 394Q142 414 121 391Z'),
        clip('grip','M154 447Q156 425 181 431Q198 439 177 455L153 457Z'),
        clip('whiteout','M615 438L624 411L672 394L721 413L728 456L624 458Z'),
        dart('crushed',688,433,5,.111,.083,true),
        clip('impact','M669 446L717 368L773 325L807 314L776 378Z'),
        clip('stamp-base','M1035 393Q1038 354 1078 343Q1123 342 1132 391Q1120 438 1081 438Q1037 436 1035 393Z'),
        clip('ice-pick','M1028 580A166 166 0 1 1 1027.9 580Z','stamps-finished','translate(1081 389) scale(.224) translate(-1028 -746)'),
        clip('fire-gap','M1292 388L1323 354L1439 324L1449 331L1402 376L1374 404L1347 427L1317 416Z'),
        dart('storm-chaser',1441,331,-37,.175,.16)
    ]
})
