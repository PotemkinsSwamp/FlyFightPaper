# Pilot achievements in FlightTest

## Feedback
Alan requested an [integration checklist](../../future/update-one/INTEGRATION.md) followed by the first [achievement system](../../future/update-one/ACHIEVEMENTS.md) in the isolated vault. Titles, goals and targets are trial choices.

## What was checked
- The local Room 14 pilot began with zero awards. A request for a locked title failed. Two immediate launch requests produced one completed launch and [First Flight](../../future/update-one/board/PilotAwards.png). Checked wearing the title, returning to the desk, leaving and rejoining, launching again and retaining the award. A second launch added progress toward Frequent Flyer.
- A reset kept the worn title and earned Graduate. Opening an earned Sticker chest added Box Opener. The server checks passed at all Prestige tiers including duplicate operations, achievement counts, invalid events, title ownership and removal.
- Inspected all four categories in desktop Play, then checked Graduate and the desk title in the iPhone 14 simulation. A fixed label width pushed the rank icon aside. The title now uses the name width and stays centered under the pair. Changed the ambiguous Take off button to Remove title. Checked a native desktop card crop and a chase crop. The phone simulator capture was reduced to 605 by 279. Desktop checks used 1920 by 1079.
- Saved the local combined file and verified its script sources against the staged export. A fresh Play passed server checks and opened the empty achievement board. First Fold, the separate map export and the standalone profile were left alone.

## Button and viewport correction
Alan found that pressing Achievements opened the Prestige reset review. The earlier direct board check bypassed the button. Reproduced it using Studio virtual input. The fourth tab used its row position as its page ID. The tabs now have explicit destinations. NavigationChecks.luau pressed twelve controls through the real menus, including Achievements from both profile and level rewards. All passed twice, with a save and Play restart between runs. Both return buttons worked too.

At the default 2177 by 812 desktop viewport, the old cover enlarged the 16 by 9 corkboard to 2177 by 1225. The controls already fit. The new desktop menu and profile board fit the same 1444 by 812 area as their controls, with side margins. Both refresh on opening. Verified the result without switching devices. The Studio shell's own zoom could not be measured from inside the game. The separate phone layout was left alone.

## Still open
Check title readability for other pilots, a full round, an actual landing, missions, chart collection and longer goals in a follow-up playtest. Those event counters were exercised in rules checks. The session has no permanent saving, custom trophy art or public release.
