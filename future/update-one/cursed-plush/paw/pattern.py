from pathlib import Path
import json, numpy as np, sys
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parents[4]/'Vault'/'plush-tools'))
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor as col
from reportlab import rl_config
rl_config.useA85=0
ref=here.parent/'sewing-box/underwing/paw.png'
source=here.parent/'body.mesh'
q=json.loads((here.parent/'fit.json').read_text())['body']
b=source.read_bytes()
v=np.frombuffer(b[25:],dtype='<f4',count=int.from_bytes(b[17:21],'little')*9).reshape(-1,9)[:,:3].reshape(-1,3,3)+np.mean([q['min'],q['max']],axis=0)
def surface(x,z):
    hit=[]
    for a in v:
        if x<min(a[:,0]) or x>max(a[:,0]) or z<min(a[:,2]) or z>max(a[:,2]): continue
        try: weights=np.linalg.solve(np.array([a[:,0],a[:,2],[1]*3]),[x,z,1])
        except np.linalg.LinAlgError:continue
        if min(weights)>=-1e-6:hit.append(weights@a[:,1])
    return round(min(hit),5)
anchors=[[s*x,surface(s*x,z),z] for x,z in [(3.15,10.23),(5.24,11.95)] for s in [-1,1]]
parts=[
('Cuff',189,96,144,'Teal padded oval, sewn into wing. Two black crosses.'),
('Wrist',131,117,101,'Soft purple neck. Fold it forward below the fixed cuff.'),
('Palm',292,246,142,'Broad egg shape with four scallops. Plum fabric.'),
('Outer toes x2',80,114,92,'Short lobes. Tilt outward at the sides.'),
('Middle toes x2',92,132,103,'Longer lobes. Blunt, rounded, separate tips.'),
('Side pads x2',48,53,16,'Rose ovals, sitting low on the outer pair.'),
('Center pads x2',64,70,19,'Larger pink cushions. Leave a purple margin.'),
('Heart',146,116,27,'Two soft peaks. A round point. Only this pad lights.'),
('Back seam',14,210,4,'Curved dark join with short black thread bridges.')]
marks=[
[(260,239),(789,250),(1257,237)],
[(262,310),(789,302),(0,0)],
[(213,392),(775,338),(1370,415)],
[(165,457),(373,440),(600,408),(1168,365),(1375,357)],
[(221,487),(309,480),(673,410),(773,414),(1235,307),(1300,303)],
[(1182,365),(1360,357)],[(1235,306),(1303,302)],[(1269,423)],[(268,391)]]
outline=[[1270,381],[1231,370],[1200,389],[1198,422],[1219,453],[1270,489],[1321,454],[1342,421],[1340,388],[1308,370]]
spec=dict(anchors=anchors,studPerPixel=.96/292,starterOpenWidth=.88410431,scales=dict(light=.90,medium=1.0,heavy=1.10),parts=parts,points=marks,heart=outline)
(here/'dimensions.json').write_text(json.dumps(spec,indent=1)+'\n')
c=canvas.Canvas(str(here/'pattern.pdf'),pagesize=(1080,810))
ink='#25183C'
def box(x,y,w,h,fill):
    c.setFillColor(col(fill));c.roundRect(x,810-y-h,w,h,10,stroke=0,fill=1)
def txt(x,y,s,n=15,bold=False,color=ink):
    c.setFillColor(col(color));c.setFont('Helvetica-Bold' if bold else 'Helvetica',n);c.drawString(x,810-y,str(s))
def head(n,s):
    box(0,0,1080,810,'#F8F5FF')
    txt(34,34,'CURSED PLUSH    /    FLIGHTTEST                                        PATTERN     %02d    /    02'%n,13,True,'#654181')
    txt(32,78,s,33,True)
head(1,'A loose wrist, a quick flip and a bright palm')
c.saveState()
p=c.beginPath();p.rect(28,810-489,1024,380);c.clipPath(p,stroke=0)
c.drawImage(str(ref),28,810-85-1024*2/3,1024,1024*2/3)
c.restoreState()
for i,row in enumerate(marks):
    for x,y in row:
        if not x or (i in [3,4] and x>1000):continue
        X=28+x*2/3;Y=85+y*2/3
        c.setFillColor(col(ink));c.setStrokeColor(col('#FFFFFF'));c.circle(X,810-Y,9,fill=1,stroke=1)
        txt(X-3.4,Y+4,i+1,12,True,'#FFFFFF')
for j,a in enumerate(['01    Slack, back facing us','02    Wrist rolls forward','03    Toes up, heart forward']):txt(42+j*340,519,a,17,True)
txt(34,567,'Starter plane     /     1.00 stud hand reference',22,True)
for i,(k,s) in enumerate(spec['scales'].items()):
    x=32+342*i
    box(x,584,330,107,['#D9F3F6','#EADFFB','#FFDFEB'][i])
    txt(x+14,608,k.upper()+'    /    '+str(round(s*100))+'%',15,True)
    txt(x+14,635,'%.2f open    %.2f curled'%(s,s*.751933/.88410431),18,True)
    txt(x+14,665,['Pellet, Staple, Spitball, Rubber Band','Point Popper, Tack, Clip, Eraser','Pencil, Stubby Crayon'][i],14)
txt(34,726,'Mounts below use the 16.11 stud source wing, before the starter fit. Widths above use the fitted plane.',16,True)
txt(34,752,'Inner pair     3.15 out, 10.23 back, height -0.162.       Outer pair     5.24 out, 11.95 back, height -0.111.')
txt(34,777,'Scale all dimensions with the fitted plane. Two open heavy paws on one side leave 0.84 studs between their widths on the starter.')
c.showPage()
head(2,'Piece sizes and drawing decisions')
txt(34,111,'The raised paw sets the width at 292 pixels. Depth is an estimate from the middle pose. Dimensions are width x height x depth.',15)
for x,s in [(36,'PART'),(220,'DRAWING PX'),(390,'SOURCE / STUDS'),(594,'SURFACE AND SHAPE')]:txt(x,153,s,14,True)
for i,(name,w,h,d,note) in enumerate(parts):
    y=184+36*i
    if i%2==0:box(26,y-22,1026,33,'#E9E2F7')
    txt(36,y,f'{i+1}   {name}',14,True)
    txt(220,y,f'{w} x {h} x {d}',14)
    txt(390,y,' x '.join(f'{a*.96/292:.3f}' for a in (w,h,d)),14)
    txt(594,y,note,14)
txt(35,530,'Where the drawing changes between poses',21,True)
for j,line in enumerate([
'The wrist disappears in the raised pose. Keep the cuff fixed and fold the wrist behind the palm.',
'The middle view hides a toe and pad. Keep all four toes and four little pads in every pose. The back seam faces away when raised.',
'The three views give different cuff widths. Use the resting cuff throughout. Overlap the soft forms instead of adding their lengths.',
'The wing strip is a close-up. Use the real wing scale. The open heavy paw is 10% wider than the plain R15 hand on the starter.',
'The palm rolls through the space in front of the cuff. Let the pads clear the wing without stretching the cuff.',
'One flip per burst, a bright heart pulse per shot, then a soft fall. Keep the ordinary flight and collision shapes unchanged.'
]):
    txt(36,568+34*j,line,15)
txt(35,787,'Source    Approved paw study, 1536 x 1024. Sizes are design targets until tested in motion.',13,True,'#67477F')
c.save()
