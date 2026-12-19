-- One passive hover at a time. Details on touch use the same render path.
local root=game.ReplicatedStorage.FlyFightPaper
local player=game.Players.LocalPlayer
local UI=require(script.Parent.PaperUI)
local Card=require(script.Parent.PilotCard)
local Scenes=require(script.Parent.RewardScene)
local Pass=require(root.Trial.FlightPass)
local Gui=game:GetService("GuiService")
local Run=game:GetService("RunService")
local Preview={}
local function frame(parent,id,x,y,w,h)
    local f=Instance.new("Frame")
    f.Name=id
    f.BackgroundTransparency=1
    f.Position=UDim2.fromOffset(x,y)
    f.Size=UDim2.fromOffset(w,h)
    f.Parent=parent
    return f
end
-- Only the paper mount belongs to the pass. Reuse the scenes across seasons.
local function photo(parent,x,y,w,h,premium,prefix)
    local mount=UI.image(parent,"PhotoMount",prefix[premium and "Plus.png" or "Free.png"],x,y,w,h)
    mount.ScaleType=Enum.ScaleType.Slice
    mount.SliceCenter=Rect.new(48,64,422,364)
    mount.SliceScale=.85
    return mount
end
local function window(parent,x,y,w,h,emote,mystery)
    local edge=frame(parent,"InkBorder",x-5,y-5,w+10,h+10)
    edge.BackgroundTransparency=0
    edge.BackgroundColor3=Color3.fromRGB(38,34,51)
    edge.BorderSizePixel=0
    local host=frame(edge,"RewardPicture",5,5,w,h)
    host.ClipsDescendants=true
    host.BackgroundTransparency=0
    host.BackgroundColor3=Color3.fromRGB(16,20,23)
    if not emote then
        -- Window aisle in Flight Lab, captured without a HUD or players.
        local view=UI.image(host,"FlightLab","rbxasset://textures/flighttest_preview/FlightLabWindow.jpg",0,0,w,h,0)
        view.ScaleType=Enum.ScaleType.Crop
        if not mystery then
            host.BackgroundColor3=Color3.fromRGB(166,198,219)
            view.ImageTransparency=.25
        end
        view.ImageColor3=if mystery then Color3.fromRGB(152,112,183) else Color3.fromRGB(198,212,229)
    end
    return host
end

local function sampleCard(row)
    local pilot=Card.pilot(player.UserId,player.DisplayName)
    local a,b=pilot.choice:match("^([a-z]+):([a-z]+)$")
    local card=row.id and row.id:match("^album_card_(%a+)$")
    local stamp=(row.bundle or row.id or ""):match("^album_stamp_(%a+)$")
    pilot.choice=(card or a or "graph")..":"..(stamp or b or "none")
    return pilot
end

local nextSound=0
local function secret(host,pic)
    local began=os.clock()
    local audio
    if began>=nextSound and (root:GetAttribute("SoundVolume") or 1)>0 then
        nextSound=began+5
        audio=Instance.new("Sound")
        audio.Name="ToyboxTease"
        audio.SoundId="rbxassetid://112106131933308"
        audio.Parent=host
        audio.Volume=0
        audio.PlaybackSpeed=.96
        local filter=Instance.new("EqualizerSoundEffect")
        filter.HighGain=-13
        filter.MidGain=-4
        filter.Parent=audio
    end
    local played=false
    local link=Run.RenderStepped:Connect(function()
        local t=os.clock()-began
        local age=(t%3.25)-.28
        local kick=if age>0 then math.sin(35*age)*math.exp(-7*age) else 0
        if not Gui.ReducedMotionEnabled then pic.Rotation=kick*9 end
        if audio then
            if not played and audio.IsLoaded and t<.62 then
                played=true
                audio.TimePosition=.27
                audio:Play()
            end
            audio.Volume=.26*(root:GetAttribute("SoundVolume") or 1)*math.clamp((1.41-t)/.31,0,1)
            if t>=1.41 then audio:Destroy() audio=nil end
        end
    end)
    return function()
        link:Disconnect()
        if audio then audio:Destroy() end
    end
end

