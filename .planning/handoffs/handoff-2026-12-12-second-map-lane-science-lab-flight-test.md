# HANDOFF | 2026-12-12 | Science lab in local FlightTest

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab, .planning/second-map/layout, docs/plan/SECOND-MAP-PLAN.md
**Time:** 2026-12-12 01:09 -05:00

★ START HERE. Keep the lab isolated. Get Alan's feedback on the hand-steered dive and the inside line around the first fork before further sizing.

> Read on demand. AGENTS.md, this record, then [the map notes](../../future/science-lab/README.md) and [Play check](../../docs/playtests/2026-12-12-lab-flight-test.md).

## STATE
- Local build commit 39d10fd00 on codex/science-lab plus this note. A separate history-safe remote snapshot on origin/codex/science-lab carries the files. Compare file trees, not branch ancestry. Use git status -sb and git log -2 --oneline. Never push the local history to origin.
- In C:/Users/gutie/.codex/worktrees/science-lab/ the checkout is FlyFightPaper and its sibling FlightTest holds the original base and generated files. Check python tools/studio_cli.py list_roblox_studios '{}' for ScienceLab-FlightTest.rbxlx in Play. Only target the local copy.
- Verified by the checks in the Play note. Rebuild with python -B future/science-lab/build.py only after closing this test.
- Three parallel workers for north and extras, south and corners, islands and room. Model and token totals unavailable in completion messages. About an hour from isolated checkout to records. Context compacted automatically.

## NEXT ACTION + PLAN
- Pilot review, then tune the static layout as directed. No new mechanics or update integration approved.

## DECISIONS & WHY
- [Alan's isolation and tube sizing decision](../../docs/decisions/2026-12-12-science-lab-flight-test.md). Initial blockout missed the details and had sharp elbows. The per-model measurements found the actual wing clearance and corrected overlaps.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and Alan's FlightTest-only direction. Keep default projects, main, WORKING, cloud Studio and the original FlightTest untouched. No Rojo connection to the local lab.

## CARRY NOTES / GOTCHAS
- Local Studio stalled on thousands of cosmetic packs. Preview keeps baked packs, omits loose unbaked swatches and uses diffuse fallbacks. The separate Arena export is made before this reduction. Check for the local name again after Studio Assistant finishes loading.
- Earlier desktop frame rates varied. Check in the foreground before judging performance.
- tools/check_docs.py needs .planning/first-visit/first-visit-steps.jpg in the worktree. The existing local reference was copied from main for the check only.

## WHAT SHIPPED / OTHER QUEUED
- 39d10fd00 Rebuild the science lab and round the hamster tubes in isolated FlightTest. Snapshot 1b2f3f56 on a separate branch. No live game changes. This handoff follows.
- No mechanics or production map selection. The local map package includes the separate model and settings.

## KNOWLEDGE UPDATED
- Second map plan links to the measured layout and model notes. Decision, Play note, workshop lesson and branch state updated. Docs checker passed.

## POINTERS
- [Earlier reference inventory](handoff-2026-12-06-0212-second-map-lane-tripo-references-done.md). Local references/tripo contains the GLBs. FlightTest holds the screenshots and review folders.
