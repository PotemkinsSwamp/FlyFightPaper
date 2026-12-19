# The showroom's leftover checks: moving skins, a pit stop after a real landing, skins in the Range

**When:** 2026-12-19, late afternoon. **Where:** First Fold, Studio (Claude's muted Plays, on Alan's order "do leftover
checks after handoff"). **What:** the three checks left open by
[the showroom's first Plays](2026-12-19-hangar-showroom-first-plays.md). Pictures:
[before and after](../../.planning/showroom-checks/before-after.jpg).

## What Alan said
On the first picture, before it was fixed: "do you not see that visual discrepency on the oragami crane skin?"

## What was found and fixed
1. **The Origami Crane hung in pieces**, and every skin with moving parts sat a little wrong (the Bee's wings, for
   one). A moving part remembers its place when the skin goes on; the Hangar shrank the plane after that. Now the skin
   goes on again once the plane has its size (`HangarStage.luau`). A skin fitted to a shrunk plane is the same skin,
   shrunk: 96 preset and skin mixes compared.
2. **The Rocket was missing** from its hook and from the turntable. Its engine glow was made at the world's middle and
   counted in the plane's size (`PanelMotion.luau`).
3. **The hung planes' guns had lost their matching print** (`AccessoryPrint.luau`): it was moved twice.
4. **The Hot Rod's pipes never popped and the Ninja's scarf hung still** on the floating plane: it did not count as
   flying. It does now.
5. **Plain red and blue edges on a Lava plane after a pit stop.** The plane's plain paint can reach the player's screen
   after the skin is on. Any rebuilt plane in a Common or Rare skin could show it, in matches too. Late plain paint is
   now taken off (`PlaneLooks.luau`).
6. **Range pages:** a leftover match message sat in the Range's Customize, two lines on a one-line tape. Opening the
   Hangar clears the old message, and the words' box is now the paper you can see. The purple strip touched the first
   plane's ring: it is shorter and says "Practice only", in bigger letters.

## What was seen working
- **All 16 whole-shape skins** hung and whole; 15 looked at on the floating plane (the Shark Jet was seen the session
  before), moving as they should. **Rare skins:** Lava, Thunderstorm, Circuit Board, Graffiti and Galaxy move on the
  board; Circuit Board and Galaxy on the turntable too. The other seven use the same code and were not looked at.
- **Pit stop after a real landing:** flown out, turned, landed, mechanic, loadout 2 (same parts, other skin): the plane
  on the desk changed, twice (Race Car to Lava, Circuit Board to Lava).
- **The Range:** its plane wears its own skin; its Hangar hangs each Range plane in its own; a skin tried on and worn by
  hand there went on the Range plane at once.
- Tests: 1,049 pass.

## Not checked
Phone size after these changes (the strip and the tape are the only pieces that changed there).

Back to [playtests](README.md)
