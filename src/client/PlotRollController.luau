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

-- Embedded front plaque on each pedestal (shows Name+Lv and Buy Price, zero floating holograms!)
local function setSlotPlaque(
	slotModel: Model,
	visible: boolean,
	topText: string?,
	botText: string?,
	borderColor: Color3?,
	priceColor: Color3?
)
	local plate = slotModel:FindFirstChild("PadPricePlate")
	if not plate then return end
	local sg = plate:FindFirstChild("SlotInfoGui")
	if not sg or not sg:IsA("SurfaceGui") then return end
	sg.Enabled = visible
	if not visible then return end

	local bg = sg:FindFirstChild("Bg")
	if not bg then return end
	local stroke = bg:FindFirstChild("Border")
	if stroke and stroke:IsA("UIStroke") and borderColor then
		stroke.Color = borderColor
	end
	local nameLbl = bg:FindFirstChild("HeroName")
	if nameLbl and nameLbl:IsA("TextLabel") and topText then
		nameLbl.Text = topText
	end
	local priceLbl = bg:FindFirstChild("HeroPrice")
	if priceLbl and priceLbl:IsA("TextLabel") and botText then
		priceLbl.Text = botText
		if priceColor then
			priceLbl.TextColor3 = priceColor
		end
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
		NumberSequenceKeypoint.new(0, if isHighRarity then 0.95 else 0.65),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Lifetime = NumberRange.new(0.45, 0.85)
	emitter.Speed = NumberRange.new(if isHighRarity then 11 else 6, if isHighRarity then 19 else 12)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Drag = 4
	emitter.Rate = 0
	emitter.Parent = att
	emitter:Emit(if isHighRarity then 32 else 16)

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

	local targetCF = anchor.CFrame * CFrame.new(0, 0.225 + (yOffset or 0), 0)
	hero:PivotTo(targetCF)
	hero.Parent = displayFolder
	return hero
end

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

local function animateHeroPop(hero: Model, anchor: BasePart)
	task.spawn(function()
		local finalCF = anchor.CFrame * CFrame.new(0, 0.225, 0)
		local t0 = os.clock()
		local dur = 0.26
		while hero.Parent and os.clock() - t0 < dur do
			local a = math.clamp((os.clock() - t0) / dur, 0, 1)
			local h = (1 - a) * (1 - a) * 1.65 + math.sin(a * math.pi) * 0.35
			hero:PivotTo(finalCF * CFrame.new(0, h, 0))
			RunService.RenderStepped:Wait()
		end
		if hero.Parent then
			hero:PivotTo(finalCF)
		end
	end)
end

