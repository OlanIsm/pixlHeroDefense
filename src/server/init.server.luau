--!strict

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Biomes = require(Shared:WaitForChild("Biomes"))
local Constants = require(Shared:WaitForChild("Constants"))
local Leaders = require(Shared:WaitForChild("Leaders"))
local RewardsConfig = require(Shared:WaitForChild("RewardsConfig"))
local Traits = require(Shared:WaitForChild("Traits"))
local Units = require(Shared:WaitForChild("Units"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script:WaitForChild("DataManager"))
local StageManager = require(script:WaitForChild("StageManager"))
local PlotBattleManager = require(script:WaitForChild("PlotBattleManager"))
local HeroModels = require(Shared:WaitForChild("HeroModels"))
local LeaderModels = require(Shared:WaitForChild("LeaderModels"))

local RequestAction = Remotes.Get("RequestAction")
local PlotRollFx = Remotes.Get("PlotRollFx")
local PlotSlotClaimed = Remotes.Get("PlotSlotClaimed")
local PlotCoinUpdate = Remotes.Get("PlotCoinUpdate")
local PlotUpgradeFx = Remotes.Get("PlotUpgradeFx")
local OpenLeaderShop = Remotes.Get("OpenLeaderShop")
local LeaderRollResult = Remotes.Get("LeaderRollResult")
local OpenAlchemy = Remotes.Get("OpenAlchemy")
local TraitRerollResult = Remotes.Get("TraitRerollResult")
local OpenWeaponShop = Remotes.Get("OpenWeaponShop")
local OpenUnitSell = Remotes.Get("OpenUnitSell")
local UnitSellFx = Remotes.Get("UnitSellFx")
local ToastMessage = Remotes.Get("ToastMessage")

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

type RolledOffer = {
	SlotIndex: number,
	UnitId: string,
	Level: number,
	Price: number,
	Claimed: boolean,
}

local playerPlots: { [number]: number } = {}
local plotRollingUntil: { [number]: number } = {}
local plotRollToken: { [number]: number } = {}
local plotRolledOffers: { [number]: { [number]: RolledOffer } } = {}
local plotPendingCoins: { [number]: number } = {}
local plotLastClaim: { [number]: number } = {}
local dirtyQuestSync: { [number]: boolean } = {}

-- Forward-declared quest progress helper (used across lever, recruit, upgrades & battles)
local function recordQuestStat(player: Player, statKey: string, delta: number)
	if delta <= 0 then return end
	local profile = DataManager.Get(player)
	DataManager.RefreshRewardWindows(profile)
	profile.DailyProgress[statKey] = (profile.DailyProgress[statKey] or 0) + delta
	profile.WeeklyProgress[statKey] = (profile.WeeklyProgress[statKey] or 0) + delta
	dirtyQuestSync[player.UserId] = true
end

local function grantRewardGrant(player: Player, reward: RewardsConfig.RewardGrant): string
	local profile = DataManager.Get(player)
	if reward.Kind == "Coins" then
		local amt = math.max(1, math.floor(reward.Amount or 0))
		profile.Coins += amt
		return "+$" .. Constants.FormatNumber(amt) .. " Coins"
	elseif reward.Kind == "Gems" then
		local amt = math.max(1, math.floor(reward.Amount or 0))
		profile.Gems += amt
		return "+" .. Constants.FormatNumber(amt) .. " Gems"
	elseif reward.Kind == "BossHearts" then
		local amt = math.max(1, math.floor(reward.Amount or 0))
		profile.BossHearts = (profile.BossHearts or 0) + amt
		return "+" .. Constants.FormatNumber(amt) .. " Boss Hearts"
	elseif reward.Kind == "Unit" then
		local unitId = reward.UnitId or "squire"
		local def = Units.ById[unitId] or Units.List[1]
		local lvl = math.max(1, math.floor(reward.UnitLevel or 1))
		profile.OwnedUnits[def.Id] = (profile.OwnedUnits[def.Id] or 0) + 1
		profile.UnitLevels[def.Id] = math.max(profile.UnitLevels[def.Id] or 0, lvl)
		profile.DiscoveredUnits[def.Id] = true
		local newInstId = string.format("R_%d_%d", math.floor(os.clock() * 1000), math.random(1000, 9999))
		table.insert(profile.InventoryUnits, {
			InstanceId = newInstId,
			UnitId = def.Id,
			Level = lvl,
		})
		if #profile.HotbarIds < Constants.MAX_EQUIPPED_UNITS then
			table.insert(profile.HotbarIds, newInstId)
		end
		return "NEW HERO: " .. def.Name .. " Lv." .. tostring(lvl)
	end
	return reward.Label
end

-- Realistic Offline Coin Rate computed from the player's actual deployed Troops, Leader Buffs, Biome & Upgrades!
local function computeOfflineCoins(profile: DataManager.PlayerProfile, elapsedSec: number): number
	local placed = profile.PlacedUnits or {}
	if #placed == 0 then return 0 end

	local bossLvl = profile.BossLevel or 1
	local biome = Biomes.Get(bossLvl)
	local lBuffs = Leaders.GetActiveProfileBuffs(profile)
	local coinMult = Constants.GetCoinMultiplier(profile.CoinLevel or 1) * lBuffs.CoinMult
	local dmgMult = Constants.GetDamageMultiplier(profile.DamageLevel or 1) * lBuffs.DamageMult
	local speedMult = Constants.GetGameSpeedMultiplier(profile.GameSpeedLevel or 1, profile.Has2xSpeedPass)
	local atkSpeedMult = speedMult * lBuffs.AttackSpeedMult

	local totalDps = 0
	for _, entry in ipairs(placed) do
		local st = Units.GetStatsAtLevel(entry.UnitId, entry.Level or 1)
		totalDps += (st.Damage * dmgMult) / math.max(0.12, st.Cooldown / atkSpeedMult)
	end

	-- Average wave coin payout (9 normal waves + 1 Boss wave / 10)
	local avgWaveCoins = (Biomes.GetWaveCoinTotal(bossLvl, 5, coinMult) * 9 + Biomes.GetWaveCoinTotal(bossLvl, 10, coinMult)) / 10
	local avgWaveHp = biome.MinionHp * 1.45 * 9 + biome.BossHp * 0.1
	local estClearSec = math.clamp(avgWaveHp / math.max(10, totalDps) + (10 / speedMult), 16, 85)
	local coinsPerSec = (avgWaveCoins / estClearSec) * Constants.OFFLINE_EFFICIENCY

	local capped = math.clamp(elapsedSec, 0, Constants.OFFLINE_MAX_SECONDS)
	return math.max(25, math.floor(coinsPerSec * capped))
end

local function getPlotFolder(plotId: number): Folder?
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	return if plots then plots:FindFirstChild("Plot_" .. tostring(plotId)) :: Folder? else nil
end

local function getSlotClaimPrompt(plotId: number, slotIndex: number): ProximityPrompt?
	local pf = getPlotFolder(plotId)
	local rm = if pf then pf:FindFirstChild("PlotRollMachine") else nil
	local slots = if rm then rm:FindFirstChild("RollSlots") else nil
	local slot = if slots then slots:FindFirstChild("RollSlot_" .. tostring(slotIndex)) else nil
	if not slot then return nil end
	local p = slot:FindFirstChild("ClaimHeroPrompt", true)
	return if p and p:IsA("ProximityPrompt") then p else nil
end

local function setPlotClaimPromptsEnabled(plotId: number, offersBySlot: { [number]: RolledOffer }?, enabled: boolean)
	for i = 1, Constants.PLOT_ROLL_SLOTS do
		local prompt = getSlotClaimPrompt(plotId, i)
		if prompt then
			local offer = if offersBySlot then offersBySlot[i] else nil
			if enabled and offer and not offer.Claimed then
				local def = Units.ById[offer.UnitId] or Units.List[1]
				prompt.ActionText = string.format("Buy (%s Coins)", Constants.FormatNumber(offer.Price))
				prompt.ObjectText = string.format("%s Lv.%d [%s]", def.Name, offer.Level, def.Rarity)
				prompt.Enabled = true
			else
				prompt.Enabled = false
			end
		end
	end
end

local function updatePlotSign(plotId: number, title: string)
	local pf = getPlotFolder(plotId)
	if not pf then return end
	local crown = pf:FindFirstChild("GateCrown")
	if not crown then return end
	for _, sg in ipairs(crown:GetChildren()) do
		if sg:IsA("SurfaceGui") then
			local lbl = sg:FindFirstChild("PlotTitle", true)
			if lbl and lbl:IsA("TextLabel") then
				lbl.Text = title
			end
		end
	end
end

local function getPlotFacingCFrame(plotId: number): CFrame?
	local pf = getPlotFolder(plotId)
	local sp = if pf then pf:FindFirstChild("PlotSpawn") else nil
	if not sp or not sp:IsA("BasePart") then return nil end
	local roadEW = pf:FindFirstChild("PlazaRoadEW", true)
	local spawnPos = sp.Position + Vector3.new(0, 3.8, 0)
	if roadEW and roadEW:IsA("BasePart") then
		local lookTarget = Vector3.new(roadEW.Position.X, spawnPos.Y, roadEW.Position.Z)
		if (lookTarget - spawnPos).Magnitude > 0.5 then
			return CFrame.lookAt(spawnPos, lookTarget)
		end
	end
	return sp.CFrame + Vector3.new(0, 3.8, 0)
end

local function teleportToAssignedPlot(player: Player, plotId: number)
	local pf = getPlotFolder(plotId)
	local sp = if pf then pf:FindFirstChild("PlotSpawn") else nil
	if sp and sp:IsA("SpawnLocation") then
		player.RespawnLocation = sp
	end
	local cf = getPlotFacingCFrame(plotId)
	if cf and player.Character then
		player.Character:PivotTo(cf)
	end
end

local function assignPlot(player: Player): number?
	if playerPlots[player.UserId] then
		local existing = playerPlots[player.UserId]
		local pf = getPlotFolder(existing)
		local sp = if pf then pf:FindFirstChild("PlotSpawn") else nil
		if sp and sp:IsA("SpawnLocation") then
			player.RespawnLocation = sp
		end
		return existing
	end
	for id = 1, 6 do
		local taken = false
		for _, pid in pairs(playerPlots) do
			if pid == id then taken = true break end
		end
		if not taken then
			playerPlots[player.UserId] = id
			player:SetAttribute("AssignedPlotId", id)
			local pf = getPlotFolder(id)
			if pf then
				pf:SetAttribute("OwnerUserId", player.UserId)
				local sp = pf:FindFirstChild("PlotSpawn")
				if sp and sp:IsA("SpawnLocation") then
					player.RespawnLocation = sp
				end
			end
			updatePlotSign(id, player.DisplayName .. "'s Plot")
			return id
		end
	end
	return nil
end

local function releasePlot(player: Player)
	local id = playerPlots[player.UserId]
	if not id then return end
	playerPlots[player.UserId] = nil
	plotRolledOffers[id] = nil
	plotPendingCoins[id] = 0
	PlotCoinUpdate:FireAllClients(id, 0, 0, 0)
	setPlotClaimPromptsEnabled(id, nil, false)
	PlotBattleManager.UnbindPlot(id)
	local pf = getPlotFolder(id)
	if pf then
		pf:SetAttribute("OwnerUserId", 0)
		local placed = pf:FindFirstChild("PlacedUnits")
		if placed then placed:ClearAllChildren() end
		local pod = pf:FindFirstChild("LeaderPodium")
		if pod then
			local df = pod:FindFirstChild("LeaderDisplay")
			if df then df:ClearAllChildren() end
			local prompt = pod:FindFirstChild("LeaderPodiumPrompt", true)
			if prompt and prompt:IsA("ProximityPrompt") then
				prompt.ActionText = "Put Leader"
				prompt.ObjectText = "Leader Podium"
			end
		end
	end
	updatePlotSign(id, "PLOT " .. id)
end

-- ============================================================
-- LIVE PLOT STATS BOARD + OVERHEAD "BUFFED" TROOP INDICATORS
-- Displays Wave Coins + ALL active battle buffs (Board Upgrades + Leader + Luck)
-- and lights up a crisp "BUFFED" badge right above every buffed deployed battle troop!
-- ============================================================
local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"

local function ensurePlotStatsBoardLayout(sg: SurfaceGui)
	if sg:GetAttribute("BuffLayoutV2") == true then return end
	sg:SetAttribute("BuffLayoutV2", true)
	sg.CanvasSize = Vector2.new(640, 420)
	sg:ClearAllChildren()

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = Color3.fromRGB(16, 22, 36)
	root.BorderSizePixel = 0
	root.Parent = sg
	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 18)
	rc.Parent = root
	local rs = Instance.new("UIStroke")
	rs.Color = Color3.fromRGB(255, 214, 72)
	rs.Thickness = 6
	rs.Parent = root

	local bgStud = Instance.new("ImageLabel")
	bgStud.Size = UDim2.fromScale(1, 1)
	bgStud.BackgroundTransparency = 1
	bgStud.Image = STUD_UI_TEX
	bgStud.ScaleType = Enum.ScaleType.Tile
	bgStud.TileSize = UDim2.fromOffset(22, 22)
	bgStud.ImageColor3 = Color3.fromRGB(0, 0, 0)
	bgStud.ImageTransparency = 0.82
	bgStud.ZIndex = 1
	bgStud.Parent = root

	-- Header bar
	local header = Instance.new("Frame")
	header.Name = "HeaderBar"
	header.Size = UDim2.new(1, -16, 0, 62)
	header.Position = UDim2.fromOffset(8, 8)
	header.BackgroundColor3 = Color3.fromRGB(48, 134, 246)
	header.BorderSizePixel = 0
	header.ZIndex = 2
	header.Parent = root
	local hc = Instance.new("UICorner")
	hc.CornerRadius = UDim.new(0, 12)
	hc.Parent = header
	local hs = Instance.new("UIStroke")
	hs.Color = Color3.fromRGB(10, 14, 24)
	hs.Thickness = 4
	hs.Parent = header

	local hLbl = Instance.new("TextLabel")
	hLbl.Name = "Header"
	hLbl.Size = UDim2.new(1, -16, 1, -8)
	hLbl.Position = UDim2.fromOffset(8, 4)
	hLbl.BackgroundTransparency = 1
	hLbl.FontFace = Constants.GAME_FONT
	hLbl.Text = "PLOT STATS & BUFFS"
	hLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	hLbl.TextScaled = true
	hLbl.ZIndex = 3
	hLbl.Parent = header
	local hst = Instance.new("UIStroke")
	hst.Color = Color3.fromRGB(10, 12, 18)
	hst.Thickness = 3.5
	hst.Parent = hLbl

	-- Wave Coins Row
	local waveBanner = Instance.new("Frame")
	waveBanner.Size = UDim2.new(1, -24, 0, 64)
	waveBanner.Position = UDim2.fromOffset(12, 80)
	waveBanner.BackgroundColor3 = Color3.fromRGB(28, 34, 52)
	waveBanner.BorderSizePixel = 0
	waveBanner.ZIndex = 2
	waveBanner.Parent = root
	local wbc = Instance.new("UICorner")
	wbc.CornerRadius = UDim.new(0, 12)
	wbc.Parent = waveBanner
	local wbs = Instance.new("UIStroke")
	wbs.Color = Color3.fromRGB(255, 212, 68)
	wbs.Thickness = 3
	wbs.Parent = waveBanner

	local amtLbl = Instance.new("TextLabel")
	amtLbl.Name = "WaveCoinsAmount"
	amtLbl.Size = UDim2.new(0.68, -10, 1, -8)
	amtLbl.Position = UDim2.fromOffset(14, 4)
	amtLbl.BackgroundTransparency = 1
	amtLbl.FontFace = Constants.GAME_FONT
	amtLbl.Text = "0 COINS"
	amtLbl.TextColor3 = Color3.fromRGB(255, 232, 92)
	amtLbl.TextXAlignment = Enum.TextXAlignment.Left
	amtLbl.TextScaled = true
	amtLbl.ZIndex = 3
	amtLbl.Parent = waveBanner
	local ast = Instance.new("UIStroke")
	ast.Color = Color3.fromRGB(10, 12, 18)
	ast.Thickness = 3.2
	ast.Parent = amtLbl

	local perLbl = Instance.new("TextLabel")
	perLbl.Name = "PerWaveLabel"
	perLbl.Size = UDim2.new(0.32, -10, 1, -14)
	perLbl.Position = UDim2.new(0.68, 0, 0, 7)
	perLbl.BackgroundTransparency = 1
	perLbl.FontFace = Constants.GAME_FONT
	perLbl.Text = "/ WAVE"
	perLbl.TextColor3 = Color3.fromRGB(214, 224, 242)
	perLbl.TextXAlignment = Enum.TextXAlignment.Right
	perLbl.TextScaled = true
	perLbl.ZIndex = 3
	perLbl.Parent = waveBanner
	local pst = Instance.new("UIStroke")
	pst.Color = Color3.fromRGB(10, 12, 18)
	pst.Thickness = 2.6
	pst.Parent = perLbl

	-- Section Title
	local secLbl = Instance.new("TextLabel")
	secLbl.Size = UDim2.new(1, -24, 0, 28)
	secLbl.Position = UDim2.fromOffset(12, 152)
	secLbl.BackgroundTransparency = 1
	secLbl.FontFace = Constants.GAME_FONT
	secLbl.Text = "ACTIVE BATTLE UNIT BUFFS"
	secLbl.TextColor3 = Color3.fromRGB(132, 248, 152)
	secLbl.TextScaled = true
	secLbl.ZIndex = 3
	secLbl.Parent = root
	local sst = Instance.new("UIStroke")
	sst.Color = Color3.fromRGB(10, 12, 18)
	sst.Thickness = 2.5
	sst.Parent = secLbl

	-- 2x2 Grid of Live Buff Pills!
	local grid = Instance.new("Frame")
	grid.Name = "BuffGrid"
	grid.Size = UDim2.new(1, -24, 0, 166)
	grid.Position = UDim2.fromOffset(12, 186)
	grid.BackgroundTransparency = 1
	grid.ZIndex = 2
	grid.Parent = root

	local gl = Instance.new("UIGridLayout")
	gl.CellSize = UDim2.new(0.5, -6, 0, 76)
	gl.CellPadding = UDim2.fromOffset(12, 12)
	gl.SortOrder = Enum.SortOrder.LayoutOrder
	gl.Parent = grid

	local function makeBuffPill(order: number, valName: string, title: string, bgCol: Color3, borderCol: Color3, txtCol: Color3)
		local cell = Instance.new("Frame")
		cell.LayoutOrder = order
		cell.BackgroundColor3 = bgCol
		cell.BorderSizePixel = 0
		cell.ZIndex = 3
		cell.Parent = grid
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0, 12)
		cc.Parent = cell
		local cs = Instance.new("UIStroke")
		cs.Color = borderCol
		cs.Thickness = 3.2
		cs.Parent = cell

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -14, 0, 24)
		tLbl.Position = UDim2.fromOffset(7, 6)
		tLbl.BackgroundTransparency = 1
		tLbl.FontFace = Constants.GAME_FONT
		tLbl.Text = title
		tLbl.TextColor3 = Color3.fromRGB(228, 236, 250)
		tLbl.TextScaled = true
		tLbl.ZIndex = 4
		tLbl.Parent = cell
		local ts = Instance.new("UIStroke")
		ts.Color = Color3.fromRGB(10, 12, 18)
		ts.Thickness = 2.2
		ts.Parent = tLbl

		local vLbl = Instance.new("TextLabel")
		vLbl.Name = valName
		vLbl.Size = UDim2.new(1, -14, 0, 38)
		vLbl.Position = UDim2.fromOffset(7, 32)
		vLbl.BackgroundTransparency = 1
		vLbl.FontFace = Constants.GAME_FONT
		vLbl.Text = "1.00x"
		vLbl.TextColor3 = txtCol
		vLbl.TextScaled = true
		vLbl.ZIndex = 4
		vLbl.Parent = cell
		local vs = Instance.new("UIStroke")
		vs.Color = Color3.fromRGB(10, 12, 18)
		vs.Thickness = 2.8
		vs.Parent = vLbl
	end

	makeBuffPill(1, "BuffDmgVal",  "TEAM DAMAGE",  Color3.fromRGB(78, 28, 34), Color3.fromRGB(255, 112, 92),  Color3.fromRGB(255, 178, 128))
	makeBuffPill(2, "BuffSpdVal",  "ATTACK SPEED", Color3.fromRGB(22, 54, 86), Color3.fromRGB(92, 212, 255),  Color3.fromRGB(152, 240, 255))
	makeBuffPill(3, "BuffCoinVal", "COIN BOOST",   Color3.fromRGB(82, 58, 18), Color3.fromRGB(255, 214, 68),  Color3.fromRGB(255, 238, 122))
	makeBuffPill(4, "BuffDropVal", "DROP & LUCK",  Color3.fromRGB(58, 28, 86), Color3.fromRGB(212, 128, 255), Color3.fromRGB(238, 186, 255))

	-- Footer: Equipped Leader Name & Level!
	local foot = Instance.new("Frame")
	foot.Size = UDim2.new(1, -24, 0, 46)
	foot.Position = UDim2.fromOffset(12, 362)
	foot.BackgroundColor3 = Color3.fromRGB(24, 30, 48)
	foot.BorderSizePixel = 0
	foot.ZIndex = 2
	foot.Parent = root
	local fc = Instance.new("UICorner")
	fc.CornerRadius = UDim.new(0, 10)
	fc.Parent = foot
	local fs = Instance.new("UIStroke")
	fs.Color = Color3.fromRGB(98, 148, 238)
	fs.Thickness = 2.8
	fs.Parent = foot

	local lLbl = Instance.new("TextLabel")
	lLbl.Name = "BuffLeaderVal"
	lLbl.Size = UDim2.new(1, -16, 1, -8)
	lLbl.Position = UDim2.fromOffset(8, 4)
	lLbl.BackgroundTransparency = 1
	lLbl.FontFace = Constants.GAME_FONT
	lLbl.Text = "Leader: None  |  Luck 1.00x"
	lLbl.TextColor3 = Color3.fromRGB(255, 236, 142)
	lLbl.TextScaled = true
	lLbl.ZIndex = 3
	lLbl.Parent = foot
	local lst = Instance.new("UIStroke")
	lst.Color = Color3.fromRGB(10, 12, 18)
	lst.Thickness = 2.4
	lst.Parent = lLbl
