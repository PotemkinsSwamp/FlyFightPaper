"""Review draft. Same card format as Pirate. Run from root with python -B."""
import json
from traced import HERE,SHEET,W,SPAN,np
root=HERE.parents[3]
crops=dict(top=[25,444,560,850],side=[25,180,560,332],front=[610,180,1060,332],
           back=[610,575,1060,710],bottom=[1090,444,1610,850],three_quarter=[1085,78,1645,432])
cams=dict(top=dict(at=[46,651],px=480),side=dict(at=[46,289],px=492),
          bottom=dict(at=[1115,651],px=480),front=dict(at=[836,309],px=480),
          back=dict(at=[836,683],px=480,right=[0,1,0],up=[0,0,1]))
# Orthographic least squares fit to nose, tip centres and rail ends.
from scipy.optimize import least_squares
def fit(obs):
    xyz=np.array([[0,0,0],[359,181*W,24],[359,-181*W,24],[480,22*W,47],[480,-22*W,47]])
    def axes(a,b):
        c,s=np.cos(a),np.sin(a)
        return np.array([[c,-s,0],[s*np.sin(b),c*np.sin(b),np.cos(b)]])
    def err(p):
        x,y,k,a,b=p
        return (xyz@axes(a,b).T*[k,-k]+[x,y]-obs).flatten()
    p=least_squares(err,[*obs[0],1,.85,.45]).x
    r,u=axes(*p[3:])
    return dict(at=p[:2].tolist(),px=p[2]*480,right=r.tolist(),up=u.tolist(),
                landmarks=obs,residual_px=err(p).reshape(-1,2).round(1).tolist())
cams['three_quarter']=fit([[1111,402],[1224,115],[1606,272],[1500,116],[1553,138]])
P=[]
mods={k:dict(pieces=[],views=v.split()) for k,v in {
 'hull':'top side bottom three_quarter','stripe':'top side front three_quarter',
 'wings':'top bottom front three_quarter','tail':'top side back three_quarter',
 'lights':'bottom back'}.items()}
def pair(x,y):return [[x,651-y],[x,651+y]]
def ends(dx,y):return [[836-dx,y],[836+dx,y]]
def add(group,name,parent,size,note,t=(),s=(),f=(),b=(),u=(),q=(),n=1,proposed=False):
    i=len(P)+1
    def marks(a):return [] if not a else list(a) if isinstance(a[0],list) else [list(a)]
    m=dict(zip(crops,map(marks,[t,s,f,b,u,q])))
    size=sorted(size,reverse=True)
    p=dict(id=i,name=name,parent=parent,kind='body' if not parent else 'plate',
           size=size,count=n,marks=m,note=note,count_in=[] if proposed else ['top'],
           fraction_of_length=[round(x/480,5) for x in size],proposal=proposed)
    if parent:p['of_parent']=round(size[0]/P[parent-1]['size'][0],4)
    p['unseen']={v:('Absent on sheet. Position proposed in proposal.png.' if proposed else
                    'Opposite face, edge-on or hidden by hull, wing or nearer step.') for v in crops if not m[v]}
    P.append(p)
    mods[group]['pieces'].append(i)
    return i
add('hull','Stepped navy hull',None,[426,78,70],'HULL widths and SIDE rises in traced.py. Keel level. Close the side gap. Drop deck after x419 to height 35.',
    (392,628),(254,277),(804,273),(836,658),(1320,662),(1351,236))
add('hull','Cyan nose cube',1,[26,15,14],'x46-72. Sink two into first stair.',(58,651),(58,289),(836,311),(),(1127,651),(1111,401))
for j,(a,z,w,y,q) in enumerate([(70,96,21,276,(1150,372)),(96,127,26,267,(1177,345)),
 (127,166,30,258,(1209,313)),(166,216,34,249,(1243,295)),(216,249,35,236,(1257,274)),
 (249,288,35,236,(1296,253)),(288,383,31,224,(1352,211))]):
    x=(a+z)//2
    add('stripe',('Lime' if j==5 else 'Cyan')+' tread '+str(j+1),1,[z-a,round(w*W),8],
        f'x{a}-{z}, top height {295-y}. Seat one pixel into hull. Carry colour down each exposed riser.',
        (x,651),(x,y+3),(836,[301,294,287,281,273,264,245][j]),q=q)
