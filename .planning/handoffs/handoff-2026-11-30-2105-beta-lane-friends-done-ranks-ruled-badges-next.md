# HANDOFF — 2026-11-30 — Bring friends done (repeating chests, flip note, friends tag); ranks ruled; badge pictures next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/server/ProfileService.luau, src/shared/ProfileSchema.luau, src/shared/EconomyRules.luau, src/server/RoundRuntime.luau, src/client/MenuBoard.luau, src/client/FriendsTag.luau, src/client/MenuController.luau, src/first/UIAssets.luau, assets/ui/mainmenu, tests/unit/FriendsSave.spec.luau, docs
**Time:** 2026-11-30 21:05 -05:00

★ START HERE: Goal: ranks you can see, as Alan ruled (ten fold ranks by level, prestige as stars on the badge). First: the ten badge pictures (Creased, Folded, Dart, Glider, Swift, Hawk, Falcon, Eagle, Thunderbird, Phoenix) in an arts-and-crafts look (cut and glued paper with crayon touches) that reads at name-tag size; done when Alan has seen them at real size on a name tag, the kill feed and the stats card, and said go for the upload.

> Read on demand: AGENTS.md → this file → [ranks decision](../../docs/decisions/2026-11-30-ranks-by-level.md) (all of Alan's rulings) → [player psychology](../../.claude/skills/player-psychology/SKILL.md) and `design-theory` before showing anything. Memories: not-just-for-kids, plan-before-building-features, assembled-preview-before-upload, visual-qa-before-showing, look-at-textures-before-upload, codex-for-pictures-and-blender, alan-does-play-checks, mute-studio-tests.

## STATE (verify before acting)
- HEAD `ecf8bc0ab` + this handoff's commit on `main`, pushed by the commit hook (GitHub copy via `github-snapshot`). Confirm: `git rev-parse --short HEAD`.
- Tests: 819/819 (55 suites) in Play this session (818 + the friends-cap test, fixed and re-run on the Server). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: Edit, DevMute cleared, Rojo live sync working. Alan published and played live with a real friend: the tag read +10% ([playtest](../../docs/playtests/2026-11-30-friends-live-with-a-friend.md)).
- Cost this session: 1 Sonnet picture reviewer (~113k tokens); 1 Codex picture job (smiley, ~56k Codex tokens on Alan's plan); 1 muted Play test run; ~2 h; my context ~47% at handoff.

## NEXT ACTION + PLAN
1. **Badge pictures** (Codex draws: picture jobs work with the no-other-tools brief, pictures copied by hand from `~/.codex/generated_images`, [lessons](../../docs/workshop/lessons.md)). Ten badges, each rank's folded shape, paper colour climbing white → green → blue → purple → gold; prestige stars are added by the game, not drawn in. Preview at real size assembled on the name tag / kill feed / stats card, one independent check, then Alan's go to upload.
2. **Count matches per player per day** with Roblox's free analytics (AnalyticsService) so there is a "before"; my call, in STATE's Decisions to review.
3. **Build ranks:** rank from level (every 5 levels); badge + name over planes (`FlightService` PilotName billboard, `RoundRuntime` sets its text), kill feed, report card rows, winners' stand; own screens "Hawk · Level 27"; level-up note becomes "RANK UP!" every 5th level (`UnlockMoment` levelNote); report card "Next rank: X in N levels"; bots ranked by skill (`BotService` tiers); prestige stars on the badge. Play check PC + phone; one review; Alan's look.
4. Then come-back reminders (how-it-works note for Alan's OK first). Still open from friends: an invite to a brand-new account (welcome note, invite gift, thank-you chest) never tried live.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control.
- **Review stop rule:** one independent review per new screen or picture set; when what's left is trade-offs, show Alan with that list.

## DECISIONS & WHY (this session)
- Inviter chests repeat forever; the thanked list keeps every friend's id (each friend once) capped at 200 (40 rounds) so the save can't grow without end; told to Alan, not objected to.
- Invite note flips (Alan's pick C); the old small line moved to the back; the whole note is tappable. Alan: "It looks fine... that works".
- Friends tag: a separate pinned copy on the board (menu) and a floating one in a match; phone menu spot under the strips because every phone-menu corner is taken (lesson). While flying it fades to 70% and takes no touches. Alan: "ok its good".
- Ranks by level, not skill (drops on losses, bottom parked, bots, VISION puts ranked later) or prestige (~450 matches to the first). Names are Alan's (he changed "Folder" → read as "Folded", his later word).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; the ranks decision's "Why" (P10, P17, P20 with their strengths).

## CARRY NOTES / GOTCHAS
- Uploads: Norton breaks Python HTTPS; use the certifi + `C:\ProgramData\Norton\Antivirus\wscert.pem` bundle via `REQUESTS_CA_BUNDLE` (lessons). Smiley uploaded `rbxassetid://130277026116469` (was "Reviewing"; showed in Alan's Play).
- Edit-mode `require` serves stale modules after Rojo syncs (lessons line ~686): tests count only in Play.
- Studio can't send invites and its test players aren't Roblox friends: the friends tag reads 0% in Studio.
- The report card's "(1 friend +N)" is the only on-screen proof of the friends' Paper; Alan declined a bigger line for now.

## WHAT SHIPPED / OTHER QUEUED
- `3d1cbe305` Bring friends: inviter chests start over after the 5th, forever (each friend once); invite note shows the current round; test covers friends 1-12
- `a024f2426` Friends test: check the cap on a copy of the current save (819/819 in Play)
- `10a6ad11f` Invite note flips over to show how it works (Alan's pick C)
- `29220e229` Friends tag: server keeps each player's FriendsHere
- `b67b4d833` Friends tag: crayon smiley and the friends' bonus (first pass)
- `4f4e5395a` Friends tag: fades almost out while flying; smaller and higher on the phone main menu
- `1415707be` Friends tag on the main menu: under the photo on PC, under the right-hand strips on phones
- `61c30c6fe` Bring friends: STATE, decision (friends tag spots) and the live test with a friend
- `d50bc1c56` Ranks: Alan's ruling (ten fold ranks by level, prestige as stars on the badge)
- `ecf8bc0ab` Ranks: badge look (arts and crafts, readable small); my two calls listed for review
- This handoff's commit: lesson (phone menu has no free corner), decision wording, handoff + LATEST.
- Queued: steps 1-4 above; group button when Alan has a group.

## KNOWLEDGE UPDATED
- docs/decisions/2026-11-30-bring-friends.md: pick C, the 200 cap, the friends tag spots. New: 2026-11-30-ranks-by-level.md (+ README line).
- docs/systems/economy-and-shop.md "Bring friends": repeating chests, flip note, friends tag (+ `FriendsTag.luau` in Code table), tests 819.
- docs/playtests/2026-11-30-friends-live-with-a-friend.md (+ README). docs/workshop/lessons.md: phone main menu has no free corner. STATE: friends bullet rewritten, ranks calls under Decisions to review. Checker: OK.

## POINTERS
- Pictures: `.planning/friends-tag-preview.jpg` (tag preview Alan saw). Smiley source `assets/ui/mainmenu/source/smiley.png`.
- Previous: `handoff-2026-11-30-1905-beta-lane-friends-notes-built-repeat-chests-next.md`.
