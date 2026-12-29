--!strict

local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local SoundController = require(script.Parent:WaitForChild("SoundController"))

local CoinCollectorController = {}

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

-- Subtle warm golden Neon hues (catches Bloom softly without washing out white!)
local GOLD_COLORS = {
	Color3.fromRGB(244, 188, 34),
	Color3.fromRGB(255, 206, 48),
	Color3.fromRGB(234, 174, 28),
}

local STAR_SPARKLE_TEX = "rbxassetid://17368097932" -- DevJoob Stars/Star
local SINGLE_COIN_ICON = "rbxassetid://17368060122" -- DevJoob Coins/CoinIcon

type PickupCallbacks = {
	ReserveCurrency: ((currencyKey: string, amount: number) -> ())?,
	DeliverCurrency: ((currencyKey: string, chunkAmount: number) -> ())?,
	PlayCurrencyBurst: ((currencyKey: string, totalAmount: number, worldOrigin: Vector3?, iconCount: number?) -> ())?,
}

local pickupCallbacks: PickupCallbacks = {}

-- 42 Handcrafted Compact 3D Coin Stack Positions (tightly clustered, cute scale!)
-- Tier 1 (Dikit: 1..249)    = coins 1..8
-- Tier 2 (Sedeng: 250..999) = coins 9..22
-- Tier 3 (Mentok: 1000+)    = coins 23..42 (gleaming golden treasure mountain!)
type CoinBlockSpec = {
	Offset: Vector3,
	Diam: number,
	YawDeg: number,
	Tone: number,
}

local PILE_LAYOUT: { CoinBlockSpec } = {}
do
	local dy = 0.27 -- exact flush stack thickness for 0.26-thick coins!

	-- Tier 1 (Dikit: 1..8) — neat tight cluster of small golden coin stacks right in center
	local t1 = {
		{  0.00,  0.00, 0, 1.24,  12 },
		{ -1.35,  0.22, 0, 1.18, -14 },
		{  1.35, -0.18, 0, 1.18,  22 },
		{  0.12,  1.25, 0, 1.14,  35 },
		{ -0.20, -1.22, 0, 1.14, -20 },
		{  0.00,  0.00, 1, 1.22,  28 },
		{ -1.32,  0.20, 1, 1.16,  10 },
		{  1.32, -0.16, 1, 1.16, -24 },
	}
	for i, c in ipairs(t1) do
		table.insert(PILE_LAYOUT, {
			Offset = Vector3.new(c[1], 0.14 + c[3] * dy, c[2]),
			Diam = c[4],
			YawDeg = c[5],
			Tone = ((i - 1) % 3) + 1,
		})
	end

	-- Tier 2 (Sedeng: 9..22) — wider rich mid-height gold coin stacks
	local t2 = {
		{ -2.55,  0.05, 0, 1.16,  15 },
		{  2.55,  0.12, 0, 1.16, -18 },
		{ -1.45,  1.35, 0, 1.12,  26 },
		{  1.48, -1.32, 0, 1.12, -12 },
		{ -1.42, -1.28, 0, 1.12,  32 },
		{  1.42,  1.28, 0, 1.12, -28 },
		{  0.10,  1.22, 1, 1.14,  14 },
		{ -0.18, -1.20, 1, 1.14, -16 },
		{  0.00,  0.00, 2, 1.20,  40 },
		{ -1.30,  0.18, 2, 1.14,  -8 },
		{  1.30, -0.14, 2, 1.14,  18 },
		{ -2.52,  0.04, 1, 1.14, -22 },
		{  2.52,  0.10, 1, 1.14,  24 },
		{  0.02,  0.00, 3, 1.18,  -6 },
	}
	for i, c in ipairs(t2) do
		table.insert(PILE_LAYOUT, {
			Offset = Vector3.new(c[1], 0.14 + c[3] * dy, c[2]),
			Diam = c[4],
			YawDeg = c[5],
			Tone = (i % 3) + 1,
		})
	end

	-- Tier 3 (Full / Mentok: 23..42) — gleaming towering stacks of golden coins!
	local t3 = {
		{ -1.28,  0.16, 3, 1.14,  20 },
		{  1.28, -0.12, 3, 1.14, -18 },
		{  0.08,  1.20, 2, 1.12,  30 },
		{ -0.16, -1.18, 2, 1.12, -26 },
		{ -1.42,  1.32, 1, 1.10,  12 },
		{  1.44, -1.28, 1, 1.10, -14 },
		{ -1.38, -1.24, 1, 1.10,  22 },
		{  1.38,  1.24, 1, 1.10, -20 },
		{  0.00,  0.00, 4, 1.18,  16 },
		{ -1.26,  0.14, 4, 1.12, -24 },
		{  1.26, -0.10, 4, 1.12,  28 },
		{  0.06,  1.16, 3, 1.10, -10 },
		{ -0.14, -1.14, 3, 1.10,  18 },
		{  0.00,  0.00, 5, 1.16, -14 },
		{ -1.22,  0.12, 5, 1.10,  26 },
		{  1.22, -0.08, 5, 1.10, -22 },
		{  0.00,  0.00, 6, 1.14,  34 },
		{  0.04,  0.02, 7, 1.12, -16 },
		{ -0.04, -0.02, 8, 1.08,  20 },
		{  0.00,  0.00, 9, 1.05,  42 }, -- Shining peak coin!
	}
	for i, c in ipairs(t3) do
		table.insert(PILE_LAYOUT, {
			Offset = Vector3.new(c[1], 0.14 + c[3] * dy, c[2]),
			Diam = c[4],
			YawDeg = c[5],
			Tone = ((i + 1) % 3) + 1,
		})
	end
