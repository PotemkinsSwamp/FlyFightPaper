"""Lay out real Studio stills and recompute the 18 resting silhouette widths."""
from pathlib import Path
import sys,csv
import numpy as np
import cv2
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parents[4]/'Vault'/'plush-tools'))
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor as color
from reportlab import rl_config
import pymupdf
rl_config.useA85=0
out=here/'review'
ref=here.parent/'sewing-box/underwing/paw.png'
rest=out/'Hanging.jpg'
raised=out/'LitHeart.jpg'
def hand(path):
    b,g,r=cv2.imread(str(path)).astype(float).transpose(2,0,1)
    mask=(g<r*.86)&(b>g*1.19)|(g<35)
    _,labels,stats,_=cv2.connectedComponentsWithStats(mask[205:661,730:1190].astype('uint8'))
    y,x=np.where(labels==1+np.argmax(stats[1:,4]))
    return x+730,y+205
x,y=hand(rest)
depth=y.max()-205
k=295/depth
rows=[]
for row in csv.DictReader((here/'study/sections.csv').open()):
    i=int(row['percent'])
    target=int(row['ref_width'])
    r=x[y==round(205+i*depth/100)]
    w=float((np.ptp(r)+1)*k)
    rows.append([i,target,row['studio_width_at_ref_scale'],round(w,1),round((w/target-1)*100,1)])
with (out/'widths.csv').open('w',newline='') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['depth_percent','drawing_px','prior_px','rebuilt_px','error_percent'])
    w.writerows(rows)
print('Mean and max absolute errors',np.mean(np.abs([q[4] for q in rows])),max(abs(q[4]) for q in rows))
W,H=1080,1120
doc=canvas.Canvas(str(out/'poses.pdf'),pagesize=(W,H))
doc.setTitle('Cursed Plush | Finger motion in FlightTest')
def label(x,y,s,size=17,bold=False,ink='#342141'):
    doc.setFont('Helvetica-Bold' if bold else 'Helvetica',size);doc.setFillColor(color(ink))
    doc.drawString(x,H-y,s)
def panel(path,x,y,w,h,cx,cy,s):
    sw,sh=(1536,1024) if path==ref else (1920,716)
    doc.saveState()
    clip=doc.beginPath();clip.roundRect(x,H-y-h,w,h,12)
    doc.clipPath(clip,stroke=0,fill=0)
    doc.drawImage(str(path),x+w/2-s*cx,H-y-h/2-(sh-cy)*s,sw*s,sh*s)
    doc.restoreState()
def page():
    doc.setFillColor(color('#F7F4FC'));doc.rect(0,0,W,H,stroke=0,fill=1)
page()
label(31,39,'CURSED PLUSH     /     WING PAW',15,True,'#744391')
label(32,86,'Approved concept',31,True)
label(550,86,'FlightTest',31,True)
for i,(title,origin,photo) in enumerate([('Rest    /    Fingers curled inward',(267,372),rest),('Firing    /    Fingers spread, heart lit',(1276,351),raised)]):
    y0=107+i*493
    panel(ref,30,y0,500,432,*origin,1.015)
    panel(photo,550,y0,500,432,960,341,k*1.015)
    label(36,y0+465,title,20,True)
label(550,1065,'Heavy size on the starter wing',17)
label(32,1101,'Same camera for both Studio poses. The crops preserve the change in width through the flip.',16)
doc.showPage()
page()
label(32,55,'Resting silhouette',31,True)
label(32,88,'Widths in pixels at equal cuff-to-tip length. Positive values mean wider than the drawing.',19)
for j,(path,mid,cy,scale,title) in enumerate([(ref,267,372,.77,'Drawing'),(here/'study/Hanging.jpg',960,350,.77*295/390,'Previous'),(rest,960,341,k*.77,'Rebuilt')]):
    x0=32+345*j
    panel(path,x0,120,326,328,mid,cy,scale)
    label(x0,477,title,18,True)
for j,line in enumerate([['Depth','Drawing','Previous','Rebuilt','Difference']]+rows):
    y0=523+j*29
    if j%2:
        doc.setFillColor(color('#EDE8F5'));doc.rect(31,H-y0-6,W-62,28,stroke=0,fill=1)
    for index,(a,b) in enumerate(zip([46,241,441,640,837],line)):
        label(a,y0,str(b)+('%' if j and index in [0,4] else ''),17,j==0 or index==3)
label(32,1090,'Idle motion and camera angle affect the silhouette, especially at the tips. These are screen measurements.',16)
doc.showPage()
page()
label(32,54,'Palm light',31,True)
label(32,96,'Previous',21,True)
label(550,96,'New glow',21,True)
for x0,src in [(32,out/'PalmUp.jpg'),(550,raised)]:
    panel(src,x0,118,498,532,960,365,.814)
label(32,704,'Outer paw    /    Previous',19,True)
label(550,704,'Outer paw    /    40% larger',19,True)
for x0,src in [(32,out/'BeforeSize.jpg'),(550,out/'FullAura.jpg')]:
    panel(src,x0,726,498,272,767,444,1.47)
label(32,1045,'Same view and scale. The light paw on the left grew from 50% to 70% of the heavy paw beside it.',18)
doc.save()
for i,page in enumerate(pymupdf.open(out/'poses.pdf')):
    if i==2:
        page.get_pixmap().save(out/'glow.png')
    else:
        page.get_pixmap().save((out/'poses.png') if i==0 else here.parents[4]/'Vault/PlushReview/Paw/widths.png')
