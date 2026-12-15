-- Run with the Studio client connection at the combined test's fresh main menu.
-- Exercise actual hit targets. Never call menu.updateOne to test a button.
local run=game:GetService("RunService")
assert(game.PlaceId==0 and run:IsStudio() and run:IsClient())
local gui=game.Players.LocalPlayer.PlayerGui
assert(game.ReplicatedStorage.FlyFightPaper.Trial:FindFirstChild("Achievements"))
local vi=game:GetService("UserInputService"):CreateVirtualInput()
local presses=0
local function tap(name,expected)
    presses+=1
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
            -- The first open animates from 94% through 101% before resting.
            -- Wait for the sheet to reach the same size as its safe-area fit.
            -- Keep the full bounds check before every tap.
            if name=="MyProfile" then
                local sheet=profile.Cover.Sheet
                local stable=0
                repeat
                    run.PreRender:Wait()
                    local size=gui.SafeArea.AbsoluteSize
                    local target=math.min(size.X/1920,size.Y/1080)
                    local delta=sheet.AbsoluteSize-Vector2.new(1920,1080)*target
                    stable=if delta.Magnitude<1 then stable+1 else 0
                until stable>=3 or os.clock()>deadline
                assert(stable>=3,"Profile did not settle at its safe-area size")
            end
            task.wait(.3)
            return
        end
    until os.clock()>deadline
    error(name.." did not open "..expected)
end
tap("MyProfile","Rank badges")
tap("More stats","Flight log")
tap("Flight log","More stats")
tap("Rank badges","Clear preview")
tap("My profile","Rank badges")
tap("My perks","See examples")
tap("My profile","Rank badges")
for _,shortcut in {"Pilot album","Titles","EditPilotCard","EditPilotTitle"} do
    tap(shortcut,"PilotAlbum")
    tap("Back","Rank badges")
end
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
tap("Earlier","Later")
tap("Later","Earlier")
tap("Achievements","Award_wings")
return presses.." journal and award buttons passed"
