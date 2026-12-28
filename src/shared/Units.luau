--!strict

export type Rarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Secret"

export type UnitStyle =
	"Ballista" | "Knight" | "Scout" | "Spearman" | "Wizard" | "Cannon"
	| "Brazier" | "Storm" | "King" | "Paladin" | "Reaper" | "Dragon"
	| "Celestial" | "Glitch"

export type UnitDef = {
	Id: string,
	Name: string,
	Title: string,
	Rarity: Rarity,
	Odds: number,
	BasePrice: number, -- Coins to buy Lv.1 hero from a rolled pedestal (scales with Level!)
	Icon: string,
	PrimaryColor: Color3,
	AccentColor: Color3,
	Style: UnitStyle,
	Damage: number,
	Range: number,
	Cooldown: number,
	SplashRadius: number,
	SlowFactor: number,
	SlowDuration: number,
	UpgradeBaseCost: number,
	Description: string,
}

local Units = {}

Units.RarityOrder = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Secret",
} :: { Rarity }

Units.RarityRank = {
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
	Mythic = 6,
	Secret = 7,
} :: { [string]: number }

Units.RarityColors = {
	Common = Color3.fromRGB(168, 182, 202),
	Uncommon = Color3.fromRGB(82, 224, 102),
	Rare = Color3.fromRGB(64, 174, 255),
	Epic = Color3.fromRGB(196, 94, 255),
	Legendary = Color3.fromRGB(255, 198, 48),
	Mythic = Color3.fromRGB(255, 62, 122),
	Secret = Color3.fromRGB(40, 246, 232),
} :: { [string]: Color3 }

