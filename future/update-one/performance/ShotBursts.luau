local function drawBrief(now)
    if #brief == 0 then return end
    FireShot.beginFrame()
    for i = #brief, 1, -1 do
        local q = brief[i]
        local age = now - q.born
        local k = age / q.life
        local root = q.root
        if k >= 1 or (root and not root.Parent) then
            free(q.part)
            brief[i] = brief[#brief]
            brief[#brief] = nil
            continue
        end
        local jump = q.steps and math.ceil(k * q.steps)
        local moved = q.at
        if q.fly then
            moved += q.fly * (if jump then q.life * jump / q.steps else age)
        end
        local basis = root and root.CFrame
        local at = if basis then basis:PointToWorldSpace(moved) else moved
        -- Covers a fully swollen hit, a ring, or a tumbling fragment.
        if hidden(at, 8 + q.size * 6) then
            if not q.parked then place(q.part, FAR) q.parked = true end
            continue
        end
        if jump then
            if not q.jump then q.part.Size = Vector3.one * q.size end
            if basis or jump ~= q.jump or q.parked then
                local pose = CFrame.new(moved) * q.turn
                place(q.part, if basis then basis * pose else pose)
            end
            q.jump = jump
        else
            local swell = if q.pulse then (if k < .3 then 1 + 2 * math.sin(k / .3 * math.pi / 2) else 3 * (1 - ((k - .3) / .7) ^ 2))
                elseif q.grow then 1 + (q.grow - 1) * k elseif root then .6 + .4 * k else 1 - .6 * k
            local faint = q.faint or 0
            if q.grow ~= 1 or not q.placed then
                q.part.Size = (q.unit or Vector3.one) * q.size * swell
            end
            q.part.Transparency = if q.pulse then faint elseif root then .1 + .9 * k
                elseif q.hold then math.max(0, (k - q.hold) / (1 - q.hold))
                else faint + (1 - faint) * k
            if not q.placed or q.parked or q.fly or basis or q.tumble then
                place(q.part, if q.tumble then CFrame.new(at) * CFrame.fromAxisAngle(q.tumble, age * 22)
                    else CFrame.new(at) * (q.turn or CFrame.identity))
                q.placed = true
            end
        end
        q.parked = nil
    end
    FireShot.flush()
end
