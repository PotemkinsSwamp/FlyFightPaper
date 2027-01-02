-- Pure match decisions. No account, wallet, actor mutation or engine queries.
local Rules = {}
Rules.MODES = table.freeze({ "FFA", "TDM", "CONTROL" })
-- The day's modes of the 0.5 update (server/DayModes flies them, each with its own shared/*Rules). teams: red against blue. pays: "points" = the
-- mode's own points are the match's points and Paper; "usual" = Paper as in every match, the mode's points only decide the places;
-- "end" = the mode says at its end what everybody gets (Match:dayOver), and that is all of it: no pay for takedowns, winning or places.
-- share: this much of a point is paid (the screens show whole points). seconds: no match of it lasts longer; full: flying time that counts as a whole match.
Rules.SPECIAL = table.freeze({
    GRAB = { teams = true, pays = "points", seconds = 365, full = 180 },
    INK = { pays = "points", share = 0.5, seconds = 435, full = 180 },
    HOMEWORK = { teams = true, pays = "points", seconds = 485, full = 180 },
    GOLD = { pays = "usual", seconds = 1500, full = 180 },
    LAST = { pays = "usual", seconds = 900, full = 60 },
    BLIMP = { pays = "end", seconds = 365, full = 180 },
})
Rules.ACTIVITY_WINDOW_SECONDS = 10
function Rules.finite(n)
    return type(n) == "number" and n == n and math.abs(n) < math.huge
end
function Rules.mode(mode)
    return mode == "FFA" or mode == "TDM" or mode == "CONTROL" or Rules.SPECIAL[mode] ~= nil
end
function Rules.teams(mode)
    return mode == "TDM" or mode == "CONTROL" or Rules.SPECIAL[mode] ~= nil and Rules.SPECIAL[mode].teams == true
end
function Rules.seedOrder(seed, key)
    local n = 2166136261
    for i = 1, #key do
        n = bit32.bxor(n, string.byte(key, i))
        -- Exact uint32 multiply via 16-bit limbs, safe in a double.
        n = ((n % 65536) * 403 + (math.floor(n / 65536) * 403 + (n % 65536) * 256) * 65536) % 4294967296
    end
    n = bit32.bxor(n, seed % 4294967296)
    for _ = 1, 3 do
        n = bit32.bxor(n, bit32.lshift(n, 13))
        n = bit32.bxor(n, bit32.rshift(n, 17))
        n = bit32.bxor(n, bit32.lshift(n, 5))
    end
    return n
end
-- The modes take turns: the one played longest ago (in this server) is next; never played, a seeded pick among those.
function Rules.nextMode(lastPlayed, seed)
    local candidates, oldest = {}, math.huge
    for _, mode in ipairs(Rules.MODES) do
        local last = lastPlayed[mode] or 0
        if last < oldest then candidates, oldest = {}, last end
        if last == oldest then table.insert(candidates, mode) end
    end
    table.sort(candidates)
    return candidates[Rules.seedOrder(seed, "mode-vote") % #candidates + 1]
end
function Rules.zoneAt(elapsed, rounds, seed)
    local seconds, count = rounds.control_move_seconds, #rounds.control_zones
    assert(Rules.finite(seconds) and seconds > 0 and count >= 2, "control needs a positive move interval and at least two zones")
    -- Bound bad input; real rounds need only a handful of slots.
    elapsed = Rules.finite(elapsed) and math.clamp(elapsed, 0, seconds * 1000) or 0
    local k = math.floor(elapsed / seconds)
    local previous, index, nextIndex
    for slot = 0, k + 1 do
        local choices = previous and count - 1 or count
        local selected = Rules.seedOrder(seed, "control-zone:" .. slot) % choices + 1
        if previous and selected >= previous then selected += 1 end
        if slot == k then index = selected end
        if slot == k + 1 then nextIndex = selected end
        previous = selected
    end
    return index, nextIndex, (k + 1) * seconds - elapsed
end
function Rules.inZone(position, zone)
    if typeof(position) ~= "Vector3" then return false end
    if not Rules.finite(position.X) or not Rules.finite(position.Y) or not Rules.finite(position.Z) then return false end
    local c = zone.center
    return math.abs(position.Y - c[2]) <= zone.half_height
        and (position.X - c[1])^2 + (position.Z - c[3])^2 <= zone.radius^2
end
function Rules.captureEligible(sample, zone)
    return sample ~= nil and sample.state == "FLYING" and sample.protected == false
        and sample.eligible == true and sample.practice ~= true
        and Rules.inZone(sample.position, zone)
end
function Rules.activeEligible(sample)
    return sample ~= nil and sample.eligible == true and sample.practice ~= true
        and (sample.state == "FLYING" or sample.state == "TAKEOFF" or sample.state == "LANDING" or sample.state == "SERVICING")
end
function Rules.qualified(p, seconds, events)
    return p.activeSeconds >= seconds and p.qualifyingEvents >= events
end
function Rules.podium(records, seed)
    local ordered = {}
    for _, p in pairs(records) do table.insert(ordered, p) end
    table.sort(ordered, function(a, b)
        if a.standing ~= b.standing then return (a.standing or math.huge) < (b.standing or math.huge) end -- (a day's mode has its own order)
        for _, field in ipairs({ "contribution", "kills", "assists" }) do
            if a[field] ~= b[field] then return a[field] > b[field] end
        end
        if a.deaths ~= b.deaths then return a.deaths < b.deaths end
        local x, y = Rules.seedOrder(seed, a.key), Rules.seedOrder(seed, b.key)
        return x < y or x == y and a.key < b.key
    end)
    return ordered
end
-- The winners' moment (Alan 2026-10-17): the top 3 of the round, or of the winning team in a team round, 1st first.
-- A tied team round gives no places (no podium), so its top 3 come in results order (Alan 2026-10-18: no hops after a
-- tie), and all from one team, the best pilot's (Alan 2026-11-24, after a 0 to 0 round put both teams on the stand:
-- "all three are teammates so they should be shown together, never a mix match").
function Rules.winners(result)
    local rows = {}
    for i, p in ipairs(result and result.participants or {}) do
        local place = p.place or (result.draw and i)
        if place and (not result.winningTeam or result.draw or p.teamId == result.winningTeam) then table.insert(rows, { place = place, row = p }) end
    end
    table.sort(rows, function(a, b) return a.place < b.place or a.place == b.place and a.row.actorId < b.row.actorId end)
    local team = result and result.draw and rows[1] and rows[1].row.teamId
    local top = {}
    for _, entry in ipairs(rows) do
        if #top < 3 and (not team or entry.row.teamId == team) then table.insert(top, entry.row) end
    end
    return top
end
-- The report card's grade for a pilot's place among `count` pilots (Alan OK'd 2026-11-11): 1st A+, top quarter A,
-- top half B, the rest C. No D or F (players are 9-16).
function Rules.grade(place, count)
    if place <= 1 then return "A+" end
    if place <= math.ceil(count / 4) then return "A" end
    if place <= math.ceil(count / 2) then return "B" end
    return "C"
end
return table.freeze(Rules)
