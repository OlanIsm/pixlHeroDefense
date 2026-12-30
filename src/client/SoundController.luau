--!strict

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SoundController = {}

-- Custom Creator Store SFX (auto-reads from SoundService.SFX with verified SoundId fallbacks!)
local SOUNDS = {
	Click       = "rbxassetid://139719503904449", -- UI_3_Clicks_02_Hover
	Hover       = "rbxassetid://133216848606395", -- ui simple button hover
	Close       = "rbxassetid://88442833509532",  -- ui-simple-button-click
	CoinCollect = "rbxassetid://607665037",       -- coins_get
	CoinDrop    = "rbxassetid://107132538017055", -- coins-sound-effect-1-full-pack
	CoinBounce  = "rbxassetid://128870158953504", -- drop-coin (per jumping coin hitting ground!)
	Buy         = "rbxassetid://130452529897520", -- Buy SFX
	Error       = "rbxassetid://137327891291996", -- duolingo wrong
	RngRoll     = "rbxassetid://70482547486758",  -- rng roll
	RollEnd     = "rbxassetid://116393804286896", -- rollEnd
	LeverPull      = "rbxassetid://116629685710370", -- Doors Hotel Lever Pull
	CountUp        = "rbxassetid://124541655253143", -- counting up sound effect
	BuyMoney       = "rbxassetid://111553084702267", -- Buy money sfx
	CartoonFalling = "rbxassetid://170297200",       -- Cartoon Falling (6.19s whistle!)
	FallDamage     = "rbxassetid://121870043011805", -- Fall Damage impact splat!
	ModalPop       = "rbxassetid://139719503904449", -- soft UI click on modal open
	Chime       = "rbxasset://sounds/victory.wav",
	Shoot       = "rbxasset://sounds/switch.wav",
}

local SFX_NAME_MAP: { [string]: string } = {
	Click       = "UI_3_Clicks_02_Hover",
	Hover       = "ui simple button hover",
	Close       = "ui-simple-button-click",
	CoinCollect = "coins_get",
	CoinDrop    = "coins-sound-effect-1-full-pack",
	CoinBounce  = "drop-coin",
	Buy         = "Buy SFX",
	Error       = "duolingo wrong",
	RngRoll     = "rng roll",
	RollEnd     = "rollEnd",
	LeverPull      = "Doors Hotel Lever Pull",
	CountUp        = "counting up sound effect",
	BuyMoney       = "Buy money sfx",
	CartoonFalling = "Cartoon Falling",
	FallDamage     = "Fall Damage",
}

local function resolveSoundId(key: string): string
	local sfxFolder = SoundService:FindFirstChild("SFX")
	local targetName = SFX_NAME_MAP[key]
	if sfxFolder and targetName then
		local s = sfxFolder:FindFirstChild(targetName)
		if s and s:IsA("Sound") and s.SoundId ~= "" then
			return s.SoundId
		end
	end
	return SOUNDS[key] or SOUNDS.Click
end

-- Fallback list of the 5 inserted Jazz background tracks (auto-discovers any tracks in SoundService.BGMPlaylist first!)
local DEFAULT_JAZZ_TRACKS: { { Name: string, SoundId: string } } = {
	{ Name = "Peaceful Jazz Instrumental", SoundId = "rbxassetid://140451602298798" },
	{ Name = "Relaxing Elevator Jazz", SoundId = "rbxassetid://115115619185822" },
	{ Name = "Smooth Jazz Piano & Trumpet", SoundId = "rbxassetid://101443293051695" },
	{ Name = "Soft Jazz of the Espresso Machine", SoundId = "rbxassetid://138532500892337" },
	{ Name = "Easy Listening Positive Jazz", SoundId = "rbxassetid://79463407625396" },
}

local MAX_BGM_VOLUME = 0.56 -- Comfortable ceiling so Jazz stays cozy & never drowns SFX

local sfxEnabled = true
local musicEnabled = true
local musicVolumeNorm = 0.50 -- 0..1 slider (0.50 -> ~0.28 actual Sound.Volume)
local cinematicDuckFactor = 1.0
local lastShootSound = 0

