--!strict

export type Rarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Secret" | "Divine"

export type UnitStyle =
	"Ballista" | "Knight" | "Scout" | "Spearman" | "Wizard" | "Cannon"
	| "Brazier" | "Storm" | "King" | "Paladin" | "Reaper" | "Dragon"
	| "Celestial" | "Glitch" | "Divine"

export type UnitDef = {
	Id: string,
	Name: string,
	Title: string,
	Rarity: Rarity,
	OneIn: number,       -- Denominator for "1 in X" display & base roll weight
	OneInLabel: string,  -- Formatted "1 in 3", "1 in 1.2K", "1 in 5M", "1 in 35M"
	Odds: number,        -- Relative roll weight (100 / OneIn)
	BasePrice: number,   -- Coins to buy Lv.1 hero from a rolled pedestal
	Icon: string,        -- Uploaded transparent 2D hero profile portrait (rbxassetid://...)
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
	"Divine",
} :: { Rarity }

Units.RarityRank = {
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
	Mythic = 6,
	Secret = 7,
	Divine = 8,
} :: { [string]: number }

-- Rarity title text colors (matches reference Index screenshots!)
Units.RarityColors = {
	Common = Color3.fromRGB(220, 224, 232),
	Uncommon = Color3.fromRGB(98, 246, 112),
	Rare = Color3.fromRGB(84, 198, 255),
	Epic = Color3.fromRGB(204, 116, 255),
	Legendary = Color3.fromRGB(255, 212, 68),
	Mythic = Color3.fromRGB(255, 76, 112),
	Secret = Color3.fromRGB(146, 128, 196),
	Divine = Color3.fromRGB(255, 234, 148),
} :: { [string]: Color3 }

-- Rarity card background palettes: { TopColor, BottomColor, RayColor, BorderColor }
Units.RarityCardPalettes = {
	Common = {
		Top = Color3.fromRGB(218, 222, 228),
		Bottom = Color3.fromRGB(168, 174, 184),
		Ray = Color3.fromRGB(246, 248, 252),
		Border = Color3.fromRGB(18, 20, 26),
	},
	Uncommon = {
		Top = Color3.fromRGB(132, 246, 134),
		Bottom = Color3.fromRGB(72, 204, 82),
		Ray = Color3.fromRGB(196, 255, 198),
		Border = Color3.fromRGB(18, 24, 18),
	},
	Rare = {
		Top = Color3.fromRGB(112, 208, 255),
		Bottom = Color3.fromRGB(54, 146, 242),
		Ray = Color3.fromRGB(186, 234, 255),
		Border = Color3.fromRGB(16, 24, 38),
	},
	Epic = {
		Top = Color3.fromRGB(212, 132, 255),
		Bottom = Color3.fromRGB(144, 62, 228),
		Ray = Color3.fromRGB(238, 192, 255),
		Border = Color3.fromRGB(28, 16, 42),
	},
	Legendary = {
		Top = Color3.fromRGB(255, 222, 92),
		Bottom = Color3.fromRGB(238, 144, 34),
		Ray = Color3.fromRGB(255, 246, 182),
		Border = Color3.fromRGB(40, 26, 12),
	},
	Mythic = {
		Top = Color3.fromRGB(255, 98, 122),
		Bottom = Color3.fromRGB(194, 32, 64),
		Ray = Color3.fromRGB(255, 178, 192),
		Border = Color3.fromRGB(42, 14, 22),
	},
	Secret = {
		Top = Color3.fromRGB(76, 80, 92),
		Bottom = Color3.fromRGB(30, 32, 40),
		Ray = Color3.fromRGB(122, 126, 142),
		Border = Color3.fromRGB(12, 12, 16),
	},
	Divine = {
		Top = Color3.fromRGB(246, 252, 255),
		Bottom = Color3.fromRGB(204, 228, 248),
		Ray = Color3.fromRGB(255, 255, 255),
		Border = Color3.fromRGB(22, 28, 38),
	},
}

local function formatOneIn(n: number): string
	if n >= 1000000000 then
		local v = n / 1000000000
		return "1 in " .. (if v == math.floor(v) then string.format("%dB", v) else string.format("%.1fB", v))
	elseif n >= 1000000 then
		local v = n / 1000000
		return "1 in " .. (if v == math.floor(v) then string.format("%dM", v) else string.format("%.1fM", v))
	elseif n >= 1000 then
		local v = n / 1000
		return "1 in " .. (if v == math.floor(v) then string.format("%dK", v) else string.format("%.1fK", v))
	end
	return "1 in " .. tostring(math.floor(n))
end

type RawHeroSpec = {
	Id: string,
	Name: string,
	Title: string,
	Rarity: Rarity,
	OneIn: number,
	BasePrice: number,
	Icon: string,
	PrimaryColor: Color3,
	AccentColor: Color3,
	Style: UnitStyle,
	Damage: number,
	Range: number,
	Cooldown: number,
	SplashRadius: number?,
	SlowFactor: number?,
	SlowDuration: number?,
	Description: string,
}

local RAW_HEROES: { RawHeroSpec } = {
	-- ============================================================
	-- COMMON (7)
	-- ============================================================
	{
		Id = "fork_guy",
		Name = "Fork Guy",
		Title = "Village Pitchfork",
		Rarity = "Common",
		OneIn = 3,
		BasePrice = 40,
		Icon = "rbxassetid://130732180886978",
		PrimaryColor = Color3.fromRGB(162, 118, 72),
		AccentColor = Color3.fromRGB(214, 178, 120),
		Style = "Spearman",
		Damage = 15,
		Range = 15,
		Cooldown = 0.80,
		Description = "Scrappy village defender poking enemies with a trusty pitchfork.",
	},
	{
		Id = "squire",
		Name = "Squire",
		Title = "Rookie Blade",
		Rarity = "Common",
		OneIn = 4,
		BasePrice = 55,
		Icon = "rbxassetid://74889743839004",
		PrimaryColor = Color3.fromRGB(142, 152, 168),
		AccentColor = Color3.fromRGB(168, 108, 62),
		Style = "Knight",
		Damage = 20,
		Range = 15,
		Cooldown = 0.82,
		SplashRadius = 4,
		Description = "Brave young squire eager to earn their spurs on the battlefield.",
	},
	{
		Id = "hunter",
		Name = "Hunter",
		Title = "Woodland Bow",
		Rarity = "Common",
		OneIn = 5,
		BasePrice = 65,
		Icon = "rbxassetid://79606896185306",
		PrimaryColor = Color3.fromRGB(122, 92, 54),
		AccentColor = Color3.fromRGB(88, 164, 72),
		Style = "Ballista",
		Damage = 18,
		Range = 22,
		Cooldown = 0.65,
		Description = "Steady forest hunter picking off foes from afar.",
	},
	{
		Id = "shield_recruit",
		Name = "Shield Recruit",
		Title = "Iron Buckler",
		Rarity = "Common",
		OneIn = 7,
		BasePrice = 75,
		Icon = "rbxassetid://94654927490107",
		PrimaryColor = Color3.fromRGB(116, 132, 156),
		AccentColor = Color3.fromRGB(204, 168, 86),
		Style = "Knight",
		Damage = 24,
		Range = 15,
		Cooldown = 0.88,
		SplashRadius = 5,
		Description = "Sturdy recruit bashing incoming creep waves with a heavy buckler.",
	},
	{
		Id = "herb_witch",
		Name = "Herb Witch",
		Title = "Brew Apprentice",
		Rarity = "Common",
		OneIn = 9,
		BasePrice = 85,
		Icon = "rbxassetid://135935508157440",
		PrimaryColor = Color3.fromRGB(78, 146, 74),
		AccentColor = Color3.fromRGB(168, 232, 118),
		Style = "Wizard",
		Damage = 21,
		Range = 22,
		Cooldown = 0.85,
		SplashRadius = 5,
		SlowFactor = 0.15,
		SlowDuration = 1.4,
		Description = "Tosses herbal brews that splash and lightly slow enemies.",
	},
	{
		Id = "apprentice_mage",
		Name = "Apprentice Mage",
		Title = "Spark Caster",
		Rarity = "Common",
		OneIn = 12,
		BasePrice = 95,
		Icon = "rbxassetid://130557870872175",
		PrimaryColor = Color3.fromRGB(72, 118, 212),
		AccentColor = Color3.fromRGB(142, 224, 255),
		Style = "Wizard",
		Damage = 26,
		Range = 23,
		Cooldown = 0.88,
		SplashRadius = 6,
		Description = "Novice spellcaster hurling bright arcane sparks down the lane.",
	},
	{
		Id = "tailson",
		Name = "Tailson",
		Title = "Nimble Rogue",
		Rarity = "Common",
		OneIn = 15,
		BasePrice = 110,
		Icon = "rbxassetid://80428022859396",
		PrimaryColor = Color3.fromRGB(196, 128, 52),
		AccentColor = Color3.fromRGB(255, 220, 112),
		Style = "Scout",
		Damage = 22,
		Range = 17,
		Cooldown = 0.52,
		Description = "Quick-footed brawler landing rapid strikes on early waves.",
	},

	-- ============================================================
	-- UNCOMMON (7)
	-- ============================================================
	{
		Id = "town_guard",
		Name = "Town Guard",
		Title = "Gate Watch",
		Rarity = "Uncommon",
		OneIn = 20,
		BasePrice = 150,
		Icon = "rbxassetid://106006764058749",
		PrimaryColor = Color3.fromRGB(74, 138, 206),
		AccentColor = Color3.fromRGB(218, 226, 238),
		Style = "Spearman",
		Damage = 36,
		Range = 17,
		Cooldown = 0.85,
		SplashRadius = 5,
		Description = "Disciplined town watchman holding the road with sweeping strikes.",
	},
	{
		Id = "swordbearer",
		Name = "Swordbearer",
		Title = "Steel Striker",
		Rarity = "Uncommon",
		OneIn = 25,
		BasePrice = 175,
		Icon = "rbxassetid://117310668944578",
		PrimaryColor = Color3.fromRGB(98, 166, 108),
		AccentColor = Color3.fromRGB(232, 238, 248),
		Style = "Knight",
		Damage = 42,
		Range = 16,
		Cooldown = 0.78,
		SplashRadius = 6,
		Description = "Skilled bladesman slicing through clustered minions.",
	},
	{
		Id = "tower_archer",
		Name = "Tower Archer",
		Title = "Rampart Bow",
		Rarity = "Uncommon",
		OneIn = 32,
		BasePrice = 200,
		Icon = "rbxassetid://109505190283007",
		PrimaryColor = Color3.fromRGB(64, 154, 84),
		AccentColor = Color3.fromRGB(242, 206, 98),
		Style = "Ballista",
		Damage = 35,
		Range = 26,
		Cooldown = 0.58,
		Description = "Sharp-eyed rampart archer firing crisp volleys over long distance.",
	},
	{
		Id = "trapper",
		Name = "Trapper",
		Title = "Snare Hunter",
		Rarity = "Uncommon",
		OneIn = 40,
		BasePrice = 225,
		Icon = "rbxassetid://104778898857230",
		PrimaryColor = Color3.fromRGB(134, 96, 56),
		AccentColor = Color3.fromRGB(116, 212, 92),
		Style = "Scout",
		Damage = 38,
		Range = 20,
		Cooldown = 0.62,
		SlowFactor = 0.25,
		SlowDuration = 1.8,
		Description = "Sets snares and throws blades that bog down advancing creeps.",
	},
	{
		Id = "oak_defender",
		Name = "Oak Defender",
		Title = "Timber Bastion",
		Rarity = "Uncommon",
		OneIn = 50,
		BasePrice = 260,
		Icon = "rbxassetid://101264827745067",
		PrimaryColor = Color3.fromRGB(118, 78, 42),
		AccentColor = Color3.fromRGB(92, 198, 86),
		Style = "Cannon",
		Damage = 52,
		Range = 17,
		Cooldown = 1.05,
		SplashRadius = 7,
		Description = "Heavy woodland guardian smashing crowds with an oak greatclub.",
	},
	{
		Id = "moss_witch",
		Name = "Moss Witch",
		Title = "Grove Hexer",
		Rarity = "Uncommon",
		OneIn = 65,
		BasePrice = 290,
		Icon = "rbxassetid://97429451698767",
		PrimaryColor = Color3.fromRGB(58, 152, 82),
		AccentColor = Color3.fromRGB(164, 255, 134),
		Style = "Wizard",
		Damage = 44,
		Range = 24,
		Cooldown = 0.82,
		SplashRadius = 7,
		SlowFactor = 0.28,
		SlowDuration = 2.0,
		Description = "Wields creeping moss magic that entangles groups of enemies.",
	},
	{
		Id = "ember_adept",
		Name = "Ember Adept",
		Title = "Spark Pyromancer",
		Rarity = "Uncommon",
		OneIn = 80,
		BasePrice = 320,
		Icon = "rbxassetid://131788782293848",
		PrimaryColor = Color3.fromRGB(218, 92, 42),
		AccentColor = Color3.fromRGB(255, 204, 72),
		Style = "Brazier",
		Damage = 55,
		Range = 22,
		Cooldown = 0.85,
		SplashRadius = 8,
		Description = "Conjures fiery cinder blasts that scorch tightly packed waves.",
	},

	-- ============================================================
	-- RARE (7)
	-- ============================================================
	{
		Id = "man_at_arms",
		Name = "Man-at-Arms",
		Title = "Veteran Footman",
		Rarity = "Rare",
		OneIn = 120,
		BasePrice = 420,
		Icon = "rbxassetid://120683059945955",
		PrimaryColor = Color3.fromRGB(72, 132, 214),
		AccentColor = Color3.fromRGB(214, 224, 240),
		Style = "Spearman",
		Damage = 68,
		Range = 18,
		Cooldown = 0.78,
		SplashRadius = 7,
		Description = "Seasoned armored soldier cutting down waves with polearm sweeps.",
	},
	{
		Id = "crossbowman",
		Name = "Crossbowman",
		Title = "Heavy Quarrel",
		Rarity = "Rare",
		OneIn = 160,
		BasePrice = 480,
		Icon = "rbxassetid://117301137682910",
		PrimaryColor = Color3.fromRGB(64, 118, 198),
		AccentColor = Color3.fromRGB(238, 196, 84),
		Style = "Storm",
		Damage = 76,
		Range = 28,
		Cooldown = 0.74,
		Description = "Launches armor-piercing bolts across the entire battle path.",
	},
	{
		Id = "forest_scout",
		Name = "Forest Scout",
		Title = "Swift Tracker",
		Rarity = "Rare",
		OneIn = 220,
		BasePrice = 540,
		Icon = "rbxassetid://117762812867123",
		PrimaryColor = Color3.fromRGB(52, 168, 96),
		AccentColor = Color3.fromRGB(162, 246, 152),
		Style = "Scout",
		Damage = 56,
		Range = 22,
		Cooldown = 0.44,
		Description = "Blazing-fast woodland skirmisher shredding enemies in rapid bursts.",
	},
	{
		Id = "sergeant",
		Name = "Sergeant",
		Title = "Banner Captain",
		Rarity = "Rare",
		OneIn = 300,
		BasePrice = 620,
		Icon = "rbxassetid://113129210261971",
		PrimaryColor = Color3.fromRGB(58, 124, 218),
		AccentColor = Color3.fromRGB(255, 206, 62),
		Style = "Knight",
		Damage = 88,
		Range = 19,
		Cooldown = 0.76,
		SplashRadius = 8,
		Description = "Frontline commander rallying the defense with heavy cleaves.",
	},
	{
		Id = "iron_bulwark",
		Name = "Iron Bulwark",
		Title = "Siege Shield",
		Rarity = "Rare",
		OneIn = 420,
		BasePrice = 700,
		Icon = "rbxassetid://75095444640756",
		PrimaryColor = Color3.fromRGB(108, 122, 146),
		AccentColor = Color3.fromRGB(98, 188, 255),
		Style = "Cannon",
		Damage = 104,
		Range = 19,
		Cooldown = 1.02,
		SplashRadius = 10,
		Description = "Colossal iron defender unleashing shockwave slams.",
	},
	{
		Id = "swamp_witch",
		Name = "Swamp Witch",
		Title = "Mire Alchemist",
		Rarity = "Rare",
		OneIn = 600,
		BasePrice = 780,
		Icon = "rbxassetid://128560068675112",
		PrimaryColor = Color3.fromRGB(78, 126, 72),
		AccentColor = Color3.fromRGB(182, 244, 92),
		Style = "Wizard",
		Damage = 84,
		Range = 25,
		Cooldown = 0.80,
		SplashRadius = 9,
		SlowFactor = 0.35,
		SlowDuration = 2.4,
		Description = "Drenches paths in bog curses that heavily slow entire groups.",
	},
	{
		Id = "frost_adept",
		Name = "Frost Adept",
		Title = "Glacier Caster",
		Rarity = "Rare",
		OneIn = 850,
		BasePrice = 880,
		Icon = "rbxassetid://84110260118752",
		PrimaryColor = Color3.fromRGB(64, 174, 255),
		AccentColor = Color3.fromRGB(168, 242, 255),
		Style = "Wizard",
		Damage = 96,
		Range = 26,
		Cooldown = 0.78,
		SplashRadius = 9,
		SlowFactor = 0.40,
		SlowDuration = 2.6,
		Description = "Summons razor icicles that chill and shatter enemy formations.",
	},

	-- ============================================================
	-- EPIC (7)
	-- ============================================================
	{
		Id = "iron_duelist",
		Name = "Iron Duelist",
		Title = "Blade Master",
		Rarity = "Epic",
		OneIn = 1200,
		BasePrice = 1250,
		Icon = "rbxassetid://78040560996034",
		PrimaryColor = Color3.fromRGB(142, 86, 218),
		AccentColor = Color3.fromRGB(224, 232, 248),
		Style = "Scout",
		Damage = 128,
		Range = 20,
		Cooldown = 0.50,
		SplashRadius = 6,
		Description = "Lightning-quick duelist carving through waves with steel flurries.",
	},
	{
		Id = "falcon_marksman",
		Name = "Falcon Marksman",
		Title = "Sky Deadeye",
		Rarity = "Epic",
		OneIn = 1800,
		BasePrice = 1500,
		Icon = "rbxassetid://122317294602362",
		PrimaryColor = Color3.fromRGB(132, 72, 206),
		AccentColor = Color3.fromRGB(255, 212, 88),
		Style = "Ballista",
		Damage = 148,
		Range = 33,
		Cooldown = 0.58,
		Description = "Hawkeyed archer sniping priority targets across the entire island.",
	},
	{
		Id = "silver_vanguard",
		Name = "Silver Vanguard",
		Title = "Citadel Spear",
		Rarity = "Epic",
		OneIn = 2600,
		BasePrice = 1780,
		Icon = "rbxassetid://130677682740664",
		PrimaryColor = Color3.fromRGB(178, 190, 214),
		AccentColor = Color3.fromRGB(186, 98, 255),
		Style = "Spearman",
		Damage = 165,
		Range = 22,
		Cooldown = 0.72,
		SplashRadius = 9,
		Description = "Gleaming silver lancer breaking enemy lines with sweeping arcs.",
	},
	{
		Id = "shadow_bowman",
		Name = "Shadow Bowman",
		Title = "Dusk Archer",
		Rarity = "Epic",
		OneIn = 4000,
		BasePrice = 2100,
		Icon = "rbxassetid://121458995073051",
		PrimaryColor = Color3.fromRGB(66, 44, 118),
		AccentColor = Color3.fromRGB(214, 116, 255),
		Style = "Storm",
		Damage = 185,
		Range = 34,
		Cooldown = 0.62,
		SplashRadius = 6,
		Description = "Fires phantom arrows that pierce straight through dark armor.",
	},
	{
		Id = "stone_guardian",
		Name = "Stone Guardian",
		Title = "Monolith Golem",
		Rarity = "Epic",
		OneIn = 6000,
		BasePrice = 2450,
		Icon = "rbxassetid://93518754859162",
		PrimaryColor = Color3.fromRGB(118, 122, 134),
		AccentColor = Color3.fromRGB(192, 118, 255),
		Style = "Cannon",
		Damage = 230,
		Range = 22,
		Cooldown = 0.96,
		SplashRadius = 12,
		Description = "Ancient rune-carved sentinel pounding the earth with seismic force.",
	},
	{
		Id = "hex_witch",
		Name = "Hex Witch",
		Title = "Curse Weaver",
		Rarity = "Epic",
		OneIn = 9000,
		BasePrice = 2850,
		Icon = "rbxassetid://126273586757550",
		PrimaryColor = Color3.fromRGB(118, 42, 174),
		AccentColor = Color3.fromRGB(132, 255, 162),
		Style = "Wizard",
		Damage = 198,
		Range = 28,
		Cooldown = 0.70,
		SplashRadius = 11,
		SlowFactor = 0.42,
		SlowDuration = 2.6,
		Description = "Unleashes eldritch hexes that devastate and cripple entire squads.",
	},
	{
		Id = "storm_mage",
		Name = "Storm Mage",
		Title = "Tempest Caller",
		Rarity = "Epic",
		OneIn = 14000,
		BasePrice = 3300,
		Icon = "rbxassetid://116784210506117",
		PrimaryColor = Color3.fromRGB(92, 62, 196),
		AccentColor = Color3.fromRGB(118, 236, 255),
		Style = "Storm",
		Damage = 245,
		Range = 32,
		Cooldown = 0.66,
		SplashRadius = 11,
		SlowFactor = 0.25,
		SlowDuration = 1.6,
		Description = "Calls down crackling thunderbolts that chain across the battlefield.",
	},

	-- ============================================================
	-- LEGENDARY (7)
	-- ============================================================
	{
		Id = "eagle_eye",
		Name = "Eagle Eye",
		Title = "Golden Sniper",
		Rarity = "Legendary",
		OneIn = 25000,
		BasePrice = 4800,
		Icon = "rbxassetid://87248164479814",
		PrimaryColor = Color3.fromRGB(238, 178, 48),
		AccentColor = Color3.fromRGB(255, 242, 152),
		Style = "Ballista",
		Damage = 320,
		Range = 38,
		Cooldown = 0.54,
		SplashRadius = 6,
		Description = "Legendary golden marksman who never misses a single vital shot.",
	},
	{
		Id = "flame_archer",
		Name = "Flame Archer",
		Title = "Solar Volley",
		Rarity = "Legendary",
		OneIn = 40000,
		BasePrice = 5600,
		Icon = "rbxassetid://101927688670711",
		PrimaryColor = Color3.fromRGB(232, 92, 34),
		AccentColor = Color3.fromRGB(255, 214, 62),
		Style = "Brazier",
		Damage = 355,
		Range = 34,
		Cooldown = 0.58,
		SplashRadius = 11,
		Description = "Rains blazing fire arrows that ignite whole enemy lanes.",
	},
	{
		Id = "lionheart_knight",
		Name = "Lionheart Knight",
		Title = "Royal Champion",
		Rarity = "Legendary",
		OneIn = 65000,
		BasePrice = 6600,
		Icon = "rbxassetid://98788518355294",
		PrimaryColor = Color3.fromRGB(246, 188, 42),
		AccentColor = Color3.fromRGB(214, 48, 56),
		Style = "King",
		Damage = 410,
		Range = 25,
		Cooldown = 0.64,
		SplashRadius = 12,
		Description = "Golden-maned royal knight crushing bosses with heroic courage.",
	},
	{
		Id = "golden_colossus",
		Name = "Golden Colossus",
		Title = "Gilded Titan",
		Rarity = "Legendary",
		OneIn = 100000,
		BasePrice = 7800,
		Icon = "rbxassetid://138328796084277",
		PrimaryColor = Color3.fromRGB(255, 206, 54),
		AccentColor = Color3.fromRGB(255, 134, 34),
		Style = "Paladin",
		Damage = 490,
		Range = 26,
		Cooldown = 0.74,
		SplashRadius = 14,
		Description = "Towering gilded juggernaut shaking the sky island with every blow.",
	},
	{
		Id = "blood_moon_witch",
		Name = "Blood Moon Witch",
		Title = "Crimson Oracle",
		Rarity = "Legendary",
		OneIn = 160000,
		BasePrice = 9200,
		Icon = "rbxassetid://83367000668553",
		PrimaryColor = Color3.fromRGB(168, 28, 54),
		AccentColor = Color3.fromRGB(255, 112, 138),
		Style = "Reaper",
		Damage = 465,
		Range = 32,
		Cooldown = 0.62,
		SplashRadius = 13,
		SlowFactor = 0.45,
		SlowDuration = 2.6,
		Description = "Channels the crimson eclipse to drain and slow massive waves.",
	},
	{
		Id = "inferno_archmage",
		Name = "Inferno Archmage",
		Title = "Pyre Sovereign",
		Rarity = "Legendary",
		OneIn = 250000,
		BasePrice = 11000,
		Icon = "rbxassetid://85524894216903",
		PrimaryColor = Color3.fromRGB(224, 58, 32),
		AccentColor = Color3.fromRGB(255, 224, 86),
		Style = "Brazier",
		Damage = 540,
		Range = 33,
		Cooldown = 0.64,
		SplashRadius = 15,
		Description = "Summons cascading meteor storms across the entire battlefield.",
	},
	{
		Id = "dragonslayer",
		Name = "Dragonslayer",
		Title = "Wyrm Bane",
		Rarity = "Legendary",
		OneIn = 400000,
		BasePrice = 13200,
		Icon = "rbxassetid://102262899973154",
		PrimaryColor = Color3.fromRGB(194, 42, 48),
		AccentColor = Color3.fromRGB(255, 198, 52),
		Style = "Dragon",
		Damage = 620,
		Range = 29,
		Cooldown = 0.60,
		SplashRadius = 14,
		Description = "Legendary hunter clad in drake scales wielding a molten greatsword.",
	},

	-- ============================================================
	-- MYTHIC (7)
	-- ============================================================
	{
		Id = "infinity_bowman",
		Name = "Infinity Bowman",
		Title = "Endless Quiver",
		Rarity = "Mythic",
		OneIn = 650000,
		BasePrice = 18500,
		Icon = "rbxassetid://129435695517687",
		PrimaryColor = Color3.fromRGB(218, 42, 92),
		AccentColor = Color3.fromRGB(124, 232, 255),
		Style = "Storm",
		Damage = 780,
		Range = 40,
		Cooldown = 0.46,
		SplashRadius = 10,
		Description = "Fires an unbroken stream of starlight arrows faster than the eye can see.",
	},
	{
		Id = "cosmic_hunter",
		Name = "Cosmic Hunter",
		Title = "Nebula Stalker",
		Rarity = "Mythic",
		OneIn = 900000,
		BasePrice = 22000,
		Icon = "rbxassetid://87819865930343",
		PrimaryColor = Color3.fromRGB(114, 38, 168),
		AccentColor = Color3.fromRGB(255, 86, 152),
		Style = "Celestial",
		Damage = 880,
		Range = 38,
		Cooldown = 0.50,
		SplashRadius = 12,
		SlowFactor = 0.35,
		SlowDuration = 2.2,
		Description = "Tracks bosses across dimensions with gravity-warping cosmic spears.",
	},
	{
		Id = "world_bastion",
		Name = "World Bastion",
		Title = "Atlas Fortress",
		Rarity = "Mythic",
		OneIn = 1200000,
		BasePrice = 26500,
		Icon = "rbxassetid://110985599810394",
		PrimaryColor = Color3.fromRGB(178, 36, 62),
		AccentColor = Color3.fromRGB(255, 206, 68),
		Style = "Cannon",
		Damage = 1080,
		Range = 30,
		Cooldown = 0.62,
		SplashRadius = 17,
		Description = "Living fortress unleashing cataclysmic tectonic shockwaves.",
	},
	{
		Id = "eclipse_matriarch",
		Name = "Eclipse Matriarch",
		Title = "Umbral Queen",
		Rarity = "Mythic",
		OneIn = 1600000,
		BasePrice = 31500,
		Icon = "rbxassetid://123448775420769",
		PrimaryColor = Color3.fromRGB(86, 22, 108),
		AccentColor = Color3.fromRGB(255, 82, 142),
		Style = "Reaper",
		Damage = 1180,
		Range = 36,
		Cooldown = 0.54,
		SplashRadius = 16,
		SlowFactor = 0.48,
		SlowDuration = 2.8,
		Description = "Sovereign of total eclipse collapsing enemy waves into darkness.",
	},
	{
		Id = "astral_archon",
		Name = "Astral Archon",
		Title = "Star Sovereign",
		Rarity = "Mythic",
		OneIn = 2200000,
		BasePrice = 38000,
		Icon = "rbxassetid://135232623654675",
		PrimaryColor = Color3.fromRGB(168, 34, 92),
		AccentColor = Color3.fromRGB(118, 242, 255),
		Style = "Celestial",
		Damage = 1360,
		Range = 40,
		Cooldown = 0.52,
		SplashRadius = 17,
		SlowFactor = 0.42,
		SlowDuration = 2.6,
		Description = "Commands constellations to rain incandescent starfall over every lane.",
	},
	{
		Id = "eternal_warlord",
		Name = "Eternal Warlord",
		Title = "Immortal Blade",
		Rarity = "Mythic",
		OneIn = 3000000,
		BasePrice = 45000,
		Icon = "rbxassetid://102962285682338",
		PrimaryColor = Color3.fromRGB(196, 28, 48),
		AccentColor = Color3.fromRGB(255, 186, 48),
		Style = "Dragon",
		Damage = 1580,
		Range = 34,
		Cooldown = 0.50,
		SplashRadius = 18,
		Description = "Undefeated mythic conqueror cleaving legions in a single arc.",
	},
	{
		Id = "godslayer",
		Name = "Godslayer",
		Title = "Mythic Breaker",
		Rarity = "Mythic",
		OneIn = 4000000,
		BasePrice = 54000,
		Icon = "rbxassetid://127907949649674",
		PrimaryColor = Color3.fromRGB(148, 20, 44),
		AccentColor = Color3.fromRGB(255, 92, 118),
		Style = "Dragon",
		Damage = 1860,
		Range = 36,
		Cooldown = 0.48,
		SplashRadius = 19,
		Description = "Wields a forbidden crimson greatsword forged to topple titans.",
	},

	-- ============================================================
	-- SECRET (7)
	-- ============================================================
	{
		Id = "phantom_archer",
		Name = "Phantom Archer",
		Title = "Wraith Bow",
		Rarity = "Secret",
		OneIn = 5000000,
		BasePrice = 75000,
		Icon = "rbxassetid://136141677032579",
		PrimaryColor = Color3.fromRGB(36, 38, 52),
		AccentColor = Color3.fromRGB(156, 134, 255),
		Style = "Glitch",
		Damage = 2400,
		Range = 44,
		Cooldown = 0.42,
		SplashRadius = 14,
		SlowFactor = 0.45,
		SlowDuration = 2.8,
		Description = "Ghostly secret marksman loosing spectral arrows from the shadow realm.",
	},
	{
		Id = "abyss_witch",
		Name = "Abyss Witch",
		Title = "Deep Rift",
		Rarity = "Secret",
		OneIn = 6500000,
		BasePrice = 92000,
		Icon = "rbxassetid://126369774763383",
		PrimaryColor = Color3.fromRGB(28, 24, 46),
		AccentColor = Color3.fromRGB(196, 86, 255),
		Style = "Reaper",
		Damage = 2850,
		Range = 42,
		Cooldown = 0.46,
		SplashRadius = 20,
		SlowFactor = 0.55,
		SlowDuration = 3.2,
		Description = "Opens abyssal rifts that swallow bosses and freeze time around them.",
	},
	{
		Id = "nightfall_knight",
		Name = "Nightfall Knight",
		Title = "Dusk Sovereign",
		Rarity = "Secret",
		OneIn = 8000000,
		BasePrice = 112000,
		Icon = "rbxassetid://123600950053446",
		PrimaryColor = Color3.fromRGB(32, 34, 46),
		AccentColor = Color3.fromRGB(134, 118, 232),
		Style = "Reaper",
		Damage = 3350,
		Range = 36,
		Cooldown = 0.44,
		SplashRadius = 18,
		Description = "Obsidian-clad dark champion splitting the sky with eclipse slashes.",
	},
	{
		Id = "rune_sage",
		Name = "Rune Sage",
		Title = "Cipher Keeper",
		Rarity = "Secret",
		OneIn = 10000000,
		BasePrice = 135000,
		Icon = "rbxassetid://94063753908393",
		PrimaryColor = Color3.fromRGB(40, 44, 62),
		AccentColor = Color3.fromRGB(92, 238, 255),
		Style = "Glitch",
		Damage = 3900,
		Range = 44,
		Cooldown = 0.44,
		SplashRadius = 21,
		SlowFactor = 0.52,
		SlowDuration = 3.0,
		Description = "Ancient keeper of forbidden runes erasing waves with arcane sigils.",
	},
	{
		Id = "obsidian_titan",
		Name = "Obsidian Titan",
		Title = "Abyssal Colossus",
		Rarity = "Secret",
		OneIn = 12000000,
		BasePrice = 162000,
		Icon = "rbxassetid://128354694941808",
		PrimaryColor = Color3.fromRGB(26, 28, 36),
		AccentColor = Color3.fromRGB(255, 92, 168),
		Style = "Cannon",
		Damage = 4600,
		Range = 38,
		Cooldown = 0.50,
		SplashRadius = 22,
		Description = "Unstoppable volcanic colossus forged in the darkest core of the void.",
	},
	{
		Id = "star_piercer",
		Name = "Star Piercer",
		Title = "Void Lancer",
		Rarity = "Secret",
		OneIn = 15000000,
		BasePrice = 195000,
		Icon = "rbxassetid://100995948882090",
		PrimaryColor = Color3.fromRGB(30, 34, 54),
		AccentColor = Color3.fromRGB(162, 224, 255),
		Style = "Celestial",
		Damage = 5400,
		Range = 46,
		Cooldown = 0.40,
		SplashRadius = 18,
		Description = "Skewers entire galaxies with pinpoint hyper-velocity star lances.",
	},
	{
		Id = "void_reaver",
		Name = "Void Reaver",
		Title = "Null Harvester",
		Rarity = "Secret",
		OneIn = 18000000,
		BasePrice = 235000,
		Icon = "rbxassetid://123174000252080",
		PrimaryColor = Color3.fromRGB(20, 18, 30),
		AccentColor = Color3.fromRGB(182, 92, 255),
		Style = "Glitch",
		Damage = 6400,
		Range = 45,
		Cooldown = 0.38,
		SplashRadius = 23,
		SlowFactor = 0.58,
		SlowDuration = 3.2,
		Description = "Supreme shadow entity harvesting every enemy caught in its rift.",
	},

	-- ============================================================
	-- DIVINE (7) — Luminous White-Gold Seraphic Tier!
	-- ============================================================
	{
		Id = "halo_ranger",
		Name = "Halo Ranger",
		Title = "Radiant Bow",
		Rarity = "Divine",
		OneIn = 20000000,
		BasePrice = 320000,
		Icon = "rbxassetid://94358756417968",
		PrimaryColor = Color3.fromRGB(242, 248, 255),
		AccentColor = Color3.fromRGB(255, 224, 96),
		Style = "Divine",
		Damage = 8400,
		Range = 48,
		Cooldown = 0.36,
		SplashRadius = 18,
		SlowFactor = 0.45,
		SlowDuration = 2.8,
		Description = "Winged divine ranger loosing pure beams of heaven's light.",
	},
	{
		Id = "dawn_enchantress",
		Name = "Dawn Enchantress",
		Title = "Morning Star",
		Rarity = "Divine",
		OneIn = 22000000,
		BasePrice = 380000,
		Icon = "rbxassetid://129508555534064",
		PrimaryColor = Color3.fromRGB(248, 246, 255),
		AccentColor = Color3.fromRGB(255, 214, 118),
		Style = "Divine",
		Damage = 9600,
		Range = 48,
		Cooldown = 0.38,
		SplashRadius = 24,
		SlowFactor = 0.55,
		SlowDuration = 3.4,
		Description = "Calls forth the radiant dawn, vaporizing darkness across the plot.",
	},
	{
		Id = "holy_crusader",
		Name = "Holy Crusader",
		Title = "Sacred Blade",
		Rarity = "Divine",
		OneIn = 25000000,
		BasePrice = 450000,
		Icon = "rbxassetid://123181143739332",
		PrimaryColor = Color3.fromRGB(244, 248, 255),
		AccentColor = Color3.fromRGB(255, 206, 68),
		Style = "Divine",
		Damage = 11400,
		Range = 42,
		Cooldown = 0.36,
		SplashRadius = 22,
		Description = "Ascended templar smiting bosses with blinding pillars of holy fire.",
	},
	{
		Id = "seraph_archer",
		Name = "Seraph Archer",
		Title = "Six-Winged Volley",
		Rarity = "Divine",
		OneIn = 28000000,
		BasePrice = 530000,
		Icon = "rbxassetid://83837564382725",
		PrimaryColor = Color3.fromRGB(240, 248, 255),
		AccentColor = Color3.fromRGB(132, 232, 255),
		Style = "Divine",
		Damage = 13200,
		Range = 52,
		Cooldown = 0.32,
		SplashRadius = 20,
		Description = "Seraphic marksman blanketing the battlefield in heavenly arrows.",
	},
	{
		Id = "celestial_magus",
		Name = "Celestial Magus",
		Title = "Empyrean Archon",
		Rarity = "Divine",
		OneIn = 30000000,
		BasePrice = 620000,
		Icon = "rbxassetid://110632102456228",
		PrimaryColor = Color3.fromRGB(246, 250, 255),
		AccentColor = Color3.fromRGB(255, 228, 122),
		Style = "Divine",
		Damage = 15400,
		Range = 50,
		Cooldown = 0.34,
		SplashRadius = 26,
		SlowFactor = 0.60,
		SlowDuration = 3.5,
		Description = "Supreme heavenly magus weaving solar supernovas at will.",
	},
	{
		Id = "heavens_aegis",
		Name = "Heaven's Aegis",
		Title = "Eternal Shield",
		Rarity = "Divine",
		OneIn = 32000000,
		BasePrice = 740000,
		Icon = "rbxassetid://100104895832712",
		PrimaryColor = Color3.fromRGB(248, 252, 255),
		AccentColor = Color3.fromRGB(255, 212, 74),
		Style = "Divine",
		Damage = 18200,
		Range = 46,
		Cooldown = 0.36,
		SplashRadius = 28,
		Description = "Impenetrable divine sentinel whose radiant shockwaves shatter armies.",
	},
	{
		Id = "sunblade_paladin",
		Name = "Sunblade Paladin",
		Title = "Supreme Seraph",
		Rarity = "Divine",
		OneIn = 35000000,
		BasePrice = 900000,
		Icon = "rbxassetid://112637690809892",
		PrimaryColor = Color3.fromRGB(255, 252, 240),
		AccentColor = Color3.fromRGB(255, 216, 62),
		Style = "Divine",
		Damage = 22500,
		Range = 52,
		Cooldown = 0.30,
		SplashRadius = 30,
		SlowFactor = 0.60,
		SlowDuration = 4.0,
		Description = "The pinnacle of heaven's might — wielding the blazing Sunblade of legends.",
	},
}

Units.List = {} :: { UnitDef }
Units.ById = {} :: { [string]: UnitDef }

for _, raw in ipairs(RAW_HEROES) do
	local def: UnitDef = {
		Id = raw.Id,
		Name = raw.Name,
		Title = raw.Title,
		Rarity = raw.Rarity,
		OneIn = raw.OneIn,
		OneInLabel = formatOneIn(raw.OneIn),
		Odds = 100 / math.max(1, raw.OneIn),
		BasePrice = raw.BasePrice,
		Icon = raw.Icon,
		PrimaryColor = raw.PrimaryColor,
		AccentColor = raw.AccentColor,
		Style = raw.Style,
		Damage = raw.Damage,
		-- Ensure EVERY hero (even starter Melee) comfortably reaches across every lane from every Green Plate (min 22 studs!)
		Range = math.max(22, raw.Range + 6),
		Cooldown = raw.Cooldown,
		SplashRadius = raw.SplashRadius or 0,
		SlowFactor = raw.SlowFactor or 0,
		SlowDuration = raw.SlowDuration or 0,
		UpgradeBaseCost = math.max(40, math.floor(raw.BasePrice * 0.50)),
		Description = raw.Description,
	}
	table.insert(Units.List, def)
	Units.ById[def.Id] = def
end

-- Anti-1-Hero-Solo Scaling:
--  * Exponential upgrade cost (1.45^(L-1)) makes building a full 4-10 hero team 3x-5x better Gold/DPS than hyper-funneling 1 unit!
--  * Tightened range growth (+0.4 studs/lvl, max +8) stops 1 unit from covering the entire zig-zag / multi-portal arena!
function Units.GetStatsAtLevel(unitId: string, level: number)
	local def = Units.ById[unitId] or Units.List[1]
	local lvl = math.max(1, level)
	local dmgMult = 1 + (lvl - 1) * 0.35
	local rangeBonus = math.min(8, (lvl - 1) * 0.4)
	local cdMult = math.max(0.65, 1 - (lvl - 1) * 0.025)
	local upgradeCost = math.floor(def.UpgradeBaseCost * (1.45 ^ (lvl - 1)) + 0.5)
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

-- Index Milestone Luck Bonus: Every 5 discovered heroes grants +5% Luck!
function Units.GetIndexLuckBonusPercent(discoveredUnits: { [string]: boolean }?): (number, number, number)
	local count = 0
	if discoveredUnits then
		for _, u in ipairs(Units.List) do
			if discoveredUnits[u.Id] then
				count += 1
			end
		end
	end
	local milestones = math.floor(count / 5)
	local bonusPct = milestones * 5
	local nextTarget = math.min(#Units.List, (milestones + 1) * 5)
	return count, bonusPct, nextTarget
end

-- Exact "1 in X" RNG roll (walked rarest -> most common so every hero from Uncommon..Divine
-- gets its literal `luck / OneIn` probability, with remaining probability distributed across Common!).
local gachaRng = Random.new()

local nonCommonDesc: { UnitDef } = {}
local commonPool: { UnitDef } = {}
local commonWeightTotal = 0

for i = #Units.List, 1, -1 do
	local u = Units.List[i]
	if u.Rarity == "Common" then
		table.insert(commonPool, u)
		commonWeightTotal += (1 / math.max(1, u.OneIn))
	else
		table.insert(nonCommonDesc, u)
	end
end

function Units.RollGacha(luckMult: number?): UnitDef
	local luck = math.max(1, luckMult or 1)
	local r = gachaRng:NextNumber() -- 53-bit float precision (exact even for 1 in 35,000,000!)

	-- Walk rarest (Divine 1 in 35M) -> Uncommon (1 in 20): exact probability = luck / u.OneIn
	local acc = 0
	for _, u in ipairs(nonCommonDesc) do
		acc += luck / math.max(1, u.OneIn)
		if r < acc then
			return u
		end
		if acc >= 1 then
			return u
		end
	end

	-- Remaining probability falls into Common heroes weighted by 1 / OneIn
	local cRoll = gachaRng:NextNumber() * commonWeightTotal
	local cAcc = 0
	for _, u in ipairs(commonPool) do
		cAcc += (1 / math.max(1, u.OneIn))
		if cRoll <= cAcc then
			return u
		end
	end
	return commonPool[1] or Units.List[1]
end

-- Rolls both a hero and a random starting Level (1..5+, nudged upward by Luck!)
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
