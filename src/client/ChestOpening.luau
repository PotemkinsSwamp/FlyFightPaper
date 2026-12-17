-- Both the shop and the binder show the saved prize through this one opening.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local ContentProvider = game:GetService("ContentProvider")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Aircraft = require(Root.Shared.Aircraft)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local PaperUI = require(script.Parent.PaperUI)
local Audio = require(script.Parent.Audio)
local PlaneLooks = require(script.Parent.PlaneLooks)
local TrailPreview = require(script.Parent.HangarTrailPreview)
local Artwork = require(script.Parent.ChestArtwork)
local AllLooks = require(Root.Generated.Looks)
local LooksRules = require(Root.Shared.LooksRules)
local ChanceBar = require(script.Parent.ChanceBar)
local Report = require(script.Parent.Report)
local Papers = require(script.Parent.ChestPapers)
local UNSEEN = require(game.ReplicatedFirst.FlyFightPaper.Unseen)
local Opening = { picture = Artwork.picture, prepare = Artwork.prepare }

local TIER = { common = "Common", rare = "Rare", legendary = "Legendary", mythical = "Mythical" }
-- The binder's tier colours (HangarCustomize's TIERS; requiring it from here would loop through HangarChests).
local TINT = { common = Color3.fromRGB(236, 235, 213), rare = Color3.fromRGB(155, 218, 250),
	legendary = Color3.fromRGB(255, 195, 105), mythical = Color3.fromRGB(219, 169, 246) }
