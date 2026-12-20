# Checking ThreeMaps against pre-beta

Run from the update-one checkout. First Fold is a read-only source. The comparison uses the actual pre-beta files in D:/FlyFightPaper, including edits that have not yet been committed. The Update 1 branch's old src folder is not the runtime reference.

## Compare

1. Run `python -B future/update-one/assets/parity.py` for the saved ThreeMaps file. Run `python -B future/update-one/assets/bind.py --checkpoint` for the asset checks too. These commands never write a place.
2. The [comparison](parity.py) matches the full script path, type, enabled state and source with line ending normalization. The pre-beta PilotCard maps to RivalCard. Update 1 owns the PilotCard name. The marketing relay stays disabled. All tests in ServerStorage/FlyFightPaperTests must match the pre-beta tests. No test exception is allowed.
3. [Reviewed differences](reviewed.json) list both source fingerprints and the script type under a reason. A missing, changed or new script is reported even inside an existing exception. The check also tracks pre-beta project files, configuration and project asset files, plus the rest of the saved ThreeMaps XML. A Studio re-save can change that last signature even if the visible art is unchanged. Inspect it before recording a new value.
4. Run `python -B future/update-one/assets/test_parity.py` to [challenge the check](test_parity.py) without changing either place. The offline check cannot see unsaved Studio edits, cloud permissions, products or service state.

## When something changes

Inspect the reported paths and diff the previous pre-beta input, new pre-beta source and the current trial together. Keep shared changes in the base and specific trial behavior in the vault. Recheck the named reason and both sides of each changed entry. Remove resolved entries. Never accept a whole directory, silently replace a baseline, or defer a pre-beta fix just because its file was already different.

The [December refresh](refresh_beta.py) comes first. [The test and input merge](mirror.py) uses the same pre-beta revision and the [reviewed changes still in progress](input.patch). Retire the corresponding patch hunks when moving to a pin that already includes them. [Compatibility changes](bridges.py) attach the trial features after this step. The [standard binder](bind.py) writes through a checked temporary file with the place closed. Reopen only the existing ThreeMaps file. Run the comparison on the saved result. Main remains untouched.

## Studio

Start muted. At the menu run the [pass](../PassChecks.luau) and [perk](../PerkChecks.luau) checks on disposable accounts. Join Classroom City for the pre-beta duct and zone checks. Run `python -B future/update-one/assets/trial_suite.py` with the matching local file open in Play. The [Studio runner](trial_suite.py) uses the local Play server only and applies the current town settings to the test context.

The original runner goes first, unchanged. The second pass reruns six whole suites in memory with the trial's actual rules. It checks simulated sales, the extra mission swaps, the prestige badge sheet, Toybox items, trail types and exclusion of earned items from weekly deals. The command rejects a changed original failure list or count, an invalid test replacement or a failed revised check. Review both totals. An expected pre-beta difference is still a failure under the original rule.