local function playPlotRollSequence(plotId: number, offers: { { UnitId: string, Level: number, Price: number } })
	local machine = getPlotRollMachine(plotId)
	if not machine then return end

	local slotsFolder = machine:FindFirstChild("RollSlots")
	if not slotsFolder then return end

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
			setSlotPlaque(sm, false)
		end
	end

	-- Phase 1: Pull mechanical lever!
	animateLeverPull(machine)
	setScreenStatus(machine, "ROLLING...", Color3.fromRGB(255, 198, 44), Color3.fromRGB(214, 126, 18))

	-- Phase 2: Black Silhouette Roulette Spin!
	local unitPool = Units.List
	local prevUnitIds: { [number]: string } = {}
	local delays = { 0.065, 0.07, 0.075, 0.085, 0.095, 0.11, 0.13, 0.16, 0.20, 0.25, 0.30 }

	task.wait(0.14)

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

	-- Suspense freeze on final heroes' black silhouettes!
	for i = 1, #slots do
		local offer = offers[i]
		if offer then
			spawnHeroOnSlot(displayFolder :: Folder, slots[i], i, offer.UnitId, true, 0)
			setPadGlowColor(slots[i], Color3.fromRGB(255, 255, 255))
		end
	end
	setScreenStatus(machine, "REVEALING!", Color3.fromRGB(182, 92, 255), Color3.fromRGB(116, 44, 212))
	playTickSound(1.5, 0.28)
	task.wait(0.24)

	-- Phase 3: Staggered Full-Color Reveal + Show Buy Price Plaque on Each Pedestal!
	local bestRarity = "Common"
	local bestRank = 0

	for i = 1, #slots do
		if activeRollTokens[plotId] ~= token or not machine.Parent then return end

		local offer = offers[i]
		local slotModel = slots[i]
		if offer and slotModel then
			local def = Units.ById[offer.UnitId] or Units.List[1]
			local rarityColor = Units.RarityColors[def.Rarity] or DEFAULT_PAD_GOLD
			local rank = Units.RarityRank[def.Rarity] or 1
			if rank > bestRank then
				bestRank = rank
				bestRarity = def.Rarity
			end

			local hero = spawnHeroOnSlot(displayFolder :: Folder, slotModel, i, def.Id, false, 1.55)
			setPadGlowColor(slotModel, rarityColor)
			setSlotPlaque(
				slotModel,
				true,
				string.format("%s Lv.%d", def.Name, offer.Level),
				string.format("%s COINS", Constants.FormatNumber(offer.Price)),
				rarityColor,
				Color3.fromRGB(255, 224, 72)
			)

			local anchor = slotModel:FindFirstChild("HeroAnchor")
			if anchor and anchor:IsA("BasePart") then
				emitRevealBurst(anchor, rarityColor, rank >= 4)
				if hero then
					animateHeroPop(hero, anchor)
				end
			end

			SoundController.PlayGachaReveal(if rank >= 5 then "Legendary" elseif rank == 4 then "Epic" elseif rank == 3 then "Rare" else "Common")
			task.wait(0.16)
		end
	end

	if activeRollTokens[plotId] ~= token or not machine.Parent then return end

	-- Celebrate best rarity briefly, then return screen to FREE ROLL!
	if bestRarity == "Secret" then
		setScreenStatus(machine, "SECRET!!", Color3.fromRGB(48, 255, 232), Color3.fromRGB(18, 146, 178))
	elseif bestRarity == "Mythic" then
		setScreenStatus(machine, "MYTHIC!!", Color3.fromRGB(255, 78, 138), Color3.fromRGB(186, 24, 86))
	elseif bestRarity == "Legendary" then
		setScreenStatus(machine, "LEGENDARY!", Color3.fromRGB(255, 224, 62), Color3.fromRGB(224, 146, 18))
	elseif bestRarity == "Epic" then
		setScreenStatus(machine, "EPIC PULL!", Color3.fromRGB(214, 118, 255), Color3.fromRGB(134, 48, 218))
	else
		setScreenStatus(machine, "PICK HEROES", Color3.fromRGB(72, 232, 108), Color3.fromRGB(20, 142, 56))
	end

	task.delay(2.4, function()
		if activeRollTokens[plotId] == token and machine.Parent then
			setScreenStatus(machine, "FREE ROLL", Color3.fromRGB(72, 232, 108), Color3.fromRGB(20, 142, 56))
		end
	end)
end

local function handleSlotClaimed(plotId: number, slotIndex: number)
	local machine = getPlotRollMachine(plotId)
	if not machine then return end

	local displayFolder = machine:FindFirstChild("RollDisplay")
	if displayFolder then
		local h = displayFolder:FindFirstChild("SlotHero_" .. tostring(slotIndex))
		if h then h:Destroy() end
	end

	local slotsFolder = machine:FindFirstChild("RollSlots")
	local slotModel = if slotsFolder then slotsFolder:FindFirstChild("RollSlot_" .. tostring(slotIndex)) else nil
	if slotModel and slotModel:IsA("Model") then
		setPadGlowColor(slotModel, Color3.fromRGB(82, 246, 118))
		setSlotPlaque(
			slotModel,
			true,
			"OWNED",
			"CLAIMED!",
			Color3.fromRGB(82, 246, 118),
			Color3.fromRGB(128, 255, 148)
		)
		local anchor = slotModel:FindFirstChild("HeroAnchor")
		if anchor and anchor:IsA("BasePart") then
			emitRevealBurst(anchor, Color3.fromRGB(92, 255, 128), true)
		end
	end

	SoundController.PlayUpgrade()
end

function PlotRollController.Start()
	local PlotRollFx = Remotes.Get("PlotRollFx")
	PlotRollFx.OnClientEvent:Connect(function(plotId: number, offers: { { UnitId: string, Level: number, Price: number } })
		if type(plotId) ~= "number" or type(offers) ~= "table" then return end
		task.spawn(playPlotRollSequence, plotId, offers)
	end)

	local PlotSlotClaimed = Remotes.Get("PlotSlotClaimed")
	PlotSlotClaimed.OnClientEvent:Connect(function(plotId: number, slotIndex: number)
		if type(plotId) ~= "number" or type(slotIndex) ~= "number" then return end
		handleSlotClaimed(plotId, slotIndex)
	end)
end

return PlotRollController
