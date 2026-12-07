# Cheaters: measure in the beta, no kicks or bans yet

**Decided:** 2026-12-07 (Alan)  
**Status:** shelved 2026-12-07 after a first build failed its test (below); Alan: revisit before the beta

## Decision
The beta gets no new anti-cheat: no automatic kicks, no bans, no ban button. It **records** signs of aim cheating per
account, so that if the beta goes well we can see whether there are cheaters and how many. If there are enough, the
full game gets a system then.

A detection only counts when it is **consistent on one account**: one flagged 5 minutes in hours of play is a failed
detection; flagged again and again across play is a cheater (Alan: "If it's consistent detections in one account, then
we can say that's one cheater").

What stays as it is: the server already decides every hit, kill, reward and purchase, and snaps back (and after 1.5 s
removes from the match) a plane that moves impossibly ([flight](../systems/flight.md)).

## Why
Alan: a false detection that kicks or bans a player who did nothing wrong (lag) is worse than the cheat, and a ban
system brings appeals and recordings with it. Roblox's own protection (Hyperion on PC) stops most cheat programs, and
our game makes aim cheats easy to see: guns fire along the nose, the plane's turn speed is limited and checked, and the
game draws the lead ring every player chases ([findings and sources](../research/BETA-SECOND-GAME-AND-ERASURE-2026-12-07.md)
for the beta; cheat look-ups in the 2026-12-07 session). Replaces backlog I2's "plan to remove obvious cheaters".

## How it would work (for Alan's go)
- While a player fires at a target, the server measures how close their nose stays to the lead ring and how fast they
  follow when the target swerves (a person needs about a fifth of a second; a cheat doesn't). Lag makes aim late and
  jumpy, so it can only look worse, never too perfect.
- Each 5 minutes of real fighting (enough firing at enough different targets) is one sample; a sample is flagged when
  it is beyond the line. The line is set before the beta from our own bots (they aim at the exact lead point, like a
  cheat) and Alan's own play, and can be moved later because the numbers are kept.
- Kept in the player's own save: samples checked, samples flagged, the days they happened, the closest aim seen.
  Nothing personal; covered by the same deletion rule as the rest of the save.
- A small tool reads the saves and lists accounts with consistent flags. Nobody is kicked or banned by it.

## Shelved (2026-12-07): the first build couldn't tell a perfect aim from a normal one
Built on Alan's go and tested in a muted Play (tests 918), then taken out again on his word ("shelve it for now. We'll
revisit it before the beta"). What the test taught, for the revisit:
- **Measure the nose, not the shots:** the gun assist (3 degrees, 6 on phones) sends honest players' shots exactly to
  the ring, so shot directions look perfect for everyone.
- **The server's view is about 2 degrees fuzzy:** a client steering its nose onto the ring (Dev `DevAimLead`, firing
  only when the client saw the dot within 2 studs) measured about 2 degrees off on the server (8 looks); with its
  trigger held all the time, 3.3 (97 looks, polluted by looks while it wasn't aiming). Our bots, which aim with
  deliberate error (`aim_error_deg` by tier), measured 3.2-4.7. Lead worked out from targets rewound like shots and a
  0.1 s velocity estimate; the shooter's nose as the server last saw it.
- **To try next:** a zero-error bot as the perfect reference (no network in the way); the targets' real velocity
  (`AssemblyLinearVelocity` at the rewound time) instead of the estimate; compare only looks taken while the pilot's own
  client saw a target in its ring. Stop if a perfect aim still sits inside the normal players' spread.
