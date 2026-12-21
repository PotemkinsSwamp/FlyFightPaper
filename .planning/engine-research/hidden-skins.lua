-- each hidden skin: ms while drawn against the 1.5 s before and after it
local P=game.Players.LocalPlayer local RS,St=game:GetService("RunService"),game:GetService("Stats") local g=P.PlayerGui
local log={} local t0=os.clock() local c=RS.PreRender:Connect(function(dt) local s=g:FindFirstChild("SkinsAhead") local v=s and s:FindFirstChildWhichIsA("ViewportFrame") log[#log+1]={os.clock()-t0,dt*1000,v,v and #v:GetDescendants() or 0} end)
task.wait(68) c:Disconnect()
local o,i={},1 while i<=#log do if log[i][3] then local j=i local v=log[i][3] local s,n=0,0 while log[j] and log[j][3]==v do if log[j][1]-log[i][1]>1 then s+=log[j][2] n+=1 end j+=1 end
 local b,m=0,0 for k=1,#log do local d1,d2=log[i][1]-log[k][1],log[j] and log[k][1]-log[j][1] or -1 if (d1>0 and d1<1.5) or (d2>0 and d2<1.5) then b+=log[k][2] m+=1 end end
 if n>30 and m>30 then table.insert(o,("%.0fs %d pieces: drawn %.2f, beside it %.2f, extra %+.2f ms"):format(log[i][1],log[j-1][4],s/n,b/m,s/n-b/m)) end i=j else i+=1 end end
return #o.." skins\n"..table.concat(o,"\n")
