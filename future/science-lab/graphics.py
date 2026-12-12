"""Painted surfaces and low dry ice. Neither surface can stop a plane."""
from parts import item,prop,ET
from layout import WIDTH,DEPTH,FOG,MIST,EXPOSURE
import json

def decal(host,asset,face,tile=0,offset=(0,0)):
    obj=item(host,'Texture' if tile else 'Decal','Mist' if tile else 'Printed artwork')
    p=obj.find('Properties')
    prop(p,'token','Face',face)
    image=ET.SubElement(p,'Content',name='Texture')
    ET.SubElement(image,'url').text='rbxassetid://'+str(asset)
    if tile:
        for i,axis in enumerate('UV'):
            prop(p,'float','StudsPerTile'+axis,tile)
            prop(p,'float','OffsetStuds'+axis,offset[i]%tile)
        prop(p,'float','Transparency',.19 if tile==510 else .75 if tile==94 else .63)
    return obj

def dry_ice(m,ports):
    m.group('Dry ice')
    # Cut through the fog at every mouth, including the pipe below the table.
    # Divide the surface on the Z boundaries of the holes, then span X.
    openings=[(x,z,20 if i==5 else 27) for i,(x,z) in enumerate(ports)]
    cuts=sorted({-DEPTH/2,DEPTH/2,0}|{z+s*r for _,z,r in openings for s in [-1,1]})
    for lo,hi in zip(cuts,cuts[1:]):
        active=sorted((x-r,x+r) for x,z,r in openings if lo<z+r and hi>z-r)
        for left,right in zip([-WIDTH/2]+[b for a,b in active],[a for a,b in active]+[WIDTH/2]):
            bounds=[left]+([0] if left<0<right else [])+[right]
            for u,v in zip(bounds,bounds[1:]):
                for y,tile in [(FOG-4,510),(FOG,827)]:
                    # Solid-colour backing under the texture blocks distant silhouettes.
                    panel=m.part('Vapour',((u+v)/2,y-.1,(lo+hi)/2),(v-u,.2,hi-lo),
                                 'D1E6F1',alpha=0 if tile==510 else 1,solid=False)
                    decal(panel,MIST,1,tile,(u,lo))
                    if tile==510:decal(panel,MIST,4,tile,(u,-hi))
    # Store the actual center lines with the model so code and art cannot diverge.
    data={'top':FOG,'limit':EXPOSURE,'runs':[],'forks':m.forks}
    for a,b,f,g in m.paths:
        r=20 if min(a[1],b[1])>=71 and abs(a[2]-ports[5][1])<1 else 28
        data['runs'].append([*(round(float(t),3) for t in [*a,*b]),r])
    data['tubeTop']=max(max(s[1],s[4])+s[6] for s in data['runs'])
    config=item(m.parent,'StringValue','Airways')
    prop(config.find('Properties'),'string','Value',json.dumps(data,separators=(',',':')))
