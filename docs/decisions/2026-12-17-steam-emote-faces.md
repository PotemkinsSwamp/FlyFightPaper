# Steam's emotes get moving faces: a face rig (2026-12-17)

On Roblox the face can't move, so every emote carries its feeling in tempo and posture alone. In the Steam version the face
is our own picture ([the block characters](2026-12-16-steam-block-characters.md)).

**Alan's words.** "Since we actually have control of the faces in this, we can actually show the emotes and give them faces."
Asked whether to borrow whole faces from the ones players pick, he went further: "we take every face that exists for
customability and have it as a starting point and give it animations that suit the emote almost like rigging the face so
we just have to create the map and the face follows the map."

**What he said yes to** ("yes build the face rig and show me the sheet"):
- Every eyes and mouth piece a player can pick is the face's resting state; its own drawing is kept and bent.
- About six controls: eyes open or closed, happy squint, look left/right/up/down, mouth open, smile or frown, mouth wide or small.
- Each emote has a map: one line per control over time. Where bending can't do it (closed happy eyes from round open ones), the map may swap briefly to an existing piece, then bend from there.
- Order: the rig and a sheet of every piece at each control for his yes; then the emote maps written as numbered steps for his yes; then into the game. Characters may also blink while standing.

The movement rules stay: the runner-up emotes' rule, feeling in tempo and posture ([2026-11-20](2026-11-20-runner-up-emotes.md)), still holds, the face adds to it.

**Then (2026-12-17 and 18):** the sheet was shown ("yes write the emote face maps"); the maps were written in steps and Bubblegum,
the most complicated, was animated first as a face-only clip ("lets see you animate the most complicated one"), then "build the
rest of the emote face maps": all 17 are in the Steam game (`steam/Faces.luau` there). Blowing uses the Small o mouth, as the swap
rule allows. He looked at them on the emotes screen's TV in the PC game on 2026-12-18.