end

local function applyTroopBuffBadge(hero: Model, totalDmgMult: number, totalSpdMult: number, traitId: string?)
	local head = hero:FindFirstChild("Head") or hero.PrimaryPart
	if not head or not head:IsA("BasePart") then return end

	local hasTrait = type(traitId) == "string" and traitId ~= "" and Traits.ById[traitId] ~= nil
	local isBuffed = (totalDmgMult > 1.001) or (totalSpdMult > 1.001) or hasTrait

	local existing = head:FindFirstChild("BuffedIndicatorGui")
	if not isBuffed then
		if existing then existing:Destroy() end
		return
	end

	local bb: BillboardGui
	if existing and existing:IsA("BillboardGui") then
		bb = existing
	else
		bb = Instance.new("BillboardGui")
		bb.Name = "BuffedIndicatorGui"
		bb.Size = UDim2.fromOffset(118, 42)
		bb.StudsOffsetWorldSpace = Vector3.new(0, 2.35, 0)
		bb.AlwaysOnTop = false
		bb.MaxDistance = 78
		bb.Adornee = head
		bb.Parent = head

		local pill = Instance.new("Frame")
		pill.Name = "Pill"
		pill.AnchorPoint = Vector2.new(0.5, 0)
		pill.Size = UDim2.new(0, 86, 0, 22)
		pill.Position = UDim2.new(0.5, 0, 0, 0)
		pill.BackgroundColor3 = Color3.fromRGB(48, 212, 86)
		pill.BorderSizePixel = 0
		pill.Parent = bb
		local pc = Instance.new("UICorner")
		pc.CornerRadius = UDim.new(0, 8)
		pc.Parent = pill
		local ps = Instance.new("UIStroke")
		ps.Color = Color3.fromRGB(255, 232, 82)
		ps.Thickness = 2.4
		ps.Parent = pill

		local tag = Instance.new("TextLabel")
		tag.Name = "TagLbl"
		tag.Size = UDim2.new(1, -6, 1, -4)
		tag.Position = UDim2.fromOffset(3, 2)
		tag.BackgroundTransparency = 1
		tag.FontFace = Constants.GAME_FONT
		tag.Text = "BUFFED"
		tag.TextColor3 = Color3.fromRGB(255, 255, 255)
		tag.TextScaled = true
		tag.Parent = pill
		local tst = Instance.new("UIStroke")
		tst.Color = Color3.fromRGB(10, 14, 22)
		tst.Thickness = 2.4
		tst.Parent = tag

		local sub = Instance.new("TextLabel")
		sub.Name = "SubLbl"
		sub.Size = UDim2.new(1, 0, 0, 17)
		sub.Position = UDim2.new(0, 0, 0, 23)
		sub.BackgroundTransparency = 1
		sub.FontFace = Constants.GAME_FONT
		sub.Text = ""
		sub.TextColor3 = Color3.fromRGB(255, 238, 118)
		sub.TextScaled = true
		sub.Parent = bb
		local subst = Instance.new("UIStroke")
		subst.Color = Color3.fromRGB(10, 12, 18)
		subst.Thickness = 2.2
		subst.Parent = sub
	end

	local parts: { string } = {}
	if totalDmgMult > 1.001 then
		table.insert(parts, "DMG " .. Constants.FormatMultiplier(totalDmgMult))
	end
	if totalSpdMult > 1.001 then
		table.insert(parts, "SPD " .. Constants.FormatMultiplier(totalSpdMult))
	end
	if hasTrait and traitId then
		local tDef = Traits.ById[traitId]
		if tDef then
			table.insert(parts, tDef.Name)
		end
	end
	local subLbl = bb:FindFirstChild("SubLbl")
	if subLbl and subLbl:IsA("TextLabel") then
		subLbl.Text = table.concat(parts, " | ")
	end
