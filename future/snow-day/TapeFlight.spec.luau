-- Studio server check. The copy carries the current plane's collision
-- pieces through the roll without moving the live player or triggering boosts.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local root=game.ReplicatedStorage.FlyFightPaper
local rules=require(root.Shared.FlightRules)
local original=workspace.Planes:FindFirstChild(tostring(game.Players:GetPlayers()[1].UserId))
local marker=workspace.SpeedPickups.SpeedPickup14
local center=marker.Position
local model=Instance.new("Model")
local body=Instance.new("Part")
body.Name="Root"
body.Size=original.Root.Size
body.Anchored,body.CanCollide,body.Transparency=true,false,1
body.Parent=model
model.PrimaryPart=body
model:SetAttribute("ContactSize",original:GetAttribute("ContactSize"))
local hulls=original.Colliders:Clone()
for _,p in hulls:GetChildren() do
	p:ClearAllChildren()
	p.Anchored=true
	p.CFrame=original.Root.CFrame:ToObjectSpace(p.CFrame)
end
hulls.Parent=model
model.Name="TapeRollFit"
local overlap=OverlapParams.new()
overlap.FilterType=Enum.RaycastFilterType.Include
overlap.FilterDescendantsInstances={workspace.Arena}
overlap.RespectCanCollide=true
local single=RaycastParams.new()
single.FilterType=Enum.RaycastFilterType.Include
single.RespectCanCollide=true
model.Parent=workspace
local passes,touches=0,0
local details={}
for _,sign in {-1,1} do
	local heading=Vector3.zAxis*sign
	for _,x in {0,-11.38,11.38,21,-21} do
		for _,angle in {0,35,-35,80} do
			local blocked
			for z=-45,45,2.5 do
				local point=center+Vector3.xAxis*x+heading*z
				model:PivotTo(CFrame.lookAt(point,point+heading)*CFrame.Angles(0,0,math.rad(angle)))
				local part=rules.contact(model,heading,overlap,single)
				if part then blocked=part.Name break end
			end
			if math.abs(x)<15 then
				if blocked then table.insert(details,{sign,x,angle,blocked}) else passes+=1 end
			elseif blocked then touches+=1 end
		end
	end
end
model:Destroy()
assert(passes==24 and touches>0,"clearance or rim check failed for the equipped plane")
return {passes=passes,touches=touches,failed=details,at=tostring(center),hull=tostring(original:GetAttribute("ContactSize"))}
