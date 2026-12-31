# Checking ThreeMaps against pre-beta

See [Snow Day on Low](../light-snow/README.md) for the winter meshes, source guards and match test.

The [Flight Lab bake](../light-lab/README.md) extends only the private LightMode. The private check also compares the public wall response and aim tuning code.

## Private Update 1

[FFP UPD 1](../../../docs/decisions/2026-12-31-private-update-one.md) is the active place. Select it using both IDs, even if Studio still reports the earlier local filename. Start from the current cloud editor before changing anything. Run `python -B future/update-one/assets/private_place.py` with the place open in Edit. The [checker](private_place.py) reads the old export as an offline baseline, checks the pinned public inputs and asset registry and compares expected sources to the active editor. It never publishes. Investigate drift before updating the expected changes. Do not send the old XML over the cloud place.

Save and verify the private version in Roblox separately. Check that new servers receive the published version. The main trial runner uses the same private place only, in Studio Play. Keep genuine Studio and Dev checks on authoring tools. No cloud access changes for First Fold or FFP Test.


## December 31 public baseline

Use `python -B future/update-one/assets/bind.py --checkpoint --published` to compare the saved local ThreeMaps file with published release 2520. The [pin](release_2520.py) selects the matching public source, tests and project inputs independently of later edits to main. Without --published the comparison still reports live branch drift. Keep public experiments out of this rehearsal.

The one-time migration takes the prior December wallet export as bytes. Run release_2520.build in memory. It uses the [reviewed line edits](release_merge.json), the Prestige and journal sources and the two pinned mesh catalogs. On a rebuild, apply the HANGARS step in local Studio Edit to recook the 32 precise doorway hulls before saving. Keep the one existing place. For an already migrated place the binder skips obsolete patches and can refresh the journal directly. [Studio results](../../../docs/playtests/2026-12-31-public-refresh.md).

## December 21 baseline

[Final merge](sync_beta.py) brings the pre-beta sources through the tutorial playlist and three approved Hangar Range songs into the earlier December 20 rehearsal. [Town changes](town_sync.py) apply [measured classroom deltas](town_delta.json) by name and position to the parked city. This is also the city under Snow Day. Keep the old starting pin in mirror.py. The final merge runs after the six extra trails and seasonal skins are bound.

On an upgraded export the binder checks existing assets and rendering modules and applies the Range music update once. The Lab slate uses the same ChalkLeaderboard tag and Back face as the city. The merge swaps the local axes without moving the board or changing its physical bounds and removes only the printed chalk decal. Make new changes after this merge, or rehearse again from the prior input. Running the legacy substitutions on top would restore an old rendering path. Run `python -B future/update-one/assets/test_rendering.py` alongside the checks below. [Rendering checks](test_rendering.py) compare the 27 modules touched in the three performance passes and check the alternate batching calls for shots, pickup positions and resting hangars. They complement the [Studio measurements](../../../docs/playtests/2026-12-21-beta-rendering.md).

Run from the update-one checkout. First Fold is a read-only source. The comparison uses the actual pre-beta files in D:/FlyFightPaper, including edits that have not yet been committed. The Update 1 branch's old src folder is not the runtime reference.

## Compare

1. Run `python -B future/update-one/assets/parity.py` for the saved ThreeMaps file. Run `python -B future/update-one/assets/bind.py --checkpoint` for the asset checks too. These commands never write a place.
2. The [comparison](parity.py) matches the full script path, type, enabled state and source with line ending normalization. The pre-beta PilotCard maps to RivalCard. Update 1 owns the PilotCard name. The marketing relay stays disabled. All tests in ServerStorage/FlyFightPaperTests must match the pre-beta tests. No test exception is allowed.
3. [Reviewed differences](reviewed.json) list both source fingerprints and the script type under a reason. A missing, changed or new script is reported even inside an existing exception. The check also tracks pre-beta project files, configuration and project asset files, plus the rest of the saved ThreeMaps XML. A Studio re-save can change that last signature even if the visible art is unchanged. Inspect it before recording a new value.
4. Run `python -B future/update-one/assets/test_parity.py` to [challenge the check](test_parity.py) without changing either place. The offline check cannot see unsaved Studio edits, cloud permissions, products or service state.

## When something changes

Inspect the reported paths and diff the previous pre-beta input, new pre-beta source and the current trial together. Keep shared changes in the base and specific trial behavior in the vault. Recheck the named reason and both sides of each changed entry. Remove resolved entries. Never accept a whole directory, silently replace a baseline, or defer a pre-beta fix just because its file was already different.

The [December refresh](refresh_beta.py) comes first. [The test and input merge](mirror.py) reads the December 20 click, feedback and shop price button fixes from their committed pre-beta revision. This includes the original tests and the longer feedback form. [Compatibility changes](bridges.py) attach the trial features after this step. The [standard binder](bind.py) writes through a checked temporary file with the place closed. Reopen only the existing ThreeMaps file. Run the comparison on the saved result. Main remains untouched.

## Studio

Start muted in a fresh Play session. The original creator code and lesson time tests retain state on a second run in the same server. At the menu run the [pass](../PassChecks.luau) and [perk](../PerkChecks.luau) checks on disposable accounts. Join Classroom City for the pre-beta duct and zone checks. Run `python -B future/update-one/assets/trial_suite.py` with the matching local file open in Play. The [Studio runner](trial_suite.py) uses the local Play server only and applies the current town settings to the test context.

The original runner goes first, unchanged. The second pass compares the published flight and aim failures in isolation. Ten complete suites run in memory with the trial rules and a valid MeshPart for SurfaceAppearance. The runner reports the original failures even when every difference is accounted for. Never replace the public test scripts with trial expectations.
