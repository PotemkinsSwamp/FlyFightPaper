# Pilot card checklist

**Required for every new or revised card, including starter, achievement, event and Flight Pass cards.** Deliver one full mini profile, a framed public crop and a three-color palette. See [Alan's choice of B](../../../docs/decisions/2026-12-15-whole-profile.md).

## Before making art

- [ ] Choose a unique lowercase key, display name and unlock source. Plan for empty stamp and title slots.
- [ ] Design a single continuous background from the tack to the torn edge below Wins and Matches. Start at 1520 x 2036 or a larger exact multiple of 760 x 1018. Keep the original editable layers. Carry the paper grain, pattern and illustration through the whole height. No blue base, tinted extension, stretched strip or nine-slice torn paper.
- [ ] At export scale the top 760 x 432 is the identity area. Reserve the upper left for the photo and clip, the upper right for the name, badge and rank. Put the identifying detail on the lower left of that area. Keep the title and largest stamp clear. Check that the subject survives the public crop at approximately y 272 to 432. Keep the feature whole on the tall view, including any overlap into the lower scene.
- [ ] Keep the lower scene quiet behind XP and the four stat slips. Show its character in the exposed margins and gaps. Inspect the transition at y 432. Continue rules, stitching and scenery past it. Do not bake the player's information, portrait, title, stamp, icons or stats into the image.
- [ ] Choose three distinct six-digit hex colors for **ink**, **paper** and **accent**. Keep the ink dark on the cream name cutout and both tinted papers. Aim for at least 4.5 to 1 contrast for small text. The accent colors the crayon XP fill and lightly tints the level paper. Check empty, partial and full XP. Leave original icon, rank, title and stamp colors intact.

## Pack both views

- [ ] Name the tall source after the key. Design a separate 1520 x 380 frame or matching multiple. At 760 x 190 its transparent opening should sit within x 38 to 722 and y 24 to 168, overlapping the artwork slightly on all four sides.
- [ ] Serve the checkout locally and open [CardSheets.html](CardSheets.html). Use Pack card with both PNGs. Click each result to save the tall 760 x 1018 RGBA PNG in `worlds` and the framed 760 x 190 PNG in `banners`. Use the same filename in each. Keep them separate to stay within Studio's 1024 pixel limit. The original designs and neutral Crayons sheet have their own export below the packer.
- [ ] In [PilotCollection](../PilotCollection.luau) use one row per design, such as `card("plush","Cursed Plush",110,"3B1746","F6DFFF","EC549D")`. The third value reserves the illustration width in 380-unit coordinates, up to 149. Then enter ink, paper and accent in that order. Wire ownership and source hint. Update catalogue checks for changed starter counts.
- [ ] Run `python -B future/update-one/flight_album.py` from the vault checkout. Fix missing files, palette, contrast, coverage, wrong sizes and catalogue errors before installing. Both the builder and [cache installer](../album_cache.ps1) run this check.

## Check in ThreeMaps FlightTest

- [ ] Use the existing local place only. Inspect the main menu and My Profile at desktop and phone size. Inspect the top, edges and original crop boundary at full resolution. Reject visible joins, repeated motifs, cut subjects, blurry edges, or rules that stop behind the name.
- [ ] In Dev > Account use everything unlocked. Try the new card with every stamp, no stamp, no title, an achievement title and the wide milestone tickets. Test short and wide 20-character names and a high Prestige badge.
- [ ] Check the album thumbnail, public preview, fold cam and podium. Inspect overlaps and contrast in color and greyscale. Cropping must preserve the subject and border.
- [ ] Use the level account to verify the locked preview, how to earn it, and rejection of a locked equip. Switch accounts both ways and verify the original selection and progress return.
- [ ] Run [AlbumChecks](../AlbumChecks.luau) and [PassChecks](../PassChecks.luau) on the local Play server. Confirm changing any one slot leaves the other two alone. Record the result and show both views to Alan before release.
