// The same little Playmat cars, now on a raised racing circuit.
const {car,cars,shape,pos,box,oval,png}=require('../playmat/art.cjs')(__dirname)
const taxi=car('#ffbd12','#fff392','#de7512')
const cream='#fff2d0',red='#ef3931',ink='#392c3d'
let t=box(0,0,512,512,'#514e5c')
for(const x of [0,448]){
 t+=box(x,0,64,512,cream)
 for(const y of [0,256])t+=box(x,y,64,128,red)
 t+=box(x,0,64,512,'#3a171c54')+box(x+12,0,40,512,'#ffffea38')
 t+=box(x+12,0,4,512,'#fff9cf90')
}
for(const x of [66,439])t+=box(x,0,7,512,'#ffd685')
for(const y of [44,300])t+=box(247,y,18,136,cream,2)
png('Road',t,512,512,undefined,true)
function circuit(d,w){
 const stripe=(c,sw,on,off)=>'<path d="'+d+'" stroke="'+c+'" stroke-width="'+sw+'" fill="none" stroke-dasharray="'+on+' '+off+'"/>'
 return shape(d,'none','#fff9dd',w+17)+shape(d,'none',ink,w+8)+shape(d,'none',cream,w)+stripe(red,w,25,25)+shape(d,'none',ink,w*.79)+shape(d,'none','#545263',w*.74)+stripe(cream,w*.055,15,13)
}
const spark=shape('M0 -18L4 -4L15 0L4 4L0 18L-4 4L-15 0L-4 -4Z','#fff9b2','#f59a1e',2)
const d='M90 427C130 280 420 355 378 223S144 166 148 65'
png('Icon',circuit(d,114)+pos(taxi,199,119,2.15,-66)+pos(cars[0],375,220,2.7,-23)+pos(cars[1],176,354,3.64,71)+pos(spark,110,278,1.7)+pos(spark,432,119,1.1)+pos(spark,300,409),512,512,undefined,true)
png('Card',box(0,0,512,256,'#68cef4')+shape('M0 88Q100 140 260 109T512 46V256H0Z','#abce34')+
 circuit('M-30 258C75 -20 335 292 547 0',123)+pos(cars[1],100,142,3.65,78)+pos(cars[0],278,150,3,95)+pos(taxi,441,97,2.6,55)+pos(spark,176,52,1.3)+pos(spark,376,211),512,256,undefined,true)
