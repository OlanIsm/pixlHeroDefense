--!strict
-- HeroModels.luau
-- Master 56-Hero Procedural Model Engine (Common -> Divine) built 100% on the Approved 7-Archetype HeroKit Standard!
--  - All 7 Divine heroes use the exact approved Gold-Standard designs (DivineKnightGenerator, HeavensAegisGenerator, HeroClassArchetypes).
--  - All 49 Common..Secret heroes match their individual 2D portrait profiles using the exact same 4x -> ScaleTo(0.25),
--    0.25-stud PBR MaterialVariant, R6 Rig, 90°-oriented weapons, uniform height, & 150-300 part budget!
--  - Zero-lag runtime spawning: clones pre-baked templates from ReplicatedStorage.HeroTemplates (or memoizes once per unitId).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Units = require(script.Parent.Units)
local HeroKit = require(script.Parent.HeroKit)
local DivineKnightGenerator = require(script.Parent.DivineKnightGenerator)
local HeavensAegisGenerator = require(script.Parent.HeavensAegisGenerator)
local HeroClassArchetypes = require(script.Parent.HeroClassArchetypes)

export type AttackAnimType = "Swing" | "Shoot" | "Cast"

type ArchetypeRole = "KnightGS" | "Tank" | "KnightSS" | "Archer" | "Crossbow" | "Witch" | "Wizard"

type HeroProfileSpec = {
	Role: ArchetypeRole,
	Anim: AttackAnimType,
	PaletteOverride: { Base: Color3?, Dark: Color3?, Accent: Color3?, Neon: Color3?, Skin: Color3? }?,
	-- Headgear / Face
	ClosedHelm: boolean?,
	HelmHasCrown: boolean?,
	HelmCrest: ("Plume" | "SideWings" | "Horns" | "HeavyFortress" | "None")?,
	OpenHeadgear: ("IronCap" | "KettleHelm" | "BandanaCap" | "FeatheredCap" | "ArmoredHood" | "HornedHood" | "WingedSallet" | "PointedWitchHat" | "PointedWizardHat" | "HornedWizardHat" | "GojoHair" | "ZoroHair" | "GokuHair" | "GutsHair" | "UsoppHair" | "GigachadHair")?,
	Face: HeroKit.FaceStyle?,
	HairCol: Color3?,
	HeadHalo: boolean?,
	-- Shoulders
	ShoulderLayers: number?,
	ShoulderOrnament: ("TwinSpikes" | "WingFins" | "HeavyRidge" | "None")?,
	-- Weapons & Offhand
	Weapon: ("Greatsword" | "Sword" | "Warhammer" | "Pitchfork" | "SpikedMace" | "Spear" | "Bow" | "Crossbow" | "Broom" | "StarWand" | "CrystalStaff" | "OrbStaff" | "PriestessStaff" | "SageStaff")?,
	Offhand: ("None" | "RoundShield" | "KiteShield" | "TowerShield" | "PotionFlask")?,
	PotionCol: Color3?,
	-- Back Ornaments
	BackStyle: ("None" | "ShortCape" | "QuiverCape" | "SolarHalo" | "SunWings" | "HaloAndWings" | "DemonWings" | "DharmaWheel")?,
}

local HeroModels = {}

