# The places clicks.py can check: each starts from the main menu (or the desk) and ends there.
OUT = ("Play", "Tutorial", "Invite", "Join", "Catch")  # they leave the menu: pressed in their own checks
def shop(tab, **k): return lambda c: c.page("shop-" + tab, ["Shop", "Tab" + tab], only="ShopScreen", **k)
PAGES = {
    "menu": lambda c: c.page("menu", skip=OUT + ("Flip", "HowItWorks")),
    "note": lambda c: (c.page("invite note", skip=OUT + ("Hangar", "Settings", "Feedback", "Shop", "Emotes", "Missions", "Rewards", "Boosts", "Chest", "Chests")), c.page("invite back", ["HowItWorks"], skip=OUT, only="none")),
    "settings": lambda c: [c.page("settings " + w, ["Settings", w], only="SettingsScreen") for w in ("Controls", "Sound", "Screen", "Crosshair")],
    "feedback": lambda c: c.page("feedback", ["Feedback"], only="FeedbackScreen"),
    "missions": lambda c: c.page("missions", ["Missions"], only="MissionsScreen"),
    "rewards": lambda c: c.page("rewards", ["Rewards"], only="TreasureMap"),
    "boosts": lambda c: c.page("boosts", ["Boosts"], only="BoostsScreen"),
    "chests": lambda c: (c.page("chests", ["Chests"], only="ChestsScreen", skip=("OpenEarned",)), c.page("chest odds", ["Chests", "ChestOdds"], only="ChestsScreen"), c.page("chest goals", ["Chests", "ChestGoals"], only="ChestsScreen")),
    "emotes": lambda c: c.page("emotes", ["Emotes"], only="EmoteShop"),
    "hangar": lambda c: c.page("hangar", ["Hangar", "TabLoadouts"], only="HangarScreen"),
    "presets": lambda c: c.page("presets", ["Hangar", "TabPresets"], only="HangarScreen"),
    "shopdry": lambda c: [shop(t, dry=True)(c) for t in ("Featured", "Deals", "Chests", "Parts", "Boosts", "Paper")],
    **{"shop" + t.lower(): shop(t) for t in ("Featured", "Deals", "Chests", "Parts", "Boosts", "Paper")},
}
for slot in ("body", "nose", "wings", "tail", "weapons", "boost", "skin", "trail"):
    PAGES["custom-" + slot] = lambda c, slot=slot: c.page("customize " + slot, ["Hangar", "TabLoadouts", "Customize", "Tab" + slot], only="HangarScreen")

# The desk in a match: its things are in the room, so each is found by its part and pressed where a player would.
PARTS = """local cam, l, near = workspace.CurrentCamera, {}, nil
for _, p in workspace:GetDescendants() do if p.Name == "MechanicTap" and p:IsA("BasePart") then local d = (p.Position - cam.CFrame.Position).Magnitude if not near or d < near[2] then near = { p, d } end end end
local function spot(name, cf) local v = cam:WorldToViewportPoint(cf.Position) table.insert(l, string.format("%s|%.0f|%.0f|%.1f", name, v.X, v.Y - 58, v.Z)) end
local folder = near[1].Parent
for _, p in folder:GetChildren() do
	if p:IsA("BasePart") then
		spot(p.Name, p.CFrame)
		if p.Size.X > 5 then spot(p.Name .. " left", p.CFrame * CFrame.new(p.Size.X * .4, p.Size.Y * -.3, 0)) spot(p.Name .. " right", p.CFrame * CFrame.new(p.Size.X * -.4, p.Size.Y * .3, 0)) end
	elseif p:IsA("Model") then
		local cf, size = p:GetBoundingBox() spot(p.Name, cf)
		spot(p.Name .. " top", CFrame.new(cf.Position + Vector3.new(0, size.Y * .42, 0))) spot(p.Name .. " foot", CFrame.new(cf.Position - Vector3.new(0, size.Y * .42, 0)))
	end
end
return table.concat(l, "\\n")"""
def desk(c, only=None, names=False):
    import re, time
    c.press("Play", "MenuBoard", 6)
    c.k.lua('game.Players.LocalPlayer:SetAttribute("PlaytimeReady", 1) return 1'); time.sleep(1)  # (the chest's mark shows)
    said = [l.split("|") for l in c.k.lua(PARTS).splitlines() if l.count("|") == 3]
    c.look("desk")
    if names: print("\n".join(" ".join(s) for s in said)); return
    view = [float(v) for v in c.k.lua('local v = workspace.CurrentCamera.ViewportSize return v.X .. " " .. v.Y').split()]
    home, done = c.run("OPEN()"), set()
    for name, x, y, z in said:
        x, y = float(x), float(y)
        if float(z) <= 0 or not (4 < x < view[0] - 4 and -54 < y < view[1] - 62) or (only and not re.search(only, name)) or (round(x / 8), round(y / 8)) in done: continue
        done.add((round(x / 8), round(y / 8)))
        c.click(x, y, 1.1); now = c.run("OPEN()")
        state = c.k.lua('local p = workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId)) return p and tostring(p:GetAttribute("State")) or "no plane"')
        print("   %-24s at %4.0f,%4.0f -> %s%s" % (name, x, y, "nothing" if now == home else " ".join("+" + g for g in now.split(",") if g not in home.split(",")), "" if state == "DESK" else "  PLANE " + state))
        if now != home and not c.shut(home): print("   !! stuck on", now); c.look("desk-stuck"); return
        if state != "DESK": print("   (it flew: stopping here)"); return
