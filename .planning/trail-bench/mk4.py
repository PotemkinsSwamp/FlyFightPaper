# mk3 again, for the second round (2026-12-21): old = a commit, new = the files on disk; also counts what is written a frame.
# python mk4.py OUT.lua kind,kind COMMIT
import sys,re,subprocess
out,kinds,commit=sys.argv[1:4]
MODS=('LegendaryTrailEffects','MythicalTrailEffects','RocketSmoke','EffectThrift')
q=lambda t:'[=====['+'\n'+t.replace('\r\n','\n')+']=====]'
new=','.join(n+'='+q(open('src/client/'+n+'.luau',encoding='utf-8').read()) for n in MODS)
old=','.join(n+'='+q(subprocess.run(['git','show',commit+':src/client/'+n+'.luau'],capture_output=True).stdout.decode('utf-8')) for n in MODS)
s=open('.planning/trail-bench/mk3.py',encoding='utf-8').read()
lua=s[s.index("lua='''")+7:s.index("'''\nimport subprocess")]
a=lua.index('local OLD='); b=lua.index('local shapes={}')
lua=lua[:a]+'local mo,mn=set({@OLD}),set({@NEW}) local OLD,NEW=require(mo.LegendaryTrailEffects),require(mn.LegendaryTrailEffects)\nlocal count\nfor _,m in {mo,mn} do local T=require(m.EffectThrift) local pose,hide=T.pose,T.hide local n={calls=0,size=0,fade=0,tint=0}\n T.count=n T.pose=function(p,cf,z,al,co,k) if not count then return pose(p,cf,z,al,co,k) end local s0,t0,c0=p.Size,p.Transparency,p.Color pose(p,cf,z,al,co,k) n.calls+=1 if p.Size~=s0 then n.size+=1 end if p.Transparency~=t0 then n.fade+=1 end if p.Color~=c0 then n.tint+=1 end end\n T.hide=function(p) if count and p.Transparency<1 then n.fade+=1 end hide(p) end end\n'+lua[b:]
a=lua.index(' for _,k in {%s} do'); b=lua.index(' end end)\ncam.CameraType=kt')
lua=lua[:a]+''' for _,k in {@KINDS} do
  local r={}
  for _,e in {{"old",OLD,mo},{"new",NEW,mn},{"old",OLD,mo},{"new",NEW,mn}} do local f,s,c,er=run(e[2],k,12) local t=r[e[1]] or {0,0,0} r[e[1]]=t t[1]+=f/2 t[2]+=s/2 t[3]+=c/2 if er then table.insert(out,k.." "..e[1].." ERR "..er:sub(-160)) end end
  count=true local w={}
  for _,e in {{"old",OLD,mo},{"new",NEW,mn}} do local n=require(e[3].EffectThrift).count for x in n do n[x]=0 end local f0=0 local c=RS.PreRender:Connect(function() f0+=1 end) run(e[2],k,12) c:Disconnect() w[e[1]]=string.format("a frame: %.0f posed, %.0f resized, %.0f faded, %.0f tinted",n.calls/f0,n.size/f0,n.fade/f0,n.tint/f0) end count=false
  for _,x in {"old","new"} do local t=r[x] table.insert(out,string.format("%-14s %s %.2f ms (%.0f fps) script %.2f draw %.2f | %s",k,x,t[1],1000/t[1],t[2],t[3]-base,w[x])) end
'''+lua[b:]
lua=lua.replace('%%','%').replace('@OLD',old).replace('@NEW',new).replace('@KINDS',','.join('"%s"'%k for k in kinds.split(',')))
lua=lua.replace('AT[i][1]) else','AT[i][1]) else',1)
open(out,'w',encoding='utf-8').write(lua)