-- Exact 56-Hero Profile Spec Table matching every single 2D portrait across all 8 rarities!
local HERO_PROFILES: { [string]: HeroProfileSpec } = {
	-- ========================================================================
	-- COMMON (7) — Grounded Steel, Burlap, Leather, Village Defenders (Tier 1)
	-- ========================================================================
	fork_guy = {
		Role = "KnightGS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(168, 134, 92), Dark = Color3.fromRGB(98, 72, 48), Accent = Color3.fromRGB(152, 158, 168) },
		OpenHeadgear = "ArmoredHood", Face = "Neutral",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Pitchfork", Offhand = "None", BackStyle = "None",
	},
	shield_recruit = {
		Role = "Tank", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(142, 148, 158), Dark = Color3.fromRGB(82, 64, 48), Accent = Color3.fromRGB(172, 128, 74) },
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "None",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "SpikedMace", Offhand = "RoundShield", BackStyle = "None",
	},
	squire = {
		Role = "KnightSS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(154, 160, 172), Dark = Color3.fromRGB(118, 74, 46), Accent = Color3.fromRGB(184, 142, 82) },
		OpenHeadgear = "IronCap", Face = "Neutral",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Sword", Offhand = "RoundShield", BackStyle = "None",
	},
	hunter = {
		Role = "Archer", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(134, 92, 58), Dark = Color3.fromRGB(72, 108, 56), Accent = Color3.fromRGB(178, 132, 68) },
		OpenHeadgear = "BandanaCap", Face = "Neutral",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Bow", Offhand = "None", BackStyle = "QuiverCape",
	},
	tailson = {
		Role = "KnightSS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(144, 148, 158), Dark = Color3.fromRGB(112, 78, 52), Accent = Color3.fromRGB(178, 136, 78) },
		OpenHeadgear = "KettleHelm", Face = "Neutral",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Spear", Offhand = "RoundShield", BackStyle = "None",
	},
	herb_witch = {
		Role = "Witch", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(98, 78, 114), Dark = Color3.fromRGB(64, 48, 42), Accent = Color3.fromRGB(182, 144, 78), Neon = Color3.fromRGB(198, 108, 255) },
		OpenHeadgear = "PointedWitchHat", Face = "Feminine",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Broom", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(198, 92, 255), BackStyle = "None",
	},
	apprentice_mage = {
		Role = "Wizard", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(92, 112, 148), Dark = Color3.fromRGB(54, 62, 82), Accent = Color3.fromRGB(168, 132, 82), Neon = Color3.fromRGB(108, 212, 255) },
		OpenHeadgear = "PointedWizardHat", Face = "Neutral",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "CrystalStaff", Offhand = "None", BackStyle = "None",
	},

	-- ========================================================================
	-- UNCOMMON (7) — Forest Green, Moss Steel & Bronze-Gold (Tier 2)
	-- ========================================================================
	swordbearer = {
		Role = "KnightGS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(132, 144, 138), Dark = Color3.fromRGB(48, 102, 54), Accent = Color3.fromRGB(188, 152, 74) },
		OpenHeadgear = "IronCap", Face = "Neutral",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Greatsword", Offhand = "None", BackStyle = "ShortCape",
	},
	oak_defender = {
		Role = "Tank", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(92, 134, 82), Dark = Color3.fromRGB(52, 68, 46), Accent = Color3.fromRGB(188, 154, 78) },
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "HeavyFortress",
		ShoulderLayers = 2, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "None",
	},
	town_guard = {
		Role = "KnightSS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(124, 154, 116), Dark = Color3.fromRGB(48, 86, 48), Accent = Color3.fromRGB(196, 162, 76) },
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "Plume",
		ShoulderLayers = 2, ShoulderOrnament = "WingFins",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "None",
	},
	tower_archer = {
		Role = "Archer", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(82, 138, 68), Dark = Color3.fromRGB(78, 56, 38), Accent = Color3.fromRGB(194, 154, 72) },
		OpenHeadgear = "FeatheredCap", Face = "Neutral",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Bow", Offhand = "None", BackStyle = "QuiverCape",
	},
	trapper = {
		Role = "Crossbow", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(94, 128, 72), Dark = Color3.fromRGB(86, 62, 42), Accent = Color3.fromRGB(188, 148, 70) },
		OpenHeadgear = "ArmoredHood", Face = "Neutral",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "QuiverCape",
	},
	moss_witch = {
		Role = "Witch", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(72, 132, 76), Dark = Color3.fromRGB(46, 68, 44), Accent = Color3.fromRGB(186, 148, 74), Neon = Color3.fromRGB(108, 255, 116) },
		OpenHeadgear = "PointedWitchHat", Face = "Feminine",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "Broom", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(96, 255, 112), BackStyle = "None",
	},
	ember_adept = {
		Role = "Wizard", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(68, 138, 74), Dark = Color3.fromRGB(42, 72, 44), Accent = Color3.fromRGB(196, 162, 78), Neon = Color3.fromRGB(112, 255, 124) },
		OpenHeadgear = "PointedWizardHat", Face = "Goatee",
		ShoulderLayers = 2, ShoulderOrnament = "None",
		Weapon = "CrystalStaff", Offhand = "None", BackStyle = "None",
	},

	-- ========================================================================
	-- RARE (7) — Frost Steel-Blue, Royal Navy & Ice Cyan Neon (Tier 3)
	-- ========================================================================
	man_at_arms = {
		Role = "KnightGS", Anim = "Swing",
		OpenHeadgear = "WingedSallet", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Greatsword", Offhand = "None", BackStyle = "ShortCape",
	},
	iron_bulwark = {
		Role = "Tank", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "SideWings",
		ShoulderLayers = 3, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "None",
	},
	sergeant = {
		Role = "KnightSS", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "Plume",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "ShortCape",
	},
	forest_scout = {
		Role = "Archer", Anim = "Shoot",
		OpenHeadgear = "ArmoredHood", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Bow", Offhand = "None", BackStyle = "QuiverCape",
	},
	crossbowman = {
		Role = "Crossbow", Anim = "Shoot",
		OpenHeadgear = "IronCap", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "QuiverCape",
	},
	swamp_witch = {
		Role = "Witch", Anim = "Cast",
		OpenHeadgear = "PointedWitchHat", Face = "Feminine",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "CrystalStaff", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(92, 224, 255), BackStyle = "None",
	},
	frost_adept = {
		Role = "Wizard", Anim = "Cast",
		OpenHeadgear = "PointedWizardHat", Face = "Goatee",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "CrystalStaff", Offhand = "None", BackStyle = "None",
	},

	-- ========================================================================
	-- EPIC (7) — Royal Obsidian-Violet, Amethyst Neon & Gold Trim (Tier 4)
	-- ========================================================================
	iron_duelist = {
		Role = "KnightGS", Anim = "Swing",
		OpenHeadgear = "WingedSallet", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Greatsword", Offhand = "None", BackStyle = "ShortCape",
	},
	stone_guardian = {
		Role = "Tank", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "Horns",
		ShoulderLayers = 3, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "None",
	},
	silver_vanguard = {
		Role = "KnightSS", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "Horns",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "ShortCape",
	},
	falcon_marksman = {
		Role = "Archer", Anim = "Shoot",
		OpenHeadgear = "ArmoredHood", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Bow", Offhand = "None", BackStyle = "QuiverCape",
	},
	shadow_bowman = {
		Role = "Crossbow", Anim = "Shoot",
		OpenHeadgear = "IronCap", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "QuiverCape",
	},
	hex_witch = {
		Role = "Witch", Anim = "Cast",
		OpenHeadgear = "PointedWitchHat", Face = "Feminine",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "CrystalStaff", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(204, 102, 255), BackStyle = "None",
	},
	storm_mage = {
		Role = "Wizard", Anim = "Cast",
		OpenHeadgear = "PointedWizardHat", Face = "WhiteBeard",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "CrystalStaff", Offhand = "None", BackStyle = "None",
	},

	-- ========================================================================
	-- LEGENDARY (7) — Burnished Royal Gold, Crimson & Solar Flame (Tier 5)
	-- ========================================================================
	dragonslayer = {
		Role = "KnightGS", Anim = "Swing",
		OpenHeadgear = "WingedSallet", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Greatsword", Offhand = "None", BackStyle = "SunWings",
	},
	golden_colossus = {
		Role = "Tank", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = true, HelmCrest = "HeavyFortress",
		ShoulderLayers = 3, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "ShortCape",
	},
	lionheart_knight = {
		Role = "KnightSS", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "Plume",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "ShortCape",
	},
	eagle_eye = {
		Role = "Archer", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(168, 32, 38), Dark = Color3.fromRGB(98, 22, 26), Accent = Color3.fromRGB(255, 206, 54) },
		OpenHeadgear = "ArmoredHood", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Bow", Offhand = "None", BackStyle = "SunWings",
	},
	flame_archer = {
		Role = "Crossbow", Anim = "Shoot",
		OpenHeadgear = "WingedSallet", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "QuiverCape",
	},
	blood_moon_witch = {
		Role = "Witch", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(158, 28, 38), Dark = Color3.fromRGB(78, 16, 22), Accent = Color3.fromRGB(255, 204, 54) },
		OpenHeadgear = "PointedWitchHat", Face = "Feminine",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "StarWand", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(255, 214, 72), BackStyle = "SolarHalo",
	},
	inferno_archmage = {
		Role = "Wizard", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(244, 232, 198), Dark = Color3.fromRGB(142, 30, 34), Accent = Color3.fromRGB(255, 202, 48) },
		OpenHeadgear = "PointedWizardHat", Face = "WhiteBeard",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "PriestessStaff", Offhand = "None", BackStyle = "SolarHalo",
	},

	-- ========================================================================
	-- MYTHIC (7) — Volcanic Obsidian, Blood Crimson & Blazing Magma Horns/Wings (Tier 6)
	-- ========================================================================
	godslayer = {
		Role = "KnightGS", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = true, HelmCrest = "Horns",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Greatsword", Offhand = "None", BackStyle = "DemonWings",
	},
	world_bastion = {
		Role = "Tank", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "Horns",
		ShoulderLayers = 3, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "None",
	},
	eternal_warlord = {
		Role = "KnightSS", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "Horns",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "ShortCape",
	},
	cosmic_hunter = {
		Role = "Archer", Anim = "Shoot",
		OpenHeadgear = "HornedHood", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Bow", Offhand = "None", BackStyle = "QuiverCape",
	},
	infinity_bowman = {
		Role = "Crossbow", Anim = "Shoot",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "Horns",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "QuiverCape",
	},
	eclipse_matriarch = {
		Role = "Witch", Anim = "Cast",
		OpenHeadgear = "PointedWitchHat", Face = "Feminine",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "OrbStaff", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(255, 54, 62), BackStyle = "DemonWings",
	},
	astral_archon = {
		Role = "Wizard", Anim = "Cast",
		OpenHeadgear = "HornedWizardHat", Face = "DarkBeard",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "CrystalStaff", Offhand = "None", BackStyle = "DemonWings",
	},

	-- ========================================================================
	-- SECRET (7) — Monochrome Yin-Yang White & Jet Obsidian + Silver-White Glow (Tier 7)
	-- ========================================================================
	nightfall_knight = {
		Role = "KnightGS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(34, 36, 44), Dark = Color3.fromRGB(16, 18, 24), Accent = Color3.fromRGB(236, 242, 250) },
		OpenHeadgear = "WingedSallet", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Greatsword", Offhand = "None", BackStyle = "SunWings",
	},
	obsidian_titan = {
		Role = "Tank", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = true, HelmCrest = "HeavyFortress",
		ShoulderLayers = 3, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "None",
	},
	void_reaver = {
		Role = "KnightSS", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = false, HelmCrest = "SideWings", HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "SolarHalo",
	},
	phantom_archer = {
		Role = "Archer", Anim = "Shoot",
		OpenHeadgear = "ArmoredHood", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Bow", Offhand = "None", BackStyle = "SunWings",
	},
	star_piercer = {
		Role = "Crossbow", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(34, 36, 44), Dark = Color3.fromRGB(16, 18, 24), Accent = Color3.fromRGB(236, 242, 250) },
		OpenHeadgear = "WingedSallet", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "QuiverCape",
	},
	abyss_witch = {
		Role = "Witch", Anim = "Cast",
		OpenHeadgear = "PointedWitchHat", Face = "Feminine", HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "StarWand", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(242, 248, 255), BackStyle = "HaloAndWings",
	},
	rune_sage = {
		Role = "Wizard", Anim = "Cast",
		OpenHeadgear = "PointedWizardHat", Face = "WhiteBeard",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "SageStaff", Offhand = "None", BackStyle = "DharmaWheel",
	},

	-- ========================================================================
	-- DIVINE (7) — LOCKED TO THE 7 APPROVED GOLD-STANDARD GENERATORS! (Tier 8)
	-- ========================================================================
	sunblade_paladin = { Role = "KnightGS", Anim = "Swing" },
	heavens_aegis    = { Role = "Tank",     Anim = "Swing" },
	holy_crusader    = { Role = "KnightSS", Anim = "Swing" },
	seraph_archer    = { Role = "Archer",   Anim = "Shoot" },
	halo_ranger      = { Role = "Crossbow", Anim = "Shoot" },
	dawn_enchantress = { Role = "Witch",    Anim = "Cast"  },
	celestial_magus  = { Role = "Wizard",   Anim = "Cast"  },

	-- ========================================================================
	-- GALACTIC (7) — Deep Nebula Indigo, Starlight Violet & Pulsar Cyan (Tier 9)
	-- ========================================================================
	pulsar_archer = {
		Role = "Archer", Anim = "Shoot",
		OpenHeadgear = "ArmoredHood", Face = "Neutral", HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Bow", Offhand = "None", BackStyle = "QuiverCape",
	},
	comet_striker = {
		Role = "Crossbow", Anim = "Shoot",
		OpenHeadgear = "WingedSallet", Face = "Neutral", HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "QuiverCape",
	},
	nebula_knight = {
		Role = "KnightSS", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = true, HelmCrest = "Plume", HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "SolarHalo",
	},
	supernova_sorceress = {
		Role = "Witch", Anim = "Cast",
		OpenHeadgear = "PointedWitchHat", Face = "Feminine", HairCol = Color3.fromRGB(36, 24, 52), HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "StarWand", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(132, 224, 255), BackStyle = "HaloAndWings",
	},
	quasar_sage = {
		Role = "Wizard", Anim = "Cast",
		OpenHeadgear = "PointedWizardHat", Face = "WhiteBeard",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "SageStaff", Offhand = "None", BackStyle = "DharmaWheel",
	},
	black_hole_guardian = {
		Role = "Tank", Anim = "Swing",
		ClosedHelm = true, HelmHasCrown = true, HelmCrest = "SideWings", HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "SolarHalo",
	},
	starforged_blade = {
		Role = "KnightGS", Anim = "Swing",
		OpenHeadgear = "WingedSallet", Face = "Neutral", HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Greatsword", Offhand = "None", BackStyle = "HaloAndWings",
	},

	-- ========================================================================
	-- BRAINROT (7) — Chaotic Meme Legends in Bold Custom Palettes (Tier 10)
	-- ========================================================================
	tralala_jester = {
		Role = "KnightSS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(232, 68, 84), Dark = Color3.fromRGB(46, 162, 178), Accent = Color3.fromRGB(255, 212, 62), Neon = Color3.fromRGB(92, 238, 255) },
		OpenHeadgear = "WingedSallet", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "ShortCape",
	},
	skibidi_plunger = {
		Role = "Crossbow", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(236, 240, 248), Dark = Color3.fromRGB(128, 136, 152), Accent = Color3.fromRGB(228, 58, 54), Neon = Color3.fromRGB(255, 88, 88) },
		OpenHeadgear = "KettleHelm", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "ShortCape",
	},
	sigma_rizzler = {
		Role = "Archer", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(26, 28, 38), Dark = Color3.fromRGB(14, 16, 22), Accent = Color3.fromRGB(255, 212, 62), Neon = Color3.fromRGB(255, 232, 102) },
		OpenHeadgear = "ArmoredHood", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Bow", Offhand = "None", BackStyle = "QuiverCape",
	},
	cappuccina_witch = {
		Role = "Witch", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(244, 234, 214), Dark = Color3.fromRGB(138, 84, 48), Accent = Color3.fromRGB(238, 184, 72), Neon = Color3.fromRGB(255, 236, 178) },
		OpenHeadgear = "PointedWitchHat", Face = "Feminine", HairCol = Color3.fromRGB(98, 58, 34),
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "StarWand", Offhand = "PotionFlask", PotionCol = Color3.fromRGB(168, 108, 58), BackStyle = "ShortCape",
	},
	tung_tung_knight = {
		Role = "KnightSS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(156, 104, 58), Dark = Color3.fromRGB(88, 54, 30), Accent = Color3.fromRGB(246, 198, 68), Neon = Color3.fromRGB(255, 212, 92) },
		OpenHeadgear = "KettleHelm", Face = "Neutral",
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Sword", Offhand = "RoundShield", BackStyle = "ShortCape",
	},
	ohio_rizzard = {
		Role = "Wizard", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(128, 52, 218), Dark = Color3.fromRGB(58, 24, 118), Accent = Color3.fromRGB(255, 212, 56), Neon = Color3.fromRGB(118, 238, 255) },
		OpenHeadgear = "PointedWizardHat", Face = "WhiteBeard",
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "SageStaff", Offhand = "None", BackStyle = "DharmaWheel",
	},
	gigachad_sigma = {
		Role = "Tank", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(248, 196, 42), Dark = Color3.fromRGB(198, 38, 38), Accent = Color3.fromRGB(255, 232, 96), Neon = Color3.fromRGB(255, 238, 128) },
		OpenHeadgear = "GigachadHair", Face = "Neutral", HairCol = Color3.fromRGB(24, 22, 24),
		ShoulderLayers = 3, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "ShortCape",
	},

	-- ========================================================================
	-- ANIME (7) — Iconic Shonen & Isekai Champions in Signature Gear & Anime Hair! (Tier 11)
	-- ========================================================================
	usopp_archer = {
		Role = "Archer", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(112, 146, 66), Dark = Color3.fromRGB(94, 64, 38), Accent = Color3.fromRGB(246, 204, 58), Neon = Color3.fromRGB(122, 255, 112) },
		OpenHeadgear = "UsoppHair", Face = "Neutral", HairCol = Color3.fromRGB(22, 20, 22),
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Bow", Offhand = "None", BackStyle = "QuiverCape",
	},
	guts_bow = {
		Role = "Crossbow", Anim = "Shoot",
		PaletteOverride = { Base = Color3.fromRGB(46, 50, 58), Dark = Color3.fromRGB(20, 22, 28), Accent = Color3.fromRGB(146, 154, 168), Neon = Color3.fromRGB(255, 68, 68) },
		OpenHeadgear = "GutsHair", Face = "Neutral", HairCol = Color3.fromRGB(22, 24, 30),
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Crossbow", Offhand = "None", BackStyle = "ShortCape",
	},
	saber_knight = {
		Role = "KnightSS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(218, 226, 240), Dark = Color3.fromRGB(42, 84, 196), Accent = Color3.fromRGB(255, 212, 62), Neon = Color3.fromRGB(255, 236, 118) },
		OpenHeadgear = "WingedSallet", Face = "Feminine", HairCol = Color3.fromRGB(248, 216, 86),
		ShoulderLayers = 3, ShoulderOrnament = "WingFins",
		Weapon = "Sword", Offhand = "KiteShield", BackStyle = "SolarHalo",
	},
	megumin_witch = {
		Role = "Witch", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(196, 42, 46), Dark = Color3.fromRGB(56, 28, 24), Accent = Color3.fromRGB(255, 198, 52), Neon = Color3.fromRGB(255, 128, 36) },
		OpenHeadgear = "PointedWitchHat", Face = "Feminine", HairCol = Color3.fromRGB(72, 40, 32),
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "OrbStaff", Offhand = "None", BackStyle = "ShortCape",
	},
	zoro_swordsman = {
		Role = "KnightGS", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(46, 138, 78), Dark = Color3.fromRGB(24, 58, 44), Accent = Color3.fromRGB(236, 198, 74), Neon = Color3.fromRGB(112, 255, 156) },
		OpenHeadgear = "ZoroHair", Face = "Neutral", HairCol = Color3.fromRGB(64, 184, 82),
		ShoulderLayers = 3, ShoulderOrnament = "TwinSpikes",
		Weapon = "Greatsword", Offhand = "None", BackStyle = "SunWings",
	},
	goku_tank = {
		Role = "Tank", Anim = "Swing",
		PaletteOverride = { Base = Color3.fromRGB(246, 118, 28), Dark = Color3.fromRGB(36, 78, 188), Accent = Color3.fromRGB(255, 218, 62), Neon = Color3.fromRGB(255, 238, 108) },
		OpenHeadgear = "GokuHair", Face = "Neutral", HairCol = Color3.fromRGB(18, 20, 26),
		ShoulderLayers = 3, ShoulderOrnament = "HeavyRidge",
		Weapon = "Warhammer", Offhand = "TowerShield", BackStyle = "SolarHalo",
	},
	gojo_wizard = {
		Role = "Wizard", Anim = "Cast",
		PaletteOverride = { Base = Color3.fromRGB(32, 34, 54), Dark = Color3.fromRGB(16, 18, 28), Accent = Color3.fromRGB(168, 112, 255), Neon = Color3.fromRGB(132, 212, 255) },
		OpenHeadgear = "GojoHair", Face = "Neutral", HairCol = Color3.fromRGB(246, 248, 255), HeadHalo = true,
		ShoulderLayers = 3, ShoulderOrnament = "None",
		Weapon = "OrbStaff", Offhand = "None", BackStyle = "HaloAndWings",
	},
}