local playlist: { Sound } = {}
local trackIdx = 0
local activeSound: Sound? = nil
local bgmToken = 0
local bgmStarted = false
local trackChangedListeners: { (string) -> () } = {}

local function notifyTrackChanged(name: string)
	for _, cb in ipairs(trackChangedListeners) do
		task.spawn(cb, name)
	end
end

local function targetBgmVolume(): number
	if not musicEnabled then return 0 end
	return math.clamp(musicVolumeNorm, 0, 1) * MAX_BGM_VOLUME * cinematicDuckFactor
end

local function shuffleList(list: { Sound })
	for i = #list, 2, -1 do
		local j = math.random(1, i)
		list[i], list[j] = list[j], list[i]
	end
end

local function gatherPlaylist()
	table.clear(playlist)
	local folder = SoundService:FindFirstChild("BGMPlaylist")
	if folder then
		for _, ch in ipairs(folder:GetChildren()) do
			if ch:IsA("Sound") and ch.SoundId ~= "" then
				ch.Looped = false
				ch:Stop()
				ch.Volume = 0
				table.insert(playlist, ch)
			end
		end
	end

	-- Fallback if SoundService.BGMPlaylist wasn't saved yet
	if #playlist == 0 then
		local fbFolder = Instance.new("Folder")
		fbFolder.Name = "ClientBGMPlaylist"
		fbFolder.Parent = SoundService
		for _, item in ipairs(DEFAULT_JAZZ_TRACKS) do
			local s = Instance.new("Sound")
			s.Name = item.Name
			s.SoundId = item.SoundId
			s.Looped = false
			s.Volume = 0
			s.Parent = fbFolder
			table.insert(playlist, s)
		end
	end

	shuffleList(playlist)
end

local function playNextTrack()
	if #playlist == 0 then return end
	bgmToken += 1
	local myToken = bgmToken

	if activeSound and activeSound.IsPlaying then
		local prev = activeSound
		TweenService:Create(prev, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Volume = 0,
		}):Play()
		task.delay(0.48, function()
			if prev ~= activeSound then
				prev:Stop()
			end
		end)
	end

	trackIdx += 1
	if trackIdx > #playlist then
		shuffleList(playlist)
		trackIdx = 1
	end

	local nextSound = playlist[trackIdx]
	activeSound = nextSound
	notifyTrackChanged(nextSound.Name)

	nextSound.TimePosition = 0
	nextSound.Volume = 0
	nextSound:Play()

	if musicEnabled then
		TweenService:Create(nextSound, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Volume = targetBgmVolume(),
		}):Play()
	end

	local endedConn: RBXScriptConnection? = nil
	endedConn = nextSound.Ended:Connect(function()
		if endedConn then
			endedConn:Disconnect()
			endedConn = nil
		end
		if bgmToken == myToken then
			task.delay(0.4, function()
				if bgmToken == myToken then
					playNextTrack()
				end
			end)
		end
	end)

	-- Watchdog: if a track fails to load or finishes silently, gracefully move on
	task.delay(6.0, function()
		if bgmToken == myToken and activeSound == nextSound then
			if not nextSound.IsLoaded and not nextSound.IsPlaying then
				if endedConn then endedConn:Disconnect() end
				playNextTrack()
			end
		end
	end)
end

function SoundController.StartBGM()
	if bgmStarted then return end
	bgmStarted = true
	gatherPlaylist()
	if #playlist > 0 then
		task.defer(playNextTrack)
	end
end

function SoundController.SkipTrack()
	if not bgmStarted then
		SoundController.StartBGM()
		return
	end
	playNextTrack()
end

function SoundController.SetMusicEnabled(enabled: boolean)
	musicEnabled = enabled
	if activeSound then
		TweenService:Create(activeSound, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Volume = targetBgmVolume(),
		}):Play()
	end
end

function SoundController.IsMusicEnabled(): boolean
	return musicEnabled
end

function SoundController.SetMusicVolume(norm01: number)
	musicVolumeNorm = math.clamp(norm01, 0, 1)
	if musicVolumeNorm > 0 and not musicEnabled then
		musicEnabled = true
	end
	if activeSound then
		TweenService:Create(activeSound, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Volume = targetBgmVolume(),
		}):Play()
	end
