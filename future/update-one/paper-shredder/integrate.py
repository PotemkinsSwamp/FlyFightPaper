"""Wire only the isolated ThreeMaps trial. Grant Paper Scraps through the matching career goal."""
from pathlib import Path
import re
here=Path(__file__).resolve().parent

def apply(raw):
    def splice(name,edit):
        nonlocal raw
        tag=f'<string name="Name">{name}</string>'.encode()
        hits=[m.start() for m in re.finditer(re.escape(tag),raw)]
        if name=="SkinShapes":
            hits=[i for i in hits if b'function SkinShapes.wear' in raw[raw.rindex(b'<Properties>',0,i):raw.index(b'</Properties>',i)]]
        assert len(hits)==1,name
        at=hits[0]
        start=raw.rindex(b'<Properties>',0,at)
        end=raw.index(b'</Properties>',at)
        m=re.search(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',raw[start:end],re.S)
        assert m,name
        code=m[1].decode().replace('\r','')
        source=edit(code).encode()
        assert b']]>' not in source
        if source!=m[1]: raw=raw[:start+m.start(1)]+source+raw[start+m.end(1):]

    def patch(name,marker,edits):
        def change(code):
            if marker in code: return code
            for anchor,replacement in edits:
                assert code.count(anchor)==1,(name,anchor,code.count(anchor))
                code=code.replace(anchor,replacement)
            assert marker in code
            return code
        splice(name,change)

    tag=b'<string name="Name">ShredderFlight</string>'
    if tag not in raw:
        pos=raw.index(b'</Properties>',raw.index(b'<string name="Name">Trial</string>'))+len(b'</Properties>')
        entry=b'<Item class="ModuleScript" referent="ApprovedShredderFlight"><Properties>'+tag+b'<ProtectedString name="Source"><![CDATA[]]></ProtectedString></Properties></Item>'
        raw=raw[:pos]+entry+raw[pos:]
    splice('ShredderFlight',lambda _: (here/'Flight.luau').read_text(encoding='utf8'))
    def fold(code):
        start='-- SHREDDER_BEGIN'
        end='-- SHREDDER_END'
        body=(here.parent/'fold-effects/CutToPieces.luau').read_text(encoding='utf8')
        section=start+'\nfactories.cut_to_pieces=function(props)\n'+body+'\nend\n'+end
        if start in code:
            return code[:code.index(start)]+section+code[code.index(end)+len(end):]
        pos=code.index('local function acquire(id,now)')
        return code[:pos]+section+'\n'+code[pos:]
    splice("PlaneDeaths",fold)
    # Only accepted scoring events supply a print. A pilot may get a new
    # aircraft during this round, so keep the snapshot on the pilot as well.
    patch('RoundRuntime','winner.lastFoldPrint=',[
        ('local ok,reason,folder=self.engine:consumeCombat(event)', '''local ok,reason,folder=self.engine:consumeCombat(event)
 if ok and folder and kind=="lifeEnded" and not victim.practice and
     not (victim.deathHow and victim.deathHow.kind=="left") then
  local winner=self.flight.byId[folder]
  if winner and winner~=victim and not winner.practice then
   winner.lastFoldPrint=(victim.skin or "").."|"..(victim.team or "")
   if winner.model then winner.model:SetAttribute("LastFoldPrint",winner.lastFoldPrint) end
  end
 end''')])
    patch('FlightService','p.lastFoldPrint=nil',[
        ('function Service:newRound(p)','''function Service:newRound(p)
 p.lastFoldPrint=nil
 p.model:SetAttribute("LastFoldPrint",nil)'''),
        ('model:SetAttribute("Skin",p.skin);model:SetAttribute("Trail",p.trail)','''model:SetAttribute("Skin",p.skin);model:SetAttribute("Trail",p.trail)
 model:SetAttribute("LastFoldPrint",p.lastFoldPrint)'''),
        ('p.model:SetAttribute("Skin",skin);p.model:SetAttribute("Trail",trail)','''p.model:SetAttribute("Skin",skin);p.model:SetAttribute("Trail",trail)
 if self.foldFor and not p.practice and not self.tutorialRoom then
  p.model:SetAttribute("FoldEquipped",self.foldFor(p))
 end''')])
    # The desk plane can be rebuilt and dressed after the cutscene took
    # its visibility snapshot. Respect the new skin throughout the fade.
    patch('WinnersCutscene','item:GetAttribute("SkinHidden")',[
        ('if typeof(was) == "number" then item.LocalTransparencyModifier = was + (1 - was) * amount end',
         '''if typeof(was) == "number" then
            item.LocalTransparencyModifier = if amount < 1 and item:GetAttribute("SkinHidden") then 1 else was + (1 - was) * amount
        end'''),
        ('item.Anchored, item.CanCollide, item.CanQuery, item.CanTouch, item.LocalTransparencyModifier = true, false, false, false, 0',
         '''if item:GetAttribute("SkinHidden") then item.Transparency = 1 end
            item.Anchored, item.CanCollide, item.CanQuery, item.CanTouch, item.LocalTransparencyModifier = true, false, false, false, 0''')])
    patch('PlaneDeaths','hidden or d:GetAttribute("SkinHidden")',[
        ('d.LocalTransparencyModifier = hidden and 1 or 0','d.LocalTransparencyModifier = (hidden or d:GetAttribute("SkinHidden")) and 1 or 0')])
    def retire(code,start,end):
        if start not in code: return code
        i=code.index(start)
        return code[:i]+code[code.index(end,i):]
    splice('RoundRuntime',lambda s:retire(s,'  elseif action=="devShredder"','  elseif action=="devMintTrial"')
        .replace('actor.player:GetAttribute("ShredderTrial")','actor.skin=="skin_ink"'))
    splice('DevTools',lambda s:retire(s,'{ "Paper Shredder on / off"','{ "Fold a bot (a marked one first)"')
        .replace('    if RunService:IsStudio() and game.PlaceId==0 then task.defer(require,Root.Trial.ShredderFlight) end\n',''))
    splice('PlaneTrails',lambda s:s.replace('if plane:GetAttribute("ShredderOutlet") then nil else forced','forced'))
    splice('CombatEffects',lambda s:s.replace('game.Players.LocalPlayer:GetAttribute("ShredderTrial")','mine and mine:GetAttribute("Skin")=="skin_ink"'))
    patch('SkinFit','Shapes.skin_ink=',[
        ('    Shapes=table.clone(Shapes)','''    Shapes=table.clone(Shapes)
    Shapes.skin_ink=require(script.Parent.Parent.Trial.ShredderFlight).shape'''),
        ('local placed, under, rise, hinge, belly, hang = SkinFit.fit(shape, o, id)',
         '''if id=="skin_ink" then return require(script.Parent.Parent.Trial.ShredderFlight).fit(o) end
    local placed, under, rise, hinge, belly, hang = SkinFit.fit(shape, o, id)''')])
    patch('SkinShapes','Shredder.attach(model',[
        ('local SkinShapes = {}','''local SkinShapes = {}
local Shredder=require(Root.Trial.ShredderFlight)'''),
        ('function SkinShapes.step(t, eye, near)','''function SkinShapes.step(t, eye, near)
    Shredder.step(t,eye,near)'''),
        ('function SkinShapes.clear(model)','''function SkinShapes.shredderCard(view)
    Shredder.card(view,meshOf)
end
function SkinShapes.clear(model)
    Shredder.clear(model)'''),
        ('        attach(part, at[1], shape.motionKind~=nil or', '''        if id=="skin_ink" then Shredder.finish(part) end
        local cutter=id=="skin_ink" and (name:find("Front") or name:find("Rear"))
        attach(part, at[1], cutter or shape.motionKind~=nil or'''),
        ('if id=="toybox_cursed_plush" and not preview then','''if id=="skin_ink" then
        Shredder.attach(model,pieces,fitted.placed,attach,preview)
    elseif id=="toybox_cursed_plush" and not preview then''')])
    patch('PlaneTrails','skin=="skin_ink" and body',[
        ('local shaped = skin and SkinFit.shapes[skin]','''local shaped = skin and SkinFit.shapes[skin]
    if skin=="skin_ink" and body then
        local hull=require(Root.Trial.Shredder).data.hull
        local offset=Vector3.new(unpack(hull.outlet))-Vector3.new(unpack(hull.center))
        return frame:PointToObjectSpace(body.CFrame*(offset*(body.Size.Z/hull.length)))
    end''')])
    patch('Audio','ShredderCue',[
        ('local token={group=group};busy[sound]=token;sound:Play()', '''if game.PlaceId==0 and game:GetService("RunService"):IsStudio() then
  local cue=(name=="shredderMotor" or name=="shredderTear") and name or nil
  if cue or sound:GetAttribute("ShredderCue") then sound:SetAttribute("ShredderCue",cue) end
  if workspace:GetAttribute("DevMute") then
   local quiet=Sounds:FindFirstChild("DevMute")
   if quiet then sound.SoundGroup=if cue and Root:GetAttribute("ListenShredder") then world else quiet end
  end
 end
 local token={group=group};busy[sound]=token;sound:Play()''')])
    patch('Audio','shredderMotor=',[
        ('local definitions={','''local definitions={
 -- Pro Sound Effects recordings. The teeth grab at 0.4 s.
 shredderMotor={9125724589,1.14,.68,1.40,start=.35,soft={.025,.13},after={"shredderTear",.34}},
 shredderTear={9125724621,.92,.40,.43,start=.015,soft={0,.07}},''')])
    anchor='marker(gui,true);Audio.play(mine and mine:GetAttribute("Skin")=="noob_blade" and "old_slash" or "kill")'
    patch('CombatEffects','Audio.play("shredderMotor")',[(anchor,'''marker(gui,true)
     if not event.practice and event.victimId~=myId and mine and mine:GetAttribute("Skin")=="skin_ink" then
      Audio.play("shredderMotor")
     else
      Audio.play(mine and mine:GetAttribute("Skin")=="noob_blade" and "old_slash" or "kill")
     end''')])
    # Preserve the original career IDs and let the real profile own the trail.
    for label in ('Achievements','AwardBoard','AwardNotice'):
        splice(label,lambda _, label=label: (here.parent/(label+'.luau')).read_text(encoding='utf8'))
    anchor='    items, skinsByTier, soldTrails = freeze(byID), freeze(byTier), freeze(trails)'
    patch('LooksRules','achievement="ink_rush"',[
        (anchor,'''    local strips={id="trail_ink",name="Paper Scraps",kind="trail",tier="legendary",
        sold=false,source="Inkstorm",achievement="ink_rush"}
    assert(not byID[strips.id])
    table.insert(raw.trails,{id=strips.id,name=strips.name,tier=strips.tier,sold=false})
    byID[strips.id]=strips
'''+anchor),
        ('if item.passStage then return 0 end','if item.passStage or item.achievement then return 0 end')])
    patch('LooksRules','achievement="ink_legend"',[
        (anchor,'''    local skin={id="skin_ink",name="Paper Shredder",kind="skin",tier="legendary",
        sold=false,source="Eclipse Reaper",achievement="ink_legend",matchingTrail="trail_ink"}
    assert(not byID[skin.id])
    table.insert(raw.skins,{id=skin.id,name=skin.name,tier=skin.tier})
    byID[skin.id]=skin
'''+anchor),
        ('local alreadyOwned = updated.looks.owned[id] == true',
         '''local alreadyOwned = updated.looks.owned[id] == true
    if item.achievement then return failure("not_sold","earn the matching achievement") end''')])
    patch('ProfileService','Awards.restoreLooks(data)',[
        ('if self.mock then FlightPass.migrateBank(data) end',
         'if self.mock then FlightPass.migrateBank(data) Awards.restoreLooks(data) end')])
    anchor='        ["toybox_rush_hour"]=JSONTypes.map({'
    patch('Trails','["trail_ink"]=',[
        (anchor,'        ["trail_ink"]=JSONTypes.map({["effect"]="paper_scraps",["pieces"]=JSONTypes.array({})}),\n'+anchor)])
    splice('LegendaryTrailEffects',lambda s:s.replace('Trial.Shredder).startPlain(s)','Trial.Shredder).startTrail(s,plane)'))
    patch('LegendaryTrailEffects','Trial.Shredder).startTrail',[
        ('    if kind=="rush_hour" then RushHour.start(s) end',
         '''    if kind=="paper_scraps" then
        require(game.ReplicatedStorage.FlyFightPaper.Trial.Shredder).startTrail(s,plane)
        return s
    end
    if kind=="rush_hour" then RushHour.start(s) end'''),
        ('function Effects.step(s, now, frame, growth, previewEye)',
         'function Effects.step(s, now, frame, growth, previewEye)\n    if s.drawPaper then s.drawPaper(now,frame) return end'),
        ('function Effects.destroy(s)', 'function Effects.destroy(s)\n    if s.closePaper then s.closePaper() end')])
    patch('HangarTrailPreview','trail.effect=="paper_scraps"',[
        ('if trail.effect == "rush_hour"', 'if trail.effect=="paper_scraps" or trail.effect == "rush_hour"')])
    anchor='local function printCard(ctx,card,item,slot,mystery)'
    def print_card(code):
        start=code.index(anchor)+len(anchor)
        end=code.index('    local sheet,cell,offset',start)
        return code[:start]+'''
    if item.id=="skin_ink" then
        local view=Instance.new("ViewportFrame")
        view.Name="ShredderCard"
        view.Position=UDim2.fromOffset(24,14)
        view.Size=UDim2.fromOffset(238,120)
        view.BackgroundTransparency=1
        view.ZIndex=3
        view.Parent=card
        task.defer(require(script.Parent.SkinShapes).shredderCard,view)
        return
    end
    if item.id=="trail_ink" then
        local mat=ctx.ui.image(card,"ScrapMat",Art.preview,23,16,240,120)
        mat.ScaleType=Enum.ScaleType.Stretch
        mat.ImageColor3=Color3.fromRGB(45,132,174)
        mat.ZIndex=2
        -- A hard crease on each piece keeps the scraps readable at thumbnail size.
        for i,p in {{37,65,40,14,-32},{61,34,29,12,19},{69,88,22,9,-9},
            {103,61,60,22,23},{135,31,24,10,-28},{149,87,37,14,-32},
            {181,46,52,19,-47},{202,78,23,11,28}} do
            for depth=1,0,-1 do
                local cut=Instance.new("Frame")
                cut.Name=if depth==1 then "Shadow" else "Cut"
                cut.BorderSizePixel=0
                cut.Position=UDim2.fromOffset(23+p[1]-p[3]/2+2*depth,16+p[2]-p[4]/2+4*depth)
                cut.Size=UDim2.fromOffset(p[3],p[4])
                cut.BackgroundColor3=if depth==1 then Color3.fromRGB(17,49,86) else Color3.fromRGB(255,252,238)
                cut.Rotation=p[5]
                cut.ZIndex=4-depth
                cut.Parent=card
                if depth==1 then continue end
                local crease=Instance.new("UIGradient")
                local light,shade=Color3.new(1,1,1),Color3.fromRGB(162,200,221)
                crease.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,light),
                    ColorSequenceKeypoint.new(.42,shade),ColorSequenceKeypoint.new(.45,light),
                    ColorSequenceKeypoint.new(1,Color3.fromRGB(232,240,255))})
                crease.Rotation=if i%2==0 then 18 else 155
                crease.Parent=cut
            end
        end
        return
    end
'''+code[end:]
    splice('HangarCustomize',print_card)
    patch('HangarCustomize','label="Earn Inkstorm"',[
        ('        elseif selected.passStage then', '''        elseif selected.achievement=="ink_rush" then
            label="Earn Inkstorm"
            note="Fold 2,500 planes. Get 10+ folds in 25 matches."
        elseif selected.passStage then'''),
        ('            action("WearLook",worn and', '''            if selected.achievement=="ink_rush" then
                note="Pair with Paper Shredder for printed scraps."
            end
            action("WearLook",worn and''')])
    patch('HangarCustomize','selected.achievement=="ink_legend"',[
        ('        elseif selected.achievement=="ink_rush" then','''        elseif selected.achievement=="ink_legend" then
            label="Earn Eclipse Reaper"
            note="Fold 5,000 planes. Get 15+ folds in 75 matches."
        elseif selected.achievement=="ink_rush" then''')])
    return raw