end

local plotVisibleCount: { [number]: number } = {}
local plotPileFolders: { [number]: Model } = {}
local plotServerPending: { [number]: number } = {}
local plotDisplayedPending: { [number]: number } = {}
local plotClaimEpoch: { [number]: number } = {}

-- Gently keep Bloom soft & warm so golden coins gleam nicely without blinding washout!
local function ensureSubtleCoinBloom()
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "Bloom"
		bloom.Parent = Lighting
	end
	if bloom then
		bloom.Enabled = true
		bloom.Intensity = 0.20
		bloom.Size = 12
		bloom.Threshold = 1.18
	end
end

-- Attach shiny star-sparkle emitters + soft warm golden PointLight around the coin pile!
local function ensureShinyFx(anchor: BasePart): (ParticleEmitter, ParticleEmitter, PointLight)
	local light = anchor:FindFirstChild("CoinGlowLight") :: PointLight?
	if not light then
		local pl = Instance.new("PointLight")
		pl.Name = "CoinGlowLight"
		pl.Color = Color3.fromRGB(255, 212, 68)
		pl.Range = 14
		pl.Brightness = 0
		pl.Parent = anchor
		light = pl
	end

	-- Invisible emitter volume spanning the whole coin pile so sparkles twinkle all around it!
	local fxBox = anchor:FindFirstChild("CoinShinyBox") :: BasePart?
	if not fxBox then
		local box = Instance.new("Part")
		box.Name = "CoinShinyBox"
		box.Anchored = true
		box.CanCollide = false
		box.CanQuery = false
		box.CanTouch = false
		box.Transparency = 1
		box.Size = Vector3.new(6.2, 2.4, 4.2)
		box.CFrame = anchor.CFrame * CFrame.new(0, 1.3, 0)
		box.Parent = anchor
		fxBox = box
	end

	local starGlints = (fxBox :: BasePart):FindFirstChild("CoinStarGlints") :: ParticleEmitter?
	if not starGlints then
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "CoinStarGlints"
		pe.Texture = STAR_SPARKLE_TEX
		pe.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 248, 178)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 218, 68)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		})
		pe.LightEmission = 1
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.35, 0.55),
			NumberSequenceKeypoint.new(0.7, 0.35),
			NumberSequenceKeypoint.new(1, 0),
		})
		pe.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.6, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		})
		pe.RotSpeed = NumberRange.new(-90, 90)
		pe.Rotation = NumberRange.new(0, 360)
		pe.Lifetime = NumberRange.new(0.55, 1.05)
		pe.Speed = NumberRange.new(0.6, 1.8)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Rate = 0
		pe.Parent = fxBox
		starGlints = pe
	end

	local microSparkle = (fxBox :: BasePart):FindFirstChild("CoinMicroSparkles") :: ParticleEmitter?
	if not microSparkle then
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "CoinMicroSparkles"
		pe.Color = ColorSequence.new(Color3.fromRGB(255, 232, 92), Color3.fromRGB(255, 255, 224))
		pe.LightEmission = 1
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.4, 0.22),
			NumberSequenceKeypoint.new(1, 0),
		})
		pe.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		})
		pe.Lifetime = NumberRange.new(0.6, 1.2)
		pe.Speed = NumberRange.new(1.2, 3.2)
		pe.SpreadAngle = Vector2.new(40, 40)
		pe.Rate = 0
		pe.Parent = fxBox
		microSparkle = pe
	end

	return starGlints :: ParticleEmitter, microSparkle :: ParticleEmitter, light :: PointLight
end

local function playCoinDropFx(pitch: number?, worldPos: Vector3?)
	SoundController.PlayCoinDrop(pitch or 1.0, worldPos)
end

local function playCoinAbsorbFx(pitch: number?)
	SoundController.PlayCoinCollect(pitch or 1.0)
end

local function getCollector(plotId: number): Model?
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	local pf = if plots then plots:FindFirstChild("Plot_" .. tostring(plotId)) else nil
	return if pf then pf:FindFirstChild("CoinCollector") :: Model? else nil
end

