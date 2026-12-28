--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script:WaitForChild("DataManager"))
local StageManager = require(script:WaitForChild("StageManager"))

local RequestAction = Remotes.Get("RequestAction")
local GachaResult = Remotes.Get("GachaResult")
local PlotRollFx = Remotes.Get("PlotRollFx")
local ToastMessage = Remotes.Get("ToastMessage")

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

-- Connect Play Portal ProximityPrompt (on PlayIsland)
local function bindPlayPrompt()
	local playPrompt = LobbyIsland:FindFirstChild("PlayPrompt", true)
	if playPrompt and playPrompt:IsA("ProximityPrompt") then
		playPrompt.Triggered:Connect(function(player)
			StageManager.EnterStage(player)
		end)
	end
end
bindPlayPrompt()

-- Track player -> assigned Plot (Plot_1 .. Plot_6)
local playerPlots: { [number]: number } = {}
local plotRollingUntil: { [number]: number } = {}

local function getPlotFolder(plotId: number): Folder?
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	return if plots then plots:FindFirstChild("Plot_" .. tostring(plotId)) :: Folder? else nil
end

local function updatePlotSign(plotId: number, title: string, _subtitle: string)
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

local function teleportToAssignedPlot(player: Player, plotId: number)
	local pf = getPlotFolder(plotId)
	local sp = if pf then pf:FindFirstChild("PlotSpawn") else nil
	if sp and sp:IsA("SpawnLocation") then
		player.RespawnLocation = sp
	end
	if sp and sp:IsA("BasePart") and player.Character then
		player.Character:PivotTo(sp.CFrame + Vector3.new(0, 3.8, 0))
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
			updatePlotSign(id, player.DisplayName .. "'s Plot", "Plot " .. id .. " • Your TD Base")
			return id
		end
	end
	return nil
end

local function releasePlot(player: Player)
	local id = playerPlots[player.UserId]
	if not id then return end
	playerPlots[player.UserId] = nil
	local pf = getPlotFolder(id)
	if pf then pf:SetAttribute("OwnerUserId", 0) end
	updatePlotSign(id, "PLOT " .. id, "Open Player Plot (TD + Roll + Upgrades)")
end

-- Fast-travel Areas teleport handler (Sacred Tree Hub, Gacha Island, My Plot, Stage 1)
local function handleTeleportArea(player: Player, areaId: string)
	if type(areaId) ~= "string" then return end
	if areaId == "Stage1" then
		StageManager.EnterStage(player)
		return
	end

	if areaId == "MyPlot" then
		local pid = assignPlot(player) or 1
		local pf = getPlotFolder(pid)
		local sp = if pf then pf:FindFirstChild("PlotSpawn") else nil
		if sp and sp:IsA("BasePart") and player.Character then
			player.Character:PivotTo(sp.CFrame + Vector3.new(0, 4, 0))
			ToastMessage:FireClient(player, "Teleported to Your Plot (Plot " .. pid .. ")!", Color3.fromRGB(118, 232, 255))
		end
		return
	end

	local targetPartName: string? = nil
	local label = "Sacred Tree Hub"
	if areaId == "MainLobby" then
		targetPartName = "LobbyHubAnchor"
		label = "Sacred Tree Hub"
	elseif areaId == "Waterfall" then
		targetPartName = "WaterfallAnchor"
		label = "Waterfall Sanctuary"
	end

	if not targetPartName then return end
	local part = LobbyIsland:FindFirstChild(targetPartName, true)
	if part and part:IsA("BasePart") and player.Character then
		player.Character:PivotTo(part.CFrame + Vector3.new(0, 4, 0))
		ToastMessage:FireClient(player, "Teleported to " .. label .. "!", Color3.fromRGB(118, 232, 255))
	end
end

