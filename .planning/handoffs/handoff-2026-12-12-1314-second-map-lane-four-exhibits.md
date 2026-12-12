# HANDOFF | 2026-12-12 | Four measured exhibits and lethal meteors

**Labels:** kind=product+docs | lane=second-map-lane | branch=codex/science-lab | issues= | areas=future/science-lab, docs/plan/SECOND-MAP-PLAN.md
**Time:** 2026-12-12 13:14 -05:00

START HERE. The lab remains solely in the isolated worktree. Alan can fly it in the local test. Keep the main game separate.

> Read on demand. AGENTS.md, [previous pass](handoff-2026-12-12-second-map-lane-science-fair.md), [build notes](../../future/science-lab/README.md), [Play checks](../../docs/playtests/2026-12-12-lab-models.md).

## STATE
- Local ScienceLab-FlightTest.rbxlx saved in Studio. Started Play and joined at the desk. Verify the filename, local flag and place ID zero before work. Another Studio may be open.
- Check git status -sb and git log -4 --oneline. The untracked first-visit illustration is a preexisting local docs dependency. Leave it alone. No usage totals available.

## NEXT ACTION + PLAN
- Get Alan's feedback on the exhibits and the difficulty of the first eruption. Recheck foreground FPS when available. No main game integration.

## DECISIONS & WHY
- See [Alan's changes](../../docs/decisions/2026-12-12-lab-models.md). The four concept sheets are approved. Timing and feel still need his flight.

## CONSTRAINTS / PRINCIPLES
- No desktop input. Only the local test through Studio's project connection. No changes to the donor FlightTest, main checkout, WORKING, cloud games or visibility. Never push the local worktree history directly.

## CARRY NOTES / GOTCHAS
- The original classroom door is in CityToys in the base file. Keep its mesh and surface appearance. Compiling a fresh lab requires the unmodified donor. Do not use the built lab as the base.
- The north and south workers supplied portions of the observatory and waterworks. The terminal connection failed before all worker files landed. Codex completed those models, built the greenhouse and radio, then verified the combined build. No worker needs to be resumed.

## WHAT SHIPPED / OTHER QUEUED
- Branch commit 068f108f4 backed up through 5f67b0fb3 on origin/codex/science-lab using the separate snapshot history. Local test only. No upload or publication.

## KNOWLEDGE UPDATED
- Lab build notes, second map plan, decision and Play notes, isolated branch state and this record.

## POINTERS
- FlightTest/Review.html in the sibling output folder compares Play with each approved concept. The [measured sheets](../../future/science-lab/concepts/index.html) are in the branch.
