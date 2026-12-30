--!strict
-- Shared/LeaderKit/Cart1.luau
-- Cart 1 (Vanguard Cart) Custom Museum-Grade Animated Leaders:
--   • Frost Empress (Gorgeous Ice Queen, Snowflake Magic Circle, Crystal Wings, Ice Staff!)
--   • Tempest Overlord (White-Bearded Storm King, Feathered Storm Wings, Lightning Greatsword, Orbiting Storm Clouds!)
--   • Nightshade Empress (Gorgeous Dark-Violet Eclipse Queen, Crescent Moon Staff, Crescent Magic Circle, Shadow Orb!)
--   • Overlord Malakor (Dread Skull Reaper King, Floating Dark Halo, Giant Skull Death Scythe, Orbiting Spectral Ghosts!)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeroKit = require(Shared:WaitForChild("HeroKit"))
local Parts = require(script.Parent:WaitForChild("Parts"))

local Rig = HeroKit.Rig
local Cart1 = {}

-- ============================================================
-- 2. FROST EMPRESS (Cart 1 #2) — Matches frostEmpress.png 1:1!
-- ============================================================
function Cart1.BuildFrostEmpress(): Model
	local C_ICE_BLUE  = Color3.fromRGB(58, 108, 182)   -- Royal frost sapphire gown
	local C_ICE_LIGHT = Color3.fromRGB(168, 224, 255)  -- Pale frosted crystal brocade
	local C_ICE_DARK  = Color3.fromRGB(32, 58, 114)    -- Deep starry winter cloak
	local C_SILVER    = Color3.fromRGB(224, 240, 255)  -- Silver-white fur & frost trim
	local C_GOLD      = Color3.fromRGB(238, 198, 92)   -- Delicate golden crown filigree
	local C_CYAN_GLOW = Color3.fromRGB(96, 232, 255)   -- Glowing glacial crystal Neon
	local C_WHITE_HI  = Color3.fromRGB(228, 252, 255)  -- Sparkling snow white core
	local C_HAIR      = Color3.fromRGB(28, 44, 72)     -- Midnight sapphire wavy hair

	local ctx = Rig.CreateContext("Leader_FrostEmpress", C_ICE_DARK, {
		ApplyScale025 = true,
		WidthScale = 0.96,
		DepthScale = 0.96,
		ArmX = 6.35,
		LegX = 2.05,
	})
	ctx.Torso.Color = C_ICE_DARK
	ctx.RightArm.Color = C_ICE_BLUE
	ctx.LeftArm.Color = C_ICE_BLUE
	ctx.RightLeg.Color = C_ICE_DARK
	ctx.LeftLeg.Color = C_ICE_DARK

	-- Gorgeous Royal Queen Face (luminous ice-cyan eyes, winged lashes, rosy cheeks, sweet smile, midnight wavy hair!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Queen",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_CYAN_GLOW,
		EyeGlow = true,
		LipColor = Color3.fromRGB(218, 86, 118),
		HairColor = C_HAIR,
		HairAccent = Color3.fromRGB(48, 78, 128),
		HasEarrings = true,
		EarringColor = C_CYAN_GLOW,
	})

	-- Tall Glacial Crystal-and-Gold Tiara Crown (exact frostEmpress.png!)
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_CYAN_GLOW, C_WHITE_HI, true, true)

	-- Elegant Frost Queen Gown, Fur Collar, Diamond Brooches & Sleek Ice Boots!
	Parts.AddQueenBody(ctx, C_ICE_BLUE, C_ICE_LIGHT, C_ICE_DARK, C_SILVER, C_CYAN_GLOW, Parts.SKIN_YELLOW)
	-- Soft white winter fur collar trim around shoulders
	ctx:Block(ctx.Torso, "FurCollar", Vector3.new(7.4, 0.95, 4.8), CFrame.new(0, 15.65, 0.35), C_WHITE_HI)
	Parts.AddQueenBoots(ctx, C_ICE_BLUE, C_ICE_LIGHT, C_SILVER, C_ICE_DARK)

	-- Jagged Translucent Ice-Crystal Pauldrons + Frost Bracers + Bare Yellow Hands!
	Parts.AddArmArmor(ctx, C_ICE_LIGHT, C_ICE_BLUE, C_SILVER, C_CYAN_GLOW, Parts.SKIN_YELLOW, "Crystal")

	-- Right Hand: Towering Glacial Crystal Staff with Floating Diamond Crown!
	local staffGrip = CFrame.new(ctx.ArmX, 8.6, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, staffGrip, C_ICE_LIGHT, C_SILVER, C_CYAN_GLOW, C_WHITE_HI, "IceCrystal")

	-- Left Hand: Graceful Swirling Frost Crystal Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.4, -1.6), C_WHITE_HI, C_CYAN_GLOW)

	-- Moving Back Ornaments: Starry Ice Cape + Rotating Snowflake Magic Circle + Glowing Ice Crystal Wings + Orbiting Ice Shards!
	Parts.AddRoyalCape(ctx, C_ICE_DARK, Color3.fromRGB(24, 46, 94), C_SILVER, C_CYAN_GLOW, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Snowflake",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_ICE_BLUE,
		TrimCol = C_SILVER,
		GlowCol = C_CYAN_GLOW,
		CoreCol = C_WHITE_HI,
	})
	Parts.AddArticulatedWings(ctx, C_ICE_BLUE, C_SILVER, C_WHITE_HI, C_CYAN_GLOW, true, 0.94)
	Parts.AddOrbitingCrystals(ctx, C_WHITE_HI, C_CYAN_GLOW, C_SILVER, 9.4, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(-5), 0),
		RightShoulder = CFrame.Angles(math.rad(14), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(34), math.rad(-10), math.rad(16)),
		RightHip = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-3)),
		LeftHip = CFrame.Angles(math.rad(2), math.rad(5), math.rad(3)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "FrostEmpress")
	return model
