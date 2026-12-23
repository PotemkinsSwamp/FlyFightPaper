# 2026-12-22: ramming bots in Studio

**What he played:** the new ramming (step 2 of the [plan](../plan/PLANE-COLLISION-PLAN.md)) in the public game's Studio window. Whether he
had switched "Ramming bots" to the new rule is not known; Studio starts on the old one, which ignores about nine in ten touches.

**What he said, and what came of it**
- "You were supposed to do all of this on the test server ... it's gonna run the bots off of my computer if I do it in Studio." Right: in
  Studio there is no real internet delay. The code and the Dev controls are now in [FFP Test](../workshop/studio-and-rojo.md#the-private-test-game-ffp-test),
  not published there yet.
- "It's so choppy." Claude's own test was running in a second Studio at that moment: freezes up to 306 ms. With it stopped, 123
  frames a second and none over 18 ms. His wide monitor (Sceptre) is set to 60 a second; Windows says it can do 85.
- "It's almost impossible to hit a bot ... these are rookie bots and they're dodging literally every single time." The perfect dodge was
  real and is gone with the new ramming on, but in tests it was not the main reason ([bots](../systems/bots.md)). Dev > Bots > **Bots fly
  straight** gives easy targets.
- Then his rule: [bots see what a player sees](../decisions/2026-12-22-bots-see-what-a-player-sees.md).

**Not yet played:** the new ramming on Roblox's own servers.

Back to [playtests](README.md)
