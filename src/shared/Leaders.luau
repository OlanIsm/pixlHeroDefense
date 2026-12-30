--!strict

-- 5 Tiered Leader Carts x 5 Leaders Each (25 Total Huge Podium Leaders!)
-- Leaders stand ~2.25x scale on the player's Rear Plot Leader Podium and provide permanent plot-wide buffs:
--   Damage, Attack Speed, Coins (Money), Drop Rewards (Boss Hearts & Boss Gems), or ALL FOUR (Best 4% Chase Leader!).
-- Leaders are UPGRADE-ONLY (Lv.1..10) and CANNOT receive Alchemy Traits.

local Units = require(script.Parent:WaitForChild("Units"))

export type LeaderBuffs = {
	DamageMult: number,      -- 1.0 = no bonus; 2.0 = 2x Damage!
	AttackSpeedMult: number, -- 1.0 = no bonus; 2.0 = 2x Attack Speed!
	CoinMult: number,        -- 1.0 = no bonus; 2.0 = 2x Coins!
	DropMult: number,        -- 1.0 = no bonus; 1.5 = +50% Boss Hearts & Gems drop!
}

export type LeaderDef = {
	Id: string,
	Name: string,
	CartId: string,
	Rarity: Units.Rarity,
	Chance: number,          -- Percentage (40, 28, 18, 10, 4)
	IsBest: boolean,         -- True for the #5 4% Chase Leader of the Cart!
	ModelUnitId: string,     -- Existing high-detail 3D HeroTemplate & Portrait used at ~2.25x Leader scale!
	Icon: string,
	BaseDamageMult: number,
	BaseSpeedMult: number,
	BaseCoinMult: number,
	BaseDropMult: number,
	UpgradeBaseGems: number, -- Gems cost to upgrade Lv.1 -> Lv.2
	TraitsAllowed: boolean,  -- Always false (Upgrade-only buffer!)
}

export type LeaderCartDef = {
	Id: string,
	Order: number,
	Name: string,
	Subtitle: string,
	GemCost: number,
	RobuxPrice: number,
	RobuxProductId: number,
	Icon: string,
	CardTop: Color3,
	CardBot: Color3,
	BorderColor: Color3,
	LeaderIds: { string },
}

local Leaders = {}

Leaders.MAX_LEVEL = 10
Leaders.DUPES_PER_FREE_LEVEL = 3 -- Every 3 duplicate rolls of a Leader grants a FREE +1 Level Up!
Leaders.MAXED_DUPE_GEM_REFUND_RATIO = 0.40 -- If already Lv.10 MAX, duplicate rolls refund 40% of Cart Gem Cost!
Leaders.PODIUM_SCALE_MULT = 2.25 -- Towering showcase scale on the Rear Leader Podium!

-- Cart / Crate Icons from the unified DevJoob Simulator Icon Pack!
local ICON_CART_1 = "rbxassetid://17368402884" -- DevJoob RNG/Crate
local ICON_CART_2 = "rbxassetid://17368122337" -- DevJoob RNG/Box
local ICON_CART_3 = "rbxassetid://15402855334" -- DevJoob Coins/CoinChest
local ICON_CART_4 = "rbxassetid://15402872439" -- DevJoob Cash/CashChest
local ICON_CART_5 = "rbxassetid://15402896733" -- DevJoob Gems/GemChest

