-- The friends tag (Alan 2026-11-30, docs/decisions/2026-11-30-bring-friends.md): a paper scrap with a crayon smiley and
-- the friends' Paper bonus, 10% per friend in FriendsHere (the server's count, RoundRuntime:friendsTag): "0%" to "+50%".
-- On the main menu it is pinned on the board (MenuBoard: under the photo on a PC, under the right-hand strips on a
-- phone). At the desk it is the Invite friends button's scrap, bottom-right (DeskHangar; Alan 2026-12-18). Flying, it
-- floats, faded almost out and taking no touches: on a PC just above the bars in the bottom-left corner (Alan
-- 2026-12-18: in the top bar it lay over the match timer); on a phone or an iPad in the bottom-left corner (the
-- steering stick is under it). A tap, where it takes one, opens Roblox's invite window (those invites count for the
-- invite gift like any other).
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UIAssets = require(Root.Shared.UIAssets)
local Economy = require(Root.Generated.Economy)
local PaperUI = require(script.Parent.PaperUI)
local InviteFriends = require(script.Parent.InviteFriends)
local Touch = require(script.Parent.TouchControls)
local FriendsTag = {}

local FADE = 0.7 -- how see-through it is while flying

-- A tag in `parent`, laid out from its own Size (points, or a board's sheet units): the smiley at the left, the bonus
-- after it. Returns the tag (an ImageLabel: size and place it) and its tap button. tapped: what a tap does instead of
-- opening Roblox's invite window (the desk's button opens its own paper first).
function FriendsTag.new(parent, tapped)
	local player = Players.LocalPlayer
	local tag = Instance.new("ImageLabel")
	tag.Name, tag.Image, tag.BackgroundTransparency, tag.Parent = "FriendsTag", UIAssets.settings.tag, 1, parent
	tag.AnchorPoint, tag.ScaleType = Vector2.new(0.5, 0.5), Enum.ScaleType.Stretch -- (a torn scrap: wider reads the same)
	local smiley = Instance.new("ImageLabel")
	smiley.Name, smiley.Image, smiley.BackgroundTransparency, smiley.Parent = "Smiley", UIAssets.mainmenu.smiley, 1, tag
	smiley.AnchorPoint = Vector2.new(0, 0.5)
	local words = PaperUI.loud(PaperUI.words(tag, "Bonus", "0%", 0, 0, 10, 10, 24))
	words.TextXAlignment = Enum.TextXAlignment.Center
	local tap = Instance.new("TextButton")
	tap.Name, tap.Text, tap.BackgroundTransparency, tap.Parent = "Invite", "", 1, tag
	tap.AnchorPoint, tap.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	tap.Activated:Connect(tapped or InviteFriends.invite)
	-- Proportions of the 132 x 46 PC tag: smiley 70% of the height, words 52%, even room round them.
	local function layout()
		local w, h = tag.Size.X.Offset, tag.Size.Y.Offset
		local pad, face = math.round(h * 0.2), math.round(h * 0.7)
		smiley.Size, smiley.Position = UDim2.fromOffset(face, face), UDim2.fromOffset(pad, h / 2)
		local left = pad + face + math.round(h * 0.09)
		words.Position, words.Size = UDim2.fromOffset(left, 0), UDim2.fromOffset(w - left - math.round(h * 0.22), h)
		words.TextSize = math.round(h * 0.52)
		-- At least a 44-point tap, however small the tag is drawn.
		local scale = tag.AbsoluteSize.Y / math.max(h, 1)
		local reach = scale > 0 and 44 / scale or 0
		tap.Size = UDim2.new(1, math.max(0, reach - w), 1, math.max(0, reach - h))
	end
	tag:GetPropertyChangedSignal("Size"):Connect(layout)
	tag:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	local function count()
		local percent = math.round((player:GetAttribute("FriendsHere") or 0) * Economy.friends.paper_per_friend * 100)
		words.Text = percent > 0 and "+" .. percent .. "%" or "0%"
	end
	player:GetAttributeChangedSignal("FriendsHere"):Connect(count)
	count()
	layout()
	return tag, tap
end

-- The floating tag for flying. where(): "match" while in a match with no menu open; anything else hides it, and so
-- does the desk (our plane's state), which has its own.
function FriendsTag.start(playerGui, where)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.Parent = "FriendsTag", 12, true, false, playerGui
	local tag, tap = FriendsTag.new(gui)
	-- Faded almost out (Alan 2026-11-30): there if you look for it, never in the way.
	tap.Visible, tag.ImageTransparency, tag.Smiley.ImageTransparency, tag.Bonus.TextTransparency = false, FADE, FADE, FADE
	local bars -- the flying screen's Health, Lift and Boost papers (FlightHUD's "Bars")
	local function refresh()
		local plane = workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
		gui.Enabled = where() == "match" and not (plane and plane:GetAttribute("State") == "DESK")
			and not Root:GetAttribute("TutorialRoom") and not Root:GetAttribute("Duel") and not Root:GetAttribute("WinnersMoment")
			and not Root:GetAttribute("LensCovered") and not Root:GetAttribute("StandingsOpen")
			and not Root:GetAttribute("InBox") -- (walking in the glass box, a phone's stick is there)
		if not gui.Enabled then return end
		-- A PC: just above the top paper of the bars in the bottom-left corner (Boost, or Lift on a plane with no
		-- booster), at its left end, sized to it (Alan 2026-12-18: up in the top bar it lay over the match timer on a
		-- window of average width: "maybe above the lift, and if boost is added, it's above the boost").
		local hud = playerGui:FindFirstChild("FlightHUD")
		bars = bars and bars.Parent and bars or hud and hud:FindFirstChild("Bars")
		local top
		for _, name in { "BoostStrip", "LiftStrip", "HealthStrip" } do
			local paper = bars and bars:FindFirstChild(name)
			if paper and paper.Visible and paper.AbsoluteSize.Y > 0 then top = paper; break end
		end
		local view = gui.AbsoluteSize
		if top and not Touch.active() and not PaperUI.isPhone() and view.X >= view.Y * 1.5 then
			local h = math.max(30, math.round(top.AbsoluteSize.Y * 0.62))
			local w = math.round(h * 132 / 46)
			local at = top.AbsolutePosition - gui.AbsolutePosition
			tag.Size, tag.Position = UDim2.fromOffset(w, h), UDim2.fromOffset(at.X + top.AbsoluteSize.Y * 0.4 + w / 2, at.Y - h / 2 - 4)
		else
			-- A phone, an iPad or any touch screen (its bars are under the plane, bottom middle): smaller (Alan: "it doesn't
			-- need to be big"), in the bottom-left corner 8 points in, where the steering stick is.
			tag.Size, tag.Position = UDim2.fromOffset(100, 38), UDim2.new(0, 58, 1, -27)
		end
	end
	-- ponytail: a quarter-second look (the plane's state, the bar, the screen size) instead of a signal for each.
	task.spawn(function() while gui.Parent do refresh(); task.wait(0.25) end end)
end

return FriendsTag
