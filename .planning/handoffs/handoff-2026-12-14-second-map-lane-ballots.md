# Room 14 | Lobby ballots and the current workspace

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab,future/update-one
**Time:** 2026-12-14 02:40 -05:00

START HERE. [Decision](../../docs/decisions/2026-12-14-room-ballots.md), [rebuild](../../future/science-lab/README.md), [adversarial checks](../../docs/playtests/2026-12-14-room-ballots.md).

## STATE
The combined lab and classroom trial is local. The Play button joins the lobby directly. The vote includes both map and mode. First Fold was not changed. The current source snapshot was taken with main at 635398e32.

## NEXT ACTION + PLAN
Alan checks chase motion on a human flight, smoke coverage at the crater approach, podium and ballot. Follow up on repeated backward movement if seen. Verify with more than one connected client. Rehearse again against the working source before promoting any code.

## DECISIONS & WHY
The lobby owns the room and a map can repeat. The old wall position missed the action. The room needed a presentation adapted to its shared benches.

## CONSTRAINTS / PRINCIPLES
Stay outside the beta. Use the combined local file only. No live purchases, uploads or publishing. Do not attach a live code sync to this trial.

## CARRY NOTES / GOTCHAS
Studio tried to rebake the carpet when the newer normal map was paired with an older pack. The final rehearsal retains the working surfaces. Use the latest baked place surfaces when integrating. Existing UI and trial patches can change independently. The staged rebuild checks anchors before it installs. The temporary server room override only lasted for a test.

## WHAT SHIPPED
Science lab git diff ff9152e4a..a4cee5945, mirrored at a5ede932f. Update-one git diff 42956f1a0..d1569c1ab, mirrored at 77623a5db. No agents. About 28 minutes. Token count unavailable.

## KNOWLEDGE UPDATED
See the decision, test results and build instructions linked above. State, map plan and indexes updated. Docs checks passed on both branches.
