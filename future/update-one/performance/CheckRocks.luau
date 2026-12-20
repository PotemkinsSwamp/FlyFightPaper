-- Run on the local FlightTest client in Science Lab, with the installed
-- prepareShell helper above this check. The two groups move below the map.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local source=workspace.Arena["Eruption kit"]
local shell=assert(prepareShell(source),"BasaltShell unavailable")
local asset=game:GetService("AssetService")
local mesh=assert(asset:CreateEditableMeshAsync(shell.BasaltShell.MeshContent,{FixedSize=true}))
local shift=source.Core.CFrame:ToObjectSpace(shell.BasaltShell.CFrame)
local colors={}
for _,id in mesh:GetColors() do colors[mesh:GetColor(id):ToHex()]=true end
local delta=0
local vertices=mesh:GetVertices()
local faces=#mesh:GetFaces()
for _,part in source:GetChildren() do
    if part.Name=="Core" then continue end
    assert(colors[part.Color:ToHex()],"missing tint")
    for i=0,7 do
        local corner=Vector3.new(i%2*2-1,math.floor(i/2)%2*2-1,math.floor(i/4)*2-1)
        local pt=shell.BasaltShell.CFrame:PointToObjectSpace(part.CFrame*(corner*part.Size*.5))
        local nearest=math.huge
        for _,id in vertices do nearest=math.min(nearest,(mesh:GetPosition(id)-pt).Magnitude) end
        delta=math.max(delta,nearest)
    end
end
mesh:Destroy()
assert(faces==120 and delta<.002,"shell changed")
local run=game:GetService("RunService")
local bin=Instance.new("Folder")
bin.Name="MotionCost"
bin.Parent=workspace
local function sample()
    local original,packed,offsets,parts,frames={},{},{},{},{}
    local base=CFrame.new(0,-4500,0)
    for i=1,128 do
        for _,template in {source,shell} do
            local m=template:Clone()
            m.PrimaryPart=m.Core
            m:ScaleTo(.8+(i%12)*.047)
            m:PivotTo(base*CFrame.new(i*3,0,0))
            for _,name in {"Fire tail","Cinders","Impact"} do
                local e=Instance.new("ParticleEmitter")
                e.Rate=0
                e.Name=name
                e.Parent=m.Core
            end
            for _,v in m:GetChildren() do
                if v:IsA("BasePart") then
                    v.Transparency=0
                    v.CanQuery=false
                    v.CanCollide=false
                    v.CanTouch=false
                end
            end
            if template==source then original[i]=m else
                local joint=m.Core.CrustJoint
                assert(joint.Part0==m.Core and joint.Part1==m.BasaltShell)
                assert(m.Core.Anchored and not m.BasaltShell.Anchored)
                packed[i]=m
                offsets[i]=m.Core.CFrame:ToObjectSpace(m.BasaltShell.CFrame)
            end
            m.Parent=bin
        end
    end
    local results={maxError=delta,triangles=faces}
    local timings={{},{}}
    for i=1,56 do
        run.RenderStepped:Wait()
        local order=if i%2==0 then {1,2} else {2,1}
        for _,method in order do
            table.clear(parts)
            table.clear(frames)
            local start=os.clock()
            for j=1,128 do
                local q=i*.044+j
                local basis=base*CFrame.new(j*3,i*2,0)*CFrame.Angles(q,q*2,q*4)
                if method==1 then original[j]:PivotTo(basis)
                else
                    local k=#parts+1
                    parts[k],frames[k]=packed[j].Core,basis
                end
            end
            if method==2 then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged) end
            if i>8 then table.insert(timings[method],(os.clock()-start)*1000) end
        end
        if i%8==0 then
            for j,m in packed do
                assert(original[j].Core.CFrame:FuzzyEq(m.Core.CFrame,.001))
                assert((original[j].Core.CFrame*offsets[j]):FuzzyEq(m.BasaltShell.CFrame,.001))
            end
        end
    end
    for i,b in timings do
        table.sort(b)
        results[if i==1 then "old" else "new"]={median=b[24],p95=b[46]}
    end
    return results
end
local ok,result=pcall(sample)
bin:Destroy()
shell:Destroy()
assert(ok,tostring(result))
return result
