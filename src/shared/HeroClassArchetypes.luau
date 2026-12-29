--!strict
-- HeroClassArchetypes.luau
-- Complete AAA Library of Class Archetype Standards (matching Knight & Tank Gold Standards at 230-295 parts!):
--   3. Knight (Sword + Shield)
--   4. Archer (FULL Knight Base + Armored Ranger Hood-Helm + Quiver/Cape + Recurve Bow w/ Glowing Beam String)
--   5. Crossbow Archer (FULL Knight Base + Winged Marksman Helm + Bolt Quiver/Cape + Heavy Crossbow w/ Glowing Beam String)
--   6. Witch (Mystical Female Priestess — Full 3-Tier Dome Shoulders + Bell Sleeves + Flared Robe + Stole + Hair/Mitre + Sunburst Halo & Wings + Ring/Crystal Staff w/ Magic Energy Stream)
--   7. Wizard (Original Mystical Asian Elder Sage — Full 3-Tier Dome Shoulders + Wide Kimono Bell Sleeves + Conical Hat + Layered White Beard + Drooping Moustache + Obi + Geta Sandals + Celestial Dharma Wheel & Wings + Energy Orb Staff w/ Magic Energy Stream)

local HeroKit = require(script.Parent.HeroKit)

local HeroClassArchetypes = {}

export type BuildOptions = {
	Rarity: string?,
	ApplyScale025: boolean?,
	BasePosition: Vector3?,
	FacingYawDeg: number?,
}

-- Helper: True Rounded Robloxian Head (`SpecialMesh.MeshType.Head`) + Crisp Unclipped Face (Eye/Brow/Mouth @ Z=-2.72..-2.86!)
local function buildOpenRobloxianHead(
	ctx: HeroKit.RigContext,
	pal: HeroKit.RarityPalette,
	faceStyle: ("Neutral" | "Feminine" | "Elder")
)
	local head = ctx.Head
	local headMeshPart = Instance.new("Part")
	headMeshPart.Name = "RobloxianHead"
	headMeshPart.Size = Vector3.new(5.0, 5.0, 5.0)
	headMeshPart.CFrame = CFrame.new(0, 18.6, 0)
	headMeshPart.Color = pal.Skin
	headMeshPart.Material = Enum.Material.SmoothPlastic
	headMeshPart.Anchored = true
	headMeshPart.CanCollide = false
	headMeshPart.CanTouch = false
	headMeshPart.Massless = true
	local sm = Instance.new("SpecialMesh")
	sm.MeshType = Enum.MeshType.Head
	sm.Scale = Vector3.new(1.18, 1.12, 1.18)
	sm.Parent = headMeshPart
	headMeshPart.Parent = ctx.Model
	ctx:Register(head, headMeshPart)

	local eyeCol = Color3.fromRGB(18, 18, 24)
	local mouthCol = Color3.fromRGB(36, 24, 24)
	if faceStyle == "Feminine" then
		ctx:Block(head, "EyeL", Vector3.new(0.72, 0.92, 0.44), CFrame.new(-1.02, 18.92, -2.72), eyeCol, false, false)
		ctx:Block(head, "EyeR", Vector3.new(0.72, 0.92, 0.44), CFrame.new(1.02, 18.92, -2.72), eyeCol, false, false)
		ctx:Block(head, "LashL", Vector3.new(0.96, 0.24, 0.44), CFrame.new(-1.12, 19.38, -2.74) * CFrame.Angles(0, 0, math.rad(10)), eyeCol, false, false)
		ctx:Block(head, "LashR", Vector3.new(0.96, 0.24, 0.44), CFrame.new(1.12, 19.38, -2.74) * CFrame.Angles(0, 0, math.rad(-10)), eyeCol, false, false)
		ctx:Block(head, "BrowL", Vector3.new(1.12, 0.22, 0.44), CFrame.new(-1.05, 19.72, -2.76) * CFrame.Angles(0, 0, math.rad(8)), Color3.fromRGB(48, 34, 28), false, false)
		ctx:Block(head, "BrowR", Vector3.new(1.12, 0.22, 0.44), CFrame.new(1.05, 19.72, -2.76) * CFrame.Angles(0, 0, math.rad(-8)), Color3.fromRGB(48, 34, 28), false, false)
		ctx:Block(head, "Mouth", Vector3.new(1.22, 0.26, 0.48), CFrame.new(0, 17.58, -2.84), Color3.fromRGB(145, 58, 62), false, false)
	elseif faceStyle == "Elder" then
		ctx:Block(head, "EyeL", Vector3.new(0.82, 0.56, 0.44), CFrame.new(-1.02, 18.85, -2.72), eyeCol, false, false)
		ctx:Block(head, "EyeR", Vector3.new(0.82, 0.56, 0.44), CFrame.new(1.02, 18.85, -2.72), eyeCol, false, false)
		local whiteHair = Color3.fromRGB(246, 248, 252)
		ctx:Block(head, "SageBrowL", Vector3.new(1.55, 0.44, 0.55), CFrame.new(-1.05, 19.50, -2.84) * CFrame.Angles(0, 0, math.rad(-10)), whiteHair, false, false)
		ctx:Block(head, "SageBrowR", Vector3.new(1.55, 0.44, 0.55), CFrame.new(1.05, 19.50, -2.84) * CFrame.Angles(0, 0, math.rad(10)), whiteHair, false, false)
		ctx:Wedge(head, "SageBrowTipL", Vector3.new(0.45, 0.44, 0.72), CFrame.new(-2.05, 19.58, -2.80) * CFrame.Angles(0, math.rad(90), math.rad(12)), whiteHair, false, false)
		ctx:Wedge(head, "SageBrowTipR", Vector3.new(0.45, 0.44, 0.72), CFrame.new(2.05, 19.58, -2.80) * CFrame.Angles(0, math.rad(-90), math.rad(-12)), whiteHair, false, false)
	else
		ctx:Block(head, "EyeL", Vector3.new(0.76, 0.88, 0.44), CFrame.new(-1.02, 18.95, -2.72), eyeCol, false, false)
		ctx:Block(head, "EyeR", Vector3.new(0.76, 0.88, 0.44), CFrame.new(1.02, 18.95, -2.72), eyeCol, false, false)
		ctx:Block(head, "BrowL", Vector3.new(1.22, 0.32, 0.44), CFrame.new(-1.02, 19.65, -2.76) * CFrame.Angles(0, 0, math.rad(-12)), Color3.fromRGB(32, 24, 20), false, false)
		ctx:Block(head, "BrowR", Vector3.new(1.22, 0.32, 0.44), CFrame.new(1.02, 19.65, -2.76) * CFrame.Angles(0, 0, math.rad(12)), Color3.fromRGB(32, 24, 20), false, false)
		ctx:Block(head, "Mouth", Vector3.new(1.42, 0.32, 0.48), CFrame.new(0, 17.55, -2.84), mouthCol, false, false)
	end
