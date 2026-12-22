# A move between servers that gets stuck tries once more, then shows the menu

**Decided:** 2026-12-22 (Alan: "yes, retry once then show the menu")
**Status:** built 2026-12-22 (`src/server/Matchmaking.luau`, `transferPlayer`; four tests in `tests/unit/Matchmaking.spec.luau`), waiting for
the publish. The menu's note: "Couldn't connect. Your progress is safe. Press Play.", on a torn slip above the title (`MenuBoard`; the
server's messages used to sit over the title's edge, unreadable). A refused move is sent again after 1 second, 15 when Roblox says "too many requests" (Roblox's own example). Roblox failing to
open a beginner's or practice room at all, before anything is sent, still goes straight to the menu.

## Decision
1. A player still here 25 seconds after a move was sent, or whose move Roblox refuses, is sent again: the game asks for a server afresh.
   They stay on the same loading screen and press nothing.
2. If the second try hasn't taken them after another 25 seconds, or is refused too: the main menu, with a short note that their progress is safe
   and to press Play.

## Why
Claude first proposed 45 seconds and then the menu. Alan: "We can't just retry sending them to a different server?" He's right: the menu makes the
player fix what the game can fix. The menu stays as the last step, since two failures in a row mean Roblox itself is likely in trouble. 25 seconds,
because the slowest good move seen (2026-12-21) took 20. Of three moves recorded that day one was never seen again, with no error.

## For whoever builds it (read in the code 2026-12-22)
- Today: `Matchmaking.luau` `transferPlayer` waits up to `TRANSFER_TIMEOUT` (60 s) for the save, then sends. A refusal (`TeleportInitFailed`, through
  `MatchmakingAdapter:onFailure`) goes to `Service:failed`: straight to the menu, no second try. After `TeleportAsync` returns, nothing watches.
- The save is already released by then, so the second try sends again without saving; `failed` loads the profile back, so call it only at the end.
- Ask `platform:destination(class)` again unless the room is a friend's (`fixed`), which stays the same room.
- A move that is only slow may answer the second try with "already teleporting" (`Enum.TeleportResult.IsTeleporting`; check the docs): keep waiting,
  it isn't a failure.
- Once the player has left this server, nothing here can help: a hang on the other side is Roblox's own error screen.
- Studio can't move players: test with the pretend platform and clock in `tests/unit/Matchmaking.spec.luau`; after the publish, Training and back on Alan's
  one account (two real moves, the same code) shows that ordinary moves still work. Telemetry: a "RoomMove" step for the second try.

Back to [decisions](README.md)
