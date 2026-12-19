-- The shortcut belongs to this local Studio rehearsal only.
local root=game.ReplicatedStorage.FlyFightPaper
local me=game.Players.LocalPlayer
local ballot=require(root.Trial.RoomBallot)
return function(gui,corner,list,button)
	if game.PlaceId~=0 or not game:GetService("RunService"):IsStudio() then return end
	local toggle=button(gui,"Maps",Color3.fromRGB(28,79,112))
	toggle.Name="Maps"
	toggle.AnchorPoint=Vector2.one
	toggle.Position=UDim2.new(1,-69,1,0)
	toggle.Size=UDim2.fromOffset(84,48)
	local pane=Instance.new("Frame")
	pane.Name="Destinations"
	pane.AnchorPoint=Vector2.one
	pane.Size=UDim2.fromOffset(244,216)
	pane.Position=UDim2.new(1,-6,1,-55)
	pane.BackgroundColor3=Color3.fromRGB(36,28,26)
	pane.Visible=false
	pane.Parent=gui
	Instance.new("UICorner",pane)
	local rows={}
	local phase
	local eruption=button(pane,"Test eruption",Color3.fromRGB(152,61,28))
	eruption.Name="TestEruption"
	eruption.Position=UDim2.fromOffset(6,214)
	eruption.Size=UDim2.fromOffset(232,48)
	eruption.Activated:Connect(function()
		if not toggle.Visible or workspace:GetAttribute("ActiveRoom")~="Lab" then return end
		pane.Visible=false
		root.RoundAction:FireServer("devEruption")
	end)
	local desk
	local function update()
		local compact=gui.AbsoluteSize.Y<520
		local overlay=root:GetAttribute("OverlayOpen")
		-- Leave the binder tabs and the desk's bottom-right controls clear.
		local left=compact and (overlay or not me:GetAttribute("InMatch") or desk and desk.Visible)
		-- In flight, keep both thumb areas clear. The scoreboard uses the full bottom row.
		corner.Visible=not root:GetAttribute("WinnersMoment") and not (compact and root:GetAttribute("StandingsOpen"))
		if compact and not left then
			corner.Position=UDim2.new(.5,-12,1,0)
			toggle.Position=UDim2.new(.5,77,1,0)
		else
			corner.Position=if left then UDim2.new(0,64,1,0) else UDim2.fromScale(1,1)
			toggle.Position=if left then UDim2.new(0,153,1,0) else UDim2.new(1,-69,1,0)
		end
		local lab=workspace:GetAttribute("ActiveRoom")=="Lab"
		eruption.Visible=lab
		pane.Size=UDim2.fromOffset(244,lab and 268 or 216)
		eruption.Text=if workspace.Arena:GetAttribute("EruptionAt") then "Eruption active" else "Test eruption"
		toggle.Visible=corner.Visible and me:GetAttribute("InMatch")==true and phase=="ACTIVE"
			and not overlay and not root:GetAttribute("RoomTrip") and not root:GetAttribute("Cutscene")
		if not toggle.Visible or list.Visible then pane.Visible=false end
		for id,b in rows do
			local here=workspace:GetAttribute("ActiveRoom")==id
			b.Text=ballot.names[id]..(if here then "  (here)" else "")
			b.BackgroundColor3=if here then Color3.fromRGB(80,78,76) else Color3.fromRGB(39,77,122)
			b.AutoButtonColor=not here
		end
	end
	for i,id in {"Town","Snow","Lab"} do
		local b=button(pane,ballot.names[id],Color3.fromRGB(39,77,122))
		b.Name=id
		b.Position=UDim2.fromOffset(6,6+52*(i-1))
		b.Size=UDim2.fromOffset(232,48)
		rows[id]=b
		b.Activated:Connect(function()
			if id==workspace:GetAttribute("ActiveRoom") or not toggle.Visible then return end
			pane.Visible=false
			root.RoundAction:FireServer("devTravel",id)
		end)
	end
	local ballotTest=button(pane,"Test vote",Color3.fromRGB(36,106,78))
	ballotTest.Name="TestVote"
	ballotTest.Position=UDim2.fromOffset(6,162)
	ballotTest.Size=UDim2.fromOffset(232,48)
	ballotTest.Activated:Connect(function()
		if not toggle.Visible then return end
		pane.Visible=false
		root.RoundAction:FireServer("devBallot")
	end)
	toggle.Activated:Connect(function()
		list.Visible=false
		pane.Visible=not pane.Visible
		update()
	end)
	root.RoundView.OnClientEvent:Connect(function(snapshot)
		if phase~=snapshot.phase then phase=snapshot.phase update() end
	end)
	for _,key in {"RoomTrip","Cutscene","OverlayOpen","StandingsOpen","WinnersMoment"} do root:GetAttributeChangedSignal(key):Connect(update) end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	task.spawn(function()
		local layer=me.PlayerGui:WaitForChild("DeskHangar",30)
		desk=layer and layer:WaitForChild("Cover",10)
		if desk then desk:GetPropertyChangedSignal("Visible"):Connect(update) update() end
	end)
	me:GetAttributeChangedSignal("InMatch"):Connect(update)
	corner:GetPropertyChangedSignal("Visible"):Connect(update)
	list:GetPropertyChangedSignal("Visible"):Connect(update)
	workspace:GetAttributeChangedSignal("ActiveRoom"):Connect(update)
	workspace.Arena:GetAttributeChangedSignal("EruptionAt"):Connect(update)
	update()
end
