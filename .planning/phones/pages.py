# The pages the sweep opens, in order, starting from a new account's first screen. No buy button is ever pressed.
# The Hangar room's unseen tap areas, made green (0.6) and unseen again (1): each must lie on the thing it's for.
SHOW = """local st = game.Players.LocalPlayer.PlayerGui.HangarScreen:FindFirstChild("Stage", true)
for _, b in st:GetChildren() do if b:IsA("GuiButton") then b.BackgroundColor3 = Color3.new(0, 1, 0) b.BackgroundTransparency = %s end end return 1"""
def walk(tap, look, lua, only):
    want = lambda name: not only or name in only
    def shut(*names):
        for name in names or ("Close", "close", "Back", "X", "leave"):
            if tap(name, wait=1.0): return True
    if want("gift"): look("gift")
    shut("Close"); tap("OK", "RewardNotice")
    if want("menu"): look("menu")
    for button, name, gui in (("Shop", "shop", "MenuBoard"), ("Settings", "settings", "MenuBoard"), ("Feedback", "feedback", "MenuBoard"), ("Emotes", "emotes", "MenuBoard"),
                              ("Missions", "missions", "MenuBoard"), ("Rewards", "rewards", "MenuBoard"), ("Boosts", "boosts", "MenuBoard"), ("Chests", "chests", "MenuBoard")):
        if want(name) and tap(button, gui, 1.8):
            look(name)
            if name == "shop":
                for t in ("Deals", "Chests", "Parts", "Boosts", "Paper"):
                    if tap("Tab" + t, "ShopScreen", 1.5): look("shop-" + t.lower())
            if not shut(): print("   !! no way out of", name)
    if want("hangar") and tap("Hangar", "MenuBoard", 3.5):
        lua(SHOW % "0.6"); look("hangar-taps"); lua(SHOW % "1"); look("hangar-loadouts"); tap("TabPresets", wait=2.0); look("hangar-presets"); tap("TabLoadouts", wait=1.5)
        print("   after Loadouts (Pick6 must be hidden):", lua("""local st = game.Players.LocalPlayer.PlayerGui.HangarScreen:FindFirstChild("Stage", true)
local b = game:GetService("GuiService").TopbarInset local l = {"bar from x " .. b.Min.X .. " tall " .. b.Height}
for _, n in {"Pick6", "Pick1", "TabLoadouts", "TabPresets"} do local p = st and st:FindFirstChild(n) if p then table.insert(l, string.format("%s %s x %.0f-%.0f y %.0f-%.0f", n, p.Visible and "shown" or "hidden", p.AbsolutePosition.X, p.AbsolutePosition.X + p.AbsoluteSize.X, p.AbsolutePosition.Y, p.AbsolutePosition.Y + p.AbsoluteSize.Y)) end end
return table.concat(l, " | ")"""))
        if tap("Customize", wait=2.5): look("customize"); tap("Back", wait=1.5)
        tap("Back", wait=1.5)
    if want("match") and tap("Play", "MenuBoard", 6):
        look("desk")
        if tap("OpenMenu", wait=1.5): look("pause")
