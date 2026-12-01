# 2026-11-30: ranks, first look in Studio Play: chat words good; the rank-up note see-through; a smudge in the dark

## What was run
Alan played in Studio after the ranks went in (late on 2026-11-30): chat, a match, **Dev: rank up**, the winners' scene.

## What it showed
- Rank words in Roblox's chat ("[Dart] itsfinn: gg"): "looks like its good". The place's chat setting still names the
  old chat, yet Play runs the new one ([lessons](../workshop/lessons.md)).
- The "RANK UP!" note in a match: its index card drew see-through (the loadout picture showed through it), the lower
  half a grey box. On the main menu the same note drew properly. Cause: the note sat in a CanvasGroup; a plain copy of
  the card picture drew solid in the same match.
- A faint oval and band in the winners' scene's dark room, with the words "replay any lesson" in it. Cause: the menu
  pictures Loading keeps drawn 99% see-through so they stay loaded (`KeepDrawn`, `KeepDrawnPlay`). Claude first guessed
  Roblox's chat box, then the spotlight cone; both wrong (Alan: "you are looking at the wrong thing").
- Alan asked whether **Dev: rank up** changes your rank: no, it only shows the note (nothing saved). A real rank-up
  shows the same note in a match when the level reaches a new rank.

## What changed because of it
- The note is a plain frame; the part below the fold grows down from it (`UnlockMoment`). Alan's restart: the grey box
  still showed while it opened (the fold's dark shade), so the shade is gone.
- The winners' scene hides the kept-drawn pictures while it runs (`WinnersCutscene`).
- Alan's look after a Play restart (2026-12-01), both fixes: "both are good now".
- The rest of the playtest the same day (badges over planes, kill feed, report card, winners' plates, Folded-by card,
  the eraser's lock strip): "all of that is fine. it looks good".
