-- Local ThreeMaps inspector. The chase camera continues updating underneath
-- so switching back and computing the pilot's aim never use the orbit view.
local player=game:GetService("Players").LocalPlayer
local button=Enum.UserInputType.MouseButton2
local studio=RunService:IsStudio() and game.PlaceId==0
local Orbit={}
local active,dragging,deskLock=false,false,false
local yaw,pitch,zoom
local radius,lastPlane,lastLife
local ignoreUntil=0

function Orbit.available()
    return studio and player:GetAttribute("Dev")==true and Input.MouseEnabled
end
function Orbit.enabled()
    return Orbit.available() and player:GetAttribute("DevOrbit")==true
end
local function release()
    if dragging then ignoreUntil=os.clock()+.05 end
    dragging=false
    if deskLock and Input.MouseBehavior==Enum.MouseBehavior.LockCurrentPosition then
        Input.MouseBehavior=Enum.MouseBehavior.Default
    end
    deskLock=false
end
function Orbit.suspend()
    release()
    active,radius,lastPlane,Orbit.eye=false,nil,nil,nil
end
local function reset()
    Orbit.suspend()
    -- Front quarter, slightly below the wings so the underwing art shows.
    yaw,pitch,zoom=math.rad(157),math.rad(-7),24
end
reset()
function Orbit.set(on)
    if not Orbit.available() then return end
    player:SetAttribute("DevOrbit",on==true)
end
function Orbit.blocksAim()
    return dragging or os.clock()<ignoreUntil
end
function Orbit.ownsRightClick()
    return Orbit.enabled() and (active or dragging)
end
local function eligible(plane)
    if not (Orbit.enabled() and plane and plane.Parent and player:GetAttribute("InMatch")) then return false end
    local state=plane:GetAttribute("State")
    if state~="FLYING" and state~="DESK" then return false end
    if plane:GetAttribute("Held") or plane:GetAttribute("InHand") or plane:GetAttribute("Pinned") then return false end
    return not (Root:GetAttribute("OverlayOpen") or Root:GetAttribute("PhotoMode")
        or Root:GetAttribute("LensCovered") or player:GetAttribute("DevCamera") or Input:GetFocusedTextBox())
end
-- The desk plane has an invisible launch button. Roblox reports right-click
-- and wheel over it as handled, even though Launch only uses left-click/touch.
-- Accept that control alone. Keep unrelated buttons and overlays in charge.
local function overLaunch()
    if not active or not lastPlane or lastPlane:GetAttribute("State")~="DESK" then return false end
    local gui=player:FindFirstChildOfClass("PlayerGui")
    local layer=gui and gui:FindFirstChild("DeskHangar")
    local cover=layer and layer:FindFirstChild("Cover")
    local row=cover and cover:FindFirstChild("Row")
    local launch=row and row:FindFirstChild("Launch")
    if not launch or not cover.Visible then return false end
    local pos=Input:GetMouseLocation()
    for _,g in gui:GetGuiObjectsAtPosition(pos.X,pos.Y) do
        if g.Active then return g==launch end
    end
    return false
end
local function startDrag()
    if not (active and eligible(lastPlane)) then return end
    dragging=true
    if lastPlane:GetAttribute("State")=="DESK" then
        deskLock=true
        Input.MouseBehavior=Enum.MouseBehavior.LockCurrentPosition
    end
end
local function drag(delta)
    if not dragging then return end
    local sensitivity=math.rad(.32)
    yaw=(yaw-delta.X*sensitivity)%(math.pi*2)
    pitch=math.clamp(pitch+delta.Y*sensitivity,-math.rad(87),math.rad(87))
end
local function wheel(delta)
    zoom=math.clamp(zoom*math.exp(-.14*delta),10,65)
end
function Orbit.view(plane,body,camera,dt,params)
    if not eligible(plane) then Orbit.suspend() return false end
    local life=plane:GetAttribute("Life")
    if plane~=lastPlane or life~=lastLife then
        release()
        lastPlane,lastLife,radius=plane,life,nil
    end
    active=true
    Orbit.eye=camera.CFrame.Position
    if dragging and deskLock then
        if plane:GetAttribute("State")=="DESK" then Input.MouseBehavior=Enum.MouseBehavior.LockCurrentPosition
        else release() end
    end
    local pivot=body.CFrame
    local rotation=pivot.Rotation*CFrame.Angles(0,yaw,0)*CFrame.Angles(-pitch,0,0)
    local offset=-rotation.LookVector*zoom
    local hit=workspace:Spherecast(pivot.Position,.65,offset,params)
    local limit=hit and math.max(1.5,hit.Distance-.4) or zoom
    radius=radius and math.min(limit,radius+dt*55) or limit
    camera.CFrame=CFrame.new(pivot.Position)*rotation*CFrame.new(0,0,radius)
    camera.FieldOfView=48
    return true
end
local started=false
function Orbit.start()
    if not studio or started then return end
    started=true
    player:GetAttributeChangedSignal("DevOrbit"):Connect(reset)
    player:GetAttributeChangedSignal("InMatch"):Connect(function()
        if not player:GetAttribute("InMatch") then Orbit.set(false) end
    end)
    Input.WindowFocusReleased:Connect(release)
    Input.InputBegan:Connect(function(input,processed)
        if Input:GetFocusedTextBox() then return end
        if input.UserInputType==button then
            if not processed or overLaunch() then startDrag() end
            return
        end
        if processed then return end
        if input.KeyCode==Enum.KeyCode.V then Orbit.set(not Orbit.enabled())
        elseif input.KeyCode==Enum.KeyCode.F6 or input.KeyCode==Enum.KeyCode.F10
            or (input.KeyCode==Enum.KeyCode.F8 and Input:IsKeyDown(Enum.KeyCode.LeftShift)) then
            Orbit.set(false)
        end
    end)
    Input.InputChanged:Connect(function(input,processed)
        if input.UserInputType==Enum.UserInputType.MouseMovement and dragging then
            drag(input.Delta)
        elseif input.UserInputType==Enum.UserInputType.MouseWheel and active and (not processed or overLaunch()) then
            wheel(input.Position.Z)
        end
    end)
    Input.InputEnded:Connect(function(input)
        if input.UserInputType==button then release() end
    end)
end
return Orbit
