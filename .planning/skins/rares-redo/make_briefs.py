"""Codex picture briefs for the four Rares' redo (Alan 2026-12-06: "painted by Codex"). One picture per brief.
    python make_briefs.py   -> brief-<job>.txt here"""
import pathlib

HERE = pathlib.Path(__file__).parent
NO_TOOLS = ("Use your image generation tool only. The picture you generate is collected by hand afterwards: do NOT run "
            "shell commands, do NOT use computer-use or screen-control tools, and do NOT try any other way to save or copy "
            "files. One generated picture is the whole job.\n\n")
SAFE = ("\n\nKeep it plain: no letters, numbers or words anywhere, no crosses with bent arms, no square spirals, no "
        "hooked or bent shapes in pairs, no paired lightning bolts, no swirls that all turn the same way round a middle.")
DONE = "\n\nWhen done, say in one line that the picture is generated."
SURFACE = ("Draw ONE square picture, 1024 x 1024, seen flat and straight down, evenly lit, filling the whole picture edge "
           "to edge with no border, no frame, no perspective and no shadows. It is printed on a paper plane in a Roblox "
           "game (teens and adults play), so it must look rich, hand-made and desirable, never like flat vector clip art. ")
SHEET = ("Draw ONE picture, 1536 x 1024, on a fully TRANSPARENT background (no paper, no ground, no shadows under the "
         "items). Each item alone and complete, with at least 60 pixels of empty transparent space around every item, "
         "nothing touching or overlapping. Same painted, hand-made look as described. ")

