--!strict

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local CoinCollectorController = {}

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

local GOLD_COLORS = {
	Color3.fromRGB(255, 212, 48),
	Color3.fromRGB(246, 188, 36),
	Color3.fromRGB(255, 228, 86),
}

-- 42 Handcrafted Classic-Stud Golden Coin Stack Positions (relative to CoinPileAnchor!)
-- Tier 1 (Dikit: 1..249)   = blocks 1..8
-- Tier 2 (Sedeng: 250..999) = blocks 9..22
-- Tier 3 (Mentok: 1000+)    = blocks 23..42 (towering golden treasure pyramid!)
type CoinBlockSpec = {
	Offset: Vector3,
	Size: Vector3,
	YawDeg: number,
	Tone: number,
}

local PILE_LAYOUT: { CoinBlockSpec } = {}
do
	-- Layer 1 (Base spread - 12 wide golden coin stacks, y = 0.25)
	local baseCoords = {
		{  0.0,  0.0, 2.2, 12 }, -- 1 (center)
		{ -2.4,  0.4, 2.0, -8 }, -- 2
		{  2.4, -0.3, 2.0, 18 }, -- 3
		{  0.2,  2.1, 1.9, 25 }, -- 4
		{ -0.4, -2.0, 1.9, -15 },-- 5
		{ -2.6, -1.8, 1.8, 32 }, -- 6
		{  2.6,  1.8, 1.8, -22 },-- 7
		{  0.0,  0.0, 2.0, 5 },  -- 8 (2nd stack on center -> completes Tier 1!)
		-- Tier 2 base widening + mid mound (9..22)
		{ -4.6,  0.1, 1.9, 14 }, -- 9
		{  4.6,  0.2, 1.9, -18 },-- 10
		{ -2.3,  2.2, 1.8, 8 },  -- 11
		{  2.4, -2.1, 1.8, -12 },-- 12
		{ -4.4, -1.7, 1.7, 28 }, -- 13
		{  4.4,  1.7, 1.7, -26 },-- 14
	}
	for i, c in ipairs(baseCoords) do
		local y = if i == 8 then 0.80 else 0.28
		table.insert(PILE_LAYOUT, {
			Offset = Vector3.new(c[1], y, c[2]),
			Size = Vector3.new(c[3], 0.52, c[3]),
			YawDeg = c[4],
			Tone = ((i - 1) % 3) + 1,
		})
	end

	-- Layer 2 (Mid stacks - blocks 15..22, y = 0.80..1.35)
	local midCoords = {
		{ -2.3,  0.3, 0.80, 1.9, 15 },
		{  2.3, -0.2, 0.80, 1.9, -10 },
		{  0.2,  1.9, 0.80, 1.8, 22 },
		{ -0.3, -1.8, 0.80, 1.8, -20 },
		{  0.0,  0.0, 1.34, 2.0, 30 },
		{ -2.0, -1.2, 0.80, 1.7, 12 },
		{  2.1,  1.3, 0.80, 1.7, -14 },
		{ -1.4,  0.2, 1.34, 1.85, -8 },
	}
	for i, c in ipairs(midCoords) do
		table.insert(PILE_LAYOUT, {
			Offset = Vector3.new(c[1], c[3], c[2]),
			Size = Vector3.new(c[4], 0.52, c[4]),
			YawDeg = c[5],
			Tone = (i % 3) + 1,
		})
	end

	-- Tier 3 (Full / Mentok towering treasure mountain - blocks 23..42, y = 1.34..5.2!)
	local towerCoords = {
		{  1.5, -0.2, 1.34, 1.85, 16 },
		{  0.1,  1.4, 1.34, 1.75, -18 },
		{ -0.2, -1.4, 1.34, 1.75, 24 },
		{ -3.6,  0.1, 0.80, 1.75, -12 },
		{  3.7,  0.1, 0.80, 1.75, 20 },
		{  0.0,  0.0, 1.88, 1.95, 6 },
		{ -1.4,  0.3, 1.88, 1.75, -22 },
		{  1.4, -0.3, 1.88, 1.75, 18 },
		{  0.1,  1.2, 1.88, 1.65, 32 },
		{ -0.1, -1.2, 1.88, 1.65, -28 },
		{  0.0,  0.0, 2.42, 1.90, 14 },
		{ -1.2, -0.2, 2.42, 1.65, -12 },
		{  1.2,  0.3, 2.42, 1.65, 22 },
		{  0.0,  0.0, 2.96, 1.80, -8 },
		{ -0.9,  0.3, 2.96, 1.55, 28 },
		{  0.9, -0.2, 2.96, 1.55, -18 },
		{  0.0,  0.0, 3.50, 1.70, 18 },
		{  0.2,  0.1, 4.04, 1.55, -24 },
		{ -0.1, -0.1, 4.58, 1.40, 12 },
		{  0.0,  0.0, 5.10, 1.22, 35 }, -- Crown golden coin stack at peak!
	}
	for i, c in ipairs(towerCoords) do
		table.insert(PILE_LAYOUT, {
			Offset = Vector3.new(c[1], c[3], c[2]),
			Size = Vector3.new(c[4], 0.52, c[4]),
			YawDeg = c[5],
			Tone = ((i + 1) % 3) + 1,
		})
	end