Units.List = {
	-- COMMON
	{
		Id = "archer",
		Name = "Pixel Ranger",
		Title = "Woodland Bow",
		Rarity = "Common",
		Odds = 30.0,
		BasePrice = 50,
		Icon = "🏹",
		PrimaryColor = Color3.fromRGB(168, 108, 56),
		AccentColor = Color3.fromRGB(232, 198, 118),
		Style = "Ballista",
		Damage = 18,
		Range = 22,
		Cooldown = 0.65,
		SplashRadius = 0,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 60,
		Description = "Agile woodland archer firing crisp bolts at single targets.",
	},
	{
		Id = "knight",
		Name = "Stud Knight",
		Title = "Classic Squire",
		Rarity = "Common",
		Odds = 24.0,
		BasePrice = 75,
		Icon = "⚔️",
		PrimaryColor = Color3.fromRGB(92, 146, 224),
		AccentColor = Color3.fromRGB(224, 232, 245),
		Style = "Knight",
		Damage = 32,
		Range = 15,
		Cooldown = 0.85,
		SplashRadius = 5,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 65,
		Description = "Sturdy stud knight who cleaves nearby foes with heavy slashes.",
	},

	-- UNCOMMON
	{
		Id = "emerald_scout",
		Name = "Emerald Scout",
		Title = "Twin Blades",
		Rarity = "Uncommon",
		Odds = 14.0,
		BasePrice = 150,
		Icon = "🗡️",
		PrimaryColor = Color3.fromRGB(54, 178, 86),
		AccentColor = Color3.fromRGB(152, 246, 148),
		Style = "Scout",
		Damage = 26,
		Range = 17,
		Cooldown = 0.45,
		SplashRadius = 0,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 75,
		Description = "Blazing-fast twin-dagger scout who shreds enemies rapidly.",
	},
	{
		Id = "iron_guard",
		Name = "Iron Guard",
		Title = "Halberd Sentinel",
		Rarity = "Uncommon",
		Odds = 11.0,
		BasePrice = 190,
		Icon = "🛡️",
		PrimaryColor = Color3.fromRGB(118, 134, 158),
		AccentColor = Color3.fromRGB(224, 172, 74),
		Style = "Spearman",
		Damage = 44,
		Range = 18,
		Cooldown = 0.95,
		SplashRadius = 6,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 80,
		Description = "Armored halberd sentinel guarding the lane with wide sweeps.",
	},

	-- RARE
	{
		Id = "frost_mage",
		Name = "Frost Wizard",
		Title = "Ice Staff Mage",
		Rarity = "Rare",
		Odds = 7.5,
		BasePrice = 380,
		Icon = "❄️",
		PrimaryColor = Color3.fromRGB(66, 168, 255),
		AccentColor = Color3.fromRGB(152, 236, 255),
		Style = "Wizard",
		Damage = 34,
		Range = 24,
		Cooldown = 0.95,
		SplashRadius = 7,
		SlowFactor = 0.35,
		SlowDuration = 2.2,
		UpgradeBaseCost = 95,
		Description = "Casts frost orbs that splash and slow enemies by 35%.",
	},
	{
		Id = "cannon",
		Name = "Siege Lord",
		Title = "Heavy Bombard",
		Rarity = "Rare",
		Odds = 5.5,
		BasePrice = 480,
		Icon = "💣",
		PrimaryColor = Color3.fromRGB(76, 82, 94),
		AccentColor = Color3.fromRGB(255, 134, 52),
		Style = "Cannon",
		Damage = 64,
		Range = 22,
		Cooldown = 1.4,
		SplashRadius = 11,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 105,
		Description = "Smashes crowds with massive explosive shockwaves.",
	},

	-- EPIC
	{
		Id = "pyro_brazier",
		Name = "Flame Baron",
		Title = "Inferno Warlord",
		Rarity = "Epic",
		Odds = 3.2,
		BasePrice = 1100,
		Icon = "🔥",
		PrimaryColor = Color3.fromRGB(224, 62, 40),
		AccentColor = Color3.fromRGB(255, 208, 62),
		Style = "Brazier",
		Damage = 78,
		Range = 21,
		Cooldown = 0.72,
		SplashRadius = 10,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 140,
		Description = "Horned fire baron scorching waves with a blazing magma axe.",
	},
	{
		Id = "storm_sniper",
		Name = "Storm Sniper",
		Title = "Volt Marksman",
		Rarity = "Epic",
		Odds = 2.1,
		BasePrice = 1450,
		Icon = "⚡",
		PrimaryColor = Color3.fromRGB(84, 58, 178),
		AccentColor = Color3.fromRGB(112, 232, 255),
		Style = "Storm",
		Damage = 112,
		Range = 32,
		Cooldown = 0.85,
		SplashRadius = 5,
		SlowFactor = 0.2,
		SlowDuration = 1.2,
		UpgradeBaseCost = 160,
		Description = "Long-range lightning marksman snapping volt bolts across the map.",
	},

	-- LEGENDARY
	{
		Id = "arcane_king",
		Name = "Arcane King",
		Title = "Sky Citadel Lord",
		Rarity = "Legendary",
		Odds = 1.2,
		BasePrice = 3500,
		Icon = "👑",
		PrimaryColor = Color3.fromRGB(255, 198, 48),
		AccentColor = Color3.fromRGB(216, 104, 255),
		Style = "King",
		Damage = 165,
		Range = 30,
		Cooldown = 0.72,
		SplashRadius = 11,
		SlowFactor = 0.25,
		SlowDuration = 1.6,
		UpgradeBaseCost = 220,
		Description = "Legendary sky monarch raining devastating arcane slashes.",
	},
	{
		Id = "solar_paladin",
		Name = "Solar Paladin",
		Title = "Dawn Champion",
		Rarity = "Legendary",
		Odds = 0.8,
		BasePrice = 4500,
		Icon = "☀️",
		PrimaryColor = Color3.fromRGB(255, 224, 92),
		AccentColor = Color3.fromRGB(255, 128, 36),
		Style = "Paladin",
		Damage = 210,
		Range = 26,
		Cooldown = 0.82,
		SplashRadius = 13,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 250,
		Description = "Golden winged champion shattering waves with radiant sun strikes.",
	},

	-- MYTHIC
	{
		Id = "void_reaper",
		Name = "Void Reaper",
		Title = "Abyssal Scythe",
		Rarity = "Mythic",
		Odds = 0.42,
		BasePrice = 12500,
		Icon = "🌙",
		PrimaryColor = Color3.fromRGB(48, 22, 86),
		AccentColor = Color3.fromRGB(255, 58, 168),
		Style = "Reaper",
		Damage = 380,
		Range = 28,
		Cooldown = 0.62,
		SplashRadius = 14,
		SlowFactor = 0.4,
		SlowDuration = 2.0,
		UpgradeBaseCost = 380,
		Description = "Mythic abyssal reaper harvesting entire waves with void arcs.",
	},
	{
		Id = "dragon_lord",
		Name = "Dragon Lord",
		Title = "Crimson Wyrm",
		Rarity = "Mythic",
		Odds = 0.22,
		BasePrice = 16000,
		Icon = "🐉",
		PrimaryColor = Color3.fromRGB(168, 22, 42),
		AccentColor = Color3.fromRGB(255, 168, 38),
		Style = "Dragon",
		Damage = 480,
		Range = 32,
		Cooldown = 0.70,
		SplashRadius = 16,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 420,
		Description = "Winged dragon sovereign unleashing molten firestorms.",
	},

	-- SECRET
	{
		Id = "celestial_emperor",
		Name = "Celestial Emperor",
		Title = "Astral Sovereign",
		Rarity = "Secret",
		Odds = 0.045,
		BasePrice = 48000,
		Icon = "✨",
		PrimaryColor = Color3.fromRGB(36, 44, 86),
		AccentColor = Color3.fromRGB(64, 248, 236),
		Style = "Celestial",
		Damage = 950,
		Range = 38,
		Cooldown = 0.55,
		SplashRadius = 18,
		SlowFactor = 0.45,
		SlowDuration = 2.5,
		UpgradeBaseCost = 800,
		Description = "Ultra-rare astral sovereign bending starlight to obliterate foes.",
	},
	{
		Id = "glitch_overlord",
		Name = "Glitch Overlord",
		Title = "Zero-Day Entity",
		Rarity = "Secret",
		Odds = 0.015,
		BasePrice = 65000,
		Icon = "💠",
		PrimaryColor = Color3.fromRGB(18, 22, 32),
		AccentColor = Color3.fromRGB(48, 255, 214),
		Style = "Glitch",
		Damage = 1350,
		Range = 42,
		Cooldown = 0.48,
		SplashRadius = 20,
		SlowFactor = 0.5,
		SlowDuration = 3.0,
		UpgradeBaseCost = 1000,
		Description = "Mythical glitched entity warping reality itself on your plot.",
	},
} :: { UnitDef }

