-- ThreeMaps client, after the approved assets are bound. No account writes.
return function()
    local run=game:GetService("RunService")
    assert(game.PlaceId==133648410552438 and game.GameId==10797881360 and run:IsStudio() and run:IsClient())
    local root=game.ReplicatedStorage.FlyFightPaper
    local f=game.Players.LocalPlayer.PlayerScripts.FlyFightPaper
    local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    local fit=require(root.Shared.SkinFit)
    local aircraft=require(root.Shared.Aircraft)
    local looks=require(f.PlaneLooks)
    local shapes=require(f.SkinShapes)
    local world=Instance.new("WorldModel")
    local count,poses=0,0
    local function checkToy(id,body,i)
        local d=catalog:classLoadout("fighter",99)
        d.body,d.wings,d.nose,d.tail=body,"wings_"..i,"nose_"..((i+1)%6),"tail_"..((5-i)%6)
        d.weapon_mounts={}
        d.utility=nil
        local m=Instance.new("Model",world)
        assert(aircraft.build(m,d,catalog,true))
        local a=m.Appearance
        local stamp=a:GetAttribute("Build")
        local scale=assert(fit.screenSize(id,stamp),stamp)
        local o=fit.outline(a,CFrame.identity)
        local before=fit.plane(id,a,CFrame.identity)
        assert(scale>0 and math.abs(before.placed.body[2].X/(o.xo*2)-scale)<.03,stamp)
        assert(looks.dressPreview(m,id))
        local step=assert(shapes.toyPreview(m,id))
        local function part(k) return a["Skin-"..k] end
        for _,p in a:GetChildren() do
            if p.Name:match("^Skin%-") and p:IsA("BasePart") then
                assert(p.Anchored and not p.CanTouch and not p.CanCollide and not p.CanQuery,p.Name)
                if p.Name~="Skin-lining" then assert(p:FindFirstChildOfClass("SurfaceAppearance"),p.Name) end
            end
        end
        if id=="toybox_cursed_plush" then
            step(0)
            local tongue=part("tongue").Position
            step(1)
            assert((part("tongue").Position-tongue).Magnitude>.04*part("body").Size.Z)
            step(3)
            assert(part("lining").Transparency<.8 and m:GetAttribute("PlushPreview"))
            step(13)
            assert(part("lining").Transparency==1 and not m:GetAttribute("PlushPreview"))
        else
            step(0)
            local key,jaw=part("key").CFrame,part("jaw").CFrame
            -- Recombining a pivot and its offset can round by a fraction of a micron.
            local function atRest(part,cf)
                local d=cf:ToObjectSpace(part.CFrame)
                local _,angle=d:ToAxisAngle()
                return d.Position.Magnitude<1e-5 and math.abs(angle)<1e-5
            end
            step(.425)
            assert(part("key").CFrame.LookVector:Dot(key.LookVector)<-.98 and part("jaw").CFrame==jaw)
            step(2.39)
            assert(atRest(part("key"),key) and atRest(part("jaw"),jaw))
            step(2.59)
            assert(part("jaw").CFrame.LookVector:Dot(jaw.LookVector)<.98)
            step(10.6)
            assert(atRest(part("key"),key) and atRest(part("jaw"),jaw))
        end
        assert(not m:GetAttribute("RexCombo") and not m:GetAttribute("PlushCombo"))
        count+=1
        m:Destroy()
    end
    local ok,reason=pcall(function()
        for _,id in {"toybox_wind_up_rex","toybox_cursed_plush"} do
            for _,body in {"body_standard","body_heavy","body_slim","body_standard_mk2","body_heavy_mk2","body_slim_mk2"} do
                for i=0,5 do
                    checkToy(id,body,i)
                    for n=0,5 do for j=0,5 do
                        local k=fit.screenSize(id,body.."|nose_"..n.."|wings_"..i.."|tail_"..j)
                        assert(k and k>0 and k<2)
                        poses+=1
                    end end
                    task.wait()
                end
            end
        end
    end)
    world:Destroy()
    assert(ok,reason)
    return {built=count,combinations=poses}
end
