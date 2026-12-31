# FFP UPD 1 | Private test | December 31

## Since Alan last checked

- Use [FFP UPD 1](../docs/decisions/2026-12-31-private-update-one.md) for all Update 1 work. Roblox confirmed private version 4. [Join fix and Studio tests](../docs/playtests/2026-12-31-private-update-one.md) passed in Studio. The earlier local file is a comparison baseline.

- Copied the [published game](../docs/playtests/2026-12-31-public-refresh.md) into the same local ThreeMaps FlightTest. Public game and account data unchanged.
- [Mint protection](../future/update-one/PRESTIGE-PLAN.md#permanent-unlock-tokens) works on fully upgraded parts. Purchased upgrade credits survive Prestige.
- The pass, profile, career and weather checks passed. The three simulation failures do not establish a public control issue. Leave steering unchanged.

## Next

Review the [backlog](../future/update-one/BACKLOG.md) and [integration gates](../future/update-one/INTEGRATION.md). Check migration and performance before release. No public release approved.

## Waiting on Alan

- Join FFP UPD 1 through Roblox Player on a fresh server and check the menu and launch.

- Try a fully upgraded wing through Hangar > Customize > Prestige. Check the reset review before paying Paper.
- Review the shorter round's weather timing and Mint rules. The current trial keeps the pilot's exact upgrade choices.

## Decisions to review

- The trial protects already earned Mint upgrades only. No boosters. The one Gear token remains for a purchased weapon.
- The current purchased allowance also includes credits from packs and grants. See the [decision](../docs/decisions/2026-12-31-mint-prestige.md).
