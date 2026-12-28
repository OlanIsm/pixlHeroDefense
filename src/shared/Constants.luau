--!strict

local Constants = {
	GAME_NAME = "Pixel Heroes Defense",
	VERSION = "2.1.0",

	-- Lobby Economy
	STARTING_GEMS = 300,
	STARTING_LOBBY_COINS = 500,
	STARTING_BOSS_HEARTS = 0,
	GACHA_SINGLE_COST = 100,
	GACHA_MULTI_COST = 450,
	GACHA_MULTI_COUNT = 5,
	MAX_PARTY_SIZE = 6,
	STARTER_UNITS = {} :: { string }, -- Start with empty 6-slot navbar; players roll for free & buy heroes!

	-- Plot TD Economy
	STARTING_COINS = 150,
	BASE_SUMMON_COST = 50,
	SUMMON_COST_INCREMENT = 15,
	BASE_MAX_HP = 20,
	SELL_REFUND_RATIO = 0.65,
	MAX_TOWER_LEVEL = 4,

	-- Rewards
	GEMS_PER_WAVE_CLEARED = 15,
	VICTORY_BONUS_GEMS = 120,

	-- 3 Color-Coded Upgrade Boards (Red / Green / Blue)
	UPGRADE_MAX_LEVEL = 15,
	UPGRADE_MAX_BY_KIND = {
		BossLevel = 15,
		GameSpeed = 9,   -- 1.0x -> 3.0x (+0.25x per level)
		Luck = 15,
		RollSlots = 6,   -- 1 pedestal -> 6 pedestals max!
		Damage = 15,     -- +25% damage per level
		Coins = 15,
	} :: { [string]: number },

	-- On-Plot 6-Pedestal Lever Hero Roll Machine (FREE to pull; active slots scale 1..6 via RollSlots upgrade!)
	PLOT_ROLL_COST = 0,
	PLOT_ROLL_SLOTS = 6,
	ROLL_SLOT_PATTERNS = {
		[1] = { 5 },                   -- Lv.1: Front Center (right in front of lever!)
		[2] = { 4, 6 },                -- Lv.2: Front Left & Front Right
		[3] = { 4, 5, 6 },             -- Lv.3: Full Front Row
		[4] = { 4, 5, 6, 2 },          -- Lv.4: Front Row + Back Center
		[5] = { 4, 5, 6, 1, 3 },       -- Lv.5: Front Row + Back Corners
		[6] = { 1, 2, 3, 4, 5, 6 },    -- Lv.6 (MAX): ALL 6 Pedestals at once!
	} :: { [number]: { number } },
}

local STANDARD_COSTS = {
	100, 250, 600, 1500, 4000,
	10000, 25000, 60000, 150000, 200000,
	450000, 1000000, 2500000, 6000000,
}

local ROLL_SLOT_COSTS = {
	250,    -- 1 -> 2 slots
	750,    -- 2 -> 3 slots
	2500,   -- 3 -> 4 slots
	8000,   -- 4 -> 5 slots
	25000,  -- 5 -> 6 slots (MAX)
}

-- Game Speed costs Purple Gems!
local SPEED_COSTS = {
	50, 120, 250, 500, 900, 1500, 2500, 4000,
}

-- Boss Level costs Boss Hearts (dropped by defeating Bosses!)
local BOSS_HEART_COSTS = {
	1, 2, 3, 5, 8, 12, 18, 25, 35, 50, 70, 95, 130, 180,
}

function Constants.GetMaxUpgradeLevel(kind: string): number
	return Constants.UPGRADE_MAX_BY_KIND[kind] or Constants.UPGRADE_MAX_LEVEL
end

function Constants.GetUpgradeCurrency(kind: string): "Coins" | "BossHearts" | "Gems"
	if kind == "BossLevel" then
		return "BossHearts"
	elseif kind == "GameSpeed" then
		return "Gems"
	end
	return "Coins"
end

function Constants.GetUpgradeCost(kind: string, currentLevel: number): number
	local maxLvl = Constants.GetMaxUpgradeLevel(kind)
	local lvl = math.clamp(math.floor(currentLevel), 1, maxLvl)
	if lvl >= maxLvl then
		return 0
	end
	if kind == "BossLevel" then
		return BOSS_HEART_COSTS[lvl] or math.floor(lvl * 15)
	elseif kind == "RollSlots" then
		return ROLL_SLOT_COSTS[lvl] or 25000
	elseif kind == "GameSpeed" then
		return SPEED_COSTS[lvl] or 100000
	end
	return STANDARD_COSTS[lvl] or math.floor(100 * (2.5 ^ (lvl - 1)))
end

function Constants.FormatNumber(n: number): string
	if n >= 1000000 then
		local val = n / 1000000
		if val == math.floor(val) then
			return string.format("%dM", val)
		end
		return string.format("%.1fM", val)
	elseif n >= 1000 then
		local val = n / 1000
		if val == math.floor(val) then
			return string.format("%dK", val)
		end
		return string.format("%.1fK", val)
	end
	return tostring(math.floor(n))
end

return Constants
