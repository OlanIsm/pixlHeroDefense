--!strict
-- Shared/LeaderKit/Cart5.luau
-- Cart 5 (Celestial Cart) Custom Museum-Grade Animated Leaders:
--   • Steam King (Brass-Copper Steampunk Emperor, Gear Halo, Spinning Gear Scepter & Giant Brass Gear Circle!)
--   • Necromancer King (Horned Dread Skull King, Blue-Violet Soulfire Halo, Twin-Prong Reaper Trident & Spectral Ghosts!)
--   • Shadow Queen (Gorgeous Obsidian-Amethyst Eclipse Queen, Floating Black-Hole Crown, Void Staff & Shadow Wings!)
--   • Necromancer Queen (Gorgeous Horned Raven-Feather Witch Queen, Violet Rune Halo, Skull-Crystal Staff & Ghosts!)
--   • Archon Demigod (0.5% Ultimate Celestial Seraph Emperor, Radiant Starburst Scepter, Giant Golden Seraph Wings & Divine Halo!)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeroKit = require(Shared:WaitForChild("HeroKit"))
local Parts = require(script.Parent:WaitForChild("Parts"))

local Rig = HeroKit.Rig
local Cart5 = {}

-- ============================================================
-- 21. STEAM KING (Cart 5 #1) — Matches steamKing.png 1:1!
-- ============================================================
function Cart5.BuildSteamKing(): Model
	local C_BRASS     = Color3.fromRGB(204, 152, 56)   -- Polished steampunk brass plate
	local C_COPPER    = Color3.fromRGB(148, 92, 42)    -- Deep burnished copper pipes
	local C_BURGUNDY  = Color3.fromRGB(122, 28, 42)    -- Royal burgundy velvet cape
	local C_DARK      = Color3.fromRGB(58, 38, 26)
	local C_STEAM_GLW = Color3.fromRGB(255, 204, 62)   -- Glowing boiler-core amber Neon
	local C_STEAM_HI  = Color3.fromRGB(255, 242, 148)

	local ctx = Rig.CreateContext("Leader_SteamKing", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 1.16,
		DepthScale = 1.12,
		ArmX = 7.45,
		LegX = 2.45,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_DARK
	ctx.LeftArm.Color = C_DARK
	ctx.RightLeg.Color = C_DARK
	ctx.LeftLeg.Color = C_DARK

	Parts.AddRobloxianHead(ctx, {
		Mode = "BeardKing",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_STEAM_HI,
		EyeGlow = true,
		BeardColor = C_COPPER,
		BrowColor = C_DARK,
	})

	-- Steampunk Brass Crown + Floating Rotating Brass Gear Halo!
	Parts.AddRoyalCrown(ctx, 20.65, C_BRASS, C_COPPER, C_STEAM_HI, false, false)
	for h = 1, 10 do
		local ang = (h - 1) * (math.pi * 2 / 10)
		local hCF = CFrame.new(math.cos(ang) * 3.1, 24.8, math.sin(ang) * 3.1) * CFrame.Angles(0, -ang, 0)
		ctx:Block(ctx.Head, "SteamHalo_" .. h, Vector3.new(0.65, 0.42, 1.65), hCF, C_BRASS)
		ctx:Block(ctx.Head, "SteamTooth_" .. h, Vector3.new(0.55, 0.42, 0.55), CFrame.new(math.cos(ang) * 3.7, 24.8, math.sin(ang) * 3.7) * CFrame.Angles(0, -ang, 0), C_STEAM_GLW)
	end

	Parts.AddKingArmor(ctx, C_BRASS, C_COPPER, C_DARK, C_STEAM_HI, C_STEAM_GLW, C_BURGUNDY, "Sun")
	Parts.AddArmArmor(ctx, C_BRASS, C_COPPER, C_STEAM_HI, C_STEAM_GLW, C_BRASS, "Royal")

	-- Right Hand: Giant Brass Gear Scepter Staff with Glowing Boiler Core!
	local stGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, stGrip, C_BRASS, C_COPPER, C_STEAM_GLW, C_STEAM_HI, "SolarSun")

	Parts.AddRoyalCape(ctx, C_BURGUNDY, Color3.fromRGB(78, 16, 28), C_BRASS, C_STEAM_GLW, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Gear",
		OuterRadius = 8.8,
		InnerRadius = 5.4,
		FrameCol = C_COPPER,
		TrimCol = C_BRASS,
		GlowCol = C_STEAM_GLW,
		CoreCol = C_STEAM_HI,
	})
	Parts.AddArticulatedWings(ctx, C_COPPER, C_BRASS, C_STEAM_GLW, C_BRASS, true, 0.98)
	Parts.AddOrbitingCrystals(ctx, C_STEAM_HI, C_STEAM_GLW, Color3.fromRGB(224, 232, 242), 9.6, "Cloud")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(5), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-14), math.rad(16)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "SteamKing")
	return model
