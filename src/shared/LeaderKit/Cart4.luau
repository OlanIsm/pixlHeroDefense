--!strict
-- Shared/LeaderKit/Cart4.luau
-- Cart 4 (Eclipse Cart) Custom Museum-Grade Animated Leaders:
--   • Tectonic Imperator Atlas (Granite-Amber Earth Emperor, Massive Tectonic Warhammer, Floating Stone Halo!)
--   • Blood Lord (Crimson Vampire King, Bat-Winged Crown + Blood Halo, Winged Ruby Staff & Bat Wings!)
--   • Zephyr Rex (Sky-Silver Wind King, Winged Gold Crown, Sky-Crystal Staff, Wind Wings & Orbiting Clouds!)
--   • Aurora Freya (Gorgeous Iridescent Northern-Lights Queen, Prismatic Crown + Halo, Star Staff & Aurora Wings!)
--   • Time King (Bronze-Navy Chronomancer King, Floating Clock Halo, Rotating Giant Clockwork Gears, Hourglass & Chrono Sword!)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeroKit = require(Shared:WaitForChild("HeroKit"))
local Parts = require(script.Parent:WaitForChild("Parts"))

local Rig = HeroKit.Rig
local Cart4 = {}

-- ============================================================
-- 16. TECTONIC IMPERATOR ATLAS (Cart 4 #1) — Matches tectonicImperatorAtlas.png 1:1!
-- ============================================================
function Cart4.BuildTectonicImperatorAtlas(): Model
	local C_GRANITE   = Color3.fromRGB(112, 102, 92)   -- Cracked tectonic granite plate
	local C_STONE_DK  = Color3.fromRGB(64, 56, 48)     -- Deep earth slate
	local C_GOLD      = Color3.fromRGB(224, 172, 54)   -- Ancient gilded bronze trim
	local C_AMBER     = Color3.fromRGB(255, 182, 38)   -- Glowing seismic amber Neon
	local C_AMBER_HI  = Color3.fromRGB(255, 236, 128)
	local C_CAPE      = Color3.fromRGB(122, 82, 42)    -- Weathered earth-brown cape

	local ctx = Rig.CreateContext("Leader_TectonicAtlas", C_STONE_DK, {
		ApplyScale025 = true,
		WidthScale = 1.22,
		DepthScale = 1.16,
		ArmX = 7.7,
		LegX = 2.55,
	})
	ctx.Torso.Color = C_STONE_DK
	ctx.RightArm.Color = C_STONE_DK
	ctx.LeftArm.Color = C_STONE_DK
	ctx.RightLeg.Color = C_STONE_DK
	ctx.LeftLeg.Color = C_STONE_DK

	Parts.AddRobloxianHead(ctx, {
		Mode = "BeardKing",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_AMBER_HI,
		EyeGlow = true,
		BeardColor = Color3.fromRGB(138, 126, 114),
		BrowColor = Color3.fromRGB(98, 86, 76),
	})

	-- Granite-Gold Tectonic Crown + Floating Stone Halo & Central Amber Crystal!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_GRANITE, C_AMBER, false, false)
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "AtlasHalo_" .. h, Vector3.new(0.65, 0.55, 1.65), CFrame.new(math.cos(ang) * 3.1, 24.6, math.sin(ang) * 3.1) * CFrame.Angles(0, -ang, 0), C_GRANITE)
	end
	Parts.AddDiamondGem(ctx, ctx.Head, "AtlasHaloGem", CFrame.new(0, 25.4, 0), 1.35, 1.15, C_GOLD, C_AMBER_HI)

	Parts.AddKingArmor(ctx, C_GRANITE, Color3.fromRGB(134, 120, 106), C_STONE_DK, C_GOLD, C_AMBER, C_CAPE, "Gem")
	Parts.AddArmArmor(ctx, C_GRANITE, C_AMBER, C_GOLD, C_AMBER_HI, Parts.SKIN_YELLOW, "Crystal")

	-- Left Hand: Massive Cracked-Amber Tectonic Warhammer!
	local hmGrip = CFrame.new(-ctx.ArmX, 8.2, -1.6) * CFrame.Angles(math.rad(-44), math.rad(-12), math.rad(-10))
	Parts.AddWarhammer(ctx, ctx.LeftArm, hmGrip, Color3.fromRGB(96, 62, 34), C_GRANITE, C_GOLD, C_AMBER_HI)

	Parts.AddRoyalCape(ctx, C_CAPE, C_STONE_DK, C_GOLD, C_AMBER, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 8.6,
		InnerRadius = 5.4,
		FrameCol = C_GRANITE,
		TrimCol = C_GOLD,
		GlowCol = C_AMBER,
		CoreCol = C_AMBER_HI,
	})
	Parts.AddArticulatedWings(ctx, C_STONE_DK, C_GOLD, C_AMBER, C_GRANITE, true, 0.96)
	Parts.AddOrbitingCrystals(ctx, C_AMBER_HI, C_AMBER, C_GRANITE, 9.8, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(6), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(-6), 0),
		RightShoulder = CFrame.Angles(math.rad(18), math.rad(10), math.rad(-14)),
		LeftShoulder = CFrame.Angles(math.rad(36), math.rad(-10), math.rad(14)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-8), math.rad(-6)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(8), math.rad(6)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "TectonicImperatorAtlas")
	return model
