--!strict
-- Shared/LeaderKit/Cart2.luau
-- Cart 2 (Emerald Cart) Custom Museum-Grade Animated Leaders:
--   • Poseidon Rex (Ocean King, Coral-Shell Crown, Golden Trident, Swirling Aqua Magic Circle!)
--   • Sylvanus Rex (Forest Antler King, Emerald Greatsword, Leafy Antlers, Emerald Nature Aura!)
--   • Empress Vespera (Gorgeous Spectral Queen, Phantom Wings, Glowing Soul Lantern Staff, Orbiting Ghosts!)
--   • Solaris Imperator (White-Gold Sun Emperor, Winged Crown + Solar Halo, Sunburst Staff, Angel Wings!)
--   • Cosmos Imperator (Star-Constellation Void King, Black-Hole Staff, Floating Halo, Orbiting Galaxies!)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeroKit = require(Shared:WaitForChild("HeroKit"))
local Parts = require(script.Parent:WaitForChild("Parts"))

local Rig = HeroKit.Rig
local Cart2 = {}

-- ============================================================
-- 6. POSEIDON REX (Cart 2 #1) — Matches poseidonRex.png 1:1!
-- ============================================================
function Cart2.BuildPoseidonRex(): Model
	local C_TEAL      = Color3.fromRGB(28, 124, 152)   -- Deep ocean teal armor
	local C_TEAL_DARK = Color3.fromRGB(18, 68, 92)     -- Abyssal sea dark
	local C_GOLD      = Color3.fromRGB(238, 186, 56)   -- Royal Atlantean gold
	local C_CORAL     = Color3.fromRGB(242, 114, 108)  -- Coral accents on crown
	local C_AQUA_GLOW = Color3.fromRGB(84, 242, 255)   -- Glowing ocean wave Neon
	local C_FOAM      = Color3.fromRGB(218, 252, 255)  -- Bright seafoam white

	local ctx = Rig.CreateContext("Leader_PoseidonRex", C_TEAL_DARK, {
		ApplyScale025 = true,
		WidthScale = 1.15,
		DepthScale = 1.10,
		ArmX = 7.4,
		LegX = 2.4,
	})
	ctx.Torso.Color = C_TEAL_DARK
	ctx.RightArm.Color = C_TEAL_DARK
	ctx.LeftArm.Color = C_TEAL_DARK
	ctx.RightLeg.Color = C_TEAL_DARK
	ctx.LeftLeg.Color = C_TEAL_DARK

	Parts.AddRobloxianHead(ctx, {
		Mode = "BeardKing",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_AQUA_GLOW,
		EyeGlow = true,
		BeardColor = Color3.fromRGB(228, 246, 248),
	})

	-- Atlantean Coral-and-Gold Sea Crown!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_GOLD, C_AQUA_GLOW, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(ctx.Head, "CoralBranch_" .. s, 0.85, 2.35, 0.65, CFrame.new(s * 1.95, 21.6, -1.6) * CFrame.Angles(0, 0, s * math.rad(-26)), C_CORAL)
	end

	Parts.AddKingArmor(ctx, C_TEAL, Color3.fromRGB(48, 154, 178), C_TEAL_DARK, C_GOLD, C_AQUA_GLOW, Color3.fromRGB(42, 162, 152), "Gem")
	Parts.AddArmArmor(ctx, C_TEAL, C_GOLD, C_GOLD, C_AQUA_GLOW, Parts.SKIN_YELLOW, "Winged")

	-- Right Hand: Towering Golden Atlantean Trident!
	local trGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddTrident(ctx, ctx.RightArm, trGrip, C_TEAL, C_GOLD, C_AQUA_GLOW)

	-- Left Hand: Swirling Ocean Wave Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.4, -1.6), C_FOAM, C_AQUA_GLOW)

	-- Moving Back Ornaments: Sea-Gold Cape + Swirling Aqua Wave Magic Circle + Aquatic Fin Wings + Orbiting Sea Crystals!
	Parts.AddRoyalCape(ctx, C_TEAL, C_TEAL_DARK, C_GOLD, C_AQUA_GLOW, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_TEAL,
		TrimCol = C_GOLD,
		GlowCol = C_AQUA_GLOW,
		CoreCol = C_FOAM,
	})
	Parts.AddArticulatedWings(ctx, C_TEAL, C_GOLD, C_AQUA_GLOW, C_FOAM, true, 0.96)
	Parts.AddOrbitingCrystals(ctx, C_FOAM, C_AQUA_GLOW, C_GOLD, 9.5, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(5), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(48), math.rad(-14), math.rad(16)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "PoseidonRex")
	return model