PAGES["desk-new"] = lambda c: desk(c, only=r"^(Bang$|Bang top|Page|Clipboard foot|Pegboard$|CrayonWrap|Sign$|Goal2$|Chest$)")
PAGES["deskparts"] = lambda c: desk(c, names=True)
PAGES["desk"] = lambda c: desk(c, only=r"^(Cork|GoalsTitle|Goal\d|Bang|Chest|Page|Clipboard|CrayonWrap|Pegboard|Mechanic|Sign)")
PAGES["deskpage"] = lambda c: (c.press("Play", "MenuBoard", 6), c.page("desk buttons", skip=("Launch", "Invite")))

# One button pressed at human speed (down, a tenth of a second, up) on a grid over its whole drawn art: how many count.
def spots(c, name, gui="MenuBoard", path=(), cols=7, rows=3):
    base = c.run("OPEN()")
    for p in path: c.press(p)
    here = c.run("OPEN()")
    b = next((b for b in c.buttons() if b["name"] == name and b["gui"] == gui), None)
    if not b: print("   no", name); return
    (x0, y0), (w, h) = [float(v) for v in b["box"][:2]], [float(v) for v in b["box"][2:]]
    lines, hits = [], 0
    for j in range(rows):
        line = ""
        for i in range(cols):
            x, y = x0 + w * (.04 + .92 * i / (cols - 1)), y0 + h * (.08 + .84 * j / (rows - 1))
            c.k.tool("user_mouse_input", {"datamodel_type": "Client", "actions": [{"action": "moveTo", "x": x + c.shift, "y": y}, {"action": "wait", "wait_time_ms": 200}, {"action": "mouseButtonDown", "mouse_button": "left"}, {"action": "wait", "wait_time_ms": 110}, {"action": "mouseButtonUp", "mouse_button": "left"}]})
            import time; time.sleep(.9)
            opened = c.run("OPEN()") != here; hits += opened; line += "#" if opened else "."
            if opened and not c.shut(here): print("   !! stuck"); return
            c.k.tool("user_mouse_input", {"datamodel_type": "Client", "actions": [{"action": "moveTo", "x": 5 + c.shift, "y": 300}]})
        lines.append(line)
    print("   SPOTS %-12s %d of %d count   %s" % (name, hits, cols * rows, " / ".join(lines)))
for n in ("Emotes", "Settings", "Feedback", "Hangar"): PAGES["spots-" + n] = lambda c, n=n: spots(c, n)

def match(c):
    c.press("Play", "MenuBoard", 6)
    c.page("desk buttons", skip=("Launch", "Invite", "Ask"))
    c.page("pause", ["Menu"], only="PauseScreen", skip=("Leave",))
    c.page("leave?", ["Menu", "Leave"], only="PauseScreen", skip=("ConfirmLeave",))
