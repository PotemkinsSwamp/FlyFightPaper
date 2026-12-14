"""Cut one Director replay recording into a social clip (marketing lane; docs/systems/director.md).

    python tools/cut_clip.py RAW.mp4 TRACK.txt LENGTH OUT.mp4 [--wide] [--slow A-B] [--trim A-B]
    python tools/cut_clip.py --join OUT.mp4 PIECE1.mp4 PIECE2.mp4 ...   (a clip filmed in pieces, end to end)
    python tools/cut_clip.py --endcard IN.mp4 OUT.mp4   (the game's title art fades in over the last 1.8 s)

RAW is Studio's video_capture of a replay (it starts on the hangar screen a few seconds before the replay). The replay's
first frame is found as the first big picture change. TRACK is the hero's screen x logged during the replay
("t,x,onscreen;..." from the Director's track), used to keep the plane inside a tall 9:16 crop. LENGTH is the replay's
length in seconds. --wide makes a 16:9 cut instead. --trim keeps only seconds A-B of the replay. --slow plays seconds
A-B of the replay (after trim) at half speed (sound pitched down with it, like a slowed recording).
Sound: the game's own effects (music was off in Play), levelled to -16 LUFS for phones.
"""
import json, re, subprocess, sys, tempfile
from pathlib import Path

W, H = 2176, 800  # Studio's capture size on this PC (the viewport)


def replay_start(raw):
    """Seconds into RAW where the replay's first frame shows (the hangar screen before it is still)."""
    out = subprocess.run(["ffmpeg", "-hide_banner", "-i", raw, "-t", "15", "-vf", "select='gt(scene,0.25)',showinfo", "-f", "null", "-"],
                         capture_output=True, text=True).stderr
    times = [float(m) for m in re.findall(r"pts_time:([\d.]+)", out)]
    times = [t for t in times if t > 0.5]
    if not times:
        raise SystemExit("no replay start found")
    return times[0]


def centres(track, crop_w):
    """Smoothed crop left edge per 1/30 s; a jump over 150 px is a camera cut (no smoothing across it)."""
    pts = [tuple(float(v) for v in s.split(",")) for s in track.strip().split(";") if s]
    pts = [(t, x) for t, x, on in pts if x >= 0]
    shots, cur = [], [pts[0]]
    for p in pts[1:]:
        if abs(p[1] - cur[-1][1]) > 150:
            shots.append(cur); cur = []
        cur.append(p)
    shots.append(cur)
    def at(t):
        for s in shots:
            if s[0][0] - 0.03 <= t <= s[-1][0] + 0.06 or s is shots[-1]:
                near = [x for tt, x in s if abs(tt - t) <= 0.35] or [min(s, key=lambda p: abs(p[0] - t))[1]]
                return sum(near) / len(near)
        return W / 2
    return lambda t: int(min(max(at(t) - crop_w / 2, 0), W - crop_w))


def join(out, parts):
    """Pieces of one clip (each already cut) end to end, sound levelled again as one."""
    n = len(parts)
    inputs = sum((["-i", str(Path(x).resolve())] for x in parts), [])
    graph = "".join(f"[{i}:v][{i}:a]" for i in range(n)) + f"concat=n={n}:v=1:a=1[v][a0];[a0]loudnorm=I=-16:TP=-1.5[a]"
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *inputs, "-filter_complex", graph, "-map", "[v]",
                    "-map", "[a]", "-c:v", "libx264", "-preset", "slow", "-crf", "21", "-pix_fmt", "yuv420p", "-r", "30",
                    "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-movflags", "+faststart", out], check=True)
    print(json.dumps({"out": out, "pieces": n}))


TITLE = Path(__file__).resolve().parents[1] / "assets/ui/mainmenu/ready/title.png"  # the game's own title art


