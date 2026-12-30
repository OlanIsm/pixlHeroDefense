--!strict

-- Alchemy Traits System (Hero-only enchantments! Leaders cannot receive Traits.)
-- Rolled at the Lobby Alchemy Zone Enchanting Table using Trait Crystals.
-- Top Chase Trait: "All for One" (0.5%) -> 3x Damage, 3x Attack Speed, 3x Range,
-- limited to ONLY 1 copy of that same hero (UnitId) deployed in battle at a time!

export type TraitDef = {
	Id: string,
	Name: string,
	Tier: "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic",
	Chance: number,          -- Exact percentage (sums to 100.0%)
	DamageMult: number,      -- 1.0 = no bonus; 3.0 = 3x Damage!
	SpeedMult: number,       -- 1.0 = no bonus; 3.0 = 3x Attack Speed (Cooldown / 3)!
	RangeMult: number,       -- 1.0 = no bonus; 3.0 = 3x Range!
	UniquePerUnitType: boolean, -- True for All for One: only 1 copy of this UnitId allowed in battle!
	Color: Color3,
	TopColor: Color3,
	BottomColor: Color3,
	ShortDesc: string,
}

local Traits = {}

Traits.CRYSTAL_ICON = "rbxassetid://139995560098502" -- Custom uploaded Trait Reroll Crystal PNG!
Traits.CRYSTAL_NAME = "Trait Crystal"
Traits.REROLL_COST = 1 -- 1 Trait Crystal per reroll

Traits.List = {
	{
		Id = "strength_1",
		Name = "Strength I",
		Tier = "Common",
		Chance = 20.0,
		DamageMult = 1.10,
		SpeedMult = 1.00,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(255, 134, 114),
		TopColor = Color3.fromRGB(168, 86, 78),
		BottomColor = Color3.fromRGB(112, 48, 44),
		ShortDesc = "+10% DMG",
	},
	{
		Id = "dexterity_1",
		Name = "Dexterity I",
		Tier = "Common",
		Chance = 20.0,
		DamageMult = 1.00,
		SpeedMult = 1.10,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(122, 232, 186),
		TopColor = Color3.fromRGB(72, 156, 128),
		BottomColor = Color3.fromRGB(42, 102, 84),
		ShortDesc = "+10% SPD",
	},
	{
		Id = "range_1",
		Name = "Range I",
		Tier = "Common",
		Chance = 20.0,
		DamageMult = 1.00,
		SpeedMult = 1.00,
		RangeMult = 1.12,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(128, 206, 255),
		TopColor = Color3.fromRGB(74, 136, 186),
		BottomColor = Color3.fromRGB(44, 88, 132),
		ShortDesc = "+12% RNG",
	},
	{
		Id = "strength_2",
		Name = "Strength II",
		Tier = "Uncommon",
		Chance = 10.0,
		DamageMult = 1.22,
		SpeedMult = 1.00,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(255, 112, 92),
		TopColor = Color3.fromRGB(218, 78, 62),
		BottomColor = Color3.fromRGB(148, 38, 32),
		ShortDesc = "+22% DMG",
	},
	{
		Id = "dexterity_2",
		Name = "Dexterity II",
		Tier = "Uncommon",
		Chance = 10.0,
		DamageMult = 1.00,
		SpeedMult = 1.20,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(92, 246, 152),
		TopColor = Color3.fromRGB(58, 198, 112),
		BottomColor = Color3.fromRGB(32, 132, 68),
		ShortDesc = "+20% SPD",
	},
	{
		Id = "range_2",
		Name = "Range II",
		Tier = "Uncommon",
		Chance = 8.0,
		DamageMult = 1.00,
		SpeedMult = 1.00,
		RangeMult = 1.24,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(86, 212, 255),
		TopColor = Color3.fromRGB(48, 168, 228),
		BottomColor = Color3.fromRGB(26, 108, 168),
		ShortDesc = "+24% RNG",
	},
	{
		Id = "strength_3",
		Name = "Strength III",
		Tier = "Rare",
		Chance = 4.0,
		DamageMult = 1.40,
		SpeedMult = 1.00,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(255, 86, 72),
		TopColor = Color3.fromRGB(244, 68, 58),
		BottomColor = Color3.fromRGB(172, 24, 24),
		ShortDesc = "+40% DMG",
	},
	{
		Id = "dexterity_3",
		Name = "Dexterity III",
		Tier = "Rare",
		Chance = 3.0,
		DamageMult = 1.00,
		SpeedMult = 1.35,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(78, 255, 198),
		TopColor = Color3.fromRGB(42, 214, 168),
		BottomColor = Color3.fromRGB(20, 138, 108),
		ShortDesc = "+35% SPD",
	},
	{
		Id = "range_3",
		Name = "Range III",
		Tier = "Rare",
		Chance = 2.0,
		DamageMult = 1.00,
		SpeedMult = 1.00,
		RangeMult = 1.38,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(98, 188, 255),
		TopColor = Color3.fromRGB(58, 148, 248),
		BottomColor = Color3.fromRGB(28, 86, 188),
		ShortDesc = "+38% RNG",
	},
	{
		Id = "titan",
		Name = "Titan",
		Tier = "Epic",
		Chance = 1.5,
		DamageMult = 1.65,
		SpeedMult = 1.00,
		RangeMult = 1.20,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(214, 132, 255),
		TopColor = Color3.fromRGB(176, 78, 246),
		BottomColor = Color3.fromRGB(108, 34, 184),
		ShortDesc = "+65% DMG, +20% RNG",
	},
	{
		Id = "phantom",
		Name = "Phantom",
		Tier = "Legendary",
		Chance = 1.0,
		DamageMult = 1.55,
		SpeedMult = 1.45,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		Color = Color3.fromRGB(255, 224, 78),
		TopColor = Color3.fromRGB(255, 206, 52),
		BottomColor = Color3.fromRGB(224, 122, 18),
		ShortDesc = "+55% DMG, +45% SPD",
	},
	{
		Id = "all_for_one",
		Name = "All for One",
		Tier = "Mythic",
		Chance = 0.5,
		DamageMult = 3.00,
		SpeedMult = 3.00,
		RangeMult = 3.00,
		UniquePerUnitType = true,
		Color = Color3.fromRGB(255, 96, 178),
		TopColor = Color3.fromRGB(255, 86, 168),
		BottomColor = Color3.fromRGB(148, 32, 228),
		ShortDesc = "3x DMG, 3x SPD, 3x RNG (1/Hero)",
	},
} :: { TraitDef }

