--!strict

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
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
local RollCinematicController = require(script.Parent:WaitForChild("RollCinematicController"))

local PlotRollController = {}
local localPlayer = Players.LocalPlayer

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

local leverRestPivots: { [Model]: CFrame } = {}
local activeRollTokens: { [number]: number } = {}

local DEFAULT_PAD_WHITE = Color3.fromRGB(244, 248, 255)

local function playTickSound(pitch: number, _volume: number?)
	SoundController.PlayRngRoll(pitch)
end

local function playLeverClunk(worldPos: Vector3?)
	SoundController.PlayLeverPull(worldPos)
end

local function getPlotRollMachine(plotId: number): Model?
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	if not plots then return nil end
	local pf = plots:FindFirstChild("Plot_" .. tostring(plotId))
	if not pf then return nil end
	return pf:FindFirstChild("PlotRollMachine") :: Model?
end

local function setPadGlowColor(slotModel: Model, color: Color3)
	for _, child in ipairs(slotModel:GetChildren()) do
		if child:IsA("BasePart") then
			if child.Name == "PadGlow" or child.Name == "PadRuneCore" or child.Name:sub(1, 8) == "Crystal_" or child.Name:sub(1, 11) == "CrystalTip_" then
				child.Color = color
			end
		end
	end
	local emitter = slotModel:FindFirstChild("PadParticles", true)
	if emitter and emitter:IsA("ParticleEmitter") then
		emitter.Color = ColorSequence.new(color, Color3.fromRGB(255, 255, 255))
	end
end

local function setSlotPlaque(
	slotModel: Model,
	visible: boolean,
	topText: string?,
	rarityText: string?,
	botText: string?,
	rarityColor: Color3?,
	priceColor: Color3?
)
	-- Drive the fixed-orientation world-space overhead marker above the rolled hero (does NOT follow camera!)
	local sign = slotModel:FindFirstChild("SlotOverheadSign")
	local sg = if sign then sign:FindFirstChild("OverheadInfoGui") else nil
	if sg and sg:IsA("SurfaceGui") then
		sg.Enabled = visible
		if visible then
			local bg = sg:FindFirstChild("Bg")
			if bg then
				local nameLbl = bg:FindFirstChild("HeroName")
				if nameLbl and nameLbl:IsA("TextLabel") and topText then
					nameLbl.Text = topText
				end
				local rarLbl = bg:FindFirstChild("HeroRarity")
				if rarLbl and rarLbl:IsA("TextLabel") and rarityText then
					rarLbl.Text = rarityText
					if rarityColor then rarLbl.TextColor3 = rarityColor end
				end
				local priceLbl = bg:FindFirstChild("HeroPrice")
				if priceLbl and priceLbl:IsA("TextLabel") and botText then
					priceLbl.Text = botText
					if priceColor then priceLbl.TextColor3 = priceColor end
				end
			end
		end
	end

	-- Keep old floor plaque hidden so overhead marker stays super clean
	local plate = slotModel:FindFirstChild("PadPricePlate")
	local oldSg = if plate then plate:FindFirstChild("SlotInfoGui") else nil
	if oldSg and oldSg:IsA("SurfaceGui") then
		oldSg.Enabled = false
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

local function spawnHeroOnSlot(
	displayFolder: Folder,
	slotModel: Model,
	slotIndex: number,
	unitId: string,
	isSilhouette: boolean,
	yOffset: number?
): (Model?, number)
	local anchor = slotModel:FindFirstChild("HeroAnchor")
	if not anchor or not anchor:IsA("BasePart") then
		return nil, 0.225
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
				desc.MaterialVariant = ""
				desc.Reflectance = 0
				desc.CastShadow = false
			end
		elseif isSilhouette and (desc:IsA("Fire") or desc:IsA("PointLight") or desc:IsA("ParticleEmitter") or desc:IsA("Beam")) then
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

	-- Exact feet-on-pedestal alignment for our R6 Master HeroModels!
	local bbCF, bbSize = hero:GetBoundingBox()
	local bottomY = bbCF.Position.Y - bbSize.Y * 0.5
	local pivotToFeet = math.max(0.225, hero:GetPivot().Position.Y - bottomY)
	local targetCF = anchor.CFrame * CFrame.new(0, pivotToFeet + (yOffset or 0), 0)
	hero:PivotTo(targetCF)
	hero.Parent = displayFolder
	return hero, pivotToFeet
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

	playLeverClunk(restPivot.Position)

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

