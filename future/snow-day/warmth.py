"""Snow Day only. Patch the disposable XML tree in memory, never either source place."""
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent

def sites():
    source = (HERE/'Frost.luau').read_text('utf8').split('Frost.radii')[0]
    places = re.findall(r'Vector3.new\((-?\d+), 94, (-?\d+)\)',source)
    assert len(set(places)) == len(places) == 4
    return [(int(x),int(z)) for x,z in places]

def heater(parent):
    sys.path.insert(0,str(HERE.parent/'science-lab'))
    from parts import Parts
    m = Parts(parent)
    m.arena.find('Properties/string').text = 'RoomHeater'
    red,cream,ink,metal = 'DB3C25','FFF1CD','262337','4D4652'
    def block(n,pos,size,c):
        m.part(n,pos,size,c,solid=False)
    def rod(n,a,b,w,c):
        m.beam(n,a,b,w,w,c,round=True,solid=False)
    m.cyl('Base',0,.6,0,21,1.1,metal,solid=False)
    m.cyl('Pad',0,1.7,0,20.3,.35,cream,solid=False)
    for x in (-12,12):
        block('Feet',(x,3.1,0),(6,2.2,14),ink)
        block('Handle',(x,31,0),(2,9,2),metal)
    rod('Handle',(-13,35,0),(13,35,0),2.8,ink)
    rod('Grip',(-8,35,0),(8,35,0),3.2,red)
    block('Case',(0,16,0),(36,24,14),red)
    block('Trim',(0,16,0),(36.3,21,14.4),cream)
    for s in [-1,1]:
        z=s*8
        block('Firebox',(0,16,z),(32,18,1.9),ink)
        block('Reflector',(0,16,z*1.12),(29,15,.3),'522C32')
        for h in (10,14,18,22):
            rod('Filament',(-13.4,h,z*1.19),(13.4,h,z*1.19),1.25,'613734')
        for x in range(-14,15,4):
            rod('Grid',(x,7.2,z*1.29),(x,24.8,z*1.29),.58,metal)
        for y in (8,16,24):
            rod('Guard',(-15,y,z*1.31),(15,y,z*1.31),.7,metal)
        rod('Rivet',(s*17,16,0),(s*19,16,0),4.3,ink)
        rod('Hub',(s*19,16,0),(s*19.5,16,0),3,red)
    for x in (-7,7):
        m.cyl('Dial',x,28,0,2.7,1.9,ink,solid=False)
        block('Pointer',(x,30,1),(.7,.25,2),cream)
    m.cyl('Filament',0,28,0,1.6,.5,ink,solid=False)

def install(doc,client,add,name):
    def unique(kind,key):
        found = [it for it in doc.iter('Item') if it.get('class')==kind and name(it)==key]
        assert len(found)==1,(key,len(found))
        return found[0]
    def patch(key,*pairs):
        field=unique('ModuleScript',key).find('Properties/*[@name="Source"]')
        for a,b in pairs:
            assert field.text.count(a)==1,(key,a)
            field.text=field.text.replace(a,b)
    trial=unique('Folder','Trial')
    heater(trial)
    for key in ['Frost','FrostBars','WarmAir']:
        node = add(trial,'ModuleScript',key)
        ET.SubElement(node.find('Properties'),'ProtectedString',name='Source').text=(HERE/(key+'.luau')).read_text('utf8')
    server='local Root=RS:WaitForChild("FlyFightPaper")'
    tick='  p.model:SetAttribute("Protected",self:protected(p,now))'
    speed='*blown*CombatRules.spitballSpeed(spit))'
    patch('FlightService',
          (server,server+'\nlocal Frost=require(Root.Trial.Frost)'),
          (tick,tick+'\n  if state~="FLYING" and p.snow then p.snow.last,p.snow.entry=nil,nil end'),
          (speed,speed[:-1]+'*Frost.step(p,dt,now,Root:GetAttribute("SnowRound"),boosting))'))
    start='assert(self.engine:startRound(mode or "FFA"))'
    stop='self.flight:setSafe(true);self.combat.enabled=false;self.bots.enabled=false'
    patch('RoundRuntime',(start,start+'\n Root:SetAttribute("SnowRound",workspace:GetServerTimeNow())'),
          (stop,stop+'\n Root:SetAttribute("SnowRound",nil)'))
    bars='local boostRow = bar(left, "Boost", 10, 178, 630)'
    update='boostRow.visible(boostMax > 0)'
    patch('FlightHUD',
          (bars,bars+'\n\tlocal snowBars = require(Root.Trial.FrostBars)(left, {healthRow, liftRow, boostRow}, PaperUI, UIArt)'),
          (update,update+'\n\t\tsnowBars(plane, Touch.active(), boostMax > 0)'))
    script = add(client,'LocalScript','SnowHeaters')
    ET.SubElement(script.find('Properties'),'ProtectedString',name='Source').text = (
        'if game:GetService("RunService"):IsStudio() and game.PlaceId == 0 then\n'
        ' require(game.ReplicatedStorage:WaitForChild("FlyFightPaper"):WaitForChild("Trial"):WaitForChild("WarmAir"))()\nend')
