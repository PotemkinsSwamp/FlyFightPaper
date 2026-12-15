-- Run in SnowDay-FlightTest Edit or Server. Use the visible mesh surfaces
-- as the reference rather than relying on the collision setting's name.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local arena=workspace.Arena
local pickup=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).world.speed_pickups.spots[14]
local center=Vector3.new(table.unpack(pickup.at))
local filter=RaycastParams.new()
filter.FilterType=Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances={arena}
filter.RespectCanCollide=true
local meshes={}
for _,part in arena.CityToys:GetChildren() do
	if not part.Name:match("^tape%-roll%-tower/%d+%-topper") then continue end
	assert(not part.CanCollide and not part.CanQuery)
	local mesh=game:GetService("AssetService"):CreateEditableMeshAsync(part.MeshContent,{FixedSize=true})
	table.insert(meshes,{mesh=mesh,frame=part.CFrame,ratio=mesh:GetSize()/part.Size})
end
assert(#meshes==4)
local function visible(origin,direction)
	local nearest=math.huge
	for _,m in meshes do
		local _,point=m.mesh:RaycastLocal(m.frame:PointToObjectSpace(origin)*m.ratio+m.mesh:GetCenter(),
			m.frame:VectorToObjectSpace(direction)*m.ratio)
		if point then
			local world=m.frame:PointToWorldSpace((point-m.mesh:GetCenter())/m.ratio)
			nearest=math.min(nearest,(world-origin).Magnitude)
		end
	end
	return nearest
end
local minGap,maxGap,solid,clear,blocked=math.huge,-math.huge,0,0,0
for i=0,179 do
	local a=math.rad(i*2)
	local outward=Vector3.new(math.cos(a),math.sin(a),0)
	for _,z in {-12.1,-11,-10,-9,-8,-4,0,4,8,9,10,11,12.1} do
		local pos=center+Vector3.zAxis*z
		local hit=workspace:Raycast(pos,outward*36,filter)
		assert(hit and hit.Instance:IsDescendantOf(arena.TapeRollContact),"missing rim")
		local distance=visible(pos,outward*36)
		assert(distance>22 and distance<26,"wrong roll projection")
		minGap=math.min(minGap,hit.Distance-distance)
		maxGap=math.max(maxGap,hit.Distance-distance)
	end
	for _,sign in {-1,1} do
		for _,radius in {0,12,20,22,23,24,25,26,30,36,41} do
			local pos=center+outward*radius+Vector3.zAxis*sign*60
			local dir=Vector3.zAxis*sign*-120
			local painted=visible(pos,dir)
			local hit=workspace:Raycast(pos,dir,filter)
			if painted==math.huge then
				clear+=1
				if hit then blocked+=1 end
			elseif radius>=26 then
				assert(hit,"gap through tape")
				solid+=1
			end
		end
	end
end
for _,m in meshes do m.mesh:Destroy() end
assert(clear>1500 and solid>=1440,"insufficient coverage")
assert(blocked==0 and minGap>=-.02 and maxGap<1,"collision no longer follows the visible tape")
return {clear=clear,solid=solid,blocked=blocked,minGap=minGap,maxGap=maxGap}