end

function SoundController.SetCinematicDuck(ducked: boolean)
	cinematicDuckFactor = if ducked then 0.10 else 1.0
	if activeSound then
		TweenService:Create(activeSound, TweenInfo.new(if ducked then 0.35 else 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Volume = targetBgmVolume(),
		}):Play()
	end
end

function SoundController.GetMusicVolume(): number
	return musicVolumeNorm
end

function SoundController.SetSfxEnabled(enabled: boolean)
	sfxEnabled = enabled
end

function SoundController.IsSfxEnabled(): boolean
	return sfxEnabled
end

function SoundController.GetCurrentTrackName(): string
	return if activeSound then activeSound.Name else "Jazz Playlist"
end

function SoundController.OnTrackChanged(cb: (string) -> ())
	table.insert(trackChangedListeners, cb)
end

local function getListenerPosition(): Vector3?
	local plr = Players.LocalPlayer
	local char = if plr then plr.Character else nil
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if hrp and hrp:IsA("BasePart") then
		return hrp.Position
	end
	local cam = Workspace.CurrentCamera
	return if cam then cam.CFrame.Position else nil
end

local function playOneShot(soundId: string, volume: number, pitch: number?)
	if not sfxEnabled or volume <= 0.002 then return end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = soundId
		s.Volume = volume
		s.PlaybackSpeed = pitch or 1.0
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, 3.0)
	end)
end

-- Strict proximity spatial one-shot: completely silent past maxDist (even within the same plot!)
local function playSpatialOneShot(soundId: string, worldPos: Vector3?, maxVolume: number, pitch: number?, maxDist: number)
	if not sfxEnabled then return end
	if not worldPos then
		playOneShot(soundId, maxVolume, pitch)
		return
	end
	local listenerPos = getListenerPosition()
	if not listenerPos then return end
	local dist = (listenerPos - worldPos).Magnitude
	if dist >= maxDist then return end
	local ratio = 1 - (dist / maxDist)
	local vol = maxVolume * (ratio * ratio)
	if vol <= 0.003 then return end
	playOneShot(soundId, vol, pitch)
end

function SoundController.PlayClick()
	playOneShot(resolveSoundId("Click"), 0.18, 1.0)
end

local lastHoverAt = 0
function SoundController.PlayHover()
	local now = os.clock()
	if now - lastHoverAt < 0.045 then return end
	lastHoverAt = now
	playOneShot(resolveSoundId("Hover"), 0.15, 1.0)
end

local hoverBound = false
function SoundController.BindGlobalUiHover()
	if hoverBound then return end
	hoverBound = true
	local plr = Players.LocalPlayer
	if not plr then return end
	local playerGui = plr:WaitForChild("PlayerGui")

	local function hookButton(inst: Instance)
		if not inst:IsA("GuiButton") then return end
		if inst.Name == "ModalBackdrop" or inst:GetAttribute("NoHoverSfx") == true then return end
		if inst:GetAttribute("__HoverSfxHooked") == true then return end
		inst:SetAttribute("__HoverSfxHooked", true)
		inst.MouseEnter:Connect(function()
			if inst.Active and inst.Visible then
				SoundController.PlayHover()
			end
		end)
	end

	for _, desc in ipairs(playerGui:GetDescendants()) do
		hookButton(desc)
	end
	playerGui.DescendantAdded:Connect(hookButton)
end

function SoundController.PlayClose()
	playOneShot(resolveSoundId("Close"), 0.18, 1.0)
end

function SoundController.PlayModalOpen()
	playOneShot(resolveSoundId("Click"), 0.14, 1.08)
end

function SoundController.PlayCoinCollect(pitch: number?)
	playOneShot(resolveSoundId("CoinCollect"), 0.13, pitch or 1.0)
end

