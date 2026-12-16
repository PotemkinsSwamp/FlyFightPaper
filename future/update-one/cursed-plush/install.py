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
