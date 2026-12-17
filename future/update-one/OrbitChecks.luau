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
        vi:SendMouseDelta(Vector2.new(x,y))
        task.wait(.09)
        vi:SendMouseButton(center,right,false,1)
        task.wait(.09)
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
    if not previous then key(Enum.KeyCode.F6) end
    return "Orbit controls passed"
end
