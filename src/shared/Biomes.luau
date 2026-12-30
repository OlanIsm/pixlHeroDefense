--!strict

-- 10 Unique Boss-Level Biomes (1 Level = 1 Biome!)
-- Coordinates are in Plot groundRoadCF local space (origin at PlazaRoadNS center, Y = 40.0):
--   TDArena spans X = [-76..+76], Z = [-36..-122]
--   BaseCastle sits at (-58, 0, -115.5) with its Gate opening facing +Z at (-58, 0, -105.5)!

export type PortalPathDef = {
	PortalPos: Vector3,     -- Local (X, 0, Z) for the EnemyPortal base
	PortalYawDeg: number,   -- Yaw so portal +Z faces down the first lane segment!
	Waypoints: { Vector3 }, -- Polyline from Portal mouth to BaseCastle gate (-58, 0, -105.5)
}

export type BiomeDef = {
	Level: number,
	Name: string,
	GroundColor1: Color3,
	GroundColor2: Color3,
	LaneColor: Color3,
	LaneBorderColor: Color3,
	PropType: string,
	PlateCount: number,       -- Lv.1=4, Lv.2=4, Lv.3=5 ... up to 10 MAX!
	Plates: { Vector3 },      -- Bright-green Troop Placement Plate local positions
	Portals: { PortalPathDef },
	MinionName: string,
	MinionHp: number,
	MinionSpeed: number,
	MinionGold: number,
	MinionColor: Color3,
	MinionAccent: Color3,
	MinionShape: "Slime" | "Goblin" | "Skeleton" | "Golem" | "Knight" | "Wraith",
	BossName: string,
	BossHp: number,
	BossSpeed: number,
	BossGold: number,
	BossHeartsMin: number,
	BossHeartsMax: number,
	BossColor: Color3,
	BossAccent: Color3,
}

local Biomes = {}

local CASTLE_GATE = Vector3.new(-58, 0, -105.5)

