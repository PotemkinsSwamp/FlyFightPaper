"""Wire only the isolated ThreeMaps trial. Grant Paper Scraps through the matching career goal."""
from pathlib import Path
import re
here=Path(__file__).resolve().parent

def apply(raw):
    def splice(name,edit):
        nonlocal raw
        tag=f'<string name="Name">{name}</string>'.encode()
        assert raw.count(tag)==1,name
        at=raw.index(tag)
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
    anchor='  elseif action=="devMintTrial"'
    patch('RoundRuntime','action=="devShredder"',[
        (anchor,'''  elseif action=="devShredder" and Run:IsStudio() and game.PlaceId==0 and player:GetAttribute("Dev")==true then
   player:SetAttribute("ShredderTrial",not player:GetAttribute("ShredderTrial"))
   local actor=flight.pilots[player]
   if actor and actor.model then actor.model:SetAttribute("FoldEquipped",combat.foldFor(actor)) end
'''+anchor),
        ('  if game.PlaceId==0 and Run:IsStudio() and actor.player:GetAttribute("DevAll")', '''  if game.PlaceId==0 and Run:IsStudio() and actor.player:GetAttribute("ShredderTrial") then return "cut_to_pieces" end
  if game.PlaceId==0 and Run:IsStudio() and actor.player:GetAttribute("DevAll")''')])
    anchor='{ "Fold a bot (a marked one first)"'
    patch('DevTools','round("devShredder")',[
        (anchor,'''{ "Paper Shredder on / off", function() round("devShredder") end, close = true },
            '''+anchor),
        ('function DevTools.start(menu)','''function DevTools.start(menu)
    if RunService:IsStudio() and game.PlaceId==0 then task.defer(require,Root.Trial.ShredderFlight) end''')])
    # Keep the equipped trail intact while previewing the scraps on any build.
    patch('PlaneTrails','GetAttribute("ShredderOutlet")',[
        ('local id = forced or plane:GetAttribute("Trail")',
         'local id = if plane:GetAttribute("ShredderOutlet") then nil else forced or plane:GetAttribute("Trail")')])
    patch('DevTools','SetAttribute("ShredderPaper",',[
        (anchor,'{ "Paper scraps on / off", function()\n'
                '                local player=Players.LocalPlayer\n'
                '                local enabled=player:GetAttribute("ShredderPaper")\n'
                '                if enabled==nil then enabled=player:GetAttribute("ShredderTrial")==true end\n'
                '                player:SetAttribute("ShredderPaper",not enabled)\n'
                '            end, close=true },\n            '+anchor)])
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
     if not event.practice and event.victimId~=myId and game.Players.LocalPlayer:GetAttribute("ShredderTrial") then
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
    patch('ProfileService','Awards.restoreLooks(data)',[
        ('if self.mock then FlightPass.migrateBank(data) end',
         'if self.mock then FlightPass.migrateBank(data) Awards.restoreLooks(data) end')])
    anchor='        ["toybox_rush_hour"]=JSONTypes.map({'
    patch('Trails','["trail_ink"]=',[
        (anchor,'        ["trail_ink"]=JSONTypes.map({["effect"]="paper_scraps",["pieces"]=JSONTypes.array({})}),\n'+anchor)])
    patch('LegendaryTrailEffects','Trial.Shredder).startPlain',[
        ('    if kind=="rush_hour" then RushHour.start(s) end',
         '''    if kind=="paper_scraps" then
        require(game.ReplicatedStorage.FlyFightPaper.Trial.Shredder).startPlain(s)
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
    return raw
