-- Run with the Studio client connection at the combined test's fresh main menu.
-- Exercise actual hit targets. Never call menu.updateOne to test a button.
local run=game:GetService("RunService")
assert(game.PlaceId==133648410552438 and game.GameId==10797881360 and run:IsStudio() and run:IsClient())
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
local function journal(active)
    local cover=gui.MyProfile.Cover
    local leaf=assert(cover:FindFirstChild("Journal leaf",true))
    for _,name in {"Titles","Album goals","Prestige"} do
        local tab=assert(leaf.Parent:FindFirstChild(name))
        local above=tab.ZIndex>leaf.ZIndex
        assert(above==(name==active) and tab.ZIndex~=leaf.ZIndex,"Wrong page order for "..name)
        assert(tab.AbsolutePosition.Y<leaf.AbsolutePosition.Y and tab.AbsolutePosition.Y+tab.AbsoluteSize.Y>leaf.AbsolutePosition.Y)
    end
    assert(not leaf.Parent:FindFirstChild("Pin",true),"Pins on journal")
    local card=leaf.Parent:FindFirstChild("Award_wings",true) or leaf.Parent:FindFirstChild("Prize1",true)
        or leaf.Parent:FindFirstChild("Album_album_card_plane",true)
    assert(card.Mount:GetAttribute("Paper") and card["Construction paper"]:GetAttribute("Paper"))
end
tap("Achievements","Award_wings")
journal("Titles")
local function row(n,key)
    local list=assert(gui.MyProfile.Cover:FindFirstChild(key or "TitleList",true))
    assert(list:GetAttribute("Row")==n,"Expected row "..n.." got "..tostring(list:GetAttribute("Row")))
end
row(1)
-- These are real button presses with a normal locked account. The viewer
-- must start one scene, replace it on a tab change and release it on Back.
local function live()
    local cover=gui.MyProfile.Cover
    local view=assert(cover:FindFirstChild("LivePrize",true))
    local untilReady=os.clock()+12
    repeat task.wait(.05) until view.Visible or not view.Parent or os.clock()>untilReady
    assert(view.Parent and view.Visible and view.CurrentCamera,"Missing live reward")
    local count=0
    for _,obj in cover:GetDescendants() do
        if obj.Name=="LivePrize" then count+=1 end
    end
    assert(count==1,"Multiple reward scenes")
    return view
end
local function capturedPieces(view)
    -- The old preview drew hard circles in front of the chessmen.
    local layers,visible,models=0,0,{}
    for _,part in view.WorldModel.TrailPreview:GetDescendants() do
        if part.Name=="EmeraldMist" then
            local decal=part:FindFirstChildOfClass("Decal")
            assert(part.Transparency==1 and decal and decal.Texture=="rbxasset://textures/particles/smoke_main.dds","Wrong emerald plume")
            layers+=1
            if decal.Transparency<1 then visible+=1 end
        elseif part:IsA("MeshPart") and part.Transparency<1 then
            models[part.Name]=true
        end
    end
    assert(layers==20 and visible>0,"Missing smoke")
    assert(models.Knight and models.Pawn and models.Rook,"Missing chessmen")
end
tap("Skin sets","Award_ink_legend")
row(10)
for _,set in {"ink","crown","nova"} do
    tap("Preview_"..set.."_legend","View1")
    local last=live()
    for i=2,3 do
        tap("View"..i,"LiveScene")
        assert(not last.Parent,"Retained previous viewport")
        last=live()
        if set=="crown" and i==2 then capturedPieces(last) end
    end
    tap("Back","TitleList")
    assert(not last.Parent and not gui.MyProfile.Cover:FindFirstChild("RewardSet",true))
    row(10)
end
tap("Trails","Award_ink_rush")
row(9)
tap("Preview_ink_rush","View2")
live()
tap("Back","TitleList")
row(9)
tap("Jump","Award_wings")
row(1)
for i=2,4 do tap("Down >","Award_wings") row(i) end
tap("Jump","Award_air_mail") row(5)
tap("Down >","Award_storm_chaser") row(6)
tap("Jump","Award_runway") row(7)
local careerList=gui.MyProfile.Cover:FindFirstChild("TitleList",true)
local titles=0
for _,goal in require(game.ReplicatedStorage.FlyFightPaper.Trial.Achievements).rows do
    if not goal.prize or goal.look then continue end
    titles+=1
    local card=assert(careerList:FindFirstChild("Award_"..goal.id,true))
    assert(card:FindFirstChild("TitleStar") and not card:FindFirstChild("Prize"))
    for _,v in card:GetDescendants() do
        if v:IsA("TextLabel") then
            assert(not v.Text:find(goal.item,1,true) and not v.Text:find("reserved") and not v.Text:find("Planned"),goal.id)
        end
    end
end
assert(titles==6)
for i=8,10 do tap("Down >","Award_globe") row(i) end
tap("< Up","Award_ink_rush") row(9)
tap("Jump","Award_wings") row(1)
tap("Album goals","Album_album_card_plane")
journal("Album goals")
local album=gui.MyProfile.Cover:FindFirstChild("AlbumList",true)
local goals=require(game.ReplicatedStorage.FlyFightPaper.Trial.Achievements)
local sections=goals.albumRows(goals.album)
for i,section in sections do
    if i>1 then tap("Down >","AlbumList") end
    row(i,"AlbumList")
    local holder=assert(album:FindFirstChild("Section_"..i))
    assert(math.abs(holder.AbsolutePosition.Y-album.AbsolutePosition.Y)<3,"row offset "..i)
    for _,goal in section.items do
        local card=assert(holder:FindFirstChild("Album_"..goal.id))
        local inset=card.AbsolutePosition-album.AbsolutePosition
        local edge=album.AbsoluteWindowSize-inset-card.AbsoluteSize
        assert(math.min(inset.X,inset.Y,edge.X,edge.Y)>=0,"clipped "..goal.id)
    end
end
tap("Jump","AlbumList") row(1,"AlbumList")
tap("Jump","AlbumList") row(#sections,"AlbumList")
tap("< Up","AlbumList") row(#sections-1,"AlbumList")
tap("Titles","Award_wings") row(1)
tap("My profile","Rank badges")
tap("Prestige","How to Prestige")
journal("Prestige")
local balance=game.ReplicatedStorage.FlyFightPaper.Trial.Preview:InvokeServer("read").tokens
if balance.part+balance.gear>0 then
    tap("Tokens","Part tokens")
    tap("Part tokens","Filter_body")
    for _,name in {"body","nose","wings","tail"} do tap("Filter_"..name,"Filter_body") end
    tap("Token wallet","Gear tokens")
    tap("Gear tokens","Filter_heavy")
    for _,name in {"light","medium","heavy"} do tap("Filter_"..name,"Filter_heavy") end
    tap("Token wallet","Back to board")
    tap("Back to board","How to Prestige")
else
    assert(not gui.MyProfile.Cover:FindFirstChild("Tokens",true),"Empty token button")
    if balance.used>0 then
        tap("My unlocks","Reset tokens")
        tap("Back to board","How to Prestige")
    end
end
tap("How to Prestige","Back to board")
tap("My profile","Rank badges")
tap("Level rewards","Earlier")
tap("Earlier","Later")
tap("Later","Earlier")
tap("Achievements","Award_wings")
return presses.." journal and award buttons passed"
