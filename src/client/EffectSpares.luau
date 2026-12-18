-- Keep the pieces that actually cycle through a trail or shot. A busy fight
-- shouldn't leave every part it ever needed parked offscreen until disconnect.
local Spares = {}
Spares.__index = Spares

local WINDOW, RESERVE, PER_FRAME = 15, 8, 4

function Spares.new()
	return setmetatable({ pools = {}, nextCheck = 0, trimming = false }, Spares)
end

-- Callers put finished parts back with table.insert. Only a take can lower
-- the free count, so we don't need to stamp or scan individual parts.
function Spares:take(pool)
	local part = table.remove(pool)
	local state = self.pools[pool]
	if not state then
		self.pools[pool] = { low = 0, excess = 0 }
	elseif #pool < state.low then
		state.low = #pool
	end
	return part
end

function Spares:step(now)
	if now >= self.nextCheck then
		self.nextCheck = now + WINDOW
		for pool, state in self.pools do
			state.excess = state.low - RESERVE
			state.low = #pool
		end
		self.trimming = true
	end
	if not self.trimming then return end
	local budget = PER_FRAME
	for pool, state in self.pools do
		-- If demand picks up during cleanup, protect the new low point too.
		while state.excess > 0 and state.low > RESERVE do
			state.excess -= 1
			state.low -= 1
			table.remove(pool):Destroy()
			budget -= 1
			if budget == 0 then return end
		end
	end
	self.trimming = false
end

return Spares
