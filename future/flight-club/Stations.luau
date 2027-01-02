local Stations={}
local V=Vector3.new
-- Touch and keyboard access to the game's actual paper screens.
local list={
    {"Shop","shop",-19,9},{"Hangar","hangar",-20,-23},
    {"Rewards","playtime",-19,25},{"Missions","missions",20,26},
    {"Practice","training",21,-23},{"Duels","duel",18.8,12.4},
    {"Observation","watch",0,-20}
}
local sign=Font.new("rbxasset://fonts/families/Kalam.json",Enum.FontWeight.Bold)
function Stations.bind(me,screen,onExit)
    local root=game.ReplicatedStorage.FlyFightPaper
    local menu=require(me.PlayerScripts.FlyFightPaper.MenuController)
    local button=Instance.new("ImageButton")
    button.Name="Station";button.BackgroundTransparency=1
    button.Image="rbxassetid://107829360251744";button.Size=UDim2.fromOffset(245,57)
    button.AnchorPoint=Vector2.new(.5,1);button.Position=UDim2.new(.5,0,1,-20)
    button.Visible=false
    button.Parent=screen
    local line=Instance.new("TextLabel")
    line.Size=UDim2.fromScale(.9,.97)
    line.Position=UDim2.fromScale(.05,.07)
    line.TextScaled=true;line.FontFace=sign;line.TextColor3=Color3.fromRGB(35,25,21)
    line.BackgroundTransparency=1;line.Parent=button
    local nextAction,notice,stopAt
    local function say(message)
        notice=message;stopAt=os.clock()+2
    end
    local function try()
        if not button.Visible then return end
        if nextAction=="training" then
            onExit()
            task.delay(.4,function()require(me.PlayerScripts.FlyFightPaper.Tutorial).choose(function()end)end)
        elseif nextAction=="duel" then say("Local court preview")
        elseif nextAction=="watch" then say("Watch the flyby")
        elseif nextAction then menu.show(nextAction) end
    end
    button.Activated:Connect(try)
    game:GetService("UserInputService").InputBegan:Connect(function(key,used)
        if not used and key.KeyCode==Enum.KeyCode.E and screen.Enabled then try() end
    end)
    local last
    return function(pos,id,enabled)
        if not enabled then button.Visible=false;return end
        local best,title=5.6,nil
        nextAction=nil
        for _,target in list do
            local d=(pos-V(target[3],0,target[4]))*V(1,0,1)
            if d.Magnitude<best then best=d.Magnitude;title=target[1];nextAction=target[2] end
        end
        local mat
        if math.abs(pos.X-18.8)<13.8 then
            for _,k in {-1,1} do
                for _,side in {-1,1} do
                    local x=18.8+6.9*k+2.83*side
                    for _,z in {-7.55,2.105,7.495} do
                        if (V(pos.X,0,pos.Z)-V(x,0,z)).Magnitude<2.35 then
                            title=(if z<0 then "1v1" else "2v2")..(if side==-1 then "  •  Red" else "  •  Blue")
                            nextAction="duel"
                            mat=V(x,.345,z)
                        end
                    end
                end
            end
        end
        if last and last.Parent then last.Color=Color3.fromRGB(255,250,241) end
        last=nil
        if mat then
            local s=workspace:FindFirstChild("Club"..id)
            local f=s and s:FindFirstChild("Duels")
            if f then
                local pt=require(script.Parent.Locations)[id]*(mat*2)
                for _,p in f:GetChildren() do
                    if p.Name=="Round" and p.Size.Y>8.8 and (p.Position-pt).Magnitude<1 then
                        last=p;p.Color=Color3.fromRGB(255,212,43);break
                    end
                end
            end
        end
        button.Visible=title~=nil
        if title then line.Text=if notice and os.clock()<stopAt then notice else title end
    end
end
return Stations
