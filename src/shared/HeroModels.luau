--!strict

-- All 56 Master-Crafted Classic Old-Roblox Stud Heroes (Common -> Divine)
-- Built at 4x Master Scale (~20 studs) with layered pauldrons, Robloxian rounded heads,
-- sunburst chest crests, gold-trimmed tabards, greaves/sabatons, curved horns, sunburst halos,
-- tiered wings & ornate multi-part weapons — then scaled down cleanly via ScaleTo() to 100% UNIFORM height!

local Units = require(script.Parent:WaitForChild("Units"))

local HeroModels = {}

export type AttackAnimType = "Swing" | "Shoot" | "Cast"

type HeroVisualSpec = {
	Anim: AttackAnimType,
	Tier: number,         -- 1=Common .. 8=Divine (controls armor layering, sunbursts, halos & detail density!)
	Primary: Color3,      -- Main armor / robe / tunic
	Secondary: Color3,    -- Trim / cape / inner plastron / split-half color
	Trim: Color3,         -- Gold / silver / leather / rune border
	Boots: Color3,        -- Boots / greaves
	WeaponCol: Color3,    -- Main weapon blade / crystal / bow color
	WeaponCore: Color3?,  -- Contrasting center fuller / energy stripe on weapon!
	WeaponGlow: boolean?,
	Skin: Color3?,
	EyeCol: Color3?,
	EyeGlow: boolean?,
	SplitHalf: boolean?,  -- Secret Yin-Yang half-white / half-black!
	Robe: boolean?,
	BareArms: boolean?,
	FullHelm: boolean?,   -- Enclosed Crusader/Knight Greathelm with visor slit & breathers!
	Pauldrons: "None" | "Small" | "Tiered2" | "Tiered3" | "Spiked3" | "Royal4" | "Infernal4" | "Divine4",
	Headgear: "None" | "Hood" | "BandCap" | "FeatheredCap" | "KettleHelm" | "IronHelm" | "GreatHelm" | "PlumedHelm" | "WingedHelm" | "HornedHelm" | "CrownedHelm" | "WizardHat" | "WitchHat" | "HornedWizardHat" | "HornedHood",
	HeadgearCol: Color3?,
	HeadgearAccent: Color3?,
	Hair: "None" | "BlackHair" | "WhiteBeard" | "BlackBeard" | "Goatee",
	ChestCrest: "None" | "Diamond" | "Sunburst" | "Clock",
	BackOrnament: "None" | "Cape" | "TornCape" | "Quiver" | "QuiverCape" | "AngelWings" | "GoldSunWings" | "BatWings" | "SplitWings" | "ClockArch" | "SunHalo",
	BackCol: Color3?,
	Halo: "None" | "Silver" | "Gold" | "Solar" | "Orbit",
	Weapon: "Pitchfork" | "Club" | "ShortSword" | "Sword" | "Greatsword" | "Spear" | "Hammer" | "Bow" | "Crossbow" | "CrystalStaff" | "SunStaff" | "YinYangStaff" | "StarWand" | "Broom",
	Offhand: "None" | "RoundShield" | "KiteShield" | "TowerShield" | "PotionFlask" | "MagicOrb",
	OffhandCol: Color3?,
	OffhandGlow: boolean?,
}

-- Curated Palettes matching all 56 Profiles + 5 High-Detail Reference Screenshots!
local YELLOW_SKIN = Color3.fromRGB(255, 214, 52)
local WHITE       = Color3.fromRGB(246, 246, 242)
local IVORY       = Color3.fromRGB(242, 236, 214)
local BLACK       = Color3.fromRGB(26, 24, 30)
local CHARCOAL    = Color3.fromRGB(46, 44, 54)
local STEEL       = Color3.fromRGB(168, 178, 194)
local IRON_DARK   = Color3.fromRGB(106, 114, 128)
local LEATHER     = Color3.fromRGB(136, 86, 48)
local LEATHER_DK  = Color3.fromRGB(92, 58, 34)
local BURLAP      = Color3.fromRGB(178, 146, 102)
local WOOD        = Color3.fromRGB(118, 72, 38)

local GREEN_MID   = Color3.fromRGB(64, 148, 72)
local GREEN_DK    = Color3.fromRGB(40, 96, 50)
local GREEN_GLOW  = Color3.fromRGB(116, 255, 124)

local BLUE_ICE    = Color3.fromRGB(142, 178, 214)
local BLUE_MID    = Color3.fromRGB(48, 102, 192)
local BLUE_DK     = Color3.fromRGB(28, 52, 112)
local FROST_GLOW  = Color3.fromRGB(96, 224, 255)

local PURP_MID    = Color3.fromRGB(114, 48, 178)
local PURP_DK     = Color3.fromRGB(44, 30, 68)
local PURP_GLOW   = Color3.fromRGB(204, 96, 255)

local GOLD_BRIGHT = Color3.fromRGB(250, 204, 58)
local GOLD_MID    = Color3.fromRGB(214, 160, 38)
local GOLD_GLOW   = Color3.fromRGB(255, 228, 98)
local CRIMSON     = Color3.fromRGB(186, 32, 42)
local CRIMSON_DK  = Color3.fromRGB(94, 20, 28)
local HELL_GLOW   = Color3.fromRGB(255, 56, 42)
local SILVER_GLOW = Color3.fromRGB(234, 242, 255)

