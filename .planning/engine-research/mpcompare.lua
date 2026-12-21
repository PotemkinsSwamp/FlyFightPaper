-- After seconds.lua with PROFILE: every job's ms a frame in the slow seconds beside the usual ones, biggest difference first within each level.
local LibMP = require("@rbx/LibMP") local MORE, DEEP = .25, 9
local sum, cnt, out = { slow = {}, usual = {} }, { slow = 0, usual = 0 }, {}
for _, m in _G.MP do
	table.insert(out, m.tag)
	local s = LibMP.Session.OpenFromBuffer(m.buf) local g = s:FetchGlobalDesc()
	local hi = s:GetFrameIdMax() - 1 local lo = math.max(s:GetFrameIdMin() + 2, hi - 90)
	local it = s:CreateLogIterator() it:Configure({ SkipEvents = true, SkipFrameBoundaries = true, StartFrameId = lo, EndFrameId = hi })
	local st, T, k, names = it:GetState(), {}, 0, {}
	local function name(id) if not names[id] then local d = s:FetchTimerDesc(id) names[id] = s:FetchGroupDesc(d.GroupId).GroupName .. "/" .. d.TimerName end return names[id] end
	local S = sum[m.kind] cnt[m.kind] += hi - lo + 1
	while it:Step() do k += 1 if k % 60000 == 0 then task.wait() end
		local en, ex = st:IsEnter(), st:IsExit()
		if en or ex then local id = st:ThreadId() local t = T[id]
			if not t then t = { gpu = st:IsGpuThread(), stack = {}, path = { (st:IsGpuThread() and "GPU" or s:FetchThreadDesc(id).ThreadName:gsub("Worker %a+", "Workers")) } } T[id] = t end
			local n = name(st:TimerId())
			if n ~= "Qt/$Event" then
				if en then table.insert(t.stack, { n, st:Timestamp() }) table.insert(t.path, t.path[#t.path] .. " > " .. n)
				elseif #t.stack > 0 and t.stack[#t.stack][1] == n then local ms = (st:Timestamp() - t.stack[#t.stack][2]) * (t.gpu and g.TickToMsGpu or g.TickToMsCpu)
					local p = t.path[#t.path] if #t.stack <= DEEP then S[p] = (S[p] or 0) + ms end table.remove(t.stack) table.remove(t.path) end
			end
		end
	end
	it:Dispose() s:Dispose()
end
local all = {} for _, S in sum do for p in S do all[p] = true end end
local kids = {} for p in all do local up = p:match("^(.*) > [^>]*$") kids[up] = kids[up] or {} table.insert(kids[up], p) end
local function ms(k, p) return (sum[k][p] or 0) / math.max(cnt[k], 1) end
local function show(up, d) local l = kids[up] or {} table.sort(l, function(a, b) return ms("slow", a) - ms("usual", a) > ms("slow", b) - ms("usual", b) end)
	for _, p in l do local a, b = ms("slow", p), ms("usual", p) if a - b >= MORE and not p:find("[Ss]leep") then table.insert(out, ("%s%+.2f  (%.2f, usual %.2f) %s"):format(("  "):rep(d), a - b, a, b, p:match("([^>]*)$"))) show(p, d + 1) end end end
for up in kids do if not up:find(" > ") then table.insert(out, "= " .. up) show(up, 1) end end
return table.concat(out, "\n")
