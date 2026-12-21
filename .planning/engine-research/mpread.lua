-- Reads Roblox's MicroProfiler: reads recording WHICH of _G.MP (made by mpcap.lua) and returns, per thread, a tree of named jobs in ms per frame.
local LibMP = require("@rbx/LibMP")
local MIN = MINMS or 0.04
local kept = _G.MP[WHICH]
local buf = kept.buf
local s = LibMP.Session.OpenFromBuffer(buf)
if not s then return "no session" end
local g = s:FetchGlobalDesc()
local lo, hi = s:GetFrameIdMin(), s:GetFrameIdMax()
lo += 2; hi -= 1 -- the ends are incomplete
local n = hi - lo + 1
local dts = {}
for f = lo, hi do local d = s:FetchFrameDesc(f); table.insert(dts, (d.TickEndCpu - d.TickStartCpu) * g.TickToMsCpu) end
table.sort(dts)
local sum = 0 for _, d in dts do sum += d end
local iter = s:CreateLogIterator()
iter:Configure({ SkipEvents = true, SkipFrameBoundaries = true, StartFrameId = lo, EndFrameId = hi })
local st = iter:GetState()
local threads, steps = {}, 0
while iter:Step() do
	steps += 1
	if steps % 60000 == 0 then task.wait() end
	local enter, exit = st:IsEnter(), st:IsExit()
	if enter or exit then
		local tid = st:ThreadId()
		local t = threads[tid]
		if not t then t = { gpu = st:IsGpuThread(), root = { kids = {} } }; t.cur = t.root; threads[tid] = t end
		if enter then
			local id = st:TimerId()
			local node = t.cur.kids[id]
			if not node then node = { id = id, kids = {}, up = t.cur, ms = 0, n = 0 }; t.cur.kids[id] = node end
			node.at = st:Timestamp()
			t.cur = node
		elseif t.cur ~= t.root then
			local node = t.cur
			if node.id == st:TimerId() then
				node.ms += (st:Timestamp() - node.at) * (t.gpu and g.TickToMsGpu or g.TickToMsCpu)
				node.n += 1
				t.cur = node.up
			else t.cur = t.root end
		end
	end
end
iter:Dispose()
local names = {}
local function name(id) if not names[id] then local d = s:FetchTimerDesc(id); names[id] = (s:FetchGroupDesc(d.GroupId).GroupName) .. "/" .. d.TimerName end return names[id] end
local out = {}
local function show(node, depth, lines)
	local list = {}
	for _, k in node.kids do if k.ms / n >= MIN then table.insert(list, k) end end
	table.sort(list, function(a, b) return a.ms > b.ms end)
	for _, k in list do
		table.insert(lines, ("%s%.2f ms x%.1f %s"):format(string.rep("  ", depth), k.ms / n, k.n / n, name(k.id)))
		if depth < 9 then show(k, depth + 1, lines) end
	end
end
local rows = {}
for tid, t in threads do
	local busy = 0
	for id, k in t.root.kids do if not string.find(name(id), "[Ss]leep") then busy += k.ms / n end end
	local lines = {}
	show(t.root, 1, lines)
	table.insert(rows, { busy, ("== %s%s busy %.2f ms/frame"):format(s:FetchThreadDesc(tid).ThreadName, t.gpu and " (GPU)" or "", busy) .. "\n" .. table.concat(lines, "\n") })
end
table.sort(rows, function(a, b) return a[1] > b[1] end)
for _, r in rows do if r[1] >= MIN then table.insert(out, r[2]) end end
s:Dispose()
return ("%s (flying %d) frames %d avg %.2f ms p50 %.2f p95 %.2f max %.2f (%.0f a second)\n%s\n%s"):format(kept.tag, kept.flying, n, sum / n, dts[math.ceil(n / 2)], dts[math.ceil(n * .95)], dts[n], 1000 * n / sum, kept.stat, table.concat(out, "\n"))
