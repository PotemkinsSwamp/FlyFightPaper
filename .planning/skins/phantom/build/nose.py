from review import *
import math
# Same projections as the Blender cameras, in the original render pixels.
def project(view,points):
 p=np.asarray(points)/1040
 if view=='rear':
  return np.c_[840+p[:,1]*1680/1.01,600+((p[:,0]-.5)*.60192-p[:,2]*.79856)*1680/1.01]
 cam=np.array([-.381135,-.532759,.619787]);d=cam-[.47,0,0];d/=np.linalg.norm(d)
 h=np.cross([0,0,1],d);h/=np.linalg.norm(h);v=np.cross(d,h);r=-.028292
 R=np.array([h*np.cos(r)+v*np.sin(r),v*np.cos(r)-h*np.sin(r),d])
 q=(p-cam)@R.T
 return q[:,:2]/-q[:,2:]*[2014.4,-2014.4]+[960,720]
def landmarks(view,rd):
 old=rd=='r01';x,y,z=(248,60,21) if old else (243,79,15)
 e,w,h=(133,21,17) if old else (139,26,18)
 q=project(view,[(0,0,0),(790,0,0),(x,y,z),(x,-y,z),(e,w,h),(e,-w,h),(496,452,0),(496,-452,0)])
 return np.array([q[0],q[1],q[2:4].mean(0),q[4:6].mean(0)]),np.linalg.norm(q[6]-q[7])
def measure(view,rd):
 n='concept-rear' if view=='rear' else 'hero'
 if rd=='drawing':
  if view=='rear':p=np.float64([(468,36),(468,510),(468,173),(468,134)]);span=904;a=ref
  else:p=np.float64([(98,715),(646,321),(325,494),(254,545)]);span=np.hypot(759,227);a=art
  pix=np.array(a);mask=(pix[:,:,0]<105)|(pix[:,:,2]<165)|(pix[:,:,1]>225)
 else:
  p,span=landmarks(view,rd);a=Image.open(D.parent/rd/(n+'.png')).convert('RGBA');mask=np.array(a)[:,:,3]>127
  b=Image.new('RGB',a.size,sky);b.paste(a,mask=a.getchannel('A'));a=b
 tip,end,root,eyes=p;u=end-tip;L=np.linalg.norm(u);u/=L;v=np.array([-u[1],u[0]])
 t=np.arange(-.16*span,.16*span,.25);q=eyes+t[:,None]*v
 x,y=np.rint(q).astype(int).T;hit=mask[y,x]
 # Allow the luminous eyes to interrupt the dark contour.
 ids=np.where(hit)[0];runs=np.split(ids,np.where(np.diff(ids)>22)[0]+1)
 lo,hi=q[min(runs,key=lambda g:np.min(abs(t[g])))][[0,-1]];w=np.linalg.norm(hi-lo)
 return a,p,lo,hi,100*((root-tip)@u)/L,100*w/span,span
if __name__=='__main__':
 for view in ['hero','rear']:
  for rd in ['drawing','r01','r02']:
   a,p,l,h,r,w,s=measure(view,rd);print(view,rd,p.astype(int).tolist(),l.astype(int),h.astype(int),round(r,1),round(w,1),round(s,1))

def boards():
 page=Image.new('RGB',(1920,1660),bg)
 label(page,44,38,'PHANTOM     /     NOSE MEASUREMENTS',44,(237,247,247))
 label(page,44,111,'Gold measures the tip to the wing root as a share of the fixed body. White measures width at the eyes as a share of wingspan.',25)
 data={}
 for row,view in enumerate(['hero','rear']):
  y=175+row*666
  label(page,42,y,'Main painting angle' if row==0 else 'Rear drawing angle',32)
  for col,rd in enumerate(['drawing','r01','r02']):
   a,p,l,h,r,w,span=measure(view,rd);x=42+col*620
   name=['Drawing D','Round 1','Round 2'][col]
   label(page,x,y+61,name,28,(242,249,248))
   tip,end,root,eyes=p
   # Consistent magnification within each row, normalized by apparent wingspan.
   scale=(1.09 if row==0 else 2.56)*600/span
   centre=(tip+root)*.5
   box=(centre[0]-300/scale,centre[1]-202/scale,centre[0]+300/scale,centre[1]+202/scale)
   a=a.transform((600,404),Image.Transform.EXTENT,box,Image.Resampling.BICUBIC,fillcolor=sky)
   d=ImageDraw.Draw(a)
   def pos(pt):return tuple(np.round((pt-centre)*scale+[300,202]).astype(int))
   for start,stop,c in [(tip,root,'#ffcd58'),(l,h,'white')]:
    u,v=pos(start),pos(stop)
    for color,width in [(bg,7),(c,3)]:d.line([u,v],fill=color,width=width)
    for xx,yy in [u,v]:d.ellipse((xx-6,yy-6,xx+6,yy+6),fill=c,outline=bg,width=2)
   page.paste(a,(x,y+108))
   label(page,x,y+536,f'Nose length     {r:.1f}% of body',26,'#ffcd58')
   label(page,x,y+579,f'Hood width     {w:.1f}% of span',26,'white')
   data[view+' '+rd]=dict(length_pct=round(r,2),width_pct=round(w,2),tip_end_root_eyes=p.tolist(),width_line=[l.tolist(),h.tolist()],span_px=round(span,2))
 label(page,44,1515,'The cloth hides the fixed body end in both drawings. I estimated that point and excluded the trailing strips and smoke.',24,(193,214,222))
 label(page,44,1557,'The rear drawing hides the eyes. I transferred their position from the main painting. Both drawing measurements are estimates.',24,(193,214,222))
 page.save(D/'nose-comparison.jpg',quality=96,subsampling=0)
 (D/'nose-measures.json').write_text(json.dumps(data,indent=2))
 # Use the same camera registration as the rear overlay, preserving the relative size of the tails.
 a=full('concept-rear');scale=1040*1.01/a.width
 box=(220,306,653,674)
 src=tuple((v-468)/scale+a.width/2 if i%2==0 else (v-36-520*.601815)/scale+a.height/2 for i,v in enumerate(box))
 tail=a.transform((866,736),Image.Transform.EXTENT,src,Image.Resampling.BICUBIC,fillcolor=sky)
 pair('Drawing D   /   torn cloth',ref.crop(box),'Round 2   /   tail strips',tail,900,756).save(D/'tail-comparison.jpg',quality=96,subsampling=0)
if __name__=='__main__':boards()
