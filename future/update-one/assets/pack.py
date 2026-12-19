"""Pack the approved FlightTest meshes without regenerating their shapes."""
import struct
import json
from pathlib import Path
import numpy as np


def read_piece(raw):
    assert raw[:13]==b'version 2.00\n'
    header,stride,face,n,t=struct.unpack_from('<HBBII',raw,13)
    assert (header,stride,face)==(12,36,12)
    v=np.ndarray((n,8),'<f',raw,25,(36,4))
    faces=np.ndarray((t,3),'<u4',raw,25+36*n)
    return v[:,:3],v[:,3:6],v[:,6:8],None,faces


def read_snow(raw):
    n,t=struct.unpack_from('<HH',raw,12)
    offset=16+18*n
    vertices=np.ndarray((n,3),'<f',raw,16,(18,4))
    normals=np.ndarray((n,3),'i1',raw,28,(18,1))/127
    colors=np.ndarray((n,3),'u1',raw,31,(18,1))
    faces=np.ndarray((t,3),'<u2',raw,offset)
    return vertices,normals,None,colors,faces


def pack(out,pieces):
    doc=dict(asset={"version":"2.0"},scene=0,scenes=[dict(nodes=[])],
             nodes=[],meshes=[],accessors=[],bufferViews=[])
    data=bytearray()

    def stream(arr,typ='VEC3'):
        i=len(doc['accessors'])
        buf=np.ascontiguousarray(arr,'<u4' if typ=='SCALAR' else '<f')
        assert np.isfinite(buf).all()
        doc['bufferViews'].append(dict(buffer=0,byteOffset=len(data),byteLength=buf.nbytes))
        data.extend(buf.tobytes())
        doc['accessors'].append(dict(bufferView=i,componentType=5125 if typ=='SCALAR' else 5126,
                                     count=len(buf),type=typ,min=buf.min(axis=0).tolist(),max=buf.max(axis=0).tolist()))
        return i

    for name,(v,n,uv,c,f) in pieces.items():
        assert f.max()<len(v)
        # The Roblox GLB importer turns its local X and Z axes around.
        # The original clockwork parts already have this turn in their pose.
        if out.stem!='Clockwork':
            v=v*[-1,1,-1]
            n=n*[-1,1,-1]
        attrs=dict(POSITION=stream(v),NORMAL=stream(n/np.maximum(1e-6,np.linalg.norm(n,axis=1)[:,None])))
        if uv is not None:
            attrs['TEXCOORD_0']=stream(uv,'VEC2')
        if c is not None:
            attrs['COLOR_0']=stream(np.minimum(1,(c+.025)/255.0))
        ix=len(doc['nodes'])
        doc['scenes'][0]['nodes'].append(ix)
        doc['nodes'].append(dict(mesh=ix,name=name))
        doc['meshes'].append(dict(name=name,primitives=[dict(attributes=attrs,indices=stream(f.reshape(-1,1),'SCALAR'))]))
    doc['buffers']=[dict(byteLength=len(data))]
    header=json.dumps(doc,separators=(',',':')).encode('utf8')
    header+=b' '*(-len(header)%4)
    out.write_bytes(struct.pack('<4sIII4s',b'glTF',2,len(header)+len(data)+28,len(header),b'JSON')+
                    header+struct.pack('<I4s',len(data),b'BIN\0')+data)


if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument('folder',type=Path)
    parser.add_argument('place',type=Path)
    opt=parser.parse_args()
    here=Path(__file__).resolve().parent.parent
    for group,path in [('LooseThreads','loose-threads'),('Rex','wind-up-rex'),('Clockwork','snap-attack'),('Plush','cursed-plush'),
                       ('Paws','cursed-plush/paw'),('Ghost','cursed-plush/paw/ghost')]:
        pieces={p.stem:read_piece(p.read_bytes()) for p in sorted((here/path).glob('*.mesh'))}
        assert pieces
        pack(opt.folder/(group+'.glb'),pieces)
    folds={p.stem:read_piece(p.read_bytes()) for p in sorted((here/'fold-effects').glob('*/*.mesh'))}
    assert len(folds)==7
    pack(opt.folder/'PaperFinishes.glb',folds)
    import base64
    from xml.etree import ElementTree as ET
    def prop(v,k):return v.findtext('Properties/*[@name="'+k+'"]')
    def name(v):return prop(v,'Name')
    for _,obj in ET.iterparse(opt.place):
        if obj.get('class')=='LocalScript' and name(obj)=='SnowStudy':
            snow={}
            for v in obj.findall('Item'):
                q=name(v)
                chunks=sorted(v.findall('Item'),key=lambda s:int(name(s)[len(q):]))
                raw=base64.b64decode(''.join(prop(c,'Value') for c in chunks))
                snow[q]=read_snow(raw)
            assert len(snow)==44
            pack(opt.folder/'Winter.glb',snow)
            break
    else:raise ValueError('ThreeMaps SnowStudy not found')