end

-- ============================================================
-- 7. SYLVANUS REX (Cart 2 #2) — Matches SylvanusRex.png 1:1!
-- ============================================================
function Cart2.BuildSylvanusRex(): Model
	local C_BARK      = Color3.fromRGB(112, 78, 42)    -- Ancient oak-bronze armor
	local C_DARK_WOOD = Color3.fromRGB(54, 42, 26)     -- Deep forest bark
	local C_MOSS      = Color3.fromRGB(56, 128, 48)    -- Lush forest leaf-green
	local C_GOLD      = Color3.fromRGB(218, 174, 58)   -- Sylvan antique gold trim
	local C_EMER_GLOW = Color3.fromRGB(72, 255, 118)   -- Glowing emerald nature Neon
	local C_LEAF_HI   = Color3.fromRGB(178, 255, 148)  -- Radiant spring leaf core

	local ctx = Rig.CreateContext("Leader_SylvanusRex", C_DARK_WOOD, {
		ApplyScale025 = true,
		WidthScale = 1.14,
		DepthScale = 1.10,
		ArmX = 7.35,
		LegX = 2.4,
	})
	ctx.Torso.Color = C_DARK_WOOD
	ctx.RightArm.Color = C_DARK_WOOD
	ctx.LeftArm.Color = C_DARK_WOOD
	ctx.RightLeg.Color = C_DARK_WOOD
	ctx.LeftLeg.Color = C_DARK_WOOD

	-- Forest King Robloxian Head with braided moss-green beard & glowing emerald eyes!
	Parts.AddRobloxianHead(ctx, {
		Mode = "BeardKing",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_EMER_GLOW,
		EyeGlow = true,
		BeardColor = C_MOSS,
		BrowColor = Color3.fromRGB(36, 78, 28),
	})

	-- Sylvan Crown + Iconic Branching Wood Antlers with Glowing Emerald Leaves!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_BARK, C_EMER_GLOW, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(ctx.Head, "AntlerMain_" .. s, Vector3.new(0.75, 4.8, 0.75), CFrame.new(s * 2.8, 22.8, 0.2) * CFrame.Angles(0, 0, s * math.rad(-32)), C_BARK)
		ctx:Block(ctx.Head, "AntlerBranch1_" .. s, Vector3.new(0.55, 3.2, 0.55), CFrame.new(s * 4.4, 24.4, 0.2) * CFrame.Angles(0, 0, s * math.rad(-14)), C_BARK)
		ctx:Block(ctx.Head, "AntlerBranch2_" .. s, Vector3.new(0.50, 2.4, 0.50), CFrame.new(s * 3.8, 23.2, -0.4) * CFrame.Angles(math.rad(-22), 0, s * math.rad(-54)), C_BARK)
		Parts.AddDiamondGem(ctx, ctx.Head, "AntlerGem_" .. s, CFrame.new(s * 4.6, 25.9, 0.2), 0.78, 0.42, C_MOSS, C_EMER_GLOW)
	end

	Parts.AddKingArmor(ctx, C_BARK, C_MOSS, C_DARK_WOOD, C_GOLD, C_EMER_GLOW, C_MOSS, "Gem")
	Parts.AddArmArmor(ctx, C_BARK, C_MOSS, C_GOLD, C_EMER_GLOW, Parts.SKIN_YELLOW, "Winged")

	-- Left Hand: Glowing Emerald Crystal Greatsword!
	local swGrip = CFrame.new(-ctx.ArmX, 8.2, -1.6) * CFrame.Angles(math.rad(-54), math.rad(-10), math.rad(-8))
	Parts.AddGreatsword(ctx, ctx.LeftArm, swGrip, C_MOSS, C_GOLD, C_EMER_GLOW, C_LEAF_HI)

	-- Right Hand: Levitating Nature Emerald Life Orb!
	Parts.AddHandOrb(ctx, ctx.RightArm, Vector3.new(ctx.ArmX, 6.4, -1.6), C_LEAF_HI, C_EMER_GLOW)

	-- Moving Back Ornaments: Leafy Forest Cape + Rotating Emerald Nature Circle + Emerald Leaf Wings + Orbiting Emerald Shards!
	Parts.AddRoyalCape(ctx, C_MOSS, Color3.fromRGB(28, 72, 28), C_GOLD, C_EMER_GLOW, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Leaf",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_BARK,
		TrimCol = C_GOLD,
		GlowCol = C_EMER_GLOW,
		CoreCol = C_LEAF_HI,
	})
	Parts.AddArticulatedWings(ctx, C_BARK, C_GOLD, C_EMER_GLOW, C_MOSS, true, 0.96)
	Parts.AddOrbitingCrystals(ctx, C_LEAF_HI, C_EMER_GLOW, C_GOLD, 9.5, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(-5), 0),
		RightShoulder = CFrame.Angles(math.rad(42), math.rad(12), math.rad(-16)),
		LeftShoulder = CFrame.Angles(math.rad(22), math.rad(-8), math.rad(14)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "SylvanusRex")
	return model
