-- Keeps a free pointer inside the window during a match or a lesson (Alan 2026-12-21: "it only can stay on the screen").
-- In flight FlightController holds the mouse in the middle; at the desk, on the scoreboard, in menus and in the fold cam it
-- is free, and a flick took it to the second screen or the taskbar, where the next click left the game. Roblox has no
-- setting for this (MouseBehavior: free, held in the middle, held where it is), so the fence is built from those: about
-- to leave, the pointer is held where it is until the mouse moves back in; out already, it is pulled to the middle.
-- Free: the main menu, while Roblox's own menu (Esc) is open, and once another window is in front (Alt+Tab).
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.FlightRules)
local Flight = require(script.Parent.FlightController).state
local player = game:GetService("Players").LocalPlayer
local FREE, MIDDLE, HERE = Enum.MouseBehavior.Default, Enum.MouseBehavior.LockCenter, Enum.MouseBehavior.LockCurrentPosition

local MouseFence = {}

function MouseFence.start()
	local focused, held, last = false, nil, nil -- held: the hold this fence has on the pointer now
	local movedAt = 0 -- (a mouse at rest is let go after half a second: one that reports oddly is never stuck at an edge)
	Input.WindowFocusReleased:Connect(function() focused = false end)
	Input.WindowFocused:Connect(function() focused = true end)
	Input.InputBegan:Connect(function() focused = true end) -- (a game that starts in front gets no WindowFocused; one behind another window must not touch the mouse)
	-- (after FlightController's own hold, priority Camera + 2)
	game:GetService("RunService"):BindToRenderStep("MouseFence", Enum.RenderPriority.Camera.Value + 3, function()
		if Flight.mouseHeld then held, last = nil, nil return end
		local ours = held ~= nil and Input.MouseBehavior == held
		if not ours and Input.MouseBehavior ~= FREE then held, last = nil, nil return end -- something else has it (the camera, on a right click)
		local on = focused and Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not GuiService.MenuIsOpen
			and (player:GetAttribute("InMatch") == true or Root:GetAttribute("TutorialOpen") == true)
		if not on then
			if ours then Input.MouseBehavior = FREE end
			held, last = nil, nil
			return
		end
		local at, size = Input:GetMouseLocation(), workspace.CurrentCamera.ViewportSize
		local move = ours and Input:GetMouseDelta() or last and at - last or Vector2.zero
		if last and Rules.outside(at, size) and game:GetService("RunService"):IsStudio() then print(("[Mouse] left the window from (%d, %d), pulled back"):format(last.X, last.Y)) end -- TEMPORARY, until Alan says it stays (2026-12-21)
		last = at
		if move.Magnitude > 0 then movedAt = os.clock() end
		if Rules.outside(at, size) then -- (out of the window Roblox says -1, -1)
			-- Let go every other frame: Windows takes the pointer only when the hold is newly set.
			held, last = held ~= MIDDLE and MIDDLE or nil, nil
		else
			held = Rules.fenced(at, move, size) and os.clock() - movedAt < 0.5 and HERE or nil
		end
		Input.MouseBehavior = held or FREE
	end)
end

return MouseFence
