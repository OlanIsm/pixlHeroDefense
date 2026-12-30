--!strict
-- Shared/LeaderKit/Cart3.luau
-- Cart 3 (Arcane Cart) Custom Museum-Grade Animated Leaders:
--   • Anubis Pharaoh (Golden Egyptian Nemes Skull Pharaoh, Teal-Flame Khopesh Scythe, Aqua Halo & Ghosts!)
--   • Plague Lord Morbus (Bone-Ribcage Necro Plague King, Toxic Green Death Scythe, Green Halo & Ghosts!)
--   • Valkyrie Regina (Gorgeous Angelic Warrior Queen, Huge Angel Wings, Golden Spear & Star Shield!)
--   • Lunar Empress Selene (Gorgeous Starry Silver Moon Queen, Crescent Halo, Full Moon Staff & Orbiting Moons!)
--   • Draco Rex Aurelius (Golden Dragon Emperor, Horned Dragon Crown + Flame Halo, Dragon Wings & Flame Greatsword!)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeroKit = require(Shared:WaitForChild("HeroKit"))
local Parts = require(script.Parent:WaitForChild("Parts"))

local Rig = HeroKit.Rig
local Cart3 = {}

-- ============================================================
-- 11. ANUBIS PHARAOH (Cart 3 #1) — Matches AnubisPharaoh.png 1:1!
-- ============================================================
function Cart3.BuildAnubisPharaoh(): Model
	local C_GOLD      = Color3.fromRGB(238, 188, 52)   -- Royal Egyptian pharaoh gold
	local C_TEAL      = Color3.fromRGB(38, 152, 162)   -- Turquoise Nemes stripes
	local C_PURPLE    = Color3.fromRGB(76, 46, 112)    -- Royal Pharaoh violet sash
	local C_DARK      = Color3.fromRGB(34, 30, 38)
	local C_AQUA_GLOW = Color3.fromRGB(92, 255, 224)   -- Spectral teal flame Neon
	local C_AQUA_HI   = Color3.fromRGB(214, 255, 248)

	local ctx = Rig.CreateContext("Leader_AnubisPharaoh", C_DARK, {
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

	-- Pharaoh Skull Robloxian Head + Egyptian Striped Nemes Headdress + Twin Jackal Ears + Floating Aqua Halo!
	Parts.AddRobloxianHead(ctx, {
		Mode = "Skull",
		SkinColor = Parts.SKIN_SKULL,
		EyeColor = C_AQUA_GLOW,
		EyeGlow = true,
	})
	-- Classic striped Egyptian Nemes headdress flaps framing head + cobra crest + jackal ears!
	ctx:Block(ctx.Head, "NemesTop", Vector3.new(5.8, 1.4, 5.4), CFrame.new(0, 20.6, 0.25), C_GOLD)
	for _, s in ipairs({ -1, 1 }) do
		for row = 0, 4 do
			ctx:Block(ctx.Head, "NemesFlap_" .. s .. "_" .. row, Vector3.new(1.55, 0.85, 2.35), CFrame.new(s * (2.85 + row * 0.14), 20.0 - row * 0.92, -0.35), row % 2 == 0 and C_GOLD or C_TEAL)
		end
		ctx:PointedSpike(ctx.Head, "PharaohEar_" .. s, 1.15, 3.6, 0.85, CFrame.new(s * 1.65, 21.3, -0.25) * CFrame.Angles(0, 0, s * math.rad(-10)), C_GOLD)
	end
	-- Pharaoh ceremonial chin beard + cobra uraeus + floating glowing aqua halo!
	ctx:Block(ctx.Head, "PharaohBeard", Vector3.new(0.85, 2.1, 0.85), CFrame.new(0, 15.6, -2.15), C_TEAL)
	ctx:PointedSpike(ctx.Head, "CobraCrest", 0.95, 2.2, 0.85, CFrame.new(0, 21.1, -2.55), C_GOLD)
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "AnuHalo_" .. h, Vector3.new(0.38, 0.28, 1.85), CFrame.new(math.cos(ang) * 3.5, 24.4, math.sin(ang) * 3.5) * CFrame.Angles(0, -ang, 0), C_AQUA_GLOW, true, false)
	end

	Parts.AddKingArmor(ctx, C_GOLD, Color3.fromRGB(204, 152, 38), C_DARK, C_TEAL, C_AQUA_GLOW, C_TEAL, "Sun")
	Parts.AddArmArmor(ctx, C_GOLD, C_TEAL, C_GOLD, C_AQUA_GLOW, Parts.SKIN_SKULL, "Royal")

	-- Right Hand: Curved Spectral-Flame Egyptian Khopesh Scythe Staff!
	local scGrip = CFrame.new(ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddDeathScythe(ctx, ctx.RightArm, scGrip, Color3.fromRGB(98, 72, 42), C_GOLD, C_TEAL, C_AQUA_GLOW, C_AQUA_HI)

	-- Left Hand: Swirling Desert-Spirit Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.2, -1.8), C_AQUA_HI, C_AQUA_GLOW)

	Parts.AddRoyalCape(ctx, C_PURPLE, Color3.fromRGB(32, 74, 82), C_GOLD, C_AQUA_GLOW, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_GOLD,
		TrimCol = C_TEAL,
		GlowCol = C_AQUA_GLOW,
		CoreCol = C_AQUA_HI,
	})
	Parts.AddArticulatedWings(ctx, C_GOLD, C_TEAL, C_AQUA_GLOW, C_GOLD, true, 0.96)
	Parts.AddOrbitingCrystals(ctx, C_AQUA_GLOW, C_AQUA_HI, C_GOLD, 9.6, "Ghost")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(5), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-14), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "AnubisPharaoh")
	return model
