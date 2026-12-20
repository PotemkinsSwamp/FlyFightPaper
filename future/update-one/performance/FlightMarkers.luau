		local shown,behind=0,{}
		local viewport=camera.ViewportSize
		-- The same projection drives both the diamond and the edge arrow.
		-- Stop before training cards, which only participate in aim selection.
		for i=1,if flying then planeCount else 0 do
			local other=candidates[i]
			local root=other:FindFirstChild("Root")
			if root and other:GetAttribute("State")=="FLYING" and enemy(plane,other) then
				local row=inAir[root]
				local point,visible
				if row then
					point,visible=row.screenPoint,row.onScreen
				else
					point,visible=camera:WorldToViewportPoint(root.Position)
				end
				if visible and seen(root) then
					shown += 1
					local marker = markerFor(shown)
					marker.Position, marker.Visible = UDim2.fromOffset(point.X, point.Y - 14), true
					local mark = markOf(other)
					marker.BackgroundColor3 = mark and mark.color or Color3.fromRGB(255, 120, 80)
				end
				if not (visible and point.X>=0 and point.X<=viewport.X and point.Y>=0 and point.Y<=viewport.Y) then
					local locker=other:GetAttribute("LockTarget")==plane.Name
					local distance=(root.Position-body.Position).Magnitude
					if locker or distance<800 and seen(root) then
						table.insert(behind,{root=root,locker=locker,rank=locker and -1 or distance})
					end
				end
			end
		end
		for index=shown+1,#markers do markers[index].Visible=false end
