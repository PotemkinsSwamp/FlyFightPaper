"""Wire only the isolated ThreeMaps trial. Keep existing profiles and Looks grants untouched."""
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
    return raw
