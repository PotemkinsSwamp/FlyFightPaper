# The eight kinds of fun (the 2004 "MDA" paper), and what it says to us (2026-12-26)

Alan sent a short video about it and asked whether the paper can help. The paper, read in full: Hunicke, LeBlanc and Zubek, [MDA: A Formal Approach to Game Design and Game Research](https://users.cs.northwestern.edu/~hunicke/MDA.pdf), 2004, five pages.
**How far to trust it:** it is a way of thinking from a design workshop. It has no experiment and no player numbers, and says itself that no formula makes a game fun.

## What it says
- **Three layers.** The rules we build, what happens when people play them, and what they feel. We work from the rules; a player meets the feeling first. So choose the feeling first, then build what makes it.
- **Eight kinds of fun, instead of the word "fun":** sensation (it feels good), fantasy (make-believe), narrative (a story), challenge (obstacles), fellowship (other people), discovery (finding things), expression (making it yours), submission (a pastime to sink into). A game goes for a few, not all; it gives the shooter Quake challenge, sensation, competition and fantasy.
- **A fight needs a visible winner and a chance.** When a player can't see how to win, or feels they can't, interest drops.
- **When the leader keeps getting stronger, everybody else stops caring** (its example is Monopoly): help whoever is behind, or slow the leader.
- **Computer opponents should look dangerous and still let the player succeed.**

## Set beside our game (Claude's judgement)
| Kind | With us |
|---|---|
| Sensation, fantasy | our strongest: flying a paper plane through a giant classroom |
| Challenge | the core, and too steep at the start (below) |
| Expression | the Hangar and the skins, but most new players leave before they see it |
| Submission | what Alan meant by "they just passively play". We have little of it; the balloons in [the new break](../decisions/2026-12-26-the-break-in-your-hangar.md) are a first piece |
| Fellowship | teams, voice, friends; a new player is nearly always alone with bots |
| Discovery, narrative | the vents and hidden targets; no story, and none needed |

**Do new players feel they can win?** First matches started while no campaign ran, from the match records:
- Of 386 who left early, 280 (73%) had no takedown, and 191 (49%) had not hit anybody once. Many had hardly flown: of the 163 who flew at least a minute, 86 (53%) had no takedown.
- Of 190 who finished, 59 (31%) had no takedown. Half of the finishers won.
- This doesn't prove that a takedown keeps people: whoever leaves sooner has had less time to get one.

## What we can take from it
1. **A test for every idea:** which feeling is it for? A feature that serves none of sensation, fantasy, challenge or expression waits.
2. **The agreed list fits it:** help near walls, the hand that teaches and the easier aim all bring the first success closer.
3. **One gap:** the list for playing [without words](../decisions/2026-12-26-learnable-with-the-words-covered.md) has nothing for "am I winning?". In a free-for-all the strip at the top says it in writing ("120 pts 7th"); only first place gets a picture, a gold star. Claude's idea, Alan's yes the same day: a tiny ladder on that strip, your plane climbing it as you pass others, the star at its top. Nothing is put on the leading plane: Alan wants [no mark on the leader](../decisions/2026-12-15-players-interact-and-the-break.md).

Related: [player psychology research](PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md), [tutorial research](TUTORIAL-RESEARCH-2026-10-18.md). Back to [HOME](../HOME.md)
