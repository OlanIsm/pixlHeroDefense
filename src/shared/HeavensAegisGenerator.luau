--!strict
-- HeavensAegisGenerator.luau
-- Class Archetype Prototype #2: TANK (Divine Sentinel — Heaven's Aegis)
-- Spec:
--  - Badan Knight diperlebar 1.2x (WidthScale = 1.20, DepthScale = 1.16)
--  - Shoulder & pelindung kaki lebih tebel (ThicknessScale = 1.22, LegThicknessScale = 1.18)
--  - Helm tertutup (Closed HeavyFortress Greathelm)
--  - Senjata: War Hammer berbevel, pita emas, & inti menyala + Tower Shield berbingkai dengan emblem timbul
--  - Aura: 100% Creator Store VFX Aura (ReplicatedStorage.VFXAuras.DivineAura), ZERO 3D-block aura!

local HeroKit = require(script.Parent.HeroKit)

local HeavensAegisGenerator = {}

export type BuildOptions = {
	ApplyScale025: boolean?,
	BasePosition: Vector3?,
	FacingYawDeg: number?,
}

local function buildTankWarhammer(ctx: HeroKit.RigContext, pal: HeroKit.RarityPalette)
	local rightArm = ctx.RightArm
	-- Positioned cleanly in the Tank's wider Right Gauntlet (ArmX = 7.45), rotated 90° around Y so the STRIKING FACE points forward (-Z)!
	local hammerOrigin = CFrame.new(ctx.ArmX + 0.35, 7.65, -1.25) * CFrame.Angles(math.rad(-38), math.rad(-6), math.rad(-6)) * CFrame.Angles(0, math.rad(90), 0)

	-- 1. Heavy Faceted Diamond Pommel + Glowing Core
	ctx:Cylinder(rightArm, "HammerPommelCollar", 0.50, 1.50, 1.50, hammerOrigin * CFrame.new(0, -2.55, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Block(rightArm, "HammerPommelBody", Vector3.new(1.68, 1.12, 1.45), hammerOrigin * CFrame.new(0, -3.12, 0), pal.Accent, false, false)
	ctx:PointedSpike(rightArm, "HammerPommelTip", 1.68, 0.90, 1.40, hammerOrigin * CFrame.new(0, -3.68, 0) * CFrame.Angles(0, 0, math.rad(180)), pal.Accent, false)
	ctx:Block(rightArm, "HammerPommelNeon", Vector3.new(0.76, 0.76, 1.54), hammerOrigin * CFrame.new(0, -3.12, 0) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, true, false)

	-- 2. Thick Wrapped Cylindrical Haft + Golden Metal Shaft Rings
	ctx:Cylinder(rightArm, "HammerHaftCore", 13.8, 1.14, 1.14, hammerOrigin * CFrame.new(0, 4.35, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	for w = 0, 4 do
		local wy = -1.85 + w * 0.72
		local col = if w % 2 == 0 then pal.Accent else pal.Dark
		ctx:Cylinder(
			rightArm,
			"HammerGripWrap_" .. w,
			0.30,
			1.36,
			1.36,
			hammerOrigin * CFrame.new(0, wy, 0) * CFrame.Angles(0, 0, math.rad(90 + (if w % 2 == 0 then 12 else -12))),
			col,
			false,
			false
		)
	end
	ctx:Cylinder(rightArm, "HammerShaftBand1", 0.60, 1.52, 1.52, hammerOrigin * CFrame.new(0, 2.45, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(rightArm, "HammerShaftBand2", 0.70, 1.68, 1.68, hammerOrigin * CFrame.new(0, 6.45, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(rightArm, "HammerNeckSocket", 1.45, 2.15, 2.15, hammerOrigin * CFrame.new(0, 9.85, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)

	-- 3. Massive Bevelled War-Hammer Head (Kepala Berbevel + Pita Emas + Inti Menyala!)
	local headCF = hammerOrigin * CFrame.new(0, 12.15, 0)
	local headW = 6.0
	local midH = 2.65
	local fullH = 4.05
	local midD = 2.55
	local fullD = 3.95
	local bevY = (fullH - midH) * 0.5 -- 0.70
	local bevZ = (fullD - midD) * 0.5 -- 0.70

	-- Cross-shaped octagonal bevelled core + 4 full-length WedgePart edge chamfers
	ctx:Block(rightArm, "HammerHeadCoreH", Vector3.new(headW, midH, fullD), headCF, pal.Base, false, true)
	ctx:Block(rightArm, "HammerHeadCoreV", Vector3.new(headW, fullH, midD), headCF, pal.Base, false, true)

	ctx:Wedge(rightArm, "HammerChamfer_TF", Vector3.new(headW, bevY, bevZ), headCF * CFrame.new(0, midH * 0.5 + bevY * 0.5, -(midD * 0.5 + bevZ * 0.5)), pal.Base, false, false)
	ctx:Wedge(rightArm, "HammerChamfer_TB", Vector3.new(headW, bevY, bevZ), headCF * CFrame.new(0, midH * 0.5 + bevY * 0.5, (midD * 0.5 + bevZ * 0.5)) * CFrame.Angles(0, math.rad(180), 0), pal.Base, false, false)
	ctx:Wedge(rightArm, "HammerChamfer_BF", Vector3.new(headW, bevY, bevZ), headCF * CFrame.new(0, -(midH * 0.5 + bevY * 0.5), -(midD * 0.5 + bevZ * 0.5)) * CFrame.Angles(0, 0, math.rad(180)), pal.Base, false, false)
	ctx:Wedge(rightArm, "HammerChamfer_BB", Vector3.new(headW, bevY, bevZ), headCF * CFrame.new(0, -(midH * 0.5 + bevY * 0.5), (midD * 0.5 + bevZ * 0.5)) * CFrame.Angles(math.rad(180), 0, 0), pal.Base, false, false)

	-- Pita Emas (Heavy Golden Metallic Straps wrapping vertically, horizontally & twin side bands!)
	ctx:Block(rightArm, "HammerGoldStrapV", Vector3.new(1.25, fullH + 0.28, midD + 0.30), headCF, pal.Accent, false, false)
	ctx:Block(rightArm, "HammerGoldStrapH", Vector3.new(headW + 0.18, 0.58, fullD + 0.24), headCF, pal.Accent, false, false)
	for _, sx in ipairs({ -2.05, 2.05 }) do
		ctx:Block(rightArm, "HammerGoldBand_" .. tostring(sx), Vector3.new(0.48, fullH + 0.22, midD + 0.24), headCF * CFrame.new(sx, 0, 0), pal.Accent, false, false)
	end

	-- Twin Stepped Striking Faces + Glowing Energy Rings (Inti Menyala)
	for _, s in ipairs({ -1, 1 }) do
		local fx = s * (headW * 0.5)
		ctx:Block(rightArm, "HammerNeonRing_" .. s, Vector3.new(0.34, midH + 0.32, midD + 0.32), headCF * CFrame.new(fx + s * 0.17, 0, 0), pal.Neon, true, false)
		ctx:Block(rightArm, "HammerStrikeNeck_" .. s, Vector3.new(0.58, midH + 0.55, midD + 0.55), headCF * CFrame.new(fx + s * 0.58, 0, 0), pal.Dark, false, false)
		ctx:Block(rightArm, "HammerStrikeFace_" .. s, Vector3.new(0.68, fullH - 0.12, fullD - 0.12), headCF * CFrame.new(fx + s * 1.15, 0, 0), pal.Accent, false, true)
		ctx:Block(
			rightArm,
			"HammerImpactBoss_" .. s,
			Vector3.new(0.48, 1.85, 1.85),
			headCF * CFrame.new(fx + s * 1.54, 0, 0) * CFrame.Angles(math.rad(45), 0, 0),
			pal.Accent,
			false,
			false
		)
	end

	-- Inti Menyala & Ukiran 3D di kedua pipi palu (Glowing Solar Core + Carved Bezel & Wings!)
	for _, fz in ipairs({ -1, 1 }) do
		local cz = fz * (fullD * 0.5)
		local cheekCF = headCF * CFrame.new(0, 0, cz)
		ctx:Block(rightArm, "HammerCoreFrame_" .. fz, Vector3.new(3.35, 2.15, 0.24), cheekCF * CFrame.new(0, 0, fz * 0.06), pal.Dark, false, false)
		ctx:Cylinder(rightArm, "HammerCoreBezel_" .. fz, 0.34, 1.85, 1.85, cheekCF * CFrame.new(0, 0, fz * 0.14) * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, false)
		-- Blazing Neon Solar Core Cylinder + Diamond Facet!
		ctx:Cylinder(rightArm, "HammerGlowingCore_" .. fz, 0.44, 1.28, 1.28, cheekCF * CFrame.new(0, 0, fz * 0.18) * CFrame.Angles(0, math.rad(90), 0), pal.Neon, true, false)
		ctx:Block(rightArm, "HammerCoreWingBar_" .. fz, Vector3.new(2.95, 0.36, 0.32), cheekCF * CFrame.new(0, 0, fz * 0.12), pal.Accent, false, false)
	end

	-- Top Armored Finial Spike
	ctx:Cylinder(rightArm, "HammerTopCollar", 0.50, 1.70, 1.70, headCF * CFrame.new(0, fullH * 0.5 + 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:PointedSpike(rightArm, "HammerTopSpike", 1.38, 2.25, 1.25, headCF * CFrame.new(0, fullH * 0.5 + 0.46, 0), pal.Accent, false)

	-- Weapon VFX (Creator Store Beam Texture + Flipbook Sparks + PointLight)
	local vfxHost = ctx:Block(rightArm, "HammerVFXAnchor", Vector3.new(0.4, 0.4, 0.4), hammerOrigin * CFrame.new(0, 7.8, 0), pal.Neon, true, false)
	vfxHost.Transparency = 1
	HeroKit.Effects.AttachMythicWeaponVFX(ctx, vfxHost, pal, {
		BottomY = -5.5,
		TopY = 7.2,
		SpiralRadius = 1.05,
		CurveSize = 2.6,
		LightRange4x = 26.0,
	})
end

local function buildTankTowerShield(ctx: HeroKit.RigContext, pal: HeroKit.RarityPalette)
	local leftArm = ctx.LeftArm
	-- Massive Fortress Tower Shield positioned proudly on Left Arm (ArmX = 7.45), angled forward-left so emblem shines!
	local shieldCF = CFrame.new(-(ctx.ArmX + 1.35), 9.25, -2.85) * CFrame.Angles(math.rad(-20), math.rad(22), math.rad(4))

	local shW = 7.2     -- Wide impenetrable Tower Shield!
	local bodyH = 8.4   -- Tall Fortress Tower body!
	local tipH = 2.6
	local topPeakH = 1.25

	-- 1. Heavy Layered Tower Shield Backing + Recessed Dark Obsidian Field
	ctx:Block(leftArm, "TowerShieldBack", Vector3.new(shW, bodyH, 0.72), shieldCF, pal.Base, false, true)
	ctx:Block(leftArm, "TowerShieldField", Vector3.new(shW - 1.05, bodyH - 0.80, 0.84), shieldCF * CFrame.new(0, 0, -0.08), pal.Dark, false, false)

	-- Pointed Fortress Top & Bottom Kite Tip
	ctx:PointedSpike(leftArm, "TowerShieldTopDark", shW - 0.55, topPeakH, 0.82, shieldCF * CFrame.new(0, bodyH * 0.5 - 0.05, -0.06), pal.Dark, false)
	ctx:PointedSpike(
		leftArm,
		"TowerShieldBotDark",
		shW - 0.55,
		tipH,
		0.82,
		shieldCF * CFrame.new(0, -bodyH * 0.5 + 0.05, -0.06) * CFrame.Angles(0, 0, math.rad(180)),
		pal.Dark,
		false
	)

	-- 2. Thick 3D Raised Golden Frame + Corner Rivet Bosses
	local fw = 0.62
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(
			leftArm,
			"TowerFrameSide_" .. s,
			Vector3.new(fw, bodyH + 0.30, 1.08),
			shieldCF * CFrame.new(s * (shW * 0.5 - fw * 0.32), 0, -0.14),
			pal.Accent,
			false,
			false
		)
		-- Top angled fortress frame
		local tdx = shW * 0.5
		local tdy = topPeakH
		local tLen = math.sqrt(tdx * tdx + tdy * tdy)
		local tAng = math.atan2(tdy, tdx)
		ctx:Block(
			leftArm,
			"TowerFrameTop_" .. s,
			Vector3.new(tLen + 0.30, fw, 1.10),
			shieldCF * CFrame.new(s * tdx * 0.5, bodyH * 0.5 + tdy * 0.5, -0.14) * CFrame.Angles(0, 0, -s * tAng),
			pal.Accent,
			false,
			false
		)
		-- Bottom V-chevron frame
		local bdx = shW * 0.5
		local bdy = tipH
		local bLen = math.sqrt(bdx * bdx + bdy * bdy)
		local bAng = math.atan2(bdy, bdx)
		ctx:Block(
			leftArm,
			"TowerFrameBot_" .. s,
			Vector3.new(bLen + 0.32, fw, 1.10),
			shieldCF * CFrame.new(s * bdx * 0.5, -bodyH * 0.5 - bdy * 0.5, -0.14) * CFrame.Angles(0, 0, s * bAng),
			pal.Accent,
			false,
			false
		)
	end

	-- 3. Bold Raised 3D Sunburst Emblem + Vertical & Horizontal Glowing Cross Spine!
	HeroKit.Emblem.BuildSunburst3D(ctx, leftArm, pal, shieldCF * CFrame.new(0, 0.45, -0.60), 0.92, "TowerSun", 8)
	ctx:Block(leftArm, "TowerNeonCrossV", Vector3.new(0.42, bodyH + 1.8, 0.90), shieldCF * CFrame.new(0, -0.25, -0.10), pal.Neon, true, false)
	ctx:Block(leftArm, "TowerNeonCrossH", Vector3.new(shW - 1.4, 0.38, 0.90), shieldCF * CFrame.new(0, 0.45, -0.10), pal.Neon, true, false)
end

function HeavensAegisGenerator.Build(opts: BuildOptions?): Model
	local pal = HeroKit.Palettes.Get("Divine")
	local doScale = if opts and opts.ApplyScale025 ~= nil then opts.ApplyScale025 else true

	-- TANK PROPORTIONS: 1.2x wider Knight torso/stance + 1.16x thicker depth!
	local ctx = HeroKit.Rig.CreateContext("HeavensAegis_Tank", pal.Dark, {
		ApplyScale025 = doScale,
		WidthScale = 1.20,
		DepthScale = 1.16,
		ArmX = 7.45,
		LegX = 2.48,
	})

	-- 1. BADAN TANK: 1.2x lebar + pelindung kaki & lutut & sepatu lebih tebel (1.18x)
	HeroKit.Body.BuildFullKnightBody(ctx, pal, {
		FrontPlastronFramed = true,
		HasTassets = true,
		LegThicknessScale = 1.18,
	})

	-- 2. EMBLEM DADA 3D (scaled up subtly to fill the 1.2x wider chest cleanly!)
	HeroKit.Emblem.BuildSunburst3D(ctx, ctx.Torso, pal, CFrame.new(0, 13.35, -2.0 * 1.16 - 1.05 * 1.16), 1.08, "ChestSun", 12)

	-- 3. HELM TERTUTUP (Closed HeavyFortress Greathelm — NO crown/open face, pure fortress juggernaut!)
	HeroKit.Helm.BuildGreathelm(ctx, pal, {
		HasCrown = false,
		Crest = "HeavyFortress",
		EyeGlow = true,
	})

	-- 4. SHOULDER LEBIH TEBEL (1.22x thicker 3-layer CSG half-domes + HeavyRidge fortress shoulder slabs!)
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, -1, {
		CounterPitchDeg = -18,
		Layers = 3,
		ThicknessScale = 1.22,
		Ornament = "HeavyRidge",
	})
	HeroKit.Shoulder.BuildPauldronAndGauntlet(ctx, pal, 1, {
		CounterPitchDeg = -22,
		Layers = 3,
		ThicknessScale = 1.22,
		Ornament = "HeavyRidge",
	})

	-- 5. SENJATA TANK: War Hammer (bevelled, pita emas, inti menyala) + Framed Tower Shield (emblem timbul)
	buildTankWarhammer(ctx, pal)
	buildTankTowerShield(ctx, pal)

	-- 6. FINALIZE R6 RIG, WELDS, POSES & Model:ScaleTo(0.25) (No body aura per user spec!)
	return ctx:Finalize({
		RightShoulder = CFrame.Angles(math.rad(26), math.rad(-6), math.rad(6)),
		LeftShoulder = CFrame.Angles(math.rad(22), math.rad(14), math.rad(-8)),
		RightHip = CFrame.Angles(math.rad(-3), 0, math.rad(2)),
		LeftHip = CFrame.Angles(math.rad(3), 0, math.rad(-2)),
	}, opts and opts.BasePosition, opts and opts.FacingYawDeg)
end

return HeavensAegisGenerator