end

local function refreshPlotTroopBuffBadges(plotId: number, profile: DataManager.PlayerProfile)
	local pf = getPlotFolder(plotId)
	local placedFolder = if pf then pf:FindFirstChild("PlacedUnits") else nil
	if not placedFolder then return end

	local lBuffs = Leaders.GetActiveProfileBuffs(profile)
	local totalDmgMult = Constants.GetDamageMultiplier(profile.DamageLevel or 1) * lBuffs.DamageMult
	local totalSpdMult = lBuffs.AttackSpeedMult

	local traitById: { [string]: string? } = {}
	for _, entry in ipairs(profile.PlacedUnits or {}) do
		traitById[entry.Id] = entry.TraitId
	end

	for _, child in ipairs(placedFolder:GetChildren()) do
		if child:IsA("Model") then
			applyTroopBuffBadge(child, totalDmgMult, totalSpdMult, traitById[child.Name])
		end
	end
end

local function updatePlotWaveInfoBoard(plotId: number, profile: DataManager.PlayerProfile)
	local pf = getPlotFolder(plotId)
	local board = if pf then pf:FindFirstChild("WaveInfoBoard") else nil
	local face = if board then board:FindFirstChild("WaveInfoFace") else nil
	local sg = if face then face:FindFirstChild("WaveInfoGui") else nil
	if sg and sg:IsA("SurfaceGui") then
		ensurePlotStatsBoardLayout(sg)

		local curWave = PlotBattleManager.GetCurrentWave(plotId)
		local lBuffs = Leaders.GetActiveProfileBuffs(profile)
		local boardDmg = Constants.GetDamageMultiplier(profile.DamageLevel or 1)
		local totalDmg = boardDmg * lBuffs.DamageMult
		local totalSpd = lBuffs.AttackSpeedMult
		local coinMult = Constants.GetCoinMultiplier(profile.CoinLevel or 1) * lBuffs.CoinMult
		local dropMult = lBuffs.DropMult
		local luckMult = Constants.GetLuckMultiplier(profile.LuckLevel or 1)
		local waveCoins = Biomes.GetWaveCoinTotal(profile.BossLevel or 1, curWave, coinMult)

		local amtLbl = sg:FindFirstChild("WaveCoinsAmount", true)
		if amtLbl and amtLbl:IsA("TextLabel") then
			amtLbl.Text = Constants.FormatNumber(waveCoins) .. " COINS"
		end
		local dmgLbl = sg:FindFirstChild("BuffDmgVal", true)
		if dmgLbl and dmgLbl:IsA("TextLabel") then
			dmgLbl.Text = Constants.FormatMultiplier(totalDmg)
		end
		local spdLbl = sg:FindFirstChild("BuffSpdVal", true)
		if spdLbl and spdLbl:IsA("TextLabel") then
			spdLbl.Text = Constants.FormatMultiplier(totalSpd)
		end
		local coinLbl = sg:FindFirstChild("BuffCoinVal", true)
		if coinLbl and coinLbl:IsA("TextLabel") then
			coinLbl.Text = Constants.FormatMultiplier(coinMult)
		end
		local dropLbl = sg:FindFirstChild("BuffDropVal", true)
		if dropLbl and dropLbl:IsA("TextLabel") then
			dropLbl.Text = string.format("Drop %s", Constants.FormatMultiplier(dropMult))
		end
		local leaderLbl = sg:FindFirstChild("BuffLeaderVal", true)
		if leaderLbl and leaderLbl:IsA("TextLabel") then
			local eqId = profile.EquippedLeaderId
			local lDef = if type(eqId) == "string" and eqId ~= "" then Leaders.ById[eqId] else nil
			local ownedL = if lDef and type(profile.OwnedLeaders) == "table" then profile.OwnedLeaders[eqId] else nil
			local leaderText = if lDef and ownedL
				then string.format("Leader: %s Lv.%d", lDef.Name, ownedL.Level or 1)
				else "Leader: None"
			leaderLbl.Text = string.format("%s  |  Luck %s", leaderText, Constants.FormatMultiplier(luckMult))
		end
	end

	-- Keep every deployed battle troop's overhead BUFFED indicator in sync too!
	refreshPlotTroopBuffBadges(plotId, profile)
end

-- ============================================================
-- GIANT 2.25x LEADER SHOWCASE ON REAR PLOT LEADER PODIUM!
-- ============================================================
local function updatePlotLeaderPodium(plotId: number, profile: DataManager.PlayerProfile)
	local pf = getPlotFolder(plotId)
	local pod = if pf then pf:FindFirstChild("LeaderPodium") else nil
	if not pod then return end

	local df = pod:FindFirstChild("LeaderDisplay")
	if not df then
		local f = Instance.new("Folder")
		f.Name = "LeaderDisplay"
		f.Parent = pod
		df = f
	end
	df:ClearAllChildren()

	local prompt = pod:FindFirstChild("LeaderPodiumPrompt", true)
	local eqId = profile.EquippedLeaderId
	local owned = if eqId and profile.OwnedLeaders then profile.OwnedLeaders[eqId] else nil
	local def = if eqId then Leaders.ById[eqId] else nil

	if not def or not owned then
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.ActionText = "Put Leader"
			prompt.ObjectText = "Leader Podium"
		end
		return
	end

	local lvl = owned.Level or 1
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.ActionText = "Change Leader"
		prompt.ObjectText = string.format("%s (Lv.%d)", def.Name, lvl)
	end

	local anchor = pod:FindFirstChild("LeaderAnchor")
	local road = pf:FindFirstChild("PlazaRoadNS", true)
	if not anchor or not anchor:IsA("BasePart") or not road or not road:IsA("BasePart") then return end

	local giant = LeaderModels.BuildLeader(def.Id)
	giant.Name = "ActiveLeader_" .. def.Id
	pcall(function()
		giant:ScaleTo(giant:GetScale() * Leaders.PODIUM_SCALE_MULT)
	end)
	-- Keep ONLY HumanoidRootPart anchored so all Motor6D limbs, wings, magic rings & cape animate smoothly at 60 FPS!
	local hrp = giant.PrimaryPart or giant:FindFirstChild("HumanoidRootPart")
	for _, d in ipairs(giant:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = (d == hrp)
			d.CanCollide = false
			d.CanQuery = false
			d.Massless = (d ~= hrp)
		end
	end
	if hrp and hrp:IsA("BasePart") then
		hrp.Transparency = 1
	end

	-- Ground precisely by boot soles / legs so oversized weapons or capes never make the Leader float!
	local lowestFootY: number? = nil
	for _, name in ipairs({ "BootSole_R", "BootSole_L", "Right Leg", "Left Leg" }) do
		local fp = giant:FindFirstChild(name, true)
		if fp and fp:IsA("BasePart") then
			local by = fp.Position.Y - fp.Size.Y * 0.5
			if not lowestFootY or by < lowestFootY then
				lowestFootY = by
			end
		end
	end
	local bbCF, bbSz = giant:GetBoundingBox()
	local floorRefY = lowestFootY or (bbCF.Position.Y - bbSz.Y * 0.5)
	local feetOff = giant:GetPivot().Position.Y - floorRefY
	local anchorHalfH = if anchor:IsA("Part") and anchor.Shape == Enum.PartType.Cylinder then anchor.Size.X * 0.5 else anchor.Size.Y * 0.5
	local topY = anchor.Position.Y + anchorHalfH
	local groundCF = CFrame.new(road.Position.X, 40.0, road.Position.Z) * (road.CFrame - road.Position)
	-- Face +Z cleanly looking out over the player's entire Battle Arena & Plaza!
	local faceArena = groundCF * CFrame.Angles(0, math.rad(180), 0)
	giant:PivotTo(CFrame.new(anchor.Position.X, topY + feetOff, anchor.Position.Z) * (faceArena - faceArena.Position))
	giant.Parent = df
end

local function getPlotRoadAnchorCF(plotId: number): CFrame?
	local pf = getPlotFolder(plotId)
	local road = if pf then pf:FindFirstChild("PlazaRoadNS", true) else nil
	return if road and road:IsA("BasePart") then road.CFrame else nil
end

local handleRemovePlotUnit: (player: Player, placedId: string) -> ()

local function spawnPlacedUnitModel(plotId: number, ownerUserId: number, entry: DataManager.PlacedUnitEntry)
	local pf = getPlotFolder(plotId)
	local roadCF = getPlotRoadAnchorCF(plotId)
	if not pf or not roadCF then return end

	local placedFolder = pf:FindFirstChild("PlacedUnits")
	if not placedFolder then
		local f = Instance.new("Folder")
		f.Name = "PlacedUnits"
		f.Parent = pf
		placedFolder = f
	end

	local old = placedFolder:FindFirstChild(entry.Id)
	if old then old:Destroy() end

	local def = Units.ById[entry.UnitId]
	if not def then return end

	local worldPos: Vector3
	if entry.PlateIndex then
		local platePos = PlotBattleManager.GetPlateWorldPos(plotId, entry.PlateIndex)
		worldPos = platePos or roadCF:PointToWorldSpace(Vector3.new(entry.LocalPos[1], entry.LocalPos[2], entry.LocalPos[3]))
	else
		worldPos = roadCF:PointToWorldSpace(Vector3.new(entry.LocalPos[1], entry.LocalPos[2], entry.LocalPos[3]))
	end
	local hero = HeroModels.BuildCharacter(entry.UnitId, Vector3.zero)
	hero.Name = entry.Id
	if entry.PlateIndex then
		hero:SetAttribute("PlateIndex", entry.PlateIndex)
	end

	local root = hero.PrimaryPart
	if root then
		root.Transparency = 1
		root.CanCollide = false
		root.CanQuery = false
	end
	for _, d in ipairs(hero:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			-- Keep torso/limbs queryable so mouse hover & click detect placed troops cleanly!
			d.CanQuery = (d ~= root)
		end
	end
	-- Exact 0.00-stud ground placement: compute exact bottom of hero boots from bounding box (NO square plate!)
	local bbCF, bbSize = hero:GetBoundingBox()
	local bottomY = bbCF.Position.Y - bbSize.Y * 0.5
	local pivotToFeet = hero:GetPivot().Position.Y - bottomY
	hero:PivotTo(CFrame.new(worldPos.X, worldPos.Y + pivotToFeet, worldPos.Z) * CFrame.Angles(0, math.rad(entry.Yaw or 0), 0))
	hero:SetAttribute("UnitId", entry.UnitId)
	hero:SetAttribute("Level", entry.Level)
	hero:SetAttribute("OwnerUserId", ownerUserId)

	-- ProximityPrompt attached to Torso so owner can easily Pick Up their placed unit (NO square plate!)
	local promptHost = hero:FindFirstChild("Torso") or root
	if promptHost and promptHost:IsA("BasePart") then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PickUpPrompt"
		prompt.ActionText = "Pick Up"
		prompt.ObjectText = string.format("%s Lv.%d", def.Name, entry.Level)
		prompt.HoldDuration = 0.30
		prompt.MaxActivationDistance = 11
		prompt.RequiresLineOfSight = false
		prompt.Parent = promptHost
		prompt.Triggered:Connect(function(plr)
			if plr.UserId == ownerUserId then
				handleRemovePlotUnit(plr, entry.Id)
			end
		end)
	end

	hero.Parent = placedFolder
end

local function rebuildPlayerPlacedUnits(player: Player, plotId: number)
	local pf = getPlotFolder(plotId)
	if not pf then return end
	local placedFolder = pf:FindFirstChild("PlacedUnits")
	if placedFolder then placedFolder:ClearAllChildren() end
	local profile = DataManager.Get(player)
	local maxPlates = PlotBattleManager.GetPlateCount(plotId)
	local usedPlates: { [number]: boolean } = {}
	local kept: { DataManager.PlacedUnitEntry } = {}
	for _, entry in ipairs(profile.PlacedUnits or {}) do
		local pIdx = entry.PlateIndex
		if not pIdx or pIdx < 1 or pIdx > maxPlates or usedPlates[pIdx] then
			pIdx = nil
			for k = 1, maxPlates do
				if not usedPlates[k] then
					pIdx = k
					break
				end
			end
		end
		if pIdx then
			usedPlates[pIdx] = true
			entry.PlateIndex = pIdx
			table.insert(kept, entry)
			spawnPlacedUnitModel(plotId, player.UserId, entry)
		else
			table.insert(profile.InventoryUnits, {
				InstanceId = entry.Id,
				UnitId = entry.UnitId,
				Level = entry.Level,
			})
		end
	end
	profile.PlacedUnits = kept
	updatePlotWaveInfoBoard(plotId, profile)
	PlotBattleManager.RefreshTroopState(plotId)
end

handleRemovePlotUnit = function(player: Player, placedId: string)
	if type(placedId) ~= "string" then return end
	local pid = playerPlots[player.UserId]
	if not pid then return end
	local profile = DataManager.Get(player)
	if not profile.TutorialCompleted then return end -- Keep first troop deployed until tutorial finishes!
	local removedEntry: DataManager.PlacedUnitEntry? = nil
	for idx, entry in ipairs(profile.PlacedUnits) do
		if entry.Id == placedId then
			removedEntry = entry
			table.remove(profile.PlacedUnits, idx)
			break
		end
	end
	if not removedEntry then return end

	-- Move the exact 1-to-1 unit instance BACK into Backpack/InventoryUnits (+ auto-fill Hotbar if space!)
	table.insert(profile.InventoryUnits, {
		InstanceId = removedEntry.Id,
		UnitId = removedEntry.UnitId,
		Level = removedEntry.Level,
		TraitId = removedEntry.TraitId,
	})
	if #profile.HotbarIds < Constants.MAX_EQUIPPED_UNITS and not table.find(profile.HotbarIds, removedEntry.Id) then
		table.insert(profile.HotbarIds, removedEntry.Id)
	end

	local pf = getPlotFolder(pid)
	local placedFolder = if pf then pf:FindFirstChild("PlacedUnits") else nil
	local mdl = if placedFolder then placedFolder:FindFirstChild(placedId) else nil
	if mdl then mdl:Destroy() end

	updatePlotWaveInfoBoard(pid, profile)
	PlotBattleManager.RefreshTroopState(pid)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)

	local def = Units.ById[removedEntry.UnitId]
	ToastMessage:FireClient(player, "Picked up " .. (if def then def.Name else removedEntry.UnitId))
end

local function handlePickUpAllUnits(player: Player)
	local pid = playerPlots[player.UserId]
	if not pid then return end
	local profile = DataManager.Get(player)
	if #profile.PlacedUnits == 0 then return end

	local count = #profile.PlacedUnits
	for _, entry in ipairs(profile.PlacedUnits) do
		table.insert(profile.InventoryUnits, {
			InstanceId = entry.Id,
			UnitId = entry.UnitId,
			Level = entry.Level,
			TraitId = entry.TraitId,
		})
		if #profile.HotbarIds < Constants.MAX_EQUIPPED_UNITS and not table.find(profile.HotbarIds, entry.Id) then
			table.insert(profile.HotbarIds, entry.Id)
		end
	end
	table.clear(profile.PlacedUnits)

	local pf = getPlotFolder(pid)
	local placedFolder = if pf then pf:FindFirstChild("PlacedUnits") else nil
	if placedFolder then placedFolder:ClearAllChildren() end

	updatePlotWaveInfoBoard(pid, profile)
	PlotBattleManager.RefreshTroopState(pid)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("Picked up %d Troops", count))
