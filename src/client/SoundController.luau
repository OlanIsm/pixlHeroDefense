--!strict

local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")

local SoundController = {}

-- Classic lightweight built-in/verified Roblox UI & SFX IDs
local SOUNDS = {
	Click = "rbxasset://sounds/clickfast.wav",
	ModalPop = "rbxasset://sounds/electronicpingshort.wav",
	Chime = "rbxasset://sounds/victory.wav",
	Shoot = "rbxasset://sounds/switch.wav",
	Upgrade = "rbxasset://sounds/electronicpingshort.wav",
}

local lastShootSound = 0

local function playOneShot(soundId: string, volume: number, pitch: number?)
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

function SoundController.PlayClick()
	playOneShot(SOUNDS.Click, 0.28, 1.15)
end

function SoundController.PlayModalOpen()
	playOneShot(SOUNDS.ModalPop, 0.22, 1.35)
end

function SoundController.PlayGachaReveal(rarity: string)
	if rarity == "Legendary" then
		playOneShot(SOUNDS.Chime, 0.36, 1.15)
	elseif rarity == "Epic" then
		playOneShot(SOUNDS.ModalPop, 0.34, 1.55)
	elseif rarity == "Rare" then
		playOneShot(SOUNDS.ModalPop, 0.28, 1.35)
	else
		playOneShot(SOUNDS.Click, 0.3, 1.0)
	end
end

function SoundController.PlaySummon()
	playOneShot(SOUNDS.ModalPop, 0.26, 1.2)
end

function SoundController.PlayUpgrade()
	playOneShot(SOUNDS.Upgrade, 0.28, 1.55)
	task.delay(0.07, function()
		playOneShot(SOUNDS.Upgrade, 0.30, 1.98)
	end)
end

function SoundController.PlayError()
	playOneShot(SOUNDS.Click, 0.26, 0.56)
	task.delay(0.06, function()
		playOneShot(SOUNDS.Click, 0.22, 0.44)
	end)
end

function SoundController.PlayShoot()
	local now = os.clock()
	if now - lastShootSound < 0.14 then return end
	lastShootSound = now
	playOneShot(SOUNDS.Shoot, 0.14, 1.5 + math.random() * 0.25)
end

return SoundController
