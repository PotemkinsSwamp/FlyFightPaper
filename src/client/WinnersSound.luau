-- The winners' moment's sound (Alan 2026-11-21, docs/decisions/2026-11-21-winners-sound-dramatic.md; the bell tower 2027-01-02): dramatic, not a
-- party. Nothing plays on the way up the tower; its bell rings as each of the three lands, 1st's the deepest and loudest; the music only
-- arrives after that, plays under the emotes, steps down for the results card and is gone before the vote lap. Times are seconds from "Pencils
-- down!" and match WinnersCutscene's own (banner 2.2, the way up 1.8, then 3rd 4.6, 2nd 5.6, 1st 6.6; card 17-27).
-- Uses Roblox's newer audio objects (AudioPlayer wired to the speakers): they also play in Studio's Edit mode, so
-- the same mix can be heard there (`WinnersSound.play(WinnersSound.TRACKS.boss)` from the command bar).
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local WinnersSound = {}
-- The winners' songs (all APM, licensed for Roblox games), a random one each round: `id`, `from` (the second it starts
-- at: where the song hits hardest) and `gain` (how much louder, so all sound as loud as each other).
-- Alan's picks by ear 2026-12-21, when the game's music became 8-bit: "pizazz and oomph".
WinnersSound.TRACKS = {
	boss = { id = 1837768323, from = 39.3, gain = 1.4 }, -- Final Boss (a)
	gym = { id = 1837351072, from = 38.4 }, -- At the Gym
	cheat = { id = 1837351012, from = 0.25 }, -- Cheat Code
	jump = { id = 1837351212, from = 63.65 }, -- Jump and Run
	dropping = { id = 9048375035, from = 101.05, gain = 1.35 }, -- All Dropping 8 Bit Beats
}
local lastSong
-- A random song, never the same one twice in a row.
function WinnersSound.pick()
	local songs = {}
	for name in WinnersSound.TRACKS do
		if name ~= lastSong then table.insert(songs, name) end
	end
	lastSong = songs[math.random(#songs)]
	return lastSong
end
local BELL, STRUCK = 9113803790, 0.1 -- PSE "Church Bells 3", a single stroke of a church bell; seconds into it that it is struck
local HALL_DECAY, HALL_WET = 2.6, -6 -- the big room round it: the seconds it rings on and how loud that is beside the bell itself (dB)
local FIRST_LANDS = 6.5
local MUSIC_AFTER = 0.5 -- 1st's stroke lands in the quiet, then the music

-- Each cue: a sound, then its volume at points in time (straight lines between them). It starts at the first point
-- and stops at the last.
-- roof: a duel's winners on their roof (DuelRoof): the seconds until the end card. The music from the start, no bell; quieter under the card.
local function cues(track, roof)
	-- The music sits in the background, under the emotes' sounds (Alan 2026-11-21: at 0.5 it drowned them).
	local gain = track.gain or 1
	if roof then return { { track.id, { 0, 0 }, { 0.15, 0.24 * gain }, { roof, 0.24 * gain }, { roof + 0.8, 0.1 * gain }, { roof + 14, 0.1 * gain }, { roof + 18, 0 } } } end
	local list = { { track.id, { FIRST_LANDS + MUSIC_AFTER, 0.2 * gain }, { 17, 0.2 * gain }, { 18, 0.14 * gain }, { 23.5, 0.14 * gain }, { 26, 0 } } }
	-- A stroke of the bell for each of them, a second apart: lower and louder towards 1st.
	for place, stroke in { { 0.95, 0.72 }, { 0.7, 0.9 }, { 0.6, 1 } } do
		local at = FIRST_LANDS - (place - 1) - STRUCK / stroke[2]
		table.insert(list, { BELL, { at, stroke[1] }, { at + 4, stroke[1] }, speed = stroke[2] })
	end
	return list
end

local function volumeAt(keys, t)
	for i = 3, #keys do
		local a, b = keys[i - 1], keys[i]
		if t <= b[1] then return a[2] + (b[2] - a[2]) * math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1) end
	end
	return 0
end

-- Plays the whole mix with `track` as the winners' music: the song follows the Music slider, the crowd the Sound
-- slider. Returns a function that stops it early.
function WinnersSound.play(track, roof)
	local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
	local folder = Instance.new("Folder")
	folder.Name = "WinnersSound"
	local speakers = Instance.new("AudioDeviceOutput")
	speakers.Parent = folder
	local hall = Instance.new("AudioReverb") -- the bell goes through it; the music does not
	hall.DecayTime, hall.WetLevel = HALL_DECAY, HALL_WET
	hall.Parent = folder
	local out = Instance.new("Wire")
	out.SourceInstance, out.TargetInstance = hall, speakers
	out.Parent = hall
	local live = {}
	for _, keys in cues(track, roof) do
		local player = Instance.new("AudioPlayer")
		player.Asset = "rbxassetid://" .. keys[1]
		player.Volume = 0
		if keys.speed then player.PlaybackSpeed = keys.speed elseif track.from then player.TimePosition = track.from end
		player.Parent = folder
		local wire = Instance.new("Wire")
		wire.SourceInstance, wire.TargetInstance = player, keys.speed and hall or speakers
		wire.Parent = player
		table.insert(live, { player = player, keys = keys })
	end
	folder.Parent = SoundService
	local start, connection = os.clock(), nil
	local function stop()
		connection:Disconnect()
		folder:Destroy()
	end
	connection = RunService.Heartbeat:Connect(function()
		local t, left = os.clock() - start, false
		for _, cue in live do
			local scale = Root:GetAttribute(cue.keys[1] == track.id and "MusicVolume" or "SoundVolume") or 1
			local first, last = cue.keys[2][1], cue.keys[#cue.keys][1]
			if t < last then left = true end
			if t >= first and t < last and not cue.started then
				cue.started = true
				cue.player:Play()
			end
			cue.player.Volume = volumeAt(cue.keys, t) * scale
			if t >= last and cue.player.IsPlaying then cue.player:Stop() end
		end
		if not left then stop() end
	end)
	return stop
end

return WinnersSound