function Preview.new(cover,art,text,prefix)
    local self={}
    local popup,stop,owner,scheduled
    local function close()
        owner=nil
        if scheduled then task.cancel(scheduled) scheduled=nil end
        if stop then stop() stop=nil end
        if popup then popup:Destroy() popup=nil end
    end
    self.close=close
    local function display(parent,row,x,y,w,h)
        local live=row.mystery or (row.kind=="look" and not row.id:match("^album_"))
        local host=if live then window(parent,x,y,w,h,row.role,row.mystery)
            else frame(parent,"RewardPicture",x,y,w,h)
        if row.mystery then
            local icon=art(host,row,0,0,w,h)
            stop=secret(host,icon)
        elseif row.kind=="look" and not row.id:match("^album_") then
            local fallback=art(host,row,w*.25,h*.15,w*.50,h*.7)
            stop=Scenes.open(host,row,function(ok)
                if not host.Parent then return end
                if ok then fallback.Visible=false end
            end)
        elseif row.kind=="look" then
            local pilot=sampleCard(row)
            local card=Card.draw(host,pilot,0,0,w,w*.26,false)
            local pos=UDim2.fromOffset(0,(h-w*.26)/2)
            card.Position=pos
            if not Gui.ReducedMotionEnabled then
                card.Position=pos+UDim2.fromOffset(0,23)
                game:GetService("TweenService"):Create(card,TweenInfo.new(.32,Enum.EasingStyle.Back),{Position=pos}):Play()
            end
        else
            art(host,row,(w-h)*.5,0,h,h)
        end
    end
    function self.detail(card,row,premium)
        local mat=photo(card,38,39,710,435,premium,prefix)
        display(mat,row,41,51,628,338)
    end
    local function show(body,button,row,n,track)
        local scale=body.AbsoluteSize.X/1920
        if scale<=0 then return end
        local center=(button.AbsolutePosition+button.AbsoluteSize*.5-body.AbsolutePosition)/scale
        local w,h=602,513
        local x=if center.X<1080 then center.X+146 else center.X-146-w
        local y=math.clamp(center.Y-h*.5,212,800-h)
        local layer=frame(body,"PrizePreview",x,y,w,h)
        layer.ZIndex=35
        popup=layer
        local shadow=photo(layer,7,11,w,h,track==2,prefix)
        shadow.ImageColor3=Color3.fromRGB(71,40,18)
        shadow.ImageTransparency=.52
        local card=photo(layer,0,0,w,h,track==2,prefix)
        text(card,row.mystery and "Secret prize" or row.name,40,42,w-80,62,47,true)
        display(card,row,45,111,w-90,287)
        local caption=if row.mystery then "We took the batteries out. It still giggles."
            elseif row.emote then (row.role=="leader" and "First place" or "Runner-up").." emote"
            elseif row.bundle=="toybox_snap_attack" then "Includes Snap Attack"
            elseif row.bundle=="toybox_loose_threads" then "Includes Loose Threads"
            else row.label
        text(card,caption,42,408,w-84,54,35)
    end
    function self.bind(body,button,row,n,track,ready)
        if not Pass.previewable(row) then return end
        local function enter()
            if not ready() or owner==button then return end
            close()
            owner=button
            scheduled=task.delay(.29,function()
                scheduled=nil
                if owner==button and button.Parent and ready() then show(body,button,row,n,track)
                else owner=nil end
            end)
        end
        local function leave()
            if owner==button then close() end
        end
        button.MouseEnter:Connect(function()
            if game:GetService("UserInputService"):GetLastInputType()~=Enum.UserInputType.Touch then enter() end
        end)
        button.MouseLeave:Connect(leave)
        button.SelectionGained:Connect(enter)
        button.SelectionLost:Connect(leave)
        button.Destroying:Connect(leave)
    end
    cover:GetPropertyChangedSignal("Visible"):Connect(function() if not cover.Visible then close() end end)
    local layer=cover.Parent
    layer:GetPropertyChangedSignal("Enabled"):Connect(function() if not layer.Enabled then close() end end)
    cover.Destroying:Connect(close)
    return self
end
return Preview