end

-- ============================================================
-- 22. NECROMANCER KING (Cart 5 #2) — Matches necromancerKing.png 1:1!
-- ============================================================
function Cart5.BuildNecromancerKing(): Model
	local C_IRON      = Color3.fromRGB(48, 48, 62)     -- Dark dread gunmetal plate
	local C_DARK      = Color3.fromRGB(22, 20, 32)     -- Shadow abyss under-suit
	local C_GOLD      = Color3.fromRGB(204, 166, 68)   -- Tarnished death-gold trim
	local C_SOUL_BLUE = Color3.fromRGB(108, 162, 255)  -- Blazing blue-indigo soulfire Neon
	local C_SOUL_PURP = Color3.fromRGB(168, 96, 255)   -- Spectral violet flame
	local C_SOUL_HI   = Color3.fromRGB(208, 232, 255)

	local ctx = Rig.CreateContext("Leader_NecromancerKing", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 1.16,
		DepthScale = 1.12,
		ArmX = 7.45,
		LegX = 2.45,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_DARK
	ctx.LeftArm.Color = C_DARK
	ctx.RightLeg.Color = C_DARK
	ctx.LeftLeg.Color = C_DARK

	Parts.AddRobloxianHead(ctx, {
		Mode = "King",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_SOUL_HI,
		EyeGlow = true,
		BrowColor = C_DARK,
	})
	-- Horned Open-Faced Dread Helm + Skull Crown + Floating Blue Soulfire Halo!
	ctx:Block(ctx.Head, "NecroHelmBack", Vector3.new(5.1, 4.7, 2.3), CFrame.new(0, 18.5, 1.4), C_IRON)
	ctx:Block(ctx.Head, "NecroHelmBrow", Vector3.new(5.3, 0.85, 5.0), CFrame.new(0, 19.9, 0.1), C_IRON)
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_IRON, C_SOUL_BLUE, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(ctx.Head, "NecroCheek_" .. s, Vector3.new(0.8, 3.0, 2.4), CFrame.new(s * 2.4, 17.9, -0.6), C_IRON)
		ctx:PointedSpike(ctx.Head, "NecroHorn_" .. s, 1.35, 5.0, 1.35, CFrame.new(s * 2.85, 21.8, 0.25) * CFrame.Angles(math.rad(-14), 0, s * math.rad(-28)), Color3.fromRGB(98, 76, 62))
	end
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "NecroHalo_" .. h, Vector3.new(0.45, 0.36, 1.75), CFrame.new(math.cos(ang) * 3.1, 25.0, math.sin(ang) * 3.1) * CFrame.Angles(0, -ang, 0), h % 2 == 0 and C_SOUL_BLUE or C_SOUL_PURP, true, false)
	end

	Parts.AddKingArmor(ctx, C_IRON, Color3.fromRGB(64, 62, 82), C_DARK, C_GOLD, C_SOUL_BLUE, Color3.fromRGB(58, 42, 68), "Skull")
	Parts.AddArmArmor(ctx, C_IRON, C_DARK, C_GOLD, C_SOUL_BLUE, C_IRON, "Spiked")

	-- Right Hand: Twin-Pronged Blue-Soulfire Reaper Trident!
	local trGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddTrident(ctx, ctx.RightArm, trGrip, C_IRON, C_GOLD, C_SOUL_BLUE)

	-- Left Hand: Swirling Blue-Violet Soulfire Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.2, -1.8), C_SOUL_HI, C_SOUL_BLUE)

	Parts.AddRoyalCape(ctx, C_DARK, Color3.fromRGB(48, 34, 62), C_GOLD, C_SOUL_BLUE, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Necro",
		OuterRadius = 8.6,
		InnerRadius = 5.4,
		FrameCol = C_IRON,
		TrimCol = C_GOLD,
		GlowCol = C_SOUL_BLUE,
		CoreCol = C_SOUL_PURP,
	})
	Parts.AddArticulatedWings(ctx, C_DARK, C_GOLD, C_SOUL_BLUE, C_SOUL_PURP, true, 1.04)
	Parts.AddOrbitingCrystals(ctx, C_SOUL_HI, C_SOUL_BLUE, C_GOLD, 9.8, "Ghost")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-6), 0),
		Neck = CFrame.Angles(math.rad(2), math.rad(6), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-14), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-8), math.rad(-6)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(8), math.rad(6)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "NecromancerKing")
	return model
