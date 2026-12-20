"""Build an inert native Roblox template for the local ThreeMaps binder."""
from math import sin, cos, pi, hypot
from collections import Counter
from pathlib import Path
import json
import numpy as np

def template():
    spec=json.loads(Path(__file__).with_name("map.json").read_text())
    parts=[]
    counts=Counter()
    unit=np.eye(3)
    def put(name,at,size,color,axes=unit,kind="Part",shape=1,metal=False):
        assert min(size)>.004 and abs(np.linalg.det(axes)-1)<1e-5, (name,size,axes)
        counts[name]+=1
        if name!="body":name+=str(counts[name])
        def fields(keys,values):
            return ''.join('<%s>%.8g</%s>'%(a,v,a) for a,v in zip(keys,values))
        frame=fields('XYZ',at)+fields(['R%d%d'%(i,j) for i in range(3) for j in range(3)],axes.flatten())
        parts.append(f'<Item class="{kind}" referent="CheckmatePart{len(parts)}"><Properties>'
            f'<string name="Name">{name}</string><CoordinateFrame name="CFrame">{frame}</CoordinateFrame>'
            f'<Vector3 name="size">{fields("XYZ",size)}</Vector3>'
            f'<Color3uint8 name="Color3uint8">{0xff000000+int(color,16)}</Color3uint8>'
            f'<token name="Material">{1088 if metal else 272}</token>'
            f'<float name="Reflectance">{.075 if metal else .02}</float>'
            '<bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
            '<bool name="CanTouch">false</bool><bool name="CanQuery">false</bool>'
            '<bool name="Massless">true</bool><token name="TopSurface">0</token><token name="BottomSurface">0</token>'
            +(f'<token name="shape">{shape}</token>' if kind=="Part" else '')+'</Properties></Item>')
    black,ebony,gold,light,deep,ivory,green,gem="19191c","343033","f2af32","ffda68","975012","ffe6b9","005638","00ad60"
    def turn(a):
        return np.array([[cos(a),0,sin(a)],[0,1,0],[-sin(a),0,cos(a)]])
    def strip(name,a,b,w,h,col,metal=True):
        x,y,z=a;u,v,s=b
        assert y==v
        put(name,((x+u)/2,y,(z+s)/2),(w,h,hypot(x-u,z-s)),col,turn(np.arctan2(u-x,s-z)),metal=metal)
    def triangle(name,pts,t,col,metal=False):
        # Split at the altitude onto the longest side, preserving right triangles.
        P=np.array(pts,dtype=float)
        i=max(range(3),key=lambda j:np.linalg.norm(P[j-1]-P[j-2]))
        a,b,c=P[i],P[i-1],P[i-2]
        foot=b+(c-b)*np.dot(a-b,c-b)/np.dot(c-b,c-b)
        h=np.linalg.norm(a-foot)
        if h<.006:return
        y=(a-foot)/h
        for end in (b,c):
            w=np.linalg.norm(foot-end)
            if w<.006:continue
            z=(foot-end)/w
            put(name,(a+end)/2,(t,h,w),col,np.column_stack((np.cross(y,z),y,z)),kind="WedgePart",metal=metal)
    def right(name,a,b,c,t,col,metal=False):
        # a = square corner. b and c sit on the legs.
        y=np.subtract(b,a);z=np.subtract(a,c)
        h,w=np.linalg.norm(y),np.linalg.norm(z)
        y=y/h;z=z/w
        put(name,np.add(b,c)/2,(t,h,w),col,np.column_stack((np.cross(y,z),y,z)),kind="WedgePart",metal=metal)
    # Small folded keel, flat seat on the centre ridge and a capped point.
    put('body',(0,-.545,9.655),(1.82,1.25,14.07),black)
    for d in (-1,1):
        # A folded bevel rolls the flat deck down to the gold side seams.
        right('Chamfer',(.909*d,.07,10.48),(1.232*d,.07,10.48),(.909*d,.098,10.48),12.4,'393433')
        put('Shoulder',(1.083*d,-.178,10.475),(.354,.5,12.45),'242125')
        right("Collar",(.91*d,-.178,4.25),(1.26*d,-.178,4.25),(.91*d,-.178,2.62),.5,'242125')
        right('Point',(0,-.265,2.66),(.91*d,-.265,2.66),(0,-.265,0),.69,gold,True)
        strip('Fold',(d*.028,.087,.14),(d*.028,.087,10.42),.05,.024,light if d==1 else deep)
        strip('Rail',(d*1.23,.08,4.25),(d*1.23,.08,16.76),.07,.038,gold)
        strip('Rail',(d*.90,.08,2.64),(d*1.23,.08,4.25),.07,.038,gold)
        for b in (-1,1):
            for name,w,l,mid,h,cl in [('Bezel',.66,1.89,.114,.07,gold),('Stone',.57,1.68,.19,.12,
                {(1,1):'005b37',(1,-1):'00aa5b',(-1,1):'008747',(-1,-1):'5fdb88'}[d,b])]:
                right(name,(0,mid,7.4),(d*w,mid,7.4),(0,mid,7.4+b*l),h,cl,name=='Bezel')
    # Checkerboard faces clipped against the leading edge. No transparent decals.
    tip=spec['starter']['wing_tip_x']; reach=tip-1.10
    slope=9.89/reach
    for d in (-1,1):
        def uv(x,s,h):return [d*(1.1+x),h-.12*x/reach,s]
        def face(name,a,b,c,h,t,col,metal=False):
            right(name,uv(*a,h),uv(*b,h),uv(*c,h),t,col,metal)
        face("Edge",(0,14.14),(reach,14.14),(0,4.25),-.108,.184,green)
        face("Board",(0,14.14),(reach,14.14),(0,4.25),-.014,.028,ivory)
        for i in range(5):
            for j in range(7):
                if (i+j)%2:continue
                a,b=1.45*i,min(1.45*(i+1),reach)
                s=14.14-1.45*j
                end=max(4.25,s-1.45)
                b=min(b,(s-4.25)/slope)
                if b<=a+.005:continue
                mid=max(a,min(b,(end-4.25)/slope))
                def tile(x,u,p,q):
                    if min(u-x,p-q)<.005:return
                    angle=-d*np.arctan(.12/reach)
                    rot=np.array([[cos(angle),-sin(angle),0],[sin(angle),cos(angle),0],[0,0,1]])
                    put("Check",uv((x+u)/2,(p+q)/2,-.002),((u-x)/cos(angle),.02,p-q),ebony,rot)
                tile(a,mid,s,end)
                top=4.25+b*slope
                tile(mid,b,s,top)
                if b-mid>.006:
                    face("Check",(mid,top),(b,top),(mid,4.25+mid*slope),-.002,.02,ebony)
        # Edges follow the same slight dihedral as the board.
        for a,b in [((0,4.25),(reach,14.14)),((0,14.14),(reach,14.14))]:
            A,B=np.array(uv(*a,-.012)),np.array(uv(*b,-.012))
            z=(B-A)/np.linalg.norm(B-A);u=np.cross([0,1,0],z);u/=np.linalg.norm(u)
            put("Band",(A+B)/2,(.057,.074,np.linalg.norm(B-A)),gold,np.column_stack([u,np.cross(z,u),z]),metal=True)
        face("Tip",(reach-.96,14.14),(reach,14.14),(reach-.96,13.22),-.086,.22,gold,True)
        # Two vertical swept rook fins. Each rail carries three teeth.
        put("Shelf",(1.26*d,-.19,15.25),(.58,.18,2.22),green)
        put("ShelfBand",(1.535*d,-.111,15.25),(.04,.04,2.22),gold,metal=True)
        def slab(name,x,t,y,h,front,back,sweep,col,metal=False):
            a=front+sweep
            put(name,(x*d,y+h/2,(a+back)/2),(t,h,back-a),col,metal=metal)
            right(name,(x*d,y,a),(x*d,y+h,a),(x*d,y,front),t,col,metal)
            right(name,(x*d,y+h,back),(x*d,y,back),(x*d,y+h,back+sweep),t,col,metal)
        slab("Fin",1.18,.16,-.12,1.10,13.26,16.10,.62,black)
        slab("Inlay",1.18,.165,.07,.78,13.58,16.03,.44,green)
        for z in [13.26,16.10]:
            put("Rim",(1.18*d,.43,z+.31),(.17,1.26,.054),gold, np.array([[1,0,0],[0,cos(.513),-sin(.513)],[0,sin(.513),cos(.513)]]),metal=True)
        put("Parapet",(1.18*d,.946,15.30),(.19,.072,2.84),gold,metal=True)
        for z in [14.28,15.30,16.32]:
            put("Tooth",(1.18*d,1.10,z),(.20,.28,.68),gold,metal=True)
    # The gold octagon has four cut corners. Black and gold turned layers share one pivot.
    put("Seat",(0,.14,11.27),(1.72,.12,.94),gold,metal=True)
    for d in [-1,1]:
        put("Seat",(0,.14,11.27+d*.68),(.86,.12,.43),gold,metal=True)
        for e in [-1,1]:
            right('Seat',(.43*e,.14,11.27+d*.47),(.86*e,.14,11.27+d*.47),(.43*e,.14,11.27+d*.90),.12,gold,True)
    def disk(name,y,r,h,col,metal=False):
        put(name,(0,y,11.27),(h,r*2,r*2),col,np.array([[0,-1,0],[1,0,0],[0,0,1]]),shape=2,metal=metal)
    for y,r,h,col in [(.245,.69,.09,black),(.32,.663,.07,gold),(.38,.60,.06,light),(.432,.533,.056,gold),
                     (.497,.48,.074,black),(.55,.435,.04,gold),(.606,.395,.075,black),(.687,.342,.09,black),
                     (.802,.29,.15,black),(.889,.378,.05,black),(.935,.48,.06,black),(.977,.448,.032,gold),
                     (1.015,.411,.045,black),(1.087,.348,.115,black),(1.175,.412,.085,black),(1.258,.475,.09,black),
                     (1.317,.519,.06,black),(1.37,.55,.06,gold)]:
        disk('Queen',y,r,h,col,col in [gold,light])
    for i in range(8):
        a=i*pi/4
        def radial(x,y,z):return np.array([0,y,11.27])+turn(a)@np.array([x,0,z])
        for d in [-1,1]:
            right('Queen',radial(0,1.39,.5),radial(.21*d,1.39,.5),radial(0,1.69,.5),.07,gold,True)
        put('Queen',radial(0,1.68,.5),(.12,)*3,light,shape=0,metal=True)
        put('Jewel',radial(0,1.46,.542),(.124,.129,.035),gem,turn(a)@np.array([[.8,-.6,0],[.6,.8,0],[0,0,1]]))
    for name,r,z,depth,col in [('Socket',.60,16.57,.46,gold),('Bore',.49,16.79,.045,black),('Core',.404,16.804,.032,green),('Jet',.285,16.813,.034,gem)]:
        put(name,(0,-.55,z),(depth,2*r,2*r),col,turn(-pi/2),shape=2,metal=name=='Socket')
    assert counts["Tooth"]==6 and counts["body"]==1
    return ''.join(parts)