def endcard(src, out, hold=1.8, still=1.2):
    """The game's name at the end: the last frame is held `still` seconds and the title art fades in over the last
    `hold` seconds, so it covers little of the action (the first version hid the final folds; review 1, 2026-12-15)."""
    probe = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height:format=duration",
                            "-of", "default=nw=1:nk=1", src], capture_output=True, text=True).stdout.split()
    width, height, d = int(probe[0]), int(probe[1]), float(probe[2]) + still
    share = 0.86 if height > width else 0.45  # (tall: most of the width; wide: under half)
    graph = (f"[0:v]tpad=stop_mode=clone:stop_duration={still}[f];[0:a]apad=pad_dur={still}[a];"
             f"[1]scale={int(width * share)}:-1,format=rgba,fade=in:st=0:d=0.35:alpha=1,setpts=PTS+{d - hold:.3f}/TB[t];"
             f"[f][t]overlay=(W-w)/2:(H-h)*0.86:eof_action=pass[v]")  # (low, clear of the plane)
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", src, "-loop", "1", "-t", f"{hold}", "-i", str(TITLE),
                    "-filter_complex", graph, "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-preset", "slow", "-crf", "21",
                    "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out], check=True)


def main():
    args = sys.argv[1:]
    if args[0] == "--endcard":  # python tools/cut_clip.py --endcard IN.mp4 OUT.mp4
        return endcard(args[1], args[2])
    if args[0] == "--join":  # python tools/cut_clip.py --join OUT.mp4 PIECE1.mp4 PIECE2.mp4 ...
        return join(args[1], args[2:])
    raw, track, length, out = args[0], Path(args[1]).read_text(), float(args[2]), args[3]
    wide = "--wide" in args
    trim = [float(v) for v in args[args.index("--trim") + 1].split("-")] if "--trim" in args else [0, length]
    slow = [float(v) for v in args[args.index("--slow") + 1].split("-")] if "--slow" in args else None
    start = replay_start(raw)
    crop_w = 1422 if wide else 450
    left = centres(track, crop_w)
    with tempfile.TemporaryDirectory() as tmp:
        cmds = Path(tmp) / "crop.txt"
        n = int((trim[1] - trim[0]) * 30) + 2
        cmds.write_text("".join(f"{i / 30:.4f} crop x {left(trim[0] + i / 30)};\n" for i in range(n)))
        size = "1920:1080" if wide else "1080:1920"
        v = (f"[0:v]fps=30,setpts=PTS-STARTPTS,sendcmd=f=crop.txt,"  # (ffmpeg runs in tmp: no drive colon to escape)
             f"crop={crop_w}:{H}:{left(trim[0])}:0")
        post = f"scale={size}:flags=lanczos,unsharp=5:5:0.6,setsar=1"
        a = "[0:a]asetpts=PTS-STARTPTS"
        if slow:
            a0, a1 = slow[0] - trim[0], slow[1] - trim[0]
            vf = (f"{v},split=3[v1][v2][v3];[v1]trim=0:{a0},setpts=PTS-STARTPTS[p1];"
                  # half speed, in-between frames blended (doubling looked choppy at 15 fps; motion-estimated frames warped the paper shreds)
                  f"[v2]trim={a0}:{a1},setpts=PTS-STARTPTS,minterpolate=fps=60:mi_mode=blend,"
                  f"setpts=2*PTS,fps=30[p2];[v3]trim={a1},setpts=PTS-STARTPTS[p3];"
                  f"[p1][p2][p3]concat=n=3:v=1:a=0,{post}[v]")
            af = (f"{a},asplit=3[a1][a2][a3];[a1]atrim=0:{a0},asetpts=PTS-STARTPTS[q1];"
                  f"[a2]atrim={a0}:{a1},asetpts=PTS-STARTPTS,asetrate=24000,aresample=48000[q2];"
                  f"[a3]atrim={a1},asetpts=PTS-STARTPTS[q3];[q1][q2][q3]concat=n=3:v=0:a=1,loudnorm=I=-16:TP=-1.5[a]")
        else:
            vf, af = f"{v},{post}[v]", f"{a},loudnorm=I=-16:TP=-1.5[a]"
        subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-ss", f"{start + trim[0]:.3f}",
                        "-t", f"{trim[1] - trim[0]:.3f}", "-i", str(Path(raw).resolve()), "-filter_complex", f"{vf};{af}",
                        "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-preset", "slow", "-crf", "21",
                        "-pix_fmt", "yuv420p", "-r", "30", "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
                        "-movflags", "+faststart", str(Path(out).resolve())], check=True, cwd=tmp)
    print(json.dumps({"out": out, "replay_start": start, "wide": wide}))


if __name__ == "__main__":
    main()
