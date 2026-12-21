// Art is full bleed. Use the same fibre masks, crop and bleed as the other Looks prints.
const fs = require('node:fs')
const path = require('node:path')
const { PNG } = require('pngjs')
const { Resvg } = require('@resvg/resvg-js')
const pack = require('../looks/pack.cjs')
const read = file => fs.readFileSync(path.resolve(__dirname, file))
const strip = PNG.sync.read(read('HorizonArt.png'))
if (strip.width !== 1024 || strip.height !== 1536) throw Error('Unexpected layout')
function row(y) {
    const panel = new PNG({width:1024, height:508})
    PNG.bitblt(strip,panel,0,y*512+2,1024,508,0,0)
    return panel
}
// Point the existing star dart at the centre. A foreground sliver of the
// whirl crosses the nose so it looks caught rather than pasted on top.
const img = data => 'data:image/png;base64,' + data.toString('base64')
const ink = img(PNG.sync.write(row(2)))
const sprite = img(read('../../../assets/ui/mainmenu/ready/plane.png'))
const scene = `<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1024" height="508">
    <image width="1024" height="508" xlink:href="${ink}"/>
    <image width="680" height="589" xlink:href="${sprite}" transform="translate(313 275) rotate(-36) scale(-.94 .669) translate(-654 -3)"/>
    <clipPath id="lip"><path d="M329 334 Q439 294 494 155 Q476 274 377 324Z"/></clipPath>
    <image width="1024" height="508" clip-path="url(#lip)" xlink:href="${ink}"/>
</svg>`
const fold = PNG.sync.read(new Resvg(scene).render().asPng())
fs.writeFileSync(path.join(__dirname,'HorizonPrints.png'),pack([row(0),row(1),fold]))
