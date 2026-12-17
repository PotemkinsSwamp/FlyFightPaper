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
