--!strict
-- HeroKit/Body.luau
-- Modul BADAN: Gorget, Layered Protruding Chest Cuirass, Backplate, Waist Belt & Tassets,
-- Gold-Framed Pointed Tabards, Thigh Cuisses, 3D Faceted Knee Poleyns, & 3-Step Sabaton Boots.

local Palettes = require(script.Parent.Palettes)
local Rig = require(script.Parent.Rig)

type RigContext = Rig.RigContext
type RarityPalette = Palettes.RarityPalette

export type BodyOptions = {
	FrontPlastronFramed: boolean?, -- default true (framed dark contrast plastron behind chest emblem)
	TabardLength: number?,         -- default 4.15
	BackTabardLength: number?,     -- default 3.65
	HasTassets: boolean?,          -- default true
	LegThicknessScale: number?,    -- default 1.0 (e.g. 1.20 for Tank heavier leg/boot/knee guards!)
}

local Body = {}

function Body.BuildTorsoArmor(ctx: RigContext, pal: RarityPalette, opts: BodyOptions?)
	local torso = ctx.Torso
	local framed = if opts and opts.FrontPlastronFramed ~= nil then opts.FrontPlastronFramed else true
	local ws = ctx.WidthScale
	local ds = ctx.DepthScale
	local frontZ = -2.0 * ds
	local backZ = 2.0 * ds

	-- Armored Gorget Collar (thicker & broader on Tank!)
	ctx:Cylinder(torso, "GorgetCollar", 1.05 * ds, 5.55 * ws, 5.0 * ds, CFrame.new(0, 15.95, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
	ctx:Cylinder(torso, "GorgetGoldRim", 0.36, 5.82 * ws, 5.25 * ds, CFrame.new(0, 16.25, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Wedge(torso, "CollarSlope_" .. s, Vector3.new(3.8 * ds, 1.05, 2.2 * ws), CFrame.new(s * 2.9 * ws, 16.05, 0) * CFrame.Angles(0, math.rad(-s * 90), 0), pal.Base, false, false)
	end

	-- Protruding Base Cuirass + Wedge Side Bevels
	local cuirassThick = 0.95 * ds
	ctx:Block(torso, "ChestCuirassBase", Vector3.new(7.5 * ws, 4.9, cuirassThick), CFrame.new(0, 13.35, frontZ - 0.18 * ds), pal.Base, false, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Wedge(
			torso,
			"ChestSideBevel_" .. s,
			Vector3.new(4.9, cuirassThick, 0.70 * ws),
			CFrame.new(s * 4.05 * ws, 13.35, frontZ - 0.18 * ds) * CFrame.Angles(math.rad(90), 0, math.rad(-s * 90)),
			pal.Base,
			false,
			false
		)
	end

	-- Stepped Abdominal Lames
	ctx:Block(torso, "AbLame1", Vector3.new(6.8 * ws, 1.05, 0.82 * ds), CFrame.new(0, 10.45, frontZ - 0.10 * ds), pal.Base, false, false)
	ctx:Block(torso, "AbLame1Trim", Vector3.new(6.95 * ws, 0.26, 0.88 * ds), CFrame.new(0, 9.95, frontZ - 0.12 * ds), pal.Accent, false, false)
	ctx:Block(torso, "AbLame2", Vector3.new(6.2 * ws, 0.95, 0.72 * ds), CFrame.new(0, 9.42, frontZ - 0.04 * ds), pal.Dark, false, false)

	-- Protruding Upper Plastron Layer 2 (1 solid Accent frame block + 1 Dark inset block = zero seams!)
	if framed then
		ctx:Block(torso, "ChestPlastronFrame", Vector3.new(6.15 * ws, 4.15, 0.65 * ds), CFrame.new(0, 13.35, frontZ - 0.62 * ds), pal.Accent, false, false)
		ctx:Block(torso, "ChestPlastronDark", Vector3.new(5.52 * ws, 3.52, 0.70 * ds), CFrame.new(0, 13.35, frontZ - 0.68 * ds), pal.Dark, false, false)
	end

	-- Layered Armored Backplate
	ctx:Block(torso, "BackCuirass", Vector3.new(7.4 * ws, 5.6, 0.90 * ds), CFrame.new(0, 13.0, backZ + 0.14 * ds), pal.Base, false, true)
	ctx:Block(torso, "BackSpinePlate", Vector3.new(2.4 * ws, 5.8, 0.58 * ds), CFrame.new(0, 13.0, backZ + 0.58 * ds), pal.Dark, false, false)
	ctx:Block(torso, "BackTrim", Vector3.new(7.6 * ws, 0.36, 0.96 * ds), CFrame.new(0, 10.2, backZ + 0.16 * ds), pal.Accent, false, false)
end

function Body.BuildWaistAndTabards(ctx: RigContext, pal: RarityPalette, opts: BodyOptions?)
	local torso = ctx.Torso
	local ws = ctx.WidthScale
	local ds = ctx.DepthScale
	local hasTassets = if opts and opts.HasTassets ~= nil then opts.HasTassets else true
	local frontLen = if opts and opts.TabardLength then opts.TabardLength else 4.15
	local backLen = if opts and opts.BackTabardLength then opts.BackTabardLength else 3.65

	-- Armored Waist Belt & Buckle
	ctx:Block(torso, "WaistBeltMain", Vector3.new(8.5 * ws, 1.20, 4.7 * ds), CFrame.new(0, 8.55, 0), pal.Dark, false, false)
	ctx:Block(torso, "WaistBeltTrimTop", Vector3.new(8.65 * ws, 0.26, 4.82 * ds), CFrame.new(0, 9.14, 0), pal.Accent, false, false)
	ctx:Block(torso, "WaistBeltTrimBot", Vector3.new(8.65 * ws, 0.26, 4.82 * ds), CFrame.new(0, 7.96, 0), pal.Accent, false, false)
	ctx:Block(torso, "BeltBuckleFrame", Vector3.new(1.95 * ws, 1.48, 0.58 * ds), CFrame.new(0, 8.55, -2.48 * ds), pal.Accent, false, false)
	ctx:Block(torso, "BeltBuckleGem", Vector3.new(0.88, 0.88, 0.65 * ds), CFrame.new(0, 8.55, -2.52 * ds) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 4, false)

	-- 2-Tier Angled Hip Tassets
	if hasTassets then
		for _, s in ipairs({ -1, 1 }) do
			local tx = s * 4.35 * ws
			local tilt = CFrame.Angles(0, 0, math.rad(-s * 12))
			ctx:Block(torso, "TassetTop_" .. s, Vector3.new(0.82 * ds, 2.15, 4.2 * ds), CFrame.new(tx, 7.25, 0) * tilt, pal.Base, false, false)
			ctx:Block(torso, "TassetTopTrim_" .. s, Vector3.new(0.90 * ds, 0.30, 4.3 * ds), CFrame.new(tx + s * 0.12, 6.20, 0) * tilt, pal.Accent, false, false)
			ctx:Wedge(
				torso,
				"TassetBotFlare_" .. s,
				Vector3.new(3.8 * ds, 1.90, 0.78 * ds),
				CFrame.new(tx + s * 0.32, 5.25, 0) * tilt * CFrame.Angles(0, math.rad(-s * 90), 0),
				pal.Dark,
				false,
				false
			)
			ctx:Block(torso, "TassetBotTrim_" .. s, Vector3.new(0.88 * ds, 0.30, 3.9 * ds), CFrame.new(tx + s * 0.52, 4.30, 0) * tilt, pal.Accent, false, false)
		end
	end

	-- Framed Pointed Chevron Front & Back Tabards
	local function buildTabard(zPos: number, zSign: number, prefix: string, bodyH: number)
		local topY = 7.95
		local midY = topY - bodyH * 0.5
		local botRectY = topY - bodyH
		local tabW = 3.85 * ws
		local tipH = 1.45

		ctx:Block(torso, prefix .. "_Cloth", Vector3.new(tabW, bodyH, 0.44), CFrame.new(0, midY, zPos), pal.Dark, false, true)
		ctx:PointedSpike(
			torso,
			prefix .. "_ChevronTip",
			tabW,
			tipH,
			0.44,
			CFrame.new(0, botRectY, zPos) * CFrame.Angles(0, 0, math.rad(180)),
			pal.Dark,
			false
		)

		local sideFrameW = 0.36
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(
				torso,
				prefix .. "_FrameSide_" .. s,
				Vector3.new(sideFrameW, bodyH + 0.15, 0.56),
				CFrame.new(s * (tabW * 0.5 + sideFrameW * 0.35), midY, zPos - zSign * 0.04),
				pal.Accent,
				false,
				false
			)
			local dx = tabW * 0.5 + sideFrameW * 0.35
			local dy = tipH + 0.18
			local barLen = math.sqrt(dx * dx + dy * dy)
			local barAng = math.atan2(dy, dx)
			ctx:Block(
				torso,
				prefix .. "_FrameV_" .. s,
				Vector3.new(barLen + 0.22, 0.36, 0.58),
				CFrame.new(s * dx * 0.5, botRectY - dy * 0.5, zPos - zSign * 0.05) * CFrame.Angles(0, 0, s * barAng),
				pal.Accent,
				false,
				false
			)
		end

		if zSign > 0 then
			ctx:PointedSpike(torso, prefix .. "_CrestTri", 1.18, 1.08, 0.30, CFrame.new(0, midY + 0.25, zPos - 0.26), pal.Accent, false)
			ctx:Cylinder(torso, prefix .. "_CrestBase", 0.32, 0.98, 0.98, CFrame.new(0, midY + 0.15, zPos - 0.24) * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, false)
		end
	end

	buildTabard(-2.42 * ds, 1, "FrontTabard", frontLen)
	buildTabard(2.38 * ds, -1, "BackTabard", backLen)
end

function Body.BuildArmoredLegsAndBoots(ctx: RigContext, pal: RarityPalette, opts: BodyOptions?)
	local lt = (if opts and opts.LegThicknessScale then opts.LegThicknessScale else 1.0) * math.max(1.0, ctx.WidthScale * 0.98)
	local ld = (if opts and opts.LegThicknessScale then opts.LegThicknessScale else 1.0) * ctx.DepthScale

	local function buildOneLeg(leg: BasePart, side: number)
		local tag = if side < 0 then "L" else "R"
		local lx = side * ctx.LegX

		-- Thigh Cuisse (heavier & thicker on Tank!)
		ctx:Block(leg, "ThighPlate_" .. tag, Vector3.new(3.95 * lt, 2.40, 4.05 * ld), CFrame.new(lx, 6.25, -0.05 * ld), pal.Base, false, true)
		ctx:Block(leg, "ThighTrimBand_" .. tag, Vector3.new(4.10 * lt, 0.30, 4.20 * ld), CFrame.new(lx, 5.05, -0.05 * ld), pal.Accent, false, false)

		-- 3D Faceted Knee Guard (Poleyn - thicker & wider on Tank!)
		local kScale = if opts and opts.LegThicknessScale then opts.LegThicknessScale else 1.0
		ctx:Cylinder(leg, "KneeHinge_" .. tag, 4.25 * lt, 1.10 * kScale, 1.10 * kScale, CFrame.new(lx, 4.28, -1.65 * ld), pal.Dark, false, false)
		local kneeCF = CFrame.new(lx, 4.28, -2.18 * ld)
		ctx:Block(leg, "KneeBackPlate_" .. tag, Vector3.new(2.65 * kScale, 1.75 * kScale, 0.50 * kScale), kneeCF, pal.Accent, false, false)
		for q = 0, 3 do
			local kw = 0.88 * kScale
			ctx:CornerWedge(
				leg,
				string.format("KneeFacet_%s_%d", tag, q),
				Vector3.new(kw, 0.65 * kScale, kw),
				kneeCF * CFrame.new(0, 0, -0.25 * kScale) * CFrame.Angles(math.rad(-90), 0, math.rad(q * 90)) * CFrame.new(kw * 0.5, 0, kw * 0.5),
				pal.Base,
				false,
				false
			)
		end
		ctx:Wedge(
			leg,
			"KneeSideWing_" .. tag,
			Vector3.new(0.62 * kScale, 1.65 * kScale, 1.25 * kScale),
			CFrame.new(lx + side * 2.15 * lt, 4.35, -1.35 * ld) * CFrame.Angles(0, math.rad(-side * 25), 0),
			pal.Accent,
			false,
			false
		)

		-- Shin Greave (thicker armor shell on Tank!)
		ctx:Block(leg, "ShinGreave_" .. tag, Vector3.new(4.06 * lt, 2.30, 4.16 * ld), CFrame.new(lx, 2.72, -0.08 * ld), pal.Base, false, true)
		ctx:Block(leg, "ShinRidge_" .. tag, Vector3.new(0.54 * kScale, 2.35, 0.44 * kScale), CFrame.new(lx, 2.72, -2.22 * ld), pal.Accent, false, false)
		ctx:Block(leg, "AnkleTrim_" .. tag, Vector3.new(4.22 * lt, 0.30, 4.32 * ld), CFrame.new(lx, 1.58, -0.10 * ld), pal.Accent, false, false)

		-- 3-Tier Stepped Sabaton Boot + Wedge & CornerWedge Pointed Toe-Cap
		ctx:Block(leg, "BootSole_" .. tag, Vector3.new(4.28 * lt, 0.48, 5.60 * ld), CFrame.new(lx, 0.24, -0.68 * ld), pal.Dark, false, true)
		ctx:Block(leg, "BootStep1_" .. tag, Vector3.new(4.15 * lt, 1.15, 3.88 * ld), CFrame.new(lx, 1.02, 0.05), pal.Base, false, true)
		ctx:Block(leg, "BootStep2_" .. tag, Vector3.new(3.96 * lt, 0.92, 1.28 * ld), CFrame.new(lx, 0.90, -2.05 * ld), pal.Dark, false, false)
		ctx:Block(leg, "BootStep2Trim_" .. tag, Vector3.new(4.06 * lt, 0.24, 1.34 * ld), CFrame.new(lx, 1.36, -2.05 * ld), pal.Accent, false, false)
		ctx:Block(leg, "BootStep3_" .. tag, Vector3.new(3.76 * lt, 0.70, 0.98 * ld), CFrame.new(lx, 0.80, -2.65 * ld), pal.Base, false, false)

		local toeZ = -3.18 * ld
		local toeW = 1.94 * lt
		local cornerW = 0.91 * lt
		ctx:Wedge(leg, "BootToeCenter_" .. tag, Vector3.new(toeW, 0.72, 1.08 * ld), CFrame.new(lx, 0.82, toeZ), pal.Base, false, false)
		ctx:CornerWedge(
			leg,
			"BootToeCornerL_" .. tag,
			Vector3.new(cornerW, 0.72, 1.08 * ld),
			CFrame.new(lx - (toeW * 0.5 + cornerW * 0.5), 0.82, toeZ) * CFrame.Angles(0, math.rad(90), 0),
			pal.Accent,
			false,
			false
		)
		ctx:CornerWedge(
			leg,
			"BootToeCornerR_" .. tag,
			Vector3.new(1.08 * ld, 0.72, cornerW),
			CFrame.new(lx + (toeW * 0.5 + cornerW * 0.5), 0.82, toeZ) * CFrame.Angles(0, math.rad(180), 0),
			pal.Accent,
			false,
			false
		)
	end

	buildOneLeg(ctx.LeftLeg, -1)
	buildOneLeg(ctx.RightLeg, 1)
end

function Body.BuildFullKnightBody(ctx: RigContext, pal: RarityPalette, opts: BodyOptions?)
	Body.BuildTorsoArmor(ctx, pal, opts)
	Body.BuildWaistAndTabards(ctx, pal, opts)
	Body.BuildArmoredLegsAndBoots(ctx, pal, opts)
end

return Body
