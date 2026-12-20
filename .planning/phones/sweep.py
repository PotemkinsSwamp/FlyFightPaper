"""Every menu at one phone's size, in a muted Studio Play of First Fold: a picture of each and what ScreenCheck finds.
  python .planning/phones/sweep.py "Samsung Galaxy A06" [only-this-page ...]
Needs First Fold in Edit (nobody playing). Ends the Play and the device simulator by itself. Never presses a buy button."""
import json, os, re, subprocess, sys, time
STUDIO = "bb7e5470-cd37-42ec-9f2d-e796b970f169"
CLI, HERE = r"D:\FlyFightPaper\tools\studio_cli.py", os.path.dirname(os.path.abspath(__file__))
def tool(name, args, *more):
    r = subprocess.run([sys.executable, CLI, name, json.dumps({"studio_id": STUDIO, **args}), *more], capture_output=True, text=True, encoding="utf-8", env={**os.environ, "FULL": "1", "PYTHONIOENCODING": "utf-8"})
    return (r.stdout or r.stderr).strip()
def lua(code, where="Client"): return tool("execute_luau", {"datamodel_type": where, "code": code})
FIND = '''
local want, inside = %s, %s
local best
for _, b in game.Players.LocalPlayer.PlayerGui:GetDescendants() do
	if b:IsA("GuiButton") and (b.Name == want or (b:IsA("TextButton") and b.Text == want) or (b:FindFirstChild("Label") and b.Label:IsA("TextLabel") and b.Label.Text == want)) then
		local at, ok = b, true
		while at and not at:IsA("ScreenGui") do if at:IsA("GuiObject") and not at.Visible then ok = false end; at = at.Parent end
		if ok and at and at.Enabled and (inside == "" or at.Name == inside) and b.AbsoluteSize.X > 4 then
			if not best or at.DisplayOrder > best[2] then best = { b, at.DisplayOrder } end
		end
	end
end
if not best then return "none" end
local c = best[1].AbsolutePosition + best[1].AbsoluteSize / 2
return string.format("at %%.1f %%.1f", c.X, c.Y)'''
SHIFT, SHOTS = 0, []
def tap(name, inside="", wait=1.2):
    said = lua(FIND % (json.dumps(name), json.dumps(inside)))
    m = re.search(r"at (\S+) (\S+)", said)
    if not m: print("   no button", name, inside, said[:60]) if inside else None; return False
    x, y = float(m[1]) + SHIFT, float(m[2])
    tool("user_mouse_input", {"datamodel_type": "Client", "actions": [{"action": "moveTo", "x": x, "y": y}, {"action": "wait", "wait_time_ms": 120}, {"action": "mouseButtonClick", "mouse_button": "left"}]})
    time.sleep(wait); return True
def look(label):
    f = os.path.join(OUT, label + ".png")
    tool("screen_capture", {"capture_id": "ScreenCapture_%d" % (time.time() * 10 % 1000000)}, f)
    lines = lua("return table.concat(require(game.Players.LocalPlayer.PlayerScripts.FlyFightPaper.ScreenCheck).run(), '\\n')")
    lines = lines.splitlines(); open(f[:-4] + ".txt", "w", encoding="utf-8").write("\n".join(lines))
    print("##", label, "|", lines[0] if lines else "no answer")
    for kind in ("UNDER ROBLOX", "TAP UNDER", "OFF SCREEN", "WORDS OFF"):
        for l in [l for l in lines if l.startswith(kind)][:14]: print("  ", l)
    for kind in ("SMALL TAP", "SMALL TEXT"):
        some = [l[len(kind) + 1:] for l in lines if l.startswith(kind) and "Shadow" not in l]
        if some: print("  ", kind, len(some), "e.g.", "; ".join(some[:4]))
    SHOTS.append((label, f)); return f
device = sys.argv[1]; only = sys.argv[2:]
OUT = os.path.join(HERE, re.sub(r"\W+", "-", device.lower())); os.makedirs(OUT, exist_ok=True)
said = lua('''local s = game:GetService("StudioDeviceSimulatorService")
for _, id in s:GetDeviceListAsync() do local i = s:GetDeviceInfoAsync(id) if i.Name == %s then s:SetDeviceAsync(id) task.wait(.3) pcall(function() s:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft) end) task.wait(.3) return "on " .. i.Width .. "x" .. i.Height end end
local l = {} for _, id in s:GetDeviceListAsync() do table.insert(l, s:GetDeviceInfoAsync(id).Name) end return table.concat(l, ", ")''' % json.dumps(device), "Edit")
print(said)
if not said.startswith("on"): sys.exit(1)
try:
    print(lua('workspace:SetAttribute("DevMute", true) return "muted"', "Edit"))
    print(tool("start_stop_play", {"is_start": True})[:120])
    for _ in range(40):
        time.sleep(1)
        ready = lua('local g = game.Players.LocalPlayer.PlayerGui:FindFirstChild("GameMenu") return tostring(game.Players.LocalPlayer:GetAttribute("ClassroomLoaded")) .. " " .. tostring(g ~= nil)')
        if ready.startswith("true true"): break
    time.sleep(4)
    shape = lua('local p = Instance.new("ScreenGui") p.ScreenInsets = Enum.ScreenInsets.None p.IgnoreGuiInset = true p.Parent = game.Players.LocalPlayer.PlayerGui task.wait() local q, s = p.AbsolutePosition, p.AbsoluteSize p:Destroy() local b = game:GetService("GuiService").TopbarInset return string.format("shift %.0f whole %.0fx%.0f view %s bar %.0f,%.0f to %.0f,%.0f", -q.X, s.X, s.Y, tostring(workspace.CurrentCamera.ViewportSize), b.Min.X, b.Min.Y, b.Max.X, b.Max.Y)')
    print(shape); SHIFT = float(re.search(r"shift (\S+)", shape)[1])
    sys.modules["__main__"].SHIFT = SHIFT; import importlib.util
    spec = importlib.util.spec_from_file_location("pages", os.path.join(HERE, os.environ.get("PAGES", "pages.py"))); pages = importlib.util.module_from_spec(spec); spec.loader.exec_module(pages)
    pages.walk(tap, look, lua, only)
    from PIL import Image, ImageDraw, ImageFont
    for part in range(0, len(SHOTS), 6):
        ims = []
        for label, f in SHOTS[part:part + 6]:
            im = Image.open(f).convert("RGB"); im = im.resize((1000, round(im.height * 1000 / im.width)), Image.LANCZOS)
            ImageDraw.Draw(im).text((300, 4), label, fill=(255, 255, 0), font=ImageFont.truetype("arialbd.ttf", 22), stroke_width=3, stroke_fill=(0, 0, 0)); ims.append(im)
        h = max(i.height for i in ims); sheet = Image.new("RGB", (2000, h * -(-len(ims) // 2)))
        for i, im in enumerate(ims): sheet.paste(im, (i % 2 * 1000, i // 2 * h))
        sheet.save(os.path.join(OUT, "sheet-%d.jpg" % (part // 6 + 1)), quality=88)
    errors = [l for l in tool("get_console_output", {}).splitlines() if re.search(r"error|attempt to|Stack", l, re.I)]
    print("errors:", *errors[-8:], sep="\n")
finally:
    print(tool("start_stop_play", {"is_start": False})[:120]); time.sleep(2)
    print(lua('workspace:SetAttribute("DevMute", nil) game:GetService("StudioDeviceSimulatorService"):StopSimulationAsync() return "simulator off"', "Edit"))
