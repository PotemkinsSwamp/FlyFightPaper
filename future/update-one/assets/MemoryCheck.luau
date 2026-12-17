-- Run manually in the ThreeMaps Play client, outside the game build.
-- Without the probe this only observes existing trails. Request the bounded
-- probe explicitly. An allocation failure is expected when it finds the edge.
return function(probe)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local assets=game:GetService("AssetService")
    local planes=workspace:WaitForChild("Planes")
    local report={room=workspace:GetAttribute("ActiveRoom"),planes=#planes:GetChildren(),
        flying=0,woven=0,simplified=0,snowEdits=0,age=workspace.DistributedGameTime}
    for _,plane in planes:GetChildren() do
        if plane:GetAttribute("State")=="FLYING" then report.flying+=1 end
    end
    for _,v in game:GetDescendants() do
        if v.Name=="Trail-loose_threads" and v:IsDescendantOf(workspace) then
            if v:FindFirstChild("LooseThreads") then report.woven+=1
            elseif v:FindFirstChild("Yarn") then report.simplified+=1 end
        elseif v:IsA("MeshPart") and v.MeshContent.SourceType==Enum.ContentSourceType.Object
            and (v:FindFirstAncestor("SnowDay") or v:FindFirstAncestor("SnowStudy")) then
            report.snowEdits+=1
        end
    end
    if not probe then return report end
    local held={}
    local bytes=0
    print("Begin manual editable capacity check")
    local ok,err=pcall(function()
        for _,size in {1024,512,256} do
            for _=1,(size==1024 and 28 or 4) do
                local image=assets:CreateEditableImage({Size=Vector2.new(size,size)})
                if not image then break end
                table.insert(held,image)
                bytes+=size*size*4
            end
        end
    end)
    for _,obj in held do obj:Destroy() end
    print("End manual editable capacity check")
    assert(ok,err)
    report.freeMiB=bytes/1048576
    return report
end