end

-- ============================================================
-- 17. BLOOD LORD (Cart 4 #2) — Matches bloodLord.png 1:1!
-- ============================================================
function Cart4.BuildBloodLord(): Model
	local C_CRIMSON   = Color3.fromRGB(142, 22, 32)    -- Vampire royal crimson plate
	local C_DARK      = Color3.fromRGB(28, 16, 22)     -- Obsidian shadow steel
	local C_GOLD      = Color3.fromRGB(218, 166, 52)   -- Dark antique gold filigree
	local C_BLOOD_GLW = Color3.fromRGB(255, 38, 62)    -- Blazing crimson ruby Neon
	local C_RUBY_HI   = Color3.fromRGB(255, 138, 148)

	local ctx = Rig.CreateContext("Leader_BloodLord", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 1.15,
		DepthScale = 1.10,
		ArmX = 7.4,
		LegX = 2.4,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_DARK
	ctx.LeftArm.Color = C_DARK
	ctx.RightLeg.Color = C_DARK
	ctx.LeftLeg.Color = C_DARK

	Parts.AddRobloxianHead(ctx, {
		Mode = "BeardKing",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_BLOOD_GLW,
		EyeGlow = true,
		BeardColor = Color3.fromRGB(32, 18, 22),
		BrowColor = Color3.fromRGB(24, 14, 18),
	})

	-- Bat-Winged Crimson Crown + Floating Glowing Blood Halo!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_CRIMSON, C_BLOOD_GLW, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(ctx.Head, "BatCrownWing_" .. s, 1.35, 3.8, 0.52, CFrame.new(s * 3.1, 22.0, 0.2) * CFrame.Angles(0, 0, s * math.rad(-44)), C_CRIMSON)
	end
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "BloodHalo_" .. h, Vector3.new(0.42, 0.32, 1.75), CFrame.new(math.cos(ang) * 3.2, 25.0, math.sin(ang) * 3.2) * CFrame.Angles(0, -ang, 0), C_BLOOD_GLW, true, false)
	end

	Parts.AddKingArmor(ctx, C_CRIMSON, Color3.fromRGB(98, 16, 26), C_DARK, C_GOLD, C_BLOOD_GLW, C_CRIMSON, "Skull")
	Parts.AddArmArmor(ctx, C_CRIMSON, C_DARK, C_GOLD, C_BLOOD_GLW, C_DARK, "Spiked")

	-- Right Hand: Winged Crimson Ruby Blood Scepter!
	local stGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, stGrip, C_CRIMSON, C_GOLD, C_BLOOD_GLW, C_RUBY_HI, "IceCrystal")

	-- Left Hand: Swirling Blood Magic Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.2, -1.8), C_RUBY_HI, C_BLOOD_GLW)

	Parts.AddRoyalCape(ctx, C_CRIMSON, C_DARK, C_GOLD, C_BLOOD_GLW, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Necro",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_DARK,
		TrimCol = C_GOLD,
		GlowCol = C_BLOOD_GLW,
		CoreCol = C_RUBY_HI,
	})
	Parts.AddArticulatedWings(ctx, C_DARK, C_GOLD, C_CRIMSON, C_BLOOD_GLW, true, 1.08)
	Parts.AddOrbitingCrystals(ctx, C_BLOOD_GLW, C_RUBY_HI, C_DARK, 9.6, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(5), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-14), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "BloodLord")
	return model
end

