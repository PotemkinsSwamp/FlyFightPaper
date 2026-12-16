# First Fold refresh in ThreeMaps | December 15, 2026

## Decision
Use the last First Fold release that pilots could join before filming. Roblox identifies the December 15, 5:37 PM Eastern release as revision 2019. Alan ruled out the newer recording setup and the old local WORKING file. Keep all updates in the existing local FlightTest.

## Why
A recording can suppress the round loop. The cloud connection could list releases but could not fetch the published binary. The trial therefore reconstructs the release using the pre-publish source and static assets from the open First Fold session. The [rebuild procedure](../../future/science-lab/README.md#three-map-rehearsal) checks both. This is not a byte comparison with the published place.