end

local plotVisibleCount: { [number]: number } = {}
local plotPileFolders: { [number]: Folder } = {}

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

local function makeCoinStudPart(size: Vector3, cf: CFrame, toneIdx: number): BasePart
	local tmpl = ReplicatedStorage:FindFirstChild("CoinTemplate")
	if tmpl and tmpl:IsA("BasePart") then
		local c = tmpl:Clone()
		c.Anchored = true
		c.CanCollide = false
		c.CanQuery = false
		c.CanTouch = false
		c.CastShadow = true
		-- Keep coin thickness flush (~0.48) so stacked coin towers rest cleanly with zero floating gap!
		local diam = math.clamp(size.X * 1.25, 1.85, 2.85)
		c.Size = Vector3.new(diam, 0.50, diam * (tmpl.Size.Z / math.max(tmpl.Size.X, 0.01)))
		c.CFrame = cf
		return c
	end

	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = true
	p.Size = size
	p.CFrame = cf
	p.Color = GOLD_COLORS[toneIdx] or GOLD_COLORS[1]
	p.Material = Enum.Material.Plastic
	p.MaterialVariant = ""
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Studs
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	return p
end

-- Maps unlimited pending coins -> visual coin stack count (0..42), visually capping at 1000+ (Full / Mentok!)
local function getTargetBlockCount(pendingAmount: number): (number, number)
	if pendingAmount <= 0 then
		return 0, 0 -- Empty
	elseif pendingAmount < 250 then
		-- Dikit: 3 .. 8 blocks
		local t = math.clamp(pendingAmount / 249, 0, 1)
		return math.floor(3 + t * 5 + 0.5), 1
	elseif pendingAmount < 1000 then
		-- Sedeng: 10 .. 22 blocks
		local t = math.clamp((pendingAmount - 250) / 749, 0, 1)
		return math.floor(10 + t * 12 + 0.5), 2
	else
		-- Mentok / Full: all 42 blocks (visual cap regardless of 1,000 or 1,000,000+ coins!)
		return #PILE_LAYOUT, 3
	end
end

local function updateCounterUI(collector: Model, pendingAmount: number, tier: number)
	local anchor = collector:FindFirstChild("CoinPileAnchor")
	if not anchor then return end

	local floatGui = anchor:FindFirstChild("CoinFloatGui")
	if floatGui and floatGui:IsA("BillboardGui") then
		-- Ride cleanly right above the top of the coin pile!
		local targetY = if tier == 0 then 2.5 elseif tier == 1 then 3.5 elseif tier == 2 then 4.6 else 7.4
		TweenService:Create(floatGui, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			StudsOffsetWorldSpace = Vector3.new(0, targetY, 0),
		}):Play()

		local lbl = floatGui:FindFirstChild("AmountText", true)
		if lbl and lbl:IsA("TextLabel") then
			lbl.Text = Constants.FormatNumber(pendingAmount)
			lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		end
	end

	local shimmer = anchor:FindFirstChild("CoinShimmer", true)
	if shimmer and shimmer:IsA("ParticleEmitter") then
		shimmer.Rate = if tier == 0 then 0 elseif tier == 1 then 4 elseif tier == 2 then 11 else 22
	end
end

