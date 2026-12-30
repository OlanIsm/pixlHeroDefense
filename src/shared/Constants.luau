--!strict

local Constants = {
	GAME_NAME = "Roll Heroes Defense",
	VERSION = "2.1.0",
	GAME_FONT = Font.new("rbxasset://fonts/families/ComicNeueAngular.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),

	-- Lobby Economy
	STARTING_GEMS = 0,
	STARTING_LOBBY_COINS = 1000,
	STARTING_BOSS_HEARTS = 0,
	STARTING_TRAIT_CRYSTALS = 5,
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

	WEAPON_ORDER = {
		"Fist",
		"WoodenSword",
		"IronBlade",
		"KnightBroadsword",
		"FrostBattleaxe",
		"MagmaGreatsword",
		"VoidScythe",
		"DivineSunblade",
	},

	WEAPONS = {
		Fist = {
			Id = "Fist",
			Name = "Fist",
			Rarity = "Common",
			Damage = 12,
			Cooldown = 0.42,
			Range = 14,
			Price = 0,
			Shape = "Fist",
			Color = Color3.fromRGB(224, 186, 138),
			Accent = Color3.fromRGB(255, 224, 178),
			Icon = "rbxassetid://78913206684330",
			Description = "Reliable starter punches for close-up brawling.",
		},
		WoodenSword = {
			Id = "WoodenSword",
			Name = "Wood Sword",
			Rarity = "Common",
			Damage = 48,
			Cooldown = 0.40,
			Range = 17,
			Price = 350,
			Shape = "Sword",
			Color = Color3.fromRGB(168, 114, 62),
			Accent = Color3.fromRGB(224, 176, 112),
			Icon = "rbxassetid://17368087730",
			Description = "Carved oak training blade that launches crisp slashes.",
		},
		IronBlade = {
			Id = "IronBlade",
			Name = "Iron Blade",
			Rarity = "Uncommon",
			Damage = 180,
			Cooldown = 0.38,
			Range = 19,
			Price = 2500,
			Shape = "Sword",
			Color = Color3.fromRGB(178, 188, 204),
			Accent = Color3.fromRGB(118, 232, 142),
			Icon = "rbxassetid://17368087730",
			Description = "Tempered steel edge built for clearing early waves.",
		},
		KnightBroadsword = {
			Id = "KnightBroadsword",
			Name = "Knight Sword",
			Rarity = "Rare",
			Damage = 720,
			Cooldown = 0.36,
			Range = 21,
			Price = 18000,
			Shape = "Greatsword",
			Color = Color3.fromRGB(68, 152, 246),
			Accent = Color3.fromRGB(168, 232, 255),
			Icon = "rbxassetid://17368087730",
			Description = "Royal sapphire steel with wide sweeping arcs.",
		},
		FrostBattleaxe = {
			Id = "FrostBattleaxe",
			Name = "Frost Axe",
			Rarity = "Epic",
			Damage = 3200,
			Cooldown = 0.35,
			Range = 23,
			Price = 140000,
			Shape = "Axe",
			Color = Color3.fromRGB(142, 78, 238),
			Accent = Color3.fromRGB(118, 242, 255),
			Icon = "rbxassetid://17368087730",
			Description = "Runed glacier cleaver forged in amethyst frost.",
		},
		MagmaGreatsword = {
			Id = "MagmaGreatsword",
			Name = "Magma Blade",
			Rarity = "Legendary",
			Damage = 16000,
			Cooldown = 0.33,
			Range = 25,
			Price = 1200000,
			Shape = "Greatsword",
			Color = Color3.fromRGB(224, 62, 34),
			Accent = Color3.fromRGB(255, 206, 62),
			Icon = "rbxassetid://17368087730",
			Description = "Blazing volcanic claymore radiating molten fury.",
		},
		VoidScythe = {
			Id = "VoidScythe",
			Name = "Void Scythe",
			Rarity = "Mythic",
			Damage = 88000,
			Cooldown = 0.31,
			Range = 28,
			Price = 15000000,
			Shape = "Scythe",
			Color = Color3.fromRGB(36, 22, 62),
			Accent = Color3.fromRGB(255, 68, 178),
			Icon = "rbxassetid://17368087730",
			Description = "Abyssal reaper crescent slicing through bosses.",
		},
		DivineSunblade = {
			Id = "DivineSunblade",
			Name = "Sunblade",
			Rarity = "Divine",
			Damage = 480000,
			Cooldown = 0.28,
			Range = 32,
			Price = 180000000,
			Shape = "Greatsword",
			Color = Color3.fromRGB(250, 246, 255),
			Accent = Color3.fromRGB(255, 218, 68),
			Icon = "rbxassetid://17368087730",
			Description = "Heavenly golden relic unleashing blinding solar cuts.",
		},
	} :: { [string]: {
		Id: string,
		Name: string,
		Rarity: string,
		Damage: number,
		Cooldown: number,
		Range: number,
		Price: number,
		Shape: string,
		Color: Color3,
		Accent: Color3,
		Icon: string,
		Description: string,
	} },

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
	UPGRADE_MAX_LEVEL = 25,
	UPGRADE_MAX_BY_KIND = {
		BossLevel = 10,   -- 10 Unique Biomes (1 Level = 1 Biome!)
		GameSpeed = 50,   -- 1.00x -> 2.00x (+0.02x per level, x2 Gamepass multiplies on top -> 4.00x!)
		Luck = 25,        -- Exponential Luck: 1.0x -> 6,360x (reaches Secret in ~3-4h, Divine ~5h!)
		RollSlots = 6,    -- 1 pedestal -> 6 pedestals max!
		Damage = 25,      -- Exponential Damage: 1.0x -> 257x
		Coins = 20,       -- Exponential Coins: 1.0x -> 59.6x
		BaseHp = 20,      -- Exponential Castle HP: 100 -> 19,500 HP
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

-- Roll Slots: high-impact dopamine milestones (2 slots in B2, 3 in B3-B4, 4 in B5-B6, 5 in B7-B8, 6 in B9-B10)
local ROLL_SLOT_COSTS = {
	10000,      -- 1 -> 2 slots (10K)
	75000,      -- 2 -> 3 slots (75K)
	550000,     -- 3 -> 4 slots (550K)
	6000000,    -- 4 -> 5 slots (6M)
	75000000,   -- 5 -> 6 slots (75M MAX)
}

-- Boss Level costs Boss Hearts (snappy 4 -> 9 Boss clears per Biome -> reach Biome 10 in ~3.5-4.5h!)
local BOSS_HEART_COSTS = {
	6, 18, 45, 105, 240, 540, 1200, 2700, 6000,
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

-- Exponential Luck Multiplier: 1.0x -> ~6,360x at Lv.25 (pure Board + Index Luck!)
function Constants.GetLuckMultiplier(luckLevel: number): number
	local lvl = math.clamp(math.floor(luckLevel or 1), 1, Constants.UPGRADE_MAX_BY_KIND.Luck)
	return 1.0 * (1.44 ^ (lvl - 1))
end

-- Exponential Damage Multiplier: 1.0x -> ~256.8x at Lv.25
function Constants.GetDamageMultiplier(damageLevel: number): number
	local lvl = math.clamp(math.floor(damageLevel or 1), 1, Constants.UPGRADE_MAX_BY_KIND.Damage)
	return 1.0 * (1.26 ^ (lvl - 1))
end

-- Exponential Coin Multiplier: 1.0x -> ~59.6x at Lv.20
function Constants.GetCoinMultiplier(coinLevel: number): number
	local lvl = math.clamp(math.floor(coinLevel or 1), 1, Constants.UPGRADE_MAX_BY_KIND.Coins)
	return 1.0 * (1.24 ^ (lvl - 1))
end

-- Game Speed: 1.00x -> 2.00x across 50 levels (+0.02x/lvl; x2 Gamepass multiplies on top -> 4.00x!)
function Constants.GetGameSpeedMultiplier(level: number, has2xSpeedPass: boolean?): number
	local lvl = math.clamp(math.floor(level or 1), 1, Constants.UPGRADE_MAX_BY_KIND.GameSpeed)
	local base = 1.0 + (lvl - 1) * 0.02
	return if has2xSpeedPass then base * 2.0 else base
end

-- Exponential Castle HP: 100 HP -> ~19,500 HP at Lv.20 (stays relevant against Biome 5-10 leakers!)
function Constants.GetBaseMaxHp(baseHpLevel: number): number
	local lvl = math.clamp(math.floor(baseHpLevel or 1), 1, Constants.UPGRADE_MAX_BY_KIND.BaseHp)
	return math.floor(Constants.BASE_STARTING_HP * (1.32 ^ (lvl - 1)) + 0.5)
end

-- Biome-scaled enemy Castle damage (so Base HP upgrades matter across all 10 Biomes!)
function Constants.GetBiomeMinionCastleDamage(biomeLevel: number): number
	local b = math.clamp(math.floor(biomeLevel or 1), 1, 10)
	return math.floor(Constants.MINION_BASE_DAMAGE * (1.25 ^ (b - 1)) + 0.5)
end

function Constants.FormatMultiplier(mult: number): string
	if mult >= 1000 then
		return Constants.FormatNumber(math.floor(mult + 0.5)) .. "x"
	elseif mult >= 100 then
		return string.format("%.0fx", mult)
	elseif mult >= 10 then
		return string.format("%.1fx", mult)
	end
	return string.format("%.2fx", mult)
end

function Constants.GetUpgradeCost(kind: string, currentLevel: number): number
	local maxLvl = Constants.GetMaxUpgradeLevel(kind)
	local lvl = math.clamp(math.floor(currentLevel), 1, maxLvl)
	if lvl >= maxLvl then
		return 0
	end
	if kind == "BossLevel" then
		return BOSS_HEART_COSTS[lvl] or math.floor(6 * (2.35 ^ (lvl - 1)))
	elseif kind == "RollSlots" then
		return ROLL_SLOT_COSTS[lvl] or 75000000
	elseif kind == "GameSpeed" then
		-- MOST EXPENSIVE chase upgrade! Starts 18K Coins -> scales to ~450M+
		return math.floor(18000 * (1.23 ^ (lvl - 1)) + 0.5)
	elseif kind == "Luck" then
		-- 900 -> ~3.35B across 25 levels (exponential Luck engine!)
		return math.floor(900 * (1.88 ^ (lvl - 1)) + 0.5)
	elseif kind == "Coins" then
		-- 650 -> ~540M across 20 levels (compounding-guarded cost curve!)
		return math.floor(650 * (2.05 ^ (lvl - 1)) + 0.5)
	elseif kind == "BaseHp" then
		return math.floor(700 * (1.80 ^ (lvl - 1)) + 0.5)
	end
	-- Damage: 500 -> ~1.27B across 25 levels
	return math.floor(500 * (1.85 ^ (lvl - 1)) + 0.5)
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
