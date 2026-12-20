# The pages the sweep opens, in order, starting from a new account's first screen. No buy button is ever pressed.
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
        look("hangar-loadouts"); tap("TabPresets", wait=2.0); look("hangar-presets"); tap("TabLoadouts", wait=1.5)
        print("   after Loadouts:", lua('local s = workspace:FindFirstChild("HangarShowroom") return tostring(s ~= nil)'))
        if tap("Customize", wait=2.5): look("customize"); tap("Back", wait=1.5)
        tap("Back", wait=1.5)
    if want("match") and tap("Play", "MenuBoard", 6):
        look("desk")
        if tap("OpenMenu", wait=1.5): look("pause")