-- Gacha handler
local function handleRollGacha(player: Player, count: number)
	local isMulti = count == Constants.GACHA_MULTI_COUNT
	local pullCount = if isMulti then Constants.GACHA_MULTI_COUNT else 1
	local cost = if isMulti then Constants.GACHA_MULTI_COST else Constants.GACHA_SINGLE_COST

	local profile = DataManager.Get(player)
	if profile.Gems < cost then
		ToastMessage:FireClient(player, string.format("Need %d Gems to roll!", cost), Color3.fromRGB(255, 96, 96))
		return
	end

	profile.Gems -= cost
	local results = {}
	for _ = 1, pullCount do
		local unit = Units.RollGacha(profile.LuckLevel or 1)
		local isNew = profile.OwnedUnits[unit.Id] == nil
		profile.OwnedUnits[unit.Id] = (profile.OwnedUnits[unit.Id] or 0) + 1
		if isNew and #profile.Party < Constants.MAX_PARTY_SIZE then
			table.insert(profile.Party, unit.Id)
		end
		table.insert(results, {
			UnitId = unit.Id,
			IsNew = isNew,
		})
	end

	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	GachaResult:FireClient(player, results)
	StageManager.SyncPlayer(player)
end

-- Party toggle handler
local function handleToggleParty(player: Player, unitId: string)
	if type(unitId) ~= "string" or not Units.ById[unitId] then
		return
	end
	local profile = DataManager.Get(player)
	if not profile.OwnedUnits[unitId] then
		return
	end

	local existingIdx = table.find(profile.Party, unitId)
	if existingIdx then
		if #profile.Party <= 1 then
			ToastMessage:FireClient(player, "Party must have at least 1 hero!", Color3.fromRGB(255, 175, 72))
			return
		end
		table.remove(profile.Party, existingIdx)
	else
		if #profile.Party >= Constants.MAX_PARTY_SIZE then
			ToastMessage:FireClient(player, string.format("Party full (max %d heroes)!", Constants.MAX_PARTY_SIZE), Color3.fromRGB(255, 175, 72))
			return
		end
		table.insert(profile.Party, unitId)
	end

	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
end

-- Equip Best Party handler (picks up to MAX_PARTY_SIZE strongest owned heroes by rarity & DPS!)
local RARITY_RANK: { [string]: number } = {
	Common = 1,
	Rare = 2,
	Epic = 3,
	Legendary = 4,
}

