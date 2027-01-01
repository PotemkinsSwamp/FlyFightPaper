-- Uploaded menu art (Roblox image ids). Sources: assets/ui/<screen>/; concept: assets/references/ui-concepts/.
-- An empty id draws nothing, so a missing piece shows as a gap rather than an error.
-- Each pose is registered to the same body. Coordinates are fractions of its own image.
local function chestPose(id, left, right, top, hinge, foot)
	return {image = if id then "rbxassetid://" .. id else nil,
		left = left, right = right, top = top, hinge = hinge, foot = foot}
end

return {
	mainmenu = {
		bg = { "rbxassetid://86213401449162", "rbxassetid://139161444944451", "rbxassetid://70484091614246", "rbxassetid://92701816112270" }, -- background split into 2x2 tiles (top-left, top-right, bottom-left, bottom-right)
		title = "rbxassetid://103734128810118",
		boardChest = "rbxassetid://99983879246500", -- the board's chest: shut | lid bumped, 512 x 479 each (Alan 2026-12-04)
		strip = { yellow = "rbxassetid://81270758839816", blue = "rbxassetid://127387145271610", green = "rbxassetid://102293582971435", red = "rbxassetid://84891639571797" },
		card = "rbxassetid://89622531819348",
		-- One white construction-paper card cut neatly with scissors, tinted per difficulty (MissionsScreen; Alan 2026-11-18).
		cardWhite = "rbxassetid://84680888117475",
		smiley = "rbxassetid://130277026116469", -- the friends tag's crayon smiley (Codex drawing, Alan's go 2026-11-30)
		drawing1 = "rbxassetid://87353912097125",
		drawing2 = "rbxassetid://84778693355255",
		photo = "rbxassetid://83093020395376",
		plane = "rbxassetid://118655728797714",
		-- A little square cut from the red strip's plain middle, torn all round (tools/art/square_from_strip.py): the note's X.
		boxRed = "rbxassetid://92292383792282",
	},
	settings = { -- (its own background picture went with the binder redo, 2026-12-14: Settings is an overlay now)
		ruler = "rbxassetid://112102301676610",
		pencil = "rbxassetid://131402918337135",
		tag = "rbxassetid://94679570912477",
		sticker = { red = "rbxassetid://95167817947211", blue = "rbxassetid://136617162696979", green = "rbxassetid://72275865664553",
			yellow = "rbxassetid://139451901251339", purple = "rbxassetid://108439521706833", white = "rbxassetid://136096845362532" },
		check = "rbxassetid://135193433305930",
		tabOff = "rbxassetid://94076303094566",
		tabOn = "rbxassetid://112038756025991",
		tabGreen = "rbxassetid://116159439019263",
		crosshairCard = "rbxassetid://94736097855757",
	},
	hangar = {
		card = "rbxassetid://84312204714104",
		cardSelected = "rbxassetid://118872852149517",
		preview = "rbxassetid://80540963066312",
		bar = { red = "rbxassetid://125915066273285", blue = "rbxassetid://78667835427454", green = "rbxassetid://100029801723584", orange = "rbxassetid://101578956565177", empty = "rbxassetid://88470216324199" },
		buttonGreen = "rbxassetid://83467354769758",
		buttonRed = "rbxassetid://106732498442644", -- the green taped button recoloured red (Clear all, Alan 2026-11-11)
		-- The card at the Customize cards' shapes: the same torn ends, less plain middle (Alan 2026-11-09: no stretching).
		cardSquare = "rbxassetid://97198946223041", cardSelectedSquare = "rbxassetid://93613777070227",
		cardWide = "rbxassetid://108833120652871", cardSelectedWide = "rbxassetid://127848279255936",
	},
	-- Desk quick menu (assets/ui/deskmenu/; concept desk-quick-menu-b). Uploaded 2026-10-22 after Alan OK'd the preview.
	deskMenu = {
		corkStrip = "rbxassetid://133931574927268", photo = "rbxassetid://132448330647455", launch = "rbxassetid://80986580132881",
		stripBlue = "rbxassetid://101822327681119", stripGreen = "rbxassetid://71812846184948",
		stripYellow = "rbxassetid://107829360251744", stripRed = "rbxassetid://76762960710746",
		-- Pit stop's crayon wrench (Alan's pick 2026-12-18, drawn by Codex; uploaded with his go the same day).
		wrench = "rbxassetid://71820830658282",
	},
	-- The fold cam's printed skin and trail cards (.planning/first-minutes/fold-cards/cards.py pack): sheets of 15 prints
	-- at the box's own size, skins then trails in config/looks.json's order (a new skin moves every card after it: re-pack
	-- and re-upload). Uploaded 2026-12-07 with the 35 skins.
	foldCards = { "rbxassetid://126601490850931", "rbxassetid://83453414108328", "rbxassetid://124839263730339", "rbxassetid://108587159755218", "rbxassetid://70955726856933", "rbxassetid://78054807852171" },
	-- Each weapon drawn in crayon by Codex from its game model (.planning/weapon-pictures/; ready pieces in assets/ui/weapons/), shown instead of the model in
	-- the fold cam's Weapon card, the backpack and the shop (UnlockMoment's view). A weapon not listed keeps its model.
	weapons = { pellet = "rbxassetid://81719908097336", popper = "rbxassetid://103653471923097", staple = "rbxassetid://118333230187923", thumbtack = "rbxassetid://103311053686904",
		spitball = "rbxassetid://120997031844552", rubber = "rbxassetid://139256420827842", paperclip = "rbxassetid://113743870644489", crayon = "rbxassetid://102048621975664", eraser = "rbxassetid://116593433234752", pencil = "rbxassetid://80052952754948" }, -- assets/ui/weapons/ (uploaded 2026-12-04, Alan's go)
	-- Hangar cubby shelf and Customize binder (assets/ui/hangarshelf/; concepts hangar-shelf-screen, hangar-customize-b).
	-- Uploaded 2026-10-21; white pieces (shelfTab, indexTab, statLabel, statBox, statBoxEmpty) are tinted in the game.
	hangarShelf = {
		chestAtlas = "rbxassetid://103691943840633", -- four 512-square classroom prize chest illustrations
		chestPrints = {
			paper = {
				closed = chestPose(nil, 0.06609, 0.945524, 0.179476, 0.437078, 0.900549),
				half = chestPose("132591200894328", 0.098633, 0.912109, 0.206055, 0.525391, 0.954102),
				open = chestPose("100893534667742", 0.098633, 0.912109, 0.06543, 0.525391, 0.954102),
			},
			trail_paper = {
				closed = chestPose("133041928005783", 0.098633, 0.912109, 0.286133, 0.525391, 0.952148),
				half = chestPose("104120222836440", 0.098633, 0.912109, 0.214844, 0.525391, 0.952148),
				open = chestPose("107010965642953", 0.098633, 0.912109, 0.056641, 0.525391, 0.952148),
			},
			sticker = {
				closed = chestPose(nil, 0.035473, 0.921242, 0.183699, 0.431799, 0.901605),
				half = chestPose("99628763494461", 0.070312, 0.889648, 0.198242, 0.520508, 0.955078),
				open = chestPose("100292044839725", 0.070312, 0.889648, 0.103516, 0.520508, 0.955078),
			},
			trail_sticker = {
				closed = chestPose("72168286821374", 0.072266, 0.887695, 0.291992, 0.520508, 0.952148),
				half = chestPose("128686172689937", 0.072266, 0.887695, 0.208008, 0.520508, 0.952148),
				open = chestPose("135780838866928", 0.072266, 0.887695, 0.104492, 0.520508, 0.952148),
			},
			blue_ribbon = {
				closed = chestPose(nil, 0.0625, 0.951172, 0.107422, 0.361328, 0.882812),
				half = chestPose("90060837824648", 0.12207, 0.90332, 0.132812, 0.418945, 0.948242),
				open = chestPose("126456745575561", 0.12207, 0.90332, 0.040039, 0.418945, 0.948242),
			},
			trail_blue_ribbon = {
				closed = chestPose("125775721419723", 0.12207, 0.90332, 0.303711, 0.418945, 0.949219),
				half = chestPose("118644264740583", 0.12207, 0.90332, 0.130859, 0.418945, 0.949219),
				open = chestPose("104583096106963", 0.12207, 0.90332, 0.039062, 0.418945, 0.949219),
			},
			golden_star = {
				closed = chestPose(nil, 0.03125, 0.933594, 0.105469, 0.361328, 0.884766),
				half = chestPose("88739964375231", 0.099609, 0.921875, 0.123047, 0.431641, 0.958008),
				open = chestPose("110249064733737", 0.099609, 0.921875, 0.030273, 0.431641, 0.958008),
			},
			trail_golden_star = {
				closed = chestPose("73901848753717", 0.099609, 0.921875, 0.264648, 0.431641, 0.959961),
				half = chestPose("75291758128619", 0.099609, 0.921875, 0.12207, 0.431641, 0.959961),
				open = chestPose("88329781539917", 0.099609, 0.921875, 0.02832, 0.431641, 0.959961),
			},
		},
		bg = { "rbxassetid://133397690165754", "rbxassetid://105639322311566", "rbxassetid://115182631090136", "rbxassetid://116475380443993" },
		cubbyBack = "rbxassetid://103396781406593", cubbyFront = "rbxassetid://91837232661923",
		endLeft = "rbxassetid://77250322353606", endRight = "rbxassetid://70512922987121",
		outline = "rbxassetid://107004369377864", shelfTab = "rbxassetid://130611353722432",
		binderLeft = "rbxassetid://113985177433175", binderRight = "rbxassetid://110535459444634",
		indexTab = "rbxassetid://76160948676401", buttonOrange = "rbxassetid://126851776000245",
		statsPaper = "rbxassetid://109589083209118", statLabel = "rbxassetid://92620076840621",
		statBox = "rbxassetid://80213400784355", statBoxEmpty = "rbxassetid://138489607891947",
		statsWide = "rbxassetid://116985768932063", -- the stats paper with more ruled paper in the middle
	},
	results = {
		goldStar = "rbxassetid://120331771075457",
		reportCard = "rbxassetid://128117594054510", -- the results card, a school report card (tools/art/report_card.py)
		redRing = "rbxassetid://113608942156117", -- red pen loop round your place and A+ grades
		rowHighlight = "rbxassetid://137797402914609",
		strip = { blue = "rbxassetid://129866047095335", pink = "rbxassetid://82556466719896", green = "rbxassetid://78583732906300" },
		xpCard = "rbxassetid://76765257093865",
		xpFrame = "rbxassetid://87963878165241",
		xpFill = "rbxassetid://86284438244594",
	},
	-- Rank badges, Creased to Phoenix in order (assets/ui/ranks/, docs/decisions/2026-11-30-ranks-by-level.md; shared/Ranks).
	ranks = { "rbxassetid://132574252628800", "rbxassetid://135208728997569", "rbxassetid://100798239152223",
		"rbxassetid://121045011281392", "rbxassetid://110327279699187", "rbxassetid://109176123240687", "rbxassetid://73440315665423",
		"rbxassetid://111225741482964", "rbxassetid://114071302121730", "rbxassetid://93180014113597" },
	-- The Hangar Range (assets/ui/range/; concept range-stage-view-2). Uploaded by Alan 2026-10-19; stage placed by RangeStage.
	range = {
		backdrop = "rbxassetid://94046304178728", board = "rbxassetid://97516109717403", bushes = "rbxassetid://134471401038099",
		curtainSide = "rbxassetid://116963270764119", lamp = "rbxassetid://110133720046199", ledge = "rbxassetid://83361502931301",
		scoreCard = "rbxassetid://74344471965466", scrap = "rbxassetid://99061707185371", selected = "rbxassetid://77346158317983",
		stripBlue = "rbxassetid://131414222716997", stripGreen = "rbxassetid://100375019576740", stripPurple = "rbxassetid://120263472105237",
		stripRed = "rbxassetid://119370059843524", stripYellow = "rbxassetid://140725343009257", tag = "rbxassetid://122262745222580",
		targetBlue0 = "rbxassetid://100466545549362", targetBlue1 = "rbxassetid://128566339922684", targetBlue2 = "rbxassetid://87900694765128",
		targetBlue3 = "rbxassetid://71108629384860", targetBlueHalfBack = "rbxassetid://87721412385746", targetBlueHalfFront = "rbxassetid://103402635695263",
		targetRed0 = "rbxassetid://126437968441823", targetRed1 = "rbxassetid://137592640177793", targetRed2 = "rbxassetid://84568946527791",
		targetRed3 = "rbxassetid://88905940775675", targetRedHalfBack = "rbxassetid://84780552790739", targetRedHalfFront = "rbxassetid://76528143101157",
		title = "rbxassetid://80054477461939", townArch = "rbxassetid://119197903146535", townClock = "rbxassetid://102556615538053",
		townRowA = "rbxassetid://96402057689663", townRowB = "rbxassetid://116332950561387", townRowC = "rbxassetid://74758506901640",
		townStepped = "rbxassetid://123872596852658", townTwin = "rbxassetid://96182028767221",
		-- The row-picker plates (Alan approved the assembled preview 2026-10-19).
		pickerClose = "rbxassetid://116543412917354", pickerMedium = "rbxassetid://84215014991333", pickerLong = "rbxassetid://113259560270392",
		pickerAll = "rbxassetid://110076308959196", pickerStand = "rbxassetid://140191552193282",
	},
	-- The Training board (assets/ui/trainingboard/; concept training-board-c). Uploaded by Alan 2026-10-19.
	trainingboard = {
		bg = { "rbxassetid://91520224114176", "rbxassetid://121622096406913", "rbxassetid://99839578988261", "rbxassetid://139377949748377" },
		title = "rbxassetid://127148292972405", paperFlight = "rbxassetid://73124461274469", paperCombat = "rbxassetid://77127618909836",
		paperHangar = "rbxassetid://71935281954018", paperRange = "rbxassetid://96038284662893",
		stripGreen = "rbxassetid://116436557781990", stripRed = "rbxassetid://105160400934566", tick = "rbxassetid://91100704633557",
	},
	ingame = {
		clipboard = "rbxassetid://131222070269430",
		stickyNote = "rbxassetid://97874141587630",
		-- The sticky note with more plain paper (same tape, same peeled corner) for the wide notes over the game and menus.
		stickyWide = "rbxassetid://91429942593722",
		indexCard = "rbxassetid://127869005862718",
		tapeLabel = "rbxassetid://72074243508272",
		-- The first fold's red-ink stamp (.planning/first-fold/preview.py; Alan's go 2026-12-04), 856 x 193.
		firstFoldStamp = "rbxassetid://133572849911226",
		-- The welcome chest's crayon banner, 1363 x 213 (.planning/welcome-chest/banner.png; uploaded 2026-12-12).
		welcomeBanner = "rbxassetid://94614935610293",
		-- The chest prize's cream sheet, 1650 x 760 (.planning/prize-card/make_paper.py: the shop's item square widened
		-- from its own torn ends; uploaded 2026-12-12).
		prizePaper = "rbxassetid://119956883376895",
		-- The bounty notice's torn paper target mark, 512 x 512 (MatchNotices; .planning/interactions/bounty; Alan's go 2026-12-16).
		bountyTarget = "rbxassetid://81235411628480",
		-- The winners' crowd: clapping hands | a paper ball, 256 each (tools/art/crowd.py; uploaded 2026-12-16, Alan's go).
		crowd = "rbxassetid://127839112872931",
	},
	-- The pictures that say things without words: sixteen cells of 256 (client Guide; .planning/going-down/pack.py).
	guide = "rbxassetid://78851608358337",
	-- The reactions' crayon sheets and their folding (tools/art/reactions.py; uploaded 2026-12-16, Alan's go).
	reactions = { sheets = "rbxassetid://79096783448444", folds = { "rbxassetid://112418686335037", "rbxassetid://112555061281267" } },
	-- The unlock backpack (docs/plan/UNLOCK-PLAN.md; tools/art/unlock_pieces.py, uploaded 2026-11-11). unzip1/2: twelve
	-- in-between pictures of the zipper's part of the bag, 512x280 each, two across and three down per sheet.
	unlock = {
		sheet = "rbxassetid://82152248568520",
		sheetTapes = "rbxassetid://131799596325771",
		tape = "rbxassetid://111070777272720",
		bagClosed = "rbxassetid://88477284146371",
		bagOpen = "rbxassetid://82620452622887",
		pull = "rbxassetid://77723405812234",
		buttonCream = "rbxassetid://135556616351772",
		unzip1 = "rbxassetid://74726486836587",
		unzip2 = "rbxassetid://80741297978873",
	},
	-- The main menu's quick profile card, the "student ID card" (Alan 2026-12-04; .planning/profile-sheet/pack.py, places
	-- in assets/ui/profile/ready/ProfileCardLayout.txt). Uploaded 2026-12-04 with his go; not built into the menu yet.
	profile = { card = "rbxassetid://132064289603195", pieces1 = "rbxassetid://78466530402451", pieces2 = "rbxassetid://132960605131879" },
	-- The Missions overlay, the "Mission Planner" (Alan 2026-12-04; .planning/missions/planner/pack.py, places in
	-- assets/ui/planner/ready/PlannerLayout.txt, shadows baked in). Uploaded 2026-12-04 with his go.
	planner = {
		title = "rbxassetid://98462358746890", bookLeft = "rbxassetid://122344140392632",
		bookRight = "rbxassetid://96906922571687", pieces1 = "rbxassetid://86798799534004",
		pieces2 = "rbxassetid://140434858291191",
	},
	-- Flight HUD pieces (assets/ui/hud/; concepts hud-concept-1/2). White pieces are tinted in the game.
	hud = {
		notebook = "rbxassetid://110123970547575",
		-- The match strip's pencil (.planning/match-strip/build.py; Alan's go 2026-12-04): tip, paper ends and eraser on
		-- one picture (FlightHUD's PENCIL rects), and the plain middle that repeats.
		pencilEnds = "rbxassetid://99148098908822", pencilMiddle = "rbxassetid://138604207012240",
		incoming = "rbxassetid://76239099114989",
		scribble = "rbxassetid://105921512119910",
		arrow = "rbxassetid://93844659261583",
		googlyEye = "rbxassetid://89969769159012", -- "Watching ..." in a duel, two a side (.planning/beta-05/googly)
		ring = "rbxassetid://114300284068045",
		bracket = "rbxassetid://133288006521198",
		keyBox = "rbxassetid://116389741682536",
		slip = "rbxassetid://99725754287779",
		pinRed = "rbxassetid://118269057146968",
		pinBlue = "rbxassetid://96658237976750",
	},
	-- Tutorial "look here" pieces (assets/ui/tutorial/; concept ui-concepts/attention-*.png), already coloured.
	tutorial = {
		frameBox = "rbxassetid://131513208633678",
		frameRing = "rbxassetid://70377535387263",
		burst = "rbxassetid://136087187968614",
		tag = "rbxassetid://129673420830598",
		arrow = "rbxassetid://128216360516580",
		dash = "rbxassetid://98525696595946",
	},
	-- Phone thumb controls: peel stickers and a white crayon disc the game tints (assets/ui/touch/; Alan 2026-10-28,
	-- concept ui-concepts/touch-buttons-c.png).
	touch = {
		button = "rbxassetid://99172959589315",
		crayon = "rbxassetid://94809350640708",
		knob = "rbxassetid://104777249893802",
		pad = "rbxassetid://72128861834878",
	},
	-- Hidden paper targets (assets/ui/targets/; concept mode-concepts/paper-targets.png), keyed by design name.
	targets = {
		broccoli = "rbxassetid://108546335442787",
		homework = "rbxassetid://88512104511264",
		["alarm-clock"] = "rbxassetid://84701674941062",
		bath = "rbxassetid://90423529121981",
		["dentist-chair"] = "rbxassetid://97152656695637",
		spider = "rbxassetid://125477512745397",
		vacuum = "rbxassetid://140040954684836",
		spinach = "rbxassetid://122359271557135",
	},
	shop = { -- tools/art/shop_pieces.py + tools/ui_pieces.py shop (the shop window, docs/plan/SHOP-SCREEN-PLAN.md): one line per picture
		cardFeatured = { "rbxassetid://109350685168128", "rbxassetid://133999704976841" },
		cardFree = { "rbxassetid://123435100238281", "rbxassetid://129567415203527" },
		titlebar = { "rbxassetid://129278568963634", "rbxassetid://84591303165946" },
		window = { "rbxassetid://85847504924649", "rbxassetid://75953788455433", "rbxassetid://119974641694183", "rbxassetid://136863930228747" },
		burstNew = "rbxassetid://123807075876650", buyGreen = "rbxassetid://104184527762017", cardBoostBlue = "rbxassetid://131203161452247",
		cardBoostGreen = "rbxassetid://104605541267248", cardPackOrange = "rbxassetid://94393638307695", cardPassGreen = "rbxassetid://128816243821449",
		cardPassPurple = "rbxassetid://116958490813168", chalkLine = "rbxassetid://114988025416823", circlePale = "rbxassetid://127990550788694",
		claimGreen = "rbxassetid://104327351071076", close = "rbxassetid://134979180797968", giftButton = "rbxassetid://89472568490471",
		giftFriend = "rbxassetid://102619503794948", giftWhite = "rbxassetid://92713322166615", iconClockPaper = "rbxassetid://111323307940989",
		iconClockStar = "rbxassetid://86817474055375", iconGiftBag = "rbxassetid://86378458829477", iconGiftBox = "rbxassetid://87776816300043",
		jarEmpty = "rbxassetid://138886973609009", jarFull = "rbxassetid://87510712237686", -- the Paper jar: the same jar empty and full (they line up)
		iconPaperBox = "rbxassetid://73638284862498", iconPaperPile = "rbxassetid://84608007092732", iconPaperSmall = "rbxassetid://80162590764517",
		iconPassPaper = "rbxassetid://117490948455704", iconPassStar = "rbxassetid://84672388952268", iconStack = "rbxassetid://109929418349896",
		itemSquare = "rbxassetid://73215115302648", labelDark = "rbxassetid://126046584555047", pin = "rbxassetid://100661516398576",
		rays = "rbxassetid://79649352891291", scrollbar = "rbxassetid://82145966556765", sparkle = "rbxassetid://136882312783616",
		stickerWhite = "rbxassetid://125124188558418",
		-- The chest cards' value badge (Alan's pick A, 2026-12-13), its two paper layers (uploaded on his go).
		chestBadgeBack = "rbxassetid://102576750433871", chestBadgeRed = "rbxassetid://119504448217936", tabClock = "rbxassetid://78927535946546", tabCream = "rbxassetid://75306423156269",
		tabPaper = "rbxassetid://137070263152385", tabStar = "rbxassetid://132455149895242", tabTicket = "rbxassetid://73862554497521",
		tabYellow = "rbxassetid://124853096598673", ticks = "rbxassetid://110888203612570",
	},
	-- The shop's papers (client/PaperPieces says where each piece sits; tools/art/shop_papers.py cuts them).
	-- Uploaded 2026-12-19 with Alan's go (assets/ui/shopdeals/uploads).
	shopdeals = { strips = "rbxassetid://88825692903212", cards = "rbxassetid://77846905637055", sky = "rbxassetid://103602554711454", frame = "rbxassetid://97029239952792", cork = "rbxassetid://111394337066569",
		sheet = { "rbxassetid://75589227169683", "rbxassetid://93530239920168", "rbxassetid://71380666927146", "rbxassetid://93655572722978" } },
	emoteshop = {
		-- The Emotes page's classroom (Alan's OK 2026-11-25): 1920 x 1280 in 2x2 tiles of 960 x 640, the page's 1080 rows
		-- in the middle; the TV's glass is see-through.
		room = { "rbxassetid://90973429640497", "rbxassetid://71827894121466", "rbxassetid://125478539564992", "rbxassetid://88088186441683" },
	},
	-- The Gift Calendar (the daily gift), cut from Alan's approved concept (.planning/daily-gift/build/pack.py):
	-- the paper as two tiles and every other piece on one sheet (client/GiftCalendarLayout says where each sits).
	-- Uploaded 2026-12-02 with Alan's go (assets/ui/dailygift/uploads/*-v3.json: torn plates, his notes).
	dailygift = { sheets = { "rbxassetid://94030709900303", "rbxassetid://101173400393271" },
		tiles = { "rbxassetid://101157675449389", "rbxassetid://90711245226641" } },
	-- The papers round a chest's prize, one sheet of pieces per chest (client/ChestPapersLayout says where each sits;
	-- .planning/chest-sure/build/pack.py; Alan 2026-12-15: made like the chest that was opened).
	chestPapers = { paper = "rbxassetid://74908161078705", sticker = "rbxassetid://140215242687466",
		blue_ribbon = "rbxassetid://119650626899164", golden_star = "rbxassetid://79397875115953" },
	-- The Treasure Map, cut from Alan's approved concept (.planning/playtime/cut_map.py, pack_map.py): the blue sheet as
	-- 2x2 tiles and every other piece packed on two sheets (TreasureMapLayout says where each sits).
	playtime = {
		map = { sheets = { "rbxassetid://130567204321242", "rbxassetid://94759942539158" },
			tiles = { "rbxassetid://122588639790930", "rbxassetid://113566291003064", "rbxassetid://77176013249575", "rbxassetid://78435864773525" },
			-- The same sheet on its own, no cork round it and no tape (.planning/playtime/cut_sheet.py): the map over the
			-- live game at the desk (assets/ui/playtime/ready/map-float-tile-*.png).
			floatTiles = { "rbxassetid://132013333470089", "rbxassetid://121630549888208", "rbxassetid://74597328684849", "rbxassetid://124745523418207" } },
		-- "Pick one!" (the chest's choice): assets/ui/playtime/ready/pick-*.png, places in client/PickOneLayout.
		pick = { sheets = { "rbxassetid://87521661536486", "rbxassetid://76042717627207" }, wheel = "rbxassetid://103666941718225", rays = "rbxassetid://108102923532684",
			chest = { closed = { "rbxassetid://134011744607570" }, half = { "rbxassetid://75879732596947" },
				open = { "rbxassetid://113078538295922", "rbxassetid://102126065118960" } }, -- (the wide chest: two halves)
			tiles = { "rbxassetid://92528135351294", "rbxassetid://139731555516873", "rbxassetid://110617567829085", "rbxassetid://134761342712218" } },
	},
	-- The 0.5 modes' small pictures (docs/plan/BETA-05-SCREENS.md), put down by name (client/DayArt): { sheet, x, y, w, h }. Made by
	-- .planning/beta-05/build/pack.py; the upload records are in assets/models/day-modes/upload. Still without a picture: cardDuel stripPaper backPaper dayCard.
	day = {
		-- small-1.png
		ballRed = { "rbxassetid://73564083097863", 57, 8, 227, 240 },
		inkPlane = { "rbxassetid://73564083097863", 371, 8, 281, 240 },
		aPlus = { "rbxassetid://73564083097863", 690, 20, 325, 216 },
		crown = { "rbxassetid://73564083097863", 21, 264, 299, 240 },
		bulb = { "rbxassetid://73564083097863", 401, 264, 220, 240 },
		voteBox = { "rbxassetid://73564083097863", 737, 264, 231, 240 },
		chalkboard = { "rbxassetid://73564083097863", 24, 520, 293, 240 },
		modeFfa = { "rbxassetid://73564083097863", 349, 539, 325, 202 },
		modeTeam = { "rbxassetid://73564083097863", 690, 545, 325, 189 },
		modeAirspace = { "rbxassetid://73564083097863", 47, 776, 246, 240 },
		modeFan = { "rbxassetid://73564083097863", 349, 784, 325, 223 },
		-- small-2.png
		ballBlue = { "rbxassetid://118544675068230", 14, 8, 227, 240 },
		inkDrop = { "rbxassetid://118544675068230", 288, 8, 191, 240 },
		dotFull = { "rbxassetid://118544675068230", 521, 8, 237, 240 },
		dotEmpty = { "rbxassetid://118544675068230", 777, 8, 237, 240 },
		flagRed = { "rbxassetid://118544675068230", 8, 265, 240, 237 },
		flagBlue = { "rbxassetid://118544675068230", 264, 274, 240, 219 },
		shield = { "rbxassetid://118544675068230", 531, 264, 217, 240 },
		planeWhite = { "rbxassetid://118544675068230", 776, 281, 240, 205 },
		desk = { "rbxassetid://118544675068230", 21, 520, 214, 240 },
		robot = { "rbxassetid://118544675068230", 264, 530, 240, 220 },
		clothespin = { "rbxassetid://118544675068230", 583, 520, 114, 240 },
		blimp = { "rbxassetid://118544675068230", 776, 589, 240, 102 },
		clothesline = { "rbxassetid://118544675068230", 8, 836, 1008, 87 },
		-- cards-1.png
		cardGrab = { "rbxassetid://129219011754930", 6, 4, 1011, 504 },
		cardInk = { "rbxassetid://129219011754930", 4, 524, 1016, 488 },
		-- cards-2.png
		cardHomework = { "rbxassetid://130756549789080", 4, 10, 1016, 492 },
		cardGold = { "rbxassetid://130756549789080", 4, 520, 1016, 495 },
		-- cards-3.png
		cardLast = { "rbxassetid://82351451883175", 4, 8, 1016, 495 },
		cardBlimp = { "rbxassetid://82351451883175", 4, 521, 1016, 493 },
	},
}