local lastCoinDropAt = 0
function SoundController.PlayCoinDrop(pitch: number?, worldPos: Vector3?)
	local now = os.clock()
	if now - lastCoinDropAt < 0.09 then return end -- Keep gentle & never spammy!
	if worldPos then
		local listenerPos = getListenerPosition()
		if not listenerPos or (listenerPos - worldPos).Magnitude >= 26 then
			return -- Silent unless standing close to the Coin Collector platform!
		end
	end
	lastCoinDropAt = now
	playSpatialOneShot(resolveSoundId("CoinDrop"), worldPos, 0.07, pitch or 1.0, 26)
end

-- Plays per jumping coin touching the ground (no throttle so every coin bounce sounds crisp!)
function SoundController.PlayCoinBounce(pitch: number?)
	playOneShot(resolveSoundId("CoinBounce"), 0.12, pitch or 1.0)
end

function SoundController.PlayPunch()
	playOneShot(SOUNDS.Shoot, 0.20, 0.65 + math.random() * 0.12)
end

function SoundController.PlayRngRoll(pitch: number?)
	playOneShot(resolveSoundId("RngRoll"), 0.17, pitch or 1.0)
end

function SoundController.PlayLeverPull(worldPos: Vector3?)
	local vol = 0.16
	local sfxFolder = SoundService:FindFirstChild("SFX")
	local tpl = if sfxFolder then sfxFolder:FindFirstChild("Doors Hotel Lever Pull") else nil
	if tpl and tpl:IsA("Sound") and tpl.Volume > 0 then
		vol = tpl.Volume
	end
	playSpatialOneShot(resolveSoundId("LeverPull"), worldPos, vol, 1.0, 46)
end

function SoundController.PlayRollEnd(pitch: number?)
	playOneShot(resolveSoundId("RollEnd"), 0.24, pitch or 1.0)
end

local activeCountUpSound: Sound? = nil
local countUpStopToken = 0

function SoundController.PlayCountUp(durationSec: number?)
	if not sfxEnabled then return end
	countUpStopToken += 1
	local myToken = countUpStopToken
	pcall(function()
		if not activeCountUpSound or not activeCountUpSound.Parent then
			local s = Instance.new("Sound")
			s.Name = "ActiveCountUpSFX"
			s.SoundId = resolveSoundId("CountUp")
			s.Volume = 0.16
			s.Looped = true
			s.Parent = SoundService
			activeCountUpSound = s
		end
		local snd = activeCountUpSound :: Sound
		snd.SoundId = resolveSoundId("CountUp")
		snd.Volume = 0.16
		if not snd.IsPlaying then
			snd.TimePosition = 0
			snd:Play()
		end
		local hold = math.clamp(durationSec or 0.30, 0.16, 1.5)
		task.delay(hold, function()
			if countUpStopToken == myToken and activeCountUpSound then
				activeCountUpSound:Stop()
			end
		end)
	end)
end

function SoundController.StopCountUp()
	countUpStopToken += 1
	if activeCountUpSound and activeCountUpSound.IsPlaying then
		activeCountUpSound:Stop()
	end
end

function SoundController.PlayBuyMoney()
	playOneShot(resolveSoundId("BuyMoney"), 0.22, 1.0)
end

function SoundController.PlayGachaReveal(rarity: string)
	if rarity == "Anime" or rarity == "Brainrot" or rarity == "Galactic" or rarity == "Divine" or rarity == "Secret" or rarity == "Mythic" or rarity == "Legendary" then
		SoundController.PlayRollEnd(1.08)
	elseif rarity == "Epic" then
		SoundController.PlayRollEnd(1.04)
	else
		SoundController.PlayRollEnd(1.0)
	end
end

function SoundController.PlaySummon()
	playOneShot(SOUNDS.ModalPop, 0.26, 1.2)
end

function SoundController.PlayBuy()
	playOneShot(resolveSoundId("Buy"), 0.22, 1.0)
end

function SoundController.PlayUpgrade()
	SoundController.PlayBuy()
end

function SoundController.PlayError()
	playOneShot(resolveSoundId("Error"), 0.20, 1.0)
end

