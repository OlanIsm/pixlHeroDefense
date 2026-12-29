--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Leaders = require(Shared:WaitForChild("Leaders"))
local RewardsConfig = require(Shared:WaitForChild("RewardsConfig"))
local Units = require(Shared:WaitForChild("Units"))

export type OwnedLeaderEntry = {
	Level: number,
	Count: number,
}

export type UnitInstance = {
	InstanceId: string,
	UnitId: string,
	Level: number,
}

export type PlacedUnitEntry = {
	Id: string,
	UnitId: string,
	Level: number,
	PlateIndex: number?,
	LocalPos: { number },
	Yaw: number,
}

export type PlayerProfile = {
	Gems: number,
	Coins: number,
	BossHearts: number,
	Wins: number,
	Has2xSpeedPass: boolean,
	-- Weapon (Hotbar Slot 1)
	WeaponId: string,
	OwnedWeapons: { [string]: boolean },
	-- Purple Board (Battle)
	BossLevel: number,
	GameSpeedLevel: number,
	-- Green Board (Roll / Gacha)
	LuckLevel: number,
	RollSlotsLevel: number,
	-- Tall Blue Center Board (Stage Boost)
	DamageLevel: number,
	CoinLevel: number,
	BaseHpLevel: number,
	OwnedUnits: { [string]: number },
	UnitLevels: { [string]: number },
	DiscoveredUnits: { [string]: boolean },
	InventoryUnits: { UnitInstance }, -- Units in Backpack / Hotbar (NOT deployed in battle!)
	HotbarIds: { string },            -- Up to 5 InstanceIds pinned to Hotbar Slots 2..6
	Party: { string },                -- Legacy mirror of Hotbar UnitIds
	PlacedUnits: { PlacedUnitEntry }, -- Deployed Troops currently ON BATTLE!
	TutorialCompleted: boolean,
	-- Offline Earnings & 4-Tab Rewards Persistence
	LastLogoutTime: number,
	LoginStreakDay: number,
	LastLoginClaimUtcDay: number,
	PlaytimeUtcDay: number,
	PlaytimeSeconds: number,
	ClaimedPlaytime: { [string]: boolean },
	DailyQuestUtcDay: number,
	DailyProgress: { [string]: number },
	ClaimedDailyQuests: { [string]: boolean },
	WeeklyQuestUtcWeek: number,
	WeeklyProgress: { [string]: number },
	ClaimedWeeklyQuests: { [string]: boolean },
	-- Huge Podium Leaders (Upgrade-only Buffers, No Traits!)
	OwnedLeaders: { [string]: OwnedLeaderEntry },
	EquippedLeaderId: string?,
}

export type OfflineEarningsOffer = {
	Coins: number,
	ElapsedSeconds: number,
}

local DataManager = {}
local profiles: { [number]: PlayerProfile } = {}
local pendingOffline: { [number]: OfflineEarningsOffer } = {}

local dataStore: GlobalDataStore? = nil
do
	local ok, store = pcall(function()
		return DataStoreService:GetDataStore("RollHeroesDefense_v1")
	end)
	if ok then
		dataStore = store
	end
end

local function createDefaultProfile(): PlayerProfile
	local owned: { [string]: number } = {}
	local levels: { [string]: number } = {}
	local discovered: { [string]: boolean } = {}
	local party: { string } = {}
	for _, unitId in ipairs(Constants.STARTER_UNITS) do
		owned[unitId] = 1
		levels[unitId] = 1
		discovered[unitId] = true
		table.insert(party, unitId)
	end
	return {
		Gems = Constants.STARTING_GEMS,
		Coins = Constants.STARTING_LOBBY_COINS,
		BossHearts = Constants.STARTING_BOSS_HEARTS,
		Wins = 0,
		Has2xSpeedPass = false,
		WeaponId = Constants.STARTER_WEAPON,
		OwnedWeapons = { [Constants.STARTER_WEAPON] = true },
		BossLevel = 1,
		GameSpeedLevel = 1,
		LuckLevel = 1,
		RollSlotsLevel = 1, -- Starts at 1 pedestal per roll; upgrades up to 6!
		DamageLevel = 1,
		CoinLevel = 1,
		BaseHpLevel = 1,
		OwnedUnits = owned,
		UnitLevels = levels,
		DiscoveredUnits = discovered,
		InventoryUnits = {},
		HotbarIds = {},
		Party = party,
		PlacedUnits = {},
		TutorialCompleted = false,
		LastLogoutTime = 0,
		LoginStreakDay = 0,
		LastLoginClaimUtcDay = 0,
		PlaytimeUtcDay = RewardsConfig.GetUtcDay(),
		PlaytimeSeconds = 0,
		ClaimedPlaytime = {},
		DailyQuestUtcDay = RewardsConfig.GetUtcDay(),
		DailyProgress = {},
		ClaimedDailyQuests = {},
		WeeklyQuestUtcWeek = RewardsConfig.GetUtcWeek(),
		WeeklyProgress = {},
		ClaimedWeeklyQuests = {},
		OwnedLeaders = {},
		EquippedLeaderId = nil,
	}
