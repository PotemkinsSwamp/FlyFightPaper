-- Edit-mode look at the rider: two crafts side by side, hanging on (left) and waving (right). Leaves a model "NoobTest".
local TIMES = { 0.11, 0.11 } -- the moment in the flap / wave shown
local Root = game.ReplicatedStorage.FlyFightPaper
local old = workspace:FindFirstChild("NoobTest") if old then old:Destroy() end
local source = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.NoobRider:Clone()
source.Name = "NoobRiderLook" source.Parent = Root
local ok, Rider = pcall(require, source)
source:Destroy()
assert(ok, Rider)
local riders = {}
local holder = Instance.new("Model") holder.Name = "NoobTest"
local asset = game:GetService("InsertService"):LoadAsset(102187841395823)
local mesh = asset:FindFirstChildWhichIsA("MeshPart", true)
local back = Instance.new("Part") back.Name = "Back" back.Anchored = true back.CanCollide = false
back.Size = Vector3.new(400, 1, 400) back.CFrame = CFrame.new(0, 2960, 0)
back.Color = Color3.fromRGB(117, 190, 250) back.Material = Enum.Material.SmoothPlastic back.Parent = holder
for i, blend in { 0, 1 } do
	local model = Instance.new("Model") model.Name = "Craft" .. i
	local appearance = Instance.new("Folder") appearance.Name = "Appearance" appearance.Parent = model
	local piece = mesh:Clone()
	piece.Name = "Skin-whole" piece.Anchored = true piece.CanCollide = false
	piece.CFrame = CFrame.new((i - 1.5) * 14, 3000, 0) * CFrame.new(0, 0.21427, 0)
	Root.Assets.SkinLooks.noob_blade.Shape:Clone().Parent = piece
	piece.Parent = appearance
	model.Parent = holder
	local w = Rider.wear(model, piece, Vector3.new(0, 0.21427, 0), true)
	Rider.show(w, blend, TIMES[i])
	riders[i] = w
end
_G.NoobLook = { Rider = Rider, riders = riders }
asset:Destroy()
holder.Parent = workspace
return "built"