PAGES["match"] = match

# A brand-new player's first minutes, as they are led (FirstVisit): a picture at each step, every press a real one.
def newplayer(c):
    import time
    root = 'game.ReplicatedStorage.FlyFightPaper'
    state = lambda: c.k.lua('local p = workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId)) return p and tostring(p:GetAttribute("State")) or "no plane"')
    c.k.lua(root + ':SetAttribute("DevFirstVisit", true) return 1'); time.sleep(1.5); c.look("new-1-menu")
    c.press("Play", "MenuBoard", 6); c.look("new-2-desk"); print("   at the desk:", state())
    c.k.lua(root + ':SetAttribute("DevFirstVisit", "mechanic") return 1'); time.sleep(1.5); c.look("new-3-mechanic")
    said = dict((l.split("|")[0], l.split("|")[1:]) for l in c.k.lua(PARTS).splitlines() if l.count("|") == 3)
    for name in ("Sign right", "Mechanic"):
        x, y, _ = said[name]; c.click(float(x), float(y), 1.2); print("   pressed his", name, "->", c.run("OPEN()"))
        if "PitStop" in c.run("OPEN()"): break
    c.look("new-4-sheet")
    print("   sheet buttons:", "; ".join(b["name"] + " " + b["words"][:14] for b in c.buttons() if b["gui"] == "PitStop"))
    for name in ("Presets", "Fighter", "Fly this"):
        ok = c.press(name, "PitStop", 1.5); print("   pressed", name, ok); c.look("new-5-" + name)
    print("   then:", c.run("OPEN()"), state())
PAGES["newplayer"] = newplayer

PAGES["giftfriend"] = lambda c: c.page("gift a friend", ["Shop", "GiftFriend"], only="ShopScreen")
def corner(name): return lambda c: next((c.click(*b["odd"]) for b in c.buttons() if b["name"] == name), None)  # pressed near its corner
PAGES["chestpage"] = lambda c: (c.page("chest page", ["Shop", "TabChests", corner("Chest_paper")], only="ShopScreen", skip=("OpenYours",)), c.page("chest buy with Paper", ["Shop", "TabChests", "BuyPaper"], only="ShopScreen", skip=("ConfirmPaper",)))
PAGES["leave"] = lambda c: (c.press("Play", "MenuBoard", 6), c.page("leave?", ["Menu", "Leave"], only="PauseScreen", skip=("ConfirmLeave",)))

# Every page that can be open in a match: can the desk behind it be pressed? (the goals board, the chest, the mechanic, the clipboard)
def behind(c):
    import time
    c.press("Play", "MenuBoard", 6); home = c.run("OPEN()")
    said = {l.split("|")[0]: [float(v) for v in l.split("|")[1:3]] for l in c.k.lua(PARTS).splitlines() if l.count("|") == 3}
    things = {n: said[n] for n in ("Cork", "Chest", "Mechanic", "Page") if n in said}
    for label, path in (("pause", ["Menu"]), ("settings", ["Menu", "Settings"]), ("feedback", ["Menu", "Feedback"]), ("boosts", ["Menu", "Boosts"])):
        for p in path: c.press(p)
        here = c.run("OPEN()"); line = []
        for n, (x, y) in things.items():
            c.click(x, y, 1.0); now = c.run("OPEN()")
            if now != here: line.append(n + " opened " + now); c.shut(home); [c.press(p) for p in path]
        print("   %-10s %s" % (label, "; ".join(line) or "nothing behind it can be pressed")); c.shut(home)
    for label, (x, y) in (("missions", things["Cork"]), ("map", things["Chest"]), ("pit stop", things["Mechanic"])):
        c.click(x, y, 1.3); here = c.run("OPEN()"); line = []
        for n, (a, b) in things.items():
            c.click(a, b, 1.0); now = c.run("OPEN()")
            if now != here: line.append(n + " -> " + now); c.shut(home); c.click(x, y, 1.3)
        print("   %-10s %s" % (label, "; ".join(line) or "nothing behind it can be pressed")); c.shut(home)