end

-- ============================================================
-- 12. PLAGUE LORD MORBUS (Cart 3 #2) — Matches plagueLordMorbus.png 1:1!
-- ============================================================
function Cart3.BuildPlagueLordMorbus(): Model
	local C_IRON      = Color3.fromRGB(48, 44, 56)     -- Grim weathered iron
	local C_DARK      = Color3.fromRGB(24, 24, 30)     -- Plague cloak shadow
	local C_PLAGUE_DK = Color3.fromRGB(46, 76, 44)     -- Moss-rot dark green
	local C_BONE      = Color3.fromRGB(214, 206, 174)  -- Ribcage & skull spikes
	local C_TOXIC     = Color3.fromRGB(118, 255, 78)   -- Blazing toxic green Neon
	local C_TOXIC_HI  = Color3.fromRGB(214, 255, 168)

	local ctx = Rig.CreateContext("Leader_PlagueLordMorbus", C_DARK, {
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

	-- Hooded Yellow Face + Half-Skull Bone Mask + Glowing Toxic Green Eyes!
	Parts.AddRobloxianHead(ctx, {
		Mode = "King",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_TOXIC,
		EyeGlow = true,
		BrowColor = C_DARK,
	})
	ctx:Block(ctx.Head, "PlagueHoodBack", Vector3.new(5.4, 5.2, 2.8), CFrame.new(0, 18.6, 1.3), C_DARK)
	ctx:Block(ctx.Head, "PlagueMaskUpper", Vector3.new(4.4, 1.85, 0.75), CFrame.new(0, 18.65, -2.35), C_BONE)
	Parts.AddRoyalCrown(ctx, 20.65, C_IRON, C_BONE, C_TOXIC, false, false)
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "PlagueHalo_" .. h, Vector3.new(0.36, 0.28, 1.85), CFrame.new(math.cos(ang) * 3.5, 23.8, math.sin(ang) * 3.5) * CFrame.Angles(0, -ang, 0), C_TOXIC, true, false)
	end

	Parts.AddKingArmor(ctx, C_IRON, C_PLAGUE_DK, C_DARK, C_BONE, C_TOXIC, Color3.fromRGB(68, 44, 88), "Skull")
	Parts.AddArmArmor(ctx, C_IRON, C_PLAGUE_DK, C_BONE, C_TOXIC, Parts.SKIN_YELLOW, "Spiked")

	-- Left Hand: Bone-Spine Toxic Green Death Scythe!
	local scGrip = CFrame.new(-ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(8))
	Parts.AddDeathScythe(ctx, ctx.LeftArm, scGrip, C_BONE, C_PLAGUE_DK, C_BONE, C_TOXIC, C_TOXIC_HI)

	-- Right Hand: Levitating Toxic Plague Flame!
	Parts.AddHandOrb(ctx, ctx.RightArm, Vector3.new(ctx.ArmX, 6.4, -1.6), C_TOXIC_HI, C_TOXIC)

	Parts.AddRoyalCape(ctx, C_DARK, C_PLAGUE_DK, C_BONE, C_TOXIC, true)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Necro",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_IRON,
		TrimCol = C_BONE,
		GlowCol = C_TOXIC,
		CoreCol = C_TOXIC_HI,
	})
	Parts.AddArticulatedWings(ctx, C_DARK, C_BONE, C_TOXIC, C_PLAGUE_DK, true, 0.96)
	Parts.AddOrbitingCrystals(ctx, C_TOXIC, C_TOXIC_HI, C_BONE, 9.6, "Ghost")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(-5), 0),
		RightShoulder = CFrame.Angles(math.rad(46), math.rad(12), math.rad(-16)),
		LeftShoulder = CFrame.Angles(math.rad(16), math.rad(-6), math.rad(12)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-7), math.rad(-5)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(7), math.rad(5)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "PlagueLordMorbus")
	return model
