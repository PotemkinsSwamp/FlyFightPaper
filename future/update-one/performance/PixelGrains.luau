-- Fine grains keep the same color and size from birth to expiry. Give
-- each visible birth a slot for its full lifetime, even as cubes divide.
 local grains,drawn,nextDrawn,poses={},{},{},{}
 local cycle=0
 local function grain(j,rate,stride,scale,pose,alpha)
  local slot=(j/stride)%math.ceil(rate/stride)+1
  local g=grains[slot]
  if not g then
   local o=visual(folder)
   o.Material=Enum.Material.Neon
   g={part=o}
   grains[slot]=g
  end
  local o=g.part
  if g.birth~=j or g.stride~=stride or g.scale~=scale then
   g.birth,g.stride,g.scale=j,stride,scale
   o.Size=Vector3.one*(.055+.13*math.sin(j)^2)*scale*math.sqrt(stride)
   o.Color=palette[j%3+1]
  end
  if alpha~=g.alpha then o.Transparency=alpha g.alpha=alpha end
  g.draw=cycle
  local index=#nextDrawn+1
  nextDrawn[index]=g
  poses[index]=pose
 end
 local moving={}
 local function finishGrains()
  for _,g in drawn do
   if g.draw~=cycle then g.part.Transparency=1 g.alpha=1 end
  end
  if #nextDrawn>0 then
   for i,g in nextDrawn do moving[i]=g.part end
   workspace:BulkMoveTo(moving,poses,Enum.BulkMoveMode.FireCFrameChanged)
   table.clear(moving)
   table.clear(poses)
  end
  table.clear(drawn)
  drawn,nextDrawn=nextDrawn,drawn
 end
