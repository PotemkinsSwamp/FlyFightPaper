"""Install the Toybox Free 25 print in the local trial only."""
import json


def install(here,module,patch):
    art=here/'playmat'
    for name in ('Playmat','Blue','Red','Icon','Card'):
        assert (art/(name+'.png')).stat().st_size>3000
    def edit(name,anchor,replacement):
        patch(module(name),anchor,replacement)
    # Add only after the normal randomized pools have been built.
    anchor='items, skinsByTier, soldTrails = freeze(byID), freeze(byTier), freeze(trails)'
    edit('LooksRules',anchor,'''assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local playmat={id="toybox_playmat",name="Playmat",kind="skin",tier="rare",passStage=25,
        sold=false,picture="rbxasset://textures/firstfold_vault_paper/Playmat/Playmat.png"}
    assert(not byID[playmat.id])
    table.insert(raw.skins,{id=playmat.id,name=playmat.name,tier=playmat.tier})
    byID[playmat.id]=playmat
    '''+anchor)
    edit('LooksRules','return math.floor(item.paper * Perks.totals(rank or 0).refund',
         'if item.passStage then return 0 end\n\treturn math.floor(item.paper * Perks.totals(rank or 0).refund')
    edit('HangarCustomize','or item.tier == "secret" and "Secret" or "In chests"',
        'or item.passStage and ("Free Stage "..item.passStage) or item.tier == "secret" and "Secret" or "In chests"')
    anchor='if item.pendingSkin then'
    edit('HangarCustomize',anchor,'''if item.passStage then
        cancel(865,980,240,70,40)
        return "Earn on the free Flight Pass at Stage "..item.passStage.."."
    end
    '''+anchor)
    edit('ChestOpening','function Opening.print(id)','''function Opening.print(id)
    if id=="toybox_playmat" then
        return "rbxasset://textures/firstfold_vault_paper/Playmat/Card.png",Vector2.new(512,256),Vector2.zero
    end''')
    edit('RefoldShow','texture = "rbxassetid://" .. id, colour',
         'texture = if type(id)=="string" then id else "rbxassetid://" .. id, colour')
    edit('AccessoryPrint','surface.TextureID="rbxassetid://"..image',
         'surface.TextureID=if type(image)=="string" then image else "rbxassetid://"..image')
    # Use the normal mesh swap, retaining the original part color for unequip.
    # Studio may replicate the old paper after the local mesh swap. Only the
    # local texture-only print needs to discard those late arrivals.
    anchor='local meshes = {}'
    edit('PlaneLooks',anchor,anchor+'''
local paperWatch=setmetatable({},{__mode="k"})
local function keepPrint(part,enabled)
    if paperWatch[part] then
        paperWatch[part]:Disconnect()
        paperWatch[part]=nil
    end
    if not enabled then return end
    local function clearPaper()
        if not part.Parent or part:GetAttribute("Skin")~="toybox_playmat" then return end
        for _,child in part:GetChildren() do
            if child:IsA("SurfaceAppearance") then child:Destroy() end
        end
    end
    paperWatch[part]=part.ChildAdded:Connect(function(child)
        if child:IsA("SurfaceAppearance") then task.defer(clearPaper) end
    end)
    task.defer(clearPaper)
end
''')
    anchor='part:SetAttribute("Skin", want)'
    edit('PlaneLooks',anchor,anchor+'\n    if localPrint or paperWatch[part] then keepPrint(part,localPrint) end')
    edit('PlaneLooks','local fallback=not face and (want and ("rbxassetid://"..skin.picture) or mesh.TextureID)',
        '''local localPrint=want=="toybox_playmat"
    local fallback=if localPrint then skin.picture else not face and (want and ("rbxassetid://"..skin.picture) or mesh.TextureID)
    if localPrint then
        if not part:GetAttribute("PlaymatBase") then part:SetAttribute("PlaymatBase",part.Color) end
        part.Color=Color3.new(1,1,1)
    elseif part:GetAttribute("PlaymatBase") then
        part.Color=part:GetAttribute("PlaymatBase")
        part:SetAttribute("PlaymatBase",nil)
        part.TextureID=mesh.TextureID
    end''')
    anchor='local spec = skin and SkinMotion.skins[skin.id]'
    edit('PlaneLooks',anchor,anchor+'''
    local road=skin and skin.id=="toybox_playmat"
    if road and name:match("^wings[^%-]*%-paper%-[LR]$") then
        spec=SkinMotion.playmat[name:sub(-1)=="L" and -1 or 1]
    end''')
    edit('PlaneLooks','local ahead = Root.Assets.SkinLooks[skin.id].Layers',
         'local ahead = not road and Root.Assets.SkinLooks[skin.id].Layers')
    edit('PlaneLooks','local decal = ahead[layer.name]:Clone()', '''local decal
        if road then
            decal=Instance.new("Decal")
            decal.Face=Enum.NormalId.Top
            decal.Texture="rbxasset://textures/firstfold_vault_paper/Playmat/"..layer.name..".png"
        else
            decal=ahead[layer.name]:Clone()
        end''')
    curves=json.dumps(json.loads((art/'tracks.json').read_text()),separators=(',',':'))
    motion=(art/'Traffic.luau').read_text(encoding='utf8').replace('TRACKS_JSON',curves)
    anchor='function SkinMotion.state(layer, t, fit, side, seed)'
    edit('SkinMotion',anchor,motion+'\n'+anchor+'\n    if layer.kind=="playmat" then return carUV(layer,t) end')