local function handleEquipBest(player: Player)
	local profile = DataManager.Get(player)
	local owned = {}
	for _, unit in ipairs(Units.List) do
		if (profile.OwnedUnits[unit.Id] or 0) > 0 then
			table.insert(owned, unit)
		end
	end
	if #owned == 0 then
		ToastMessage:FireClient(player, "No heroes owned yet — roll some heroes first!", Color3.fromRGB(255, 175, 72))
		return
	end

	table.sort(owned, function(a, b)
		local ra = RARITY_RANK[a.Rarity] or 1
		local rb = RARITY_RANK[b.Rarity] or 1
		if ra ~= rb then
			return ra > rb
		end
		local dpsA = a.Damage / math.max(a.Cooldown, 0.1)
		local dpsB = b.Damage / math.max(b.Cooldown, 0.1)
		return dpsA > dpsB
	end)

	local newParty = {}
	for i = 1, math.min(#owned, Constants.MAX_PARTY_SIZE) do
		table.insert(newParty, owned[i].Id)
	end
	profile.Party = newParty
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("Equipped Best Party (%d/%d)!", #newParty, Constants.MAX_PARTY_SIZE), Color3.fromRGB(92, 246, 118))
end

-- Plot Upgrade Board handler (Luck Multiplier & Coin Multiplier!)
local function handleBuyPlotUpgrade(player: Player, kind: any)
	if kind ~= "Luck" and kind ~= "Coins" then return end
	local profile = DataManager.Get(player)
	local curLvl = if kind == "Luck" then (profile.LuckLevel or 1) else (profile.CoinLevel or 1)
	if curLvl >= Constants.UPGRADE_MAX_LEVEL then
		ToastMessage:FireClient(player, kind .. " Upgrade is already MAX!", Color3.fromRGB(255, 212, 72))
		return
	end
	local cost = Constants.GetUpgradeCost(kind, curLvl)
	if profile.Coins < cost then
		ToastMessage:FireClient(player, string.format("Need %s Coins to upgrade %s!", Constants.FormatNumber(cost), kind), Color3.fromRGB(255, 96, 96))
		return
	end
	profile.Coins -= cost
	if kind == "Luck" then
		profile.LuckLevel = curLvl + 1
	else
		profile.CoinLevel = curLvl + 1
	end
	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	local col = if kind == "Luck" then Color3.fromRGB(92, 246, 118) else Color3.fromRGB(255, 224, 72)
	ToastMessage:FireClient(player, string.format("%s upgraded to x%d!", kind, curLvl + 1), col)
end

-- On-Plot 6-Pedestal Lever Hero Roll handler!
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
	local cost = Constants.PLOT_ROLL_COST
	if profile.Coins < cost then
		ToastMessage:FireClient(player, string.format("Need %s Coins to pull the lever!", Constants.FormatNumber(cost)), Color3.fromRGB(255, 96, 96))
		return
	end

	plotRollingUntil[pid] = now + 3.4
	profile.Coins -= cost

	local results = {}
	local newCount = 0
	local bestRarity = "Common"
	local bestRank = 0
	for _ = 1, Constants.PLOT_ROLL_SLOTS do
		local unit = Units.RollGacha(profile.LuckLevel or 1)
		local isNew = profile.OwnedUnits[unit.Id] == nil
		profile.OwnedUnits[unit.Id] = (profile.OwnedUnits[unit.Id] or 0) + 1
		if isNew then
			newCount += 1
			if #profile.Party < Constants.MAX_PARTY_SIZE then
				table.insert(profile.Party, unit.Id)
			end
		end
		local rank = RARITY_RANK[unit.Rarity] or 1
		if rank > bestRank then
			bestRank = rank
			bestRarity = unit.Rarity
		end
		table.insert(results, {
			UnitId = unit.Id,
			IsNew = isNew,
		})
	end

	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)

	-- Broadcast lever pull + black silhouette roulette + staggered reveal to everyone!
	PlotRollFx:FireAllClients(pid, results)

	-- Celebratory toast right as the final 6th pedestal finishes revealing
	task.delay(3.0, function()
		if not player.Parent then return end
		if bestRarity == "Legendary" then
			ToastMessage:FireClient(player, "LEGENDARY HERO PULLED!", Color3.fromRGB(255, 224, 62))
		elseif bestRarity == "Epic" then
			ToastMessage:FireClient(player, "EPIC HERO PULLED!", Color3.fromRGB(214, 118, 255))
		elseif newCount > 0 then
			ToastMessage:FireClient(player, string.format("Unlocked %d new hero(es)!", newCount), Color3.fromRGB(92, 246, 118))
		end
	end)
end

-- Bind all 6 PlotRollMachine Pull Levers (both ProximityPrompt 'E' and ClickDetector!)
local function bindPlotRollLevers()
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
		end
	end
end
bindPlotRollLevers()

-- Central Action Router
RequestAction.OnServerEvent:Connect(function(player: Player, action: string, arg1: any)
	if action == "RollGacha" then
		handleRollGacha(player, if type(arg1) == "number" then arg1 else 1)
	elseif action == "PullPlotLever" then
		handlePullPlotLever(player, if type(arg1) == "number" then arg1 else nil)
	elseif action == "ToggleParty" then
		handleToggleParty(player, arg1)
	elseif action == "EquipBest" then
		handleEquipBest(player)
	elseif action == "BuyPlotUpgrade" then
		handleBuyPlotUpgrade(player, arg1)
	elseif action == "TeleportArea" then
		handleTeleportArea(player, arg1)
	elseif action == "EnterStage" then
		StageManager.EnterStage(player)
	elseif action == "LeaveStage" then
		StageManager.LeaveStage(player)
	elseif action == "ReplayStage" then
		StageManager.ResetMatch()
	elseif action == "StartWave" then
		StageManager.StartNextWave(player)
	elseif action == "SummonOnPad" then
		StageManager.SummonOnPad(player, arg1)
	elseif action == "UpgradeTower" then
		StageManager.UpgradeTower(player, arg1)
	elseif action == "SellTower" then
		StageManager.SellTower(player, arg1)
	elseif action == "ToggleSpeed" then
		StageManager.ToggleSpeed(player)
	elseif action == "ToggleAutoWave" then
		StageManager.ToggleAutoWave(player)
	end
end)

local function onPlayerAdded(player: Player)
	DataManager.LoadPlayer(player)
	local pid = assignPlot(player)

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
	releasePlot(player)
	DataManager.UnloadPlayer(player)
end)

for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

print(string.format("[%s Server] Ready (v%s)", Constants.GAME_NAME, Constants.VERSION))
