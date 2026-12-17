"""Edit recorded voices and game Foley into the Cursed Plush sound set. See README for credits."""
from functools import lru_cache
from pathlib import Path
import json
import subprocess

import numpy as np
from scipy import signal
from scipy.io import wavfile

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[3]
RATE = 24000


def frames(seconds):
    return round(RATE * seconds)


@lru_cache(None)
def take(name):
    path = OUT / "takes" / (name + (".ogg" if name == "laugh" else ".wav"))
    if not path.exists():
        path = ROOT / "assets/audio/emotes" / (name + ".ogg")
    raw = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", str(path), "-ac", "1", "-ar", str(RATE),
        "-f", "f32le", "pipe:1"
    ])
    x = np.frombuffer(raw, dtype="<f4")
    x = x / np.max(abs(x))
    active = np.flatnonzero(abs(x) > .016)
    return x[max(active[0] - 450, 0):active[-1] + 600]


class Clip:
    def __init__(self, length):
        self.mix = np.zeros(frames(length))

    def add(self, at, volume, name, pitch=1, start=0, end=5, *, fi=.005, fo=.018,
            hi=8700, lo=110, reverse=False, echo=0):
        x = take(name)[frames(start):frames(end)]
        if reverse:
            x = x[::-1]
        x = signal.resample(x, round(len(x) / pitch))
        x = signal.sosfilt(signal.butter(2, [lo, hi], btype="bandpass", fs=RATE, output="sos"), x)
        t = np.arange(len(x)) / RATE
        x *= np.clip(t / fi, 0, 1) * np.clip(t[::-1] / fo, 0, 1)
        x *= volume / max(.001, np.max(abs(x)))
        for lag, level in [(0, 1), (.079, .37*echo), (.134, .43*echo), (.202, .34*echo),
                           (.274, .24*echo), (.345, .14*echo), (.47, .09*echo)]:
            i = frames(at + lag)
            count = min(len(self.mix) - i, len(x))
            if count > 0:
                self.mix[i:i+count] += level * x[:count]

    def finish(self, peak=.85):
        t = np.arange(len(self.mix)) / RATE
        fade = min(.13, len(t) / RATE * .30)
        x = np.tanh(1.35 * self.mix) * np.clip(t[::-1] / fade, 0, 1) ** 1.6
        return x * (peak / np.max(abs(x)))