end

-- ============================================================
-- 13. VALKYRIE REGINA (Cart 3 #3) — Matches ValkyrieRegina.png 1:1!
-- ============================================================
function Cart3.BuildValkyrieRegina(): Model
	local C_WHITE     = Color3.fromRGB(248, 246, 242)  -- Radiant pearl-white Valkyrie plate
	local C_GOLD      = Color3.fromRGB(244, 192, 52)   -- Celestial angel gold
	local C_GOLD_HI   = Color3.fromRGB(255, 238, 128)  -- Luminous holy gold Neon
	local C_CRIMSON   = Color3.fromRGB(168, 26, 36)    -- Royal crimson inner cape
	local C_BLOND     = Color3.fromRGB(244, 198, 72)   -- Braided golden blond hair
	local C_DARK      = Color3.fromRGB(78, 56, 34)

	local ctx = Rig.CreateContext("Leader_ValkyrieRegina", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 0.98,
		DepthScale = 0.98,
		ArmX = 6.45,
		LegX = 2.1,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_WHITE
	ctx.LeftArm.Color = C_WHITE
	ctx.RightLeg.Color = C_WHITE
	ctx.LeftLeg.Color = C_WHITE

	-- Gorgeous Angelic Valkyrie Queen Face (radiant golden eyes, winged lashes, bright royal smile, braided blond hair!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Queen",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_GOLD_HI,
		EyeGlow = true,
		LipColor = Color3.fromRGB(232, 108, 114),
		HairColor = C_BLOND,
		HairAccent = Color3.fromRGB(255, 224, 118),
		BrowColor = Color3.fromRGB(168, 118, 28),
		HasEarrings = false,
	})

	-- Winged Golden Valkyrie Tiara-Helm!
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD, C_GOLD_HI, Color3.fromRGB(255, 254, 218), false, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(ctx.Head, "ValkHelmWing1_" .. s, 1.15, 4.4, 0.52, CFrame.new(s * 2.85, 21.8, 0.2) * CFrame.Angles(0, 0, s * math.rad(-32)), C_GOLD_HI)
		ctx:PointedSpike(ctx.Head, "ValkHelmWing2_" .. s, 0.95, 3.3, 0.45, CFrame.new(s * 3.35, 20.9, 0.35) * CFrame.Angles(0, 0, s * math.rad(-48)), C_WHITE)
	end

	-- Radiant Pearl-White & Gold Valkyrie Gown-Armor + Winged Golden Boots!
	Parts.AddQueenBody(ctx, C_WHITE, Color3.fromRGB(255, 252, 240), C_CRIMSON, C_GOLD, C_GOLD_HI, Parts.SKIN_YELLOW)
	Parts.AddQueenBoots(ctx, C_GOLD, C_GOLD_HI, C_WHITE, C_DARK)
	Parts.AddArmArmor(ctx, C_WHITE, C_GOLD_HI, C_GOLD, C_GOLD_HI, C_GOLD, "Winged")

	-- Left Hand: Towering Radiant Golden Valkyrie Spear!
	local spGrip = CFrame.new(-ctx.ArmX, 8.4, -1.5) * CFrame.Angles(math.rad(-16), 0, math.rad(10))
	ctx:Cylinder(ctx.LeftArm, "ValkShaft", 21.5, 0.78, 0.78, spGrip * CFrame.new(0, 5.2, 0) * CFrame.Angles(0, 0, math.rad(90)), C_GOLD)
	ctx:PointedSpike(ctx.LeftArm, "ValkSpearHead", 2.35, 5.8, 0.85, spGrip * CFrame.new(0, 16.0, 0), C_GOLD_HI, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(ctx.LeftArm, "ValkSpearWing_" .. s, 1.05, 2.5, 0.55, spGrip * CFrame.new(0, 15.2, s * 1.35) * CFrame.Angles(s * math.rad(42), 0, 0), C_GOLD)
	end

	-- Right Arm: Sculpted Golden Winged Star Kite Shield!
	local shCF = CFrame.new(ctx.ArmX + 2.35, 9.5, -1.2) * CFrame.Angles(0, math.rad(-18), 0)
	ctx:Block(ctx.RightArm, "ValkShieldBody", Vector3.new(0.85, 6.2, 5.0), shCF, C_GOLD)
	ctx:PointedSpike(ctx.RightArm, "ValkShieldTip", 0.85, 2.6, 5.0, shCF * CFrame.new(0, -3.1, 0) * CFrame.Angles(math.rad(180), 0, 0), C_GOLD)
	Parts.AddSunMedallion(ctx, ctx.RightArm, "ValkShieldStar", shCF * CFrame.new(0.55, 0.2, 0) * CFrame.Angles(0, math.rad(-90), 0), 1.35, C_GOLD_HI, C_GOLD_HI, Color3.fromRGB(255, 255, 232), 6)

	-- Moving Back Ornaments: Royal Crimson-Gold Cape + Golden Solar Halo Circle + MASSIVE Articulated Angel Wings + Orbiting Golden Crystals!
	Parts.AddRoyalCape(ctx, C_CRIMSON, Color3.fromRGB(118, 16, 22), C_GOLD, C_GOLD_HI, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 8.4,
		InnerRadius = 5.2,
		FrameCol = C_GOLD,
		TrimCol = C_WHITE,
		GlowCol = C_GOLD_HI,
		CoreCol = Color3.fromRGB(255, 255, 232),
	})
	Parts.AddArticulatedWings(ctx, C_GOLD, C_GOLD_HI, C_WHITE, C_GOLD_HI, false, 1.18)
	Parts.AddOrbitingCrystals(ctx, Color3.fromRGB(255, 255, 232), C_GOLD_HI, C_GOLD, 9.6, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(5), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(-5), 0),
		RightShoulder = CFrame.Angles(math.rad(22), math.rad(12), math.rad(-14)),
		LeftShoulder = CFrame.Angles(math.rad(36), math.rad(-8), math.rad(14)),
		RightHip = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-3)),
		LeftHip = CFrame.Angles(math.rad(2), math.rad(5), math.rad(3)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "ValkyrieRegina")
	return model