end

-- ============================================================
-- 3. TEMPEST OVERLORD (Cart 1 #3) — Matches tempestOverlord.png 1:1!
-- ============================================================
function Cart1.BuildTempestOverlord(): Model
	local C_NAVY      = Color3.fromRGB(36, 56, 118)    -- Royal storm navy armor & cape
	local C_STEEL     = Color3.fromRGB(168, 184, 206)  -- Silver-steel layered plates
	local C_DARK      = Color3.fromRGB(28, 34, 48)     -- Dark slate chainmail
	local C_GOLD      = Color3.fromRGB(242, 192, 52)   -- Bright golden lightning trim
	local C_CLOUD     = Color3.fromRGB(224, 236, 248)  -- Sculpted storm cloud pauldrons
	local C_STORM_CY  = Color3.fromRGB(102, 224, 255)  -- Crackling sky-blue lightning Neon
	local C_BOLT_YEL  = Color3.fromRGB(255, 244, 134)  -- Blazing electric gold core

	local ctx = Rig.CreateContext("Leader_TempestOverlord", C_DARK, {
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

	-- White-Bearded Thunder King Robloxian Head (glowing sky-blue eyes + lush white beard & storm mane!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "BeardKing",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_STORM_CY,
		EyeGlow = true,
		BeardColor = Color3.fromRGB(238, 244, 252),
	})

	-- Golden Lightning-Bolt Crown!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, Color3.fromRGB(255, 222, 82), C_STORM_CY, false, false)

	-- Royal Navy, Silver-Steel & Gold King Armor!
	Parts.AddKingArmor(ctx, C_STEEL, C_NAVY, C_DARK, C_GOLD, C_STORM_CY, C_NAVY, "Gem")
	-- Sculpted Cloud Pauldrons + Gold Bracers!
	Parts.AddArmArmor(ctx, C_NAVY, C_CLOUD, C_GOLD, C_STORM_CY, C_GOLD, "Cloud")

	-- Right Hand: Raised Crackling Golden-Blue Storm Greatsword!
	local swGrip = CFrame.new(ctx.ArmX, 8.2, -1.6) * CFrame.Angles(math.rad(-44), math.rad(12), math.rad(10))
	Parts.AddGreatsword(ctx, ctx.RightArm, swGrip, C_STEEL, C_GOLD, C_STORM_CY, C_BOLT_YEL)

	-- Moving Back Ornaments: Gold-Trimmed Navy Cape + Rotating Storm Magic Circle + Articulated Feathered White-Gold Wings + Orbiting Storm Clouds!
	Parts.AddRoyalCape(ctx, C_NAVY, Color3.fromRGB(22, 34, 76), C_GOLD, C_STORM_CY, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 8.4,
		InnerRadius = 5.3,
		FrameCol = C_NAVY,
		TrimCol = C_GOLD,
		GlowCol = C_STORM_CY,
		CoreCol = C_BOLT_YEL,
	})
	Parts.AddArticulatedWings(ctx, C_GOLD, C_GOLD, Color3.fromRGB(244, 248, 255), C_STORM_CY, false, 1.04)
	Parts.AddOrbitingCrystals(ctx, C_BOLT_YEL, C_STORM_CY, Color3.fromRGB(108, 122, 146), 9.6, "Cloud")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-5), 0),
		Neck = CFrame.Angles(math.rad(2), math.rad(5), 0),
		RightShoulder = CFrame.Angles(math.rad(42), math.rad(8), math.rad(-18)),
		LeftShoulder = CFrame.Angles(math.rad(10), math.rad(-6), math.rad(14)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "TempestOverlord")
	return model