end

-- ============================================================
-- 8. EMPRESS VESPERA (Cart 2 #3) — Matches EmpressVespera.png 1:1!
-- ============================================================
function Cart2.BuildEmpressVespera(): Model
	local C_PLUM      = Color3.fromRGB(68, 38, 102)    -- Gothic royal plum gown
	local C_DARK      = Color3.fromRGB(24, 18, 34)     -- Deep phantom charcoal
	local C_BONE      = Color3.fromRGB(214, 206, 192)  -- Ornate bone-silver trim
	local C_TEAL_GLOW = Color3.fromRGB(82, 255, 212)   -- Glowing spectral mint-teal Neon
	local C_PURP_GLOW = Color3.fromRGB(178, 92, 255)   -- Amethyst crown gem Neon
	local C_HAIR      = Color3.fromRGB(24, 22, 32)     -- Sleek raven-black wavy hair

	local ctx = Rig.CreateContext("Leader_EmpressVespera", C_DARK, {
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

	-- Gorgeous Phantom Empress Face (luminous emerald-teal eyes, winged lashes, plum smile, flowing raven hair!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Queen",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_TEAL_GLOW,
		EyeGlow = true,
		LipColor = Color3.fromRGB(122, 38, 98),
		HairColor = C_HAIR,
		HairAccent = Color3.fromRGB(48, 34, 68),
		HasEarrings = true,
		EarringColor = C_TEAL_GLOW,
	})

	-- Tall Bone-Silver Gothic Crown with Amethyst & Teal Spirit Gems!
	Parts.AddRoyalCrown(ctx, 20.65, C_BONE, C_BONE, C_PURP_GLOW, false, true)

	-- Elegant Gothic Rib-Trimmed Queen Gown + Sleek Phantom Boots!
	Parts.AddQueenBody(ctx, C_PLUM, Color3.fromRGB(44, 92, 92), C_DARK, C_BONE, C_TEAL_GLOW, Parts.SKIN_YELLOW)
	Parts.AddQueenBoots(ctx, C_DARK, C_PLUM, C_BONE, C_DARK)
	Parts.AddArmArmor(ctx, C_PLUM, C_BONE, C_BONE, C_TEAL_GLOW, Parts.SKIN_YELLOW, "Spiked")

	-- Right Hand: Towering Spectral Soul Lantern Staff!
	local stGrip = CFrame.new(ctx.ArmX, 8.6, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	ctx:Cylinder(ctx.RightArm, "LanternShaft", 18.5, 0.80, 0.80, stGrip * CFrame.new(0, 4.2, 0) * CFrame.Angles(0, 0, math.rad(90)), C_BONE)
	local lTop = stGrip * CFrame.new(0, 15.2, 0)
	ctx:Block(ctx.RightArm, "LanternCore", Vector3.new(2.2, 3.6, 2.2), lTop, C_TEAL_GLOW, true, false)
	ctx:Block(ctx.RightArm, "LanternCap", Vector3.new(3.2, 0.65, 3.2), lTop * CFrame.new(0, 2.0, 0), C_DARK)
	ctx:Block(ctx.RightArm, "LanternBot", Vector3.new(3.0, 0.65, 3.0), lTop * CFrame.new(0, -2.0, 0), C_DARK)
	ctx:PointedSpike(ctx.RightArm, "LanternSpire", 1.8, 2.6, 1.8, lTop * CFrame.new(0, 2.3, 0), C_BONE)
	for _, sx in ipairs({ -1.35, 1.35 }) do
		for _, sz in ipairs({ -1.35, 1.35 }) do
			ctx:Block(ctx.RightArm, "LanternBar_" .. sx .. "_" .. sz, Vector3.new(0.32, 3.9, 0.32), lTop * CFrame.new(sx, 0, sz), C_BONE)
		end
	end

	-- Left Hand: Levitating Spectral Teal Flame!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.4, -1.6), Color3.fromRGB(220, 255, 245), C_TEAL_GLOW)

	-- Moving Back Ornaments: Tattered Spectral Cape + Rotating Necro-Teal Circle + Articulated Bone-Teal Phantom Wings + Orbiting Ghosts!
	Parts.AddRoyalCape(ctx, C_PLUM, C_DARK, C_BONE, C_TEAL_GLOW, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Necro",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_PLUM,
		TrimCol = C_BONE,
		GlowCol = C_TEAL_GLOW,
		CoreCol = Color3.fromRGB(220, 255, 245),
	})
	Parts.AddArticulatedWings(ctx, C_BONE, C_BONE, C_TEAL_GLOW, C_PLUM, true, 1.02)
	Parts.AddOrbitingCrystals(ctx, C_TEAL_GLOW, C_PURP_GLOW, C_BONE, 9.6, "Ghost")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-4), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(4), 0),
		RightShoulder = CFrame.Angles(math.rad(14), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(42), math.rad(-12), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-3)),
		LeftHip = CFrame.Angles(math.rad(2), math.rad(5), math.rad(3)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "EmpressVespera")
	return model