end

-- ============================================================
-- 14. LUNAR EMPRESS SELENE (Cart 3 #4 — 1% CHASE!) — Matches LunarEmpressSelene.png 1:1!
-- ============================================================
function Cart3.BuildLunarEmpressSelene(): Model
	local C_INDIGO    = Color3.fromRGB(46, 52, 98)     -- Starry midnight-blue celestial gown
	local C_SILVER    = Color3.fromRGB(212, 224, 244)  -- Polished lunar silver plates
	local C_DARK      = Color3.fromRGB(24, 28, 56)     -- Deep night sky
	local C_GOLD_PALE = Color3.fromRGB(242, 212, 134)  -- Pale champagne-gold crescent tiara
	local C_MOON_GLOW = Color3.fromRGB(168, 226, 255)  -- Luminous moonlight blue Neon
	local C_MOON_HI   = Color3.fromRGB(238, 250, 255)  -- Pure full-moon white glow
	local C_HAIR      = Color3.fromRGB(26, 30, 52)     -- Silky midnight-navy flowing hair

	local ctx = Rig.CreateContext("Leader_LunarEmpressSelene", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 0.96,
		DepthScale = 0.96,
		ArmX = 6.35,
		LegX = 2.05,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_INDIGO
	ctx.LeftArm.Color = C_INDIGO
	ctx.RightLeg.Color = C_DARK
	ctx.LeftLeg.Color = C_DARK

	-- Gorgeous Celestial Moon Queen Face (glowing moonlight-blue eyes, winged lashes, gentle smile, starry midnight hair!)
	Parts.AddRobloxianHead(ctx, {
		Mode = "Queen",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_MOON_GLOW,
		EyeGlow = true,
		LipColor = Color3.fromRGB(216, 98, 128),
		HairColor = C_HAIR,
		HairAccent = Color3.fromRGB(64, 78, 128),
		HasEarrings = true,
		EarringColor = C_MOON_HI,
	})

	-- Tall Champagne-Gold Crescent Crown + Floating Glowing Star-Moon Halo!
	Parts.AddRoyalCrown(ctx, 20.65, C_SILVER, C_GOLD_PALE, C_MOON_HI, false, true)
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "LunarHalo_" .. h, Vector3.new(0.36, 0.28, 1.95), CFrame.new(math.cos(ang) * 3.7, 25.4, math.sin(ang) * 3.7) * CFrame.Angles(0, -ang, 0), C_MOON_GLOW, true, false)
	end

	Parts.AddQueenBody(ctx, C_INDIGO, C_SILVER, C_DARK, C_SILVER, C_MOON_GLOW, Parts.SKIN_YELLOW)
	Parts.AddQueenBoots(ctx, C_SILVER, C_MOON_HI, C_GOLD_PALE, C_DARK)
	Parts.AddArmArmor(ctx, C_SILVER, C_INDIGO, C_SILVER, C_MOON_GLOW, Parts.SKIN_YELLOW, "Winged")

	-- Right Hand: Silver Crescent Moon Staff holding a glowing Full Moon!
	local stGrip = CFrame.new(ctx.ArmX, 8.6, -1.5) * CFrame.Angles(math.rad(-14), 0, math.rad(-8))
	Parts.AddMagicStaff(ctx, ctx.RightArm, stGrip, C_SILVER, C_MOON_HI, C_MOON_GLOW, C_MOON_HI, "CrescentMoon")

	-- Left Hand: Levitating Miniature Full Moon Sphere!
	local moonHub = Parts.CreateAnimatedHub(ctx, ctx.LeftArm, "FloatOrbHub", "FloatOrbMotor", Vector3.new(-ctx.ArmX, 6.6, -1.6))
	local moonBall = Instance.new("Part")
	moonBall.Name = "FloatingFullMoon"
	moonBall.Shape = Enum.PartType.Ball
	moonBall.Size = Vector3.new(3.1, 3.1, 3.1)
	moonBall.CFrame = CFrame.new(-ctx.ArmX, 6.6, -1.6)
	Rig.StylePart(moonBall, C_MOON_HI, true, false, ctx.ActiveMV)
	moonBall.Parent = ctx.Model
	ctx:Register(moonHub, moonBall)

	-- Moving Back Ornaments: Starry Silver-Indigo Cape + Rotating Celestial Crescent Circle + Moonlight Silver Wings + Orbiting Moons!
	Parts.AddRoyalCape(ctx, C_INDIGO, C_DARK, C_SILVER, C_MOON_GLOW, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Crescent",
		OuterRadius = 8.6,
		InnerRadius = 5.4,
		FrameCol = C_INDIGO,
		TrimCol = C_SILVER,
		GlowCol = C_MOON_GLOW,
		CoreCol = C_MOON_HI,
	})
	Parts.AddArticulatedWings(ctx, C_INDIGO, C_SILVER, C_MOON_HI, C_MOON_GLOW, true, 1.02)
	Parts.AddOrbitingCrystals(ctx, C_MOON_HI, C_MOON_GLOW, C_GOLD_PALE, 9.6, "Planet")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-4), 0),
		Neck = CFrame.Angles(math.rad(1), math.rad(4), 0),
		RightShoulder = CFrame.Angles(math.rad(14), math.rad(6), math.rad(-12)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-12), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-3)),
		LeftHip = CFrame.Angles(math.rad(2), math.rad(5), math.rad(3)),
	}, Vector3.zero, 0, "Shoot")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "LunarEmpressSelene")
	return model
