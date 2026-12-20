"""The click check (Alan 2026-12-20): every button of a screen, pressed for real and away from its middle, in a muted Play.
  python .planning/clicks/clicks.py pc|"iPhone 16" [level=N] PAGE [PAGE ...]      (pages: PAGES below)
For each button: how much of its drawn art takes the tap and what steals the rest (MAP), then one real click near a corner
and what changed (nothing = flagged). Also art that is a button elsewhere but not here (FLAT). Never presses a Robux button.
Needs First Fold in Edit; ends its Play and the device simulator by itself."""
import base64, json, os, random, re, subprocess, sys, threading, time
STUDIO, HERE = "bb7e5470-cd37-42ec-9f2d-e796b970f169", os.path.dirname(os.path.abspath(__file__))
END = [float("inf")]  # when to stop by itself (BUDGET seconds), so that the Play is always ended
class TimeUp(Exception): pass
class Link:  # one open line to Studio (tools/studio_cli.py opens a new one for every call)
    def __init__(s):
        s.p = subprocess.Popen(["python", "studio_mcp_proxy.py", "cmd", "/c", r".\mcp.bat"], cwd=os.path.expandvars(r"%LOCALAPPDATA%\Roblox"), stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        s.got, s.n = {}, 1
        threading.Thread(target=s.read, daemon=True).start()
        s.ask("initialize", {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "c", "version": "1"}}); s.send({"jsonrpc": "2.0", "method": "notifications/initialized"})
    def read(s):
        for l in s.p.stdout:
            try: m = json.loads(l)
            except Exception: continue
            if "id" in m: s.got[m["id"]] = m
    def send(s, m): s.p.stdin.write((json.dumps(m) + "\n").encode()); s.p.stdin.flush()
    def ask(s, method, params, wait=60):
        try: return s.ask1(method, params, wait)
        except OSError: s.__init__(); return s.ask1(method, params, wait)  # the line dropped: open a new one
    def ask1(s, method, params, wait):
        if time.time() > END[0]: END[0] = float("inf"); raise TimeUp()
        s.n += 1; n = s.n; s.send({"jsonrpc": "2.0", "id": n, "method": method, "params": params}); t = time.time()
        while n not in s.got:
            if time.time() - t > wait: return {"error": "timeout"}
            time.sleep(.01)
        return s.got.pop(n)
    def tool(s, name, args, out=None):
        r = s.ask("tools/call", {"name": name, "arguments": {"studio_id": STUDIO, **args}}); said = ""
        for c in r.get("result", {}).get("content", []):
            if c.get("type") == "image" and out: open(out, "wb").write(base64.b64decode(c["data"]))
            elif "text" in c: said += c["text"]
        return said or json.dumps(r.get("error", ""))
    def lua(s, code, where="Client"): return s.tool("execute_luau", {"datamodel_type": where, "code": code})
