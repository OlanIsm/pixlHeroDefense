--!strict

-- Clustered Alchemy Traits System (Hero-only enchantments; Backpack heroes only!)
-- Tier Clusters & Outlines:
--  * Common    (50%  ÷ 3 = 16.67% each) -> Grey Outline   (Strength I, Dexterity I, Range I)
--  * Uncommon  (20%  ÷ 3 =  6.67% each) -> Green Outline  (Strength II, Dexterity II, Range II)
--  * Rare      (10%  ÷ 3 =  3.33% each) -> Blue Outline   (Strength III, Dexterity III, Range III)
--  * Legendary ( 5%  ÷ 3 =  1.67% each) -> Yellow Outline (Titan, Phantom, Sharp Eye)
--  * Mythic    ( 1%  reserved for upcoming Mythic traits!)
--  * Secret    (0.1% ÷ 1 =  0.10%     ) -> Animated Black & White Glossy "Slash Shing" Outline (All for One!)

export type TraitTier = "Common" | "Uncommon" | "Rare" | "Legendary" | "Mythic" | "Secret"

export type TraitDef = {
	Id: string,
	Name: string,
	Tier: TraitTier,
	Chance: number,             -- Exact per-trait percentage (ClusterChance / CountInCluster)
	DamageMult: number,         -- 1.0 = no bonus; 3.0 = 3x Damage!
	SpeedMult: number,          -- 1.0 = no bonus; 3.0 = 3x Attack Speed (Cooldown / 3)!
	RangeMult: number,          -- 1.0 = no bonus; 3.0 = 3x Range!
	UniquePerUnitType: boolean, -- True for All for One: only 1 copy of this UnitId allowed in battle!
	IsSecretShing: boolean,     -- True for Secret black-white glossy animated slash-shing outline!
	Color: Color3,              -- Border outline & text accent color
	TopColor: Color3,
	BottomColor: Color3,
	ShortDesc: string,
}

local Traits = {}

Traits.CRYSTAL_ICON = "rbxassetid://139995560098502" -- Custom uploaded Trait Reroll Crystal PNG!
Traits.CRYSTAL_NAME = "Trait Crystal"
Traits.REROLL_COST = 1

Traits.TierClusterChances = {
	Common = 50.0,
	Uncommon = 20.0,
	Rare = 10.0,
	Legendary = 5.0,
	Mythic = 1.0, -- Reserved for future Mythic traits
	Secret = 0.1,
}

-- Tier border & card palettes matching exact requested cluster colors!
local GREY_OUTLINE   = Color3.fromRGB(186, 194, 210)
local GREEN_OUTLINE  = Color3.fromRGB(82, 242, 114)
local BLUE_OUTLINE   = Color3.fromRGB(74, 184, 255)
local YELLOW_OUTLINE = Color3.fromRGB(255, 222, 62)
local SECRET_OUTLINE = Color3.fromRGB(246, 248, 255)

