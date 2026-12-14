# Room 14 | Weather, room choice and rotation

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab
**Time:** 2026-12-14 01:51 -05:00

START HERE. [Rebuild and room rules](../../future/science-lab/README.md), [decision](../../docs/decisions/2026-12-14-lab-rotation.md), [test results and limits](../../docs/playtests/2026-12-14-lab-rotation.md).

## STATE
The combined UpdateOne-FlightTest.rbxlx lives beside the standalone lab under the science-lab worktree's FlightTest directory. Two independent staged exports remain under update-one/Vault. The combined file preloads both rooms. Keep the lab branch separate.

## NEXT ACTION + PLAN
Alan checks both room choices, event sound, control and warning readability, the beaker risk and the next round at a new desk. Check foreground performance, two connected clients, actual mobile memory and a fresh client entering mid-round before integration.

## DECISIONS & WHY
Alan asked for the full pass with adversarial checks. Local first-join choice and alternation let him see both rooms without competing with mode votes. These are rehearsal choices.

## CONSTRAINTS / PRINCIPLES
Do not touch First Fold, the beta place or update-one sources. No desktop control, no publishing. No live data. The Studio project connection starts solo Play only.

## CARRY NOTES / GOTCHAS
The original maps share internal object IDs. The composer removes duplicate town IDs before opening and excludes loose Toolbox objects. Town fan parts can replicate before shared settings. Their geometry uses immutable town positions. Run command checks in their own Play session and restart before testing gameplay.

## WHAT SHIPPED
git diff 11d733b14..d909970cb. Powder cover and warning in f6b957741, local rehearsal in d909970cb. Mirrored to the separate remote lab branch as d627da3ac and c913bb2da. No agents for this pass. About 42 minutes including the natural eight-minute round. Token count unavailable.

## KNOWLEDGE UPDATED
Map plan, lab instructions, decision, playtest, state and indexes. python tools/check_docs.py passed 405 pages. No .knowledge directory.
