"""Measured from volcano-v2. Azimuth zero is the front (+Z in GLB, +X here)."""
from parts import *

# Medians from horizontal cuts, in studs at a base diameter of 350.
H=[0,8,25,55,76,95,125,155,180,210,245,280,295,305]
R=[174,174,170.5,161.3,155.4,149,138,126,115,101,85,69,64,61]
UP=V([0.,1.,0.])
def point(a,y,off=0):
    t=math.radians(a)
    r=np.interp(y,H,R)+off
    return V([math.cos(t)*r,108+y,-math.sin(t)*r])

def frame(a,y):
    t=math.radians(a)
    tangent=V([-math.sin(t),0.,-math.cos(t)])
    up=point(a,y+5)-point(a,y-5)
    up/=np.linalg.norm(up)
    return np.column_stack([tangent,up,np.cross(tangent,up)])

def angle(t):
    c,s=math.cos(t),math.sin(t)
    return V([[c,-s,0],[s,c,0],[0,0,1]])

def cardboard(m):
    m.group('Volcano')
    m.cyl('Display base',0,108,0,175,7,'925335')
    for y in (108,114):
        m.cyl('Kraft skin',0,y,0,176,1.3,'D4914D')
    # Folded kraft edge, like the Tripo base. Long line of alternating flutes.
    for j in range(180):
        m.beam('Fluting',point(j*2,1+5*(j%2),1.5),point(j*2+2,6-5*(j%2),1.5),
               1.65,1.6,'E8AC6C',solid=False)
    # Staggered brown panels follow the bent profile instead of a stack of discs.
    tones=['A95328','A75229','B96935','974922','99502B','AC552C','B86639','8F4826']
    for j,(bottom,top) in enumerate(zip([7,48,94,134,172,210,247],[48,94,134,172,210,247,289])):
        for i in range(36):
            a=i*10+(0 if j<2 else 4*(j%2))
            if j<2 and min(a%180,180-a%180)<15:continue
            y=(bottom+top)*.5
            depth=10
            h=np.linalg.norm(point(a,top)-point(a,bottom))+3
            w=np.interp(bottom,H,R)*.179+1
            m.part('Painted paper',point(a,y,-depth*.5),(w,h,depth),tones[(i*7+j*3+(i//5))%8],frame(a,y))
    for s in [-1,1]:
        # The Tripo walls close in around an 80-stud wide portal. Keep both
        # entrances open even under the paper surround.
        m.part('Tunnel liner',(0,137,42*s),(332,46,5),'874521')
        for i in range(9):
            t=(i+.5)*math.pi/18
            q=V([0.,math.sin(t),s*math.cos(t)])
            rot=np.column_stack([V([1.,0.,0.]),q,np.cross([1.,0.,0.],q)])
            m.part('Arched liner',V([0,158,0])+q*42,(2*(166-16*math.sin(t)),5,8.3),'874321',rot)
        # Fill the cheeks above the arch while leaving the east-west lane open.
        for k in range(6):
            z=4+k*7
            bottom=158+math.sqrt(max(0,40**2-max(0,z-3.5)**2))
            m.part('Arch backing',(0,(bottom+210)/2,s*z),
                   (292,210-bottom,7.4),'98502D')
        for side in [-1,1]:
            m.part('Portal post',(s*161,137,46*side),(14,46,13),'AD632E')
        for j in range(15):
            t=(j+.5)*math.pi/15
            n=V([0,math.sin(t),math.cos(t)])
            rot=np.column_stack([V([1.,0.,0.]),n,np.cross([1.,0.,0.],n)])
            m.part('Folded arch',V([s*(159-12*math.sin(t)),158,0])+n*46,(14,14,11),
                   ['BE7440','AB6431','B66329'][j%3],rot,solid=False)
    m.cyl('Deep crater',0,349,0,66,4,'571D1B')
    m.cyl('Lava pool',0,353,0,51,1,'D93814')

# Torn newspaper locations and directions read from the light paper bands of
# the base-color map. Each is a short strip, never a continuous painted stripe.
PATCHES=[
 (48,27,38,18,.4),(76,28,48,24,-.65),(109,22,49,24,.55),(147,25,47,25,.08),
 (216,32,44,23,-.65),(258,23,34,17,.42),(327,27,42,20,.78),
 (26,74,42,20,-.32),(54,83,42,21,.9),(74,78,56,23,-.3),(125,61,41,19,.36),
 (145,88,35,23,-.45),(210,63,36,27,-.55),(231,70,58,20,-.5),
 (246,54,41,21,-.33),(286,65,42,24,.89),(313,61,46,26,.1),
 (338,85,40,20,.42),(33,108,32,17,-.35),(199,94,36,16,-.8),
 (4,107,35,15,-.15),(355,106,34,16,.32),(176,108,46,19,.1),
 (90,123,46,17,-.5),(109,141,44,19,.44),(145,152,41,25,.47),
 (222,114,36,19,.76),(277,143,47,21,-.23),(317,144,56,21,.39),
 (21,176,43,16,-.47),(351,199,40,18,.54),(111,186,41,20,-.65),
 (161,222,44,23,.6),(213,201,45,18,-.69),(269,177,56,17,.79),(340,225,41,15,.4)]

def scraps(m):
    for j,(a,y,w,h,t) in enumerate(PATCHES):
        rot=frame(a,y)@angle(t)
        p=point(a,y,1.8)
        paper=['D7A67B','CD9268','E4BB92','D59975'][j%4]
        m.part('Newspaper',p,(w,h,1.6),paper,rot,solid=False)
        # Separate torn ends and ink, using short marks with broken margins.
        for sign in [-1,1]:
            m.part('Torn end',p+rot@V([sign*w*.51,-.08*h,0]),(w*.19,h*.84,1.7),paper,
                   rot@angle(.21*sign),solid=False)
            for k in range(3):
                m.part('Fray',p+rot@V([w*(k-1)*.29,sign*h*.49,-.35]),
                       (w*.37,h*(.2+.16*((j+k)%3)),1.6),paper,
                       rot@angle(sign*(.18-.12*k)),solid=False)
        for k in range(3):
            for offset in [-.21,.2]:
                m.part('Faded type',p+rot@V([offset*w,(k-1)*h*.22,.88]),
                       (w*(.36 if (k+j)%3 else .26),.6,.25),'B48260',rot,solid=False)

# (height, azimuth, radius). Follow the actual splits and drips found on the
# red channel at the measured cross sections. Front fork and rear fork differ.
FLOWS=[
 [(288,7,18),(255,10,16),(223,9,17),(204,11,18),(177,13,16),(150,9,12),(127,14,8),(109,15,9)],
 [(204,11,13),(183,4,9),(151,5,9)],[(213,15,11),(193,21,7),(181,22,8)],
 [(290,32,16),(248,31,13),(226,38,11),(207,39,9)],
 [(234,40,10),(216,46,8),(205,52,9),(183,54,11),(160,52,9)],
 [(285,64,16),(248,57,12),(220,59,8),(201,58,11),(179,62,12),(140,64,9),(94,65,9)],
 [(282,82,14),(252,80,13),(224,83,12),(194,86,9),(132,89,7)],
 [(280,106,14),(249,102,13),(212,106,8),(190,104,10),(161,105,7)],
 [(283,127,15),(248,124,11),(224,124,10),(200,129,8),(168,119,10),(133,122,9),(110,121,8)],
 [(286,147,14),(265,144,12),(245,140,10)],
 [(285,180,24),(254,183,25),(230,186,19),(216,186,17)],
 [(226,183,16),(204,176,13),(180,173,12),(161,171,13)],
 [(229,188,16),(209,196,11),(178,204,11),(158,206,10),(139,211,9),(109,210,11)],
 [(183,202,9),(173,197,7),(163,196,8)],
 [(280,222,15),(251,226,12),(229,225,10)],
 [(288,248,15),(247,245,10),(217,249,10),(182,250,10),(144,251,9),(117,257,9),(91,260,7)],
 [(258,238,13),(235,240,8),(220,240,7)],
 [(285,294,14),(246,295,13),(227,293,14),(202,299,16),(175,290,12),(145,288,9),(114,289,8)],
 [(214,298,12),(204,307,12),(182,308,11),(148,310,8),(109,311,10)],
 [(204,294,10),(201,283,9),(191,270,8),(173,269,8)],
 [(286,336,14),(249,331,12),(224,326,9),(211,331,8),(178,332,10)],
 [(277,352,11),(241,353,8),(230,352,7)]]

def volcano(m):
    cardboard(m)
    scraps(m)
    up=V([0.,1.,0.])
    for j in range(36):
        t=j*10
        offset=4*math.cos(math.radians(t*2))+2*math.sin(math.radians(t*7))
        p=point(t,288+offset,1)
        m.part('Crater lip',p,(37,22,22),['F7480F','EF3709','EC3008'][j%3],
               yaw(math.radians(t)),shape=0)
        m.part('Hot rim',p+up*10,(29,14,17),['FF7112','FF5C0D','FF8018'][j%3],
               yaw(math.radians(t)),shape=0,solid=False)
        m.part('Crater lining',point(t,267,-22),(11,53,7),'863225',frame(t,267),solid=False)
    for flow in FLOWS:
        last=None
        for j,(h,t,r) in enumerate(flow):
            p=point(t,h,r*.38+1)
            m.sphere('Lava bead',p,r,'ED3710' if h>200 else 'D93111',solid=False)
            if j:
                v=p-last
                size=(np.linalg.norm(v)+1.45*max(r,prev),r+prev,r+prev)
                rot=basis(v)
                m.part('Molten ribbon',(last+p)/2,size,'EB350E',rot,shape=0,solid=False)
                edge=V([math.cos(math.radians(t)),0.,-math.sin(math.radians(t))])
                m.part('Hot center',(last+p)/2+edge*(r+prev)*.40,
                       (size[0]*.91,size[1]*.47,size[2]*.56),
                       'FF6713' if h>192 else 'FB490B',rot,shape=0,solid=False)
            last,prev=p,r

    # A reusable clinker, stored out of sight beneath the pool. All animation
    # and emission use the location of the actual crater in the exported map.
    from north import roll,pitch
    m.group('Eruption kit')
    c=V([0,330,0])
    m.part('Core',c,(23,23,23),'FF6D17',shape=0,solid=False,material=288)
    for i in range(8):
        rot=yaw(i*math.pi/2+(i//4)*.65)@pitch(.59 if i<4 else -.59)
        m.part('Basalt',c+rot[:,2]*9,(13,12,7),['472732','622D29','372333'][i%3],
               rot@roll(.23*i),solid=False)
    for s in (-1,1):
        m.part('Crust',c+V([0,s*10,0]),(11,6,13),'482336',yaw(s*.5),solid=False)
