"""Simulated matches for balance: which whole planes (guns, parts, booster) win too often. No Studio, no network, minutes not hours.
12 planes fight in open air for 8 minutes with the game's own numbers (config/) and the bots' own flying, aiming and dodging,
rewritten here from BotService, CombatService, FlightRules and CombatRules. If those change, change this and run `check` again.

  py -3.11 tools/balance_sim.py check               does it agree with the saved real matches (match-records/)? Run this first
  py -3.11 tools/balance_sim.py sweep [--levels 1,10,40] [--pilots person] [--balance J]  every kind of plane at each level: the too
                                                    strong and the too weak. person: aims as well as people do; or a bot skill
  py -3.11 tools/balance_sim.py beginner            a new player among rookies, aiming as live first-timers do: takedowns in a match
                                                    by lifetime takedowns, with config bots.beginner and without it
  py -3.11 tools/balance_sim.py --selftest           tests its own sums

--balance '{"weapons.pellet.damage":1.6}' puts numbers on trial, with shared/Balance.luau's names.
It can't see: the town (streets, holes, hiding), wall crashes, team play, a real person's tricks. Everyone is out in the open.
tools/plane_shapes.json: the exact shape of each body + wings mix as 1 x 0.5 x 1 stud cells, measured in Studio 2026-12-21."""
import json, math, sys, time
from collections import defaultdict
from pathlib import Path

import numpy as np
from numba import njit, prange

ROOT = Path(__file__).resolve().parent.parent
CAT = json.loads((ROOT / "config/catalog.json").read_text(encoding="utf-8"))
GAME = json.loads((ROOT / "config/gameplay.json").read_text(encoding="utf-8"))
F, C, B = GAME["flight"], GAME["combat"], GAME["bots"]
N = 12
DT = 1 / 60
WEAPONS = [w["id"] for w in CAT["weapons"]]
W = {w: i for i, w in enumerate(WEAPONS)}
TIERS = ["rookie", "regular", "experienced", "ace", "person", "sniper", "beginner"]  # the last three are not bots: PERSON, BEGINNER below
AUTO, SEMI, BURST, ALT = 0, 1, 2, 3
# weapon row
DMG, SPD, DRAG, DROP, MODE, GAP, LIFE, HEAT, COOL, LEADS, FANA, FANF, FANS, SPREAD, STICKS, HOMING, BCOUNT, BSPACE, RAD, R0 = range(20)
ASSIST, BREATH, SHARE, WET, KICK, FDRAG, FGRAV, MARK = range(32, 40)  # breath and share are only for trials here (see weapon_rows)
WCOLS = 40
# plane row
HP, SPEED, PITCH, YAW, LIFTS, BOOSTS, BOOSTF, SHAPE, SIZE, TIER, NG, G0 = range(12)  # G0..: per mount (weapon, group), 4 mounts
TAKEN, CRASH = G0 + 8, G0 + 9  # a player in a beginner room: lifetime takedowns (-1: anyone else), crashes a second in the air
PCOLS = G0 + 10
# profile row
(P_LEAD, P_TURN, P_REL, P_ERR, P_STEALN, P_STEALB, P_JUDGE, P_EVCD, P_EVB, P_RE0, P_RE1, P_AIM0, P_AIM1, P_LAG0, P_LAG1, P_PUR0, P_PUR1,
 P_LIFT, P_FIGHT, P_PULL, P_READ, P_LAGP, P_YOYO, P_EBREAK, P_RAMR, P_RAM, P_E0, P_E1, P_E2, P_E3, P_E4, P_R0, P_R1, P_R2, P_SNIPE, P_HELP, P_HOLD) = range(37)


MARK_SLOPE = 1.0  # CombatRules.marked: no mark once a shot falls faster than it flies on


def weapon_rows():
    rows = np.zeros((len(WEAPONS), WCOLS))
    for i, w in enumerate(CAT["weapons"]):
        r = rows[i]
        r[[DMG, SPD, DRAG, DROP, LIFE]] = w["damage"], w["projectile_speed"], w.get("drag", 0), w.get("drop", 0), w["lifetime"]
        r[MODE] = {"automatic": AUTO, "semiautomatic": SEMI, "burst": BURST, "alternate": ALT}[w["fire_mode"]]
        r[GAP] = w.get("shot_interval") or w.get("burst_period")
        r[HEAT], r[COOL] = w.get("shots_before_cooldown", 0), w.get("cooldown_seconds", 0)
        r[LEADS], r[FANA], r[FANF], r[FANS] = w.get("leads", 1), w.get("fan_after_studs", 0), w.get("fan_full_studs", 1), w.get("fan_studs", 0)
        r[SPREAD], r[STICKS], r[HOMING] = math.radians(w["spread_deg"]), bool(w.get("sticks")), w["homing"]
        r[BCOUNT], r[BSPACE], r[RAD] = w.get("burst_count", 1), w.get("burst_spacing", 0), w["projectile_radius"]
        r[ASSIST] = math.radians(w.get("assist_deg", C["gun_assist_deg"]))
        # breath: a held trigger slows down, this many times slower when out of breath. share: guns of this kind firing together
        # each slow down (1 = all of them together fire like one). wet: each stuck spitball makes every hit this much worse.
        # kick_deg: each shot of a burst after the first flies this much higher.
        r[BREATH], r[SHARE], r[WET], r[KICK] = w.get("breath", 0), w.get("share", 0), C["spitball_wet_each"] if w.get("sticks") else 0, math.radians(w.get("kick_deg", 0))
        r[FDRAG], r[FGRAV] = w.get("fall_drag", C["shot_fall_drag"]), w.get("fall_gravity", C["shot_fall_gravity"])
        # how far off the aim mark shows (CombatRules.marked): people and bots fire at nothing further
        v, k = r[SPD], r[DRAG]
        reach, left = v / k * (1 - math.exp(-k * r[LIFE])) if k > 0 else v * r[LIFE], v * math.exp(-k * r[LIFE])
        q = 0.0
        while not w["homing"] and r[DROP] * (r[LIFE] + q) + r[FGRAV] * q <= MARK_SLOPE * left * math.exp(-r[FDRAG] * q): q += .001
        reach += left / r[FDRAG] * (1 - math.exp(-r[FDRAG] * q))
        r[MARK] = reach if w.get("damage_by_range") else min(1000, reach)
        for k, (d, s) in enumerate(w.get("damage_by_range") or [[0, 1]]):  # up to 6 points; unused ones repeat the last
            r[R0 + 2 * k:R0 + 12:2], r[R0 + 2 * k + 1:R0 + 13:2] = d, s
    return rows


PERSON_AIM = (5.5, 11.0)
# BEGINNER: 103 people's first match ever (version 2414, 2026-12-22): 242 shots a minute in the air, 7.6% hit (the middle one 3.8%),
# 39 damage and 0.26 takedowns a minute, down 1.08 times a minute, nearly always a crash. Flies like a rookie; its aim follows the
# lead ring a hand's delay late (making up 70% of it), so a plane that turns hard slips it, and it holds the trigger HOLD of the time.
BEGINNER_AIM, BEGINNER_HOLD, BEGINNER_CRASHES = (4.5, 9.0), .5, 1.0
ROOM = B["beginner"]


def ease_rows(on=True):  # shared/BeginnerRules.row
    return np.array([[r["below"], r["hits"], r["turn"], r["dodge"], r["aim_error"], r["hurt"]] for r in ROOM["rows"]] if on else [[0.0, 1, 1, 1, 1, 1]], dtype=np.float64)


def profile_rows():
    rows = np.zeros((7, 37))
    rows[:, P_HOLD] = 1
    for i, t in enumerate(TIERS[:4]):
        p = B["profiles"][t]
        e, v = p["evade_moves"], p["reverse_moves"]
        q = B["quirk_chance"][t] / 3 + B["quirk_chance"][t] * B["second_quirk_chance"][t] / 3
        rows[i] = [p["lead_accuracy"], p["turn_factor"], p["trick_reliability"], p["trick_error"], p["steal_notice"], p["steal_bonus"], p["switch_judgment"],
                   p["evade_cooldown_seconds"], p["evade_boost"], *p["reaction_seconds"], *map(math.radians, p["aim_error_deg"]), *p["hand_delay_seconds"],
                   *p["pursuit_seconds"], p["seek_lift_at_fraction"], p["fight_back"], p["pull"], p["read_attacker"], p["lag_pursuit"], p["yo_yo"],
                   p["eraser_break"], B["ram_health_ratio"][t], q, *[e.get(k, 0) for k in ("break_turn", "snake", "barrel_roll", "split_s", "wingover")],
                   *[v.get(k, 0) for k in ("flat_reverse", "wingover", "split_s")], 0, 0, 1]
    # PERSON: flies like a regular bot, never rams on purpose, has the lead ring and the aim help people have (combat.gun_assist_deg:
    # that near the ring, a shot goes right to it), and wanders so much that its shots hit as often as people's do in the saved
    # matches (pellets 19%, rubber bands 18%, 2026-12-21). SNIPER: the same, but turns away when a target gets close, to shoot from far.
    rows[4] = rows[1]
    rows[4, [P_AIM0, P_AIM1, P_RAM]] = math.radians(PERSON_AIM[0]), math.radians(PERSON_AIM[1]), 0
    rows[4, [P_LEAD, P_LAG0, P_LAG1, P_HELP]] = 1, .03, .08, 1
    rows[5] = rows[4]
    rows[5, P_SNIPE] = 1
    rows[6] = rows[0]
    rows[6, [P_AIM0, P_AIM1, P_RAM, P_LEAD]] = math.radians(BEGINNER_AIM[0]), math.radians(BEGINNER_AIM[1]), 0, 1
    rows[6, [P_LAG0, P_LAG1, P_HOLD]] = .25, .45, BEGINNER_HOLD
    return rows


PART = {x["id"]: x for x in CAT["structures"] + CAT["weapons"] + CAT["utilities"]}
BODIES = [x["id"] for x in CAT["structures"] if x["slot"] == "body"]
SLOTS = {s: [x["id"] for x in CAT["structures"] if x["slot"] == s] for s in ("nose", "wings", "tail")}
FITS = {"heavy": {"heavy", "medium", "light"}, "medium": {"medium", "light"}, "light": {"light"}}


def shapes():
    raw = json.loads((ROOT / "tools/plane_shapes.json").read_text())
    out = np.zeros((36, 12, 20, 28), np.uint8)
    for i, b in enumerate(BODIES):
        for j, w in enumerate(SLOTS["wings"]):
            h = raw[f"{b}|{w}"]
            out[i * 6 + j] = np.array([int(c) for c in bin(int("1" + h, 16))[3:]], np.uint8).reshape(12, 20, 28)
    return out


def apply_balance(changes):  # the same names and the same half-to-double limit as shared/Balance.luau
    for path, n in changes.items():
        group, ident, field = path.split(".")
        row = next(x for x in CAT[group] if x["id"] == ident)
        assert row[field] / 2 <= n <= row[field] * 2, f"{path}: only half to double can be set live"
        row[field] = n


