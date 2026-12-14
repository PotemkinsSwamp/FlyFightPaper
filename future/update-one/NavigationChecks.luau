-- Run with the Studio client connection at the combined test's fresh main menu.
-- Exercise actual hit targets. Never call menu.updateOne to test a button.
local run=game:GetService("RunService")
assert(game.PlaceId==0 and run:IsStudio() and run:IsClient())
local gui=game.Players.LocalPlayer.PlayerGui
assert(game.ReplicatedStorage.FlyFightPaper.Trial:FindFirstChild("Achievements"))
local vi=game:GetService("UserInputService"):CreateVirtualInput()
local function tap(name,expected)
    local screen=if name=="MyProfile" then gui.MenuBoard else gui.MyProfile
    local cover=screen.Cover
    assert(cover.Visible,name.." hidden")
    local area=cover.AbsolutePosition
    for _,page in {"Sheet","Backdrop"} do
        local frame=cover[page]
        local left=frame.AbsolutePosition-area
        local right=cover.AbsoluteSize-left-frame.AbsoluteSize
        if page=="Sheet" or not game:GetService("UserInputService").TouchEnabled then
            assert(math.min(left.X,left.Y,right.X,right.Y)>=-2,name.." cropped "..page)
        end
    end
    local b=assert(cover:FindFirstChild(name,true),name)
    assert(b:IsA("GuiButton"))
    local pos=b.AbsolutePosition+b.AbsoluteSize/2+game:GetService("GuiService"):GetGuiInset()
    vi:SendMouseButton(pos,Enum.UserInputType.MouseButton1,true,1)
    task.wait(.09)
    vi:SendMouseButton(pos,Enum.UserInputType.MouseButton1,false,1)
    local deadline=os.clock()+3
    repeat
        task.wait(.08)
        local profile=gui:FindFirstChild("MyProfile")
        if profile and profile.Cover.Visible and profile.Cover:FindFirstChild(expected,true) then
            task.wait(.3)
            return
        end
    until os.clock()>deadline
    error(name.." did not open "..expected)
end
tap("MyProfile","Rank badges")
tap("Achievements","Award_wings")
tap("Matches","Award_bell")
tap("Collecting","Award_box")
tap("Milestones","Award_gift")
tap("Flying","Award_wings")
tap("Career goals","Award_runway")
tap("Hangar","Award_globe")
tap("Trails","Award_ink_rush")
tap("Skins","Award_ink_legend")
tap("Desk","Award_runway")
tap("Album goals","Album_album_card_plane")
tap("Explorer","Album_album_card_duck")
tap("Space","Album_album_card_planet")
tap("Teamwork","Album_album_card_bee")
tap("Streaks","Album_album_card_lava")
tap("Arcade","Album_album_card_arcade")
tap("Takeoff","Album_album_stamp_rocket")
tap("Starter titles","Award_wings")
tap("My profile","Rank badges")
tap("Prestige","How to Prestige")
tap("How to Prestige","Back to board")
tap("My profile","Rank badges")
tap("Level rewards","Earlier")
tap("Achievements","Award_wings")
return "All twenty-five buttons passed"
