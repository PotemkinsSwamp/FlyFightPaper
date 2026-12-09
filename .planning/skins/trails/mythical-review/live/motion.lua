local p=_G.PXTest
local rs=game:GetService("RunService")
local step,clear=p.animateCloth(p)
local oldStop=p.stop
p.stopMotion=function()
 rs:UnbindFromRenderStep("PhantomCloth")
 clear()
 p.stop=oldStop p.stopMotion=nil
end
p.stop=function() p.stopMotion() oldStop() end
p.motionError=nil
rs:BindToRenderStep("PhantomCloth",Enum.RenderPriority.Last.Value,function(dt)
 local ok,err=pcall(step,dt)
 if not ok then p.motionError=tostring(err) end
end)
return "ready"
