--!strict
-- HeroKit/Weapons.luau
-- Standardized 4x Master-Crafted Weapons (all properly oriented so blades/hammers/bows/crossbows aim/cut FORWARD -Z!).
-- Zero "stick + box": uses Cylinder, CSG Unions, WedgePart, CornerWedgePart, Beam strings & Mythic+ VFX.

local Palettes = require(script.Parent.Palettes)
local Rig = require(script.Parent.Rig)
local Emblem = require(script.Parent.Emblem)
local Effects = require(script.Parent.Effects)

type RigContext = Rig.RigContext
type RarityPalette = Palettes.RarityPalette

local Weapons = {}

-- ============================================================================
-- 1. KNIGHT LONGSWORD (Rotated 90° around local Y so SHARP EDGE faces forward -Z!)
-- ============================================================================
function Weapons.BuildKnightSword(ctx: RigContext, limb: BasePart, pal: RarityPalette, swordBaseCF: CFrame, bladeLen: number?)
	-- Post-rotate 90° around local Y so blade width (X) & sharp cutting edge point straight forward (-Z)!
	local origin = swordBaseCF * CFrame.Angles(0, math.rad(90), 0)
	local bLen = bladeLen or 11.4

	-- Pommel
	ctx:Cylinder(limb, "SwordPommelCollar", 0.44, 1.32, 1.32, origin * CFrame.new(0, -2.15, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Block(limb, "SwordPommelBody", Vector3.new(1.48, 1.02, 1.15), origin * CFrame.new(0, -2.70, 0), pal.Accent, false, false)
	ctx:PointedSpike(limb, "SwordPommelCap", 1.48, 0.78, 1.12, origin * CFrame.new(0, -3.20, 0) * CFrame.Angles(0, 0, math.rad(180)), pal.Accent, false)
	ctx:Block(limb, "SwordPommelNeon", Vector3.new(0.64, 0.64, 1.24), origin * CFrame.new(0, -2.70, 0) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 5, false)

	-- Wrapped Grip
	ctx:Cylinder(limb, "SwordGripCore", 3.9, 0.90, 0.90, origin * CFrame.new(0, -0.10, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
	for w = 0, 4 do
		local wy = -1.60 + w * 0.72
		ctx:Cylinder(
			limb,
			"SwordGripWrap_" .. w,
			0.26,
			1.10,
			1.10,
			origin * CFrame.new(0, wy, 0) * CFrame.Angles(0, 0, math.rad(90 + (if w % 2 == 0 then 12 else -12))),
			if w % 2 == 0 then pal.Accent else pal.Dark,
			false,
			false
		)
	end

	-- Crossguard
	local guardY = 2.15
	ctx:Block(limb, "CrossguardCenter", Vector3.new(2.15, 1.38, 1.32), origin * CFrame.new(0, guardY, 0), pal.Accent, false, true)
	ctx:Block(limb, "CrossguardGem", Vector3.new(0.84, 0.84, 1.44), origin * CFrame.new(0, guardY, 0) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 5, false)
	ctx:Block(limb, "CrossguardArms", Vector3.new(5.8, 0.96, 1.02), origin * CFrame.new(0, guardY, 0), pal.Accent, false, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(limb, "QuillonTip_" .. s, 1.38, 1.18, 1.04, origin * CFrame.new(s * 2.88, guardY, 0) * CFrame.Angles(0, 0, math.rad(-s * 90)), pal.Accent, false)
	end
	ctx:Block(limb, "BladeRicasso", Vector3.new(2.70, 0.85, 1.08), origin * CFrame.new(0, guardY + 1.02, 0), pal.Dark, false, false)
	ctx:PointedSpike(limb, "BladeLanget", 1.38, 1.62, 1.14, origin * CFrame.new(0, guardY + 1.40, 0), pal.Accent, false)

	-- Layered Blade + Glowing Neon Center Fuller + Tapered Multi-Wedge Point
	local bladeStart = guardY + 1.40
	local bladeMidY = bladeStart + bLen * 0.5
	local bladeTopY = bladeStart + bLen

	local spine = ctx:Block(limb, "BladeInnerSpine", Vector3.new(1.65, bLen, 0.48), origin * CFrame.new(0, bladeMidY, 0), pal.Dark, false, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(limb, "BladeStudFlat_" .. s, Vector3.new(0.82, bLen, 0.72), origin * CFrame.new(s * 0.66, bladeMidY, 0), pal.Base, false, true)
		ctx:Block(limb, "BladeOuterRazor_" .. s, Vector3.new(0.42, bLen, 0.36), origin * CFrame.new(s * 1.24, bladeMidY, 0), pal.Base, false, false)
		ctx:Block(limb, "BladeFullerTrim_" .. s, Vector3.new(0.12, bLen, 0.76), origin * CFrame.new(s * 0.27, bladeMidY, 0), pal.Accent, false, false)
	end
	ctx:Block(limb, "BladeNeonFuller", Vector3.new(0.46, bLen + 0.18, 0.80), origin * CFrame.new(0, bladeMidY, 0), pal.Neon, pal.Tier >= 4, false)
	ctx:PointedSpike(limb, "BladeNeonTip", 0.46, 2.05, 0.80, origin * CFrame.new(0, bladeTopY, 0), pal.Neon, pal.Tier >= 4)
	ctx:PointedSpike(limb, "BladePointOuter", 2.90, 3.15, 0.36, origin * CFrame.new(0, bladeTopY, 0), pal.Base, false)
	ctx:PointedSpike(limb, "BladePointInner", 2.15, 2.75, 0.70, origin * CFrame.new(0, bladeTopY, 0), pal.Base, false)

	if pal.Tier >= 6 then
		Effects.AttachMythicWeaponVFX(ctx, spine, pal, {
			BottomY = -bLen * 0.45,
			TopY = bLen * 0.5 + 2.4,
			SpiralRadius = 0.82,
			CurveSize = 2.1,
			LightRange4x = 24.0,
		})
	end
end

-- ============================================================================
-- 2. KNIGHT KITE SHIELD (Sleek Paladin Shield with Raised Gold Frame & 3D Sunburst!)
-- ============================================================================
function Weapons.BuildKnightKiteShield(ctx: RigContext, limb: BasePart, pal: RarityPalette, shieldCF: CFrame)
	local shW = 5.6
	local bodyH = 6.2
	local tipH = 2.4
	local topPeakH = 1.05

	ctx:Block(limb, "KiteShieldBack", Vector3.new(shW, bodyH, 0.58), shieldCF, pal.Base, false, true)
	ctx:Block(limb, "KiteShieldField", Vector3.new(shW - 0.88, bodyH - 0.68, 0.70), shieldCF * CFrame.new(0, 0, -0.08), pal.Dark, false, false)
	ctx:PointedSpike(limb, "KiteShieldTop", shW - 0.48, topPeakH, 0.68, shieldCF * CFrame.new(0, bodyH * 0.5 - 0.04, -0.06), pal.Dark, false)
	ctx:PointedSpike(limb, "KiteShieldBot", shW - 0.48, tipH, 0.68, shieldCF * CFrame.new(0, -bodyH * 0.5 + 0.04, -0.06) * CFrame.Angles(0, 0, math.rad(180)), pal.Dark, false)

	local fw = 0.48
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(limb, "KiteFrameSide_" .. s, Vector3.new(fw, bodyH + 0.22, 0.86), shieldCF * CFrame.new(s * (shW * 0.5 - fw * 0.34), 0, -0.12), pal.Accent, false, false)
		local tdx, tdy = shW * 0.5, topPeakH
		local tLen, tAng = math.sqrt(tdx * tdx + tdy * tdy), math.atan2(tdy, tdx)
		ctx:Block(limb, "KiteFrameTop_" .. s, Vector3.new(tLen + 0.24, fw, 0.88), shieldCF * CFrame.new(s * tdx * 0.5, bodyH * 0.5 + tdy * 0.5, -0.12) * CFrame.Angles(0, 0, -s * tAng), pal.Accent, false, false)
		local bdx, bdy = shW * 0.5, tipH
		local bLen, bAng = math.sqrt(bdx * bdx + bdy * bdy), math.atan2(bdy, bdx)
		ctx:Block(limb, "KiteFrameBot_" .. s, Vector3.new(bLen + 0.26, fw, 0.88), shieldCF * CFrame.new(s * bdx * 0.5, -bodyH * 0.5 - bdy * 0.5, -0.12) * CFrame.Angles(0, 0, s * bAng), pal.Accent, false, false)
	end

	Emblem.BuildSunburst3D(ctx, limb, pal, shieldCF * CFrame.new(0, 0.35, -0.50), 0.72, "KiteSun", 8)
	ctx:Block(limb, "KiteNeonCrossV", Vector3.new(0.32, bodyH + 1.3, 0.76), shieldCF * CFrame.new(0, -0.25, -0.09), pal.Neon, pal.Tier >= 5, false)
end

-- ============================================================================
-- 3. RECURVE BOW: Layered Curved Limbs + Carved Tips + Glowing Beam String + Nocked Arrow!
-- Local -Z = Aiming Forward, +Y = Up!
-- ============================================================================
function Weapons.BuildRecurveBow(ctx: RigContext, limb: BasePart, pal: RarityPalette, bowCF: CFrame)
	-- Sculpted Wrapped Riser Handle
	local riser = ctx:Cylinder(limb, "BowRiserCore", 3.1, 0.92, 1.05, bowCF * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	for w = -2, 2 do
		ctx:Cylinder(limb, "BowGripWrap_" .. (w + 3), 0.24, 1.08, 1.18, bowCF * CFrame.new(0, w * 0.55, 0) * CFrame.Angles(0, 0, math.rad(90 + (if w % 2 == 0 then 10 else -10))), if w % 2 == 0 then pal.Accent else pal.Dark, false, false)
	end
	-- Golden Riser Guards & Arrow Shelf
	ctx:Block(limb, "BowArrowShelf", Vector3.new(1.25, 0.35, 1.35), bowCF * CFrame.new(0, 0.65, -0.25), pal.Accent, false, false)
	ctx:Block(limb, "BowRiserFrontCrest", Vector3.new(0.75, 2.65, 0.45), bowCF * CFrame.new(0, 0, -0.68), pal.Accent, false, false)

	local topTipAtt: Attachment
	local botTipAtt: Attachment

	-- Upper (+1) & Lower (-1) Layered Recurve Limbs with Carved Siyah Tips!
	for _, s in ipairs({ -1, 1 }) do
		local tag = if s > 0 then "Top" else "Bot"
		-- Segment 1: Inner sweeping limb (curves smoothly backward +Z)
		local seg1CF = bowCF * CFrame.new(0, s * 2.55, 0.65) * CFrame.Angles(math.rad(s * 24), 0, 0)
		ctx:Block(limb, "BowLimb1Back_" .. tag, Vector3.new(0.85, 3.25, 0.52), seg1CF, pal.Dark, false, true)
		ctx:Block(limb, "BowLimb1Front_" .. tag, Vector3.new(0.72, 3.15, 0.36), seg1CF * CFrame.new(0, 0, -0.32), pal.Base, false, false)
		ctx:Block(limb, "BowLimb1Trim_" .. tag, Vector3.new(0.92, 0.42, 0.88), seg1CF * CFrame.new(0, s * 1.45, -0.10), pal.Accent, false, false)

		-- Segment 2: Mid limb curving further back (+Z)
		local seg2CF = bowCF * CFrame.new(0, s * 5.05, 2.25) * CFrame.Angles(math.rad(s * 42), 0, 0)
		ctx:Block(limb, "BowLimb2Back_" .. tag, Vector3.new(0.74, 2.95, 0.46), seg2CF, pal.Base, false, true)
		ctx:Block(limb, "BowLimb2Neon_" .. tag, Vector3.new(0.30, 2.65, 0.56), seg2CF * CFrame.new(0, 0, -0.06), pal.Neon, pal.Tier >= 5, false)

		-- Segment 3: RECURVE Tip (Siyah) sweeping sharply forward (-Z) + Carved Golden Finial!
		local tipCF = bowCF * CFrame.new(0, s * 6.85, 2.85) * CFrame.Angles(math.rad(-s * 18), 0, 0)
		local tipBase = ctx:Block(limb, "BowRecurveTip_" .. tag, Vector3.new(0.68, 1.85, 0.55), tipCF, pal.Accent, false, false)
		ctx:PointedSpike(limb, "BowTipCarve_" .. tag, 0.72, 1.45, 0.58, tipCF * CFrame.new(0, s * 0.90, 0) * CFrame.Angles(0, 0, if s > 0 then 0 else math.rad(180)), pal.Accent, false)
		-- Carved side scroll wedge on tip
		ctx:Wedge(limb, "BowTipScroll_" .. tag, Vector3.new(0.42, 1.15, 0.92), tipCF * CFrame.new(0, s * 0.25, -0.58) * (if s < 0 then CFrame.Angles(math.rad(180), 0, 0) else CFrame.identity), pal.Accent, false, false)

		local att = Instance.new("Attachment")
		att.Name = "BowStringAtt_" .. tag
		att.Position = Vector3.new(0, s * 0.85, 0.35)
		att.Parent = tipBase
		if s > 0 then topTipAtt = att else botTipAtt = att end
	end

	-- Nocked Arrow resting along -Z (pointing straight forward!) + Pulled String Nock Point!
	local arrowZ = -1.25
	local arrowShaft = ctx:Cylinder(limb, "NockedArrowShaft", 10.6, 0.34, 0.34, bowCF * CFrame.new(0, 0.85, arrowZ) * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, false)
	-- Arrowhead (Razor Broadhead + Glowing Neon Core!)
	local headCF = bowCF * CFrame.new(0, 0.85, arrowZ - 5.35) * CFrame.Angles(math.rad(-90), 0, 0)
	ctx:PointedSpike(limb, "ArrowBroadheadMain", 1.35, 1.95, 0.42, headCF, pal.Neon, pal.Tier >= 4)
	ctx:PointedSpike(limb, "ArrowBroadheadCollar", 0.85, 1.25, 0.52, headCF * CFrame.new(0, -0.25, 0), pal.Accent, false)
	-- 3 Angled Fletching Vanes at Tail (+Z)
	for f = 0, 2 do
		local fAng = math.rad(f * 120)
		ctx:Wedge(
			limb,
			"ArrowFletch_" .. f,
			Vector3.new(0.16, 0.72, 1.55),
			bowCF * CFrame.new(0, 0.85, arrowZ + 4.35) * CFrame.Angles(0, 0, fAng) * CFrame.new(0, 0.42, 0) * CFrame.Angles(0, math.rad(180), 0),
			pal.Base,
			false,
			false
		)
	end

	-- Glowing Beam Bowstring (Top Tip -> Nock Tail -> Bottom Tip!)
	-- Cylinder local X runs along +Z (tail end) when rotated +90° Y, so local -X is +Z tail end!
	local nockAtt = Instance.new("Attachment")
	nockAtt.Name = "BowStringNock"
	nockAtt.Position = Vector3.new(-5.15, 0, 0)
	nockAtt.Parent = arrowShaft

	local function makeStringBeam(name: string, a0: Attachment, a1: Attachment)
		local b = Instance.new("Beam")
		b.Name = name
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.Color = ColorSequence.new(pal.Neon)
		b.LightEmission = 1
		b.LightInfluence = 0
		b.FaceCamera = true
		b.Width0 = 0.24 -- scales via 0.25 -> crisp glowing 0.06-stud bowstring!
		b.Width1 = 0.24
		b.Transparency = NumberSequence.new(0.05)
		b.Parent = riser
	end
	makeStringBeam("BowStringUpper", topTipAtt, nockAtt)
	makeStringBeam("BowStringLower", nockAtt, botTipAtt)

	-- Subtle Mythic+ PointLight & Sparkle at Arrowhead
	if pal.Tier >= 6 then
		local pl = Instance.new("PointLight")
		pl.Name = "BowArrowLight"
		pl.Color = pal.Neon
		pl.Brightness = 1.15
		pl.Range = 22.0
		pl.Shadows = false
		pl.Parent = arrowShaft

		local pe = Instance.new("ParticleEmitter")
		pe.Name = "BowArrowSparks"
		pe.Texture = "rbxassetid://139843022964858"
		pe.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8
		pe.FlipbookFramerate = NumberRange.new(20, 30)
		pe.Color = ColorSequence.new(pal.Neon, pal.Accent)
		pe.LightEmission = 1
		pe.LightInfluence = 0
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.08), NumberSequenceKeypoint.new(0.4, 0.48), NumberSequenceKeypoint.new(1, 0) })
		pe.Lifetime = NumberRange.new(0.5, 0.95)
		pe.Rate = 8
		pe.Speed = NumberRange.new(1.0, 2.2)
		pe.Parent = arrowShaft
		table.insert(ctx.ParticleEmitters, pe)
	end
end

-- ============================================================================
-- 4. HEAVY CROSSBOW: Carved Stock, Layered Prod Limbs, CSG Stirrup, Glowing Beam String & Bolt!
-- Local -Z = Aiming Forward!
-- ============================================================================
function Weapons.BuildHeavyCrossbow(ctx: RigContext, limb: BasePart, pal: RarityPalette, xbowCF: CFrame)
	-- 1. Carved Crossbow Stock / Tiller & Grip
	local stock = ctx:Block(limb, "XbowStockMain", Vector3.new(1.35, 1.35, 8.2), xbowCF * CFrame.new(0, 0, -2.2), pal.Dark, false, true)
	ctx:Block(limb, "XbowRailL", Vector3.new(0.28, 0.42, 7.6), xbowCF * CFrame.new(-0.56, 0.78, -2.3), pal.Base, false, false)
	ctx:Block(limb, "XbowRailR", Vector3.new(0.28, 0.42, 7.6), xbowCF * CFrame.new(0.56, 0.78, -2.3), pal.Base, false, false)
	ctx:Block(limb, "XbowGoldTrimL", Vector3.new(0.16, 0.55, 7.8), xbowCF * CFrame.new(-0.72, 0.15, -2.2), pal.Accent, false, false)
	ctx:Block(limb, "XbowGoldTrimR", Vector3.new(0.16, 0.55, 7.8), xbowCF * CFrame.new(0.72, 0.15, -2.2), pal.Accent, false, false)
	-- Buttstock Wedge + Gold Buttplate
	ctx:Wedge(limb, "XbowButtCheek", Vector3.new(1.25, 1.35, 2.6), xbowCF * CFrame.new(0, -0.35, 2.65) * CFrame.Angles(0, math.rad(180), 0), pal.Dark, false, false)
	ctx:Block(limb, "XbowButtPlate", Vector3.new(1.38, 1.85, 0.38), xbowCF * CFrame.new(0, -0.35, 4.05), pal.Accent, false, false)
	-- Pistol Grip & Trigger Guard
	ctx:Block(limb, "XbowGrip", Vector3.new(0.95, 2.25, 1.15), xbowCF * CFrame.new(0, -1.45, 0.25) * CFrame.Angles(math.rad(-18), 0, 0), pal.Dark, false, false)
	ctx:Block(limb, "XbowTriggerGuard", Vector3.new(0.45, 0.95, 1.65), xbowCF * CFrame.new(0, -1.05, -0.95), pal.Accent, false, false)
	-- Golden Front Prod Housing & Sight Wing
	ctx:Block(limb, "XbowProdBox", Vector3.new(2.25, 1.75, 1.65), xbowCF * CFrame.new(0, 0.10, -5.85), pal.Accent, false, true)
	ctx:Block(limb, "XbowSightRing", Vector3.new(1.45, 0.95, 0.35), xbowCF * CFrame.new(0, 1.25, -5.85), pal.Accent, false, false)

	-- 2. CSG Hollow Circular Front Foot-Stirrup
	local stirOuter = Instance.new("Part")
	stirOuter.Shape = Enum.PartType.Cylinder
	stirOuter.Size = Vector3.new(0.38, 2.45, 2.45)
	stirOuter.CFrame = xbowCF * CFrame.new(0, -0.25, -7.25) * CFrame.Angles(0, 0, math.rad(90))
	local stirCut = Instance.new("Part")
	stirCut.Shape = Enum.PartType.Cylinder
	stirCut.Size = Vector3.new(1.2, 1.75, 1.75)
	stirCut.CFrame = xbowCF * CFrame.new(0, -0.25, -7.25) * CFrame.Angles(0, 0, math.rad(90))
	ctx:CSGSubtract(limb, "XbowStirrupCSG", stirOuter, { stirCut }, pal.Accent, false, false)

	-- 3. Layered Sweeping Horizontal Prod Limbs (Left & Right) + Carved Tips!
	local tipAttL: Attachment
	local tipAttR: Attachment
	for _, s in ipairs({ -1, 1 }) do
		local tag = if s < 0 then "L" else "R"
		local l1CF = xbowCF * CFrame.new(s * 2.55, 0.35, -5.25) * CFrame.Angles(0, math.rad(-s * 22), 0)
		ctx:Block(limb, "XbowProd1Back_" .. tag, Vector3.new(3.4, 0.85, 0.62), l1CF, pal.Dark, false, true)
		ctx:Block(limb, "XbowProd1Front_" .. tag, Vector3.new(3.3, 0.72, 0.42), l1CF * CFrame.new(0, 0, -0.38), pal.Base, false, false)

		local l2CF = xbowCF * CFrame.new(s * 5.25, 0.35, -3.75) * CFrame.Angles(0, math.rad(-s * 38), 0)
		local tipPart = ctx:Block(limb, "XbowProd2_" .. tag, Vector3.new(3.0, 0.68, 0.52), l2CF, pal.Base, false, false)
		ctx:Block(limb, "XbowProdNeon_" .. tag, Vector3.new(2.7, 0.26, 0.58), l2CF, pal.Neon, pal.Tier >= 5, false)
		ctx:PointedSpike(limb, "XbowProdTip_" .. tag, 0.75, 1.35, 0.58, l2CF * CFrame.new(s * 1.48, 0, 0) * CFrame.Angles(0, 0, math.rad(-s * 90)), pal.Accent, false)

		local att = Instance.new("Attachment")
		att.Name = "XbowStringAtt_" .. tag
		att.Position = Vector3.new(s * 1.45, 0, 0.25)
		att.Parent = tipPart
		if s < 0 then tipAttL = att else tipAttR = att end
	end

	-- 4. Loaded Glowing Bolt seated in the flight groove!
	local bolt = ctx:Cylinder(limb, "XbowBoltShaft", 7.6, 0.36, 0.36, xbowCF * CFrame.new(0, 0.88, -3.55) * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, false)
	local boltHeadCF = xbowCF * CFrame.new(0, 0.88, -7.45) * CFrame.Angles(math.rad(-90), 0, 0)
	ctx:PointedSpike(limb, "XbowBoltHead", 1.25, 1.85, 0.45, boltHeadCF, pal.Neon, pal.Tier >= 4)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Wedge(limb, "XbowBoltFletch_" .. s, Vector3.new(0.16, 0.58, 1.35), xbowCF * CFrame.new(s * 0.38, 0.92, -0.35) * CFrame.Angles(0, math.rad(180), math.rad(-s * 65)), pal.Base, false, false)
	end

	-- Glowing Beam Bowstring drawn back to trigger latch (pure LOCAL position on stock so Motor6D posing moves it cleanly!)
	local latchAtt = Instance.new("Attachment")
	latchAtt.Name = "XbowLatchAtt"
	latchAtt.Position = Vector3.new(0, 0.88, 2.35)
	latchAtt.Parent = stock

	for idx, att in ipairs({ tipAttL, tipAttR }) do
		local b = Instance.new("Beam")
		b.Name = "XbowString_" .. idx
		b.Attachment0 = att
		b.Attachment1 = latchAtt
		b.Color = ColorSequence.new(pal.Neon)
		b.LightEmission = 1
		b.LightInfluence = 0
		b.FaceCamera = true
		b.Width0 = 0.24
		b.Width1 = 0.24
		b.Transparency = NumberSequence.new(0.05)
		b.Parent = stock
	end

	if pal.Tier >= 6 then
		local pl = Instance.new("PointLight")
		pl.Name = "XbowBoltLight"
		pl.Color = pal.Neon
		pl.Brightness = 1.15
		pl.Range = 22.0
		pl.Shadows = false
		pl.Parent = bolt
	end
end

-- ============================================================================
-- 5. PRIESTESS STAFF (WITCH): Monumental Staff + Hand-Guard + Spiked CSG Ring + Floating Crystal + Full Magic Energy Stream!
-- ============================================================================
function Weapons.BuildPriestessStaff(ctx: RigContext, limb: BasePart, pal: RarityPalette, staffCF: CFrame)
	-- Tapered Finial Spike & Tall Ceremonial Shaft extending cleanly from floor up past head!
	ctx:PointedSpike(limb, "StaffBotSpike", 1.15, 1.75, 1.15, staffCF * CFrame.new(0, -6.2, 0) * CFrame.Angles(0, 0, math.rad(180)), pal.Accent, false)
	ctx:Cylinder(limb, "StaffShaftCore", 17.6, 0.96, 0.96, staffCF * CFrame.new(0, 2.6, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
	for w = -2, 3 do
		ctx:Cylinder(limb, "StaffWrap_" .. (w + 3), 0.34, 1.18, 1.18, staffCF * CFrame.new(0, w * 1.65, 0) * CFrame.Angles(0, 0, math.rad(90 + (if w % 2 == 0 then 12 else -12))), pal.Accent, false, false)
	end
	-- Ornate Golden Hand-Guard Ring framing the Grip (Ref #1 & #2 Style!)
	ctx:Block(limb, "StaffGripGuardTop", Vector3.new(0.55, 0.45, 2.65), staffCF * CFrame.new(0, 1.55, -0.85), pal.Accent, false, false)
	ctx:Block(limb, "StaffGripGuardBot", Vector3.new(0.55, 0.45, 2.65), staffCF * CFrame.new(0, -1.55, -0.85), pal.Accent, false, false)
	ctx:Block(limb, "StaffGripGuardFront", Vector3.new(0.58, 3.45, 0.48), staffCF * CFrame.new(0, 0, -2.05), pal.Accent, false, false)
	ctx:Block(limb, "StaffGripGem", Vector3.new(0.68, 0.85, 0.85), staffCF * CFrame.new(0, 0, -2.18) * CFrame.Angles(math.rad(45), 0, 0), pal.Neon, pal.Tier >= 5, false)

	ctx:Cylinder(limb, "StaffNeckCollar", 1.25, 1.78, 1.78, staffCF * CFrame.new(0, 11.4, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)

	-- Sculpted Golden Wing-Cradle under the Crown Ring
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(limb, "StaffCradleWing_" .. s, 0.95, 2.85, 0.58, staffCF * CFrame.new(s * 1.15, 11.95, 0) * CFrame.Angles(0, 0, math.rad(-s * 42)), pal.Accent, false)
	end

	-- Monumental CSG Hollow Golden Astrolabe Ring (Cincin Emas Besar!)
	local ringCenter = staffCF * CFrame.new(0, 15.15, 0)
	local rOuter = Instance.new("Part")
	rOuter.Shape = Enum.PartType.Cylinder
	rOuter.Size = Vector3.new(0.72, 6.45, 6.45)
	rOuter.CFrame = ringCenter * CFrame.Angles(0, math.rad(90), 0)
	local rCut = Instance.new("Part")
	rCut.Shape = Enum.PartType.Cylinder
	rCut.Size = Vector3.new(1.6, 5.05, 5.05)
	rCut.CFrame = ringCenter * CFrame.Angles(0, math.rad(90), 0)
	ctx:CSGSubtract(limb, "StaffRingCSG", rOuter, { rCut }, pal.Accent, false, true)

	-- 8 Radiating Sunburst Points around the Outer Ring Perimeter (Ref #1 Style!)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		local pLen = if i % 2 == 0 then 1.55 else 1.05
		ctx:PointedSpike(limb, "StaffRingPoint_" .. i, 0.84, pLen, 0.50, ringCenter * CFrame.Angles(0, 0, a) * CFrame.new(0, 3.15, 0), pal.Accent, false)
	end

	-- FLOATING FACETED CRYSTAL (Kristal Melayang menyala di tengah cincin!)
	ctx:Block(limb, "FloatingCrystalCore", Vector3.new(1.45, 1.65, 1.45), ringCenter * CFrame.Angles(0, math.rad(45), 0), pal.Neon, true, false)
	ctx:PointedSpike(limb, "FloatingCrystalTop", 1.45, 1.55, 1.45, ringCenter * CFrame.new(0, 0.82, 0) * CFrame.Angles(0, math.rad(45), 0), pal.Neon, true)
	ctx:PointedSpike(limb, "FloatingCrystalBot", 1.45, 1.55, 1.45, ringCenter * CFrame.new(0, -0.82, 0) * CFrame.Angles(0, math.rad(45), math.rad(180)), pal.Neon, true)
	ctx:Cylinder(limb, "FloatingCrystalBelt", 0.28, 2.25, 2.25, ringCenter * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)

	-- Full-Length Flowing Magic Energy Stream from Butt to Crown + Dual Orbiting Crown Rings!
	local streamHost = ctx:Block(limb, "StaffStreamAnchor", Vector3.new(0.4, 0.4, 0.4), staffCF, pal.Neon, true, false)
	streamHost.Transparency = 1
	Effects.AttachStaffEnergyStream(ctx, streamHost, pal, {
		BottomY = -6.0,
		CrownY = 15.15,
		StreamRadius = 1.15,
		RingRadius = 4.15,
	})
end

-- ============================================================================
-- 6. ASIAN SAGE STAFF (WIZARD): Monumental Wrapped Wood Staff + Hand-Guard + Lotus Cradle + Energy Orb + Full Magic Stream!
-- ============================================================================
function Weapons.BuildSageStaff(ctx: RigContext, limb: BasePart, pal: RarityPalette, staffCF: CFrame)
	-- Metal Butt Ferrule + Tall Wrapped Wooden Shaft
	ctx:PointedSpike(limb, "SageStaffFerruleTip", 1.10, 1.55, 1.10, staffCF * CFrame.new(0, -6.35, 0) * CFrame.Angles(0, 0, math.rad(180)), pal.Accent, false)
	ctx:Cylinder(limb, "SageStaffWood", 18.8, 1.04, 1.04, staffCF * CFrame.new(0, 3.05, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)

	-- Spiral Wrapped Cloth/Gold Binding along Grip & Shaft
	for w = 0, 6 do
		local wy = -3.6 + w * 1.85
		ctx:Cylinder(
			limb,
			"SageStaffWrap_" .. w,
			0.38,
			1.28,
			1.28,
			staffCF * CFrame.new(0, wy, 0) * CFrame.Angles(0, 0, math.rad(90 + (if w % 2 == 0 then 14 else -14))),
			if w % 2 == 0 then pal.Accent else pal.Base,
			false,
			false
		)
	end

	-- Ornate Golden Hand-Guard Frame around Sage Grip (Ref #2 Style!)
	ctx:Block(limb, "SageGripGuardTop", Vector3.new(0.55, 0.45, 2.75), staffCF * CFrame.new(0, 1.60, -0.90), pal.Accent, false, false)
	ctx:Block(limb, "SageGripGuardBot", Vector3.new(0.55, 0.45, 2.75), staffCF * CFrame.new(0, -1.60, -0.90), pal.Accent, false, false)
	ctx:Block(limb, "SageGripGuardFront", Vector3.new(0.60, 3.55, 0.50), staffCF * CFrame.new(0, 0, -2.15), pal.Accent, false, false)
	ctx:Block(limb, "SageGripCrystal", Vector3.new(0.72, 1.05, 0.72), staffCF * CFrame.new(0, 0, -2.28), pal.Neon, pal.Tier >= 5, false)

	-- Ornate Lotus Collar & Hanging Twin Golden Khakkhara Sage Rings!
	ctx:Cylinder(limb, "SageStaffCrownCollar", 1.35, 1.92, 1.92, staffCF * CFrame.new(0, 12.65, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	for _, s in ipairs({ -1, 1 }) do
		local charmOuter = Instance.new("Part")
		charmOuter.Shape = Enum.PartType.Cylinder
		charmOuter.Size = Vector3.new(0.32, 1.75, 1.75)
		charmOuter.CFrame = staffCF * CFrame.new(s * 1.25, 11.35, 0) * CFrame.Angles(0, math.rad(90), 0)
		local charmCut = Instance.new("Part")
		charmCut.Shape = Enum.PartType.Cylinder
		charmCut.Size = Vector3.new(1.0, 1.18, 1.18)
		charmCut.CFrame = staffCF * CFrame.new(s * 1.25, 11.35, 0) * CFrame.Angles(0, math.rad(90), 0)
		ctx:CSGSubtract(limb, "SageStaffCharmRing_" .. s, charmOuter, { charmCut }, pal.Accent, false, false)
	end

	-- 4-Prong Sculpted Golden Lotus Cradle + Outer Halo Ring framing the Blazing Energy Orb!
	local orbCenter = staffCF * CFrame.new(0, 15.25, 0)
	for p = 0, 3 do
		local ang = math.rad(p * 90 + 45)
		local prongCF = staffCF * CFrame.new(0, 13.05, 0) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -1.45) * CFrame.Angles(math.rad(-26), 0, 0)
		ctx:PointedSpike(limb, "SageLotusProng_" .. p, 0.85, 2.75, 0.45, prongCF, pal.Accent, false)
	end

	-- Outer CSG Golden Halo Frame encircling the Floating Energy Orb!
	local outerH = Instance.new("Part")
	outerH.Shape = Enum.PartType.Cylinder
	outerH.Size = Vector3.new(0.55, 6.25, 6.25)
	outerH.CFrame = orbCenter * CFrame.Angles(0, math.rad(90), 0)
	local outerHCut = Instance.new("Part")
	outerHCut.Shape = Enum.PartType.Cylinder
	outerHCut.Size = Vector3.new(1.5, 5.15, 5.15)
	outerHCut.CFrame = orbCenter * CFrame.Angles(0, math.rad(90), 0)
	ctx:CSGSubtract(limb, "SageOrbFrameRingCSG", outerH, { outerHCut }, pal.Accent, false, true)

	-- GLOWING ENERGY ORB (Bola Energi Besar Menyala!) + Tilted Orbiting Ring
	local orb = Instance.new("Part")
	orb.Name = "SageEnergyOrb"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(3.15, 3.15, 3.15)
	orb.CFrame = orbCenter
	Rig.StylePart(orb, pal.Neon, true, false, ctx.ActiveMV)
	orb.Parent = ctx.Model
	ctx:Register(limb, orb)

	-- Full-Length Flowing Magic Energy Stream from Butt to Orb + Dual Orbiting Crown Rings!
	local streamHost = ctx:Block(limb, "SageStreamAnchor", Vector3.new(0.4, 0.4, 0.4), staffCF, pal.Neon, true, false)
	streamHost.Transparency = 1
	Effects.AttachStaffEnergyStream(ctx, streamHost, pal, {
		BottomY = -6.2,
		CrownY = 15.25,
		StreamRadius = 1.15,
		RingRadius = 4.25,
	})
end

-- ============================================================================
-- 7. REUSABLE 90°-ROTATED BEVELLED WARHAMMER (for Tanks: Oak Defender -> World Bastion -> Obsidian Titan!)
-- ============================================================================
function Weapons.BuildWarhammer(ctx: RigContext, limb: BasePart, pal: RarityPalette, hammerBaseCF: CFrame, headScale: number?)
	-- Post-rotate 90° around local Y so striking faces point STRAIGHT FORWARD (-Z)!
	local origin = hammerBaseCF * CFrame.Angles(0, math.rad(90), 0)
	local s = headScale or 1.0

	-- Pommel & Wrapped Haft
	ctx:Cylinder(limb, "HammerPommelCollar", 0.46, 1.42, 1.42, origin * CFrame.new(0, -2.45, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Block(limb, "HammerPommelBody", Vector3.new(1.58, 1.06, 1.36), origin * CFrame.new(0, -3.02, 0), pal.Accent, false, false)
	ctx:PointedSpike(limb, "HammerPommelTip", 1.58, 0.85, 1.32, origin * CFrame.new(0, -3.55, 0) * CFrame.Angles(0, 0, math.rad(180)), pal.Accent, false)
	ctx:Cylinder(limb, "HammerHaftCore", 13.6, 1.10, 1.10, origin * CFrame.new(0, 4.30, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	for w = 0, 4 do
		local wy = -1.80 + w * 0.72
		ctx:Cylinder(limb, "HammerGripWrap_" .. w, 0.28, 1.32, 1.32, origin * CFrame.new(0, wy, 0) * CFrame.Angles(0, 0, math.rad(90 + (if w % 2 == 0 then 12 else -12))), if w % 2 == 0 then pal.Accent else pal.Dark, false, false)
	end
	ctx:Cylinder(limb, "HammerShaftBand1", 0.56, 1.48, 1.48, origin * CFrame.new(0, 2.45, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(limb, "HammerNeckSocket", 1.38, 2.05, 2.05, origin * CFrame.new(0, 9.75, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)

	-- Bevelled 4-Chamfer Warhammer Head + Metallic Straps + Glowing Core
	local headCF = origin * CFrame.new(0, 12.0, 0)
	local headW = 5.8 * s
	local midH = 2.55 * s
	local fullH = 3.85 * s
	local midD = 2.45 * s
	local fullD = 3.75 * s
	local bevY = (fullH - midH) * 0.5
	local bevZ = (fullD - midD) * 0.5

	ctx:Block(limb, "HammerHeadCoreH", Vector3.new(headW, midH, fullD), headCF, pal.Base, false, true)
	ctx:Block(limb, "HammerHeadCoreV", Vector3.new(headW, fullH, midD), headCF, pal.Base, false, true)
	ctx:Wedge(limb, "HammerChamfer_TF", Vector3.new(headW, bevY, bevZ), headCF * CFrame.new(0, midH * 0.5 + bevY * 0.5, -(midD * 0.5 + bevZ * 0.5)), pal.Base, false, false)
	ctx:Wedge(limb, "HammerChamfer_TB", Vector3.new(headW, bevY, bevZ), headCF * CFrame.new(0, midH * 0.5 + bevY * 0.5, (midD * 0.5 + bevZ * 0.5)) * CFrame.Angles(0, math.rad(180), 0), pal.Base, false, false)
	ctx:Wedge(limb, "HammerChamfer_BF", Vector3.new(headW, bevY, bevZ), headCF * CFrame.new(0, -(midH * 0.5 + bevY * 0.5), -(midD * 0.5 + bevZ * 0.5)) * CFrame.Angles(0, 0, math.rad(180)), pal.Base, false, false)
	ctx:Wedge(limb, "HammerChamfer_BB", Vector3.new(headW, bevY, bevZ), headCF * CFrame.new(0, -(midH * 0.5 + bevY * 0.5), (midD * 0.5 + bevZ * 0.5)) * CFrame.Angles(math.rad(180), 0, 0), pal.Base, false, false)

	ctx:Block(limb, "HammerGoldStrapV", Vector3.new(1.20 * s, fullH + 0.26, midD + 0.28), headCF, pal.Accent, false, false)
	ctx:Block(limb, "HammerGoldStrapH", Vector3.new(headW + 0.16, 0.54, fullD + 0.22), headCF, pal.Accent, false, false)

	for _, side in ipairs({ -1, 1 }) do
		local fx = side * (headW * 0.5)
		ctx:Block(limb, "HammerNeonRing_" .. side, Vector3.new(0.32, midH + 0.28, midD + 0.28), headCF * CFrame.new(fx + side * 0.16, 0, 0), pal.Neon, pal.Tier >= 3, false)
		ctx:Block(limb, "HammerStrikeNeck_" .. side, Vector3.new(0.54, midH + 0.50, midD + 0.50), headCF * CFrame.new(fx + side * 0.54, 0, 0), pal.Dark, false, false)
		ctx:Block(limb, "HammerStrikeFace_" .. side, Vector3.new(0.64, fullH - 0.12, fullD - 0.12), headCF * CFrame.new(fx + side * 1.08, 0, 0), pal.Accent, false, true)
		ctx:Block(limb, "HammerImpactBoss_" .. side, Vector3.new(0.45, 1.75 * s, 1.75 * s), headCF * CFrame.new(fx + side * 1.44, 0, 0) * CFrame.Angles(math.rad(45), 0, 0), pal.Accent, false, false)
	end

	for _, fz in ipairs({ -1, 1 }) do
		local cheekCF = headCF * CFrame.new(0, 0, fz * (fullD * 0.5))
		ctx:Block(limb, "HammerCoreFrame_" .. fz, Vector3.new(3.15 * s, 2.05 * s, 0.24), cheekCF * CFrame.new(0, 0, fz * 0.06), pal.Dark, false, false)
		ctx:Cylinder(limb, "HammerCoreBezel_" .. fz, 0.34, 1.75 * s, 1.75 * s, cheekCF * CFrame.new(0, 0, fz * 0.14) * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, false)
		ctx:Cylinder(limb, "HammerGlowingCore_" .. fz, 0.42, 1.20 * s, 1.20 * s, cheekCF * CFrame.new(0, 0, fz * 0.18) * CFrame.Angles(0, math.rad(90), 0), pal.Neon, pal.Tier >= 3, false)
	end

	ctx:PointedSpike(limb, "HammerTopSpike", 1.32 * s, 2.05 * s, 1.20 * s, headCF * CFrame.new(0, fullH * 0.5 + 0.10, 0), pal.Accent, false)

	if pal.Tier >= 6 then
		local vfxHost = ctx:Block(limb, "HammerVFXAnchor", Vector3.new(0.4, 0.4, 0.4), origin * CFrame.new(0, 7.8, 0), pal.Neon, true, false)
		vfxHost.Transparency = 1
		Effects.AttachMythicWeaponVFX(ctx, vfxHost, pal, {
			BottomY = -5.5,
			TopY = 7.0,
			SpiralRadius = 1.0,
			CurveSize = 2.5,
			LightRange4x = 26.0,
		})
	end
end

-- ============================================================================
-- 8. REUSABLE FRAMED TOWER SHIELD (for Heavy Tanks!)
-- ============================================================================
function Weapons.BuildTowerShield(ctx: RigContext, limb: BasePart, pal: RarityPalette, shieldCF: CFrame)
	local shW, bodyH, tipH, topPeakH = 7.0, 8.2, 2.5, 1.2
	ctx:Block(limb, "TowerShieldBack", Vector3.new(shW, bodyH, 0.70), shieldCF, pal.Base, false, true)
	ctx:Block(limb, "TowerShieldField", Vector3.new(shW - 1.0, bodyH - 0.78, 0.82), shieldCF * CFrame.new(0, 0, -0.08), pal.Dark, false, false)
	ctx:PointedSpike(limb, "TowerShieldTop", shW - 0.52, topPeakH, 0.80, shieldCF * CFrame.new(0, bodyH * 0.5 - 0.05, -0.06), pal.Dark, false)
	ctx:PointedSpike(limb, "TowerShieldBot", shW - 0.52, tipH, 0.80, shieldCF * CFrame.new(0, -bodyH * 0.5 + 0.05, -0.06) * CFrame.Angles(0, 0, math.rad(180)), pal.Dark, false)

	local fw = 0.58
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(limb, "TowerFrameSide_" .. s, Vector3.new(fw, bodyH + 0.28, 1.04), shieldCF * CFrame.new(s * (shW * 0.5 - fw * 0.32), 0, -0.14), pal.Accent, false, false)
		local tdx, tdy = shW * 0.5, topPeakH
		ctx:Block(limb, "TowerFrameTop_" .. s, Vector3.new(math.sqrt(tdx * tdx + tdy * tdy) + 0.28, fw, 1.06), shieldCF * CFrame.new(s * tdx * 0.5, bodyH * 0.5 + tdy * 0.5, -0.14) * CFrame.Angles(0, 0, -s * math.atan2(tdy, tdx)), pal.Accent, false, false)
		local bdx, bdy = shW * 0.5, tipH
		ctx:Block(limb, "TowerFrameBot_" .. s, Vector3.new(math.sqrt(bdx * bdx + bdy * bdy) + 0.30, fw, 1.06), shieldCF * CFrame.new(s * bdx * 0.5, -bodyH * 0.5 - bdy * 0.5, -0.14) * CFrame.Angles(0, 0, s * math.atan2(bdy, bdx)), pal.Accent, false, false)
	end

	Emblem.BuildSunburst3D(ctx, limb, pal, shieldCF * CFrame.new(0, 0.45, -0.58), 0.88, "TowerSun", 8)
	ctx:Block(limb, "TowerNeonCrossV", Vector3.new(0.40, bodyH + 1.6, 0.88), shieldCF * CFrame.new(0, -0.25, -0.10), pal.Neon, pal.Tier >= 4, false)
	ctx:Block(limb, "TowerNeonCrossH", Vector3.new(shW - 1.4, 0.36, 0.88), shieldCF * CFrame.new(0, 0.45, -0.10), pal.Neon, pal.Tier >= 4, false)
end

-- ============================================================================
-- 9. COMMON / PROFILE-SPECIFIC WEAPONS (Pitchfork, Spiked Mace, Spear, Round Shield, Broom, Potion Flask, Star Wand, Crystal Staff!)
-- ============================================================================
function Weapons.BuildPitchfork(ctx: RigContext, limb: BasePart, pal: RarityPalette, baseCF: CFrame)
	local origin = baseCF * CFrame.Angles(0, math.rad(90), 0)
	ctx:Cylinder(limb, "ForkPole", 16.5, 0.85, 0.85, origin * CFrame.new(0, 3.8, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	for w = -1, 2 do
		ctx:Cylinder(limb, "ForkWrap_" .. (w + 2), 0.30, 1.02, 1.02, origin * CFrame.new(0, w * 1.4, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	end
	ctx:Cylinder(limb, "ForkSocket", 1.15, 1.35, 1.35, origin * CFrame.new(0, 12.1, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, false)
	ctx:Block(limb, "ForkCrossbar", Vector3.new(4.4, 0.72, 0.72), origin * CFrame.new(0, 12.85, 0), pal.Base, false, true)
	for idx, px in ipairs({ -1.95, 0, 1.95 }) do
		local pH = if idx == 2 then 4.2 else 3.85
		ctx:Cylinder(limb, "ForkTine_" .. idx, pH * 0.65, 0.42, 0.42, origin * CFrame.new(px, 12.85 + pH * 0.34, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, false)
		ctx:PointedSpike(limb, "ForkTineTip_" .. idx, 0.48, pH * 0.42, 0.44, origin * CFrame.new(px, 12.85 + pH * 0.65, 0), pal.Base, false)
	end
end

function Weapons.BuildSpikedMace(ctx: RigContext, limb: BasePart, pal: RarityPalette, baseCF: CFrame)
	local origin = baseCF * CFrame.Angles(0, math.rad(90), 0)
	ctx:Cylinder(limb, "MacePommel", 0.95, 1.42, 1.42, origin * CFrame.new(0, -2.55, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(limb, "MaceShaft", 12.8, 0.96, 0.96, origin * CFrame.new(0, 3.65, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	for w = 0, 4 do
		ctx:Cylinder(limb, "MaceGrip_" .. w, 0.28, 1.18, 1.18, origin * CFrame.new(0, -1.6 + w * 0.72, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	end
	local headCF = origin * CFrame.new(0, 10.6, 0)
	ctx:Cylinder(limb, "MaceHeadCore", 4.6, 2.75, 2.75, headCF * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
	ctx:Cylinder(limb, "MaceHeadBandT", 0.45, 2.95, 2.95, headCF * CFrame.new(0, 1.85, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(limb, "MaceHeadBandB", 0.45, 2.95, 2.95, headCF * CFrame.new(0, -1.85, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:PointedSpike(limb, "MaceTopSpike", 1.25, 1.85, 1.25, headCF * CFrame.new(0, 2.30, 0), pal.Accent, false)
	for row = -1, 1, 2 do
		for i = 0, 3 do
			local a = math.rad(i * 90 + (if row > 0 then 45 else 0))
			ctx:PointedSpike(limb, string.format("MaceSpike_%d_%d", row, i), 0.72, 1.15, 0.72, headCF * CFrame.new(0, row * 0.85, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -1.32) * CFrame.Angles(math.rad(-90), 0, 0), pal.Accent, false)
		end
	end
end

function Weapons.BuildSpear(ctx: RigContext, limb: BasePart, pal: RarityPalette, baseCF: CFrame)
	local origin = baseCF * CFrame.Angles(0, math.rad(90), 0)
	ctx:Cylinder(limb, "SpearButt", 1.1, 1.15, 1.15, origin * CFrame.new(0, -4.8, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(limb, "SpearShaft", 17.8, 0.88, 0.88, origin * CFrame.new(0, 4.1, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	for w = -1, 2 do
		ctx:Cylinder(limb, "SpearWrap_" .. (w + 2), 0.30, 1.08, 1.08, origin * CFrame.new(0, w * 1.35, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	end
	ctx:Cylinder(limb, "SpearCollar", 1.25, 1.48, 1.48, origin * CFrame.new(0, 13.1, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Block(limb, "SpearCrossLugs", Vector3.new(2.85, 0.55, 0.65), origin * CFrame.new(0, 13.65, 0), pal.Accent, false, false)
	ctx:PointedSpike(limb, "SpearBladeMain", 2.15, 4.65, 0.62, origin * CFrame.new(0, 13.85, 0), pal.Base, false)
	ctx:PointedSpike(limb, "SpearBladeSpine", 0.62, 3.85, 0.78, origin * CFrame.new(0, 13.85, 0), pal.Accent, false)
end

function Weapons.BuildRoundShield(ctx: RigContext, limb: BasePart, pal: RarityPalette, shieldCF: CFrame)
	ctx:Cylinder(limb, "RoundShieldRim", 0.72, 6.25, 6.25, shieldCF * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, true)
	ctx:Cylinder(limb, "RoundShieldWood", 0.82, 5.25, 5.25, shieldCF * CFrame.Angles(0, math.rad(90), 0), pal.Dark, false, true)
	ctx:Cylinder(limb, "RoundShieldBoss", 1.15, 2.05, 2.05, shieldCF * CFrame.new(0, 0, -0.18) * CFrame.Angles(0, math.rad(90), 0), pal.Base, false, false)
	for i = 0, 5 do
		local a = math.rad(i * 60)
		ctx:Cylinder(limb, "RoundShieldRivet_" .. i, 0.92, 0.45, 0.45, shieldCF * CFrame.new(math.sin(a) * 2.85, math.cos(a) * 2.85, -0.05) * CFrame.Angles(0, math.rad(90), 0), pal.Base, false, false)
	end
end

function Weapons.BuildWitchBroom(ctx: RigContext, limb: BasePart, pal: RarityPalette, staffCF: CFrame)
	ctx:Cylinder(limb, "BroomStick", 17.4, 0.88, 0.88, staffCF * CFrame.new(0, 2.6, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	ctx:Cylinder(limb, "BroomTieBand", 0.85, 2.25, 2.25, staffCF * CFrame.new(0, -4.6, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(limb, "BroomStrawCore", 3.6, 3.1, 3.1, staffCF * CFrame.new(0, -6.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(204, 168, 92), false, true)
	for i = 0, 5 do
		local a = math.rad(i * 60)
		ctx:Wedge(limb, "BroomStrawTuft_" .. i, Vector3.new(1.15, 3.85, 1.05), staffCF * CFrame.new(math.sin(a) * 1.45, -6.65, math.cos(a) * 1.45) * CFrame.Angles(0, a, 0), Color3.fromRGB(218, 182, 102), false, false)
	end
end

function Weapons.BuildPotionFlask(ctx: RigContext, limb: BasePart, pal: RarityPalette, flaskCF: CFrame, liquidCol: Color3?)
	local liq = liquidCol or pal.Neon
	local bulb = Instance.new("Part")
	bulb.Name = "PotionLiquidBulb"
	bulb.Shape = Enum.PartType.Ball
	bulb.Size = Vector3.new(2.75, 2.75, 2.75)
	bulb.CFrame = flaskCF
	Rig.StylePart(bulb, liq, true, false, ctx.ActiveMV)
	bulb.Parent = ctx.Model
	ctx:Register(limb, bulb)

	ctx:Cylinder(limb, "PotionRimBelt", 0.32, 2.88, 2.88, flaskCF * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(limb, "PotionNeck", 1.35, 1.05, 1.05, flaskCF * CFrame.new(0, 1.65, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(230, 240, 250), false, false)
	ctx:Cylinder(limb, "PotionLip", 0.35, 1.32, 1.32, flaskCF * CFrame.new(0, 2.25, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(limb, "PotionCork", 0.72, 0.85, 0.85, flaskCF * CFrame.new(0, 2.58, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(142, 96, 56), false, false)
end

function Weapons.BuildStarWand(ctx: RigContext, limb: BasePart, pal: RarityPalette, wandCF: CFrame)
	ctx:Cylinder(limb, "WandShaft", 12.2, 0.78, 0.78, wandCF * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, true)
	for w = -1, 2 do
		ctx:Cylinder(limb, "WandWrap_" .. (w + 2), 0.28, 0.98, 0.98, wandCF * CFrame.new(0, w * 1.15, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
	end
	local starCF = wandCF * CFrame.new(0, 10.6, 0)
	ctx:Cylinder(limb, "WandStarCore", 0.85, 2.25, 2.25, starCF * CFrame.Angles(0, math.rad(90), 0), pal.Neon, true, false)
	for i = 0, 4 do
		local a = math.rad(i * 72)
		ctx:PointedSpike(limb, "WandStarRay_" .. i, 1.15, 2.45, 0.72, starCF * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.95, 0), pal.Neon, true)
	end
	if pal.Tier >= 5 then
		local anchor = ctx:Block(limb, "WandStreamAnchor", Vector3.new(0.3, 0.3, 0.3), wandCF, pal.Neon, true, false)
		anchor.Transparency = 1
		Effects.AttachStaffEnergyStream(ctx, anchor, pal, { BottomY = -2.2, CrownY = 10.6, StreamRadius = 0.85, RingRadius = 3.15 })
	end
end

function Weapons.BuildCrystalStaff(ctx: RigContext, limb: BasePart, pal: RarityPalette, staffCF: CFrame, useOrb: boolean?)
	ctx:PointedSpike(limb, "CStaffBotTip", 1.05, 1.45, 1.05, staffCF * CFrame.new(0, -6.0, 0) * CFrame.Angles(0, 0, math.rad(180)), pal.Accent, false)
	ctx:Cylinder(limb, "CStaffShaft", 17.6, 0.96, 0.96, staffCF * CFrame.new(0, 2.8, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, true)
	for w = -2, 3 do
		ctx:Cylinder(limb, "CStaffWrap_" .. (w + 3), 0.34, 1.18, 1.18, staffCF * CFrame.new(0, w * 1.65, 0) * CFrame.Angles(0, 0, math.rad(90 + (if w % 2 == 0 then 12 else -12))), pal.Accent, false, false)
	end
	-- Hand-Guard Ring for Tier >= 3!
	if pal.Tier >= 3 then
		ctx:Block(limb, "CStaffGuardTop", Vector3.new(0.52, 0.42, 2.55), staffCF * CFrame.new(0, 1.50, -0.82), pal.Accent, false, false)
		ctx:Block(limb, "CStaffGuardBot", Vector3.new(0.52, 0.42, 2.55), staffCF * CFrame.new(0, -1.50, -0.82), pal.Accent, false, false)
		ctx:Block(limb, "CStaffGuardFront", Vector3.new(0.55, 3.30, 0.46), staffCF * CFrame.new(0, 0, -1.98), pal.Accent, false, false)
	end
	ctx:Cylinder(limb, "CStaffNeck", 1.25, 1.82, 1.82, staffCF * CFrame.new(0, 11.6, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	-- 4-Prong Sculpted Claw Cradle
	for p = 0, 3 do
		local a = math.rad(p * 90 + 45)
		ctx:PointedSpike(limb, "CStaffClaw_" .. p, 0.85, 2.65, 0.46, staffCF * CFrame.new(0, 12.15, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -1.25) * CFrame.Angles(math.rad(-26), 0, 0), pal.Accent, false)
	end
	local topCF = staffCF * CFrame.new(0, 14.45, 0)
	if useOrb then
		local orb = Instance.new("Part")
		orb.Name = "CStaffOrb"
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(2.95, 2.95, 2.95)
		orb.CFrame = topCF
		Rig.StylePart(orb, pal.Neon, true, false, ctx.ActiveMV)
		orb.Parent = ctx.Model
		ctx:Register(limb, orb)
	else
		ctx:Block(limb, "CStaffCrystalCore", Vector3.new(1.55, 1.95, 1.55), topCF * CFrame.Angles(0, math.rad(45), 0), pal.Neon, true, false)
		ctx:PointedSpike(limb, "CStaffCrystalTop", 1.55, 1.95, 1.55, topCF * CFrame.new(0, 0.98, 0) * CFrame.Angles(0, math.rad(45), 0), pal.Neon, true)
		ctx:PointedSpike(limb, "CStaffCrystalBot", 1.55, 1.45, 1.55, topCF * CFrame.new(0, -0.98, 0) * CFrame.Angles(0, math.rad(45), math.rad(180)), pal.Neon, true)
	end

	if pal.Tier >= 5 then
		local anchor = ctx:Block(limb, "CStaffStreamAnchor", Vector3.new(0.4, 0.4, 0.4), staffCF, pal.Neon, true, false)
		anchor.Transparency = 1
		Effects.AttachStaffEnergyStream(ctx, anchor, pal, { BottomY = -5.8, CrownY = 14.45, StreamRadius = 1.05, RingRadius = 3.85 })
	elseif pal.Tier >= 3 then
		local pl = Instance.new("PointLight")
		pl.Name = "CStaffGlow"
		pl.Color = pal.Neon
		pl.Brightness = 1.15
		pl.Range = 20.0
		pl.Shadows = false
		pl.Parent = ctx.RightArm
	end
end

return Weapons
