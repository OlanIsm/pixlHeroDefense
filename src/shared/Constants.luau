--!strict

local Constants = {
	GAME_NAME = "Roll Heroes Defense",
	VERSION = "2.1.0",
	GAME_FONT = Font.new("rbxasset://fonts/families/ComicNeueAngular.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),

	-- Lobby Economy
	STARTING_GEMS = 0,
	STARTING_LOBBY_COINS = 500,
	STARTING_BOSS_HEARTS = 0,
	GACHA_SINGLE_COST = 100,
	GACHA_MULTI_COST = 450,
	GACHA_MULTI_COUNT = 5,
	MAX_PARTY_SIZE = 5,      -- Legacy alias (= MAX_EQUIPPED_UNITS: Hotbar Slots 2..6!)
	MAX_EQUIPPED_UNITS = 5,  -- Hotbar Slot 1 is Weapon, Slots 2..6 are 5 Equipped Units!
	MAX_PLACED_UNITS = 10,   -- Max defenders placed on green plates (scales by Biome 4..10!)
	BASE_STARTING_HP = 100,
	BASE_HP_PER_LEVEL = 50,
	MINION_BASE_DAMAGE = 25,
	STARTER_WEAPON = "Fist",
	STARTER_UNITS = {} :: { string }, -- Start empty; players roll for free & buy heroes!

	WEAPONS = {
		Fist = {
			Id = "Fist",
			Name = "Fist",
			Damage = 12,
			Cooldown = 0.42,
			Price = 0,
			Icon = "rbxassetid://78913206684330", -- Crisp transparent cartoon Fist icon!
		},
		WoodenSword = {
			Id = "WoodenSword",
			Name = "Wood Sword",
			Damage = 28,
			Cooldown = 0.40,
			Price = 300,
			Icon = "rbxthumb://type=Asset&id=47433&w=150&h=150",
		},
	} :: { [string]: { Id: string, Name: string, Damage: number, Cooldown: number, Price: number, Icon: string } },

	-- Plot TD Economy
	STARTING_COINS = 150,
	BASE_SUMMON_COST = 50,
	SUMMON_COST_INCREMENT = 15,
	BASE_MAX_HP = 20,
	SELL_REFUND_RATIO = 0.65,
	MAX_TOWER_LEVEL = 25,

	-- Offline Earnings (requires TutorialCompleted & >= 1 active placed Troop!)
	OFFLINE_MIN_SECONDS = 30,
	OFFLINE_MAX_SECONDS = 86400, -- 24h cap
	OFFLINE_EFFICIENCY = 0.65,
	OFFLINE_DOUBLE_ROBUX_PRICE = 19,
	OFFLINE_DOUBLE_PRODUCT_ID = 0, -- Paste your 19 R$ Developer Product ID from Creator Hub!

	-- Rewards
	GEMS_PER_WAVE_CLEARED = 15,
	VICTORY_BONUS_GEMS = 120,

	-- 3 Color-Coded Upgrade Boards (Purple Left / Tall Blue Center / Green Right)
	UPGRADE_MAX_LEVEL = 15,
	UPGRADE_MAX_BY_KIND = {
		BossLevel = 10,   -- 10 Unique Biomes (1 Level = 1 Biome!)
		GameSpeed = 101,  -- 1.00x -> 2.00x (+0.01x per level, x2 Gamepass multiplies on top!)
		Luck = 15,
		RollSlots = 6,    -- 1 pedestal -> 6 pedestals max!
		Damage = 15,      -- +25% damage per level
		Coins = 15,       -- x1 -> x15 coins
		BaseHp = 20,      -- 100 -> 1050 Base Castle HP (+50 HP per level)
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

local DAMAGE_COSTS = {
	600, 1800, 5000, 14000, 38000,
	100000, 280000, 750000, 2000000, 5500000,
	15000000, 40000000, 110000000, 300000000,
}

local COIN_UPGRADE_COSTS = {
	750, 2200, 6500, 18000, 50000,
	140000, 380000, 1000000, 2800000, 7500000,
	20000000, 55000000, 150000000, 420000000,
}

local LUCK_COSTS = {
	1000, 3500, 12000, 40000, 130000,
	420000, 1300000, 4200000, 13000000, 42000000,
	130000000, 400000000, 1200000000, 3800000000,
}

local ROLL_SLOT_COSTS = {
	20000,      -- 1 -> 2 slots (20K)
	200000,     -- 2 -> 3 slots (200K)
	1000000,    -- 3 -> 4 slots (1M)
	15000000,   -- 4 -> 5 slots (15M)
	150000000,  -- 5 -> 6 slots (150M MAX)
}

-- Boss Level costs Boss Hearts (grindy 10 -> 40 -> 110... rewarding biome jumps!)
local BOSS_HEART_COSTS = {
	10, 40, 110, 260, 620, 1450, 3400, 7800, 18000,
}

function Constants.GetMaxUpgradeLevel(kind: string): number
	return Constants.UPGRADE_MAX_BY_KIND[kind] or Constants.UPGRADE_MAX_LEVEL
end

function Constants.GetUpgradeCurrency(kind: string): "Coins" | "BossHearts" | "Gems"
	if kind == "BossLevel" then
		return "BossHearts"
	end
	return "Coins"
end

function Constants.GetCoinMultiplier(coinLevel: number): number
	local lvl = math.max(1, math.floor(coinLevel or 1))
	return 1.0 + (lvl - 1) * 0.25 -- x1.00 -> x1.25 -> x1.50 -> x1.75 ...
end

function Constants.GetGameSpeedMultiplier(level: number, has2xSpeedPass: boolean?): number
	local lvl = math.clamp(math.floor(level or 1), 1, 101)
	local base = 1.0 + (lvl - 1) * 0.01
	return if has2xSpeedPass then base * 2.0 else base
end

function Constants.GetBaseMaxHp(baseHpLevel: number): number
	local lvl = math.max(1, math.floor(baseHpLevel or 1))
	return Constants.BASE_STARTING_HP + (lvl - 1) * Constants.BASE_HP_PER_LEVEL
end

function Constants.GetUpgradeCost(kind: string, currentLevel: number): number
	local maxLvl = Constants.GetMaxUpgradeLevel(kind)
	local lvl = math.clamp(math.floor(currentLevel), 1, maxLvl)
	if lvl >= maxLvl then
		return 0
	end
	if kind == "BossLevel" then
		return BOSS_HEART_COSTS[lvl] or math.floor(10 * (2.6 ^ (lvl - 1)))
	elseif kind == "RollSlots" then
		return ROLL_SLOT_COSTS[lvl] or 150000000
	elseif kind == "GameSpeed" then
		-- MOST EXPENSIVE upgrade! Starts at 50K Coins (1.00x -> 1.01x) and scales into Millions/Billions!
		return math.floor(50000 * (1.14 ^ (lvl - 1)) + 0.5)
	elseif kind == "Luck" then
		return LUCK_COSTS[lvl] or math.floor(1000 * (3.2 ^ (lvl - 1)))
	elseif kind == "Coins" then
		return COIN_UPGRADE_COSTS[lvl] or math.floor(750 * (2.8 ^ (lvl - 1)))
	elseif kind == "BaseHp" then
		return math.floor(800 * (2.6 ^ (lvl - 1)) + 0.5)
	end
	return DAMAGE_COSTS[lvl] or math.floor(600 * (2.7 ^ (lvl - 1)))
end

function Constants.GetWaveReward(bossLevel: number, coinLevel: number): number
	local bl = math.max(1, math.floor(bossLevel))
	return math.floor((150 + (bl - 1) * 90) * Constants.GetCoinMultiplier(coinLevel))
end

function Constants.FormatNumber(n: number): string
	if n >= 1000000000000000 then
		local val = n / 1000000000000000
		return string.format("%.2fQA", val)
	elseif n >= 1000000000000 then
		local val = n / 1000000000000
		return string.format("%.2fT", val)
	elseif n >= 1000000000 then
		local val = n / 1000000000
		if val == math.floor(val) then
			return string.format("%dB", val)
		end
		return string.format("%.1fB", val)
	elseif n >= 1000000 then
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