end

local function clampLevel(val: any, kind: string): number
	local maxL = Constants.GetMaxUpgradeLevel(kind)
	if type(val) == "number" then
		return math.clamp(math.floor(val), 1, maxL)
	end
	return 1
end

local function sanitizeProfile(raw: any): PlayerProfile
	local def = createDefaultProfile()
	if type(raw) ~= "table" then
		return def
	end

	local profile: PlayerProfile = {
		Gems = if type(raw.Gems) == "number" then math.max(0, math.floor(raw.Gems)) else def.Gems,
		Coins = if type(raw.Coins) == "number" then math.max(0, math.floor(raw.Coins)) else def.Coins,
		BossHearts = if type(raw.BossHearts) == "number" then math.max(0, math.floor(raw.BossHearts)) else def.BossHearts,
		Wins = if type(raw.Wins) == "number" then math.max(0, math.floor(raw.Wins)) else 0,
		Has2xSpeedPass = raw.Has2xSpeedPass == true,
		WeaponId = if type(raw.WeaponId) == "string" and Constants.WEAPONS[raw.WeaponId] then raw.WeaponId else Constants.STARTER_WEAPON,
		OwnedWeapons = { [Constants.STARTER_WEAPON] = true },
		BossLevel = clampLevel(raw.BossLevel, "BossLevel"),
		GameSpeedLevel = clampLevel(raw.GameSpeedLevel, "GameSpeed"),
		LuckLevel = clampLevel(raw.LuckLevel, "Luck"),
		RollSlotsLevel = clampLevel(raw.RollSlotsLevel, "RollSlots"),
		DamageLevel = clampLevel(raw.DamageLevel, "Damage"),
		CoinLevel = clampLevel(raw.CoinLevel, "Coins"),
		BaseHpLevel = clampLevel(raw.BaseHpLevel, "BaseHp"),
		OwnedUnits = {},
		UnitLevels = {},
		DiscoveredUnits = {},
		InventoryUnits = {},
		HotbarIds = {},
		Party = {},
		PlacedUnits = {},
		TutorialCompleted = raw.TutorialCompleted == true,
		LastLogoutTime = if type(raw.LastLogoutTime) == "number" then math.max(0, math.floor(raw.LastLogoutTime)) else 0,
		LoginStreakDay = if type(raw.LoginStreakDay) == "number" then math.clamp(math.floor(raw.LoginStreakDay), 0, 7) else 0,
		LastLoginClaimUtcDay = if type(raw.LastLoginClaimUtcDay) == "number" then math.max(0, math.floor(raw.LastLoginClaimUtcDay)) else 0,
		PlaytimeUtcDay = if type(raw.PlaytimeUtcDay) == "number" then math.max(0, math.floor(raw.PlaytimeUtcDay)) else def.PlaytimeUtcDay,
		PlaytimeSeconds = if type(raw.PlaytimeSeconds) == "number" then math.max(0, math.floor(raw.PlaytimeSeconds)) else 0,
		ClaimedPlaytime = {},
		DailyQuestUtcDay = if type(raw.DailyQuestUtcDay) == "number" then math.max(0, math.floor(raw.DailyQuestUtcDay)) else def.DailyQuestUtcDay,
		DailyProgress = {},
		ClaimedDailyQuests = {},
		WeeklyQuestUtcWeek = if type(raw.WeeklyQuestUtcWeek) == "number" then math.max(0, math.floor(raw.WeeklyQuestUtcWeek)) else def.WeeklyQuestUtcWeek,
		WeeklyProgress = {},
		ClaimedWeeklyQuests = {},
		OwnedLeaders = {},
		EquippedLeaderId = nil,
	}

	if type(raw.OwnedLeaders) == "table" then
		for lId, entry in pairs(raw.OwnedLeaders) do
			if type(lId) == "string" and Leaders.ById[lId] and type(entry) == "table" then
				profile.OwnedLeaders[lId] = {
					Level = if type(entry.Level) == "number" then math.clamp(math.floor(entry.Level), 1, Leaders.MAX_LEVEL) else 1,
					Count = if type(entry.Count) == "number" then math.max(1, math.floor(entry.Count)) else 1,
				}
			end
		end
	end
	if type(raw.EquippedLeaderId) == "string" and profile.OwnedLeaders[raw.EquippedLeaderId] then
		profile.EquippedLeaderId = raw.EquippedLeaderId
	end

	if type(raw.ClaimedPlaytime) == "table" then
		for k, v in pairs(raw.ClaimedPlaytime) do
			if type(k) == "string" and v == true then
				profile.ClaimedPlaytime[k] = true
			end
		end
	end
	if type(raw.DailyProgress) == "table" then
		for k, v in pairs(raw.DailyProgress) do
			if type(k) == "string" and type(v) == "number" and v > 0 then
				profile.DailyProgress[k] = math.floor(v)
			end
		end
	end
	if type(raw.ClaimedDailyQuests) == "table" then
		for k, v in pairs(raw.ClaimedDailyQuests) do
			if type(k) == "string" and v == true then
				profile.ClaimedDailyQuests[k] = true
			end
		end
	end
	if type(raw.WeeklyProgress) == "table" then
		for k, v in pairs(raw.WeeklyProgress) do
			if type(k) == "string" and type(v) == "number" and v > 0 then
				profile.WeeklyProgress[k] = math.floor(v)
			end
		end
	end
	if type(raw.ClaimedWeeklyQuests) == "table" then
		for k, v in pairs(raw.ClaimedWeeklyQuests) do
			if type(k) == "string" and v == true then
				profile.ClaimedWeeklyQuests[k] = true
			end
		end
	end

	if type(raw.OwnedWeapons) == "table" then
		for wId, flag in pairs(raw.OwnedWeapons) do
			if Constants.WEAPONS[wId] and flag == true then
				profile.OwnedWeapons[wId] = true
			end
		end
	end

	if type(raw.OwnedUnits) == "table" then
		for unitId, count in pairs(raw.OwnedUnits) do
			if Units.ById[unitId] and type(count) == "number" and count > 0 then
				profile.OwnedUnits[unitId] = math.floor(count)
				profile.DiscoveredUnits[unitId] = true
				profile.UnitLevels[unitId] = 1
			end
		end
	end

	if type(raw.UnitLevels) == "table" then
		for unitId, lvl in pairs(raw.UnitLevels) do
			if Units.ById[unitId] and type(lvl) == "number" and lvl >= 1 then
				profile.UnitLevels[unitId] = math.floor(lvl)
			end
		end
	end

	if type(raw.DiscoveredUnits) == "table" then
		for unitId, flag in pairs(raw.DiscoveredUnits) do
			if Units.ById[unitId] and flag == true then
				profile.DiscoveredUnits[unitId] = true
			end
		end
	end

	if type(raw.Party) == "table" then
		local seen: { [string]: boolean } = {}
		for _, unitId in ipairs(raw.Party) do
			if type(unitId) == "string" and profile.OwnedUnits[unitId] and not seen[unitId] then
				seen[unitId] = true
				table.insert(profile.Party, unitId)
				if #profile.Party >= Constants.MAX_EQUIPPED_UNITS then
					break
				end
			end
		end
	end

	if type(raw.PlacedUnits) == "table" then
		for _, entry in ipairs(raw.PlacedUnits) do
			if type(entry) == "table" and type(entry.UnitId) == "string" and Units.ById[entry.UnitId] and type(entry.LocalPos) == "table" and #entry.LocalPos == 3 then
				table.insert(profile.PlacedUnits, {
					Id = if type(entry.Id) == "string" then entry.Id else ("u_" .. tostring(#profile.PlacedUnits + 1)),
					UnitId = entry.UnitId,
					Level = if type(entry.Level) == "number" then math.max(1, math.floor(entry.Level)) else 1,
					PlateIndex = if type(entry.PlateIndex) == "number" then math.floor(entry.PlateIndex) else nil,
					LocalPos = { entry.LocalPos[1], entry.LocalPos[2], entry.LocalPos[3] },
					Yaw = if type(entry.Yaw) == "number" then entry.Yaw else 0,
				})
				if #profile.PlacedUnits >= Constants.MAX_PLACED_UNITS then
					break
				end
			end
		end
	end

	-- True 1-to-1 InventoryUnits (with clean migration from older OwnedUnits saves!)
	local invById: { [string]: boolean } = {}
	if type(raw.InventoryUnits) == "table" then
		for _, inst in ipairs(raw.InventoryUnits) do
			if type(inst) == "table" and type(inst.InstanceId) == "string" and type(inst.UnitId) == "string" and Units.ById[inst.UnitId] and not invById[inst.InstanceId] then
				invById[inst.InstanceId] = true
				table.insert(profile.InventoryUnits, {
					InstanceId = inst.InstanceId,
					UnitId = inst.UnitId,
					Level = if type(inst.Level) == "number" then math.max(1, math.floor(inst.Level)) else 1,
				})
			end
		end
	else
		-- Migrate legacy OwnedUnits (minus already placed counts) into 1-to-1 InventoryUnits
		local placedCounts: { [string]: number } = {}
		for _, p in ipairs(profile.PlacedUnits) do
			placedCounts[p.UnitId] = (placedCounts[p.UnitId] or 0) + 1
		end
		local seq = 0
		for unitId, count in pairs(profile.OwnedUnits) do
			local remaining = math.max(0, count - (placedCounts[unitId] or 0))
			local lvl = profile.UnitLevels[unitId] or 1
			for _ = 1, remaining do
				seq += 1
				local id = string.format("M_%s_%d", unitId, seq)
				invById[id] = true
				table.insert(profile.InventoryUnits, {
					InstanceId = id,
					UnitId = unitId,
					Level = lvl,
				})
			end
		end
	end

	if type(raw.HotbarIds) == "table" then
		local seenHb: { [string]: boolean } = {}
		for _, iid in ipairs(raw.HotbarIds) do
			if type(iid) == "string" and invById[iid] and not seenHb[iid] then
				seenHb[iid] = true
				table.insert(profile.HotbarIds, iid)
				if #profile.HotbarIds >= Constants.MAX_EQUIPPED_UNITS then break end
			end
		end
	else
		-- Auto-fill hotbar slots 2..6 with first available InventoryUnits
		for _, inst in ipairs(profile.InventoryUnits) do
			table.insert(profile.HotbarIds, inst.InstanceId)
			if #profile.HotbarIds >= Constants.MAX_EQUIPPED_UNITS then break end
		end
	end

	return profile
end

function DataManager.RefreshRewardWindows(profile: PlayerProfile, unixNow: number?): boolean
	local now = unixNow or os.time()
	local today = RewardsConfig.GetUtcDay(now)
	local thisWeek = RewardsConfig.GetUtcWeek(now)
	local changed = false

	-- Reset Daily Playtime when UTC day rolls over
	if profile.PlaytimeUtcDay ~= today then
		profile.PlaytimeUtcDay = today
		profile.PlaytimeSeconds = 0
		table.clear(profile.ClaimedPlaytime)
		changed = true
	end

	-- Reset Daily Quests when UTC day rolls over
	if profile.DailyQuestUtcDay ~= today then
		profile.DailyQuestUtcDay = today
		table.clear(profile.DailyProgress)
		table.clear(profile.ClaimedDailyQuests)
		changed = true
	end

	-- Reset Weekly Quests when UTC week rolls over
	if profile.WeeklyQuestUtcWeek ~= thisWeek then
		profile.WeeklyQuestUtcWeek = thisWeek
		table.clear(profile.WeeklyProgress)
		table.clear(profile.ClaimedWeeklyQuests)
		changed = true
	end

	-- Reset 7-Day Login Streak if player missed a full day OR finished Day 7 on a prior day
	if profile.LastLoginClaimUtcDay > 0 then
		local gap = today - profile.LastLoginClaimUtcDay
		if gap > 1 or (profile.LoginStreakDay >= 7 and gap >= 1) then
			profile.LoginStreakDay = 0
			changed = true
		end
	end

	return changed
end

function DataManager.SetPendingOfflineEarnings(player: Player, coins: number, elapsedSeconds: number)
	if coins > 0 then
		pendingOffline[player.UserId] = {
			Coins = math.floor(coins),
			ElapsedSeconds = math.floor(elapsedSeconds),
		}
	else
		pendingOffline[player.UserId] = nil
	end
end

function DataManager.GetPendingOfflineEarnings(player: Player): OfflineEarningsOffer?
	return pendingOffline[player.UserId]
end

function DataManager.ClearPendingOfflineEarnings(player: Player)
	pendingOffline[player.UserId] = nil
end

function DataManager.UpdateLeaderstats(player: Player)
	local profile = profiles[player.UserId]
	if not profile then
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player

		local gemsVal = Instance.new("IntValue")
		gemsVal.Name = "Gems"
		gemsVal.Parent = ls

		local coinsVal = Instance.new("IntValue")
		coinsVal.Name = "Coins"
		coinsVal.Parent = ls
	end

	local gemsObj = ls:FindFirstChild("Gems")
	if gemsObj and gemsObj:IsA("IntValue") then
		gemsObj.Value = profile.Gems
	end
	local coinsObj = ls:FindFirstChild("Coins")
	if coinsObj and coinsObj:IsA("IntValue") then
		coinsObj.Value = profile.Coins
	end
end

function DataManager.LoadPlayer(player: Player): PlayerProfile
	local loaded: any = nil
	if dataStore then
		local key = "User_" .. tostring(player.UserId)
		local ok, result = pcall(function()
			return dataStore:GetAsync(key)
		end)
		if ok and result then
			loaded = result
		end
	end

	local profile = sanitizeProfile(loaded)
	DataManager.RefreshRewardWindows(profile)
	profiles[player.UserId] = profile
	DataManager.UpdateLeaderstats(player)
	return profile
end

function DataManager.Get(player: Player): PlayerProfile
	local existing = profiles[player.UserId]
	if existing then
		return existing
	end
	return DataManager.LoadPlayer(player)
end

-- ============================================================
-- ASYNC WRITE-BACK CACHE (Zero gameplay lag + zero 6-second DataStore throttling!)
-- ============================================================
local SAVE_MIN_INTERVAL = 8 -- Safely above Roblox's 6s per-key DataStore write limit
local dirtyUsers: { [number]: boolean } = {}
local savingUsers: { [number]: boolean } = {}
local lastSavedAt: { [number]: number } = {}

local function flushUserToDataStore(userId: number): boolean
	local profile = profiles[userId]
	if not profile then
		dirtyUsers[userId] = nil
		return true
	end
	profile.LastLogoutTime = os.time()
	if not dataStore then
		dirtyUsers[userId] = nil
		lastSavedAt[userId] = os.clock()
		return true
	end

	-- Wait briefly if an earlier async write for this same key is mid-flight
	local waitStart = os.clock()
	while savingUsers[userId] and (os.clock() - waitStart) < 6 do
		task.wait(0.05)
	end

	savingUsers[userId] = true
	dirtyUsers[userId] = nil
	local key = "User_" .. tostring(userId)
	local ok, err = pcall(function()
		dataStore:SetAsync(key, profile, { userId })
	end)
	savingUsers[userId] = nil

	if ok then
		lastSavedAt[userId] = os.clock()
		return true
	else
		warn("[DataManager] Async save retry scheduled for", userId, err)
		dirtyUsers[userId] = true
		return false
	end
end

-- Non-blocking instant mark-dirty (returns in <0.01ms so Claim / Upgrade / Buy NEVER stall!)
function DataManager.SavePlayer(player: Player)
	local userId = player.UserId
	local profile = profiles[userId]
	if not profile then
		return
	end
	profile.LastLogoutTime = os.time()
	dirtyUsers[userId] = true
end

-- Immediate blocking save ONLY for critical paths (PlayerRemoving, BindToClose, Robux ProcessReceipt!)
function DataManager.SavePlayerNow(player: Player): boolean
	return flushUserToDataStore(player.UserId)
end

-- Background async saver loop: batches rapid clicks cleanly without hitting Roblox's 6s write cooldown!
task.spawn(function()
	while true do
		task.wait(2)
		local now = os.clock()
		for userId in pairs(dirtyUsers) do
			if not savingUsers[userId] then
				local elapsed = now - (lastSavedAt[userId] or 0)
				if elapsed >= SAVE_MIN_INTERVAL then
					task.spawn(flushUserToDataStore, userId)
				end
			end
		end
	end
end)

function DataManager.UnloadPlayer(player: Player)
	local userId = player.UserId
	flushUserToDataStore(userId)
	profiles[userId] = nil
	pendingOffline[userId] = nil
	dirtyUsers[userId] = nil
	lastSavedAt[userId] = nil
end

game:BindToClose(function()
	local activePlayers = Players:GetPlayers()
	local remaining = #activePlayers
	if remaining == 0 then return end
	for _, player in ipairs(activePlayers) do
		task.spawn(function()
			flushUserToDataStore(player.UserId)
			remaining -= 1
		end)
	end
	local deadline = os.clock() + 25
	while remaining > 0 and os.clock() < deadline do
		task.wait(0.05)
	end
end)

return DataManager