PAGES["behind"] = behind

# From the desk: the shop (Boosts > Get more), the Hangar and its Customize page, with the desk behind them.
def behind2(c):
    import time
    c.press("Play", "MenuBoard", 6); home = c.run("OPEN()")
    for label, path in (("shop", ["Menu", "Boosts", "GetMore"]), ("hangar", ["Menu", "Hangar"]), ("customize", ["Menu", "Hangar", "Customize"])):
        for p in path: c.press(p, wait=1.8)
        here = c.run("OPEN()"); print("  ", label, here, "| taps reach:", c.run('LEAK("%s")' % ("ShopScreen" if label == "shop" else "HangarScreen")))
        c.look("behind-" + label); print("   back:", c.shut(home), c.run("OPEN()"))
PAGES["behind2"] = behind2

def thing(name):  # press one of the desk's things
    def go(c):
        for l in c.k.lua(PARTS).splitlines():
            b = l.split("|")
            if b[0] == name and len(b) == 4: c.click(float(b[1]), float(b[2]), 1.4); return
    return go
def pit(c):
    c.press("Play", "MenuBoard", 6)
    c.page("pit stop", [thing("Mechanic")], only="PitStop", skip=("Fresh", "Fly"))
    c.page("pit stop presets", [thing("Mechanic"), "Presets"], only="PitStop", skip=("Fresh", "Fly", "Close", "Customize"))
def standings(c):
    if "Menu" in c.run("OPEN()"): c.press("Play", "MenuBoard", 6)
    c.page("standings", ["Standings"], only="Scoreboard"); c.page("invite paper", ["Invite friends"], skip=("Launch",))
PAGES["pit"], PAGES["standings"] = pit, standings
def rows(c):
    c.press("Play", "MenuBoard", 6); c.press("Standings")
    for n in ("Row1", "Row5", "Row5", "Row8", "Row3"):
        b = next(b for b in c.buttons() if b["name"] == n and b["gui"] == "Scoreboard")
        c.click(*b["at"], 1.0)
        print("   pressed", n, "->", [x["name"] + ":" + x["words"] for x in c.buttons() if x["gui"] == "Scoreboard" and not x["name"].startswith("Row")]); c.look("rows-" + n)
PAGES["rows"] = rows

def inmatch(c):  # everything that opens at the desk, in one match
    c.press("Play", "MenuBoard", 6)
    c.page("desk buttons", skip=("Launch", "Invite", "Ask"))
    c.page("pause", ["Menu"], only="PauseScreen", skip=("Leave",)); c.page("leave?", ["Menu", "Leave"], only="PauseScreen", skip=("ConfirmLeave",))
    c.page("pit stop", [thing("Mechanic")], only="PitStop", skip=("Fresh", "Fly"))
    c.page("standings", ["Standings"], only="Scoreboard", skip=tuple("Row%d" % i for i in range(1, 13)))
PAGES["inmatch"] = inmatch

PAGES["board"] = lambda c: (c.press("Play", "MenuBoard", 6), c.page("standings", ["Standings"], only="Scoreboard", skip=tuple("Row%d" % i for i in range(1, 13))))

# What comes up by itself in a match (fold cam, winners, report card, vote): every button as it appears, with a picture,
# and one real press near its corner for those in `press`.
def watch(c, seconds, press=(), seen=None, tag=""):
    import time
    seen = set() if seen is None else seen; t0 = time.time()
    while time.time() - t0 < seconds:
        for b in c.buttons():
            key = b["gui"] + "/" + b["name"]
            if key in seen or b["gui"] in ("DeskHangar", "GameMenu", "TouchControls") and tag != "fly": continue
            seen.add(key); note = []
            if b["ok"] < b["n"]: note.append("%d of %d spots; rest: %s" % (b["ok"], b["n"], b["rest"]))
            if b["high"] > b["n"] * .2: note.append("UNDER ROBLOX'S BUTTONS %d of %d" % (b["high"], b["n"])); c.bad.append((tag, key + " under Roblox's buttons"))
            if b["under"]: note.append("pressed through " + b["under"])
            if c.shift and min(b["w"], b["h"]) < 30: note.append("TINY %d x %d" % (b["w"], b["h"]))
            print("   %4.0f s %-34s %-22r %s" % (time.time() - t0, key, b["words"][:20], " | ".join(note)))
            c.look("%s-%s" % (tag, b["gui"]))
            if b["name"] in press or key in press:
                o, was = c.snap(); c.click(*b["odd"], .8); o2, now = c.snap()
                print("          pressed: %s" % ("something changed" if now != was or o2 != o else "NOTHING"))
        time.sleep(.6)
    return seen