end

-- Enforce "All for One" uniqueness: picks up any OTHER deployed copies of the same UnitId back to Backpack!
local function enforceAllForOneOnBattle(pid: number, profile: DataManager.PlayerProfile, keepPlacedId: string, unitId: string): number
	local pf = getPlotFolder(pid)
	local placedFolder = if pf then pf:FindFirstChild("PlacedUnits") else nil
	local pickedUp = 0

	for i = #profile.PlacedUnits, 1, -1 do
		local other = profile.PlacedUnits[i]
		if other.Id ~= keepPlacedId and other.UnitId == unitId then
			table.remove(profile.PlacedUnits, i)
			table.insert(profile.InventoryUnits, {
				InstanceId = other.Id,
				UnitId = other.UnitId,
				Level = other.Level,
				TraitId = other.TraitId,
			})
			if #profile.HotbarIds < Constants.MAX_EQUIPPED_UNITS and not table.find(profile.HotbarIds, other.Id) then
				table.insert(profile.HotbarIds, other.Id)
			end
			if placedFolder then
				local mdl = placedFolder:FindFirstChild(other.Id)
				if mdl then mdl:Destroy() end
			end
			pickedUp += 1
		end
	end
	return pickedUp
end

-- Place 1-to-1 Hero from Hotbar/Backpack squarely onto Bright-Green Plate #plateIndex (Press [E]!)
local function handlePlaceOnPlate(player: Player, instanceId: any, plateIndex: any)
	if type(instanceId) ~= "string" or type(plateIndex) ~= "number" then return end
	local pid = playerPlots[player.UserId]
	if not pid then return end
	local roadCF = getPlotRoadAnchorCF(pid)
	if not roadCF then return end

	local pIdx = math.floor(plateIndex)
	local maxPlates = PlotBattleManager.GetPlateCount(pid)
	if pIdx < 1 or pIdx > maxPlates then return end

	local profile = DataManager.Get(player)

	-- Strict Tutorial Guard: first Hero MUST be placed on Plate #1 (inside U-Turn closest to Enemy Portal!)
	if not profile.TutorialCompleted and #(profile.PlacedUnits or {}) == 0 and pIdx ~= 1 then
		ToastMessage:FireClient(player, "Place your first Hero on the U-Turn plate near the Portal!")
		return
	end

	for _, existing in ipairs(profile.PlacedUnits) do
		if existing.PlateIndex == pIdx then
			return
		end
	end

	local foundIdx: number? = nil
	local foundInst: DataManager.UnitInstance? = nil
	for i, inst in ipairs(profile.InventoryUnits) do
		if inst.InstanceId == instanceId then
			foundIdx = i
			foundInst = inst
			break
		end
	end
	if not foundIdx or not foundInst then return end

	local def = Units.ById[foundInst.UnitId]
	local instTrait = Traits.Get(foundInst.TraitId)
	local isUniqueTrait = instTrait ~= nil and instTrait.UniquePerUnitType == true

	-- Check "All for One" rule BEFORE placing:
	--  * If an existing deployed copy of this same hero ALREADY has All for One -> block duplicate!
	--  * If THIS hero has All for One -> automatically pick up all other deployed copies of this same hero!
	for _, existing in ipairs(profile.PlacedUnits) do
		if existing.UnitId == foundInst.UnitId then
			local exTrait = Traits.Get(existing.TraitId)
			if exTrait and exTrait.UniquePerUnitType then
				ToastMessage:FireClient(player, string.format("%s has All for One! Only 1 copy allowed in battle!", if def then def.Name else foundInst.UnitId))
				return
			end
		end
	end

	local pickedUpDupes = 0
	if isUniqueTrait then
		pickedUpDupes = enforceAllForOneOnBattle(pid, profile, foundInst.InstanceId, foundInst.UnitId)
	end

	if #profile.PlacedUnits >= math.min(Constants.MAX_PLACED_UNITS, maxPlates) then
		ToastMessage:FireClient(player, string.format("Max %d Troops on this Biome", maxPlates))
		return
	end

	local plateWorld = PlotBattleManager.GetPlateWorldPos(pid, pIdx)
	if not plateWorld then return end
	local localPos = roadCF:PointToObjectSpace(plateWorld)

	table.remove(profile.InventoryUnits, foundIdx)
	local hbIdx = table.find(profile.HotbarIds, instanceId)
	if hbIdx then
		table.remove(profile.HotbarIds, hbIdx)
	end

	local entry: DataManager.PlacedUnitEntry = {
		Id = foundInst.InstanceId,
		UnitId = foundInst.UnitId,
		Level = foundInst.Level,
		TraitId = foundInst.TraitId,
		PlateIndex = pIdx,
		LocalPos = { localPos.X, localPos.Y, localPos.Z },
		Yaw = 0,
	}
	table.insert(profile.PlacedUnits, entry)
	spawnPlacedUnitModel(pid, player.UserId, entry)
	updatePlotWaveInfoBoard(pid, profile)
	PlotBattleManager.RefreshTroopState(pid)

	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)

	if pickedUpDupes > 0 then
		ToastMessage:FireClient(player, string.format("ALL FOR ONE! Picked up %d duplicate %s!", pickedUpDupes, if def then def.Name else foundInst.UnitId))
	else
		ToastMessage:FireClient(player, "Deployed " .. (if def then def.Name else foundInst.UnitId))
	end
end

-- Upgrade a Placed Troop directly from the Right-Side Troop Inspector!
local function handleUpgradePlacedUnit(player: Player, placedId: any)
	if type(placedId) ~= "string" then return end
	local pid = playerPlots[player.UserId]
	if not pid then return end
	local profile = DataManager.Get(player)

	local targetEntry: DataManager.PlacedUnitEntry? = nil
	for _, entry in ipairs(profile.PlacedUnits) do
		if entry.Id == placedId then
			targetEntry = entry
			break
		end
	end
	if not targetEntry then return end

	local curLvl = targetEntry.Level or 1
	if curLvl >= Constants.MAX_TOWER_LEVEL then
		PlotUpgradeFx:FireClient(player, pid, "__TroopMax", false, nil, "MAX LEVEL", player.UserId)
		return
	end

	local stats = Units.GetStatsAtLevel(targetEntry.UnitId, curLvl)
	local cost = stats.UpgradeCost
	if profile.Coins < cost then
		PlotUpgradeFx:FireClient(player, pid, "__CoinsFail", false, "Coins", nil, player.UserId)
		return
	end

	profile.Coins -= cost
	targetEntry.Level = curLvl + 1
	profile.UnitLevels[targetEntry.UnitId] = math.max(profile.UnitLevels[targetEntry.UnitId] or 1, targetEntry.Level)

	-- Update placed 3D model's Level attribute & PickUpPrompt text!
	local pf = getPlotFolder(pid)
	local placedFolder = if pf then pf:FindFirstChild("PlacedUnits") else nil
	local mdl = if placedFolder then placedFolder:FindFirstChild(placedId) else nil
	local def = Units.ById[targetEntry.UnitId] or Units.List[1]
	if mdl and mdl:IsA("Model") then
		mdl:SetAttribute("Level", targetEntry.Level)
		local prompt = mdl:FindFirstChild("PickUpPrompt", true)
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.ObjectText = string.format("%s Lv.%d", def.Name, targetEntry.Level)
		end
	end

	updatePlotWaveInfoBoard(pid, profile)
	recordQuestStat(player, "Upgrades", 1)
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)

	local msg = string.format("%s Lv.%d -> Lv.%d", def.Name, curLvl, targetEntry.Level)
	PlotUpgradeFx:FireClient(player, pid, "__TroopUpgrade", true, nil, msg, player.UserId)
end

-- True 1-to-1 placement: consumes the exact InstanceId from InventoryUnits & HotbarIds -> moves it to PlacedUnits!
local function handlePlacePlotUnit(player: Player, instanceId: any, worldPos: any, yawDeg: any)
	if type(instanceId) ~= "string" or typeof(worldPos) ~= "Vector3" then return end
	local pid = playerPlots[player.UserId]
	if not pid then return end
	local roadCF = getPlotRoadAnchorCF(pid)
	if not roadCF then return end

	local profile = DataManager.Get(player)
	if #profile.PlacedUnits >= Constants.MAX_PLACED_UNITS then
		ToastMessage:FireClient(player, string.format("Max %d Troops Deployed", Constants.MAX_PLACED_UNITS))
		return
	end

	-- Find & verify exact 1-to-1 unit instance in InventoryUnits (cannot place same unit twice!)
	local foundIdx: number? = nil
	local foundInst: DataManager.UnitInstance? = nil
	for i, inst in ipairs(profile.InventoryUnits) do
		if inst.InstanceId == instanceId then
			foundIdx = i
			foundInst = inst
			break
		end
	end
	if not foundIdx or not foundInst then return end

	local localPos = roadCF:PointToObjectSpace(worldPos)
	if math.abs(localPos.X) > 78 or math.abs(localPos.Z) > 155 then return end

	for _, existing in ipairs(profile.PlacedUnits) do
		local dx = existing.LocalPos[1] - localPos.X
		local dz = existing.LocalPos[3] - localPos.Z
		if dx * dx + dz * dz < 3.4 * 3.4 then
			return
		end
	end

	-- Consume from InventoryUnits & HotbarIds so it leaves Backpack & Hotbar immediately!
	table.remove(profile.InventoryUnits, foundIdx)
	local hbIdx = table.find(profile.HotbarIds, instanceId)
	if hbIdx then
		table.remove(profile.HotbarIds, hbIdx)
	end

	local entry: DataManager.PlacedUnitEntry = {
		Id = foundInst.InstanceId,
		UnitId = foundInst.UnitId,
		Level = foundInst.Level,
		TraitId = foundInst.TraitId,
		LocalPos = { localPos.X, math.clamp(localPos.Y, -0.5, 2.5), localPos.Z },
		Yaw = if type(yawDeg) == "number" then yawDeg else 0,
	}
	table.insert(profile.PlacedUnits, entry)
	spawnPlacedUnitModel(pid, player.UserId, entry)
	updatePlotWaveInfoBoard(pid, profile)

	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)

	local def = Units.ById[foundInst.UnitId]
	ToastMessage:FireClient(player, "Deployed " .. (if def then def.Name else foundInst.UnitId))
