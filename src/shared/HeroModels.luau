--!strict

-- All 56 Unique Classic Old-Roblox Stud Hero Models (Common -> Divine)
-- Matched 1:1 to every Hero Profile with 100% UNIFORM character height & articulated Swing/Shoot/Cast arms!

local Units = require(script.Parent:WaitForChild("Units"))

local HeroModels = {}

export type AttackAnimType = "Swing" | "Shoot" | "Cast"

type HeroVisualSpec = {
	Anim: AttackAnimType,
	Primary: Color3,      -- Main armor / robe / tunic
	Secondary: Color3,    -- Trim / cape / inner robe / split-half color
	Trim: Color3,         -- Gold / silver / leather / rune border
	Boots: Color3,        -- Boots / legs
	WeaponCol: Color3,    -- Main weapon blade / crystal / bow color
	WeaponGlow: boolean?, -- Neon glowing weapon?
	Skin: Color3?,        -- Default classic Roblox yellow
	EyeCol: Color3?,      -- Glowing eyes for Epic/Mythic/Divine?
	EyeGlow: boolean?,
	SplitHalf: boolean?,  -- Secret Yin-Yang half-white / half-black body!
	Robe: boolean?,       -- Robe skirt over legs (Mages / Witches)
	BareArms: boolean?,   -- Sleeveless arms (Tailson)
	Pauldrons: "None" | "Small" | "Heavy" | "Spiked" | "Winged",
	Headgear: "None" | "Hood" | "BandCap" | "FeatheredCap" | "KettleHelm" | "IronHelm" | "VisorHelm" | "PlumedHelm" | "WingedHelm" | "HornedHelm" | "CrownedHelm" | "WizardHat" | "WitchHat" | "HornedWizardHat" | "HornedHood",
	HeadgearCol: Color3?,
	HeadgearAccent: Color3?,
	Hair: "None" | "BlackHair" | "WhiteBeard" | "BlackBeard" | "Goatee",
	Halo: "None" | "Silver" | "Gold" | "Solar" | "Orbit",
	Back: "None" | "Cape" | "TornCape" | "Quiver" | "QuiverCape" | "AngelWings" | "GoldWings" | "BatWings" | "SplitWings",
	BackCol: Color3?,
	Weapon: "Pitchfork" | "Club" | "ShortSword" | "Sword" | "Greatsword" | "Spear" | "Hammer" | "Bow" | "Crossbow" | "CrystalStaff" | "SunStaff" | "YinYangStaff" | "StarWand" | "Broom",
	Offhand: "None" | "RoundShield" | "KiteShield" | "TowerShield" | "PotionFlask" | "MagicOrb",
	OffhandCol: Color3?,
	OffhandGlow: boolean?,
}

-- Shared Palette Constants matching all 8 Rarity Contact Sheets 1:1
local YELLOW_SKIN = Color3.fromRGB(255, 214, 52)
local WHITE       = Color3.fromRGB(244, 246, 252)
local BLACK       = Color3.fromRGB(24, 24, 32)
local DARK_SLATE  = Color3.fromRGB(46, 48, 62)
local STEEL       = Color3.fromRGB(162, 172, 188)
local IRON_DARK   = Color3.fromRGB(108, 116, 130)
local LEATHER     = Color3.fromRGB(132, 84, 48)
local LEATHER_DK  = Color3.fromRGB(92, 58, 34)
local BURLAP      = Color3.fromRGB(178, 144, 98)
local WOOD        = Color3.fromRGB(122, 76, 42)

local GREEN_MID   = Color3.fromRGB(64, 146, 72)
local GREEN_DK    = Color3.fromRGB(42, 98, 52)
local GREEN_GLOW  = Color3.fromRGB(116, 255, 118)

local BLUE_MID    = Color3.fromRGB(58, 112, 198)
local BLUE_DK     = Color3.fromRGB(36, 62, 122)
local FROST_GLOW  = Color3.fromRGB(98, 224, 255)

local PURP_MID    = Color3.fromRGB(112, 48, 174)
local PURP_DK     = Color3.fromRGB(44, 32, 66)
local PURP_GLOW   = Color3.fromRGB(204, 96, 255)

local GOLD_BRIGHT = Color3.fromRGB(248, 200, 56)
local GOLD_MID    = Color3.fromRGB(214, 158, 36)
local GOLD_GLOW   = Color3.fromRGB(255, 226, 98)
local CRIMSON     = Color3.fromRGB(178, 36, 46)
local CRIMSON_DK  = Color3.fromRGB(98, 22, 32)
local HELL_GLOW   = Color3.fromRGB(255, 68, 52)
local SILVER_GLOW = Color3.fromRGB(234, 242, 255)