LUA = open(os.path.join(HERE, "clicks.lua"), encoding="utf-8").read()
class Check:
    def __init__(s, device): s.k, s.shift, s.device, s.bad = Link(), 0, device, []
    def run(s, what): return s.k.lua(LUA + "\nreturn " + what)
    def buttons(s): return [json.loads(l) for l in s.run("BUTTONS()").splitlines() if l.startswith("{")]
    def snap(s):
        l = s.run("SNAP()").split("\n"); return l[0], set(l[1:])
    def click(s, x, y, wait=1.0):
        s.k.tool("user_mouse_input", {"datamodel_type": "Client", "actions": [{"action": "moveTo", "x": x + s.shift, "y": y}, {"action": "wait", "wait_time_ms": 90}, {"action": "mouseButtonClick", "mouse_button": "left"}]}); time.sleep(wait)
    def press(s, name, gui="", wait=1.2):  # a button by its name or its words, in its middle (for getting about)
        for b in s.buttons():
            if (b["name"] == name or b["words"] == name) and (not gui or b["gui"] == gui) and b["at"]: s.click(*b["at"], wait); return True
        return False
    def shut(s, base):  # back to where the page starts: close what is on top, like a player would
        for _ in range(5):
            if s.run("OPEN()") == base: return True
            if not any(s.press(n, wait=.9) for n in ("Close", "close", "X", "Back", "ChestBack", "leave", "OK", "Cancel", "Later", "No", "Done", "Keep flying")): return False
        return s.run("OPEN()") == base
    def look(s, label):
        d = os.path.join(HERE, "shots"); os.makedirs(d, exist_ok=True)
        s.k.tool("screen_capture", {"capture_id": "ScreenCapture_%d" % (time.time() * 10 % 1000000)}, os.path.join(d, re.sub(r"\W+", "-", s.device + "-" + label).lower() + ".png"))
    def page(s, label, path=(), skip=(), only="", dry=False):
        """path: how to get here from `base`. skip: names not to press (they leave the place)."""
        base = s.run("OPEN()")
        def there():
            for step in path:
                if callable(step): step(s); continue
                if not s.press(*(step if isinstance(step, tuple) else (step,))): print("   !! can't press", step, "from", s.run("OPEN()")); return False
            return True
        if not there(): s.bad.append((label, "unreachable")); s.look(label + "-unreachable"); s.shut(base); return
        here = s.run("OPEN()"); s.look(label); all_ = [b for b in s.buttons() if not only or b["gui"] == only]
        print("## %s | %s | %d buttons" % (label, here, len(all_)))
        if only:
            leak = s.run("LEAK(%s)" % json.dumps(only))
            if leak: print("   BEHIND taps reach:", leak)
        for l in s.run("FLAT()").splitlines():
            if l: print("   FLAT", l)
        for b in all_:
            tag = "%s/%s %r" % (b["gui"], b["name"], b["words"][:26])
            if b["ok"] < b["n"]: print("   MAP  %-46s %d of %d spots; rest: %s" % (tag, b["ok"], b["n"], b["rest"]))
            if b["high"] > b["n"] * .2: print("   ROBLOX %-44s %d of %d spots lie under Roblox's own buttons" % (tag, b["high"], b["n"])); s.bad.append((label, tag + " under Roblox's buttons"))
            if b["under"]: print("   THROUGH %-43s pressed through: %s" % (tag, b["under"]))
            if min(b["w"], b["h"]) < 30 and s.shift: print("   TINY %-46s %d x %d pt" % (tag, b["w"], b["h"]))
        if dry: print("   ", "; ".join("%s%s %r" % ("R$ " if b["robux"] else "", b["name"], b["words"][:18]) for b in all_)); all_ = []
        for b in all_:
            if b["robux"] or b["name"] in skip or b["words"] in skip or not b["odd"]: continue
            if s.run('HAS(%s, %d, %d)' % (json.dumps(b["name"]), *b["odd"])) != "true":  # an earlier press moved it: start the page again
                s.shut(base); there()
                if s.run('HAS(%s, %d, %d)' % (json.dumps(b["name"]), *b["odd"])) != "true": print("   gone ", b["name"], b["words"][:20]); continue
            _, still = s.snap(); o, was = s.snap(); noise, t0, slow = was ^ still, time.time(), ""
            s.click(*b["odd"], .5)
            while True:
                o2, now = s.snap(); took = time.time() - t0
                if o2 != o or (now ^ was) - noise or took > 3.5: break
                time.sleep(.2)
            if took > 1.6 and took <= 3.5: slow = "  SLOW %.1f s" % took
            if o2 != o: time.sleep(.7); o2, now = s.snap()
            new = [x for x in now - was if x not in noise]; gone = [x for x in was - now if x not in noise]
            tag = "%s/%s %r" % (b["gui"], b["name"], b["words"][:26])
            if o2 != o: print("   ok   %-46s -> %s" % (tag, " ".join(["+" + g for g in o2.split(",") if g not in o.split(",")] + ["-" + g for g in o.split(",") if g not in o2.split(",")]) + slow))
            elif new or gone: print("   ok   %-46s changed: %s" % (tag, "; ".join(x.split("|", 1)[1][:40] for x in (new or gone)[:2]) + slow))
            else: print("   NOTHING %-43s at %s" % (tag, b["odd"])); s.bad.append((label, tag))
            if o2 != here:
                if not s.shut(base if path else here): print("   !! stuck on", s.run("OPEN()"), "after", tag); s.look(label + "-stuck-" + b["name"]); s.bad.append((label, "stuck after " + tag)); return
                if path and not there(): return
        if path and not s.shut(base): print("   !! no way back from", label); s.bad.append((label, "no way back"))
def start(device, level):
    c = Check(device)
    if device != "pc":
        said = c.k.lua('''local s = game:GetService("StudioDeviceSimulatorService")
for _, id in s:GetDeviceListAsync() do local i = s:GetDeviceInfoAsync(id) if i.Name == %s then s:SetDeviceAsync(id) task.wait(.3) pcall(function() s:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft) end) task.wait(.3) return "on" end end return "no such device"''' % json.dumps(device), "Edit")
        if said != "on": sys.exit(said)
    c.k.lua('workspace:SetAttribute("DevMute", true) workspace:SetAttribute("DevAccountLevel", %s) return 1' % (level or "nil"), "Edit"); c.k.tool("start_stop_play", {"is_start": True})
    for _ in range(60):
        time.sleep(.7)
        if c.k.lua('local p = game.Players.LocalPlayer return tostring(p:GetAttribute("ClassroomLoaded")) .. tostring(p.PlayerGui:FindFirstChild("GameMenu") ~= nil)') == "truetrue": break
    time.sleep(3.5)
    if device != "pc": c.shift = float(c.k.lua('local p = Instance.new("ScreenGui") p.ScreenInsets = Enum.ScreenInsets.None p.IgnoreGuiInset = true p.Parent = game.Players.LocalPlayer.PlayerGui task.wait() local x = -p.AbsolutePosition.X p:Destroy() return tostring(x)'))
    return c
def stop(c):
    errors = [l for l in c.k.tool("get_console_output", {}).splitlines() if re.search(r"error|attempt to", l, re.I) and "CoreGuiChat" not in l]
    if errors: print("SCRIPT ERRORS", *errors[-6:], sep="\n   ")
    c.k.tool("start_stop_play", {"is_start": False}); time.sleep(1.5)
    c.k.lua('workspace:SetAttribute("DevMute", nil) workspace:SetAttribute("DevAccountLevel", nil) pcall(function() game:GetService("StudioDeviceSimulatorService"):StopSimulationAsync() end) return 1', "Edit"); c.k.p.kill()
    print("FLAGGED", len(c.bad), *("%s: %s" % b for b in c.bad), sep="\n   ")
if __name__ == "__main__":
    import pages
    args = sys.argv[2:]; level = next((a[6:] for a in args if a.startswith("level=")), None); t = time.time(); c = start(sys.argv[1], level); END[0] = t + float(os.environ.get("BUDGET", 95))
    try:
        c.press("Close", "DailyGiftScreen", 1.5); c.press("OK", "RewardNotice", 1.2)
        for a in args:
            if not a.startswith("level="): pages.PAGES[a](c)
    except TimeUp: print("TIME UP: the rest was not checked")
    finally: END[0] = float("inf"); stop(c); print("%d s" % (time.time() - t))
