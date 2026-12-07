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

Back to [playtests](README.md)
