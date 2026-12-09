from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
D=Path(__file__).resolve().parent
ref=Image.open(D.parents[1]/'mythical-concepts/pixel_burst.png').convert('RGB')
def font(n):
    return ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n)
def label(d,xy,t,n=28,c='white'):
    d.text(xy,t,font=font(n),fill=c,anchor='lt')
if __name__=='__main__':
    a=ref.copy()
    d=ImageDraw.Draw(a)
    d.rectangle((0,0,473,510),fill='#102235')
    label(d,(22,23),'Pixel Burst   /   Reference',31)
    label(d,(22,79),'Measured on the 1672 x 941 picture',23,'#8ce9ff')
    rows=[('Wing span', '936 px'),('Tail outlet', 'x 938, y 315'),('Large cube faces','68 to 77 px'),('Split cube faces','20 to 30 px'),('Loose cubes','3 to 17 px'),('Final glitter','1 to 3 px')]
    for i,(k,v) in enumerate(rows):
        label(d,(22,135+i*49),str(i+1)+'   '+k,24)
        label(d,(279,135+i*49),v,23,'#8ce9ff')
    label(d,(22,452),'Sizes are approximate projected widths.',20)
    for i,(x,y,u,v) in enumerate([(510,112,1445,112),(982,331,938,315),(1004,443,892,434),(749,612,666,593),(534,528,612,556),(297,767,376,767)]):
        d.line((x,y,u,v),fill='#102235',width=4)
        if not i:d.line((x,100,x,125),fill='#102235',width=4);d.line((u,100,u,125),fill='#102235',width=4)
        d.ellipse((x-18,y-18,x+18,y+18),fill='#102235',outline='white',width=2)
        d.text((x,y),str(i+1),font=font(21),anchor='mm')
    a.save(D/'measurements.jpg',quality=96)

    rear=Image.open(D/'rear.png').convert('RGB')
    side=Image.open(D/'side.png').convert('RGB')
    study=rear.copy()
    study.paste(side.resize((790,138),Image.Resampling.LANCZOS),(833,750))
    study.save(D/'pixel-burst.jpg',quality=97,subsampling=0)
    page=Image.new('RGB',(2048,3600),'#101e34')
    draw=ImageDraw.Draw(page)
    def pair(y,left,right,a,b):
        assert a.size==b.size
        for x,title,img in [(36,left,a),(1036,right,b)]:
            label(draw,(x,y),title,31)
            h=round(976*img.height/img.width)
            page.paste(img.resize((976,h),Image.Resampling.LANCZOS),(x,y+50))
        return y+50+h+42
    label(draw,(36,32),'Pixel Burst',46,'#76eeff')
    label(draw,(343,46),'One second of flight at cruise speed',26)
    y=pair(112,'Concept','Blender study',ref,study)
    box=(457,293,1020,701)
    y=pair(y,'Concept   /   Cube sizes','Model   /   Same crop',ref.crop(box),rear.crop(box))
    page.crop((0,0,2048,y)).save(D/'comparison.jpg',quality=96,subsampling=0)
    label(draw,(36,y),'Side view   /   105 studs of trail behind the 16.83-stud ship',31)
    page.paste(side.resize((1976,346),Image.Resampling.LANCZOS),(36,y+50))
    y+=436
    def frame(f):
        return Image.open(D/('pixel_burst-f%03d.png'%f)).convert('RGB')
    y=pair(y,'Pilot camera   /   Cruise','Pilot camera   /   Boost',frame(20),frame(60))
    y=pair(y,'Close chase   /   Cruise','Close chase   /   Boost',frame(192),frame(269))
    page.crop((0,0,2048,y)).save(D/'review.jpg',quality=95,subsampling=0)
