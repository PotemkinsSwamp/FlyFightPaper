import sys
S,out,kinds,lane,seconds=sys.argv[1],sys.argv[2],sys.argv[3].split(','),sys.argv[4],sys.argv[5]
b=open(S+'/b0.lua',encoding='utf-8').read()
i=b.index('cam.CameraType=Enum.CameraType.Scriptable')
lua=b[:i]+'''
-- Old above new, the same flight, seen from the side; the camera flies along.
local LANE=%s local kinds={%s}
cam.CameraType=Enum.CameraType.Scriptable
local eff={} local t0=os.clock()
for n,k in kinds do local palette for _,tr in T.trails do if tr.effect==k then palette=(k=="paint" and tr.pieces[1].colors) or tr.colors end end
 math.randomseed(1)
 for w,L in {OLD,NEW} do local f=Instance.new("Folder") f.Parent=box local e=L.new(k,f,shapes,Root:FindFirstChild("Assets"),t0,nil,palette,nil) e.phase=.5 if k=="rocket_smoke" then e.rocket.len,e.rocket.measuredAt=8,1e9 end table.insert(eff,{L=L,e=e,y=-((n-1)*2+w-1)*LANE}) end end
local H=#eff*LANE
local bg=Instance.new("Part") bg.Anchored=true bg.Size=Vector3.new(600,300,1) bg.Color=Color3.fromRGB(120,140,165) bg.Material=Enum.Material.SmoothPlastic bg.CanCollide=false bg.Parent=box
local fail
local c c=RS.PreRender:Connect(function() local now=os.clock() local t=now-t0
 local x=t*105 local mid=Vector3.new(x-H*.75,900-H/2+LANE/2+3*math.sin(t*1.5),0)
 cam.CFrame=CFrame.lookAt(mid+Vector3.new(0,0,H/2/math.tan(math.rad(cam.FieldOfView/2))),mid) bg.CFrame=CFrame.new(mid+Vector3.new(0,0,-40))
 for _,q in eff do local p=Vector3.new(x,900+q.y+3*math.sin(t*1.5),0) local o,m=pcall(q.L.step,q.e,now,CFrame.lookAt(p,p+Vector3.new(1,.04*math.cos(t*1.5),0)),1) if not o then fail=m end end end)
task.delay(%s,function() c:Disconnect() for _,q in eff do pcall(q.L.destroy,q.e) end cam.CameraType=kt cam.CFrame=keep for _,x in shapes do x.part:Destroy() end box:Destroy() end)
task.wait(1.6)
return "flying "..#eff.." "..tostring(fail)
'''%(lane,','.join('"%s"'%k for k in kinds),seconds)
open(out,'w',encoding='utf-8').write(lua)