Biomes.List = {
	-- ============================================================
	-- LV.1: EMERALD MEADOW (1 Portal, 4 Green Plates, Classic Zig-Zag)
	-- ============================================================
	{
		Level = 1,
		Name = "Emerald Meadow",
		GroundColor1 = Color3.fromRGB(98, 158, 76),
		GroundColor2 = Color3.fromRGB(84, 142, 64),
		LaneColor = Color3.fromRGB(204, 194, 166),
		LaneBorderColor = Color3.fromRGB(116, 128, 142),
		PropType = "Meadow",
		PlateCount = 4,
		Plates = {
			Vector3.new(36, 0, -70),
			Vector3.new(32, 0, -45),
			Vector3.new(-4, 0, -80),
			Vector3.new(-44, 0, -72),
		},
		Portals = {
			{
				PortalPos = Vector3.new(50, 0, -104.5),
				PortalYawDeg = 0,
				Waypoints = {
					Vector3.new(50, 0, -100),
					Vector3.new(50, 0, -58),
					Vector3.new(14, 0, -58),
					Vector3.new(14, 0, -94),
					Vector3.new(-30, 0, -94),
					Vector3.new(-30, 0, -58),
					Vector3.new(-58, 0, -58),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Meadow Slime",
		MinionHp = 90,
		MinionSpeed = 9.5,
		MinionGold = 20,
		MinionColor = Color3.fromRGB(92, 204, 88),
		MinionAccent = Color3.fromRGB(168, 255, 134),
		MinionShape = "Slime",
		BossName = "Giant Slime King",
		BossHp = 2400,
		BossSpeed = 6.0,
		BossGold = 360,
		BossHeartsMin = 1,
		BossHeartsMax = 2,
		BossColor = Color3.fromRGB(64, 186, 72),
		BossAccent = Color3.fromRGB(255, 212, 54),
	},

	-- ============================================================
	-- LV.2: SUNSTONE DESERT (1 Portal, 4 Green Plates, Wide S-Curve)
	-- ============================================================
	{
		Level = 2,
		Name = "Sunstone Desert",
		GroundColor1 = Color3.fromRGB(218, 188, 118),
		GroundColor2 = Color3.fromRGB(198, 168, 98),
		LaneColor = Color3.fromRGB(168, 128, 76),
		LaneBorderColor = Color3.fromRGB(122, 86, 48),
		PropType = "Desert",
		PlateCount = 4,
		Plates = {
			Vector3.new(36, 0, -68),
			Vector3.new(4, 0, -82),
			Vector3.new(-24, 0, -62),
			Vector3.new(-44, 0, -90),
		},
		Portals = {
			{
				PortalPos = Vector3.new(56, 0, -50),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(50, 0, -50),
					Vector3.new(20, 0, -50),
					Vector3.new(20, 0, -96),
					Vector3.new(-10, 0, -96),
					Vector3.new(-10, 0, -52),
					Vector3.new(-42, 0, -52),
					Vector3.new(-42, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Sand Raider",
		MinionHp = 360,
		MinionSpeed = 10.8,
		MinionGold = 49,
		MinionColor = Color3.fromRGB(204, 152, 74),
		MinionAccent = Color3.fromRGB(255, 224, 118),
		MinionShape = "Goblin",
		BossName = "Pharaoh Colossus",
		BossHp = 10500,
		BossSpeed = 6.5,
		BossGold = 882,
		BossHeartsMin = 2,
		BossHeartsMax = 4,
		BossColor = Color3.fromRGB(186, 134, 48),
		BossAccent = Color3.fromRGB(64, 218, 255),
	},

	-- ============================================================
	-- LV.3: AUTUMN WOODS (1 Portal, 5 Green Plates, Winding Trail)
	-- ============================================================
	{
		Level = 3,
		Name = "Autumn Woods",
		GroundColor1 = Color3.fromRGB(166, 122, 62),
		GroundColor2 = Color3.fromRGB(144, 98, 48),
		LaneColor = Color3.fromRGB(134, 118, 102),
		LaneBorderColor = Color3.fromRGB(82, 68, 56),
		PropType = "Autumn",
		PlateCount = 5,
		Plates = {
			Vector3.new(38, 0, -86),
			Vector3.new(16, 0, -64),
			Vector3.new(-6, 0, -84),
			Vector3.new(-28, 0, -64),
			Vector3.new(-44, 0, -88),
		},
		Portals = {
			{
				PortalPos = Vector3.new(54, 0, -104),
				PortalYawDeg = 0,
				Waypoints = {
					Vector3.new(54, 0, -98),
					Vector3.new(54, 0, -74),
					Vector3.new(28, 0, -74),
					Vector3.new(28, 0, -48),
					Vector3.new(4, 0, -48),
					Vector3.new(4, 0, -96),
					Vector3.new(-18, 0, -96),
					Vector3.new(-18, 0, -50),
					Vector3.new(-58, 0, -50),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Bark Stalker",
		MinionHp = 1350,
		MinionSpeed = 11.4,
		MinionGold = 120,
		MinionColor = Color3.fromRGB(122, 74, 42),
		MinionAccent = Color3.fromRGB(238, 138, 44),
		MinionShape = "Golem",
		BossName = "Elder Treant",
		BossHp = 42000,
		BossSpeed = 6.6,
		BossGold = 2160,
		BossHeartsMin = 5,
		BossHeartsMax = 8,
		BossColor = Color3.fromRGB(98, 56, 30),
		BossAccent = Color3.fromRGB(255, 168, 48),
	},

	-- ============================================================
	-- LV.4: FROSTBITE TUNDRA (1 Portal, 6 Green Plates, Frozen Spiral)
	-- ============================================================
	{
		Level = 4,
		Name = "Frostbite Tundra",
		GroundColor1 = Color3.fromRGB(204, 228, 242),
		GroundColor2 = Color3.fromRGB(178, 210, 232),
		LaneColor = Color3.fromRGB(118, 174, 218),
		LaneBorderColor = Color3.fromRGB(68, 114, 166),
		PropType = "Tundra",
		PlateCount = 6,
		Plates = {
			Vector3.new(40, 0, -68),
			Vector3.new(20, 0, -88),
			Vector3.new(0, 0, -64),
			Vector3.new(-16, 0, -88),
			Vector3.new(-36, 0, -68),
			Vector3.new(-44, 0, -94),
		},
		Portals = {
			{
				PortalPos = Vector3.new(54, 0, -52),
				PortalYawDeg = 180,
				Waypoints = {
					Vector3.new(54, 0, -58),
					Vector3.new(54, 0, -100),
					Vector3.new(10, 0, -100),
					Vector3.new(10, 0, -52),
					Vector3.new(-26, 0, -52),
					Vector3.new(-26, 0, -100),
					Vector3.new(-44, 0, -100),
					Vector3.new(-44, 0, -76),
					Vector3.new(-58, 0, -76),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Frost Imp",
		MinionHp = 4800,
		MinionSpeed = 12.0,
		MinionGold = 294,
		MinionColor = Color3.fromRGB(88, 186, 246),
		MinionAccent = Color3.fromRGB(214, 248, 255),
		MinionShape = "Skeleton",
		BossName = "Glacier Titan",
		BossHp = 160000,
		BossSpeed = 6.8,
		BossGold = 5292,
		BossHeartsMin = 11,
		BossHeartsMax = 17,
		BossColor = Color3.fromRGB(62, 148, 224),
		BossAccent = Color3.fromRGB(168, 244, 255),
	},

	-- ============================================================
	-- LV.5: CURSED SWAMP (2 PORTALS!, 6 Green Plates, Dual Converging!)
	-- ============================================================
	{
		Level = 5,
		Name = "Cursed Swamp",
		GroundColor1 = Color3.fromRGB(76, 108, 72),
		GroundColor2 = Color3.fromRGB(58, 88, 56),
		LaneColor = Color3.fromRGB(116, 98, 72),
		LaneBorderColor = Color3.fromRGB(62, 52, 38),
		PropType = "Swamp",
		PlateCount = 6,
		Plates = {
			Vector3.new(26, 0, -90),
			Vector3.new(14, 0, -64),
			Vector3.new(14, 0, -90),
			Vector3.new(-14, 0, -76),
			Vector3.new(-36, 0, -64),
			Vector3.new(-42, 0, -92),
		},
		Portals = {
			{
				PortalPos = Vector3.new(54, 0, -104),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -104),
					Vector3.new(0, 0, -104),
					Vector3.new(0, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
			{
				PortalPos = Vector3.new(54, 0, -52),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -52),
					Vector3.new(0, 0, -52),
					Vector3.new(0, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Bog Crawler",
		MinionHp = 16500,
		MinionSpeed = 12.5,
		MinionGold = 720,
		MinionColor = Color3.fromRGB(84, 146, 62),
		MinionAccent = Color3.fromRGB(184, 255, 78),
		MinionShape = "Slime",
		BossName = "Swamp Hydra Lord",
		BossHp = 580000,
		BossSpeed = 7.0,
		BossGold = 12960,
		BossHeartsMin = 24,
		BossHeartsMax = 36,
		BossColor = Color3.fromRGB(58, 118, 48),
		BossAccent = Color3.fromRGB(168, 255, 72),
	},

	-- ============================================================
	-- LV.6: CRYSTAL CAVERN (2 PORTALS!, 7 Green Plates)
	-- ============================================================
	{
		Level = 6,
		Name = "Crystal Cavern",
		GroundColor1 = Color3.fromRGB(76, 64, 112),
		GroundColor2 = Color3.fromRGB(58, 48, 92),
		LaneColor = Color3.fromRGB(122, 108, 158),
		LaneBorderColor = Color3.fromRGB(172, 118, 238),
		PropType = "Crystal",
		PlateCount = 7,
		Plates = {
			Vector3.new(40, 0, -78),
			Vector3.new(18, 0, -64),
			Vector3.new(18, 0, -92),
			Vector3.new(-6, 0, -78),
			Vector3.new(-26, 0, -64),
			Vector3.new(-26, 0, -92),
			Vector3.new(-44, 0, -82),
		},
		Portals = {
			{
				PortalPos = Vector3.new(54, 0, -104),
				PortalYawDeg = 0,
				Waypoints = {
					Vector3.new(54, 0, -98),
					Vector3.new(30, 0, -98),
					Vector3.new(30, 0, -78),
					Vector3.new(-16, 0, -78),
					Vector3.new(-16, 0, -52),
					Vector3.new(-58, 0, -52),
					CASTLE_GATE,
				},
			},
			{
				PortalPos = Vector3.new(54, 0, -52),
				PortalYawDeg = 180,
				Waypoints = {
					Vector3.new(54, 0, -58),
					Vector3.new(30, 0, -58),
					Vector3.new(30, 0, -78),
					Vector3.new(-16, 0, -78),
					Vector3.new(-16, 0, -102),
					Vector3.new(-58, 0, -102),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Shard Golem",
		MinionHp = 56000,
		MinionSpeed = 13.0,
		MinionGold = 1765,
		MinionColor = Color3.fromRGB(142, 78, 224),
		MinionAccent = Color3.fromRGB(118, 242, 255),
		MinionShape = "Golem",
		BossName = "Prism Overlord",
		BossHp = 2100000,
		BossSpeed = 7.2,
		BossGold = 31770,
		BossHeartsMin = 52,
		BossHeartsMax = 76,
		BossColor = Color3.fromRGB(112, 52, 204),
		BossAccent = Color3.fromRGB(132, 248, 255),
	},

	-- ============================================================
	-- LV.7: MOLTEN CALDERA (2 PORTALS!, 8 Green Plates)
	-- ============================================================
	{
		Level = 7,
		Name = "Molten Caldera",
		GroundColor1 = Color3.fromRGB(68, 52, 52),
		GroundColor2 = Color3.fromRGB(52, 38, 38),
		LaneColor = Color3.fromRGB(122, 62, 42),
		LaneBorderColor = Color3.fromRGB(238, 118, 38),
		PropType = "Volcano",
		PlateCount = 8,
		Plates = {
			Vector3.new(40, 0, -68),
			Vector3.new(40, 0, -90),
			Vector3.new(18, 0, -78),
			Vector3.new(0, 0, -62),
			Vector3.new(0, 0, -94),
			Vector3.new(-22, 0, -78),
			Vector3.new(-42, 0, -64),
			Vector3.new(-42, 0, -92),
		},
		Portals = {
			{
				PortalPos = Vector3.new(54, 0, -104),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -104),
					Vector3.new(10, 0, -104),
					Vector3.new(10, 0, -78),
					Vector3.new(-32, 0, -78),
					Vector3.new(-32, 0, -52),
					Vector3.new(-58, 0, -52),
					CASTLE_GATE,
				},
			},
			{
				PortalPos = Vector3.new(54, 0, -52),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -52),
					Vector3.new(10, 0, -52),
					Vector3.new(10, 0, -78),
					Vector3.new(-32, 0, -78),
					Vector3.new(-32, 0, -102),
					Vector3.new(-58, 0, -102),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Magma Knight",
		MinionHp = 190000,
		MinionSpeed = 13.5,
		MinionGold = 4325,
		MinionColor = Color3.fromRGB(186, 48, 32),
		MinionAccent = Color3.fromRGB(255, 198, 48),
		MinionShape = "Knight",
		BossName = "Inferno Behemoth",
		BossHp = 7500000,
		BossSpeed = 7.4,
		BossGold = 77850,
		BossHeartsMin = 115,
		BossHeartsMax = 165,
		BossColor = Color3.fromRGB(148, 28, 22),
		BossAccent = Color3.fromRGB(255, 168, 34),
	},

	-- ============================================================
	-- LV.8: STORM CITADEL (2 PORTALS!, 9 Green Plates)
	-- ============================================================
	{
		Level = 8,
		Name = "Storm Citadel",
		GroundColor1 = Color3.fromRGB(72, 92, 122),
		GroundColor2 = Color3.fromRGB(56, 74, 102),
		LaneColor = Color3.fromRGB(134, 152, 178),
		LaneBorderColor = Color3.fromRGB(92, 214, 255),
		PropType = "Storm",
		PlateCount = 9,
		Plates = {
			Vector3.new(42, 0, -78),
			Vector3.new(24, 0, -64),
			Vector3.new(24, 0, -92),
			Vector3.new(4, 0, -78),
			Vector3.new(-14, 0, -64),
			Vector3.new(-14, 0, -92),
			Vector3.new(-32, 0, -78),
			Vector3.new(-44, 0, -62),
			Vector3.new(-44, 0, -94),
		},
		Portals = {
			{
				PortalPos = Vector3.new(54, 0, -104),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -104),
					Vector3.new(14, 0, -104),
					Vector3.new(14, 0, -52),
					Vector3.new(-24, 0, -52),
					Vector3.new(-24, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
			{
				PortalPos = Vector3.new(54, 0, -52),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -52),
					Vector3.new(34, 0, -52),
					Vector3.new(34, 0, -78),
					Vector3.new(-24, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Tempest Guard",
		MinionHp = 650000,
		MinionSpeed = 14.0,
		MinionGold = 10600,
		MinionColor = Color3.fromRGB(68, 98, 178),
		MinionAccent = Color3.fromRGB(118, 238, 255),
		MinionShape = "Knight",
		BossName = "Thunder Monarch",
		BossHp = 27000000,
		BossSpeed = 7.6,
		BossGold = 190800,
		BossHeartsMin = 250,
		BossHeartsMax = 350,
		BossColor = Color3.fromRGB(48, 72, 152),
		BossAccent = Color3.fromRGB(128, 242, 255),
	},

	-- ============================================================
	-- LV.9: SHADOW ABYSS (3 PORTALS!!, 10 Green Plates MAX!)
	-- ============================================================
	{
		Level = 9,
		Name = "Shadow Abyss",
		GroundColor1 = Color3.fromRGB(36, 32, 48),
		GroundColor2 = Color3.fromRGB(26, 22, 36),
		LaneColor = Color3.fromRGB(64, 52, 86),
		LaneBorderColor = Color3.fromRGB(168, 76, 255),
		PropType = "Abyss",
		PlateCount = 10,
		Plates = {
			Vector3.new(38, 0, -64),
			Vector3.new(38, 0, -92),
			Vector3.new(18, 0, -78),
			Vector3.new(2, 0, -62),
			Vector3.new(2, 0, -94),
			Vector3.new(-14, 0, -78),
			Vector3.new(-30, 0, -62),
			Vector3.new(-30, 0, -94),
			Vector3.new(-44, 0, -72),
			Vector3.new(-44, 0, -92),
		},
		Portals = {
			{
				PortalPos = Vector3.new(54, 0, -104),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -104),
					Vector3.new(-22, 0, -104),
					Vector3.new(-22, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
			{
				PortalPos = Vector3.new(54, 0, -78),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
			{
				PortalPos = Vector3.new(54, 0, -52),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -52),
					Vector3.new(-22, 0, -52),
					Vector3.new(-22, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Void Wraith",
		MinionHp = 2300000,
		MinionSpeed = 14.5,
		MinionGold = 25970,
		MinionColor = Color3.fromRGB(34, 24, 58),
		MinionAccent = Color3.fromRGB(204, 88, 255),
		MinionShape = "Wraith",
		BossName = "Abyssal Reaper",
		BossHp = 98000000,
		BossSpeed = 7.8,
		BossGold = 467460,
		BossHeartsMin = 540,
		BossHeartsMax = 760,
		BossColor = Color3.fromRGB(24, 18, 40),
		BossAccent = Color3.fromRGB(255, 68, 178),
	},

	-- ============================================================
	-- LV.10: CELESTIAL SANCTUM (3 PORTALS!!, 10 Green Plates MAX!)
	-- ============================================================
	{
		Level = 10,
		Name = "Celestial Sanctum",
		GroundColor1 = Color3.fromRGB(224, 234, 248),
		GroundColor2 = Color3.fromRGB(204, 218, 238),
		LaneColor = Color3.fromRGB(242, 232, 198),
		LaneBorderColor = Color3.fromRGB(242, 196, 56),
		PropType = "Celestial",
		PlateCount = 10,
		Plates = {
			Vector3.new(38, 0, -64),
			Vector3.new(38, 0, -92),
			Vector3.new(18, 0, -78),
			Vector3.new(2, 0, -62),
			Vector3.new(2, 0, -94),
			Vector3.new(-14, 0, -78),
			Vector3.new(-30, 0, -62),
			Vector3.new(-30, 0, -94),
			Vector3.new(-44, 0, -72),
			Vector3.new(-44, 0, -92),
		},
		Portals = {
			{
				PortalPos = Vector3.new(54, 0, -104),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -104),
					Vector3.new(10, 0, -104),
					Vector3.new(10, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
			{
				PortalPos = Vector3.new(54, 0, -78),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
			{
				PortalPos = Vector3.new(54, 0, -52),
				PortalYawDeg = -90,
				Waypoints = {
					Vector3.new(48, 0, -52),
					Vector3.new(10, 0, -52),
					Vector3.new(10, 0, -78),
					Vector3.new(-58, 0, -78),
					CASTLE_GATE,
				},
			},
		},
		MinionName = "Seraph Sentinel",
		MinionHp = 8500000,
		MinionSpeed = 15.0,
		MinionGold = 63625,
		MinionColor = Color3.fromRGB(238, 244, 255),
		MinionAccent = Color3.fromRGB(255, 212, 68),
		MinionShape = "Knight",
		BossName = "Astral Sovereign",
		BossHp = 380000000,
		BossSpeed = 8.2,
		BossGold = 1145250,
		BossHeartsMin = 1100,
		BossHeartsMax = 1600,
		BossColor = Color3.fromRGB(246, 250, 255),
		BossAccent = Color3.fromRGB(255, 224, 92),
	},
}

function Biomes.Get(bossLevel: number): BiomeDef
	local idx = math.clamp(math.floor(bossLevel or 1), 1, #Biomes.List)
	return Biomes.List[idx]
end

-- Exact real coins earned from killing all enemies in a given Wave of this Biome (matches PlotBattleManager 1:1!)
function Biomes.GetWaveCoinTotal(bossLevel: number, wave: number, coinMult: number): number
	local biome = Biomes.Get(bossLevel)
	local w = math.clamp(math.floor(wave or 1), 1, 10)
	local mult = math.max(1, coinMult or 1)
	local total = 0

	if w >= 10 then
		-- Boss Wave: 1 Giant Biome Boss + 3 Tanks + 4 Swift Escorts
		total += math.max(1, math.floor(biome.BossGold * mult))
		total += 3 * math.max(1, math.floor(biome.MinionGold * 1.8 * mult))
		total += 4 * math.max(1, math.floor(biome.MinionGold * 1.1 * mult))
	else
		local count = 6 + w * 2
		for k = 1, count do
			local baseMult = 1.0
			if bossLevel >= 3 and w >= 5 and k % 6 == 0 then
				baseMult = 2.2 -- Elite
			elseif w >= 3 and k % 4 == 0 then
				baseMult = 1.8 -- Tank
			elseif w >= 4 and k % 3 == 0 then
				baseMult = 1.1 -- Swift
			end
			total += math.max(1, math.floor(biome.MinionGold * baseMult * mult))
		end
		-- Plus 1 Wave Mini-Boss at the end of every wave (3.5x gold + Gems drop!)
		total += math.max(1, math.floor(biome.MinionGold * 3.5 * mult))
	end

	return total
end

return Biomes