def stats(l):
    """Catalog:deriveStats"""
    body, parts = PART[l["body"]], [PART[l[s]] for s in ("nose", "wings", "tail")]
    guns = [g for g in l["weapon_mounts"] if g]
    mass = sum(PART[g]["capacity"] for g in guns) + (PART[l["utility"]]["mass"] if l.get("utility") else 0)
    up = l.get("up") or {}  # {part id: (Stronger, Steadier)}, as in a save; none = Crumpled, as bots fly
    more = lambda p, k: sum(n * w.get(k, 0) for n, w in zip(up.get(p["id"], ()), p["upgrades"]))
    add = lambda k: body["base_" + k] + more(body, k) + sum(p[k + "_delta"] + more(p, k) for p in parts)
    clamp = lambda v, lo, hi: max(lo, min(hi, v))
    speed = clamp(add("speed") - F["speed_equipment_penalty_per_mass"] * mass, F["speed_min_studs_s"], F["speed_max_studs_s"])
    speed = min(speed, {"heavy": 95, "standard": 135, "slim": 155}[body["archetype"]])
    rate = lambda v: clamp(v - F["turn_equipment_penalty_per_mass"] * mass, F["turn_min_deg_s"], F["turn_max_deg_s"]) * F["turn_rate_scale"]
    nose = body["base_turn"] + more(body, "turn") + parts[0]["turn_delta"] + more(parts[0], "turn")
    lift = clamp(add("lift") - F["lift_equipment_penalty_per_mass"] * mass, F["lift_min_seconds"], F["lift_max_seconds"])
    return clamp(add("health"), 45, 400), speed, rate(nose + parts[2]["turn_delta"] + more(parts[2], "turn")), rate(nose + parts[1]["turn_delta"] + more(parts[1], "turn")), lift


def plane_row(l, tier):
    r = np.zeros(PCOLS)
    r[[HP, SPEED, PITCH, YAW, LIFTS]] = stats(l)
    if l.get("utility"):
        r[BOOSTS], r[BOOSTF] = PART[l["utility"]]["boost_seconds"], PART[l["utility"]]["speed_factor"]
    r[SHAPE] = BODIES.index(l["body"]) * 6 + SLOTS["wings"].index(l["wings"])
    r[SIZE], r[TIER] = PART[l["body"]]["visual_scale"] / 2, TIERS.index(tier)
    guns, kinds = [g for g in l["weapon_mounts"] if g], []
    for k, g in enumerate(guns):
        if g not in kinds: kinds.append(g)
        r[G0 + 2 * k], r[G0 + 2 * k + 1] = W[g], kinds.index(g)
    r[NG], r[TAKEN] = len(guns), -1
    return r


# ---------------------------------------------------------------- the match, compiled
fast = dict(cache=True, fastmath=True, inline="never")


@njit(cache=True, fastmath=True)
def unit(x, y, z):
    n = math.sqrt(x * x + y * y + z * z)
    if n < 1e-9: return 0.0, 0.0, -1.0
    return x / n, y / n, z / n


@njit(cache=True, fastmath=True)
def limit_pitch(x, y, z):
    s, c = math.sin(math.radians(80)), math.cos(math.radians(80))
    if abs(y) <= s: return x, y, z
    n = math.sqrt(x * x + z * z)
    if n < .001: return 0.0, math.copysign(s, y), -c
    return x / n * c, math.copysign(s, y), z / n * c


@njit(cache=True, fastmath=True)
def rotate(vx, vy, vz, ax, ay, az, a):  # v turned about the unit axis a
    c, s = math.cos(a), math.sin(a)
    d = (vx * ax + vy * ay + vz * az) * (1 - c)
    return vx * c + (ay * vz - az * vy) * s + ax * d, vy * c + (az * vx - ax * vz) * s + ay * d, vz * c + (ax * vy - ay * vx) * s + az * d


@njit(cache=True, fastmath=True)
def turn_to(hx, hy, hz, dx, dy, dz, rad):
    dot = max(-1.0, min(1.0, hx * dx + hy * dy + hz * dz))
    a = math.acos(dot)
    if a <= rad or a < .0001: return dx, dy, dz
    ax, ay, az = hy * dz - hz * dy, hz * dx - hx * dz, hx * dy - hy * dx
    if ax * ax + ay * ay + az * az < 1e-8: ax, ay, az = 0.0, 1.0, 0.0
    ax, ay, az = unit(ax, ay, az)
    x, y, z = rotate(hx, hy, hz, ax, ay, az, rad)
    return unit(x, y, z)


@njit(cache=True, fastmath=True)
def frame(hx, hy, hz):  # right, up of a plane with its nose on h and its wings level
    ux, uy, uz = -hx * hy, 1 - hy * hy, -hz * hy
    ux, uy, uz = unit(ux, uy, uz)
    return hy * uz - hz * uy, hz * ux - hx * uz, hx * uy - hy * ux, ux, uy, uz


@njit(cache=True, fastmath=True)
def in_view(lx, ly, lz, v, dx, dy, dz):
    """Is the point d away from the plane in its pilot's camera (shared/ChaseView.luau: 24 x 1.35 back and v / 9 more, 6 x 1.35 + 2 up, tipped
    down, 72 degrees tall on a 16:9 screen; it looks along l), within the 900 studs a bot notices?"""
    if dx * dx + dy * dy + dz * dz > 810000: return False
    rx, ry, rz, ux, uy, uz = frame(lx, ly, lz)
    back = 32.4 + v / 9
    a, u = dx * lx + dy * ly + dz * lz + back, dx * ux + dy * uy + dz * uz - 10.1
    tip = math.atan(6 / (60 + back))
    ahead, high = a * math.cos(tip) - u * math.sin(tip), u * math.cos(tip) + a * math.sin(tip)
    tall = math.tan(math.radians(36)) * ahead
    return ahead > 0 and abs(high) < tall and abs(dx * rx + dy * ry + dz * rz) < tall * 16 / 9


@njit(cache=True, fastmath=True)
def travel(w, d):
    v, k = w[SPD], w[DRAG]
    t = d / v
    if k > 0:
        x = k * d / v
        t = -math.log(1 - x) / k if x < 1 else 1e9
    if t <= w[LIFE] or w[HOMING] > 0: return min(t, w[LIFE])
    reach = v / k * (1 - math.exp(-k * w[LIFE])) if k > 0 else v * w[LIFE]  # (CombatRules.flightTime: past its range, falling)
    x = (d - reach) * w[FDRAG] / (v * math.exp(-k * w[LIFE]))
    return w[LIFE] - math.log(1 - x) / w[FDRAG] if x < 1 else w[LIFE]


@njit(cache=True, fastmath=True)
def fallen(w, t):  # CombatRules.shotFall
    q = max(0.0, t - w[LIFE])
    return .5 * w[DROP] * t * t + .5 * w[FGRAV] * q * q


@njit(cache=True, fastmath=True)
def aim_error(x, y, z, now, seed, err):
    drift = math.sin(now * .8 + seed) * err
    pitch = drift * math.sin(now * .29 + seed) * .4
    rx, ry, rz, ux, uy, uz = frame(x, y, z)
    # yaw drift about up, then pitch
    return unit(x - rx * math.tan(drift) + ux * math.tan(pitch), y - ry * math.tan(drift) + uy * math.tan(pitch), z - rz * math.tan(drift) + uz * math.tan(pitch))


@njit(cache=True, fastmath=True)
def hits_shape(cells, ax, ay, az, bx, by, bz):
    """First touch (0..1) of the line a->b with a plane's cells, both in the plane's own frame; -1 for a miss."""
    dx, dy, dz = bx - ax, by - ay, bz - az
    t0, t1 = 0.0, 1.0
    for p, d, lo, hi in ((ax, dx, -12.0, 12.0), (ay, dy, -4.0, 6.0), (az, dz, -14.0, 14.0)):
        if abs(d) < 1e-9:
            if p < lo or p >= hi: return -1.0
        else:
            a, b = (lo - p) / d, (hi - p) / d
            if a > b: a, b = b, a
            t0, t1 = max(t0, a), min(t1, b)
    if t0 >= t1: return -1.0
    n = int(math.sqrt(dx * dx + dy * dy + dz * dz) * (t1 - t0) / .4) + 1
    for i in range(n + 1):
        t = t0 + (t1 - t0) * i / n
        x, y, z = int(abs(ax + dx * t)), int((ay + dy * t + 4) * 2), int(az + dz * t + 14)
        if x < 12 and 0 <= y < 20 and 0 <= z < 28 and cells[x, y, z]: return t
    return -1.0


# moves: (seconds, roll, pull, spin) per segment; order as BotService.MOVES
MOVE = np.array([
    [[2.2, 10, 1.1, 0], [0, 0, 0, 0], [0, 0, 0, 0]],            # 0 break_turn
    [[.9, 0, 1, 0], [.9, 180, 1, 0], [.9, 0, 1, 0]],            # 1 snake
    [[2.4, 0, .75, 160], [0, 0, 0, 0], [0, 0, 0, 0]],           # 2 barrel_roll
    [[.8, -75, 1.1, 0], [1.4, -10, 1.1, 0], [.8, 90, .8, 0]],   # 3 split_s
    [[1, 75, 1, 0], [1.4, 15, 1.1, 0], [0, 0, 0, 0]],           # 4 wingover
    [[2.4, 5, 1.1, 0], [0, 0, 0, 0], [0, 0, 0, 0]],             # 5 flat_reverse
    [[2, -12, .12, 0], [0, 0, 0, 0], [0, 0, 0, 0]],             # 6 extend
], dtype=np.float64)

@njit(cache=True, fastmath=True)
def ease_of(soft, taken, more):  # which row a player is met by; -1: as the bots are
    if taken < 0: return -1
    for k in range(len(soft)):
        if taken + more < soft[k, 0]: return k
    return -1


U = np.random.uniform
S = 4000  # most shots in the air
HIST = 128
CHASE, PATROL, SEARCH, EVADE, EXTEND, RAM_, FAN, REPAIR = range(8)


@njit(cache=True, fastmath=True)
def pick(prob):
    r = np.random.random() * prob.sum()
    for i in range(len(prob)):
        r -= prob[i]
        if r < 0: return i
    return 0