local function makeCoinPart(diam: number, cf: CFrame, toneIdx: number): BasePart
	local col = GOLD_COLORS[toneIdx] or GOLD_COLORS[1]
	local tmpl = ReplicatedStorage:FindFirstChild("CoinTemplate")
	if tmpl and tmpl:IsA("BasePart") then
		local c = tmpl:Clone()
		c.Anchored = true
		c.CanCollide = false
		c.CanQuery = false
		c.CanTouch = false
		c.CastShadow = true
		c.Color = col
		c.Material = Enum.Material.SmoothPlastic
		c.Reflectance = 0.14 -- Crisp golden shine without blinding Neon washout!
		local aspect = tmpl.Size.Z / math.max(tmpl.Size.X, 0.01)
		c.Size = Vector3.new(diam, 0.26, diam * aspect)
		c.CFrame = cf
		return c
	end

	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = true
	p.Size = Vector3.new(diam, 0.26, diam)
	p.CFrame = cf
	p.Color = col
	p.Material = Enum.Material.SmoothPlastic
	p.Reflectance = 0.14
	return p
end

local function getTargetBlockCount(pendingAmount: number): (number, number)
	if pendingAmount <= 0 then
		return 0, 0 -- Empty
	elseif pendingAmount < 250 then
		local t = math.clamp(pendingAmount / 249, 0, 1)
		return math.floor(3 + t * 5 + 0.5), 1 -- Dikit (3..8)
	elseif pendingAmount < 1000 then
		local t = math.clamp((pendingAmount - 250) / 749, 0, 1)
		return math.floor(10 + t * 12 + 0.5), 2 -- Sedeng (10..22)
	else
		return #PILE_LAYOUT, 3 -- Full / Mentok (42 coins!)
	end
end

