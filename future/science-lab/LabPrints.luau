-- One local atlas for the classroom's paper cutouts. No network or asset IDs.
local Encoding = game:GetService("EncodingService")
local Assets = game:GetService("AssetService")
local function printRoom(setArt)
    local chunks = {}
    for i = 1, tonumber(script:WaitForChild("Count").Value) do
        chunks[i] = script:WaitForChild(tostring(i)).Value
    end
    local image = assert(Assets:CreateEditableImage({Size=Vector2.new(1020,1020)}), "No room for lab prints")
    local packed = Encoding:Base64Decode(buffer.fromstring(table.concat(chunks)))
    local rgba = Encoding:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
    assert(buffer.len(rgba) == 1020*1020*4)
    image:WritePixelsBuffer(Vector2.zero,image.Size,rgba)
    local content = Content.fromObject(image)
    if setArt then setArt(content) end
    local function apply(part)
        local index = tonumber(part.Name:match("^Paper art (%d+)$"))
        if not index or not part:IsA("BasePart") or part:FindFirstChild("Paper print") then return end
        local gui = Instance.new("SurfaceGui")
        gui.Name = "Paper print"
        gui.Face = Enum.NormalId.Back
        gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
        gui.CanvasSize = Vector2.new(204,204)
        gui.LightInfluence = .23
        local label = Instance.new("ImageLabel")
        label.Size = UDim2.fromScale(1,1)
        label.BackgroundTransparency = 1
        label.ImageRectOffset = Vector2.new(index%5*204+1,math.floor(index/5)*204+1)
        label.ImageRectSize = Vector2.new(202,202)
        label.ImageContent = content
        label.Parent = gui
        gui.Parent = part
        local fallback = part:FindFirstChild("Printing")
        if fallback then fallback.Enabled = false end
    end
    local arena = workspace:WaitForChild("Arena")
    local mounted={}
    local function mount(group)
        if mounted[group] then return end
        if group.Name=="Elements" or group.Name=="Fair board"
            or group.Name=="Spectrum" or group.Name=="Fair pennants" or group.Name:match("^Desk kit ") then
            mounted[group]=true
            group.ChildAdded:Connect(apply)
            for _,part in group:GetChildren() do apply(part) end
        end
    end
    arena.ChildAdded:Connect(mount)
    for _,group in arena:GetChildren() do mount(group) end
end
return printRoom