-- ============================================================
-- 18. ZEPHYR REX (Cart 4 #3) — Matches zephyrRex.png 1:1!
-- ============================================================
function Cart4.BuildZephyrRex(): Model
	local C_SILVER    = Color3.fromRGB(224, 236, 248)  -- Polished wind-silver armor
	local C_SKY_BLUE  = Color3.fromRGB(118, 198, 242)  -- Airy sky-blue plates
	local C_GOLD      = Color3.fromRGB(242, 194, 58)   -- Bright sky-gold trim
	local C_BLOND     = Color3.fromRGB(246, 206, 82)   -- Flowing golden wind beard & hair
	local C_WIND_GLOW = Color3.fromRGB(118, 242, 255)  -- Luminous gale cyan Neon
	local C_WHITE     = Color3.fromRGB(246, 252, 255)

	local ctx = Rig.CreateContext("Leader_ZephyrRex", Color3.fromRGB(82, 122, 158), {
		ApplyScale025 = true,
		WidthScale = 1.12,
		DepthScale = 1.08,
		ArmX = 7.25,
		LegX = 2.35,
	})
	ctx.Torso.Color = C_SKY_BLUE
	ctx.RightArm.Color = C_SKY_BLUE
	ctx.LeftArm.Color = C_SKY_BLUE
	ctx.RightLeg.Color = C_SKY_BLUE
	ctx.LeftLeg.Color = C_SKY_BLUE

	Parts.AddRobloxianHead(ctx, {
		Mode = "BeardKing",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_WIND_GLOW,
		EyeGlow = true,
		BeardColor = C_BLOND,
		BrowColor = Color3.fromRGB(186, 134, 28),
	})

	-- Winged Golden Sky Crown!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_GOLD, C_WIND_GLOW, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(ctx.Head, "ZephCrownWing_" .. s, 1.15, 4.0, 0.48, CFrame.new(s * 2.8, 22.0, 0.2) * CFrame.Angles(0, 0, s * math.rad(-34)), C_WHITE)
	end

	Parts.AddKingArmor(ctx, C_SILVER, C_SKY_BLUE, Color3.fromRGB(64, 102, 142), C_GOLD, C_WIND_GLOW, C_SKY_BLUE, "Gem")
	Parts.AddArmArmor(ctx, C_SILVER, C_WHITE, C_GOLD, C_WIND_GLOW, Parts.SKIN_YELLOW, "Winged")

	-- Right Hand: Winged Sky-Crystal Gale Staff!
	local stGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, stGrip, C_SKY_BLUE, C_GOLD, C_WIND_GLOW, C_WHITE, "IceCrystal")

	-- Left Hand: Swirling Cyclone Wind Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.4, -1.6), C_WHITE, C_WIND_GLOW)

	Parts.AddRoyalCape(ctx, C_SKY_BLUE, Color3.fromRGB(72, 138, 198), C_WHITE, C_WIND_GLOW, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_SILVER,
		TrimCol = C_GOLD,
		GlowCol = C_WIND_GLOW,
		CoreCol = C_WHITE,
	})
	Parts.AddArticulatedWings(ctx, C_SILVER, C_GOLD, C_WHITE, C_WIND_GLOW, false, 1.10)
	Parts.AddOrbitingCrystals(ctx, C_WIND_GLOW, C_WHITE, C_WHITE, 9.6, "Cloud")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(5), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(44), math.rad(-12), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "ZephyrRex")
	return model
end