def design(name, length):
    c = Clip(length)
    v = c.add
    if name == "wake":
        # A breath pulls inward, two heartbeats, then the laugh splits into three voices.
        v(0, .33, "so-close-sigh", 1.18, .08, .72, fi=.06, fo=.04, reverse=True, echo=.43)
        v(.02, .28, "magician-whoosh", 1.53, .095, 1.78, fi=.14, fo=.34, lo=51, echo=.25)
        v(.19, .22, "healed1", .98, .04, .45, fi=.1, fo=.09, reverse=True, echo=.58)
        for j in (0, .41):
            v(.47+j, .52, "book-kicker-landing", .57, .015, .16, lo=36, hi=240)
            v(.615+j, .29, "book-kicker-landing", .71, .015, .16, lo=41, hi=280)
        v(.485, .39, "laugh", .94, 0, 1.25, hi=7400, echo=.50)
        v(.529, .24, "laugh", .64, 0, 1.15, hi=3250, echo=.46)
        v(.851, .25, "healed1", .71, .047, .5, fi=.09, fo=.18, hi=3100, echo=.43)
        v(.495, .21, "laugh", .46, 0, .965, hi=2450, echo=.38)
        return c.finish()
    if name == "flight":
        v(0, .22, "so-close-sigh", 1.47, .15, .59, lo=1250, fi=.055, fo=.11)
        v(.01, .12, "healed2", 1.38, .10, .50, fi=.07, fo=.13, hi=3000)
        v(0, .21, "magician-whoosh", 2.2, .32, 1.31, fi=.06, fo=.12, lo=420)
        return c.finish(.52)

    # Air leaving the same small paw. Let a different recorded gesture lead on each gun.
    def paw(r, gain=1):
        v(0, .29*gain, "fold-it-up-toss", r*1.26, .02, .17, hi=4000, echo=.24)
        v(.001, .17*gain, "bubblegum-pop", r*.61, 0, .10, fi=.0006, hi=2700)
        v(.02, .147*gain, "so-close-sigh", r*1.89, .105, .42, fi=.012, fo=.057, lo=800, echo=.24)
        v(.005, .057*gain, "magician-flutter", r*1.2, 1.22, 1.39, lo=1000, fo=.06)
        v(.01, .058*gain, "laugh", r*1.03, .18, .30, hi=3600, fo=.04, echo=.34)

    if name == "pellet":
        paw(1.06)
        v(.003, .245, "test-flight-whoosh", 2.21, .11, .47, hi=5200, fo=.071, echo=.32)
        v(.008, .095, "healed2", 1.166, .245, .445, fi=.012, fo=.05, hi=3900, echo=.33)
    elif name == "popper":
        paw(.84)
        v(.005, .28, "bubblegum-pop", .91, 0, .17, fi=.0005)
        v(.004, .22, "jump2", 1.13, .04, .22, echo=.42)
        v(.052, .115, "jump2", .75, .04, .22, hi=3100, echo=.36)
        v(.12, .11, "laugh", 1.05, .17, .32, fo=.045)
    elif name == "staple":
        paw(1.29, .74)
        v(0, .30, "bubblegum-snap", .92, 0, .079, fi=.001)
        v(.004, .16, "jump3", 1.42, .006, .112, fo=.026, hi=3900)
        v(.027, .115, "fold-it-up-flap", 1.27, .015, .15)
    elif name == "thumbtack":
        paw(1.12, .85)
        v(.002, .29, "bubblegum-snap", 1.29, 0, .092, fi=.001)
        v(.007, .24, "laugh", 1.34, .01, .169, fo=.025, echo=.36)
        v(.035, .11, "healed1", 1.18, .146, .391, fi=.012, fo=.075, echo=.26)
    elif name == "spitball":
        paw(.94)
        v(.004, .26, "fold-it-up-toss", .85, .014, .16, echo=.22)
        v(.013, .20, "healed2", 1.21, .195, .52, fi=.024, fo=.048, echo=.31)
        v(.062, .13, "bubblegum-pop", .63, .001, .125, fi=.0006, hi=2450)
    elif name == "rubber":
        paw(1.46, .62)
        v(0, .205, "bubblegum-snap", .71, .003, .076, fi=.001, hi=4600)
        v(.004, .102, "healed1", 1.44, .105, .216, fi=.006, fo=.034, hi=3250)
        v(.003, .19, "test-flight-whoosh", 2.66, .134, .43, fo=.08)
    elif name == "paperclip":
        paw(1.4, .62)
        v(0, .24, "bubblegum-snap", 1.75, 0, .074, fi=.0006)
        v(.006, .27, "test-flight-whoosh", 1.84, .11, .52, echo=.29)
        v(.016, .213, "healed2", 1.96, .093, .64, fo=.083, echo=.44)
        v(.034, .13, "healed2", 1.29, .18, .63, fi=.052, fo=.12, hi=2700, echo=.45)
    elif name == "crayon":
        paw(.725)
        v(0, .33, "book-kicker-landing", .73, .016, .17, lo=53)
        v(.02, .29, "test-flight-whoosh", 1.04, .11, .52, fo=.125, echo=.4)
        v(0, .25, "magician-whoosh", 1.75, .415, 1.38, fi=.044, fo=.27, lo=65)
        v(.015, .25, "healed1", 1.53, .092, .5, fi=.013, fo=.09, hi=4200, echo=.56)
        v(.055, .18, "healed1", .78, .08, .535, fi=.025, fo=.12, hi=1800, echo=.58)
    elif name == "eraser":
        paw(.94)
        v(.005, .21, "jump2", 1.07, .033, .237, echo=.36)
        v(.04, .112, "jump2", .73, .034, .225, hi=3100, echo=.42)
        v(.01, .26, "magician-whoosh", 1.76, .23, 1.58, fi=.034, echo=.34)
        v(.23, .125, "jump3", 1.17, echo=.31)
        v(.296, .125, "laugh", .91, .17, .42, echo=.30)
    elif name == "pencil":
        paw(.64)
        v(0, .36, "book-kicker-landing", .59, .016, .17, lo=48)
        v(.005, .27, "magician-whoosh", 1.48, .47, 1.67, fi=.02, lo=55, echo=.36)
        v(.008, .21, "jump3", 1.02, .014, .18, echo=.34)
        v(.060, .23, "healed2", .89, .15, .61, fo=.147, echo=.38)
        v(.085, .14, "healed2", .65, .15, .61, fo=.18, hi=1950, echo=.39)
        v(.26, .11, "laugh", .84, .08, .34, echo=.49)
    else:
        raise ValueError(name)
    return c.finish()


def save(name, x):
    assert abs(x).max() < .90 and abs(x[-1]) < .0001
    wavfile.write(OUT / (name + ".wav"), RATE, np.int16(np.rint(x * 32767)))


if __name__ == "__main__":
    durations = dict(pellet=.17, popper=.43, staple=.19, thumbtack=.33, spitball=.29, rubber=.124,
                     paperclip=.52, crayon=.61, eraser=.78, pencil=.86, flight=.42, wake=2.75)
    guns = json.loads((ROOT / "config/catalog.json").read_text())["weapons"]
    assert {w["id"] for w in guns} == set(durations) - {"flight", "wake"}
    clips = {name: design(name, length) for name, length in durations.items()}
    for key, clip in clips.items():
        save(key, clip)

    demo = []
    for gun in guns:
        name = gun["id"]
        gap = gun.get("burst_spacing", gun.get("shot_interval"))
        count = gun.get("burst_count", max(1, round(.47/gap)))
        sample = clips[name]
        audio = np.zeros(frames((count-1)*gap + durations[name] + .43))
        for i in range(count):
            pitch = [1, 1.06, .965, 1.02, .95, 1.04][i % 6] if count > 1 else 1
            shot = signal.resample(sample, round(len(sample)/pitch))
            index = frames(i*gap)
            audio[index:index+len(shot)] += shot
        print(name, round(sum(map(len, demo)) / RATE, 2))
        demo.append(audio*.83/max(1, abs(audio).max()))
    save("listen", np.concatenate(demo + [clips["wake"]]))
