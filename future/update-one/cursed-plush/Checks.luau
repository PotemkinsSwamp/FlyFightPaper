-- Exercise a disposable copy under an unparented folder in the local trial.
-- Pass the motion module and a setter for the isolated clock.
return function(Plush,setTime)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local player=game.Players.LocalPlayer
    local source=workspace.Planes:FindFirstChild(tostring(player.UserId))
    assert(source and source:GetAttribute("Skin")=="toybox_cursed_plush")
    local rider=require(player.PlayerScripts.FlyFightPaper.NoobRider)
    local before=rider.plushPassing
    local folder=Instance.new("Folder")
    local model=source:Clone()
    model.Parent=folder
    local root=model.Root
    model:SetAttribute("PlushLookBack",nil)
    model:SetAttribute("PlushPreview",nil)
    model:SetAttribute("PlushCombo",nil)
    model:SetAttribute("Team","blue")
    local other=Instance.new("Model")
    local pilot=Instance.new("Part")
    pilot.Name="Root"
    pilot.Parent=other
    other:SetAttribute("Team","red")
    other:SetAttribute("State","FLYING")
    pilot.CFrame=root.CFrame*CFrame.new(0,0,30)
    local parts,rest={},{}
    for _,part in model.Appearance:GetChildren() do
        local name=part.Name:match("^Skin%-(.+)")
        -- Weapon cuffs and pads are separate attachments, outside the facial rig.
        if name and not name:match("^Paw%d") and part:IsA("MeshPart") then
            parts[name]=part
            rest[name]={root.CFrame:ToObjectSpace(part.CFrame),part.Size}
            assert(not part.CanCollide and not part.CanTouch and not part.CanQuery)
        end
    end
    local function joint(name) return parts[name]:FindFirstChildOfClass("Weld").C0 end
    local function tickAt(t)
        setTime(t)
        Plush.step()
        return joint("jaw").LookVector.Z
    end
    local function pass(who,miss)
        rider.passing(who,root.CFrame*Vector3.new(miss,0,27),root.CFrame*Vector3.new(miss,0,-23))
    end
    local ok,report=pcall(function()
        setTime(100)
        Plush.attach(model,parts,rest)
        rider.plushPassing=Plush.passing
        model:SetAttribute("State","DESK")
        pass(other,0)
        assert(tickAt(100.7)<-.95,"desk")
        model:SetAttribute("State","FLYING")
        pass(model,0)
        other:SetAttribute("Team","blue")
        pass(other,0)
        other:SetAttribute("Team","red")
        pass(other,18)
        assert(tickAt(101.4)<-.95,"self, friendly or far")
        local t=101.4
        pass(other,5)
        local open=false
        local snaps=0
        local lick=0
        for i=1,225 do
            local a=i/60
            local back=tickAt(t+a)
            if i%6==0 then pass(other,1) end
            if a>.53 and a<2.87 then assert(back>.80,"not looking rearward") end
            local gap=math.acos(math.clamp(joint("jaw").UpVector:Dot(joint("grin").UpVector),-1,1))
            if a<1.91 then
                if gap>.46 then open=true end
                if gap<.19 and open then snaps+=1 open=false end
            elseif a<2.82 then
                lick=math.max(lick,(joint("tongue").Position-joint("jaw").Position).Magnitude/rest.body[2].Z)
            end
        end
        assert(snaps==3 and lick>.133 and tickAt(105.3)<-.99,"bite/lick/return")
        other.Parent=folder
        tickAt(106.4)
        assert(tickAt(106.86)<-.95,"short chase")
        tickAt(107.3)
        assert(tickAt(108)>.8,"sustained chase")
        assert(tickAt(111.4)<-.98,"constant retrigger")
        other.Parent=nil
        tickAt(112)
        model:SetAttribute("PlushCombo",112)
        local strength=0
        local heart=parts.heart:FindFirstChildOfClass("SurfaceAppearance")
        local high,low=0,100
        for i=0,135 do
            tickAt(112+i/60)
            local gap=joint("earL").Position.Y
            high=math.max(gap,high)
            low=math.min(gap,low)
            strength=math.max(strength,heart.EmissiveStrength)
        end
        assert(strength>3 and parts.lining.Transparency>.56 and high-low>.85,"weak pulse")
        tickAt(123)
        assert(parts.lining.Transparency==1 and heart.EmissiveStrength<.1,"did not settle")
        model:SetAttribute("PlushCombo",123)
        pass(other,3)
        assert(tickAt(123.68)>.8 and heart.EmissiveStrength>1,"combo during look")
        model:SetAttribute("State","DESK")
        assert(tickAt(123.76)<-.95,"respawn")
        local range=0
        model:SetAttribute("Health",model:GetAttribute("MaxHealth"))
        for i=1,900 do
            tickAt(124+i/60)
            range=math.max(range,(joint("tongue").Position-rest.tongue[1].Position).Magnitude/rest.body[2].Z)
        end
        assert(range>.08,"idle lick")
        model:SetAttribute("State","FLYING")
        model:SetAttribute("Health",1)
        for i=1,45 do tickAt(139+i/60) end
        local gap=(joint("rightLip").Position-rest.rightLip[1].Position).Magnitude
        assert(gap>rest.body[2].Z*.005,"damage seam")
        model:SetAttribute("Health",model:GetAttribute("MaxHealth"))
        tickAt(140)
        assert((joint("rightLip").Position-rest.rightLip[1].Position).Magnitude<.001,"repaired seam")
        return {snaps=snaps,lick=lick,idle=range,tear=gap,earTravel=high-low,peakGlow=strength}
    end)
    rider.plushPassing=before
    Plush.clear(model)
    folder:Destroy()
    other:Destroy()
    assert(ok,tostring(report))
    return report
end