end

-- Helper: Quiver + Short Armored Ranger Cloak mounted cleanly on Knight Backplate (for Archer & Crossbow!)
local function buildKnightRangerQuiverAndCloak(ctx: HeroKit.RigContext, pal: HeroKit.RarityPalette, isCrossbow: boolean)
	local torso = ctx.Torso
	-- Short Gold-Bordered Ranger Cape draping cleanly off the Knight Backplate
	local capeCF = CFrame.new(0, 10.6, 2.95) * CFrame.Angles(math.rad(14), 0, 0)
	ctx:Block(torso, "ShortCapeBody", Vector3.new(7.4, 8.6, 0.36), capeCF, pal.Dark, false, true)
	ctx:Block(torso, "ShortCapeTrimL", Vector3.new(0.36, 8.6, 0.44), capeCF * CFrame.new(-3.68, 0, 0.04), pal.Accent, false, false)
	ctx:Block(torso, "ShortCapeTrimR", Vector3.new(0.36, 8.6, 0.44), capeCF * CFrame.new(3.68, 0, 0.04), pal.Accent, false, false)
	ctx:Block(torso, "ShortCapeGoldHem", Vector3.new(7.7, 0.36, 0.46), capeCF * CFrame.new(0, -4.25, 0.04), pal.Accent, false, false)

	-- Cylindrical Quiver strapped diagonally on Back packed with 4 Fletched Arrows/Bolts!
	local qCF = CFrame.new(-1.35, 13.55, 3.65) * CFrame.Angles(math.rad(14), 0, math.rad(-26))
	local qLen = if isCrossbow then 5.4 else 6.8
	ctx:Cylinder(torso, "QuiverTube", qLen, 2.25, 2.25, qCF * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	ctx:Cylinder(torso, "QuiverRimTop", 0.50, 2.52, 2.52, qCF * CFrame.new(0, qLen * 0.5 - 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(torso, "QuiverBandMid", 0.38, 2.40, 2.40, qCF * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)

	local arrowOffsets = {
		Vector2.new(-0.48, 0.42),
		Vector2.new(0.48, 0.42),
		Vector2.new(-0.48, -0.42),
		Vector2.new(0.48, -0.42),
	}
	for aIdx, off in ipairs(arrowOffsets) do
		local aBase = qCF * CFrame.new(off.X, qLen * 0.5 + 1.15, off.Y)
		ctx:Cylinder(torso, "QuiverArrowShaft_" .. aIdx, 2.6, 0.24, 0.24, aBase * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		ctx:Wedge(torso, "QuiverArrowFletch_" .. aIdx, Vector3.new(0.16, 1.15, 0.65), aBase * CFrame.new(0, 0.95, 0.22), pal.Base, false, false)
	end
end

-- Helper: Mystical Grand Bell Sleeve Flare layered cleanly below the 3-Tier CSG Dome Shoulder!
-- Matches the massive mystical bell sleeves seen in BOTH reference images (uploaded_media_0 & uploaded_media_1)!
local function buildMysticalBellCuff(ctx: HeroKit.RigContext, arm: BasePart, pal: HeroKit.RarityPalette, side: number)
	local tag = if side < 0 then "L" else "R"
	local ax = side * ctx.ArmX
	-- Dramatic flared mystical bell cuff flaring wide downward over the forearm!
	ctx:Wedge(arm, "BellFlareOuter_" .. tag, Vector3.new(4.6, 4.0, 1.85), CFrame.new(ax + side * 2.55, 10.15, 0) * CFrame.Angles(0, math.rad(-side * 90), 0), pal.Base, false, true)
	ctx:Wedge(arm, "BellFlareFront_" .. tag, Vector3.new(4.8, 4.0, 1.45), CFrame.new(ax + side * 0.25, 10.15, -2.35), pal.Base, false, true)
	ctx:Wedge(arm, "BellFlareBack_" .. tag, Vector3.new(4.8, 4.0, 1.45), CFrame.new(ax + side * 0.25, 10.15, 2.35) * CFrame.Angles(0, math.rad(180), 0), pal.Base, false, true)
	ctx:Block(arm, "BellGoldHem_" .. tag, Vector3.new(5.85, 0.52, 5.85), CFrame.new(ax + side * 0.45, 8.22, 0), pal.Accent, false, false)
	ctx:Block(arm, "BellDarkTrim_" .. tag, Vector3.new(5.65, 0.42, 5.65), CFrame.new(ax + side * 0.45, 8.68, 0), pal.Dark, false, false)
end

-- ============================================================================
-- 3. KNIGHT (SWORD + SHIELD STANDARD)
-- ============================================================================
function HeroClassArchetypes.BuildKnightSwordShield(opts: BuildOptions?): Model
	local pal = HeroKit.Palettes.Get(if opts and opts.Rarity then opts.Rarity else "Divine")
	local doScale = if opts and opts.ApplyScale025 ~= nil then opts.ApplyScale025 else true
	local ctx = HeroKit.Rig.CreateContext("Knight_SwordShield", pal.Dark, { ApplyScale025 = doScale })

	HeroKit.Body.BuildFullKnightBody(ctx, pal, { FrontPlastronFramed = true, HasTassets = true })
	HeroKit.Emblem.BuildSunburst3D(ctx, ctx.Torso, pal, CFrame.new(0, 13.35, -3.02), 1.0, "ChestSun", 12)
	HeroKit.Helm.BuildGreathelm(ctx, pal, { HasCrown = true, Crest = "SideWings", EyeGlow = true })

	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, -1, { CounterPitchDeg = -20, Layers = 3, Ornament = "TwinSpikes" })
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, 1, { CounterPitchDeg = -26, Layers = 3, Ornament = "TwinSpikes" })

	HeroKit.Weapons.BuildKnightSword(ctx, ctx.RightArm, pal, CFrame.new(6.35, 7.75, -1.15) * CFrame.Angles(math.rad(-44), 0, math.rad(-4)), 11.4)
	HeroKit.Weapons.BuildKnightKiteShield(ctx, ctx.LeftArm, pal, CFrame.new(-7.45, 9.55, -2.45) * CFrame.Angles(math.rad(-22), math.rad(22), math.rad(4)))

	return ctx:Finalize({
		RightShoulder = CFrame.Angles(math.rad(32), math.rad(-4), math.rad(5)),
		LeftShoulder = CFrame.Angles(math.rad(24), math.rad(14), math.rad(-8)),
		RightHip = CFrame.Angles(math.rad(-3), 0, math.rad(2)),
		LeftHip = CFrame.Angles(math.rad(3), 0, math.rad(-2)),
	}, opts and opts.BasePosition, opts and opts.FacingYawDeg)
end

-- ============================================================================
-- 4. ARCHER (FULL KNIGHT BASE + ARMORED RANGER HOOD-HELM + QUIVER + RECURVE BOW!)
-- ============================================================================
function HeroClassArchetypes.BuildArcherBow(opts: BuildOptions?): Model
	local pal = HeroKit.Palettes.Get(if opts and opts.Rarity then opts.Rarity else "Divine")
	local doScale = if opts and opts.ApplyScale025 ~= nil then opts.ApplyScale025 else true
	local ctx = HeroKit.Rig.CreateContext("Archer_Bow", pal.Dark, { ApplyScale025 = doScale })

	-- 1. FULL BADASS KNIGHT BASE BODY + 3D SUNBURST EMBLEM + FULL 3-TIER CSG DOME SHOULDERS!
	HeroKit.Body.BuildFullKnightBody(ctx, pal, { FrontPlastronFramed = true, HasTassets = true })
	HeroKit.Emblem.BuildSunburst3D(ctx, ctx.Torso, pal, CFrame.new(0, 13.35, -3.02), 1.0, "ChestSun", 12)
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, -1, { CounterPitchDeg = -64, Layers = 3, Ornament = "WingFins" })
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, 1, { CounterPitchDeg = -34, Layers = 3, Ornament = "WingFins" })

	-- 2. SWAPPED HELMET: Badass Armored Ranger Hood-Helm + Gold Visor Brow + Twin Ranger Feathers!
	buildOpenRobloxianHead(ctx, pal, "Neutral")
	local head = ctx.Head
	local hoodBall = Instance.new("Part")
	hoodBall.Shape = Enum.PartType.Ball
	hoodBall.Size = Vector3.new(6.8, 6.4, 7.2)
	hoodBall.CFrame = CFrame.new(0, 18.85, 0.45)
	local hoodFaceCut = Instance.new("Part")
	hoodFaceCut.Size = Vector3.new(5.1, 4.9, 5.5)
	hoodFaceCut.CFrame = CFrame.new(0, 18.30, -2.55)
	local hoodBotCut = Instance.new("Part")
	hoodBotCut.Size = Vector3.new(8.5, 4.0, 8.5)
	hoodBotCut.CFrame = CFrame.new(0, 14.25, 0.45)
	ctx:CSGSubtract(head, "ArmoredHoodCSG", hoodBall, { hoodFaceCut, hoodBotCut }, pal.Base, false, true)

	ctx:Wedge(head, "HoodPeakFront", Vector3.new(5.2, 1.55, 2.75), CFrame.new(0, 21.85, -2.35), pal.Base, false, false)
	ctx:Block(head, "HoodGoldBrow", Vector3.new(6.15, 0.55, 0.85), CFrame.new(0, 20.85, -3.05), pal.Accent, false, false)
	ctx:Block(head, "HoodBrowGem", Vector3.new(0.85, 0.85, 0.52), CFrame.new(0, 21.15, -3.45) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 5, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(head, "HoodArmorCheek_" .. s, Vector3.new(0.75, 5.1, 2.35), CFrame.new(s * 2.95, 18.45, -1.65), pal.Base, false, false)
		ctx:Block(head, "HoodGoldBorder_" .. s, Vector3.new(0.40, 5.1, 0.48), CFrame.new(s * 3.15, 18.45, -2.75), pal.Accent, false, false)
	end
	ctx:Wedge(head, "HoodBackTail", Vector3.new(4.6, 2.6, 3.2), CFrame.new(0, 19.8, 4.05) * CFrame.Angles(math.rad(-26), math.rad(180), 0), pal.Base, false, false)
	ctx:PointedSpike(head, "RangerFeatherMain", 1.15, 4.65, 0.42, CFrame.new(-3.45, 20.5, 0.35) * CFrame.Angles(math.rad(-22), math.rad(-15), math.rad(28)), pal.Accent, false)
	ctx:PointedSpike(head, "RangerFeatherSub", 0.78, 3.05, 0.36, CFrame.new(-3.45, 19.9, 0.90) * CFrame.Angles(math.rad(-36), math.rad(-15), math.rad(34)), pal.Base, false)

	-- 3. Short Ranger Cape & Arrow Quiver on Back
	buildKnightRangerQuiverAndCloak(ctx, pal, false)

	-- 4. Grand Layered Recurve Bow + Glowing Beam String + Nocked Arrow!
	HeroKit.Weapons.BuildRecurveBow(ctx, ctx.LeftArm, pal, CFrame.new(-ctx.ArmX - 0.15, 7.65, -1.75) * CFrame.Angles(math.rad(-72), 0, 0))

	return ctx:Finalize({
		LeftShoulder = CFrame.Angles(math.rad(72), math.rad(-4), math.rad(4)),
		RightShoulder = CFrame.Angles(math.rad(42), math.rad(26), math.rad(-12)),
		RightHip = CFrame.Angles(math.rad(-4), 0, math.rad(2)),
		LeftHip = CFrame.Angles(math.rad(4), 0, math.rad(-2)),
	}, opts and opts.BasePosition, opts and opts.FacingYawDeg)
end

-- ============================================================================
-- 5. CROSSBOW ARCHER (FULL KNIGHT BASE + WINGED MARKSMAN HELM + BOLT QUIVER + HEAVY CROSSBOW!)
-- ============================================================================
function HeroClassArchetypes.BuildCrossbowArcher(opts: BuildOptions?): Model
	local pal = HeroKit.Palettes.Get(if opts and opts.Rarity then opts.Rarity else "Divine")
	local doScale = if opts and opts.ApplyScale025 ~= nil then opts.ApplyScale025 else true
	local ctx = HeroKit.Rig.CreateContext("Crossbow_Archer", pal.Dark, { ApplyScale025 = doScale })

	-- 1. FULL BADASS KNIGHT BASE BODY + 3D SUNBURST EMBLEM + FULL 3-TIER CSG DOME SHOULDERS!
	HeroKit.Body.BuildFullKnightBody(ctx, pal, { FrontPlastronFramed = true, HasTassets = true })
	HeroKit.Emblem.BuildSunburst3D(ctx, ctx.Torso, pal, CFrame.new(0, 13.35, -3.02), 1.0, "ChestSun", 12)
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, -1, { CounterPitchDeg = -46, Layers = 3, Ornament = "TwinSpikes" })
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, 1, { CounterPitchDeg = -58, Layers = 3, Ornament = "TwinSpikes" })

	-- 2. SWAPPED HELMET: Badass Armored Winged Marksman Sallet/Crown Helm (Open-Face Armored Warrior!)
	buildOpenRobloxianHead(ctx, pal, "Neutral")
	local head = ctx.Head
	local salletBall = Instance.new("Part")
	salletBall.Shape = Enum.PartType.Ball
	salletBall.Size = Vector3.new(6.35, 4.6, 6.55)
	salletBall.CFrame = CFrame.new(0, 20.25, 0.15)
	local salletCut = Instance.new("Part")
	salletCut.Size = Vector3.new(8.2, 4.2, 8.2)
	salletCut.CFrame = CFrame.new(0, 17.80, 0.15)
	ctx:CSGSubtract(head, "MarksmanHelmDomeCSG", salletBall, { salletCut }, pal.Base, false, true)

	ctx:Cylinder(head, "MarksmanCrownRim", 0.56, 6.48, 6.48, CFrame.new(0, 20.02, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Wedge(head, "MarksmanBrowVisor", Vector3.new(4.4, 0.85, 1.85), CFrame.new(0, 20.15, -3.25), pal.Accent, false, false)
	ctx:Block(head, "MarksmanCrestRidge", Vector3.new(1.15, 0.95, 5.2), CFrame.new(0, 22.15, 0.15), pal.Accent, false, false)
	ctx:Block(head, "MarksmanBrowGem", Vector3.new(0.88, 0.88, 0.48), CFrame.new(0, 21.05, -3.15) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 5, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(head, "MarksmanCheekArmor_" .. s, Vector3.new(0.72, 2.75, 2.45), CFrame.new(s * 2.98, 18.25, -0.35), pal.Base, false, false)
		ctx:Block(head, "MarksmanCheekTrim_" .. s, Vector3.new(0.78, 0.34, 2.55), CFrame.new(s * 3.00, 16.95, -0.35), pal.Accent, false, false)
		ctx:PointedSpike(head, "MarksmanWingA_" .. s, 0.92, 3.85, 0.42, CFrame.new(s * 3.25, 20.35, 0.35) * CFrame.Angles(math.rad(-24), math.rad(s * 16), math.rad(-s * 18)), pal.Accent, false)
		ctx:PointedSpike(head, "MarksmanWingB_" .. s, 0.78, 2.95, 0.38, CFrame.new(s * 3.25, 19.45, 0.90) * CFrame.Angles(math.rad(-42), math.rad(s * 16), math.rad(-s * 22)), pal.Base, false, false)
	end

	-- 3. Short Ranger Cape & Bolt Quiver on Back
	buildKnightRangerQuiverAndCloak(ctx, pal, true)

	-- 4. Heavy Arbalest Crossbow held LEVEL & STRAIGHT FORWARD (-Z)!
	HeroKit.Weapons.BuildHeavyCrossbow(ctx, ctx.RightArm, pal, CFrame.new(ctx.ArmX - 0.75, 7.65, -1.95) * CFrame.Angles(math.rad(-64), math.rad(4), 0))

	return ctx:Finalize({
		RightShoulder = CFrame.Angles(math.rad(64), math.rad(-4), math.rad(-2)),
		LeftShoulder = CFrame.Angles(math.rad(52), math.rad(28), math.rad(8)),
		RightHip = CFrame.Angles(math.rad(-4), 0, math.rad(2)),
		LeftHip = CFrame.Angles(math.rad(4), 0, math.rad(-2)),
	}, opts and opts.BasePosition, opts and opts.FacingYawDeg)
end

-- ============================================================================
-- 6. WITCH (MYSTICAL FEMALE PRIESTESS — Ref #1 Grandeur + Full Dome Shoulders + Bell Sleeves + Wings/Halo + Energy Staff!)
-- ============================================================================
function HeroClassArchetypes.BuildWitchPriestess(opts: BuildOptions?): Model
	local pal = HeroKit.Palettes.Get(if opts and opts.Rarity then opts.Rarity else "Divine")
	local doScale = if opts and opts.ApplyScale025 ~= nil then opts.ApplyScale025 else true
	local ctx = HeroKit.Rig.CreateContext("Witch_Priestess", pal.Dark, { ApplyScale025 = doScale })

	local head = ctx.Head
	local torso = ctx.Torso

	-- 1. Feminine Robloxian Head + Visible Flowing Hair + Royal Gold-Trimmed Mitre/Crown-Veil!
	buildOpenRobloxianHead(ctx, pal, "Feminine")
	local hairCol = Color3.fromRGB(44, 34, 30)
	ctx:Block(head, "HairBangsTop", Vector3.new(4.9, 0.85, 1.05), CFrame.new(0, 20.55, -2.25), hairCol, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(head, "HairSideLock_" .. s, Vector3.new(1.18, 4.75, 1.85), CFrame.new(s * 2.55, 17.85, -1.05), hairCol, false, false)
		ctx:Wedge(head, "HairShoulderCascade_" .. s, Vector3.new(1.25, 2.85, 1.45), CFrame.new(s * 2.45, 14.85, -1.45) * CFrame.Angles(math.rad(180), 0, 0), hairCol, false, false)
	end
	ctx:Block(head, "HairBackFlow", Vector3.new(5.6, 5.8, 1.45), CFrame.new(0, 17.45, 2.25), hairCol, false, false)

	-- Royal Crowned Priestess Mitre & Draped Gold-Trimmed Veil (Ref #1 Inspired!)
	ctx:Cylinder(head, "MitreCrownBand", 0.65, 6.22, 6.22, CFrame.new(0, 20.95, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Wedge(head, "MitreFrontPeak", Vector3.new(5.2, 3.25, 2.45), CFrame.new(0, 22.45, -0.95), pal.Base, false, true)
	ctx:Wedge(head, "MitreBackPeak", Vector3.new(5.2, 3.25, 2.45), CFrame.new(0, 22.45, 1.45) * CFrame.Angles(0, math.rad(180), 0), pal.Base, false, true)
	ctx:PointedSpike(head, "MitreGoldCrest", 4.4, 3.05, 0.42, CFrame.new(0, 21.05, -2.35), pal.Accent, false)
	ctx:Block(head, "MitreFrontGem", Vector3.new(0.95, 0.95, 0.55), CFrame.new(0, 21.15, -3.05) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 5, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(head, "VeilCheekFrame_" .. s, Vector3.new(0.68, 5.2, 2.85), CFrame.new(s * 3.15, 18.25, 0.35), pal.Base, false, false)
		ctx:Block(head, "VeilCheekGold_" .. s, Vector3.new(0.74, 5.2, 0.42), CFrame.new(s * 3.18, 18.25, -1.05), pal.Accent, false, false)
	end
	ctx:Block(head, "VeilBackDrape", Vector3.new(6.4, 6.4, 0.55), CFrame.new(0, 17.65, 3.15) * CFrame.Angles(math.rad(10), 0, 0), pal.Base, false, false)

	-- 2. Grand Layered Embroidered Priestess Bodice + Selendang Stole + Flared Bell Skirt + Stepped Boots!
	ctx:Cylinder(torso, "PriestessGorget", 0.85, 5.5, 5.0, CFrame.new(0, 15.95, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
	ctx:Cylinder(torso, "PriestessGorgetGold", 0.34, 5.8, 5.25, CFrame.new(0, 16.25, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Block(torso, "PriestessBodice", Vector3.new(7.8, 7.6, 4.45), CFrame.new(0, 12.15, 0), pal.Base, false, true)
	ctx:Block(torso, "PriestessWaistSash", Vector3.new(8.45, 1.35, 4.78), CFrame.new(0, 8.65, 0), pal.Dark, false, false)
	ctx:Block(torso, "PriestessSashGoldT", Vector3.new(8.62, 0.28, 4.92), CFrame.new(0, 9.32, 0), pal.Accent, false, false)
	ctx:Block(torso, "PriestessSashGoldB", Vector3.new(8.62, 0.28, 4.92), CFrame.new(0, 7.98, 0), pal.Accent, false, false)
	ctx:Block(torso, "PriestessBeltBuckle", Vector3.new(1.85, 1.45, 0.58), CFrame.new(0, 8.65, -2.55), pal.Accent, false, false)
	ctx:Block(torso, "PriestessBeltGem", Vector3.new(0.85, 0.85, 0.66), CFrame.new(0, 8.65, -2.60) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 5, false)

	-- Gold-Bordered Ceremonial Selendang Stole + Chest Sunburst + Lower Robe Star Medallion (Ref #1 Style!)
	ctx:Block(torso, "SelendangUpper", Vector3.new(4.85, 5.4, 0.56), CFrame.new(0, 12.45, -2.35), pal.Dark, false, true)
	ctx:Block(torso, "SelendangLower", Vector3.new(4.15, 7.3, 0.48), CFrame.new(0, 5.25, -3.28) * CFrame.Angles(math.rad(13), 0, 0), pal.Dark, false, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "SelendangUpperGold_" .. s, Vector3.new(0.36, 5.5, 0.64), CFrame.new(s * 2.48, 12.45, -2.38), pal.Accent, false, false)
		ctx:Block(torso, "SelendangLowerGold_" .. s, Vector3.new(0.36, 7.3, 0.56), CFrame.new(s * 2.12, 5.25, -3.32) * CFrame.Angles(math.rad(13), 0, 0), pal.Accent, false, false)
	end
	ctx:PointedSpike(torso, "SelendangTip", 4.45, 1.55, 0.50, CFrame.new(0, 1.72, -4.12) * CFrame.Angles(math.rad(13), 0, math.rad(180)), pal.Accent, false)
	HeroKit.Emblem.BuildSunburst3D(ctx, torso, pal, CFrame.new(0, 13.15, -2.72), 0.92, "PriestessChestSun", 10)
	-- Second 3D Solar Star Medallion on lower robe front (Ref #1 iconic detail!)
	HeroKit.Emblem.BuildSunburst3D(ctx, torso, pal, CFrame.new(0, 4.95, -3.62) * CFrame.Angles(math.rad(13), 0, 0), 0.72, "PriestessHemSun", 8)

	-- Seamless Multi-Layered Flared Priestess Robe Skirt (Wedge + CornerWedge + Gold Seams + Peplum!)
	local skirtW, skirtD, flareW, flareD = 7.6, 4.6, 1.85, 1.85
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
		ctx:Block(torso, "RobeGoldSeamF_" .. s, Vector3.new(0.30, 7.9, 0.30), CFrame.new(s * (skirtW * 0.5 + flareW * 0.48), 4.12, -(skirtD * 0.5 + flareD * 0.48)) * CFrame.Angles(math.rad(13), 0, math.rad(s * 13)), pal.Accent, false, false)
	end
	local hemW, hemD = skirtW + flareW * 2 + 0.15, skirtD + flareD * 2 + 0.15
	ctx:Block(torso, "RobeHemUnder", Vector3.new(hemW + 0.15, 0.36, hemD + 0.15), CFrame.new(0, 0.18, 0), pal.Dark, false, false)
	ctx:Block(torso, "RobeGoldHemF", Vector3.new(hemW, 0.44, 0.44), CFrame.new(0, 0.54, -hemD * 0.5), pal.Accent, false, false)
	ctx:Block(torso, "RobeGoldHemB", Vector3.new(hemW, 0.44, 0.44), CFrame.new(0, 0.54, hemD * 0.5), pal.Accent, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "RobeGoldHemS_" .. s, Vector3.new(0.44, 0.44, hemD), CFrame.new(s * hemW * 0.5, 0.54, 0), pal.Accent, false, false)
	end
	ctx:Block(torso, "RobePeplumMid", Vector3.new(skirtW + 1.05, 2.25, skirtD + 0.85), CFrame.new(0, 6.95, 0), pal.Base, false, false)
	ctx:Block(torso, "RobePeplumGold", Vector3.new(skirtW + 1.22, 0.34, skirtD + 1.02), CFrame.new(0, 5.85, 0), pal.Accent, false, false)

	-- 3. FULL 3-TIER CSG DOME SHOULDERS + GRAND FLARED MYSTICAL BELL SLEEVES (Ref #1 Style!)
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, -1, { CounterPitchDeg = 4, Layers = 3, Ornament = "None" })
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, 1, { CounterPitchDeg = -26, Layers = 3, Ornament = "None" })
	buildMysticalBellCuff(ctx, ctx.LeftArm, pal, -1)
	buildMysticalBellCuff(ctx, ctx.RightArm, pal, 1)

	-- 4. GRAND MYSTICAL BACK: Radiant CSG Solar Halo + Sweeping 4-Blade Sunburst Wings (Ref #1 Style!)
	HeroKit.Emblem.BuildBackSolarHalo(ctx, pal, 7)
	HeroKit.Emblem.BuildSunburstWings(ctx, pal, 4)

	-- 5. MONUMENTAL PRIESTESS STAFF (Hand-Guard + Spiked CSG Ring + Floating Crystal + Full Magic Energy Stream!)
	HeroKit.Weapons.BuildPriestessStaff(ctx, ctx.RightArm, pal, CFrame.new(ctx.ArmX + 0.55, 7.75, -1.05) * CFrame.Angles(math.rad(-28), 0, math.rad(-4)))

	return ctx:Finalize({
		RightShoulder = CFrame.Angles(math.rad(28), math.rad(-4), math.rad(4)),
		LeftShoulder = CFrame.Angles(math.rad(10), math.rad(10), math.rad(-8)),
	}, opts and opts.BasePosition, opts and opts.FacingYawDeg)
end

-- ============================================================================
-- 7. WIZARD (ORIGINAL MYSTICAL ASIAN ELDER SAGE — Ref #2 Majesty + 100% Original Asian Elder!)
-- ============================================================================
function HeroClassArchetypes.BuildWizardElder(opts: BuildOptions?): Model
	local pal = HeroKit.Palettes.Get(if opts and opts.Rarity then opts.Rarity else "Divine")
	local doScale = if opts and opts.ApplyScale025 ~= nil then opts.ApplyScale025 else true
	local ctx = HeroKit.Rig.CreateContext("Wizard_Elder", pal.Dark, { ApplyScale025 = doScale })

	local head = ctx.Head
	local torso = ctx.Torso
	local whiteHair = Color3.fromRGB(246, 248, 252)

	-- 1. Wise Asian Elder Head + Long 4-Tier Layered White Beard + Wide Drooping Moustache + 6-Tier Conical Hat!
	buildOpenRobloxianHead(ctx, pal, "Elder")
	ctx:Block(head, "MoustacheBridge", Vector3.new(2.35, 0.60, 0.68), CFrame.new(0, 17.80, -2.92), whiteHair, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(head, "MoustacheMid_" .. s, Vector3.new(1.55, 0.58, 0.64), CFrame.new(s * 1.65, 17.50, -2.84) * CFrame.Angles(0, 0, math.rad(-s * 22)), whiteHair, false, false)
		ctx:Block(head, "MoustacheDrop_" .. s, Vector3.new(0.72, 2.75, 0.60), CFrame.new(s * 2.48, 15.90, -2.72) * CFrame.Angles(0, 0, math.rad(-s * 10)), whiteHair, false, false)
		ctx:PointedSpike(head, "MoustacheTip_" .. s, 0.72, 1.55, 0.56, CFrame.new(s * 2.68, 14.55, -2.72) * CFrame.Angles(0, 0, math.rad(180 - s * 8)), whiteHair, false)
	end
	ctx:Block(head, "BeardTier1", Vector3.new(3.95, 1.75, 1.25), CFrame.new(0, 16.50, -2.62), whiteHair, false, true)
	ctx:Block(head, "BeardTier2", Vector3.new(3.45, 1.95, 1.15), CFrame.new(0, 14.85, -2.74), whiteHair, false, true)
	ctx:Block(head, "BeardTier3", Vector3.new(2.65, 1.85, 1.02), CFrame.new(0, 13.15, -2.82), whiteHair, false, false)
	ctx:Block(head, "BeardGoldTie", Vector3.new(2.78, 0.40, 1.12), CFrame.new(0, 12.40, -2.82), pal.Accent, false, false)
	ctx:PointedSpike(head, "BeardTip", 2.55, 2.25, 0.96, CFrame.new(0, 12.20, -2.82) * CFrame.Angles(0, 0, math.rad(180)), whiteHair, false)
	ctx:Block(head, "ElderHairBack", Vector3.new(5.2, 3.8, 1.2), CFrame.new(0, 18.2, 2.3), whiteHair, false, false)
	ctx:Cylinder(head, "ElderHairBun", 1.35, 2.1, 2.1, CFrame.new(0, 18.6, 3.15) * CFrame.Angles(0, math.rad(90), 0), whiteHair, false, false)

	-- Wide 6-Tier Conical Asian Sage Hat (Kasa) with Flush Radial Gold-Bamboo Ribs!
	local hatY = 20.65
	ctx:Cylinder(head, "ConeHatUnder", 0.30, 13.8, 13.8, CFrame.new(0, hatY - 0.18, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
	ctx:Cylinder(head, "ConeHatBrim", 0.44, 14.6, 14.6, CFrame.new(0, hatY + 0.08, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, true)
	ctx:Cylinder(head, "ConeHatTier1", 0.65, 13.0, 13.0, CFrame.new(0, hatY + 0.52, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
	ctx:Cylinder(head, "ConeHatTier2", 0.65, 10.6, 10.6, CFrame.new(0, hatY + 1.08, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
	ctx:Cylinder(head, "ConeHatBand", 0.36, 8.6, 8.6, CFrame.new(0, hatY + 1.52, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
	ctx:Cylinder(head, "ConeHatTier3", 0.65, 7.8, 7.8, CFrame.new(0, hatY + 1.88, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
	ctx:Cylinder(head, "ConeHatTier4", 0.65, 5.4, 5.4, CFrame.new(0, hatY + 2.45, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
	ctx:Cylinder(head, "ConeHatTier5", 0.62, 3.2, 3.2, CFrame.new(0, hatY + 2.98, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:PointedSpike(head, "ConeHatPeak", 2.15, 1.55, 2.15, CFrame.new(0, hatY + 3.28, 0), pal.Accent, false)
	for r = 0, 7 do
		local a = math.rad(r * 45)
		local ribCF = CFrame.new(0, hatY + 1.75, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -3.65) * CFrame.Angles(math.rad(62), 0, 0)
		ctx:Block(head, "ConeHatRib_" .. r, Vector3.new(0.32, 6.8, 0.28), ribCF, pal.Accent, false, false)
	end

	-- 2. Grand Embroidered Crossover Kimono + Prayer Beads (Juzu) + Cloth Obi Sash + Flared Hakama Skirt + Geta Sandals!
	ctx:Block(torso, "KimonoTorsoMain", Vector3.new(8.2, 7.8, 4.55), CFrame.new(0, 12.15, 0), pal.Base, false, true)
	ctx:Block(torso, "KimonoInnerNeck", Vector3.new(3.8, 2.2, 0.55), CFrame.new(0, 15.15, -2.32), pal.Dark, false, false)
	ctx:Block(torso, "KimonoLapelR", Vector3.new(1.25, 6.9, 0.45), CFrame.new(0.88, 12.65, -2.46) * CFrame.Angles(0, 0, math.rad(-26)), pal.Dark, false, false)
	ctx:Block(torso, "KimonoLapelRGold", Vector3.new(0.34, 6.9, 0.52), CFrame.new(0.45, 12.65, -2.50) * CFrame.Angles(0, 0, math.rad(-26)), pal.Accent, false, false)
	ctx:Block(torso, "KimonoLapelL", Vector3.new(1.32, 7.3, 0.52), CFrame.new(-0.78, 12.55, -2.54) * CFrame.Angles(0, 0, math.rad(26)), pal.Dark, false, false)
	ctx:Block(torso, "KimonoLapelLGold", Vector3.new(0.34, 7.3, 0.58), CFrame.new(-0.30, 12.55, -2.58) * CFrame.Angles(0, 0, math.rad(26)), pal.Accent, false, false)

	-- Martial-Sage Prayer Beads (Juzu) around Collar
	for b = -3, 3 do
		local ang = math.rad(b * 22)
		local bead = Instance.new("Part")
		bead.Name = "SageBead_" .. (b + 4)
		bead.Shape = Enum.PartType.Ball
		bead.Size = Vector3.new(0.82, 0.82, 0.82)
		bead.CFrame = CFrame.new(math.sin(ang) * 2.75, 15.05 - math.cos(ang) * 1.15, -2.45 - math.cos(ang) * 0.25)
		HeroKit.Rig.StylePart(bead, if b == 0 then pal.Neon else pal.Accent, b == 0 and pal.Tier >= 5, false, ctx.ActiveMV)
		bead.Parent = ctx.Model
		ctx:Register(torso, bead)
	end

	-- Wide Cloth Obi Sash + Gold Obijime + Tied Knot & Hanging Tails
	ctx:Block(torso, "ObiClothSash", Vector3.new(8.75, 2.25, 4.95), CFrame.new(0, 8.65, 0), pal.Dark, false, true)
	ctx:Block(torso, "ObiGoldCord", Vector3.new(8.92, 0.38, 5.12), CFrame.new(0, 8.65, 0), pal.Accent, false, false)
	ctx:Block(torso, "ObiKnotCenter", Vector3.new(1.75, 1.45, 0.92), CFrame.new(-1.05, 8.55, -2.72), pal.Dark, false, false)
	ctx:Block(torso, "ObiKnotGold", Vector3.new(0.70, 1.52, 1.00), CFrame.new(-1.05, 8.55, -2.76), pal.Accent, false, false)
	ctx:Block(torso, "ObiTailL", Vector3.new(1.15, 4.35, 0.42), CFrame.new(-1.55, 6.05, -2.65) * CFrame.Angles(math.rad(-6), 0, math.rad(-8)), pal.Dark, false, false)
	ctx:Block(torso, "ObiTailR", Vector3.new(1.15, 3.55, 0.42), CFrame.new(-0.48, 6.40, -2.62) * CFrame.Angles(math.rad(-6), 0, math.rad(10)), pal.Dark, false, false)
	ctx:Block(torso, "ObiTailGoldL", Vector3.new(1.22, 0.34, 0.48), CFrame.new(-1.84, 3.95, -2.85) * CFrame.Angles(math.rad(-6), 0, math.rad(-8)), pal.Accent, false, false)
	ctx:Block(torso, "ObiTailGoldR", Vector3.new(1.22, 0.34, 0.48), CFrame.new(-0.18, 4.68, -2.80) * CFrame.Angles(math.rad(-6), 0, math.rad(10)), pal.Accent, false, false)

	-- Layered Kimono / Hakama Skirt with Gold Panel Borders & Embossed Solar Medallion (Ref #2 Robe Contrast!)
	ctx:Block(torso, "KimonoSkirtMain", Vector3.new(8.5, 5.5, 4.85), CFrame.new(0, 5.05, 0), pal.Dark, false, true)
	ctx:Block(torso, "KimonoSkirtCenter", Vector3.new(3.8, 5.45, 5.05), CFrame.new(0, 5.05, -0.08), pal.Base, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "KimonoSkirtGoldBar_" .. s, Vector3.new(0.36, 5.5, 5.12), CFrame.new(s * 1.95, 5.05, -0.08), pal.Accent, false, false)
		ctx:Wedge(torso, "KimonoSideFlare_" .. s, Vector3.new(4.8, 5.45, 1.15), CFrame.new(s * 4.80, 5.05, 0) * CFrame.Angles(0, math.rad(-s * 90), 0), pal.Dark, false, false)
	end
	ctx:Block(torso, "KimonoSkirtHem", Vector3.new(8.8, 0.40, 5.15), CFrame.new(0, 2.38, 0), pal.Accent, false, false)
	-- Embossed 3D Celestial Medallion on front Kimono robe panel
	HeroKit.Emblem.BuildSunburst3D(ctx, torso, pal, CFrame.new(0, 4.75, -2.72), 0.68, "SageRobeCrest", 8)

	-- 3. FULL 3-TIER CSG DOME SHOULDERS + GRAND FLARED KIMONO BELL SLEEVES (Ref #2 Majesty!)
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, -1, { CounterPitchDeg = 4, Layers = 3, Ornament = "None" })
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, 1, { CounterPitchDeg = -24, Layers = 3, Ornament = "None" })
	buildMysticalBellCuff(ctx, ctx.LeftArm, pal, -1)
	buildMysticalBellCuff(ctx, ctx.RightArm, pal, 1)

	-- 4. Traditional Asian Geta Sandals (Cloth Leggings + Wooden Platform + Twin Ha Blocks + Golden V-Straps!)
	for _, side in ipairs({ -1, 1 }) do
		local leg = if side < 0 then ctx.LeftLeg else ctx.RightLeg
		local tag = if side < 0 then "L" else "R"
		local lx = side * ctx.LegX
		ctx:Block(leg, "SageShinWrap_" .. tag, Vector3.new(3.65, 2.05, 3.65), CFrame.new(lx, 2.05, 0), pal.Base, false, false)
		ctx:Block(leg, "SageFoot_" .. tag, Vector3.new(3.45, 0.78, 4.55), CFrame.new(lx, 1.15, -0.55), pal.Skin, false, false)
		ctx:Block(leg, "GetaSole_" .. tag, Vector3.new(4.10, 0.42, 5.45), CFrame.new(lx, 0.68, -0.62), pal.Dark, false, true)
		ctx:Block(leg, "GetaHaFront_" .. tag, Vector3.new(3.95, 0.48, 0.75), CFrame.new(lx, 0.24, -2.05), pal.Dark, false, false)
		ctx:Block(leg, "GetaHaBack_" .. tag, Vector3.new(3.95, 0.48, 0.75), CFrame.new(lx, 0.24, 0.85), pal.Dark, false, false)
		ctx:Block(leg, "GetaStrapL_" .. tag, Vector3.new(0.44, 0.28, 2.70), CFrame.new(lx - 0.78, 1.56, -1.05) * CFrame.Angles(0, math.rad(-26), 0), pal.Accent, false, false)
		ctx:Block(leg, "GetaStrapR_" .. tag, Vector3.new(0.44, 0.28, 2.70), CFrame.new(lx + 0.78, 1.56, -1.05) * CFrame.Angles(0, math.rad(26), 0), pal.Accent, false, false)
	end

	-- 5. GRAND MYSTICAL BACK: Celestial Asian Dharma Wheel Halo (CSG Ring + 8 Sculpted Golden Cogs/Lotus Petals + 3-Blade Wings!)
	local wheelCenter = CFrame.new(0, 17.6, 3.55)
	local wOuter = Instance.new("Part")
	wOuter.Shape = Enum.PartType.Cylinder
	wOuter.Size = Vector3.new(0.62, 13.8, 13.8)
	wOuter.CFrame = wheelCenter * CFrame.Angles(0, math.rad(90), 0)
	local wCut = Instance.new("Part")
	wCut.Shape = Enum.PartType.Cylinder
	wCut.Size = Vector3.new(1.5, 11.6, 11.6)
	wCut.CFrame = wheelCenter * CFrame.Angles(0, math.rad(90), 0)
	ctx:CSGSubtract(torso, "SageDharmaWheelCSG", wOuter, { wCut }, pal.Accent, false, false)

	-- Inner Neon Celestial Ring inside the Dharma Wheel
	local wnOuter = Instance.new("Part")
	wnOuter.Shape = Enum.PartType.Cylinder
	wnOuter.Size = Vector3.new(0.38, 11.65, 11.65)
	wnOuter.CFrame = wheelCenter * CFrame.Angles(0, math.rad(90), 0)
	local wnCut = Instance.new("Part")
	wnCut.Shape = Enum.PartType.Cylinder
	wnCut.Size = Vector3.new(1.5, 10.95, 10.95)
	wnCut.CFrame = wheelCenter * CFrame.Angles(0, math.rad(90), 0)
	ctx:CSGSubtract(torso, "SageDharmaNeonCSG", wnOuter, { wnCut }, pal.Neon, pal.Tier >= 5, false)

	-- 9 Sculpted Golden Celestial Wheel Notches & Lotus Tips along the Upper Arch!
	for i = -4, 4 do
		local ang = math.rad(i * 22)
		local pCF = wheelCenter * CFrame.Angles(0, 0, -ang) * CFrame.new(0, 6.85, 0)
		ctx:Block(torso, "DharmaCog_" .. (i + 5), Vector3.new(1.15, 1.45, 0.58), pCF * CFrame.new(0, 0.65, 0), pal.Accent, false, false)
		if i % 2 == 0 then
			ctx:PointedSpike(torso, "DharmaPetal_" .. (i + 5), 1.05, 1.45, 0.50, pCF * CFrame.new(0, 1.35, 0), pal.Accent, false)
		end
	end
	-- Sweeping 3-Blade Mystical Wings behind lower shoulders
	HeroKit.Emblem.BuildSunburstWings(ctx, pal, 3)

	-- 6. MONUMENTAL WRAPPED SAGE STAFF + HAND-GUARD + LOTUS CRADLE + BLAZING ENERGY ORB + FULL MAGIC STREAM!
	HeroKit.Weapons.BuildSageStaff(ctx, ctx.RightArm, pal, CFrame.new(ctx.ArmX + 0.95, 7.75, -1.15) * CFrame.Angles(math.rad(-26), 0, math.rad(-8)))

	return ctx:Finalize({
		RightShoulder = CFrame.Angles(math.rad(26), math.rad(-4), math.rad(6)),
		LeftShoulder = CFrame.Angles(math.rad(12), math.rad(12), math.rad(-8)),
	}, opts and opts.BasePosition, opts and opts.FacingYawDeg)
end

return HeroClassArchetypes
