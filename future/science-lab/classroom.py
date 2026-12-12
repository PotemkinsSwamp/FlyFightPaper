"""Wall displays and a door. Local +Z always points into the classroom."""
from math import pi,sin,cos,atan2
from parts import V, yaw, prop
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
    p.draw('Door shadow',(0,313,3),(302,626,6),DARK,solid=True)
    p.draw('Painted door',(0,310,8),(290,616,8),'238684',solid=True)
    for s in [-1,1]:
        p.draw('Casing',(s*162,322,12),(24,644,24),EDGE,solid=True)
        p.draw('Casing bead',(s*162,322,25),(10,644,4),MAPLE)
        p.draw('Window rail',(s*91,444,16),(12,204,12),CREAM)
        p.draw('Window header',(0,444+s*103,16),(194,12,12),CREAM)
        p.draw('Panel bevel',(s*114,190,15),(6,195,6),'1A6767')
    p.draw('Safety glass',(0,444,14),(174,196,4),'73B4CC')
    p.draw('Hall light',(0,505,17),(158,14,2),'C9EFF9')
    p.draw('Hall horizon',(0,391,17),(170,84,1.8),'52859A')
    for x in [-51,-26]:p.draw('Reflection',(x,446,18),(10 if x==-51 else 4,148,1), 'C8EBEE',roll(-.36))
    p.draw('Lintel',(0,634,12),(360,27,24),EDGE,solid=True)
    p.draw('Cornice',(0,653,15),(372,12,30),MAPLE)
    for h in [88,290]:p.draw('Inset',(0,h,15),(235,6,6),'1A6767')
    for h in [80,285,568]:p.draw('Hinge',(145,h,17),(9,38,9),'C88C42',metal=True)
    p.draw('Lock plate',(-112,308,14),(29,80,6),STEEL,metal=True)
    p.bar('Spindle',(-112,325,15),(-112,325,39),14,DARK,round=True)
    p.bar('Lever',(-112,325,39),(-55,325,39),10,STEEL,round=True,metal=True)
    p.draw('Keyhole',(-112,292,18),(6,10,3),DARK)
    p.draw('Closer',(78,589,26),(84,27,27),STEEL,metal=True)
    p.bar('Link arm',(99,602,38),(51,633,47),5,DARK)
    p.bar('Link arm',(51,633,47),(10,633,20),5,DARK)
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
    for j,y in enumerate((151,247)):
        for k in range(10):
            x=(k-4.5)*32
            h=54+(k*17+j*11+z//20)%26
            if (k//3+j+(z>0))%3==0:continue
            p.draw('Book',(x,y+h/2,58),(30,h,74),DYES[(k+j*3)%6],solid=True)
            for v in (9,h-8):p.draw('Gilt',(x,y+v,96),(30,2,2),GOLD)
            p.draw('Catalog label',(x,y+h*.58,96),(21,17,2),CREAM)
            for v in (-3,2):p.draw('Type',(x,y+h*.58+v,97.3),(15,1.6,.8),DARK)
    for i in range(3):
        x=(i-1)*106
        p.draw('Storage tray',(x,374,55),(100,40,78),[BLUE,TEAL,RED][i],solid=True)
        p.draw('Lid',(x,397,55),(104,7,82),CREAM)
        p.draw('Label slot',(x,379,95),(42,14,3),DARK)
        p.draw('Card',(x,379,97),(34,9,1),CREAM)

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
    p=mount(m,'Science prints',1600,584,0,-pi/2)
    for s in [-1,1]:
        print_tile(p,1 if s<0 else 5,s*530,0,1,272,s*.019)
    # A cut-paper pennant string across the back wall, both ends nailed down.
    p=mount(m,'Fair pennants',0,748,1300,pi)
    def point(i):
        return V([(i-12)*119,-65*sin(pi*(i%12)/12),26])
    for i in (0,12,24):
        p.bar('Wall hook',point(i)-V([0,0,26]),point(i),10,STEEL,round=True)
    for i in range(24):
        a,b=point(i),point(i+1)
        p.bar('Cord',a,b,3.5,EDGE,round=True)
        axes=roll(atan2((b-a)[1],119))
        for s in [-1,1]:
            # Two paper triangles share a vertical seam from cord to point.
            mat=axes@V([[0,s,0],[0,0,1],[s,0,0]])
            p.draw('Bunting',(a+b)*.5+axes@V([s*18,-29,0]),(2,36,58),
                   DYES[i%6],mat,3)
    # Trailing classroom plants soften the tops of the glass cases.
    p=mount(m,'Shelf gardens',1600,418,0,-pi/2)
    for x in [-906,-101,98,911]:
        p.disc('Saucer',x,0,63,36,6,EDGE)
        p.disc('Ceramic',x,6,63,28,41,RED if x<0 else TEAL)
        p.disc('Rolled lip',x,40,63,33,10,MAPLE)
        p.disc('Earth',x,50,63,28,2,'583D32')
        for k in range(12):
            angle=k*2.4+x
            last=(x,51,63)
            col=['77A73C','418353','A4C53E','34704B'][k%4]
            for j in range(1,4):
                pt=(x+sin(angle)*j*19,51+sin(j*.8)*(68+k*5),63+cos(angle)*j*15)
                p.bar('Shoot',last,pt,2.6,col,round=True)
                p.draw('Leaf',pt,(24,39,12),col,roll(-sin(angle)*j*.47),0)
                last=pt
        for w in [-1,1]:
            last=(x,53,65)
            for k in range(8):
                pt=(x+w*(17+k*4)+sin(k*1.4)*6,55-max(0,k-2)*24,80+min(3,k)*18)
                p.bar('Ivy stem',last,pt,3,'457245',round=True)
                p.draw('Ivy leaf',pt,(20,24,9),'68A534' if k%2 else '539645',roll(.8*(-1)**k),0)
                last=pt