Leaders.Carts = {
	{
		Id = "cart_bronze",
		Order = 1,
		Name = "Vanguard Cart",
		Subtitle = "Tier I • Starter Command Buffs",
		GemCost = 500,
		RobuxPrice = 49,
		RobuxProductId = 0,
		Icon = ICON_CART_1,
		CardTop = Color3.fromRGB(108, 166, 255),
		CardBot = Color3.fromRGB(56, 86, 198),
		BorderColor = Color3.fromRGB(16, 22, 42),
		LeaderIds = { "ldr_iron_cmdr", "ldr_guild_treas", "ldr_swift_capt", "ldr_bounty_ward", "ldr_silver_warlord" },
	},
	{
		Id = "cart_emerald",
		Order = 2,
		Name = "Emerald Cart",
		Subtitle = "Tier II • Strong Economy & Combat",
		GemCost = 2500,
		RobuxPrice = 99,
		RobuxProductId = 0,
		Icon = ICON_CART_2,
		CardTop = Color3.fromRGB(78, 224, 146),
		CardBot = Color3.fromRGB(32, 138, 86),
		BorderColor = Color3.fromRGB(14, 34, 24),
		LeaderIds = { "ldr_emerald_champ", "ldr_merchant_baron", "ldr_gale_marshal", "ldr_relic_hunter", "ldr_verdant_sov" },
	},
	{
		Id = "cart_sapphire",
		Order = 3,
		Name = "Arcane Cart",
		Subtitle = "Tier III • High-Power Royal Buffers",
		GemCost = 15000,
		RobuxPrice = 199,
		RobuxProductId = 0,
		Icon = ICON_CART_3,
		CardTop = Color3.fromRGB(182, 112, 255),
		CardBot = Color3.fromRGB(98, 44, 192),
		BorderColor = Color3.fromRGB(28, 14, 46),
		LeaderIds = { "ldr_frost_gen", "ldr_royal_chanc", "ldr_tempest_adm", "ldr_treasure_arch", "ldr_storm_emp" },
	},
	{
		Id = "cart_crimson",
		Order = 4,
		Name = "Eclipse Cart",
		Subtitle = "Tier IV • Mythic Warlord Multipliers",
		GemCost = 85000,
		RobuxPrice = 349,
		RobuxProductId = 0,
		Icon = ICON_CART_4,
		CardTop = Color3.fromRGB(255, 108, 118),
		CardBot = Color3.fromRGB(178, 36, 56),
		BorderColor = Color3.fromRGB(44, 14, 20),
		LeaderIds = { "ldr_inferno_over", "ldr_blood_tycoon", "ldr_valkyrie_prime", "ldr_abyss_coll", "ldr_demon_monarch" },
	},
	{
		Id = "cart_celestial",
		Order = 5,
		Name = "Celestial Cart",
		Subtitle = "Tier V • Ultimate Divine Sovereigns",
		GemCost = 500000,
		RobuxPrice = 599,
		RobuxProductId = 0,
		Icon = ICON_CART_5,
		CardTop = Color3.fromRGB(255, 224, 92),
		CardBot = Color3.fromRGB(232, 134, 24),
		BorderColor = Color3.fromRGB(46, 26, 10),
		LeaderIds = { "ldr_solar_grand", "ldr_gold_augustus", "ldr_chrono_seraph", "ldr_astral_oracle", "ldr_divine_imp" },
	},
} :: { LeaderCartDef }

type RawLeader = {
	Id: string,
	Name: string,
	CartId: string,
	Rarity: Units.Rarity,
	Chance: number,
	IsBest: boolean,
	ModelUnitId: string,
	Icon: string?,
	Dmg: number?,
	Spd: number?,
	Coin: number?,
	Drop: number?,
	UpgGems: number,
}