local function updateCounterUI(collector: Model, pendingAmount: number, tier: number)
	local anchor = collector:FindFirstChild("CoinPileAnchor")
	if not anchor or not anchor:IsA("BasePart") then return end

	local floatGui = anchor:FindFirstChild("CoinFloatGui")
	if floatGui and floatGui:IsA("BillboardGui") then
		floatGui.Size = UDim2.fromScale(5.6, 1.85)
		floatGui.StudsOffset = Vector3.zero
		floatGui.MaxDistance = 140

		local targetY = if tier == 0 then 4.4 elseif tier == 1 then 5.0 elseif tier == 2 then 5.7 else 7.0
		TweenService:Create(floatGui, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			StudsOffsetWorldSpace = Vector3.new(0, targetY, 0),
		}):Play()

		local lbl = floatGui:FindFirstChild("AmountText", true)
		if lbl and lbl:IsA("TextLabel") then
			local formatted = Constants.FormatNumber(pendingAmount)
			lbl.Text = formatted
			lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			lbl.AutomaticSize = Enum.AutomaticSize.None
			lbl.TextScaled = true
			lbl.Size = UDim2.fromScale(math.clamp(math.max(1, #formatted) * 0.14 + 0.06, 0.22, 0.66), 0.92)
		end
	end

	-- Scale shiny star glints, micro sparkles & soft warm golden glow light with pile size!
	local starGlints, microSparkle, glowLight = ensureShinyFx(anchor)
	starGlints.Rate = if tier == 0 then 0 elseif tier == 1 then 7 elseif tier == 2 then 14 else 22
	microSparkle.Rate = if tier == 0 then 0 elseif tier == 1 then 8 elseif tier == 2 then 15 else 24
	glowLight.Brightness = if tier == 0 then 0 elseif tier == 1 then 0.35 elseif tier == 2 then 0.65 else 0.95

	local shimmer = anchor:FindFirstChild("CoinShimmer", true)
	if shimmer and shimmer:IsA("ParticleEmitter") then
		shimmer.Rate = if tier == 0 then 0 elseif tier == 1 then 4 elseif tier == 2 then 9 else 16
	end
end

local function spawnBulkDropAnim(anchor: BasePart, currentBlocks: number)
	local topIdx = math.clamp(currentBlocks, 1, #PILE_LAYOUT)
	local spec = PILE_LAYOUT[topIdx]
	local restCF = anchor.CFrame
		* CFrame.new(spec.Offset + Vector3.new((math.random() - 0.5) * 0.9, 0.32, (math.random() - 0.5) * 0.9))
		* CFrame.Angles(0, math.rad(math.random(0, 360)), 0)
	local startCF = restCF + Vector3.new(0, 3.2, 0)

	local coin = makeCoinPart(1.16, startCF, math.random(1, 3))
	coin.Name = "FallingBulkCoin"
	coin.Parent = anchor

	local dropTw = TweenService:Create(coin, TweenInfo.new(0.26, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
		CFrame = restCF,
	})
	dropTw:Play()
	dropTw.Completed:Connect(function()
		if not coin.Parent then return end
		local starGlints, microSparkle = ensureShinyFx(anchor)
		starGlints:Emit(4)
		microSparkle:Emit(6)
		task.delay(0.16, function()
			if not coin.Parent then return end
			local shrink = TweenService:Create(coin, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = Vector3.new(0.15, 0.06, 0.15),
				Transparency = 1,
			})
			shrink:Play()
			shrink.Completed:Connect(function()
				if coin.Parent then coin:Destroy() end
			end)
		end)
	end)
end

local function ensurePileFolder(plotId: number, collector: Model): Model
	local existing = plotPileFolders[plotId]
	if existing and existing.Parent == collector then
		return existing
	end
	local old = collector:FindFirstChild("CoinPileBlocks")
	if old then old:Destroy() end
	local f = Instance.new("Model")
	f.Name = "CoinPileBlocks"
	f.Parent = collector

	-- Soft warm golden sheen across the whole coin pile (readable 3D details, zero glare!)
	local hl = Instance.new("Highlight")
	hl.Name = "CoinSoftGlow"
	hl.Adornee = f
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.FillColor = Color3.fromRGB(255, 214, 52)
	hl.FillTransparency = 0.80
	hl.OutlineColor = Color3.fromRGB(255, 236, 128)
	hl.OutlineTransparency = 0.55
	hl.Parent = f

	plotPileFolders[plotId] = f
	return f
end

-- Reusable Juicy 2D PNG Loot Pickup Animation:
-- 1. Pop Out (fountain arc upward & outward) -> 2. Fall to Ground + Crisp Bounce + Settle
-- -> 3. Magnetic Swoop into Player's Body WITH White Trail -> Count-up + BOING fires ONLY on arrival!
function CoinCollectorController.SpawnItemPickupFx(
	originPos: Vector3,
	groundY: number,
	targetPlayer: Player?,
	iconAssetId: string,
	totalAmount: number,
	currencyKey: string?,
	preferredCount: number?
)
	if totalAmount <= 0 then return end
	local char = if targetPlayer then targetPlayer.Character else nil
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then return end

	local isLocalOwner = (targetPlayer == Players.LocalPlayer)
	if isLocalOwner and currencyKey and pickupCallbacks.ReserveCurrency then
		pickupCallbacks.ReserveCurrency(currencyKey, totalAmount)
	end

	-- Exact count: 5 floating PNG icons for >= 5 coins (e.g. 1000 -> 5x "+200"), or exact amount if < 5
	local iconCount = if preferredCount then math.min(totalAmount, preferredCount) else math.min(totalAmount, 5)
	local baseChunk = math.floor(totalAmount / iconCount)
	local remainder = totalAmount - baseChunk * iconCount

	for i = 1, iconCount do
		local chunkVal = baseChunk + (if i <= remainder then 1 else 0)
		task.spawn(function()
			task.wait((i - 1) * 0.032)

			-- Invisible lightweight world anchor carrying the 2D PNG BillboardGui + White Trail
			local orb = Instance.new("Part")
			orb.Name = "FloatingLootIcon"
			orb.Anchored = true
			orb.CanCollide = false
			orb.CanQuery = false
			orb.CanTouch = false
			orb.CastShadow = false
			orb.Transparency = 1
			orb.Size = Vector3.new(0.4, 0.4, 0.4)
			orb.Position = originPos
			orb.Parent = Workspace

			-- White luminous trail (stays OFF while popping/bouncing, turns ON when zipping into player!)
			local attTop = Instance.new("Attachment")
			attTop.Position = Vector3.new(0, 0.42, 0)
			attTop.Parent = orb
			local attBot = Instance.new("Attachment")
			attBot.Position = Vector3.new(0, -0.42, 0)
			attBot.Parent = orb

			local trail = Instance.new("Trail")
			trail.Name = "PickupWhiteTrail"
			trail.Attachment0 = attTop
			trail.Attachment1 = attBot
			trail.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
			trail.LightEmission = 0.92
			trail.LightInfluence = 0
			trail.FaceCamera = true
			trail.Lifetime = 0.26
			trail.MinLength = 0.04
			trail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.04),
				NumberSequenceKeypoint.new(0.5, 0.28),
				NumberSequenceKeypoint.new(1, 1),
			})
			trail.WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1.0),
				NumberSequenceKeypoint.new(0.45, 0.65),
				NumberSequenceKeypoint.new(1, 0),
			})
			trail.Enabled = false
			trail.Parent = orb

			-- Crisp 2D PNG Icon + "+200" Black-Outlined Label floating in BillboardGui!
			local bb = Instance.new("BillboardGui")
			bb.Name = "LootIconGui"
			bb.Adornee = orb
			bb.Size = UDim2.fromOffset(116, 62)
			bb.AlwaysOnTop = true
			bb.LightInfluence = 0
			bb.MaxDistance = 120
			bb.Parent = orb

			local holder = Instance.new("Frame")
			holder.Name = "Holder"
			holder.AnchorPoint = Vector2.new(0.5, 0.5)
			holder.Position = UDim2.fromScale(0.5, 0.5)
			holder.Size = UDim2.fromScale(1, 1)
			holder.BackgroundTransparency = 1
			holder.Parent = bb

			local uiScale = Instance.new("UIScale")
			uiScale.Scale = 0.15
			uiScale.Parent = holder

			local ico = Instance.new("ImageLabel")
			ico.Name = "Icon"
			ico.AnchorPoint = Vector2.new(0.5, 0.5)
			ico.Position = UDim2.fromScale(0.32, 0.5)
			ico.Size = UDim2.fromOffset(48, 48)
			ico.BackgroundTransparency = 1
			ico.Image = iconAssetId
			ico.ScaleType = Enum.ScaleType.Fit
			ico.ZIndex = 2
			ico.Parent = holder

			local amtLbl = Instance.new("TextLabel")
			amtLbl.Name = "ChunkText"
			amtLbl.AnchorPoint = Vector2.new(0, 0.5)
			amtLbl.Position = UDim2.new(0.54, -4, 0.52, 0)
			amtLbl.Size = UDim2.fromOffset(66, 32)
			amtLbl.BackgroundTransparency = 1
			amtLbl.FontFace = Constants.GAME_FONT
			amtLbl.Text = "+" .. Constants.FormatNumber(chunkVal)
			amtLbl.TextColor3 = Color3.fromRGB(255, 248, 224)
			amtLbl.TextXAlignment = Enum.TextXAlignment.Left
			amtLbl.TextScaled = true
			amtLbl.ZIndex = 3
			amtLbl.Parent = holder

			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(14, 14, 20)
			stroke.Thickness = 3.2
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
			stroke.Parent = amtLbl

			-- Elastic pop-out scale as icon launches!
			TweenService:Create(uiScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Scale = 1.0,
			}):Play()

			-- Stage 1 & 2: Pop Out upward/outward -> Fall to ground -> Crisp little bounce -> Settle!
			local angle = ((i - 1) / iconCount) * math.pi * 2 + (math.random() - 0.5) * 0.45
			local horizSpeed = 7.5 + math.random() * 4.5
			local vx = math.cos(angle) * horizSpeed
			local vz = math.sin(angle) * horizSpeed
			local vy = 17.5 + math.random() * 4.5
			local gravity = -64
			local pos = originPos + Vector3.new(math.cos(angle) * 0.5, 0.3, math.sin(angle) * 0.5)
			local restY = groundY + 0.95
			local bounces = 0

			local lastT = os.clock()
			while orb.Parent do
				local now = os.clock()
				local dt = math.clamp(now - lastT, 0.001, 0.05)
				lastT = now

				vy += gravity * dt
				pos += Vector3.new(vx * dt, vy * dt, vz * dt)

				if pos.Y <= restY and vy < 0 then
					pos = Vector3.new(pos.X, restY, pos.Z)
					bounces += 1
					if bounces == 1 then
						-- Crisp ground bounce + tiny squash pop!
						vy = math.abs(vy) * 0.36
						vx *= 0.48
						vz *= 0.48
						uiScale.Scale = 0.84
						TweenService:Create(uiScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
							Scale = 1.0,
						}):Play()
						if isLocalOwner then
							SoundController.PlayCoinBounce(0.95 + i * 0.04)
						end
					else
						-- Settled on ground!
						break
					end
				end

				orb.Position = pos
				RunService.RenderStepped:Wait()
			end

			-- Brief grounded rest so player clearly sees the popped "+200" icons on the ground before zipping in!
			local restDur = 0.16 + (i - 1) * 0.055
			local tRest = os.clock()
			while orb.Parent and os.clock() - tRest < restDur do
				local bob = math.sin((os.clock() - tRest) * 14) * 0.10
				orb.Position = Vector3.new(pos.X, restY + bob, pos.Z)
				RunService.RenderStepped:Wait()
			end

			-- Stage 3: Turn ON crisp White Trail & zip smoothly into the player's body!
			trail.Enabled = true
			local fromPos = orb.Position
			local sideSign = if i % 2 == 0 then 1 else -1
			local perpVec = Vector3.new(-math.sin(angle), 0, math.cos(angle)) * (1.8 * sideSign)
			local tHome = os.clock()
			local homeDur = 0.28

			while orb.Parent and hrp.Parent and os.clock() - tHome < homeDur do
				local a = math.clamp((os.clock() - tHome) / homeDur, 0, 1)
				local ease = a * a * (1.25 - 0.25 * a) -- snappy accelerating magnetic pull!
				local targetPos = hrp.Position + Vector3.new(0, 0.45, 0)
				local midControl = fromPos:Lerp(targetPos, 0.45) + Vector3.new(0, 2.0, 0) + perpVec

				-- Smooth quadratic Bezier arc so the white trail curves gracefully into the torso!
				local p1 = fromPos:Lerp(midControl, ease)
				local p2 = midControl:Lerp(targetPos, ease)
				orb.Position = p1:Lerp(p2, ease)

				if a > 0.72 then
					local shrinkA = (a - 0.72) / 0.28
					uiScale.Scale = math.max(0.15, 1.0 - shrinkA * 0.85)
				end
				RunService.RenderStepped:Wait()
			end

			-- Arrived inside player's body! Hide icon, let white trail fade naturally, play clink, trigger HUD count-up!
			bb.Enabled = false
			trail.Enabled = false
			if isLocalOwner then
				playCoinAbsorbFx(0.95 + (i / iconCount) * 0.22)
				if currencyKey and pickupCallbacks.DeliverCurrency then
					pickupCallbacks.DeliverCurrency(currencyKey, chunkVal)
				end
			end
			Debris:AddItem(orb, 0.34)
		end)
	end