def fire(c, *a): c.k.lua('game.ReplicatedStorage.FlyFightPaper.RoundAction:FireServer(%s) return 1' % ", ".join('"%s"' % x for x in a))
def endround(c):
    import time
    c.press("Play", "MenuBoard", 6); c.press("Launch", "DeskHangar", 2.5); seen = watch(c, 4, tag="fly")
    c.look("flying"); fire(c, "devFoldMe", "paid"); watch(c, 9, tag="foldcam", seen=seen, press=("React",))
    fire(c, "endMatch", "watch"); watch(c, 75, seen=seen, tag="round-end", press=("Clap", "Winner2", "GotIt", "VoteTDM", "VoteCONTROL"))
PAGES["endround"] = endround

# Flows a page at a time can't show: a long report, a chest opened, the day's gift, training and back out.
LONG = "The plane got stuck on the clock tower and then it would not turn. " * 14
def flows(c):
    import json, time
    c.press("Feedback", "MenuBoard", 1.5)
    c.k.lua('local b = game.Players.LocalPlayer.PlayerGui.FeedbackScreen:FindFirstChild("Box", true) b:CaptureFocus() b.Text = %s b.CursorPosition = #b.Text + 1 return 1' % json.dumps(LONG)); time.sleep(1); c.look("feedback-long")
    print("   long report:", c.k.lua('local g = game.Players.LocalPlayer.PlayerGui.FeedbackScreen local b, w = g:FindFirstChild("Box", true), g:FindFirstChild("Window", true) return #b.Text .. " letters, words " .. math.floor(b.TextBounds.Y) .. " tall, window " .. math.floor(w.AbsoluteSize.Y) .. ", scrolled " .. math.floor(w.CanvasPosition.Y) .. " of " .. math.floor(w.AbsoluteCanvasSize.Y)'))
    c.k.lua('local b = game.Players.LocalPlayer.PlayerGui.FeedbackScreen:FindFirstChild("Box", true) b:ReleaseFocus() return 1'); c.press("Send", "FeedbackScreen", .7); c.look("feedback-sent"); time.sleep(3); print("   after Send:", c.run("OPEN()"), "| kept:", c.k.lua('local s = game:GetService("ServerStorage"):GetAttribute("FeedbackRecent") return s and #s .. " letters on the server" or "nothing"', "Server"))
    c.shut("MenuBoard")
    c.press("Chests", "MenuBoard", 1.5); c.press("OpenEarned", "ChestsScreen", 1.0)
    for i in range(9):
        names = [b["name"] + ":" + b["words"][:14] for b in c.buttons() if b["gui"] == "ChestOpening"]; print("   chest", c.run("OPEN()"), names); c.look("chest-%d" % i)
        if "ChestOpening" not in c.run("OPEN()"): break
        if not c.press("Done", "ChestOpening", 1.2): c.click(*[float(v) for v in c.k.lua('local v = workspace.CurrentCamera.ViewportSize return v.X / 2 .. " " .. v.Y / 2 - 58').split()], 1.6)
    c.shut("MenuBoard"); print("   back at", c.run("OPEN()"))
    c.press("Rewards", "MenuBoard", 1.5); c.press("Tap", "TreasureMap", 1.5); print("   gift:", c.run("OPEN()"), [b["name"] for b in c.buttons() if b["gui"] == "DailyGiftScreen"][:6])
    c.press("claim", "DailyGiftScreen", 3.5); c.look("gift-claimed"); print("   after Claim:", c.run("OPEN()")); c.shut("MenuBoard")
    c.press("Tutorial", "MenuBoard", 7); c.look("training"); print("   training:", c.run("OPEN()"), ["%s/%s:%s" % (b["gui"], b["name"], b["words"][:16]) for b in c.buttons()][:14])
