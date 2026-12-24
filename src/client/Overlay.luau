-- "A menu or a pop-up is over the game" (ReplicatedStorage's OverlayOpen: the mouse is free, the guns are off, the match's own
-- notes hide), on for as long as ANY of its screens is up. Each says so under its own name. When they all wrote the switch
-- themselves, the first to close turned it off for the rest: the jar's help note went away by itself after 15 s, and
-- the cursor of a flying player vanished with the menu still open (2026-12-24).
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Overlay, held = {}, {}

function Overlay.tell(open) Root:WaitForChild("RoundAction"):FireServer("overlay", open) end -- (the server holds the guns)
function Overlay.set(who, on)
	held[who] = on and true or nil
	local open = next(held) ~= nil
	Root:SetAttribute("OverlayOpen", open)
	Overlay.tell(open)
end
-- Into a match or out of it: whatever was up is gone (the server starts afresh by itself).
function Overlay.clear()
	table.clear(held)
	Root:SetAttribute("OverlayOpen", false)
end

return Overlay