local HERO_SPECS: { [string]: HeroVisualSpec } = {
	-- ============================================================
	-- COMMON (7) — Rustic Earth Brown, Slate Blue, Iron Steel
	-- ============================================================
	fork_guy = {
		Anim = "Swing",
		Primary = BURLAP, Secondary = LEATHER_DK, Trim = LEATHER, Boots = LEATHER_DK,
		WeaponCol = IRON_DARK, Pauldrons = "None",
		Headgear = "Hood", HeadgearCol = LEATHER, Hair = "None", Halo = "None", Back = "None",
		Weapon = "Pitchfork", Offhand = "None",
	},
	squire = {
		Anim = "Swing",
		Primary = STEEL, Secondary = LEATHER, Trim = IRON_DARK, Boots = LEATHER_DK,
		WeaponCol = Color3.fromRGB(214, 222, 234), Pauldrons = "Small",
		Headgear = "IronHelm", HeadgearCol = STEEL, Hair = "None", Halo = "None", Back = "None",
		Weapon = "ShortSword", Offhand = "RoundShield", OffhandCol = LEATHER,
	},
	hunter = {
		Anim = "Shoot",
		Primary = LEATHER, Secondary = GREEN_MID, Trim = LEATHER_DK, Boots = LEATHER_DK,
		WeaponCol = WOOD, Pauldrons = "None",
		Headgear = "BandCap", HeadgearCol = LEATHER, HeadgearAccent = GREEN_MID, Hair = "None", Halo = "None", Back = "Quiver",
		Weapon = "Bow", Offhand = "None",
	},
	shield_recruit = {
		Anim = "Swing",
		Primary = STEEL, Secondary = IRON_DARK, Trim = LEATHER, Boots = IRON_DARK,
		WeaponCol = WOOD, Pauldrons = "Heavy",
		Headgear = "VisorHelm", HeadgearCol = STEEL, Hair = "None", Halo = "None", Back = "None",
		Weapon = "Club", Offhand = "RoundShield", OffhandCol = LEATHER,
	},
	herb_witch = {
		Anim = "Cast",
		Primary = Color3.fromRGB(92, 74, 108), Secondary = Color3.fromRGB(64, 52, 78), Trim = LEATHER, Boots = LEATHER_DK,
		WeaponCol = WOOD, Robe = true, Pauldrons = "None",
		Headgear = "WitchHat", HeadgearCol = Color3.fromRGB(82, 66, 98), Hair = "BlackHair", Halo = "None", Back = "None",
		Weapon = "Broom", Offhand = "PotionFlask", OffhandCol = PURP_GLOW, OffhandGlow = true,
	},
	apprentice_mage = {
		Anim = "Cast",
		Primary = Color3.fromRGB(84, 110, 146), Secondary = LEATHER, Trim = Color3.fromRGB(118, 148, 186), Boots = LEATHER_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WizardHat", HeadgearCol = Color3.fromRGB(92, 120, 158), Hair = "None", Halo = "None", Back = "None",
		Weapon = "CrystalStaff", Offhand = "None",
	},
	tailson = {
		Anim = "Swing",
		Primary = LEATHER, Secondary = LEATHER_DK, Trim = IRON_DARK, Boots = LEATHER_DK,
		WeaponCol = STEEL, BareArms = true, Pauldrons = "None",
		Headgear = "KettleHelm", HeadgearCol = STEEL, Hair = "None", Halo = "None", Back = "None",
		Weapon = "Spear", Offhand = "RoundShield", OffhandCol = LEATHER,
	},

	-- ============================================================
	-- UNCOMMON (7) — Forest Emerald Green + Steel & Lime Magic
	-- ============================================================
	ember_adept = {
		Anim = "Cast",
		Primary = GREEN_MID, Secondary = GREEN_DK, Trim = GOLD_MID, Boots = LEATHER_DK,
		WeaponCol = GREEN_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WizardHat", HeadgearCol = GREEN_MID, Hair = "Goatee", Halo = "None", Back = "Cape", BackCol = GREEN_DK,
		Weapon = "CrystalStaff", Offhand = "MagicOrb", OffhandCol = GREEN_GLOW, OffhandGlow = true,
	},
	moss_witch = {
		Anim = "Cast",
		Primary = GREEN_MID, Secondary = Color3.fromRGB(68, 74, 86), Trim = LEATHER, Boots = GREEN_DK,
		WeaponCol = WOOD, Robe = true, Pauldrons = "None",
		Headgear = "WitchHat", HeadgearCol = GREEN_MID, Hair = "BlackHair", Halo = "None", Back = "Cape", BackCol = GREEN_DK,
		Weapon = "Broom", Offhand = "PotionFlask", OffhandCol = GREEN_GLOW, OffhandGlow = true,
	},
	oak_defender = {
		Anim = "Swing",
		Primary = Color3.fromRGB(86, 124, 78), Secondary = IRON_DARK, Trim = STEEL, Boots = Color3.fromRGB(72, 102, 68),
		WeaponCol = STEEL, Pauldrons = "Heavy",
		Headgear = "VisorHelm", HeadgearCol = Color3.fromRGB(86, 124, 78), Hair = "None", Halo = "None", Back = "None",
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = Color3.fromRGB(92, 134, 82),
	},
	swordbearer = {
		Anim = "Swing",
		Primary = STEEL, Secondary = GREEN_MID, Trim = IRON_DARK, Boots = IRON_DARK,
		WeaponCol = Color3.fromRGB(224, 232, 244), Pauldrons = "Heavy",
		Headgear = "IronHelm", HeadgearCol = STEEL, HeadgearAccent = GREEN_MID, Hair = "None", Halo = "None", Back = "None",
		Weapon = "Greatsword", Offhand = "None",
	},
	tower_archer = {
		Anim = "Shoot",
		Primary = GREEN_MID, Secondary = GREEN_DK, Trim = LEATHER, Boots = LEATHER_DK,
		WeaponCol = WOOD, Pauldrons = "None",
		Headgear = "FeatheredCap", HeadgearCol = GREEN_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "None", Back = "Quiver",
		Weapon = "Bow", Offhand = "None",
	},
	town_guard = {
		Anim = "Swing",
		Primary = STEEL, Secondary = GREEN_MID, Trim = GOLD_MID, Boots = STEEL,
		WeaponCol = Color3.fromRGB(224, 234, 246), Pauldrons = "Heavy",
		Headgear = "PlumedHelm", HeadgearCol = STEEL, HeadgearAccent = GREEN_MID, Hair = "None", Halo = "None", Back = "None",
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = GREEN_MID,
	},
	trapper = {
		Anim = "Shoot",
		Primary = Color3.fromRGB(102, 122, 74), Secondary = LEATHER, Trim = LEATHER_DK, Boots = LEATHER_DK,
		WeaponCol = WOOD, Pauldrons = "Small",
		Headgear = "Hood", HeadgearCol = Color3.fromRGB(96, 114, 68), Hair = "None", Halo = "None", Back = "Quiver",
		Weapon = "Crossbow", Offhand = "None",
	},

	-- ============================================================
	-- RARE (7) — Sapphire Ice-Blue + Gold Trim + Glowing Frost Weapons
	-- ============================================================
	crossbowman = {
		Anim = "Shoot",
		Primary = BLUE_MID, Secondary = BLUE_DK, Trim = STEEL, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Pauldrons = "Small",
		Headgear = "IronHelm", HeadgearCol = BLUE_MID, Hair = "None", Halo = "None", Back = "Quiver",
		Weapon = "Crossbow", Offhand = "None",
	},
	forest_scout = {
		Anim = "Shoot",
		Primary = LEATHER, Secondary = BLUE_MID, Trim = BLUE_DK, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Pauldrons = "Small",
		Headgear = "Hood", HeadgearCol = BLUE_MID, Hair = "None", Halo = "None", Back = "QuiverCape", BackCol = BLUE_MID,
		Weapon = "Bow", Offhand = "None",
	},
	frost_adept = {
		Anim = "Cast",
		Primary = BLUE_MID, Secondary = BLUE_DK, Trim = GOLD_BRIGHT, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WizardHat", HeadgearCol = BLUE_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "Goatee", Halo = "None", Back = "Cape", BackCol = BLUE_DK,
		Weapon = "CrystalStaff", Offhand = "MagicOrb", OffhandCol = FROST_GLOW, OffhandGlow = true,
	},
	iron_bulwark = {
		Anim = "Swing",
		Primary = BLUE_MID, Secondary = BLUE_DK, Trim = GOLD_MID, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Pauldrons = "Heavy",
		Headgear = "WingedHelm", HeadgearCol = BLUE_MID, HeadgearAccent = STEEL, Hair = "None", Halo = "None", Back = "None",
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = BLUE_MID,
	},
	man_at_arms = {
		Anim = "Swing",
		Primary = BLUE_DK, Secondary = DARK_SLATE, Trim = FROST_GLOW, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Pauldrons = "Heavy",
		Headgear = "WingedHelm", HeadgearCol = BLUE_DK, HeadgearAccent = BLUE_MID, Hair = "None", Halo = "None", Back = "Cape", BackCol = BLUE_DK,
		Weapon = "Greatsword", Offhand = "None",
	},
	sergeant = {
		Anim = "Swing",
		Primary = STEEL, Secondary = BLUE_MID, Trim = GOLD_MID, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Pauldrons = "Heavy",
		Headgear = "PlumedHelm", HeadgearCol = STEEL, HeadgearAccent = BLUE_MID, Hair = "None", Halo = "None", Back = "Cape", BackCol = BLUE_MID,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = BLUE_MID,
	},
	swamp_witch = {
		Anim = "Cast",
		Primary = Color3.fromRGB(78, 86, 178), Secondary = BLUE_DK, Trim = FROST_GLOW, Boots = BLUE_DK,
		WeaponCol = FROST_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WitchHat", HeadgearCol = Color3.fromRGB(76, 84, 172), HeadgearAccent = SILVER_GLOW, Hair = "BlackHair", Halo = "None", Back = "Cape", BackCol = BLUE_DK,
		Weapon = "CrystalStaff", Offhand = "PotionFlask", OffhandCol = FROST_GLOW, OffhandGlow = true,
	},

	-- ============================================================
	-- EPIC (7) — Royal Amethyst Purple + Dark Obsidian + Gold Trim
	-- ============================================================
	falcon_marksman = {
		Anim = "Shoot",
		Primary = PURP_DK, Secondary = PURP_MID, Trim = GOLD_BRIGHT, Boots = LEATHER_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, Pauldrons = "Small",
		Headgear = "Hood", HeadgearCol = PURP_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "None", Back = "QuiverCape", BackCol = PURP_MID,
		Weapon = "Bow", Offhand = "None",
	},
	hex_witch = {
		Anim = "Cast",
		Primary = PURP_MID, Secondary = PURP_DK, Trim = GOLD_BRIGHT, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "Small",
		Headgear = "WitchHat", HeadgearCol = PURP_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "BlackHair", Halo = "None", Back = "Cape", BackCol = PURP_DK,
		Weapon = "CrystalStaff", Offhand = "PotionFlask", OffhandCol = PURP_GLOW, OffhandGlow = true,
	},
	iron_duelist = {
		Anim = "Swing",
		Primary = PURP_DK, Secondary = BLACK, Trim = PURP_GLOW, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, EyeCol = PURP_GLOW, EyeGlow = true, Pauldrons = "Spiked",
		Headgear = "WingedHelm", HeadgearCol = PURP_DK, HeadgearAccent = PURP_GLOW, Hair = "None", Halo = "None", Back = "Cape", BackCol = PURP_MID,
		Weapon = "Greatsword", Offhand = "None",
	},
	shadow_bowman = {
		Anim = "Shoot",
		Primary = PURP_DK, Secondary = PURP_MID, Trim = PURP_GLOW, Boots = LEATHER_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, Pauldrons = "Spiked",
		Headgear = "IronHelm", HeadgearCol = PURP_DK, HeadgearAccent = PURP_GLOW, Hair = "None", Halo = "None", Back = "Quiver",
		Weapon = "Crossbow", Offhand = "None",
	},
	silver_vanguard = {
		Anim = "Swing",
		Primary = PURP_DK, Secondary = PURP_MID, Trim = GOLD_BRIGHT, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, Pauldrons = "Spiked",
		Headgear = "HornedHelm", HeadgearCol = PURP_DK, HeadgearAccent = PURP_GLOW, Hair = "None", Halo = "None", Back = "Cape", BackCol = PURP_MID,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = PURP_DK,
	},
	stone_guardian = {
		Anim = "Swing",
		Primary = PURP_DK, Secondary = PURP_MID, Trim = GOLD_BRIGHT, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, Pauldrons = "Spiked",
		Headgear = "HornedHelm", HeadgearCol = PURP_DK, HeadgearAccent = PURP_GLOW, Hair = "None", Halo = "None", Back = "None",
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = PURP_DK,
	},
	storm_mage = {
		Anim = "Cast",
		Primary = PURP_MID, Secondary = PURP_DK, Trim = GOLD_BRIGHT, Boots = PURP_DK,
		WeaponCol = PURP_GLOW, WeaponGlow = true, EyeCol = PURP_GLOW, EyeGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WizardHat", HeadgearCol = PURP_MID, HeadgearAccent = GOLD_BRIGHT, Hair = "WhiteBeard", Halo = "None", Back = "Cape", BackCol = PURP_DK,
		Weapon = "CrystalStaff", Offhand = "MagicOrb", OffhandCol = PURP_GLOW, OffhandGlow = true,
	},

	-- ============================================================
	-- LEGENDARY (7) — Radiant Gold + Royal Crimson + Blazing Solar Weapons
	-- ============================================================
	blood_moon_witch = {
		Anim = "Cast",
		Primary = CRIMSON, Secondary = CRIMSON_DK, Trim = GOLD_BRIGHT, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WitchHat", HeadgearCol = CRIMSON, HeadgearAccent = GOLD_BRIGHT, Hair = "BlackHair", Halo = "None", Back = "Cape", BackCol = CRIMSON_DK,
		Weapon = "StarWand", Offhand = "PotionFlask", OffhandCol = GOLD_GLOW, OffhandGlow = true,
	},
	dragonslayer = {
		Anim = "Swing",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_MID, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Winged",
		Headgear = "WingedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "None", Back = "Cape", BackCol = CRIMSON,
		Weapon = "Greatsword", Offhand = "None",
	},
	eagle_eye = {
		Anim = "Shoot",
		Primary = CRIMSON, Secondary = GOLD_BRIGHT, Trim = GOLD_MID, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Small",
		Headgear = "Hood", HeadgearCol = CRIMSON, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "None", Back = "GoldWings", BackCol = CRIMSON,
		Weapon = "Bow", Offhand = "None",
	},
	flame_archer = {
		Anim = "Shoot",
		Primary = GOLD_BRIGHT, Secondary = CRIMSON, Trim = GOLD_MID, Boots = GOLD_MID,
		WeaponCol = Color3.fromRGB(255, 168, 42), WeaponGlow = true, Pauldrons = "Heavy",
		Headgear = "PlumedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = GOLD_GLOW, Hair = "None", Halo = "None", Back = "QuiverCape", BackCol = CRIMSON,
		Weapon = "Crossbow", Offhand = "None",
	},
	golden_colossus = {
		Anim = "Swing",
		Primary = GOLD_BRIGHT, Secondary = GOLD_MID, Trim = GOLD_GLOW, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Heavy",
		Headgear = "CrownedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = GOLD_GLOW, Hair = "None", Halo = "None", Back = "Cape", BackCol = CRIMSON,
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = GOLD_BRIGHT,
	},
	inferno_archmage = {
		Anim = "Cast",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_MID, Boots = GOLD_MID,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WizardHat", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "WhiteBeard", Halo = "None", Back = "Cape", BackCol = WHITE,
		Weapon = "SunStaff", Offhand = "MagicOrb", OffhandCol = GOLD_GLOW, OffhandGlow = true,
	},
	lionheart_knight = {
		Anim = "Swing",
		Primary = GOLD_BRIGHT, Secondary = CRIMSON, Trim = GOLD_GLOW, Boots = GOLD_MID,
		WeaponCol = Color3.fromRGB(255, 186, 48), WeaponGlow = true, Pauldrons = "Heavy",
		Headgear = "PlumedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = CRIMSON, Hair = "None", Halo = "None", Back = "Cape", BackCol = CRIMSON,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = CRIMSON,
	},

	-- ============================================================
	-- MYTHIC (7) — Infernal Obsidian Black + Blood Crimson + Hellfire Red
	-- ============================================================
	astral_archon = {
		Anim = "Cast",
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, EyeCol = HELL_GLOW, EyeGlow = true, Robe = true, Pauldrons = "Spiked",
		Headgear = "HornedWizardHat", HeadgearCol = CRIMSON_DK, HeadgearAccent = HELL_GLOW, Hair = "BlackBeard", Halo = "None", Back = "TornCape", BackCol = CRIMSON,
		Weapon = "CrystalStaff", Offhand = "MagicOrb", OffhandCol = HELL_GLOW, OffhandGlow = true,
	},
	cosmic_hunter = {
		Anim = "Shoot",
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, EyeCol = HELL_GLOW, EyeGlow = true, Pauldrons = "Spiked",
		Headgear = "HornedHood", HeadgearCol = CRIMSON_DK, HeadgearAccent = CRIMSON, Hair = "None", Halo = "None", Back = "QuiverCape", BackCol = CRIMSON,
		Weapon = "Bow", Offhand = "None",
	},
	eclipse_matriarch = {
		Anim = "Cast",
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = CRIMSON, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WitchHat", HeadgearCol = CRIMSON_DK, HeadgearAccent = HELL_GLOW, Hair = "BlackHair", Halo = "None", Back = "BatWings", BackCol = CRIMSON_DK,
		Weapon = "CrystalStaff", Offhand = "PotionFlask", OffhandCol = HELL_GLOW, OffhandGlow = true,
	},
	eternal_warlord = {
		Anim = "Swing",
		Primary = BLACK, Secondary = CRIMSON_DK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, EyeCol = HELL_GLOW, EyeGlow = true, Pauldrons = "Spiked",
		Headgear = "HornedHelm", HeadgearCol = CRIMSON_DK, HeadgearAccent = HELL_GLOW, Hair = "None", Halo = "None", Back = "TornCape", BackCol = CRIMSON,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = CRIMSON_DK,
	},
	godslayer = {
		Anim = "Swing",
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, Pauldrons = "Spiked",
		Headgear = "HornedHelm", HeadgearCol = CRIMSON_DK, HeadgearAccent = CRIMSON, Hair = "None", Halo = "None", Back = "BatWings", BackCol = CRIMSON,
		Weapon = "Greatsword", Offhand = "None",
	},
	infinity_bowman = {
		Anim = "Shoot",
		Primary = CRIMSON_DK, Secondary = BLACK, Trim = HELL_GLOW, Boots = CRIMSON_DK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, Pauldrons = "Spiked",
		Headgear = "HornedHelm", HeadgearCol = CRIMSON_DK, HeadgearAccent = CRIMSON, Hair = "None", Halo = "None", Back = "Quiver",
		Weapon = "Crossbow", Offhand = "None",
	},
	world_bastion = {
		Anim = "Swing",
		Primary = BLACK, Secondary = CRIMSON_DK, Trim = HELL_GLOW, Boots = BLACK,
		WeaponCol = HELL_GLOW, WeaponGlow = true, EyeCol = HELL_GLOW, EyeGlow = true, Pauldrons = "Spiked",
		Headgear = "HornedHelm", HeadgearCol = BLACK, HeadgearAccent = HELL_GLOW, Hair = "None", Halo = "None", Back = "TornCape", BackCol = CRIMSON,
		Weapon = "Hammer", Offhand = "None",
	},

	-- ============================================================
	-- SECRET (7) — Eclipse Yin-Yang White & Black + Silver Starlight
	-- ============================================================
	abyss_witch = {
		Anim = "Cast",
		Primary = WHITE, Secondary = BLACK, Trim = SILVER_GLOW, Boots = BLACK,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, SplitHalf = true, Robe = true, Pauldrons = "None",
		Headgear = "WitchHat", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "BlackHair", Halo = "Silver", Back = "SplitWings",
		Weapon = "StarWand", Offhand = "PotionFlask", OffhandCol = Color3.fromRGB(168, 178, 212), OffhandGlow = true,
	},
	nightfall_knight = {
		Anim = "Swing",
		Primary = BLACK, Secondary = DARK_SLATE, Trim = SILVER_GLOW, Boots = BLACK,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, Pauldrons = "Heavy",
		Headgear = "WingedHelm", HeadgearCol = BLACK, HeadgearAccent = SILVER_GLOW, Hair = "None", Halo = "None", Back = "AngelWings", BackCol = BLACK,
		Weapon = "Greatsword", Offhand = "None",
	},
	obsidian_titan = {
		Anim = "Swing",
		Primary = WHITE, Secondary = BLACK, Trim = SILVER_GLOW, Boots = BLACK,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, SplitHalf = true, Pauldrons = "Heavy",
		Headgear = "CrownedHelm", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "None", Halo = "None", Back = "Cape", BackCol = BLACK,
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = WHITE,
	},
	phantom_archer = {
		Anim = "Shoot",
		Primary = WHITE, Secondary = BLACK, Trim = SILVER_GLOW, Boots = WHITE,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, Pauldrons = "Small",
		Headgear = "Hood", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "None", Halo = "None", Back = "AngelWings", BackCol = WHITE,
		Weapon = "Bow", Offhand = "None",
	},
	rune_sage = {
		Anim = "Cast",
		Primary = WHITE, Secondary = BLACK, Trim = GOLD_BRIGHT, Boots = WHITE,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, SplitHalf = true, Robe = true, Pauldrons = "None",
		Headgear = "WizardHat", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "WhiteBeard", Halo = "Orbit", Back = "Cape", BackCol = BLACK,
		Weapon = "YinYangStaff", Offhand = "MagicOrb", OffhandCol = SILVER_GLOW, OffhandGlow = true,
	},
	star_piercer = {
		Anim = "Shoot",
		Primary = BLACK, Secondary = DARK_SLATE, Trim = SILVER_GLOW, Boots = BLACK,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, Pauldrons = "Small",
		Headgear = "WingedHelm", HeadgearCol = BLACK, HeadgearAccent = SILVER_GLOW, Hair = "None", Halo = "None", Back = "QuiverCape", BackCol = BLACK,
		Weapon = "Crossbow", Offhand = "None",
	},
	void_reaver = {
		Anim = "Swing",
		Primary = WHITE, Secondary = BLACK, Trim = SILVER_GLOW, Boots = WHITE,
		WeaponCol = SILVER_GLOW, WeaponGlow = true, Pauldrons = "Heavy",
		Headgear = "WingedHelm", HeadgearCol = WHITE, HeadgearAccent = BLACK, Hair = "None", Halo = "Silver", Back = "Cape", BackCol = BLACK,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = WHITE,
	},

	-- ============================================================
	-- DIVINE (7) — Pure Radiant Ivory-White + Celestial Gold + Angel Wings & Halos
	-- ============================================================
	celestial_magus = {
		Anim = "Cast",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, EyeCol = GOLD_GLOW, EyeGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WizardHat", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "WhiteBeard", Halo = "Gold", Back = "Cape", BackCol = WHITE,
		Weapon = "SunStaff", Offhand = "MagicOrb", OffhandCol = GOLD_GLOW, OffhandGlow = true,
	},
	dawn_enchantress = {
		Anim = "Cast",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Robe = true, Pauldrons = "None",
		Headgear = "WitchHat", HeadgearCol = WHITE, HeadgearAccent = GOLD_BRIGHT, Hair = "BlackHair", Halo = "Gold", Back = "GoldWings", BackCol = WHITE,
		Weapon = "StarWand", Offhand = "PotionFlask", OffhandCol = GOLD_GLOW, OffhandGlow = true,
	},
	halo_ranger = {
		Anim = "Shoot",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Winged",
		Headgear = "WingedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "Gold", Back = "GoldWings", BackCol = WHITE,
		Weapon = "Crossbow", Offhand = "None",
	},
	heavens_aegis = {
		Anim = "Swing",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Winged",
		Headgear = "CrownedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "Solar", Back = "GoldWings", BackCol = WHITE,
		Weapon = "Hammer", Offhand = "TowerShield", OffhandCol = WHITE,
	},
	holy_crusader = {
		Anim = "Swing",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Winged",
		Headgear = "WingedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "Solar", Back = "GoldWings", BackCol = WHITE,
		Weapon = "Sword", Offhand = "KiteShield", OffhandCol = WHITE,
	},
	seraph_archer = {
		Anim = "Shoot",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Small",
		Headgear = "Hood", HeadgearCol = WHITE, HeadgearAccent = GOLD_BRIGHT, Hair = "None", Halo = "Gold", Back = "GoldWings", BackCol = WHITE,
		Weapon = "Bow", Offhand = "None",
	},
	sunblade_paladin = {
		Anim = "Swing",
		Primary = WHITE, Secondary = GOLD_BRIGHT, Trim = GOLD_GLOW, Boots = GOLD_BRIGHT,
		WeaponCol = GOLD_GLOW, WeaponGlow = true, Pauldrons = "Winged",
		Headgear = "WingedHelm", HeadgearCol = GOLD_BRIGHT, HeadgearAccent = WHITE, Hair = "None", Halo = "Solar", Back = "GoldWings", BackCol = WHITE,
		Weapon = "Greatsword", Offhand = "None",
	},
}