end

local function handleTeleportArea(player: Player, areaId: string)
	if type(areaId) ~= "string" then return end
	local char = player.Character
	if not char then return end

	if areaId == "MyPlot" then
		local pid = assignPlot(player) or 1
		local cf = getPlotFacingCFrame(pid)
		if cf then
			char:PivotTo(cf)
		end
		return
	end

	-- Helper: drop player neatly at a zone/part facing a look-at target (MerchantNPC / Portal / Table) on flat ground!
	local function pivotFacing(pos: Vector3, lookTarget: Vector3?)
		local standPos = Vector3.new(pos.X, math.max(43.8, pos.Y + 3.6), pos.Z)
		if lookTarget then
			local flatLook = Vector3.new(lookTarget.X, standPos.Y, lookTarget.Z)
			if (flatLook - standPos).Magnitude > 0.5 then
				char:PivotTo(CFrame.lookAt(standPos, flatLook))
				return
			end
		end
		char:PivotTo(CFrame.new(standPos))
	end

	local hv = LobbyIsland:FindFirstChild("HubVendors")

	-- Vendor shops with exact front-counter Zone parts + MerchantNPC look targets!
	local vendorZones: { [string]: { ModelName: string, ZoneName: string } } = {
		WeaponShop = { ModelName = "WeaponShop",   ZoneName = "WeaponShopZone" },
		LeaderShop = { ModelName = "LeaderShop",   ZoneName = "LeaderShopZone" },
		RaidShop   = { ModelName = "RaidShop",     ZoneName = "RaidShopZone" },
		SellUnits  = { ModelName = "UnitSellShop", ZoneName = "UnitSellZone" },
	}
	local vSpec = vendorZones[areaId]
	if vSpec and hv then
		local mdl = hv:FindFirstChild(vSpec.ModelName)
		local zone = if mdl then mdl:FindFirstChild(vSpec.ZoneName, true) else nil
		local npc = if mdl then mdl:FindFirstChild("MerchantNPC") else nil
		if zone and zone:IsA("BasePart") then
			local lookPos = if npc and npc:IsA("Model") then npc:GetPivot().Position else nil
			pivotFacing(zone.Position, lookPos)
			return
		end
	end

	if areaId == "Traits" and hv then
		local alch = hv:FindFirstChild("AlchemyZone")
		if alch and alch:IsA("Model") then
			local center = alch:GetBoundingBox().Position
			-- Stand 10 studs toward lobby center so player lands right beside the Enchanting Table facing it!
			local towardHub = Vector3.new(-center.X, 0, -center.Z)
			local dir = if towardHub.Magnitude > 0.1 then towardHub.Unit else Vector3.new(0, 0, 1)
			pivotFacing(Vector3.new(center.X, 40.2, center.Z) + dir * 10.5, center)
			return
		end
	elseif areaId == "Raid" and hv then
		local rp = hv:FindFirstChild("RaidPortal")
		local zone = if rp then rp:FindFirstChild("RaidPortalZone", true) else nil
		if zone and zone:IsA("BasePart") then
			-- Stand 12 studs in front of the giant Raid Portal facing directly into the gate!
			local towardHub = Vector3.new(-zone.Position.X, 0, -zone.Position.Z)
			local dir = if towardHub.Magnitude > 0.1 then towardHub.Unit else Vector3.new(-1, 0, 1).Unit
			pivotFacing(Vector3.new(zone.Position.X, 40.2, zone.Position.Z) + dir * 12.0, zone.Position)
			return
		end
	elseif areaId == "Leaderboard" and hv then
		local lb = hv:FindFirstChild("Leaderboard")
		if lb and lb:IsA("Model") then
			local center = lb:GetBoundingBox().Position
			local towardHub = Vector3.new(-center.X, 0, -center.Z)
			local dir = if towardHub.Magnitude > 0.1 then towardHub.Unit else Vector3.new(0, 0, -1)
			pivotFacing(Vector3.new(center.X, 40.2, center.Z) + dir * 15.0, center)
			return
		end
	end

	local targetPartName: string? = nil
	if areaId == "MainLobby" then
		targetPartName = "LobbyHubAnchor"
	elseif areaId == "Waterfall" then
		targetPartName = "WaterfallAnchor"
	end

	if not targetPartName then return end
	local part = LobbyIsland:FindFirstChild(targetPartName, true)
	if part and part:IsA("BasePart") then
		char:PivotTo(part.CFrame + Vector3.new(0, 4, 0))
	end
end

-- Toggle whether a specific InventoryUnit instance is pinned to Hotbar Slots 2..6!
local function handleToggleHotbarUnit(player: Player, instanceId: any)
	if type(instanceId) ~= "string" then return end
	local profile = DataManager.Get(player)
	local exists = false
	for _, inst in ipairs(profile.InventoryUnits) do
		if inst.InstanceId == instanceId then
			exists = true
			break
		end
	end
	if not exists then return end

	local existingIdx = table.find(profile.HotbarIds, instanceId)
	if existingIdx then
		table.remove(profile.HotbarIds, existingIdx)
	else
		if #profile.HotbarIds >= Constants.MAX_EQUIPPED_UNITS then
			-- Replace oldest/last slot cleanly or notify max 5
			ToastMessage:FireClient(player, "Hotbar Full (Max 5)")
			return
		end
		table.insert(profile.HotbarIds, instanceId)
	end

	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
end

