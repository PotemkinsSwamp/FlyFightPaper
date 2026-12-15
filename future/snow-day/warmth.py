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

def install(doc,client,add,name):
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
    center_pickup(patch)
    trial=unique('Folder','Trial')
    heater(trial)
    for key in ['Frost','FrostBars','WarmAir','Icefall','IceDisplay','Blizzard','BlowingSnow','Powder','GiantPose','GiantSwat','GiantMotion']:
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
    death="function Lines.plan(how, killer)"
    patch("Lines",(death,'Lines.ways.pondGiant={"{v} got swatted by the snowman"}\n'+death))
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
    patch('RoundRuntime',(start,start+'\n Root:SetAttribute("SnowRound",workspace:GetServerTimeNow())'),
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
    patch('ChalkCloud',
          ('local ChalkCloud = {}','local Blizzard = require(Root.Trial.Blizzard)\nlocal ChalkCloud = {}'),
          (fog_old,'local fog = Blizzard.visibility(Lighting,atmosphere,clearFog,CHALK)'),
          ('if cloudy or tagsHidden then','local power = Blizzard.current()\n\t\tif cloudy or power > 0 or tagsHidden then'),
          ('not (cloudy and ChalkCloud.blocks(', 'not ((cloudy or power > 0) and ChalkCloud.blocks('),
          ('tagsHidden = cloudy','tagsHidden = cloudy or power > 0'),
          ('if within == inside then return end','fog(within,power)\n\t\tif within == inside then return end'),
          ('\n\t\tfog(inside)\n','\n'),
          ('return Rules.chalkBlocks(eraser,','return Blizzard.obscured(from,to) or Rules.chalkBlocks(eraser,'))
    patch('FlightHUD',
          ('local update, noteAt = 0, 0','local update, noteAt, previousNote = 0, 0, ""\n\tlocal Blizzard = require(Root.Trial.Blizzard)'),
          ('if not gui.Enabled then return end\n\t\t-- Outline other planes',"""local snowNews = Blizzard.notice()
		if inHangar and not watching and snowNews then
			status.Words.Text, status.ImageColor3 = snowNews, Color3.fromRGB(156,222,255)
			status.Visible = true
		end
		if not gui.Enabled then return end
		-- Outline other planes"""),
          ('if message ~= status.Words.Text then status.Words.Text, noteAt = message, os.clock() end',"""if message ~= previousNote then previousNote, noteAt = message, os.clock() end
		local showSnow = snowNews and (message == "" or os.clock()-noteAt > 1.5)
		local swat = (plane:GetAttribute("PondWarningUntil") or 0)>workspace:GetServerTimeNow() and state=="FLYING"
		status.Words.Text = if swat then "Dodge the mitten!" elseif showSnow then snowNews else message
		status.ImageColor3 = if swat then Color3.fromRGB(255,184,73) elseif showSnow then Color3.fromRGB(156,222,255) else Color3.fromRGB(255,215,80)"""),
          ('status.Visible = message ~= "" and (state ~= "FLYING" or os.clock() - noteAt < 4) and not lesson',
           'status.Visible = (swat or showSnow == true or (message ~= "" and (state ~= "FLYING" or os.clock() - noteAt < 4))) and not lesson'))
    script = add(client,'LocalScript','SnowHeaters')
    ET.SubElement(script.find('Properties'),'ProtectedString',name='Source').text = (
        'if game:GetService("RunService"):IsStudio() and game.PlaceId == 0 then\n'
        ' require(game.ReplicatedStorage:WaitForChild("FlyFightPaper"):WaitForChild("Trial"):WaitForChild("WarmAir"))()\nend')
