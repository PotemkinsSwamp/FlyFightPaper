-- Long building work in small bites: call it inside a building loop that runs on its own thread, and it waits for the next frame whenever
-- this frame's share is used up. Everything that builds this way shares the one bite, so two trails starting together take turns.
-- Building a Legendary trail took 4 to 40 ms of one frame on Alan's PC, several times that on a slow phone (2026-12-30).
local BITE = 0.003 -- seconds of building a frame
local bite = 0 -- when this frame's share ends
return function()
	while os.clock() >= bite do
		task.wait()
		if os.clock() - bite > 0.001 then bite = os.clock() + BITE end -- (a new frame: the last share ended a while ago)
	end
end
