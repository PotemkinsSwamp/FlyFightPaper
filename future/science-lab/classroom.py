"""Wall displays and a door. Local +Z always points into the classroom."""
from math import pi,sin,cos,atan2
from parts import V, yaw, prop, item
from north import Project,roll
from graphics import decal
from layout import PRINTS

CREAM,BLUE,TEAL,RED,GOLD,DARK='FFF3D6','357ABC','148982','D34835','FFB629','243653'
MAPLE,EDGE,STEEL='EAA961','95562E','C0D1D9'
DYES=[RED,TEAL,GOLD,BLUE,'8955AD','75A641']

def mount(m,label,x,y,z,angle):
    p=Project(m,label,x,z,100,angle)
    p.origin[1]=y
    return p

def print_tile(p,index,x,y,d,size,slant):
    rot=roll(slant)
    def piece(name,u,v,h,dims,c,kind=1):
        p.draw(name,V([x,y,d])+rot@V([u,v,h]),dims,c,rot,kind)
    piece('Heavy paper',0,0,0,(size+6,size+6,1.5),CREAM)
    face=p.m.part('Illustration',p.origin+p.axes@V((x,y,d+1)),(size,size,.8),CREAM,
                  p.axes@rot,solid=False)
    if index in (1,5):
        piece('Backing',0,0,-1.35,(size+18,size+18,1),GOLD if index==1 else BLUE,1)
        for sign in (-1,1):
            p.draw('Masking tape',(x+size*.46*sign,y+size*.46*sign,d+3),(size*.21,17,1.4),
                   'FFDE91',roll(-.74),fade=.12)
    # Inset a few pixels within each square of the shared 3 by 2 print.
    cell=size*1.018
    ink=decal(face,PRINTS,2)
    ink.set('class','Texture')
    props=ink.find('Properties')
    for axis,multiple,offset in [('U',3,index%3),('V',2,index//3)]:
        prop(props,'float','StudsPerTile'+axis,multiple*cell)
        prop(props,'float','OffsetStuds'+axis,(offset+.009)*cell)
    for side in (-1,1):
        piece('Pin',side*.46*size,.465*size,2,(6,6,5),RED if index!=4 else TEAL,0)

def classroom_door(m):
    p=mount(m,'Lab entrance',-1600,0,875,pi/2)
    # The complete framed Room 12 mesh is borrowed from the original town.
    # Continue the casing into an oak reveal. Keep the switch off the jamb.
    p.draw('Door recess',(0,320,3),(340,640,6),'785035',solid=True)
    for s in [-1,1]:
        p.draw('Oak reveal',(s*171,326,7),(14,652,14),EDGE,solid=True)
        p.draw('Bead',(s*174,326,15),(5,652,3),MAPLE)
    p.draw('Lintel',(0,647,8),(357,14,16),EDGE,solid=True)
    p.draw('Crown',(0,656,9),(367,6,18),MAPLE)
    p.draw('Switch plate',(223,310,5),(41,60,10),CREAM)
    for s in [-1,1]:p.draw('Rocker',(223+9*s,310,12),(12,26,5),STEEL)

def shelves(m,z):
    p=mount(m,'Field books '+str(z),1600,0,z,-pi/2)
    p.draw('Recess',(0,176,9),(346,352,18),'92583B',solid=True)
    for s in (-1,1):
        p.draw('Upright',(s*174,177,49),(12,354,98),MAPLE,solid=True)
    for y in (145,241,348):
        p.draw('Shelf',(0,y,51),(342,12,102),MAPLE,solid=True)
        p.draw('Oak lip',(0,y-4,103),(346,8,4),EDGE)
    def binders(start,y,palette):
        for i,code in enumerate(palette):
            x=start+i*37
            h=73+(i*5+int(y))%12
            col=DYES[int(code)]
            p.draw('Binder',(x,y+h/2,57),(34,h,75),col,solid=True)
            p.draw('Pages',(x,y+h,56),(29,.6,68),CREAM)
            p.draw('Spine card',(x,y+h-20,95),(25,24,1.3),CREAM)
            for j in range(3):p.draw('Ink',(x,y+h-15-5*j,96),(17,1,.55),DARK)
            p.draw('Grommet',(x,y+16,95),(2,14,14),STEEL,yaw(pi/2),2)
            p.draw('Finger hole',(x,y+16,96),(1,10,10),DARK,yaw(pi/2),2)
    def stack(x,y):
        for i,c in enumerate([RED,BLUE,GOLD,TEAL]):
            r=yaw((i-1.6)*.09)
            middle=V((x,y+8+16*i,59))
            p.draw('Pages',middle,(100,12,60),CREAM,r)
            for sign in (-1,1):
                p.draw('Cover',middle+(0,7*sign,0),(104,2,63),c,r)
            for j in range(8):
                p.bar('Wire spiral',middle+r@(-46+12*j,-8,32),middle+r@(-44+12*j,8,32),2.25,STEEL,round=True)
    def tray(x,y,c):
        p.draw('Card file',(x,y+18,56),(95,36,75),c)
        p.draw('Folded lip',(x,y+36,56),(99,5,78),c)
        p.draw('Recess',(x,y+38.6,56),(86,1,68),DARK)
        p.draw('Label slot',(x,y+19,94),(46,17,3),'577183')
        p.draw('Card',(x,y+19,96),(38,12,1),CREAM)
    if z<0:
        binders(-139,247,'3042')
        stack(87,247)
        tray(-102,151,DYES[5])
        binders(-4,151,'2450')
    else:
        binders(-138,247,'103')
        tray(88,247,GOLD)
        stack(-89,151)
        binders(22,151,'4530')
    for i in range(3):tray((i-1)*106,354,[BLUE,TEAL,RED][i])


def print_face(p,index,pt,w,h,angle=None):
    p.draw('Paper art '+str(index),pt,(w,h,.2),CREAM,roll(0) if angle is None else angle,fade=1)


def oval(p,name,pt,dims,col,rot):
    # A Part with Ball shape renders at the shortest dimension on every axis.
    # The built-in sphere mesh on a block follows all three dimensions.
    o=p.m.part(name,p.origin+p.scale*(p.axes@V(pt)),p.scale*V(dims),col,p.axes@rot,solid=False)
    mesh=item(o,'SpecialMesh','Ellipsoid')
    prop(mesh.find('Properties'),'token','MeshType',3)


def gardens(m):
    p=mount(m,'Shelf gardens',1600,418,0,-pi/2)
    for i,x in enumerate([-906,-101,98,911]):
        color=RED if x<0 else TEAL
        p.disc('Saucer',x,0,63,36,6,EDGE)
        p.disc('Ceramic',x,6,63,28,41,color)
        p.disc('Rolled lip',x,40,63,33,10,MAPLE)
        p.disc('Earth',x,50,63,28,2,'583D32')
        def leaf(base,angle,length,width,c):
            r=roll(angle)
            for side in (-1,1):
                oval(p,'Leaf',base+r@(side*width*.18,length*.44,0),
                       (width*.61,length*.94,5),c if side>0 else '54882E',r@roll(side*.16))
            p.bar('Vein',base+r@(0,2,2.6),base+r@(0,length*.86,2.6),1.6,'ABCE52',round=True)
            for s in (-1,1):
                # A folded, tapered leaf tip with one highlighted face.
                wedge=r@V([[0,s,0],[0,0,-1],[-s,0,0]])
                p.draw('Leaf tip',base+r@(s*width*.138,length*.89,0),
                       (1.5,width*.276,length*.36),c if s>0 else '54882E',wedge,3)
        for k in range(11):
            a=k*2.4+i
            end=V((x+sin(a)*32,55+(k%4)*10,64+cos(a)*27))
            p.bar('Stem',(x,51,63),end,3,'477726',round=True)
            angle=-sin(a)*(.37 if i==1 else 1.1)
            leaf(end,angle,75+k%3*13 if i==1 else 60+(i+k)%3*10,
                 [52,22,44,39][i],['70A632','87B72D','306827','669E2A'][k%4])
        if i==3:
            for j in range(5):
                r=roll(j*2*pi/5)
                oval(p,'Petal',V((x,115,114))+r@(0,17,0),(31,41,9),'F04D33',r)
            p.ball('Pollen',(x,115,119),11,GOLD)
        if i!=1:
            last=V((x,53,65))
            for k in range(8):
                pt=V((x+(-1 if i==0 else 1)*(17+k*4)+sin(k*1.4)*6,57-max(0,k-3)*23,80+min(3,k)*18))
                p.bar('Ivy stem',last,pt,3,'457245',round=True)
                if k>1:leaf(pt,pi+.72*(-1)**k,38,25,'83B72D')
                last=pt


def furnish(m):
    classroom_door(m)
    for z in [-400,400]:shelves(m,z)
    p=mount(m,'Safety board',-1600,447,-830,pi/2)
    p.draw('Frame',(0,0,6),(360,368,12),EDGE)
    p.draw('Cork',(0,0,13),(341,350,3),'BF8050')
    print_tile(p,0,0,0,16,307,.015)
    p=mount(m,'Fair board',0,473,1300,pi)
    p.draw('Framing',(0,0,6),(931,340,12),EDGE)
    p.draw('Cork',(0,0,13),(911,319,3),'CA8E56')
    for i in range(3):
        print_tile(p,(3,4,2)[i],(i-1)*294,[4,-5,2][i],16,255,[.042,0,-.049][i])
    for s in (-1,1):
        print_face(p,24,(s*434,0,19),49,49)
        p.draw('Inside edge',(0,161*s,12),(915,6,7),MAPLE)
    p=mount(m,'Science prints',1600,584,0,-pi/2)
    for s in [-1,1]:
        print_tile(p,1 if s<0 else 5,s*530,0,3,272,s*.019)
    # A cut-paper pennant string across the back wall, both ends nailed down.
    p=mount(m,'Fair pennants',0,803,1300,pi)
    def point(i):
        return V([(i-12)*119,-65*sin(pi*(i%12)/12),26])
    for i in (0,12,24):
        p.bar('Wall hook',point(i)-V([0,0,26]),point(i),10,STEEL,round=True)
        p.ball('Brass button',point(i)+(0,0,4),7,GOLD,metal=True)
    for i in range(24):
        a,b=point(i),point(i+1)
        p.bar('Cord',a,b,3.5,EDGE,round=True)
        axes=roll(atan2((b-a)[1],119))
        if i in (5,18):
            print_face(p,23,(a+b)*.5+(0,-19,2),87,62,roll(-.24))
            continue
        p.draw('Fold',(a+b)*.5+(0,-3,1),(74,7,3),DYES[i%6],axes)
        for s in [-1,1]:
            # Two paper triangles share a vertical seam from cord to point.
            mat=axes@V([[0,s,0],[0,0,1],[s,0,0]])
            p.draw('Bunting',(a+b)*.5+axes@V([s*18,-29,0]),(2,36,58),
                   DYES[i%6] if s==1 else ['AF281A','0A7261','EE920B','265397','662E91','517926'][i%6],mat,3)
    gardens(m)