JOBS = {
    "tm-surface": SURFACE +
        "An old pirate treasure map, BUSY and HAND-DRAWN in brown and black ink with soft watercolour washes on aged "
        "parchment: tea stains, darker scorched patches, worn creases, faint ink grid lines. Fill the whole picture with "
        "detail at many sizes: several islands with wiggly hand-inked coastlines and hatching along the shores, little "
        "inked mountains and palm trees, a jungle patch, a small sailing ship, a sea serpent's humps in the water, a "
        "whale, rows of little wave marks, rocky reefs as dots, a tiny lighthouse, a cave mouth, rope-like borders round "
        "a couple of islands. Water a faded blue-green wash, land warm tan and olive. Detail spread evenly so no part is "
        "empty. Do NOT draw a compass, a red X, or any dotted route line (they are added separately)." + SAFE + DONE,
    "tm-pieces": SHEET +
        "Four items, in the same hand-inked, watercolour-on-parchment pirate map style, spread across the picture:\n"
        "1. A round compass rose seen straight on, about 420 px across: a ring of fine ink lines round the outside, eight "
        "straight points (four long dark brown points straight up, down, left and right, four shorter tan points on the "
        "diagonals), every point a plain straight-sided spike, perfectly symmetric, a small round middle. Its own aged "
        "parchment disc behind it.\n"
        "2. A compass needle alone, about 380 px long, standing straight up: a thin straight diamond needle, the top half "
        "painted red, the bottom half dark iron, a small round gold pin in the middle. Perfectly straight and symmetric.\n"
        "3. A big red X painted with two thick confident brush strokes crossing at the middle, about 300 px across, "
        "straight strokes with slightly rough dry-brush ends, deep red.\n"
        "4. A small glowing gold spark of light, about 180 px across: a soft round warm glow, brightest white-gold in the "
        "middle fading to orange at the edge, no rays." + SAFE + DONE,
    "chrome-surface": SURFACE +
        "Polished liquid CHROME, a true MIRROR finish like the bonnet of a show car or a chrome motorbike tank: almost "
        "black deep areas and sharp brilliant white highlights with crisp edges, and in the mirror you see a warped, "
        "stretched reflection of a bright INDOOR room (the light of tall windows bent into curving bands, long ceiling "
        "lights curved into arcs, dark blurred shapes of furniture), all flowing and bending like molten metal. Cool "
        "silver-blue greys. Along the edges of the brightest highlights only, a thin oily rainbow sheen (blue, violet, "
        "gold) like heat-tinted metal; everywhere else pure silver. No sky, no clouds, no horizon, no people." + SAFE + DONE,
    "chrome-flow": SURFACE +
        "The REFLECTION in a stretch of molten liquid chrome, as if a mirror were melting and flowing: long smooth "
        "curving bands of brilliant white light and deep black, stretched mostly up and down the picture and bending "
        "like ripples in liquid mercury, with the soft warped shapes of an indoor room's windows and ceiling lights "
        "pulled into the bands. Silver-grey midtones, crisp edges on the brightest bands. A very thin rainbow sheen "
        "(blue, violet, gold) only right along the edges of the brightest bands. No sky, no clouds, no horizon." + SAFE + DONE,
    "cherry-surface": SURFACE +
        "Cherry blossom branches painted in rich Japanese ink and watercolour on deep navy-blue night paper. Thick, "
        "gnarled, clearly visible dark brown-black BRANCHES cross the whole picture from many sides, splitting into "
        "many smaller twigs, with bark texture and highlights so they read from far away. Along the branches, RICH "
        "clusters of cherry blossoms: many five-petal flowers in several pinks from pale blush to deep rose, darker "
        "pink centres with tiny yellow stamens, half-open flowers and round buds, some flowers seen side-on, a few "
        "loose petals between. Blossoms are big and full, roughly a fifteenth of the picture across, crowded in clusters "
        "with navy sky showing between the branches. Soft glow round the pale blossoms. No moon, no birds." + SAFE + DONE,
    "cherry-petals": SHEET +
        "Fourteen single loose cherry blossom PETALS, each painted in soft watercolour, each about 120 to 170 px long, in "
        "different pinks from pale blush to deep rose with a slightly darker base and a small notch in the rounded tip, "
        "some curled, some flat, each turned a different way, laid out in a loose grid of rows across the picture." + SAFE + DONE,
    "graffiti-surface": SURFACE +
        "Real SPRAY-PAINT street art sprayed on a dark grey concrete wall, as if photographed flat: everything has the "
        "soft fuzzy misted edges of aerosol paint, fine speckled overspray haloes, colour fading where the can moved fast, "
        "and a few paint runs dripping down. Big bold sprayed shapes with no letters: fat swooshing arrows, sprayed "
        "five-point stars, bubbly cloud shapes with black sprayed outlines and white sprayed highlights, a sprayed crown, "
        "sprayed circles and dots, a stencil-sprayed paper plane, layered over each other in hot pink, electric cyan, "
        "sunny yellow, lime green, violet and orange. Busy, layered, cool, like a real hall-of-fame wall, with some bare "
        "concrete texture showing between." + SAFE + DONE,
    "graffiti-pieces": SHEET +
        "Eight items sprayed with real aerosol spray paint, all with soft fuzzy misted edges and speckled overspray, no "
        "hard vector edges:\n"
        "1-3. Three big sprayed BURSTS, each about 380 px across: a puff of thick sprayed colour with a soft misted halo "
        "and fine overspray speckles round it, a brighter middle where the paint is thickest, two or three short runs "
        "dripping down from its lower edge. One hot pink, one electric cyan, one sunny yellow.\n"
        "4-8. Five single vertical paint RUNS (drips), each about 40 px wide and 200 to 320 px long, running straight "
        "down from a small sprayed blot at the top to a round drop at the bottom, in hot pink, cyan, yellow, lime green "
        "and violet." + SAFE + DONE,
}

