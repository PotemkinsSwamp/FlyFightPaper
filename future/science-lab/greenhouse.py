"""Sunflower conservatory. The front is +Z. Dimensions follow the measured glasshouse."""
from math import cos, sin, pi, tau, atan2, hypot
import numpy as np
from parts import V, I, yaw, basis
from north import roll, pitch

TEAL, DARK, RIM, GLASS = '08766D','044D4C','28A293','86DBE0'
GOLD, CREAM, SOIL, STEM = 'FFB523','FFDAA5','482619','59841B'
CLAY, ORANGE, LEAF = 'BD5424','F78B3E','98BA26'


def spike(p,at,axes,length,width,depth,c,name):
    # Fold the two triangular halves about their common midrib.
    for k in (-1,1):
        rot=axes@pitch(.18)@yaw(k*.25)
        y,z=k*rot[:,0],-rot[:,1]
        p.draw(name,at+rot@V((k*width/4,length/2,0)),(depth,width/2,length),c,
               np.column_stack((np.cross(y,z),y,z)),3)


def sunflower(p,s,scale):
    x,z=s*86,4
    y=137+122*scale
    p.bar('Flower stem',(x,44,z),(x,y,z),7*scale,STEM,round=True,solid=True)
    for k in (-1,1):
        pivot=V((x,y-(49+k*5)*scale,z))
        spike(p,pivot,roll(k*1.09),44*scale,24*scale,2.5*scale,LEAF if k==1 else STEM,'Folded leaf')
    rot=yaw(-.16*s)@pitch(-.17)@roll(-.14*s)
    center=V((x,y,z))
    for j in range(20):
        r=rot@roll(j*tau/20)
        at=center+r@V((0,8,-(j%2)*4))*scale
        c=['FFCC16','EB8207','FFB710','FF9808'][j%4]
        p.draw('Petal base',at+r@(0,10*scale,0),V((15,27,4))*scale,c,r,0)
        spike(p,at+r@(0,9*scale,0),r,(20-j%2*3)*scale,16*scale,2.5*scale,c,'Golden petal')
    def face(name,offset,d,h,c,solid=False):
        p.draw(name,center+rot@V((0,0,offset))*scale,V((h,d,d))*scale,c,
               rot@yaw(pi/2),2,solid=solid)
    face('Sunflower heart',0,29,13,'6A3115',True)
    face('Seed bed',6.5,24,1.5,'412116')
    for j in range(32):
        a=j*2.4
        d=1.83*(j+.5)**.5
        p.draw('Seed',center+rot@V((d*cos(a),d*sin(a),7.5))*scale,
               V((1.9,3.3,1.8))*scale,'CF7B31' if j%3 else 'F8B453',rot@roll(a),0)


def pot(p,x,y,z,r,planted=True):
    p.disc('Clay pot',x,y,z,r*.83,1.92*r,CLAY)
    p.disc('Rolled rim',x,y+1.6*r,z,r,.48*r,ORANGE)
    p.disc('Potting soil',x,y+2.08*r,z,r*.81,.07*r,SOIL)
    if planted:
        for j in range(4):
            spike(p,V((x,y+2.08*r,z)),yaw(-j*1.57)@roll(-.34-j*.17),
                  r*(1.72+j*.19),r*1.2,.9,[LEAF,STEM,'72AC27','B2D333'][j],'Seedling')


def frond(p,start,r,length,tone):
    # A broad folded blade with a lighter central vein. Each half tapers
    # toward the stem as well as the tip, like the pressed leaves in the study.
    middle=start+r@(0,length*.48,0)
    for j in (-1,1):
        spike(p,middle,r@roll((j+1)*pi/2),length*.53,length*.54,1.45,tone,'Folded blade')
    p.bar('Midrib',start,r@(0,length*.95,0)+start,1.25,'B5CC41',round=True)


