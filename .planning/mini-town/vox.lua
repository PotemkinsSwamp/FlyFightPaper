-- which 10-stud cells of each building stop a look: rays along x and z through the cell's middle
local o={}
local by={}
for _,p in workspace.Arena.CityToys:GetChildren() do if p:IsA("BasePart") then local b=p.Name:match("^(.-)/") if b and p.Transparency<.5 then by[b]=by[b] or {} table.insert(by[b],p) end end end
local C=10
for b,parts in pairs(by) do
 local lo,hi=Vector3.one*1e9,Vector3.one*-1e9
 for _,p in parts do local c,z=p.CFrame,p.Size/2 local a,b,d=c.RightVector,c.UpVector,c.LookVector local h=Vector3.new(math.abs(a.X)*z.X+math.abs(b.X)*z.Y+math.abs(d.X)*z.Z,math.abs(a.Y)*z.X+math.abs(b.Y)*z.Y+math.abs(d.Y)*z.Z,math.abs(a.Z)*z.X+math.abs(b.Z)*z.Y+math.abs(d.Z)*z.Z) lo=lo:Min(p.Position-h) hi=hi:Max(p.Position+h) end
 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances=parts
 local nx,nz=math.ceil((hi.X-lo.X)/C),math.ceil((hi.Z-lo.Z)/C)
 local rows={}
 for y=5,math.floor(hi.Y/C)*C+5,C do
  local s={}
  -- a cell stops a look when a short ray across it, in x and in z, or down, hits
  for i=0,nx-1 do for k=0,nz-1 do
   local c=Vector3.new(lo.X+(i+.5)*(hi.X-lo.X)/nx,y,lo.Z+(k+.5)*(hi.Z-lo.Z)/nz)
   local hit=workspace:Raycast(c-Vector3.xAxis*5,Vector3.xAxis*10,rp) or workspace:Raycast(c+Vector3.xAxis*5,-Vector3.xAxis*10,rp) or workspace:Raycast(c-Vector3.zAxis*5,Vector3.zAxis*10,rp) or workspace:Raycast(c+Vector3.zAxis*5,-Vector3.zAxis*10,rp)
   s[#s+1]=hit and "1" or "0"
  end end
  -- (four cells to a letter)
  local q="" for n=1,#s,4 do q..=string.format("%x",tonumber(table.concat(s,"",n,math.min(n+3,#s))..("0"):rep(math.max(0,n+3-#s)),2)) end
  rows[#rows+1]=q
 end
 o[#o+1]=string.format("%s|%.1f,%.1f,%.1f,%.1f|%d,%d|%s",b,lo.X,lo.Z,hi.X,hi.Z,nx,nz,table.concat(rows,"/"))
end
return table.concat(o,"\n")