function HeroModels.GetAttackAnimType(unitId: string): AttackAnimType
	local sp = HERO_PROFILES[unitId]
	return if sp then sp.Anim else "Swing"
end

-- Cone AoE angle (degrees) for each hero class:
--  * Swing (Knight / Tank):   52° frontal cleave cone (shorter range)
--  * Cast  (Wizard / Witch):  84° wide arcane cone (longer range)
--  * Shoot (Archer / Crossbow): 0° (pure Single-Target!)
function HeroModels.GetAttackConeDeg(unitId: string): number
	local anim = HeroModels.GetAttackAnimType(unitId)
	if anim == "Cast" then
		return 84
	elseif anim == "Swing" then
		return 52
	end
	return 0
end

-- Helper: Mystical Bell Cuff flare for Witches & Wizards (matches approved Priestess & Elder standards!)
local function buildCasterBellCuff(ctx: HeroKit.RigContext, arm: BasePart, pal: HeroKit.RarityPalette, side: number)
	local tag = if side < 0 then "L" else "R"
	local ax = side * ctx.ArmX
	ctx:Wedge(arm, "BellFlareOuter_" .. tag, Vector3.new(4.6, 4.0, 1.85), CFrame.new(ax + side * 2.55, 10.15, 0) * CFrame.Angles(0, math.rad(-side * 90), 0), pal.Base, false, true)
	ctx:Wedge(arm, "BellFlareFront_" .. tag, Vector3.new(4.8, 4.0, 1.45), CFrame.new(ax + side * 0.25, 10.15, -2.35), pal.Base, false, true)
	ctx:Wedge(arm, "BellFlareBack_" .. tag, Vector3.new(4.8, 4.0, 1.45), CFrame.new(ax + side * 0.25, 10.15, 2.35) * CFrame.Angles(0, math.rad(180), 0), pal.Base, false, true)
	ctx:Block(arm, "BellGoldHem_" .. tag, Vector3.new(5.85, 0.52, 5.85), CFrame.new(ax + side * 0.45, 8.22, 0), pal.Accent, false, false)
	ctx:Block(arm, "BellDarkTrim_" .. tag, Vector3.new(5.65, 0.42, 5.65), CFrame.new(ax + side * 0.45, 8.68, 0), pal.Dark, false, false)