end

-- ============================================================
-- 9. SOLARIS IMPERATOR (Cart 2 #4 — 1% CHASE!) — Matches solarisImperator.png 1:1!
-- ============================================================
function Cart2.BuildSolarisImperator(): Model
	local C_WHITE     = Color3.fromRGB(246, 244, 238)  -- Radiant ivory-white paladin plate
	local C_GOLD      = Color3.fromRGB(246, 192, 46)   -- Royal sun gold
	local C_GOLD_HI   = Color3.fromRGB(255, 236, 118)  -- Blazing solar Neon
	local C_CRIMSON   = Color3.fromRGB(168, 28, 32)    -- Imperial crimson sun cape
	local C_DARK      = Color3.fromRGB(72, 48, 28)     -- Rich leather under-suit
	local C_BLOND     = Color3.fromRGB(252, 214, 92)   -- Flowing golden blond hair

	local ctx = Rig.CreateContext("Leader_SolarisImperator", C_DARK, {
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
		Mode = "King",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = Color3.fromRGB(255, 252, 200),
		EyeGlow = true,
		BrowColor = C_BLOND,
	})
	-- Flowing golden blond mane framing his face!
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(ctx.Head, "SolarHair_" .. s, Vector3.new(1.15, 3.8, 2.2), CFrame.new(s * 2.45, 18.0, 0.15), C_BLOND)
	end
	ctx:Block(ctx.Head, "SolarHairBack", Vector3.new(5.2, 4.2, 1.5), CFrame.new(0, 17.8, 2.05), C_BLOND)

	-- Winged Golden Sun Crown + Floating Radiant Sun Halo!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_GOLD_HI, Color3.fromRGB(255, 252, 210), false, false)
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		local hCF = CFrame.new(math.cos(ang) * 3.3, 25.2, math.sin(ang) * 3.3) * CFrame.Angles(0, -ang, 0)
		ctx:Block(ctx.Head, "SunHalo_" .. h, Vector3.new(0.45, 0.34, 1.85), hCF, C_GOLD_HI, true, false)
	end

	Parts.AddKingArmor(ctx, C_WHITE, C_GOLD, C_DARK, C_GOLD, C_GOLD_HI, C_CRIMSON, "Sun")
	Parts.AddArmArmor(ctx, C_GOLD, C_WHITE, C_GOLD_HI, C_GOLD_HI, C_GOLD, "Winged")

	-- Right Hand: Radiant Golden Sunburst Scepter Staff!
	local stGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, stGrip, C_GOLD, C_GOLD_HI, C_GOLD_HI, Color3.fromRGB(255, 254, 224), "SolarSun")

	-- Moving Back Ornaments: Imperial Crimson-Gold Sun Cape + Radiant Golden Solar Circle + Articulated Golden Angel Wings + Orbiting Sun Orbs!
	Parts.AddRoyalCape(ctx, C_CRIMSON, Color3.fromRGB(118, 18, 22), C_GOLD, C_GOLD_HI, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 8.6,
		InnerRadius = 5.4,
		FrameCol = C_GOLD,
		TrimCol = C_WHITE,
		GlowCol = C_GOLD_HI,
		CoreCol = Color3.fromRGB(255, 254, 224),
	})
	Parts.AddArticulatedWings(ctx, C_GOLD, C_GOLD_HI, C_GOLD_HI, C_WHITE, true, 1.06)
	Parts.AddOrbitingCrystals(ctx, Color3.fromRGB(255, 254, 224), C_GOLD_HI, C_GOLD, 9.6, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(5), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(12), math.rad(-8), math.rad(14)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "SolarisImperator")
	return model
end

