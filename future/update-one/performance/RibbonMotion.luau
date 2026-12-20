-- The four ribbons always have the same topology. Keep vertex and UV
-- indices separate because the seam shares a vertex, but has two UVs.
local function ribbonIds(layer)
 local vertices,texels={},{}
 for i=0,N do
  local row=layer.rows[i]
  for j=0,M do
   if j<M then table.insert(vertices,row[j].v) end
   table.insert(texels,row[j].uv)
  end
 end
 layer.vertices,layer.texels=vertices,texels
 layer.points,layer.uvs=table.create(#vertices),table.create(#texels)
end
local function wake(now,pixels)
 local length=math.min(LENGTH,travel)
 for _,l in layers do l.o.CFrame=now l.o.Transparency=1-l.opacity end
 -- Still move all four meshes every frame. Only reuse their internal
 -- bend if even the end of the wake tracks the curve to a fraction
 -- of a pixel. Always rebuild on a fresh appearance or a camera snap.
 local endPose=path(length)
 if pixels<2 and length>=LENGTH and endPose then
  local relative=now:ToObjectSpace(endPose)
  if previousBend and clock-previousBend.at<.04 and clock-previousBend.at>0
      and (relative.Position-previousBend.tail).Magnitude*pixels<.48
      and (now.LookVector-previousBend.look).Magnitude*length*pixels<.45 then
   return
  end
  previousBend={at=clock,tail=relative.Position,look=now.LookVector}
 else previousBend=nil end
 for i=0,N do
  local u=i/N
  local d=length*u
  local cf,age=path(d)
  if not cf then cf=now age=1 end
  local relative=now:ToObjectSpace(cf)
  local offset,t=bend(d)
  local fade=smooth(d/1.9)*(1-smooth((d-14)/24))*(1-smooth((age-.6)/.4))
  local width=(.29+.71*smooth(d/5.4))*(1-.79*smooth((d-16)/22))
  if i==0 or i==N then width=0 fade=0 end
  for k,l in layers do
   local row=l.rows[i]
   local a=t*.85+(k-2)*math.pi+.36*math.sin(t*.71+k)
   local orbit=(k==2 or k==3) and .62 or .06
   local centre=offset+V(math.cos(a),math.sin(a),0)*(orbit*width)
   local radius=(k==1 and .53 or k==4 and 1.42 or .59)*width
   local v=d/(18+2*k)-(clock*(1.06+.07*k))%1
   if row.fade~=fade then l.mesh:SetColorAlpha(row.tint,fade) row.fade=fade end
   local shift=.21*math.sin(t+k)
   local drift=.08*math.sin(a)
   if not l.vertices then ribbonIds(l) end
   local points,uvs=l.points,l.uvs
   local p=i*M+1
   for j=0,M do
    local q=j/M
    if j<M then
     local angle=2*math.pi*q+shift
     local r=radius*(1+.19*math.sin(3*angle+t)+.15*math.cos(2*angle-t*.7+k))
     local point=centre+V(math.cos(angle)*r,math.sin(angle)*r*.91,0)
     points[p+j]=relative:PointToWorldSpace(point*scale)
    end
    uvs[p+i+j]=Vector2.new(q+k*.21+drift,v)
   end
  end
 end
 for _,l in layers do
  l.mesh:BatchSetValues(l.vertices,l.points)
  l.mesh:BatchSetValues(l.texels,l.uvs)
 end
end