end

-- Apply the current displayed pending amount to the platform's counter UI + 3D stacked coin blocks!
local function syncPileVisualToDisplayed(plotId: number, collector: Model, anchor: BasePart, displayedAmount: number, emitSparkles: boolean?)
	local pileFolder = ensurePileFolder(plotId, collector)
	local targetCount, tier = getTargetBlockCount(displayedAmount)
	local prevCount = plotVisibleCount[plotId] or 0

	updateCounterUI(collector, displayedAmount, tier)

	if emitSparkles then
		local starGlints, microSparkle = ensureShinyFx(anchor)
		starGlints:Emit(3)
		microSparkle:Emit(5)
	end

	if targetCount > prevCount then
		local newlyAdded = targetCount - prevCount
		plotVisibleCount[plotId] = targetCount
		task.spawn(function()
			for idx = prevCount + 1, targetCount do
				local spec = PILE_LAYOUT[idx]
				if spec and pileFolder.Parent then
					local finalCF = anchor.CFrame
						* CFrame.new(spec.Offset)
						* CFrame.Angles(0, math.rad(spec.YawDeg), 0)
					local startCF = finalCF + Vector3.new(0, 1.35, 0)
					local blk = makeCoinPart(spec.Diam, startCF, spec.Tone)
					blk.Name = "CoinBlock_" .. tostring(idx)
					blk.Parent = pileFolder

					TweenService:Create(blk, TweenInfo.new(0.20, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
						CFrame = finalCF,
					}):Play()

					if newlyAdded > 1 then
						task.wait(0.035)
					end
				end
			end
		end)
	elseif targetCount < prevCount then
		for i = prevCount, targetCount + 1, -1 do
			local blk = pileFolder:FindFirstChild("CoinBlock_" .. tostring(i))
			if blk then blk:Destroy() end
		end
		plotVisibleCount[plotId] = targetCount
	end