add('stripe','Lime deck square',1,[27,27,5],'Centre x411. Shallow solid inset, one proud.',(411,651),q=(1418,169))
wing=add('wings','Stepped wing',1,[178,111,32],'WING bands in traced.py. Navy sides, pink upper face and inner front block. Root sunk 2. Top height 48.',
 pair(372,73),(372,278),ends(136,266),ends(136,658),pair(1440,74),[[1259,155],[1502,247]],2)
add('wings','Hot pink end block',wing,[36,28,25],'TIP band, extend inward 3. Top flush.',
 pair(405,181),(484,276),ends(195,265),ends(195,654),pair(1474,181),[[1224,115],[1605,271]],2)
add('wings','Lime wing square',wing,[31,31,5],'Centre x350, offset 61 raw. Inset like deck square.',
 pair(350,61),(),ends(79,250),ends(79,637),(),[[1294,188],[1433,241]],2)
rail=add('tail','Low navy fin',1,[108,33,16],'Mirror at raw offset 22.5. x419-526. Foot height 31. Cyan tops at 54,70,54. Highest cap level with ridge.',
 pair(430,22),(503,234),ends(32,229),ends(32,614),pair(1579,22),[[1431,142],[1496,172]],2)
for j,(a,z,q) in enumerate([(419,450,[[1423,145],[1475,170]]),(450,473,[[1440,124],[1490,148]]),(473,526,[[1481,124],[1533,145]])]):
    x=(a+z)//2
    # Top sheet leaves out the first cyan pad. Mark its intended seat separately.
    add('tail','Cyan fin cap '+str(j+1),rail,[z-a,16,8],f'x{a}-{z}. Side profile sets steps. First pad restored from approved art.',
        pair(x,22),(x,[223,208,222][j]),ends(32,[221,207,222][j]) if j!=2 else (),
        ends(32,[617,596,617][j]) if j else (),(),q,2)
for colour,offset in [('Lime',-24),('Cyan',0),('Pink',24)]:
    add('lights',colour+' rear square',1,[15,15,5],f'Rear face x{478 if offset else 495}, height 18, offset {offset}. Seat one into wall. Static.',proposed=True)
add('lights','Lime belly squares',wing,[30,30,5],'Directly below upper squares. Recess four, expose one. Keep mount pads clear.',n=2,proposed=True)
for a,z,c in [(156,286,'Cyan'),(286,338,'Lime'),(338,467,'Cyan')]:
    add('lights',c+' belly strip '+str(a),1,[z-a,14,5],f'x{a}-{z}, centred, inset four into keel.',proposed=True)
exceptions=[
 dict(view='side',box=[307,244,505,266],governs='top',why='Gap under deck and wing running to tail contradict continuous hull and shorter wing. Join deck and stop wing at tip block.'),
 dict(view='side',box=[418,202,539,244],governs='approved design and height limit',why='Peak 20 above ridge. Lower both bases together. Keep rear overhang and high middle pixel.'),
 dict(view='top',box=[418,615,451,686],governs='approved design',why='First cyan pads missing. Side and angled art show three levels per rail.'),
 dict(view='front',box=[739,282,933,298],governs='bottom',why='Hanging blocks absent below wings in bottom drawing. Separate accessories stay off skin.'),
 dict(view='back',box=[739,669,933,686],governs='bottom',why='Same unexplained hanging blocks. No extra pods.')]
M=dict(sheet=SHEET.relative_to(root).as_posix(),out=HERE.relative_to(root).as_posix(),zoom=3,
       crops=crops,cameras=cams,design_fit=fit([[184,819],[442,110],[1549,458],[1139,144],[1256,192]]),
       modules=mods,pieces=P,exceptions=exceptions,questions=['Pending Alan. See review.jpg and notes.md.'],
       scale='480 long, %.2f wide. Multiply fractions by actual equipped length in studs.'%SPAN)
assert all(p['proposal'] or len(p['marks']['top'])==p['count'] for p in P)
assert sum(len(m['pieces']) for m in mods.values())==len(P)
(HERE/'piece-map.json').write_text(json.dumps(M,indent=1)+'\n')
print(len(P),sum(p['count'] for p in P),cams['three_quarter'],M['design_fit'])

