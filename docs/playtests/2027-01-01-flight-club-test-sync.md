# Flight Club and FFP Test 353 | January 1, 2027

## What we tried

[Current local study](../../future/flight-club/README.md), Studio Play on PC at 2177 x 871. Only FlightClub.rbxlx was rebuilt. FFP Test was read in Edit, never modified. Browser pictures and test notes refer to this local copy.

## Results

- Walked the first 24 plaza units from spawn. Desk took 2.01 seconds before and 1.22 after, Bell 1.22 and Volcano 1.21 after. Checked Training from the shortcut and E. Back restored the same position. After excluding Warm from the hidden screens, a fresh Play showed the Training Board over the volcano within 0.44 seconds of the shortcut request. Did not play the lessons.

- Matched the 327 runtime source files in FFP Test 353 to the pinned source revision by path and normalized source hash. Imported its source and test changes with the existing Update 1 overrides. The Test editor's older stored tests are excluded from this comparison. The source revision supplies the tests. Assembly checked 521 merged game and test entries, eight local walkthrough entries, compilation, original Workspace and Lighting. No claim of cloud settings, products or live storage parity.
- Projected all eight corners of each generated stand part on the floor and compared convex hulls. The narrowest stand gaps in studs were Duels to Rewards at 5.00 on Bell, 4.24 on Desk and 9.43 in Volcano. Hangar to Shop measured 6.69, 5.68 and 12.63. The nearest tower pier cleared the stands by about 15 studs. These checks do not include a whole moving crowd.
- Switched among all three locations. At Bell, picked loadout 2 then 1. The rotating Hangar model changed keys and showed the plain standard plane on an account without a skin. Opened and closed Missions and Rewards without the home menu showing behind. A visitor on a red doubles spot saw 1/4. Changing locations released the spot. Tested the menu path to a 1v1 bot match through Ready and actual flight. Four full lineups, stale samples, duplicate occupants, departure and cancellation were tested in Luau with simulated participants. No four-person Studio run.
- In the isolated Studio test context apply Trial.MapSettings for Town before running ServerStorage.FlyFightPaperTests.unit.TestRunner. Otherwise six duct and zone cases read the default Lab instead. Full Town run during a bot duel gave 1,467 passes and 16 failures in 103 suites. The 12 expected differences cover mock commerce, Update 1 cosmetics, progression, mission limits, rank sheet, effects and a mesh fixture. The ten existing trial variants passed 197 cases. The two AimHelp cases and the FlightRules loop also failed using the pinned FFP Test code and settings in isolation. The RoundRuntime match-double snapshot assertion failed during a duel. All 40 cases in that suite passed again without a duel. The fixture listens only for FireAllClients while the game omits duel participants from normal room broadcasts. Check again outside the duel before drawing conclusions about rewards. No test source was weakened.
- Running the runtime tests toggles tutorial state in this Studio session. Restart the same local Play session after test work to return to an ordinary walk. A Roblox content-type warning for 203785492 persists.

## Still to check

See [open checks in the design record](../../future/flight-club/DESIGN.md). In particular validate the paid-pick and daily-mode flow with mock accounts across the end of a full round. A special mode uses the classroom props. Verify multiple humans can walk off and rejoin without duplicate duel starts.