end

-- Helper: Mystical Layered Flared Robe Body for Witch & Wizard (identical structural craftsmanship to approved Witch/Wizard!)
local function buildCasterRobeBody(ctx: HeroKit.RigContext, pal: HeroKit.RarityPalette, isWitch: boolean)
	local torso = ctx.Torso
	ctx:Cylinder(torso, "CasterGorget", 0.85, 5.5, 5.0, CFrame.new(0, 15.95, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
	ctx:Cylinder(torso, "CasterGorgetTrim", 0.34, 5.8, 5.25, CFrame.new(0, 16.25, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Block(torso, "CasterBodice", Vector3.new(7.8, 7.6, 4.45), CFrame.new(0, 12.15, 0), pal.Base, false, true)
	ctx:Block(torso, "CasterSash", Vector3.new(8.45, 1.35, 4.78), CFrame.new(0, 8.65, 0), pal.Dark, false, false)
	ctx:Block(torso, "CasterSashTrimT", Vector3.new(8.62, 0.28, 4.92), CFrame.new(0, 9.32, 0), pal.Accent, false, false)
	ctx:Block(torso, "CasterSashTrimB", Vector3.new(8.62, 0.28, 4.92), CFrame.new(0, 7.98, 0), pal.Accent, false, false)
	ctx:Block(torso, "CasterBeltBuckle", Vector3.new(1.85, 1.45, 0.58), CFrame.new(0, 8.65, -2.55), pal.Accent, false, false)
	ctx:Block(torso, "CasterBeltGem", Vector3.new(0.85, 0.85, 0.66), CFrame.new(0, 8.65, -2.60) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 3, false)

	-- Gold-Bordered Ceremonial Stole + 3D Chest Sunburst + Hem Crest
	ctx:Block(torso, "StoleUpper", Vector3.new(4.85, 5.4, 0.56), CFrame.new(0, 12.45, -2.35), pal.Dark, false, true)
	ctx:Block(torso, "StoleLower", Vector3.new(4.15, 7.3, 0.48), CFrame.new(0, 5.25, -3.28) * CFrame.Angles(math.rad(13), 0, 0), pal.Dark, false, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "StoleUpperTrim_" .. s, Vector3.new(0.36, 5.5, 0.64), CFrame.new(s * 2.48, 12.45, -2.38), pal.Accent, false, false)
		ctx:Block(torso, "StoleLowerTrim_" .. s, Vector3.new(0.36, 7.3, 0.56), CFrame.new(s * 2.12, 5.25, -3.32) * CFrame.Angles(math.rad(13), 0, 0), pal.Accent, false, false)
	end
	ctx:PointedSpike(torso, "StoleTip", 4.45, 1.55, 0.50, CFrame.new(0, 1.72, -4.12) * CFrame.Angles(math.rad(13), 0, math.rad(180)), pal.Accent, false)
	HeroKit.Emblem.BuildSunburst3D(ctx, torso, pal, CFrame.new(0, 13.15, -2.72), 0.88, "CasterChestSun", if pal.Tier >= 5 then 10 else 8)
	if isWitch and pal.Tier >= 3 then
		HeroKit.Emblem.BuildSunburst3D(ctx, torso, pal, CFrame.new(0, 4.95, -3.62) * CFrame.Angles(math.rad(13), 0, 0), 0.68, "CasterHemSun", 8)
	end

	-- Multi-Layered Flared Robe Skirt (Wedge + CornerWedge + Gold Seams + Peplum!)
	local skirtW, skirtD, flareW, flareD = 7.6, 4.6, 1.80, 1.80
	ctx:Block(torso, "RobeCoreSkirt", Vector3.new(skirtW, 7.8, skirtD), CFrame.new(0, 4.15, 0), pal.Dark, false, true)
	ctx:Wedge(torso, "RobeFlareFront", Vector3.new(skirtW, 7.75, flareD), CFrame.new(0, 4.12, -(skirtD * 0.5 + flareD * 0.5)), pal.Base, false, true)
	ctx:Wedge(torso, "RobeFlareBack", Vector3.new(skirtW, 7.75, flareD), CFrame.new(0, 4.12, (skirtD * 0.5 + flareD * 0.5)) * CFrame.Angles(0, math.rad(180), 0), pal.Base, false, true)
	for _, s in ipairs({ -1, 1 }) do
		local sx = s * (skirtW * 0.5 + flareW * 0.5)
		local fz = -(skirtD * 0.5 + flareD * 0.5)
		local bz = (skirtD * 0.5 + flareD * 0.5)
		ctx:Wedge(torso, "RobeFlareSide_" .. s, Vector3.new(skirtD, 7.75, flareW), CFrame.new(sx, 4.12, 0) * CFrame.Angles(0, math.rad(-s * 90), 0), pal.Base, false, true)
		ctx:CornerWedge(torso, "RobeCornerFront_" .. s, Vector3.new(flareW, 7.75, flareD), CFrame.new(sx, 4.12, fz) * CFrame.Angles(0, math.rad(if s < 0 then -90 else 180), 0), pal.Base, false, false)
		ctx:CornerWedge(torso, "RobeCornerBack_" .. s, Vector3.new(flareW, 7.75, flareD), CFrame.new(sx, 4.12, bz) * CFrame.Angles(0, math.rad(if s < 0 then 0 else 90), 0), pal.Base, false, false)
	end
	local hemW, hemD = skirtW + flareW * 2 + 0.15, skirtD + flareD * 2 + 0.15
	ctx:Block(torso, "RobeHemUnder", Vector3.new(hemW + 0.15, 0.36, hemD + 0.15), CFrame.new(0, 0.18, 0), pal.Dark, false, false)
	ctx:Block(torso, "RobeGoldHemF", Vector3.new(hemW, 0.44, 0.44), CFrame.new(0, 0.54, -hemD * 0.5), pal.Accent, false, false)
	ctx:Block(torso, "RobeGoldHemB", Vector3.new(hemW, 0.44, 0.44), CFrame.new(0, 0.54, hemD * 0.5), pal.Accent, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "RobeGoldHemS_" .. s, Vector3.new(0.44, 0.44, hemD), CFrame.new(s * hemW * 0.5, 0.54, 0), pal.Accent, false, false)
	end
	ctx:Block(torso, "RobePeplumMid", Vector3.new(skirtW + 1.0, 2.2, skirtD + 0.8), CFrame.new(0, 6.95, 0), pal.Base, false, false)
	ctx:Block(torso, "RobePeplumTrim", Vector3.new(skirtW + 1.18, 0.32, skirtD + 0.98), CFrame.new(0, 5.85, 0), pal.Accent, false, false)
end

-- Helper: Short Ranger Cape & Optional Quiver
local function buildBackCapeOrQuiver(ctx: HeroKit.RigContext, pal: HeroKit.RarityPalette, withQuiver: boolean, isCrossbow: boolean)
	local torso = ctx.Torso
	local capeCF = CFrame.new(0, 10.6, 2.95 * ctx.DepthScale) * CFrame.Angles(math.rad(14), 0, 0)
	ctx:Block(torso, "ShortCapeBody", Vector3.new(7.4 * ctx.WidthScale, 8.6, 0.36), capeCF, pal.Dark, false, true)
	ctx:Block(torso, "ShortCapeTrimL", Vector3.new(0.36, 8.6, 0.44), capeCF * CFrame.new(-3.68 * ctx.WidthScale, 0, 0.04), pal.Accent, false, false)
	ctx:Block(torso, "ShortCapeTrimR", Vector3.new(0.36, 8.6, 0.44), capeCF * CFrame.new(3.68 * ctx.WidthScale, 0, 0.04), pal.Accent, false, false)
	ctx:Block(torso, "ShortCapeGoldHem", Vector3.new(7.7 * ctx.WidthScale, 0.36, 0.46), capeCF * CFrame.new(0, -4.25, 0.04), pal.Accent, false, false)

	if withQuiver then
		local qCF = CFrame.new(-1.35, 13.55, 3.65 * ctx.DepthScale) * CFrame.Angles(math.rad(14), 0, math.rad(-26))
		local qLen = if isCrossbow then 5.4 else 6.8
		ctx:Cylinder(torso, "QuiverTube", qLen, 2.25, 2.25, qCF * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
		ctx:Cylinder(torso, "QuiverRimTop", 0.50, 2.52, 2.52, qCF * CFrame.new(0, qLen * 0.5 - 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		for aIdx, off in ipairs({ Vector2.new(-0.48, 0.42), Vector2.new(0.48, 0.42), Vector2.new(-0.48, -0.42), Vector2.new(0.48, -0.42) }) do
			local aBase = qCF * CFrame.new(off.X, qLen * 0.5 + 1.15, off.Y)
			ctx:Cylinder(torso, "QuiverArrowShaft_" .. aIdx, 2.6, 0.24, 0.24, aBase * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
			ctx:Wedge(torso, "QuiverArrowFletch_" .. aIdx, Vector3.new(0.16, 1.15, 0.65), aBase * CFrame.new(0, 0.95, 0.22), pal.Base, false, false)
		end
	end
end

-- Builds a fresh 4x -> ScaleTo(0.25) Master Hero Model directly from our modular HeroKit (used for baking & cache fill!)
function HeroModels.BuildFresh(unitId: string, basePos: Vector3?): Model
	local def = Units.ById[unitId] or Units.List[1]
	local spec = HERO_PROFILES[def.Id] or HERO_PROFILES.squire
	local targetFloor = basePos or Vector3.zero

	-- 1. LOCKED GOLD-STANDARD DIVINE GENERATORS (100% unchanged from user-approved showcase!)
	if def.Id == "sunblade_paladin" then
		local m = DivineKnightGenerator.Build({ ApplyScale025 = true, BasePosition = targetFloor })
		m.Name = "Hero_" .. def.Id
		m:SetAttribute("AttackAnim", "Swing")
		m:SetAttribute("RightShoulderLocal", Vector3.new(6.3, 2.4, 0) * 0.25)
		m:SetAttribute("LeftShoulderLocal", Vector3.new(-6.3, 2.4, 0) * 0.25)
		-- Tag ArmGroup attributes for FxController
		local rArm = m:FindFirstChild("Right Arm")
		local lArm = m:FindFirstChild("Left Arm")
		if rArm then rArm:SetAttribute("ArmGroup", "Right") end
		if lArm then lArm:SetAttribute("ArmGroup", "Left") end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("WeldConstraint") and d.Part1 then
				if d.Part0 == rArm then d.Part1:SetAttribute("ArmGroup", "Right")
				elseif d.Part0 == lArm then d.Part1:SetAttribute("ArmGroup", "Left") end
			end
		end
		return m
	elseif def.Id == "heavens_aegis" then
		local m = HeavensAegisGenerator.Build({ ApplyScale025 = true, BasePosition = targetFloor })
		m.Name = "Hero_" .. def.Id
		return m
	elseif def.Id == "holy_crusader" then
		local m = HeroClassArchetypes.BuildKnightSwordShield({ Rarity = "Divine", ApplyScale025 = true, BasePosition = targetFloor })
		m.Name = "Hero_" .. def.Id
		return m
	elseif def.Id == "seraph_archer" then
		local m = HeroClassArchetypes.BuildArcherBow({ Rarity = "Divine", ApplyScale025 = true, BasePosition = targetFloor })
		m.Name = "Hero_" .. def.Id
		return m
	elseif def.Id == "halo_ranger" then
		local m = HeroClassArchetypes.BuildCrossbowArcher({ Rarity = "Divine", ApplyScale025 = true, BasePosition = targetFloor })
		m.Name = "Hero_" .. def.Id
		return m
	elseif def.Id == "dawn_enchantress" then
		local m = HeroClassArchetypes.BuildWitchPriestess({ Rarity = "Divine", ApplyScale025 = true, BasePosition = targetFloor })
		m.Name = "Hero_" .. def.Id
		return m
	elseif def.Id == "celestial_magus" then
		local m = HeroClassArchetypes.BuildWizardElder({ Rarity = "Divine", ApplyScale025 = true, BasePosition = targetFloor })
		m.Name = "Hero_" .. def.Id
		return m
	end

	-- 2. ALL 49 COMMON..SECRET HEROES BUILT ON THE EXACT SAME 7-ARCHETYPE HERO-KIT STANDARD!
	local pal = HeroKit.Palettes.Override(def.Rarity, spec.PaletteOverride)
	local isTank = (spec.Role == "Tank")
	local isCaster = (spec.Role == "Witch" or spec.Role == "Wizard")
	local isArcher = (spec.Role == "Archer")
	local isCrossbow = (spec.Role == "Crossbow")

	local ctx = HeroKit.Rig.CreateContext("Hero_" .. def.Id, pal.Dark, {
		ApplyScale025 = true,
		WidthScale = if isTank then 1.20 else 1.0,
		DepthScale = if isTank then 1.16 else 1.0,
		ArmX = if isTank then 7.45 else 6.3,
		LegX = if isTank then 2.48 else 2.05,
	})

	-- A) BODY (Full Knight Base for Knight/Tank/Archer/Crossbow; Flared Mystical Robe for Witch/Wizard!)
	if isCaster then
		buildCasterRobeBody(ctx, pal, spec.Role == "Witch")
	else
		HeroKit.Body.BuildFullKnightBody(ctx, pal, {
			FrontPlastronFramed = true,
			HasTassets = true,
			LegThicknessScale = if isTank then 1.18 else 1.0,
		})
		local sunScale = if isTank then 1.08 else 1.0
		local sunZ = if isTank then (-2.0 * 1.16 - 1.05 * 1.16) else -3.02
		local sunRays = if pal.Tier >= 5 then 12 elseif pal.Tier >= 3 then 10 else 8
		HeroKit.Emblem.BuildSunburst3D(ctx, ctx.Torso, pal, CFrame.new(0, 13.35, sunZ), sunScale, "ChestSun", sunRays)
	end

	-- B) HELM / HEADGEAR (Closed Greathelm OR Open-Face Robloxian Head + Sculpted Hat/Hood/Sallet!)
	if spec.ClosedHelm then
		HeroKit.Helm.BuildGreathelm(ctx, pal, {
			HasCrown = spec.HelmHasCrown == true,
			Crest = spec.HelmCrest or "None",
			EyeGlow = pal.Tier >= 3,
		})
		if spec.HeadHalo then
			local hCF = CFrame.new(0, 23.8, 0)
			local ho = Instance.new("Part"); ho.Shape = Enum.PartType.Cylinder; ho.Size = Vector3.new(0.32, 5.8, 5.8); ho.CFrame = hCF * CFrame.Angles(0, 0, math.rad(90))
			local hc = Instance.new("Part"); hc.Shape = Enum.PartType.Cylinder; hc.Size = Vector3.new(1.0, 4.9, 4.9); hc.CFrame = hCF * CFrame.Angles(0, 0, math.rad(90))
			ctx:CSGSubtract(ctx.Head, "HeadFloatHaloCSG", ho, { hc }, pal.Neon, true, false)
		end
	else
		HeroKit.Helm.BuildOpenRobloxianHead(ctx, pal, spec.Face or "Neutral", spec.HairCol)
		HeroKit.Helm.BuildOpenHeadgear(ctx, pal, spec.OpenHeadgear or "IronCap", spec.HeadHalo)
	end

	-- C) POSE ANGLES & COUNTER-LEVELED 3-TIER / 2-TIER CSG HALF-DOME SHOULDERS!
	local rPitch, lPitch = 30, 12
	local rYaw, lYaw = -4, 10
	local rRoll, lRoll = 5, -6
	if isArcher then
		lPitch, rPitch = 72, 42
		lYaw, rYaw = -4, 26
		lRoll, rRoll = 4, -12
	elseif isCrossbow then
		rPitch, lPitch = 64, 52
		rYaw, lYaw = -4, 28
		rRoll, lRoll = -2, 8
	elseif spec.Offhand == "KiteShield" or spec.Offhand == "TowerShield" or spec.Offhand == "RoundShield" then
		rPitch, lPitch = if isTank then 26 else 32, if isTank then 22 else 24
		lYaw = 14
		lRoll = -8
	elseif spec.Offhand == "PotionFlask" then
		rPitch, lPitch = 28, 36
		lYaw = 12
	end

	local shLayers = spec.ShoulderLayers or (if pal.Tier >= 3 then 3 else 2)
	local shThick = if isTank then 1.22 else 1.0
	local shOrn = spec.ShoulderOrnament or "None"

	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, -1, {
		CounterPitchDeg = -math.floor(lPitch * 0.85),
		Layers = shLayers,
		ThicknessScale = shThick,
		Ornament = shOrn,
	})
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, 1, {
		CounterPitchDeg = -math.floor(rPitch * 0.85),
		Layers = shLayers,
		ThicknessScale = shThick,
		Ornament = shOrn,
	})
	if isCaster then
		buildCasterBellCuff(ctx, ctx.LeftArm, pal, -1)
		buildCasterBellCuff(ctx, ctx.RightArm, pal, 1)
	end

	-- D) WEAPONS (ALL 90°-ROTATED FORWARD / AIMING STRAIGHT -Z!)
	local wp = spec.Weapon or "Sword"
	local rHandX = ctx.ArmX + (if isTank then 0.35 elseif isCaster then 0.65 else 0.05)
	if wp == "Greatsword" then
		HeroKit.Weapons.BuildKnightSword(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.75, -1.15) * CFrame.Angles(math.rad(-44), 0, math.rad(-4)), 13.4)
	elseif wp == "Sword" then
		HeroKit.Weapons.BuildKnightSword(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.75, -1.15) * CFrame.Angles(math.rad(-44), 0, math.rad(-4)), 11.2)
	elseif wp == "Warhammer" then
		HeroKit.Weapons.BuildWarhammer(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.65, -1.25) * CFrame.Angles(math.rad(-38), math.rad(-6), math.rad(-6)), if isTank then 1.0 else 0.90)
	elseif wp == "Pitchfork" then
		HeroKit.Weapons.BuildPitchfork(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.65, -1.15) * CFrame.Angles(math.rad(-38), 0, math.rad(-4)))
	elseif wp == "SpikedMace" then
		HeroKit.Weapons.BuildSpikedMace(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.65, -1.15) * CFrame.Angles(math.rad(-40), 0, math.rad(-4)))
	elseif wp == "Spear" then
		HeroKit.Weapons.BuildSpear(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.65, -1.15) * CFrame.Angles(math.rad(-38), 0, math.rad(-4)))
	elseif wp == "Bow" then
		HeroKit.Weapons.BuildRecurveBow(ctx, ctx.LeftArm, pal, CFrame.new(-ctx.ArmX - 0.15, 7.65, -1.75) * CFrame.Angles(math.rad(-72), 0, 0))
	elseif wp == "Crossbow" then
		HeroKit.Weapons.BuildHeavyCrossbow(ctx, ctx.RightArm, pal, CFrame.new(ctx.ArmX - 0.75, 7.65, -1.95) * CFrame.Angles(math.rad(-64), math.rad(4), 0))
	elseif wp == "Broom" then
		HeroKit.Weapons.BuildWitchBroom(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.75, -1.05) * CFrame.Angles(math.rad(-32), 0, math.rad(-4)))
	elseif wp == "StarWand" then
		HeroKit.Weapons.BuildStarWand(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.75, -1.05) * CFrame.Angles(math.rad(-32), 0, math.rad(-4)))
	elseif wp == "CrystalStaff" then
		HeroKit.Weapons.BuildCrystalStaff(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.75, -1.05) * CFrame.Angles(math.rad(-28), 0, math.rad(-4)), false)
	elseif wp == "OrbStaff" then
		HeroKit.Weapons.BuildCrystalStaff(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.75, -1.05) * CFrame.Angles(math.rad(-28), 0, math.rad(-4)), true)
	elseif wp == "PriestessStaff" then
		HeroKit.Weapons.BuildPriestessStaff(ctx, ctx.RightArm, pal, CFrame.new(rHandX, 7.75, -1.05) * CFrame.Angles(math.rad(-28), 0, math.rad(-4)))
	elseif wp == "SageStaff" then
		HeroKit.Weapons.BuildSageStaff(ctx, ctx.RightArm, pal, CFrame.new(rHandX + 0.25, 7.75, -1.15) * CFrame.Angles(math.rad(-26), 0, math.rad(-6)))
	end

	-- E) OFFHAND (Shields & Witch Potion Flasks!)
	local oh = spec.Offhand or "None"
	if oh == "RoundShield" then
		HeroKit.Weapons.BuildRoundShield(ctx, ctx.LeftArm, pal, CFrame.new(-(ctx.ArmX + 1.15), 9.25, -2.45) * CFrame.Angles(math.rad(-20), math.rad(22), math.rad(4)))
	elseif oh == "KiteShield" then
		HeroKit.Weapons.BuildKnightKiteShield(ctx, ctx.LeftArm, pal, CFrame.new(-(ctx.ArmX + 1.15), 9.55, -2.45) * CFrame.Angles(math.rad(-22), math.rad(22), math.rad(4)))
	elseif oh == "TowerShield" then
		HeroKit.Weapons.BuildTowerShield(ctx, ctx.LeftArm, pal, CFrame.new(-(ctx.ArmX + 1.35), 9.25, -2.85) * CFrame.Angles(math.rad(-20), math.rad(22), math.rad(4)))
	elseif oh == "PotionFlask" then
		HeroKit.Weapons.BuildPotionFlask(ctx, ctx.LeftArm, pal, CFrame.new(-ctx.ArmX, 8.25, -2.45) * CFrame.Angles(math.rad(-32), 0, 0), spec.PotionCol)
	end

	-- F) BACK ORNAMENTS (NO body aura! Pure classic-stud capes, quivers, wings, halos, or Dharma wheels!)
	local bk = spec.BackStyle or "None"
	if bk == "ShortCape" then
		buildBackCapeOrQuiver(ctx, pal, false, false)
	elseif bk == "QuiverCape" then
		buildBackCapeOrQuiver(ctx, pal, true, isCrossbow)
	elseif bk == "SolarHalo" then
		HeroKit.Emblem.BuildBackSolarHalo(ctx, pal, 7)
	elseif bk == "SunWings" then
		HeroKit.Emblem.BuildSunburstWings(ctx, pal, 4)
	elseif bk == "HaloAndWings" then
		HeroKit.Emblem.BuildBackSolarHalo(ctx, pal, 7)
		HeroKit.Emblem.BuildSunburstWings(ctx, pal, 4)
	elseif bk == "DemonWings" then
		HeroKit.Emblem.BuildDemonWings(ctx, pal)
	elseif bk == "DharmaWheel" then
		HeroKit.Emblem.BuildDharmaWheel(ctx, pal, 17.6)
		HeroKit.Emblem.BuildSunburstWings(ctx, pal, 3)
	end

	return ctx:Finalize({
		RightShoulder = CFrame.Angles(math.rad(rPitch), math.rad(rYaw), math.rad(rRoll)),
		LeftShoulder = CFrame.Angles(math.rad(lPitch), math.rad(lYaw), math.rad(lRoll)),
		RightHip = CFrame.Angles(math.rad(-3), 0, math.rad(2)),
		LeftHip = CFrame.Angles(math.rad(3), 0, math.rad(-2)),
	}, targetFloor, 0, spec.Anim)
