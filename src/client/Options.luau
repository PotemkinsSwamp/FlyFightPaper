local Root=game.ReplicatedStorage.FlyFightPaper
local KeyBinds=require(Root.Shared.KeyBinds)
local Options={}
Options.keys={} -- the player's keys as KeyCodes (settings.keys; Settings > Controls)
local function applyKeys(saved)
 for action,key in KeyBinds.current(saved) do Options.keys[action]=Enum.KeyCode[key];Root:SetAttribute("Key_"..action,key) end
end
applyKeys(nil)
-- How the game writes the player's key for `action`.
function Options.keyName(action) return KeyBinds.name(Options.keys[action].Name) end
-- A button's word with your Got it key after it; stays right if the key changes.
function Options.gotItLabel(label,word)
 local function show() label.Text=word.."  ["..Options.keyName("gotIt").."]" end
 Root:GetAttributeChangedSignal("Key_gotIt"):Connect(show);show()
end
-- Graphics quality: the game can't move the player's own Roblox graphics slider, so it turns its own heavier
-- lighting off instead (these Lighting changes stay on this player's screen). Effects counts read the attribute.
local Lighting=game:GetService("Lighting")
-- The room's haze: none on Low graphics, the match look's (RoomLook sets Lighting's MatchHaze) or the place's 0.06.
function Options.haze(quality)
 local air=Lighting:FindFirstChildOfClass("Atmosphere");if air then air.Density=quality=="Low" and 0 or Lighting:GetAttribute("MatchHaze") or 0.06 end
end
local function applyQuality(quality)
 Lighting.GlobalShadows=quality~="Low"
 for _,name in ipairs({"SunRays","Bloom"}) do local effect=Lighting:FindFirstChild(name);if effect then effect.Enabled=quality=="High" end end
 Options.haze(quality)
end
-- Light mode (LightMode) flies on Low; Auto is High without it. LightMode reads the choice from Root's Graphics.
local light,chosen=false,nil
local function setQuality()
 local quality=light and "Low" or chosen=="Auto" and "High" or chosen
 applyQuality(quality);Root:SetAttribute("Quality",quality)
end
function Options.light(on) light=on;if chosen then setQuality() end end
function Options.apply(settings)
 chosen=settings.graphics or "Auto";setQuality();Root:SetAttribute("Graphics",chosen)
 Root:SetAttribute("Sensitivity",math.min(settings.sensitivity,1.8));Root:SetAttribute("SoundVolume",settings.sound);Root:SetAttribute("MusicVolume",settings.music)
 Root:SetAttribute("ReducedShake",settings.reducedShake);Root:SetAttribute("CrosshairColor",settings.crosshairColor);Root:SetAttribute("CrosshairSize",settings.crosshairSize)
 Root:SetAttribute("MatchTips",settings.matchTips~=false)
 Options.settings=settings
 Root:SetAttribute("LaunchThrow",settings.launchThrow~=false) -- the kid's throw when you press LAUNCH (LaunchThrow)
 Root:SetAttribute("ReactMenu",settings.reactMenu~=false) -- the six drawings come up by themselves after a fold (Reactions)
 Root:SetAttribute("AutoFire",settings.autoShoot~=false) -- phones: each gun shoots by itself when its own shots land (CombatController); on until you turn it off
 Root:SetAttribute("FasterOnFire",settings.fasterOnFire~=false) -- phones: the faster gun on the big FIRE button (CombatController)
 applyKeys(settings.keys)
 Root:SetAttribute("StayUpright",settings.stayUpright~=false) -- a plane left upside down rolls upright (FlightRules.upright)
 Root:SetAttribute("LegacyCamera",settings.legacyCamera==true) -- the camera from before 2026-12-24: tips over, loops, shakes and rushes (ChaseCamera, FlightRules.calmAim)
 Root:SetAttribute("Vibration",settings.vibration~=false) -- phones buzz when your shots land (HitFeel)
 Root:SetAttribute("SpeedMatch",settings.speedMatch~=false) -- phones: slow to the enemy you tail (FlightController)
 Root:SetAttribute("AimGuide",settings.aimGuide~=false) -- phones: the aim follows the plane you chase; a mouse: a new player's small pull (FlightController)
 -- phones: where the player moved their buttons (TouchControls; nil = the game's layout)
 Root:SetAttribute("TouchLayout",settings.touchLayout and game:GetService("HttpService"):JSONEncode(settings.touchLayout) or nil)
end
return Options
