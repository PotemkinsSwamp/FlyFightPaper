# Snow Day | The pond giant

Alan chose [the bucket design](../decisions/2026-12-14-pond-giant.md). This was an automated Studio inspection for size. The local page FlightTest/SnowStudy/PondGiant.html compares the picture, front, scale pass, wider view and rear. The [measurement chart](../../future/snow-day/snowman.html) uses a single drawing, so hidden dimensions are estimates.

- Measured about 179.9 studs from the ice to the cap, rounded to 180. The full assembly has 538 anchored parts. No uploaded geometry. The base dips into the ice at (-533, -511) in plan. Two rowboats shifted toward the banks to avoid the base. The heater, boathouse and ducks stayed put.
- Initial Play revealed that top-level scenery outside Arena was removed at startup. Moving the model under Arena fixed it. Native ball shapes appeared narrower than specified. Built-in sphere meshes on parts restored the oval profiles. Adjusted the red material, lighting, thumb, scarf and tree clearance after inspecting Play.
- The fitted base was checked against nearby mesh vertices after a four-stud move. The street and monorail stay open. The separate ice, weather and powder tests passed. The final client loaded the giant on restart. Inspection cameras, local time changes and a temporary copy of the equipped plane used for the scale picture did not persist.
- Check foreground and mobile performance, the view during a live flight, and the height before making the giant interactive. A glowing heater can overlap the view from directly behind its column.