-- The printed cards (FoldCam's too): sheets of 15 cells (3 x 5 of 341 x 187, every 341 x 204), fixed slots in
-- the looks config (.planning/first-minutes/fold-cards/cards.py pack).
local CELL, PITCH, PER, ACROSS = Vector2.new(341, 187), Vector2.new(341, 204), 15, 3
local cells = {}
for _, list in { AllLooks.skins, AllLooks.trails } do
	for _, look in ipairs(list) do cells[look.id] = look.card end
end
-- A look's print: its sheet and where its cell sits, or nil (no look, or its sheet not uploaded).
function Opening.print(id)
	local cell = cells[id]
	local sheet = cell and Assets.foldCards[cell // PER + 1]
	if not sheet then return nil end
	return sheet, CELL, Vector2.new(cell % ACROSS * CELL.X, cell % PER // ACROSS * PITCH.Y)
end
local SIZE = 760
local lastSequence, queue, active = 0, {}, false
local cover, sheet
local hurry, repeating -- a tap while the chest opens skips ahead; a chest opened from the last one's Buy another skips its rise

local function frame(parent, name, z)
	local f = Instance.new("Frame")
	f.Name, f.BackgroundTransparency, f.BorderSizePixel, f.ZIndex = name, 1, 0, z
	f.Parent = parent
	return f
end

local function makePreview(view, item)
	local world, camera = Instance.new("WorldModel"), Instance.new("Camera")
	world.Parent, camera.Parent, view.CurrentCamera = view, view, camera
	local model = Instance.new("Model")
	model.Name, model.Parent = "PrizePlane", world
	if not Aircraft.build(model, Catalog:starterLoadout(), Catalog, true) then return nil end
	if item.kind == "skin" and not PlaneLooks.dressPreview(model, item.id) then return nil end
	if not model.Parent then return nil end
	local box, size = model:GetBoundingBox()
	local trail = item.kind == "trail" and TrailPreview.new(world, model, item.id) or nil
	local look = box.Position
	if trail then look = look:Lerp(trail.tail + Vector3.new(0,0,trail.length), 0.48) end
	camera.FieldOfView = 36 -- (the plane at the size 30 gave in a window .62 high; .75 high, a long nose is never cut off)
	local reach = math.max(size.X, size.Z)
	local distance = trail and (size.Z + trail.length) * 1.55 or reach * 1.45
	local function aim(t)
		local yaw = trail and 0.55 or 0.74 + t * 0.3
		local pitch = trail and -0.71 or -0.49
		camera.CFrame = CFrame.new(look)*CFrame.Angles(0,yaw,0)*CFrame.Angles(pitch,0,0)*CFrame.new(0,0,distance)
	end
	aim(0)
	if trail then view.Destroying:Connect(function() trail:destroy() end) end
	ContentProvider:PreloadAsync({model})
	if not view.Parent then return nil end
	return function(dt,t)
		aim(t)
		if trail then trail:step(dt,camera) end
	end
end

local function ease(x)
	x=math.clamp(x,0,1)
	return x*x*(3-2*x)
end
local function centered(label)
	label.TextXAlignment = Enum.TextXAlignment.Center
	return label
end

local startNext
local function showPrize(request)
	local player = Players.LocalPlayer
	if not cover then
		cover, sheet = PaperUI.screen(player:WaitForChild("PlayerGui"), "ChestOpening", {})
		cover.Parent.DisplayOrder, cover.BackgroundTransparency, cover.Active = 28, 1, true
		local dim = Instance.new("TextButton")
		dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Backdrop", "", false, 0
		dim.BackgroundColor3, dim.BackgroundTransparency = Color3.fromRGB(26,21,29), 0.28
		dim.Size, dim.ZIndex, dim.Parent, sheet.ZIndex = UDim2.fromScale(1,1), 0, cover, 1
		dim.Activated:Connect(function() if hurry then hurry() end end)
	end
	local stage = frame(sheet,"OpeningStage",1)
	stage.Size, cover.Visible = UDim2.fromScale(1,1), true
	Audio.quiet("chest", true) -- the music turns right down under the opening and comes back after (Alan 2026-11-29)
	local chest, item = request.chest, request.item
	local art = chest and Artwork.rig(stage, chest)
	local quiet = Root:GetAttribute("ReducedShake")
	local glints = {}
	for i = 1, quiet and 3 or 7 do
		local glint = PaperUI.image(stage,"Glint"..i,Assets.shop.sparkle,0,0,1,1)
		glint.ZIndex, glint.Visible = 3, false
		table.insert(glints,glint)
	end

	-- The prize (Alan 2026-12-07): one cream sheet holding everything (nothing floats over the dim). On it the live
	-- plane at the left; at the right the Hangar's printed rarity card laid on cardboard of its tier's colour (an even
	-- border all round, both turned the same), what it is and its name on two charcoal plates stacked together (the
	-- fold cam's), the owners and the award on a plate under it, Wear / Done under that. Drawn in a 1322 x 590 box at
	-- 0.8 (the old sheet's room, which the chest's and the plane's movement are measured from).
	local note = frame(stage,"PrizeSheet",2)
	note.AnchorPoint, note.Size, note.Visible = Vector2.new(.5,.5), UDim2.fromOffset(1322,590), false
	-- The sheet clear of the screen's top, the chest clear of its bottom. Bigger on a phone, its small words most of all.
	local phone = PaperUI.isPhone()
	local cardScale = phone and .96 or .8
	local cardCenterY = if not chest then 540 elseif phone then 326 else 286 -- (the chest's papers show round the sheet, clear of the screen's top)
	note.Position = UDim2.fromOffset(960, cardCenterY)
	local noteScale = Instance.new("UIScale")
	noteScale.Scale, noteScale.Parent = cardScale, note
	local paper = PaperUI.image(note,"Paper",Assets.ingame.prizePaper,0,-9,1322,609) -- (its own shape: 1650 x 760)
	paper.ZIndex = 0
	if chest then Papers.under(note, chest.base, 0, -9, 1322, 609, -1) end -- the chest's own two papers showing round it
	local tint = TINT[item.tier] or TINT.common
	local lean = item.kind == "trail" and -1 or 1
	local turn = -0.8*lean
	-- The card: the print fills its cell; the cardboard (cardWide: paper from 3-518 of 538 across, 3-230 of 243 down)
	-- shows BORDER beyond the cell on every side.
	local CX, CY, CW, CH, BORDER = 985, 172, 470, 258, 13
	local ew, eh = (CW+2*BORDER)*538/515, (CH+2*BORDER)*243/227
	local edge = PaperUI.image(note,"TierEdge",Assets.hangar.cardWide,CX+ew*8.5/538-ew/2,CY+eh*5/243-eh/2,ew,eh,turn)
	edge.ScaleType, edge.ImageColor3, edge.ZIndex = Enum.ScaleType.Stretch, tint, 1
	local print, cell, offset = Opening.print(item.id)
	-- Drawn once, unseen, while the chest is still shut: their first showing came half a second after the words on them.
	for _, id in { print, Assets.hangar.buttonGreen, Assets.hangar.buttonRed, chest and Assets.chestPapers[chest.base] } do
		PaperUI.warm(id, 8, player.PlayerGui).Size = UDim2.fromOffset(512, 512)
	end
	local card = PaperUI.image(note,"PrizeCard",print or Assets.hangar.cardWide,CX-CW/2,CY-CH/2,CW,CH,turn)
	card.ScaleType, card.ZIndex = Enum.ScaleType.Stretch, 2
	if print then card.ImageRectSize, card.ImageRectOffset = cell, offset else card.ImageColor3 = tint end
	local PLATE = 313/90
	local function plate(name, y, w, turnBy, z)
		local strip = PaperUI.image(note,name,Assets.hangarShelf.statLabel,CX-w/2,y,w,w/PLATE,turnBy)
		strip.ImageColor3, strip.ScaleType, strip.ZIndex = Color3.fromRGB(58,54,52), Enum.ScaleType.Stretch, z
		return strip
	end
	local function say(strip, name, text, y, h, size)
		local w = strip.Size.X.Offset
		local label = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(strip,name,text,0,y,w,h,size)))
		label.TextColor3, label.TextXAlignment, label.ZIndex = Color3.new(1,1,1), Enum.TextXAlignment.Center, strip.ZIndex+1
		PaperUI.fitWords(label, w*.8) -- (inside the plate's torn ends)
		return label
	end
	-- The two plates as one label: what it is overlapping the top of the name, both in the card's middle.
	local kindPlate, namePlate = plate("Rarity",CY-86,250,turn+1.6*lean,4), plate("PrizeName",CY-20,380,turn-1*lean,3)
	local kind = item.kind:sub(1,1):upper()..item.kind:sub(2)
	say(kindPlate,"Words",(TIER[item.tier] or item.tier).." "..kind,0,250/PLATE,phone and 40 or 30)
	say(namePlate,"Words",item.name,0,380/PLATE,52)
	local notePlate = plate("AwardPlate",CY+CH/2+26,460,0.6*lean,3)
	local h = 460/PLATE
	local owners = say(notePlate,"RecordedOwners","Counting owners",h*(phone and .12 or .16),h*.34,phone and 40 or 30)
	if not chest then owners.Text = "Unlocked"
	elseif player:GetAttribute("TestAccount") then owners.Text = "Test account" end -- (its prizes are never counted)
	local refund = request.refund
	local message = if refund > 0 then "Duplicate  +"..PaperUI.commas(refund).." Paper" else "Added to your collection"
	say(notePlate,"Award",message,h*(phone and .48 or .44),h*.4,phone and 44 or 38)
	local function tally()
		local text = player:GetAttribute("CosmeticOwnerTally")
		local ok, value = pcall(function() return Http:JSONDecode(text or "") end)
		if ok and type(value) == "table" and value.item==item.id and value.opened==request.sequence and type(value.count)=="number" and value.count>0 then
			owners.Text = PaperUI.commas(value.count)..(value.count==1 and " recorded owner" or " recorded owners")
		end
	end
	local tallyConnection=player:GetAttributeChangedSignal("CosmeticOwnerTally"):Connect(tally)
	tally()
	-- The chest's climbing chance (Alan 2026-12-15), under the plane: a miss colours the bar in from the old chance to the
	-- new one; getting the good rarity says so, fills the bar to the star, then rubs it back to the start.
	local lift, moveBar = 0, nil -- (the plane sits higher over it)
	if chest and chest.climb then
		local from, to = LooksRules.chestChance(chest.id, request.before), LooksRules.chestChance(chest.id, request.misses)
		local won, tier = LooksRules.chanceWon(chest.id, item.tier), chest.climb.tier
		local bw, bx = 540, 98
		Papers.strip(note, chest.base, "ChanceStrip", won and "You got a " .. TIER[item.tier] .. "!" or "Your chance went up!", bx+76, 392, 388, 46).ZIndex = 3
		local bar = ChanceBar.draw(PaperUI, note, "Chance", chest, request.before, bx, 496, bw, 60)
		bar.ZIndex, lift = 5, 108
		local label, starSize, dinged = ChanceBar.words(chest), bar.Star.Size, false
		moveBar = function(age)
			if not won then ChanceBar.set(bar, from + (to - from) * ease((age - .35) / 1.1), tier, label); return end
			local up, down = ease((age - .35) / .5), ease((age - 2.1) / .9)
			ChanceBar.set(bar, down > 0 and 100 + (to - 100) * down or from + (100 - from) * up, tier,
				down > 0 and "Chance starts over" or up > 0 and "You got it!" or label, up > 0 and down == 0)
			if up >= 1 and not dinged then dinged = true; Audio.play("ding") end
			local bump = 1 + .45 * math.sin(math.clamp((age - .75) / .5, 0, 1) * math.pi)
			bar.Star.Size = UDim2.fromOffset(starSize.X.Offset * bump, starSize.Y.Offset * bump)
		end
	end
	local view = Instance.new("ViewportFrame")
	view.Name, view.AnchorPoint, view.BackgroundTransparency, view.ImageTransparency = "PrizePreview", Vector2.new(.5,.5), 1, UNSEEN
	view.Ambient,view.LightColor,view.LightDirection = Color3.fromRGB(145,144,151),Color3.fromRGB(255,247,232),Vector3.new(-.6,-1,-.4)
	view.ZIndex,view.Parent=4,stage
	local animate, failed
	task.defer(function()
		local ok, result=pcall(makePreview,view,item)
		if not stage.Parent then return end
		if ok and result then animate=result else failed=true; warn("Chest preview unavailable",item.id,result) end
	end)
	local waitPlate = PaperUI.image(note,"PreviewPlate",Assets.hangarShelf.statLabel,190,250,360,360/PLATE,-1)
	waitPlate.ImageColor3, waitPlate.ScaleType, waitPlate.ZIndex, waitPlate.Visible = Color3.fromRGB(58,54,52), Enum.ScaleType.Stretch, 3, false
	local previewMessage = say(waitPlate,"PreviewStatus","",0,360/PLATE,36)
	local clock, revealed, dismissed, soundPhase = if not chest then 2.33 elseif repeating then .55 else 0,false,false,if chest then 0 else 2
	repeating = false
	local render, revealedAt
	local function close(wear, another)
		if not revealed or dismissed then return end
		dismissed,hurry=true,nil
		render:Disconnect()
		tallyConnection:Disconnect()
		stage:Destroy()
		if wear and request.onWear then task.spawn(request.onWear,item) end
		active=false
		-- Another one on its way keeps the dark (and the quiet music) until it comes, two seconds at most.
		local hold = another ~= nil and not another.leaves
		local function rest() if not active then cover.Visible=false; Audio.quiet("chest", false) end end
		startNext()
		if hold then repeating=true; task.delay(2,rest) else rest() end
		if another then another.go() end
		if not active and Opening.closed then Opening.closed() end -- (the pages behind catch up now: MenuController)
	end
	PaperUI.button(note,"Wear",Assets.hangar.buttonGreen,"Wear",745,474,230,78,-1,function() close(true) end,52).ZIndex = 3
	PaperUI.button(note,"Done",Assets.hangar.buttonRed,"Done",995,474,230,78,1,function() close(false) end,52).ZIndex = 3
	-- Beside the chest (Alan 2026-12-15), on papers made like it (ChestPapers): Buy another at the right, Paper over Robux;
	-- the odds at the left (they moved, and Roblox wants them in reach of every buy).
	local extras
	local offer = request.again
	if offer then
		extras = frame(stage,"Extras",5)
		extras.Size, extras.Visible = UDim2.fromScale(1,1), false
		-- Bigger on a phone: the two prices' thumb-sized taps must not reach over each other (Paper's would open Robux).
		local wide = phone and 600 or 480
		local card, left, room = Papers.card(extras, chest.base, 1232, (phone and 846 or 800) - wide * .31, wide)
		local w, h = card.Size.X.Offset, card.Size.Y.Offset
		Papers.words(card, chest.base, "Head", offer.head, left, h*.08, room, h*.24, wide*.12)
		local taken = false
		local signs = frame(card,"Signs",6)
		signs.Size = UDim2.fromScale(1,1)
		for i, sign in offer.signs do
			local y = #offer.signs == 1 and .46 or i == 1 and .33 or .62
			sign.draw(signs, left+room*.03, h*y, room*.94, h*.26, wide*.092, function()
				-- (a moment first: a tap meant for the last chest must not buy the next one)
				if taken or not revealed or clock-revealedAt < .4 or not sign.ready then return end
				taken = true
				Report.view("buy another", clock-revealedAt)
				close(false, sign)
			end)
		end
		for _, sign in signs:GetChildren() do if sign:IsA("ImageButton") then sign.ZIndex = 2; Papers.lift(sign) end end
		Papers.button(extras, chest.base, "Odds", "Prizes & odds", phone and 170 or 262, phone and 790 or 748, phone and 490 or 410, phone and 54 or 46, function()
			if clock-revealedAt >= .4 then close(false, { leaves = true, go = offer.odds }) end
		end)
	end
	hurry = function()
		if revealed or not chest or clock < .25 then return end
		if clock >= 1.40 then clock = math.max(clock, 2.30)
		elseif art and art.open.IsLoaded then clock, soundPhase = 1.40, 1 end
	end
	local loadWait = 0
	render=Run.RenderStepped:Connect(function(dt)
		-- If the network is still fetching the sheet, hold the closed pose briefly.
		-- The prize and its buttons remain reachable if an image request fails.
		if art and clock + dt >= 1.40 and clock < 1.40 and not art.open.IsLoaded and loadWait < 1.5 then
			clock = 1.39
			loadWait += dt
		else
			clock += dt
		end
		local rise=ease(clock/.62)
		local shake=math.clamp((clock-.6)/.76,0,1)
		local pop=math.clamp((clock-1.40)/.46,0,1)
		local prize=ease((clock-1.53)/.76)
		local unit=sheet.AbsoluteSize.Y/1080
		if unit<=0 then return end
		local bottom=(cover.AbsolutePosition.Y+cover.AbsoluteSize.Y-sheet.AbsolutePosition.Y)/unit
		local shakeAmount=math.sin(shake*math.pi)^1.5*(quiet and .18 or 1)
		local x=960+math.sin(shake*10*math.pi)*7*shakeAmount
		local y = cardCenterY
		if art then
			local startWidth = 640
			local prizeBottom = cardCenterY + 318*cardScale -- (the sheet's torn bottom, and a gap)
			local heldWidth = math.clamp((bottom-prizeBottom-20)/(art.foot-art.top), 1, startWidth)
			local width = startWidth + (heldWidth-startWidth)*prize
			local startRail = bottom + 95 - art.closedFoot*startWidth
			local heldRail = bottom - 10 - art.foot*heldWidth
			y = startRail + (heldRail-startRail)*prize + SIZE*(1-rise)
			local tilt = math.sin(shake*9*math.pi)*5.3*shakeAmount
			art.draw(x, y, width, tilt, ease(pop))
		end
		local burst = math.clamp((clock-1.47)/.72,0,1)
		for i, glint in glints do
			glint.Visible = burst > 0 and burst < 1
			if glint.Visible then
				local a = math.rad(-148 + 116*(i-1)/(#glints-1))
				local distance = (95+155*burst)*(quiet and .60 or 1)
				local size = (i%2==0 and 45 or 32)*math.sin(burst*math.pi)^.65
				glint.Size = UDim2.fromOffset(size,size)
				glint.Position = UDim2.fromOffset(x+math.cos(a)*distance,y+math.sin(a)*distance)
				glint.ImageTransparency = burst*burst
			end
		end
		local w=math.max(1,600*cardScale*(.12+.88*prize)) -- (on the left of the paper)
		view.Size,view.Position=UDim2.fromOffset(w,w*.75),UDim2.fromOffset(960-298*cardScale*prize,y+(cardCenterY+(12-lift)*cardScale-y)*prize)
		if animate then animate(dt,clock); view.ImageTransparency=if prize>0 then 0 else UNSEEN end
		if clock>=2.32 and not revealed then
			revealed,note.Visible=true,true
			if extras then
				extras.Visible = true
				for _, sign in extras.ChestCard.Signs:GetChildren() do -- (the two prices' tap areas meet halfway, never overlap)
					local hit = sign:FindFirstChild("Hit")
					if hit then Instance.new("UISizeConstraint",hit).MaxSize = Vector2.new(math.huge, sign.Size.Y.Offset*.29/.26) end
				end
			end
			stage:SetAttribute("Phase","Reward")
			revealedAt = clock
		elseif not revealed then
			local phase=if pop>0 then "Opening" elseif shake>0 then "Shake" else "Rise"
			if stage:GetAttribute("Phase")~=phase then stage:SetAttribute("Phase",phase) end
		end
		if revealed and moveBar then moveBar(clock-revealedAt) end
		previewMessage.Text=if revealed and not animate then (failed and "Preview unavailable" or "Loading preview") else ""
		waitPlate.Visible=previewMessage.Text~=""
		if soundPhase==0 and clock>=.62 then soundPhase=1;Audio.play("rustle") end
		-- The lid pops: crumpled paper bursting out of the box (Alan 2026-12-07: not the shimmer, "horrible").
		if soundPhase==1 and pop>0 then soundPhase=2;Audio.play("chestPaper") end
	end)
end

startNext=function()
	if active or #queue==0 then return end
	active=true
	showPrize(table.remove(queue,1))
end

function Opening.busy() return active end -- (a prize is up: WelcomeChest waits for it)

-- A direct unlock uses the same printed card, live preview and Wear button.
-- It has no chest animation and does not advance the chest sequence.
function Opening.unlock(item,onWear)
	table.insert(queue,{item=item,refund=0,onWear=onWear})
	startNext()
end

-- `before` and `misses`: the save's chests.misses just before this opening and after it.
-- `again`: Chests.another's offer, for a chest opened from a chest page. Opening.closed (set by MenuController) runs when
-- the last prize is put away.
function Opening.show(openedSequence,chest,item,refund,before,misses,onWear,again)
	if type(openedSequence)~="number" or openedSequence<=lastSequence or not chest or not item then return end
	lastSequence=openedSequence
	table.insert(queue,{sequence=openedSequence,chest=chest,item=item,refund=refund or 0,before=before,misses=misses,onWear=onWear,again=again})
	startNext()
end

return Opening
