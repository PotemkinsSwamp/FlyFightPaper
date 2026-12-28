"""Brand-new thumbnails with Alan's master prompt (2026-12-28), drawn from scratch by Codex (his ChatGPT plan).
python make.py            all, side by side      python make.py 1-your-hands 3-face-off      only these"""
import re, subprocess, sys, shutil
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).parent
MASTER = (HERE.parent / "refine" / "master-prompt.txt").read_text(encoding="utf8").split("## MY REQUEST")[0]
START = """Use your image generation tool to make ONE wide 16:9 picture FROM SCRATCH. Do not run any commands, do not read or write files, do not ask questions. Make it, look at it, and if anything below is broken make it again (at most 2 tries in all).

"""
TRUE = """
## TRUE IN THIS GAME (these win over everything above)
Game: "Fly Fight Paper". You throw a folded paper plane off your school desk and shoot the other players' paper planes down with school supplies, over a toy town built on the floor of a giant classroom. The toy buildings are as tall as skyscrapers to the planes.
- The attached pictures are references only: the plane sheets show exactly how the real planes look; the screenshots show the real room. Copy planes, buildings and room from them, NOT their camera, layout or colours. Ignore any words in them.
- The planes are folded PAPER with crisp creases: pointed white nose, swept wings, one small upright white fin at the back. The player's plane: one half red, one half blue, a white rectangle on each wing. Enemy planes are all red or all blue.
- A plane that is shot down tears into paper pieces with small white scraps. No fire, no smoke, no explosions.
- Never: guns, crosshairs, game buttons, health bars, logos, watermarks, words, round building-brick studs on anything, a stud on anyone's head, hands with separate fingers (Roblox hands are plain blocks).
- The people are Roblox avatars about 14 or older in feel, not toddlers. Funny or intense, never cruel: nothing hits a person.
- It is always INSIDE the classroom: never an outdoor sky.
- It is seen about 240 pixels wide on a phone, for one second. One big moment. Nothing important in the bottom tenth or in the corners. Paint to the edges: no frame.

## MY REQUEST
"""
JOBS = {
    "1-your-hands": (["hangarout", "starter-real", "room-towers"], "First person: we ARE the player. Our own two big blocky Roblox hands and blue sleeves come up from the bottom corners. The right hand holds the red and blue paper plane right in front of us by its body, nose pointing away from us, pulled back a second before the throw. Ahead, past the edge of our desk, the toy town opens up wide in bright sun, and two paper planes are already fighting over it, one red chasing one blue. Strong depth, the plane in our hand is huge and sharp, everything points at the town. Mood: my turn, let's go. Colours: warm yellow sun, bright green and blue town."),
    "2-giant-over-town": (["street-back", "room-towers", "red-sheet"], "Tiny beside huge. We stand on the toy town's street looking up. A GIANT Roblox girl leans in over the rooftops like a giant monster in a city, her face filling half the picture, long dark ponytail, green jacket, eyes huge and thrilled, mouth open in a wild grin, one block hand resting behind a building. Right in front of her nose two small paper planes fight: a red one chases a blue one through the air between the towers. Low camera, looking up. Colours: golden light from behind her, cool blue shadows in the street."),
    "3-face-off": (["starter-real", "red-sheet", "torn-sheet"], "A face-off, exactly from the side, perfectly simple. Two Roblox players nose to nose across a desk, only heads, shoulders and one raised arm each, filling the picture: on the left a boy with orange spiky hair and red shirt, gritting his teeth; on the right a girl with short black hair and blue hoodie, grinning with one eyebrow up. Each holds up a paper plane by the body, noses almost touching in the exact middle: hers all blue, his all red. The background is split down the middle: hot red behind him, bright blue behind her, with a few light rays from the centre. Nothing else."),
    "4-under-the-desks": (["desks", "starter-real", "red-sheet"], "Chase under the school desks, camera almost on the floor. HUGE sneakers and jeans of a seated Roblox player stand left and right like towers, with metal desk legs behind them. Squeezing through the gap right at us, tipped on its side, the red and blue paper plane, big, close and sharp; right behind it two all-red planes chase, spitting a row of small white paper pellets. One sneaker is lifting, about to step down. Dust in warm light beams under the desk. Tilted camera, great speed. Colours: dark teal shadow, orange light, bright white sneakers."),
    "5-upgrade": (["conditions"], "Weak against strong, side by side, one clear idea. The reference shows the same plane in four conditions: first on the left is CRUMPLED, last on the right is MINT with folded-up wing tips. LEFT third, small and dull on a grey background: the crumpled plane, wrinkled and drooping, held by a sad Roblox boy. A huge fat glossy yellow arrow points right. RIGHT two thirds, big and bright on a glowing sky-blue and gold background: the same plane in MINT condition, perfectly crisp with raised wing tips, shining with light rays and a few sparkles, held up high by the same boy, now cheering with a huge smile. Same boy both times: messy blond hair, purple hoodie. No words, no numbers."),
    "6-swarm": (["arch", "starter-real", "red-sheet"], "One against everyone. The red and blue paper plane bursts out of the big cardboard arch straight at us, banked hard, huge in the front, one wing tip almost touching the lens. Behind it, pouring through the same arch, a whole swarm of about eight all-red paper planes, all diving after it, with streaks of white paper pellets missing it on both sides. Red and blue block towers left and right frame it. Low tilted camera, strong speed lines. Colours: bright daylight through the arch, deep blue shadow in front, the red swarm glowing."),
    "7-train": (["monorail", "starter-real", "torn-sheet"], "The red and blue paper plane races the toy monorail train. The white, red and black train rushes at us along its high rail on the right, front car huge. The plane flies right beside the train's nose on the left, a hand's width away, wings tipped, about to cut across in front of it. In front of the train an all-blue plane that just hit it is torn into paper pieces, white scraps flying at the camera. Below, small and soft, the town street and round green trees. Dutch angle, great speed, a near miss. Colours: rich purple-blue classroom shade behind, warm sun on train and plane."),
    "8-got-you": (["street-back", "starter-real", "torn-sheet"], "GOT YOU. Seen from close behind the player's own plane as it banks hard: the red and blue plane from behind, tilted about 35 degrees, large in the lower left, its tail and white fin nearest to us, crisp and bright. Just ahead, filling the upper right half of the picture, an all-blue paper plane is hit and BURSTS: two big blue wings, the folded body halves and the white nose cone fly straight at the camera, some huge and blurred at the edges, with a bright cloud of white paper scraps in the middle. A short row of white paper pellets joins the two planes. The camera is tilted; the street of tall toy buildings and round trees from the screenshot rushes past, streaked by speed. Colours: glowing orange sun straight behind the burst, deep blue street in shade, everything on the edges soft and dark. Very few small things."),
    # smallest-change fixes of the first try (first picture attached = the current thumbnail)
    "6-swarm": (["v6", "street-back", "starter-real"], "The first attached picture is the CURRENT THUMBNAIL: edit it, keep everything exactly the same, but: replace the small houses with pitched roofs on both sides with the tall toy buildings from the street screenshot (blue, yellow and green block buildings with square cream window frames and flat smooth tops), a bit soft and dark so the planes stand out. Nothing else changes."),
    "7-train": (["v7", "monorail", "starter-real"], "The first attached picture is the CURRENT THUMBNAIL: edit it, keep everything exactly the same, but: 1. The red and blue plane's underside is clean and closed: one simple folded paper body, no open triangular holes. 2. The train's front matches the screenshot: rounded white nose, one red stripe, black below. Nothing else changes."),
}


def run(name):
    refs, ask = JOBS[name]
    args = [shutil.which("codex"), "exec", "--skip-git-repo-check", "-s", "read-only", "-"]
    for r in refs:
        args += ["-i", str(next((HERE / "refs").glob(r + ".*")))]
    r = subprocess.run(args, input=START + MASTER + TRUE + ask + "\nOutput one 16:9 image.", capture_output=True, text=True, encoding="utf8", errors="replace", cwd=HERE)
    log = (r.stdout or "") + (r.stderr or "")
    s = re.search(r"session id: (\S+)", log)
    pics = sorted((Path.home() / ".codex/generated_images" / s[1]).glob("*.png"), key=lambda p: p.stat().st_mtime) if s else []
    if not pics:
        return f"{name} NOTHING: {log[-300:]}"
    shutil.copy(pics[-1], HERE / f"{name}.png")
    return f"{name} ok ({len(pics)} tries)"


if __name__ == "__main__":
    with ThreadPoolExecutor(5) as pool:
        for line in pool.map(run, sys.argv[1:] or JOBS):
            print(line, flush=True)
