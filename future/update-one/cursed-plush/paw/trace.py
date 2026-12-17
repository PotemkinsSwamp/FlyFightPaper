"""Measure the two actual front silhouettes, independent of the model's mesh bounds."""
from pathlib import Path
import sys,json,csv
import numpy as np
import cv2
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parents[4]/'Vault'/'plush-tools'))
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor
from reportlab import rl_config
import pymupdf
rl_config.useA85=0
ref=here.parent/'sewing-box/underwing/paw.png'
rest=here/'study/Hanging.jpg'
up=here/'study/PalmUp.jpg'
# Coordinates are full image pixels. Use the center where purple emerges
# under the cuff through the lowest toe, without changing the aspect ratio.
def trace(path,cx,top,end,radius):
    b,g,r=cv2.imread(str(path)).astype(float).transpose(2,0,1)
    mask=((g<r*.86)&(b>g*1.19))|(g<35)
    a=mask[top:end+1,cx-radius:cx+radius].astype('uint8')
    # Ignore cuff stitches and nearby pieces of wing that are disconnected.
    # Trim cross-stitch ends that touch the purple neck at the cuff.
    if path==ref:
        for j in range(43):
            lo,hi=round(np.interp(j,[0,7,16,30,42],[240,223,208,205,201])),round(np.interp(j,[0,7,16,30,42],[290,315,337,344,349]))
            a[j,:lo-cx+radius]=0
            a[j,hi-cx+radius+1:]=0
    n,lab,stats,_=cv2.connectedComponentsWithStats(a)
    b=(lab==1+np.argmax(stats[1:,4])).astype('uint8')
    c=max(cv2.findContours(b,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)[0],key=cv2.contourArea)
    pts=c[:,0,:]+[cx-radius,top]
    rows=[]
    for y in range(len(b)):
        x=np.flatnonzero(b[y])
        if not len(x):continue
        rows.append([y+top,int(x.min()+cx-radius),int(x.max()+cx-radius),int(x.max()-x.min()+1)])
    return pts,np.asarray(rows)
a,ca=trace(ref,267,265,560,146)
b,cb=trace(rest,960,209,599,192)
s=295/390
def station(v,origin,depth,f):
    y=round(origin+depth*f)
    return v[np.argmin(abs(v[:,0]-y))]
rows=[]
for i in range(10,100,5):
    f=i/100
    ya,x1,x2,wa=station(ca,265,295,f)
    yb,u1,u2,wb=station(cb,209,390,f)
    rows.append([i,ya,x1,x2,wa,yb,u1,u2,wb,round(wb*s,1),round(100*(wb*s/wa-1),1)])
with (here/'study/sections.csv').open('w',newline='') as stream:
    writer=csv.writer(stream,lineterminator='\n')
    writer.writerow('percent,ref_y,ref_left,ref_right,ref_width,studio_y,studio_left,studio_right,studio_width,studio_width_at_ref_scale,percent_error'.split(','))
    writer.writerows(rows)
out=here/'study'
(out/'outline.json').write_text(json.dumps(dict(concept=a.tolist(),studio=b.tolist()),separators=(',',':'))+'\n')
doc=canvas.Canvas(str(out/'comparison.pdf'),pagesize=(1160,820))
ink='#231639';violet='#6539B5';red='#AB2649';mint='#037863'
def txt(x,y,s,sz=16,b=False,c=ink,font=None):
    doc.setFont(font or ('Helvetica-Bold' if b else 'Helvetica'),sz)
    doc.setFillColor(HexColor(c))
    doc.drawString(x,820-y,str(s))
def rect(x,y,w,h,c):
    doc.setFillColor(HexColor(c));doc.rect(x,820-y-h,w,h,stroke=0,fill=1)
def line(x,y,u,v,c='#AAA1BE',width=1):
    doc.setLineWidth(width);doc.setStrokeColor(HexColor(c));doc.line(x,820-y,u,820-v)
def head(k,title,sub):
    rect(0,0,1160,820,'#F9F7FD')
    txt(34,36,'CURSED PLUSH    /    PAW STUDY        +        %02d   /   05'%k,14,True,violet)
    txt(34,79,title,33,True)
    txt(34,109,sub,17)
def img(path,cx,cy,x,y,scale,box):
    w,h=(1536,1024) if path==ref else (1920,716)
    doc.saveState()
    l,t,r,d=box
    cut=doc.beginPath();cut.rect(l,820-d,r-l,d-t)
    doc.clipPath(cut,stroke=0,fill=0)
    doc.drawImage(str(path),x-scale*cx,820-y-(h-cy)*scale,w*scale,h*scale)
    doc.restoreState()
