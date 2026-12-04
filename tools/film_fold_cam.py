"""Films a real fold (the fold cam) in a running, muted Studio Play (docs/workshop/tools.md; lessons "Filming a camera
move in Play"). Studio's recorder stops at 30 s, so the fold is timed: join, LAUNCH, the human plane's Health held full
until an enemy is within 220 studs, then recording starts and Health drops to 2; when a plane folds it, a 13 s clip is cut
(2 s before the fold, to the end of an untouched 10 s watch) with a contact sheet beside it. A one-pixel mouse nudge keeps the screen awake while it records.
  python tools/film_fold_cam.py STUDIO_ID OUT_FOLDER NAME [--swap] [--refold SECONDS]
--refold asks for the desk that many seconds after the fold (what a tap on "Tap to refold" sends).
--swap first runs src/client/FoldCam.luau's current text in the client (no Play restart; for tuning only)."""
import json, os, shutil, subprocess, sys, threading, time
studio, S, name = sys.argv[1], os.path.abspath(sys.argv[2]), sys.argv[3]
os.makedirs(S, exist_ok=True)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NUDGE = ("Add-Type -AssemblyName System.Windows.Forms; $end=(Get-Date).AddSeconds(30); while((Get-Date) -lt $end){"
         "$p=[System.Windows.Forms.Cursor]::Position; [System.Windows.Forms.Cursor]::Position=New-Object System.Drawing.Point(($p.X+1),$p.Y);"
         "Start-Sleep -Milliseconds 100; [System.Windows.Forms.Cursor]::Position=$p; Start-Sleep -Seconds 15}")
proxy = subprocess.Popen(["python", "studio_mcp_proxy.py", "cmd", "/c", r".\mcp.bat"], cwd=os.path.expandvars(r"%LOCALAPPDATA%\Roblox"),
                         stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
replies, count = {}, [0]
def reader():
    for line in proxy.stdout:
        try:
            m = json.loads(line)
            if "id" in m: replies[m["id"]] = m
        except Exception: pass
threading.Thread(target=reader, daemon=True).start()
def send(m): proxy.stdin.write((json.dumps(m) + "\n").encode()); proxy.stdin.flush()
def call(tool, arguments, timeout=150):
    count[0] += 1; i = count[0]
    send({"jsonrpc": "2.0", "id": i, "method": "tools/call", "params": {"name": tool, "arguments": dict(arguments, studio_id=studio)}})
    start = time.time()
    while i not in replies:
        if time.time() - start > timeout: raise SystemExit("timeout " + tool)
        time.sleep(0.02)
    r = replies.pop(i)
    if "error" in r: raise SystemExit(json.dumps(r["error"])[:800])
    return "".join(c.get("text", "") for c in r["result"].get("content", [])).strip()
count[0] += 1
send({"jsonrpc": "2.0", "id": count[0], "method": "initialize", "params": {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "c", "version": "1"}}})
time.sleep(1.5)
send({"jsonrpc": "2.0", "method": "notifications/initialized"})
def luau(code, where="Client"): return call("execute_luau", {"code": code, "datamodel_type": where})