@njit(cache=True, fastmath=True)
def match(seed, planes, weapons, prof, cells, soft, seconds, teams, folds, downs, versus, shots, hits, dmg, log, count):
    """One free-for-all. folds/downs: per plane; versus[a,b]: a folded b; shots/hits/dmg: plane x weapon; log: (seconds to fold, studs)."""
    np.random.seed(seed)
    n = len(planes)
    pos, vel, head, bank = np.zeros((n, 3)), np.zeros((n, 3)), np.zeros((n, 3)), np.zeros(n)
    rt, up = np.zeros((n, 3)), np.zeros((n, 3))
    hp, lift, boost, boosting = np.zeros(n), np.zeros(n), np.zeros(n), np.zeros(n, np.bool_)
    out_until = np.zeros(n)            # not in the air until then (folded, or repairing)
    alive = np.zeros(n, np.bool_)
    shielded = np.zeros(n)
    heal = np.zeros(n, np.bool_)
    brake_share, momentum = np.ones(n), np.zeros(n)
    hist_p, hist_v, hist_step = np.zeros((n, HIST, 3)), np.zeros((n, HIST, 3)), 0
    born_step = np.zeros(n, np.int64)
    # brain
    target, mode = np.full(n, -1), np.full(n, PATROL)
    goal = np.zeros((n, 3))
    next_dec, reaction, err, lag = np.zeros(n), np.zeros(n), np.zeros(n), np.zeros(n)
    last_seen, last_known, last_vel = np.full(n, -99.0), np.zeros((n, 3)), np.zeros((n, 3))
    pursue, evade_until, extend_until, next_evade, dart_out = np.zeros(n), np.zeros(n), np.zeros(n), np.zeros(n), np.zeros(n)
    shot_at, shot_by, heard = np.full(n, -99.0), np.full(n, -1), np.full(n, -99.0)
    avenge, roll_by, roll_at, roll_fight = np.full(n, -1), np.full(n, -1), np.full(n, -99.0), np.zeros(n, np.bool_)
    brake_for, brake_at, blast_at = np.full(n, -1), np.zeros(n), np.full(n, -1.0)
    seen_step, lagging = np.full(n, -1), np.zeros(n, np.bool_)
    lead_of = np.full(n, -1)
    eyes = np.zeros((n, 3))  # where its camera looks: where it steers
    spit_since = np.full(n, -1.0)
    trick, ram = np.zeros(n, np.int64), np.zeros(n, np.bool_)  # 0 turnfight, 1 dart, 2 spitball
    style = np.zeros((n, 5))  # pursuit, repair at, evade cooldown, crowd, wounded
    judged_for, judged = np.full(n, -1), np.zeros(n, np.bool_)
    mv, mv_n, mv_t, mv_side, mv_scale, mv_tilt, mv_mode = np.zeros((n, 6, 4)), np.zeros(n, np.int64), np.zeros(n), np.zeros(n), np.ones(n), np.zeros(n), np.full(n, -1)
    # guns
    ready, heat, cooling, burst, burst_next = np.zeros((n, 4)), np.zeros((n, 4)), np.zeros((n, 4), np.bool_), np.zeros((n, 4), np.int64), np.zeros((n, 4))
    rr, alt_at, held = np.full((n, 2), -1), np.zeros((n, 2)), np.zeros((n, 2), np.bool_)
    aim, rng = np.zeros((n, 2, 3)), np.full((n, 2), 150.0)
    lock_on, lock_at, erasers = np.full(n, -1), np.zeros(n), np.zeros(n, np.int64)
    dodge_at, dodge_seen = np.full(n, 1e9), np.zeros(n)
    # hurt
    by_dmg, by_at, first_hit = np.zeros((n, n)), np.full((n, n), -99.0), np.zeros((n, n))
    last_hitter = np.full(n, -1)
    spit, spit_t, spit_by, soak_at = np.zeros(n, np.int64), np.zeros(n), np.full((n, 5), -1), np.zeros(n)
    # shots
    s_n = 0
    s_own, s_w = np.zeros(S, np.int64), np.zeros(S, np.int64)
    s_o, s_d, s_f, s_p, s_born, s_tgt = np.zeros((S, 3)), np.zeros((S, 3)), np.zeros((S, 3)), np.zeros((S, 3)), np.zeros(S), np.zeros(S, np.int64)
    now, step, wet = 0.0, 0, weapons[:, WET].max()
    chased = np.full(n, -1)  # the row it turns by (BotService:chasedBy)
    for i in range(n):
        r = planes[i]
        out_until[i] = U(0, 3)
        k = np.random.randint(0, 4)
        style[i] = np.array([[1.5, .2, 1.5, .5, 0], [.8, .5, .7, 1.5, 0], [1, .35, 1, -.3, 400], [1, .35, 1, 1, 0]], dtype=np.float64)[k]
        ram[i] = np.random.random() < prof[int(r[TIER]), P_RAM]
        for g in range(int(r[NG])):
            w = int(r[G0 + 2 * g])
            if weapons[w, LEADS] > 1: trick[i] = 1
            elif weapons[w, STICKS] and trick[i] == 0: trick[i] = 2
    while now < seconds:
        dt = DT * U(.8, 1.2)
        now += dt
        step += 1
        h = step % HIST
        # ---- into the air
        for i in range(n):
            if alive[i] or now < out_until[i]: continue
            r, p = planes[i], prof[int(planes[i, TIER])]
            alive[i] = True
            if not heal[i]:
                reaction[i], err[i], lag[i] = U(p[P_RE0], p[P_RE1]), U(p[P_AIM0], p[P_AIM1]), U(p[P_LAG0], p[P_LAG1])
            heal[i] = False
            hp[i], lift[i], boost[i] = r[HP], r[LIFTS], r[BOOSTS]
            side = 1.0 if np.random.random() < .5 else -1.0
            pos[i, 0], pos[i, 1], pos[i, 2] = -1125 + 450 * np.random.randint(0, 6), 130, side * 700
            head[i, 0], head[i, 1], head[i, 2] = 0, 0, -side
            bank[i], momentum[i], brake_share[i], born_step[i] = 0, r[SPEED], 1, step
            for a in range(3): vel[i, a], eyes[i, a] = head[i, a] * r[SPEED], head[i, a]
            shielded[i] = now + 3
            target[i], mode[i], next_dec[i], mv_n[i], avenge[i], spit[i], last_seen[i] = -1, PATROL, now, 0, -1, 0, -99
            goal[i, 0], goal[i, 1], goal[i, 2] = U(-700, 700), U(60, 450), U(-500, 500)
            evade_until[i] = extend_until[i] = next_evade[i] = dart_out[i] = 0
            shot_at[i] = heard[i] = -99
            brake_for[i], lead_of[i], seen_step[i], blast_at[i] = -1, -1, -1, -1
            for g in range(4): ready[i, g], heat[i, g], cooling[i, g], burst[i, g] = 0, 0, False, 0
            held[i, 0] = held[i, 1] = False
            for a in range(n): by_dmg[i, a], by_at[i, a] = 0, -99
        for i in range(n):
            rx, ry, rz, ux, uy, uz = frame(head[i, 0], head[i, 1], head[i, 2])
            c, s = math.cos(bank[i]), math.sin(bank[i])
            rt[i, 0], rt[i, 1], rt[i, 2] = rx * c + ux * s, ry * c + uy * s, rz * c + uz * s
            up[i, 0], up[i, 1], up[i, 2] = ux * c - rx * s, uy * c - ry * s, uz * c - rz * s
            for a in range(3): hist_p[i, h, a], hist_v[i, h, a] = pos[i, a], vel[i, a]
        # ---- bots decide and steer
        for i in range(n):
            if not alive[i]: continue
            r = planes[i]
            p = prof[int(r[TIER])]
            hx, hy, hz = head[i]
            px, py, pz = pos[i]
            ex, ey, ez = eyes[i]
            pace = math.sqrt(vel[i, 0] ** 2 + vel[i, 1] ** 2 + vel[i, 2] ** 2)
            t = target[i]
            if t >= 0 and (not alive[t] or now < shielded[t]): t = target[i] = -1
            if now >= next_dec[i]:
                next_dec[i] = now + reaction[i]
                chased[i], near = -1, CHASED
                for o in range(n):
                    if planes[o, TAKEN] < 0 or o == i or not alive[o]: continue
                    ox, oy, oz = px - pos[o, 0], py - pos[o, 1], pz - pos[o, 2]
                    d = math.sqrt(ox * ox + oy * oy + oz * oz) + 1e-6
                    if d < near and (head[o, 0] * ox + head[o, 1] * oy + head[o, 2] * oz) / d > CHASED_COS: near, chased[i] = d, ease_of(soft, planes[o, TAKEN], folds[o])
                # an eraser coming in
                if now < dodge_seen[i]:
                    if dodge_at[i] > 1e8: dodge_at[i] = now + U(.05, .4) if np.random.random() < p[P_EBREAK] else 1e8
                    if dodge_at[i] <= now and now >= evade_until[i]:
                        mv[i, 0], mv_n[i], mv_t[i], mv_side[i], mv_scale[i], mv_tilt[i], mv_mode[i] = MOVE[0, 0], 1, now, 1 if np.random.random() < .5 else -1, U(.8, 1.25), U(-20, 20), EVADE
                        evade_until[i] = now + 2.2 * mv_scale[i]
                else: dodge_at[i] = 1e9
                who = shot_by[i]
                if shot_at[i] > heard[i]:
                    if avenge[i] == who and who >= 0 and alive[who]:
                        last_seen[i] = now
                        for a in range(3): last_known[i, a], last_vel[i, a] = pos[who, a], vel[who, a]
                    if now >= next_evade[i]:
                        heard[i] = shot_at[i]
                        side = -1.0 if np.random.random() < .5 else 1.0
                        ax, ay, az = pos[who, 0] - px, pos[who, 1] - py, pos[who, 2] - pz
                        toward = 1.0 if -hz * ax + hx * az >= 0 else -1.0
                        if np.random.random() < p[P_READ]: side = toward
                        if roll_by[i] != who or now - roll_at[i] > 20:
                            roll_by[i], roll_at[i], roll_fight[i] = who, now, np.random.random() < p[P_FIGHT]
                        moves = -1
                        q = ease_of(soft, planes[who, TAKEN], folds[who])
                        if q >= 0 and not (roll_fight[i] and alive[who]) and np.random.random() >= soft[q, 3]: evade_until[i] = now
                        elif roll_fight[i] and alive[who]:
                            target[i] = t = who
                            pursue[i] = now + U(p[P_PUR0], p[P_PUR1]) * style[i, 0]
                            avenge[i], last_seen[i] = who, now
                            for a in range(3): last_known[i, a], last_vel[i, a] = pos[who, a], vel[who, a]
                            if hx * ax + hy * ay + hz * az < 0:
                                moves, side = (5, 4, 3)[pick(np.array([p[P_R0], p[P_R1] * (py < 440), p[P_R2] * (py > 230)]))], toward
                            else: evade_until[i] = now
                        else: moves = (0, 1, 2, 3, 4)[pick(np.array([p[P_E0], p[P_E1], p[P_E2], p[P_E3] * (py > 230), p[P_E4] * (py < 440)]))]
                        if moves >= 0:
                            total, k = 0.0, 0
                            for a in range(3):
                                if MOVE[moves, a, 0] > 0: mv[i, k] = MOVE[moves, a]; total += MOVE[moves, a, 0]; k += 1
                            mv_n[i], mv_t[i], mv_side[i], mv_scale[i], mv_tilt[i], mv_mode[i] = k, now, side, U(.8, 1.25), U(-20, 20), EVADE
                            evade_until[i] = now + total * mv_scale[i]
                        next_evade[i] = evade_until[i] + p[P_EVCD] * style[i, 2]
                if avenge[i] >= 0 and (t != avenge[i] or now >= pursue[i]): avenge[i] = -1
                seen = False
                if t >= 0:
                    dx, dy, dz = pos[t, 0] - px, pos[t, 1] - py, pos[t, 2] - pz
                    seen = in_view(ex, ey, ez, pace, dx, dy, dz)
                need = max(r[LIFTS] * p[P_LIFT], min(r[LIFTS] * .7, math.sqrt((abs(px) - 600) ** 2 + (py - 230) ** 2 + pz * pz) / r[SPEED] * 1.4 + 15))
                if lift[i] < need or (mode[i] == FAN and lift[i] < r[LIFTS] * .45) or spit[i] >= 2:
                    mode[i], target[i] = FAN, -1
                    goal[i, 0], goal[i, 1], goal[i, 2] = 600.0 if px > 0 else -600.0, 230, 0
                elif hp[i] < r[HP] * style[i, 1]:
                    if mode[i] != REPAIR:
                        goal[i, 0], goal[i, 1], goal[i, 2] = -1125 + 450 * min(5, max(0, round((px + 1125) / 450))), 130, 800.0 if pz > 0 else -800.0
                    mode[i], target[i] = REPAIR, -1
                elif now < evade_until[i]: mode[i] = EVADE
                elif now < extend_until[i]: mode[i] = EXTEND
                else:
                    if seen and now > pursue[i] and hp[t] < planes[t, HP] * .65: pursue[i] = now + 4
                    if (not seen or now > pursue[i]) and avenge[i] < 0:
                        prev, best, bt = t, 1e18, -1
                        for o in range(n):
                            if o == i or not alive[o] or now < shielded[o] or (teams and o % 2 == i % 2): continue
                            dx, dy, dz = pos[o, 0] - px, pos[o, 1] - py, pos[o, 2] - pz
                            d = math.sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
                            dot = (hx * dx + hy * dy + hz * dz) / d
                            if not in_view(ex, ey, ez, pace, dx, dy, dz): continue
                            crowd = 0
                            for q in range(n): crowd += q != i and alive[q] and target[q] == o
                            score = d + crowd * 300 * style[i, 3] + (1 - dot) * 150 - (style[i, 4] + p[P_STEALB]) * (1 - hp[o] / planes[o, HP])
                            if score < best: best, bt = score, o
                        pursue[i] = now + U(p[P_PUR0], p[P_PUR1]) * style[i, 0]
                        t, seen = bt, bt >= 0
                        if bt < 0 and prev >= 0 and now - last_seen[i] < 5: t = prev
                        target[i] = t
                    if judged_for[i] != t: judged_for[i], judged[i] = t, np.random.random() < p[P_JUDGE]
                    if np.random.random() < p[P_STEALN] * reaction[i]:
                        best, bt = 1e9, -1
                        for o in range(n):
                            if o == i or o == t or not alive[o] or now < shielded[o] or (teams and o % 2 == i % 2): continue
                            dx, dy, dz = pos[o, 0] - px, pos[o, 1] - py, pos[o, 2] - pz
                            d = math.sqrt(dx * dx + dy * dy + dz * dz)
                            if d < 500 and in_view(ex, ey, ez, pace, dx, dy, dz) and hp[o] / planes[o, HP] < best: best, bt = hp[o] / planes[o, HP], o
                        if bt >= 0 and best <= .5:
                            cur = hp[t] / planes[t, HP] if seen else 9.0
                            if cur > 8 or (judged[i] and cur > .5) or (not judged[i] and best < cur):
                                t = target[i] = bt
                                seen, pursue[i] = True, now + U(p[P_PUR0], p[P_PUR1]) * style[i, 0]
                    if seen:
                        last_seen[i], mode[i] = now, CHASE
                        for a in range(3): last_known[i, a], last_vel[i, a] = pos[t, a], vel[t, a]
                        dx, dy, dz = pos[t, 0] - px, pos[t, 1] - py, pos[t, 2] - pz
                        gap = math.sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
                        if ram[i] and gap < 160 and hp[i] >= hp[t] * p[P_RAMR]: mode[i] = RAM_
                        far = p[P_SNIPE] > 0 and gap < 350
                        over = gap < 150 and (hx * dx + hy * dy + hz * dz) / gap < -.2
                        # the approach (trickStep)
                        out = False
                        if not over:
                            if brake_for[i] != t or gap > 450:
                                brake_for[i], blast_at[i], spit_since[i] = t, -1, -1
                                sp = 80 * p[P_ERR]
                                brake_at[i] = 80 + U(-.3 * sp, sp) if np.random.random() < p[P_REL] else 0
                            if trick[i] == 1 and brake_at[i] > 0:
                                if blast_at[i] < 0 and gap < max(brake_at[i], 40) + 15: blast_at[i] = now
                                if blast_at[i] >= 0 and now - blast_at[i] > 1.5: brake_for[i], out = -1, True
                        if over or out or far:
                            side = 1.0 if -hz * dx + hx * dz >= 0 else -1.0
                            m = (5, 4, 3)[pick(np.array([p[P_R0], p[P_R1] * (py < 440), p[P_R2] * (py > 230)]))]
                            mv[i, 0] = MOVE[6, 0]
                            if far: mv[i, 0, 0], side = 4.0, -side  # a long way out before it turns back
                            total, k = mv[i, 0, 0], 1
                            for a in range(3):
                                if MOVE[m, a, 0] > 0: mv[i, k] = MOVE[m, a]; total += MOVE[m, a, 0]; k += 1
                            mv_n[i], mv_t[i], mv_side[i], mv_scale[i], mv_tilt[i], mv_mode[i] = k, now, side, U(.8, 1.25), U(-20, 20), EXTEND
                            extend_until[i] = now + total * mv_scale[i]
                            mode[i] = EXTEND
                            if out or far: dart_out[i] = extend_until[i]
                    elif t >= 0 and now - last_seen[i] < 5:
                        mode[i] = SEARCH
                        k = min(2.0, now - last_seen[i])
                        for a in range(3): goal[i, a] = last_known[i, a] + last_vel[i, a] * k
                        if (goal[i, 0] - px) ** 2 + (goal[i, 1] - py) ** 2 + (goal[i, 2] - pz) ** 2 < 8100: target[i] = -1
                    else:
                        if mode[i] != PATROL or (goal[i, 0] - px) ** 2 + (goal[i, 1] - py) ** 2 + (goal[i, 2] - pz) ** 2 < 8100:
                            goal[i, 0], goal[i, 1], goal[i, 2] = U(-900, 900), U(60, 200) if np.random.random() < .7 else U(200, 500), U(-600, 600)
                        target[i], mode[i] = -1, PATROL
            t = target[i]
            # ---- what it sees of its target, a moment late (lead, leadWith)
            has_lead = False
            lx = ly = lz = 0.0
            if t >= 0 and now - last_seen[i] < 1.1:
                if lead_of[i] != t: lead_of[i], seen_step[i] = t, -1
                back = max(1, int(lag[i] / DT))
                k = step - back
                if k > born_step[i] and k > born_step[t]:
                    q = k % HIST
                    dx, dy, dz = hist_p[t, q, 0] - hist_p[i, q, 0], hist_p[t, q, 1] - hist_p[i, q, 1], hist_p[t, q, 2] - hist_p[i, q, 2]
                    if in_view(ex, ey, ez, pace, dx, dy, dz): seen_step[i] = k
                    elif seen_step[i] < 0: seen_step[i] = k
                k = seen_step[i]
                has_lead = k >= 0 and step - k < HIST - 20
                if has_lead:
                    q, o, age = k % HIST, max(k - 15, born_step[t] + 1) % HIST, (step - k) * DT
                    sx, sy, sz = hist_p[t, q]
                    vx, vy, vz = hist_v[t, q]
                    span = max(DT, (k - max(k - 15, born_step[t] + 1)) * DT)
                    tx, ty, tz = (vx - hist_v[t, o, 0]) / span, (vy - hist_v[t, o, 1]) / span, (vz - hist_v[t, o, 2]) / span
            else: lead_of[i] = -1
            leads, gets = np.zeros((2, 3)), np.zeros(2)
            gun_of = (-1, -1)
            for g in range(int(r[NG])):
                gr = int(r[G0 + 2 * g + 1])
                if gr == 0 and gun_of[0] < 0: gun_of = (int(r[G0 + 2 * g]), gun_of[1])
                if gr == 1 and gun_of[1] < 0: gun_of = (gun_of[0], int(r[G0 + 2 * g]))
            if has_lead:
                for g in range(2):
                    if gun_of[g] < 0: continue
                    w = weapons[gun_of[g]]
                    ax, ay, az = sx, sy, sz
                    settled = False
                    for _ in range(10):
                        wx, wy, wz = ax, ay, az
                        fly = min(2.0, travel(w, math.sqrt((ax - px) ** 2 + (ay - py) ** 2 + (az - pz) ** 2)))
                        T = age + fly if p[P_HOLD] == 1 else .7 * age + fly
                        q = .5 * T * T
                        acc = p[P_LEAD]
                        ax, ay, az = sx + (vx * T + tx * q) * acc, sy + (vy * T + ty * q + fallen(w, fly)) * acc, sz + (vz * T + tz * q) * acc
                        settled = (ax - wx) ** 2 + (ay - wy) ** 2 + (az - wz) ** 2 < 4
                        if settled: break
                    leads[g, 0], leads[g, 1], leads[g, 2] = ax, ay, az
                    gets[g] = settled
                lx, ly, lz = leads[0]
            # ---- steer
            tf = p[P_TURN] * (soft[chased[i], 2] if chased[i] >= 0 else 1.0)
            turn = max(r[PITCH], r[YAW]) * tf
            gx, gy, gz = goal[i]
            gap = 1e9
            if has_lead:
                ax, ay, az, bx, by, bz = sx + vx * age, sy + vy * age, sz + vz * age, vx, vy, vz
                gap = math.sqrt((ax - px) ** 2 + (ay - py) ** 2 + (az - pz) ** 2) + 1e-6
            if (mode[i] == CHASE or mode[i] == RAM_) and t >= 0:
                gx, gy, gz = last_known[i]
                if has_lead:
                    if mode[i] == RAM_: gx, gy, gz = ax + bx * .3, ay + by * .3, az + bz * .3
                    else:
                        dx, dy, dz = ax - px, ay - py, az - pz
                        d = math.sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
                        if math.sqrt((lx - px) ** 2 + (ly - py) ** 2 + (lz - pz) ** 2) < 450: gx, gy, gz = lx, ly, lz
                        else: gx, gy, gz = ax, ay, az
                        lagging[i] = d < 350 and (hx * dx + hy * dy + hz * dz) / d < (.94 if lagging[i] else .82)
                        if lagging[i]:
                            k = .4 if p[P_LAGP] > 0 else 0.0
                            gx, gy, gz = ax - bx * k, ay - by * k, az - bz * k
                            if p[P_YOYO] > 0 and ((vel[i, 0] - bx) * dx + (vel[i, 1] - by) * dy + (vel[i, 2] - bz) * dz) / d > 40: gy += d * .6
            if mv_n[i] > 0 and mv_mode[i] != mode[i]: mv_n[i] = 0
            flown = False
            if mv_n[i] > 0:
                T = (now - mv_t[i]) / mv_scale[i]
                for k in range(mv_n[i]):
                    if T < mv[i, k, 0]:
                        roll = math.radians(mv[i, k, 1] + mv_tilt[i] + mv[i, k, 3] * T)
                        if mv_side[i] < 0: roll = math.pi - roll
                        rx, ry, rz, ux, uy, uz = frame(hx, hy, hz)
                        a = min(math.radians(60), mv[i, k, 2] * p[P_PULL] * math.radians(turn) / 8 * 1.15)
                        c, s, cr, sr = math.cos(a), math.sin(a), math.cos(roll), math.sin(roll)
                        gx, gy, gz = px + 300 * (hx * c + (rx * cr + ux * sr) * s), py + 300 * (hy * c + (ry * cr + uy * sr) * s), pz + 300 * (hz * c + (rz * cr + uz * sr) * s)
                        flown = True
                        break
                    T -= mv[i, k, 0]
                if not flown: mv_n[i] = 0
            if not flown and (mode[i] == PATROL or mode[i] == SEARCH):
                d = math.sqrt((gx - px) ** 2 + (gy - py) ** 2 + (gz - pz) ** 2)
                k = math.sin(now * .6 + i * 2.37) * .45 * d
                gx += rt[i, 0] * k; gz += rt[i, 2] * k
                gy = max(60.0, gy + math.sin(now * .37 + i * 4) * .15 * d)
            dx, dy, dz = unit(gx - px, gy - py, gz - pz)
            if abs(px) > 1245 or abs(pz) > 945:
                ax, ay, az = unit(-px, 0.0, -pz)
                dx, dy, dz = unit(dx + ax * 2, dy, dz + az * 2)
            floor = 50.0
            if py < floor: dx, dy, dz = unit(dx, dy + 1.8, dz)
            if dy < 0:
                most = min(1.0, max(.2, (py - floor) / 200))
                if -dy > most:
                    k = math.sqrt(dx * dx + dz * dz)
                    if k < .01: dx, dz, k = hx, hz, max(1e-3, math.sqrt(hx * hx + hz * hz))
                    c = math.sqrt(1 - most * most)
                    dx, dy, dz = dx / k * c, -most, dz / k * c
            if py > 540: dx, dy, dz = unit(dx, dy - 1.8, dz)
            for o in range(n):
                if o == i or not alive[o] or (mode[i] == RAM_ and o == t): continue
                ox, oy, oz = pos[o, 0] - px, pos[o, 1] - py, pos[o, 2] - pz
                if ox * ox + oy * oy + oz * oz > 160000: continue
                cx, cy, cz = vel[o, 0] - vel[i, 0], vel[o, 1] - vel[i, 1], vel[o, 2] - vel[i, 2]
                cc = cx * cx + cy * cy + cz * cz
                T = min(1.5, max(0.0, -(ox * cx + oy * cy + oz * cz) / cc)) if cc > 1 else 0.0
                mx, my, mz = ox + cx * T, oy + cy * T, oz + cz * T
                m = math.sqrt(mx * mx + my * my + mz * mz)
                if m < 10.3 * (r[SIZE] + planes[o, SIZE]) + 20 and in_view(ex, ey, ez, pace, ox, oy, oz):
                    k = 1 + 3 * (1 - T / 1.5)
                    if m > 1: dx, dy, dz = unit(dx - mx / m * k, dy - my / m * k, dz - mz / m * k)
                    else: dx, dy, dz = unit(dx + rt[i, 0] * k, dy + rt[i, 1] * k, dz + rt[i, 2] * k)
            dx, dy, dz = limit_pitch(dx, dy, dz)
            eyes[i, 0], eyes[i, 1], eyes[i, 2] = turn_to(hx, hy, hz, dx, dy, dz, math.pi / 2)
            closing = has_lead and ((vel[i, 0] - vx) * (sx + vx * age - px) + (vel[i, 1] - vy) * (sy + vy * age - py) + (vel[i, 2] - vz) * (sz + vz * age - pz)) > 0
            braking = mode[i] == CHASE and gap < brake_at[i] and closing and lift[i] > r[LIFTS] * .25
            ease = F_EASE * dt
            brake_share[i] += min(ease, max(-ease, (F_BRAKE if braking else 1.0) - brake_share[i]))
            tight = (F_BRAKET if braking else 1.0) * tf
            # autopilot
            rx, ry, rz, ux, uy, uz = frame(hx, hy, hz)
            bx, by = dx * rx + dy * ry + dz * rz, dx * ux + dy * uy + dz * uz
            side = abs(bx) / max(1e-6, math.sqrt(bx * bx + by * by))
            rate = math.sqrt((r[YAW] * tight * side) ** 2 + (r[PITCH] * tight) ** 2 * max(0.0, 1 - side * side))
            angle = math.acos(max(-1.0, min(1.0, hx * dx + hy * dy + hz * dz)))
            nx, ny, nz = turn_to(hx, hy, hz, dx, dy, dz, min(math.radians(rate) * dt, angle * (1 - math.exp(-8 * dt))))
            nx, ny, nz = limit_pitch(nx, ny, nz)
            rx, ry, rz, ux, uy, uz = frame(nx, ny, nz)
            bx, by = dx * rx + dy * ry + dz * rz, dx * ux + dy * uy + dz * uz
            want = -bx / max(1e-3, math.sqrt(bx * bx + by * by)) * min(1.0, angle / math.radians(10)) * math.radians(65)
            bank[i] += (want - bank[i]) * (1 - math.exp(-10 * dt))
            used = math.acos(max(-1.0, min(1.0, hx * nx + hy * ny + hz * nz))) / max(1e-6, math.radians(turn) * dt)
            bleed = 1 - F_BLEED * min(1.0, used)
            head[i, 0], head[i, 1], head[i, 2] = nx, ny, nz
            boosting[i] = boost[i] > 0 and (((mode[i] == EVADE or mode[i] == EXTEND) and (p[P_EVB] > 0 or now < dart_out[i])) or (trick[i] == 1 and mode[i] == CHASE and gap > 250 and brake_at[i] > 0))
            if boosting[i]: boost[i] -= dt
            cruise = r[SPEED] * (r[BOOSTF] if boosting[i] else 1.0) * (1 - spit[i] * SPIT_SLOW)
            momentum[i] = min(cruise * 1.25, max(cruise, momentum[i] + (60 * -ny - .5 * (momentum[i] - cruise)) * dt))
            sp = bleed * brake_share[i] * momentum[i]
            in_fan = abs(abs(px) - 600) < 85 and abs(pz) < 85 and 20 < py < 440
            if lift[i] <= 0: sp *= .75
            lift[i] = max(0.0, lift[i] - dt * (2 if braking else 1) * (1 + spit[i] * SPIT_BURN))
            if in_fan: lift[i], spit[i] = min(r[LIFTS], lift[i] + 15 * dt), 0
            rise = (30.0 if in_fan else 0.0) - spit[i] * SPIT_SINK - (12.0 if lift[i] <= 0 else 0.0)
            k = 1 - math.exp(-14 * dt)
            vel[i, 0] += (nx * sp - vel[i, 0]) * k; vel[i, 1] += (ny * sp + rise - vel[i, 1]) * k; vel[i, 2] += (nz * sp - vel[i, 2]) * k
            if mode[i] == REPAIR and (goal[i, 0] - px) ** 2 + (goal[i, 1] - py) ** 2 + (goal[i, 2] - pz) ** 2 < 6400:
                if np.random.random() > LANDS:  # missed the landing: out into the room and round again
                    goal[i, 2] = math.copysign(800.0 if abs(goal[i, 2]) < 700 else 440.0, goal[i, 2])
                    continue
                alive[i], heal[i], out_until[i] = False, True, now + 9
                count[1] += 1
                continue
            # ---- triggers
            spit_first = trick[i] == 2 and brake_at[i] > 0 and t >= 0 and (spit_since[i] < 0 or now - spit_since[i] < 3)
            want_spit = spit_first and spit[t] < 2
            q = ease_of(soft, planes[t, TAKEN], folds[t]) if t >= 0 else -1
            wander = soft[q, 4] if q >= 0 else 1.0
            for g in range(2):
                w = gun_of[g]
                if w < 0: continue
                fire = False
                if weapons[w, HOMING] > 0:
                    # lock the plane nearest the nose
                    cand, best = -1, -1.0
                    for o in range(n):
                        if o == i or not alive[o] or now < shielded[o] or (teams and o % 2 == i % 2): continue
                        ox, oy, oz = pos[o, 0] - px, pos[o, 1] - py, pos[o, 2] - pz
                        d = math.sqrt(ox * ox + oy * oy + oz * oz) + 1e-6
                        dot = (nx * ox + ny * oy + nz * oz) / d
                        if d > 750: continue
                        if o == lock_on[i] and dot > math.cos(math.radians(20)): cand, best = o, 2.0
                        elif dot > math.cos(math.radians(12)) and dot > best: cand, best = o, dot
                    if cand != lock_on[i]: lock_on[i], lock_at[i] = cand, now
                    fire = cand >= 0 and now - lock_at[i] >= 1.5 and erasers[i] < 2
                    aim[i, g] = head[i]
                elif has_lead:
                    ax, ay, az = leads[g, 0] - px, leads[g, 1] - py, leads[g, 2] - pz
                    d = math.sqrt(ax * ax + ay * ay + az * az)
                    if gets[g] and .1 < d <= weapons[w, MARK]:
                        ax, ay, az = ax / d, ay / d, az / d
                        fire = nx * ax + ny * ay + nz * az > .97815
                        aim[i, g, 0], aim[i, g, 1], aim[i, g, 2] = aim_error(ax, ay, az, now, i * 2.37 + seed % 50, err[i] * wander)
                        if p[P_HELP] > 0 and aim[i, g, 0] * ax + aim[i, g, 1] * ay + aim[i, g, 2] * az > math.cos(weapons[w, ASSIST]): aim[i, g, 0], aim[i, g, 1], aim[i, g, 2] = ax, ay, az
                        rng[i, g] = min(3000.0, max(20.0, d))
                    if spit_first and (weapons[w, STICKS] > 0) != want_spit: fire = False
                if fire and spit_first and weapons[w, STICKS] > 0 and spit_since[i] < 0: spit_since[i] = now
                held[i, g] = fire and (p[P_HOLD] == 1 or (now * .4 + i * .37) % 1 < p[P_HOLD])
        # ---- guns
        for i in range(n):
            if not alive[i]: continue
            r = planes[i]
            ng = int(r[NG])
            for m in range(ng):
                w = weapons[int(r[G0 + 2 * m])]
                if w[HEAT] > 0 and (cooling[i, m] or not held[i, int(r[G0 + 2 * m + 1])]):
                    heat[i, m] = max(0.0, heat[i, m] - w[HEAT] / w[COOL] * dt)
                    if heat[i, m] < 1e-9: cooling[i, m] = False
            for g in range(2):
                one = held[i, g]
                for q in range(ng):
                    m = (rr[i, g] + 1 + q) % ng
                    if int(r[G0 + 2 * m + 1]) != g: continue
                    wi = int(r[G0 + 2 * m])
                    w = weapons[wi]
                    go = False
                    if w[MODE] == AUTO: go = held[i, g] and ready[i, m] <= now and not cooling[i, m]
                    elif w[MODE] == SEMI: go = one and ready[i, m] <= now  # one a frame
                    elif w[MODE] == ALT: go = one and ready[i, m] <= now and now >= alt_at[i, g]
                    else:
                        if held[i, g] and ready[i, m] <= now and burst[i, m] == 0 and not cooling[i, m]: burst[i, m], burst_next[i, m], ready[i, m] = int(w[BCOUNT]), now, now + w[GAP]
                        if burst[i, m] > 0 and now >= burst_next[i, m]:
                            go = True
                            burst[i, m] -= 1; burst_next[i, m] += w[BSPACE]
                    if not go: continue
                    if w[MODE] == SEMI or w[MODE] == ALT: one, rr[i, g] = False, m
                    if w[MODE] != BURST: ready[i, m] = now + w[GAP]
                    if w[MODE] == AUTO and (w[BREATH] > 0 or w[SHARE] > 0):
                        k = 0
                        for o in range(ng): k += int(r[G0 + 2 * o]) == wi
                        ready[i, m] = now + w[GAP] * (1 + w[BREATH] * heat[i, m] / max(1.0, w[HEAT])) * k / (1 + (1 - w[SHARE]) * (k - 1))
                    if w[MODE] == ALT:
                        k = 0
                        for o in range(ng): k += int(r[G0 + 2 * o + 1]) == g
                        alt_at[i, g] = now + w[GAP] / k
                    if w[HEAT] > 0:
                        heat[i, m] += 1
                        if heat[i, m] >= w[HEAT]: cooling[i, m] = True
                    shielded[i] = 0
                    ax, ay, az = aim[i, g]
                    if ax * head[i, 0] + ay * head[i, 1] + az * head[i, 2] < .906: ax, ay, az = head[i]
                    # from the gun to the point the guns meet at
                    k = (1 if m % 2 else -1) * (1.76 if m < 2 else 3.7) * r[SIZE]
                    ox, oy, oz = pos[i, 0] + rt[i, 0] * k, pos[i, 1] + rt[i, 1] * k, pos[i, 2] + rt[i, 2] * k
                    d = rng[i, g]
                    ax, ay, az = unit(pos[i, 0] + ax * d - ox, pos[i, 1] + ay * d - oy, pos[i, 2] + az * d - oz)
                    if w[SPREAD] > 0:
                        rx, ry, rz, ux, uy, uz = frame(ax, ay, az)
                        a, b = math.tan(U(-w[SPREAD], w[SPREAD])), math.tan(U(-w[SPREAD], w[SPREAD]))
                        ax, ay, az = unit(ax + rx * a + ux * b, ay + ry * a + uy * b, az + rz * a + uz * b)
                    if w[KICK] > 0:
                        # nobody at level 4 or 5 (the people) pulls down here; a bot does, by its skill
                        a = math.tan(w[KICK] * (w[BCOUNT] - 1 - burst[i, m]) * ((1 - p[P_REL] * .5) * 2.5 if r[TIER] < 4 else 1))  # (CombatService: BOT_KICK)
                        ax, ay, az = unit(ax + up[i, 0] * a, ay + up[i, 1] * a, az + up[i, 2] * a)
                    if w[HOMING] > 0: erasers[i] += 1
                    for l in range(int(w[LEADS])):
                        if s_n >= S: break
                        fx = fy = fz = 0.0
                        if w[LEADS] == 1 and w[FANS] > 0:  # one shot that flutters off its line as it flies
                            a, b = U(0, 2 * math.pi), math.sqrt(U(0, 1))
                            rx, ry, rz, ux, uy, uz = frame(ax, ay, az)
                            c, s = math.cos(a) * b, math.sin(a) * b
                            fx, fy, fz = rx * c + ux * s, ry * c + uy * s, rz * c + uz * s
                        if l > 0:
                            inner = int((w[LEADS] - 1) * .4)  # (CombatRules.leadFans: an inner ring at half the spread)
                            near = l - 1 < inner
                            a = math.pi / 2 + 2 * math.pi * ((l - 1) / inner if near else (l - 1 - inner) / (w[LEADS] - 1 - inner))
                            rx, ry, rz, ux, uy, uz = frame(ax, ay, az)
                            c, s = math.cos(a) * (.5 if near else 1.0), math.sin(a) * (.5 if near else 1.0)
                            fx, fy, fz = rx * c + ux * s, ry * c + uy * s, rz * c + uz * s
                        s_own[s_n], s_w[s_n], s_born[s_n], s_tgt[s_n] = i, wi, now, lock_on[i] if w[HOMING] > 0 else -1
                        s_o[s_n, 0], s_o[s_n, 1], s_o[s_n, 2] = ox, oy, oz
                        s_p[s_n, 0], s_p[s_n, 1], s_p[s_n, 2] = ox, oy, oz
                        s_d[s_n, 0], s_d[s_n, 1], s_d[s_n, 2] = ax, ay, az
                        s_f[s_n, 0], s_f[s_n, 1], s_f[s_n, 2] = fx, fy, fz
                        s_n += 1
                        shots[i, wi] += 1
        # ---- planes move
        for i in range(n):
            if alive[i]:
                for a in range(3): pos[i, a] += vel[i, a] * dt
        # ---- shots fly
        j = 0
        while j < s_n:
            own, wi = s_own[j], s_w[j]
            w = weapons[wi]
            T = now - s_born[j]
            x0, y0, z0 = s_p[j]
            gone = False
            if w[HOMING] > 0:
                o = s_tgt[j]
                if o >= 0 and alive[o] and T < w[LIFE]:
                    ax, ay, az = unit(pos[o, 0] - x0, pos[o, 1] - y0, pos[o, 2] - z0)
                    if s_d[j, 0] * ax + s_d[j, 1] * ay + s_d[j, 2] * az < .8660254: s_tgt[j] = -1
                    else:
                        s_d[j, 0], s_d[j, 1], s_d[j, 2] = turn_to(s_d[j, 0], s_d[j, 1], s_d[j, 2], ax, ay, az, math.radians(90) * dt)
                        if (pos[o, 0] - x0) ** 2 + (pos[o, 1] - y0) ** 2 + (pos[o, 2] - z0) ** 2 < 32400: dodge_seen[o] = now + .25
                v = w[SPD] * (1 - .45 * min(1.0, max(0.0, (200 * T - 250) / 500)))
                x1, y1, z1 = x0 + s_d[j, 0] * v * dt, y0 + s_d[j, 1] * v * dt, z0 + s_d[j, 2] * v * dt
                gone = T > w[LIFE] + .5
            else:
                k = w[DRAG]
                L = min(T, w[LIFE])
                along = w[SPD] / k * (1 - math.exp(-k * L)) if k > 0 else w[SPD] * L
                fall = .5 * w[DROP] * T * T
                if T > L:  # past its range: slows hard and falls
                    q = T - L
                    along += w[SPD] * math.exp(-k * L) / w[FDRAG] * (1 - math.exp(-w[FDRAG] * q))
                    fall += .5 * w[FGRAV] * q * q
                    gone = q > 1.5
                fan = w[FANS] * max(0.0, along - w[FANA]) / (w[FANF] - w[FANA])
                x1, y1, z1 = s_o[j, 0] + s_d[j, 0] * along + s_f[j, 0] * fan, s_o[j, 1] + s_d[j, 1] * along + s_f[j, 1] * fan - fall, s_o[j, 2] + s_d[j, 2] * along + s_f[j, 2] * fan
            gone = gone or y1 < 0
            mx, my, mz = (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2
            half = math.sqrt((x1 - x0) ** 2 + (y1 - y0) ** 2 + (z1 - z0) ** 2) / 2
            best, bt = 2.0, -1
            for o in range(n):
                if o == own or not alive[o] or now < shielded[o] or (teams and o % 2 == own % 2): continue
                ax, ay, az = mx - pos[o, 0], my - pos[o, 1], mz - pos[o, 2]
                k = half + 18
                if ax * ax + ay * ay + az * az > k * k: continue
                ax, ay, az, bx, by, bz = x0 - pos[o, 0], y0 - pos[o, 1], z0 - pos[o, 2], x1 - pos[o, 0], y1 - pos[o, 1], z1 - pos[o, 2]
                a = hits_shape(cells[int(planes[o, SHAPE])],
                               ax * rt[o, 0] + ay * rt[o, 1] + az * rt[o, 2], ax * up[o, 0] + ay * up[o, 1] + az * up[o, 2], -(ax * head[o, 0] + ay * head[o, 1] + az * head[o, 2]),
                               bx * rt[o, 0] + by * rt[o, 1] + bz * rt[o, 2], bx * up[o, 0] + by * up[o, 1] + bz * up[o, 2], -(bx * head[o, 0] + by * head[o, 1] + bz * head[o, 2]))
                if a < 0:
                    dx, dy, dz = bx - ax, by - ay, bz - az
                    k = min(1.0, max(0.0, -(ax * dx + ay * dy + az * dz) / max(1e-6, dx * dx + dy * dy + dz * dz)))
                    if (ax + dx * k) ** 2 + (ay + dy * k) ** 2 + (az + dz * k) ** 2 < 100: shot_at[o], shot_by[o] = now, own
                elif a < best: best, bt = a, o
            if bt >= 0:
                x1, y1, z1 = x0 + (x1 - x0) * best, y0 + (y1 - y0) * best, z0 + (z1 - z0) * best
                d = math.sqrt((x1 - s_o[j, 0]) ** 2 + (y1 - s_o[j, 1]) ** 2 + (z1 - s_o[j, 2]) ** 2)
                share = w[R0 + 1]
                for q in range(5):
                    a, b = w[R0 + 2 * q], w[R0 + 2 * q + 2]
                    if d >= b: share = w[R0 + 2 * q + 3]
                    elif d > a: share = w[R0 + 2 * q + 1] + (w[R0 + 2 * q + 3] - w[R0 + 2 * q + 1]) * (d - a) / (b - a); break
                    else: break
                times = 1.0
                if planes[own, TAKEN] >= 0 and planes[bt, TAKEN] < 0:
                    q = ease_of(soft, planes[own, TAKEN], folds[own])
                    if q >= 0: times = soft[q, 1]
                elif planes[bt, TAKEN] >= 0 and planes[own, TAKEN] < 0:
                    q = ease_of(soft, planes[bt, TAKEN], folds[bt])
                    if q >= 0: times = soft[q, 5]
                amount = min(hp[bt], w[DMG] * share * (1 + wet * spit[bt]) * times)
                hits[own, wi] += 1
                shot_at[bt], shot_by[bt] = now, own
                if w[STICKS] > 0:
                    if spit[bt] == 5:
                        for q in range(4): spit_by[bt, q] = spit_by[bt, q + 1]
                        spit[bt] = 4
                    spit_by[bt, spit[bt]] = own
                    spit[bt] += 1; spit_t[bt] = now; soak_at[bt] = max(soak_at[bt], now + 1)
                hurt(bt, own, amount, now, hp, by_dmg, by_at, first_hit, last_hitter)
                dmg[own, wi] += amount
                gone = True
            if gone:
                if w[HOMING] > 0: erasers[own] = max(0, erasers[own] - 1)
                s_n -= 1
                if j < s_n:
                    s_own[j], s_w[j], s_born[j], s_tgt[j] = s_own[s_n], s_w[s_n], s_born[s_n], s_tgt[s_n]
                    s_o[j], s_d[j], s_f[j], s_p[j] = s_o[s_n], s_d[s_n], s_f[s_n], s_p[s_n]
            else:
                s_p[j, 0], s_p[j, 1], s_p[j, 2] = x1, y1, z1
                j += 1
        # ---- spitballs soak and drop off
        for i in range(n):
            if alive[i] and spit[i] > 0:
                if now >= soak_at[i]:
                    soak_at[i] = now + 1
                    for q in range(spit[i]):
                        if hp[i] > 0: hurt(i, spit_by[i, q], min(hp[i], SPIT_SOAK), now, hp, by_dmg, by_at, first_hit, last_hitter)
                if now - spit_t[i] > 6:
                    spit_t[i] = now - 3
                    for q in range(4): spit_by[i, q] = spit_by[i, q + 1]
                    spit[i] -= 1
        # ---- rams
        for i in range(n):
            for o in range(i + 1, n):
                if not alive[i] or not alive[o] or now < shielded[i] or now < shielded[o]: continue
                dx, dy, dz = pos[o, 0] - pos[i, 0], pos[o, 1] - pos[i, 1], pos[o, 2] - pos[i, 2]
                if dx * dx + dy * dy + dz * dz < (4.5 * (planes[i, SIZE] + planes[o, SIZE])) ** 2 and hp[i] > 0 and hp[o] > 0:
                    a, b = hp[i], hp[o]
                    hurt(i, o, a if a <= b else min(b + 15, a - 1), now, hp, by_dmg, by_at, first_hit, last_hitter)
                    hurt(o, i, b if b <= a else min(a + 15, b - 1), now, hp, by_dmg, by_at, first_hit, last_hitter)
        # ---- folds
        for i in range(n):
            if alive[i] and hp[i] > 0 and planes[i, CRASH] > 0 and np.random.random() < planes[i, CRASH] * dt:
                downs[i] += 1
                alive[i], out_until[i] = False, now + 4 + 1 + 7
        for i in range(n):
            if not alive[i] or hp[i] > 0: continue
            alive[i], out_until[i] = False, now + 4 + 1 + 7
            downs[i] += 1
            k = last_hitter[i]
            for a in range(n):
                if now - by_at[i, a] > 15: by_dmg[i, a] = 0
            for a in range(n):
                if a != k and by_dmg[i, a] >= planes[i, HP] * .5 and by_dmg[i, a] > by_dmg[i, k]: k = a
            folds[k] += 1
            versus[k, i] += 1
            if count[0] < len(log):
                log[count[0], 0] = now - first_hit[i, k]
                log[count[0], 1] = math.sqrt((pos[k, 0] - pos[i, 0]) ** 2 + (pos[k, 1] - pos[i, 1]) ** 2 + (pos[k, 2] - pos[i, 2]) ** 2)
                count[0] += 1


@njit(cache=True, fastmath=True)
def hurt(v, a, amount, now, hp, by_dmg, by_at, first_hit, last_hitter):
    if now - by_at[v, a] > 15: by_dmg[v, a], first_hit[v, a] = 0, now
    hp[v] -= amount
    if hp[v] < 1e-6: hp[v] = 0
    by_dmg[v, a] += amount
    by_at[v, a], last_hitter[v] = now, a


@njit(parallel=True, cache=True, fastmath=True)
def many(seed, rooms, weapons, prof, cells, soft, seconds, teams):
    """rooms: matches x 12 planes. Everything counted, per match and seat."""
    m, n = rooms.shape[0], rooms.shape[1]
    folds, downs, versus = np.zeros((m, n)), np.zeros((m, n)), np.zeros((m, n, n))
    shots, hits, dmg = np.zeros((m, n, len(weapons))), np.zeros((m, n, len(weapons))), np.zeros((m, n, len(weapons)))
    log, count = np.zeros((m, 200, 2)), np.zeros((m, 2), np.int64)
    for i in prange(m):
        match(seed + i, rooms[i], weapons, prof, cells, soft, seconds, teams, folds[i], downs[i], versus[i], shots[i], hits[i], dmg[i], log[i], count[i])
    return folds, downs, versus, shots, hits, dmg, log, count


CHASED, CHASED_COS = float(ROOM["chased_studs"]), math.cos(math.radians(ROOM["chased_deg"]))
LANDS = .08  # bots rarely manage a repair: 0.02 a minute in the live matches, 2026-12-22 (it was 0.34 here)
F_EASE, F_BRAKE, F_BRAKET, F_BLEED = F["speed_ease_per_s"], F["brake_speed_factor"], F["brake_turn_factor"], F["turn_speed_bleed"]
SPIT_SLOW, SPIT_BURN, SPIT_SINK, SPIT_SOAK = C["spitball_slow_each"], C["spitball_lift_burn_each"], C["spitball_sink_each"], float(C["spitball_soak_damage"])


# ---------------------------------------------------------------- what to run
def records():
    for f in sorted((ROOT / "match-records").glob("2026*.json")):
        yield json.loads(f.read_text(encoding="utf-8"))


def name(l):
    guns = defaultdict(int)
    for g in l["weapon_mounts"]:
        if g: guns[g] += 1
    return PART[l["body"]]["name"].replace(" Fold", "").replace(" Gunship", "") + ": " + " + ".join(f"{c} {g}" for g, c in sorted(guns.items(), key=lambda x: (-x[1], x[0])))


def check(rounds=6):
    """The same rooms as the saved matches (each bot's plane and skill), flown here, beside what really happened."""
    real = defaultdict(lambda: [0, 0]); rsh, rhit = defaultdict(float), defaultdict(float)
    rooms, keys, rlog = [], [], []
    names = {}
    for m in records():
        seats = []
        for q in m["pilots"]:
            x = max(q["planes"], key=lambda p: p.get("s") or 0) if q["planes"] else None
            l = None
            if x and x.get("guns"):
                l = {"body": x["body"], "nose": x["nose"], "wings": x["wings"], "tail": x["tail"], "weapon_mounts": x["guns"], "utility": x.get("booster")}
            tier = q["bot"] if q.get("bot") in TIERS else "regular"
            seats.append((l, tier, bool(q.get("bot"))))
            for x in q["planes"]:
                if q.get("bot"):
                    for g, c in (x.get("shots") or {}).items(): rsh[g] += c; rhit[g] += (x.get("hits") or {}).get(g, 0)
        key = lambda s: (json.dumps(s[0], sort_keys=True), s[1])
        for f in m.get("folds") or []:
            if not f.get("b"): continue
            a, b = seats[f["b"] - 1], seats[f["v"] - 1]
            if not (a[0] and b[0] and a[2] and b[2]) or key(a) == key(b): continue
            real[key(a)][0] += 1; real[key(b)][1] += 1
            if f.get("secs"): rlog.append((f["secs"], f.get("dist") or 0))
        good = [s for s in seats if s[0]]
        if len(good) >= 8:
            good = (good * 2)[:N]
            rooms.append([plane_row(l, t) for l, t, _ in good]); keys.append([key(s) for s in good])
            for s in good: names[key(s)] = f"{s[1][:4]} {name(s[0])}"
    data = np.array(rooms * rounds)
    t0 = time.time()
    folds, downs, versus, shots, hits, dmg, log, count = many(1, data, weapon_rows(), profile_rows(), shapes(), ease_rows(), 480.0, False)
    print(f"{len(data)} simulated matches in {time.time() - t0:.0f} s (first run compiles), {folds.sum() / len(data):.0f} folds a match (real, over 8 minutes: {480 * sum(len(m['folds']) for m in records()) / sum(m['secs'] for m in records()):.0f})")
    sim = defaultdict(lambda: [0, 0])
    for i in range(len(data)):
        ks = keys[i % len(rooms)]
        for a in range(N):
            for b in range(N):
                if ks[a] != ks[b]: sim[ks[a]][0] += versus[i, a, b]; sim[ks[b]][1] += versus[i, a, b]
    L = np.concatenate([log[i, :count[i, 0]] for i in range(len(data))])
    print("seconds from first hit to fold, middle:", round(float(np.median(L[:, 0])), 1), "real", sorted(x[0] for x in rlog)[len(rlog) // 2], "| studs, middle:", round(float(np.median(L[:, 1]))), "real", sorted(x[1] for x in rlog)[len(rlog) // 2])
    print(f"repairs per plane in 8 minutes: {count[:, 1].sum() / len(data) / N:.1f}")
    print("shots that hit:", ", ".join(f"{g} {100 * PART[g].get('leads', 1) * hits[..., W[g]].sum() / max(1, shots[..., W[g]].sum()):.0f}% (real {100 * rhit[g] / rsh[g]:.0f}%)" for g in rsh))
    rows = [(real[k][0] / sum(real[k]), sum(real[k]), sim[k][0] / max(1, sum(sim[k])), names[k]) for k in real if sum(real[k]) >= 40 and k in names]
    print(f"\n{'plane and skill':42}{'real won':>9}{'+-':>4}{'here':>6}")
    for r in sorted(rows, reverse=True): print(f"{r[3]:42}{100 * r[0]:>8.0f}%{100 * (r[0] * (1 - r[0]) / r[1]) ** .5:>4.0f}{100 * r[2]:>5.0f}%")
    a, b = np.array([r[0] for r in rows]), np.array([r[2] for r in rows])
    print(f"agreement (1 = perfect, 0 = none): {np.corrcoef(a, b)[0, 1]:.2f} over {len(rows)} planes; typical gap {100 * np.abs(a - b).mean():.0f} points")


def beginner(matches=120):
    """One new player in the starter plane among 11 rookies, by lifetime takedowns; then two of them side by side."""
    presets = [c["loadout"] for c in CAT["classes"] if c["min_level"] <= 1]
    def rooms(*taken):
        out = np.array([[plane_row(presets[(m + s) % len(presets)], "rookie") for s in range(N)] for m in range(matches)])
        for s, t in enumerate(taken):
            out[:, s] = plane_row(CAT["starter_loadout"], "beginner")
            out[:, s, [TAKEN, CRASH]] = t, BEGINNER_CRASHES / 60
        return out
    print(f"{'lifetime takedowns':24}{'takedowns a match':>18}{'a quarter get under / over':>28}{'none':>6}{'hit':>6}{'shots a min':>12}{'shot down':>10}")
    for label, on, taken in [("0, as it was before", False, [0]), ("0", True, [0]), ("5", True, [5]), ("15", True, [15]), ("0 beside a 15", True, [0, 15])]:
        folds, downs, versus, shots, hits, *_ = many(1, rooms(*taken), weapon_rows(), profile_rows(), shapes(), ease_rows(on), 480.0, False)
        for s, t in enumerate(taken):
            f = folds[:, s]
            lost = versus[:, :, s].sum() / matches
            flown = 480 - 12 * downs[:, s].mean()
            name = label if len(taken) == 1 else f"{t} (two in a room)"
            print(f"{name:24}{f.mean():>18.1f}{np.percentile(f, 25):>18.0f} / {np.percentile(f, 75):.0f}{100 * (f == 0).mean():>10.0f}%{100 * hits[:, s].sum() / shots[:, s].sum():>5.1f}%{60 * shots[:, s].sum() / matches / flown:>12.0f}{lost:>10.1f}")


LEVELS = [1, 5, 10, 16, 24, 40]
FIT = {}


def gunsets(body, level):
    """Every way to fill a body's spots by the game's rules (Catalog:validateLoadout) that leaves no room for one more gun."""
    if (body, level) in FIT: return FIT[body, level]
    b = PART[body]
    guns = [w["id"] for w in CAT["weapons"] if w["min_level"] <= level]
    found = {}
    def fill(k, used, chosen):
        if k == b["mount_count"]:
            got = [g for g in chosen if g]
            more = any(not chosen[i] and any(FITSIN(b, i, g) and used + PART[g]["capacity"] <= b["capacity"] and len(set(got) | {g}) <= 2 for g in guns) for i in range(k))
            if got and not more: found.setdefault(tuple(sorted(got)), list(chosen))
            return
        for g in [False] + guns:
            if g and not (FITSIN(b, k, g) and used + PART[g]["capacity"] <= b["capacity"] and len({c for c in chosen if c} | {g}) <= 2): continue
            fill(k + 1, used + (PART[g]["capacity"] if g else 0), chosen + [g])
    fill(0, 0, [])
    FIT[body, level] = sorted(found.values(), key=str)
    return FIT[body, level]


def FITSIN(b, spot, g): return PART[g]["class"] in FITS[b["mount_types"][spot]]


def options(level):
    ok = lambda ids: [i for i in ids if PART[i]["min_level"] <= level]
    return ok(BODIES), {s: ok(SLOTS[s]) for s in SLOTS}, [None] + ok([u["id"] for u in CAT["utilities"]])


def random_plane(rnd, level):
    bodies, parts, boosts = options(level)
    body = rnd.choice(bodies)
    return {"body": body, **{s: rnd.choice(parts[s]) for s in parts}, "weapon_mounts": rnd.choice(gunsets(body, level)), "utility": rnd.choice(boosts)}


def fly(planes, tiers, seed, chunk=400):
    """planes/tiers: matches x 12. Folds and downs per seat, who folded whom."""
    data = np.array([[plane_row(l, t) for l, t in zip(a, b)] for a, b in zip(planes, tiers)])
    got = [many(seed + i, data[i:i + chunk], weapon_rows(), profile_rows(), shapes(), ease_rows(), 480.0, False) for i in range(0, len(data), chunk)]
    return [np.concatenate([g[k] for g in got]) for k in range(6)]


def fit(planes, versus, level):
    """Strength of each body + guns, nose, wings, tail and booster, from who folded whom (a logistic fit; 0 = the average)."""
    idx, feats = {}, []
    for l in planes:
        keys = [(l["body"], tuple(sorted(g for g in l["weapon_mounts"] if g)))] + [(s, l[s]) for s in SLOTS] + [("boost", l["utility"])]
        feats.append([idx.setdefault(k, len(idx)) for k in keys])
    feats = np.array(feats)
    m, a, b = np.nonzero(versus)
    c = versus[m, a, b]
    A, V = feats[m * N + a], feats[m * N + b]
    x = np.zeros(len(idx))
    for _ in range(400):  # plain gradient steps with a light pull to zero
        q = 1 / (1 + np.exp(x[A].sum(1) - x[V].sum(1)))
        g = -x * 4.0
        n = np.full(len(idx), 4.0)
        for k in range(feats.shape[1]):
            np.add.at(g, A[:, k], q * c); np.add.at(g, V[:, k], -q * c)
            np.add.at(n, A[:, k], .25 * c); np.add.at(n, V[:, k], .25 * c)
        x += g / n / 2.5
    return {k: x[i] for k, i in idx.items()}


def sweep(levels, tier="person", matches=300, seed=1, top=10):
    import itertools, random
    out = {}
    for level in levels:
        t0, rnd = time.time(), random.Random(seed * 100 + level)
        rooms = [[random_plane(rnd, level) for _ in range(N)] for _ in range(matches)]
        folds, downs, versus, *_ = fly(rooms, [[tier] * N] * matches, seed * 100000)
        power = fit([l for r in rooms for l in r], versus, level)
        bodies, parts, boosts = options(level)
        best_parts = {s: sorted(parts[s], key=lambda i: -power.get((s, i), 0)) for s in parts}
        best_boost = max(boosts, key=lambda u: power.get(("boost", u), 0))
        sets = sorted(((power.get((b, tuple(sorted(g for g in m if g))), 0), b, m) for b in bodies for m in gunsets(b, level)), key=lambda x: -x[0])
        full = lambda b, m: {"body": b, **{s: best_parts[s][0] for s in parts}, "weapon_mounts": m, "utility": best_boost}
        cands = [(full(b, m), tier) for _, b, m in sets[:top]]
        for w in WEAPONS:  # and the best plane for every gun
            mine = [x for x in sets if w in x[2]]
            if mine and not any(w in l["weapon_mounts"] for l, _ in cands): cands.append((full(*mine[0][1:]), tier))
        cands += [(full(b, m), tier) for _, b, m in sets[top:][-6:]]
        cands += [(full(*x[1:]), "sniper") for x in sets if "paperclip" in x[2]][:1]
        cands.append(({"body": "body_standard", "nose": "nose_0", "wings": "wings_0", "tail": "tail_0", "weapon_mounts": ["pellet"] * 3 + [False], "utility": None}, tier))
        cands.append(({"body": "body_standard", "nose": "nose_0", "wings": "wings_0", "tail": "tail_0", "weapon_mounts": ["pellet", "pellet", False, False], "utility": None}, tier))
        # each candidate in 60 rooms, three to a room, the rest random planes of the level
        rooms, tiers, who = [], [], []
        order = [i for i in range(len(cands)) for _ in range(60)]
        rnd.shuffle(order)
        for k in range(0, len(order) - 2, 3):
            room, tt = [random_plane(rnd, level) for _ in range(N)], [tier] * N
            for q in range(3): room[q * 4], tt[q * 4] = cands[order[k + q]]
            rooms.append(room); tiers.append(tt); who.append(order[k:k + 3])
        f2, d2, *_ = fly(rooms, tiers, seed * 100000 + 50000)
        won, lost = np.zeros(len(cands)), np.zeros(len(cands))
        for r, w in enumerate(who):
            for q in range(3): won[w[q]] += f2[r, q * 4]; lost[w[q]] += d2[r, q * 4]
        rate = won / np.maximum(1, won + lost)
        print(f"\n== level {level}: {sum(len(gunsets(b, level)) for b in bodies)} gun sets, {time.time() - t0:.0f} s, {tier} pilots; wins against random planes of the level")
        for i in np.argsort(-rate):
            l, t = cands[i]
            print(f"  {100 * rate[i]:3.0f}% (+-{100 * (rate[i] * (1 - rate[i]) / max(1, won[i] + lost[i])) ** .5:.0f})  {won[i] / 60:4.1f} folds  {name(l):48}{t if t != tier else '':8}{l['nose'][-1]}{l['wings'][-1]}{l['tail'][-1]} {l['utility'] or '-'}")
        for s in ("nose", "wings", "tail", "boost"):
            print("  " + s + ": " + ", ".join(f"{(PART[i]['name'] if i else 'none')} {50 * math.tanh(v / 2):+.0f}" for (k, i), v in sorted(((k, v) for k, v in power.items() if k[0] == s), key=lambda x: -x[1])))
        # guns and bodies alone: the average over their sets
        for label, member in (("guns", lambda b, g: set(g)), ("bodies", lambda b, g: {b})):
            avg = defaultdict(list)
            for (b, g), v in ((k, v) for k, v in power.items() if isinstance(k[1], tuple)):
                for x in member(b, g): avg[x].append(v)
            print("  " + label + ": " + ", ".join(f"{PART[x]['name']} {50 * math.tanh(np.mean(v) / 2):+.0f}" for x, v in sorted(avg.items(), key=lambda x: -np.mean(x[1]))))
        out[level] = [(float(rate[i]), cands[i][0], cands[i][1]) for i in np.argsort(-rate)]
        sys.stdout.flush()
    return out


def selftest():
    s = stats({"body": "body_standard", "nose": "nose_0", "wings": "wings_0", "tail": "tail_0", "weapon_mounts": ["pellet", "pellet"], "utility": None})
    assert s[0] == 120 and abs(s[1] - (110 - 2 * 4)) < 1e-9 and abs(s[2] - (170 - 1.5 * 4) * .7) < 1e-9, s
    w = weapon_rows()
    t = travel(w[W["pellet"]], 300.0)
    k = PART["pellet"]["drag"]
    assert abs(1500 / k * (1 - math.exp(-k * t)) - 300) < 1e-6 and 750 < w[W["pellet"]][MARK] < 830 and w[W["pencil"]][MARK] == 1000 and w[W["paperclip"]][MARK] > 2000
    c = shapes()[0]
    assert c.sum() == 197 and hits_shape(c, 0.0, 0.5, 40.0, 0.0, 0.5, -40.0) > 0 and hits_shape(c, 0.0, 5.9, 40.0, 0.0, 5.9, -40.0) < 0
    assert all(sum(PART[g]["capacity"] for g in m if g) <= PART[b]["capacity"] for b in BODIES for m in gunsets(b, 50))
    x = turn_to(0.0, 0.0, -1.0, 1.0, 0.0, 0.0, .1)
    assert abs(x[0] - math.sin(.1)) < 1e-9 and abs(x[2] + math.cos(.1)) < 1e-9
    print("ok")


if __name__ == "__main__":
    args = sys.argv[1:]
    if "--balance" in args: apply_balance(json.loads(args[args.index("--balance") + 1]))
    if "--selftest" in args: selftest()
    elif args and args[0] == "check": check()
    elif args and args[0] == "beginner": beginner()
    elif args and args[0] == "sweep":
        option = lambda k, d: args[args.index(k) + 1] if k in args else d
        sweep([int(x) for x in option("--levels", ",".join(map(str, LEVELS))).split(",")], option("--pilots", "person"), int(option("--matches", 300)))
    else: print(__doc__)