-- ============================================================
-- 19. AURORA FREYA (Cart 4 #4 — 1% CHASE!) — Matches AuroraFreya.png 1:1!
-- ============================================================
function Cart4.BuildAuroraFreya(): Model
	local C_LAVENDER  = Color3.fromRGB(134, 98, 212)   -- Iridescent aurora violet gown
	local C_MINT      = Color3.fromRGB(118, 246, 224)  -- Shimmering northern-lights mint
	local C_PINK_AUR  = Color3.fromRGB(246, 134, 242)  -- Radiant pastel aurora pink Neon
	local C_INDIGO    = Color3.fromRGB(48, 42, 98)     -- Starry northern night inner cloak
	local C_GOLD      = Color3.fromRGB(246, 204, 88)   -- Delicate royal gold filigree
	local C_WHITE_HI  = Color3.fromRGB(244, 255, 252)
	local C_HAIR      = Color3.fromRGB(26, 24, 48)     -- Star-speckled glossy midnight hair

	local ctx = Rig.CreateContext("Leader_AuroraFreya", C_INDIGO, {
		ApplyScale025 = true,
		WidthScale = 0.96,
		DepthScale = 0.96,
		ArmX = 6.35,
		LegX = 2.05,
	})
	ctx.Torso.Color = C_INDIGO
	ctx.RightArm.Color = C_LAVENDER
	ctx.LeftArm.Color = C_LAVENDER
	ctx.RightLeg.Color = C_INDIGO
	ctx.LeftLeg.Color = C_INDIGO

	-- Gorgeous Northern-Lights Queen Face (luminous prismatic violet-cyan eyes, winged lashes, glossy smile, starry dark hair!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Queen",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_PINK_AUR,
		EyeGlow = true,
		LipColor = Color3.fromRGB(234, 98, 146),
		HairColor = C_HAIR,
		HairAccent = Color3.fromRGB(88, 66, 152),
		HasEarrings = true,
		EarringColor = C_MINT,
	})

	-- Tall Prismatic Aurora Crystal Crown + Floating Iridescent Mint-Pink Halo!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_MINT, C_PINK_AUR, true, true)
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "AuroraHalo_" .. h, Vector3.new(0.36, 0.28, 1.95), CFrame.new(math.cos(ang) * 3.8, 25.4, math.sin(ang) * 3.8) * CFrame.Angles(0, -ang, 0), h % 2 == 0 and C_MINT or C_PINK_AUR, true, false)
	end

	-- Shimmering Prismatic Aurora Gown + Iridescent Boots!
	Parts.AddQueenBody(ctx, C_LAVENDER, C_MINT, C_INDIGO, C_GOLD, C_PINK_AUR, Parts.SKIN_YELLOW)
	Parts.AddQueenBoots(ctx, C_LAVENDER, C_MINT, C_GOLD, C_INDIGO)
	Parts.AddArmArmor(ctx, C_LAVENDER, C_MINT, C_GOLD, C_PINK_AUR, Parts.SKIN_YELLOW, "Crystal")

	-- Left Hand: Prismatic Star-Crystal Aurora Scepter Staff!
	local stGrip = CFrame.new(-ctx.ArmX, 8.6, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(8))
	Parts.AddMagicStaff(ctx, ctx.LeftArm, stGrip, C_MINT, C_GOLD, C_PINK_AUR, C_WHITE_HI, "SolarSun")

	-- Right Hand: Swirling Northern-Lights Pastel Aurora Ribbon Orb!
	Parts.AddHandOrb(ctx, ctx.RightArm, Vector3.new(ctx.ArmX, 6.4, -1.6), C_MINT, C_PINK_AUR)

	-- Moving Back Ornaments: Iridescent Aurora Cape + Rotating Prismatic Snowflake Circle + Glowing Aurora Crystal Wings + Orbiting Prismatic Crystals!
	Parts.AddRoyalCape(ctx, C_INDIGO, C_LAVENDER, C_MINT, C_PINK_AUR, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Snowflake",
		OuterRadius = 8.6,
		InnerRadius = 5.4,
		FrameCol = C_LAVENDER,
		TrimCol = C_GOLD,
		GlowCol = C_MINT,
		CoreCol = C_PINK_AUR,
	})
	Parts.AddArticulatedWings(ctx, C_LAVENDER, C_GOLD, C_MINT, C_PINK_AUR, true, 1.04)
	Parts.AddOrbitingCrystals(ctx, C_MINT, C_PINK_AUR, C_GOLD, 9.6, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(4), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(-4), 0),
		RightShoulder = CFrame.Angles(math.rad(44), math.rad(12), math.rad(-18)),
		LeftShoulder = CFrame.Angles(math.rad(16), math.rad(-6), math.rad(12)),
		RightHip = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-3)),
		LeftHip = CFrame.Angles(math.rad(2), math.rad(5), math.rad(3)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "AuroraFreya")
	return model
end

