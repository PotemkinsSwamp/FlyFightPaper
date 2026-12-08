# Crystal Jet round 5

Alan accepted round 4 geometry and requested paint and glow only. The large painting governs colour. The saved shell stays opaque. No upload, Studio or place change.

Reopened both Blender files and compared every vertex, ordered face, object transform and attachment parent exactly. All match. Four objects, 1560 triangles, same overall dimensions, four identical attachment positions. See round 4 notes for measurements and outlines. The five maps are packed. Colour is RGB. To paint one four-point reflection on the near shoulder, 22 shell triangles now sample unused space in the atlas instead of sharing the opposite shoulder's pixels. Their surface finish is unchanged. All other texture coordinates match.

The cyan-white centre brightens at the shoulder, falls through blue to violet and is marked in the glow map. Four broad wing colours meet at each tip. Sloped crest faces reflect different strengths of violet light. Side cuts are darker. Compared the hero and chase renders to the painting and round 1. Reduced the bright split behind the nose, softened aliasing along the wing colour boundaries and increased contrast between crest cuts. The painting still has finer internal reflections and less cyan beside the crest in the small rear view.

The preview adds a soft halo from a separate emission-only render with the same camera and occlusion. It is absent from the base colour, raw renders and saved scene. Roblox bloom will depend on game lighting. Round 1 images are the original renders.

Run paint.py, then Blender in background with blender.py and the absolute r05 folder after --. Run check.py and review.py. The GitHub mirror excludes the local model.blend.
