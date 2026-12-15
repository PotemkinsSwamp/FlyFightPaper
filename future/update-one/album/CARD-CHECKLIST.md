# Pilot card checklist

**Run this for every card, including starter, achievement, event and Flight Pass cards.** A card is ready when both the mini profile and the public banner work. A banner alone is incomplete.

## Before making art

- [ ] Choose one unique lowercase key, display name and unlock source. Plan for the empty stamp and title slots.
- [ ] Brief one continuous, full-height illustration. Draw at 1520 x 864 or higher in the same proportions. Extend the actual scene to all four sides. Keep the paper grain, sky, road, stitches or notebook lines consistent from top to bottom.
- [ ] Reserve the upper left for the portrait and clip. Keep the upper right quiet behind the name, badge and rank. Leave room for the tack. These are separate game layers.
- [ ] Put the recognizable feature on the lower left. Leave the lower middle clear for a long title and the lower right clear for the largest stamp. At 760 x 432, the bottom 160 pixels must still identify the design.
- [ ] Never bake a portrait, name, badge, title or stamp into the artwork. Never fill a missing area with a tinted plate or stretched strip. Never stretch torn paper or use a nine-slice edge to change its proportions.

## Pack both views

- [ ] Save the tall source and its frame with the editable art. Name the tall PNG after the key. Make the narrow frame 1520 x 380 or a matching multiple. At 760 x 190 its transparent opening should sit within x 38 to 722 and y 24 to 168, with a few pixels of paper overlapping the scene on all four sides.
- [ ] Serve the repository locally and open [CardSheets.html](CardSheets.html). Use Pack card with the two PNGs. It uses the same scene for both windows. Inspect the preview, then click it to save in the album's worlds folder. The original 17 retrofits are below the packer.
- [ ] Check the exported RGBA sheet at native resolution. It is 760 x 630. The mini uses the top 432 rows. Leave eight rows clear, then the framed public view occupies rows 440 through 629. Preserve the transparent torn outer edge.
- [ ] Register one card row in [PilotCollection](../PilotCollection.luau). Its third value is the illustration's right edge in the 380-unit ID, with 149 as the maximum. Wire ownership and the source hint. Update catalogue checks for changes to starter counts.
- [ ] From the vault checkout run `python -B future/update-one/flight_album.py`. Fix any missing file, cutout, coverage, key or inset error before installing. Both the builder and [cache installer](../album_cache.ps1) run this check.

## Check in ThreeMaps FlightTest

- [ ] Use the existing local place only. Inspect the main menu and My Profile at desktop and phone size. Inspect the top, edges and original crop boundary at full resolution. Reject visible joins, repeated motifs, cut subjects, blurry edges, or rules that stop behind the name.
- [ ] In Dev > Account use everything unlocked. Try the new card with every stamp, no stamp, no title, an achievement title and the wide milestone tickets. Test short and wide 20-character names and a high Prestige badge.
- [ ] Check the album thumbnail, public preview, fold cam and podium. Inspect overlaps and contrast in color and greyscale. Cropping must preserve the subject and border.
- [ ] Use the level account to verify the locked preview, how to earn it, and rejection of a locked equip. Switch accounts both ways and verify the original selection and progress return.
- [ ] Run [AlbumChecks](../AlbumChecks.luau) and [PassChecks](../PassChecks.luau) on the local Play server. Confirm changing any one slot leaves the other two alone. Record the result and show both views to Alan before release.