local RAW_LEADERS: { RawLeader } = {
	-- CART 1: VANGUARD CART (500 Gems) — 45% / 33.5% / 20% / ★ 1% / ★ 0.5% Chase!
	{ Id = "ldr_iron_cmdr",      Name = "Fire King",               CartId = "cart_bronze",    Rarity = "Rare",      Chance = 45,   IsBest = false, ModelUnitId = "man_at_arms",       Icon = "rbxassetid://97498047225980",  Dmg = 1.25, UpgGems = 200 },
	{ Id = "ldr_guild_treas",    Name = "Frost Empress",           CartId = "cart_bronze",    Rarity = "Rare",      Chance = 33.5, IsBest = false, ModelUnitId = "frost_adept",       Icon = "rbxassetid://75896740430925",  Coin = 1.30, UpgGems = 200 },
	{ Id = "ldr_swift_capt",     Name = "Tempest Overlord",        CartId = "cart_bronze",    Rarity = "Rare",      Chance = 20,   IsBest = false, ModelUnitId = "forest_scout",      Icon = "rbxassetid://137396797660366", Spd = 1.20, UpgGems = 220 },
	{ Id = "ldr_bounty_ward",    Name = "Nightshade Empress",      CartId = "cart_bronze",    Rarity = "Epic",      Chance = 1,    IsBest = false, ModelUnitId = "iron_bulwark",      Icon = "rbxassetid://107641254837984", Drop = 1.25, UpgGems = 280 },
	{ Id = "ldr_silver_warlord", Name = "Overlord Malakor",        CartId = "cart_bronze",    Rarity = "Epic",      Chance = 0.5,  IsBest = true,  ModelUnitId = "silver_vanguard",   Icon = "rbxassetid://86916238135817",  Dmg = 1.35, Spd = 1.25, Coin = 1.40, Drop = 1.30, UpgGems = 380 },

	-- CART 2: EMERALD CART (2,500 Gems) — 45% / 33.5% / 20% / ★ 1% / ★ 0.5% Chase!
	{ Id = "ldr_emerald_champ",  Name = "Poseidon Rex",            CartId = "cart_emerald",   Rarity = "Epic",      Chance = 45,   IsBest = false, ModelUnitId = "iron_duelist",      Icon = "rbxassetid://99494629958185",  Dmg = 1.55, UpgGems = 850 },
	{ Id = "ldr_merchant_baron", Name = "Sylvanus Rex",            CartId = "cart_emerald",   Rarity = "Epic",      Chance = 33.5, IsBest = false, ModelUnitId = "storm_mage",        Icon = "rbxassetid://117987177057650", Coin = 1.65, UpgGems = 850 },
	{ Id = "ldr_gale_marshal",   Name = "Empress Vespera",         CartId = "cart_emerald",   Rarity = "Epic",      Chance = 20,   IsBest = false, ModelUnitId = "falcon_marksman",   Icon = "rbxassetid://105143929315900", Spd = 1.45, UpgGems = 950 },
	{ Id = "ldr_relic_hunter",   Name = "Solaris Imperator",       CartId = "cart_emerald",   Rarity = "Legendary", Chance = 1,    IsBest = false, ModelUnitId = "hex_witch",         Icon = "rbxassetid://135436429635453", Drop = 1.50, UpgGems = 1200 },
	{ Id = "ldr_verdant_sov",    Name = "Cosmos Imperator",        CartId = "cart_emerald",   Rarity = "Legendary", Chance = 0.5,  IsBest = true,  ModelUnitId = "stone_guardian",    Icon = "rbxassetid://94640483347643",  Dmg = 1.75, Spd = 1.50, Coin = 1.80, Drop = 1.60, UpgGems = 1600 },

	-- CART 3: ARCANE CART (15,000 Gems) — 45% / 33.5% / 20% / ★ 1% / ★ 0.5% Chase!
	{ Id = "ldr_frost_gen",      Name = "Anubis Pharaoh",          CartId = "cart_sapphire",  Rarity = "Legendary", Chance = 45,   IsBest = false, ModelUnitId = "dragonslayer",      Icon = "rbxassetid://85027600545374",  Dmg = 2.00, UpgGems = 4500 },
	{ Id = "ldr_royal_chanc",    Name = "Plague Lord Morbus",      CartId = "cart_sapphire",  Rarity = "Legendary", Chance = 33.5, IsBest = false, ModelUnitId = "inferno_archmage",  Icon = "rbxassetid://135768023002161", Coin = 2.15, UpgGems = 4500 },
	{ Id = "ldr_tempest_adm",    Name = "Valkyrie Regina",         CartId = "cart_sapphire",  Rarity = "Legendary", Chance = 20,   IsBest = false, ModelUnitId = "eagle_eye",         Icon = "rbxassetid://87182207361805",  Spd = 1.75, UpgGems = 5000 },
	{ Id = "ldr_treasure_arch",  Name = "Lunar Empress Selene",    CartId = "cart_sapphire",  Rarity = "Mythic",    Chance = 1,    IsBest = false, ModelUnitId = "blood_moon_witch",  Icon = "rbxassetid://105734917383618", Drop = 1.85, UpgGems = 6500 },
	{ Id = "ldr_storm_emp",      Name = "Draco Rex Aurelius",      CartId = "cart_sapphire",  Rarity = "Mythic",    Chance = 0.5,  IsBest = true,  ModelUnitId = "golden_colossus",   Icon = "rbxassetid://113584988296497", Dmg = 2.25, Spd = 1.85, Coin = 2.35, Drop = 2.00, UpgGems = 8500 },

	-- CART 4: ECLIPSE CART (85,000 Gems) — 45% / 33.5% / 20% / ★ 1% / ★ 0.5% Chase!
	{ Id = "ldr_inferno_over",   Name = "Tectonic Imperator Atlas",CartId = "cart_crimson",   Rarity = "Mythic",    Chance = 45,   IsBest = false, ModelUnitId = "godslayer",         Icon = "rbxassetid://140473104816802", Dmg = 2.65, UpgGems = 24000 },
	{ Id = "ldr_blood_tycoon",   Name = "Blood Lord",              CartId = "cart_crimson",   Rarity = "Mythic",    Chance = 33.5, IsBest = false, ModelUnitId = "astral_archon",     Icon = "rbxassetid://109750631174837", Coin = 2.90, UpgGems = 24000 },
	{ Id = "ldr_valkyrie_prime", Name = "Zephyr Rex",              CartId = "cart_crimson",   Rarity = "Mythic",    Chance = 20,   IsBest = false, ModelUnitId = "cosmic_hunter",     Icon = "rbxassetid://123573087863603", Spd = 2.10, UpgGems = 28000 },
	{ Id = "ldr_abyss_coll",     Name = "Aurora Freya",            CartId = "cart_crimson",   Rarity = "Secret",    Chance = 1,    IsBest = false, ModelUnitId = "eclipse_matriarch", Icon = "rbxassetid://108772704224713", Drop = 2.35, UpgGems = 35000 },
	{ Id = "ldr_demon_monarch",  Name = "Time King",               CartId = "cart_crimson",   Rarity = "Secret",    Chance = 0.5,  IsBest = true,  ModelUnitId = "world_bastion",     Icon = "rbxassetid://134115761962111", Dmg = 3.00, Spd = 2.25, Coin = 3.20, Drop = 2.50, UpgGems = 48000 },

	-- CART 5: CELESTIAL CART (500,000 Gems) — 45% / 33.5% / 20% / ★ 1% / ★ 0.5% Chase!
	{ Id = "ldr_solar_grand",    Name = "Steam King",              CartId = "cart_celestial", Rarity = "Secret",    Chance = 45,   IsBest = false, ModelUnitId = "nightfall_knight",  Icon = "rbxassetid://96161277603007",  Dmg = 3.50, UpgGems = 120000 },
	{ Id = "ldr_gold_augustus",  Name = "Necromancer King",        CartId = "cart_celestial", Rarity = "Secret",    Chance = 33.5, IsBest = false, ModelUnitId = "rune_sage",         Icon = "rbxassetid://76275760122732",  Coin = 3.85, UpgGems = 120000 },
	{ Id = "ldr_chrono_seraph",  Name = "Shadow Queen",            CartId = "cart_celestial", Rarity = "Divine",    Chance = 20,   IsBest = false, ModelUnitId = "seraph_archer",     Icon = "rbxassetid://81901539456655",  Spd = 2.50, UpgGems = 150000 },
	{ Id = "ldr_astral_oracle",  Name = "Necromancer Queen",       CartId = "cart_celestial", Rarity = "Divine",    Chance = 1,    IsBest = false, ModelUnitId = "dawn_enchantress",  Icon = "rbxassetid://91441354852487",  Drop = 3.00, UpgGems = 180000 },
	{ Id = "ldr_divine_imp",     Name = "Archon Demigod",          CartId = "cart_celestial", Rarity = "Divine",    Chance = 0.5,  IsBest = true,  ModelUnitId = "sunblade_paladin",  Icon = "rbxassetid://106698847561733", Dmg = 4.20, Spd = 2.75, Coin = 4.50, Drop = 3.25, UpgGems = 240000 },
}

