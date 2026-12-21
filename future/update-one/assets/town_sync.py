"""Apply the measured town edits from First Fold only to the parked classroom."""
from pathlib import Path
import base64
import json
import math
import re
import struct

XYZ = ('X','Y','Z')
CF = (*XYZ, *(f'R{i}{j}' for i in range(3) for j in range(3)))
ITEM = re.compile(rb'<Item class="([^"]+)" referent="TOWN_[^"]+">\s*<Properties>')
NAME = re.compile(rb'<string name="Name">([^<]+)</string>')
FACE = 'ChalkboardCube.0053Part1'


def replace(raw,edits):
    pieces,cursor=[],0
    for a,b,data in sorted(edits):
        assert a>=cursor
        pieces.extend([raw[cursor:a],data])
        cursor=b
    return b''.join(pieces+[raw[cursor:]])


def item_end(raw,i):
    depth=1
    for token in re.compile(b'<Item |</Item>').finditer(raw,i):
        depth+=1 if token[0]==b'<Item ' else -1
        if depth==0:return token.end()
    raise ValueError(i)


def vec(keys,values):
    return ''.join(f'<{k}>{v}</{k}>' for k,v in zip(keys,values,strict=True))


def field(s,name,value):
    pattern=r'(<(\w+) name="'+name+r'">).*?(</\2>)'
    s,n=re.subn(pattern,lambda m:m[1]+value+m[3],s,flags=re.S)
    assert n==1,name
    return s


def fill(s,row):
    n,cf,size,material,opacity,shadow,color,solid,query,touch=row
    for k,v in [('CFrame',vec(CF,cf)),('size',vec(XYZ,size)),('Material',material),
                ('Transparency',opacity),('Color3uint8',color+0xff000000),('CastShadow',shadow),
                ('CanCollide',solid),('CanQuery',query),('CanTouch',touch)]:
        s=field(s,k,str(v).lower() if type(v)==bool else str(v))
    if n==FACE:
        # Preserve the model metadata and preload tag when adding the board.
        attr=re.search(r'<BinaryString name="AttributesSerialize"><!\[CDATA\[(.*?)\]\]>',s,re.S)
        data=base64.b64decode(attr[1])
        assert b'Scaled' not in data and b'ModelId' in data
        data=struct.pack('<I',int.from_bytes(data[:4],'little')+1)+data[4:]+struct.pack('<I6sBd',6,b'Scaled',6,1.5)
        s=field(s,'AttributesSerialize',base64.b64encode(data).decode())
        s,count=re.subn(r'<SharedString name="Tags">QlX4dnOau1Z3y/47qEGBEA==</SharedString>',
            '<BinaryString name="Tags">'+base64.b64encode(b'FlyFightPreload\0ChalkLeaderboard').decode()+'</BinaryString>',s)
        assert count==1
    return s


def added(row,index):
    props=''.join(f'<{tag} name="{name}"></{tag}>' for tag,name in [
        ('CoordinateFrame','CFrame'),('Vector3','size'),('token','Material'),
        ('float','Transparency'),('Color3uint8','Color3uint8'),('bool','CastShadow'),
        ('bool','CanCollide'),('bool','CanQuery'),('bool','CanTouch')])
    return (f'<Item class="Part" referent="BetaTown{index}"><Properties><string name="Name">{row[0]}</string>'
            '<bool name="Anchored">true</bool>'+fill(props,row)+'</Properties></Item>').encode()


