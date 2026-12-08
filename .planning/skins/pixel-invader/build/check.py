"""Check the selected module against approved cards, including its supporting solids."""
from make_spec import *
import subprocess,contextlib,io
from collections import Counter
from PIL import ImageDraw
from traced import ART
rd=Path(sys.argv[1]).resolve()
spec=json.loads((rd/'spec.json').read_text())
# The sheet tool measures principal axes, including the diagonal of a swept wing.
# The approved plan sets its span to 152 and its root chord to 92.
sizes={1:[427,78,70],2:[24,15,13],3:[26,22,8],4:[31,28,9.6],5:[39,33,9.6],
 6:[50,37,9.6],7:[38,33,13.6],8:[39,38,8],9:[95,34,11.6],10:[27,27,4.65],
 11:[178,105,32],12:[26,25,23],13:[31,31,4.7],14:[107,32,16],15:[31,16,8],16:[23,16,8],17:[53,16,8],
 18:[15,15,5],19:[15,15,5],20:[15,15,5],21:[30,30,4.7],22:[130,14,4.7],23:[52,14,4.7],24:[129,14,4.7]}
# Revised vertical targets. The original station lengths and lower footprint remain fixed.
sizes.update({1:[425,78,48],2:[26,15,8],3:[26,14,4.5],4:[31,19,5.5],
 5:[39,23,6.5],6:[50,26,6.5],7:[33,28,8.5],8:[39,28,4],9:[95,28,11.5],
 10:[27,27,4.45],11:[178,105,17],12:[26,23,10],13:[31,31,4.45],
 14:[107,16,15],15:[31,16,3],16:[23,16,3],17:[53,16,3],18:[12,12,3],20:[12,12,3]})
sizes.update({1:[425,78,59],2:[26,15,10.5],3:[26,14,5.5],4:[31,19,7.5],
 5:[39,23,8],6:[50,26,8],7:[33,28,11],9:[95,28,11.5],11:[178,105,24.5],
 12:[26,23,17.44],14:[110,42,16]})
cards=[]
for p in mp['pieces']:
 i=p['id']
 if i not in spec['only']:continue
 card=dict(id=i,name=p['name'],kind=p['kind'],count=p['count'],size=sizes[i],parent=p['parent'])
 if i in (18,20):card['parent']=14
 if card['parent']:card['of_parent']=sizes[i][0]/sizes[card['parent']][0]
 cards.append(card)
f=rd/'cards.json';f.write_text(json.dumps(dict(length_px=480,pieces=cards),indent=1)+'\n')
assert Counter(p['map'] for p in spec['parts'])==Counter({p['id']:p['count'] for p in cards})
assert not sheet_tools.count_check(cards,spec['parts'])
m=np.load(rd/'mesh.npz');V,T=m['V'],m['T']
assert len(T)<=4000 and np.all((m['uv']>0)&(m['uv']<1))
assert all(Image.open(rd/('skin-'+k+'.png')).size==(1024,1024) for k in ('color','normal','glow'))
A,Bb,C=V[T].transpose(1,0,2)
assert np.all(np.linalg.norm(np.cross(Bb-A,C-A),axis=1)>1e-12)
shell=sheet_tools._shells(T,len(V))
assert len(set(shell))==len(spec['parts'])
for j in set(shell):
 t=T[shell[T[:,0]]==j];a,b,c=V[t].transpose(1,0,2)
 assert (a*np.cross(b,c)).sum()>0
 e=Counter((u,v) for tri in t for u,v in zip(tri,np.roll(tri,-1)))
 assert all(n==1 and e[v,u]==1 for (u,v),n in e.items())
buf=io.StringIO()
with contextlib.redirect_stdout(buf):errors=sheet_tools.numbers(f,rd/'mesh.npz')
result=buf.getvalue()+subprocess.check_output([sys.executable,'-B',str(B.parents[1]/'hot_rod/build/roblox_check.py'),str(rd)],text=True)
(rd/'checks.txt').write_text(result)
print(result.split('triangles ')[0],len(T))
assert not errors

