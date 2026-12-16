"""Local-only model and trial rewards. Never edits the published place or grants a purchase."""
import hashlib
import json


# Roblox caches local meshes and images independently. A new UV layout must
# never use an earlier texture, including when Play restarts inside Studio.
def material_dir(art):
    key=hashlib.sha256()
    for filename in ('Body.mesh','Jaw.mesh','Key.mesh','Tin.png','Metal.png','Gloss.png','Relief.png'):
        key.update((art/filename).read_bytes())
    return "Tin-"+key.hexdigest()[:12]


def install(here,module,patch):
    art=here/'wind-up-rex'
    for file in ['Body.mesh','Jaw.mesh','Key.mesh','Tin.png','Metal.png','Gloss.png','Relief.png','Icon.png','Card.png']:
        assert (art/file).stat().st_size>3000
    folder=material_dir(art)
    def edit(name,old,new):
        patch(module(name),old,new.replace("WindUpRex/Enamel/","WindUpRex/"+folder+"/"))
    def after(name,old,add):
        edit(name,old,old+'\n'+add)
    after('LooksRules','byID[rush.id]=rush','''    local rex={id="toybox_wind_up_rex",name="Wind-Up Rex",kind="skin",tier="legendary",passStage=50,sold=false}
    assert(not byID[rex.id])
    table.insert(raw.skins,{id=rex.id,name=rex.name,tier=rex.tier})
    byID[rex.id]=rex''')
    after('ChestOpening','function Opening.print(id)','''    if id=="toybox_wind_up_rex" then
        return "rbxasset://textures/firstfold_vault_paper/WindUpRex/Stamped/Card.png",Vector2.new(512,256),Vector2.zero
    end''')
    # This preview only dresses the existing plane. Keep collision and flight server-side unchanged.
    spec=json.loads((art/'fit.json').read_text('utf8'))
    def num(x):
        return round(x*16.83/479,6)
    fit=dict(half_span=num(210.5),wing_y=0,body_x=num(50),
             wing=dict(root_x=num(46),tip_x=num(210.5),front_z=num(156),tip_z=num(372),back_z=num(345),under_y=num(-7.5)),
             keel=[[num(y),num(x)] for x,y in [(0,-12),(13,-48),(77,-42),(149,-32),(173,-35),(277,-34),(347,-28),(420,-18),(446,-21)]])
    data=json.dumps(dict(pieces=spec,even=fit),separators=(',',':'))
    after('SkinFit','local Shapes = require(Generated:WaitForChild("SkinShapes")).shapes','''if game.PlaceId==0 and game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient() then
    Shapes=table.clone(Shapes)
    Shapes.toybox_wind_up_rex=game:GetService("HttpService"):JSONDecode([=['''+data+''']=])
end''')
    fx='SkinShapes'
    code=(art/'Motion.luau').read_text('utf8')
    after(fx,'local SkinShapes = {}','local Rex=(function()\n'+code+'\nend)()')
    after(fx,'function SkinShapes.clear(model)','    Rex.clear(model)')
    after(fx,'function SkinShapes.step(t, eye, near)','    Rex.step()')
    after(fx,'local function meshOf(id)','''    local localRex=type(id)=="string" and id:sub(1,3)=="Rex"''')
    edit(fx,'Content.fromUri("rbxassetid://" .. id)','Content.fromUri(if localRex then "rbxasset://textures/firstfold_vault_paper/WindUpRex/Enamel/"..id:sub(4)..".mesh" else "rbxassetid://" .. id)')
    edit(fx,'attach(part, at[1], shape.motionKind~=nil)','''if id=="toybox_wind_up_rex" then
            part.TextureID="rbxasset://textures/firstfold_vault_paper/WindUpRex/Enamel/Tin.png"
            part.Color=Color3.new(1,1,1)
            part.Material=Enum.Material.SmoothPlastic
            part.Reflectance=if name=="key" then .095 else .035
            Rex.finish(part)
        end
        attach(part, at[1], shape.motionKind~=nil or (id=="toybox_wind_up_rex" and name~="body"))''')
    edit(fx,'if shape.motionKind then','''if id=="toybox_wind_up_rex" and not preview then
        Rex.attach(model,pieces,fitted.placed)
    elseif shape.motionKind then''')
    after('RoundRuntime','function Runtime:scorePopup(row)',''' if row.kind=="combo" and (row.combo or 0)>=2 then
  local planes=workspace:FindFirstChild("Planes")
  local plane=planes and planes:FindFirstChild(tostring(row.userId))
  if plane and plane:GetAttribute("Skin")=="toybox_wind_up_rex" and plane:GetAttribute("State")=="FLYING" then
   plane:SetAttribute("RexCombo",workspace:GetServerTimeNow())
  end
 end''')
    after('DevTools','{ "Match", {','''            { "Preview Rex combo", function()
                local folder=workspace:FindFirstChild("Planes")
                local m=folder and folder:FindFirstChild(tostring(player.UserId))
                if m and m:GetAttribute("Skin")=="toybox_wind_up_rex" then
                    m:SetAttribute("RexPreview",workspace:GetServerTimeNow())
                end
            end, studio=true, close=true },''')
