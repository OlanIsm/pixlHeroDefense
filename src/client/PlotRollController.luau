--!strict

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local HeroModels = require(Shared:WaitForChild("HeroModels"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local PlotRollController = {}

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

local leverRestPivots: { [Model]: CFrame } = {}
local activeRollTokens: { [number]: number } = {}

local RARITY_RANK: { [string]: number } = {
	Common = 1,
	Rare = 2,
	Epic = 3,
	Legendary = 4,
}

local DEFAULT_PAD_GOLD = Color3.fromRGB(244, 194, 48)

local function playTickSound(pitch: number, volume: number?)
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/clickfast.wav"
		s.Volume = volume or 0.24
		s.PlaybackSpeed = pitch
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, 1.2)
	end)
end

local function playLeverClunk()
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/switch.wav"
		s.Volume = 0.42
		s.PlaybackSpeed = 0.72
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, 1.5)
	end)
end

local function getPlotRollMachine(plotId: number): Model?
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	if not plots then return nil end
	local pf = plots:FindFirstChild("Plot_" .. tostring(plotId))
	if not pf then return nil end
	return pf:FindFirstChild("PlotRollMachine") :: Model?
end

local function setScreenStatus(machine: Model, text: string, topColor: Color3, botColor: Color3)
	local console = machine:FindFirstChild("RollConsole")
	if not console then return end
	local screen = console:FindFirstChild("RollScreen")
	if not screen then return end
	local sg = screen:FindFirstChild("RollScreenGui")
	if not sg then return end
	local bg = sg:FindFirstChild("Bg")
	if bg and bg:IsA("Frame") then
		bg.BackgroundColor3 = topColor
		local grad = bg:FindFirstChildOfClass("UIGradient")
		if grad then
			grad.Color = ColorSequence.new(topColor, botColor)
		end
		local lbl = bg:FindFirstChild("StatusText")
		if lbl and lbl:IsA("TextLabel") then
			lbl.Text = text
		end
	end
end

local function setPadGlowColor(slotModel: Model, color: Color3)
	local glow = slotModel:FindFirstChild("PadGlow")
	if glow and glow:IsA("BasePart") then
		glow.Color = color
	end
end

local function emitRevealBurst(anchor: BasePart, color: Color3, isHighRarity: boolean)
	local att = Instance.new("Attachment")
	att.Position = Vector3.new(0, 1.6, 0)
	att.Parent = anchor

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(color, Color3.fromRGB(255, 255, 255))
	emitter.LightEmission = 0.85
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if isHighRarity then 0.9 else 0.6),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Lifetime = NumberRange.new(0.45, 0.85)
	emitter.Speed = NumberRange.new(if isHighRarity then 10 else 6, if isHighRarity then 18 else 12)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Drag = 4
	emitter.Rate = 0
	emitter.Parent = att
	emitter:Emit(if isHighRarity then 30 else 16)

	Debris:AddItem(att, 1.5)
end

