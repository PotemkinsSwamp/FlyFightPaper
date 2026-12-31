"""Rehearse release 2520 against the pre-upgrade local ThreeMaps export, in memory.

No Studio or cloud writes. After importing into Studio, run the hangar mesh
check below in local Edit, then save and run the published parity check.
"""
import json
import re
import subprocess
from pathlib import Path

from mirror import REPO, digest, inspect_place, key, source, clean
from parity import short
from sync_beta import BASE, archive, journal_sources
from town_sync import replace

PIN = '9c2e771d69feac523ea384bd81bf3454011ada4a'
HERE = Path(__file__).resolve().parent
REMOVED = {'client/WhatNext', 'client/InView', 'server/VoteRings'}


def resolve(raw):
    prior = {short(path):s.text for path,s in inspect_place(raw)[0].items()}
    assert len(prior)==418 and REMOVED <= prior.keys()
    public = archive(PIN)
    roots = {short(key(path)):key(path) for path in public}
    current = {short(key(path)):text for path,text in public.items()}
    result = {k:s for k,s in prior.items() if k not in REMOVED}
    result.update(current)
    # Half-open line ranges from the checked source. Unchanged lines always
    # come from one of the two inputs. Refuse even a one-line shift.
    for name,row in json.loads((HERE/'release_merge.json').read_bytes()).items():
        s = {'prior':prior,'published':current}[row['start']][name]
        assert digest(s)==row['source'],name
        lines = s.split('\n')
        for start,end,insert in reversed(row['edits']):
            lines[start:end] = insert
        result[name] = '\n'.join(lines)
        assert digest(result[name])==row['result'],name
    result.update(journal_sources())
    for name in ('trial/Progress','trial/Checks','trial/Ladder','trial/FlightEconomy','trial/Samples','client/Ceremony'):
        result[name] = clean((HERE.parent/(name.split('/')[-1]+'.luau')).read_text(encoding='utf8'))
    assert all(result[k]==s for k,s in current.items() if k.startswith('tests/'))
    assert len(result)==467
    return result,roots


def geometry(raw):
    def ids(pin,file):
        data=subprocess.check_output(['git','-C',str(REPO),'show',pin+':assets/models/'+file+'.rbxmx'])
        return re.findall(rb'rbxassetid://(\d+)',data)
    def changed(file):
        old,new=ids(BASE,file),ids(PIN,file)
        assert len(old)==len(new)
        return [(i,j) for i,j in zip(old,new) if i!=j]
    from town_sync import item_end
    from xml.etree import ElementTree as ET
    def planes(pin):
        file=subprocess.check_output(['git','-C',str(REPO),'show',pin+':assets/models/planes/pieces.rbxmx'])
        parts={}
        for parent in ET.fromstring(file).iter('Item'):
          for part in parent.findall('Item'):
            if part.get('class')=='MeshPart':
                name=part.find('./Properties/string[@name="Name"]').text.encode()
                mesh=part.find('./Properties/Content[@name="MeshId"]/url').text.split('//')[-1].encode()
                parts[parent.find('./Properties/string[@name="Name"]').text.encode(),name]=mesh
        assert len(parts)==162
        return parts
    start=raw.rindex(b'<Item ',0,raw.index(b'Name">AircraftPieces<'))
    end=item_end(raw,start+1)
    old,new=planes(BASE),planes(PIN)
    edits=[]
    seen=set()
    for part in re.finditer(rb'<Item class="MeshPart"[^>]*>\s*<Properties>.*?</Properties>',raw[start:end],re.S):
        name=re.search(rb'<string name="Name">([^<]+)',part[0])[1]
        mesh=re.search(rb'<Content name="MeshContent">\s*<uri>rbxassetid://(\d+)',part[0])
        n=start+part.start()
        parent=max(raw.rfind(b'<Item class="Model"',start,n),raw.rfind(b'<Item class="Folder"',start,n))
        name=(re.search(rb'<string name="Name">([^<]+)',raw[parent:n])[1],name)
        if name not in old:
            name,=[k for k in old if k[1]==name[1] and old[k]==mesh[1]]
        assert mesh[1]==old[name],name
        seen.add(name)
        if old[name]!=new[name]:
            n=start+part.start()
            edits.append((n+mesh.start(1),n+mesh.end(1),new[name]))
    assert seen==new.keys()
    update=dict(changed('city-toys-v4'))
    for hit in re.finditer(rb'<Content name="MeshContent">\s*<uri>rbxassetid://(\d+)',raw):
        if hit[1] in update:edits.append((hit.start(1),hit.end(1),update[hit[1]]))
    hangars=0
    for hit in re.finditer(b'<string name="Name">desk-hangar</string>',raw):
        i=raw.rindex(b'<Item class="MeshPart"',0,hit.start())
        j=raw.index(b'</Properties>',hit.end())
        block=raw[i:j]
        assert b'102230430781817' in block
        for field in [b'CanCollide',b'CanQuery']:
            block=block.replace(b'<bool name="'+field+b'">false',b'<bool name="'+field+b'">true')
        if b'CollisionFidelity' not in block:
            block+=b'<token name="CollisionFidelity">3</token>'
        edits.append((i,j,block));hangars+=1
    assert hangars==32
    raw=replace(raw,edits)
    return raw.replace(b'<bool name="EnableDefaultVoice">false',b'<bool name="EnableDefaultVoice">true')

def build(raw):
    o,roots=resolve(raw)
    scripts,folders=inspect_place(raw)
    entries={short(path):s for path,s in scripts.items()}
    edits=[]
    for k,entry in entries.items():
        if k not in o:
            assert k in REMOVED
            end=raw.index(b'</Item>',entry.end)+7
            assert b'<Item ' not in raw[entry.end:end]
            edits.append((entry.item,end,b''))
        elif entry.text!=o[k]:edits.append((*entry.span,source(o[k])))
    for k in sorted(o.keys()-entries.keys()):
        name=k.rsplit('/',1)[1]
        path=roots[k]
        parent=path.rsplit('/',1)[0]
        assert path not in scripts
        at=min(entry.item for dest,entry in scripts.items() if dest.rsplit('/',1)[0]==parent)
        tag=f'<Item class="ModuleScript" referent="Release_{k.replace("/","_")}"><Properties><string name="Name">{name}</string>'
        edits.append((at,at,tag.encode()+source(o[k])+b'</Properties></Item>'))
    return geometry(replace(raw,edits))

# Studio generates the actual collision hulls. Merely changing the XML enum
# leaves cached box collision inside the doorways.
HANGARS = """
assert(game.PlaceId==0 and game:GetService("RunService"):IsEdit())
local group={} local id="rbxassetid://102230430781817"
for _,p in game:GetDescendants() do if p.Name=='desk-hangar' and p:IsA('MeshPart') then assert(p.MeshId==id) table.insert(group,p) end end
assert(#group==32)
local sample=game:GetService('AssetService'):CreateMeshPartAsync(Content.fromUri(id),{CollisionFidelity=Enum.CollisionFidelity.PreciseConvexDecomposition})
for _,p in group do local c,s=p.CFrame,p.Size p:ApplyMesh(sample) p.Size=s p.CFrame=c assert(p.CollisionFidelity==Enum.CollisionFidelity.PreciseConvexDecomposition and p.CanCollide and p.CanQuery) end
sample:Destroy()
 return {fixed=#group,muted=workspace:GetAttribute("DevMute")}
"""