function SoundController.PlayShoot(worldPos: Vector3?)
	local now = os.clock()
	if now - lastShootSound < 0.14 then return end
	if worldPos then
		local listenerPos = getListenerPosition()
		if not listenerPos or (listenerPos - worldPos).Magnitude >= 36 then
			return -- Silent when away from the battle arena (even on the same plot!)
		end
	end
	lastShootSound = now
	playSpatialOneShot(SOUNDS.Shoot, worldPos, 0.14, 1.5 + math.random() * 0.25, 36)
end

-- ============================================================
-- CINEMATIC LAYERED AUDIO (Reverb-drenched booms, risers & divine fanfares!)
-- ============================================================
local function playReverbShot(soundId: string, volume: number, pitch: number, decay: number?, lifetime: number?)
	if not sfxEnabled or volume <= 0.002 then return end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = soundId
		s.Volume = volume
		s.PlaybackSpeed = pitch
		local rev = Instance.new("ReverbSoundEffect")
		rev.DecayTime = decay or 2.8
		rev.Density = 0.85
		rev.WetLevel = -3
		rev.DryLevel = 0
		rev.Parent = s
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, lifetime or 5.0)
	end)
end

function SoundController.StartCartoonFalling(startTimePos: number?, speed: number?, volume: number?): () -> ()
	if not sfxEnabled then
		return function() end
	end
	local s: Sound? = nil
	pcall(function()
		local snd = Instance.new("Sound")
		snd.Name = "IntroCartoonFalling"
		snd.SoundId = resolveSoundId("CartoonFalling")
		snd.Volume = volume or 0.42
		snd.PlaybackSpeed = speed or 1.45
		snd.TimePosition = startTimePos or 1.2
		snd.Parent = SoundService
		snd:Play()
		s = snd
		Debris:AddItem(snd, 7.0)
	end)
	return function()
		if s and s.Parent then
			pcall(function()
				s:Stop()
				s:Destroy()
			end)
			s = nil
		end
	end
end

function SoundController.PlayFallDamage()
	playOneShot(resolveSoundId("FallDamage"), 0.58, 1.0)
end

function SoundController.PlayCinematicPulse(pitch: number?, volume: number?)
	playReverbShot(resolveSoundId("RngRoll"), volume or 0.30, pitch or 0.72, 1.8, 3.2)
end

function SoundController.PlayCinematicBoom(pitch: number?, heavy: boolean?)
	local basePitch = pitch or 0.42
	playReverbShot(resolveSoundId("LeverPull"), if heavy then 0.52 else 0.36, basePitch, 3.6, 5.5)
	playReverbShot(resolveSoundId("RollEnd"), if heavy then 0.34 else 0.24, basePitch * 1.15, 4.2, 5.5)
end

function SoundController.PlayCinematicReveal(rarity: string)
	if rarity == "Divine" or rarity == "Anime" then
		playReverbShot(resolveSoundId("RollEnd"), 0.55, 1.25, 5.2, 6.5)
		playReverbShot(SOUNDS.Chime, 0.48, 1.05, 5.8, 6.5)
		task.delay(0.14, function()
			playReverbShot(resolveSoundId("Buy"), 0.40, 1.38, 4.8, 5.5)
		end)
		task.delay(0.32, function()
			playReverbShot(SOUNDS.Chime, 0.34, 1.50, 5.5, 6.0)
		end)
	elseif rarity == "Secret" or rarity == "Brainrot" then
		playReverbShot(resolveSoundId("LeverPull"), 0.50, 0.35, 4.5, 6.0)
		playReverbShot(resolveSoundId("RollEnd"), 0.52, 0.78, 5.0, 6.0)
		task.delay(0.18, function()
			playReverbShot(resolveSoundId("RollEnd"), 0.42, 1.18, 4.5, 5.5)
		end)
	else
		-- Mythic sky-beam reveal!
		playReverbShot(resolveSoundId("RollEnd"), 0.54, 1.06, 4.5, 6.0)
		playReverbShot(SOUNDS.Chime, 0.38, 0.96, 4.6, 5.8)
		task.delay(0.16, function()
			playReverbShot(resolveSoundId("Buy"), 0.36, 1.18, 3.8, 5.0)
		end)
	end
end

return SoundController