# Round 2 (after the reviewer, 2026-12-06): Chrome with colour and a non-mirrored flow, Graffiti sprayed only (no paper
# plane, no glossy bubbles), Cherry with a branch network on dusk blue.
JOBS.update({
    'chrome-surface-2': "Draw ONE square picture, 1024 x 1024, seen flat and straight down, evenly lit, filling the whole picture edge to edge with no border, no frame, no perspective and no shadows. It is printed on a paper plane in a Roblox game (teens and adults play), so it must look rich, hand-made and desirable, never like flat vector clip art. Polished liquid CHROME, a true MIRROR finish like a chrome show-car bumper: deep near-black areas and brilliant white highlights with crisp edges, flowing and bending like molten metal, reflecting a warped bright INDOOR room (window light bent into curving bands, ceiling lights curved into arcs). Clear WARPED COLOUR in the metal, like heat-tinted or oil-slicked chrome: rich deep blue, violet, magenta and gold tints pooling in the curves and shadows and running along the bends, about a third of the picture tinted, the rest pure silver; the colours follow the metal's curves, never in straight rainbow stripes or pastel bands. No sky, no clouds, no horizon, no people.\n\nKeep it plain: no letters, numbers or words anywhere, no crosses with bent arms, no square spirals, no hooked or bent shapes in pairs, no paired lightning bolts, no swirls that all turn the same way round a middle.\n\nWhen done, say in one line that the picture is generated.",
    'chrome-flow-2': 'Draw ONE square picture, 1024 x 1024, seen flat and straight down, evenly lit, filling the whole picture edge to edge with no border, no frame, no perspective and no shadows. It is printed on a paper plane in a Roblox game (teens and adults play), so it must look rich, hand-made and desirable, never like flat vector clip art. Seamless texture that repeats top to bottom: the REFLECTION in flowing molten chrome, long smooth curving ribbons of brilliant white light and deep black running mostly up and down, bending like ripples in liquid mercury, no window grids or recognisable objects, with deep blue, violet and gold heat-tint colour pooling along some of the bends. Crisp edges on the brightest ribbons. No sky, no clouds, no horizon.\n\nKeep it plain: no letters, numbers or words anywhere, no crosses with bent arms, no square spirals, no hooked or bent shapes in pairs, no paired lightning bolts, no swirls that all turn the same way round a middle.\n\nWhen done, say in one line that the picture is generated.',
    'graffiti-surface-2': 'Draw ONE square picture, 1024 x 1024, seen flat and straight down, evenly lit, filling the whole picture edge to edge with no border, no frame, no perspective and no shadows. It is printed on a paper plane in a Roblox game (teens and adults play), so it must look rich, hand-made and desirable, never like flat vector clip art. Real SPRAY-PAINT street art sprayed straight onto a dark grey concrete wall, everything made only with aerosol cans: soft fuzzy misted edges everywhere, fine speckled overspray haloes, colour fading where the can moved fast, thin sprayed outlines, paint runs dripping down. Big bold freehand sprayed swooshes and arcs, fat sprayed arrows, sprayed five-point stars, sprayed rings and dots, sprayed spiky burst shapes and flame-like flicks, layered over each other in hot pink, electric cyan, sunny yellow, lime green, violet and orange, with mist fading between colours. No letters, no paper planes, no characters, no glossy cartoon highlights or bubbles: flat sprayed paint only. Busy and layered like a real hall-of-fame wall, bare concrete showing in places.\n\nKeep it plain: no letters, numbers or words anywhere, no crosses with bent arms, no square spirals, no hooked or bent shapes in pairs, no paired lightning bolts, no swirls that all turn the same way round a middle.\n\nWhen done, say in one line that the picture is generated.',
    'cherry-surface-2': 'Draw ONE square picture, 1024 x 1024, seen flat and straight down, evenly lit, filling the whole picture edge to edge with no border, no frame, no perspective and no shadows. It is printed on a paper plane in a Roblox game (teens and adults play), so it must look rich, hand-made and desirable, never like flat vector clip art. Cherry blossom branches painted in rich Japanese ink and watercolour on deep twilight-blue paper (a medium blue-violet dusk, not black). A NETWORK of dark brown-black branches covers the whole picture evenly: many medium and thin branches crossing and forking every way, so that every part of the picture shows some branch, with bark texture and light edges. Along all of them, rich clusters of cherry blossoms: five-petal flowers in many pinks from pale blush to deep rose, darker centres with yellow stamens, buds, side-on flowers; flowers about a twentieth of the picture across, crowded in clusters with blue showing between. A soft glow round the pale blossoms. No moon, no birds.\n\nKeep it plain: no letters, numbers or words anywhere, no crosses with bent arms, no square spirals, no hooked or bent shapes in pairs, no paired lightning bolts, no swirls that all turn the same way round a middle.\n\nWhen done, say in one line that the picture is generated.',
})
# Round 3: the outlined stars read close to a pentagram (reviewer): no stars at all, colours evenly spread.
JOBS['graffiti-surface-3'] = JOBS['graffiti-surface-2'].replace('sprayed five-point stars, ', '').replace('No letters, no paper planes,', 'No stars of any kind, no letters, no paper planes,').replace('in hot pink, electric cyan, sunny yellow, lime green, violet and orange,', 'in hot pink, electric cyan, sunny yellow, lime green, violet and orange in roughly equal amounts, spread evenly so no colour takes over a region,')