Units.ById = {} :: { [string]: UnitDef }
for _, unit in ipairs(Units.List) do
	Units.ById[unit.Id] = unit
end

function Units.GetStatsAtLevel(unitId: string, level: number)
	local def = Units.ById[unitId] or Units.List[1]
	local lvl = math.max(1, level)
	local dmgMult = 1 + (lvl - 1) * 0.55
	local rangeBonus = (lvl - 1) * 2.0
	local cdMult = math.max(0.55, 1 - (lvl - 1) * 0.06)
	local upgradeCost = math.floor(def.UpgradeBaseCost * (1 + (lvl - 1) * 0.75))
	return {
		Damage = math.floor(def.Damage * dmgMult),
		Range = def.Range + rangeBonus,
		Cooldown = def.Cooldown * cdMult,
		SplashRadius = def.SplashRadius,
		SlowFactor = def.SlowFactor,
		SlowDuration = def.SlowDuration,
		UpgradeCost = upgradeCost,
	}
end

-- Price to claim/buy a hero rolled on a plot pedestal (scales by Rarity BasePrice AND rolled Level!)
function Units.GetBuyPrice(unitId: string, level: number): number
	local def = Units.ById[unitId] or Units.List[1]
	local lvl = math.max(1, math.floor(level))
	return math.floor(def.BasePrice * (1 + (lvl - 1) * 0.45))
end

function Units.RollGacha(luckMult: number?): UnitDef
	local luck = math.max(1, luckMult or 1)
	local totalWeight = 0
	local weights = {}
	for i, unit in ipairs(Units.List) do
		local boost = 1
		if unit.Rarity == "Uncommon" then
			boost = 1 + (luck - 1) * 0.12
		elseif unit.Rarity == "Rare" then
			boost = 1 + (luck - 1) * 0.28
		elseif unit.Rarity == "Epic" then
			boost = 1 + (luck - 1) * 0.55
		elseif unit.Rarity == "Legendary" then
			boost = 1 + (luck - 1) * 0.90
		elseif unit.Rarity == "Mythic" then
			boost = 1 + (luck - 1) * 1.25
		elseif unit.Rarity == "Secret" then
			boost = 1 + (luck - 1) * 1.65
		end
		local w = unit.Odds * boost
		weights[i] = w
		totalWeight += w
	end

	local roll = math.random() * totalWeight
	local cumulative = 0
	for i, unit in ipairs(Units.List) do
		cumulative += weights[i]
		if roll <= cumulative then
			return unit
		end
	end
	return Units.List[1]
end

-- Rolls both a hero and a random starting Level (1..5+, nudged upward by LuckLevel!)
function Units.RollHeroWithLevel(luckMult: number?): (UnitDef, number)
	local luck = math.max(1, luckMult or 1)
	local unit = Units.RollGacha(luck)
	local maxBonus = math.min(6, math.floor((luck - 1) * 0.5))
	local roll = math.random()
	local lvl = 1
	if roll > 0.94 then
		lvl = 4 + math.random(0, maxBonus)
	elseif roll > 0.80 then
		lvl = 3 + math.random(0, math.min(3, maxBonus))
	elseif roll > 0.52 then
		lvl = 2 + math.random(0, math.min(2, maxBonus))
	else
		lvl = 1 + math.random(0, math.min(1, maxBonus))
	end
	return unit, lvl
end

return Units