def town(raw):
    if b'<string name="Name">ChalkboardTrayCollision</string>' in raw:
        assert b'<string name="Name">ChalkboardCollision</string>' in raw
        return raw
    data=json.loads(Path(__file__).with_name('town_delta.json').read_bytes())
    rows=data['update']+[[old,None] for old in data['remove']]
    names={a[0] for a,_ in rows}
    mesh={('rbxassetid://'+k+'<').encode() for k in data['neutral']}
    edits=[]
    copies={}
    seen=set()
    for m in ITEM.finditer(raw):
        i=m.end()
        j=raw.index(b'</Properties>',i)
        title=NAME.search(raw,i,j)
        if not title:continue
        n=title[1].decode()
        if n in ('ClassroomDecor','Arena'):copies[n]=j+len(b'</Properties>')
        tint=None
        if m[1]==b'MeshPart':
            asset=re.search(rb'<Content name="MeshContent">\s*<uri>([^<]+<)',raw[i:j])
            if asset and asset[1] in mesh:
                seen.add(asset[1])
                tint=0xffa3a2a5
        if not tint and n not in names:continue
        s=raw[i:j].decode()
        if n in names:
            frame=re.search(r'<CoordinateFrame name="CFrame">(.*?)</CoordinateFrame>',s,re.S)
            if not frame:continue
            pos=[float(re.search(f'<{k}>([^<]+)',frame[1])[1]) for k in XYZ]
            pick=next((idx for idx,((name,at),_) in enumerate(rows)
                       if n==name and math.dist(at,pos)<.006),None)
            if pick is not None:
                _,patch=rows.pop(pick)
                if not patch:
                    edits.append((m.start(),item_end(raw,j),b''))
                    continue
                s=fill(s,patch)
        if tint:s=field(s,'Color3uint8',str(tint))
        if raw[i:j]!=s.encode():edits.append((i,j,s.encode()))
    assert not rows,rows[:2]
    assert seen==mesh,mesh-seen
    for i,row in enumerate(data['add']):
        at=copies['Arena' if row[0].startswith('Chalkboard') else 'ClassroomDecor']
        edits.append((at,at,added(row,i)))
    # Each lamp owns its two matching colliders.
    deleted=[(a,b) for a,b,s in edits if not s]
    return replace(raw,[(a,b,s) for a,b,s in edits if not any(c<a and b<=d for c,d in deleted)])


def lab_board(raw):
    """Use the existing green slate and its exact footprint for the shared Back-face renderer."""
    name=b'<string name="Name">Blackboard</string>'
    assert raw.count(name)==1
    board=raw.index(name)
    end=item_end(raw,board)
    slate=raw.index(b'<string name="Name">Slate</string>',board,end)
    i=raw.rindex(b'<Item class="Part"',board,slate)
    j=raw.index(b'</Properties>',slate,end)
    stop=item_end(raw,slate)
    props=raw[i:j].decode()
    def values(prop,keys):
        body=re.search(r'<\w+ name="'+prop+r'">(.*?)</\w+>\s*(?=<\w+ name=)',props,re.S)[1]
        return tuple(float(re.search('<'+k+'>([^<]+)',body)[1]) for k in keys)
    cf=values('CFrame',CF)
    size=values('size',XYZ)
    assert cf[:3]==(-1588,455,0)
    back=(0,0,1,0,1,0,-1,0,0)
    tag=b'<BinaryString name="Tags">'+base64.b64encode(b'ChalkLeaderboard')+b'</BinaryString>'
    if tag in raw[i:j]:
        assert cf[3:]==back and size==(900,300,6) and b'<Item class="Decal"' not in raw[j:stop]
        return raw
    assert size==(6,300,900) and cf[3:]==(1,0,0,0,1,0,0,0,1)
    # Rotate local axes only. The wall, tray, chalk, clock and solid bounds stay put.
    props=field(props,'CFrame',vec(CF,(*cf[:3],*back)))
    props=field(props,'size',vec(XYZ,(900,300,6)))
    empty=b'<SharedString name="Tags">yuZpQdnvvUBOTYh1jqZ2cA==</SharedString>'
    assert raw.count(b'<SharedString md5="yuZpQdnvvUBOTYh1jqZ2cA=="></SharedString>')==1
    assert raw[i:j].count(empty)==1
    first=raw.index(b'<Item class="Decal"',j,stop)
    last=item_end(raw,raw.index(b'<Properties>',first,stop))
    assert b'rbxassetid://88815796760070' in raw[first:last] and raw[j:stop].count(b'<Item ')==1
    return replace(raw,[(i,j,props.encode().replace(empty,tag)),(first,last,b'')])