local function animateHeroPop(hero: Model, anchor: BasePart, pivotToFeet: number)
	task.spawn(function()
		local finalCF = anchor.CFrame * CFrame.new(0, pivotToFeet, 0)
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

type ClientRollOffer = {
	SlotIndex: number,
	UnitId: string,
	Level: number,
	Price: number,
	IsNew: boolean?,
}

local function revealSingleSlot(displayFolder: Folder, slotModel: Model, offer: ClientRollOffer, playSound: boolean): Model?
	local def = Units.ById[offer.UnitId] or Units.List[1]
	local rarityColor = Units.RarityColors[def.Rarity] or DEFAULT_PAD_WHITE
	local rank = Units.RarityRank[def.Rarity] or 1

	local hero, pivotToFeet = spawnHeroOnSlot(displayFolder, slotModel, offer.SlotIndex, def.Id, false, 1.55)
	setPadGlowColor(slotModel, rarityColor)
	setSlotPlaque(
		slotModel,
		true,
		string.format("%s Lv.%d", def.Name, offer.Level),
		string.upper(def.Rarity),
		string.format("%s Coins", Constants.FormatNumber(offer.Price)),
		rarityColor,
		Color3.fromRGB(255, 224, 72)
	)

	local anchor = slotModel:FindFirstChild("HeroAnchor")
	if anchor and anchor:IsA("BasePart") then
		emitRevealBurst(anchor, rarityColor, rank >= 4)
		if hero then
			animateHeroPop(hero, anchor, pivotToFeet)
		end
	end

	if playSound then
		SoundController.PlayGachaReveal(if rank >= 5 then "Legendary" elseif rank == 4 then "Epic" elseif rank == 3 then "Rare" else "Common")
	end
	return hero
end

local function playPlotRollSequence(plotId: number, offers: { ClientRollOffer }, rollerUserId: number?)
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

	-- Reset ALL 6 pedestals to clean pure WHITE & hide all plaques!
	local allSlots: { [number]: Model } = {}
	for i = 1, Constants.PLOT_ROLL_SLOTS do
		local sm = slotsFolder:FindFirstChild("RollSlot_" .. tostring(i))
		if sm and sm:IsA("Model") then
			allSlots[i] = sm
			setSlotPlaque(sm, false)
			setPadGlowColor(sm, DEFAULT_PAD_WHITE)
		end
	end

	-- Phase 1: Pull mechanical leg-level lever!
	animateLeverPull(machine)

	-- Phase 2: Black Silhouette Roulette Spin ONLY on active rolled slots (1..6 based on RollSlots upgrade!)
	local unitPool = Units.List
	local prevUnitIds: { [number]: string } = {}
	local delays = { 0.065, 0.07, 0.075, 0.085, 0.095, 0.11, 0.13, 0.16, 0.20, 0.25, 0.30 }

	task.wait(0.14)

	for stepIdx, dt in ipairs(delays) do
		if activeRollTokens[plotId] ~= token or not machine.Parent then return end

		local flashColor = if stepIdx % 2 == 0 then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(180, 194, 220)
		for _, offer in ipairs(offers) do
			local sIdx = offer.SlotIndex
			local sm = allSlots[sIdx]
			if sm then
				local pick = unitPool[math.random(1, #unitPool)].Id
				if #unitPool > 1 and pick == prevUnitIds[sIdx] then
					pick = unitPool[(math.random(1, #unitPool - 1) % #unitPool) + 1].Id
				end
				prevUnitIds[sIdx] = pick
				spawnHeroOnSlot(displayFolder :: Folder, sm, sIdx, pick, true, 0)
				setPadGlowColor(sm, flashColor)
			end
		end

		playTickSound(0.94 + (stepIdx / #delays) * 0.24)
		task.wait(dt)
	end

	if activeRollTokens[plotId] ~= token or not machine.Parent then return end

	-- Suspense freeze on final heroes' black silhouettes!
	local bestCinematicOffer: ClientRollOffer? = nil
	local bestCinematicRank = 0
	for _, offer in ipairs(offers) do
		local sm = allSlots[offer.SlotIndex]
		if sm then
			spawnHeroOnSlot(displayFolder :: Folder, sm, offer.SlotIndex, offer.UnitId, true, 0)
			setPadGlowColor(sm, Color3.fromRGB(255, 255, 255))
		end
		if offer.IsNew then
			local def = Units.ById[offer.UnitId]
			local rnk = if def then (Units.RarityRank[def.Rarity] or 1) else 1
			if rnk >= 6 and rnk > bestCinematicRank then
				bestCinematicRank = rnk
				bestCinematicOffer = offer
			end
		end
	end
	playTickSound(1.22)
	task.wait(0.24)

	if activeRollTokens[plotId] ~= token or not machine.Parent then return end

	-- Phase 3A: NEW Mythic / Secret / Divine Blockbuster Movie Cinematic!
	if bestCinematicOffer then
		local cineSlot = allSlots[bestCinematicOffer.SlotIndex]
		local cineDef = Units.ById[bestCinematicOffer.UnitId]
		if cineSlot and cineDef then
			if rollerUserId == localPlayer.UserId then
				-- Reveal any non-cinematic slots quietly right away so they're ready after the movie!
				for _, offer in ipairs(offers) do
					if offer.SlotIndex ~= bestCinematicOffer.SlotIndex then
						local sm = allSlots[offer.SlotIndex]
						if sm then
							revealSingleSlot(displayFolder :: Folder, sm, offer, false)
						end
					end
				end

				-- Play FULL MOVIE CUTSCENE (camera hijack + black letterbox + sky beam / smoke / heaven gate!)
				RollCinematicController.Play(plotId, cineSlot, bestCinematicOffer, function()
					if activeRollTokens[plotId] ~= token or not machine.Parent then
						return nil
					end
					return revealSingleSlot(displayFolder :: Folder, cineSlot, bestCinematicOffer :: ClientRollOffer, false)
				end)
				return
			else
				-- Other players in the server witness the epic 3D sky beam / smoke storm / heaven gate on that plot!
				RollCinematicController.PlayWorldOnlyFx(plotId, cineSlot, cineDef.Rarity)
			end
		end
	end

	-- Phase 3B: Standard Staggered Full-Color Reveal + Rarity Crystals/Particles + Price Plaque on active slots!
	for _, offer in ipairs(offers) do
		if activeRollTokens[plotId] ~= token or not machine.Parent then return end

		local slotModel = allSlots[offer.SlotIndex]
		if slotModel then
			revealSingleSlot(displayFolder :: Folder, slotModel, offer, true)
			task.wait(0.16)
		end
	end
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
			false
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
	PlotRollFx.OnClientEvent:Connect(function(plotId: number, offers: { ClientRollOffer }, rollerUserId: number?)
		if type(plotId) ~= "number" or type(offers) ~= "table" then return end
		task.spawn(playPlotRollSequence, plotId, offers, rollerUserId)
	end)

	local PlotSlotClaimed = Remotes.Get("PlotSlotClaimed")
	PlotSlotClaimed.OnClientEvent:Connect(function(plotId: number, slotIndex: number)
		if type(plotId) ~= "number" or type(slotIndex) ~= "number" then return end
		handleSlotClaimed(plotId, slotIndex)
	end)
end

return PlotRollController
