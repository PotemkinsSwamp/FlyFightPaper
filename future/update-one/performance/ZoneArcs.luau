        -- Each short arc is bounded by its angular width plus drift,
        -- flutter, spin and the physical half-diagonal of the longest strip.
        -- A camera turn must update the old pose too, even if the arc moved.
        local camera=workspace.CurrentCamera
        local canSkip=camera and not game:GetService("VRService").VREnabled
        table.clear(parts)
        table.clear(frames)
        local stride=12
        for start=1,#bits,stride do
            local head=bits[start]
            local y=if head.top then c[2]+zone.half_height else math.max(c[2]-zone.half_height,LOW_LOOP)
            local angle=turn+(start+(stride-1)*.5)*2*math.pi/PER_LOOP+.025
            local center=Vector3.new(c[1]+math.cos(angle)*zone.radius,y,c[3]+math.sin(angle)*zone.radius)
            local bound=zone.radius*((stride-1)*math.pi/PER_LOOP+.025)+32
            if canSkip and head.drawn and beyondView(camera,center,bound)
                and beyondView(camera,head.drawn,head.bound) then continue end
            head.drawn,head.bound=center,bound
            for i=start,math.min(#bits,start+stride-1) do
                local bit=bits[i]
                local a=bit.angle+turn
                local r=zone.radius+math.sin(now*.7+bit.phase)*8
                local k=#frames+1
                parts[k]=bit.part
                frames[k]=CFrame.new(c[1]+math.cos(a)*r,y+math.sin(now*1.3+bit.phase)*10,c[3]+math.sin(a)*r)
                    *CFrame.Angles(bit.spin.X*now,bit.spin.Y*now,bit.spin.Z*now)
            end
        end
        if #parts>0 then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged) end
