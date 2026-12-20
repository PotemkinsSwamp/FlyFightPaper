# Approved Update 1 art

## Streaming in the final export

The last binding step restores Workspace streaming after the room composer, including 64 and 1,024 stud radii and PersistentPerPlayer on Arena and CityRug. The server already adds each pilot to the models when ready. The [transfer patch](../performance/tune.py) keeps the large models intact on streamed maps. Always test the final bound file. The parked room is still in ReplicatedStorage.

## Rule

Close each approved checkpoint before the next feature, even if Alan immediately names the next one. This includes motion clips, UI art, audio and every custom file used by an effect. A concept alone does not go on Roblox.

1. Audit the actual place and its builder. Check for local content paths, embedded KeyframeSequences and temporary registration. Compare against the approved source. Native parts, runtime motion and effects that must deform remain game code.
2. Follow the zero-cost upload and reuse rules below. Save the receipt before polling and use it to resume pending work. A submission alone does not finish a checkpoint.
3. Verify owner and moderation. Fetch the result in Studio and compare animation keys and poses, mesh sizes and materials, or sound and artwork as appropriate. Bind the IDs in both the vault builder and the existing ThreeMaps file. Remove replaced drafts so they cannot override the uploaded version.
4. Run `python -B future/update-one/assets/bind.py --checkpoint` on the saved file. This checks for forgotten local paths, embedded clips and missing registered asset IDs. Then start a fresh Play session, verify actual playback and check memory and cleanup. Record the result and any blockers. Keep shop wiring and publication separate from asset approval.

After Alan approves a game asset, check the final design, reuse an existing ID for identical art, and upload new approved assets once to the project owner at zero cost. Check moderation and read the asset back in Studio. Record the file fingerprint, owner, ID and revision before use. Keep concepts, rejected variations, unused drafts and incomplete designs out. Roblox parts already saved in the room stay there.

Stop the local playtest for static edits. Keep source art editable on disk. Use saved mesh parts, texture IDs and prebuilt SurfaceAppearance objects in the game. Use editable graphics only for effects that change in play. Keep all new references in the Update 1 vault. Never publish or edit First Fold as part of this process.

## Rebuild

- [Registry](registry.json) records the current account's animation, audio, image and model IDs and the child meshes read from the model containers. Model uploads use the same user creator as the earlier plane skins. Compare existing source fingerprints before uploading. Use the project's free upload procedure, inspect every texture and reuse operation receipts. Check any pending request before retrying.
- [Pack](pack.py) exports mesh geometry, UVs, custom normals and winter vertex colors from accepted sources. Run with an output folder outside the repo and the ThreeMaps file as arguments. The packer does not upload anything. Verify the geometry, orientation, scale, colors and all named parts in Studio. Use child mesh IDs on MeshParts.
- After the [combined rehearsal](../README.md#current-workspace-rehearsal) produces ThreeMaps-FlightTest.building, run `python -B future/update-one/assets/bind.py --staged` from the update-one checkout. Review the dry run, close only the local ThreeMaps test, then add `--apply`. This consumes the staged export at the one existing FlightTest path. The script also accepts a fresh, unstaged ThreeMaps export without --staged. Never use a stale stage file over newer work.
- [Snow contact](SnowContact.luau) samples the original triangles only for local powder feedback. It does not hold an editable render mesh or add collision to snow. The activated builders use the approved art in place of local paths. Loose Threads now uses approved Roblox assets. The [Plush recordings](../cursed-plush/sound/README.md) load directly from Roblox.
- Check a clean client log first. Measure at the menu, after the Rex and Plush previews, at the desk, during flight, after landing and under load. Count intentional allocation probes separately. Check the art at real viewport size, including both winter and lab, hangar previews, animated parts, stamps, pass and rank sheets. Rehearse new devices and real players before a release.