function HeroModels.GetAttackAnimType(unitId: string): AttackAnimType
	local sp = HERO_SPECS[unitId]
	return if sp then sp.Anim else "Swing"
end

local function studPart(size: Vector3, color: Color3, mat: Enum.Material?, castShadow: boolean?): Part
	local p = Instance.new("Part")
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

-- Canonical Uniform-Height Classic-Stud Minifigure Builder!
-- Every single hero has IDENTICAL body coordinates (Feet Y=0.00 -> Head Top Y=4.90, Headgear <= Y=5.75)!
-- RightArmGroup & LeftArmGroup are neatly grouped with shoulder pivots for smooth Swing / Shoot / Cast animations!
function HeroModels.BuildCharacter(unitId: string, basePos: Vector3): Model
	local def = Units.ById[unitId] or Units.List[1]
	local spec = HERO_SPECS[def.Id] or HERO_SPECS.squire

	local model = Instance.new("Model")
	model.Name = "Hero_" .. def.Id
	model:SetAttribute("AttackAnim", spec.Anim)

	-- Invisible uniform anchor at exact ground center (Y = 0.225 -> feet sit at Y = 0.00)
	local root = studPart(Vector3.new(3.4, 0.45, 3.4), Color3.fromRGB(154, 160, 172), Enum.Material.Plastic, false)
	root.Name = "Root"
	root.Transparency = 1
	root.CanQuery = false
	root.CFrame = CFrame.new(basePos + Vector3.new(0, 0.225, 0))
	root.Parent = model
	model.PrimaryPart = root

	local rightArmFolder = Instance.new("Folder")
	rightArmFolder.Name = "RightArmGroup"
	rightArmFolder.Parent = model

	local leftArmFolder = Instance.new("Folder")
	leftArmFolder.Name = "LeftArmGroup"
	leftArmFolder.Parent = model

	local function part(parent: Instance, name: string, size: Vector3, offset: Vector3, color: Color3, mat: Enum.Material?, rotDeg: Vector3?, castShadow: boolean?): Part
		local p = studPart(size, color, mat, castShadow)
		p.Name = name
		local cf = root.CFrame * CFrame.new(offset)
		if rotDeg then
			cf *= CFrame.Angles(math.rad(rotDeg.X), math.rad(rotDeg.Y), math.rad(rotDeg.Z))
		end
		p.CFrame = cf
		p.Parent = parent
		return p
	end

	local skin = spec.Skin or YELLOW_SKIN
	local wMat = if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Metal
	local prim = spec.Primary
	local sec = spec.Secondary
	local trim = spec.Trim
	local boots = spec.Boots

	-- ============================================================
	-- 1. UNIFORM LEGS, TORSO, ROBE & HEAD (EXACT SAME HEIGHT FOR ALL 56!)
	-- ============================================================
	local leftLegCol = if spec.SplitHalf then prim else boots
	local rightLegCol = if spec.SplitHalf then sec else boots
	part(model, "LeftLeg", Vector3.new(0.92, 1.65, 0.96), Vector3.new(-0.50, 0.825, 0), leftLegCol, nil, nil, true)
	part(model, "RightLeg", Vector3.new(0.92, 1.65, 0.96), Vector3.new(0.50, 0.825, 0), rightLegCol, nil, nil, true)
	-- Knee / Boot cuffs
	part(model, "BootTrimL", Vector3.new(0.98, 0.24, 1.02), Vector3.new(-0.50, 0.98, 0), trim)
	part(model, "BootTrimR", Vector3.new(0.98, 0.24, 1.02), Vector3.new(0.50, 0.98, 0), trim)

	if spec.SplitHalf then
		-- Yin-Yang Split Torso (Left half White, Right half Black!)
		part(model, "Torso", Vector3.new(1.02, 1.90, 1.08), Vector3.new(-0.51, 2.60, 0), prim, nil, nil, true)
		part(model, "TorsoR", Vector3.new(1.02, 1.90, 1.08), Vector3.new(0.51, 2.60, 0), sec, nil, nil, true)
	else
		part(model, "Torso", Vector3.new(2.02, 1.90, 1.08), Vector3.new(0, 2.60, 0), prim, nil, nil, true)
		-- Chest trim panel / armor detail
		part(model, "ChestTrim", Vector3.new(1.45, 1.25, 0.14), Vector3.new(0, 2.74, -0.54), sec)
	end

	-- Belt + Buckle + Chest Emblem
	part(model, "Belt", Vector3.new(2.12, 0.32, 1.16), Vector3.new(0, 1.82, 0), LEATHER_DK)
	part(model, "Buckle", Vector3.new(0.52, 0.38, 0.18), Vector3.new(0, 1.82, -0.58), trim, Enum.Material.Metal)
	part(model, "Emblem", Vector3.new(0.62, 0.62, 0.14), Vector3.new(0, 2.86, -0.60), trim, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Metal, Vector3.new(0, 0, 45))

	-- Robe skirt for Mages & Witches (stays flush with Legs height, never changes overall height!)
	if spec.Robe then
		if spec.SplitHalf then
			part(model, "RobeL", Vector3.new(1.06, 1.25, 1.16), Vector3.new(-0.53, 1.12, 0), prim)
			part(model, "RobeR", Vector3.new(1.06, 1.25, 1.16), Vector3.new(0.53, 1.12, 0), sec)
		else
			part(model, "RobeSkirt", Vector3.new(2.10, 1.25, 1.16), Vector3.new(0, 1.12, 0), prim)
			part(model, "RobeTrim", Vector3.new(0.46, 1.26, 1.20), Vector3.new(0, 1.12, 0), trim)
		end
	end

	-- Uniform Classic Roblox Head (Y = 3.55 .. 4.90) + Face
	local head = part(model, "Head", Vector3.new(1.34, 1.34, 1.34), Vector3.new(0, 4.22, 0), skin, nil, nil, true)
	head.FrontSurface = Enum.SurfaceType.Smooth
	local eyeCol = spec.EyeCol or Color3.fromRGB(20, 20, 26)
	local eyeMat = if spec.EyeGlow then Enum.Material.Neon else Enum.Material.Plastic
	part(model, "EyeL", Vector3.new(0.22, 0.22, 0.08), Vector3.new(-0.27, 4.30, -0.67), eyeCol, eyeMat)
	part(model, "EyeR", Vector3.new(0.22, 0.22, 0.08), Vector3.new(0.27, 4.30, -0.67), eyeCol, eyeMat)
	part(model, "BrowL", Vector3.new(0.34, 0.10, 0.08), Vector3.new(-0.27, 4.49, -0.68), Color3.fromRGB(26, 20, 18), nil, Vector3.new(0, 0, -14))
	part(model, "BrowR", Vector3.new(0.34, 0.10, 0.08), Vector3.new(0.27, 4.49, -0.68), Color3.fromRGB(26, 20, 18), nil, Vector3.new(0, 0, 14))
	part(model, "Mouth", Vector3.new(0.40, 0.10, 0.08), Vector3.new(0, 3.94, -0.67), Color3.fromRGB(32, 22, 22))

	-- Hair / Beard Details
	if spec.Hair == "BlackHair" then
		part(model, "HairBack", Vector3.new(1.44, 1.30, 0.36), Vector3.new(0, 4.10, 0.58), BLACK)
		part(model, "HairL", Vector3.new(0.24, 1.20, 0.72), Vector3.new(-0.70, 4.02, 0.18), BLACK)
		part(model, "HairR", Vector3.new(0.24, 1.20, 0.72), Vector3.new(0.70, 4.02, 0.18), BLACK)
	elseif spec.Hair == "WhiteBeard" then
		part(model, "BeardMain", Vector3.new(1.18, 0.85, 0.42), Vector3.new(0, 3.55, -0.58), WHITE)
		part(model, "BeardTip", Vector3.new(0.72, 0.45, 0.34), Vector3.new(0, 3.05, -0.56), WHITE)
	elseif spec.Hair == "BlackBeard" then
		part(model, "BeardMain", Vector3.new(1.14, 0.68, 0.38), Vector3.new(0, 3.62, -0.58), BLACK)
	elseif spec.Hair == "Goatee" then
		part(model, "Goatee", Vector3.new(0.56, 0.42, 0.24), Vector3.new(0, 3.68, -0.62), Color3.fromRGB(162, 114, 48))
	end

	-- ============================================================
	-- 2. HEADGEAR & HALOS (Compact uniform silhouette height <= Y=5.75!)
	-- ============================================================
	local hCol = spec.HeadgearCol or prim
	local hAcc = spec.HeadgearAccent or trim
	local hg = spec.Headgear

	if hg == "Hood" or hg == "HornedHood" then
		part(model, "HoodTop", Vector3.new(1.56, 0.36, 1.58), Vector3.new(0, 4.96, 0.06), hCol)
		part(model, "HoodBack", Vector3.new(1.56, 1.38, 0.38), Vector3.new(0, 4.24, 0.66), hCol)
		part(model, "HoodL", Vector3.new(0.24, 1.32, 1.24), Vector3.new(-0.74, 4.24, 0.14), hCol)
		part(model, "HoodR", Vector3.new(0.24, 1.32, 1.24), Vector3.new(0.74, 4.24, 0.14), hCol)
		if hg == "HornedHood" then
			part(model, "HornL", Vector3.new(0.24, 0.80, 0.24), Vector3.new(-0.76, 5.26, -0.10), hAcc, nil, Vector3.new(18, 0, 28))
			part(model, "HornR", Vector3.new(0.24, 0.80, 0.24), Vector3.new(0.76, 5.26, -0.10), hAcc, nil, Vector3.new(18, 0, -28))
		end
	elseif hg == "BandCap" then
		part(model, "CapDome", Vector3.new(1.50, 0.50, 1.50), Vector3.new(0, 4.98, 0), hCol)
		part(model, "CapBand", Vector3.new(1.56, 0.24, 1.56), Vector3.new(0, 4.74, 0), hAcc)
	elseif hg == "FeatheredCap" then
		part(model, "CapMain", Vector3.new(1.56, 0.44, 1.64), Vector3.new(0, 4.98, -0.06), hCol)
		part(model, "CapTip", Vector3.new(1.05, 0.36, 1.15), Vector3.new(0, 5.26, 0.12), hCol, nil, Vector3.new(-10, 0, 0))
		part(model, "Feather", Vector3.new(0.18, 0.78, 0.26), Vector3.new(0.72, 5.34, 0.14), hAcc, nil, Vector3.new(-12, 0, -22))
	elseif hg == "KettleHelm" then
		part(model, "KettleBrim", Vector3.new(1.94, 0.18, 1.94), Vector3.new(0, 4.78, 0), hCol, Enum.Material.Metal)
		part(model, "KettleDome", Vector3.new(1.48, 0.62, 1.48), Vector3.new(0, 5.12, 0), hCol, Enum.Material.Metal)
	elseif hg == "IronHelm" then
		part(model, "HelmDome", Vector3.new(1.54, 0.66, 1.54), Vector3.new(0, 5.02, 0), hCol, Enum.Material.Metal)
		part(model, "HelmRidge", Vector3.new(0.28, 0.22, 1.58), Vector3.new(0, 5.38, 0), hAcc, Enum.Material.Metal)
		part(model, "HelmCheekL", Vector3.new(0.20, 0.68, 0.90), Vector3.new(-0.72, 4.38, 0.14), hCol, Enum.Material.Metal)
		part(model, "HelmCheekR", Vector3.new(0.20, 0.68, 0.90), Vector3.new(0.72, 4.38, 0.14), hCol, Enum.Material.Metal)
	elseif hg == "VisorHelm" or hg == "PlumedHelm" or hg == "WingedHelm" or hg == "HornedHelm" or hg == "CrownedHelm" then
		if spec.SplitHalf and hg == "CrownedHelm" then
			part(model, "HelmL", Vector3.new(0.78, 0.72, 1.56), Vector3.new(-0.39, 5.00, 0), hCol, Enum.Material.Metal)
			part(model, "HelmR", Vector3.new(0.78, 0.72, 1.56), Vector3.new(0.39, 5.00, 0), hAcc, Enum.Material.Metal)
		else
			part(model, "HelmDome", Vector3.new(1.56, 0.72, 1.56), Vector3.new(0, 5.00, 0), hCol, Enum.Material.Metal)
		end
		part(model, "VisorL", Vector3.new(0.26, 0.88, 1.44), Vector3.new(-0.70, 4.34, 0.04), hCol, Enum.Material.Metal)
		part(model, "VisorR", Vector3.new(0.26, 0.88, 1.44), Vector3.new(0.70, 4.34, 0.04), hCol, Enum.Material.Metal)
		part(model, "VisorBack", Vector3.new(1.54, 0.96, 0.28), Vector3.new(0, 4.34, 0.66), hCol, Enum.Material.Metal)
		if hg == "PlumedHelm" then
			part(model, "Plume", Vector3.new(0.34, 0.62, 1.38), Vector3.new(0, 5.54, 0.12), hAcc)
		elseif hg == "WingedHelm" then
			part(model, "HelmWingL", Vector3.new(0.18, 0.66, 0.64), Vector3.new(-0.92, 5.18, 0.06), hAcc, nil, Vector3.new(12, -18, 22))
			part(model, "HelmWingR", Vector3.new(0.18, 0.66, 0.64), Vector3.new(0.92, 5.18, 0.06), hAcc, nil, Vector3.new(12, 18, -22))
		elseif hg == "HornedHelm" then
			part(model, "HornL", Vector3.new(0.26, 0.82, 0.26), Vector3.new(-0.84, 5.34, -0.04), hAcc, nil, Vector3.new(10, 0, 28))
			part(model, "HornR", Vector3.new(0.26, 0.82, 0.26), Vector3.new(0.84, 5.34, -0.04), hAcc, nil, Vector3.new(10, 0, -28))
		elseif hg == "CrownedHelm" then
			for _, cx in ipairs({-0.54, 0, 0.54}) do
				part(model, "CrownSpike", Vector3.new(0.24, 0.52, 0.24), Vector3.new(cx, 5.54, -0.58), GOLD_BRIGHT, Enum.Material.Metal)
			end
			part(model, "CrownBand", Vector3.new(1.62, 0.26, 1.62), Vector3.new(0, 5.32, 0), GOLD_BRIGHT, Enum.Material.Metal)
		end
	elseif hg == "WizardHat" or hg == "WitchHat" or hg == "HornedWizardHat" then
		part(model, "HatBrim", Vector3.new(2.45, 0.20, 2.45), Vector3.new(0, 4.90, 0), hCol)
		if spec.SplitHalf then
			part(model, "HatMidL", Vector3.new(0.72, 0.58, 1.38), Vector3.new(-0.36, 5.26, 0.06), hCol)
			part(model, "HatMidR", Vector3.new(0.72, 0.58, 1.38), Vector3.new(0.36, 5.26, 0.06), hAcc)
		else
			part(model, "HatMid", Vector3.new(1.42, 0.58, 1.42), Vector3.new(0, 5.26, 0.06), hCol)
		end
		part(model, "HatBand", Vector3.new(1.50, 0.20, 1.50), Vector3.new(0, 5.04, 0.02), hAcc, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Plastic)
		part(model, "HatTip", Vector3.new(0.78, 0.56, 0.78), Vector3.new(0, 5.66, 0.22), hCol, nil, Vector3.new(18, 0, 0))
		if hg == "HornedWizardHat" then
			part(model, "HatHornL", Vector3.new(0.24, 0.72, 0.24), Vector3.new(-0.82, 5.26, -0.05), hAcc, nil, Vector3.new(12, 0, 32))
			part(model, "HatHornR", Vector3.new(0.24, 0.72, 0.24), Vector3.new(0.82, 5.26, -0.05), hAcc, nil, Vector3.new(12, 0, -32))
		end
	end

	-- Floating Celestial / Eclipse Halos (never exceed compact profile height!)
	if spec.Halo ~= "None" then
		local haloCol = if spec.Halo == "Silver" or spec.Halo == "Orbit" then SILVER_GLOW else GOLD_GLOW
		local haloY = if (hg == "WizardHat" or hg == "WitchHat") then 5.95 else 5.82
		for s = 0, 5 do
			local ang = math.rad(s * 60)
			part(model, "HaloSeg_" .. s, Vector3.new(0.70, 0.12, 0.16),
				Vector3.new(math.sin(ang) * 0.76, haloY, math.cos(ang) * 0.76),
				haloCol, Enum.Material.Neon, Vector3.new(0, s * 60, 0))
		end
	end

	-- ============================================================
	-- 3. BACK GEAR (Capes, Quivers, Angel / Golden / Bat / Split Wings!)
	-- ============================================================
	local backCol = spec.BackCol or sec
	if spec.Back == "Cape" or spec.Back == "TornCape" or spec.Back == "QuiverCape" then
		part(model, "CapeMain", Vector3.new(1.88, 2.35, 0.22), Vector3.new(0, 2.22, 0.68), backCol, nil, Vector3.new(8, 0, 0))
		if spec.Back == "TornCape" then
			part(model, "CapeTrim", Vector3.new(1.94, 0.24, 0.24), Vector3.new(0, 1.08, 0.84), trim, Enum.Material.Neon)
		end
	end
	if spec.Back == "Quiver" or spec.Back == "QuiverCape" then
		part(model, "Quiver", Vector3.new(0.56, 1.55, 0.48), Vector3.new(0.42, 2.86, 0.76), LEATHER_DK, nil, Vector3.new(0, 0, -18))
		part(model, "QuiverFletch", Vector3.new(0.52, 0.36, 0.44), Vector3.new(0.64, 3.68, 0.76), spec.WeaponCol, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Plastic, Vector3.new(0, 0, -18))
	end
	if spec.Back == "AngelWings" or spec.Back == "GoldWings" or spec.Back == "BatWings" or spec.Back == "SplitWings" then
		local wlCol = if spec.Back == "GoldWings" then GOLD_GLOW elseif spec.Back == "BatWings" then CRIMSON_DK else WHITE
		local wrCol = if spec.Back == "SplitWings" then BLACK else wlCol
		local wMatL = if (spec.Back == "GoldWings" or spec.Back == "AngelWings" or spec.Back == "SplitWings") then Enum.Material.Neon else Enum.Material.Plastic
		local wMatR = if spec.Back == "SplitWings" then Enum.Material.Plastic else wMatL
		-- Crisp tiered classic-stud wings spread gracefully behind shoulders!
		part(model, "WingL1", Vector3.new(1.65, 0.85, 0.22), Vector3.new(-1.55, 3.40, 0.78), wlCol, wMatL, Vector3.new(12, 24, 24))
		part(model, "WingL2", Vector3.new(1.30, 0.65, 0.20), Vector3.new(-1.25, 2.65, 0.82), wlCol, wMatL, Vector3.new(10, 22, 12))
		part(model, "WingR1", Vector3.new(1.65, 0.85, 0.22), Vector3.new(1.55, 3.40, 0.78), wrCol, wMatR, Vector3.new(12, -24, -24))
		part(model, "WingR2", Vector3.new(1.30, 0.65, 0.20), Vector3.new(1.25, 2.65, 0.82), wrCol, wMatR, Vector3.new(10, -22, -12))
		if spec.BackCol and (spec.Back == "GoldWings" or spec.Back == "AngelWings") then
			part(model, "WingCape", Vector3.new(1.70, 2.15, 0.18), Vector3.new(0, 2.10, 0.66), spec.BackCol, nil, Vector3.new(8, 0, 0))
		end
	end

	-- ============================================================
	-- 4. ARTICULATED RIGHT ARM + WEAPON (RightArmGroup — pivots around Right Shoulder!)
	-- ============================================================
	local rArmCol = if spec.BareArms then skin elseif spec.SplitHalf then sec else prim
	local lArmCol = if spec.BareArms then skin else prim

	part(rightArmFolder, "RightArm", Vector3.new(0.84, 1.78, 0.86), Vector3.new(1.44, 2.58, -0.14), rArmCol, nil, Vector3.new(20, 0, 0), true)
	part(rightArmFolder, "RightHand", Vector3.new(0.76, 0.42, 0.76), Vector3.new(1.44, 1.72, -0.46), skin, nil, Vector3.new(20, 0, 0))
	part(leftArmFolder, "LeftArm", Vector3.new(0.84, 1.78, 0.86), Vector3.new(-1.44, 2.58, -0.12), lArmCol, nil, Vector3.new(16, 0, 0), true)
	part(leftArmFolder, "LeftHand", Vector3.new(0.76, 0.42, 0.76), Vector3.new(-1.44, 1.74, -0.40), skin, nil, Vector3.new(16, 0, 0))

	-- Pauldrons (Shoulder Armor)
	if spec.Pauldrons ~= "None" then
		local pSz = if spec.Pauldrons == "Small" then Vector3.new(1.06, 0.74, 1.06) else Vector3.new(1.22, 0.96, 1.22)
		part(leftArmFolder, "LeftPauldron", pSz, Vector3.new(-1.50, 3.30, 0), if spec.SplitHalf then prim else trim)
		part(rightArmFolder, "RightPauldron", pSz, Vector3.new(1.50, 3.30, 0), if spec.SplitHalf then sec else trim)
		if spec.Pauldrons == "Spiked" then
			part(leftArmFolder, "SpikeL", Vector3.new(0.24, 0.56, 0.24), Vector3.new(-1.90, 3.74, 0), trim, nil, Vector3.new(0, 0, 32))
			part(rightArmFolder, "SpikeR", Vector3.new(0.24, 0.56, 0.24), Vector3.new(1.90, 3.74, 0), trim, nil, Vector3.new(0, 0, -32))
		elseif spec.Pauldrons == "Winged" then
			part(leftArmFolder, "PauWingL", Vector3.new(0.20, 0.62, 0.62), Vector3.new(-2.06, 3.58, 0.10), GOLD_GLOW, Enum.Material.Neon, Vector3.new(0, 0, 26))
			part(rightArmFolder, "PauWingR", Vector3.new(0.20, 0.62, 0.62), Vector3.new(2.06, 3.58, 0.10), GOLD_GLOW, Enum.Material.Neon, Vector3.new(0, 0, -26))
		end
	end

	-- Right-Hand Weapon (all inside RightArmGroup so Swing/Shoot/Cast moves arm + weapon as ONE unit!)
	local wp = spec.Weapon
	if wp == "Pitchfork" then
		part(rightArmFolder, "Shaft", Vector3.new(0.24, 4.4, 0.24), Vector3.new(1.50, 3.15, -0.92), WOOD, nil, Vector3.new(-14, 0, 0))
		part(rightArmFolder, "ForkCross", Vector3.new(1.05, 0.22, 0.22), Vector3.new(1.50, 5.10, -1.40), IRON_DARK, Enum.Material.Metal, Vector3.new(-14, 0, 0))
		for _, fx in ipairs({-0.42, 0, 0.42}) do
			part(rightArmFolder, "Prong", Vector3.new(0.16, 0.95, 0.16), Vector3.new(1.50 + fx, 5.56, -1.52), IRON_DARK, Enum.Material.Metal, Vector3.new(-14, 0, 0))
		end
	elseif wp == "Club" then
		part(rightArmFolder, "ClubHandle", Vector3.new(0.28, 1.4, 0.28), Vector3.new(1.50, 2.35, -0.82), WOOD, nil, Vector3.new(-16, 0, 0))
		part(rightArmFolder, "ClubHead", Vector3.new(0.66, 1.45, 0.66), Vector3.new(1.50, 3.45, -1.14), WOOD, nil, Vector3.new(-16, 0, 0))
		part(rightArmFolder, "ClubBand", Vector3.new(0.76, 0.28, 0.76), Vector3.new(1.50, 3.70, -1.20), IRON_DARK, Enum.Material.Metal, Vector3.new(-16, 0, 0))
	elseif wp == "ShortSword" or wp == "Sword" or wp == "Greatsword" then
		local bladeLen = if wp == "ShortSword" then 2.1 elseif wp == "Sword" then 2.85 else 3.85
		local bladeW = if wp == "Greatsword" then 0.78 else 0.50
		part(rightArmFolder, "Hilt", Vector3.new(0.96, 0.24, 0.30), Vector3.new(1.50, 2.10, -0.85), trim, Enum.Material.Metal)
		part(rightArmFolder, "Grip", Vector3.new(0.24, 0.75, 0.24), Vector3.new(1.50, 1.75, -0.78), LEATHER_DK)
		part(rightArmFolder, "Blade", Vector3.new(0.22, bladeLen, bladeW), Vector3.new(1.50, 2.18 + bladeLen * 0.5, -1.04), spec.WeaponCol, wMat, Vector3.new(-12, 0, 0))
	elseif wp == "Spear" then
		part(rightArmFolder, "SpearShaft", Vector3.new(0.24, 4.6, 0.24), Vector3.new(1.52, 2.95, -0.92), WOOD, nil, Vector3.new(-16, 0, 0))
		part(rightArmFolder, "SpearTip", Vector3.new(0.24, 1.15, 0.52), Vector3.new(1.52, 5.25, -1.56), spec.WeaponCol, wMat, Vector3.new(-16, 0, 0))
	elseif wp == "Hammer" then
		part(rightArmFolder, "HammerShaft", Vector3.new(0.30, 3.5, 0.30), Vector3.new(1.52, 2.85, -0.95), WOOD, nil, Vector3.new(-12, 0, 0))
		part(rightArmFolder, "HammerHead", Vector3.new(1.20, 1.25, 1.95), Vector3.new(1.52, 4.45, -1.28), spec.WeaponCol, wMat, Vector3.new(-12, 0, 0))
		part(rightArmFolder, "HammerTrim", Vector3.new(1.30, 0.34, 2.04), Vector3.new(1.52, 4.45, -1.28), trim, Enum.Material.Metal, Vector3.new(-12, 0, 0))
	elseif wp == "Bow" then
		part(rightArmFolder, "BowLimbTop", Vector3.new(0.24, 1.48, 0.30), Vector3.new(1.48, 2.92, -1.16), spec.WeaponCol, wMat, Vector3.new(20, 0, 0))
		part(rightArmFolder, "BowLimbBot", Vector3.new(0.24, 1.48, 0.30), Vector3.new(1.48, 1.66, -1.16), spec.WeaponCol, wMat, Vector3.new(-20, 0, 0))
		part(rightArmFolder, "ArrowShaft", Vector3.new(0.16, 0.16, 2.15), Vector3.new(1.48, 2.28, -1.36), trim, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Plastic)
	elseif wp == "Crossbow" then
		part(rightArmFolder, "XBowStock", Vector3.new(0.42, 0.42, 2.15), Vector3.new(1.36, 2.18, -1.35), LEATHER_DK)
		part(rightArmFolder, "XBowArms", Vector3.new(2.15, 0.28, 0.36), Vector3.new(1.36, 2.26, -2.05), spec.WeaponCol, wMat)
		part(rightArmFolder, "XBowBolt", Vector3.new(0.18, 0.18, 1.65), Vector3.new(1.36, 2.42, -1.65), spec.WeaponCol, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Metal)
	elseif wp == "CrystalStaff" or wp == "SunStaff" or wp == "YinYangStaff" then
		part(rightArmFolder, "StaffShaft", Vector3.new(0.26, 4.3, 0.26), Vector3.new(1.52, 2.95, -0.88), WOOD, nil, Vector3.new(-8, 0, 0))
		part(rightArmFolder, "StaffOrb", Vector3.new(0.92, 1.05, 0.92), Vector3.new(1.52, 5.20, -1.18), spec.WeaponCol, Enum.Material.Neon, Vector3.new(0, 45, 0))
		if wp == "SunStaff" then
			part(rightArmFolder, "SunRing", Vector3.new(1.48, 1.48, 0.22), Vector3.new(1.52, 5.20, -1.18), GOLD_BRIGHT, Enum.Material.Neon, Vector3.new(0, 0, 45))
		elseif wp == "YinYangStaff" then
			part(rightArmFolder, "YinHalf", Vector3.new(0.48, 1.08, 0.96), Vector3.new(1.76, 5.20, -1.18), BLACK)
		end
	elseif wp == "StarWand" then
		part(rightArmFolder, "WandShaft", Vector3.new(0.20, 2.2, 0.20), Vector3.new(1.50, 2.65, -0.92), GOLD_MID, Enum.Material.Metal, Vector3.new(-16, 0, 0))
		part(rightArmFolder, "WandStar", Vector3.new(0.82, 0.82, 0.26), Vector3.new(1.50, 3.85, -1.26), spec.WeaponCol, Enum.Material.Neon, Vector3.new(0, 0, 45))
	elseif wp == "Broom" then
		part(rightArmFolder, "BroomStick", Vector3.new(0.22, 4.1, 0.22), Vector3.new(1.45, 2.75, -0.85), WOOD, nil, Vector3.new(-28, 0, 0))
		part(rightArmFolder, "BroomStraw", Vector3.new(0.88, 1.05, 0.88), Vector3.new(1.45, 1.10, -0.02), BURLAP, nil, Vector3.new(-28, 0, 0))
	end

	-- ============================================================
	-- 5. OFFHAND GEAR (LeftArmGroup — Shields, Potions, Magic Orbs!)
	-- ============================================================
	local oh = spec.Offhand
	local ohCol = spec.OffhandCol or trim
	if oh == "RoundShield" then
		part(leftArmFolder, "Shield", Vector3.new(0.32, 1.85, 1.85), Vector3.new(-1.82, 2.25, -0.64), ohCol)
		part(leftArmFolder, "ShieldBoss", Vector3.new(0.42, 0.62, 0.62), Vector3.new(-1.88, 2.25, -0.64), STEEL, Enum.Material.Metal)
	elseif oh == "KiteShield" then
		part(leftArmFolder, "Shield", Vector3.new(0.34, 2.25, 1.65), Vector3.new(-1.84, 2.25, -0.68), ohCol)
		part(leftArmFolder, "ShieldRim", Vector3.new(0.40, 0.68, 0.68), Vector3.new(-1.90, 2.38, -0.68), trim, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Metal, Vector3.new(0, 0, 45))
	elseif oh == "TowerShield" then
		part(leftArmFolder, "Shield", Vector3.new(0.38, 3.05, 1.85), Vector3.new(-1.88, 2.10, -0.74), ohCol)
		part(leftArmFolder, "ShieldCrest", Vector3.new(0.44, 1.15, 0.85), Vector3.new(-1.94, 2.20, -0.74), trim, if spec.WeaponGlow then Enum.Material.Neon else Enum.Material.Metal)
	elseif oh == "PotionFlask" then
		part(leftArmFolder, "FlaskBody", Vector3.new(0.68, 0.72, 0.68), Vector3.new(-1.50, 2.02, -0.82), ohCol, if spec.OffhandGlow then Enum.Material.Neon else Enum.Material.Glass)
		part(leftArmFolder, "FlaskNeck", Vector3.new(0.28, 0.34, 0.28), Vector3.new(-1.50, 2.50, -0.82), WHITE, Enum.Material.Glass)
	elseif oh == "MagicOrb" then
		part(leftArmFolder, "MagicOrb", Vector3.new(0.76, 0.76, 0.76), Vector3.new(-1.52, 2.12, -0.86), ohCol, Enum.Material.Neon, Vector3.new(0, 45, 45))
	end

	return model
end

return HeroModels