def garden(p):
    box=p.draw
    box('Tray',(0,2.5,0),(259,4,179),'85471F',solid=True)
    for y in (.35,4.65):box('Card facing',(0,y,0),(260,.7,180),'F3BA76')
    for s in (-1,1):
        for i in range(52):
            p.bar('Folded card',(-130+5*i,2.5+1.8*(-1)**i,89.6*s),
                  (-125+5*i,2.5-1.8*(-1)**i,89.6*s),.68,'FFCB85')
    # Staggered brickwork. The entry is set down into the sill by twelve studs.
    box('Foundation',(0,14,-4),(220,18,117),'773020',solid=True)
    box('Tiled floor',(0,23.5,-4),(219,1.5,117),'CA9C59')
    for s in (-1,1):
        for j in range(4):
            for length,count,x0,z0,turn in [(221,11,0,s*57-4,0),(111,6,s*107.5,-4,pi/2)]:
                r=yaw(turn)
                for i in range(count+j%2):
                    a=max(0,i-.5*(j%2))*length/count
                    b=min(count,i+1-.5*(j%2))*length/count
                    offset=(a+b-length)*.5
                    if turn==0 and s==1 and j>1 and abs(offset)<37:continue
                    box('Brick',V((x0,8.875+j*7.75,z0))+r@(offset,0,0),(b-a-.4,7.35,4.3),
                        ['B74B28','C65B33','A94223','D36538'][(i+j)%4],r)
        for z in (-59,51):
            for y in (10,20.5,31):
                box('Corner key',(s*106,y,z),(11 if y!=20.5 else 9,10,11),CREAM)
    for x in range(-50,51,10):
        box('Plank',(x,24.5,-4),(9.67,.7,114),'B47C42' if x%20 else 'B98247')
    # Two growing benches frame a narrow walk back to a propagation shelf.
    for side in (-1,1):
        x=side*39
        box('Nursery bench',(x,53,-.5),(28,4,84),'A95E2F')
        box('Apron',(x,49,40),(28,5,3),'864628')
        box('Lower shelf',(x,34,-.5),(26,2,81),'D38643')
        for a in (x-11,x+11):
            for z in (-39,38):box('Oak leg',(a,39,z),(4,28,4),'81401D')
        for z in (-30,-10,10,31):pot(p,x,55,z,7)
        for z in (-18,20,32):pot(p,x,35,z,4,False)
    box('Potting shelf',(0,73,-50),(66,4,19),'B97736')
    for x in (-26,26):box('Post',(x,49,-50),(4,48,7),'754022')
    for x in (-21,-7,7,21):pot(p,x,75,-50,5)
    for x,z,h in [(-49,-49,139),(4,-29,138),(49,-49,123),(-60,12,98),(60,8,104)]:
        pot(p,x,25,z,10,False)
        p.bar('Stalk',(x,43,z),(x,h,z),3.2,STEM,round=True)
        for i in range(7):
            r=yaw(i*2.4)@roll(.65+(i%3)*.26)
            start=V((x,48+(h-48)*i/9,z))
            l=min(24 if abs(x)>45 else 43,24+i*3)
            if z<-40:r=yaw(-1.5+i*.51)@roll(-.85)@yaw(pi/2)
            tone=['789D29','4D8026','83B527','497A1D','94C22C'][i%5]
            frond(p,start,r,l,tone)
    # Glazing, wall bars, sloping panes and their purlins.
    for s in (-1,1):
        for x,h in [(110,111),(61,147)]:
            for z in (-63,55):
                box('Post',(s*x,(h+36)/2,z),(5,h-36,5),TEAL,solid=True)
                p.ball('Brass cap',(s*x,h,z),3.5,GOLD,metal=True)
            box('Eaves',(s*x,h,-4),(6,6,123),TEAL,solid=True)
        box('Side glass',(110*s,73.5,-4),(1,75,118),GLASS,fade=.69,solid=True)
        for z in (-33.5,-4,25.5):
            box('Side mullion',(s*110,73.5,z),(3,75,2),TEAL)
        for y in (36,61,86):box('Side rail',(s*110,y,-4),(4,3,118),TEAL)
        for z in (-63,55):
            box('Wing glass',(s*85.5,73.5,z),(49,75,1),GLASS,fade=.68,solid=True)
            for x in (77,94):box('Sash',(s*x,73.5,z),(1.8,75,3),TEAL)
            for y in (36,61,86,111):box('Cross rail',(s*85.5,y,z),(49,4 if y in (36,111) else 2,4),TEAL)
            box('Porch sidelight',(50*s,91,z),(21,110,1),GLASS,fade=.66,solid=True)
            box('Transom rail',(51*s,126,z),(21,5,4),TEAL)
            # Two triangles fill the gable. High end of wedge points at the peak.
            box('Gable glass',(s*30.5,192,z),(1,90,61),GLASS,yaw(-s*pi/2),3,fade=.70,solid=True)
            box('Gable post',(s*30,169,z),(3,44,4),TEAL)
            p.ball('Pin',(s*30,192,z),2.45,GOLD)
        for x,y,w,h in [(30.5,192,61,90),(85.5,129,49,36)]:
            rot=roll(-s*atan2(h,w))
            length=hypot(w,h)
            for j in range(5):
                box('Glazing bar',(x*s,y,-63+29.5*j),(length+3,6 if j in (0,4) else 3,5 if j in (0,4) else 3),TEAL,rot,solid=True)
            for j in range(4):
                z=-48.25+29.5*j
                if w==49 and j==2:
                    # Leave an actual opening between the glass panels for the stem.
                    for k in (-1,1):
                        box('Cut glass',V((x*s,y,z))+rot@(k*(length+31)/4,0,0),
                            ((length-31)/2,1,29),GLASS,rot,fade=.53,solid=True)
                    hinge=V((x*s,y,z+14.75))
                    tilt=rot@pitch(1.09)
                    box('Propped vent',hinge+tilt@(0,0,-15),(31,1,30),GLASS,tilt,fade=.48)
                    for k in (-1,1):
                        box('Vent frame',hinge+tilt@(k*15,0,-15),(2,3,30),RIM,tilt)
                        box('Vent edge',hinge+tilt@(0,0,-15+k*14),(31,3,2),TEAL,tilt)
                    p.bar('Stay',hinge+rot@(s*15,0,-24),hinge+tilt@(s*15,0,-23),1.35,GOLD)
                else:box('Skylight',(s*x,y,z),(length,1.2,29.5),GLASS,rot,fade=.50,solid=True)
        box('Seed table',(s*86,52,-4),(36,4,96),'BD6935',solid=True)
        for x in (73,99):
            for z in (-46,38):box('Table leg',(s*x,38,z),(4,28,4),'844721')
        for z in (-38,-16,11,34):pot(p,s*98,54,z,6)
        for z in (-33,-12,12,34):pot(p,s*75,54,z,7)
        pot(p,s*86,54,0,8,False)
        for j in range(7):
            rot=yaw(j*2.4)@roll(.83)
            frond(p,V((s*86,68+j*5,4)),rot,26,LEAF if j%2 else STEM)
        sunflower(p,s,1 if s<0 else .60)
    for z in (-63,55):
        box('King post',(0,202,z),(5,70,5),TEAL)
        box('Tie beam',(0,147,z),(122,4,3),DARK)
        p.ball('Finial',(0,237,z),4.25,GOLD)
    box('Ridge',(0,237,-4),(6,6,121),TEAL,solid=True)
    box('Rear pane',(0,91,-63),(80,110,1),GLASS,fade=.6,solid=True)
    for x in range(-40,41,20):box('Rear sash',(x,91,-63),(3,110,3),TEAL)
    box('Front glazing',(0,148,55),(78,46,1),GLASS,fade=.65,solid=True)
    for s in (-1,1):
        box('Jamb',(s*38,74,56),(5,101,6),DARK,solid=True)
        box('Door pane',(s*18.25,73.5,56),(35,99,1.2),GLASS,fade=.64,solid=True)
        for x in (2,34.5):box('Stile',(s*x,73.5,56),(4,99,6),TEAL)
        for y in (27,120):
            box('Door rail',(s*18.25,y,56),(36,6,6),TEAL)
            box('Hinge plate',(s*36,y-sin(y)*4,59.4),(7,10,1),GOLD)
            p.disc('Barrel',s*36,y-sin(y)*4-5,60,1.35,10,'D58D11')
        p.ball('Door knob',(s*4,71,61),3.1,GOLD,metal=True)
        pot(p,s*57,5,69,11)
        for j in range(2):box('Stone step',(s*22.75,9.75+j*9.5,72-j*8),(45.2,9.5,32-16*j),CREAM,solid=True)
    box('Lintel',(0,126,56),(80,5,6),TEAL)
    for j in range(18):
        a=pi*(j+.5)/18
        box('Arched transom',(38*cos(a),126+38*sin(a),57),(5,7.25,5),TEAL,roll(a))
    for j in range(1,6):
        a=j*pi/6
        p.bar('Fanlight',(0,126,57),(37*cos(a),126+37*sin(a),57),2.65,TEAL)
    for j in range(10):
        a=pi*(j+.5)/10
        box('Sunrise',(4*cos(a),126+4*sin(a),60),(9,2.8,2),GOLD,roll(a))
    # Small props by the steps, outside the door swing.
    pot(p,74,5,74,8,False)
    for y,r,h in [(5,10,1.4),(6,9,19),(24,10,1.5)]:
        p.disc('Watering can',-80,y,70,r,h,'C2BAB0',metal=True)
    for i in range(10):
        a=pi*(i+.5)/10
        box('Can handle',(-80+9*cos(a),25+9*sin(a),70),(1.5,3.2,2),'CEC5B4',roll(a))
    p.bar('Spout',(-87,12,70),(-98,25,70),5,'B3ACA4',round=True)
    p.bar('Rose',(-98,25,70),(-100,27,70),10,'D4CCB8',round=True)
    p.disc('Spindle',0,237,-4,1.5,42,GOLD)
    for y,r in ((242,5),(261,3),(278,3)):p.ball('Gilt bead',(0,y,-4),r,GOLD)
    p.bar('Pointer',(-24,261,-4),(21,261,-4),2,GOLD,round=True)
    spike(p,V((16,261,-4)),roll(-pi/2),11,11,2,GOLD,'Arrow')
    for s in (-1,1):box('Fletching',(-21,261+2*s,-4),(11,3,1.5),GOLD,roll(-s*.36))
