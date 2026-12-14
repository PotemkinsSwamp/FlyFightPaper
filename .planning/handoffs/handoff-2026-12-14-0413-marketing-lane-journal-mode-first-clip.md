# HANDOFF — 2026-12-14 — Marketing lane: overnight run in journal mode; one clip for Alan first

**Labels:** kind=product+infra · lane=marketing · branch=main · issues= · areas=docs/decisions/2026-12-14-overnight-clip-run.md, ~/.claude/hooks/context-reminder.mjs
**Time:** 2026-12-14 04:13 -05:00

★ START HERE: same goal and plan as [the previous marketing handoff](handoff-2026-12-14-0410-marketing-lane-overnight-clip-run.md)
(read it next), with two changes from Alan: (1) **the first deliverable is ONE finished clip shown to him before he
sleeps** ("I need to see that you're working properly"): a rough S1 chase cut is fine, real gameplay, no screen
writing, tall MP4, sent with SendUserFile; then the overnight run; (2) **journal mode**: this session does not wrap
up. At every 400,000 tokens the hook asks for a journal handoff: write it (new dated file), push it, keep working;
compaction is allowed.

> Read on demand: CLAUDE.md → the previous marketing handoff → `docs/plan/MARKETING-CLIP-SCRIPTS.md`.

## STATE
- HEAD after this handoff's commit (verify: `git rev-parse --short HEAD`); everything of the previous handoff holds.
- Context hook: journal mode added 2026-12-14 (`~/.claude/hooks/context-reminder.mjs`, not in git; backup of the old
  script in the marketing session's scratchpad). Self-check: `node ~/.claude/hooks/context-reminder.check.mjs` →
  "all passed". It switches on for a session whose prompt contains `[journal-mode]`.
- Alan sets the context limit to 500,000 himself.

## NEXT ACTION + PLAN
1. Test copy up (never the main place), one quick take, one S1 replay filmed and cut → MP4 to Alan. Done when he has
   seen it.
2. Then the overnight steps of the previous handoff (Director batch pieces, takes, S1 in looks A and B, S2-S10,
   adversarial review with its stop rule, the morning folder and review sheet).
**HOLDS:** as in the previous handoff (main place saves or Play, uploads, posting, money, wider downloads).

## DECISIONS & WHY (this session)
- Journal instead of stop, for this run only: Alan wants the night used and a written history; the global rule "the
  handoff is the session's last act" is lifted for the session started with `[journal-mode]`
  ([decision](../../docs/decisions/2026-12-14-overnight-clip-run.md)).
- The mode is opt-in by a marker in the first message, so the beta lane and other sessions keep their wrap-ups.

## CONSTRAINTS / PRINCIPLES
- As in the previous handoff. Journal handoffs follow the handoff skill (new dated file each time, never edit a
  committed one; LATEST repointed).

## CARRY NOTES / GOTCHAS
- After a compaction, re-read the latest journal handoff and `docs/plan/MARKETING-CLIP-SCRIPTS.md` before going on.

## WHAT SHIPPED / OTHER QUEUED
- `7aaee797e` Handoff: marketing lane, Director tested; overnight clip run next
- This handoff's commit (journal mode ruling, this file, LATEST).

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-14-overnight-clip-run.md`: journal mode and "one clip before bed". Checker: run on commit.

## POINTERS
- [Previous marketing handoff](handoff-2026-12-14-0410-marketing-lane-overnight-clip-run.md) · `docs/systems/director.md`
