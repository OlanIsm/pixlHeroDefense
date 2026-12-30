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

-- Sculpted Open-Face Headgear & Anime Hair Library (properly oversized over 5.9-wide Robloxian Head -> ZERO head poke-through!)
function Helm.BuildOpenHeadgear(
	ctx: RigContext,
	pal: RarityPalette,
	style: ("IronCap" | "KettleHelm" | "BandanaCap" | "FeatheredCap" | "ArmoredHood" | "HornedHood" | "WingedSallet" | "PointedWitchHat" | "PointedWizardHat" | "HornedWizardHat" | "GojoHair" | "ZoroHair" | "GokuHair" | "GutsHair" | "UsoppHair" | "GigachadHair"),
	hasHalo: boolean?
)
	local head = ctx.Head
	if style == "IronCap" or style == "WingedSallet" then
		-- Properly oversized dome (7.4 x 5.8 x 7.6) completely enveloping Robloxian Head top!
		local dome = Instance.new("Part")
		dome.Shape = Enum.PartType.Ball
		dome.Size = Vector3.new(7.4, 5.8, 7.6)
		dome.CFrame = CFrame.new(0, 20.45, 0.15)
		local cut = Instance.new("Part")
		cut.Size = Vector3.new(9.4, 4.6, 9.4)
		cut.CFrame = CFrame.new(0, 17.65, 0.15)
		ctx:CSGSubtract(head, "SalletDomeCSG", dome, { cut }, pal.Base, false, true)
		ctx:Cylinder(head, "SalletRim", 0.58, 7.45, 7.45, CFrame.new(0, 20.12, 0.08) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		ctx:Wedge(head, "SalletBrow", Vector3.new(4.8, 0.90, 1.95), CFrame.new(0, 20.32, -3.55), pal.Accent, false, false)
		ctx:Block(head, "SalletRidge", Vector3.new(1.15, 0.96, 5.8), CFrame.new(0, 23.15, 0.15), pal.Accent, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "SalletCheek_" .. s, Vector3.new(0.82, 2.85, 2.65), CFrame.new(s * 3.35, 18.45, -0.25), pal.Base, false, false)
			ctx:Block(head, "SalletCheekTrim_" .. s, Vector3.new(0.88, 0.34, 2.75), CFrame.new(s * 3.38, 17.10, -0.25), pal.Accent, false, false)
			if style == "WingedSallet" then
				ctx:PointedSpike(head, "SalletWingA_" .. s, 0.95, 3.95, 0.42, CFrame.new(s * 3.65, 20.85, 0.35) * CFrame.Angles(math.rad(-24), math.rad(s * 16), math.rad(-s * 18)), pal.Accent, false)
				ctx:PointedSpike(head, "SalletWingB_" .. s, 0.80, 3.05, 0.38, CFrame.new(s * 3.65, 19.95, 0.88) * CFrame.Angles(math.rad(-42), math.rad(s * 16), math.rad(-s * 22)), pal.Base, false, false)
			end
		end
		if pal.Tier >= 4 then
			ctx:Block(head, "SalletGem", Vector3.new(0.90, 0.90, 0.52), CFrame.new(0, 21.45, -3.52) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, true, false)
		end
	elseif style == "KettleHelm" then
		ctx:Cylinder(head, "KettleBrim", 0.55, 9.2, 9.2, CFrame.new(0, 20.22, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
		ctx:Cylinder(head, "KettleBrimEdge", 0.36, 9.45, 9.45, CFrame.new(0, 20.10, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		local dome = Instance.new("Part")
		dome.Shape = Enum.PartType.Ball
		dome.Size = Vector3.new(7.4, 5.8, 7.4)
		dome.CFrame = CFrame.new(0, 20.65, 0)
		local cut = Instance.new("Part")
		cut.Size = Vector3.new(9.2, 4.6, 9.2)
		cut.CFrame = CFrame.new(0, 17.95, 0)
		ctx:CSGSubtract(head, "KettleDomeCSG", dome, { cut }, pal.Base, false, true)
		ctx:Block(head, "KettleCrest", Vector3.new(0.95, 0.72, 6.0), CFrame.new(0, 23.35, 0), pal.Accent, false, false)
	elseif style == "BandanaCap" or style == "FeatheredCap" then
		local cap = Instance.new("Part")
		cap.Shape = Enum.PartType.Ball
		cap.Size = Vector3.new(7.3, 5.5, 7.5)
		cap.CFrame = CFrame.new(0, 20.55, 0.1)
		local cut = Instance.new("Part")
		cut.Size = Vector3.new(9.2, 4.6, 9.2)
		cut.CFrame = CFrame.new(0, 17.85, 0.1)
		ctx:CSGSubtract(head, "CapDomeCSG", cap, { cut }, pal.Base, false, true)
		ctx:Cylinder(head, "CapBand", 0.78, 7.35, 7.35, CFrame.new(0, 20.30, 0.08) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
		if style == "FeatheredCap" then
			ctx:Wedge(head, "RobinCapPeak", Vector3.new(4.8, 1.65, 4.2), CFrame.new(0, 22.35, -0.65), pal.Base, false, false)
			ctx:PointedSpike(head, "CapFeather", 1.05, 4.25, 0.38, CFrame.new(-3.65, 21.1, 0.45) * CFrame.Angles(math.rad(-20), math.rad(-14), math.rad(28)), pal.Accent, false)
		end
	elseif style == "ArmoredHood" or style == "HornedHood" then
		local hoodBall = Instance.new("Part")
		hoodBall.Shape = Enum.PartType.Ball
		hoodBall.Size = Vector3.new(7.6, 7.0, 8.0)
		hoodBall.CFrame = CFrame.new(0, 19.05, 0.45)
		local hoodFaceCut = Instance.new("Part")
		hoodFaceCut.Size = Vector3.new(5.4, 5.1, 5.8)
		hoodFaceCut.CFrame = CFrame.new(0, 18.30, -2.75)
		local hoodBotCut = Instance.new("Part")
		hoodBotCut.Size = Vector3.new(9.2, 4.2, 9.2)
		hoodBotCut.CFrame = CFrame.new(0, 14.25, 0.45)
		ctx:CSGSubtract(head, "ArmoredHoodCSG", hoodBall, { hoodFaceCut, hoodBotCut }, pal.Base, false, true)
		ctx:Wedge(head, "HoodPeakFront", Vector3.new(5.6, 1.65, 2.95), CFrame.new(0, 22.35, -2.45), pal.Base, false, false)
		ctx:Block(head, "HoodGoldBrow", Vector3.new(6.65, 0.58, 0.90), CFrame.new(0, 21.15, -3.25), pal.Accent, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "HoodArmorCheek_" .. s, Vector3.new(0.85, 5.2, 2.55), CFrame.new(s * 3.25, 18.55, -1.75), pal.Base, false, false)
			ctx:Block(head, "HoodGoldBorder_" .. s, Vector3.new(0.42, 5.2, 0.50), CFrame.new(s * 3.45, 18.55, -2.92), pal.Accent, false, false)
		end
		ctx:Wedge(head, "HoodBackTail", Vector3.new(4.8, 2.8, 3.4), CFrame.new(0, 20.0, 4.35) * CFrame.Angles(math.rad(-26), math.rad(180), 0), pal.Base, false, false)
		if style == "HornedHood" then
			for _, s in ipairs({ -1, 1 }) do
				ctx:Cylinder(head, "HoodHorn1_" .. s, 1.55, 1.15, 1.15, CFrame.new(s * 3.55, 21.4, -0.3) * CFrame.Angles(math.rad(10), 0, math.rad(90 - s * 42)), pal.Dark, false, false)
				ctx:PointedSpike(head, "HoodHornTip_" .. s, 0.92, 2.45, 0.92, CFrame.new(s * 4.35, 22.05, -0.45) * CFrame.Angles(math.rad(14), 0, math.rad(-s * 24)), pal.Neon, pal.Tier >= 6)
			end
		elseif pal.Tier >= 3 then
			ctx:PointedSpike(head, "HoodFeather", 1.05, 4.25, 0.38, CFrame.new(-3.75, 20.8, 0.35) * CFrame.Angles(math.rad(-22), math.rad(-15), math.rad(28)), pal.Accent, false)
		end
	elseif style == "PointedWitchHat" or style == "PointedWizardHat" or style == "HornedWizardHat" then
		-- Iconic Sculpted Classic-Stud Pointed Witch / Wizard Hat (Brim + Gold Buckle Band + Multi-Tier Bent Cone!)
		local hatY = 20.65
		ctx:Cylinder(head, "MageHatBrim", 0.52, 11.8, 11.8, CFrame.new(0, hatY, 0.1) * CFrame.Angles(math.rad(-4), 0, math.rad(90)), pal.Base, false, true)
		ctx:Cylinder(head, "MageHatBrimGold", 0.34, 12.05, 12.05, CFrame.new(0, hatY - 0.08, 0.1) * CFrame.Angles(math.rad(-4), 0, math.rad(90)), pal.Accent, false, false)
		ctx:Cylinder(head, "MageHatBand", 0.90, 7.15, 7.15, CFrame.new(0, hatY + 0.65, 0.1) * CFrame.Angles(0, 0, math.rad(90)), pal.Dark, false, false)
		ctx:Block(head, "MageHatBuckle", Vector3.new(1.65, 1.08, 0.55), CFrame.new(0, hatY + 0.72, -3.52), pal.Accent, false, false)
		ctx:Block(head, "MageHatBuckleGem", Vector3.new(0.78, 0.78, 0.64), CFrame.new(0, hatY + 0.72, -3.58) * CFrame.Angles(0, 0, math.rad(45)), pal.Neon, pal.Tier >= 4, false)
		ctx:Cylinder(head, "MageCone1", 1.85, 5.9, 5.9, CFrame.new(0, hatY + 1.92, 0.25) * CFrame.Angles(math.rad(-8), 0, math.rad(90)), pal.Base, false, true)
		ctx:Cylinder(head, "MageCone2", 1.85, 4.1, 4.1, CFrame.new(0.25, hatY + 3.35, 0.65) * CFrame.Angles(math.rad(-18), 0, math.rad(82)), pal.Base, false, true)
		ctx:PointedSpike(head, "MageConeTip", 3.05, 2.95, 3.05, CFrame.new(0.65, hatY + 4.30, 1.25) * CFrame.Angles(math.rad(-28), 0, math.rad(-16)), pal.Accent, false)
		if style == "HornedWizardHat" then
			for _, s in ipairs({ -1, 1 }) do
				ctx:Cylinder(head, "WizHorn1_" .. s, 1.55, 1.15, 1.15, CFrame.new(s * 3.45, hatY + 1.45, -0.3) * CFrame.Angles(math.rad(10), 0, math.rad(90 - s * 45)), pal.Dark, false, false)
				ctx:PointedSpike(head, "WizHornTip_" .. s, 0.92, 2.45, 0.92, CFrame.new(s * 4.25, hatY + 2.15, -0.45) * CFrame.Angles(math.rad(14), 0, math.rad(-s * 22)), pal.Neon, true)
			end
		end

	elseif style == "GojoHair" then
		-- Iconic Satoru Gojo: Sleek Black Blindfold + Tall Fluffy Spiky White Anime Hair!
		local whiteHair = Color3.fromRGB(246, 248, 255)
		local shadeWhite = Color3.fromRGB(224, 232, 248)
		-- Sleek Black Blindfold wrapped cleanly across eyes!
		ctx:Cylinder(head, "GojoBlindfold", 1.45, 6.28, 6.28, CFrame.new(0, 19.05, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(16, 18, 24), false, false)
		-- Full Hair Volume Base
		ctx:Block(head, "GojoHairCrown", Vector3.new(6.6, 2.2, 6.6), CFrame.new(0, 21.35, 0.25), whiteHair, false, false)
		ctx:Block(head, "GojoHairBack", Vector3.new(6.4, 4.4, 2.0), CFrame.new(0, 19.25, 2.65), shadeWhite, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "GojoHairSide_" .. s, Vector3.new(1.25, 2.8, 3.6), CFrame.new(s * 3.15, 20.15, 0.65), shadeWhite, false, false)
		end
		-- 12 Dramatic Upward & Outward Spiky White Anime Hair Tufts!
		local spikes = {
			{ x =  0.0, y = 23.6, z = -1.6, w = 1.65, h = 3.2, p = -18, r =  0 },
			{ x = -1.7, y = 23.4, z = -1.3, w = 1.55, h = 2.9, p = -14, r =  22 },
			{ x =  1.7, y = 23.4, z = -1.3, w = 1.55, h = 2.9, p = -14, r = -22 },
			{ x = -3.0, y = 22.6, z = -0.3, w = 1.45, h = 2.7, p =  -4, r =  38 },
			{ x =  3.0, y = 22.6, z = -0.3, w = 1.45, h = 2.7, p =  -4, r = -38 },
			{ x =  0.0, y = 24.0, z =  0.2, w = 1.85, h = 3.5, p =   4, r =  0 },
			{ x = -1.8, y = 23.7, z =  0.8, w = 1.65, h = 3.1, p =  12, r =  26 },
			{ x =  1.8, y = 23.7, z =  0.8, w = 1.65, h = 3.1, p =  12, r = -26 },
			{ x =  0.0, y = 23.2, z =  2.1, w = 1.75, h = 2.8, p =  28, r =  0 },
			{ x = -2.4, y = 22.4, z =  2.1, w = 1.50, h = 2.5, p =  26, r =  34 },
			{ x =  2.4, y = 22.4, z =  2.1, w = 1.50, h = 2.5, p =  26, r = -34 },
		}
		for i, sp in ipairs(spikes) do
			ctx:PointedSpike(head, "GojoSpike_" .. i, sp.w, sp.h, sp.w, CFrame.new(sp.x, sp.y, sp.z) * CFrame.Angles(math.rad(sp.p), 0, math.rad(sp.r)), if i % 2 == 0 then shadeWhite else whiteHair, false)
		end

	elseif style == "ZoroHair" then
		-- Iconic Roronoa Zoro: Short Spiky Emerald-Green Marimo Anime Hair!
		local green = Color3.fromRGB(64, 184, 82)
		local darkGreen = Color3.fromRGB(42, 138, 58)
		ctx:Block(head, "ZoroCrown", Vector3.new(6.6, 2.0, 6.6), CFrame.new(0, 21.15, 0.25), green, false, false)
		ctx:Block(head, "ZoroBack", Vector3.new(6.4, 3.8, 1.8), CFrame.new(0, 19.35, 2.65), darkGreen, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "ZoroSide_" .. s, Vector3.new(1.15, 2.8, 3.4), CFrame.new(s * 3.15, 19.85, 0.65), darkGreen, false, false)
		end
		-- Short dense green anime spikes sweeping slightly forward across brow & crown!
		local spikes = {
			{ x =  0.0, y = 21.2, z = -3.1, w = 1.35, h = 1.9, p = -112, r =  0 },
			{ x = -1.6, y = 21.3, z = -2.9, w = 1.30, h = 1.8, p = -108, r =  18 },
			{ x =  1.6, y = 21.3, z = -2.9, w = 1.30, h = 1.8, p = -108, r = -18 },
			{ x =  0.0, y = 22.8, z = -1.1, w = 1.75, h = 2.1, p =  -24, r =  0 },
			{ x = -2.0, y = 22.6, z = -0.6, w = 1.60, h = 2.0, p =  -18, r =  28 },
			{ x =  2.0, y = 22.6, z = -0.6, w = 1.60, h = 2.0, p =  -18, r = -28 },
			{ x =  0.0, y = 22.9, z =  0.9, w = 1.85, h = 2.2, p =   14, r =  0 },
			{ x = -2.2, y = 22.4, z =  1.4, w = 1.55, h = 1.9, p =   22, r =  32 },
			{ x =  2.2, y = 22.4, z =  1.4, w = 1.55, h = 1.9, p =   22, r = -32 },
			{ x =  0.0, y = 22.3, z =  2.5, w = 1.70, h = 1.9, p =   38, r =  0 },
		}
		for i, sp in ipairs(spikes) do
			ctx:PointedSpike(head, "ZoroSpike_" .. i, sp.w, sp.h, sp.w, CFrame.new(sp.x, sp.y, sp.z) * CFrame.Angles(math.rad(sp.p), 0, math.rad(sp.r)), if i % 3 == 0 then darkGreen else green, false)
		end

	elseif style == "GokuHair" then
		-- Iconic Goku: Huge Wild Jet-Black Saiyan Spiky Hair (Big signature angled side spikes + crown!)
		local jet = Color3.fromRGB(18, 20, 26)
		local gloss = Color3.fromRGB(34, 38, 48)
		ctx:Block(head, "GokuBase", Vector3.new(6.7, 2.2, 6.7), CFrame.new(0, 21.25, 0.25), jet, false, false)
		ctx:Block(head, "GokuBack", Vector3.new(6.5, 4.4, 2.2), CFrame.new(0, 19.25, 2.75), jet, false, false)
		-- Signature HUGE dramatic Saiyan spikes jutting out left, right, top & front bangs!
		local spikes = {
			-- Sharp hanging forehead bangs
			{ x = -0.9, y = 20.6, z = -3.3, w = 1.25, h = 2.4, p = -148, r =  14 },
			{ x =  1.1, y = 20.7, z = -3.3, w = 1.20, h = 2.2, p = -152, r = -12 },
			-- Massive RIGHT-jutting signature spikes (3 big tiers!)
			{ x =  4.4, y = 22.4, z =  0.2, w = 1.95, h = 4.6, p =   0, r = -62 },
			{ x =  4.6, y = 20.5, z =  0.6, w = 1.85, h = 4.2, p =   6, r = -82 },
			{ x =  3.9, y = 18.8, z =  1.2, w = 1.65, h = 3.4, p =  14, r = -102 },
			-- Massive LEFT-jutting signature spikes (3 big tiers!)
			{ x = -4.3, y = 22.2, z =  0.3, w = 1.90, h = 4.3, p =   0, r =  66 },
			{ x = -4.4, y = 20.3, z =  0.7, w = 1.80, h = 3.9, p =   6, r =  86 },
			{ x = -3.6, y = 18.6, z =  1.3, w = 1.55, h = 3.2, p =  14, r =  104 },
			-- Towering Top Crown Spikes
			{ x =  0.0, y = 24.4, z =  0.0, w = 2.05, h = 4.4, p =   6, r =  -8 },
			{ x = -1.9, y = 23.8, z =  0.4, w = 1.85, h = 3.8, p =  10, r =  28 },
			{ x =  1.9, y = 23.9, z =  0.4, w = 1.85, h = 3.9, p =  10, r = -28 },
		}
		for i, sp in ipairs(spikes) do
			ctx:PointedSpike(head, "GokuSpike_" .. i, sp.w, sp.h, sp.w, CFrame.new(sp.x, sp.y, sp.z) * CFrame.Angles(math.rad(sp.p), 0, math.rad(sp.r)), if i == 9 or i == 3 then gloss else jet, false)
		end

	elseif style == "GutsHair" then
		-- Iconic Guts: Razor-Sharp Swept-Back Jet-Black Spiky Hair + Iconic White Streak Lock!
		local jet = Color3.fromRGB(22, 24, 30)
		local streak = Color3.fromRGB(238, 242, 250)
		ctx:Block(head, "GutsCrown", Vector3.new(6.6, 2.0, 6.7), CFrame.new(0, 21.15, 0.25), jet, false, false)
		ctx:Block(head, "GutsBack", Vector3.new(6.4, 4.0, 2.0), CFrame.new(0, 19.35, 2.65), jet, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "GutsSide_" .. s, Vector3.new(1.15, 2.9, 3.4), CFrame.new(s * 3.15, 19.85, 0.65), jet, false, false)
		end
		local spikes = {
			{ x =  0.0, y = 23.2, z = -1.2, w = 1.55, h = 2.8, p =  24, r =   0 },
			{ x = -1.7, y = 23.0, z = -1.0, w = 1.45, h = 2.6, p =  22, r =  18 },
			{ x =  1.7, y = 23.0, z = -1.0, w = 1.45, h = 2.6, p =  22, r = -18 },
			{ x =  0.0, y = 23.5, z =  0.6, w = 1.75, h = 3.1, p =  34, r =   0 },
			{ x = -2.2, y = 22.8, z =  0.8, w = 1.55, h = 2.8, p =  30, r =  30 },
			{ x =  2.2, y = 22.8, z =  0.8, w = 1.55, h = 2.8, p =  30, r = -30 },
			{ x =  0.0, y = 22.6, z =  2.6, w = 1.75, h = 2.9, p =  52, r =   0 },
			{ x = -2.0, y = 22.2, z =  2.5, w = 1.50, h = 2.6, p =  48, r =  26 },
			{ x =  2.0, y = 22.2, z =  2.5, w = 1.50, h = 2.6, p =  48, r = -26 },
		}
		for i, sp in ipairs(spikes) do
			ctx:PointedSpike(head, "GutsSpike_" .. i, sp.w, sp.h, sp.w, CFrame.new(sp.x, sp.y, sp.z) * CFrame.Angles(math.rad(sp.p), 0, math.rad(sp.r)), jet, false)
		end
		-- Signature Guts Berserker white front lock!
		ctx:PointedSpike(head, "GutsWhiteStreak", 0.95, 2.35, 0.95, CFrame.new(1.15, 21.15, -3.15) * CFrame.Angles(math.rad(-135), 0, math.rad(-14)), streak, false)

	elseif style == "UsoppHair" then
		-- Iconic Usopp: Fluffy Curly/Kribo Black Hair Tied Back in Ponytail ("Kribo Kekuncir") + Sniper Goggles Bandana!
		local curlyBlack = Color3.fromRGB(22, 20, 22)
		local bandanaCol = Color3.fromRGB(118, 138, 62)
		local goggleGold = Color3.fromRGB(246, 202, 54)
		local goggleGlass = Color3.fromRGB(92, 232, 255)
		-- Fluffy curly/kribo clusters around head!
		local puffs = {
			{ x =  0.0, y = 22.0, z =  0.2, s = 3.8 },
			{ x = -2.3, y = 21.4, z = -0.5, s = 3.2 },
			{ x =  2.3, y = 21.4, z = -0.5, s = 3.2 },
			{ x = -3.0, y = 19.6, z =  0.6, s = 3.1 },
			{ x =  3.0, y = 19.6, z =  0.6, s = 3.1 },
			{ x = -2.4, y = 21.2, z =  1.8, s = 3.3 },
			{ x =  2.4, y = 21.2, z =  1.8, s = 3.3 },
			{ x =  0.0, y = 21.5, z =  2.3, s = 3.6 },
			{ x =  0.0, y = 19.5, z =  2.8, s = 3.4 },
			{ x = -1.6, y = 22.4, z =  1.0, s = 2.9 },
			{ x =  1.6, y = 22.4, z =  1.0, s = 2.9 },
		}
		for i, pf in ipairs(puffs) do
			local b = Instance.new("Part")
			b.Name = "UsoppCurl_" .. i
			b.Shape = Enum.PartType.Ball
			b.Size = Vector3.new(pf.s, pf.s, pf.s)
			b.CFrame = CFrame.new(pf.x, pf.y, pf.z)
			b.Color = curlyBlack
			b.Material = Enum.Material.SmoothPlastic
			b.Anchored = true; b.CanCollide = false; b.CanTouch = false; b.Massless = true
			b.Parent = ctx.Model
			ctx:Register(head, b)
		end
		-- Tied Ponytail ("Kekuncir") at the back with yellow tie band!
		ctx:Cylinder(head, "UsoppTie", 0.55, 2.25, 2.25, CFrame.new(0, 19.1, 4.15) * CFrame.Angles(math.rad(90), 0, 0), goggleGold, false, false)
		for i, pt in ipairs({
			{ y = 18.7, z = 5.1, s = 2.6 },
			{ y = 17.6, z = 5.8, s = 2.9 },
			{ y = 16.4, z = 6.1, s = 2.5 },
			{ y = 17.9, z = 5.0, s = 2.2 },
		}) do
			local pb = Instance.new("Part")
			pb.Name = "UsoppPonytail_" .. i
			pb.Shape = Enum.PartType.Ball
			pb.Size = Vector3.new(pt.s, pt.s, pt.s)
			pb.CFrame = CFrame.new(0, pt.y, pt.z)
			pb.Color = curlyBlack
			pb.Material = Enum.Material.SmoothPlastic
			pb.Anchored = true; pb.CanCollide = false; pb.CanTouch = false; pb.Massless = true
			pb.Parent = ctx.Model
			ctx:Register(head, pb)
		end
		-- Olive Bandana + Twin Golden Sniper Goggles on forehead!
		ctx:Cylinder(head, "UsoppBandana", 0.92, 6.48, 6.48, CFrame.new(0, 20.55, 0) * CFrame.Angles(0, 0, math.rad(90)), bandanaCol, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Cylinder(head, "GoggleRim_" .. s, 0.75, 1.65, 1.65, CFrame.new(s * 1.12, 20.68, -3.22) * CFrame.Angles(0, math.rad(90), 0), goggleGold, false, false)
			ctx:Cylinder(head, "GoggleLens_" .. s, 0.82, 1.25, 1.25, CFrame.new(s * 1.12, 20.68, -3.26) * CFrame.Angles(0, math.rad(90), 0), goggleGlass, true, false)
		end

	elseif style == "GigachadHair" then
		-- Sculpted Sleek Dark Swept-Back Gigachad Hair (no condom cap!)
		local chadDark = Color3.fromRGB(24, 22, 24)
		ctx:Block(head, "ChadCrown", Vector3.new(6.6, 2.2, 6.8), CFrame.new(0, 21.35, 0.35), chadDark, false, false)
		ctx:Wedge(head, "ChadPompadour", Vector3.new(6.2, 1.8, 4.4), CFrame.new(0, 22.85, -0.45) * CFrame.Angles(0, math.rad(180), 0), chadDark, false, false)
		ctx:Block(head, "ChadBack", Vector3.new(6.4, 4.2, 1.8), CFrame.new(0, 19.35, 2.75), chadDark, false, false)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "ChadSide_" .. s, Vector3.new(1.1, 3.0, 3.6), CFrame.new(s * 3.15, 19.95, 0.65), chadDark, false, false)
		end
	end

	-- Optional Floating CSG Head Halo Ring (for Secret Void Reaver / Abyss Witch / Galactic!)
	if hasHalo then
		local hCF = CFrame.new(0, 24.4, 0)
		local ho = Instance.new("Part"); ho.Shape = Enum.PartType.Cylinder; ho.Size = Vector3.new(0.32, 5.8, 5.8); ho.CFrame = hCF * CFrame.Angles(0, 0, math.rad(90))
		local hc = Instance.new("Part"); hc.Shape = Enum.PartType.Cylinder; hc.Size = Vector3.new(1.0, 4.9, 4.9); hc.CFrame = hCF * CFrame.Angles(0, 0, math.rad(90))
		ctx:CSGSubtract(head, "HeadFloatHaloCSG", ho, { hc }, pal.Neon, true, false)
	end
end

return Helm
