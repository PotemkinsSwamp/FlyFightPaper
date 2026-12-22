# Pilot journal in ThreeMaps | December 22, 2026

## Scope

Local muted Studio Play. No publication or First Fold edits. [Layout decision](../decisions/2026-12-22-pilot-journal.md).

## What changed

The first pass mistakenly uploaded a composite sheet. The revised place and registry have no reference to it. The Roblox upload itself remains unused. Compared with the saved pre-edit ThreeMaps file, only ProfileView, AwardBoard and PrestigeBoard script bodies changed. The rebuilt file passed the registered asset check, a second identical build, XML parse and layout check.

## Checks

Run [NavigationChecks](../../future/update-one/NavigationChecks.luau) on the Studio client from the fresh menu. Check 62 presses, three tab layers, both paper mounts, no pins, all title and album rows and the nine live previews. In the test profile, Wear title selected one and Remove title cleared it. Returned Everything unlocked to off.

The server checks covered all seven weather titles, eight collectibles and seven once-only chests, the perk rules and 420 album combinations. Run `python -B future/update-one/album/weather/verify.py` and `python -B future/update-one/assets/test_rendering.py` for the saved art and rendering checks.

## Visual review

Compared the approved notebook with desktop captures and a phone-sized Studio Play sheet. Checked title hierarchy, cropped card borders, tabs, the scroll shortcuts and the reward path. The first pass had a stray binder crop. A later draft enlarged short objectives at phone scale. The current layout uses the existing album paper, result highlighter, shop cards and chest artwork. The rosettes are blue and the margins use game stickers. Checked the journal text at sheet heights 320, 375, 390, 412, 480 and 720. All fit on Titles, Album goals and the Prestige path. Measured the Flying heading against the page at 10.5:1 and a first-card description against its mount at 5.3:1. No physical phone test. Alan's visual approval is pending.
