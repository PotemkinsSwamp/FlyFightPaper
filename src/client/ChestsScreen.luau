-- The chest page over the main menu (Alan 2026-12-04): the board's chest opens the Hangar's chest shelf (HangarChests)
-- on its own, the way the Shop does: skin chests first, Skins/Trails inside, earned chests opened and chests bought
-- there. Its X goes back to the main menu.
local PaperUI = require(script.Parent.PaperUI)
local Widgets = require(script.Parent.HangarWidgets)
local Chests = require(script.Parent.HangarChests)

local ChestsScreen = {}

-- api = { action (the RoundAction RemoteEvent), back() }
function ChestsScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "ChestsScreen", {})
	cover.Active = true -- (a tap on its empty paper stops here: from the desk it opened the goals board or the chest behind)
	cover.Parent.DisplayOrder, cover.BackgroundTransparency = 11, 1 -- the shelf brings its own dimming
	local board = Instance.new("Frame")
	board.Name, board.BackgroundTransparency, board.Size, board.Parent = "Board", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), sheet
	local state, ui = {}, Widgets.new()
	local ctx = { ui = ui, side = board, api = api, state = state }
	ctx.render = function()
		ui.begin()
		if ctx.profile then
			Chests.receive(ctx)
			if state.chestPanel then Chests.draw(ctx) end
		end
		ui.finish()
		if not state.chestPanel and cover.Visible then api.back() end -- its X
	end
	local self = { frame = cover }
	function self.update(_, profile)
		ctx.profile = profile
		if state.chestPanel then ctx.render() else Chests.show(ctx, nil, "skin") end
	end
	return self
end

return ChestsScreen