Traits.List = {
	-- COMMON CLUSTER (50% / 3 = 16.67% each) — Grey Outline
	{
		Id = "strength_1",
		Name = "Strength I",
		Tier = "Common",
		Chance = 50.0 / 3,
		DamageMult = 1.10,
		SpeedMult = 1.00,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = GREY_OUTLINE,
		TopColor = Color3.fromRGB(122, 130, 148),
		BottomColor = Color3.fromRGB(72, 78, 94),
		ShortDesc = "+10% Damage",
	},
	{
		Id = "dexterity_1",
		Name = "Dexterity I",
		Tier = "Common",
		Chance = 50.0 / 3,
		DamageMult = 1.00,
		SpeedMult = 1.10,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = GREY_OUTLINE,
		TopColor = Color3.fromRGB(122, 130, 148),
		BottomColor = Color3.fromRGB(72, 78, 94),
		ShortDesc = "+10% Attack Speed",
	},
	{
		Id = "range_1",
		Name = "Range I",
		Tier = "Common",
		Chance = 50.0 / 3,
		DamageMult = 1.00,
		SpeedMult = 1.00,
		RangeMult = 1.12,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = GREY_OUTLINE,
		TopColor = Color3.fromRGB(122, 130, 148),
		BottomColor = Color3.fromRGB(72, 78, 94),
		ShortDesc = "+12% Range",
	},

	-- UNCOMMON CLUSTER (20% / 3 = 6.67% each) — Green Outline
	{
		Id = "strength_2",
		Name = "Strength II",
		Tier = "Uncommon",
		Chance = 20.0 / 3,
		DamageMult = 1.22,
		SpeedMult = 1.00,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = GREEN_OUTLINE,
		TopColor = Color3.fromRGB(58, 198, 96),
		BottomColor = Color3.fromRGB(28, 122, 54),
		ShortDesc = "+22% Damage",
	},
	{
		Id = "dexterity_2",
		Name = "Dexterity II",
		Tier = "Uncommon",
		Chance = 20.0 / 3,
		DamageMult = 1.00,
		SpeedMult = 1.20,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = GREEN_OUTLINE,
		TopColor = Color3.fromRGB(58, 198, 96),
		BottomColor = Color3.fromRGB(28, 122, 54),
		ShortDesc = "+20% Attack Speed",
	},
	{
		Id = "range_2",
		Name = "Range II",
		Tier = "Uncommon",
		Chance = 20.0 / 3,
		DamageMult = 1.00,
		SpeedMult = 1.00,
		RangeMult = 1.24,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = GREEN_OUTLINE,
		TopColor = Color3.fromRGB(58, 198, 96),
		BottomColor = Color3.fromRGB(28, 122, 54),
		ShortDesc = "+24% Range",
	},

	-- RARE CLUSTER (10% / 3 = 3.33% each) — Blue Outline
	{
		Id = "strength_3",
		Name = "Strength III",
		Tier = "Rare",
		Chance = 10.0 / 3,
		DamageMult = 1.40,
		SpeedMult = 1.00,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = BLUE_OUTLINE,
		TopColor = Color3.fromRGB(56, 152, 246),
		BottomColor = Color3.fromRGB(24, 82, 186),
		ShortDesc = "+40% Damage",
	},
	{
		Id = "dexterity_3",
		Name = "Dexterity III",
		Tier = "Rare",
		Chance = 10.0 / 3,
		DamageMult = 1.00,
		SpeedMult = 1.35,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = BLUE_OUTLINE,
		TopColor = Color3.fromRGB(56, 152, 246),
		BottomColor = Color3.fromRGB(24, 82, 186),
		ShortDesc = "+35% Attack Speed",
	},
	{
		Id = "range_3",
		Name = "Range III",
		Tier = "Rare",
		Chance = 10.0 / 3,
		DamageMult = 1.00,
		SpeedMult = 1.00,
		RangeMult = 1.38,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = BLUE_OUTLINE,
		TopColor = Color3.fromRGB(56, 152, 246),
		BottomColor = Color3.fromRGB(24, 82, 186),
		ShortDesc = "+38% Range",
	},

	-- LEGENDARY CLUSTER (5% / 3 = 1.67% each) — Yellow-Gold Outline
	{
		Id = "titan",
		Name = "Titan",
		Tier = "Legendary",
		Chance = 5.0 / 3,
		DamageMult = 1.65,
		SpeedMult = 1.00,
		RangeMult = 1.20,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = YELLOW_OUTLINE,
		TopColor = Color3.fromRGB(255, 208, 48),
		BottomColor = Color3.fromRGB(218, 126, 16),
		ShortDesc = "+65% Damage, +20% Range",
	},
	{
		Id = "phantom",
		Name = "Phantom",
		Tier = "Legendary",
		Chance = 5.0 / 3,
		DamageMult = 1.55,
		SpeedMult = 1.45,
		RangeMult = 1.00,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = YELLOW_OUTLINE,
		TopColor = Color3.fromRGB(255, 208, 48),
		BottomColor = Color3.fromRGB(218, 126, 16),
		ShortDesc = "+55% Damage, +45% Attack Speed",
	},
	{
		Id = "sharp_eye",
		Name = "Sharp Eye",
		Tier = "Legendary",
		Chance = 5.0 / 3,
		DamageMult = 1.45,
		SpeedMult = 1.00,
		RangeMult = 1.50,
		UniquePerUnitType = false,
		IsSecretShing = false,
		Color = YELLOW_OUTLINE,
		TopColor = Color3.fromRGB(255, 208, 48),
		BottomColor = Color3.fromRGB(218, 126, 16),
		ShortDesc = "+45% Damage, +50% Range",
	},

	-- SECRET CLUSTER (0.1% / 1 = 0.1%) — Animated Glossy Black & White "Slash Shing" Outline!
	{
		Id = "all_for_one",
		Name = "All for One",
		Tier = "Secret",
		Chance = 0.1,
		DamageMult = 3.00,
		SpeedMult = 3.00,
		RangeMult = 3.00,
		UniquePerUnitType = true,
		IsSecretShing = true,
		Color = SECRET_OUTLINE,
		TopColor = Color3.fromRGB(36, 38, 46),
		BottomColor = Color3.fromRGB(10, 10, 14),
		ShortDesc = "3x DMG, 3x SPD, 3x RNG (1 per Hero)",
	},
} :: { TraitDef }

Traits.ById = {} :: { [string]: TraitDef }
local nonCommonDesc: { TraitDef } = {}
local commonPool: { TraitDef } = {}

for _, t in ipairs(Traits.List) do
	Traits.ById[t.Id] = t
	if t.Tier == "Common" then
		table.insert(commonPool, t)
	end
end
for i = #Traits.List, 1, -1 do
	local t = Traits.List[i]
	if t.Tier ~= "Common" then
		table.insert(nonCommonDesc, t)
	end
end

local rng = Random.new()

-- Exact cluster rolling out of 100%:
-- Secret = literal 0.1%, Legendary = literal 5%, Rare = literal 10%, Uncommon = literal 20%,
-- remaining probability lands evenly across the Common cluster (so adding Mythic 1% later never shifts other tiers!)
function Traits.Roll(): TraitDef
	local r = rng:NextNumber() * 100.0
	local acc = 0.0
	for _, t in ipairs(nonCommonDesc) do
		acc += t.Chance
		if r < acc then
			return t
		end
	end
	return commonPool[rng:NextInteger(1, math.max(1, #commonPool))] or Traits.List[1]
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
	if chance < 1.0 then
		return string.format("%.1f%%", chance)
	elseif math.abs(chance - math.floor(chance)) < 0.01 then
		return string.format("%d%%", math.floor(chance + 0.5))
	end
	return string.format("%.2f%%", chance)
end

return Traits
