-- Run in the local ThreeMaps client on the main menu, with a fresh level account.
-- Checks actual button hits. No purchases, equipment changes or match entry.
return function()
    local run=game:GetService("RunService")
    assert(run:IsStudio() and run:IsClient() and game.PlaceId==0)
    local gui=game.Players.LocalPlayer.PlayerGui
    local ui=game:GetService("UserInputService"):CreateVirtualInput()
    local function waitFor(label,check)
        local stop=os.clock()+6
        repeat
            local result=check()
            if result then return result end
            task.wait(.06)
        until os.clock()>stop
        error(label)
    end
    local function tap(screen,name,side)
        local button=waitFor(name,function()
            return screen.Cover.Visible and screen.Cover:FindFirstChild(name,true)
        end)
        assert(button:IsA("GuiButton") and button.Visible,name)
        local point=button.AbsolutePosition+button.AbsoluteSize*Vector2.new(side or .5,.5)
        local inset=game:GetService("GuiService"):GetGuiInset()
        local offset=gui.SafeArea.AbsolutePosition.X-screen.AbsolutePosition.X
        point+=inset+Vector2.new(offset,0)
        ui:SendMouseButton(point,Enum.UserInputType.MouseButton1,true,1)
        task.wait(.07)
        ui:SendMouseButton(point,Enum.UserInputType.MouseButton1,false,1)
        task.wait(.5)
    end
    local hangar=gui.HangarScreen
    local function check(slot)
        waitFor("Missing "..slot.." preview",function()
            local page=hangar.Cover:FindFirstChild("BinderSide",true)
            if not page or not page:FindFirstChild("Looks") or page.Looks:GetAttribute("LookSlot")~=slot then return false end
            local count=0
            for _,item in page:GetChildren() do if item.Name=="PlanePreview" then count+=1 end end
            if count~=1 or not page.PlanePreview:GetAttribute("PreviewReady") then return false end
            local photo=page[if slot=="trail" then "TrailPaper" else "FlightLab"]
            assert(not page:FindFirstChild("body_standard") and not page:FindFirstChild("NameTape"))
            assert(page.PlanePreview.ZIndex>photo.ZIndex and photo.ZIndex>page.PhotoEdge.ZIndex)
            assert(page.PhotoEdge.ZIndex>page.LookPhoto.ZIndex and page.LookPhoto.ZIndex>page.Binder1.ZIndex)
            if page:FindFirstChild("BuyLook") then assert(page.BuyLook.ZIndex>page.Binder1.ZIndex) end
            return true
        end)
    end
    tap(gui.MenuBoard,"Hangar")
    for i=1,2 do
        tap(hangar,"Customize")
        if i==2 then tap(hangar,"Tabnose",.74) end
        tap(hangar,"Tabskin",.74)
        tap(hangar,"Looks_skin")
        check("skin")
        tap(hangar,"Looks_trail")
        check("trail")
        tap(hangar,"Looks_fold")
        check("fold")
        tap(hangar,"Replay")
        tap(hangar,"BookBack")
        assert(not hangar.Cover:FindFirstChild("BinderSide",true),"old binder survived Back")
    end
    tap(hangar,"Back")
    tap(gui.MenuBoard,"MyProfile")
    tap(gui.MyProfile,"Back to menu")
    tap(gui.MenuBoard,"FlightPass")
    tap(gui.FlightPass,"PassBack")
    assert(gui.MenuBoard.Cover.Visible)
    return "Two showroom visits, all three Looks tabs and both menu returns passed"
end