local function handleEquipBest(player: Player)
	local profile = DataManager.Get(player)
	local pid = playerPlots[player.UserId] or 1
	if #profile.InventoryUnits == 0 then
		PlotUpgradeFx:FireClient(player, pid, "__EquipBestEmpty", false, nil, "Backpack is empty!", player.UserId)
		return
	end

	local sorted = table.clone(profile.InventoryUnits)
	table.sort(sorted, function(a, b)
		local ua = Units.ById[a.UnitId]
		local ub = Units.ById[b.UnitId]
		local ra = if ua then (Units.RarityRank[ua.Rarity] or 1) else 1
		local rb = if ub then (Units.RarityRank[ub.Rarity] or 1) else 1
		if ra ~= rb then return ra > rb end
		if a.Level ~= b.Level then return a.Level > b.Level end
		local dpsA = if ua then (ua.Damage / math.max(ua.Cooldown, 0.1)) else 0
		local dpsB = if ub then (ub.Damage / math.max(ub.Cooldown, 0.1)) else 0
		return dpsA > dpsB
	end)

	local newHb: { string } = {}
	for i = 1, math.min(#sorted, Constants.MAX_EQUIPPED_UNITS) do
		table.insert(newHb, sorted[i].InstanceId)
	end

	-- Check if the exact same best heroes are already equipped in the hotbar!
	local curHb = profile.HotbarIds or {}
	local sameBest = (#curHb == #newHb)
	if sameBest then
		local curSet: { [string]: boolean } = {}
		for _, id in ipairs(curHb) do curSet[id] = true end
		for _, id in ipairs(newHb) do
			if not curSet[id] then
				sameBest = false
				break
			end
		end
	end

	if sameBest then
		ToastMessage:FireClient(player, "Already best equipped!")
		return
	end

	profile.HotbarIds = newHb
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	PlotUpgradeFx:FireClient(player, pid, "__EquipBestOk", true, nil, "Equipped Best Heroes!", player.UserId)
end

-- ============================================================
-- 3 COLOR-CODED UPGRADE BOARDS HANDLER (RED / GREEN / BLUE)
-- Red: BossLevel, GameSpeed | Green: Luck, RollSlots | Blue: Damage, Coins
-- ============================================================
local UPGRADE_META: { [string]: { Field: string, ShortName: string, FormatVal: (number) -> string } } = {
	BossLevel = {
		Field = "BossLevel",
		ShortName = "Boss",
		FormatVal = function(n) return "Lv." .. tostring(n) end,
	},
	GameSpeed = {
		Field = "GameSpeedLevel",
		ShortName = "Speed",
		FormatVal = function(n) return string.format("%.2fx", Constants.GetGameSpeedMultiplier(n, false)) end,
	},
	Luck = {
		Field = "LuckLevel",
		ShortName = "Luck",
		FormatVal = function(n) return Constants.FormatMultiplier(Constants.GetLuckMultiplier(n)) end,
	},
	RollSlots = {
		Field = "RollSlotsLevel",
		ShortName = "Roll Slots",
		FormatVal = function(n) return tostring(n) end,
	},
	Damage = {
		Field = "DamageLevel",
		ShortName = "Damage",
		FormatVal = function(n) return Constants.FormatMultiplier(Constants.GetDamageMultiplier(n)) end,
	},
	Coins = {
		Field = "CoinLevel",
		ShortName = "Coins",
		FormatVal = function(n) return Constants.FormatMultiplier(Constants.GetCoinMultiplier(n)) end,
	},
	BaseHp = {
		Field = "BaseHpLevel",
		ShortName = "Base HP",
		FormatVal = function(n) return Constants.FormatNumber(Constants.GetBaseMaxHp(n)) .. " HP" end,
	},
}

local function setPlotLeverPromptEnabled(plotId: number, enabled: boolean)
	local pf = getPlotFolder(plotId)
	local machine = if pf then pf:FindFirstChild("PlotRollMachine") else nil
	local prompt = if machine then machine:FindFirstChild("PullLeverPrompt", true) else nil
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.Enabled = enabled
	end
end

local function handleBuyPlotUpgrade(player: Player, kind: any)
	if type(kind) ~= "string" then return end
	local meta = UPGRADE_META[kind]
	if not meta then return end

	local pid = playerPlots[player.UserId] or 1
	local profile: any = DataManager.Get(player)

	-- Strict Tutorial Guard: disallow buying upgrades before placing first Hero,
	-- and strictly require Coin Generation ("Coins") as the first tutorial upgrade!
	if not profile.TutorialCompleted then
		if #(profile.PlacedUnits or {}) == 0 or kind ~= "Coins" then
			PlotUpgradeFx:FireAllClients(pid, kind, false, nil, nil, player.UserId)
			return
		end
	end

	local curLvl = (profile[meta.Field] :: number?) or 1
	local maxLvl = Constants.GetMaxUpgradeLevel(kind)
	if curLvl >= maxLvl then
		PlotUpgradeFx:FireAllClients(pid, kind, false, nil, meta.ShortName .. " MAX", player.UserId)
		return
	end

	local cost = Constants.GetUpgradeCost(kind, curLvl)
	local currency = Constants.GetUpgradeCurrency(kind)
	if currency == "BossHearts" then
		local hearts = profile.BossHearts or 0
		if hearts < cost then
			-- Pure visual feedback: board shakes + BossHearts HUD flashes/shakes red!
			PlotUpgradeFx:FireAllClients(pid, kind, false, "BossHearts", nil, player.UserId)
			return
		end
		profile.BossHearts = hearts - cost
	elseif currency == "Gems" then
		if profile.Gems < cost then
			PlotUpgradeFx:FireAllClients(pid, kind, false, "Gems", nil, player.UserId)
			return
		end
		profile.Gems -= cost
	else
		if profile.Coins < cost then
			PlotUpgradeFx:FireAllClients(pid, kind, false, "Coins", nil, player.UserId)
			return
		end
		profile.Coins -= cost
	end

	local nextLvl = curLvl + 1
	profile[meta.Field] = nextLvl
	-- Auto-complete Strict Tutorial server-side the moment first Coin Generation upgrade is bought!
	if not profile.TutorialCompleted and kind == "Coins" and #(profile.PlacedUnits or {}) >= 1 then
		profile.TutorialCompleted = true
		setPlotLeverPromptEnabled(pid, true) -- Re-enable lever for unlimited rolling now that tutorial is complete!
	end

	if kind == "BossLevel" then
		PlotBattleManager.OnBossLevelUpgraded(pid, nextLvl)
		rebuildPlayerPlacedUnits(player, pid)
	elseif kind == "BaseHp" then
		PlotBattleManager.OnBaseHpUpgraded(pid, nextLvl)
	elseif kind == "Coins" then
		PlotBattleManager.RefreshEnemyRewardLabels(pid)
	end

	updatePlotWaveInfoBoard(pid, profile)
	recordQuestStat(player, "Upgrades", 1)
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)

	-- Visual-first upgrade feedback: 3D board JUMPY bounce + sparkles + clean white-outlined "Luck x1 -> x2"!
	local shortMsg = string.format("%s %s -> %s", meta.ShortName, meta.FormatVal(curLvl), meta.FormatVal(nextLvl))
	PlotUpgradeFx:FireAllClients(pid, kind, true, nil, shortMsg, player.UserId)
end

-- ============================================================
-- ON-PLOT LEVER ROLL (FREE TO ROLL! Active pedestal count = RollSlotsLevel 1..6!)
-- ============================================================
local function handlePullPlotLever(player: Player, targetPlotId: number?)
	local pid = playerPlots[player.UserId] or assignPlot(player)
	if not pid then
		ToastMessage:FireClient(player, "No plot assigned yet!", Color3.fromRGB(255, 96, 96))
		return
	end
	if type(targetPlotId) == "number" and targetPlotId ~= pid then
		ToastMessage:FireClient(player, "Pull the lever on YOUR own plot (Plot " .. pid .. ")!", Color3.fromRGB(255, 175, 72))
		return
	end

	local now = os.clock()
	if (plotRollingUntil[pid] or 0) > now then
		return
	end

	local profile = DataManager.Get(player)

	-- Strict Tutorial Guard: player gets ONE guaranteed Rare Knight roll, then Lever is locked until Tutorial completes!
	local needsFirstHero = (not profile.TutorialCompleted) and (#(profile.InventoryUnits or {}) == 0) and (#(profile.PlacedUnits or {}) == 0)
	if not profile.TutorialCompleted then
		if not needsFirstHero or plotRolledOffers[pid] ~= nil then
			setPlotLeverPromptEnabled(pid, false)
			return
		end
	end

	local rollSlotsLvl = math.clamp(profile.RollSlotsLevel or 1, 1, Constants.PLOT_ROLL_SLOTS)
	local activeSlots = Constants.ROLL_SLOT_PATTERNS[rollSlotsLvl] or { 5 }

	local totalAnimDur = 1.9 + #activeSlots * 0.16
	plotRollingUntil[pid] = now + totalAnimDur
	local token = (plotRollToken[pid] or 0) + 1
	plotRollToken[pid] = token

	setPlotClaimPromptsEnabled(pid, nil, false)
	if needsFirstHero then
		-- Lock the Roll Lever immediately after pulling once until tutorial finishes!
		setPlotLeverPromptEnabled(pid, false)
	end

	local offersBySlot: { [number]: RolledOffer } = {}
	local clientPayload = {}
	local seenNewInRoll: { [string]: boolean } = {}
	local highestNewCinematicRank = 0
	local _, indexLuckPct = Units.GetIndexLuckBonusPercent(profile.DiscoveredUnits)
	local effectiveLuck = Constants.GetLuckMultiplier(profile.LuckLevel or 1) * (1 + indexLuckPct / 100)
	for idx, slotIndex in ipairs(activeSlots) do
		local unit, lvl
		if needsFirstHero and idx == 1 then
			-- Guaranteed Rare Knight (Sergeant Lv.1) during tutorial Step 1 for fast satisfying early coin generation!
			unit = Units.ById["sergeant"] or Units.ById["man_at_arms"] or Units.List[1]
			lvl = 1
		else
			unit, lvl = Units.RollHeroWithLevel(effectiveLuck)
		end
		local price = Units.GetBuyPrice(unit.Id, lvl)
		local isNewDiscovery = (not profile.DiscoveredUnits[unit.Id]) and (not seenNewInRoll[unit.Id])
		if isNewDiscovery then
			seenNewInRoll[unit.Id] = true
			local rank = Units.RarityRank[unit.Rarity] or 1
			if rank >= 6 and rank > highestNewCinematicRank then
				highestNewCinematicRank = rank
			end
		end
		offersBySlot[slotIndex] = {
			SlotIndex = slotIndex,
			UnitId = unit.Id,
			Level = lvl,
			Price = price,
			Claimed = false,
		}
		table.insert(clientPayload, {
			SlotIndex = slotIndex,
			UnitId = unit.Id,
			Level = lvl,
			Price = price,
			IsNew = isNewDiscovery,
		})
	end
	plotRolledOffers[pid] = offersBySlot
	recordQuestStat(player, "Rolls", 1)

	-- Protect a newly rolled Mythic/Secret/Divine from accidental early re-roll during the opening act!
	if highestNewCinematicRank >= 6 then
		plotRollingUntil[pid] = now + totalAnimDur + 2.6
	end

	PlotRollFx:FireAllClients(pid, clientPayload, player.UserId)

	local promptDelay = if highestNewCinematicRank >= 6 then (totalAnimDur + 2.5) else (totalAnimDur - 0.15)
	task.delay(promptDelay, function()
		if plotRollToken[pid] == token and player.Parent then
			setPlotClaimPromptsEnabled(pid, offersBySlot, true)
		end
	end)
end

local function handleClaimPlotHero(player: Player, plotId: number, slotIndex: number)
	local pid = playerPlots[player.UserId]
	if not pid or pid ~= plotId then
		ToastMessage:FireClient(player, "You can only buy heroes from YOUR own plot!", Color3.fromRGB(255, 175, 72))
		return
	end
	if (plotRollingUntil[pid] or 0) > os.clock() then
		return
	end

	local offers = plotRolledOffers[pid]
	local offer = if offers then offers[slotIndex] else nil
	if not offer or offer.Claimed then
		return
	end

	local profile = DataManager.Get(player)
	local def = Units.ById[offer.UnitId]
	if not def then return end

	if profile.Coins < offer.Price then
		PlotUpgradeFx:FireClient(player, pid, "__CoinsFail", false, "Coins", nil, player.UserId)
		return
	end

	profile.Coins -= offer.Price
	offer.Claimed = true

	local isNewIndex = not profile.DiscoveredUnits[def.Id]
	profile.OwnedUnits[def.Id] = (profile.OwnedUnits[def.Id] or 0) + 1
	profile.UnitLevels[def.Id] = math.max(profile.UnitLevels[def.Id] or 0, offer.Level)
	profile.DiscoveredUnits[def.Id] = true

	-- Add 1 unique 1-to-1 UnitInstance to Backpack (InventoryUnits) & auto-slot to Hotbar if < 5!
	local newInstId = string.format("U_%d_%d", math.floor(os.clock() * 1000), math.random(1000, 9999))
	table.insert(profile.InventoryUnits, {
		InstanceId = newInstId,
		UnitId = def.Id,
		Level = offer.Level,
	})
	if #profile.HotbarIds < Constants.MAX_EQUIPPED_UNITS then
		table.insert(profile.HotbarIds, newInstId)
	end

	local prompt = getSlotClaimPrompt(pid, slotIndex)
	if prompt then prompt.Enabled = false end

	recordQuestStat(player, "Recruits", 1)
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	PlotSlotClaimed:FireAllClients(pid, slotIndex, def.Id)

	if isNewIndex then
		ToastMessage:FireClient(player, "NEW! " .. def.Name)
	end
end

local function bindPlotRollMachines()
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	if not plots then return end
	for id = 1, 6 do
		local pf = plots:FindFirstChild("Plot_" .. tostring(id))
		local machine = if pf then pf:FindFirstChild("PlotRollMachine") else nil
		if machine then
			local prompt = machine:FindFirstChild("PullLeverPrompt", true)
			if prompt and prompt:IsA("ProximityPrompt") then
				prompt.Triggered:Connect(function(player)
					handlePullPlotLever(player, id)
				end)
			end
			local click = machine:FindFirstChild("PullLeverClick", true)
			if click and click:IsA("ClickDetector") then
				click.MouseClick:Connect(function(player)
					handlePullPlotLever(player, id)
				end)
			end

			local slots = machine:FindFirstChild("RollSlots")
			if slots then
				for sIdx = 1, Constants.PLOT_ROLL_SLOTS do
					local slot = slots:FindFirstChild("RollSlot_" .. tostring(sIdx))
					if slot then
						local cp = slot:FindFirstChild("ClaimHeroPrompt", true)
						if cp and cp:IsA("ProximityPrompt") then
							cp.Triggered:Connect(function(player)
								handleClaimPlotHero(player, id, sIdx)
							end)
						end
						local cc = slot:FindFirstChild("ClaimHeroClick", true)
						if cc and cc:IsA("ClickDetector") then
							cc.MouseClick:Connect(function(player)
								handleClaimPlotHero(player, id, sIdx)
							end)
						end
					end
				end
			end
		end
	end
end
bindPlotRollMachines()

-- ============================================================
-- ON-PLOT COIN COLLECTOR (Unlimited pending coins, 4 visual pile tiers + walk-on claim!)
-- ============================================================
local function addPlotPendingCoins(plotId: number, amount: number, dropPos: Vector3?, isBoss: boolean?)
	if amount <= 0 then return end
	local newTotal = (plotPendingCoins[plotId] or 0) + math.floor(amount)
	plotPendingCoins[plotId] = newTotal
	PlotCoinUpdate:FireAllClients(plotId, newTotal, math.floor(amount), 0, nil, dropPos, isBoss == true)
end

local function handleClaimPlotCoins(player: Player, plotId: number)
	local pid = playerPlots[player.UserId]
	if not pid or pid ~= plotId then
		return
	end
	local now = os.clock()
	if now - (plotLastClaim[pid] or 0) < 0.35 then
		return
	end
	local pending = plotPendingCoins[pid] or 0
	if pending <= 0 then
		return
	end

	plotLastClaim[pid] = now
	plotPendingCoins[pid] = 0

	local profile = DataManager.Get(player)
	profile.Coins += pending
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)

	-- Fire PlotCoinUpdate BEFORE StateSync so client reserves HUD delta until floating PNG icons enter player's body!
	PlotCoinUpdate:FireAllClients(pid, 0, 0, pending, player.UserId)
	StageManager.SyncPlayer(player)
end

local function bindCoinCollectors()
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	if not plots then return end
	for id = 1, 6 do
		local pf = plots:FindFirstChild("Plot_" .. tostring(id))
		local col = if pf then pf:FindFirstChild("CoinCollector") else nil
		if col then
			local touch = col:FindFirstChild("ClaimTouchTrigger")
			if touch and touch:IsA("BasePart") then
				touch.Touched:Connect(function(hit)
					local char = hit.Parent
					if not char then return end
					local plr = Players:GetPlayerFromCharacter(char)
					if plr then
						handleClaimPlotCoins(plr, id)
					end
				end)
			end
			local click = col:FindFirstChild("ClaimCoinClick", true)
			if click and click:IsA("ClickDetector") then
				click.MouseClick:Connect(function(plr)
					handleClaimPlotCoins(plr, id)
				end)
			end
		end
	end
end
bindCoinCollectors()

-- ============================================================
-- REWARDS CENTER HANDLERS (Login Streak, Playtime, Daily & Weekly Quests) + OFFLINE EARNINGS!
-- ============================================================
local function handleClaimLoginReward(player: Player)
	local profile = DataManager.Get(player)
	DataManager.RefreshRewardWindows(profile)
	local today = RewardsConfig.GetUtcDay()
	if profile.LastLoginClaimUtcDay == today then
		ToastMessage:FireClient(player, "Already claimed today's Login Reward!")
		return
	end
	local nextDay = math.clamp((profile.LoginStreakDay or 0) + 1, 1, #RewardsConfig.LoginDays)
	local dayDef = RewardsConfig.LoginDays[nextDay]
	if not dayDef then return end

	profile.LoginStreakDay = nextDay
	profile.LastLoginClaimUtcDay = today
	local desc = grantRewardGrant(player, dayDef.Reward)
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("Day %d Claimed: %s!", nextDay, desc))
end

local function handleClaimPlaytimeReward(player: Player, milestoneId: any)
	if type(milestoneId) ~= "string" then return end
	local profile = DataManager.Get(player)
	DataManager.RefreshRewardWindows(profile)

	local found: RewardsConfig.PlaytimeMilestoneDef? = nil
	for _, m in ipairs(RewardsConfig.PlaytimeMilestones) do
		if m.Id == milestoneId then
			found = m
			break
		end
	end
	if not found then return end
	if profile.ClaimedPlaytime[milestoneId] then return end
	if (profile.PlaytimeSeconds or 0) < found.Seconds then
		ToastMessage:FireClient(player, "Keep playing to unlock this reward!")
		return
	end

	profile.ClaimedPlaytime[milestoneId] = true
	local desc = grantRewardGrant(player, found.Reward)
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("%s Playtime Claimed: %s!", found.ShortTime, desc))
end

