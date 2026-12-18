# Steam: the dry ice keeps its look; a real graphics menu; one door in the Flight Lab (2026-12-18)

Playing the Steam version's Flight Lab, Alan judged its fog, asked for graphics controls, and found a broken door. Roblox picks
graphics for each player by itself; the PC version has to give players the controls.

**The dry ice keeps the look it has.** A new fog, worked out for every pixel, replaced the old one for one build. Alan: "It
looks atrocious. It looked better before. It just was pixelated." It came up past the desks, showed a top layer and an inner
layer as you dove in, and covered everything "in like white goo". So the old fog came back, and only its pixels get fixed:
same height, same puffs, same colour. The pixel steps inside the tubes are fixed (FlyFightSteam `1f6f7de`), and so are the steps along
the fog's far edge (`fa93e9e`); he has the before-and-after picture, his verdict is open. He asked why fog is "made out of pixels" and not
plumes, "a bunch of like circles" with volume: round puffs are flat cards that face you; flying into them they cut through things and
pop, and a floor of them is heavy.

**A real graphics menu**, as PC games have: "a full quality versus performance menu with low, medium, high, and then custom";
"we just need full customization." Each switch must really turn work off, not just look worse ("I'm trying to make sure
there's no reward hacking here"), so each one is measured in a 12-plane match and the frame rates shown to him. Low may look
flat but still "somewhat decent". Planned with him: presets plus Custom; screen size, render scale, frame limit, V-sync, window
mode, edge smoothing, shadows, room bounce light, sunlight through windows, fog quality (the dry ice never fully off: it is
part of the map), glow, reflections, detail distance, texture sharpness, effects amount, a frames counter; the first launch
picks a preset from the graphics card; saved on that PC; Steam only.

**The names and options PC players expect** (the same evening, after the first version). Alan missed ambient occlusion (it was there, as "Corner
shade"), parallax mapping and DLSS: "what we don't have, we have to make those possible because we have to think about the consumer";
"what gives them the most choice as far as graphic settings"; "build it in the way that's recognizable to the audience and the consumer."
So the menu uses the standard names, and a standard option that is missing gets built. Built (`9a61918`): DLSS, FSR 3 and 4, STP, FXAA, SMAA,
TAA, MSAA 2x to 8x, parallax mapping, textures, texture filtering, motion blur, low latency, brightness. Told him what is still missing: ray
tracing, Intel XeSS, DLSS frame generation, Nvidia Reflex. The options and what each saves: `D:\FlyFightSteam\docs\SPEED.md`, "The Graphics screen".

**One door.** The Flight Lab's far door is a Room 12 door sitting inside a Room 14 door frame. Alan: one door, sized like the
outer frame ("kind of the correct sizing for a door"), and whole down to the floor, because things stand under the fog too. Done in `fa93e9e`; his verdict is open.

**The Roblox refold fault stays.** A paid Full refold into a ready-made plane is refused in the live Roblox game (its parts are
lent, not owned). Alan: "that's not gonna be a problem anymore. It's fine." The pit stop removes the paid refold there
([pit stop](2026-12-17-desk-becomes-a-pit-stop.md)). The Steam version keeps its own fix.

Back to [decisions](README.md).