end

-- Zero-Lag Template Cache: Clones pre-baked templates from ReplicatedStorage.HeroTemplates (<0.5ms, 0 runtime CSG!)
-- Falls back to lazy memoized BuildFresh if a template isn't pre-baked yet.
local runtimeCache: { [string]: Model } = {}

function HeroModels.BuildCharacter(unitId: string, basePos: Vector3): Model
	local def = Units.ById[unitId] or Units.List[1]
	HeroKit.Rig.EnsureStudMaterials()

	local tplFolder = ReplicatedStorage:FindFirstChild("HeroTemplates")
	local sourceTpl: Model? = nil
	if tplFolder then
		local found = tplFolder:FindFirstChild(def.Id)
		if found and found:IsA("Model") then
			sourceTpl = found
		end
	end

	if not sourceTpl then
		sourceTpl = runtimeCache[def.Id]
		if not sourceTpl then
			sourceTpl = HeroModels.BuildFresh(def.Id, Vector3.zero)
			runtimeCache[def.Id] = sourceTpl
		end
	end

	local clone = (sourceTpl :: Model):Clone()
	clone.Name = "Hero_" .. def.Id
	-- Ensure feet stand flush at basePos (HumanoidRootPart is 3.0 studs above floor on 0.25x R6!)
	clone:PivotTo(CFrame.new(basePos + Vector3.new(0, 3.0, 0)))
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Massless = true
			d.CanCollide = false
		end
	end
	return clone
end

return HeroModels
