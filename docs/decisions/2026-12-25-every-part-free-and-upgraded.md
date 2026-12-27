# Every plane part free, weak at first, and upgraded

Alan, 2026-12-25, talking it through. **Agreed; being built in FFP Test.**

**His words, decided:**
- Every plane part is free from the start but weak; parts are upgraded and their stats grow, ending slightly above
  today's, possibly in different ways. The point: more kinds of plane from the first day.
- Bots stay on the weaker, un-upgraded parts.
- A part must obviously change as it levels, also under Common and Rare skins. No gold star sticker.
- What changes is the part's **condition**, not its material: some parts already are a set material (a Cardboard
  Gunship cannot start as newspaper).
- The look may not cost a single frame on old devices.

**Offered, he called it a good plan, numbers still open:** one free upgrade each level, more for Paper (overruled below), the level caps
how far a part goes; each upgrade is Stronger (more of its strength) or Steadier (less of its weakness); a new plane
flies about like today's starter; a full plane at most about 15% better; guns and boosters keep unlocking by level;
upgrades never sold for Robux; parts already bought arrive fully upgraded (replaced 2026-12-27: they are [paid back](2026-12-27-old-buyers-are-paid-back.md) instead).

**How the look can be free (tried in Studio's editor, 2026-12-25):** the part's own mesh is swapped for a bent copy with
its shadows painted into the mesh (vertex colours, which do show through a skin's picture). Same number of pieces, no
new picture, no layer on top. The five steps tried: Crumpled, Wrinkled, Creased, Crisp (today's part), Mint
([picture](../../.planning/part-materials/in-studio-1.png)). A see-through layer over each part was dropped: a phone
would paint every part twice. Tape was dropped: a skin's picture would colour it, so it needs an extra piece.
Alan then: "The crumpled is a little too strong. It shouldn't be ugly." So worn, never broken: the wrinkles stay on the surface,
and the outline (nose, wingtips, edges) stays straight ([softer version](../../.planning/part-materials/crumpled-softer.png)).
He said the softer version is fine, with four steps, so three upgrades a part: Crumpled, Creased, Crisp, Mint (Wrinkled dropped: too close to
Crumpled on a skin).
Triangles for a starter plane with a skin: 730 today, 1,984 crumpled, 792 mint. Not measured yet: a real old phone.

**The screens (Alan, 2026-12-25, still words only):** the six presets stay and use your parts in the condition they are in (his yes);
upgrades can also be made during a match ("I think they should be able to"); there is a way to take upgrades back and choose again
("there should be a respite", read as respec; what it costs is open). His idea for the shop: fitted to the player, selling early
upgrades or upgrade tokens (which one, and prices, open). On Steam money may not buy strength
([ruling](2026-12-19-steam-sells-looks-boosts-and-paper-only.md)); Roblox sells parts early today.

**Tokens and taking upgrades back (Alan, 2026-12-25):** upgrade tokens it is, and a bought token skips the level limit ("not that much powerful").
Upgrades are not permanent: a prestige resets them, "so they shouldn't be expensive". Taking upgrades back needs a better
name than respec; the first one is free, after that it costs Paper, more each time, or 100 Robux, always the same. Token
prices, the Paper steps and the name are still open. Compare: Blox Fruits sells its stat reset for 75 Robux. To keep:
players who bought a part were told it is theirs [forever](2026-12-05-hangar-buy-row-and-skip-level-price.md).

**Tokens come from levels or Robux only (Alan, 2026-12-25):** "You should not be able to buy tokens with paper", and one token costs
49 Robux (he first said at least 80, then: one token is only one upgrade on one part, so "kind of cheap").
No cheap whole-plane pack: one upgrade should feel like not much, but a whole plane "should be expensive" added up (12 x 49 = 588). His edge case: with level limits, bought tokens carry a part past the limit and the next earned one then
goes further ahead for free. So (his yes): no level limits, one kind of token, any part at any level, every upgrade about equally
strong. Three upgrades a part, so 3 tokens a Mint part, 12 a Mint plane, 72 for all 24 parts; 49 come free by level 50.

**Where it gets built (Alan, 2026-12-25):** all of this work is done in FFP Test, never straight in the public game.

**Concept pictures (2026-12-25, waiting on his word):** [Customize](../../.planning/upgrade-screens/1-customize.jpg),
[shop](../../.planning/upgrade-screens/2-shop.jpg), [level-up](../../.planning/upgrade-screens/3-level-up.jpg). Their numbers are examples, and
their wrinkles are drawn stronger than the softer version he said is fine; the game follows the softer one.

**The full plan with every number:** [part upgrades](../plan/PART-UPGRADES-PLAN.md), his yes the same day: "lets go with your plan we will go with
whatever choice that prioritizes fps". So the look is bent copies of the parts, tried on one plane and a slow phone before the rest.

**The lessons show it (Alan, 2026-12-26):** "the tutorial also needs to be updated to also show them upgrading and how it works", and the Crash Course "should do a
brief, very brief explanation and maybe showing something". His yes to: three steps in the Hangar Tour, one in the Crash Course, with a practice token that is
not the player's own. How it works: [tutorial](../systems/tutorial.md).

## Upgrades cost Paper; tokens are rare (Alan, 2026-12-26)
On finding 12 tokens at level 12: "you should definitely not get a token for every single level. It should cost paper to upgrade your plane. Tokens are something you
buy for Robux that lets you not use paper. And they're rewards." And: "the tokens skip the paper and the level. But they're only given for rewards for when you level, and
very sparingly ... Like 5 of them are given. Or you buy them with Robux." Conditions may be locked behind levels (his idea). This replaces "one token a level", "no level
limits" and "tokens are the only way to upgrade" above; tokens still can't be bought with Paper. The edge case he found (a bought token, then an earned one
that carries further) is accepted: every token skips the level the same way.

## Several upgrades before the condition changes (Alan, 2026-12-26)
"i think there should be multiple upgrades until you move durability levels." Yes to: three small upgrades a condition at 200, 400 and 600 Paper, one token filling the whole bar.

## Mint without dark lines, and fewer triangles (Alan, 2026-12-26)
On the picture of the other 20 parts: "they all look good. I just don't like on the mint condition ... there's just a really dark line on the nose and on the fins", and "the toilet roll gunship has way too many triangles". Mint is now shown by shape only, never a drawn line. The aim behind it: "ultimately we want this game to run at 60 frames on a device with a really old processor and 4 gigabytes of RAM", so every model gets looked at for triangles that can go ([what was found](../systems/performance.md)).
