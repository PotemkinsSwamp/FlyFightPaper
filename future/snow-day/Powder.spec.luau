-- Client only. A raised triangular patch in a rotated, scaled placement.
-- Nothing is added to the room and the real plane stays under player control.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local P=require(game.ReplicatedStorage.FlyFightPaper.Trial.Powder)
local m=game:GetService("AssetService"):CreateEditableMesh()
local a=m:AddVertex(Vector3.new(-5,0,-5))
local b=m:AddVertex(Vector3.new(0,0,5))
local c=m:AddVertex(Vector3.new(5,0,-5))
m:AddTriangle(a,b,c)
local folder=Instance.new("Folder")
local part=Instance.new("Part")
part.Material=Enum.Material.Snow
part.Size=Vector3.new(20,1,20)
part.CFrame=CFrame.new(100,108,-99)*CFrame.Angles(0,math.pi*.5,0)
part.Parent=folder
local index=P.new(folder)
index.add(part,m,2)
local function on(x,y,z) return part.CFrame*Vector3.new(x,y,z) end
local function ray(x,z) return index.probe(on(x,8,z),on(x,-8,z)) end
assert(ray(0,0) and ray(0,8) and ray(-8,-8))
assert(not ray(8,7) and not ray(0,14))
local size=Vector3.new(14,6,16)
local function pass(high,low,crash)
	return P.trace(index,CFrame.new(on(0,high,0)),CFrame.new(on(0,low,0)),size,crash)
end
assert(pass(6,2,false) and pass(18,-5,true))
assert(not pass(16,14,false))
part.Parent=nil
assert(not ray(0,0))
part.Material=Enum.Material.Ice
part.Parent=folder
local frozen=P.new(folder)
frozen.add(part,m,2)
assert(not frozen.probe(on(0,8,0),on(0,-8,0)))
m:Destroy()
folder:Destroy()
return "Passed"
