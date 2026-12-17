"""Editable art for the Loose Threads hangar print."""
import math
from pathlib import Path
from PIL import Image,ImageDraw
s=4
sheet=Image.new('RGBA',(512*s,256*s))
d=ImageDraw.Draw(sheet)
ink='#3c174e'
def dot(x,y,r,color):
    d.ellipse(((x-r)*s,(y-r)*s,(x+r)*s,(y+r)*s),fill=color)
def thread(points,width,color):
    d.line([(x*s,y*s) for x,y in points],fill=color,width=width*s,joint='curve')
    for x,y in points[::len(points)-1]:dot(x,y,width/2,color)
def path(t,phase,spread):
    return 124+270*t+spread*.41*math.sin(16*t+phase),204-149*t-32*math.sin(t*6.28)+spread*math.cos(16*t+phase)
for phase,r,w,col in [(1,46,3,'#e883fd'),(0,0,66,ink),(0,0,58,'#8439a5'),(1,10,23,'#c461ef'),(2,18,10,'#682a8b'),(0,31,14,ink),(0,31,9,'#ff59ac'),(3,34,12,ink),(3,34,7,'#3dece9')]:
    thread([path(t/140,phase,r) for t in range(141)],w,col)
def button(x,y,r,base,lit):
    for size,color in [(1,ink),(.92,base),(.77,lit),(.68,base)]:
        dot(x,y,r*size,color)
    for i in (-1,1):
        a,b=r*.26,r*.26*i
        for j in (-1,1):dot(x+a*j,y+b*j,.14*r,ink)
        thread([(x-a,y-b),(x+a,y+b)],5,'#fff3e5')
button(185,106,53,'#fc428e','#ffb7e0')
button(319,161,36,'#049fae','#66fff5')
button(345,55,24,'#923cb0','#eda5ff')
for x,y in [(266,63),(146,205)]:
    for r,c in [(14,ink),(11,'#ffe2c7')]:
        for dx,dy in [(-11,6),(13,3),(0,-5)]:dot(x+dx,y+dy,r,c)
    dot(x-3,y-7,7,'white')
sheet.resize((512,256),Image.Resampling.LANCZOS).save(Path(__file__).with_name('Card.png'))
