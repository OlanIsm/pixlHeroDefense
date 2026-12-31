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
		"IronSword",
		"BattleAxe",
		"SpikedMace",
		"StoneHammer",
		"SteelFlail",
		"GiantAxe",
		"WingedHalberd",
		"RuneHammer",
		"BloodSword",
		"AmethystScythe",
		"PoseidonSpear",
		"ValkyrieSpear",
		"HellsSword",
		"DragonSword",
		"PhoenixAxe",
		"GoldenHammer",
		"GoldDragonSword",
		"NebulaScythe",
		"TimeSword",
	},

	WEAPONS = {
		Fist = {
			Id = "Fist",
			Name = "Fist",
			Rarity = "Common",
			Category = "CloseCombat",
			Damage = 12,
			Cooldown = 0.42,
			Range = 14,
			Price = 0,
			Shape = "Fist",
			Color = Color3.fromRGB(224, 186, 138),
			Accent = Color3.fromRGB(255, 224, 178),
			AuraColor = Color3.fromRGB(255, 224, 178),
			Icon = "rbxassetid://78913206684330",
			ShopIcon = "rbxassetid://78913206684330",
			Description = "Reliable starter punches for close-up brawling.",
		},
		IronSword = {
			Id = "IronSword",
			Name = "Knight's Sword",
			Rarity = "Common",
			Category = "CloseCombat",
			Damage = 42,
			Cooldown = 0.40,
			Range = 17,
			Price = 300,
			Shape = "Sword",
			Color = Color3.fromRGB(196, 208, 224),
			Accent = Color3.fromRGB(238, 182, 52),
			AuraColor = Color3.fromRGB(110, 195, 255),
			Icon = "rbxassetid://130869606461858",
			ShopIcon = "rbxassetid://130869606461858",
			Description = "Tempered steel blade with sapphire pommel and golden studded guard.",
		},
		BattleAxe = {
			Id = "BattleAxe",
			Name = "Battle Axe",
			Rarity = "Common",
			Category = "CloseCombat",
			Damage = 95,
			Cooldown = 0.40,
			Range = 18,
			Price = 950,
			Shape = "Axe",
			Color = Color3.fromRGB(118, 124, 134),
			Accent = Color3.fromRGB(196, 168, 86),
			AuraColor = Color3.fromRGB(255, 192, 92),
			Icon = "rbxassetid://129154729563678",
			ShopIcon = "rbxassetid://129154729563678",
			Description = "Notched double-bladed timber waraxe with brass collars.",
		},
		SpikedMace = {
			Id = "SpikedMace",
			Name = "Spiked Mace",
			Rarity = "Common",
			Category = "CloseCombat",
			Damage = 210,
			Cooldown = 0.39,
			Range = 18,
			Price = 2800,
			Shape = "Mace",
			Color = Color3.fromRGB(114, 118, 128),
			Accent = Color3.fromRGB(196, 122, 74),
			AuraColor = Color3.fromRGB(255, 152, 76),
			Icon = "rbxassetid://113217088209063",
			ShopIcon = "rbxassetid://113217088209063",
			Description = "Heavy iron morningstar bound with copper grip rings.",
		},
		StoneHammer = {
			Id = "StoneHammer",
			Name = "Copper Hammer",
			Rarity = "Uncommon",
			Category = "CloseCombat",
			Damage = 480,
			Cooldown = 0.39,
			Range = 19,
			Price = 8500,
			Shape = "Hammer",
			Color = Color3.fromRGB(116, 122, 132),
			Accent = Color3.fromRGB(214, 132, 78),
			AuraColor = Color3.fromRGB(255, 164, 84),
			Icon = "rbxassetid://87436173678464",
			ShopIcon = "rbxassetid://87436173678464",
			Description = "Riveted copper-bound warhammer with piercing back-beak.",
		},
		SteelFlail = {
			Id = "SteelFlail",
			Name = "Steel Flail",
			Rarity = "Uncommon",
			Category = "CloseCombat",
			Damage = 1100,
			Cooldown = 0.38,
			Range = 20,
			Price = 24000,
			Shape = "Flail",
			Color = Color3.fromRGB(122, 134, 148),
			Accent = Color3.fromRGB(204, 128, 76),
			AuraColor = Color3.fromRGB(168, 214, 255),
			Icon = "rbxassetid://118233863890259",
			ShopIcon = "rbxassetid://118233863890259",
			Description = "Chained iron morningstar swinging devastating momentum.",
		},
		GiantAxe = {
			Id = "GiantAxe",
			Name = "Giant Waraxe",
			Rarity = "Uncommon",
			Category = "CloseCombat",
			Damage = 2600,
			Cooldown = 0.38,
			Range = 21,
			Price = 68000,
			Shape = "Axe",
			Color = Color3.fromRGB(116, 122, 132),
			Accent = Color3.fromRGB(234, 184, 68),
			AuraColor = Color3.fromRGB(255, 206, 86),
			Icon = "rbxassetid://120307074746837",
			ShopIcon = "rbxassetid://120307074746837",
			Description = "Colossal double crescent cleaver plated in riveted gold.",
		},
		WingedHalberd = {
			Id = "WingedHalberd",
			Name = "Winged Halberd",
			Rarity = "Uncommon",
			Category = "CloseCombat",
			Damage = 6200,
			Cooldown = 0.36,
			Range = 23,
			Price = 190000,
			Shape = "Halberd",
			Color = Color3.fromRGB(118, 188, 246),
			Accent = Color3.fromRGB(246, 194, 58),
			AuraColor = Color3.fromRGB(112, 224, 255),
			Icon = "rbxassetid://120097285912219",
			ShopIcon = "rbxassetid://120097285912219",
			Description = "Sky-forged polearm crowned with sculpted golden wings and frost spearhead.",
		},
		RuneHammer = {
			Id = "RuneHammer",
			Name = "Rune Hammer",
			Rarity = "Rare",
			Category = "CloseCombat",
			Damage = 15000,
			Cooldown = 0.36,
			Range = 23,
			Price = 550000,
			Shape = "Hammer",
			Color = Color3.fromRGB(112, 118, 132),
			Accent = Color3.fromRGB(244, 194, 64),
			AuraColor = Color3.fromRGB(78, 232, 255),
			Icon = "rbxassetid://91512910323018",
			ShopIcon = "rbxassetid://91512910323018",
			Description = "Ancient dwarven warhammer etched with glowing cyan frost runes.",
		},
		BloodSword = {
			Id = "BloodSword",
			Name = "Blood Greatsword",
			Rarity = "Rare",
			Category = "CloseCombat",
			Damage = 38000,
			Cooldown = 0.35,
			Range = 24,
			Price = 1600000,
			Shape = "Greatsword",
			Color = Color3.fromRGB(178, 26, 44),
			Accent = Color3.fromRGB(255, 58, 78),
			AuraColor = Color3.fromRGB(255, 38, 62),
			Icon = "rbxassetid://134351334143461",
			ShopIcon = "rbxassetid://134351334143461",
			Description = "Crimson-hearted obsidian greatsword set with a glowing blood ruby.",
		},
		AmethystScythe = {
			Id = "AmethystScythe",
			Name = "Amethyst Scythe",
			Rarity = "Rare",
			Category = "CloseCombat",
			Damage = 95000,
			Cooldown = 0.34,
			Range = 25,
			Price = 4800000,
			Shape = "Scythe",
			Color = Color3.fromRGB(154, 58, 242),
			Accent = Color3.fromRGB(218, 136, 255),
			AuraColor = Color3.fromRGB(192, 92, 255),
			Icon = "rbxassetid://139640438632039",
			ShopIcon = "rbxassetid://139640438632039",
			Description = "Razor-honed crystalline amethyst crescent reaping entire lines.",
		},
		PoseidonSpear = {
			Id = "PoseidonSpear",
			Name = "Poseidon's Spear",
			Rarity = "Rare",
			Category = "CloseCombat",
			Damage = 250000,
			Cooldown = 0.33,
			Range = 26,
			Price = 15000000,
			Shape = "Spear",
			Color = Color3.fromRGB(58, 178, 214),
			Accent = Color3.fromRGB(232, 184, 78),
			AuraColor = Color3.fromRGB(62, 236, 255),
			Icon = "rbxassetid://75188166823223",
			ShopIcon = "rbxassetid://75188166823223",
			Description = "Abyssal sea-lord lance with anchor pommel and turquoise wave runes.",
		},
		ValkyrieSpear = {
			Id = "ValkyrieSpear",
			Name = "Valkyrie Spear",
			Rarity = "Epic",
			Category = "CloseCombat",
			Damage = 680000,
			Cooldown = 0.32,
			Range = 27,
			Price = 48000000,
			Shape = "Spear",
			Color = Color3.fromRGB(236, 244, 255),
			Accent = Color3.fromRGB(246, 196, 62),
			AuraColor = Color3.fromRGB(132, 234, 255),
			Icon = "rbxassetid://75241465123753",
			ShopIcon = "rbxassetid://75241465123753",
			Description = "Triple-winged angelic lance radiating pure celestial diamond light.",
		},
		HellsSword = {
			Id = "HellsSword",
			Name = "Hellfire Blade",
			Rarity = "Epic",
			Category = "CloseCombat",
			Damage = 1900000,
			Cooldown = 0.31,
			Range = 28,
			Price = 160000000,
			Shape = "Greatsword",
			Color = Color3.fromRGB(192, 34, 28),
			Accent = Color3.fromRGB(255, 148, 32),
			AuraColor = Color3.fromRGB(255, 72, 24),
			Icon = "rbxassetid://99052671001640",
			ShopIcon = "rbxassetid://99052671001640",
			Description = "Demonic horned blade housing a burning slit eye and molten runes.",
		},
		DragonSword = {
			Id = "DragonSword",
			Name = "Bone Dragonblade",
			Rarity = "Epic",
			Category = "CloseCombat",
			Damage = 5400000,
			Cooldown = 0.30,
			Range = 29,
			Price = 550000000,
			Shape = "Greatsword",
			Color = Color3.fromRGB(218, 196, 152),
			Accent = Color3.fromRGB(255, 178, 42),
			AuraColor = Color3.fromRGB(255, 186, 62),
			Icon = "rbxassetid://121013412456316",
			ShopIcon = "rbxassetid://121013412456316",
			Description = "Ancient dragon-skull greatsword clad in razor-edged bone scales.",
		},
		PhoenixAxe = {
			Id = "PhoenixAxe",
			Name = "Phoenix Greataxe",
			Rarity = "Epic",
			Category = "CloseCombat",
			Damage = 16000000,
			Cooldown = 0.30,
			Range = 30,
			Price = 1900000000,
			Shape = "Axe",
			Color = Color3.fromRGB(238, 72, 36),
			Accent = Color3.fromRGB(255, 204, 52),
			AuraColor = Color3.fromRGB(255, 124, 24),
			Icon = "rbxassetid://89150150434414",
			ShopIcon = "rbxassetid://89150150434414",
			Description = "Blazing twin-winged phoenix axe forged with golden talon pommel.",
		},
		GoldenHammer = {
			Id = "GoldenHammer",
			Name = "Sunforged Hammer",
			Rarity = "Legendary",
			Category = "CloseCombat",
			Damage = 48000000,
			Cooldown = 0.29,
			Range = 31,
			Price = 6800000000,
			Shape = "Hammer",
			Color = Color3.fromRGB(252, 198, 44),
			Accent = Color3.fromRGB(255, 242, 128),
			AuraColor = Color3.fromRGB(255, 214, 56),
			Icon = "rbxassetid://104357870687161",
			ShopIcon = "rbxassetid://104357870687161",
			Description = "Solid-gold solar warhammer embossed with radiant sun emblems.",
		},
		GoldDragonSword = {
			Id = "GoldDragonSword",
			Name = "Gold Dragonblade",
			Rarity = "Legendary",
			Category = "CloseCombat",
			Damage = 150000000,
			Cooldown = 0.28,
			Range = 32,
			Price = 25000000000,
			Shape = "Greatsword",
			Color = Color3.fromRGB(250, 194, 48),
			Accent = Color3.fromRGB(255, 62, 86),
			AuraColor = Color3.fromRGB(255, 196, 48),
			Icon = "rbxassetid://91893480400111",
			ShopIcon = "rbxassetid://91893480400111",
			Description = "Sovereign winged dragon claymore inscribed with glowing golden runes.",
		},
		NebulaScythe = {
			Id = "NebulaScythe",
			Name = "Nebula Scythe",
			Rarity = "Legendary",
			Category = "CloseCombat",
			Damage = 480000000,
			Cooldown = 0.27,
			Range = 34,
			Price = 95000000000,
			Shape = "Scythe",
			Color = Color3.fromRGB(142, 54, 248),
			Accent = Color3.fromRGB(246, 178, 72),
			AuraColor = Color3.fromRGB(198, 92, 255),
			Icon = "rbxassetid://90669401778030",
			ShopIcon = "rbxassetid://90669401778030",
			Description = "Starlight-infused cosmic crescent scythe slicing straight through space.",
		},
		TimeSword = {
			Id = "TimeSword",
			Name = "Chrono Timeblade",
			Rarity = "Legendary",
			Category = "CloseCombat",
			Damage = 1600000000,
			Cooldown = 0.25,
			Range = 36,
			Price = 400000000000,
			Shape = "Greatsword",
			Color = Color3.fromRGB(68, 178, 248),
			Accent = Color3.fromRGB(252, 204, 62),
			AuraColor = Color3.fromRGB(98, 232, 255),
			Icon = "rbxassetid://135852540512643",
			ShopIcon = "rbxassetid://135852540512643",
			Description = "Timeless clockwork relic powered by twin celestial hourglasses and gears.",
		},
	} :: { [string]: {
		Id: string,
		Name: string,
		Rarity: string,
		Category: string,
		Damage: number,
		Cooldown: number,
		Range: number,
		Price: number,
		Shape: string,
		Color: Color3,
		Accent: Color3,
		AuraColor: Color3,
		Icon: string,
		ShopIcon: string,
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