local HERO_SPECS: { [string]: HeroVisualSpec } = {
	-- ============================================================
	-- COMMON (7)
	-- ============================================================
	fork_guy = {
		Anim = "Swing", Tier = 1,
		Primary = BURLAP, Secondary = LEATHER_DK, Trim = LEATHER, Boots = LEATHER_DK,
		WeaponCol = IRON_DARK, Pauldrons = "None", ChestCrest = "None",
		Headgear = "Hood", HeadgearCol = LEATHER, Hair = "None", Halo = "None", BackOrnament = "None",
		Weapon = "Pitchfork", Offhand = "None",
	},
	squire = {
		Anim = "Swing", Tier = 1,
		Primary = STEEL, Secondary = LEATHER, Trim = IRON_DARK, Boots = LEATHER_DK,
		WeaponCol = Color3.fromRGB(218, 226, 238), WeaponCore = IRON_DARK, Pauldrons = "Small", ChestCrest = "Diamond",
		Headgear = "IronHelm", HeadgearCol = STEEL, Hair = "None", Halo = "None", BackOrnament = "None",
		Weapon = "ShortSword", Offhand = "RoundShield", OffhandCol = LEATHER,
	},
	hunter = {
		Anim = "Shoot", Tier = 1,
		Primary = LEATHER, Secondary = GREEN_MID, Trim = LEATHER_DK, Boots = LEATHER_DK,
		WeaponCol = WOOD, Pauldrons = "None", ChestCrest = "None",
		Headgear = "BandCap", HeadgearCol = LEATHER, HeadgearAccent = GREEN_MID, Hair = "None", Halo = "None", BackOrnament = "Quiver",
		Weapon = "Bow", Offhand = "None",
	},
	shield_recruit = {
		Anim = "Swing", Tier = 1,
		Primary = STEEL, Secondary = IRON_DARK, Trim = LEATHER, Boots = IRON_DARK,
		WeaponCol = WOOD, FullHelm = true, Pauldrons = "Tiered2", ChestCrest = "Diamond",
		Headgear = "GreatHelm", HeadgearCol = STEEL, HeadgearAccent = IRON_DARK, Hair = "None", Halo = "None", BackOrnament = "None",
		Weapon = "Club", Offhand = "RoundShield", OffhandCol = LEATHER,
	},
	herb_witch = {
		Anim = "Cast", Tier = 1,
		Primary = Color3.fromRGB(92, 74, 108), Secondary = Color3.fromRGB(64, 52, 78), Trim = LEATHER, Boots = LEATHER_DK,
		WeaponCol = WOOD, Robe = true, Pauldrons = "None", ChestCrest = "None",
		Headgear = "WitchHat", HeadgearCol = Color3.fromRGB(82, 66, 98), Hair = "BlackHair", Halo = "None", BackOrnament = "None",
		Weapon = "Broom", Offhand = "PotionFlask", OffhandCol = PURP_GLOW, OffhandGlow = true,
	},
	apprentice_mage = {
		Anim = "Cast", Tier = 1,
		Primary = Color3.fromRGB(84, 110, 146), Secondary = LEATHER, Trim = Color3.fromRGB(132, 162, 202), Boots = LEATHER_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None", ChestCrest = "Diamond",
		Headgear = "WizardHat", HeadgearCol = Color3.fromRGB(92, 120, 158), Hair = "None", Halo = "None", BackOrnament = "None",
		Weapon = "CrystalStaff", Offhand = "None",
	},
	tailson = {
		Anim = "Swing", Tier = 1,
		Primary = LEATHER, Secondary = LEATHER_DK, Trim = IRON_DARK, Boots = LEATHER_DK,
		WeaponCol = STEEL, WeaponCore = IRON_DARK, BareArms = true, Pauldrons = "None", ChestCrest = "None",
		Headgear = "KettleHelm", HeadgearCol = STEEL, Hair = "None", Halo = "None", BackOrnament = "None",
		Weapon = "Spear", Offhand = "RoundShield", OffhandCol = LEATHER,
	},

	-- ============================================================
	-- UNCOMMON (7) — Forest Emerald Green + Steel
	-- ============================================================
	ember_adept = {
		Anim = "Cast", Tier = 2,
		Primary = GREEN_MID, Secondary = GREEN_DK, Trim = GOLD_MID, Boots = LEATHER_DK,
		WeaponCol = GREEN_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Small", ChestCrest = "Diamond",
		Headgear = "WizardHat", HeadgearCol = GREEN_MID, HeadgearAccent = GOLD_MID, Hair = "Goatee", Halo = "None", BackOrnament = "Cape", BackCol = GREEN_DK,
		Weapon = "CrystalStaff", Offhand = "MagicOrb", OffhandCol = GREEN_GLOW, OffhandGlow = true,
	},
	moss_witch = {
		Anim = "Cast", Tier = 2,
		Primary = GREEN_MID, Secondary = CHARCOAL, Trim = LEATHER, Boots = GREEN_DK,
		WeaponCol = WOOD, Robe = true, Pauldrons = "None", ChestCrest = "Diamond",
		Headgear = "WitchHat", HeadgearCol = GREEN_MID, HeadgearAccent = GREEN_GLOW, Hair = "BlackHair", Halo = "None", BackOrnament = "Cape", BackCol = GREEN_DK,
		Weapon = "Broom", Offhand = "PotionFlask", OffhandCol = GREEN_GLOW, OffhandGlow = true,
	},
	oak_defender = {
		Anim = "Swing", Tier = 2,
		Primary = Color3.fromRGB(82, 126, 76), Secondary = GREEN_DK, Trim = STEEL, Boots = Color3.fromRGB(68, 102, 64),
		WeaponCol = STEEL, WeaponCore = GREEN_MID, FullHelm = true, Pauldrons = "Tiered2", ChestCrest = "Diamond",
		Headgear = "GreatHelm", HeadgearCol = Color3.fromRGB(82, 126, 76), HeadgearAccent = STEEL, Hair = "None", Halo = "None", BackOrnament = "None",
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = Color3.fromRGB(88, 134, 80),
	},
	swordbearer = {
		Anim = "Swing", Tier = 2,
		Primary = STEEL, Secondary = GREEN_MID, Trim = IRON_DARK, Boots = IRON_DARK,
		WeaponCol = Color3.fromRGB(228, 236, 246), WeaponCore = GREEN_MID, Pauldrons = "Tiered2", ChestCrest = "Diamond",
		Headgear = "IronHelm", HeadgearCol = STEEL, HeadgearAccent = GREEN_MID, Hair = "None", Halo = "None", BackOrnament = "None",
		Weapon = "Greatsword", Offhand = "None",
	},
	tower_archer = {
		Anim = "Shoot", Tier = 2,
		Primary = GREEN_MID, Secondary = GREEN_DK, Trim = LEATHER, Boots = LEATHER_DK,
		WeaponCol = WOOD, WeaponCore = GOLD_MID, Pauldrons = "Small", ChestCrest = "None",
		Headgear = "FeatheredCap", HeadgearCol = GREEN_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "None", BackOrnament = "Quiver",
		Weapon = "Bow", Offhand = "None",
	},
	town_guard = {
		Anim = "Swing", Tier = 2,
		Primary = STEEL, Secondary = GREEN_MID, Trim = GOLD_MID, Boots = STEEL,
		WeaponCol = Color3.fromRGB(228, 236, 248), WeaponCore = GREEN_MID, FullHelm = true, Pauldrons = "Tiered2", ChestCrest = "Diamond",
		Headgear = "PlumedHelm", HeadgearCol = STEEL, HeadgearAccent = GREEN_MID, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = GREEN_DK,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = GREEN_MID,
	},
	trapper = {
		Anim = "Shoot", Tier = 2,
		Primary = Color3.fromRGB(98, 124, 72), Secondary = LEATHER, Trim = LEATHER_DK, Boots = LEATHER_DK,
		WeaponCol = WOOD, WeaponCore = STEEL, Pauldrons = "Small", ChestCrest = "None",
		Headgear = "Hood", HeadgearCol = Color3.fromRGB(92, 114, 66), Hair = "None", Halo = "None", BackOrnament = "Quiver",
		Weapon = "Crossbow", Offhand = "None",
	},

	-- ============================================================
	-- RARE (7) — Sapphire Ice-Blue + Gold Trim + Frost Glow
	-- ============================================================
	crossbowman = {
		Anim = "Shoot", Tier = 3,
		Primary = BLUE_MID, Secondary = BLUE_DK, Trim = STEEL, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponCore = BLUE_MID, WeaponGlow = true, Pauldrons = "Tiered2", ChestCrest = "Diamond",
		Headgear = "IronHelm", HeadgearCol = BLUE_MID, HeadgearAccent = STEEL, Hair = "None", Halo = "None", BackOrnament = "Quiver",
		Weapon = "Crossbow", Offhand = "None",
	},
	forest_scout = {
		Anim = "Shoot", Tier = 3,
		Primary = LEATHER, Secondary = BLUE_MID, Trim = GOLD_MID, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Pauldrons = "Small", ChestCrest = "Diamond",
		Headgear = "Hood", HeadgearCol = BLUE_MID, HeadgearAccent = GOLD_MID, Hair = "None", Halo = "None", BackOrnament = "QuiverCape", BackCol = BLUE_MID,
		Weapon = "Bow", Offhand = "None",
	},
	frost_adept = {
		Anim = "Cast", Tier = 3,
		Primary = BLUE_MID, Secondary = BLUE_DK, Trim = GOLD_BRIGHT, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Tiered2", ChestCrest = "Clock",
		Headgear = "WizardHat", HeadgearCol = BLUE_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "Goatee", Halo = "None", BackOrnament = "ClockArch", BackCol = GOLD_BRIGHT,
		Weapon = "CrystalStaff", Offhand = "MagicOrb", OffhandCol = FROST_GLOW, OffhandGlow = true,
	},
	iron_bulwark = {
		Anim = "Swing", Tier = 3,
		Primary = BLUE_ICE, Secondary = BLUE_DK, Trim = GOLD_BRIGHT, Boots = BLUE_ICE,
		WeaponCol = WHITE, WeaponCore = BLUE_MID, FullHelm = true, Pauldrons = "Tiered3", ChestCrest = "Sunburst",
		Headgear = "WingedHelm", HeadgearCol = BLUE_ICE, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = BLUE_DK,
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = BLUE_DK,
	},
	man_at_arms = {
		Anim = "Swing", Tier = 3,
		Primary = BLUE_DK, Secondary = CHARCOAL, Trim = FROST_GLOW, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponCore = BLUE_MID, WeaponGlow = true, FullHelm = true, Pauldrons = "Tiered3", ChestCrest = "Sunburst",
		Headgear = "WingedHelm", HeadgearCol = BLUE_DK, HeadgearAccent = FROST_GLOW, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = BLUE_DK,
		Weapon = "Greatsword", Offhand = "None",
	},
	sergeant = {
		Anim = "Swing", Tier = 3,
		Primary = BLUE_ICE, Secondary = BLUE_MID, Trim = GOLD_BRIGHT, Boots = BLUE_ICE,
		WeaponCol = WHITE, WeaponCore = BLUE_MID, FullHelm = true, Pauldrons = "Tiered3", ChestCrest = "Sunburst",
		Headgear = "PlumedHelm", HeadgearCol = BLUE_ICE, HeadgearAccent = BLUE_MID, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = BLUE_MID,
		Weapon = "Spear", Offhand = "TowerShield", OffhandCol = BLUE_DK,
	},
	swamp_witch = {
		Anim = "Cast", Tier = 3,
		Primary = Color3.fromRGB(76, 84, 178), Secondary = BLUE_DK, Trim = FROST_GLOW, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Small", ChestCrest = "Diamond",
		Headgear = "WitchHat", HeadgearCol = Color3.fromRGB(76, 84, 178), HeadgearAccent = SILVER_GLOW, Hair = "BlackHair", Halo = "None", BackOrnament = "Cape", BackCol = BLUE_DK,
		Weapon = "CrystalStaff", Offhand = "PotionFlask", OffhandCol = FROST_GLOW, OffhandGlow = true,
	},

	-- ============================================================
	-- EPIC (7) — Royal Amethyst Purple + Dark Obsidian + Gold Trim
	-- ============================================================
	falcon_marksman = {
		Anim = "Shoot", Tier = 4,
		Primary = PURP_DK, Secondary = PURP_MID, Trim = GOLD_BRIGHT, Boots = LEATHER_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, Pauldrons = "Tiered2", ChestCrest = "Diamond",
		Headgear = "Hood", HeadgearCol = PURP_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "None", BackOrnament = "QuiverCape", BackCol = PURP_MID,
		Weapon = "Bow", Offhand = "None",
	},
	hex_witch = {
		Anim = "Cast", Tier = 4,
		Primary = PURP_MID, Secondary = PURP_DK, Trim = GOLD_BRIGHT, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Small", ChestCrest = "Diamond",
		Headgear = "WitchHat", HeadgearCol = PURP_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "BlackHair", Halo = "None", BackOrnament = "Cape", BackCol = PURP_DK,
		Weapon = "CrystalStaff", Offhand = "PotionFlask", OffhandCol = PURP_GLOW, OffhandGlow = true,
	},
	iron_duelist = {
		Anim = "Swing", Tier = 4,
		Primary = PURP_DK, Secondary = BLACK, Trim = PURP_GLOW, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponCore = WHITE, WeaponGlow = true, EyeCol = PURP_GLOW, EyeGlow = true, FullHelm = true, Pauldrons = "Spiked3", ChestCrest = "Sunburst",
		Headgear = "WingedHelm", HeadgearCol = PURP_DK, HeadgearAccent = PURP_GLOW, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = PURP_MID,
		Weapon = "Greatsword", Offhand = "None",
	},
	shadow_bowman = {
		Anim = "Shoot", Tier = 4,
		Primary = PURP_DK, Secondary = PURP_MID, Trim = PURP_GLOW, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, Pauldrons = "Spiked3", ChestCrest = "Diamond",
		Headgear = "IronHelm", HeadgearCol = PURP_DK, HeadgearAccent = PURP_GLOW, Hair = "None", Halo = "None", BackOrnament = "Quiver",
		Weapon = "Crossbow", Offhand = "None",
	},
	silver_vanguard = {
		Anim = "Swing", Tier = 4,
		Primary = PURP_DK, Secondary = PURP_MID, Trim = GOLD_BRIGHT, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponCore = WHITE, WeaponGlow = true, FullHelm = true, Pauldrons = "Spiked3", ChestCrest = "Sunburst",
		Headgear = "HornedHelm", HeadgearCol = PURP_DK, HeadgearAccent = PURP_GLOW, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = PURP_MID,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = PURP_DK,
	},
	stone_guardian = {
		Anim = "Swing", Tier = 4,
		Primary = PURP_DK, Secondary = PURP_MID, Trim = GOLD_BRIGHT, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponCore = GOLD_BRIGHT, WeaponGlow = true, FullHelm = true, Pauldrons = "Spiked3", ChestCrest = "Sunburst",
		Headgear = "HornedHelm", HeadgearCol = PURP_DK, HeadgearAccent = PURP_GLOW, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = PURP_DK,
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = PURP_DK,
	},
	storm_mage = {
		Anim = "Cast", Tier = 4,
		Primary = PURP_MID, Secondary = PURP_DK, Trim = GOLD_BRIGHT, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, EyeCol = PURP_GLOW, EyeGlow = true, Robe = true, Pauldrons = "Tiered2", ChestCrest = "Sunburst",
		Headgear = "WizardHat", HeadgearCol = PURP_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "WhiteBeard", Halo = "None", BackOrnament = "ClockArch", BackCol = GOLD_BRIGHT,
		Weapon = "CrystalStaff", Offhand = "MagicOrb", OffhandCol = PURP_GLOW, OffhandGlow = true,
	},

	-- ============================================================
	-- LEGENDARY (7) — Radiant Gold + Royal Crimson + Ivory White
	-- ============================================================
	blood_moon_witch = {
		Anim = "Cast", Tier = 5,
		Primary = CRIMSON, Secondary = CRIMSON_DK, Trim = GOLD_BRIGHT, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Tiered2", ChestCrest = "Sunburst",
		Headgear = "WitchHat", HeadgearCol = CRIMSON, HeadgearAccent = GOLD_BRIGHT, Hair = "BlackHair", Halo = "None", BackOrnament = "Cape", BackCol = CRIMSON_DK,
		Weapon = "StarWand", Offhand = "PotionFlask", OffhandCol = GOLD_GLOW, OffhandGlow = true,
	},
	dragonslayer = {
		Anim = "Swing", Tier = 5,
		Primary = IVORY, Secondary = CRIMSON, Trim = GOLD_BRIGHT, Boots = GOLD_MID,
		WeaponCol = WHITE, WeaponCore = CRIMSON, FullHelm = true, Pauldrons = "Royal4", ChestCrest = "Sunburst",
		Headgear = "CrownedHelm", HeadgearCol = IVORY, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = CRIMSON,
		Weapon = "Greatsword", Offhand = "None",
	},
	eagle_eye = {
		Anim = "Shoot", Tier = 5,
		Primary = CRIMSON, Secondary = GOLD_BRIGHT, Trim = GOLD_MID, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Tiered3", ChestCrest = "Sunburst",
		Headgear = "Hood", HeadgearCol = CRIMSON, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "None", BackOrnament = "GoldSunWings", BackCol = CRIMSON,
		Weapon = "Bow", Offhand = "None",
	},
	flame_archer = {
		Anim = "Shoot", Tier = 5,
		Primary = GOLD_BRIGHT, Secondary = CRIMSON, Trim = GOLD_GLOW, Boots = GOLD_MID,
		WeaponCol = Color3.fromRGB(255, 168, 42), WeaponGlow = true, Pauldrons = "Royal4", ChestCrest = "Sunburst",
		Headgear = "PlumedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = CRIMSON, Hair = "None", Halo = "None", BackOrnament = "QuiverCape", BackCol = CRIMSON,
		Weapon = "Crossbow", Offhand = "None",
	},
	golden_colossus = {
		Anim = "Swing", Tier = 5,
		Primary = GOLD_BRIGHT, Secondary = CRIMSON, Trim = GOLD_GLOW, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponCore = CRIMSON, WeaponGlow = true, FullHelm = true, Pauldrons = "Royal4", ChestCrest = "Sunburst",
		Headgear = "CrownedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = GOLD_GLOW, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = CRIMSON,
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = GOLD_BRIGHT,
	},
	inferno_archmage = {
		Anim = "Cast", Tier = 5,
		Primary = IVORY, Secondary = GOLD_BRIGHT, Trim = GOLD_MID, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Royal4", ChestCrest = "Clock",
		Headgear = "WizardHat", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = IVORY, Hair = "WhiteBeard", Halo = "None", BackOrnament = "ClockArch", BackCol = GOLD_BRIGHT,
		Weapon = "SunStaff", Offhand = "MagicOrb", OffhandCol = GOLD_GLOW, OffhandGlow = true,
	},
	lionheart_knight = {
		Anim = "Swing", Tier = 5,
		Primary = GOLD_BRIGHT, Secondary = CRIMSON, Trim = GOLD_GLOW, Boots = GOLD_MID,
		WeaponCol = Color3.fromRGB(255, 188, 52), WeaponCore = CRIMSON, WeaponGlow = true, FullHelm = true, Pauldrons = "Royal4", ChestCrest = "Sunburst",
		Headgear = "PlumedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = CRIMSON, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = CRIMSON,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = CRIMSON,
	},

	-- ============================================================
	-- MYTHIC (7) — Infernal Obsidian Black + Blood Crimson + Molten Red (Ref #1 Style!)
	-- ============================================================
	astral_archon = {
		Anim = "Cast", Tier = 6,
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, EyeCol = HELL_GLOW, EyeGlow = true, Robe = true, Pauldrons = "Infernal4", ChestCrest = "Sunburst",
		Headgear = "HornedWizardHat", HeadgearCol = CRIMSON_DK, HeadgearAccent = HELL_GLOW, Hair = "BlackBeard", Halo = "None", BackOrnament = "TornCape", BackCol = CRIMSON,
		Weapon = "CrystalStaff", Offhand = "MagicOrb", OffhandCol = HELL_GLOW, OffhandGlow = true,
	},
	cosmic_hunter = {
		Anim = "Shoot", Tier = 6,
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, EyeCol = HELL_GLOW, EyeGlow = true, Pauldrons = "Infernal4", ChestCrest = "Sunburst",
		Headgear = "HornedHood", HeadgearCol = CRIMSON_DK, HeadgearAccent = HELL_GLOW, Hair = "None", Halo = "None", BackOrnament = "QuiverCape", BackCol = CRIMSON,
		Weapon = "Bow", Offhand = "None",
	},
	eclipse_matriarch = {
		Anim = "Cast", Tier = 6,
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = CRIMSON, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Spiked3", ChestCrest = "Sunburst",
		Headgear = "WitchHat", HeadgearCol = CRIMSON_DK, HeadgearAccent = HELL_GLOW, Hair = "BlackHair", Halo = "None", BackOrnament = "BatWings", BackCol = CRIMSON_DK,
		Weapon = "CrystalStaff", Offhand = "PotionFlask", OffhandCol = HELL_GLOW, OffhandGlow = true,
	},
	eternal_warlord = {
		Anim = "Swing", Tier = 6,
		Primary = BLACK, Secondary = CRIMSON_DK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponCore = WHITE, WeaponGlow = true, EyeCol = HELL_GLOW, EyeGlow = true, FullHelm = true, Pauldrons = "Infernal4", ChestCrest = "Sunburst",
		Headgear = "HornedHelm", HeadgearCol = BLACK, HeadgearAccent = HELL_GLOW, Hair = "None", Halo = "None", BackOrnament = "TornCape", BackCol = CRIMSON,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = CRIMSON_DK,
	},
	godslayer = {
		Anim = "Swing", Tier = 6,
		Primary = BLACK, Secondary = CRIMSON_DK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponCore = CRIMSON, WeaponGlow = true, FullHelm = true, Pauldrons = "Infernal4", ChestCrest = "Sunburst",
		Headgear = "HornedHelm", HeadgearCol = BLACK, HeadgearAccent = HELL_GLOW, Hair = "None", Halo = "None", BackOrnament = "BatWings", BackCol = CRIMSON,
		Weapon = "Greatsword", Offhand = "None",
	},
	infinity_bowman = {
		Anim = "Shoot", Tier = 6,
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = HELL_GLOW, Boots = CRIMSON_DK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, Pauldrons = "Infernal4", ChestCrest = "Sunburst",
		Headgear = "HornedHelm", HeadgearCol = CRIMSON_DK, HeadgearAccent = HELL_GLOW, Hair = "None", Halo = "None", BackOrnament = "Quiver",
		Weapon = "Crossbow", Offhand = "None",
	},
	world_bastion = {
		Anim = "Swing", Tier = 6,
		Primary = BLACK, Secondary = CRIMSON_DK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponCore = CRIMSON, WeaponGlow = true, EyeCol = HELL_GLOW, EyeGlow = true, FullHelm = true, Pauldrons = "Infernal4", ChestCrest = "Sunburst",
		Headgear = "HornedHelm", HeadgearCol = BLACK, HeadgearAccent = HELL_GLOW, Hair = "None", Halo = "None", BackOrnament = "TornCape", BackCol = CRIMSON,
		Weapon = "Hammer", Offhand = "None",
	},

	-- ============================================================
	-- SECRET (7) — Yin-Yang Eclipse White & Black + Silver Starlight
	-- ============================================================
	abyss_witch = {
		Anim = "Cast", Tier = 7,
		Primary = WHITE, Secondary = BLACK, Trim = SILVER_GLOW, Boots = BLACK,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, SplitHalf = true, Robe = true, Pauldrons = "Tiered3", ChestCrest = "Sunburst",
		Headgear = "WitchHat", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "BlackHair", Halo = "Silver", BackOrnament = "SplitWings",
		Weapon = "StarWand", Offhand = "PotionFlask", OffhandCol = Color3.fromRGB(168, 178, 212), OffhandGlow = true,
	},
	nightfall_knight = {
		Anim = "Swing", Tier = 7,
		Primary = BLACK, Secondary = CHARCOAL, Trim = SILVER_GLOW, Boots = BLACK,
		WeaponCol = SILVER_GLOW, WeaponCore = BLACK, WeaponGlow = true, FullHelm = true, Pauldrons = "Royal4", ChestCrest = "Sunburst",
		Headgear = "WingedHelm", HeadgearCol = BLACK, HeadgearAccent = SILVER_GLOW, Hair = "None", Halo = "None", BackOrnament = "AngelWings", BackCol = BLACK,
		Weapon = "Greatsword", Offhand = "None",
	},
	obsidian_titan = {
		Anim = "Swing", Tier = 7,
		Primary = WHITE, Secondary = BLACK, Trim = SILVER_GLOW, Boots = BLACK,
		WeaponCol = SILVER_GLOW, WeaponCore = BLACK, WeaponGlow = true, SplitHalf = true, FullHelm = true, Pauldrons = "Royal4", ChestCrest = "Sunburst",
		Headgear = "CrownedHelm", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "None", Halo = "None", BackOrnament = "Cape", BackCol = BLACK,
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = WHITE,
	},
	phantom_archer = {
		Anim = "Shoot", Tier = 7,
		Primary = WHITE, Secondary = BLACK, Trim = SILVER_GLOW, Boots = WHITE,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, Pauldrons = "Tiered3", ChestCrest = "Sunburst",
		Headgear = "Hood", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "None", Halo = "None", BackOrnament = "AngelWings", BackCol = WHITE,
		Weapon = "Bow", Offhand = "None",
	},
	rune_sage = {
		Anim = "Cast", Tier = 7,
		Primary = WHITE, Secondary = BLACK, Trim = GOLD_BRIGHT, Boots = WHITE,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, SplitHalf = true, Robe = true, Pauldrons = "Royal4", ChestCrest = "Clock",
		Headgear = "WizardHat", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "WhiteBeard", Halo = "Orbit", BackOrnament = "ClockArch", BackCol = SILVER_GLOW,
		Weapon = "YinYangStaff", Offhand = "MagicOrb", OffhandCol = SILVER_GLOW, OffhandGlow = true,
	},
	star_piercer = {
		Anim = "Shoot", Tier = 7,
		Primary = BLACK, Secondary = CHARCOAL, Trim = SILVER_GLOW, Boots = BLACK,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, Pauldrons = "Tiered3", ChestCrest = "Sunburst",
		Headgear = "WingedHelm", HeadgearCol = BLACK, HeadgearAccent = SILVER_GLOW, Hair = "None", Halo = "None", BackOrnament = "QuiverCape", BackCol = BLACK,
		Weapon = "Crossbow", Offhand = "None",
	},
	void_reaver = {
		Anim = "Swing", Tier = 7,
		Primary = WHITE, Secondary = BLACK, Trim = SILVER_GLOW, Boots = WHITE,
		WeaponCol = SILVER_GLOW, WeaponCore = BLACK, WeaponGlow = true, FullHelm = true, Pauldrons = "Royal4", ChestCrest = "Sunburst",
		Headgear = "WingedHelm", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "None", Halo = "Silver", BackOrnament = "Cape", BackCol = BLACK,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = WHITE,
	},

	-- ============================================================
	-- DIVINE (7) — Radiant Ivory-White & Solar Gold + Sunburst Halo Wings (Ref #3 Style!)
	-- ============================================================
	celestial_magus = {
		Anim = "Cast", Tier = 8,
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, EyeCol = GOLD_GLOW, EyeGlow = true, Robe = true, Pauldrons = "Divine4", ChestCrest = "Sunburst",
		Headgear = "WizardHat", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "WhiteBeard", Halo = "Gold", BackOrnament = "SunHalo", BackCol = WHITE,
		Weapon = "SunStaff", Offhand = "MagicOrb", OffhandCol = GOLD_GLOW, OffhandGlow = true,
	},
	dawn_enchantress = {
		Anim = "Cast", Tier = 8,
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Divine4", ChestCrest = "Sunburst",
		Headgear = "WitchHat", HeadgearCol = WHITE, HeadgearAccent = GOLD_BRIGHT, Hair = "BlackHair", Halo = "Gold", BackOrnament = "GoldSunWings", BackCol = WHITE,
		Weapon = "StarWand", Offhand = "PotionFlask", OffhandCol = GOLD_GLOW, OffhandGlow = true,
	},
	halo_ranger = {
		Anim = "Shoot", Tier = 8,
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Divine4", ChestCrest = "Sunburst",
		Headgear = "WingedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "Gold", BackOrnament = "GoldSunWings", BackCol = WHITE,
		Weapon = "Crossbow", Offhand = "None",
	},
	heavens_aegis = {
		Anim = "Swing", Tier = 8,
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponCore = WHITE, WeaponGlow = true, FullHelm = true, Pauldrons = "Divine4", ChestCrest = "Sunburst",
		Headgear = "CrownedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "Solar", BackOrnament = "SunHalo", BackCol = WHITE,
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = WHITE,
	},
	holy_crusader = {
		Anim = "Swing", Tier = 8,
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponCore = WHITE, WeaponGlow = true, FullHelm = true, Pauldrons = "Divine4", ChestCrest = "Sunburst",
		Headgear = "WingedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "Solar", BackOrnament = "GoldSunWings", BackCol = WHITE,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = WHITE,
	},
	seraph_archer = {
		Anim = "Shoot", Tier = 8,
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Divine4", ChestCrest = "Sunburst",
		Headgear = "Hood", HeadgearCol = WHITE, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "Gold", BackOrnament = "GoldSunWings", BackCol = WHITE,
		Weapon = "Bow", Offhand = "None",
	},
	sunblade_paladin = {
		Anim = "Swing", Tier = 8,
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponCore = WHITE, WeaponGlow = true, FullHelm = true, Pauldrons = "Divine4", ChestCrest = "Sunburst",
		Headgear = "CrownedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "Solar", BackOrnament = "SunHalo", BackCol = WHITE,
		Weapon = "Greatsword", Offhand = "None",
	},
}

function HeroModels.GetAttackAnimType(unitId: string): AttackAnimType
	local sp = HERO_SPECS[unitId]
	return if sp then sp.Anim else "Swing"
end

-- Master build scale = 4x (20 studs tall), then ScaleTo(0.265) -> exact 5.3-stud uniform playable height!
local MASTER_SCALE = 0.265
local MASTER_RIGHT_SHOULDER = Vector3.new(5.6, 13.0, 0)
local MASTER_LEFT_SHOULDER  = Vector3.new(-5.6, 13.0, 0)

local function makePart(size: Vector3, color: Color3, mat: Enum.Material?, castShadow: boolean?, isWedge: boolean?): BasePart
	local p: BasePart = if isWedge then Instance.new("WedgePart") else Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = (castShadow == true)
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.Plastic
	if p.Material == Enum.Material.Plastic or p.Material == Enum.Material.SmoothPlastic or p.Material == Enum.Material.Metal then
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Inlet
		p.FrontSurface = Enum.SurfaceType.Studs
		p.BackSurface = Enum.SurfaceType.Studs
		p.LeftSurface = Enum.SurfaceType.Studs
		p.RightSurface = Enum.SurfaceType.Studs
	end
	return p
end

-- Builds a Master-Crafted 4x Classic-Stud Hero and cleanly scales down to 100% UNIFORM playable height!
function HeroModels.BuildCharacter(unitId: string, basePos: Vector3): Model
	local def = Units.ById[unitId] or Units.List[1]
	local spec = HERO_SPECS[def.Id] or HERO_SPECS.squire

	local model = Instance.new("Model")
	model.Name = "Hero_" .. def.Id
	model:SetAttribute("AttackAnim", spec.Anim)

	-- Invisible root anchor at exact floor Y=0.00 (in 4x master coordinates: Y = 0.5, height 1.0 -> bottom at Y = 0.0)
	local root = makePart(Vector3.new(12.0, 1.0, 12.0), STEEL, Enum.Material.Plastic, false, false)
	root.Name = "Root"
	root.Transparency = 1
	root.CanQuery = false
	root.CFrame = CFrame.new(0, 0.5, 0)
	root.Parent = model
	model.PrimaryPart = root

	local rightArmFolder = Instance.new("Folder")
	rightArmFolder.Name = "RightArmGroup"
	rightArmFolder.Parent = model

	local leftArmFolder = Instance.new("Folder")
	leftArmFolder.Name = "LeftArmGroup"
	leftArmFolder.Parent = model

	local function add(parent: Instance, name: string, size: Vector3, pos: Vector3, color: Color3, mat: Enum.Material?, rotDeg: Vector3?, shadow: boolean?, isWedge: boolean?): BasePart
		local p = makePart(size, color, mat, shadow, isWedge)
		p.Name = name
		local cf = CFrame.new(pos)
		if rotDeg then
			cf *= CFrame.Angles(math.rad(rotDeg.X), math.rad(rotDeg.Y), math.rad(rotDeg.Z))
		end
		p.CFrame = cf
		p.Parent = parent
		return p
	end

	local skin = spec.Skin or YELLOW_SKIN
	local prim = spec.Primary
	local sec = spec.Secondary
	local trim = spec.Trim
	local boots = spec.Boots
	local wMat = if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Metal
	local wCore = spec.WeaponCore or trim

	-- ============================================================
	-- 1. ARMORED SABATONS, GREAVES, KNEEGUARDS & LEGS (Y = 0.0 .. 6.8)
	-- ============================================================
	for _, side in ipairs({ -1, 1 }) do
		local lx = side * 2.15
		local legCol = if spec.SplitHalf then (if side < 0 then prim else sec) else boots
		-- Armored Sabaton Boot base + protruding sloped toe guard (like Refs #1, #2, #5!)
		add(model, if side < 0 then "LeftLeg" else "RightLeg", Vector3.new(3.6, 6.4, 3.8), Vector3.new(lx, 3.4, 0), legCol, nil, nil, true)
		add(model, "BootSole", Vector3.new(4.1, 1.3, 4.9), Vector3.new(lx, 0.65, -0.55), legCol)
		add(model, "ToeCap", Vector3.new(3.4, 1.1, 1.5), Vector3.new(lx, 1.15, -2.65), trim, Enum.Material.Metal, Vector3.new(0, 180, 0), false, true)
		-- Shin Greave + Knee Guard
		add(model, "Greave", Vector3.new(3.9, 2.8, 4.1), Vector3.new(lx, 2.5, -0.1), if spec.Tier >= 3 then prim else legCol)
		add(model, "KneeCap", Vector3.new(2.2, 1.5, 0.8), Vector3.new(lx, 4.6, -2.1), trim, Enum.Material.Metal)
	end

	-- ============================================================
	-- 2. LAYERED TORSO, BREASTPLATE, TABARD & SUNBURST CREST (Y = 6.6 .. 14.2)
	-- ============================================================
	if spec.SplitHalf then
		add(model, "Torso", Vector3.new(4.1, 7.6, 4.4), Vector3.new(-2.05, 10.4, 0), prim, nil, nil, true)
		add(model, "TorsoR", Vector3.new(4.1, 7.6, 4.4), Vector3.new(2.05, 10.4, 0), sec, nil, nil, true)
	else
		add(model, "Torso", Vector3.new(8.2, 7.6, 4.4), Vector3.new(0, 10.4, 0), prim, nil, nil, true)
		-- Layered Chest Plastron (contrast recessed breastplate!)
		add(model, "Plastron", Vector3.new(6.2, 5.2, 0.65), Vector3.new(0, 10.9, -2.25), sec)
	end
	-- Armored Collar Gorget framing the Robloxian Head!
	add(model, "Gorget", Vector3.new(6.8, 1.0, 4.9), Vector3.new(0, 14.25, 0), trim, Enum.Material.Metal)

	-- Belt + Gold Buckle + Layered Hanging Front & Back Tabard (Refs #1, #2, #5!)
	add(model, "Belt", Vector3.new(8.7, 1.25, 4.9), Vector3.new(0, 7.25, 0), LEATHER_DK)
	add(model, "BeltTrim", Vector3.new(8.85, 0.40, 5.05), Vector3.new(0, 7.25, 0), trim, Enum.Material.Metal)
	add(model, "Buckle", Vector3.new(2.1, 1.5, 0.75), Vector3.new(0, 7.25, -2.55), trim, Enum.Material.Metal)

	if spec.Robe then
		-- Layered Mage/Witch Robe Skirt with front stole + trim!
		if spec.SplitHalf then
			add(model, "RobeL", Vector3.new(4.3, 5.4, 4.9), Vector3.new(-2.15, 4.1, 0), prim)
			add(model, "RobeR", Vector3.new(4.3, 5.4, 4.9), Vector3.new(2.15, 4.1, 0), sec)
		else
			add(model, "RobeSkirt", Vector3.new(8.6, 5.4, 4.9), Vector3.new(0, 4.1, 0), prim)
			add(model, "RobeStole", Vector3.new(2.8, 5.5, 5.15), Vector3.new(0, 4.1, -0.05), sec)
			add(model, "RobeTrimL", Vector3.new(0.45, 5.55, 5.25), Vector3.new(-1.55, 4.1, -0.05), trim, Enum.Material.Metal)
			add(model, "RobeTrimR", Vector3.new(0.45, 5.55, 5.25), Vector3.new(1.55, 4.1, -0.05), trim, Enum.Material.Metal)
		end
	elseif spec.Tier >= 2 then
		-- Knight / Warrior Gold-Bordered Tabard Cloth hanging down front!
		local tabCol = if spec.SplitHalf then sec else sec
		add(model, "TabardCloth", Vector3.new(4.8, 4.8, 0.55), Vector3.new(0, 4.6, -2.35), tabCol)
		add(model, "TabardBorderL", Vector3.new(0.42, 4.9, 0.65), Vector3.new(-2.45, 4.6, -2.35), trim, Enum.Material.Metal)
		add(model, "TabardBorderR", Vector3.new(0.42, 4.9, 0.65), Vector3.new(2.45, 4.6, -2.35), trim, Enum.Material.Metal)
		add(model, "TabardBorderB", Vector3.new(5.3, 0.45, 0.65), Vector3.new(0, 2.15, -2.35), trim, Enum.Material.Metal)
		add(model, "TabardGem", Vector3.new(1.5, 1.5, 0.72), Vector3.new(0, 5.1, -2.42), trim, if spec.Tier >= 5 then Enum.Material.Neon else Enum.Material.Metal, Vector3.new(0, 0, 45))
	end

	-- Chest Crest: Diamond / Radiating Sunburst (Refs #1, #2, #3, #5!) / Golden Clock (Ref #4!)
	if spec.ChestCrest == "Diamond" then
		add(model, "ChestGem", Vector3.new(2.0, 2.0, 0.60), Vector3.new(0, 11.2, -2.55), trim, Enum.Material.Metal, Vector3.new(0, 0, 45))
	elseif spec.ChestCrest == "Sunburst" then
		local burstMat = if spec.Tier >= 5 then Enum.Material.Neon else Enum.Material.Metal
		add(model, "BurstCore", Vector3.new(2.1, 2.1, 0.75), Vector3.new(0, 11.3, -2.62), trim, burstMat, Vector3.new(0, 0, 45))
		for r = 0, 7 do
			local ang = r * 45
			local rad = math.rad(ang)
			local rayLen = if r % 2 == 0 then 1.65 else 1.25
			add(model, "BurstRay_" .. r, Vector3.new(0.36, rayLen, 0.42),
				Vector3.new(math.sin(rad) * 1.95, 11.3 + math.cos(rad) * 1.95, -2.62),
				trim, burstMat, Vector3.new(0, 0, -ang))
		end
	elseif spec.ChestCrest == "Clock" then
		add(model, "ClockRim", Vector3.new(2.8, 2.8, 0.65), Vector3.new(0, 4.8, -2.65), GOLD_BRIGHT, Enum.Material.Metal, Vector3.new(0, 0, 45))
		add(model, "ClockFace", Vector3.new(2.1, 2.1, 0.72), Vector3.new(0, 4.8, -2.68), IVORY, Enum.Material.SmoothPlastic)
		add(model, "ClockHand1", Vector3.new(0.24, 1.0, 0.80), Vector3.new(0, 5.1, -2.72), GOLD_MID, Enum.Material.Metal)
		add(model, "ClockHand2", Vector3.new(0.85, 0.24, 0.80), Vector3.new(0.3, 4.8, -2.72), GOLD_MID, Enum.Material.Metal)
	end

	-- ============================================================
	-- 3. TRUE ROBLOXIAN ROUNDED HEAD (`SpecialMesh.MeshType.Head`) + FACE (Y = 14.6 .. 19.6)
	-- ============================================================
	local headPart = makePart(Vector3.new(5.0, 5.0, 5.0), skin, Enum.Material.SmoothPlastic, true, false)
	headPart.Name = "Head"
	headPart.CFrame = CFrame.new(0, 17.0, 0)
	local headMesh = Instance.new("SpecialMesh")
	headMesh.MeshType = Enum.MeshType.Head
	headMesh.Scale = Vector3.new(1.18, 1.12, 1.18)
	headMesh.Parent = headPart
	headPart.Parent = model

	if not spec.FullHelm then
		local eyeCol = spec.EyeCol or Color3.fromRGB(18, 18, 24)
		local eyeMat = if spec.EyeGlow then Enum.Material.Neon else Enum.Material.SmoothPlastic
		add(model, "EyeL", Vector3.new(0.76, 0.90, 0.44), Vector3.new(-1.02, 17.35, -2.72), eyeCol, eyeMat)
		add(model, "EyeR", Vector3.new(0.76, 0.90, 0.44), Vector3.new(1.02, 17.35, -2.72), eyeCol, eyeMat)
		add(model, "BrowL", Vector3.new(1.22, 0.34, 0.44), Vector3.new(-1.02, 18.08, -2.76), Color3.fromRGB(32, 24, 20), nil, Vector3.new(0, 0, -12))
		add(model, "BrowR", Vector3.new(1.22, 0.34, 0.44), Vector3.new(1.02, 18.08, -2.76), Color3.fromRGB(32, 24, 20), nil, Vector3.new(0, 0, 12))
		add(model, "Mouth", Vector3.new(1.48, 0.34, 0.48), Vector3.new(0, 15.95, -2.84), Color3.fromRGB(30, 22, 22))
	end

	-- Sculpted Classic-Stud Hair & Layered Beards (Ref #4 Style!)
	if spec.Hair == "BlackHair" then
		add(model, "HairBack", Vector3.new(5.6, 5.2, 1.6), Vector3.new(0, 16.5, 2.2), BLACK)
		add(model, "HairL", Vector3.new(1.1, 4.8, 3.0), Vector3.new(-2.85, 16.2, 0.6), BLACK)
		add(model, "HairR", Vector3.new(1.1, 4.8, 3.0), Vector3.new(2.85, 16.2, 0.6), BLACK)
	elseif spec.Hair == "WhiteBeard" or spec.Hair == "BlackBeard" then
		local bCol = if spec.Hair == "WhiteBeard" then WHITE else BLACK
		add(model, "BeardCheekL", Vector3.new(1.2, 2.4, 1.3), Vector3.new(-2.1, 16.0, -2.4), bCol)
		add(model, "BeardCheekR", Vector3.new(1.2, 2.4, 1.3), Vector3.new(2.1, 16.0, -2.4), bCol)
		add(model, "BeardMain", Vector3.new(4.6, 3.4, 1.8), Vector3.new(0, 14.3, -2.45), bCol)
		add(model, "BeardLower", Vector3.new(3.2, 2.2, 1.5), Vector3.new(0, 12.1, -2.55), bCol)
		add(model, "BeardClasp", Vector3.new(3.4, 0.48, 1.65), Vector3.new(0, 12.8, -2.55), GOLD_BRIGHT, Enum.Material.Metal)
	elseif spec.Hair == "Goatee" then
		add(model, "Goatee", Vector3.new(2.0, 1.6, 1.0), Vector3.new(0, 15.1, -2.55), Color3.fromRGB(168, 118, 48))
	end

	-- ============================================================
	-- 4. ORNATE HELMETS, GREATHELMS, HOODS, HATS & CURVED HORNS
	-- ============================================================
	local hCol = spec.HeadgearCol or prim
	local hAcc = spec.HeadgearAccent or trim
	local hg = spec.Headgear

	if spec.FullHelm then
		-- Iconic Cylindrical Crusader Greathelm (Refs #1, #2, #5!)
		local helmCyl = makePart(Vector3.new(5.6, 5.6, 5.6), hCol, Enum.Material.Plastic, true, false)
		helmCyl.Name = "GreatHelmCyl"
		helmCyl.CFrame = CFrame.new(0, 17.2, 0)
		local hm = Instance.new("SpecialMesh")
		hm.MeshType = Enum.MeshType.Head
		hm.Scale = Vector3.new(1.16, 1.14, 1.16)
		hm.Parent = helmCyl
		helmCyl.Parent = model

		-- Recessed dark visor slit + glowing/accent eye bar + gold/red vertical cross-bridge + breathers!
		add(model, "VisorSlit", Vector3.new(4.3, 0.85, 0.65), Vector3.new(0, 17.35, -3.14), BLACK, Enum.Material.SmoothPlastic)
		if spec.EyeGlow or spec.Tier >= 3 then
			local glowEye = spec.EyeCol or hAcc
			add(model, "VisorGlow", Vector3.new(3.5, 0.44, 0.72), Vector3.new(0, 17.35, -3.18), glowEye, Enum.Material.Neon)
		end
		add(model, "CrossVert", Vector3.new(0.74, 4.4, 0.74), Vector3.new(0, 17.2, -3.20), hAcc, if spec.Tier >= 6 then Enum.Material.Neon else Enum.Material.Metal)
		add(model, "CrossHoriz", Vector3.new(4.5, 0.52, 0.68), Vector3.new(0, 17.95, -3.14), hAcc, Enum.Material.Metal)
		local band = makePart(Vector3.new(6.1, 0.68, 6.1), hAcc, Enum.Material.Metal, true, false)
		band.Name = "HelmBand"
		band.CFrame = CFrame.new(0, 19.45, 0)
		local bm = Instance.new("SpecialMesh")
		bm.MeshType = Enum.MeshType.Head
		bm.Scale = Vector3.new(1.12, 1.0, 1.12)
		bm.Parent = band
		band.Parent = model
		-- Breather dots on left & right cheek of greathelm (Refs #1, #2, #5!)
		for _, bx in ipairs({ -1.45, 1.45 }) do
			for by = 0, 2 do
				add(model, "Breather", Vector3.new(0.32, 0.30, 0.55), Vector3.new(bx, 15.6 + by * 0.52, -3.02), BLACK, Enum.Material.SmoothPlastic)
			end
		end

		if hg == "CrownedHelm" then
			for i = 0, 5 do
				local a = math.rad(i * 60)
				add(model, "CrownProng_" .. i, Vector3.new(0.72, 1.65, 0.72),
					Vector3.new(math.sin(a) * 2.55, 20.6, math.cos(a) * 2.55), GOLD_BRIGHT, Enum.Material.Metal)
			end
		elseif hg == "PlumedHelm" then
			add(model, "PlumeBase", Vector3.new(1.2, 1.4, 2.2), Vector3.new(0, 20.6, 0), hAcc)
			add(model, "PlumeArch", Vector3.new(1.0, 2.2, 4.6), Vector3.new(0, 21.6, 1.0), hAcc, nil, Vector3.new(-16, 0, 0))
		elseif hg == "WingedHelm" then
			for _, s in ipairs({ -1, 1 }) do
				add(model, "HWing1", Vector3.new(0.65, 2.2, 2.2), Vector3.new(s * 3.4, 18.8, 0.2), hAcc, nil, Vector3.new(14, s * 18, -s * 24))
				add(model, "HWing2", Vector3.new(0.55, 1.6, 1.8), Vector3.new(s * 3.9, 20.4, 0.9), hAcc, nil, Vector3.new(18, s * 20, -s * 34))
			end
		elseif hg == "HornedHelm" then
			-- 4-Segment Curving Demon Horns (Ref #1 Style!)
			for _, s in ipairs({ -1, 1 }) do
				add(model, "Horn1", Vector3.new(1.4, 1.0, 1.0), Vector3.new(s * 3.4, 18.8, 0), CHARCOAL, nil, Vector3.new(0, 0, s * 15))
				add(model, "Horn2", Vector3.new(1.4, 0.85, 0.85), Vector3.new(s * 4.5, 19.4, -0.2), CHARCOAL, nil, Vector3.new(0, 0, s * 38))
				add(model, "Horn3", Vector3.new(1.3, 0.72, 0.72), Vector3.new(s * 5.2, 20.4, -0.3), hAcc, Enum.Material.Neon, Vector3.new(0, 0, s * 64))
				add(model, "Horn4", Vector3.new(1.1, 0.52, 0.52), Vector3.new(s * 5.4, 21.5, -0.3), hAcc, Enum.Material.Neon, Vector3.new(0, 0, s * 82))
			end
		end
	elseif hg == "Hood" or hg == "HornedHood" then
		-- Thick Sculpted Classic-Stud Arch Hood with Gold Trim (Ref #4 Style!)
		add(model, "HoodTop", Vector3.new(6.4, 1.6, 6.4), Vector3.new(0, 19.8, 0.2), hCol)
		add(model, "HoodBack", Vector3.new(6.4, 5.6, 1.8), Vector3.new(0, 17.0, 2.5), hCol)
		add(model, "HoodL", Vector3.new(1.3, 5.6, 5.4), Vector3.new(-3.0, 17.0, 0.5), hCol)
		add(model, "HoodR", Vector3.new(1.3, 5.6, 5.4), Vector3.new(3.0, 17.0, 0.5), hCol)
		add(model, "HoodTrimTop", Vector3.new(6.6, 0.55, 0.65), Vector3.new(0, 19.6, -2.65), hAcc, Enum.Material.Metal)
		add(model, "HoodTrimL", Vector3.new(0.55, 5.6, 0.65), Vector3.new(-3.1, 17.0, -2.25), hAcc, Enum.Material.Metal)
		add(model, "HoodTrimR", Vector3.new(0.55, 5.6, 0.65), Vector3.new(3.1, 17.0, -2.25), hAcc, Enum.Material.Metal)
		if hg == "HornedHood" then
			for _, s in ipairs({ -1, 1 }) do
				add(model, "HoodHorn1", Vector3.new(0.85, 2.0, 0.85), Vector3.new(s * 3.2, 20.6, -0.4), hAcc, Enum.Material.Neon, Vector3.new(14, 0, -s * 28))
				add(model, "HoodHorn2", Vector3.new(0.60, 1.6, 0.60), Vector3.new(s * 3.9, 22.0, -0.5), hAcc, Enum.Material.Neon, Vector3.new(18, 0, -s * 16))
			end
		end
	elseif hg == "BandCap" then
		add(model, "CapDome", Vector3.new(5.8, 1.9, 5.8), Vector3.new(0, 19.7, 0), hCol)
		add(model, "CapBand", Vector3.new(6.1, 0.9, 6.1), Vector3.new(0, 18.8, 0), hAcc)
	elseif hg == "FeatheredCap" then
		add(model, "CapMain", Vector3.new(6.2, 1.6, 6.8), Vector3.new(0, 19.7, -0.2), hCol)
		add(model, "CapPeak", Vector3.new(4.2, 1.4, 4.6), Vector3.new(0, 20.9, 0.5), hCol, nil, Vector3.new(-10, 0, 0))
		add(model, "Feather", Vector3.new(0.65, 3.0, 1.0), Vector3.new(2.9, 21.1, 0.6), hAcc, nil, Vector3.new(-12, 0, -22))
	elseif hg == "KettleHelm" then
		add(model, "KettleBrim", Vector3.new(7.8, 0.65, 7.8), Vector3.new(0, 19.0, 0), hCol, Enum.Material.Metal)
		add(model, "KettleDome", Vector3.new(5.9, 2.3, 5.9), Vector3.new(0, 20.2, 0), hCol, Enum.Material.Metal)
	elseif hg == "IronHelm" or hg == "PlumedHelm" or hg == "WingedHelm" or hg == "HornedHelm" then
		add(model, "HelmDome", Vector3.new(6.1, 2.5, 6.1), Vector3.new(0, 19.8, 0), hCol, Enum.Material.Metal)
		add(model, "HelmRidge", Vector3.new(1.0, 0.85, 6.3), Vector3.new(0, 21.2, 0), hAcc, Enum.Material.Metal)
		add(model, "CheekL", Vector3.new(0.85, 3.0, 3.8), Vector3.new(-2.9, 17.3, 0.6), hCol, Enum.Material.Metal)
		add(model, "CheekR", Vector3.new(0.85, 3.0, 3.8), Vector3.new(2.9, 17.3, 0.6), hCol, Enum.Material.Metal)
		if hg == "PlumedHelm" then
			add(model, "Plume", Vector3.new(1.1, 2.2, 4.6), Vector3.new(0, 21.8, 0.8), hAcc, nil, Vector3.new(-14, 0, 0))
		elseif hg == "WingedHelm" then
			for _, s in ipairs({ -1, 1 }) do
				add(model, "HWing", Vector3.new(0.65, 2.6, 2.4), Vector3.new(s * 3.5, 20.2, 0.4), hAcc, nil, Vector3.new(14, s * 18, -s * 26))
			end
		elseif hg == "HornedHelm" then
			for _, s in ipairs({ -1, 1 }) do
				add(model, "Horn1", Vector3.new(1.1, 2.4, 1.1), Vector3.new(s * 3.3, 20.6, 0), hAcc, nil, Vector3.new(10, 0, -s * 30))
			end
		end
	elseif hg == "WizardHat" or hg == "WitchHat" or hg == "HornedWizardHat" then
		add(model, "HatBrim", Vector3.new(9.6, 0.72, 9.6), Vector3.new(0, 19.3, 0), hCol)
		add(model, "HatBrimTrim", Vector3.new(9.9, 0.32, 9.9), Vector3.new(0, 19.05, 0), hAcc, Enum.Material.Metal)
		if spec.SplitHalf then
			add(model, "HatMidL", Vector3.new(2.9, 2.4, 5.6), Vector3.new(-1.45, 20.8, 0.2), hCol)
			add(model, "HatMidR", Vector3.new(2.9, 2.4, 5.6), Vector3.new(1.45, 20.8, 0.2), hAcc)
		else
			add(model, "HatMid", Vector3.new(5.6, 2.4, 5.6), Vector3.new(0, 20.8, 0.2), hCol)
		end
		add(model, "HatBand", Vector3.new(6.0, 0.75, 6.0), Vector3.new(0, 19.95, 0.1), hAcc, if spec.Tier >= 4 then Enum.Material.Neon else Enum.Material.Metal)
		add(model, "HatTip", Vector3.new(3.0, 2.2, 3.0), Vector3.new(0, 22.3, 0.9), hCol, nil, Vector3.new(20, 0, 0))
		if hg == "HornedWizardHat" then
			for _, s in ipairs({ -1, 1 }) do
				add(model, "HatHorn", Vector3.new(0.9, 2.6, 0.9), Vector3.new(s * 3.4, 21.0, -0.2), hAcc, Enum.Material.Neon, Vector3.new(12, 0, -s * 32))
			end
		end
	end

	-- Floating Celestial / Eclipse Halo Ring
	if spec.Halo ~= "None" then
		local haloCol = if (spec.Halo == "Silver" or spec.Halo == "Orbit") then SILVER_GLOW else GOLD_GLOW
		local haloY = if (hg == "WizardHat" or hg == "WitchHat") then 23.4 else 22.6
		for s = 0, 7 do
			local ang = math.rad(s * 45)
			add(model, "HaloSeg_" .. s, Vector3.new(2.3, 0.42, 0.55),
				Vector3.new(math.sin(ang) * 2.85, haloY, math.cos(ang) * 2.85),
				haloCol, Enum.Material.Neon, Vector3.new(0, s * 45, 0))
		end
	end

	-- ============================================================
	-- 5. EPIC BACK ORNAMENTS (Sunburst Halo Ref #3, Clockwork Arch Ref #4, Layered Wings!)
	-- ============================================================
	local backCol = spec.BackCol or sec
	if spec.BackOrnament == "Cape" or spec.BackOrnament == "TornCape" or spec.BackOrnament == "QuiverCape" then
		add(model, "CapeMain", Vector3.new(7.4, 9.6, 0.75), Vector3.new(0, 8.8, 2.85), backCol, nil, Vector3.new(8, 0, 0))
		add(model, "CapeBorderL", Vector3.new(0.55, 9.6, 0.85), Vector3.new(-3.7, 8.8, 2.85), trim, Enum.Material.Metal, Vector3.new(8, 0, 0))
		add(model, "CapeBorderR", Vector3.new(0.55, 9.6, 0.85), Vector3.new(3.7, 8.8, 2.85), trim, Enum.Material.Metal, Vector3.new(8, 0, 0))
		if spec.BackOrnament == "TornCape" then
			add(model, "CapeHem", Vector3.new(7.8, 0.9, 0.85), Vector3.new(0, 4.1, 3.55), trim, Enum.Material.Neon)
		end
	end
	if spec.BackOrnament == "Quiver" or spec.BackOrnament == "QuiverCape" then
		add(model, "Quiver", Vector3.new(2.1, 6.0, 1.8), Vector3.new(1.8, 11.4, 3.1), LEATHER_DK, nil, Vector3.new(0, 0, -18))
		add(model, "QuiverArrows", Vector3.new(1.9, 1.4, 1.6), Vector3.new(2.7, 14.5, 3.1), spec.WeaponCol, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Plastic, Vector3.new(0, 0, -18))
	end
	if spec.BackOrnament == "ClockArch" then
		-- Toothed Golden Clockwork Halo Arch behind shoulders (Ref #4!)
		local archCol = backCol
		for i = -4, 4 do
			local a = math.rad(i * 22)
			local rx, ry = math.sin(a) * 6.8, 14.5 + math.cos(a) * 6.2
			add(model, "ArchSeg_" .. i, Vector3.new(2.4, 1.1, 0.8), Vector3.new(rx, ry, 2.9), archCol, Enum.Material.Metal, Vector3.new(0, 0, -i * 22))
			add(model, "ArchTooth_" .. i, Vector3.new(0.95, 1.2, 0.8), Vector3.new(math.sin(a) * 7.9, 14.5 + math.cos(a) * 7.3, 2.9), archCol, Enum.Material.Metal, Vector3.new(0, 0, -i * 22))
		end
	elseif spec.BackOrnament == "SunHalo" or spec.BackOrnament == "GoldSunWings" then
		-- Radiant Spiked Golden Sunburst Back Halo + Sun-Ray Wings (Ref #3!)
		for i = -4, 4 do
			local a = math.rad(i * 22)
			add(model, "SunRing_" .. i, Vector3.new(2.4, 0.75, 0.55), Vector3.new(math.sin(a) * 6.4, 14.8 + math.cos(a) * 5.8, 3.0), GOLD_BRIGHT, Enum.Material.Neon, Vector3.new(0, 0, -i * 22))
			add(model, "SunSpike_" .. i, Vector3.new(0.95, 2.6, 0.45), Vector3.new(math.sin(a) * 8.1, 14.8 + math.cos(a) * 7.5, 3.0), GOLD_GLOW, Enum.Material.Neon, Vector3.new(0, 0, -i * 22), false, true)
		end
		for _, s in ipairs({ -1, 1 }) do
			for f = 1, 3 do
				local fy = 15.8 - (f - 1) * 2.6
				local flen = 8.4 - (f - 1) * 1.4
				add(model, "SunFeather", Vector3.new(flen, 1.35, 0.42), Vector3.new(s * (4.4 + flen * 0.42), fy, 3.4), GOLD_GLOW, Enum.Material.Neon, Vector3.new(8, -s * 18, s * (26 - f * 12)))
			end
		end
	elseif spec.BackOrnament == "AngelWings" or spec.BackOrnament == "SplitWings" or spec.BackOrnament == "BatWings" then
		local wl = if spec.BackOrnament == "BatWings" then CRIMSON_DK else WHITE
		local wr = if spec.BackOrnament == "SplitWings" then BLACK else wl
		local mL = if spec.BackOrnament == "BatWings" then Enum.Material.Plastic else Enum.Material.Neon
		local mR = if (spec.BackOrnament == "SplitWings" or spec.BackOrnament == "BatWings") then Enum.Material.Plastic else Enum.Material.Neon
		for f = 1, 3 do
			local fy = 15.5 - (f - 1) * 2.4
			local flen = 7.4 - (f - 1) * 1.3
			add(model, "WingL_" .. f, Vector3.new(flen, 1.5, 0.52), Vector3.new(-(3.8 + flen * 0.42), fy, 3.2), wl, mL, Vector3.new(10, 22, 24 - f * 10))
			add(model, "WingR_" .. f, Vector3.new(flen, 1.5, 0.52), Vector3.new(3.8 + flen * 0.42, fy, 3.2), wr, mR, Vector3.new(10, -22, -(24 - f * 10)))
		end
	end

	-- ============================================================
	-- 6. LAYERED CURVED PAULDRONS & GAUNTLET ARMS (RightArmGroup & LeftArmGroup)
	-- ============================================================
	local rArmCol = if spec.BareArms then skin elseif spec.SplitHalf then sec else prim
	local lArmCol = if spec.BareArms then skin else prim

	-- Right Arm + Layered Gauntlet Cuff + Hand
	add(rightArmFolder, "RightArm", Vector3.new(3.2, 6.8, 3.4), Vector3.new(5.6, 10.2, -0.5), rArmCol, nil, Vector3.new(18, 0, 0), true)
	add(rightArmFolder, "RightCuff", Vector3.new(3.7, 1.6, 3.8), Vector3.new(5.6, 8.2, -1.2), trim, Enum.Material.Metal, Vector3.new(18, 0, 0))
	add(rightArmFolder, "RightHand", Vector3.new(2.9, 1.8, 2.9), Vector3.new(5.6, 6.8, -1.7), skin, nil, Vector3.new(18, 0, 0))

	-- Left Arm + Layered Gauntlet Cuff + Hand
	add(leftArmFolder, "LeftArm", Vector3.new(3.2, 6.8, 3.4), Vector3.new(-5.6, 10.2, -0.4), lArmCol, nil, Vector3.new(15, 0, 0), true)
	add(leftArmFolder, "LeftCuff", Vector3.new(3.7, 1.6, 3.8), Vector3.new(-5.6, 8.2, -1.0), trim, Enum.Material.Metal, Vector3.new(15, 0, 0))
	add(leftArmFolder, "LeftHand", Vector3.new(2.9, 1.8, 2.9), Vector3.new(-5.6, 6.8, -1.4), skin, nil, Vector3.new(15, 0, 0))

	-- Multi-Tiered Curved Pauldrons (Refs #1, #2, #3, #4, #5 Signature Look!)
	local pStyle = spec.Pauldrons
	if pStyle ~= "None" then
		local tiers = if pStyle == "Small" then 1 elseif pStyle == "Tiered2" then 2 elseif (pStyle == "Tiered3" or pStyle == "Spiked3") then 3 else 4
		for _, side in ipairs({ -1, 1 }) do
			local grp = if side < 0 then leftArmFolder else rightArmFolder
			local pCol = if spec.SplitHalf then (if side < 0 then prim else sec) else prim
			for ti = 1, tiers do
				local w = 4.2 + (ti - 1) * 0.65
				local d = 4.4 + (ti - 1) * 0.55
				local y = 14.3 - (ti - 1) * 0.95
				local x = side * (5.6 + (ti - 1) * 0.35)
				local col = if ti % 2 == 0 then sec else pCol
				add(grp, "PauldronT" .. ti, Vector3.new(w, 1.0, d), Vector3.new(x, y, -0.1), col, nil, Vector3.new(0, 0, -side * (12 + ti * 6)), ti == 1)
				-- Gold / glowing edge trim band between pauldron tiers!
				if ti >= 2 then
					add(grp, "PauldronTrim" .. ti, Vector3.new(w + 0.25, 0.34, d + 0.25), Vector3.new(x, y - 0.45, -0.1),
						trim, if spec.Tier >= 6 then Enum.Material.Neon else Enum.Material.Metal, Vector3.new(0, 0, -side * (12 + ti * 6)))
				end
			end
			-- Spikes or Royal Plates atop the Pauldrons!
			if pStyle == "Spiked3" or pStyle == "Infernal4" then
				add(grp, "PSpike1", Vector3.new(0.85, 2.2, 0.85), Vector3.new(side * 6.8, 15.6, -0.5), trim, if spec.Tier >= 6 then Enum.Material.Neon else Enum.Material.Metal, Vector3.new(0, 0, -side * 28), false, true)
				add(grp, "PSpike2", Vector3.new(0.75, 1.8, 0.75), Vector3.new(side * 6.3, 15.8, 1.1), trim, if spec.Tier >= 6 then Enum.Material.Neon else Enum.Material.Metal, Vector3.new(12, 0, -side * 18), false, true)
			elseif pStyle == "Royal4" or pStyle == "Divine4" then
				add(grp, "PCrest", Vector3.new(1.1, 2.4, 2.2), Vector3.new(side * 6.2, 15.7, 0), GOLD_GLOW, if pStyle == "Divine4" then Enum.Material.Neon else Enum.Material.Metal, Vector3.new(0, 0, -side * 20), false, true)
			end
		end
	end

	-- ============================================================
	-- 7. ORNATE MULTI-PART WEAPONS (Inside RightArmGroup!)
	-- ============================================================
	local wp = spec.Weapon
	if wp == "Pitchfork" then
		add(rightArmFolder, "Shaft", Vector3.new(0.85, 17.0, 0.85), Vector3.new(5.8, 12.2, -3.5), WOOD, nil, Vector3.new(-14, 0, 0))
		add(rightArmFolder, "ForkCross", Vector3.new(4.2, 0.85, 0.85), Vector3.new(5.8, 19.8, -5.4), IRON_DARK, Enum.Material.Metal, Vector3.new(-14, 0, 0))
		for _, fx in ipairs({ -1.65, 0, 1.65 }) do
			add(rightArmFolder, "Prong", Vector3.new(0.55, 3.6, 0.55), Vector3.new(5.8 + fx, 21.6, -5.85), IRON_DARK, Enum.Material.Metal, Vector3.new(-14, 0, 0), false, true)
		end
	elseif wp == "Club" then
		add(rightArmFolder, "Grip", Vector3.new(1.0, 5.4, 1.0), Vector3.new(5.8, 9.0, -3.2), WOOD, nil, Vector3.new(-16, 0, 0))
		add(rightArmFolder, "Head", Vector3.new(2.5, 5.6, 2.5), Vector3.new(5.8, 13.4, -4.4), WOOD, nil, Vector3.new(-16, 0, 0))
		add(rightArmFolder, "Band1", Vector3.new(2.85, 0.9, 2.85), Vector3.new(5.8, 14.8, -4.8), IRON_DARK, Enum.Material.Metal, Vector3.new(-16, 0, 0))
		add(rightArmFolder, "Band2", Vector3.new(2.85, 0.9, 2.85), Vector3.new(5.8, 12.0, -4.0), IRON_DARK, Enum.Material.Metal, Vector3.new(-16, 0, 0))
	elseif wp == "ShortSword" or wp == "Sword" or wp == "Greatsword" then
		-- Ornate Multi-Part Sword with Pommel, Stepped Crossguard, Fuller Stripe & Wedge Tip (Ref #5!)
		local bLen = if wp == "ShortSword" then 8.2 elseif wp == "Sword" then 11.4 else 15.2
		local bW = if wp == "Greatsword" then 2.8 else 1.9
		add(rightArmFolder, "Pommel", Vector3.new(1.3, 1.2, 1.3), Vector3.new(5.8, 5.6, -2.8), trim, Enum.Material.Metal, Vector3.new(0, 45, 0))
		add(rightArmFolder, "Grip", Vector3.new(0.95, 3.0, 0.95), Vector3.new(5.8, 7.2, -3.1), LEATHER_DK)
		add(rightArmFolder, "Crossguard", Vector3.new(4.4, 1.0, 1.35), Vector3.new(5.8, 8.7, -3.4), trim, Enum.Material.Metal)
		add(rightArmFolder, "GuardGem", Vector3.new(1.1, 1.1, 1.55), Vector3.new(5.8, 8.7, -3.4), wCore, Enum.Material.Neon, Vector3.new(0, 0, 45))
		add(rightArmFolder, "Blade", Vector3.new(0.75, bLen, bW), Vector3.new(5.8, 9.1 + bLen * 0.5, -3.9), spec.WeaponCol, wMat, Vector3.new(-10, 0, 0))
		-- Glowing Center Fuller Stripe!
		add(rightArmFolder, "BladeFuller", Vector3.new(0.92, bLen * 0.84, bW * 0.34), Vector3.new(5.8, 9.1 + bLen * 0.48, -3.9), wCore, Enum.Material.Neon, Vector3.new(-10, 0, 0))
		add(rightArmFolder, "BladeTip", Vector3.new(0.75, 2.2, bW), Vector3.new(5.8, 9.1 + bLen + 1.0, -4.15 - bLen * 0.17), spec.WeaponCol, wMat, Vector3.new(-10, 0, 0), false, true)
	elseif wp == "Spear" then
		-- Ornate Halberd / Lance (Ref #2 Style!)
		add(rightArmFolder, "Shaft", Vector3.new(0.90, 18.0, 0.90), Vector3.new(5.8, 11.4, -3.6), if spec.Tier >= 3 then WHITE else WOOD, nil, Vector3.new(-14, 0, 0))
		add(rightArmFolder, "Collar", Vector3.new(1.65, 1.9, 1.65), Vector3.new(5.8, 18.2, -5.3), trim, Enum.Material.Metal, Vector3.new(-14, 0, 0))
		add(rightArmFolder, "CrossWingL", Vector3.new(1.8, 1.2, 0.65), Vector3.new(4.3, 18.2, -5.3), trim, Enum.Material.Metal, Vector3.new(-14, 0, 28), false, true)
		add(rightArmFolder, "CrossWingR", Vector3.new(1.8, 1.2, 0.65), Vector3.new(7.3, 18.2, -5.3), trim, Enum.Material.Metal, Vector3.new(-14, 0, -28), false, true)
		add(rightArmFolder, "SpearBlade", Vector3.new(0.72, 6.2, 2.4), Vector3.new(5.8, 21.8, -6.2), spec.WeaponCol, wMat, Vector3.new(-14, 0, 0))
		add(rightArmFolder, "SpearCore", Vector3.new(0.92, 5.2, 0.75), Vector3.new(5.8, 21.8, -6.2), wCore, Enum.Material.Neon, Vector3.new(-14, 0, 0))
	elseif wp == "Hammer" then
		add(rightArmFolder, "Shaft", Vector3.new(1.1, 14.2, 1.1), Vector3.new(5.8, 11.2, -3.6), WOOD, nil, Vector3.new(-12, 0, 0))
		add(rightArmFolder, "ShaftRing", Vector3.new(1.5, 1.2, 1.5), Vector3.new(5.8, 14.8, -4.4), trim, Enum.Material.Metal, Vector3.new(-12, 0, 0))
		add(rightArmFolder, "HeadCore", Vector3.new(4.4, 4.6, 7.6), Vector3.new(5.8, 17.6, -5.0), spec.WeaponCol, wMat, Vector3.new(-12, 0, 0))
		add(rightArmFolder, "HeadBand", Vector3.new(4.8, 1.4, 8.0), Vector3.new(5.8, 17.6, -5.0), trim, Enum.Material.Metal, Vector3.new(-12, 0, 0))
		add(rightArmFolder, "HeadFaceF", Vector3.new(3.8, 3.8, 0.6), Vector3.new(5.8, 18.4, -8.8), wCore, Enum.Material.Neon, Vector3.new(-12, 0, 0))
		add(rightArmFolder, "HeadFaceB", Vector3.new(3.8, 3.8, 0.6), Vector3.new(5.8, 16.8, -1.2), wCore, Enum.Material.Neon, Vector3.new(-12, 0, 0))
	elseif wp == "Bow" then
		add(rightArmFolder, "BowGrip", Vector3.new(0.9, 2.2, 1.0), Vector3.new(5.6, 9.0, -4.2), LEATHER_DK)
		add(rightArmFolder, "LimbTop1", Vector3.new(0.8, 4.8, 1.1), Vector3.new(5.6, 11.8, -4.8), spec.WeaponCol, wMat, Vector3.new(22, 0, 0))
		add(rightArmFolder, "LimbTop2", Vector3.new(0.7, 3.0, 0.9), Vector3.new(5.6, 14.4, -3.6), trim, wMat, Vector3.new(-18, 0, 0))
		add(rightArmFolder, "LimbBot1", Vector3.new(0.8, 4.8, 1.1), Vector3.new(5.6, 6.2, -4.8), spec.WeaponCol, wMat, Vector3.new(-22, 0, 0))
		add(rightArmFolder, "LimbBot2", Vector3.new(0.7, 3.0, 0.9), Vector3.new(5.6, 3.6, -3.6), trim, wMat, Vector3.new(18, 0, 0))
		add(rightArmFolder, "BowString", Vector3.new(0.22, 10.6, 0.22), Vector3.new(5.6, 9.0, -2.9), WHITE, Enum.Material.SmoothPlastic)
		add(rightArmFolder, "Arrow", Vector3.new(0.50, 0.50, 8.8), Vector3.new(5.6, 9.0, -5.6), wCore, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Metal)
	elseif wp == "Crossbow" then
		add(rightArmFolder, "Stock", Vector3.new(1.5, 1.5, 8.4), Vector3.new(5.2, 8.6, -5.2), LEATHER_DK)
		add(rightArmFolder, "ProdL", Vector3.new(4.4, 0.95, 1.3), Vector3.new(3.2, 8.9, -7.6), spec.WeaponCol, wMat, Vector3.new(0, 18, 0))
		add(rightArmFolder, "ProdR", Vector3.new(4.4, 0.95, 1.3), Vector3.new(7.2, 8.9, -7.6), spec.WeaponCol, wMat, Vector3.new(0, -18, 0))
		add(rightArmFolder, "Bolt", Vector3.new(0.55, 0.55, 6.8), Vector3.new(5.2, 9.4, -6.4), wCore, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Metal)
	elseif wp == "CrystalStaff" or wp == "SunStaff" or wp == "YinYangStaff" then
		-- Ornate Banded Wizard Staff with Astrolabe / Sun Ring Head (Refs #3, #4!)
		add(rightArmFolder, "Shaft", Vector3.new(1.0, 17.6, 1.0), Vector3.new(5.8, 11.4, -3.6), if spec.Tier >= 5 then GOLD_MID else WOOD, nil, Vector3.new(-6, 0, 0))
		for _, ry in ipairs({ 6.8, 12.2, 16.8 }) do
			add(rightArmFolder, "StaffRing", Vector3.new(1.45, 0.85, 1.45), Vector3.new(5.8, ry, -3.6 - (ry - 11.4) * 0.1), trim, Enum.Material.Metal, Vector3.new(-6, 0, 0))
		end
		add(rightArmFolder, "CoreOrb", Vector3.new(3.0, 3.4, 3.0), Vector3.new(5.8, 20.6, -4.6), spec.WeaponCol, Enum.Material.Neon, Vector3.new(0, 45, 0))
		if wp == "SunStaff" or spec.Tier >= 5 then
			for s = 0, 7 do
				local a = math.rad(s * 45)
				add(rightArmFolder, "Astrolabe_" .. s, Vector3.new(1.6, 0.55, 0.55),
					Vector3.new(5.8 + math.cos(a) * 2.6, 20.6 + math.sin(a) * 2.6, -4.6),
					GOLD_GLOW, Enum.Material.Neon, Vector3.new(0, 0, s * 45))
			end
		elseif wp == "YinYangStaff" then
			add(rightArmFolder, "YinHalf", Vector3.new(1.55, 3.5, 3.1), Vector3.new(6.6, 20.6, -4.6), BLACK)
		end
	elseif wp == "StarWand" then
		add(rightArmFolder, "WandShaft", Vector3.new(0.75, 9.2, 0.75), Vector3.new(5.8, 10.6, -3.8), GOLD_MID, Enum.Material.Metal, Vector3.new(-16, 0, 0))
		add(rightArmFolder, "StarA", Vector3.new(2.8, 2.8, 0.9), Vector3.new(5.8, 15.6, -5.2), spec.WeaponCol, Enum.Material.Neon, Vector3.new(0, 0, 45))
		add(rightArmFolder, "StarB", Vector3.new(2.8, 2.8, 0.9), Vector3.new(5.8, 15.6, -5.2), spec.WeaponCol, Enum.Material.Neon)
	elseif wp == "Broom" then
		add(rightArmFolder, "BroomStick", Vector3.new(0.82, 16.5, 0.82), Vector3.new(5.6, 11.0, -3.4), WOOD, nil, Vector3.new(-26, 0, 0))
		add(rightArmFolder, "BroomTie", Vector3.new(2.2, 0.9, 2.2), Vector3.new(5.6, 5.8, -0.8), trim, Enum.Material.Metal, Vector3.new(-26, 0, 0))
		add(rightArmFolder, "BroomStraw", Vector3.new(3.4, 4.2, 3.4), Vector3.new(5.6, 4.0, 0.1), BURLAP, nil, Vector3.new(-26, 0, 0))
	end

	-- ============================================================
	-- 8. ORNATE GOLD-FRAMED SHIELDS, FLASK & MAGIC ORB (LeftArmGroup!)
	-- ============================================================
	local oh = spec.Offhand
	local ohCol = spec.OffhandCol or trim
	if oh == "RoundShield" then
		add(leftArmFolder, "ShieldBody", Vector3.new(1.1, 7.2, 7.2), Vector3.new(-7.2, 8.8, -2.5), ohCol)
		add(leftArmFolder, "ShieldRim", Vector3.new(1.3, 7.8, 1.0), Vector3.new(-7.2, 8.8, -2.5), STEEL, Enum.Material.Metal)
		add(leftArmFolder, "ShieldBoss", Vector3.new(1.5, 2.4, 2.4), Vector3.new(-7.4, 8.8, -2.5), trim, Enum.Material.Metal, Vector3.new(45, 0, 0))
	elseif oh == "KiteShield" or oh == "TowerShield" then
		-- Gold-Framed Studded Shield with Center Emblem (Ref #2 Style!)
		local shH = if oh == "TowerShield" then 11.8 else 8.8
		local shW = if oh == "TowerShield" then 7.2 else 6.2
		add(leftArmFolder, "ShieldFace", Vector3.new(1.1, shH, shW), Vector3.new(-7.3, 8.6, -2.8), ohCol)
		add(leftArmFolder, "FrameTop", Vector3.new(1.35, 0.85, shW + 0.8), Vector3.new(-7.3, 8.6 + shH * 0.5, -2.8), trim, Enum.Material.Metal)
		add(leftArmFolder, "FrameBot", Vector3.new(1.35, 0.85, shW + 0.8), Vector3.new(-7.3, 8.6 - shH * 0.5, -2.8), trim, Enum.Material.Metal)
		add(leftArmFolder, "FrameF", Vector3.new(1.35, shH + 0.8, 0.85), Vector3.new(-7.3, 8.6, -2.8 - shW * 0.5), trim, Enum.Material.Metal)
		add(leftArmFolder, "FrameB", Vector3.new(1.35, shH + 0.8, 0.85), Vector3.new(-7.3, 8.6, -2.8 + shW * 0.5), trim, Enum.Material.Metal)
		add(leftArmFolder, "ShieldGem", Vector3.new(1.55, 2.6, 2.6), Vector3.new(-7.5, 9.0, -2.8), wCore, if spec.Tier >= 3 then Enum.Material.Neon else Enum.Material.Metal, Vector3.new(45, 0, 0))
	elseif oh == "PotionFlask" then
		add(leftArmFolder, "FlaskBody", Vector3.new(2.5, 2.6, 2.5), Vector3.new(-5.8, 7.8, -3.2), ohCol, if spec.OffhandGlow then Enum.Material.Neon else Enum.Material.Glass)
		add(leftArmFolder, "FlaskNeck", Vector3.new(1.0, 1.3, 1.0), Vector3.new(-5.8, 9.6, -3.2), WHITE, Enum.Material.Glass)
		add(leftArmFolder, "FlaskCork", Vector3.new(0.9, 0.7, 0.9), Vector3.new(-5.8, 10.4, -3.2), WOOD)
	elseif oh == "MagicOrb" then
		add(leftArmFolder, "MagicOrb", Vector3.new(2.8, 2.8, 2.8), Vector3.new(-5.8, 8.2, -3.4), ohCol, Enum.Material.Neon, Vector3.new(0, 45, 45))
	end

	-- ============================================================
	-- 9. SCALE DOWN FROM 4x MASTER TO EXACT UNIFORM PLAYABLE HEIGHT & PLACE AT basePos!
	-- ============================================================
	model:ScaleTo(MASTER_SCALE)
	-- Store exact scaled shoulder pivot offsets so FxController animates Swing / Shoot / Cast with 0 drift!
	model:SetAttribute("RightShoulderLocal", MASTER_RIGHT_SHOULDER * MASTER_SCALE)
	model:SetAttribute("LeftShoulderLocal", MASTER_LEFT_SHOULDER * MASTER_SCALE)

	-- Exact ground placement: Root bottom was Y=0.00 -> after ScaleTo(MASTER_SCALE), Root sits at Y = 0.5 * MASTER_SCALE!
	local curPivot = model:GetPivot()
	local shift = basePos - Vector3.new(0, 0, 0)
	model:PivotTo(CFrame.new(shift) * curPivot)

	return model
end

return HeroModels
