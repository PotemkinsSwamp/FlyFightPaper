# One small dev menu in the corner, sorted into categories

**Decided:** 2026-12-04 (Alan)  
**Status:** built 2026-12-04, compiles in Studio; not yet seen in Play ([menus and HUD](../systems/menus-and-hud.md))

## Decision
- The side column of "Dev:" buttons and the desk's dev panel become one menu: a small "Dev" button in the bottom-right
  corner, on PC and phone, that opens a list of categories (Match, Bots, Account, Looks, Rewards, Missions, Old); a
  category shows only its own buttons. Plain coded buttons, no paper art (Alan: it is a dev tool).
- It shows wherever Alan plays as the developer: Studio, and his own account in a real server (phone too). Buttons
  that need Studio's pretend save are left out of a real server's menu.
- Gone: the weapon-swap buttons, Eraser Hunter, Clip Hunter, Spitball Hunter, "tips again", every emote and song
  "end" button. "Ace bots" moved to Old.
- "Mixed bots" is now **High-level bots**: only Regulars, Veterans and Aces fill the lobby.
- "Fold cam" is a real fold: the nearest flying enemy bot folds you through the normal hit (from the desk the plane
  launches first), so the fold cam runs exactly as in a match.

## Why
The old buttons covered much of the screen and were too big for a phone. Cheaters: every dev request is checked on
the server against the Dev mark the server itself sets, so a cheater who drew the buttons could not make them do
anything.
