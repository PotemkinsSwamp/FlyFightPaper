# Four new exhibits and meteor strikes in the local lab

## Alan's feedback
The door did not fit the classroom. The new buildings needed a detail pass against drawings. The volcano produced too few rocks, too slowly and for too little time. See the [decision](../decisions/2026-12-12-lab-models.md).

## Checked in FlightTest
- Rebuilt the script-free asset from the approved dimensions. The build passed 21,780 tube samples, 298 clear corridors and the desk support checks. Checked the models from the front and side. Moved the ladder into the rail opening and added plants inside the greenhouse. Reused the original Room 12 mesh and its surface maps.
- Saved the local lab and checked it in Studio Play at 2177 by 812. The Studio capture tool returned 1920 by 716 copies. See the comparison page in the sibling FlightTest folder. The drawer for each model has the first pass and the new side view. The overlays compare proportions from slightly different perspectives.
- An isolated pilot with a copy of the desk plane's 20 collision parts took a lethal strike off center. A separate wing test folded at 29 studs from the root, missed beyond the tip and registered a crossing between two clear endpoints. Verified the collision death message, one death, and no damage on the desk, launching, landing, in tubes or under spawn protection. Tests used the game damage code. No pilot input.
- In one complete event the server resolved 95 impacts on solid surfaces and 130 at the fog. Flight times ranged from 1.14 to 3.88 seconds and the highest rock reached Y 854. Sampled 32 active rocks at once. No flying rocks remained after the event.
- Frame rate was about 15 both idle and active during the background test. In a paired sample the average render CPU time rose from 6.8 to 9.0 ms. No 60 FPS claim. A foreground flight, full match and mobile test remain open.