end

-- ============================================================
-- 23. SHADOW QUEEN (Cart 5 #3) — Matches shadowQueen.png 1:1!
-- ============================================================
function Cart5.BuildShadowQueen(): Model
	local C_OBSIDIAN  = Color3.fromRGB(36, 30, 52)     -- Sculpted obsidian shadow-armor gown
	local C_SLATE_PUR = Color3.fromRGB(72, 58, 102)    -- Embossed dark violet filigree
	local C_DARK      = Color3.fromRGB(18, 14, 28)     -- Singularity black
	local C_SILVER_DK = Color3.fromRGB(128, 114, 162)  -- Moonlight obsidian trim
	local C_VOID_PURP = Color3.fromRGB(196, 86, 255)   -- Glowing eclipse amethyst Neon
	local C_VOID_HI   = Color3.fromRGB(242, 186, 255)
	local C_HAIR      = Color3.fromRGB(22, 18, 34)     -- Glossy raven-black wavy hair

	local ctx = Rig.CreateContext("Leader_ShadowQueen", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 0.96,
		DepthScale = 0.96,
		ArmX = 6.35,
		LegX = 2.05,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_DARK
	ctx.LeftArm.Color = C_DARK
	ctx.RightLeg.Color = C_DARK
	ctx.LeftLeg.Color = C_DARK

	-- Gorgeous Confident Dark Queen Face (luminous amethyst eyes, winged lashes, glossy smile, flowing raven hair!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Queen",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_VOID_PURP,
		EyeGlow = true,
		LipColor = Color3.fromRGB(152, 46, 158),
		HairColor = C_HAIR,
		HairAccent = Color3.fromRGB(64, 34, 98),
		HasEarrings = true,
		EarringColor = C_VOID_PURP,
	})

	-- Tall Obsidian-Amethyst Crown + Floating Miniature Black-Hole Eclipse right above Crown!
	Parts.AddRoyalCrown(ctx, 20.65, C_SILVER_DK, C_OBSIDIAN, C_VOID_PURP, false, true)
	local eclipseBall = Instance.new("Part")
	eclipseBall.Name = "CrownBlackHole"
	eclipseBall.Shape = Enum.PartType.Ball
	eclipseBall.Size = Vector3.new(2.3, 2.3, 2.3)
	eclipseBall.CFrame = CFrame.new(0, 25.4, 0)
	Rig.StylePart(eclipseBall, C_DARK, false, false, ctx.ActiveMV)
	eclipseBall.Parent = ctx.Model
	ctx:Register(ctx.Head, eclipseBall)
	ctx:Cylinder(ctx.Head, "CrownEclipseRing", 0.22, 4.8, 4.8, CFrame.new(0, 25.4, 0) * CFrame.Angles(math.rad(14), 0, math.rad(78)), C_VOID_PURP, true, false)

	Parts.AddQueenBody(ctx, C_OBSIDIAN, C_SLATE_PUR, C_DARK, C_SILVER_DK, C_VOID_PURP, Parts.SKIN_YELLOW)
	Parts.AddQueenBoots(ctx, C_OBSIDIAN, C_SLATE_PUR, C_SILVER_DK, C_DARK)
	Parts.AddArmArmor(ctx, C_OBSIDIAN, C_SLATE_PUR, C_SILVER_DK, C_VOID_PURP, C_DARK, "Spiked")

	-- Right Hand: Void Singularity Crescent Staff!
	local stGrip = CFrame.new(ctx.ArmX, 8.6, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, stGrip, C_OBSIDIAN, C_SILVER_DK, C_VOID_PURP, C_DARK, "CrescentMoon")

	-- Left Hand: Blazing Violet Shadow Flame Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.4, -1.6), C_VOID_HI, C_VOID_PURP)

	Parts.AddRoyalCape(ctx, C_DARK, C_OBSIDIAN, C_SILVER_DK, C_VOID_PURP, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Cosmic",
		OuterRadius = 8.6,
		InnerRadius = 5.4,
		FrameCol = C_DARK,
		TrimCol = C_SILVER_DK,
		GlowCol = C_VOID_PURP,
		CoreCol = C_VOID_HI,
	})
	Parts.AddArticulatedWings(ctx, C_DARK, C_SILVER_DK, C_VOID_PURP, C_OBSIDIAN, true, 1.04)
	Parts.AddOrbitingCrystals(ctx, C_VOID_PURP, C_VOID_HI, C_DARK, 9.8, "Planet")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-4), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(4), 0),
		RightShoulder = CFrame.Angles(math.rad(14), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-12), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-3)),
		LeftHip = CFrame.Angles(math.rad(2), math.rad(5), math.rad(3)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "ShadowQueen")
	return model
