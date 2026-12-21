# 60 frames a second is the floor, and speed work starts now

**Decided:** 2026-12-20 (Alan)  
**Status:** in force. Replaces the waiting part of [speed work waits until the content is done](2026-11-13-optimize-after-content-is-done.md).

## Decision
A match must not fall under 60 frames a second, in the worst room too, and his PC is a fast one, so there has to be room
to spare for slower computers and phones. First understand it, then fix it: break the problem down, name what makes the
frame rate low, find what others have done about the same thing, research in depth how Roblox's engine works, and look for
frames in the whole game, not only the trails.

His words: "anything under 60 frames severely makes the game unplayable because of how fast the planes move"; "being under
60 is still a huge issue ... I have like a beefy computer. So it could be lower for people with a lower end computer";
"maybe there's other places we could optimize to get more frames as well".

## Why
Planes move over 100 studs a second. At a low frame rate a target jumps between pictures and can't be aimed at.

## Still in force
[Never trade looks for frame rate](2026-10-10-no-quality-cuts-for-fps.md).

## Affects
- [Performance](../systems/performance.md), [engine costs](../research/ENGINE-COSTS-2026-12-20.md),
  [beta roadmap](../plan/BETA-ROADMAP.md) item 20

All decisions: [decisions](README.md)
