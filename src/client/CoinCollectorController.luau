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

local CoinCollectorController = {}

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

-- Subtle warm golden Neon hues (catches Bloom softly without washing out white!)
local GOLD_COLORS = {
	Color3.fromRGB(244, 188, 34),
	Color3.fromRGB(255, 206, 48),
	Color3.fromRGB(234, 174, 28),
}

local STAR_SPARKLE_TEX = "rbxthumb://type=Asset&id=17368097932&w=150&h=150" -- Crisp twinkling star glint!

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
local plotPileFolders: { [number]: Folder } = {}

-- Gently ensure subtle warm Bloom is active so glowing golden coins have a crisp shiny halo!
local function ensureSubtleCoinBloom()
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "Bloom"
		bloom.Parent = Lighting
	end
	if bloom then
		bloom.Enabled = true
		bloom.Intensity = math.max(bloom.Intensity, 0.42)
		bloom.Size = math.max(bloom.Size, 18)
		bloom.Threshold = math.min(bloom.Threshold, 0.92)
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

local function playCoinClink(pitch: number, vol: number?)
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/electronicpingshort.wav"
		s.Volume = vol or 0.14
		s.PlaybackSpeed = pitch
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, 1.2)
	end)
end

local function playClaimFanfare()
	task.spawn(function()
		playCoinClink(1.45, 0.28)
		task.wait(0.06)
		playCoinClink(1.75, 0.30)
		task.wait(0.06)
		playCoinClink(2.10, 0.32)
	end)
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
		c.Material = Enum.Material.Neon -- Soft glowing golden shine with Bloom!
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
	p.Material = Enum.Material.Neon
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
		local targetY = if tier == 0 then 2.3 elseif tier == 1 then 2.8 elseif tier == 2 then 3.5 else 4.9
		TweenService:Create(floatGui, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			StudsOffsetWorldSpace = Vector3.new(0, targetY, 0),
		}):Play()

		local lbl = floatGui:FindFirstChild("AmountText", true)
		if lbl and lbl:IsA("TextLabel") then
			lbl.Text = Constants.FormatNumber(pendingAmount)
			lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		end
	end

	-- Scale shiny star glints, micro sparkles & warm golden glow light with pile size!
	local starGlints, microSparkle, glowLight = ensureShinyFx(anchor)
	starGlints.Rate = if tier == 0 then 0 elseif tier == 1 then 7 elseif tier == 2 then 14 else 24
	microSparkle.Rate = if tier == 0 then 0 elseif tier == 1 then 8 elseif tier == 2 then 16 else 28
	glowLight.Brightness = if tier == 0 then 0 elseif tier == 1 then 0.55 elseif tier == 2 then 1.05 else 1.55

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

local function ensurePileFolder(plotId: number, collector: Model): Folder
	local existing = plotPileFolders[plotId]
	if existing and existing.Parent == collector then
		return existing
	end
	local old = collector:FindFirstChild("CoinPileBlocks")
	if old then old:Destroy() end
	local f = Instance.new("Folder")
	f.Name = "CoinPileBlocks"
	f.Parent = collector
	plotPileFolders[plotId] = f
	return f
end

