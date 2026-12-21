# After mk4.py: python mklook4.py B4.lua OUT.lua kind DISTANCE SECONDS -> the old trail above the new, the same flight, seen from the side DISTANCE studs away.
import sys
src,out,kind,dist,secs=sys.argv[1:6]
b=open(src,encoding='utf-8').read(); i=b.index('cam.CameraType=Enum.CameraType.Scriptable')
open(out,'w',encoding='utf-8').write(b[:i]+f'''
cam.CameraType=Enum.CameraType.Scriptable
local k,D="{kind}",{dist} local t0,eff=os.clock(),{{}}
local palette for _,tr in T.trails do if tr.effect==k then palette=(k=="paint" and tr.pieces[1].colors) or tr.colors end end
local gap=D<60 and 9 or D*.16
for w,L in {{OLD,NEW}} do local f=Instance.new("Folder") f.Parent=box table.insert(eff,{{L=L,e=L.new(k,f,shapes,Root:FindFirstChild("Assets"),t0,nil,palette,nil),y=(w==1 and gap or -gap)/2}}) end
local bg=Instance.new("Part") bg.Anchored=true bg.Size=Vector3.new(D*8,D*5,1) bg.Color=Color3.fromRGB(120,140,165) bg.Material=Enum.Material.SmoothPlastic bg.CanCollide=false bg.CastShadow=false bg.Parent=box
local fail
local c c=RS.PreRender:Connect(function() local now=os.clock() local x=(now-t0)*105 local mid=Vector3.new(x-30,900,0)
 cam.CFrame=CFrame.lookAt(mid+Vector3.new(0,0,D),mid) bg.CFrame=CFrame.new(mid+Vector3.new(0,0,-40))
 for _,q in eff do local p=Vector3.new(x,900+q.y,0) local o,m=pcall(q.L.step,q.e,now,CFrame.lookAt(p,p+Vector3.xAxis),1) if not o then fail=m end end end)
task.delay({secs},function() c:Disconnect() for _,q in eff do pcall(q.L.destroy,q.e) end cam.CameraType=kt cam.CFrame=keep for _,x in shapes do x.part:Destroy() end box:Destroy() end)
task.wait(1.7) return "flying "..tostring(fail)
''')