end

-- ============================================================
-- 15. DRACO REX AURELIUS (Cart 3 #5 — 0.5% ULTIMATE CHASE!) — Matches dracoRexAurelius.png 1:1!
-- ============================================================
function Cart3.BuildDracoRexAurelius(): Model
	local C_GOLD      = Color3.fromRGB(246, 192, 44)   -- Imperial golden dragon armor
	local C_GOLD_DEEP = Color3.fromRGB(196, 134, 22)   -- Beveled dragon-scale gold
	local C_CRIMSON   = Color3.fromRGB(172, 26, 26)    -- Royal crimson scale lining & cape
	local C_DARK      = Color3.fromRGB(58, 32, 22)
	local C_FIRE_GLOW = Color3.fromRGB(255, 132, 24)   -- Blazing dragonfire Neon
	local C_FIRE_HI   = Color3.fromRGB(255, 232, 92)

	local ctx = Rig.CreateContext("Leader_DracoRexAurelius", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 1.18,
		DepthScale = 1.14,
		ArmX = 7.55,
		LegX = 2.48,
	})
	ctx.Torso.Color = C_DARK
	ctx.RightArm.Color = C_DARK
	ctx.LeftArm.Color = C_DARK
	ctx.RightLeg.Color = C_DARK
	ctx.LeftLeg.Color = C_DARK

	Parts.AddRobloxianHead(ctx, {
		Mode = "King",
		SkinColor = Parts.SKIN_YELLOW,
		EyeColor = C_FIRE_GLOW,
		EyeGlow = true,
		BrowColor = Color3.fromRGB(156, 72, 16),
	})
	-- Golden Dragon Open-Faced Helm + Curved Golden Dragon Horns + Floating Flame Halo!
	ctx:Block(ctx.Head, "DracoHelmBack", Vector3.new(5.1, 4.7, 2.3), CFrame.new(0, 18.5, 1.4), C_GOLD)
	ctx:Block(ctx.Head, "DracoHelmBrow", Vector3.new(5.3, 0.85, 5.0), CFrame.new(0, 19.9, 0.1), C_GOLD)
	Parts.AddRoyalCrown(ctx, 20.65, C_GOLD_DEEP, C_GOLD, C_FIRE_GLOW, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(ctx.Head, "DracoCheek_" .. s, Vector3.new(0.8, 3.0, 2.4), CFrame.new(s * 2.4, 17.9, -0.6), C_GOLD)
		-- Curved Majestic Golden Dragon Horns!
		ctx:PointedSpike(ctx.Head, "DracoHorn_" .. s, 1.25, 4.8, 1.25, CFrame.new(s * 2.65, 21.8, 0.25) * CFrame.Angles(math.rad(-14), 0, s * math.rad(-26)), C_GOLD_DEEP)
	end
	for h = 1, 12 do
		local ang = (h - 1) * (math.pi * 2 / 12)
		ctx:Block(ctx.Head, "DracoHalo_" .. h, Vector3.new(0.45, 0.34, 1.75), CFrame.new(math.cos(ang) * 3.1, 25.0, math.sin(ang) * 3.1) * CFrame.Angles(0, -ang, 0), C_FIRE_GLOW, true, false)
	end

	Parts.AddKingArmor(ctx, C_GOLD, C_GOLD_DEEP, C_DARK, C_FIRE_HI, C_FIRE_GLOW, C_CRIMSON, "Sun")
	Parts.AddArmArmor(ctx, C_GOLD, C_GOLD_DEEP, C_FIRE_HI, C_FIRE_GLOW, C_GOLD, "Spiked")

	-- Right Hand: Blazing Golden Dragonflame Greatsword!
	local swGrip = CFrame.new(ctx.ArmX, 8.2, -1.6) * CFrame.Angles(math.rad(-48), math.rad(10), math.rad(8))
	Parts.AddGreatsword(ctx, ctx.RightArm, swGrip, C_GOLD_DEEP, C_GOLD, C_FIRE_GLOW, C_FIRE_HI)

	-- Left Hand: Swirling Golden Dragonfire Claw Orb!
	Parts.AddHandOrb(ctx, ctx.LeftArm, Vector3.new(-ctx.ArmX, 6.2, -1.8), C_FIRE_HI, C_FIRE_GLOW)

	-- Moving Back Ornaments: Imperial Crimson-Gold Cape + Blazing Dragon Solar Circle + HUGE Articulated Golden-Red Dragon Wings + Orbiting Fire Crystals!
	Parts.AddRoyalCape(ctx, C_CRIMSON, Color3.fromRGB(112, 16, 18), C_GOLD, C_FIRE_GLOW, false)
	Parts.AddRotatingMagicCircle(ctx, {
		Style = "Sun",
		OuterRadius = 8.8,
		InnerRadius = 5.5,
		FrameCol = C_GOLD_DEEP,
		TrimCol = C_GOLD,
		GlowCol = C_FIRE_GLOW,
		CoreCol = C_FIRE_HI,
	})
	Parts.AddArticulatedWings(ctx, C_GOLD_DEEP, C_GOLD, C_CRIMSON, C_FIRE_GLOW, true, 1.18)
	Parts.AddOrbitingCrystals(ctx, C_FIRE_HI, C_FIRE_GLOW, C_GOLD, 10.0, "Crystal")

	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-6), 0),
		Neck = CFrame.Angles(math.rad(2), math.rad(6), 0),
		RightShoulder = CFrame.Angles(math.rad(34), math.rad(8), math.rad(-16)),
		LeftShoulder = CFrame.Angles(math.rad(42), math.rad(-14), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-8), math.rad(-6)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(8), math.rad(6)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "DracoRexAurelius")
	return model
end

return Cart3
