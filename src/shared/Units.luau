--!strict

export type Rarity = "Common" | "Rare" | "Epic" | "Legendary"

export type UnitDef = {
	Id: string,
	Name: string,
	Title: string,
	Rarity: Rarity,
	Odds: number, -- Percentage out of 100 (all units sum to 100)
	Icon: string, -- Crisp emoji/glyph fallback + color badge
	PrimaryColor: Color3,
	AccentColor: Color3,
	Style: "Ballista" | "Knight" | "Wizard" | "Cannon" | "Brazier" | "King",
	Damage: number,
	Range: number,
	Cooldown: number, -- seconds between attacks
	SplashRadius: number, -- 0 for single-target
	SlowFactor: number, -- 0 for none, e.g. 0.35 = 35% slow
	SlowDuration: number,
	UpgradeBaseCost: number,
	Description: string,
}

local Units = {}

Units.RarityColors = {
	Common = Color3.fromRGB(162, 176, 196),
	Rare = Color3.fromRGB(64, 168, 255),
	Epic = Color3.fromRGB(190, 92, 255),
	Legendary = Color3.fromRGB(255, 196, 48),
}

Units.List = {
	{
		Id = "archer",
		Name = "Ballista",
		Title = "Pixel Ballista",
		Rarity = "Common",
		Odds = 42.0,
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
		Description = "Fast wooden ballista that fires sharp bolts at single enemies.",
	},
	{
		Id = "knight",
		Name = "Stud Knight",
		Title = "Classic Knight",
		Rarity = "Common",
		Odds = 28.0,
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
		Description = "Sturdy stud knight who cleaves nearby enemies with heavy slashes.",
	},
	{
		Id = "frost_mage",
		Name = "Frost Wizard",
		Title = "Ice Staff Mage",
		Rarity = "Rare",
		Odds = 14.0,
		Icon = "❄️",
		PrimaryColor = Color3.fromRGB(66, 168, 255),
		AccentColor = Color3.fromRGB(152, 236, 255),
		Style = "Wizard",
		Damage = 22,
		Range = 24,
		Cooldown = 1.0,
		SplashRadius = 6,
		SlowFactor = 0.35,
		SlowDuration = 2.2,
		UpgradeBaseCost = 85,
		Description = "Casts frost orbs that splash and slow enemies by 35%.",
	},
	{
		Id = "cannon",
		Name = "Brick Cannon",
		Title = "Heavy Bombard",
		Rarity = "Rare",
		Odds = 10.0,
		Icon = "💣",
		PrimaryColor = Color3.fromRGB(76, 82, 94),
		AccentColor = Color3.fromRGB(255, 134, 52),
		Style = "Cannon",
		Damage = 48,
		Range = 21,
		Cooldown = 1.55,
		SplashRadius = 11,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 95,
		Description = "Launches explosive cannonballs dealing massive AoE splash damage.",
	},
	{
		Id = "pyro_brazier",
		Name = "Pyro Brazier",
		Title = "Inferno Shrine",
		Rarity = "Epic",
		Odds = 4.5,
		Icon = "🔥",
		PrimaryColor = Color3.fromRGB(255, 108, 36),
		AccentColor = Color3.fromRGB(255, 220, 68),
		Style = "Brazier",
		Damage = 36,
		Range = 20,
		Cooldown = 0.72,
		SplashRadius = 9,
		SlowFactor = 0,
		SlowDuration = 0,
		UpgradeBaseCost = 120,
		Description = "Blazing fire shrine that rapidly scorches groups of enemies.",
	},
	{
		Id = "arcane_king",
		Name = "Arcane King",
		Title = "Sky Citadel Lord",
		Rarity = "Legendary",
		Odds = 1.5,
		Icon = "👑",
		PrimaryColor = Color3.fromRGB(255, 198, 48),
		AccentColor = Color3.fromRGB(216, 104, 255),
		Style = "King",
		Damage = 78,
		Range = 30,
		Cooldown = 0.75,
		SplashRadius = 10,
		SlowFactor = 0.25,
		SlowDuration = 1.5,
		UpgradeBaseCost = 160,
		Description = "Legendary sky monarch raining devastating arcane blasts across the map.",
	},
} :: { UnitDef }

Units.ById = {} :: { [string]: UnitDef }
for _, unit in ipairs(Units.List) do
	Units.ById[unit.Id] = unit
end

function Units.GetStatsAtLevel(unitId: string, level: number)
	local def = Units.ById[unitId]
	local lvl = math.max(1, level)
	local dmgMult = 1 + (lvl - 1) * 0.55
	local rangeBonus = (lvl - 1) * 2.5
	local cdMult = math.max(0.55, 1 - (lvl - 1) * 0.1)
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

function Units.RollGacha(luckMult: number?): UnitDef
	local luck = math.max(1, luckMult or 1)
	local totalWeight = 0
	local weights = {}
	for i, unit in ipairs(Units.List) do
		local boost = 1
		if unit.Rarity == "Rare" then
			boost = 1 + (luck - 1) * 0.25
		elseif unit.Rarity == "Epic" then
			boost = 1 + (luck - 1) * 0.55
		elseif unit.Rarity == "Legendary" then
			boost = 1 + (luck - 1) * 0.85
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

return Units