# Round 4, the third try (Alan 2026-12-06 on the painted redo: "now there is too much detail"): the same ideas with a few
# big shapes that read from the chase camera. Each job gets the turned-down picture attached (-i) as what to simplify.
SIMPLER = ("\n\nThe attached picture was turned down as far too busy: at the size it is seen in the game, small details "
           "turn to noise. Keep its painted look and colours, but use only a FEW BIG shapes with plenty of plain space "
           "between them. ")
JOBS.update({
    "tm-surface-4": NO_TOOLS + SURFACE + SIMPLER +
        "An old pirate treasure map, hand-inked in brown with soft watercolour washes on aged tan parchment, a few soft "
        "tea stains. Only THREE big islands, each roughly a third of the picture across, with bold confident brown "
        "coastlines and a soft green-and-tan wash inside; at most two big inked mountains or palm trees on each. One "
        "island sits in the lower right quarter, its middle about three quarters across and two thirds down. The sea is "
        "a plain faded blue-green wash with a handful of big inked wave marks. No ships, creatures, buildings, reefs, "
        "grid lines or tiny details. Do NOT draw a compass, a red X or any dotted route line (they are added "
        "separately)." + SAFE + DONE,
    "chrome-surface-4": NO_TOOLS + SURFACE + SIMPLER +
        "Polished liquid CHROME, a true mirror like a chrome show-car bumper. Only three or four broad, slow S-curves "
        "cross the picture: wide smooth bands of brilliant white highlight and deep near-black, joined by long clean "
        "silver-grey gradients, crisp edges only on the brightest highlights. A little warped colour: one soft "
        "violet-blue tint pooled in one bend and one warm gold tint in another, nothing more. No small ripples, no "
        "window grids, no busy folds. No sky, no clouds, no horizon." + SAFE + DONE,
    "chrome-flow-4": NO_TOOLS + SURFACE + SIMPLER +
        "Seamless texture that repeats top to bottom: the reflection in flowing liquid chrome, just two or three long "
        "smooth ribbons of brilliant white light and deep black running up and down the picture, bending gently, wide "
        "silver-grey between them, a faint violet-blue tint along one ribbon. No small ripples, no grids, no objects. "
        "No sky, no clouds, no horizon." + SAFE + DONE,
    "cherry-surface-4": NO_TOOLS + SURFACE + SIMPLER +
        "Cherry blossoms in Japanese ink and watercolour on plain twilight-blue paper (a medium blue-violet dusk). Two or "
        "three thick dark brown-black branches cross the picture in long gentle curves, each clearly visible (about a "
        "twenty-fifth of the picture thick), with only a few short side twigs. Along them about twelve to fifteen BIG "
        "cherry blossoms, each about a seventh of the picture across: five round petals in clear pinks from pale blush "
        "to deep rose, a darker pink middle with yellow stamens, in small groups of two or three, plus a few round "
        "buds. Plenty of plain blue paper between. No small flowers, no crowds of tiny petals." + SAFE + DONE,
})