local function handleClaimQuestReward(player: Player, scope: "Daily" | "Weekly", questId: any)
	if type(questId) ~= "string" then return end
	local profile = DataManager.Get(player)
	DataManager.RefreshRewardWindows(profile)

	local list = if scope == "Daily" then RewardsConfig.DailyQuests else RewardsConfig.WeeklyQuests
	local progressMap = if scope == "Daily" then profile.DailyProgress else profile.WeeklyProgress
	local claimedMap = if scope == "Daily" then profile.ClaimedDailyQuests else profile.ClaimedWeeklyQuests

	local found: RewardsConfig.QuestDef? = nil
	for _, q in ipairs(list) do
		if q.Id == questId then
			found = q
			break
		end
	end
	if not found then return end
	if claimedMap[questId] then return end
	if (progressMap[found.StatKey] or 0) < found.Goal then
		ToastMessage:FireClient(player, "Quest not completed yet!")
		return
	end

	claimedMap[questId] = true
	local desc = grantRewardGrant(player, found.Reward)
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("%s Quest Claimed: %s!", scope, desc))
end

local function handleClaimOfflineEarnings(player: Player, mode: any)
	local offer = DataManager.GetPendingOfflineEarnings(player)
	if not offer or offer.Coins <= 0 then return end

	if mode == "Double" then
		if Constants.OFFLINE_DOUBLE_PRODUCT_ID > 0 then
			pcall(function()
				MarketplaceService:PromptProductPurchase(player, Constants.OFFLINE_DOUBLE_PRODUCT_ID)
			end)
		else
			ToastMessage:FireClient(player, "2x Robux Product coming soon! Click KEEP EARNINGS.")
		end
		return
	end

	-- "Keep" (1x claim)
	DataManager.ClearPendingOfflineEarnings(player)
	local profile = DataManager.Get(player)
	profile.Coins += offer.Coins
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("Claimed +$%s Offline Coins!", Constants.FormatNumber(offer.Coins)))
end

-- ============================================================
-- LEADER MERCHANT CART GACHA, PODIUM EQUIP & LEADER LEVEL UPGRADE (UPGRADE ONLY, NO TRAITS!)
-- ============================================================
local function handleBuyLeaderCart(player: Player, cartId: any, countArg: any)
	if type(cartId) ~= "string" then return end
	local cart = Leaders.CartById[cartId]
	if not cart then return end

	local count = if type(countArg) == "number" then math.clamp(math.floor(countArg), 1, 10) else 1
	if count ~= 1 and count ~= 5 and count ~= 10 then
		count = 1
	end

	local profile = DataManager.Get(player)
	local totalCost = cart.GemCost * count
	local pid = playerPlots[player.UserId] or 1
	if profile.Gems < totalCost then
		PlotUpgradeFx:FireClient(player, pid, "__GemsFail", false, "Gems", nil, player.UserId)
		return
	end

	profile.Gems -= totalCost
	local rolledResults: { { LeaderId: string, IsNew: boolean, Level: number } } = {}
	local bestNewId: string? = nil
	local freeLevelUps = 0
	local refundedGems = 0

	for _ = 1, count do
		local def = Leaders.RollFromCart(cart.Id)
		if def then
			local existing = profile.OwnedLeaders[def.Id]
			local isNew = (existing == nil)
			if existing then
				existing.Count = (existing.Count or 1) + 1
				if (existing.Level or 1) >= Leaders.MAX_LEVEL then
					-- Already Lv.10 MAX -> refund 40% of Cart Gem cost as Gem Dust!
					local dust = math.max(1, math.floor(cart.GemCost * Leaders.MAXED_DUPE_GEM_REFUND_RATIO + 0.5))
					profile.Gems += dust
					refundedGems += dust
				else
					-- Every 3 duplicates triggers a FREE +1 Level Up!
					local dupesRolled = existing.Count - 1
					if dupesRolled > 0 and dupesRolled % Leaders.DUPES_PER_FREE_LEVEL == 0 then
						existing.Level = math.min(Leaders.MAX_LEVEL, (existing.Level or 1) + 1)
						freeLevelUps += 1
					end
				end
			else
				profile.OwnedLeaders[def.Id] = { Level = 1, Count = 1 }
			end
			if isNew and not bestNewId then
				bestNewId = def.Id
			end
			table.insert(rolledResults, {
				LeaderId = def.Id,
				IsNew = isNew,
				Level = profile.OwnedLeaders[def.Id].Level,
			})
		end
	end

	-- Auto-place on empty Leader Podium for instant giant-statue wow moment!
	if (not profile.EquippedLeaderId or profile.EquippedLeaderId == "") and #rolledResults > 0 then
		profile.EquippedLeaderId = rolledResults[#rolledResults].LeaderId
		local myPid = playerPlots[player.UserId]
		if myPid then
			updatePlotLeaderPodium(myPid, profile)
			updatePlotWaveInfoBoard(myPid, profile)
		end
	elseif freeLevelUps > 0 then
		local myPid = playerPlots[player.UserId]
		if myPid then
			updatePlotWaveInfoBoard(myPid, profile)
		end
	end

	if freeLevelUps > 0 then
		ToastMessage:FireClient(player, string.format("DUPE FUSION! +%d Free Leader Level!", freeLevelUps))
	elseif refundedGems > 0 then
		ToastMessage:FireClient(player, string.format("MAXED DUPE! +%s Gems Refunded!", Constants.FormatNumber(refundedGems)))
	end

	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	LeaderRollResult:FireClient(player, cart.Id, rolledResults)
end

local function handleEquipLeader(player: Player, leaderId: any)
	if type(leaderId) ~= "string" then return end
	local profile = DataManager.Get(player)
	if leaderId == "" then
		profile.EquippedLeaderId = nil
	else
		if not Leaders.ById[leaderId] or not profile.OwnedLeaders[leaderId] then
			return
		end
		profile.EquippedLeaderId = leaderId
	end

	local pid = playerPlots[player.UserId]
	if pid then
		updatePlotLeaderPodium(pid, profile)
		updatePlotWaveInfoBoard(pid, profile)
		PlotBattleManager.RefreshEnemyRewardLabels(pid)
	end
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)

	if leaderId ~= "" then
		local def = Leaders.ById[leaderId]
		if def then
			ToastMessage:FireClient(player, "Leader on Podium: " .. def.Name .. "!")
		end
	else
		ToastMessage:FireClient(player, "Leader removed from Podium")
	end
end

local function handleUpgradeLeader(player: Player, leaderId: any)
	if type(leaderId) ~= "string" then return end
	local def = Leaders.ById[leaderId]
	if not def then return end
	local profile = DataManager.Get(player)
	local owned = profile.OwnedLeaders[leaderId]
	if not owned then return end

	local pid = playerPlots[player.UserId] or 1
	local curLvl = owned.Level or 1
	if curLvl >= Leaders.MAX_LEVEL then
		PlotUpgradeFx:FireClient(player, pid, "__LeaderMax", false, nil, "LEADER MAX LEVEL", player.UserId)
		return
	end

	local cost = Leaders.GetUpgradeGemCost(leaderId, curLvl)
	if profile.Gems < cost then
		PlotUpgradeFx:FireClient(player, pid, "__GemsFail", false, "Gems", nil, player.UserId)
		return
	end

	profile.Gems -= cost
	owned.Level = curLvl + 1
	recordQuestStat(player, "Upgrades", 1)

	if profile.EquippedLeaderId == leaderId and playerPlots[player.UserId] then
		updatePlotLeaderPodium(playerPlots[player.UserId], profile)
		updatePlotWaveInfoBoard(playerPlots[player.UserId], profile)
		PlotBattleManager.RefreshEnemyRewardLabels(playerPlots[player.UserId])
	end

	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)

	local msg = string.format("%s Lv.%d -> Lv.%d!", def.Name, curLvl, owned.Level)
	PlotUpgradeFx:FireClient(player, pid, "__LeaderUpgrade", true, nil, msg, player.UserId)
end

-- ============================================================
-- ALCHEMY TRAITS REROLL HANDLER (Enchanting Table beside Pond!)
-- Only Backpack/Hotbar heroes can be enchanted (Battle troops must be picked up first!)
-- ============================================================
local function handleRerollUnitTrait(player: Player, targetId: any)
	if type(targetId) ~= "string" then return end
	local profile = DataManager.Get(player)
	local pid = playerPlots[player.UserId] or 1

	-- Block enchanting deployed Battle troops (must pick up first!)
	for _, pe in ipairs(profile.PlacedUnits) do
		if pe.Id == targetId then
			PlotUpgradeFx:FireClient(player, pid, "__TraitInBattle", false, nil, "Pick up this hero from battle first!", player.UserId)
			return
		end
	end

	local crystals = profile.TraitCrystals or 0
	if crystals < Traits.REROLL_COST then
		PlotUpgradeFx:FireClient(player, pid, "__CrystalFail", false, nil, "Need 1 Trait Crystal! Defeat Bosses to earn more!", player.UserId)
		return
	end

	local targetInv: DataManager.UnitInstance? = nil
	for _, inst in ipairs(profile.InventoryUnits) do
		if inst.InstanceId == targetId then
			targetInv = inst
			break
		end
	end
	if not targetInv then return end

	profile.TraitCrystals = crystals - Traits.REROLL_COST
	local rolled = Traits.Roll()
	targetInv.TraitId = rolled.Id
	local def = Units.ById[targetInv.UnitId]

	-- Cache-first instant response: send tiny 30-byte result packet IMMEDIATELY before full profile sync / background save!
	TraitRerollResult:FireClient(player, targetId, rolled.Id, profile.TraitCrystals)

	if rolled.Tier == "Secret" or rolled.Tier == "Mythic" or rolled.Tier == "Legendary" then
		ToastMessage:FireClient(player, string.format("%s obtained %s (%s)!", if def then def.Name else targetInv.UnitId, rolled.Name, rolled.ShortDesc))
	end

	-- Persist in-memory cache asynchronously & push lightweight state sync after instant UI feedback!
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
end

-- ============================================================
-- WEAPON SHOP (Buy & Equip 8 Progressive Melee Weapons!)
-- ============================================================
local function handleBuyWeapon(player: Player, weaponId: any)
	if type(weaponId) ~= "string" then return end
	local wDef = Constants.WEAPONS[weaponId]
	if not wDef then return end
	local profile = DataManager.Get(player)
	profile.OwnedWeapons = profile.OwnedWeapons or { [Constants.STARTER_WEAPON] = true }

	if profile.OwnedWeapons[weaponId] then
		profile.WeaponId = weaponId
		DataManager.SavePlayer(player)
		StageManager.SyncPlayer(player)
		return
	end

	if (profile.Coins or 0) < wDef.Price then
		ToastMessage:FireClient(player, string.format("Need $%s Coins for %s!", Constants.FormatNumber(wDef.Price), wDef.Name), Color3.fromRGB(255, 96, 96))
		return
	end

	profile.Coins -= wDef.Price
	profile.OwnedWeapons[weaponId] = true
	profile.WeaponId = weaponId
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("Bought & Equipped %s!", wDef.Name), Color3.fromRGB(118, 255, 132))
end

local function handleEquipWeapon(player: Player, weaponId: any)
	if type(weaponId) ~= "string" then return end
	local wDef = Constants.WEAPONS[weaponId]
	if not wDef then return end
	local profile = DataManager.Get(player)
	profile.OwnedWeapons = profile.OwnedWeapons or { [Constants.STARTER_WEAPON] = true }
	if not profile.OwnedWeapons[weaponId] and wDef.Price > 0 then
		return
	end
	profile.WeaponId = weaponId
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, "Equipped " .. wDef.Name .. "!", Color3.fromRGB(118, 236, 255))
end

-- ============================================================
-- UNIT SELL SHOP (Sell Backpack Heroes for 65% of Invested Buy + Upgrade Coins!)
-- ============================================================
local function computeUnitSellRefund(unitId: string, level: number): number
	local invested = Units.GetBuyPrice(unitId, 1)
	local lvl = math.max(1, math.floor(level or 1))
	for l = 1, lvl - 1 do
		invested += Units.GetUpgradeCost(unitId, l)
	end
	return math.max(10, math.floor(invested * Constants.SELL_REFUND_RATIO))
