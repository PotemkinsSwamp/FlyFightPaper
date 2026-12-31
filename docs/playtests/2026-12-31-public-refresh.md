# Published game and Mint protection | December 31, 2026

## What ran

Local ThreeMaps only, muted. Compared the public session's game sources with the release pin in the [audit](../../future/update-one/assets/PARITY.md). Later working files on main are outside this comparison. No public write, real purchase or production profile change.

- 380 public scripts including 91 test files. 297 match directly, 83 include Update 1 changes, 87 additional scripts. Every public test source is unchanged. Verified the 467 compiled sources against the saved file and a second in-memory reconstruction. Checked 42 pinned inputs and registered assets. All 32 hangar meshes reported precise collisions, collision and query enabled. Streaming and default voice are enabled. Rendering checks cover 27 modules, including the shared visibility helper in its new location.
- Exercised the updated hangar, Looks, profile, token wallet, lab podium, report card, desk vote and 12-plane Snow Day restart. Checked all three rooms. Confirmed that the new profile shows the next upgrade reward. Ran 62 journal and achievement button checks. Desktop and a reduced-size reset sheet checked visually. No physical phone test.
- At Prestige 7, protected Swept Wings and the Rubber Band Repeater. At 8 and level 1 both stayed, the unprotected Classic Fold and Split Tail lost their upgrades. A separate same-climb reset returned the spent Part token and charged exactly 10,000 Paper. [Perk tests](../../future/update-one/PerkChecks.luau) covered mixed upgrades, two simulated purchased tokens, repeat resets, no second refund, eligibility, stored builds and payment failures.
- Album 420 combinations, Toybox 72 builds and 2,592 poses, weather rewards, pass rewards and continuity checks passed. Checked 1,200 ballots and seven reconnects in simulation. Regular rounds follow the new six-minute public timing. In FlightTest we placed eruptions at 60 and 240 seconds, snowstorms at 45, 120, 195 and 270 seconds. Review pacing before shipping.

## What still fails

A fresh Classroom City server ran 87 suites. 1,294 of 1,309 public checks passed unmodified. The [runner](../../future/update-one/assets/trial_suite.py) also ran the published settings and flight code in isolation. It reproduced two touch aim checks (release and overlapping targets) and one full-loop roll check. These are existing failures. Do not change flight tuning as part of a copy.

The other twelve differences cover offline commerce, the larger earned catalog, mission swaps, badge frames, creator exclusions, Mint and purchased token retention, the public timed boost stacking rule, and a Studio fixture that parents SurfaceAppearance to a plain Part. All 187 checks in the ten affected suites passed with the explicit trial expectations and corrected fixture. The original checks remain intact. Repeating the originals on an already-used server added creator-code cache and lesson-clock failures. Both passed on a fresh server.

Still needed before release: cross-server receipts, account migration, mobile input, live matchmaking and a full performance comparison. No claim of full device or economic sign-off.