Leaders.List = {} :: { LeaderDef }
Leaders.ById = {} :: { [string]: LeaderDef }
Leaders.CartById = {} :: { [string]: LeaderCartDef }

for _, c in ipairs(Leaders.Carts) do
	Leaders.CartById[c.Id] = c
end

for _, raw in ipairs(RAW_LEADERS) do
	local uDef = Units.ById[raw.ModelUnitId] or Units.List[1]
	local def: LeaderDef = {
		Id = raw.Id,
		Name = raw.Name,
		CartId = raw.CartId,
		Rarity = raw.Rarity,
		Chance = raw.Chance,
		IsBest = raw.IsBest,
		ModelUnitId = uDef.Id,
		Icon = raw.Icon or uDef.Icon,
		BaseDamageMult = raw.Dmg or 1.0,
		BaseSpeedMult = raw.Spd or 1.0,
		BaseCoinMult = raw.Coin or 1.0,
		BaseDropMult = raw.Drop or 1.0,
		UpgradeBaseGems = raw.UpgGems,
		TraitsAllowed = false,
	}
	table.insert(Leaders.List, def)
	Leaders.ById[def.Id] = def
end

-- Scale each active buff bonus by +12% per upgrade level (Lv.1..10)!
local function scaleMult(baseMult: number, level: number): number
	if baseMult <= 1.0001 then return 1.0 end
	local lvl = math.clamp(math.floor(level or 1), 1, Leaders.MAX_LEVEL)
	local bonus = baseMult - 1.0
	local scaled = 1.0 + bonus * (1.0 + (lvl - 1) * 0.12)
	return math.floor(scaled * 100 + 0.5) / 100
