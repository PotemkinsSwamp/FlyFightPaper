"""Snow Day only. Patch the disposable XML tree in memory, never either source place."""
from pathlib import Path
import re
from heater import heater
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent

def sites():
    source = (HERE/'Frost.luau').read_text('utf8').split('Frost.radii')[0]
    places = re.findall(r'Vector3.new\((-?\d+), 94, (-?\d+)\)',source)
    assert len(set(places)) == len(places) == 4
    return [(int(x),int(z)) for x,z in places]

def install(doc,client,add,name,combined=False):
    def unique(kind,key):
        found = [it for it in doc.iter('Item') if it.get('class')==kind and name(it)==key]
        assert len(found)==1,(key,len(found))
        return found[0]
    def patch(key,*pairs,kind='ModuleScript'):
        field=unique(kind,key).find('Properties/*[@name="Source"]')
        for a,b in pairs:
            assert field.text.count(a)==1,(key,a)
            field.text=field.text.replace(a,b)
    from tape_roll import center_pickup
    center_pickup(lambda key,*pairs:patch('TownSettings' if combined else key,*pairs))
    trial=unique('Folder','Trial')
    heater(trial)
    for key in ['Frost','FrostBars','WarmAir','Icefall','IceDisplay','Blizzard','BlowingSnow','Powder','GiantPose','GiantContact','GiantSwat','GiantMotion','ColdDesk']:
        node = add(trial,'ModuleScript',key)
        ET.SubElement(node.find('Properties'),'ProtectedString',name='Source').text=(HERE/(key+'.luau')).read_text('utf8')
    server='local Root=RS:WaitForChild("FlyFightPaper")'
    tick='  p.model:SetAttribute("Protected",self:protected(p,now))'
    speed='*blown*CombatRules.spitballSpeed(spit))'
    patch('FlightService',
          (server,server+'\nlocal Frost=require(Root.Trial.Frost)\nlocal Icefall=require(Root.Trial.Icefall)\nlocal Swat=require(Root.Trial.GiantSwat)'),
          (' local train=Gameplay.world.monorail.enabled and MonorailRules.cars(now)',
           ' Icefall.step(self,dt,now,Root:GetAttribute("SnowRound"))\n Swat.step(self,dt,now,Root:GetAttribute("SnowRound"))\n local train=Gameplay.world.monorail.enabled and MonorailRules.cars(now)'),
          (tick,tick+'\n  if state~="FLYING" and p.snow then p.snow.last,p.snow.entry=nil,nil end'),
          (speed,speed[:-1]+'*Frost.step(p,dt,now,Root:GetAttribute("SnowRound"),boosting))'))
    # The same cosmetic hit notification as the class gerbil. No change to scoring.
    anchor='   local target,t=self:planeHit(shot,delta,now)'
    patch('CombatService',
          ('local Root=RS.FlyFightPaper','local Root=RS.FlyFightPaper\nlocal Pond=require(Root.Trial.GiantSwat)'),
          (anchor,anchor+'\n   Pond.react(self.flight,shot.position,delta,shot.radius,now,result,target and t or nil)'))
    death="function Lines.plan(how, killer)"
    patch("Lines",(death,'Lines.ways.pondBall={"{v} got snowballed"}\nLines.ways.pondBump={"{v} flew into the snowman"}\nLines.ways.pondGiant={"{v} got swatted by the snowman"}\n'+death))
    props='local props=require(script.Parent.PropsService).new(flight.room)'
    # Observe existing map impact notifications only in this rehearsal.
    patch('Bootstrap',(props,props+"""
local fallingIce=require(root.Trial.Icefall)
local forward=combat.emit
function combat:emit(event)
 forward(self,event)
 if event.kind=="end" and event.wall and event.position then
  fallingIce.disturb(flight,event.position)
 end
end"""),kind='Script')
    start='assert(self.engine:startRound(mode or "FFA"))'
    stop='self.flight:setSafe(true);self.combat.enabled=false;self.bots.enabled=false'
    snow_start='Root:SetAttribute("SnowRound",workspace:GetServerTimeNow())'
    if combined:
        snow_start='if workspace:GetAttribute("ActiveRoom")=="Snow" then '+snow_start+' end'
    patch('RoundRuntime',(start,start+'\n '+snow_start),
          (stop,stop+'\n Root:SetAttribute("SnowRound",nil)\n require(Root.Trial.GiantSwat).reset(self.flight)'))
    bars='local boostRow = bar(left, "Boost", 10, 178, 630)'
    update='boostRow.visible(boostMax > 0)'
    patch('FlightHUD',
          (bars,bars+'\n\tlocal snowBars = require(Root.Trial.FrostBars)(left, {healthRow, liftRow, boostRow}, PaperUI, UIArt)'),
          (update,update+'\n\t\tsnowBars(plane, Touch.active(), boostMax > 0)'))
    # The chalk cloud and the storm share one fog writer. Existing ScreenFit
    # placement keeps the countdown out of the score and objective slots.
    fog_old="""local function fog(on)
		if atmosphere then atmosphere.Parent = if on then nil else Lighting end
		Lighting.FogColor = if on then CHALK else clearFog.color
		Lighting.FogStart = if on then 40 else clearFog.start
		Lighting.FogEnd = if on then 380 else clearFog.finish
	end"""
    patch('TownCloud' if combined else 'ChalkCloud',
          ('local ChalkCloud = {}','local Blizzard = require(Root.Trial.Blizzard)\nlocal ChalkCloud = {}'),
          (fog_old,'local fog = Blizzard.visibility(Lighting,atmosphere,clearFog,CHALK)'),
          ('if cloudy or tagsHidden then','local power = Blizzard.current()\n\t\tif cloudy or power > 0 or tagsHidden then'),
          ('not (cloudy and ChalkCloud.blocks(', 'not ((cloudy or power > 0) and ChalkCloud.blocks('),
          ('tagsHidden = cloudy','tagsHidden = cloudy or power > 0'),
          ('if within == inside then return end','fog(within,power)\n\t\tif within == inside then return end'),
          ('\n\t\tfog(inside)\n','\n'),
          ('return Rules.chalkBlocks(eraser,','return Blizzard.obscured(from,to) or Rules.chalkBlocks(eraser,'))
    # Share the real seated animation layer. Keep all changes in this trial.
    patch("RoomLife",
          ('local Life = {}','local Cold = require(Root.Trial.ColdDesk)\nlocal Life = {}'),
          ('local f = k.fidget','Cold.schedule(k,now,on)\n\tlocal f = k.fidget'),
          ('local hunch = HUNCH * draw', '''local cold, shake, rub = Cold.pose(k,t,amount)
	local hunch = HUNCH * draw + rad(10)*cold + rad(1.6)*shake'''),
          ('local away = math.max(draw * (1 - 0.85 * glance), slump)',
           'local away = math.max(draw * (1 - 0.85 * glance), slump, cold*.8)'),
          ('0.03 * pump - 0.03 * slump','0.03 * pump - 0.03 * slump - .04*cold + .018*shake'),
          ('(1 - away), k.posture.roll)','(1 - away), k.posture.roll + rad(2.8)*shake)'),
          ('- rad(24) * slump,','- rad(24) * slump - rad(13)*cold + rad(2.2)*shake,'),
          ('driftRoll - sign * rad(7) * scratch','driftRoll - sign * rad(7) * scratch - rad(2.6)*shake'),
          ('0.09 * shrug - 0.04 * slump','0.09 * shrug - 0.04 * slump + .105*cold + .03*shake'),
          ('math.max(scratch, chin, pump, draw)','math.max(scratch, chin, pump, draw, cold)'),
          ('if scratch > 0 then', '''if cold > 0 then
		Cold.hands(k,t,torso,place,rub,shake)
	elseif scratch > 0 then'''))
    if combined:
        lab=add(trial,'ModuleScript','LabDesk')
        ET.SubElement(lab.find('Properties'),'ProtectedString',name='Source').text=(HERE.parent/'science-lab'/'LabDesk.luau').read_text('utf8')
        patch('RoomLife',
             ('local Cold = require(Root.Trial.ColdDesk)','local Cold = require(Root.Trial.ColdDesk)\nlocal Lab = require(Root.Trial.LabDesk)'),
             ('Cold.schedule(k,now,on)','Lab.schedule(k,now,on)\n\tCold.schedule(k,now,on)'),
             ('local hunch = HUNCH','local alarm, lookAt, tilt, crane, brace, shoulders = Lab.pose(f,t,amount)\n\tlocal hunch = HUNCH'),
             ('slump, cold*.8)','slump, cold*.8, alarm)'),
             ('k.posture.pitch + rad(2)','k.posture.pitch + tilt + rad(2)'),
             ('k.posture.yaw + yaw','k.posture.yaw + .29*lookAt + yaw'),
             ('turn("Head", 0, pitch','turn("Head", 0, crane + pitch'),
             ('yaw * 0.75 * (1 - away)','lookAt*.71 + yaw * 0.75 * (1 - away)'),
             ('+ .105*cold','+ shoulders + .105*cold'),
             ('pump, draw, cold)','pump, draw, cold, brace)'),
             ('if cold > 0 then','if brace > 0 then\n\t\tLab.hands(k,f,place,head,torso,size,t)\n\telseif cold > 0 then'))
    warning(trial,add)
    script = add(client,'LocalScript','SnowHeaters')
    ET.SubElement(script.find('Properties'),'ProtectedString',name='Source').text = (
        'if game:GetService("RunService"):IsStudio() and game.PlaceId == 0 then\n'
        ' require(game.ReplicatedStorage:WaitForChild("FlyFightPaper"):WaitForChild("Trial"):WaitForChild("WarmAir"))()\nend')

