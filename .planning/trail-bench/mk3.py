import sys,json
S,out,kinds,mode=sys.argv[1],sys.argv[2],sys.argv[3].split(','),sys.argv[4]
def src(n): return '[=====['+'\n'+open('src/client/'+n+'.luau',encoding='utf-8').read().replace('\r\n','\n')+']=====]'
lua='''
local RS,Stats,AS=game:GetService("RunService"),game:GetService("Stats"),game:GetService("AssetService")
local src=game:GetService("StarterPlayer").StarterPlayerScripts.FlyFightPaper
local Root=game.ReplicatedStorage.FlyFightPaper
local T=require(Root.Generated.Trails)
local cam=workspace.CurrentCamera local keep,kt=cam.CFrame,cam.CameraType
local box=Instance.new("Folder") box.Name="ClaudeBench" box.Archivable=false box.Parent=cam
local function set(from) local m=Instance.new("Folder") m.Parent=box for _,n in {"LegendaryTrailEffects","MythicalTrailEffects","RocketSmoke","CompactMesh"} do src[n]:Clone().Parent=m end for n,s in from do local o=m:FindFirstChild(n) or Instance.new("ModuleScript",m) o.Name=n o.Source=s end return m end
local OLD=require(set({%s}).LegendaryTrailEffects)
local NEW=require(set({LegendaryTrailEffects=%s,MythicalTrailEffects=%s,RocketSmoke=%s,EffectThrift=%s}).LegendaryTrailEffects)
local shapes={}
local waiting=0
for model,id in T.meshes do if type(id)=="number" and id>0 then waiting+=1 task.spawn(function()
 local ok,p=pcall(function() return AS:CreateMeshPartAsync(Content.fromAssetId(id),{CollisionFidelity=Enum.CollisionFidelity.Box}) end)
 if ok then p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false local z=p.Size local l=math.max(z.X,z.Y,z.Z) shapes[model]={part=p,unit=z/l,long=l==z.X and "X" or l==z.Y and "Y" or "Z"} end waiting-=1 end) end end
while waiting>0 do task.wait() end
cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.lookAt(Vector3.new(0,900,0),Vector3.new(0,900,-100))
local eye=cam.CFrame
local AT={{-40,0},{-80,-40},{-110,50},{-140,-10},{-170,90},{-210,-120},{-270,40},{-380,-60}}
local function pose(i,t)
 local mid=if AT[i] then eye*CFrame.new(AT[i][2],i==1 and -6 or -10,AT[i][1]) else eye*CFrame.new((i-8)*90,0,350+i*20)
 local r=if i==1 then 22 else 30 local an=t*105/r+i
 local p=mid.Position+Vector3.new(math.cos(an)*r,math.sin(t+i)*4,math.sin(an)*r)
 return CFrame.lookAt(p,p+Vector3.new(-math.sin(an),0,math.cos(an))) end
local out,base={},nil
local function run(L,kind,N)
 local folder=Instance.new("Folder") folder.Parent=box
 local eff,t0,err={},os.clock(),nil
 local palette for _,tr in T.trails do if tr.effect==kind then palette=(kind=="paint" and tr.pieces[1].colors) or tr.colors end end
 for i=1,N do eff[i]=L.new(kind,folder,shapes,Root:FindFirstChild("Assets"),os.clock(),nil,palette,nil) end
 if kind=="rocket_smoke" then for _,e in eff do e.rocket.len,e.rocket.measuredAt=8,1e9 end end
 local spent,frames,wall,cpu=0,0,0,0 local worst=0
 local c=RS.PreRender:Connect(function(dt) local now=os.clock() local t=now-t0
  for i,e in eff do local o,m=pcall(L.step,e,now,pose(i,t),1) if not o then err=m end end if t<1.1 then worst=math.max(worst,dt) end
  if t>1.15 then spent+=os.clock()-now frames+=1 wall+=dt cpu+=Stats.RenderCPUFrameTime end end)
 task.wait(1.9) c:Disconnect() for _,e in eff do pcall(L.destroy,e) end folder:Destroy() task.wait(.2)
 return wall/frames*1000,spent/frames*1000,cpu/frames*1000,err,worst*1000
end
local _,_,b=run(OLD,"none",0) base=b
local ok,e=pcall(function()
 for _,k in {%s} do
  local f0,s0,c0,e0,w0=run(OLD,k,%s) run(NEW,k,1) local f1,s1,c1,e1,w1=run(NEW,k,%s)
  table.insert(out,string.format("%%-14s old %%6.1f ms (%%3.0f fps) work %%5.1f | new %%6.1f ms (%%3.0f fps) work %%5.1f = script %%.2f + draw %%.2f | longest start frame old %%.0f new %%.0f ms %%s",k,f0,1000/f0,s0+c0-base,f1,1000/f1,s1+c1-base,s1,c1-base,w0,w1,(e0 and "OLDERR "..e0:sub(-120) or "")..(e1 and " NEWERR "..e1:sub(-160) or "")))
 end end)
cam.CameraType=kt cam.CFrame=keep for _,x in shapes do x.part:Destroy() end box:Destroy()
return (ok and "" or "STOPPED "..tostring(e).."\\n")..table.concat(out,"\\n")
'''
import subprocess
def head(n): return '[=====['+'\n'+subprocess.run(['git','show','917d3e7d3:src/client/'+n+'.luau'],capture_output=True).stdout.decode('utf-8').replace('\r\n','\n')+']=====]'
old=','.join(n+'='+head(n) for n in ('LegendaryTrailEffects','MythicalTrailEffects','RocketSmoke'))
N={'match':'12','one':'1'}[mode]
open(out,'w',encoding='utf-8').write(lua%(old,src('LegendaryTrailEffects'),src('MythicalTrailEffects'),src('RocketSmoke'),src('EffectThrift'),','.join('"%s"'%k for k in kinds),N,N))
