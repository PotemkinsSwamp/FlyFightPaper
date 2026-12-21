-- Run only in a local ThreeMaps Studio client while at the desk with the Dev list closed.
-- Uses Studio virtual input. Leaves the prior toggle on/off state, resets the angle.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local player=game.Players.LocalPlayer
    local input=game:GetService("UserInputService")
    local plane=workspace.Planes[tostring(player.UserId)]
    local menu=player.PlayerGui.DevMenu
    assert(plane:GetAttribute("State")=="DESK" and not menu.List.Visible and menu.Enabled)
    local cam=workspace.CurrentCamera
    local vi=input:CreateVirtualInput()
    local center=cam.ViewportSize*.5
    local function click(b)
        local at=b.AbsolutePosition+b.AbsoluteSize/2+game:GetService("GuiService"):GetGuiInset()
        vi:SendMousePosition(at)
        task.wait(.06)
        vi:SendMouseButton(at,Enum.UserInputType.MouseButton1,true,1)
        task.wait(.06)
        vi:SendMouseButton(at,Enum.UserInputType.MouseButton1,false,1)
        task.wait(.16)
    end
    local function key(k)
        vi:SendKey(true,k,false)
        task.wait(.04)
        vi:SendKey(false,k,false)
        task.wait(.14)
    end
    local function view()
        local d=plane.Root.CFrame:ToObjectSpace(cam.CFrame)
        assert(d.LookVector:Dot(-d.Position.Unit)>.999,"Lost plane center")
        return d.Position
    end
    local right=Enum.UserInputType.MouseButton2
    local function turn(x,y)
        vi:SendMouseButton(center,right,true,1)
        task.wait(.06)
        local moved,why=pcall(function() vi:SendMouseDelta(Vector2.new(x,y)) end)
        task.wait(.09)
        vi:SendMouseButton(center,right,false,1)
        task.wait(.09)
        assert(moved,why)
        assert(plane:GetAttribute("State")=="DESK","Right-drag launched the plane")
        assert(input.MouseBehavior==Enum.MouseBehavior.Default)
        return view()
    end
    local previous=player:GetAttribute("DevOrbit")
    key(Enum.KeyCode.F6)
    local fov=cam.FieldOfView
    click(menu.Dev)
    local button
    for _,b in menu.List:GetChildren() do
        if b:IsA("TextButton") and b.Text:find("Orbit camera") then button=b end
    end
    click(assert(button,"Missing Dev button"))
    assert(player:GetAttribute("DevOrbit") and not menu.List.Visible)
    vi:SendMousePosition(center)
    local launch=player.PlayerGui.DeskHangar.Cover.Row.Launch
    assert(table.find(player.PlayerGui:GetGuiObjectsAtPosition(center.X,center.Y),launch),"Missed Launch hit area")
    local first=view()
    assert(first.Z<0,"Expected front quarter")
    local last=first
    for _=1,4 do
        local nextView=turn(281.25,0)
        assert(math.abs(nextView.Unit:Dot(last.Unit))<.1,"Expected a quarter turn")
        last=nextView
    end
    assert(last.Unit:Dot(first.Unit)>.999)
    assert(turn(0,140).Y>0)
    assert(turn(0,-140).Y<0)
    vi:SendPointerAction(center,{Wheel=6})
    task.wait(.35)
    assert(view().Magnitude<first.Magnitude)
    key(Enum.KeyCode.V)
    assert(not player:GetAttribute("DevOrbit") and math.abs(cam.FieldOfView-fov)<.1)
    key(Enum.KeyCode.V)
    assert(player:GetAttribute("DevOrbit") and view().Z<0)
    if plane:GetAttribute("Skin")=="skin_crown" then
        local before=plane:GetAttribute("CheckmateHit")
        click(menu.Dev)
        local replay
        for _,b in menu.List:GetChildren() do
            if b:IsA("TextButton") and b.Text=="Replay Checkmate slam" then replay=b end
        end
        click(assert(replay,"Missing desk replay"))
        local parts=plane.Appearance
        local q=parts["Skin-Queen1"]
        local jet=parts["Skin-Jet"]
        assert(q.EmeraldLight.Enabled and not menu.List.Visible)
        local seen={}
        local start=os.clock()
        repeat
            for i=1,3 do
                if parts["Skin-Check"..i].Material==Enum.Material.Neon then seen[i]=true end
            end
            if jet.EmeraldLight.Enabled and parts["Skin-Stone"].Material==Enum.Material.Neon then seen.gem=true end
            task.wait()
        until os.clock()-start>2.35
        assert(seen[1] and seen[2] and seen[3] and seen.gem)
        assert(not q.EmeraldLight.Enabled and not jet.EmeraldLight.Enabled)
        for _,part in parts:GetChildren() do
            if part:GetAttribute("SkinPiece") then assert(part:FindFirstChild("Lacquer"),part.Name) end
        end
        assert(plane:GetAttribute("CheckmateHit")==before and plane:GetAttribute("State")=="DESK")
    elseif plane:GetAttribute("Skin")=="skin_nova" then
        local parts=plane.Appearance
        local body,arc,disk=parts["Skin-body"],parts["Skin-Arc"],parts["Skin-Disk"]
        local head=parts["Skin-Core"]:FindFirstChild("FluxHead")
        local k=body.Size.Z/16.83
        local before=plane:GetAttribute("NovaStreak")
        local width=disk.Size.X
        local start=body.CFrame:ToObjectSpace(arc.CFrame)
        local initial=body.Horizon_shine.UVOffset
        local nearest,farthest,highest=math.huge,0,0
        local deadline=os.clock()+2.6
        repeat
            task.wait()
            local v=head.Position/k
            nearest=math.min(nearest,v.Magnitude)
            farthest=math.max(farthest,v.Magnitude)
            highest=math.max(highest,v.Y)
        until os.clock()>deadline
        assert(farthest-nearest>.65 and highest>.82,"Light must circulate through both rings")
        assert((body.Horizon_shine.UVOffset-initial).Magnitude>.05,"Skin layer stopped")
        assert(start.RightVector:Dot(body.CFrame:ToObjectSpace(arc.CFrame).RightVector)<.85,"Stationary lens")
        click(menu.Dev)
        local replay
        for _,b in menu.List:GetChildren() do
            if b:IsA("TextButton") and b.Text=="Test 8-fold streak [J]" then replay=b end
        end
        click(assert(replay,"Missing streak test"))
        task.wait(1.1)
        assert(not menu.List.Visible and body.PolishedEdge.Enabled)
        key(Enum.KeyCode.J)
        task.wait(.74)
        assert(math.abs(disk.Size.X/k-4.80)<.002,"Jump to full charge")
        key(Enum.KeyCode.J)
        task.wait(.75)
        assert(math.abs(disk.Size.X-width)<.002 and plane:GetAttribute("NovaStreak")==before)
    end
    if not previous then key(Enum.KeyCode.F6) end
    return "Orbit controls passed"
end