Traits.ById = {} :: { [string]: TraitDef }
local totalWeight = 0
for _, t in ipairs(Traits.List) do
	Traits.ById[t.Id] = t
	totalWeight += t.Chance
end

local rng = Random.new()

function Traits.Roll(): TraitDef
	local r = rng:NextNumber() * totalWeight
	local acc = 0
	for _, t in ipairs(Traits.List) do
		acc += t.Chance
		if r <= acc then
			return t
		end
	end
	return Traits.List[1]
end

function Traits.Get(traitId: string?): TraitDef?
	if type(traitId) ~= "string" or traitId == "" then
		return nil
	end
	return Traits.ById[traitId]
end

function Traits.ApplyToStats(stats: {
	Damage: number,
	Range: number,
	Cooldown: number,
	SplashRadius: number,
	SlowFactor: number,
	SlowDuration: number,
	UpgradeCost: number,
}, traitId: string?)
	local t = Traits.Get(traitId)
	if not t then
		return stats
	end
	return {
		Damage = math.max(1, math.floor(stats.Damage * t.DamageMult + 0.5)),
		Range = math.floor(stats.Range * t.RangeMult * 10 + 0.5) / 10,
		Cooldown = math.max(0.10, stats.Cooldown / t.SpeedMult),
		SplashRadius = stats.SplashRadius,
		SlowFactor = stats.SlowFactor,
		SlowDuration = stats.SlowDuration,
		UpgradeCost = stats.UpgradeCost,
	}
end

function Traits.FormatChance(chance: number): string
	if math.abs(chance - math.floor(chance)) < 0.001 then
		return string.format("%d%%", math.floor(chance + 0.5))
	end
	return string.format("%.1f%%", chance)
end

return Traits
