"""Attach only to the offline build after Rex and Snap Attack."""
from pathlib import Path
import json,hashlib

def material_dir(art):
    key=hashlib.sha256()
    for f in sorted([*art.glob('*.mesh'),*(art/(n+'.png') for n in ['Plush','Soft','Metal','Pile','Pulse'])]):
        key.update(f.read_bytes())
    return 'Felt-'+key.hexdigest()[:12]

def install(here,module,patch):
    art=here/'cursed-plush'
    pieces=json.loads((art/'fit.json').read_text())
    assert all((art/(name+'.mesh')).is_file() for name in pieces)
    folder=material_dir(art)
    def edit(name,old,new):
        patch(module(name),old,new.replace('CursedPlush/SET/','CursedPlush/'+folder+'/'))
    def after(name,old,new):
        edit(name,old,old+'\n'+new)
    after('LooksRules','byID[snap.id]=snap','''    local plush={id="toybox_cursed_plush",name="Cursed Plush",kind="skin",tier="secret",passStage=50,premium=true,sold=false,line="A smile sewn shut. Premium Stage 50."}
    assert(not byID[plush.id])
    table.insert(raw.skins,{id=plush.id,name=plush.name,tier=plush.tier,line=plush.line})
    byID[plush.id]=plush''')
    after('ChestOpening','function Opening.print(id)','''    if id=="toybox_cursed_plush" then
        return "rbxasset://textures/firstfold_vault_paper/CursedPlush/Card.png",Vector2.new(512,256),Vector2.zero
    end''')
    scale=16.83/465
    def u(v):return round(v*scale,6)
    fit=dict(half_span=u(222.5),wing_y=u(1.5),body_x=u(62),
             wing=dict(root_x=u(42),tip_x=u(222.5),front_z=u(204),tip_z=u(380),back_z=u(323),under_y=u(-5.1)),
             keel=[[u(y),u(x)] for x,y in [(0,-4),(79,-15),(145,-22),(206,-25),(325,-25),(397,-24),(445,-23),(465,-17)]])
    data=json.dumps(dict(pieces=pieces,even=fit),separators=(',',':'))
    after('SkinFit','Shapes=table.clone(Shapes)','    Shapes.toybox_cursed_plush=game:GetService("HttpService"):JSONDecode([=['+data+']=])')
    fx='SkinShapes'
    code=(art/'Motion.luau').read_text('utf8')
    after(fx,'local SkinShapes = {}','local Plush=(function()\n'+code+'\nend)()\nNoobRider.plushPassing=Plush.passing')
    after('NoobRider','function Rider.passing(shooter, a, b)','    if Rider.plushPassing then Rider.plushPassing(shooter,a,b,NEAR_SHOT) end')
    sizes=json.loads((here/'toybox-sizes.json').read_text())
    assert set(sizes)=={'toybox_wind_up_rex','toybox_cursed_plush'}
    for rows in sizes.values():
        assert len(rows)==6 and all(len(row['wings'])==6 and len(row['nose'])==5 and len(row['tail'])==5 for row in rows.values())
    after('SkinFit','local Sizes = require(Generated:WaitForChild("SkinSizes")).skins',"""-- Match the plain chase silhouette. Keep the shared catalogue immutable.
if game.PlaceId==0 and game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient() then
    Sizes=table.clone(Sizes)
    for id,rows in game:GetService("HttpService"):JSONDecode([=[TOY_SIZES]=]) do
        Sizes[id]=rows
    end
end""".replace('TOY_SIZES',json.dumps(sizes,separators=(',',':'))))
    intro='function SkinShapes.step(t, eye, near)'
    edit(fx,intro,"""-- Only the Flight Pass calls this, on its own stationary WorldModel.
-- Keep previews out of the live pilot list, damage, sounds and scoring.
function SkinShapes.toyPreview(model,id)
    if id~="toybox_wind_up_rex" and id~="toybox_cursed_plush" then return end
    local parts,placed={},{}
    for name in Shapes[id].pieces do
        local part=model.Appearance:FindFirstChild("Skin-"..name)
        if not part or not part.Anchored then return end
        parts[name]=part
        placed[name]={part.CFrame,part.Size}
    end
    if id=="toybox_wind_up_rex" then return Rex.preview(parts,placed) end
    return Plush.preview(model,parts,placed)
end

"""+intro)
    after(fx,'    Rex.clear(model)','    Plush.clear(model)')
    after(fx,'    Rex.step()','    Plush.step()')
    after(fx,'local function meshOf(id)','    local localPlush=type(id)=="string" and id:sub(1,6)=="Plush_"')
    edit(fx,'Content.fromUri(if localRex then','Content.fromUri(if localPlush then "rbxasset://textures/firstfold_vault_paper/CursedPlush/SET/"..id:sub(7)..".mesh" elseif localRex then')
    edit(fx,'attach(part, at[1], shape.motionKind~=nil or (id=="toybox_wind_up_rex" and name~="body"))','''if id=="toybox_cursed_plush" then Plush.finish(part) end
        attach(part, at[1], shape.motionKind~=nil or ((id=="toybox_wind_up_rex" or id=="toybox_cursed_plush") and name~="body"))''')
    edit(fx,'if id=="toybox_wind_up_rex" and not preview then','''if id=="toybox_cursed_plush" and not preview then
        Plush.attach(model,pieces,fitted.placed)
    elseif id=="toybox_wind_up_rex" and not preview then''')
    after('RoundRuntime','function Runtime:scorePopup(row)',''' if row.kind=="combo" and (row.combo or 0)>=2 then
  local planes=workspace:FindFirstChild("Planes")
  local plane=planes and planes:FindFirstChild(tostring(row.userId))
  if plane and plane:GetAttribute("Skin")=="toybox_cursed_plush" and plane:GetAttribute("State")=="FLYING" then
   plane:SetAttribute("PlushCombo",workspace:GetServerTimeNow())
  end
 end''')
    after('DevTools','{ "Match", {','''            { "Plush look back", function()
                local folder=workspace:FindFirstChild("Planes")
                local m=folder and folder:FindFirstChild(tostring(player.UserId))
                if m and m:GetAttribute("Skin")=="toybox_cursed_plush" then
                    m:SetAttribute("PlushLookBack",workspace:GetServerTimeNow())
                end
            end, studio=true, close=true },
            { "Awaken Plush", function()
                local folder=workspace:FindFirstChild("Planes")
                local m=folder and folder:FindFirstChild(tostring(player.UserId))
                if m and m:GetAttribute("Skin")=="toybox_cursed_plush" then
                    m:SetAttribute("PlushPreview",workspace:GetServerTimeNow())
                end
            end, studio=true, close=true },''')
    # Stuffing is shared by hit FX, continuous damage and folding. Keep ordinary
    # paper and all other skins on their existing paths.
    stuffing=(art/'Stuffing.luau').read_text('utf8')
    after('PlaneDeaths','local Deaths = {}','Deaths.Stuffing=(function()\n'+stuffing+'\nend)()')
    edit('PlaneDeaths','\tshreds.WorldPosition = at.Position','''    if Deaths.Stuffing.burst(model,at.Position,0,true) then
        lastTear=nil
        bigUntil=0
        return
    end
\tshreds.WorldPosition = at.Position''')
    edit('PlaneDeaths','if cause == "weapon" then tear(model, parts) else crumple(model, parts) end',
         '''if cause == "weapon" then tear(model, parts) else
        Deaths.Stuffing.burst(model,centreOf(model).Position,0,true)
        crumple(model, parts)
    end''')
    after('CombatEffects','local NoobRider=require(script.Parent.NoobRider)','local PlushFill=require(script.Parent.PlaneDeaths).Stuffing')
    burst='burst(event.position,math.clamp(math.floor(3+event.damage/2),3,30),event.damage>=20 and 2 or 1,event.damage>=20 and 1.6 or 1)'
    edit('CombatEffects',burst,'''if not PlushFill.burst(event.target and workspace.Planes:FindFirstChild(tostring(event.target)),event.position,event.damage,false) then
    '''+burst+'''
   end''')
    edit('CombatEffects','tatters.Rate=flying and (ratio<.25 and 14 or ratio<.5 and 5 or 0) or 0','''local plush=PlushFill.isPlush(plane)
    tatters.Rate=not plush and flying and (ratio<.25 and 14 or ratio<.5 and 5 or 0) or 0''')
    edit('CombatEffects','root.DamageSmoke.Rate=flying and','root.DamageSmoke.Rate=not plush and flying and')
    # Dev-only roster controls for the combined local lab, not a saved preference.
    after('DevTools','{ "Bots", {','''            { "Spawn bots", function() round("devTrialBots","spawn") end, studio=true },
            { "Clear bots", function() round("devTrialBots","clear") end, studio=true },''')
    anchor='elseif action=="devPilotLevel" and Run:IsStudio() and player:GetAttribute("Dev")==true then'
    edit('RoundRuntime',anchor,'''elseif action=="devTrialBots" and Run:IsStudio() and game.PlaceId==0 and player:GetAttribute("Dev")==true then
   if value~="clear" and value~="spawn" then return end
   if self.flight.tutorialRoom then return end
   workspace:SetAttribute("DevNoBots",value=="clear")
   if value=="clear" then
    for _,bot in pairs(table.clone(self.flight.pilots)) do
     if bot.kind=="bot" and not (bot.foeOf or bot.pal or bot.drill) then
      self.flight:remove(bot,"vacancy")
      self.bots.brains[bot.id]=nil
      self.bots.mixed[bot.id]=nil
     end
    end
   else
    self.bots:fill()
   end
   self.bots:showMix()
  '''+anchor)
    for option in ('mixedBots','aceBots'):
        key='elseif action=="'+option+'" and player:GetAttribute("Dev")==true'+(' and Run:IsStudio()' if option=='aceBots' else '')+' then'
        after('FlightService',key,'   if Run:IsStudio() and game.PlaceId==0 then workspace:SetAttribute("DevNoBots",false) end')
    from importlib.util import module_from_spec,spec_from_file_location
    spec=spec_from_file_location("paw_connect",art/"paw"/"connect.py")
    paws=module_from_spec(spec)
    spec.loader.exec_module(paws)
    paws.install(module,patch,folder)