end

-- ============================================================
-- 4. NIGHTSHADE EMPRESS (Cart 1 #4) — Matches nightShadeEmpress.png 1:1!
-- ============================================================
function Cart1.BuildNightshadeEmpress(): Model
	local C_OBSIDIAN  = Color3.fromRGB(34, 26, 48)     -- Sleek midnight-violet armor
	local C_VIOLET    = Color3.fromRGB(116, 52, 186)   -- Royal amethyst corset & brocade
	local C_DARK      = Color3.fromRGB(22, 16, 32)     -- Deep shadow velvet
	local C_GOLD      = Color3.fromRGB(224, 174, 72)   -- Elegant antique gold filigree
	local C_GLOW_PURP = Color3.fromRGB(198, 92, 255)   -- Glowing shadow amethyst Neon
	local C_STAR_HI   = Color3.fromRGB(240, 188, 255)  -- Celestial lavender sparkle
	local C_HAIR      = Color3.fromRGB(28, 18, 44)     -- Glossy dark plum flowing hair

	local ctx = Rig.CreateContext("Leader_NightshadeEmpress", C_DARK, {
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

	-- Gorgeous Midnight Queen Face (luminous violet eyes, winged lashes, plum lipstick, earrings, flowing dark hair!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Queen",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_GLOW_PURP,
		EyeGlow = true,
		LipColor = Color3.fromRGB(142, 42, 134),
		HairColor = C_HAIR,
		HairAccent = Color3.fromRGB(76, 38, 118),
		HasEarrings = true,
		EarringColor = C_GLOW_PURP,
	})

	-- Tall Gothic Obsidian-and-Gold Amethyst Crown!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_OBSIDIAN, C_GLOW_PURP, false, true)

	-- Elegant Gothic Royal Gown, Amethyst Brooches, High Collar & Sleek Shadow Boots!
	Parts.AddQueenBody(ctx, C_OBSIDIAN, C_VIOLET, C_DARK, C_GOLD, C_GLOW_PURP, Parts.SKIN_YELLOW)
	Parts.AddQueenBoots(ctx, C_OBSIDIAN, C_VIOLET, C_GOLD, C_DARK)

	-- Sculpted Dark-Feathered Winged Pauldrons + Shadow Gauntlets!
	Parts.AddArmArmor(ctx, C_OBSIDIAN, C_VIOLET, C_GOLD, C_GLOW_PURP, C_DARK, "Winged")

	-- Right Hand: Iconic Crescent Moon Shadow Staff!
	local staffGrip = CFrame.new(ctx.ArmX, 8.6, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, staffGrip, C_OBSIDIAN, C_GOLD, C_GLOW_PURP, C_STAR_HI, "CrescentMoon")

	-- Left Hand: Levitating Violet Shadow Flame Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.4, -1.6), C_STAR_HI, C_GLOW_PURP)

	-- Moving Back Ornaments: Starry Tattered Shadow Cape + Rotating Crescent Eclipse Circle + Raven Shadow Wings + Orbiting Amethyst Crystals!
	Parts.AddRoyalCape(ctx, C_DARK, Color3.fromRGB(48, 22, 76), C_GOLD, C_GLOW_PURP, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Crescent",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_OBSIDIAN,
		TrimCol = C_GOLD,
		GlowCol = C_GLOW_PURP,
		CoreCol = C_STAR_HI,
	})
	Parts.AddArticulatedWings(ctx, C_DARK, C_GOLD, C_GLOW_PURP, C_VIOLET, true, 0.96)
	Parts.AddOrbitingCrystals(ctx, C_STAR_HI, C_GLOW_PURP, C_GOLD, 9.4, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-4), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(4), 0),
		RightShoulder = CFrame.Angles(math.rad(14), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(44), math.rad(-12), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-3)),
		LeftHip = CFrame.Angles(math.rad(2), math.rad(5), math.rad(3)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "NightshadeEmpress")
	return model
