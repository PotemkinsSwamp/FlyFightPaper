-- The friends tag (Alan 2026-11-30, docs/decisions/2026-11-30-bring-friends.md): a paper scrap with a crayon smiley and
-- the friends' Paper bonus, 10% per friend in FriendsHere (the server's count, RoundRuntime:friendsTag): "0%" to "+50%".
-- On the main menu it is pinned on the board (MenuBoard: under the photo on a PC, under the right-hand strips on a
-- phone). In a match it floats: on a PC in Roblox's top bar right of the Menu strip; on a phone or an iPad above Repair at the desk
-- and bottom-left while flying. A tap opens Roblox's invite window (those invites count for the invite gift like any
-- other), except while flying: then it only shows, faded almost out, and takes no touches (the steering stick is under
-- it on a phone).
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UIAssets = require(Root.Shared.UIAssets)
local Economy = require(Root.Generated.Economy)
local PaperUI = require(script.Parent.PaperUI)
local InviteFriends = require(script.Parent.InviteFriends)
local FriendsTag = {}

local MENU_STRIP = 180 -- the Menu strip's width (MenuController)
local FADE = 0.7 -- how see-through it is while flying

-- A tag in `parent`, laid out from its own Size (points, or a board's sheet units): the smiley at the left, the bonus
-- after it. Returns the tag (an ImageLabel: size and place it) and its tap button.
function FriendsTag.new(parent)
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
	tap.Activated:Connect(InviteFriends.invite)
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

-- The floating tag for a match. where(): "match" while in a match with no menu open (the desk or flying, read from our
-- plane), anything else hides it.
function FriendsTag.start(playerGui, where)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.Parent = "FriendsTag", 12, true, false, playerGui
	local tag, tap = FriendsTag.new(gui)
	local function refresh()
		local spot
		if where() == "match" then
			local plane = workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
			spot = plane and plane:GetAttribute("State") == "DESK" and "desk" or "flying"
		end
		gui.Enabled = spot ~= nil and not Root:GetAttribute("TutorialRoom") and not Root:GetAttribute("WinnersMoment")
			and not Root:GetAttribute("LensCovered") and not Root:GetAttribute("StandingsOpen")
		if not gui.Enabled then return end
		local view = gui.AbsoluteSize -- (an iPad's narrow screen: in the top bar it lay over the match strip, 2026-12-16)
		if PaperUI.isPhone() or view.X < view.Y * 1.5 then
			-- Smaller on a phone (Alan: "it doesn't need to be big"), in its corner 8 points in.
			local corner = spot == "desk" and Vector2.new(1, 1) or Vector2.new(0, 1)
			tag.Size = UDim2.fromOffset(100, 38)
			tag.Position = UDim2.new(corner.X, corner.X == 1 and -58 or 58, 1, -27)
			-- At the desk: just above the Repair strip, its right edge level with it (Alan 2026-12-04).
			local desk = playerGui:FindFirstChild("DeskHangar")
			local repair = spot == "desk" and desk and desk:FindFirstChild("Repair", true)
			if repair and repair.AbsoluteSize.Y > 0 then
				local at = repair.AbsolutePosition - gui.AbsolutePosition -- (both read from under Roblox's top bar)
				tag.Position = UDim2.fromOffset(at.X + repair.AbsoluteSize.X - 50, at.Y - 25)
			end
		else
			-- As tall as the Menu strip and on its line (MenuController's dock), or its spot when there is no bar.
			local bar = GuiService.TopbarInset
			tag.Size = UDim2.fromOffset(132, 46)
			tag.Position = bar.Height > 0 and UDim2.fromOffset(bar.Min.X + 20 + MENU_STRIP + 66, bar.Min.Y + bar.Height / 2)
				or UDim2.fromOffset(26 + MENU_STRIP + 66, 87)
		end
		tap.Visible = spot ~= "flying"
		-- While flying, faded almost out (Alan 2026-11-30): there if you look for it, never in the way.
		local fade = spot == "flying" and FADE or 0
		if tag.ImageTransparency ~= fade then
			tag.ImageTransparency, tag.Smiley.ImageTransparency, tag.Bonus.TextTransparency = fade, fade, fade
		end
	end
	-- ponytail: a quarter-second look (the plane's state, the bar, the screen size) instead of a signal for each.
	task.spawn(function() while gui.Parent do refresh(); task.wait(0.25) end end)
end

return FriendsTag
