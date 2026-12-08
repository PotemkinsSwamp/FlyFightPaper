"""Audit source marks, wing trace and proposed clearances without building geometry."""
from traced import *
m=json.loads((HERE/'piece-map.json').read_text())
im=Image.open(SHEET).convert('RGB')
fg=mask(im)
assert sorted(i for g in m['modules'].values() for i in g['pieces'])==list(range(1,len(m['pieces'])+1))
for p in m['pieces']:
 assert min(p['size'])>0 and len(p['stud_size'])==3
 for v,marks in p['marks'].items():
  a,b,c,d=CROPS[v]
  for x,y in marks:assert a<=x<c and b<=y<d and fg[y,x],(p['name'],x,y)
 for v in p['count_in']:assert len(p['marks'][v])==p['count']
for base in [50,1112]:
 for k in [-1,1]:
  # Compare only exposed wing beyond the shoulder. Independent top and bottom, both sides.
  ref=fg[637+k*np.arange(46,199)[:,None],base+np.arange(480)]
  poly=Image.new('1',(480,199))
  ImageDraw.Draw(poly).polygon([(round(x),round(y)) for x,y in OUT],fill=1)
  trace=np.asarray(poly)[46:]
  score=(ref&trace).sum()/(ref|trace).sum()
  print(base,k,'raw wing overlap',round(score,4))
  assert score>.97
for o in SOCKETS:
 x,d,z,h=socket(o)
 # Clearance in projected elevation around a 26 diameter surround.
 # Actual chord-wise depth still needs the solid wing and socket cut checked together.
 for t in np.linspace(0,2*np.pi,361):
  y=(o+13*np.cos(t))/H;v=z+13*np.sin(t)
  assert sample(SECTION,y,2)*H<v<sample(SECTION,y)*H
 print('rim inside front envelope',o)
a=np.asarray(Image.open(ART).convert('RGB'))
for name,x,y in [('green',1150,522),('silver',1040,469),('wall',999,610),('lamp',981,557),('glass',664,439),('channel',840,316)]:
 print(name,np.median(a[y-4:y+5,x-4:x+5],axis=(0,1)).astype(int))
