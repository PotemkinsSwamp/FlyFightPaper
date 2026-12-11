-- Run on the Play client. J changes the view of your own flying plane: player (the game's own camera), follower
-- (further back, as someone chasing you sees it), side (out to one side and back, the whole trail in view).
-- _G.Views.stop() ends it; _G.Views.set(n) picks a view (0, 1, 2).
local rs=game:GetService("RunService")
local player=game.Players.LocalPlayer
if _G.Views then _G.Views.stop() end
local C,V=CFrame.new,Vector3.new
local NAMES={[0]="Player view",[1]="Follower view",[2]="Side view"}
local mode,trail=0,{}
local gui=Instance.new("ScreenGui")
gui.Name="TrailViews" gui.ResetOnSpawn=false gui.DisplayOrder=50 gui.Parent=player.PlayerGui
local label=Instance.new("TextLabel")
label.AnchorPoint=Vector2.new(.5,0) label.Position=UDim2.new(.5,0,0,78) label.Size=UDim2.fromOffset(360,34)
label.BackgroundColor3=Color3.fromRGB(20,20,20) label.BackgroundTransparency=.25 label.TextColor3=Color3.new(1,1,1)
label.Font=Enum.Font.GothamBold label.TextSize=18 label.Parent=gui
local function show() label.Text=NAMES[mode].."   (J changes view)" end
show()
local key=game:GetService("UserInputService").InputBegan:Connect(function(input,processed)
 if not processed and input.KeyCode==Enum.KeyCode.J then mode=(mode+1)%3 show() end
end)
-- After the game's own camera, every frame.
rs:BindToRenderStep("TrailViews",Enum.RenderPriority.Last.Value-1,function()
 local planes=workspace:FindFirstChild("Planes")
 local plane=planes and planes:FindFirstChild(tostring(player.UserId))
 local root=plane and plane:FindFirstChild("Root")
 if not root or plane:GetAttribute("State")~="FLYING" then table.clear(trail) return end
 local now=os.clock()
 table.insert(trail,{t=now,p=root.Position})
 while #trail>2 and trail[2].t<now-.45 do table.remove(trail,1) end
 if mode==0 then return end
 local cam=workspace.CurrentCamera
 local aim,back=root.Position,root.CFrame.ZVector
 if mode==1 then
  cam.CFrame=C(aim+back*46+V(0,7,0),aim+back*8)
 else
  -- Halfway down the last 40 studs of trail, seen from the side and a little above.
  local tail=trail[1].p
  if (tail-aim).Magnitude>44 then tail=aim+(tail-aim).Unit*44 end
  local mid=aim:Lerp(tail,.5)
  cam.CFrame=C(mid+root.CFrame.RightVector*34+V(0,10,0)+back*6,mid)
 end
end)
_G.Views={
 set=function(n) mode=n%3 show() end,
 stop=function() rs:UnbindFromRenderStep("TrailViews") key:Disconnect() gui:Destroy() _G.Views=nil end,
}
return "OK"
