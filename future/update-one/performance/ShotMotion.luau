-- Every visible component follows the original path, including animated
-- scales. Static sizes belong to the shot, not the recycled part.
local function drawTheme(fire, position, look, now, length, grown)
    local kind, size, count = fire.kind, fire.size, #fire.tail
    if kind == "laser" then
        fire.way = look
        if fire.leave and now - (fire.left or fire.born) >= fire.leave then
            fire.left = now
            hoop(position, look, 2 * size, .4, .5, .25)
        end
    elseif kind == "pixel" then
        fire.along = CFrame.lookAt(position, position + look)
    end
    -- Keep emitting along the path and stepping the attack even if its
    -- entire mesh is out of view. A turn back redraws it immediately.
    if not fire.bound then
        local extent = if kind == "wisp" then 2 / wispWide
            elseif kind == "petal" then 1 / petalWide else 5
        fire.bound = 10 + size * (extent + 2)
    end
    if hidden(position, fire.bound) then
        park(fire)
        return
    end
    fire.parked = nil
    local first = not fire.sized
    fire.sized = true
    if kind == "petal" then
        local along = CFrame.lookAt(position, position + look)
        local angle = (now - fire.born) * TWIST
        if first then
            local unit = petalUnit * (size / petalWide)
            fire.core.Size = unit
            fire.shell.Size = Vector3.one * size * .34
            for i, b in fire.tail do b.Size = unit * (.8 - .4 * (i / count)) end
        end
        place(fire.core, along * CFrame.Angles(0, 0, angle) * petalTurn)
        place(fire.shell, CFrame.new(position))
        for i, b in fire.tail do
            local k = i / count
            place(b, (along - look * (length * k * grown)) * CFrame.Angles(0, 0, angle - 1.1 * k) * petalTurn)
        end
    elseif kind == "pixel" then
        if first then
            fire.core.Size = Vector3.one * size * .74
            fire.shell.Size = Vector3.one * size
            for i, b in fire.tail do b.Size = Vector3.one * size * (.72 - .36 * (i / count)) end
        end
        place(fire.core, fire.along)
        place(fire.shell, fire.along)
        for i, b in fire.tail do place(b, fire.along - look * (length * (i / count) * grown)) end
    elseif kind == "laser" then
        if first then
            fire.core.Size = Vector3.one * size * .6
            fire.shell.Size = Vector3.one * size
            fire.tail[1].Size = Vector3.new(2 * size, 2 * size * RING_THIN, 2 * size)
        end
        local pos = CFrame.new(position)
        place(fire.core, pos)
        place(fire.shell, pos)
        place(fire.tail[1], CFrame.lookAt(position, position + look) * RING_TURN)
    elseif kind == "shard" then
        if first then
            local unit = shardUnit * (size / SHARD_THIN)
            fire.core.Size = unit
            fire.shell.Size = unit * .5
        end
        local at = CFrame.lookAt(position, position + look) * CFrame.Angles(0, 0, (now - fire.born) * SHARD_ROLL) * shardTurn
        place(fire.core, at)
        place(fire.shell, at)
    elseif kind == "wisp" then
        local long = size / wispWide
        local beat = (now - fire.born) * WAVER_BEATS
        local along = CFrame.lookAt(position, position + look)
        if first then
            fire.shell.Size = Vector3.one * size * .42
            for i, b in fire.tail do b.Size = Vector3.one * size * (.4 - .28 * (i / count)) end
        end
        fire.core.Size = wispUnit * long * (.94 + .12 * math.noise(now * 14, fire.born))
        place(fire.core, along * CFrame.Angles(0, math.sin(beat) * WAVER_SWING, 0) * CFrame.new(0, 0, long / 2) * wispTurn)
        place(fire.shell, along * CFrame.new(0, 0, long * .22))
        for i, b in fire.tail do
            local k = i / count
            place(b, along * CFrame.new(math.sin(beat - .9 - 1.2 * k) * WAVER * size * (.6 + k), 0, long * (.95 + .5 * k * grown)))
        end
    else
        local d = size * (.92 + .16 * math.noise(now * 14, fire.born))
        local pos = CFrame.new(position)
        fire.core.Size = Vector3.one * d * .7
        fire.shell.Size = Vector3.one * d * 1.25
        place(fire.core, pos)
        place(fire.shell, pos)
        for i, b in fire.tail do
            local k = i / count
            b.Size = Vector3.one * d * (1.05 - .7 * k)
            place(b, CFrame.new(position - look * (length * k * grown)))
        end
    end
end