end

function Leaders.GetBuffsAtLevel(leaderId: string?, level: number?): LeaderBuffs
	if not leaderId or leaderId == "" then
		return { DamageMult = 1.0, AttackSpeedMult = 1.0, CoinMult = 1.0, DropMult = 1.0 }
	end
	local def = Leaders.ById[leaderId]
	if not def then
		return { DamageMult = 1.0, AttackSpeedMult = 1.0, CoinMult = 1.0, DropMult = 1.0 }
	end
	local lvl = level or 1
	return {
		DamageMult = scaleMult(def.BaseDamageMult, lvl),
		AttackSpeedMult = scaleMult(def.BaseSpeedMult, lvl),
		CoinMult = scaleMult(def.BaseCoinMult, lvl),
		DropMult = scaleMult(def.BaseDropMult, lvl),
	}
end

function Leaders.GetActiveProfileBuffs(profile: any): LeaderBuffs
	if type(profile) ~= "table" then
		return { DamageMult = 1.0, AttackSpeedMult = 1.0, CoinMult = 1.0, DropMult = 1.0 }
	end
	local eqId = profile.EquippedLeaderId
	if type(eqId) ~= "string" or eqId == "" then
		return { DamageMult = 1.0, AttackSpeedMult = 1.0, CoinMult = 1.0, DropMult = 1.0 }
	end
	local owned = if type(profile.OwnedLeaders) == "table" then profile.OwnedLeaders[eqId] else nil
	if not owned then
		return { DamageMult = 1.0, AttackSpeedMult = 1.0, CoinMult = 1.0, DropMult = 1.0 }
	end
	return Leaders.GetBuffsAtLevel(eqId, owned.Level or 1)
end

function Leaders.GetUpgradeGemCost(leaderId: string, currentLevel: number): number
	local def = Leaders.ById[leaderId]
	if not def then return 0 end
	local lvl = math.clamp(math.floor(currentLevel or 1), 1, Leaders.MAX_LEVEL)
	if lvl >= Leaders.MAX_LEVEL then return 0 end
	-- Smooth 1.55x/lvl Gem upgrade curve (rewarding to max Lv.10 without brutal 140x wall!)
	return math.floor(def.UpgradeBaseGems * (1.55 ^ (lvl - 1)) + 0.5)
end

function Leaders.FormatBuffSummary(leaderId: string, level: number?): string
	local b = Leaders.GetBuffsAtLevel(leaderId, level or 1)
	local parts = {}
	if b.DamageMult > 1.001 then table.insert(parts, string.format("%.2fx DMG", b.DamageMult)) end
	if b.AttackSpeedMult > 1.001 then table.insert(parts, string.format("%.2fx SPD", b.AttackSpeedMult)) end
	if b.CoinMult > 1.001 then table.insert(parts, string.format("%.2fx Coins", b.CoinMult)) end
	if b.DropMult > 1.001 then table.insert(parts, string.format("%.2fx Drops", b.DropMult)) end
	return table.concat(parts, " • ")