def warning(trial,add):
    # Use the lab's unfolding animation, fit logic and low memory fallback.
    # Swap the local paper and lettering in the disposable copy only.
    import base64
    from PIL import Image
    src=(HERE.parent/'science-lab'/'LabWarning.luau').read_text('utf8')
    for old,new in [
        ('A four-second classroom notice','A Snow Day classroom notice'),
        ('Eruption notice','Blizzard notice'),
        ('index%5','index%3'),('index/5','index/3'),
        ('"Paper",20','"Paper",3'),('"Spark",19','"Gust",1'),('"Crater",18','"Snowflake",0'),
        ('"Volcano",162,44,278,46,"VOLCANO"','"Storm",162,46,278,42,"BLIZZARD"'),
        ('156,84,290,48,"ERUPTING!"','156,88,290,42,"INCOMING!"'),
        ('474,42,74,100','479,54,64,78'),
        ('65,29,22','17,49,97'),('255,228,140','218,246,255'),('186,42,22','17,76,146'),
        ('arena:GetAttribute("LabStart")','arena:GetAttribute("SnowRound")'),
    ]:
        assert src.count(old)==1,old
        src=src.replace(old,new)
    node=add(trial,'ModuleScript','SnowNotice')
    ET.SubElement(node.find('Properties'),'ProtectedString',name='Source').text=src
    with Image.open(HERE/'StormNotice.png') as sheet:
        assert sheet.size==(612,408) and sheet.mode=='RGBA'
        data=base64.b64encode(sheet.tobytes()).decode('ascii')
    for i in range(0,len(data),48000):
        add(node,'StringValue','SnowInk'+str(i//48000+1),data[i:i+48000])