# Graffiti, third try (Alan 2026-12-06): "Fly", "Fight", "Paper" sprayed on letter by letter. Letters are allowed for
# this skin only; every other safety rule stays.
SAFE_WORDS = SAFE.replace("no letters, numbers or words anywhere, ", "no numbers, no other words or letters than asked, ")
JOBS.update({
    "graffiti-letters": NO_TOOLS + SHEET.replace("at least 60 pixels", "at least 90 pixels") +
        "Thirteen separate graffiti LETTERS, real aerosol spray paint, in three rows that spell three words, left to "
        "right:\nRow 1: F l y (\"Fly\", hot pink)\nRow 2: F i g h t (\"Fight\", electric cyan)\nRow 3: P a p e r "
        "(\"Paper\", sunny yellow)\nCapital first letter, the rest lower case, exactly as written. Chunky, rounded, "
        "easy-to-read bubble letters, all the same height (capitals and tall letters about 230 px), each upright and "
        "complete on its own: a thick black sprayed outline, the letter filled with its word's colour, one white "
        "sprayed shine streak, soft misty overspray at the edges with fine speckles, and on a few letters one short "
        "paint drip running down. Each letter stands alone with at least 90 px of empty transparent space round it; the "
        "dot of the i sits close above it (within 25 px). No background, no wall, no other marks." + SAFE_WORDS + DONE,
    # Alan on the bubble letters: "those words dont look like graffiti they look like balloons".
    "graffiti-letters-2": NO_TOOLS + SHEET.replace("at least 60 pixels", "at least 90 pixels") +
        "\n\nThe attached letters were turned down: \"they look like balloons\" (puffy, glossy, cartoon shine). Paint "
        "the same thirteen letters as real STREET GRAFFITI instead, like a piece sprayed on a wall by a graffiti "
        "writer, in three rows that spell three words, left to right:\nRow 1: F l y (\"Fly\", hot pink)\nRow 2: F i g h t "
        "(\"Fight\", electric cyan)\nRow 3: P a p e r (\"Paper\", sunny yellow)\nCapital first letter, the rest lower "
        "case, exactly as written. Classic graffiti block letters: bold, slightly slanted, with sharp angled corners and "
        "a little flair on the ends of strokes, but still easy to read. Sprayed fill that fades from its word's colour "
        "to a lighter tint, a thick hand-sprayed black outline with uneven edges, a short offset 3D block shadow in "
        "dark purple on the lower right, sprayed white highlight dashes along one edge, soft misty overspray and fine "
        "speckles round the outline, and two or three paint drips running down from the bottoms of some letters. Flat "
        "sprayed paint only: no gloss, no shine blobs, no puffy or inflated look, no stars. All letters the same height "
        "(capitals and tall letters about 230 px), each upright and complete on its own, with at least 90 px of empty "
        "transparent space round it; the dot of the i sits close above it (within 25 px). No background, no wall, no "
        "other marks." + SAFE_WORDS + DONE,
    "graffiti-wall": NO_TOOLS + SURFACE + SIMPLER +
        "A plain dark grey concrete wall seen flat, with gentle concrete texture, a few hairline cracks and a little "
        "grime. Only three or four BIG, very soft, faded clouds of old spray paint (hot pink, electric cyan, sunny "
        "yellow), each about a third of the picture across, half buffed away, misty edges, sitting low against the "
        "grey. Mostly bare concrete. No shapes, no lines, no drips, no tags, no letters." + SAFE + DONE,
})

# Chrome, round 5 (Alan 2026-12-06): "too much gold purple and pink when its mostly supposed to be a mirror and those
# colors are light reflections also it looks too much like water so when it was applied to the plane it created a
# horrible mash up". Neutral mirror, hard edges, colour only as thin glints; nothing liquid.
JOBS["chrome-surface-5"] = (NO_TOOLS + SURFACE +
    "\n\nThe attached picture was turned down: too much blue, gold and violet, and its wavy shapes look like water. "
    "This one is a plain polished CHROME MIRROR, like the side of a chrome toaster or a chrome car bumper reflecting a "
    "room: neutral silver and grey only. A few long, crisp, hard-edged reflections of ceiling light strips crossing the "
    "picture in straight or very gently bent lines, a couple of broad dark reflected areas, smooth clean grey gradients "
    "between, sharp mirror edges everywhere. Colour ONLY as a very thin rainbow fringe right at the edge of the two "
    "brightest highlights, nothing more. NOT liquid, NOT wavy, NOT rippled, no water, no swirls, no pools of colour. "
    "No sky, no clouds, no horizon." + SAFE + DONE)

# Cherry, round 5: round 4 (attached) went too empty: the branches hug the top and bottom edges and the middle, where
# most of the plane is, is bare blue.
JOBS["cherry-surface-5"] = JOBS["cherry-surface-4"].replace(SIMPLER, (
    "\n\nThe attached picture is close but too EMPTY: its branches hug the top and bottom edges and the big middle is "
    "bare blue. Keep its look, its big blossoms and its calm, but spread it evenly: ")).replace(
    "Two or three thick dark brown-black branches cross the picture in long gentle curves",
    "Three thick dark brown-black branches cross the whole picture diagonally in long gentle curves, one of them "
    "through the middle,").replace(
    "in small groups of two or three, plus a few round buds.",
    "in small groups of two or three: one group in each quarter of the picture and one near the middle, so no area "
    "wider than a quarter of the picture is without a blossom; plus a few round buds.")