PAGES["flows"] = flows

def training(c):
    import json
    c.press("Tutorial", "MenuBoard", 2.5); print("   taps reach:", c.run('LEAK("TrainingBoard")'))
    c.page("training board", only="TrainingBoard", dry=True)
    b = next(b for b in c.buttons() if b["name"] == "Whole"); x, y, w, h = b["box"]; print("   the card's picture pressed:")
    c.click(x + w * .5, y + h * .45, 9); print("   ->", c.run("OPEN()"), c.k.lua('return tostring(game.ReplicatedStorage.FlyFightPaper:GetAttribute("TutorialOpen")) .. " " .. tostring(game.ReplicatedStorage.FlyFightPaper:GetAttribute("TutorialLesson"))')); c.look("lesson")
    print("   buttons:", ["%s/%s:%s" % (b["gui"], b["name"], b["words"][:16]) for b in c.buttons()][:12])
PAGES["training"] = training
PAGES["drymenus"] = lambda c: [c.page(n, p, only=g, dry=True) for n, p, g in (
    ("gift a friend", ["Shop", "GiftFriend"], "ShopScreen"), ("emotes", ["Emotes"], "EmoteShop"), ("rewards", ["Rewards"], "TreasureMap"), ("gift", ["Rewards", "Tap"], "DailyGiftScreen"),
    *(("shop " + t, ["Shop", "Tab" + t], "ShopScreen") for t in ("Featured", "Deals", "Chests", "Parts", "Boosts", "Paper")),
    ("customize skin", ["Hangar", "TabLoadouts", "Customize", "Tabskin"], "HangarScreen"))]

# The green price on a small card is its own button: what lights up under the pointer (never pressed: it asks for Robux).
def prices(c):
    import time
    for tab in ("Featured", "Deals"):
        c.press("Shop", "MenuBoard", 2.5); c.press("Tab" + tab, "ShopScreen", 1.5); c.k.tool("user_mouse_input", {"datamodel_type": "Client", "actions": [{"action": "moveTo", "x": 4 + c.shift, "y": 4}]}); time.sleep(.5); c.look("price-" + tab)
        STATE = """local l = {} for _, b in game.Players.LocalPlayer.PlayerGui.ShopScreen:GetDescendants() do
if (b.Name:find("^Deal_") or b.Name:find("^More") or b.Name == "StarterPack" or b.Name == "NextPart") and b:IsA("GuiButton") then local y = b:FindFirstChild("Buy") or b:FindFirstChild("BuyPaper")
table.insert(l, b.Name .. "|" .. tostring(b.Outline.Visible) .. "|" .. (y and string.format("%s|%.0f|%.0f|%.1f|%.1f", y.Name, y.AbsolutePosition.X + y.AbsoluteSize.X / 2, y.AbsolutePosition.Y + y.AbsoluteSize.Y / 2, y.AbsoluteSize.X, y.AbsoluteSize.Y) or "no price") .. "|" .. math.floor(b.AbsolutePosition.X + b.AbsoluteSize.X * .25) .. "|" .. math.floor(b.AbsolutePosition.Y + b.AbsoluteSize.Y * .4)) end end return table.concat(l, "\\n")"""
        rows = [r.split("|") for r in c.k.lua(STATE).splitlines()]
        for r in rows[:4] if tab == "Featured" else rows[:3]:
            if len(r) < 8: print("  ", tab, r); continue
            def hover(x, y): c.k.tool("user_mouse_input", {"datamodel_type": "Client", "actions": [{"action": "moveTo", "x": float(x) + c.shift, "y": float(y)}]}); time.sleep(.45); return next(q for q in (z.split("|") for z in c.k.lua(STATE).splitlines()) if q[0] == r[0])
            a, b, d = hover(r[-2], r[-1]), hover(r[3], r[4]), hover(r[-2], r[-1])
            print("   %s %-20s price %s x %s pt | on the card: line %s | on the price: line %s, price %s x %s | back on the card: line %s" % (tab, r[0], r[5], r[6], a[1], b[1], b[5], b[6], d[1]))
            if r is rows[0]: hover(r[3], r[4]); c.look("price-" + tab + "-hover")
        c.page("cards " + tab, only="ShopScreen", dry=True); c.shut("MenuBoard")
