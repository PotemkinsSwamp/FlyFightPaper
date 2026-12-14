-- A local FlightTest room choice, before the first pilot joins.
local root=game.ReplicatedStorage.FlyFightPaper
local ui=require(script.Parent.PaperUI)
local art=require(root.Shared.UIAssets)
local picker={}
function picker.open(choose)
    if workspace:GetAttribute("RoomBooked") then choose(nil) return end
    local pg=game.Players.LocalPlayer.PlayerGui
    if pg:FindFirstChild("Class trip") then return end
    local screen=Instance.new("ScreenGui")
    screen.Name="Class trip"
    screen.DisplayOrder=90
    screen.ResetOnSpawn=false
    screen.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
    screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local shade=Instance.new("TextButton")
    shade.Text=""
    shade.BackgroundColor3=Color3.fromRGB(15,21,37)
    shade.AutoButtonColor=false
    shade.BackgroundTransparency=.22
    shade.Size=UDim2.fromScale(1,1)
    shade.Parent=screen
    local page=Instance.new("Frame")
    page.AnchorPoint=Vector2.one*.5
    page.Position=UDim2.fromScale(.5,.5)
    page.Size=UDim2.fromOffset(1130,690)
    page.BackgroundTransparency=1
    page.Parent=shade
    local scale=Instance.new("UIScale")
    scale.Parent=page
    local function fit()
        scale.Scale=math.min(shade.AbsoluteSize.X/1190,shade.AbsoluteSize.Y/748,1.42)
    end
    shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    local function slip(label,id,x,y,w,h,angle,action)
        local paper=ui.image(page,label,id,x,y,w,h,angle)
        paper.ScaleType=Enum.ScaleType.Stretch
        if action then
            local hit=Instance.new("TextButton")
            hit.Name=label
            hit.Text=""
            hit.Size=UDim2.fromScale(1,1)
            hit.ZIndex=6
            hit.BackgroundTransparency=1
            hit.Parent=paper
            hit.Activated:Connect(action)
        end
        return paper
    end
    local busy=false
    local solo=false
    local function enter(id)
        if busy then return end
        busy=true
        screen:Destroy()
        choose(id..(solo and "Solo" or ""))
    end
    local head=slip("Title",art.ingame.tapeLabel,252,2,626,116,-1)
    ui.ink(head,"Title","Choose your first map",26,9,574,94,54)
    local function card(id,x,title,note,angle)
        local paper=slip(id,art.ingame.stickyNote,x,130,480,415,angle,function() enter(id) end)
        ui.ink(paper,"Name",title,26,236,428,77,52)
        ui.ink(paper,"Caption",note,30,304,420,56,30)
        return paper
    end
    local lab=card("Lab",62,"Science Lab","Volcano & tunnels",-3)
    local city=card("Town",588,"Classroom City","Towers & trains",3)
    ui.image(city,"Paper plane",art.mainmenu.plane,92,48,296,183,-5)
    local warning=pg:FindFirstChild("Eruption notice")
    local crater=warning and warning:FindFirstChild("Crater",true)
    if crater and crater.ImageContent.Object then
        for _,name in {"Spark","Crater"} do
            local icon=warning:FindFirstChild(name,true):Clone()
            icon.Size=UDim2.fromOffset(202,202)
            icon.Position=UDim2.fromOffset(139,42)
            icon.Parent=lab
        end
    else
        ui.image(lab,"Lab flight",art.mainmenu.plane,92,48,296,183,8)
    end
    local back=slip("Back",art.ingame.tapeLabel,58,565,228,105,-2,function() screen:Destroy() end)
    ui.ink(back,"Text","Back",16,5,196,93,38)
    local caption
    local mode=slip("Flight",art.ingame.stickyWide,312,553,458,128,1,function()
        solo=not solo
        caption.Text=if solo then "Solo flight" else "12-plane match"
    end)
    caption=ui.ink(mode,"Mode","12-plane match",24,15,410,65,38)
    ui.ink(mode,"Hint","Tap to switch",24,73,410,36,25)
    local nextMap=slip("Rotation",art.ingame.tapeLabel,792,565,306,105,-2)
    ui.ink(nextMap,"Next","Maps alternate",10,8,286,87,30)
    screen.Parent=pg
    fit()
end
return picker
