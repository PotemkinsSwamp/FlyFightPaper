-- Virtual input on a fresh combined FlightTest client. Uses no system cursor.
-- Run outside the exported place. Advances only this disposable Studio pilot.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local gui=game.Players.LocalPlayer.PlayerGui
    local request=game.ReplicatedStorage.FlyFightPaper.Trial.PassRequest
    local vi=game:GetService("UserInputService"):CreateVirtualInput()
    local inset=game:GetService("GuiService"):GetGuiInset()
    local function read() return request:InvokeServer("read") end
    local function button(id)
        if id=="FlightPass" then return gui.MenuBoard:FindFirstChild(id,true) end
        return gui.FlightPass.Cover:FindFirstChild(id,true)
    end
    local function tap(id,nextID)
        local b=assert(button(id),id)
        local at=b.AbsolutePosition+b.AbsoluteSize/2+inset
        vi:SendMousePosition(at)
        task.wait(.04)
        vi:SendMouseButton(at,Enum.UserInputType.MouseButton1,true,1)
        task.wait(.075)
        vi:SendMouseButton(at,Enum.UserInputType.MouseButton1,false,1)
        local deadline=os.clock()+2.5
        repeat task.wait(.08) until not nextID or button(nextID) or os.clock()>deadline
        if nextID then assert(button(nextID),id.." failed to reach "..nextID) end
        task.wait(.15)
    end
    local initial=read()
    assert(initial.stage==0 and not initial.premium)
    tap("FlightPass","Free1")
    assert(not button("TestTools") and not button("Test_gold"))
    local track=button("Rewards")
    local function wholeStages(expected)
        local pitch=track.AbsoluteWindowSize.X/6
        local first=math.round(track.CanvasPosition.X/pitch)+1
        if expected then assert(first==expected,"wrong starting stage") end
        local edge=track.Parent:FindFirstChild("PageEdges")
        assert(edge and not edge.Visible,"fade stayed on")
        local left=track.AbsolutePosition.X
        for n=first,first+5 do
            local stage=assert(track:FindFirstChild("Stage"..n))
            assert(math.abs(stage.AbsolutePosition.X-left-(n-first)*pitch)<2,"cut stage "..n)
            assert(math.abs(stage.AbsoluteSize.X-pitch)<2,"column width")
        end
        local notebook=track:FindFirstAncestor("Notebook")
        local margin=notebook.AbsolutePosition.X+notebook.AbsoluteSize.X*140/1920
        for _,id in {"FreeTrack","GoldTrack","Previous","Next"} do
            local p=button(id)
            assert(p.AbsolutePosition.X>margin and p.AbsolutePosition.X+p.AbsoluteSize.X<left,id.." clearance")
        end
    end
    wholeStages(1)
    local at=track.AbsolutePosition+inset+track.AbsoluteSize*Vector2.new(.78,.29)
    vi:SendMousePosition(at)
    task.wait(.1)
    vi:SendPointerAction(at,{Wheel=-1})
    -- Native wheel inertia runs first, then the column settles.
    task.wait(.75)
    local before=track.CanvasPosition.X
    assert(before>0,"wheel")
    wholeStages(2)
    vi:SendMouseButton(at,Enum.UserInputType.MouseButton1,true,1)
    for i=1,12 do
        at-=Vector2.new(27,0)
        vi:SendMousePosition(at)
        task.wait(.025)
    end
    vi:SendMouseButton(at,Enum.UserInputType.MouseButton1,false,1)
    task.wait(.35)
    assert(track.Parent and track.CanvasPosition.X>before+150,"drag")
    wholeStages()
    before=track.CanvasPosition.X
    tap("Next")
    task.wait(.45)
    assert(track.CanvasPosition.X>before,"arrow")
    wholeStages()
    tap("Titles","Title50")
    tap("Title50","FindTitle")
    assert(not button("WearTitle") and not read().unlocked.toybox_title_king)
    tap("PassBack","BuyStages")
    tap("BuyStages","Cancel")
    tap("Cancel","BuyStages")
    assert(read().rev==initial.rev,"cancel")
    for i=1,5 do
        tap("BuyStages","Confirm")
        tap("Confirm","Continue")
        tap("Continue","Free"..i*10)
        local s=read()
        assert(s.stage==i*10 and s.free==s.stage and s.paid==0 and not s.premium)
        assert(s.stock.golden_star==0)
    end
    assert(not button("BuyStages"))
    tap("Wallet","TitleShelf")
    tap("TitleShelf","Title50")
    for _,n in {10,20,30,40,50} do
        tap("Title"..n,"WearTitle")
        tap("WearTitle","Title"..n)
        local id=require(game.ReplicatedStorage.FlyFightPaper.Trial.PassTitles).at(n).id
        assert(read().worn==id)
    end
    tap("WearTitle","Title50")
    assert(read().worn=="")
    tap("PassBack","BuyPremium")
    tap("BuyPremium","Confirm")
    tap("Confirm","Continue")
    tap("Continue","Premium48")
    local s=read()
    assert(s.premium and s.paid==50 and s.stage==50 and s.stock.golden_star==1)
    assert(s.paper==initial.paper+11350)
    assert(not button("BuyPremium") and not button("BuyStages"))
    track=button("Rewards")
    wholeStages(45)
    tap("Premium48","ViewChest")
    tap("PassBack","Premium48")
    track=button("Rewards")
    wholeStages(45)
    return "Six whole stages, margins, wheel, drag, navigation, cancel, five skips, late Premium and Golden Star passed"
end
