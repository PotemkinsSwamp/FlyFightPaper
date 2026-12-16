"""Lay out the concept, optional earlier render and the latest model side by side."""
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from reportlab import rl_config
from PIL import Image
import pymupdf
rl_config.useA85=0
folder=Path(__file__).resolve().parents[4]/'Vault'/'PlushReview'
pdfmetrics.registerFont(TTFont('Head','C:/Windows/Fonts/trebucbd.ttf'))
pdfmetrics.registerFont(TTFont('Body','C:/Windows/Fonts/trebuc.ttf'))
pdf=Canvas(str(folder/'Compare.pdf'),pagesize=(1472,836))
pdf.setTitle('Cursed Plush / Fit review')
def text(x,y,s,n=22,f='Head',color='#302345'):
    pdf.setFillColor(HexColor(color));pdf.setFont(f,n)
    pdf.drawString(x,836-y,s)
def image(file,area,x,y,w,h):
    with Image.open(file) as im:W,H=im.size
    a,b,c,d=area
    k=min(w/(c-a),h/(d-b))
    ww,hh=(c-a)*k,(d-b)*k
    x+=(w-ww)/2;y+=(h-hh)/2
    pdf.saveState()
    q=pdf.beginPath()
    q.roundRect(x,836-y-hh,ww,hh,12)
    pdf.clipPath(q,stroke=0)
    pdf.drawImage(str(file),x-a*k,836-y-(H-b)*k,W*k,H*k)
    pdf.restoreState()
def spread(i,title,name,before,source,area,caption):
    pdf.setFillColor(HexColor('#faf8f3'));pdf.rect(0,0,1472,836,fill=1,stroke=0)
    text(36,44,'TOYBOX TAKEOVER     /     CURSED PLUSH                                        FIT REVIEW     /     0'+str(i),18,'Head','#78306e')
    text(34,102,title,42)
    files=[(Path('../concepts/cursed-plush.png'),source,'Original drawing')]
    first=folder/('first-'+before+'.png')
    if first.exists():files.append((first,area,'First build'))
    files.append((folder/(name+'.png'),area,'Revised model'))
    w=(1400-20*(len(files)-1))/len(files)
    for j,(f,r,tag) in enumerate(files):
        x=36+j*(w+20)
        text(x,151,tag,23,'Head','#036969' if j==len(files)-1 else '#302345')
        image(f,r,x,171,w,552)
    text(36,777,caption,22,'Body')
    pdf.showPage()
spread(1,'Back seam and heart from the chase camera','Chase','rear',(1050,627,1318,971),(252,87,600,561),'The outside panels roll toward the centre. The black cord now enters the two body halves.')
spread(2,'Heart placement from above','Top','top',(1147,159,1362,416),(159,178,453,517),'The centre and perimeter of the patch follow the actual hood. Its lower point lands just above the first crossing.')
spread(3,'Zipper and teeth','Hero','front',(248,363,590,685),(127,300,478,685),'The two sides of the grin meet before the end of the zipper. The six felt teeth move with the upper row.')
spread(4,'Full outline','Hero','front',(18,63,1035,955),(0,0,1000,840),'The nose and wing shapes are unchanged. The ear and fin colours follow the approved rear view.')
pdf.save()
for j,page in enumerate(pymupdf.open(folder/'Compare.pdf')):
    for scale,tag in [(1,'Review'),(.57,'Proof')]:
        page.get_pixmap(matrix=pymupdf.Matrix(scale,scale)).save(folder/(tag+str(j+1)+'.png'))