PAGES["prices"] = prices
def nextpart(c):  # the starter pack's offer over: "Your next part" stands in its place, its Paper price buys it
    import time
    c.k.lua('game.Players.LocalPlayer:SetAttribute("StarterPackEnds", 1) return 1'); c.press("Shop", "MenuBoard", 2.5); c.press("TabFeatured", "ShopScreen", 1.5); c.look("next-part")
    paper = lambda: c.k.lua('return tostring(game.Players.LocalPlayer:GetAttribute("Paper"))')
    card = [b for b in c.buttons() if b["gui"] == "ShopScreen" and b["name"] in ("NextPart", "BuyPaper")]; print("  ", [(b["name"], b["words"]) for b in card], "Paper", paper())
    b = next(b for b in c.buttons() if b["name"] == "BuyPaper" and b["gui"] == "ShopScreen")
    for _ in range(3): c.click(*b["at"], .35)  # three quick clicks: one part
    time.sleep(2)
    if True: print("   after one press: Paper", paper(), [(b["name"], b["words"]) for b in c.buttons() if b["name"] in ("NextPart", "BuyPaper")]); c.look("next-part-bought")
PAGES["nextpart"] = nextpart

# Back goes back to where you were (Alan 2026-12-20): each way in, and where its Back lands.
def backs(c):
    import time
    tab = lambda: c.k.lua('local s = game.Players.LocalPlayer.PlayerGui.ShopScreen for _, n in {"Featured", "Deals", "Chests", "Parts", "Boosts", "Paper"} do end local h = s:FindFirstChild("AllLooks", true) return h and "on Deals" or s:FindFirstChild("ParentedNothing") and "" or "another tab"')
    def way(label, steps, wants, back=("Back", "Close", "close")):
        for p in steps: c.press(*(p if isinstance(p, tuple) else (p,)), wait=1.9) if not callable(p) else p(c)
        at = c.run("OPEN()"); got = []
        for want in wants:
            if not any(c.press(n, wait=1.9) for n in back): got.append("no way back"); break
            now = c.run("OPEN()") + (" " + tab() if "ShopScreen" in c.run("OPEN()") else ""); got.append(now)
        ok = len(got) == len(wants) and all(w in g for w, g in zip(wants, got)); print("   %-4s %-34s %s | back: %s" % ("ok" if ok else "BAD", label, at, " then ".join(got)))
        if not ok: c.bad.append(("back", label)); c.look("back-" + label)
        c.shut("MenuBoard")
    way("shop deals > hangar", ["Shop", "TabDeals", "AllLooks"], ["ShopScreen on Deals", "MenuBoard"])
    way("boosts > shop", ["Boosts", "GetMore"], ["BoostsScreen,MenuBoard", "MenuBoard"])
    way("map > daily gift", ["Rewards", ("Tap", "TreasureMap")], ["TreasureMap", "MenuBoard"])
    way("hangar room > customize", ["Hangar", "Customize"], ["HangarScreen", "MenuBoard"], back=("Back",))
    way("chests > odds", ["Chests", "ChestOdds"], ["ChestsScreen", "MenuBoard"], back=("ChestBack", "CloseChest"))
    way("starter pack > odds", ["Shop", "TabFeatured", ("ChestOdds", "ShopScreen")], ["ShopScreen", "MenuBoard"], back=("ChestBack", "Back"))