-- Drops a juicy animated bulk golden coin slab straight onto the top of the current pile!
local function spawnBulkDropAnim(anchor: BasePart, currentBlocks: number)
	local topIdx = math.clamp(currentBlocks, 1, #PILE_LAYOUT)
	local spec = PILE_LAYOUT[topIdx]
	local restCF = anchor.CFrame
		* CFrame.new(spec.Offset + Vector3.new((math.random() - 0.5) * 1.4, 0.55, (math.random() - 0.5) * 1.4))
		* CFrame.Angles(0, math.rad(math.random(0, 360)), 0)
	local startCF = restCF + Vector3.new(0, 4.4, 0)

	local coin = makeCoinStudPart(Vector3.new(1.9, 0.55, 1.9), startCF, math.random(1, 3))
	coin.Name = "FallingBulkCoin"
	coin.Parent = anchor

	local dropTw = TweenService:Create(coin, TweenInfo.new(0.28, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
		CFrame = restCF,
	})
	dropTw:Play()
	dropTw.Completed:Connect(function()
		if not coin.Parent then return end
		local shimmer = anchor:FindFirstChild("CoinShimmer", true)
		if shimmer and shimmer:IsA("ParticleEmitter") then
			shimmer:Emit(6)
		end
		-- Briefly settle then merge cleanly into the pile!
		task.delay(0.18, function()
			if not coin.Parent then return end
			local shrink = TweenService:Create(coin, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = Vector3.new(0.2, 0.1, 0.2),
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

local function handleCoinUpdate(plotId: number, pendingAmount: number, deltaAdded: number, claimedAmount: number?)
	local collector = getCollector(plotId)
	if not collector then return end
	local anchor = collector:FindFirstChild("CoinPileAnchor")
	if not anchor or not anchor:IsA("BasePart") then return end

	local pileFolder = ensurePileFolder(plotId, collector)
	local targetCount, tier = getTargetBlockCount(pendingAmount)
	local prevCount = plotVisibleCount[plotId] or 0

	updateCounterUI(collector, pendingAmount, tier)

	-- Case 1: Player Claimed Coins -> Celebratory burst & clear pile smoothly back to Empty!
	if claimedAmount and claimedAmount > 0 then
		playClaimFanfare()
		local shimmer = anchor:FindFirstChild("CoinShimmer", true)
		if shimmer and shimmer:IsA("ParticleEmitter") then
			shimmer:Emit(36)
		end
		for _, ch in ipairs(pileFolder:GetChildren()) do
			if ch:IsA("BasePart") then
				local pop = TweenService:Create(ch, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
					Position = ch.Position + Vector3.new(0, 2.6, 0),
					Transparency = 1,
				})
				pop:Play()
				Debris:AddItem(ch, 0.26)
			end
		end
		plotVisibleCount[plotId] = 0
		return
	end

	-- Case 2: Coins stacked higher -> cascade-drop each new coin slab onto the stack!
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
					local startCF = finalCF + Vector3.new(0, 3.8, 0)
					local blk = makeCoinStudPart(spec.Size, startCF, spec.Tone)
					blk.Name = "CoinBlock_" .. tostring(idx)
					blk.Parent = pileFolder

					TweenService:Create(blk, TweenInfo.new(0.28, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
						CFrame = finalCF,
					}):Play()

					if idx == targetCount or idx % 3 == 0 then
						playCoinClink(1.1 + (idx / #PILE_LAYOUT) * 0.7, 0.12)
					end
					if newlyAdded > 1 then
						task.wait(0.045)
					end
				end
			end
		end)
	elseif targetCount < prevCount then
		-- Sync down cleanly (e.g. reset)
		for i = prevCount, targetCount + 1, -1 do
			local blk = pileFolder:FindFirstChild("CoinBlock_" .. tostring(i))
			if blk then blk:Destroy() end
		end
		plotVisibleCount[plotId] = targetCount
	end

	-- Continuous bulk stacking animation whenever coins arrive (even when visual is already Full at 1000+!)
	if deltaAdded > 0 then
		task.spawn(function()
			local drops = if deltaAdded >= 120 then 3 elseif deltaAdded >= 40 then 2 else 1
			for d = 1, drops do
				if anchor.Parent then
					spawnBulkDropAnim(anchor, math.max(1, targetCount))
				end
				task.wait(0.11)
			end
		end)
	end
end

function CoinCollectorController.Start()
	local PlotCoinUpdate = Remotes.Get("PlotCoinUpdate")
	PlotCoinUpdate.OnClientEvent:Connect(function(plotId: number, pendingAmount: number, deltaAdded: number, claimedAmount: number?)
		if type(plotId) ~= "number" or type(pendingAmount) ~= "number" then return end
		handleCoinUpdate(plotId, pendingAmount, deltaAdded or 0, claimedAmount)
	end)
end

return CoinCollectorController