end

-- ============================================================
-- 5. OVERLORD MALAKOR (Cart 1 #5 — CHASE!) — Matches overlordMalakor.png 1:1!
-- ============================================================
function Cart1.BuildOverlordMalakor(): Model
	local C_IRON      = Color3.fromRGB(46, 42, 62)     -- Dark dread iron-violet armor
	local C_DARK      = Color3.fromRGB(24, 20, 34)     -- Abyssal black under-armor
	local C_BONE      = Color3.fromRGB(218, 198, 146)  -- Spiked dread bone & skull accents
	local C_GOLD_DIM  = Color3.fromRGB(196, 158, 72)   -- Tarnished ancient gold crown
	local C_SOUL_GRN  = Color3.fromRGB(98, 255, 168)   -- Ghostly spectral soul green Neon
	local C_VOID_PURP = Color3.fromRGB(178, 78, 255)   -- Necrotic purple flame Neon

	local ctx = Rig.CreateContext("Leader_OverlordMalakor", C_DARK, {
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

	-- Iconic Golden-Bone Dread Skull Robloxian Head (glowing purple eyes + skeletal teeth!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Skull",
		SkinColor = Parts.SKIN_SKULL,
		EyeColor = C_VOID_PURP,
		EyeGlow = true,
	})

	-- Jagged Dark Iron-Gold Crown + Floating Glowing Black-Purple Halo right above his Crown!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD_DIM, C_IRON, C_VOID_PURP, false, false)
	-- Floating Dread Halo above crown!
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		local hCF = CFrame.new(math.cos(ang) * 3.1, 25.0, math.sin(ang) * 3.1) * CFrame.Angles(0, -ang, 0)
		ctx:Block(ctx.Head, "DreadHalo_" .. h, Vector3.new(0.42, 0.36, 1.75), hCF, C_DARK)
		ctx:Block(ctx.Head, "DreadHaloGlow_" .. h, Vector3.new(0.54, 0.18, 1.72), hCF, C_VOID_PURP, true, false)
	end

	-- Dread Skull-Emblem Armor + Bone-Spiked Pauldrons!
	Parts.AddKingArmor(ctx, C_IRON, Color3.fromRGB(64, 56, 84), C_DARK, C_BONE, C_VOID_PURP, C_DARK, "Skull")
	Parts.AddArmArmor(ctx, C_IRON, C_DARK, C_BONE, C_VOID_PURP, C_BONE, "Spiked")

	-- Right Hand: Massive Skull-Centerpiece Curved Death Scythe!
	local scGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-10))
	Parts.AddDeathScythe(ctx, ctx.RightArm, scGrip, Color3.fromRGB(68, 48, 38), C_IRON, C_BONE, C_VOID_PURP, C_SOUL_GRN)

	-- Left Hand: Swirling Green-Purple Spectral Soul Flame Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.2, -1.8), C_SOUL_GRN, C_VOID_PURP)

	-- Moving Back Ornaments: Tattered Shadow Cape + Counter-Rotating Necro Magic Circle + Dread Wings + Orbiting Spectral Ghosts!
	Parts.AddRoyalCape(ctx, C_DARK, Color3.fromRGB(42, 24, 62), C_VOID_PURP, C_VOID_PURP, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Necro",
		OuterRadius = 8.6,
		InnerRadius = 5.4,
		FrameCol = C_IRON,
		TrimCol = C_BONE,
		GlowCol = C_VOID_PURP,
		CoreCol = C_SOUL_GRN,
	})
	Parts.AddArticulatedWings(ctx, C_DARK, C_BONE, C_VOID_PURP, C_SOUL_GRN, true, 1.02)
	Parts.AddOrbitingCrystals(ctx, C_SOUL_GRN, C_VOID_PURP, C_BONE, 9.8, "Ghost")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-6), 0),
		Neck = CFrame.Angles(math.rad(2), math.rad(6), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(8), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-14), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-8), math.rad(-6)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(8), math.rad(6)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "OverlordMalakor")
	return model
end

return Cart1