end

-- 3D Spinning Gold Coins pop out of the dead monster -> brief hover -> curve with golden-white trail straight to CoinCollector platform!
-- Platform counter & 3D coin pile ONLY increment when each flying coin actually lands on the platform!
local function launchMonsterCoinsToPlatform(
	plotId: number,
	collector: Model,
	anchor: BasePart,
	dropPos: Vector3,
	deltaAdded: number,
	isBoss: boolean,
	epoch: number
)
	local coinCount = if isBoss
		then math.clamp(math.floor(7 + math.log10(math.max(10, deltaAdded)) * 1.4), 7, 12)
		elseif deltaAdded >= 80 then 4
		elseif deltaAdded >= 25 then 3
		else 2
	coinCount = math.min(coinCount, math.max(1, deltaAdded))

	local baseChunk = math.floor(deltaAdded / coinCount)
	local remainder = deltaAdded - baseChunk * coinCount

	for i = 1, coinCount do
		local chunk = baseChunk + (if i <= remainder then 1 else 0)
		task.spawn(function()
			task.wait((i - 1) * (if isBoss then 0.04 else 0.035))
			if not anchor.Parent then return end

			local coin = makeCoinPart(if isBoss then 1.32 else 1.12, CFrame.new(dropPos), ((i - 1) % 3) + 1)
			coin.Name = "FlyingMonsterCoin"
			coin.CastShadow = false
			coin.Parent = Workspace

			-- Crisp luminous golden-white trail while flying from monster to platform!
			local att0 = Instance.new("Attachment")
			att0.Position = Vector3.new(0, 0.36, 0)
			att0.Parent = coin
			local att1 = Instance.new("Attachment")
			att1.Position = Vector3.new(0, -0.36, 0)
			att1.Parent = coin

			local trail = Instance.new("Trail")
			trail.Attachment0 = att0
			trail.Attachment1 = att1
			trail.Color = ColorSequence.new(Color3.fromRGB(255, 242, 134), Color3.fromRGB(255, 255, 255))
			trail.LightEmission = 0.85
			trail.FaceCamera = true
			trail.Lifetime = 0.24
			trail.MinLength = 0.05
			trail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.10),
				NumberSequenceKeypoint.new(1, 1),
			})
			trail.WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.95),
				NumberSequenceKeypoint.new(1, 0),
			})
			trail.Parent = coin

			-- Stage 1: Pop outward & upward out of the defeated monster!
			local angle = ((i - 1) / coinCount) * math.pi * 2 + (math.random() - 0.5) * 0.55
			local scatterR = (if isBoss then 4.2 else 2.6) + math.random() * 1.8
			local popHeight = (if isBoss then 4.8 else 3.2) + math.random() * 1.5
			local popStart = dropPos + Vector3.new(0, 0.8, 0)
			local popPeak = dropPos + Vector3.new(math.cos(angle) * scatterR, popHeight, math.sin(angle) * scatterR)

			local spinAngle = math.random() * math.pi * 2
			local popDur = 0.24
			local t0 = os.clock()
			while coin.Parent do
				local a = math.clamp((os.clock() - t0) / popDur, 0, 1)
				local ease = 1 - (1 - a) * (1 - a)
				local p = popStart:Lerp(popPeak, ease) + Vector3.new(0, math.sin(a * math.pi) * 1.1, 0)
				spinAngle += 0.26
				coin.CFrame = CFrame.new(p) * CFrame.Angles(math.rad(72), spinAngle, 0)
				if a >= 1 then break end
				RunService.RenderStepped:Wait()
			end

			-- Stage 2: Brief midair hang so the drop reads clearly before zipping to the platform!
			local hangDur = 0.08 + math.random() * 0.06
			local tHang = os.clock()
			while coin.Parent and os.clock() - tHang < hangDur do
				local bob = math.sin((os.clock() - tHang) * 16) * 0.14
				spinAngle += 0.22
				coin.CFrame = CFrame.new(popPeak + Vector3.new(0, bob, 0)) * CFrame.Angles(math.rad(78), spinAngle, 0)
				RunService.RenderStepped:Wait()
			end

			-- Stage 3: High curved Bezier arc straight onto the Coin Collector platform!
			if not coin.Parent or not anchor.Parent then
				if coin.Parent then coin:Destroy() end
				return
			end
			local fromPos = coin.Position
			local curIdx = math.clamp((plotVisibleCount[plotId] or 0) + 1, 1, #PILE_LAYOUT)
			local spec = PILE_LAYOUT[curIdx]
			local landingPos = (anchor.CFrame * CFrame.new(spec.Offset)).Position + Vector3.new(0, 0.25, 0)
			local dist = (landingPos - fromPos).Magnitude
			local flyDur = math.clamp(0.32 + dist * 0.0045, 0.34, 0.62)
			local sideSign = if i % 2 == 0 then 1 else -1
			local flatDir = Vector3.new(landingPos.X - fromPos.X, 0, landingPos.Z - fromPos.Z)
			local sideVec = if flatDir.Magnitude > 0.1
				then Vector3.new(-flatDir.Z, 0, flatDir.X).Unit * (math.min(7.5, dist * 0.14) * sideSign)
				else Vector3.zero
			local arcH = math.clamp(5.5 + dist * 0.12, 6.0, 15.0)
			local ctrl = fromPos:Lerp(landingPos, 0.48) + Vector3.new(0, arcH, 0) + sideVec

			local tFly = os.clock()
			while coin.Parent and anchor.Parent do
				local a = math.clamp((os.clock() - tFly) / flyDur, 0, 1)
				-- Snappy accelerating swoop into platform!
				local ease = a * a * (1.35 - 0.35 * a)
				local p1 = fromPos:Lerp(ctrl, ease)
				local p2 = ctrl:Lerp(landingPos, ease)
				local cur = p1:Lerp(p2, ease)
				spinAngle += 0.34
				local tilt = math.rad(78 * (1 - a)) -- Flattens cleanly as it lands on stack!
				coin.CFrame = CFrame.new(cur) * CFrame.Angles(tilt, spinAngle, 0)
				if a >= 1 then break end
				RunService.RenderStepped:Wait()
			end

			-- Stage 4: Landed on the platform! Increment platform counter & 3D coin pile NOW!
			if coin.Parent then
				coin.Transparency = 1
				trail.Enabled = false
				Debris:AddItem(coin, 0.28)
			end

			if anchor.Parent and (plotClaimEpoch[plotId] or 0) == epoch then
				local cap = plotServerPending[plotId] or 0
				local nextDisp = math.min(cap, (plotDisplayedPending[plotId] or 0) + chunk)
				plotDisplayedPending[plotId] = nextDisp
				syncPileVisualToDisplayed(plotId, collector, anchor, nextDisp, true)

				if i == 1 or i == coinCount or i % 2 == 0 then
					playCoinDropFx(0.94 + (i / coinCount) * 0.18, anchor.Position)
				end
			end
		end)
	end
