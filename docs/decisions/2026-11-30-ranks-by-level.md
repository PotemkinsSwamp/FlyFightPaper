# Ranks you can see: ten fold ranks by level, prestige as stars on the badge

**Decided:** 2026-11-30 (Alan, on the how-it-works note)  
**Status:** in force; not built yet

## Decision
- **Ten ranks, one per five levels, named for folds** (Alan's names, from Claude's fold set): Creased (levels 1-4),
  Folded (5-9), Dart (10-14), Glider (15-19), Swift (20-24), Hawk (25-29), Falcon (30-34), Eagle (35-39), Thunderbird
  (40-44), Phoenix (45-50). At today's pace (about 340 XP a match): Folded after ~3 matches, Dart ~11, Glider ~26,
  Swift ~49, Hawk ~83, Falcon ~129, Eagle ~188, Thunderbird ~261, Phoenix ~349.
- **By level, not skill or prestige** (Alan: "We could do it by level"). XP, level pace and unlocks don't change.
- **Prestige shows as stars on the badge** (Alan: "we'll add prestige as stars on the badge"): a Phoenix who prestiged
  twice wears the Phoenix badge with two gold stars.
- From the note, not objected to: each rank a small badge of its folded shape, its paper climbing white, green,
  blue, purple, gold; the badge before the name over the plane, in the kill feed, on the report card rows and the
  winners' stand; the level-up note becomes "RANK UP!" every fifth level; the report card shows "Next rank: X in N
  levels"; bots get ranks from their skill. Badge pictures go to Alan before any upload.

- **The badge pictures (Alan, same night):** not plain crayon, "because we have to imagine they still have to look good
  when they're small": a mix of crayon and paper, "like it was made in arts and crafts" (cut and glued paper shapes,
  crayon touches). One picture per rank; Alan sees them before any upload.
- **The badge look, settled (Alan, 2026-11-30 night):** on a first set of round paper discs he sent a small military
  emblem as the target, "something cool looking like this, layered, multiple points". Each badge is now a layered
  cut-paper emblem: a pointed star at the back (4 points for Creased and Folded, then 5, 6, 8, and a 12-point crimson
  burst for Thunderbird and Phoenix), the rank's folded shape on top, laurels from Swift up (gold for the top two).
  Alan on that set: "those look good". After the real-size preview (name tag, kill feed, stats card) he picked
  **B: a thin cream die-cut edge** round every badge, so it keeps its outline over a dark plane ("lets do B"), and
  said go to upload. Uploaded at 256 px (Roblox shrinks 256 as cleanly as 128 at 20-60 px): pictures and upload ids in
  `assets/ui/ranks/`; work files, previews and briefs in `.planning/ranks/`.
- **Swift and Hawk held back (Claude, 2026-11-30):** their blue six-point star reads as a Star of David; after the
  two image-checker bans ([lessons](../workshop/lessons.md#uploads-and-roblox-moderation)) those two wait for a redraw
  with a 7-point star. Alan picked the 7-point star (over a 6-point burst or uploading as they are); he sees the two
  redrawn badges before their upload. **Done 2026-11-30:** Codex redrew only the star (seven points, none at the
  bottom); a reviewer found no symbol; Alan saw all ten at real size ("looks fine to me") and both were uploaded, so
  all ten ids are in `assets/ui/ranks/uploads/`.
- **Built 2026-11-30, and Alan's rulings that night:** bots' ranks "spread, like real players" (rookies levels 1-14,
  veterans 10-34, aces 30-50, one ace in four with 1-2 prestige stars); "the ranks need to be everywhere there is a
  name" (so also the teacher's note, the winner banner, the Folded-by card and the lock strip:
  [ranks](../systems/ranks.md)); the report card's last line keeps "Next rank: X in N levels" in place of the next
  unlock (the main menu card still shows the unlock); Roblox's chat, which can't show pictures, gets the rank as
  coloured words before the name ("[Dart] itsfinn: gg", not built yet).
- **Claude's calls, in STATE's "Decisions to review":** the player's own screens keep the level number beside the rank
  ("Hawk · Level 27": unlocks still go by level); matches per player per day get counted (Roblox's free analytics)
  before the ranks go in, so there is a before. **Built 2026-11-30:** each human still in a match at its end logs a
  `MatchFinished` custom event (field: the mode) in `RoundRuntime:queueSettlement`, the same rule as the matches
  statistic; read it in Creator Dashboard > Analytics > Custom (count, users, average per user, per day). It starts
  counting once Alan publishes.

## Why
By level, new players see progress fast (Folded in ~3 matches) and the next rank is always near: people speed up as
a goal gets close (P10, medium). A skill rating would drop ranks on a loss and park the bottom players at Creased
(leaderboards can put the bottom off, P17), is hard to rate fairly with bots and new players, and VISION puts advanced
ranked systems after the main game. By prestige, almost everyone would stay Creased for the ~450 matches to the
first prestige. Status counts most among the players around you (P17, medium), so the badge shows in the match.
Titles work as status but are unproven as habit builders (P20, weak).

## Affects
- [Release picks](2026-11-29-release-picks.md) (ranks: build)
- [Economy and shop](../systems/economy-and-shop.md#prestige) (levels and prestige)
- [Ideas](../plan/IDEAS.md) (ranks instead of levels)