end

function Leaders.FormatChance(chance: number): string
	if math.abs(chance - math.floor(chance)) < 0.001 then
		return string.format("%d%%", math.floor(chance + 0.5))
	end
	return string.format("%.1f%%", chance)
end

function Leaders.FormatShortTag(leaderId: string): string
	local def = Leaders.ById[leaderId]
	if not def then return "" end
	if def.IsBest then return "ALL BUFFS!" end
	if def.BaseDamageMult > 1.001 then return string.format("%.2fx DMG", def.BaseDamageMult) end
	if def.BaseCoinMult > 1.001 then return string.format("%.2fx COINS", def.BaseCoinMult) end
	if def.BaseSpeedMult > 1.001 then return string.format("%.2fx SPD", def.BaseSpeedMult) end
	if def.BaseDropMult > 1.001 then return string.format("%.2fx DROPS", def.BaseDropMult) end
	return ""
end

function Leaders.RollFromCart(cartId: string): LeaderDef?
	local cart = Leaders.CartById[cartId]
	if not cart then return nil end
	local totalW = 0
	for _, lid in ipairs(cart.LeaderIds) do
		local def = Leaders.ById[lid]
		if def then totalW += def.Chance end
	end
	if totalW <= 0 then return nil end
	local r = math.random() * totalW
	local acc = 0
	for _, lid in ipairs(cart.LeaderIds) do
		local def = Leaders.ById[lid]
		if def then
			acc += def.Chance
			if r <= acc then
				return def
			end
		end
	end
	return Leaders.ById[cart.LeaderIds[1]]
end

-- Boss Gem Drop range per Biome Level (scales nicely to match Leader Cart Gem prices!)
local BOSS_GEMS_BY_BIOME = {
	{ 35, 60 },       -- Lv.1 Emerald Meadow
	{ 95, 150 },      -- Lv.2 Sunstone Desert
	{ 240, 380 },     -- Lv.3 Autumn Woods
	{ 600, 950 },     -- Lv.4 Frostbite Tundra
	{ 1500, 2300 },   -- Lv.5 Cursed Swamp
	{ 3800, 5800 },   -- Lv.6 Crystal Cavern
	{ 9500, 14500 },  -- Lv.7 Molten Caldera
	{ 24000, 36000 }, -- Lv.8 Storm Citadel
	{ 60000, 92000 }, -- Lv.9 Shadow Abyss
	{ 150000, 230000 }, -- Lv.10 Celestial Sanctum
}

function Leaders.GetBossGemRange(bossLevel: number): (number, number)
	local idx = math.clamp(math.floor(bossLevel or 1), 1, #BOSS_GEMS_BY_BIOME)
	local pair = BOSS_GEMS_BY_BIOME[idx]
	return pair[1], pair[2]
end

-- Per-Wave Mini-Boss Gem Drop range (every normal wave 1..9 spawns 1 Mini-Boss that drops Gems!)
local MINIBOSS_GEMS_BY_BIOME = {
	{ 8, 14 },        -- Lv.1 Emerald Meadow
	{ 22, 36 },       -- Lv.2 Sunstone Desert
	{ 55, 90 },       -- Lv.3 Autumn Woods
	{ 140, 225 },     -- Lv.4 Frostbite Tundra
	{ 350, 550 },     -- Lv.5 Cursed Swamp
	{ 880, 1350 },    -- Lv.6 Crystal Cavern
	{ 2200, 3400 },   -- Lv.7 Molten Caldera
	{ 5500, 8500 },   -- Lv.8 Storm Citadel
	{ 14000, 21500 }, -- Lv.9 Shadow Abyss
	{ 35000, 55000 }, -- Lv.10 Celestial Sanctum
}

function Leaders.GetMiniBossGemRange(bossLevel: number): (number, number)
	local idx = math.clamp(math.floor(bossLevel or 1), 1, #MINIBOSS_GEMS_BY_BIOME)
	local pair = MINIBOSS_GEMS_BY_BIOME[idx]
	return pair[1], pair[2]
end

return Leaders