end

local function handleCoinUpdate(
	plotId: number,
	pendingAmount: number,
	deltaAdded: number,
	claimedAmount: number?,
	claimerUserId: number?,
	dropPos: Vector3?,
	isBoss: boolean?
)
	local collector = getCollector(plotId)
	if not collector then return end
	local anchor = collector:FindFirstChild("CoinPileAnchor")
	if not anchor or not anchor:IsA("BasePart") then return end

	plotServerPending[plotId] = pendingAmount

	if claimedAmount and claimedAmount > 0 then
		plotClaimEpoch[plotId] = (plotClaimEpoch[plotId] or 0) + 1
		plotDisplayedPending[plotId] = 0
		local pileFolder = ensurePileFolder(plotId, collector)
		updateCounterUI(collector, 0, 0)

		local starGlints, microSparkle = ensureShinyFx(anchor)
		starGlints:Emit(24)
		microSparkle:Emit(32)

		local isLocalOwner = (claimerUserId == nil or claimerUserId == Players.LocalPlayer.UserId)
		if isLocalOwner and pickupCallbacks.PlayCurrencyBurst then
			-- Juicy 2D PNG burst -> hover -> swoop directly into HUD Currency GUI + count-up SFX + Buy Money SFX!
			local burstCount = math.clamp(math.floor(10 + math.log10(math.max(10, claimedAmount)) * 2.5), 10, 18)
			pickupCallbacks.PlayCurrencyBurst("Coins", claimedAmount, anchor.Position + Vector3.new(0, 1.2, 0), burstCount)
		end
		for _, ch in ipairs(pileFolder:GetChildren()) do
			if ch:IsA("BasePart") then
				local pop = TweenService:Create(ch, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
					Position = ch.Position + Vector3.new(0, 1.4, 0),
					Transparency = 1,
				})
				pop:Play()
				Debris:AddItem(ch, 0.22)
			end
		end
		plotVisibleCount[plotId] = 0
		return
	end

	-- Monster Death Drop: fly 3D golden coins from dropPos -> CoinCollector platform & increment pile ON ARRIVAL!
	if deltaAdded > 0 and typeof(dropPos) == "Vector3" then
		local cam = Workspace.CurrentCamera
		local camDist = if cam then (cam.CFrame.Position - anchor.Position).Magnitude else 0
		if camDist <= 155 then
			local epoch = plotClaimEpoch[plotId] or 0
			launchMonsterCoinsToPlatform(plotId, collector, anchor, dropPos, deltaAdded, isBoss == true, epoch)
			return
		end
	end

	-- Fallback (reset / far plot / join sync): update displayed pile directly
	plotDisplayedPending[plotId] = pendingAmount
	syncPileVisualToDisplayed(plotId, collector, anchor, pendingAmount, deltaAdded > 0)
	if deltaAdded > 0 then
		task.spawn(function()
			local drops = if deltaAdded >= 120 then 3 elseif deltaAdded >= 40 then 2 else 1
			for _ = 1, drops do
				if anchor.Parent then
					spawnBulkDropAnim(anchor, math.max(1, plotVisibleCount[plotId] or 1))
				end
				task.wait(0.11)
			end
		end)
	end