def outline(pts,mid,top,x,y,k,col):
    path=doc.beginPath()
    for j,(u,v) in enumerate(pts):
        (path.moveTo if j==0 else path.lineTo)(x+(u-mid)*k,820-y-(v-top)*k)
    path.close()
    doc.setLineWidth(2.8);doc.setStrokeColor(HexColor(col));doc.drawPath(path)
def dot(x,y,n):
    doc.setFillColor(HexColor(ink));doc.setStrokeColor(HexColor('#FFFFFF'))
    doc.setLineWidth(1.3);doc.circle(x,820-y,11,fill=1,stroke=1)
    txt(x-3.7,y+4.6,n,13,True,'#FFFFFF')
head(1,'The hand spreads too early','Front at rest. Both hands have the same cuff-to-tip height here. No horizontal stretching or independent width adjustment.')
for x,name in [(34,'Approved drawing'),(418,'FlightTest'),(797,'Contour overlay')]:txt(x,150,name,20,True)
k=1.22
for src,cx,cy,m,j in [(ref,267,265,214,1),(rest,960,209,597,s)]:
    img(src,cx,cy,m,278,k*j,(m-182,164,m+182,663))
rect(795,164,330,499,'#EDE9F6')
txt(813,201,'Drawing',16,True,mint);txt(953,201,'FlightTest',16,True,red)
for f in [.15,.4,.65,.85]:
    y=278+f*295*k
    line(795,y,1126,y,'#BFB8CE')
