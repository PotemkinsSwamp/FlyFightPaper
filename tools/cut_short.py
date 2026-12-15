"""Cut one directed short from its two recordings (marketing lane; docs/systems/director.md).

    python tools/cut_short.py SCREEN.mkv SOUND.mp4 LENGTH OUT.mp4 [--wide] [--turn 1|2] [--skip S] [--real R] [--sound-start T] [--check]
    python tools/cut_short.py --music IN.mp4 MUSIC.wav OUT.mp4   (a version with the game's own music mixed under)

SCREEN is the 60 fps screen recording of the game view (ffmpeg ddagrab), SOUND is Studio's video_capture of the same
replay (used for its sound only: its picture drops frames). Both start a few seconds before the replay; the replay's
first frame is found in each as the first big picture change, and the two are lined up on it. A tall short was
filmed with the camera on its side (Director `tall`): the middle of the screen is cropped and turned upright
(--turn 1 = clockwise, 2 = the other way), giving a true tall picture instead of a blown-up strip. --wide keeps the
screen as it is (16:9 crop). --skip drops the replay's first S seconds (the lead-in while skins load: a plane is
plain white for its first moment). --check prints how many frames in the replay repeat the one before (stutter).
--real R gives the replay's whole running time (what filmFile returns): the start is then the picture change that
has the replay's end R seconds after it, so a game screen that pops up before the film cannot be taken for it.
--sound-start T says where the short begins in SOUND, in seconds, instead of finding it: Studio's capture keeps only
its last 30 seconds, so a replay longer than about 25 s has lost its first frame there (measure T from a hard cut:
the cut's time in SOUND minus its time in the short).
Sound: the game's effects only, levelled to -16 LUFS.
"""
import json, re, subprocess, sys


def run(args):
    return subprocess.run(args, capture_output=True, text=True)


def flash_end(path):
    """The filming script shows a white screen for a few frames just before the film starts. Returns the second the
    flash ends (None with no flash): surer than picture changes, which a still last shot or a busy lead-in fools."""
    out = run(["ffmpeg", "-hide_banner", "-i", path, "-t", "30", "-vf", "scale=32:18,signalstats,metadata=print:key=lavfi.signalstats.YAVG", "-an", "-f", "null", "-"]).stderr
    frames = [(float(t), float(y)) for t, y in re.findall(r"pts_time:([\d.]+)\s*\n.*?YAVG=([\d.]+)", out)]
    first = next((i for i, (t, y) in enumerate(frames) if y > 225 and t > 0.4), None)
    if first is None:
        return None
    last = next((i for i in range(first, len(frames)) if frames[i][1] <= 225), None)   # (the first run of white frames)
    return frames[last][0] if last else None


def replay_start(path, real=None):
    """real: how long the replay ran, lead-in included. Then the start is the first big picture change that has
    another one that long after it (the replay's end): a game screen popping up before the film no longer fools it."""
    flash = flash_end(path)
    if flash:
        return flash
    out = run(["ffmpeg", "-hide_banner", "-i", path, "-t", "60" if real else "16", "-vf", "select='gt(scene,0.2)',showinfo", "-an", "-f", "null", "-"]).stderr
    times = [float(m) for m in re.findall(r"pts_time:([\d.]+)", out) if float(m) > 0.4]
    if not times:
        raise SystemExit(f"no replay start found in {path}")
    if real:
        for a in times:
            if any(abs(b - a - real) < 0.12 for b in times):
                return a
        raise SystemExit(f"no start with an end {real} s after it in {path}: changes at {times[:20]}")
    return times[0]


def with_music(src, music, out):
    """A music version: the game's own music (recorded from the game, levelled) under the short's sound effects,
    faded out over the last 0.8 s. Apps add their own songs when a clip is posted; this is for a ready-made version."""
    d = float(run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", src]).stdout)
    graph = (f"[0:a]volume=0.9[fx];[1:a]atrim=0:{d:.3f},volume=0.7,afade=t=in:d=0.3,afade=t=out:st={d - 0.8:.3f}:d=0.8[m];"
             f"[fx][m]amix=inputs=2:normalize=0:duration=first,alimiter=limit=0.8[a]")
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", src, "-stream_loop", "-1", "-i", music, "-filter_complex", graph,
                    "-map", "0:v", "-map", "[a]", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out], check=True)
    print(json.dumps({"out": out, "music": music}))


def main():
    a = sys.argv[1:]
    if a[0] == "--music":  # python tools/cut_short.py --music IN.mp4 MUSIC.wav OUT.mp4
        return with_music(a[1], a[2], a[3])
    screen, sound, length, out = a[0], a[1], float(a[2]), a[3]
    wide = "--wide" in a
    turn = a[a.index("--turn") + 1] if "--turn" in a else "2"
    skip = float(a[a.index("--skip") + 1]) if "--skip" in a else 0
    silent = sound == "-"  # a rehearsal: picture only
    real = float(a[a.index("--real") + 1]) if "--real" in a else None
    v0 = replay_start(screen, real) + skip
    # (--sound-start T: the sound's first second, given by hand, when its recording holds no clean start to find)
    a0 = 0 if silent else float(a[a.index("--sound-start") + 1]) if "--sound-start" in a else replay_start(sound, real) + skip
    probe = run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", screen]).stdout.strip().split(",")
    w, h = int(probe[0]), int(probe[1])
    if wide:
        cw = min(w, int(h * 16 / 9) // 2 * 2)
        vf = f"crop={cw}:{h}:{(w - cw) // 2}:0,scale=1920:1080:flags=lanczos"
    else:
        cw = int(h * 16 / 9) // 2 * 2  # this much of the screen's width becomes the tall picture's height
        vf = f"crop={cw}:{h}:{(w - cw) // 2}:0,transpose={turn},scale=1080:1920:flags=lanczos"
    report = {"out": out, "screen_start": round(v0, 3), "sound_start": round(a0, 3)}
    if "--check" in a:
        d = run(["ffmpeg", "-hide_banner", "-ss", f"{v0:.3f}", "-t", f"{length:.3f}", "-i", screen, "-vf", "mpdecimate=hi=200:lo=100:frac=0.05", "-an", "-f", "null", "-"]).stderr
        kept = re.findall(r"frame=\s*(\d+)", d)
        report["frames"] = int(length * 60)
        report["distinct"] = int(kept[-1]) if kept else None
    if silent:
        subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-ss", f"{v0:.3f}", "-t", f"{length:.3f}", "-i", screen,
                        "-vf", f"{vf},fps=60,setsar=1", "-an", "-c:v", "libx264", "-preset", "veryfast", "-crf", "23", "-pix_fmt", "yuv420p", out], check=True)
        print(json.dumps(report))
        return
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-ss", f"{v0:.3f}", "-t", f"{length:.3f}", "-i", screen,
                    "-ss", f"{a0:.3f}", "-t", f"{length:.3f}", "-i", sound, "-filter_complex",
                    f"[0:v]{vf},fps=60,setsar=1[v];[1:a]loudnorm=I=-16:TP=-1.5[a]", "-map", "[v]", "-map", "[a]",
                    "-c:v", "libx264", "-preset", "slow", "-crf", "19", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k",
                    "-ar", "48000", "-movflags", "+faststart", out], check=True)
    print(json.dumps(report))


if __name__ == "__main__":
    main()
