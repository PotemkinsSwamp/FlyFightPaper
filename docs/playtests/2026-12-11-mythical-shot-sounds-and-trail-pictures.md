# Mythical shot sounds and two trail pictures (Alan)

## What we tried

Alan flew the Mythicals in the First Fold place (version 1701) and listened to the five shot sounds picked the night before, on slow guns and on the fast Paper Pellet. He also looked at the hangar's trail pictures.

## What we saw

His notes, 2026-12-11:

- **Dragon:** "sounded fine". Done.
- **Origami Crane:** "the sound is too strong ... they are flower petals being launched", so it needs a softer sound.
- **Pixel Invader and UFO:** on a heavy weapon "the sound should sound heavier ... there should be like a thudding", by adding bass or lowering the pitch; "definitely the large weapon needs to be toned down a little bit". He asked whether to do it for all Mythicals or only these two.
- **Crystal Jet:** "the sound of glass clinking just doesn't work"; he imagines "a giant ice sheet cracking".
- **Phantom:** "the sound is horrible ... like you're dropping sand, or like oil sizzling"; he wants "a wispy sound or like a haunting sound".
- **Fast guns are the test:** every sound is decent at one shot a second (the Pencil); "when they're multiplied and shot consecutively, like from the paper pellet, it's going to sound kind of awful". The Dragon's does not suffer.
- **Shard Dust's hangar picture** "does not really represent what it looks like in game".
- **Spirit Wake's hangar picture** is "too short ... you can't see the spirits, you can't see any of the detail".

Before the flight the game was silent: Studio had lost its Windows sound output and a restart of Studio brought it back; nothing in the game was wrong.

## What changed

- A Mythical's shot now plays lower and slower on medium and heavy guns (0.85 and 0.7 of its pitch: Claude's numbers), for every Mythical. Two Dev menu rows (Sound) step the numbers by ear.
- Three new candidates each for the Crane, Crystal Jet and Phantom on Dev menu rows (Sound), heard on the next shots in that skin. The soft ones fade in and out so fast shots run together. Each starts at its loud part and is set against the pellet's loudness, measured in Play. Details on the [sound page](../systems/sound-and-effects.md).

## His picks

After listening to the candidates the same day: **"2, 1, 2"**: the Crane's soft swish, the Crystal Jet's big ice crack, the Phantom's passing breath. They are the skins' shot sounds now; the other six candidates and their Dev rows are removed.

## Later the same day

After flying the picks: the Crystal Jet's ice crack is still not right ("it needs to sound like a crystal, like two crystals being tapped together, or like a crystal being broken apart ... the combination of that glass tinging and ice shattering or glass shattering"); the Phantom's breath is "a little too deep", with a bass that makes the first shot "extremely loud ... jarring", and "it just sounds like a bunch of sandbags being thrown". Three new candidates each went on the Dev menu ([sound page](../systems/sound-and-effects.md)). He heard them as full held Paper Pellet bursts on Dev buttons and picked "Crystal 2, Phantom 1" (a glass clink with a glass break under it; the breath played higher). He also asked for a backlog item: a visible sign that the plane is still being changed after a Hangar change mid-match, since LAUNCH does nothing until it is done ([backlog](../plan/RELEASE-BACKLOG.md) B12).

## Still to check

His two pitch numbers for medium and heavy guns (the two Dev rows stay until then). The two trail pictures were rebuilt the same day ([planes and hangar](../systems/planes-and-hangar.md), `HangarTrailPreview.luau` row) and wait for his look. Claude heard nothing: the sounds were checked in a muted Play by their numbers only (right recording, start, fade, length; tests 932 pass), and the picks were written in without another Play run.