outline(b,960,209,961,278,s*k,red)
outline(a,267,265,961,278,k,mint)
for i,(u,v) in enumerate([(30,.15),(70,.4),(130,.65),(104,.85)]):dot(961+u,278+v*295*k,i+1)
for i,d in enumerate([15,40,65,85]):
    r=rows[(d-10)//5]
    x=42+i*278
    txt(x,706,str(i+1)+'    '+['Wrist','Upper palm','Lower palm','Toe ends'][i],18,True)
    txt(x,739,f'{r[4]} px  /  {r[-2]:.0f} px',20,True,violet)
    txt(x,767,f'{r[-1]:+.0f}% at {d}% down',15)
txt(34,802,'Widths show drawing first, then FlightTest at drawing scale. The first 42 px of the drawing have been trimmed by hand to exclude cuff threads.',13)
doc.showPage()
head(2,'Eighteen cuts from the cuff to the toes','At 5% intervals along the hanging length, starting below the cuff. Horizontal coordinates are taken from the original files.')
cols=[34,132,245,384,521,645,793,935,1042]
for x,text in zip(cols,['Depth','Art Y','Art L / R','Art width','Play Y','Play L / R','Play width','Scaled','Error']):txt(x,158,text,15,True,violet)
for i,(depth,y,l,r,w,j,u,v,z,match,delta) in enumerate(rows):
    Y=191+i*30
    if depth in [15,40,65,85]:rect(26,Y-20,1105,28,'#E7DFFB')
    for x,t in zip(cols,[f'{depth}%',y,f'{l} / {r}',w,j,f'{u} / {v}',z,f'{match:.1f}',f'{delta:+.1f}%']):
        txt(x,Y,t,16,False,red if x==1042 and abs(delta)>=10 else ink,'Courier-Bold' if x in (384,935) else 'Courier')
txt(34,740,'Drawing    (267, 265) to row 560      /      FlightTest    (960, 209) to row 599      /      Scale factor    295 / 390',16,True)
txt(34,772,'Width spans both outside edges, including gaps between toes. A positive error means the model is wider at that height.',15)
txt(34,797,'The last few sections are sensitive to the idle swing. Use the toe landmarks on the next page to interpret them.',14)
doc.showPage()
head(3,'The middle toes need a shallower split','The gap between the middle tips is much deeper on the model. The side toes also end too close to the long pair.')
pa=[(182,509),(239,560),(271,546),(305,559),(364,510)]
pb=[(849,568),(923,599),(969,549),(1020,591),(1087,549)]
for src,mid,tip,X,f,marks,title in [(ref,267,560,304,1,pa,'Drawing'),(rest,960,599,852,s,pb,'FlightTest')]:
    img(src,mid,tip,X,490,f*1.87,(X-266,142,X+266,540))
    for i,(x,y) in enumerate(marks):
        u=X+(x-mid)*1.87*f
        v=490+(y-tip)*1.87*f
        line(u,v,u,v+24,'#FFFFFF',1.5);dot(u,v+28,i+1)
    txt(X-259,568,title,16,True)
for i,title in enumerate(['Outer left','Middle left','Valley','Middle right','Outer right']):
    x=36+i*221
    txt(x,613,f'{i+1}   {title}',16,True,violet)
    txt(x,643,f'Art   {pa[i]}',15)
    txt(x,669,f'Play   {pb[i]}',15)
txt(36,718,'Split depth     14 px in the drawing, 35 px in Play at drawing scale. Use the mean of both middle toe tips.',17,True)
txt(36,752,'Outer toe setback     50 px in the drawing, 28 px in Play. Bring the side toes up and preserve the center toe length.',16)
txt(36,782,'Use the thread as a curved join. The drawing has tapered, rounded stitches. The current dark bars look flat.',15)
doc.showPage()
head(4,'The raised paw needs its own fit','Match by palm width in this view. Visible pad outlines are measured separately from the violet glow.')
for src,x,y,X,f,label in [(ref,1276,245,252,1.16,'Drawing'),(up,960,209,713,1.16*313/362,'FlightTest')]:
    img(src,x,y,X,229,f,(X-216,143,X+216,645))
    txt(X-205,673,label,17,True)
txt(950,186,'Palm width',17,True,violet)
txt(950,214,'313 / 362 px')
txt(950,263,'Inner pad pair',17,True,violet)
txt(950,291,'63 x 71 / 71 x 81')
txt(950,340,'Outer pad pair',17,True,violet)
txt(950,368,'60 x 65 / 57 x 62')
txt(950,417,'Heart width',17,True,violet)
txt(950,445,'152 / 177 px')
txt(950,494,'Inner spacing',17,True,violet)
txt(950,522,'78 / 93 px')
txt(950,576,'Drawing first.',14,True)
txt(950,599,'Play scaled to 313',14)
txt(950,620,'except raw width.',14)
txt(34,722,'The drawing widens 22% from hanging to raised. The rigid paw widens only about 2% in the Studio captures.',17,True)
txt(34,753,'Try one narrow, curling rest shape and one spreading open shape. Keep all pads on the cloth through the transition.',16)
txt(34,782,'The two drawings have different viewpoints. Their apparent widening is a screen target, not a measured change in volume.',15)
doc.showPage()
head(5,'The join bends across the knuckles','The five thread bridges step across a curved seam. I measured their locations and the visible dark span in each picture.')
for src,mid,cy,x,f,marks in [(ref,267,265,203,1,[(300,281),(304,326),(294,375),(276,419),(289,464)]),(rest,960,209,563,s,[(958,245),(960,303),(951,359),(948,418),(957,479)])]:
    img(src,mid,cy,x,241,1.86*f,(x-167,147,x+167,698))
    for j,(u,v) in enumerate(marks):
        X,Y=x+(u-mid)*1.86*f,241+(v-cy)*1.86*f
        line(x-104,Y,X-43,Y,'#FFFFFF',1.2)
        dot(x-122,Y,j+1)
txt(765,176,'Bridge centers in source pixels',18,True)
for x,t in [(765,'No.'),(819,'Art'),(982,'Play')]:txt(x,217,t,16,True,violet)
for j,(a1,b1) in enumerate(zip([(300,281),(304,326),(294,375),(276,419),(289,464)],[(958,245),(960,303),(951,359),(948,418),(957,479)])):
    for x,t in [(765,j+1),(819,a1),(982,b1)]:txt(x,254+j*36,t,16)
txt(765,460,'Sideways travel at equal height',18,True)
txt(765,498,'Drawing     28 px',17)
txt(765,532,'FlightTest     9 px',17)
txt(765,590,'The last stitch disappears into the',16)
txt(765,614,'crease. Only 17 px of thread show',16)
txt(765,638,'in the drawing. About 46 px show',16)
txt(765,662,'on the scaled model.',16)
txt(36,726,'Drawing',18,True)
txt(396,726,'FlightTest',18,True)
txt(36,773,'The marks are the centers of the visible dark spans. The first and last include shadows, so allow a few pixels of uncertainty.',15)
doc.save()
for j,page in enumerate(pymupdf.open(out/'comparison.pdf')):
    page.get_pixmap().save((out if not j else here.parents[4]/'Vault/PlushReview/Paw')/('overlay.png' if not j else f'trace{j}.png'))
