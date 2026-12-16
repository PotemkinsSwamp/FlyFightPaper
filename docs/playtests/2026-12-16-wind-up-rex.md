# Wind-Up Rex | December 16, 2026

In the existing ThreeMaps FlightTest, the Stage 49 and Free 50 checks passed along with wearing after the season record was removed, chest exclusion, the pass suite and the album suite. The unlocked test pilot wore Rex in the hangar, at the desk and in flight. The client loaded three material instances on the active skin. A broad inspection of every preview also caught an unrelated skin. Checking the Rex meshes separately confirmed their local maps.

The [5,384-triangle build](../../future/update-one/wind-up-rex/README.md) has 78 closed solids, 14 raised screw heads, 95.6% overlap with the traced overhead drawing and 0.124 stud of plan clearance at the key. The live joint check counted 18 snaps, three turns, 10 degrees open and 6 degrees shut, then both returned to rest. A controlled clock checked extension during coast and cancellation on destruction. The Studio server score handler stayed idle on one simulated fold and triggered on a double. The flight preview moved both joints. No player progress or real purchase was needed.

## Tin finish pass

Alan found the earlier finish flat. Compared all three mesh exports to the earlier revision. Vertex positions, normals and triangle indices matched for all 5,384 triangles. The new UV layout passed the same outline check. An initial Play run showed a stale texture. After loading from a shared content-specific directory, all three parts showed the new material correctly. Checked the front quarter and rear at the desk, plus the chase camera and moving key and jaw in a solo lab flight.

## Panel joins

After Alan spotted jagged join lines, replaced the texture strokes with recessed geometry. The new mesh has 6,808 triangles across 78 closed solids. Inspected the UV ranges, groove and lip assignments, outline (95.6% overlap), fit dimensions and crank gap. The animation source and fit bounds are unchanged.

## Wind first, bite second

Ran the revised Motion.luau through a controlled clock in Studio at 60 samples per second. The key completed three turns and stopped at 2.25 seconds. The jaw stayed still until 2.50 seconds, then completed 25 bites. Both returned to rest at ten seconds. Checked a follow-up and a cancellation on destruction. The close-up replay uses the sampled joint rotations and actual game meshes against a plain background.

Use Dev > Match > Preview Rex combo for solo inspection. The last timed sample saw 154 frames over 10.25 seconds in Studio. Do a foreground performance check, a real multiplayer combo, phone testing and the full body and wing coverage pass before release. Keep the standard collision shape for this local cosmetic review.