end

local function handleSellUnits(player: Player, instanceIds: any)
	if type(instanceIds) ~= "table" then return end
	local profile = DataManager.Get(player)
	local sellSet: { [string]: boolean } = {}
	for _, iid in ipairs(instanceIds) do
		if type(iid) == "string" then
			sellSet[iid] = true
		end
	end

	local remaining = {}
	local soldCount = 0
	local totalRefund = 0

	for _, inst in ipairs(profile.InventoryUnits or {}) do
		if sellSet[inst.InstanceId] then
			soldCount += 1
			totalRefund += computeUnitSellRefund(inst.UnitId, inst.Level or 1)
			local hbIdx = table.find(profile.HotbarIds or {}, inst.InstanceId)
			if hbIdx then
				table.remove(profile.HotbarIds, hbIdx)
			end
		else
			table.insert(remaining, inst)
		end
	end

	if soldCount == 0 or totalRefund <= 0 then
		return
	end

	profile.InventoryUnits = remaining
	-- Auto-refill empty Hotbar slots from remaining Backpack heroes
	profile.HotbarIds = profile.HotbarIds or {}
	for _, inst in ipairs(remaining) do
		if #profile.HotbarIds >= Constants.MAX_EQUIPPED_UNITS then break end
		if not table.find(profile.HotbarIds, inst.InstanceId) then
			table.insert(profile.HotbarIds, inst.InstanceId)
		end
	end

	profile.Coins = (profile.Coins or 0) + totalRefund
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	UnitSellFx:FireClient(player, totalRefund)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("Sold %d Hero%s for +$%s Coins!", soldCount, if soldCount > 1 then "es" else "", Constants.FormatNumber(totalRefund)), Color3.fromRGB(255, 226, 78))
end

local function bindLeaderMerchantAndPodiums()
	-- 1. Main Lobby Leader Merchant Stall
	local lsPrompt = LobbyIsland:FindFirstChild("LeaderShopPrompt", true)
	if lsPrompt and lsPrompt:IsA("ProximityPrompt") then
		lsPrompt.Triggered:Connect(function(plr)
			OpenLeaderShop:FireClient(plr, "Shop")
		end)
	end
	-- 2. Lobby Alchemy Zone Enchanting Table Prompt!
	local alchPrompt = LobbyIsland:FindFirstChild("AlchemyTraitsPrompt", true)
	if alchPrompt and alchPrompt:IsA("ProximityPrompt") then
		alchPrompt.ActionText = "Alchemy Traits"
		alchPrompt.ObjectText = "Enchanting Table"
		alchPrompt.Triggered:Connect(function(plr)
			OpenAlchemy:FireClient(plr)
		end)
	end
	-- 3. Lobby Weapon Shop Prompt!
	local wepPrompt = LobbyIsland:FindFirstChild("WeaponShopPrompt", true)
	if wepPrompt and wepPrompt:IsA("ProximityPrompt") then
		wepPrompt.ActionText = "Weapon Shop"
		wepPrompt.ObjectText = "Blacksmith"
		wepPrompt.Triggered:Connect(function(plr)
			OpenWeaponShop:FireClient(plr)
		end)
	end
	-- 4. Lobby Unit Sell Shop Prompt!
	local sellPrompt = LobbyIsland:FindFirstChild("UnitSellPrompt", true)
	if sellPrompt and sellPrompt:IsA("ProximityPrompt") then
		sellPrompt.ActionText = "Sell Heroes"
		sellPrompt.ObjectText = "Merchant"
		sellPrompt.Triggered:Connect(function(plr)
			OpenUnitSell:FireClient(plr)
		end)
	end
	-- 3. All 6 Plots' Rear Leader Podium Prompts
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	if plots then
		for id = 1, 6 do
			local pf = plots:FindFirstChild("Plot_" .. tostring(id))
			local pod = if pf then pf:FindFirstChild("LeaderPodium") else nil
			local prompt = if pod then pod:FindFirstChild("LeaderPodiumPrompt", true) else nil
			if prompt and prompt:IsA("ProximityPrompt") then
				prompt.Triggered:Connect(function(plr)
					if playerPlots[plr.UserId] == id then
						OpenLeaderShop:FireClient(plr, "Podium")
					else
						ToastMessage:FireClient(plr, "Visit YOUR own plot's Leader Podium!")
					end
				end)
			end
		end
	end
end
bindLeaderMerchantAndPodiums()

-- Developer Product receipt handler for 2x Offline Earnings!
MarketplaceService.ProcessReceipt = function(receiptInfo)
	local plr = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not plr then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if Constants.OFFLINE_DOUBLE_PRODUCT_ID > 0 and receiptInfo.ProductId == Constants.OFFLINE_DOUBLE_PRODUCT_ID then
		local offer = DataManager.GetPendingOfflineEarnings(plr)
		if offer and offer.Coins > 0 then
			local doubled = offer.Coins * 2
			DataManager.ClearPendingOfflineEarnings(plr)
			local profile = DataManager.Get(plr)
			profile.Coins += doubled
			DataManager.UpdateLeaderstats(plr)
			DataManager.SavePlayerNow(plr)
			StageManager.SyncPlayer(plr)
			ToastMessage:FireClient(plr, string.format("2x OFFLINE EARNINGS! +$%s Coins!", Constants.FormatNumber(doubled)))
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

-- Boot 10-Biome On-Plot Battle Engine (100% of Coins now come from defeating enemies & bosses!)
PlotBattleManager.Start({
	AddPendingCoins = addPlotPendingCoins,
	SyncPlayer = StageManager.SyncPlayer,
	SavePlayer = DataManager.SavePlayer,
	OnQuestStat = recordQuestStat,
})

-- Lightweight 1Hz Playtime Accumulator + Quest Sync + Periodic Auto-Save!
task.spawn(function()
	local tickCount = 0
	while true do
		task.wait(1)
		tickCount += 1
		local nowUnix = os.time()
		for _, plr in ipairs(Players:GetPlayers()) do
			local profile = DataManager.GetIfLoaded(plr)
			if not profile then continue end
			local rolledOver = DataManager.RefreshRewardWindows(profile, nowUnix)
			profile.PlaytimeSeconds = (profile.PlaytimeSeconds or 0) + 1

			local shouldSync = rolledOver or dirtyQuestSync[plr.UserId] == true or (tickCount % 15 == 0)
			if shouldSync then
				dirtyQuestSync[plr.UserId] = nil
				StageManager.SyncPlayer(plr)
			end
			if tickCount % 60 == 0 then
				DataManager.SavePlayer(plr)
			end
		end
	end
end)

local TUTORIAL_ALLOWED_ACTIONS: { [string]: boolean } = {
	PullPlotLever = true,
	ClaimPlotHero = true,
	PlaceOnPlate = true,
	BuyPlotUpgrade = true,
	MeleeAttack = true,
	CompleteTutorial = true,
}

RequestAction.OnServerEvent:Connect(function(player: Player, action: string, arg1: any, arg2: any, arg3: any)
	-- Strict Server-Side Anti-Exploit Gate: block all non-tutorial actions until Tutorial is genuinely completed!
	local curProfile = DataManager.Get(player)
	if curProfile and not curProfile.TutorialCompleted and not TUTORIAL_ALLOWED_ACTIONS[action] then
		return
	end

	if action == "PullPlotLever" then
		handlePullPlotLever(player, if type(arg1) == "number" then arg1 else nil)
	elseif action == "ClaimPlotHero" then
		if type(arg1) == "number" and type(arg2) == "number" then
			handleClaimPlotHero(player, arg1, arg2)
		end
	elseif action == "ToggleParty" or action == "ToggleEquipUnit" or action == "ToggleHotbarUnit" then
		handleToggleHotbarUnit(player, arg1)
	elseif action == "EquipBest" then
		handleEquipBest(player)
	elseif action == "BuyPlotUpgrade" then
		handleBuyPlotUpgrade(player, arg1)
	elseif action == "TeleportArea" then
		handleTeleportArea(player, arg1)
	elseif action == "PlaceOnPlate" then
		handlePlaceOnPlate(player, arg1, arg2)
	elseif action == "PlacePlotUnit" then
		handlePlacePlotUnit(player, arg1, arg2, arg3)
	elseif action == "RemovePlotUnit" then
		handleRemovePlotUnit(player, arg1)
	elseif action == "UpgradePlacedUnit" then
		handleUpgradePlacedUnit(player, arg1)
	elseif action == "PickUpAllUnits" then
		handlePickUpAllUnits(player)
	elseif action == "ClaimLoginReward" then
		handleClaimLoginReward(player)
	elseif action == "ClaimPlaytimeReward" then
		handleClaimPlaytimeReward(player, arg1)
	elseif action == "ClaimDailyQuest" then
		handleClaimQuestReward(player, "Daily", arg1)
	elseif action == "ClaimWeeklyQuest" then
		handleClaimQuestReward(player, "Weekly", arg1)
	elseif action == "ClaimOfflineEarnings" then
		handleClaimOfflineEarnings(player, arg1)
	elseif action == "BuyLeaderCart" then
		handleBuyLeaderCart(player, arg1, arg2)
	elseif action == "EquipLeader" then
		handleEquipLeader(player, arg1)
	elseif action == "UpgradeLeader" then
		handleUpgradeLeader(player, arg1)
	elseif action == "RerollUnitTrait" then
		handleRerollUnitTrait(player, arg1)
	elseif action == "BuyWeapon" then
		handleBuyWeapon(player, arg1)
	elseif action == "EquipWeapon" then
		handleEquipWeapon(player, arg1)
	elseif action == "SellUnits" then
		handleSellUnits(player, arg1)
	elseif action == "MeleeAttack" then
		local pid = playerPlots[player.UserId]
		if pid then
			PlotBattleManager.HandlePlayerMelee(player, pid)
		end
	elseif action == "CompleteTutorial" then
		local profile = DataManager.Get(player)
		-- Server-authoritative validation: prevent client exploit skipping mandatory tutorial!
		if not profile.TutorialCompleted and #(profile.PlacedUnits or {}) >= 1 and (profile.CoinLevel or 1) > 1 then
			profile.TutorialCompleted = true
			local pid = playerPlots[player.UserId]
			if pid then
				setPlotLeverPromptEnabled(pid, true)
			end
			DataManager.SavePlayer(player)
			StageManager.SyncPlayer(player)
		end
	end
end)

local function onPlayerAdded(player: Player)
	-- Ensure Roblox's native Shift-key Shift Lock stays disabled even if player enabled Shift Lock Switch in Esc menu!
	pcall(function()
		player.DevEnableMouseLockOption = false
	end)
	local profile = DataManager.LoadPlayer(player)
	if player.Parent ~= Players then
		return
	end

	-- Calculate Offline Earnings if Tutorial is finished & player left with active Troops deployed!
	if profile.TutorialCompleted and #(profile.PlacedUnits or {}) > 0 and (profile.LastLogoutTime or 0) > 0 then
		local elapsed = os.time() - profile.LastLogoutTime
		if elapsed >= Constants.OFFLINE_MIN_SECONDS then
			local earned = computeOfflineCoins(profile, elapsed)
			if earned > 0 then
				DataManager.SetPendingOfflineEarnings(player, earned, math.min(elapsed, Constants.OFFLINE_MAX_SECONDS))
			end
		end
	end
	profile.LastLogoutTime = os.time()

	local pid = assignPlot(player)
	if pid then
		PlotBattleManager.BindPlot(pid, player)
		rebuildPlayerPlacedUnits(player, pid)
		updatePlotLeaderPodium(pid, profile)
		local canUseLever = profile.TutorialCompleted
			or (#(profile.InventoryUnits or {}) == 0 and #(profile.PlacedUnits or {}) == 0)
		setPlotLeverPromptEnabled(pid, canUseLever)
	end

	local function moveCharacterToPlot(char: Model)
		local assigned = playerPlots[player.UserId] or assignPlot(player)
		if not assigned then return end
		char:WaitForChild("HumanoidRootPart", 5)
		task.wait(0.12)
		if char.Parent then
			teleportToAssignedPlot(player, assigned)
		end
	end

	player.CharacterAdded:Connect(moveCharacterToPlot)
	if pid and player.Character then
		task.spawn(moveCharacterToPlot, player.Character)
	end

	task.defer(function()
		StageManager.SyncPlayer(player)
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
	dirtyQuestSync[player.UserId] = nil
	releasePlot(player)
	DataManager.UnloadPlayer(player)
end)

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end

print(string.format("[%s Server] Ready (v%s)", Constants.GAME_NAME, Constants.VERSION))