-- Juicy 3-Stage 3D Coin Pickup Animation:
-- 1. Fountain jump upward & outward -> 2. Brief mid-air floating spin -> 3. Magnetic swoop straight into player's body!
local function playFlyingCoinsToPlayer(anchor: BasePart, claimedAmount: number)
	local localPlayer = Players.LocalPlayer
	local char = localPlayer and localPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then return end

	-- Only home into local player if they are near this collector (their own claim!)
	if (hrp.Position - anchor.Position).Magnitude > 35 then return end

	local coinCount = math.clamp(math.floor(4 + math.log10(math.max(10, claimedAmount)) * 2.2), 5, 10)
	local baseOrigin = anchor.Position + Vector3.new(0, 1.0, 0)

	for i = 1, coinCount do
		task.spawn(function()
			task.wait((i - 1) * 0.028)
			local angle = ((i - 1) / coinCount) * math.pi * 2 + math.random() * 0.6
			local spread = 2.0 + math.random() * 2.4
			local peakY = 3.4 + math.random() * 2.2
			local startPos = baseOrigin + Vector3.new((math.random() - 0.5) * 2.5, 0, (math.random() - 0.5) * 2.0)
			local hoverPos = baseOrigin + Vector3.new(math.cos(angle) * spread, peakY, math.sin(angle) * spread)

			local coin = makeCoinPart(1.05, CFrame.new(startPos), ((i - 1) % 3) + 1)
			coin.Name = "FlyingRewardCoin"
			coin.CastShadow = false
			coin.Parent = Workspace

			-- Stage 1: Pop-Jump upward in a crisp fountain arc (0.24s)
			local t0 = os.clock()
			local jumpDur = 0.24
			while coin.Parent and os.clock() - t0 < jumpDur do
				local a = math.clamp((os.clock() - t0) / jumpDur, 0, 1)
				local ease = 1 - (1 - a) * (1 - a) * (1 - a)
				local pos = startPos:Lerp(hoverPos, ease) + Vector3.new(0, math.sin(a * math.pi) * 1.1, 0)
				local spin = (os.clock() - t0) * 12
				coin.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(75), spin, 0)
				RunService.RenderStepped:Wait()
			end

			-- Stage 2: Dramatic mid-air float & gentle bob (0.20s)
			local tFloat = os.clock()
			local floatDur = 0.20 + (i - 1) * 0.022
			while coin.Parent and os.clock() - tFloat < floatDur do
				local dt = os.clock() - tFloat
				local bob = math.sin(dt * 12) * 0.22
				coin.CFrame = CFrame.new(hoverPos + Vector3.new(0, bob, 0)) * CFrame.Angles(math.rad(75), (os.clock() - t0) * 9, 0)
				RunService.RenderStepped:Wait()
			end

			-- Stage 3: Magnetic swoop accelerating right into the player's body! (0.24s)
			local tHome = os.clock()
			local homeDur = 0.24
			local fromPos = coin.Position
			local origSize = coin.Size
			while coin.Parent and hrp.Parent and os.clock() - tHome < homeDur do
				local a = math.clamp((os.clock() - tHome) / homeDur, 0, 1)
				local ease = a * a * a -- brisk magnetic pull acceleration!
				local targetPos = hrp.Position + Vector3.new(0, 0.5, 0)
				local pos = fromPos:Lerp(targetPos, ease)
				local shrink = 1 - ease * 0.65
				coin.Size = origSize * shrink
				coin.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(75), (os.clock() - t0) * 18, 0)
				RunService.RenderStepped:Wait()
			end

			if coin.Parent then
				coin:Destroy()
			end
			if i == 1 or i == coinCount or i % 2 == 0 then
				playCoinClink(1.45 + (i / coinCount) * 0.75, 0.20)
			end
		end)
	end
end

local function handleCoinUpdate(plotId: number, pendingAmount: number, deltaAdded: number, claimedAmount: number?)
	local collector = getCollector(plotId)
	if not collector then return end
	local anchor = collector:FindFirstChild("CoinPileAnchor")
	if not anchor or not anchor:IsA("BasePart") then return end

	local pileFolder = ensurePileFolder(plotId, collector)
	local targetCount, tier = getTargetBlockCount(pendingAmount)
	local prevCount = plotVisibleCount[plotId] or 0

	updateCounterUI(collector, pendingAmount, tier)

	if claimedAmount and claimedAmount > 0 then
		playClaimFanfare()
		local starGlints, microSparkle = ensureShinyFx(anchor)
		starGlints:Emit(24)
		microSparkle:Emit(32)
		playFlyingCoinsToPlayer(anchor, claimedAmount)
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
					local startCF = finalCF + Vector3.new(0, 3.0, 0)
					local blk = makeCoinPart(spec.Diam, startCF, spec.Tone)
					blk.Name = "CoinBlock_" .. tostring(idx)
					blk.Parent = pileFolder

					TweenService:Create(blk, TweenInfo.new(0.26, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
						CFrame = finalCF,
					}):Play()

					if idx == targetCount or idx % 3 == 0 then
						playCoinClink(1.15 + (idx / #PILE_LAYOUT) * 0.7, 0.12)
					end
					if newlyAdded > 1 then
						task.wait(0.045)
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

	if deltaAdded > 0 then
		task.spawn(function()
			local drops = if deltaAdded >= 120 then 3 elseif deltaAdded >= 40 then 2 else 1
			for _ = 1, drops do
				if anchor.Parent then
					spawnBulkDropAnim(anchor, math.max(1, targetCount))
				end
				task.wait(0.11)
			end
		end)
	end
end

function CoinCollectorController.Start()
	ensureSubtleCoinBloom()
	local PlotCoinUpdate = Remotes.Get("PlotCoinUpdate")
	PlotCoinUpdate.OnClientEvent:Connect(function(plotId: number, pendingAmount: number, deltaAdded: number, claimedAmount: number?)
		if type(plotId) ~= "number" or type(pendingAmount) ~= "number" then return end
		handleCoinUpdate(plotId, pendingAmount, deltaAdded or 0, claimedAmount)
	end)
end

return CoinCollectorController