-- ============================================================
-- 10. COSMOS IMPERATOR (Cart 2 #5 — 0.5% ULTIMATE CHASE!) — Matches cosmosImperator.png 1:1!
-- ============================================================
function Cart2.BuildCosmosImperator(): Model
	local C_COSMIC    = Color3.fromRGB(28, 22, 48)     -- Star-field midnight obsidian
	local C_DARK      = Color3.fromRGB(16, 12, 28)     -- Black-hole singularity core
	local C_SILVER    = Color3.fromRGB(152, 138, 198)  -- Starlight silver-violet trim
	local C_NEBULA    = Color3.fromRGB(186, 86, 255)   -- Glowing nebula purple Neon
	local C_STARLIGHT = Color3.fromRGB(234, 198, 255)  -- Bright starlight white-violet

	local ctx = Rig.CreateContext("Leader_CosmosImperator", C_DARK, {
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
		EyeColor = C_NEBULA,
		EyeGlow = true,
		BrowColor = C_DARK,
	})

	-- Jagged Dark Galaxy Crown + Floating Black-Hole Eclipse Halo!
	Parts.AddRoyalCrown(ctx, 20.65, C_SILVER, C_COSMIC, C_NEBULA, false, true)
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		local hCF = CFrame.new(math.cos(ang) * 3.3, 25.4, math.sin(ang) * 3.3) * CFrame.Angles(0, -ang, 0)
		ctx:Block(ctx.Head, "CosHalo_" .. h, Vector3.new(0.42, 0.36, 1.85), hCF, C_DARK)
		ctx:Block(ctx.Head, "CosHaloGlow_" .. h, Vector3.new(0.55, 0.18, 1.80), hCF, C_NEBULA, true, false)
	end

	Parts.AddKingArmor(ctx, C_COSMIC, Color3.fromRGB(52, 38, 86), C_DARK, C_SILVER, C_NEBULA, C_COSMIC, "Gem")
	Parts.AddArmArmor(ctx, C_COSMIC, C_DARK, C_SILVER, C_NEBULA, C_DARK, "Spiked")

	-- Right Hand: Black-Hole Singularity Galaxy Staff!
	local stGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	ctx:Cylinder(ctx.RightArm, "CosShaft", 19.5, 0.82, 0.82, stGrip * CFrame.new(0, 4.5, 0) * CFrame.Angles(0, 0, math.rad(90)), C_COSMIC)
	local bTop = stGrip * CFrame.new(0, 16.0, 0)
	local bh = Instance.new("Part")
	bh.Name = "BlackHoleCore"
	bh.Shape = Enum.PartType.Ball
	bh.Size = Vector3.new(2.8, 2.8, 2.8)
	bh.CFrame = bTop
	Rig.StylePart(bh, C_DARK, false, false, ctx.ActiveMV)
	bh.Parent = ctx.Model
	ctx:Register(ctx.RightArm, bh)
	ctx:Cylinder(ctx.RightArm, "BHRing1", 0.24, 5.4, 5.4, bTop * CFrame.Angles(math.rad(28), 0, math.rad(72)), C_NEBULA, true, false)
	ctx:Cylinder(ctx.RightArm, "BHRing2", 0.22, 4.6, 4.6, bTop * CFrame.Angles(math.rad(-32), math.rad(40), math.rad(20)), C_STARLIGHT, true, false)

	-- Left Hand: Levitating Miniature Black-Hole Singularity!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.2, -1.8), C_STARLIGHT, C_NEBULA)

	-- Moving Back Ornaments: Starry Galaxy Cape + Rotating Cosmic Orrery Magic Circle + Nebula Star Wings + Orbiting Ringed Planets!
	Parts.AddRoyalCape(ctx, C_COSMIC, C_DARK, C_SILVER, C_NEBULA, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Cosmic",
		OuterRadius = 8.8,
		InnerRadius = 5.5,
		FrameCol = C_COSMIC,
		TrimCol = C_SILVER,
		GlowCol = C_NEBULA,
		CoreCol = C_STARLIGHT,
	})
	Parts.AddArticulatedWings(ctx, C_DARK, C_SILVER, C_NEBULA, C_STARLIGHT, true, 1.06)
	Parts.AddOrbitingCrystals(ctx, C_NEBULA, C_STARLIGHT, C_SILVER, 10.0, "Planet")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-6), 0),
		Neck = CFrame.Angles(math.rad(2), math.rad(6), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(48), math.rad(-14), math.rad(16)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-8), math.rad(-6)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(8), math.rad(6)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "CosmosImperator")
	return model
end

return Cart2