-- Spawns either a pitch-black silhouette hero or a full-color classic stud hero on a pedestal!
local function spawnHeroOnSlot(
	displayFolder: Folder,
	slotModel: Model,
	slotIndex: number,
	unitId: string,
	isSilhouette: boolean,
	yOffset: number?
): Model?
	local anchor = slotModel:FindFirstChild("HeroAnchor")
	if not anchor or not anchor:IsA("BasePart") then
		return nil
	end

	local existing = displayFolder:FindFirstChild("SlotHero_" .. tostring(slotIndex))
	if existing then
		existing:Destroy()
	end

	local hero = HeroModels.BuildCharacter(unitId, Vector3.zero)
	hero.Name = "SlotHero_" .. tostring(slotIndex)

	-- Hide the default grey base slab so boots sit directly on the RollSlot's PadInner!
	local root = hero.PrimaryPart
	if root then
		root.Transparency = 1
		root.CanCollide = false
	end

	for _, desc in ipairs(hero:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			if isSilhouette and desc ~= root then
				desc.Color = Color3.fromRGB(10, 10, 14)
				desc.Material = Enum.Material.SmoothPlastic
				desc.Reflectance = 0
				desc.CastShadow = false
			end
		elseif isSilhouette and (desc:IsA("Fire") or desc:IsA("PointLight") or desc:IsA("ParticleEmitter")) then
			desc:Destroy()
		end
	end

	if isSilhouette then
		local hl = Instance.new("Highlight")
		hl.Name = "SilhouetteRim"
		hl.FillColor = Color3.fromRGB(8, 8, 12)
		hl.FillTransparency = 0
		hl.OutlineColor = Color3.fromRGB(235, 240, 255)
		hl.OutlineTransparency = 0.45
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Parent = hero
	end

	-- HeroModels faces local -Z; HeroAnchor LookVector also faces -Z (toward the player/console!)
	local targetCF = anchor.CFrame * CFrame.new(0, 0.225 + (yOffset or 0), 0)
	hero:PivotTo(targetCF)
	hero.Parent = displayFolder
	return hero
end

-- Smoothly pulls the red-knobbed mechanical lever forward (-62 deg) and springs it back!
local function animateLeverPull(machine: Model)
	local console = machine:FindFirstChild("RollConsole")
	if not console then return end
	local lever = console:FindFirstChild("PullLever")
	if not lever or not lever:IsA("Model") then return end

	local restPivot = leverRestPivots[lever]
	if not restPivot then
		restPivot = lever:GetPivot()
		leverRestPivots[lever] = restPivot
	end

	playLeverClunk()

	task.spawn(function()
		local pullRad = math.rad(-62)

		-- 1. Pull forward briskly (0.20s, ease-out quad)
		local t0 = os.clock()
		local pullDur = 0.20
		while os.clock() - t0 < pullDur do
			local a = math.clamp((os.clock() - t0) / pullDur, 0, 1)
			local eased = 1 - (1 - a) * (1 - a)
			lever:PivotTo(restPivot * CFrame.Angles(pullRad * eased, 0, 0))
			RunService.RenderStepped:Wait()
		end
		lever:PivotTo(restPivot * CFrame.Angles(pullRad, 0, 0))

		task.wait(0.16)

		-- 2. Spring smoothly back to resting angle (0.28s, ease-out back)
		local t1 = os.clock()
		local retDur = 0.28
		while os.clock() - t1 < retDur do
			local a = math.clamp((os.clock() - t1) / retDur, 0, 1)
			local inv = 1 - a
			local eased = 1 - inv * inv * inv
			lever:PivotTo(restPivot * CFrame.Angles(pullRad * (1 - eased), 0, 0))
			RunService.RenderStepped:Wait()
		end
		lever:PivotTo(restPivot)
	end)
end

-- Smoothly pops a newly revealed full-color hero down onto its pedestal with a snappy bounce!
local function animateHeroPop(hero: Model, anchor: BasePart)
	task.spawn(function()
		local finalCF = anchor.CFrame * CFrame.new(0, 0.225, 0)
		local t0 = os.clock()
		local dur = 0.26
		while hero.Parent and os.clock() - t0 < dur do
			local a = math.clamp((os.clock() - t0) / dur, 0, 1)
			-- Bounce arc: starts +1.5 studs high, drops quickly with a tiny settle hop
			local h = (1 - a) * (1 - a) * 1.55 + math.sin(a * math.pi) * 0.35
			hero:PivotTo(finalCF * CFrame.new(0, h, 0))
			RunService.RenderStepped:Wait()
		end
		if hero.Parent then
			hero:PivotTo(finalCF)
		end
	end)
end

local function playPlotRollSequence(plotId: number, results: { { UnitId: string, IsNew: boolean } })
	local machine = getPlotRollMachine(plotId)
	if not machine then return end

	local slotsFolder = machine:FindFirstChild("RollSlots")
	if not slotsFolder then return end

	-- Token cancels any older sequence on the same plot cleanly
	local token = (activeRollTokens[plotId] or 0) + 1
	activeRollTokens[plotId] = token

	local displayFolder = machine:FindFirstChild("RollDisplay") :: Folder?
	if not displayFolder then
		local f = Instance.new("Folder")
		f.Name = "RollDisplay"
		f.Parent = machine
		displayFolder = f
	end
	if displayFolder then
		displayFolder:ClearAllChildren()
	end

	local slots: { Model } = {}
	for i = 1, Constants.PLOT_ROLL_SLOTS do
		local sm = slotsFolder:FindFirstChild("RollSlot_" .. tostring(i))
		if sm and sm:IsA("Model") then
			slots[i] = sm
		end
	end

	-- Phase 1: Pull mechanical lever + amber rolling screen!
	animateLeverPull(machine)
	setScreenStatus(machine, "ROLLING...", Color3.fromRGB(255, 198, 44), Color3.fromRGB(214, 126, 18))

	-- Phase 2: Black Silhouette Roulette Spin (decelerating ticks!)
	local unitPool = Units.List
	local prevUnitIds: { [number]: string } = {}
	local delays = { 0.065, 0.07, 0.075, 0.085, 0.095, 0.11, 0.13, 0.16, 0.20, 0.25, 0.32 }

	task.wait(0.14) -- slight beat while lever pulls down

	for stepIdx, dt in ipairs(delays) do
		if activeRollTokens[plotId] ~= token or not machine.Parent then return end

		local flashColor = if stepIdx % 2 == 0 then Color3.fromRGB(220, 238, 255) else Color3.fromRGB(120, 140, 175)
		for i = 1, #slots do
			local pick = unitPool[math.random(1, #unitPool)].Id
			if #unitPool > 1 and pick == prevUnitIds[i] then
				pick = unitPool[(math.random(1, #unitPool - 1) % #unitPool) + 1].Id
			end
			prevUnitIds[i] = pick
			spawnHeroOnSlot(displayFolder :: Folder, slots[i], i, pick, true, 0)
			setPadGlowColor(slots[i], flashColor)
		end

		playTickSound(0.9 + (stepIdx / #delays) * 0.45, 0.22)
		task.wait(dt)
	end

	if activeRollTokens[plotId] ~= token or not machine.Parent then return end

	-- Suspense freeze: lock all 6 pedestals onto the ACTUAL rolled heroes' black silhouettes!
	for i = 1, #slots do
		local res = results[i]
		if res then
			spawnHeroOnSlot(displayFolder :: Folder, slots[i], i, res.UnitId, true, 0)
			setPadGlowColor(slots[i], Color3.fromRGB(255, 255, 255))
		end
	end
	setScreenStatus(machine, "REVEALING!", Color3.fromRGB(182, 92, 255), Color3.fromRGB(116, 44, 212))
	playTickSound(1.5, 0.28)
	task.wait(0.28)

	-- Phase 3: Staggered Full-Color Reveal (Slot 1 -> Slot 6!)
	local bestRarity = "Common"
	local bestRank = 0

	for i = 1, #slots do
		if activeRollTokens[plotId] ~= token or not machine.Parent then return end

		local res = results[i]
		local slotModel = slots[i]
		if res and slotModel then
			local def = Units.ById[res.UnitId] or Units.List[1]
			local rarityColor = Units.RarityColors[def.Rarity] or DEFAULT_PAD_GOLD
			local rank = RARITY_RANK[def.Rarity] or 1
			if rank > bestRank then
				bestRank = rank
				bestRarity = def.Rarity
			end

			local hero = spawnHeroOnSlot(displayFolder :: Folder, slotModel, i, def.Id, false, 1.5)
			setPadGlowColor(slotModel, rarityColor)

			local anchor = slotModel:FindFirstChild("HeroAnchor")
			if anchor and anchor:IsA("BasePart") then
				emitRevealBurst(anchor, rarityColor, rank >= 3)
				if hero then
					animateHeroPop(hero, anchor)
				end
			end

			SoundController.PlayGachaReveal(def.Rarity)
			task.wait(0.18)
		end
	end

	if activeRollTokens[plotId] ~= token or not machine.Parent then return end

	-- Celebrate best rarity on console screen!
	if bestRarity == "Legendary" then
		setScreenStatus(machine, "LEGENDARY!", Color3.fromRGB(255, 224, 62), Color3.fromRGB(224, 146, 18))
	elseif bestRarity == "Epic" then
		setScreenStatus(machine, "EPIC PULL!", Color3.fromRGB(214, 118, 255), Color3.fromRGB(134, 48, 218))
	elseif bestRarity == "Rare" then
		setScreenStatus(machine, "RARE PULL!", Color3.fromRGB(84, 198, 255), Color3.fromRGB(36, 118, 218))
	else
		setScreenStatus(machine, "6x HEROES!", Color3.fromRGB(72, 232, 108), Color3.fromRGB(20, 142, 56))
	end

	-- Reset console screen prompt back to ready state after 2.8s (heroes remain displayed on pedestals!)
	task.delay(2.8, function()
		if activeRollTokens[plotId] == token and machine.Parent then
			setScreenStatus(
				machine,
				string.format("ROLL 6x\n%d COINS", Constants.PLOT_ROLL_COST),
				Color3.fromRGB(72, 232, 108),
				Color3.fromRGB(20, 142, 56)
			)
		end
	end)
end

function PlotRollController.Start()
	local PlotRollFx = Remotes.Get("PlotRollFx")
	PlotRollFx.OnClientEvent:Connect(function(plotId: number, results: { { UnitId: string, IsNew: boolean } })
		if type(plotId) ~= "number" or type(results) ~= "table" then return end
		task.spawn(playPlotRollSequence, plotId, results)
	end)
end

return PlotRollController