end

-- ============================================================
-- 24. NECROMANCER QUEEN (Cart 5 #4 — 1% CHASE!) — Matches necromancerQueen.png 1:1!
-- ============================================================
function Cart5.BuildNecromancerQueen(): Model
	local C_ROYAL_PUR = Color3.fromRGB(108, 46, 134)   -- Royal necromantic plum-violet corset
	local C_CHARCOAL  = Color3.fromRGB(46, 40, 58)     -- Dark gothic steel plates
	local C_DARK      = Color3.fromRGB(24, 18, 34)     -- Raven feather black
	local C_SILVER    = Color3.fromRGB(178, 166, 204)  -- Silver gothic trim & skull buckle
	local C_MAG_GLOW  = Color3.fromRGB(216, 86, 255)   -- Blazing magenta-violet flame Neon
	local C_MAG_HI    = Color3.fromRGB(250, 198, 255)
	local C_HAIR      = Color3.fromRGB(28, 20, 42)     -- Lush dark raven flowing hair

	local ctx = Rig.CreateContext("Leader_NecromancerQueen", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 0.96,
		DepthScale = 0.96,
		ArmX = 6.35,
		LegX = 2.05,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_DARK
	ctx.LeftArm.Color = C_DARK
	ctx.RightLeg.Color = C_DARK
	ctx.LeftLeg.Color = C_DARK

	-- Gorgeous Enchantress Queen Face (glowing magenta-violet eyes, winged lashes, radiant smile, purple earrings!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Queen",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_MAG_GLOW,
		EyeGlow = true,
		LipColor = Color3.fromRGB(186, 48, 152),
		HairColor = C_HAIR,
		HairAccent = Color3.fromRGB(84, 38, 118),
		HasEarrings = true,
		EarringColor = C_MAG_GLOW,
	})

	-- Horned Gothic Amethyst Crown + Floating Violet Arcane Rune Ring Halo!
	Parts.AddRoyalCrown(ctx, 20.65, C_SILVER, C_CHARCOAL, C_MAG_GLOW, false, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(ctx.Head, "NecroQHorn_" .. s, 1.15, 4.4, 1.05, CFrame.new(s * 2.55, 22.0, 0.15) * CFrame.Angles(math.rad(-10), 0, s * math.rad(-22)), C_DARK)
	end
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "NecroQHalo_" .. h, Vector3.new(0.36, 0.28, 1.95), CFrame.new(math.cos(ang) * 3.8, 24.4, math.sin(ang) * 3.8) * CFrame.Angles(0, -ang, 0), C_MAG_GLOW, true, false)
	end

	-- Corseted Royal-Plum Gown + Skull Waist Buckle + Gothic Boots!
	Parts.AddQueenBody(ctx, C_ROYAL_PUR, Color3.fromRGB(136, 68, 168), C_DARK, C_SILVER, C_MAG_GLOW, Parts.SKIN_YELLOW)
	Parts.AddSkullMedallion(ctx, ctx.Torso, "NecroQBeltSkull", CFrame.new(0, 9.05, -2.72), 0.78, C_SILVER, C_MAG_GLOW)
	Parts.AddQueenBoots(ctx, C_CHARCOAL, C_ROYAL_PUR, C_SILVER, C_DARK)
	-- Raven-Feathered Winged Pauldrons!
	Parts.AddArmArmor(ctx, C_CHARCOAL, C_DARK, C_SILVER, C_MAG_GLOW, Parts.SKIN_YELLOW, "Winged")

	-- Left Hand: Twisted Skull-and-Crystal Necromantic Staff!
	local stGrip = CFrame.new(-ctx.ArmX, 8.6, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(8))
	Parts.AddMagicStaff(ctx, ctx.LeftArm, stGrip, C_CHARCOAL, C_SILVER, C_MAG_GLOW, C_MAG_HI, "SkullOrb")

	-- Right Hand: Blazing Magenta-Violet Necro Flame!
	Parts.AddHandOrb(ctx, ctx.RightArm, Vector3.new(ctx.ArmX, 6.4, -1.6), C_MAG_HI, C_MAG_GLOW)

	Parts.AddRoyalCape(ctx, C_ROYAL_PUR, C_DARK, C_SILVER, C_MAG_GLOW, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Necro",
		OuterRadius = 8.8,
		InnerRadius = 5.5,
		FrameCol = C_CHARCOAL,
		TrimCol = C_SILVER,
		GlowCol = C_MAG_GLOW,
		CoreCol = C_MAG_HI,
	})
	Parts.AddArticulatedWings(ctx, C_DARK, C_SILVER, C_MAG_GLOW, C_ROYAL_PUR, true, 1.08)
	Parts.AddOrbitingCrystals(ctx, C_MAG_HI, C_MAG_GLOW, C_DARK, 9.8, "Ghost")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(4), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(-4), 0),
		RightShoulder = CFrame.Angles(math.rad(46), math.rad(12), math.rad(-18)),
		LeftShoulder = CFrame.Angles(math.rad(16), math.rad(-6), math.rad(12)),
		RightHip = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-3)),
		LeftHip = CFrame.Angles(math.rad(2), math.rad(5), math.rad(3)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "NecromancerQueen")
	return model
