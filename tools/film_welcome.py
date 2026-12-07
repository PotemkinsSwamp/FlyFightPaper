"""Films the welcome chest (src/client/WelcomeChest.luau) frame by frame in Studio Play: python tools/film_welcome.py OUT.mp4 [FPS=20]
Studio captures only ~1 frame a second, so the moment's clock is held (workspace DevWelcomeTime) at each step; the tap
happens by itself and nothing is opened (the normal chest opening follows in the game). No sound: Studio films none.
Before running: workspace DevMute set in Edit, Play started, the main menu showing. Alan's OK first if he's at the PC."""
import base64, json, os, subprocess, sys, tempfile, threading, time
out = sys.argv[1]
fps = int(sys.argv[2]) if len(sys.argv) > 2 else 20
p = subprocess.Popen(["python", "studio_mcp_proxy.py", "cmd", "/c", r".\mcp.bat"], cwd=os.path.expandvars(r"%LOCALAPPDATA%\Roblox"),
                     stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
replies, n = {}, [0]
def reader():
    for l in p.stdout:
        try:
            m = json.loads(l)
            if "id" in m: replies[m["id"]] = m
        except Exception: pass
threading.Thread(target=reader, daemon=True).start()
def send(m): p.stdin.write((json.dumps(m) + "\n").encode()); p.stdin.flush()
def call(method, params, timeout=60):
    n[0] += 1; i = n[0]
    send({"jsonrpc": "2.0", "id": i, "method": method, "params": params})
    t = time.time()
    while i not in replies:
        if time.time() - t > timeout: return None
        time.sleep(0.01)
    return replies.pop(i)
call("initialize", {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "film", "version": "1"}})
send({"jsonrpc": "2.0", "method": "notifications/initialized"})
studios = json.loads(call("tools/call", {"name": "list_roblox_studios", "arguments": {}})["result"]["content"][0]["text"])["studios"]
sid = next(s["id"] for s in studios if "FlyFightPaper" in s["name"])
def lua(code, timeout=60):
    r = call("tools/call", {"name": "execute_luau", "arguments": {"studio_id": sid, "datamodel_type": "Client", "code": code}}, timeout)
    return " ".join(c.get("text", "") for c in (r or {}).get("result", {}).get("content", [])) or "TIMEOUT"
ends = lua(r"""
workspace:SetAttribute("DevWelcomeEnds", nil); workspace:SetAttribute("DevWelcomeTime", 0)
workspace:SetAttribute("DevWelcomeChest", os.clock())
local t0 = os.clock()
while not workspace:GetAttribute("DevWelcomeEnds") and os.clock() - t0 < 20 do task.wait(0.2) end
return tostring(workspace:GetAttribute("DevWelcomeEnds"))
""", 40)
print("ends at", ends)
if "nil" in ends or "TIMEOUT" in ends: p.kill(); sys.exit("the welcome chest didn't start: is Play running?")
total = int(float(ends.split()[-1]) * fps)
frames = tempfile.mkdtemp()
for k in range(total):
    lua(f'workspace:SetAttribute("DevWelcomeTime", {k / fps:.3f}); task.wait(0.12); return 1')
    r = call("tools/call", {"name": "screen_capture", "arguments": {"studio_id": sid, "capture_id": f"ScreenCapture_{k}"}})
    for c in (r or {}).get("result", {}).get("content", []):
        if c.get("type") == "image": open(os.path.join(frames, f"f_{k:03d}.jpg"), "wb").write(base64.b64decode(c["data"]))
lua('workspace:SetAttribute("DevWelcomeTime", nil); workspace:SetAttribute("DevWelcomeChest", nil); workspace:SetAttribute("DevWelcomeEnds", nil); return 1')
p.kill()
print("frames in", frames)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", str(fps), "-i", os.path.join(frames, "f_%03d.jpg"),
                "-vf", "crop=trunc(iw/2)*2:trunc(ih/2)*2", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", out], check=True)
print("wrote", out)
