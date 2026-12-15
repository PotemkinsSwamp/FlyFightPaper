"""Local cinematic set. All solids are scenery in a ViewportFrame."""
import math
from parts import Parts, V, yaw

def build(parent):
    p=Parts(parent)
    p.arena.find('Properties/string').text='Courtyard'
    red,blue,gold,white,oak='E85339','1E83D3','FFC52A','FFF7D9','B16D3A'
    p.group('School lawn')
    for i in range(18):
        p.part('Mown grass',(-80,-1,20-14*i),(420,2,14),['91CF50','88C945'][i%2])
    for i in range(15):
        p.part('Path',(-167+i*13,.08,-106),(12.9,.15,14),'F5D89C')
    for i in range(8):
        p.part('Path',(0,.1,-5-i*13),(14,.18,12.9),'F5D89C')
    for i in range(22):
        x=85-i*13
        p.part('Fence',(x,4,-186),(12.84,8,.9),'CCA065')
        p.part('Post',(x,4,-186),(1.3,10,1.3),oak)
    for i in range(10):
        for j in range(3):
            p.sphere('Cloud',(78-34*i+6*j,37+11*(i%3)+j*2,-212),7+3*(j%2),'FAFCFF')
    for lab in (False,True):
        p.group('Lab window' if lab else 'City window')
        angle=-math.pi/2 if lab else 0
        rot=yaw(angle)
        center=V([-168,0,-107] if lab else [0,0,0])
        def panel(n,x,y,z,w,h,d,c,alpha=0):
            p.part(n,center+rot@V([x,y,z]),(w,h,d),c,rot,alpha=alpha)
        brick='B7543B' if lab else 'C96B45'
        for side in (-1,1):
            panel('Brick',side*83,16,1,140,32,2,brick)
            for row in range(8):
                panel('Mortar',side*83,1+4*row,-.05,140,.17,.1,'E49068')
            for j in range(5):
                x=side*(28+j*27)
                panel('Frame',x,15,-.25,20,15,.7,white)
                panel('Reflecting sky',x,15,-.63,18,13,.28,'77C8EB')
                for dx in (-3,3):panel('Pane',x+dx,15,-.89,.6,13,.33,white)
                panel('Divider',x,16,-.9,18,.7,.3,white)
                panel('Sill',x,7.4,-1.3,21,1.1,2,'F5CC83')
            panel('Jamb',13*side,15,1,1,19,3.4,white)
            panel('Paint',13.6*side,15,2.8,.8,20,.4,blue)
        panel('Wall below sill',0,3.4,1,26,6.8,2,brick)
        panel('Spandrel',0,28.1,1,26,8.2,2,brick)
        panel('Lintel',0,24,1,28,1.3,3.5,white)
        panel('Sill',0,6.5,1,29,1.1,5,white)
        panel('Roof',0,32.5,1,307,2,5,'854136')
        panel('Cornice',0,31,-1.4,306,1.4,1.5,white)
        panel('Plaster',0,18,62,260,55,1,'FFE4B9')
        panel('Floor',0,.01,32,260,.6,64,'C89257' if lab else 'B8C675')
        panel('Ceiling',0,33,32,260,1,64,'FFF1C7')
        panel('Chalk tray',0,15,61,68,24,1,oak)
        panel('Chalkboard',0,15,60.4,66,22,.4,'244D48')
        for dx in (-33,-18,0,18,33):
            panel('Strip',dx,32.3,31,2,.8,49,white)
        if lab:
            panel('Bench',0,4.4,37,38,1.2,23,oak)
            for x in (-16,16):
                for z in (28,45): panel('Bench leg',x,2,z,1.7,4,1.7,'6F4733')
        for side in (-1,1):
            for x in (19,33,47):
                panel('Table',x*side,5,28,13,.85,16,'CE8337')
                for dx in (-5,5):panel('Foot',x*side+dx,2.4,21,1.05,5,1.05,'545C74')
                for j in range(4):
                    panel('Stack',x*side,6+j*1.05,27,8,1,9,[gold,red,white,blue][j])
                    panel('Pages',x*side,6+j*1.05,22.4,7.8,.62,.24,white)
        p.group('Lab sash' if lab else 'City sash')
        panel('Glass',0,15,1,25,16,.12,'A4E2FF',.82)
        for x in (-7,0,7):panel('Grid',x,15,1,.38,16,.45,white)
        for y in (7,15,23):panel('Rail',0,y,1,25,.6,.6,white)
        panel('Latch',0,7.5,1,2,.85,1.1,oak)
    p.group('Trees')
    for i,(x,z) in enumerate([(-44,-24),(26,-49),(-101,-68),(-131,-139),(-146,-70),(-64,-161),(21,-118),
            (-8,-175),(48,-166),(-120,-170),(-92,-16),(-140,-38),(-154,-17),(27,-16),(-38,-133),(61,-62)]):
        p.cyl('Shadow',x,.01,z,8,.07,'5DA83B')
        p.cyl('Trunk',x,0,z,1.43,15,oak)
        for j in range(5):
            a=j*math.pi/2
            p.sphere('Leaves',(x+math.sin(a)*4*(j!=4),13+(j%2)*2+6*(j==4),z+math.cos(a)*4*(j!=4)),
                     6+(i%3),['388947','59B842','84CE42','63B344','8CD548'][j])
        for j in range(3):
            p.sphere('Bush',(x-4+j*3,1.7,z+4),2.6,'569B3B')
    p.group('Playground')
    for k in range(4):
        z=-137-5*k
        for j in range(12):
            def point(n):
                a=n*math.pi/12
                return (-88+23*math.cos(a),21*math.sin(a),z)
            p.beam('Climbing arch',point(j),point(j+1),1.25,1.25,[blue,red,gold,blue][k],round=True)
            if k<3:
                a=V(point(j))
                p.beam('Rung',a,a-V([0,0,5]),.62,.62,white,round=True)
    for x in (-63,-28):
        for z in (-63,-84):
            p.beam('Swing legs',(x,25,-73),(x,0,z),1.6,1.6,blue,round=True)
    p.beam('High bar',(-65,25,-73),(-26,25,-73),2,2,gold,round=True)
    for x in (-54,-38):
        for dx in (-3,3):
            p.beam('Chain',(x+dx,25,-73),(x+dx,4,-71),.45,.45,'595F65',round=True)
        p.part('Seat',(x,4,-71),(8,.8,4),red)
    for j in range(10):
        p.cyl('Hop',24+10*math.sin(j*.67),0,-98+j*6,3,1.7+(j%3),[gold,blue,red][j%3])
    for i in range(4):
        x=-123+i*5
        p.ring('Tyre',(x,0,-81),6,1.9,[red,blue,gold,red][i],axis='x',n=14)
    return p.count