print(luau('''
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local p = game.Players.LocalPlayer
local me = tostring(p.UserId)
if not p:GetAttribute("InMatch") then Root:WaitForChild("RoundAction"):FireServer("join") end
local plane
for i = 1, 80 do plane = workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(me); if plane then break end; task.wait(0.5) end
if not plane then return "no plane" end
task.wait(2)
return "at " .. tostring(plane:GetAttribute("State"))
'''))
print(luau('''
workspace:SetAttribute("DevFoldNow", false)
if not workspace:GetAttribute("DevFoldLoop") then
  workspace:SetAttribute("DevFoldLoop", true)
  task.spawn(function()
    while true do
      for _, m in workspace.Planes:GetChildren() do
        if (m:GetAttribute("OwnerId") or 0) ~= 0 and m:GetAttribute("State") == "FLYING" then
          if workspace:GetAttribute("DevFoldNow") then
            if (m:GetAttribute("Health") or 0) > 2 then m:SetAttribute("Health", 2) end
          else
            m:SetAttribute("Health", m:GetAttribute("MaxHealth"))
          end
        end
      end
      task.wait(0.1)
    end
  end)
end
return "health loop on"
''', "Server"))
PRE = '''
local Root = game.ReplicatedStorage.FlyFightPaper
local p = game.Players.LocalPlayer
local me = tostring(p.UserId)
local began, flying = os.clock(), nil
while os.clock() - began < 60 do
  local plane = workspace.Planes:FindFirstChild(me)
  local state = plane and plane:GetAttribute("State")
  if state == "DESK" then
    flying = nil
    Root.FlightAction:FireServer("launch")
    task.wait(4.5)
    p:SetAttribute("DevAimLead", nil); p:SetAttribute("DevAimLead", true)
  elseif state == "FLYING" then
    flying = flying or os.clock()
    local near = math.huge
    for _, m in workspace.Planes:GetChildren() do
      if m ~= plane and m:GetAttribute("State") == "FLYING" and m:FindFirstChild("Root") then near = math.min(near, (m.Root.Position - plane.Root.Position).Magnitude) end
    end
    if os.clock() - flying > 5 and near < 220 then return "enemy at " .. math.floor(near) end
  else flying = nil end
  task.wait(0.2)
end
return "no enemy near"
'''
WAIT = '''
local Root = game.ReplicatedStorage.FlyFightPaper
local me = tostring(game.Players.LocalPlayer.UserId)
local began, folded, died = os.clock(), nil, false
local errors = {}
local log = game:GetService("LogService").MessageOut:Connect(function(text, kind) if kind == Enum.MessageType.MessageError then table.insert(errors, text:sub(1, 200)) end end)
local con = Root.CombatEvents.OnClientEvent:Connect(function(events)
  for _, e in events do if e.kind == "death" and e.victimId == me then died = true; if e.killer and e.killerId ~= me then folded = { at = os.clock() - began, killer = e.killer } end end end
end)
while os.clock() - began < 16 and not died do task.wait(0.1) end
if folded and REFOLD then task.delay(REFOLD, function() Root.FlightAction:FireServer("refold") end) end
if folded then task.wait(11.5) end
con:Disconnect(); log:Disconnect()
return game:GetService("HttpService"):JSONEncode({ folded = folded and folded.at, killer = folded and folded.killer, errors = errors, died = died })
'''
info = {}
for attempt in range(4):
    if attempt == 0 and '--swap' in sys.argv:
        src = open(os.path.join(ROOT, 'src', 'client', 'FoldCam.luau'), encoding='utf-8').read().replace('script.Parent.', 'game.Players.LocalPlayer.PlayerScripts.FlyFightPaper.')
        print(luau('pcall(function() game:GetService("RunService"):UnbindFromRenderStep("FoldCam") end)\nlocal old = game.Players.LocalPlayer.PlayerGui:FindFirstChild("FoldCam") if old then old:Destroy() end\nlocal f = workspace.CurrentCamera:FindFirstChild("FoldCamFocus") if f then f:Destroy() end\nlocal FoldCam = (function()\n' + src + '\nend)()\n_G.FoldCam = FoldCam\nFoldCam.start(function() return workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId)) end)\nreturn "hot-swapped"'))
    print(luau(PRE))
    nudge = subprocess.Popen(["powershell", "-NoProfile", "-Command", NUDGE], creationflags=0x08000000)
    print(call("video_capture", {"is_start": True, "datamodel_type": "Client"}))
    luau('workspace:SetAttribute("DevFoldNow", true) return 1', "Server")
    out = luau("local REFOLD = " + (sys.argv[sys.argv.index('--refold') + 1] if '--refold' in sys.argv else 'nil') + "\n" + WAIT)
    video = json.loads(call("video_capture", {"is_start": False, "datamodel_type": "Client"}))["artifacts"]["video"]
    luau('workspace:SetAttribute("DevFoldNow", false) return 1', "Server")
    print(out)
    info = json.loads(out)
    if not isinstance(info, dict): info = {}
    if info.get("folded"): break
luau('game.Players.LocalPlayer:SetAttribute("DevAimLead", nil) return 1')
proxy.kill()
if info.get("folded"):
    full = os.path.join(S, name + "-full.mp4")
    shutil.copy(video, full)
    start = max(0, info["folded"] - 2.0)
    clip = os.path.join(S, name + ".mp4")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{start:.2f}", "-t", "13.4", "-i", full, "-an", "-c:v", "libx264", "-crf", "18", "-pix_fmt", "yuv420p", clip], check=True)
    tile = "fps=2.5,scale=432:-1,drawtext=text='%{pts\\:hms}':x=8:y=8:fontsize=20:fontcolor=yellow:box=1:boxcolor=black@0.7:fontfile='C\\:/Windows/Fonts/arial.ttf',tile=5x6"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", "1.6", "-t", "11.6", "-i", clip, "-vf", tile, "-frames:v", "1", "-q:v", "3", os.path.join(S, name + ".jpg")], check=True)
    print("clip", clip)
