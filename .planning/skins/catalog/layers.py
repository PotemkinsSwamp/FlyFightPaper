"""One-time separation of the original 2D paint into editable OpenRaster layers.
The saved composite drives both crops. Never overwrite an artist's changes.
"""
from catalog_data import *
import io,zipfile,xml.etree.ElementTree as ET
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt
def png(im):
 b=io.BytesIO();im.save(b,format='PNG');return b.getvalue()
def masks(k,r,g,b,x,y):
 if k=='bumblebee':return [('White wings', (b>100)&(r>150)),('Yellow paper',r>b+100)]
 if k=='mech':return [('Amber vents',(r>b+40)&(r>115)),('Blue plates',b>r+38),('Silver hardware',r>102)]
 if k=='pirate':return [('Canvas',b>105),('Brass fittings',(r>135)&(g>85)&(r>b+65)),('Wood grain',r>55)]
 if k=='rocket':return [('Blue glass',b>r+14),('Cream stripes',(g>135)&(b>120)),('Red panels',r>117)]
 if k=='pixel_invader':return [(name,(x//342==i%3)&(y//342==i//3)) for i,name in enumerate(['Cyan','Lime','Navy','Pink','Teal','Magenta'])]
 if k=='ufo':return [('Rear lens',(x>=512)&(x<768)&(y>=768)),('Silver plates',(y<256)&(x<768)),('Green glass',(x>=768)&(y>=768)),('Light channels',g>90)]
 if k=='crystal_jet':return [('Pink facets',(r>110)&(b>100)),('Cyan light',g>130),('Violet facets',r>54),('Sapphire facets',b>100)]
 return [('Spirit light',(g>r+55)&(g>b+40)),('Pale cloth',g>125),('Teal folds',g>62)]
def make(k):
 target=here/'layers'/(k+'.ora')
 if target.exists():return
 target.parent.mkdir(exist_ok=True)
 im=Image.open(folder(k)/'skin-color.png').convert('RGB')
 a=np.asarray(im).astype(int);y,x=np.indices(a.shape[:2])
 layers=[];taken=np.zeros(x.shape,bool)
 for name,mask in masks(k,*a.transpose(2,0,1),x,y):
  mask=mask&~taken
  if not mask.any():continue
  taken|=mask
  art=im.convert('RGBA');art.putalpha(Image.fromarray(mask.astype('uint8')*255))
  box=art.getbbox();layers.append((name,art.crop(box),box[0],box[1]))
 # Extend the base under removable motifs so hiding a layer exposes paper.
 nearest=distance_transform_edt(taken,return_distances=False,return_indices=True)
 layers.append(('Ground',Image.fromarray(a[tuple(nearest)].astype('uint8')).convert('RGBA'),0,0))
 doc=ET.Element('image',w=str(im.width),h=str(im.height),name=k,version='0.0.3')
 stack=ET.SubElement(doc,'stack')
 check=Image.new('RGBA',im.size)
 for _,art,left,top in reversed(layers):check.alpha_composite(art,(left,top))
 assert np.array_equal(np.asarray(check.convert('RGB')),a)
 with zipfile.ZipFile(target,'w') as z:
  z.writestr('mimetype','image/openraster')
  for i,(name,art,left,top) in enumerate(layers):
   src='data/layer%d.png'%i
   ET.SubElement(stack,'layer',name=name,src=src,x=str(left),y=str(top),opacity='1.0',visibility='visible')
   z.writestr(src,png(art))
  z.writestr('stack.xml',ET.tostring(doc))
  z.writestr('mergedimage.png',png(check))
  check.thumbnail((256,256));z.writestr('Thumbnails/thumbnail.png',png(check))
if __name__=='__main__':
 for k in rows:make(k)
