# HANDOFF | 2026-12-13 | Playable Flight Pass

**Labels:** kind=product+docs | lane=update-one | branch=codex/update-one | issues= | areas=future/update-one
**Time:** 2026-12-13 01:09 -05:00

START HERE. [Combined FlightTest and controls](../../future/update-one/README.md). [Previous pacing work](handoff-2026-12-13-0036-update-one-lane-flight-pass-pace.md).

## STATE
Saved the local combined place. Left Play at Free Stage 48. A new Play starts at zero. No real commerce or publishing. Check git status -sb and git log -3 --oneline. Existing hooks, first-visit and two local art helpers are unrelated. No delegation.

## NEXT ACTION + PLAN
Alan can try activating Premium and opening the earned chest. Get feedback on both rows. New seasonal art, production clock, saving and commerce remain separate work. Test actual contested round and phone next. Review paid random reward rules and alternatives before considering any live purchase.

## DECISIONS & WHY
[Calendar, finale and Stage 48](../../docs/decisions/2026-12-13-flight-pass.md). The test uses the previously modeled rising costs and the existing chest inventory. No payment prompt or Robux use.

## CONSTRAINTS / PRINCIPLES
Only UpdateOne-FlightTest.rbxlx. Leave default desktop sizing, other Studio instances, WORKING, beta and source lab untouched. Never ship test shortcuts, local-only guards or sample accounts.

## CARRY NOTES / GOTCHAS
Use flight_test.py while the combined file is closed or --stage for a comparison. The worksheet is the source for rows and XP costs. A real schedule needs a shared anchor and durable pass IDs. The local room omits unbaked surfaces, so shaped prizes can use their existing color picture. A real release needs full materials. Do not equate a cosmetic reservation with an owned shop item.

## WHAT SHIPPED / OTHER QUEUED
446b8968a Make the FlightTest pass playable with the Premium Golden Star at Stage 48. Isolated branch only.

## KNOWLEDGE UPDATED
[Studio playtest](../../docs/playtests/2026-12-13-flight-pass.md), vault guide, decision, release checklist and state. Both server suites passed in fresh Play.