def backs2(c):  # in a match
    c.press("Play", "MenuBoard", 6); home = c.run("OPEN()")
    def way(label, steps, wants, back=("Back", "Close", "close")):
        for p in steps: p(c) if callable(p) else c.press(p, wait=1.9)
        at, got = c.run("OPEN()"), []
        for want in wants:
            if not any(c.press(n, wait=2.0) for n in back): got.append("no way back"); break
            got.append(c.run("OPEN()"))
        ok = len(got) == len(wants) and all(w == g for w, g in zip(wants, got)); print("   %-4s %-34s %s | back: %s" % ("ok" if ok else "BAD", label, at, " then ".join(got)))
        if not ok: c.bad.append(("back", label)); c.look("back-" + label)
        c.shut(home)
    way("pit stop > customize", [thing("Mechanic"), "Customize"], ["DeskHangar,PitStop", "DeskHangar"])
    way("menu > boosts > shop", ["Menu", "Boosts", "GetMore"], ["BoostsScreen,PauseScreen", "PauseScreen"])
    way("menu > hangar", ["Menu", "Hangar"], ["PauseScreen"], back=("Back",))
    way("goals board", [thing("Cork")], ["DeskHangar"])
    way("chest > daily gift", [thing("Chest"), "Tap"], ["TreasureMap", "DeskHangar"])
PAGES["backs"], PAGES["backs2"] = backs, backs2
def peeks(c):
    c.press("Shop", "MenuBoard", 2.2); c.press("TabFeatured", "ShopScreen", 1.5); c.look("starter-small"); c.press("StarterPack", "ShopScreen", 2); c.look("starter-big")
    c.press("TabDeals", "ShopScreen", 1.6); c.press("Deal_mini_planes", "ShopScreen", 2.5); c.look("peek-trail")
    print("   pop-up:", [(b["name"], b["words"], "R$" if b["robux"] else "", b["rest"][:60]) for b in c.buttons() if b["gui"] == "ShopScreen"]); print("   behind it:", c.run('LEAK("ShopScreen")'))
    c.press("Close", "ShopScreen", 1.2); c.press("Deal_pirate", "ShopScreen", 2.5); c.look("peek-skin"); c.press("Close", "ShopScreen", 1.2); c.look("peek-closed"); print("   after X:", len([b for b in c.buttons() if b["name"].startswith("Deal_")]), "deals live")
PAGES["peeks"] = peeks

def jar(c):  # the report card's "See your jar" in a match: the shop's Back goes back to the game, not to the Menu
    import time
    c.press("Play", "MenuBoard", 6); fire(c, "endMatch", "watch")
    for _ in range(40):
        time.sleep(1)
        if any(b["name"] == "SeeJar" for b in c.buttons()): break
    print("   jar pressed:", c.press("SeeJar", "RoundEnd", 2), c.run("OPEN()")); c.press("Back", "ShopScreen", 1.5); print("   back:", c.run("OPEN()"), "(the report card or the desk, no PauseScreen)")
PAGES["jar"] = jar
def short(c):  # a part you can't afford: its note's Get Paper opens the shop on Paper; Back comes back to the part
    for s in (("Hangar", "MenuBoard"), ("TabLoadouts",), ("Customize",), ("Tabweapons",), ("Precision Paperclip",)): c.press(*s, wait=2)
    c.look("short-1"); print("   buttons:", [(b["name"], b["words"][:14]) for b in c.buttons() if b["name"] in ("BuyPart", "UnlockNow")])
    c.press("BuyPart", wait=1.6); c.look("short-2"); print("   ", c.run("OPEN()"), [(b["gui"], b["name"], b["words"][:16], b["robux"]) for b in c.buttons() if b["gui"] == "PartBuyNote"])
    names = [b["name"] for b in c.buttons() if b["gui"] == "PartBuyNote" and "aper" in b["words"] and not b["robux"]]
    if names: c.press(names[0], "PartBuyNote", 2.5); print("   Get Paper ->", c.run("OPEN()")); c.look("short-3"); c.press("Back", "ShopScreen", 2.2); print("   back ->", c.run("OPEN()"), [b["words"] for b in c.buttons() if b["name"] == "BuyPart"]); c.look("short-4"); c.press("Back", "HangarScreen", 1.6); c.press("Back", "HangarScreen", 1.6); print("   back, back ->", c.run("OPEN()"))
PAGES["short"] = short
