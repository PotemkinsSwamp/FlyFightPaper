local function aura(pixels)
 local camera=workspace.CurrentCamera.CFrame
 local eye=camera.Position
 -- Ribbons near the pilot use all five original layers. Combine neighbouring
 -- distant samples only while their centers fall within the same pixel.
 local stride=math.clamp(math.floor(.94/(.30*pixels)),1,5)
 local tailStride=math.clamp(math.floor(.94/(.85*pixels)),1,3)
 for index,row in mist do
  local d=row.d
  local step=if d>18 then tailStride else stride
  if (index-1)%step~=0 then
   if row.active then for k=1,5 do row[k].b.Enabled=false end row.active=false end
   continue
  end
  local cf,age=path(d)
  local fade=age and (1-smooth((age-.58)/.42)) or 0
  if cf and (cf.Position-eye):Dot(camera.LookVector)<-3 then fade=0 end
  if fade<.01 then
   if row.active then for k=1,5 do row[k].b.Enabled=false end row.active=false end
   continue
  end
  local odd,magenta,wide,angle=helix(d,1)
  local even,cyan,_,other=helix(d,0)
  for k=1,5 do
   local entry=row[k]
   local b,i=entry.b,entry.i
   local core,outer=k==1,k>3
   local offset,color,a=odd,magenta,angle
   if k%2==0 then offset,color,a=even,cyan,other end
   if core then offset=Vector3.zero color=tint(d) end
   if not row.active then b.Enabled=true end
   -- The glow and the sharp ribbon share a center but keep their own
   -- sizes, textures, opacity and depth relative to the camera.
   if k<=3 then
    local pos=cf:PointToWorldSpace(offset)
    entry.pin.WorldPosition=pos+(pos-eye).Unit*(core and 1.8 or .72)
   end
   if not entry.sized then
    local width=(core and 2.65 or outer and 2.12 or 1.06)*wide*(d>18 and 1.22 or 1)
    b.Size=UDim2.fromScale(width,width)
    i.ImageColor3=color
    entry.sized=true
   end
   i.Rotation=math.deg(a*.29)
   local opacity=core and .10 or outer and .18 or .60
   local clear=math.max(0,1-fade*opacity*(d>18 and 1.7 or 1))
   if step>1 then clear=clear^step end
   if entry.clear~=clear then i.ImageTransparency=clear entry.clear=clear end
  end
  row.active=true
 end
 -- Keep every cross-shaped glint. For remote dots below half a
 -- pixel, preserve their projected area with fewer overlapping samples.
 local group=if pixels<1.25 then 5 elseif pixels<2.15 then 2 else 1
 for j,v in glitter do
  if group>1 and not v.star and (group==5 or j%2==0) then
   if v.b.Enabled then v.b.Enabled=false end
   continue
  end
  local d=(j*.173+clock*(8.8+(j%5)*.56))%24
  local cf=path(d)
  local pulse=.24+.76*(.5+.5*math.sin(j*31+clock*(4+j%5)))^3
  pulse*=smooth(d/.55)*(1-smooth((d-20)/4))
  v.b.Enabled=cf~=nil and pulse>.02
  if v.star then v.star.Enabled=v.b.Enabled and pulse>.40 end
  if v.b.Enabled then
   local offset,color,wide,a=helix(d,j%2)
   local angle=j*2.4+a
   local scatter=V(math.cos(angle),math.sin(angle),0)*wide*(.06+.36*((j*37)%101)/100)
   local pos=cf:PointToWorldSpace(offset+scatter)
   v.pin.WorldPosition=pos+(eye-pos).Unit*.36
   if v.star then
    local span=.24*pulse
    v.star.Size=UDim2.fromScale(span,span)
   end
   local w=(.085+.135*pulse)*(if group==5 then math.sqrt(5) elseif group==2 then math.sqrt(5/3) else 1)
   v.b.Size=UDim2.fromScale(w,w)
   v.i.ImageColor3=color:Lerp(white,.86)
   v.i.ImageTransparency=1-math.sqrt(pulse)
  end
 end
end
