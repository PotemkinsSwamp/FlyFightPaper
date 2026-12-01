-- The friends tag (Alan 2026-11-30, docs/decisions/2026-11-30-bring-friends.md): a paper scrap with a crayon smiley and
-- the friends' Paper bonus, 10% per friend in FriendsHere (the server's count, RoundRuntime:friendsTag): "0%" to "+50%".
-- Always in its one spot: on a PC in Roblox's top bar, right of the Menu strip's place (shown or not); on a phone,
-- smaller, top-right on the main menu, bottom-right at the desk, bottom-left while flying. On the main menu and at the
-- desk a tap opens Roblox's invite window (those invites count for the invite gift like any other); while flying it
-- only shows, faded almost out, and takes no touches (the steering stick is under it on a phone).
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UIAssets = require(Root.Shared.UIAssets)
local Economy = require(Root.Generated.Economy)
local PaperUI = require(script.Parent.PaperUI)
local InviteFriends = require(script.Parent.InviteFriends)
local FriendsTag = {}

-- Sizes in points: on a PC as tall as the Menu strip beside it; on a phone smaller (Alan: "it doesn't need to be big").
-- The phone's main menu has the least room (top-right, above the stats card): smaller still, its tap area grown to 44.
local PC, PHONE = { w = 132, h = 46, smiley = 32, words = 24 }, { w = 100, h = 38, smiley = 26, words = 20 }
local PHONE_MENU = { w = 84, h = 32, smiley = 22, words = 17 }
local MENU_STRIP = 180 -- the Menu strip's width (MenuController)
local FADE = 0.7 -- how see-through it is while flying

-- where(): "menu" (the main menu), "match" (in a match with no menu open: the desk or flying, read from our plane) or nil.
function FriendsTag.start(playerGui, where)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.Parent = "FriendsTag", 12, true, false, playerGui
	local tag = Instance.new("ImageLabel")
	tag.Name, tag.Image, tag.BackgroundTransparency, tag.Parent = "Tag", UIAssets.settings.tag, 1, gui
	tag.ScaleType = Enum.ScaleType.Stretch -- (a torn scrap: wider than its picture reads the same)
	local smiley = Instance.new("ImageLabel")
	smiley.Name, smiley.Image, smiley.BackgroundTransparency, smiley.Parent = "Smiley", UIAssets.mainmenu.smiley, 1, tag
	smiley.AnchorPoint = Vector2.new(0, 0.5)
	local words = PaperUI.loud(PaperUI.words(tag, "Bonus", "0%", 0, 0, 10, 10, PC.words))
	words.TextXAlignment = Enum.TextXAlignment.Center
	local tap = Instance.new("TextButton")
	tap.Name, tap.Text, tap.BackgroundTransparency, tap.Parent = "Invite", "", 1, tag
	tap.AnchorPoint, tap.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	tap.Activated:Connect(InviteFriends.invite)
	local function refresh()
		local spot = where()
		if spot == "match" then
			local plane = workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
			spot = plane and plane:GetAttribute("State") == "DESK" and "desk" or "flying"
		end
		gui.Enabled = spot ~= nil and not Root:GetAttribute("TutorialRoom") and not Root:GetAttribute("WinnersMoment")
			and not Root:GetAttribute("LensCovered")
		if not gui.Enabled then return end
		local phone = PaperUI.isPhone()
		local s = phone and (spot == "menu" and PHONE_MENU or PHONE) or PC
		local left = math.round(s.h * 0.2)
		tag.Size = UDim2.fromOffset(s.w, s.h)
		tap.Size = UDim2.new(1, math.max(0, 44 - s.w), 1, math.max(0, 44 - s.h)) -- (at least a 44-point tap)
		smiley.Size, smiley.Position = UDim2.fromOffset(s.smiley, s.smiley), UDim2.fromOffset(left, s.h / 2)
		left += s.smiley + 4
		words.Position, words.Size, words.TextSize = UDim2.fromOffset(left, 0), UDim2.fromOffset(s.w - left - 10, s.h), s.words
		if phone then
			local corner = spot == "menu" and Vector2.new(1, 0) or spot == "desk" and Vector2.new(1, 1) or Vector2.new(0, 1)
			tag.AnchorPoint = corner
			local edge = spot == "menu" and 4 or 8
			tag.Position = UDim2.new(corner.X, corner.X == 1 and -edge or edge, corner.Y, corner.Y == 1 and -edge or edge)
		else
			-- Centred on the Menu strip's line (MenuController's dock), or its spot under where the bar would be.
			local bar = GuiService.TopbarInset
			tag.AnchorPoint = Vector2.new(0, 0.5)
			tag.Position = bar.Height > 0 and UDim2.fromOffset(bar.Min.X + 20 + MENU_STRIP, bar.Min.Y + bar.Height / 2)
				or UDim2.fromOffset(26 + MENU_STRIP, 87)
		end
		local percent = math.round((player:GetAttribute("FriendsHere") or 0) * Economy.friends.paper_per_friend * 100)
		words.Text = percent > 0 and "+" .. percent .. "%" or "0%"
		tap.Visible = spot ~= "flying"
		-- While flying, faded almost out (Alan 2026-11-30): there if you look for it, never in the way.
		local fade = spot == "flying" and FADE or 0
		if tag.ImageTransparency ~= fade then
			tag.ImageTransparency, smiley.ImageTransparency, words.TextTransparency = fade, fade, fade
		end
	end
	-- ponytail: a quarter-second look (the plane's state, the bar, the screen size) instead of a signal for each.
	task.spawn(function() while gui.Parent do refresh(); task.wait(0.25) end end)
end

return FriendsTag
