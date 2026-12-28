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
local PlotRollFx = Remotes.Get("PlotRollFx")
local PlotSlotClaimed = Remotes.Get("PlotSlotClaimed")
local ToastMessage = Remotes.Get("ToastMessage")

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

type RolledOffer = {
	UnitId: string,
	Level: number,
	Price: number,
	Claimed: boolean,
}

-- Track player -> assigned Plot (Plot_1 .. Plot_6)
local playerPlots: { [number]: number } = {}
local plotRollingUntil: { [number]: number } = {}
local plotRollToken: { [number]: number } = {}
local plotRolledOffers: { [number]: { RolledOffer } } = {}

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

local function setPlotClaimPromptsEnabled(plotId: number, offers: { RolledOffer }?, enabled: boolean)
	for i = 1, Constants.PLOT_ROLL_SLOTS do
		local prompt = getSlotClaimPrompt(plotId, i)
		if prompt then
			if enabled and offers and offers[i] and not offers[i].Claimed then
				local offer = offers[i]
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
	setPlotClaimPromptsEnabled(id, nil, false)
	local pf = getPlotFolder(id)
	if pf then pf:SetAttribute("OwnerUserId", 0) end
	updatePlotSign(id, "PLOT " .. id)
end

-- Fast-travel Areas teleport handler (Sacred Tree Hub, My Plot, Waterfall Sanctuary)
local function handleTeleportArea(player: Player, areaId: string)
	if type(areaId) ~= "string" then return end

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

-- Equip Best Party handler (picks up to 6 strongest owned heroes by Rarity -> Level -> DPS!)
local function handleEquipBest(player: Player)
	local profile = DataManager.Get(player)
	local owned = {}
	for _, unit in ipairs(Units.List) do
		if (profile.OwnedUnits[unit.Id] or 0) > 0 then
			table.insert(owned, unit)
		end
	end
	if #owned == 0 then
		ToastMessage:FireClient(player, "No heroes owned yet — pull the FREE lever and buy heroes!", Color3.fromRGB(255, 175, 72))
		return
	end

	table.sort(owned, function(a, b)
		local ra = Units.RarityRank[a.Rarity] or 1
		local rb = Units.RarityRank[b.Rarity] or 1
		if ra ~= rb then
			return ra > rb
		end
		local la = profile.UnitLevels[a.Id] or 1
		local lb = profile.UnitLevels[b.Id] or 1
		if la ~= lb then
			return la > lb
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

-- ============================================================
-- ON-PLOT 6-PEDESTAL LEVER ROLL (100% FREE TO ROLL; PAY COINS TO BUY HEROES!)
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
	plotRollingUntil[pid] = now + 3.1
	local token = (plotRollToken[pid] or 0) + 1
	plotRollToken[pid] = token

	-- Disable previous claim prompts while spinning
	setPlotClaimPromptsEnabled(pid, nil, false)

	-- Roll 6 free hero offers (each has Rarity + Level + Price scaled by Rarity & Level!)
	local offers: { RolledOffer } = {}
	local clientPayload = {}
	for i = 1, Constants.PLOT_ROLL_SLOTS do
		local unit, lvl = Units.RollHeroWithLevel(profile.LuckLevel or 1)
		local price = Units.GetBuyPrice(unit.Id, lvl)
		offers[i] = {
			UnitId = unit.Id,
			Level = lvl,
			Price = price,
			Claimed = false,
		}
		clientPayload[i] = {
			UnitId = unit.Id,
			Level = lvl,
			Price = price,
		}
	end
	plotRolledOffers[pid] = offers

	-- Broadcast lever pull + black silhouette roulette + staggered reveal to everyone!
	PlotRollFx:FireAllClients(pid, clientPayload)

	-- Enable claim prompts on all 6 pedestals right as the reveal completes
	task.delay(2.85, function()
		if plotRollToken[pid] == token and player.Parent then
			setPlotClaimPromptsEnabled(pid, offers, true)
		end
	end)
end

-- Claim / Buy an individual revealed hero from pedestal 1..6!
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
		ToastMessage:FireClient(
			player,
			string.format("Need %s Coins to buy %s (Lv.%d)!", Constants.FormatNumber(offer.Price), def.Name, offer.Level),
			Color3.fromRGB(255, 96, 96)
		)
		return
	end

	profile.Coins -= offer.Price
	offer.Claimed = true

	local isNewIndex = not profile.DiscoveredUnits[def.Id]
	profile.OwnedUnits[def.Id] = (profile.OwnedUnits[def.Id] or 0) + 1
	profile.UnitLevels[def.Id] = math.max(profile.UnitLevels[def.Id] or 0, offer.Level)
	profile.DiscoveredUnits[def.Id] = true

	-- Auto-equip into empty party slot if not already equipped
	if not table.find(profile.Party, def.Id) and #profile.Party < Constants.MAX_PARTY_SIZE then
		table.insert(profile.Party, def.Id)
	end

	-- Disable that pedestal's prompt & notify all clients!
	local prompt = getSlotClaimPrompt(pid, slotIndex)
	if prompt then prompt.Enabled = false end

	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	PlotSlotClaimed:FireAllClients(pid, slotIndex, def.Id)

	local suffix = if isNewIndex then " [NEW INDEX!]" else ""
	ToastMessage:FireClient(
		player,
		string.format("Bought %s Lv.%d (-%s Coins)%s", def.Name, offer.Level, Constants.FormatNumber(offer.Price), suffix),
		Units.RarityColors[def.Rarity] or Color3.fromRGB(92, 246, 118)
	)
end

-- Bind all 6 PlotRollMachine Pull Levers AND all 6x6 Pedestal Claim Prompts/Clicks!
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

-- Central Action Router
RequestAction.OnServerEvent:Connect(function(player: Player, action: string, arg1: any, arg2: any)
	if action == "PullPlotLever" then
		handlePullPlotLever(player, if type(arg1) == "number" then arg1 else nil)
	elseif action == "ClaimPlotHero" then
		if type(arg1) == "number" and type(arg2) == "number" then
			handleClaimPlotHero(player, arg1, arg2)
		end
	elseif action == "ToggleParty" then
		handleToggleParty(player, arg1)
	elseif action == "EquipBest" then
		handleEquipBest(player)
	elseif action == "BuyPlotUpgrade" then
		handleBuyPlotUpgrade(player, arg1)
	elseif action == "TeleportArea" then
		handleTeleportArea(player, arg1)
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