# Chrome, round 6: round 5 (attached) is neutral and calm but its middle is one soft light band, so on the plane the top
# reads as flat grey plastic, not a mirror.
JOBS["chrome-surface-6"] = (NO_TOOLS + SURFACE +
    "\n\nThe attached picture is the right idea (a neutral chrome mirror, straight reflections, no water look) but on the "
    "plane it reads as flat grey plastic: too little contrast, and its middle is one soft light band. Paint it again "
    "with strong MIRROR CONTRAST across the WHOLE picture: about six crisp, hard-edged reflections of long ceiling light "
    "strips crossing it diagonally, of different widths, brilliant white with a sharp edge on one side and a quick fall "
    "into deep near-black on the other; between them dark reflected areas (almost black to dark grey) and short clean "
    "silver gradients, roughly as much dark as bright, evenly spread so every part of the picture shows bright against "
    "dark. Neutral silver only; colour ONLY as a very thin rainbow fringe on the edge of two or three of the brightest "
    "strips. Straight or very gently bent lines; NOT liquid, NOT wavy, no water, no swirls, no pools of colour. No sky, "
    "no clouds, no horizon." + SAFE + DONE)

# Graffiti's wall, again (Alan 2026-12-06, once the fitted words were OK: "now you just need the actual layer underneath
# the words, the actual like graffiti"). Real sprayed art, but calmer and darker than the words sprayed over it.
JOBS["graffiti-wall-art"] = (NO_TOOLS + SURFACE +
    "\n\nThe attached letters get sprayed over this picture in the game, in bright hot pink, cyan and yellow, so this "
    "picture is the WALL UNDER them: it must look like a real graffiti wall, yet stay calmer and darker than those "
    "letters so they always stand out. Real aerosol spray paint on dark grey concrete: big overlapping sprayed shapes "
    "with soft misty edges, speckled overspray and a few paint runs: fat swooshes and arcs, sprayed rings and dots, "
    "bubbly cloud shapes with thin sprayed outlines, zigzags, arrows, drips. Only about ten to fourteen BIG shapes, each "
    "a fifth to a third of the picture across, spread evenly, with bare concrete showing between them over about a "
    "third of the picture. Colours a step DEEPER and duller than the letters: violet, deep blue, teal, dark orange, "
    "magenta-purple, olive green, with only small touches of bright colour. Flat sprayed paint, no gloss. No letters, "
    "no words, no tags or scribbles that look like writing, no stars of any kind, no faces or characters."
    + SAFE + DONE)

# The wall's safety fix (2026-12-06, before any upload): on the flat picture Roblox's reviewers see, the two overlapping
# orange discs could be read as a rude pair and the arrow pointed straight into the ring. Same painting, those two changed.
JOBS["graffiti-wall-art-2"] = (NO_TOOLS +
    "The attached picture is a painting of a spray-painted graffiti wall, 1024 x 1024, printed on a paper plane in a "
    "Roblox game. Repaint the SAME picture: same size, same dark grey concrete, same sprayed look, same colours, and "
    "every shape kept where it is, with exactly TWO changes.\n\n"
    "1. The two overlapping round orange discs on the left become ONE long orange sprayed swoosh: a single fat "
    "brush-like stroke, about three times as long as it is wide, slanting gently, with soft misty edges and two or "
    "three paint runs. It must not be round and there must be only one of it: no pair of round shapes anywhere.\n\n"
    "2. Remove the yellow arrow completely. In its place leave bare dark concrete with a little olive-yellow "
    "overspray mist and specks. Nothing points at the teal ring and nothing enters it. No arrows anywhere.\n\n"
    "Everything else stays as in the attached picture: the violet zigzag strokes top left, the blue slash, the teal "
    "ring, the teal zigzag, the magenta cloud shapes with their thin outlines, the small dots, the drips. Flat sprayed "
    "paint, no gloss, calmer and darker than bright letters sprayed over it later. No letters, no words, no tags, no "
    "stars, no faces, no hearts, no body-like shapes."
    + SAFE + DONE)