end

-- ============================================================
-- 25. ARCHON DEMIGOD (Cart 5 #5 — 0.5% ULTIMATE FINAL CHASE!!) — Matches archonDemigod.png 1:1!
-- ============================================================
function Cart5.BuildArchonDemigod(): Model
	local C_WHITE     = Color3.fromRGB(250, 248, 244)  -- Pure divine alabaster armor
	local C_GOLD      = Color3.fromRGB(248, 198, 48)   -- Radiant divine gold
	local C_GOLD_HI   = Color3.fromRGB(255, 242, 134)  -- Blinding seraphic gold Neon
	local C_DIVINE_HI = Color3.fromRGB(255, 254, 224)  -- Pure celestial starlight core
	local C_CRIMSON   = Color3.fromRGB(168, 24, 32)    -- Imperial crimson sun-star cape
	local C_DARK      = Color3.fromRGB(72, 46, 26)

	local ctx = Rig.CreateContext("Leader_ArchonDemigod", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 1.18,
		DepthScale = 1.14,
		ArmX = 7.55,
		LegX = 2.48,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_WHITE
	ctx.LeftArm.Color = C_WHITE
	ctx.RightLeg.Color = C_WHITE
	ctx.LeftLeg.Color = C_WHITE

	-- Serene Divine Robloxian Head + White-Gold Open-Faced Seraphic Helm + Imperial Crown + Radiant Sun Halo!
	Parts.AddRobloxianHead(ctx, {
		Mode = "King",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_DIVINE_HI,
		EyeGlow = true,
		BrowColor = Color3.fromRGB(186, 132, 24),
	})
	ctx:Block(ctx.Head, "ArchonHelmBack", Vector3.new(5.1, 4.7, 2.3), CFrame.new(0, 18.5, 1.4), C_WHITE)
	ctx:Block(ctx.Head, "ArchonHelmBrow", Vector3.new(5.3, 0.85, 5.0), CFrame.new(0, 19.9, 0.1), C_GOLD)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(ctx.Head, "ArchonCheek_" .. s, Vector3.new(0.8, 3.0, 2.4), CFrame.new(s * 2.4, 17.9, -0.6), C_WHITE)
		ctx:Block(ctx.Head, "ArchonCheekGold_" .. s, Vector3.new(0.24, 2.9, 2.5), CFrame.new(s * 1.98, 17.9, -0.65), C_GOLD)
	end
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_GOLD_HI, C_DIVINE_HI, false, true)
	-- Majestic Sun-Spired Golden Archon Halo right behind his crown!
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "ArchonHalo_" .. h, Vector3.new(0.45, 0.36, 1.85), CFrame.new(math.cos(ang) * 3.3, 25.4, math.sin(ang) * 3.3) * CFrame.Angles(0, -ang, 0), C_GOLD_HI, true, false)
	end

	Parts.AddKingArmor(ctx, C_WHITE, C_GOLD, C_DARK, C_GOLD, C_GOLD_HI, C_CRIMSON, "Sun")
	Parts.AddArmArmor(ctx, C_WHITE, C_GOLD_HI, C_GOLD, C_DIVINE_HI, C_GOLD, "Winged")

	-- Right Hand: Colossal Multi-Ray Golden Starburst Archon Scepter with Twin Halos!
	local stGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, stGrip, C_GOLD, C_GOLD_HI, C_GOLD_HI, C_DIVINE_HI, "SolarSun")
	ctx:Cylinder(ctx.RightArm, "StaffMiniHalo1", 0.24, 4.6, 4.6, stGrip * CFrame.new(0, 12.6, 0) * CFrame.Angles(math.rad(14), 0, math.rad(82)), C_GOLD_HI, true, false)
	ctx:Cylinder(ctx.RightArm, "StaffMiniHalo2", 0.24, 3.8, 3.8, stGrip * CFrame.new(0, 20.2, 0) * CFrame.Angles(math.rad(-10), 0, math.rad(85)), C_DIVINE_HI, true, false)

	-- Left Hand: Levitating Pure Divine Golden Radiance Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.2, -1.8), C_DIVINE_HI, C_GOLD_HI)

	-- Moving Back Ornaments: Imperial Crimson-Gold Sun Cape + COLOSSAL Counter-Rotating Divine Golden Magic Circle + MASSIVE Golden Seraphic Angel Wings + Orbiting Divine Stars!
	Parts.AddRoyalCape(ctx, C_CRIMSON, Color3.fromRGB(118, 16, 22), C_GOLD, C_GOLD_HI, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 9.4,
		InnerRadius = 5.8,
		FrameCol = C_GOLD,
		TrimCol = C_WHITE,
		GlowCol = C_GOLD_HI,
		CoreCol = C_DIVINE_HI,
	})
	Parts.AddArticulatedWings(ctx, C_GOLD, C_GOLD_HI, C_GOLD_HI, C_DIVINE_HI, true, 1.24)
	Parts.AddOrbitingCrystals(ctx, C_DIVINE_HI, C_GOLD_HI, C_GOLD, 10.4, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(5), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-14), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-8), math.rad(-6)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(8), math.rad(6)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "ArchonDemigod")
	return model
end

return Cart5
