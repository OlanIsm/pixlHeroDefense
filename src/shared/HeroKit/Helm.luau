--!strict
-- HeroKit/Helm.luau
-- Modul HELM: Cylindrical CSG Inset-Visor Greathelm, Protruding CSG Brow, 12 Cheek Breather Vents,
-- Royal Crown, Crest Plume, Sculpted Valkyrie/Paladin Side Wings, or Curved Demon Horns.

local Palettes = require(script.Parent.Palettes)
local Rig = require(script.Parent.Rig)

type RigContext = Rig.RigContext
type RarityPalette = Palettes.RarityPalette

export type HelmOptions = {
	HasCrown: boolean?,                                            -- default true for Royal/Divine Knights
	Crest: ("Plume" | "SideWings" | "Horns" | "HeavyFortress" | "None")?, -- modular top/side crest
	EyeGlow: boolean?,                                             -- default true for Tier >= 3
}

local Helm = {}

function Helm.BuildGreathelm(ctx: RigContext, pal: RarityPalette, opts: HelmOptions?)
	local head = ctx.Head
	local hasCrown = if opts and opts.HasCrown ~= nil then opts.HasCrown else true
	local crest = if opts and opts.Crest then opts.Crest else "Plume"
	local eyeGlow = if opts and opts.EyeGlow ~= nil then opts.EyeGlow else (pal.Tier >= 3)

	-- 1. Main Cylindrical Helmet Barrel with REAL CSG Carved Inset Horizontal Visor
	local helmRaw = Instance.new("Part")
	helmRaw.Shape = Enum.PartType.Cylinder
	helmRaw.Size = Vector3.new(5.5, 5.85, 5.85)
	helmRaw.CFrame = CFrame.new(0, 18.8, 0) * CFrame.Angles(0, 0, math.rad(90))

	local visorCutH = Instance.new("Part")
	visorCutH.Size = Vector3.new(4.25, 0.86, 1.75)
	visorCutH.CFrame = CFrame.new(0, 19.06, -2.55)

	ctx:CSGSubtract(head, "HelmCylinderCSG", helmRaw, { visorCutH }, pal.Base, false, true)

	-- Rounded Dome Bevel Cap atop Cylinder
	local capBall = Instance.new("Part")
	capBall.Shape = Enum.PartType.Ball
	capBall.Size = Vector3.new(5.85, 1.45, 5.85)
	capBall.CFrame = CFrame.new(0, 21.48, 0)
	local capCut = Instance.new("Part")
	capCut.Size = Vector3.new(7.0, 2.0, 7.0)
	capCut.CFrame = CFrame.new(0, 20.48, 0)
	ctx:CSGSubtract(head, "HelmTopDomeCSG", capBall, { capCut }, pal.Base, false, true)

	-- 2. Deep Inset Visor Shadow + Recessed Glowing Eye Slit
	ctx:Block(head, "InsetVisorShadow", Vector3.new(4.05, 1.15, 1.05), CFrame.new(0, 19.06, -1.92), pal.Shadow, false, false)
	if eyeGlow then
		ctx:Block(head, "InsetVisorEyeNeon", Vector3.new(3.65, 0.36, 0.42), CFrame.new(0, 18.96, -2.26), pal.Neon, true, false)
	end

	-- 3. Protruding CSG Half-Cylinder Brow Ridge + Accent Lip + Fierce Wedge Scowl
	local browCyl = Instance.new("Part")
	browCyl.Shape = Enum.PartType.Cylinder
	browCyl.Size = Vector3.new(0.62, 6.32, 6.32)
	browCyl.CFrame = CFrame.new(0, 19.74, 0) * CFrame.Angles(0, 0, math.rad(90))
	local browBackCut = Instance.new("Part")
	browBackCut.Size = Vector3.new(7.5, 2.0, 4.9)
	browBackCut.CFrame = CFrame.new(0, 19.74, 1.48)
	ctx:CSGSubtract(head, "HelmProtrudingBrowCSG", browCyl, { browBackCut }, pal.Base, false, false)

	local browTrim = Instance.new("Part")
	browTrim.Shape = Enum.PartType.Cylinder
	browTrim.Size = Vector3.new(0.26, 6.40, 6.40)
	browTrim.CFrame = CFrame.new(0, 19.48, 0) * CFrame.Angles(0, 0, math.rad(90))
	local browTrimCut = Instance.new("Part")
	browTrimCut.Size = Vector3.new(7.5, 1.5, 5.1)
	browTrimCut.CFrame = CFrame.new(0, 19.48, 1.48)
	ctx:CSGSubtract(head, "HelmBrowLipCSG", browTrim, { browTrimCut }, pal.Accent, false, false)

	for _, s in ipairs({ -1, 1 }) do
		ctx:Wedge(
			head,
			if s < 0 then "BrowScowlL" else "BrowScowlR",
			Vector3.new(0.52, 0.46, 1.80),
			CFrame.new(s * 1.15, 19.56, -3.04) * CFrame.Angles(0, math.rad(-s * 90), math.rad(-s * 7)),
			pal.Accent,
			false,
			false
		)
	end

	-- 4. Crusader Vertical Cross-Bridge & Chin Rim
	ctx:Block(head, "HelmCrossUpper", Vector3.new(0.76, 1.55, 0.48), CFrame.new(0, 20.45, -2.92), pal.Accent, false, false)
	ctx:Block(head, "HelmNasalGuard", Vector3.new(0.74, 2.75, 0.56), CFrame.new(0, 17.65, -2.90), pal.Accent, false, false)
	ctx:Cylinder(head, "HelmChinRim", 0.48, 6.12, 6.12, CFrame.new(0, 16.24, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)

	-- 5. Ventilasi: 12 Recessed Cylindrical Cheek Breather Vents
	for _, side in ipairs({ -1, 1 }) do
		for colIdx, deg in ipairs({ 20, 33 }) do
			local rad = math.rad(side * deg)
			for rowIdx = 0, 2 do
				local vy = 16.95 + rowIdx * 0.56
				local rDist = 2.82
				local vx = math.sin(rad) * rDist
				local vz = -math.cos(rad) * rDist
				ctx:Cylinder(
					head,
					string.format("HelmVent_%d_%d_%d", side, colIdx, rowIdx),
					0.40,
					0.32,
					0.32,
					CFrame.lookAt(Vector3.new(vx, vy, vz), Vector3.new(vx * 2, vy, vz * 2)) * CFrame.Angles(0, math.rad(90), 0),
					pal.Shadow,
					false,
					false
				)
			end
		end
	end

	-- 6. Mahkota: Royal Crown Circlet + 8 Sculpted Double-Wedge Prongs + Front Gem
	if hasCrown then
		ctx:Cylinder(head, "CrownBand", 0.68, 6.24, 6.24, CFrame.new(0, 21.36, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		for i = 0, 7 do
			local a = math.rad(i * 45)
			local prongH = if i == 0 then 1.65 elseif i % 2 == 0 then 1.38 else 1.02
			local r = 2.92
			local px = math.sin(a) * r
			local pz = -math.cos(a) * r
			ctx:PointedSpike(head, "CrownProng_" .. i, 0.86, prongH, 0.44, CFrame.new(px, 21.68, pz) * CFrame.Angles(0, -a, 0), pal.Accent, false)
		end
		ctx:Block(head, "CrownFrontGem", Vector3.new(0.82, 0.82, 0.48), CFrame.new(0, 21.55, -3.08) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 5, false)
	end

	-- 7. Modular Crest Attachments
	if crest == "Plume" then
		ctx:Cylinder(head, "PlumeMount", 1.1, 1.25, 1.25, CFrame.new(0, 22.35, -0.15) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		ctx:Wedge(head, "PlumeRise", Vector3.new(1.05, 1.65, 1.85), CFrame.new(0, 23.35, 0.15) * CFrame.Angles(math.rad(14), 0, 0), pal.Accent, false, false)
		ctx:Block(head, "PlumeArch", Vector3.new(1.02, 1.25, 2.55), CFrame.new(0, 23.85, 1.35) * CFrame.Angles(math.rad(-18), 0, 0), pal.Accent, false, false)
		ctx:Wedge(head, "PlumeTail", Vector3.new(0.96, 1.35, 2.15), CFrame.new(0, 23.05, 2.75) * CFrame.Angles(math.rad(-118), 0, 0), pal.Accent, false, false)
	elseif crest == "SideWings" then
		-- Sculpted Valkyrie/Paladin Side Helmet Wings (matches Heaven's Aegis & Holy Crusader!)
		for _, s in ipairs({ -1, 1 }) do
			local wTag = if s < 0 then "L" else "R"
			local mountCF = CFrame.new(s * 3.02, 19.75, -0.10) * CFrame.Angles(math.rad(-14), math.rad(s * 16), math.rad(-s * 18))
			ctx:Cylinder(head, "HelmWingHub_" .. wTag, 0.52, 1.25, 1.25, mountCF * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
			local feathers = {
				{ OffY = 0.65, OffZ = 0.25, Pitch = -20, Len = 3.45, W = 0.92, Col = pal.Accent },
				{ OffY = -0.15, OffZ = 0.72, Pitch = -40, Len = 2.85, W = 0.82, Col = pal.Base },
			}
			for fIdx, f in ipairs(feathers) do
				local fCF = mountCF * CFrame.new(s * 0.25, f.OffY, f.OffZ) * CFrame.Angles(math.rad(f.Pitch), 0, 0)
				ctx:PointedSpike(head, string.format("HelmWingFeather_%s_%d", wTag, fIdx), f.W, f.Len, 0.40, fCF, f.Col, false)
			end
		end
	elseif crest == "HeavyFortress" then
		-- Heavy Closed Sentinel Tank Helm Reinforcement: Bevelled Top Mohawk Ridge + Thick Cheek-Guard Flanges + Brow Crest!
		ctx:Block(head, "TankHelmTopBand", Vector3.new(1.35, 0.85, 5.85), CFrame.new(0, 22.15, 0), pal.Accent, false, false)
		ctx:Wedge(head, "TankHelmFrontSlope", Vector3.new(1.35, 0.95, 1.65), CFrame.new(0, 22.15, -3.15), pal.Accent, false, false)
		ctx:Wedge(head, "TankHelmBackSlope", Vector3.new(1.35, 0.95, 1.65), CFrame.new(0, 22.15, 3.15) * CFrame.Angles(0, math.rad(180), 0), pal.Accent, false, false)
		ctx:Block(head, "TankHelmFrontGem", Vector3.new(0.88, 0.88, 0.45), CFrame.new(0, 21.15, -3.02) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 5, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "TankEarGuard_" .. s, Vector3.new(0.65, 2.35, 1.85), CFrame.new(s * 3.05, 18.65, -0.15), pal.Dark, false, false)
			ctx:Cylinder(head, "TankEarBoss_" .. s, 0.78, 1.25, 1.25, CFrame.new(s * 3.15, 18.65, -0.15), pal.Accent, false, false)
		end
	elseif crest == "Horns" then
		-- Multi-segment curving cylindrical horns
		for _, s in ipairs({ -1, 1 }) do
			local hTag = if s < 0 then "L" else "R"
			local segs = {
				{ Pos = Vector3.new(s * 3.15, 19.8, -0.1), Ang = Vector3.new(8, 0, -s * 68), Len = 1.5, D = 1.25, Col = pal.Dark, Neon = false },
				{ Pos = Vector3.new(s * 4.35, 20.4, -0.2), Ang = Vector3.new(12, 0, -s * 42), Len = 1.5, D = 1.02, Col = pal.Dark, Neon = false },
				{ Pos = Vector3.new(s * 5.15, 21.4, -0.3), Ang = Vector3.new(14, 0, -s * 18), Len = 1.4, D = 0.82, Col = pal.Accent, Neon = false },
				{ Pos = Vector3.new(s * 5.45, 22.7, -0.35), Ang = Vector3.new(16, 0, 0), Len = 1.35, D = 0.64, Col = pal.Neon, Neon = pal.Tier >= 6 },
			}
			for idx, sg in ipairs(segs) do
				local cf = CFrame.new(sg.Pos) * CFrame.Angles(math.rad(sg.Ang.X), math.rad(sg.Ang.Y), math.rad(sg.Ang.Z))
				if idx < #segs then
					ctx:Cylinder(head, string.format("HelmHorn_%s_%d", hTag, idx), sg.Len, sg.D, sg.D, cf * CFrame.Angles(0, 0, math.rad(90)), sg.Col, sg.Neon, false)
				else
					ctx:PointedSpike(head, string.format("HelmHornTip_%s", hTag), sg.D, sg.Len, sg.D, cf, sg.Col, sg.Neon)
				end
			end
		end
	end
end

export type FaceStyle = "Neutral" | "Feminine" | "Elder" | "Goatee" | "WhiteBeard" | "DarkBeard"

-- True Rounded Robloxian Head (`SpecialMesh.MeshType.Head`) + Crisp Unclipped Face + Hair/Beard Options!
function Helm.BuildOpenRobloxianHead(ctx: RigContext, pal: RarityPalette, faceStyle: FaceStyle, hairColor: Color3?)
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

	local eyeCol = if pal.Tier >= 6 and faceStyle ~= "Feminine" then pal.Neon else Color3.fromRGB(18, 18, 24)
	local eyeNeon = (pal.Tier >= 6 and faceStyle ~= "Feminine")
	local mouthCol = Color3.fromRGB(36, 24, 24)
	local whiteHair = Color3.fromRGB(246, 248, 252)
	local darkHair = hairColor or Color3.fromRGB(38, 30, 26)

	if faceStyle == "Feminine" then
		ctx:Block(head, "EyeL", Vector3.new(0.72, 0.92, 0.44), CFrame.new(-1.02, 18.92, -2.72), Color3.fromRGB(18, 18, 24), false, false)
		ctx:Block(head, "EyeR", Vector3.new(0.72, 0.92, 0.44), CFrame.new(1.02, 18.92, -2.72), Color3.fromRGB(18, 18, 24), false, false)
		ctx:Block(head, "LashL", Vector3.new(0.96, 0.24, 0.44), CFrame.new(-1.12, 19.38, -2.74) * CFrame.Angles(0, 0, math.rad(10)), Color3.fromRGB(18, 18, 24), false, false)
		ctx:Block(head, "LashR", Vector3.new(0.96, 0.24, 0.44), CFrame.new(1.12, 19.38, -2.74) * CFrame.Angles(0, 0, math.rad(-10)), Color3.fromRGB(18, 18, 24), false, false)
		ctx:Block(head, "BrowL", Vector3.new(1.12, 0.22, 0.44), CFrame.new(-1.05, 19.72, -2.76) * CFrame.Angles(0, 0, math.rad(8)), darkHair, false, false)
		ctx:Block(head, "BrowR", Vector3.new(1.12, 0.22, 0.44), CFrame.new(1.05, 19.72, -2.76) * CFrame.Angles(0, 0, math.rad(-8)), darkHair, false, false)
		ctx:Block(head, "Mouth", Vector3.new(1.22, 0.26, 0.48), CFrame.new(0, 17.58, -2.84), Color3.fromRGB(145, 58, 62), false, false)
		-- Visible Flowing Hair framing cheeks + shoulders + back!
		ctx:Block(head, "HairBangsTop", Vector3.new(4.9, 0.85, 1.05), CFrame.new(0, 20.55, -2.25), darkHair, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "HairSideLock_" .. s, Vector3.new(1.18, 4.75, 1.85), CFrame.new(s * 2.55, 17.85, -1.05), darkHair, false, false)
			ctx:Wedge(head, "HairShoulderCascade_" .. s, Vector3.new(1.25, 2.85, 1.45), CFrame.new(s * 2.45, 14.85, -1.45) * CFrame.Angles(math.rad(180), 0, 0), darkHair, false, false)
		end
		ctx:Block(head, "HairBackFlow", Vector3.new(5.6, 5.8, 1.45), CFrame.new(0, 17.45, 2.25), darkHair, false, false)
	else
		ctx:Block(head, "EyeL", Vector3.new(0.76, 0.84, 0.44), CFrame.new(-1.02, 18.92, -2.72), eyeCol, eyeNeon, false)
		ctx:Block(head, "EyeR", Vector3.new(0.76, 0.84, 0.44), CFrame.new(1.02, 18.92, -2.72), eyeCol, eyeNeon, false)
		local bCol = if faceStyle == "WhiteBeard" or faceStyle == "Elder" then whiteHair else darkHair
		ctx:Block(head, "BrowL", Vector3.new(1.32, 0.36, 0.48), CFrame.new(-1.02, 19.60, -2.78) * CFrame.Angles(0, 0, math.rad(-12)), bCol, false, false)
		ctx:Block(head, "BrowR", Vector3.new(1.32, 0.36, 0.48), CFrame.new(1.02, 19.60, -2.78) * CFrame.Angles(0, 0, math.rad(12)), bCol, false, false)

		if faceStyle == "Goatee" then
			ctx:Block(head, "Mouth", Vector3.new(1.35, 0.28, 0.48), CFrame.new(0, 17.65, -2.84), mouthCol, false, false)
			ctx:Block(head, "GoateeMain", Vector3.new(1.95, 1.25, 0.72), CFrame.new(0, 16.55, -2.74), Color3.fromRGB(142, 92, 42), false, false)
			ctx:PointedSpike(head, "GoateeTip", 1.85, 0.95, 0.68, CFrame.new(0, 15.95, -2.74) * CFrame.Angles(0, 0, math.rad(180)), Color3.fromRGB(142, 92, 42), false)
		elseif faceStyle == "WhiteBeard" or faceStyle == "DarkBeard" then
			local beardCol = if faceStyle == "WhiteBeard" then whiteHair else darkHair
			ctx:Block(head, "BeardMoustache", Vector3.new(3.4, 0.58, 0.72), CFrame.new(0, 17.78, -2.88), beardCol, false, false)
			ctx:Block(head, "BeardTier1", Vector3.new(3.95, 1.75, 1.18), CFrame.new(0, 16.50, -2.62), beardCol, false, true)
			ctx:Block(head, "BeardTier2", Vector3.new(3.35, 1.85, 1.08), CFrame.new(0, 14.85, -2.72), beardCol, false, true)
			ctx:Block(head, "BeardGoldTie", Vector3.new(2.75, 0.36, 1.12), CFrame.new(0, 14.05, -2.74), pal.Accent, false, false)
			ctx:PointedSpike(head, "BeardTip", 2.55, 2.05, 0.92, CFrame.new(0, 13.90, -2.74) * CFrame.Angles(0, 0, math.rad(180)), beardCol, false)
			ctx:Block(head, "WizardHairBack", Vector3.new(5.2, 4.2, 1.2), CFrame.new(0, 18.0, 2.3), beardCol, false, false)
		else
			ctx:Block(head, "Mouth", Vector3.new(1.42, 0.32, 0.48), CFrame.new(0, 17.55, -2.84), mouthCol, false, false)
		end
	end
end

-- Sculpted Open-Face Headgear Library (all built with CSG, Cylinders, Wedges matching every portrait!)
function Helm.BuildOpenHeadgear(
	ctx: RigContext,
	pal: RarityPalette,
	style: ("IronCap" | "KettleHelm" | "BandanaCap" | "FeatheredCap" | "ArmoredHood" | "HornedHood" | "WingedSallet" | "PointedWitchHat" | "PointedWizardHat" | "HornedWizardHat"),
	hasHalo: boolean?
)
	local head = ctx.Head
	if style == "IronCap" or style == "WingedSallet" then
		local dome = Instance.new("Part")
		dome.Shape = Enum.PartType.Ball
		dome.Size = Vector3.new(6.3, 4.5, 6.5)
		dome.CFrame = CFrame.new(0, 20.25, 0.15)
		local cut = Instance.new("Part")
		cut.Size = Vector3.new(8.2, 4.2, 8.2)
		cut.CFrame = CFrame.new(0, 17.80, 0.15)
		ctx:CSGSubtract(head, "SalletDomeCSG", dome, { cut }, pal.Base, false, true)
		ctx:Cylinder(head, "SalletRim", 0.52, 6.45, 6.45, CFrame.new(0, 20.02, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		ctx:Wedge(head, "SalletBrow", Vector3.new(4.2, 0.82, 1.75), CFrame.new(0, 20.15, -3.20), pal.Accent, false, false)
		ctx:Block(head, "SalletRidge", Vector3.new(1.05, 0.88, 5.2), CFrame.new(0, 22.12, 0.15), pal.Accent, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "SalletCheek_" .. s, Vector3.new(0.70, 2.65, 2.35), CFrame.new(s * 2.95, 18.25, -0.30), pal.Base, false, false)
			ctx:Block(head, "SalletCheekTrim_" .. s, Vector3.new(0.76, 0.32, 2.45), CFrame.new(s * 2.98, 17.0, -0.30), pal.Accent, false, false)
			if style == "WingedSallet" then
				ctx:PointedSpike(head, "SalletWingA_" .. s, 0.90, 3.75, 0.40, CFrame.new(s * 3.22, 20.35, 0.35) * CFrame.Angles(math.rad(-24), math.rad(s * 16), math.rad(-s * 18)), pal.Accent, false)
				ctx:PointedSpike(head, "SalletWingB_" .. s, 0.76, 2.85, 0.36, CFrame.new(s * 3.22, 19.45, 0.88) * CFrame.Angles(math.rad(-42), math.rad(s * 16), math.rad(-s * 22)), pal.Base, false, false)
			end
		end
		if pal.Tier >= 4 then
			ctx:Block(head, "SalletGem", Vector3.new(0.84, 0.84, 0.48), CFrame.new(0, 21.02, -3.12) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, true, false)
		end
	elseif style == "KettleHelm" then
		ctx:Cylinder(head, "KettleBrim", 0.52, 8.4, 8.4, CFrame.new(0, 20.0, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
		ctx:Cylinder(head, "KettleBrimEdge", 0.35, 8.65, 8.65, CFrame.new(0, 19.88, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		local dome = Instance.new("Part")
		dome.Shape = Enum.PartType.Ball
		dome.Size = Vector3.new(6.2, 4.6, 6.2)
		dome.CFrame = CFrame.new(0, 20.45, 0)
		local cut = Instance.new("Part")
		cut.Size = Vector3.new(8, 4, 8)
		cut.CFrame = CFrame.new(0, 18.2, 0)
		ctx:CSGSubtract(head, "KettleDomeCSG", dome, { cut }, pal.Base, false, true)
		ctx:Block(head, "KettleCrest", Vector3.new(0.85, 0.65, 5.4), CFrame.new(0, 22.55, 0), pal.Accent, false, false)
	elseif style == "BandanaCap" or style == "FeatheredCap" then
		local cap = Instance.new("Part")
		cap.Shape = Enum.PartType.Ball
		cap.Size = Vector3.new(6.1, 4.2, 6.4)
		cap.CFrame = CFrame.new(0, 20.25, 0.1)
		local cut = Instance.new("Part")
		cut.Size = Vector3.new(8, 4, 8)
		cut.CFrame = CFrame.new(0, 18.0, 0.1)
		ctx:CSGSubtract(head, "CapDomeCSG", cap, { cut }, pal.Base, false, true)
		ctx:Cylinder(head, "CapBand", 0.72, 6.25, 6.25, CFrame.new(0, 20.15, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		if style == "FeatheredCap" then
			ctx:Wedge(head, "RobinCapPeak", Vector3.new(4.4, 1.55, 3.8), CFrame.new(0, 21.85, -0.65), pal.Base, false, false)
			ctx:PointedSpike(head, "CapFeather", 1.05, 4.15, 0.36, CFrame.new(-3.25, 20.8, 0.45) * CFrame.Angles(math.rad(-20), math.rad(-14), math.rad(28)), pal.Accent, false)
		end
	elseif style == "ArmoredHood" or style == "HornedHood" then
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
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "HoodArmorCheek_" .. s, Vector3.new(0.75, 5.1, 2.35), CFrame.new(s * 2.95, 18.45, -1.65), pal.Base, false, false)
			ctx:Block(head, "HoodGoldBorder_" .. s, Vector3.new(0.40, 5.1, 0.48), CFrame.new(s * 3.15, 18.45, -2.75), pal.Accent, false, false)
		end
		ctx:Wedge(head, "HoodBackTail", Vector3.new(4.6, 2.6, 3.2), CFrame.new(0, 19.8, 4.05) * CFrame.Angles(math.rad(-26), math.rad(180), 0), pal.Base, false, false)
		if style == "HornedHood" then
			for _, s in ipairs({ -1, 1 }) do
				ctx:Cylinder(head, "HoodHorn1_" .. s, 1.55, 1.15, 1.15, CFrame.new(s * 3.25, 21.1, -0.3) * CFrame.Angles(math.rad(10), 0, math.rad(90 - s * 42)), pal.Dark, false, false)
				ctx:PointedSpike(head, "HoodHornTip_" .. s, 0.92, 2.45, 0.92, CFrame.new(s * 4.05, 21.75, -0.45) * CFrame.Angles(math.rad(14), 0, math.rad(-s * 24)), pal.Neon, pal.Tier >= 6)
			end
		elseif pal.Tier >= 3 then
			ctx:PointedSpike(head, "HoodFeather", 1.05, 4.25, 0.38, CFrame.new(-3.40, 20.5, 0.35) * CFrame.Angles(math.rad(-22), math.rad(-15), math.rad(28)), pal.Accent, false)
		end
	elseif style == "PointedWitchHat" or style == "PointedWizardHat" or style == "HornedWizardHat" then
		-- Iconic Sculpted Classic-Stud Pointed Witch / Wizard Hat (Brim + Gold Buckle Band + Multi-Tier Bent Cone!)
		local hatY = 20.45
		ctx:Cylinder(head, "MageHatBrim", 0.50, 11.4, 11.4, CFrame.new(0, hatY, 0.1) * CFrame.Angles(math.rad(-4), 0, math.rad(90)), pal.Base, false, true)
		ctx:Cylinder(head, "MageHatBrimGold", 0.34, 11.65, 11.65, CFrame.new(0, hatY - 0.08, 0.1) * CFrame.Angles(math.rad(-4), 0, math.rad(90)), pal.Accent, false, false)
		ctx:Cylinder(head, "MageHatBand", 0.85, 6.45, 6.45, CFrame.new(0, hatY + 0.65, 0.1) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
		ctx:Block(head, "MageHatBuckle", Vector3.new(1.55, 1.05, 0.52), CFrame.new(0, hatY + 0.72, -3.15), pal.Accent, false, false)
		ctx:Block(head, "MageHatBuckleGem", Vector3.new(0.75, 0.75, 0.62), CFrame.new(0, hatY + 0.72, -3.22) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 4, false)
		-- 3 Bent Tapered Cone Tiers + Pointed Bent Tip!
		ctx:Cylinder(head, "MageCone1", 1.75, 5.5, 5.5, CFrame.new(0, hatY + 1.85, 0.25) * CFrame.Angles(math.rad(-8), 0, math.rad(90)), pal.Base, false, true)
		ctx:Cylinder(head, "MageCone2", 1.75, 3.8, 3.8, CFrame.new(0.25, hatY + 3.25, 0.65) * CFrame.Angles(math.rad(-18), 0, math.rad(82)), pal.Base, false, true)
		ctx:PointedSpike(head, "MageConeTip", 2.95, 2.85, 2.95, CFrame.new(0.65, hatY + 4.15, 1.25) * CFrame.Angles(math.rad(-28), 0, math.rad(-16)), pal.Accent, false)
		if style == "HornedWizardHat" then
			for _, s in ipairs({ -1, 1 }) do
				ctx:Cylinder(head, "WizHorn1_" .. s, 1.55, 1.15, 1.15, CFrame.new(s * 3.15, hatY + 1.35, -0.3) * CFrame.Angles(math.rad(10), 0, math.rad(90 - s * 45)), pal.Dark, false, false)
				ctx:PointedSpike(head, "WizHornTip_" .. s, 0.92, 2.45, 0.92, CFrame.new(s * 3.95, hatY + 2.05, -0.45) * CFrame.Angles(math.rad(14), 0, math.rad(-s * 22)), pal.Neon, true)
			end
		end
	end

	-- Optional Floating CSG Head Halo Ring (for Secret Void Reaver / Abyss Witch!)
	if hasHalo then
		local hCF = CFrame.new(0, 23.6, 0)
		local ho = Instance.new("Part"); ho.Shape = Enum.PartType.Cylinder; ho.Size = Vector3.new(0.32, 5.8, 5.8); ho.CFrame = hCF * CFrame.Angles(0, 0, math.rad(90))
		local hc = Instance.new("Part"); hc.Shape = Enum.PartType.Cylinder; hc.Size = Vector3.new(1.0, 4.9, 4.9); hc.CFrame = hCF * CFrame.Angles(0, 0, math.rad(90))
		ctx:CSGSubtract(head, "HeadFloatHaloCSG", ho, { hc }, pal.Neon, true, false)
	end
end

return Helm