# The wall, third time (Alan 2026-12-06 on the video: "the paint isn't very bright. It looks more like a concrete skin
# than it does a graffiti skin ... There's too much focus on the concrete"). Paint covers the wall; two looks to pick from.
BRIGHT = (NO_TOOLS + SURFACE +
    "\n\nThe attached letters get sprayed over this picture in the game, in hot pink, cyan and yellow with dark "
    "outlines. This picture is the GRAFFITI WALL under them, and it must look like graffiti, NOT like concrete: spray "
    "paint covers the whole wall edge to edge, layer over layer, in BRIGHT, saturated aerosol colours. Bare grey "
    "concrete shows on less than a tenth of the picture, only as small gaps and specks between colours; no large grey "
    "or black areas anywhere. Colours: strong orange, red, lime green, violet, royal blue and turquoise green, with "
    "white highlights. Do NOT use hot pink, cyan or pure yellow for any big area (those are the letters' colours and "
    "the letters must stand out). Only about ten to fourteen BIG shapes, each a fifth to a third of the picture "
    "across, spread evenly, so it reads from far away; each colour area is fairly even inside so letters sprayed on "
    "top stay easy to read. Real spray paint: soft misty edges where colours meet, speckled overspray, paint runs "
    "and drips. Flat paint, no gloss. ")
RULES = (" No letters, no numbers, no words, no tags or scribbles that look like writing, no stars, no hearts, no "
         "faces or characters, no body-like shapes, no pair of round shapes side by side, no rings, and nothing "
         "pointing into a hole.")
JOBS["graffiti-wall-bright-a"] = (BRIGHT +
    "Style: an OUTLINED graffiti piece without letters. Fat abstract shapes (chunky blocks with sharp corners, bent "
    "bars, wedges, big drips, splats, two or three single arrows that point off the picture, a crown) each filled "
    "with a bright colour "
    "fade, each with a thick black sprayed outline, a white shine line along one edge and an offset drop shadow, "
    "packed together and overlapping like a real hall-of-fame wall." + RULES + SAFE + DONE)
JOBS["graffiti-wall-bright-b"] = (BRIGHT +
    "Style: a COLOUR-BURST wall with no outlines. Broad sprayed swooshes, fat diagonal bands, zigzags and soft clouds "
    "of colour that fade into each other where they overlap, with splatter bursts, lines of dots and long paint "
    "runs over them. No black outlines; the brightness comes from colour laid on colour." + RULES + SAFE + DONE)

# Wall A picked (Alan 2026-12-06: "wall a is better"). Its safety fix before upload: two teal stair-step shapes could be
# read as a pair of bolts on the flat picture; one becomes a straight bar.
JOBS["graffiti-wall-bright-a2"] = (NO_TOOLS +
    "The attached picture is a painting of a bright spray-painted graffiti wall, printed on a paper plane in a Roblox "
    "game. Repaint the SAME picture: same size, same colours, same thick black sprayed outlines, shine lines, drop "
    "shadows, drips and speckle, every shape kept exactly where it is, with exactly ONE change.\n\n"
    "There are two turquoise-green stair-step shapes. Keep the upper-left one as it is. The OTHER one, in the lower "
    "centre-right (below the red dripping shape, running from the middle of the picture towards the right edge), "
    "becomes a straight, fat, slightly tilted bar with one blunt end and one rounded end: no steps, no zigzag, no "
    "bends, no arrowhead. Same turquoise-green colour fade, black outline, white shine line and drop shadow as "
    "before, filling about the same area.\n\n"
    "Everything else stays as in the attached picture. No letters, no numbers, no words, no stars, no hearts, no "
    "faces, no rings, no pair of round shapes, no two matching zigzag or stair-step shapes anywhere."
    + SAFE + DONE)

if __name__ == "__main__":
    for job, text in JOBS.items():
        (HERE / f"brief-{job}.txt").write_text(text, encoding="utf-8")
    print(len(JOBS), "briefs")