-- ============================================================
-- 20. TIME KING (Cart 4 #5 — 0.5% ULTIMATE CHASE!) — Matches timeKing.png 1:1!
-- ============================================================
function Cart4.BuildTimeKing(): Model
	local C_BRONZE    = Color3.fromRGB(168, 118, 48)   -- Ornate brass-bronze chronomancer plate
	local C_GOLD      = Color3.fromRGB(246, 198, 62)   -- Glowing clockwork gold
	local C_NAVY      = Color3.fromRGB(28, 52, 96)     -- Royal midnight clock cape & inlays
	local C_DARK      = Color3.fromRGB(48, 36, 26)
	local C_CHRONO    = Color3.fromRGB(98, 244, 255)   -- Glowing chrono-cyan time Neon
	local C_SAND_GLW  = Color3.fromRGB(255, 232, 128)  -- Luminous sands-of-time gold

	local ctx = Rig.CreateContext("Leader_TimeKing", C_DARK, {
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
		EyeColor = C_CHRONO,
		EyeGlow = true,
		BeardColor = Color3.fromRGB(238, 240, 246),
		BrowColor = Color3.fromRGB(204, 208, 218),
	})

	-- Clockwork Brass Crown + Floating Roman-Numeral Golden Clock Halo + Clock Hands!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_BRONZE, C_CHRONO, false, false)
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "ClockHalo_" .. h, Vector3.new(0.45, 0.34, 1.95), CFrame.new(math.cos(ang) * 3.8, 25.0, math.sin(ang) * 3.8) * CFrame.Angles(0, -ang, 0), C_SAND_GLW, true, false)
	end
	-- Clock hands rising out of crown
	ctx:Block(ctx.Head, "ClockHand1", Vector3.new(0.32, 2.8, 0.32), CFrame.new(0.8, 24.4, 0) * CFrame.Angles(0, 0, math.rad(-32)), C_GOLD)
	ctx:Block(ctx.Head, "ClockHand2", Vector3.new(0.32, 2.0, 0.32), CFrame.new(-0.7, 24.0, 0) * CFrame.Angles(0, 0, math.rad(42)), C_GOLD)

	Parts.AddKingArmor(ctx, C_BRONZE, C_NAVY, C_DARK, C_GOLD, C_CHRONO, C_NAVY, "Sun")
	Parts.AddArmArmor(ctx, C_BRONZE, C_NAVY, C_GOLD, C_CHRONO, C_BRONZE, "Royal")

	-- Right Hand: Crackling Chrono-Lightning Greatsword!
	local swGrip = CFrame.new(ctx.ArmX, 8.2, -1.6) * CFrame.Angles(math.rad(-60), math.rad(10), math.rad(8))
	Parts.AddGreatsword(ctx, ctx.RightArm, swGrip, C_NAVY, C_GOLD, C_CHRONO, C_SAND_GLW)

	-- Left Hand: Golden Levitating Hourglass Scepter!
	local hgHub = Parts.CreateAnimatedHub(ctx, ctx.LeftArm, "FloatOrbHub", "FloatOrbMotor", Vector3.new(-ctx.ArmX, 8.4, -1.8))
	local hPos = CFrame.new(-ctx.ArmX, 8.4, -1.8)
	ctx:Cylinder(hgHub, "HGGrip", 3.6, 0.78, 0.78, hPos * CFrame.new(0, -2.6, 0) * CFrame.Angles(0, 0, math.rad(90)), C_BRONZE)
	ctx:Cylinder(hgHub, "HGTop", 0.55, 3.2, 3.2, hPos * CFrame.new(0, 2.8, 0) * CFrame.Angles(0, 0, math.rad(90)), C_GOLD)
	ctx:Cylinder(hgHub, "HGBot", 0.55, 3.2, 3.2, hPos * CFrame.new(0, -0.8, 0) * CFrame.Angles(0, 0, math.rad(90)), C_GOLD)
	ctx:PointedSpike(hgHub, "HGSandTop", 2.0, 1.9, 2.0, hPos * CFrame.new(0, 2.5, 0) * CFrame.Angles(math.rad(180), 0, 0), C_SAND_GLW, true)
	ctx:PointedSpike(hgHub, "HGSandBot", 2.0, 1.9, 2.0, hPos * CFrame.new(0, -0.5, 0), C_SAND_GLW, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(hgHub, "HGFrame_" .. s, Vector3.new(0.35, 3.7, 0.35), hPos * CFrame.new(s * 1.35, 1.0, 0), C_GOLD)
	end

	-- Moving Back Ornaments: Starry Navy-Gold Clock Cape + GIANT Counter-Rotating Golden Clockwork Gear Magic Circle + Brass Wings + Orbiting Chrono Crystals!
	Parts.AddRoyalCape(ctx, C_NAVY, Color3.fromRGB(16, 28, 56), C_GOLD, C_SAND_GLW, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Gear",
		OuterRadius = 9.0,
		InnerRadius = 5.6,
		FrameCol = C_BRONZE,
		TrimCol = C_GOLD,
		GlowCol = C_SAND_GLW,
		CoreCol = C_CHRONO,
	})
	Parts.AddArticulatedWings(ctx, C_BRONZE, C_GOLD, C_SAND_GLW, C_CHRONO, true, 1.02)
	Parts.AddOrbitingCrystals(ctx, C_CHRONO, C_SAND_GLW, C_GOLD, 10.0, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-6), 0),
		Neck = CFrame.Angles(math.rad(2), math.rad(6), 0),
		RightShoulder = CFrame.Angles(math.rad(18), math.rad(10), math.rad(-14)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-12), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-8), math.rad(-6)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(8), math.rad(6)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "TimeKing")
	return model
end

return Cart4
