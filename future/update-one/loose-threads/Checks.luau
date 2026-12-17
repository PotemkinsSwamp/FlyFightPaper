-- Run on a ThreeMaps Play client. No camera changes, profile edits or drawing.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local f=game.Players.LocalPlayer.PlayerScripts.FlyFightPaper
    local fx=require(f.LegendaryTrailEffects)
    local folder=Instance.new("Folder")
    local function start(speed)
        return fx.new("loose_threads",folder,nil,nil,0,speed,nil,nil)
    end
    local abandoned=start(36)
    fx.destroy(abandoned)
    local close=start(36)
    local distant=start(nil)
    local ok,result=pcall(function()
        local deadline=os.clock()+8
        while not (close.yarn and distant.yarn and #close.bits==11 and #distant.bits==11) do
            assert(os.clock()<deadline,"Full weave or hardware missing")
            task.wait()
        end
        assert(not abandoned.anchor.Parent and not abandoned.loom)
        assert(close.cord.mesh.FixedSize and close.loom.FixedSize)
        local cf=CFrame.new(0,20,18)
        local function step(x)
            fx.step(close,1,cf,1,cf.Position+Vector3.new(x,9,32))
        end
        step(22)
        for _,piece in {close.wool,close.cord} do
            local m=piece.mesh
            local ids=m:GetVertices()
            local first=m:BatchGetValues(ids)
            step(-24)
            for j,value in m:BatchGetValues(ids) do
                assert((value-first[j]).Magnitude<1e-4,"Camera moved the yarn")
            end
            step(22)
        end
        -- Keep the pose time fixed. Only the replicated or preview timestamp
        -- changes, so normal motion cannot make these comparisons pass.
        local plane=Instance.new("Model")
        plane.Parent=folder
        close.plane=plane
        step(22)
        local cord=close.cord.mesh
        local ids=cord:GetVertices()
        local initial=cord:BatchGetValues(ids)
        local firstTexture=close.yarn.TextureID
        local function difference()
            local maximum=0
            for i,v in cord:BatchGetValues(ids) do
                maximum=math.max(maximum,(v-initial[i]).Magnitude)
            end
            return maximum
        end
        plane:SetAttribute("PlushPreview",workspace:GetServerTimeNow()-2)
        step(22)
        assert(not close.lit and difference()<.0001,"Unrelated skin got the curse")
        plane:SetAttribute("Skin","toybox_cursed_plush")
        for _,signal in {"PlushPreview","PlushCombo"} do
            plane:SetAttribute(signal,workspace:GetServerTimeNow()-2)
            step(22)
            assert(close.lit and close.yarn.TextureID~=firstTexture and close.wool.tint)
            assert(difference()>.5 and close.spine[12].open>.9)
            local lo,hi=1,0
            for i=1,45 do
                local heat=close.spine[i].flash
                lo,hi=math.min(lo,heat),math.max(hi,heat)
            end
            assert(hi>.93 and lo<.1,"Missing traveling pulse")
            plane:SetAttribute(signal,workspace:GetServerTimeNow()-10.1)
            step(22)
            assert(not close.lit and close.yarn.TextureID==firstTexture and not close.wool.tint)
            assert(difference()<.0001 and close.yarn.Material==Enum.Material.SmoothPlastic)
        end
        for i=1,30 do
            local bank=CFrame.Angles(0,i*.035,i*.019)
            local tail=cf*CFrame.new(8*math.sin(i*.14),0,-i*1.9)*bank
            fx.step(distant,i/60,tail,1,tail.Position+Vector3.new(-18,9,42))
            assert((distant.spine[0].f.Position-tail.Position).Magnitude<.001)
        end
        assert(distant.cord.mesh.FixedSize and distant.loom.FixedSize)
        assert(not close.simple and not distant.simple)
        for _,v in folder:GetDescendants() do
            if v:IsA("BasePart") then assert(not (v.CanCollide or v.CanTouch or v.CanQuery)) end
        end
        local function triangles(s)
            return #s.cord.mesh:GetFaces()+#s.loom:GetFaces()
        end
        return {near=triangles(close),other=triangles(distant)}
    end)
    fx.destroy(close)
    fx.destroy(distant)
    folder:Destroy()
    assert(ok,result)
    assert(not close.cord and not close.wool and not distant.cord and not distant.wool)
    return result
end