end

function CoinCollectorController.Start(callbacks: PickupCallbacks?)
	if callbacks then
		pickupCallbacks = callbacks
	end
	ensureSubtleCoinBloom()
	local PlotCoinUpdate = Remotes.Get("PlotCoinUpdate")
	PlotCoinUpdate.OnClientEvent:Connect(function(
		plotId: number,
		pendingAmount: number,
		deltaAdded: number,
		claimedAmount: number?,
		claimerUserId: number?,
		dropPos: Vector3?,
		isBoss: boolean?
	)
		if type(plotId) ~= "number" or type(pendingAmount) ~= "number" then return end
		handleCoinUpdate(plotId, pendingAmount, deltaAdded or 0, claimedAmount, claimerUserId, dropPos, isBoss)
	end)

	-- Boss Heart drops burst right out of the defeated Boss's 3D world position & swoop straight into BossHearts HUD!
	local BossHeartDropFx = Remotes.Get("BossHeartDropFx")
	BossHeartDropFx.OnClientEvent:Connect(function(heartsAmount: number, bossDeathPos: Vector3?)
		if type(heartsAmount) ~= "number" or heartsAmount <= 0 then return end
		if pickupCallbacks.PlayCurrencyBurst then
			local iconCount = math.clamp(heartsAmount, 1, 14)
			local origin = if typeof(bossDeathPos) == "Vector3" then bossDeathPos + Vector3.new(0, 2.2, 0) else nil
			pickupCallbacks.PlayCurrencyBurst("BossHearts", heartsAmount, origin, iconCount)
		end
	end)

	-- Boss Gem drops burst right out of the defeated Boss's 3D world position & swoop straight into Purple Gems HUD!
	local GemDropFx = Remotes.Get("GemDropFx")
	GemDropFx.OnClientEvent:Connect(function(gemsAmount: number, bossDeathPos: Vector3?)
		if type(gemsAmount) ~= "number" or gemsAmount <= 0 then return end
		if pickupCallbacks.PlayCurrencyBurst then
			local iconCount = math.clamp(math.floor(4 + math.log10(math.max(10, gemsAmount)) * 2.2), 5, 14)
			local origin = if typeof(bossDeathPos) == "Vector3" then bossDeathPos + Vector3.new(0, 2.6, 0) else nil
			pickupCallbacks.PlayCurrencyBurst("Gems", gemsAmount, origin, iconCount)
		end
	end)
end

return CoinCollectorController
