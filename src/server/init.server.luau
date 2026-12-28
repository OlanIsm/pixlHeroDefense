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
local PlotCoinUpdate = Remotes.Get("PlotCoinUpdate")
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
	local pf = getPlotFolder(id)
	if pf then pf:SetAttribute("OwnerUserId", 0) end
	updatePlotSign(id, "PLOT " .. id)
end

local function handleTeleportArea(player: Player, areaId: string)
	if type(areaId) ~= "string" then return end

	if areaId == "MyPlot" then
		local pid = assignPlot(player) or 1
		local cf = getPlotFacingCFrame(pid)
		if cf and player.Character then
			player.Character:PivotTo(cf)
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

-- ============================================================
-- 3 COLOR-CODED UPGRADE BOARDS HANDLER (RED / GREEN / BLUE)
-- Red: BossLevel, GameSpeed | Green: Luck, RollSlots | Blue: Damage, Coins
-- ============================================================
local UPGRADE_META: { [string]: { Field: string, Label: string, Color: Color3, FormatNext: (number) -> string } } = {
	BossLevel = {
		Field = "BossLevel",
		Label = "Boss Level",
		Color = Color3.fromRGB(255, 96, 102),
		FormatNext = function(n) return "Lv." .. tostring(n) end,
	},
	GameSpeed = {
		Field = "GameSpeedLevel",
		Label = "Game Speed",
		Color = Color3.fromRGB(255, 148, 72),
		FormatNext = function(n) return string.format("%.2gx", 1 + (n - 1) * 0.25) end,
	},
	Luck = {
		Field = "LuckLevel",
		Label = "Luck Boost",
		Color = Color3.fromRGB(92, 246, 118),
		FormatNext = function(n) return "x" .. tostring(n) end,
	},
	RollSlots = {
		Field = "RollSlotsLevel",
		Label = "Roll Slots",
		Color = Color3.fromRGB(72, 244, 178),
		FormatNext = function(n) return tostring(n) .. " Pedestals" end,
	},
	Damage = {
		Field = "DamageLevel",
		Label = "Damage Boost",
		Color = Color3.fromRGB(82, 198, 255),
		FormatNext = function(n) return string.format("+%d%%", (n - 1) * 25) end,
	},
	Coins = {
		Field = "CoinLevel",
		Label = "Coin Boost",
		Color = Color3.fromRGB(255, 224, 72),
		FormatNext = function(n) return "x" .. tostring(n) end,
	},
}

local function handleBuyPlotUpgrade(player: Player, kind: any)
	if type(kind) ~= "string" then return end
	local meta = UPGRADE_META[kind]
	if not meta then return end

	local profile: any = DataManager.Get(player)
	local curLvl = (profile[meta.Field] :: number?) or 1
	local maxLvl = Constants.GetMaxUpgradeLevel(kind)
	if curLvl >= maxLvl then
		ToastMessage:FireClient(player, meta.Label .. " is already MAX!", Color3.fromRGB(255, 212, 72))
		return
	end

	local cost = Constants.GetUpgradeCost(kind, curLvl)
	local currency = Constants.GetUpgradeCurrency(kind)
	if currency == "BossHearts" then
		local hearts = profile.BossHearts or 0
		if hearts < cost then
			ToastMessage:FireClient(player, string.format("Need %s Boss Heart(s) from Boss fights to upgrade %s!", Constants.FormatNumber(cost), meta.Label), Color3.fromRGB(255, 96, 96))
			return
		end
		profile.BossHearts = hearts - cost
	elseif currency == "Gems" then
		if profile.Gems < cost then
			ToastMessage:FireClient(player, string.format("Need %s Gems to upgrade %s!", Constants.FormatNumber(cost), meta.Label), Color3.fromRGB(255, 96, 96))
			return
		end
		profile.Gems -= cost
	else
		if profile.Coins < cost then
			ToastMessage:FireClient(player, string.format("Need %s Coins to upgrade %s!", Constants.FormatNumber(cost), meta.Label), Color3.fromRGB(255, 96, 96))
			return
		end
		profile.Coins -= cost
	end

	local nextLvl = curLvl + 1
	profile[meta.Field] = nextLvl

	DataManager.UpdateLeaderstats(player)
	DataManager.SavePlayer(player)
	StageManager.SyncPlayer(player)
	ToastMessage:FireClient(player, string.format("%s upgraded to %s!", meta.Label, meta.FormatNext(nextLvl)), meta.Color)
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
	local rollSlotsLvl = math.clamp(profile.RollSlotsLevel or 1, 1, Constants.PLOT_ROLL_SLOTS)
	local activeSlots = Constants.ROLL_SLOT_PATTERNS[rollSlotsLvl] or { 5 }

	local totalAnimDur = 1.9 + #activeSlots * 0.16
	plotRollingUntil[pid] = now + totalAnimDur
	local token = (plotRollToken[pid] or 0) + 1
	plotRollToken[pid] = token

	setPlotClaimPromptsEnabled(pid, nil, false)

	local offersBySlot: { [number]: RolledOffer } = {}
	local clientPayload = {}
	for _, slotIndex in ipairs(activeSlots) do
		local unit, lvl = Units.RollHeroWithLevel(profile.LuckLevel or 1)
		local price = Units.GetBuyPrice(unit.Id, lvl)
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
		})
	end
	plotRolledOffers[pid] = offersBySlot

	PlotRollFx:FireAllClients(pid, clientPayload)

	task.delay(totalAnimDur - 0.15, function()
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

	if not table.find(profile.Party, def.Id) and #profile.Party < Constants.MAX_PARTY_SIZE then
		table.insert(profile.Party, def.Id)
	end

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
local function addPlotPendingCoins(plotId: number, amount: number)
	if amount <= 0 then return end
	local newTotal = (plotPendingCoins[plotId] or 0) + math.floor(amount)
	plotPendingCoins[plotId] = newTotal
	PlotCoinUpdate:FireAllClients(plotId, newTotal, math.floor(amount), 0)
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
	StageManager.SyncPlayer(player)

	PlotCoinUpdate:FireAllClients(pid, 0, 0, pending)
	ToastMessage:FireClient(
		player,
		string.format("+%s Coins Collected!", Constants.FormatNumber(pending)),
		Color3.fromRGB(255, 226, 72)
	)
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

-- Periodic enemy-kill / defender coin drops into each active player's CoinCollector (scales with CoinBoost & Party!)
task.spawn(function()
	while true do
		task.wait(2.0)
		for _, player in ipairs(Players:GetPlayers()) do
			local pid = playerPlots[player.UserId]
			if pid then
				local profile = DataManager.Get(player)
				local coinMult = profile.CoinLevel or 1
				local partyBonus = math.max(1, #profile.Party)
				local drop = math.floor((35 + partyBonus * 20) * coinMult)
				addPlotPendingCoins(pid, drop)
			end
		end
	end
end)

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
