# The four new Rares in Play: undersides do not move; one slow load

**Date:** 2026-12-07 (just after midnight) · **Who:** Alan, his own Play in Studio with the Dev: skin button ·
**Build:** `7c939cfd1` (place saved to Roblox as version 1526 just before)

## His notes
| # | What he said | What was done |
|---|---|---|
| 1 | "for chrome the bottom has no animation only the top so it ruins the chrome effect, all skins suffer from that actually" | Not fixed yet: next session's first job. Cause known: a Rare's moving layers are Decals that face up, so undersides and steep sides wear the still sheet ([skins plan](../plan/SKINS-PLAN.md), "Known limits"). Only Holographic has a second set facing down (`src/client/PlaneLooks.luau`, `layersOn`). Fix: give every Rare that second set. My call, his to reverse: flowing layers go on the underside of every Rare; pictures with words (Graffiti's words, Comic Book's POW, ZAP and SLAM) stay on top only, because they would read backwards from below. Cost to measure: about twice the moving pictures on a plane. |
| 2 | "also my game took a long time to load up so somehing was off with taht" | Measured, cause not found. The game's load log (`LoadLog.recent()`) has his join: the loading screen closed at 29.5 s, against 12.8 s and 13.5 s on Claude's two joins about an hour earlier. All the extra time is in one step, the town's shapes (15.5 s to 29.4 s; about 1 s on the earlier joins). Skin looks are not loaded at join, so the new skins are not it. It was the first Play after the place save, and another session was uploading booster pieces in the same Studio. **Read again the same night:** the next join in the log (9 minutes after his) was normal: town's shapes in at 10.7 s, everything done at 19.7 s. Closed as a one-off; open it again only if a slow join comes back. |

Nothing said yet about Graffiti's cloud in the real game, Cherry Blossom's glow, Treasure Map, or the four new cards in
the Skins tab.

## Note 1 fixed the same night (Claude's two muted Plays, build `809290aa4`); Alan's OK
**Alan, after his own look in Play, asked whether the undersides look right: "Looks good"** (2026-12-07).
His yes to the beats is in the [decision note](../decisions/2026-12-06-skin-ladder-and-next-skins.md). What the Plays
showed:
- **Every Rare moves underneath**, all but the words (Comic Book's POW, ZAP, SLAM; Graffiti's letters and clouds). Read
  on all 12 planes for each of the 12 Rares: every piece has its top layers and its down-facing twins (12 of 12 planes
  fine each time), and on the player's wing each twin moves and glows in step with its top layer.
- **Two faults found and fixed** ([lessons](../workshop/lessons.md), "Moving skin layers"). Treasure Map's compass
  needle left its compass for half of every round, on top too: the game holds no turn below 0. And the twin was
  flipped along the plane where the underside is mirrored across it. After the fix the needle sits on its compass at
  every angle in seven pictures, above and below, and the spark stays on the path.
- **The match cost is not measured.** One good reading: Lava on all 12 planes, undersides on, 56 frames a second (slowest
  frame 34 ms). Every round after it read 15 frames a second, the plain planes too: Alan was playing Roblox in front,
  so Studio was drawing in the background. Measure again with Studio in front and the PC left alone
  (`tools/looks_check`, part `under`, about 7 minutes).
- **Graffiti on four builds** (starter, slim body with swept wings, heavy body, big square wings with the mk2 body):
  whole words on the wings in eight pictures and no stray patch of cloud. The patch he saw fits the turn fault (the
  leaning words' puffs were drawn unturned). **New, on the heavy body only:** one letter of the word shows a second
  time on the body beside the wing (the "t" of Fight, the "P" of Paper). Not fixed.
- **The four new cards** are in the Skins tab with the other Rares' plates, locked ("In chests") and owned. The help
  line under them was cramped (Alan: "fix the cramped help line too"): it now reads "Yours. Wear puts it on every
  plane." on one line (`9d8cbaf3b`).
- Tests 904 of 904. Place saved to Roblox as version 1532 on his go ("save the place when the measuring is done");
  not published.

Back to [playtests](README.md)
