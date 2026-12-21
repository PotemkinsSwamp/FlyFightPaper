"""Wire up the local dev inspector in the Update 1 builder only."""
from pathlib import Path
HERE=Path(__file__).resolve().parent
def install(module,patch):
    def put(name,old,new):
        patch(module(name),old,new)
    state="Controller.state = { aim = nil, aimUp = nil, aimOverride = nil }"
    code=(HERE/'DevOrbit.luau').read_text(encoding='utf8')
    put("FlightController",state,state+"\nController.state.orbit=(function()\n"+code+"\nend)()")
    put("FlightController","if os.clock() - lockedAt < 0.1 then delta = Vector2.zero end",
        "if state.orbit.blocksAim() or os.clock() - lockedAt < 0.1 then delta = Vector2.zero end")
    put("FlightController","local eye = workspace.CurrentCamera.CFrame.Position\n\t\t\tlocal range = state.leadPoint",
        "local eye = state.orbit.eye or workspace.CurrentCamera.CFrame.Position\n\t\t\tlocal range = state.leadPoint")
    put("CombatController","if input.UserInputType==Enum.UserInputType.MouseButton2 or input.KeyCode==Enum.KeyCode.ButtonL2 then return 2 end",
        "if input.KeyCode==Enum.KeyCode.ButtonL2 or (input.UserInputType==Enum.UserInputType.MouseButton2 and not FlightState.orbit.ownsRightClick()) then return 2 end")
    # Release a button that was already held when orbit was switched on.
    anchor="Input.InputEnded:Connect(function(input)\n  local which=groupFor(input)"
    put("CombatController",anchor,anchor+"""
  if input.UserInputType==Enum.UserInputType.MouseButton2 and held[2] then which=2 end""")
    put("ChaseCamera","function Camera.start(getPlane)","function Camera.start(getPlane)\n    FlightState.orbit.start()")
    put("ChaseCamera","local camera = workspace.CurrentCamera","""local camera = workspace.CurrentCamera
        if not body or plane:GetAttribute("Pinned") then FlightState.orbit.suspend() end""")
    normal="airstream(camera, dt, Air.scale(air, overspeed, plane:GetAttribute(\"Boosting\") == true))"
    put("ChaseCamera",normal,"""if not remains and not Deaths.dying(plane) and FlightState.orbit.view(plane,body,camera,dt,params) then
            airstream(camera,dt,0)
            return
        end
        FlightState.orbit.suspend()
        """+normal)
    menu="for _, category in categories do\n\t\t\t\ttable.insert(rows,"
    put("DevTools",menu,"""local orbit=FlightState.orbit
            if orbit.available() then
                table.insert(rows, {
                    text = orbit.enabled() and "Orbit camera  [V]   ON" or "Orbit camera  [V]   OFF",
                    colour = orbit.enabled() and OPEN or BLUE,
                    press = function()
                        orbit.set(not orbit.enabled())
                        list.Visible=false
                    end,
                })
            end
            """+menu)
    put("DevTools","corner.Activated:Connect(function()", """player:GetAttributeChangedSignal("DevOrbit"):Connect(function()
        if list.Visible and not open then task.defer(draw) end
    end)
    corner.Activated:Connect(function()""")

def refresh(raw):
    """Refresh the desk controls in both the existing and freshly composed trials."""
    import re
    assert b'<string name="Name">MapRotation</string>' in raw
    def change(label,edit):
        nonlocal raw
        name=f'<string name="Name">{label}</string>'.encode()
        assert raw.count(name)==1
        at=raw.index(name)
        start=raw.rindex(b'<Properties>',0,at)
        end=raw.index(b'</Properties>',at)
        m=re.search(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',raw[start:end],re.S)
        data=edit(m[1].decode().replace('\r','')).encode()
        assert b']]>' not in data
        if data!=m[1]:
            raw=raw[:start+m.start(1)]+data+raw[start+m.end(1):]
    def orbit(s):
        marker="Controller.state.orbit=(function()\n"
        begin=s.index(marker)+len(marker)
        return s[:begin]+(HERE/'DevOrbit.luau').read_text(encoding='utf8').rstrip()+s[s.index('\nend)()',begin):]
    def panel(s):
        first='            -- Checkmate desk preview'
        tail='            for _, category in categories do'
        i=s.index(tail,s.index('Orbit camera  [V]'))
        start=s.index(first) if first in s else i
        s=s[:start]+"""            -- Checkmate desk preview
            local planes=workspace:FindFirstChild("Planes")
            local mine=planes and planes:FindFirstChild(tostring(player.UserId))
            if studio and game.PlaceId==0 and mine and mine:GetAttribute("State")=="DESK"
                and mine:GetAttribute("Skin")=="skin_crown" then
                table.insert(rows,{
                    text="Replay Checkmate slam",
                    colour=OPEN,
                    press=function()
                        list.Visible=false
                        require(Root.Trial.Checkmate).replay()
                    end,
                })
            end
            addStreakTest(rows)
"""+s[i:]
        first='    -- Event Horizon streak control'
        draw='\tlocal function draw()'
        at=s.index(draw)
        start=s.index(first) if first in s else at
        s=s[:start]+"""    -- Event Horizon streak control
    local function streakPlane()
        if not studio or game.PlaceId~=0 or not player:GetAttribute("Dev") then return end
        local planes=workspace:FindFirstChild("Planes")
        local plane=planes and planes:FindFirstChild(tostring(player.UserId))
        if plane and plane:GetAttribute("Skin")=="skin_nova" then return plane end
    end
    local function streakTest()
        local plane=streakPlane()
        if plane then
            list.Visible=false
            plane:SetAttribute("NovaReplayAt",os.clock())
        end
    end
    local function addStreakTest(rows)
        if streakPlane() then
            table.insert(rows,{text="Test 8-fold streak [J]",colour=OPEN,press=streakTest})
        end
    end
    if studio and game.PlaceId==0 and not initialCategory then
        local shortcut=Input.InputBegan:Connect(function(key,processed)
            if not processed and key.KeyCode==Enum.KeyCode.J and not Input:GetFocusedTextBox() then
                streakTest()
            end
        end)
        gui.Destroying:Once(function() shortcut:Disconnect() end)
    end
"""+s[at:]
        marker='if open.name=="Looks" then addStreakTest(rows) end'
        if marker not in s:
            slot='for _, row in open.rows do'
            assert s.count(slot)==1
            s=s.replace(slot,marker+'\n\t\t\t'+slot)
        return s
    change('FlightController',orbit)
    change('DevTools',panel)
    return raw
