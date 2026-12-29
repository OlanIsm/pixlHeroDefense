--!strict
-- DivineKnightGenerator.luau
-- Master 4x Procedural Generator -> Model:ScaleTo(0.25) for ONE prototype hero: DIVINE KNIGHT.
-- Built with Cylinder, CSG Half-Cylinder/Dome/Ring Unions (GeometryService), WedgePart, CornerWedgePart,
-- welded to a true R6 Rig (Massless = true, CanCollide = false), 3-color disciplined palette + classic PBR studs.

local GeometryService = game:GetService("GeometryService")
local MaterialService = game:GetService("MaterialService")

local DivineKnightGenerator = {}

-- Uploaded Classic Square-Bevel Studs PBR Maps (owned by this universe)
local STUD_COLOR_MAP = "rbxassetid://78561505969133"
local STUD_NORMAL_MAP = "rbxassetid://118017137625525"
local STUD_ROUGHNESS_MAP = "rbxassetid://137789665252639"

local MV_NAME_4X = "HeroStuds_4x"
local MV_NAME_025X = "HeroStuds_025x"

-- Strict 3-Color Palette: 1 Base + 1 Dark + 1 Accent (+ Neon Accent on glow seams)
local COL_BASE = Color3.fromRGB(244, 239, 225)     -- 1. Warna Dasar: Radiant Warm Ivory
local COL_DARK = Color3.fromRGB(62, 54, 48)        -- 2. Warna Gelap: Deep Royal Obsidian-Bronze
local COL_ACCENT = Color3.fromRGB(246, 190, 44)    -- 3. Warna Aksen: Royal Solar Gold
local COL_NEON = Color3.fromRGB(255, 222, 92)      -- Neon Accent Seam: Blazing Solar Gold
local COL_SHADOW = Color3.fromRGB(16, 14, 14)      -- Deep inset visor cavity shadow

function DivineKnightGenerator.EnsureStudMaterials()
	local function ensureOne(name: string, studsPerTile: number)
		local mv = MaterialService:FindFirstChild(name)
		if not mv or not mv:IsA("MaterialVariant") then
			if mv then
				mv:Destroy()
			end
			mv = Instance.new("MaterialVariant")
			mv.Name = name
			mv.Parent = MaterialService
		end
		mv.BaseMaterial = Enum.Material.Plastic
		mv.ColorMap = STUD_COLOR_MAP
		mv.NormalMap = STUD_NORMAL_MAP
		mv.RoughnessMap = STUD_ROUGHNESS_MAP
		mv.MaterialPattern = Enum.MaterialPattern.Regular
		mv.StudsPerTile = studsPerTile
	end
	ensureOne(MV_NAME_4X, 1.0)
	ensureOne(MV_NAME_025X, 0.25)
end

local function stylePart(p: BasePart, color: Color3, isNeon: boolean?, castShadow: boolean?, activeMV: string)
	p.Color = color
	p.Anchored = true -- temporarily anchored during 4x assembly + CSG, unanchored after welding to R6 rig!
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.Massless = true
	p.CastShadow = if castShadow == nil then true else castShadow
	if p:IsA("UnionOperation") then
		p.UsePartColor = true
	end
	if isNeon then
		p.Material = Enum.Material.Neon
		p.MaterialVariant = ""
		p.CastShadow = false
	else
		p.Material = Enum.Material.Plastic
		p.MaterialVariant = activeMV
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Inlet
		p.FrontSurface = Enum.SurfaceType.Studs
		p.BackSurface = Enum.SurfaceType.Studs
		p.LeftSurface = Enum.SurfaceType.Studs
		p.RightSurface = Enum.SurfaceType.Studs
	end
end

export type BuildOptions = {
	ApplyScale025: boolean?, -- default true (builds at 4x, then runs Model:ScaleTo(0.25))
	BasePosition: Vector3?,  -- world floor position where feet touch ground
	FacingYawDeg: number?,   -- optional Y rotation in degrees
}

function DivineKnightGenerator.Build(opts: BuildOptions?): Model
	DivineKnightGenerator.EnsureStudMaterials()

	local doScale = if opts and opts.ApplyScale025 ~= nil then opts.ApplyScale025 else true
	local activeMV = if doScale then MV_NAME_4X else MV_NAME_4X

	local model = Instance.new("Model")
	model.Name = "DivineKnight"

	local humanoid = Instance.new("Humanoid")
	humanoid.Name = "Humanoid"
	humanoid.RigType = Enum.HumanoidRigType.R6
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false
	humanoid.Parent = model

	-- Track parts to weld to each R6 limb
	local limbBuckets: { [BasePart]: { BasePart } } = {}

	local function registerToLimb(limb: BasePart, part: BasePart)
		if not limbBuckets[limb] then
			limbBuckets[limb] = {}
		end
		table.insert(limbBuckets[limb], part)
	end

	local function addBlock(limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		stylePart(p, col, isNeon, shadow, activeMV)
		p.Parent = model
		registerToLimb(limb, p)
		return p
	end

	local function addCylinder(limb: BasePart, name: string, heightAxis: number, diamY: number, diamZ: number, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(heightAxis, diamY, diamZ)
		p.CFrame = cf
		stylePart(p, col, isNeon, shadow, activeMV)
		p.Parent = model
		registerToLimb(limb, p)
		return p
	end

	local function addWedge(limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?): WedgePart
		local p = Instance.new("WedgePart")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		stylePart(p, col, isNeon, shadow, activeMV)
		p.Parent = model
		registerToLimb(limb, p)
		return p
	end

	local function addCornerWedge(limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?): CornerWedgePart
		local p = Instance.new("CornerWedgePart")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		stylePart(p, col, isNeon, shadow, activeMV)
		p.Parent = model
		registerToLimb(limb, p)
		return p
	end

	-- Symmetric double-wedge sharp triangular spike pointing along local +Y of `baseCF`
	local function addPointedSpike(limb: BasePart, name: string, widthX: number, heightY: number, thickZ: number, baseCF: CFrame, col: Color3, isNeon: boolean?)
		local hw = widthX * 0.5
		-- Left half (X < 0): rotate +90° Y so Wedge's tall +Z wall sits at +X (center seam X=0) and slopes down to -hw!
		addWedge(
			limb,
			name .. "_L",
			Vector3.new(thickZ, heightY, hw),
			baseCF * CFrame.new(-hw * 0.5, heightY * 0.5, 0) * CFrame.Angles(0, math.rad(90), 0),
			col,
			isNeon,
			false
		)
		-- Right half (X > 0): rotate -90° Y so Wedge's tall +Z wall sits at -X (center seam X=0) and slopes down to +hw!
		addWedge(
			limb,
			name .. "_R",
			Vector3.new(thickZ, heightY, hw),
			baseCF * CFrame.new(hw * 0.5, heightY * 0.5, 0) * CFrame.Angles(0, math.rad(-90), 0),
			col,
			isNeon,
			false
		)
	end

	-- CSG Subtract helper via GeometryService (returns real UnionOperation!)
	local function csgSubtract(limb: BasePart, name: string, mainPart: BasePart, cutters: { BasePart }, col: Color3, isNeon: boolean?, shadow: boolean?): BasePart
		local ok, results = pcall(function()
			return GeometryService:SubtractAsync(mainPart, cutters)
		end)
		for _, c in ipairs(cutters) do
			c:Destroy()
		end
		if ok and results and results[1] then
			mainPart:Destroy()
			local u = results[1]
			u.Name = name
			stylePart(u, col, isNeon, shadow, activeMV)
			u.Parent = model
			registerToLimb(limb, u)
			return u
		else
			-- Fallback so generation never crashes even if CSG rejects degenerate overlap
			mainPart.Name = name
			stylePart(mainPart, col, isNeon, shadow, activeMV)
			mainPart.Parent = model
			registerToLimb(limb, mainPart)
			return mainPart
		end
	end

	-- ========================================================================
	-- 1. CORE 4x R6 RIG (Floor at Y = 0.0 -> scales via 0.25 to exact 1x R6!)
	-- ========================================================================
	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = Vector3.new(8.0, 8.0, 4.0)
	hrp.CFrame = CFrame.new(0, 12.0, 0)
	hrp.Transparency = 1
	hrp.Anchored = true
	hrp.CanCollide = false
	hrp.CanTouch = false
	hrp.CanQuery = false
	hrp.Massless = true
	hrp.Parent = model
	model.PrimaryPart = hrp

	local torso = Instance.new("Part")
	torso.Name = "Torso"
	torso.Size = Vector3.new(8.0, 8.0, 4.0)
	torso.CFrame = CFrame.new(0, 12.0, 0)
	stylePart(torso, COL_DARK, false, true, activeMV)
	torso.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Cylinder
	head.Size = Vector3.new(4.8, 4.8, 4.8)
	head.CFrame = CFrame.new(0, 18.6, 0) * CFrame.Angles(0, 0, math.rad(90))
	stylePart(head, COL_SHADOW, false, false, activeMV)
	head.Transparency = 1 -- Inside CSG Greathelm
	head.Parent = model

	local rightArm = Instance.new("Part")
	rightArm.Name = "Right Arm"
	rightArm.Size = Vector3.new(3.1, 7.2, 3.1)
	rightArm.CFrame = CFrame.new(6.3, 11.6, 0)
	stylePart(rightArm, COL_DARK, false, true, activeMV)
	rightArm.Parent = model

	local leftArm = Instance.new("Part")
	leftArm.Name = "Left Arm"
	leftArm.Size = Vector3.new(3.1, 7.2, 3.1)
	leftArm.CFrame = CFrame.new(-6.3, 11.6, 0)
	stylePart(leftArm, COL_DARK, false, true, activeMV)
	leftArm.Parent = model

	local rightLeg = Instance.new("Part")
	rightLeg.Name = "Right Leg"
	rightLeg.Size = Vector3.new(3.8, 8.0, 3.8)
	rightLeg.CFrame = CFrame.new(2.05, 4.0, 0)
	stylePart(rightLeg, COL_DARK, false, true, activeMV)
	rightLeg.Parent = model

	local leftLeg = Instance.new("Part")
	leftLeg.Name = "Left Leg"
	leftLeg.Size = Vector3.new(3.8, 8.0, 3.8)
	leftLeg.CFrame = CFrame.new(-2.05, 4.0, 0)
	stylePart(leftLeg, COL_DARK, false, true, activeMV)
	leftLeg.Parent = model

	-- ========================================================================
	-- 2. HELM: CYLINDER + CSG INSET VISOR + PROTRUDING BROW + VENTS + CROWN
	-- ========================================================================
	do
		-- Main cylindrical helmet barrel with REAL CSG carved inset horizontal visor!
		-- Cheek armor below visor remains solid Ivory studded cylinder (with inset breather vents & gold nasal cross!)
		local helmRaw = Instance.new("Part")
		helmRaw.Shape = Enum.PartType.Cylinder
		helmRaw.Size = Vector3.new(5.5, 5.85, 5.85)
		helmRaw.CFrame = CFrame.new(0, 18.8, 0) * CFrame.Angles(0, 0, math.rad(90))

		local visorCutH = Instance.new("Part")
		visorCutH.Size = Vector3.new(4.25, 0.86, 1.75)
		visorCutH.CFrame = CFrame.new(0, 19.06, -2.55)

		csgSubtract(head, "HelmCylinderCSG", helmRaw, { visorCutH }, COL_BASE, false, true)

		-- Rounded dome bevel cap atop cylinder (CSG half-ellipsoid)
		local capBall = Instance.new("Part")
		capBall.Shape = Enum.PartType.Ball
		capBall.Size = Vector3.new(5.85, 2.1, 5.85)
		capBall.CFrame = CFrame.new(0, 21.5, 0)
		local capCut = Instance.new("Part")
		capCut.Size = Vector3.new(7.0, 2.2, 7.0)
		capCut.CFrame = CFrame.new(0, 20.4, 0)
		csgSubtract(head, "HelmTopDomeCSG", capBall, { capCut }, COL_BASE, false, true)

		-- Deep Inset Visor Shadow + Glowing Recessed Neon Eye Slit (sits INSIDE carved cylinder cavity!)
		addBlock(head, "InsetVisorShadow", Vector3.new(4.05, 1.15, 1.05), CFrame.new(0, 19.06, -1.92), COL_SHADOW, false, false)
		addBlock(head, "InsetVisorEyeNeon", Vector3.new(3.65, 0.36, 0.42), CFrame.new(0, 18.96, -2.26), COL_NEON, true, false)

		-- Protruding Curved Half-Cylinder Brow Ridge (Alis Menonjol - CSG Half-Cylinder Arc!)
		local browCyl = Instance.new("Part")
		browCyl.Shape = Enum.PartType.Cylinder
		browCyl.Size = Vector3.new(0.62, 6.32, 6.32)
		browCyl.CFrame = CFrame.new(0, 19.74, 0) * CFrame.Angles(0, 0, math.rad(90))
		local browBackCut = Instance.new("Part")
		browBackCut.Size = Vector3.new(7.5, 2.0, 4.9)
		browBackCut.CFrame = CFrame.new(0, 19.74, 1.48)
		csgSubtract(head, "HelmProtrudingBrowCSG", browCyl, { browBackCut }, COL_BASE, false, false)

		-- Golden lower brow trim + fierce angled WedgePart scowl plates
		local browTrim = Instance.new("Part")
		browTrim.Shape = Enum.PartType.Cylinder
		browTrim.Size = Vector3.new(0.26, 6.40, 6.40)
		browTrim.CFrame = CFrame.new(0, 19.48, 0) * CFrame.Angles(0, 0, math.rad(90))
		local browTrimCut = Instance.new("Part")
		browTrimCut.Size = Vector3.new(7.5, 1.5, 5.1)
		browTrimCut.CFrame = CFrame.new(0, 19.48, 1.48)
		csgSubtract(head, "HelmBrowGoldLipCSG", browTrim, { browTrimCut }, COL_ACCENT, false, false)

		for _, s in ipairs({ -1, 1 }) do
			addWedge(
				head,
				if s < 0 then "BrowScowlL" else "BrowScowlR",
				Vector3.new(0.52, 0.46, 1.80),
				CFrame.new(s * 1.15, 19.56, -3.04) * CFrame.Angles(0, math.rad(-s * 90), math.rad(-s * 7)),
				COL_ACCENT,
				false,
				false
			)
		end

		-- Golden Crusader Vertical Cross-Bridge & Chin Collar
		addBlock(head, "HelmCrossUpper", Vector3.new(0.76, 1.55, 0.48), CFrame.new(0, 20.45, -2.92), COL_ACCENT, false, false)
		addBlock(head, "HelmNasalGuard", Vector3.new(0.74, 2.75, 0.56), CFrame.new(0, 17.65, -2.90), COL_ACCENT, false, false)
		addCylinder(head, "HelmChinRim", 0.48, 6.12, 6.12, CFrame.new(0, 16.24, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_ACCENT, false, false)

		-- Ventilasi: 12 Recessed Cylindrical Breather Vents (2 cols x 3 rows embedded in solid Ivory cheeks!)
		for _, side in ipairs({ -1, 1 }) do
			for colIdx, deg in ipairs({ 20, 33 }) do
				local rad = math.rad(side * deg)
				for rowIdx = 0, 2 do
					local vy = 16.95 + rowIdx * 0.56
					local rDist = 2.82
					local vx = math.sin(rad) * rDist
					local vz = -math.cos(rad) * rDist
					addCylinder(
						head,
						string.format("HelmVent_%d_%d_%d", side, colIdx, rowIdx),
						0.40,
						0.32,
						0.32,
						CFrame.lookAt(Vector3.new(vx, vy, vz), Vector3.new(vx * 2, vy, vz * 2)) * CFrame.Angles(0, math.rad(90), 0),
						COL_SHADOW,
						false,
						false
					)
				end
			end
		end

		-- Mahkota: Royal Cylindrical Gold Crown Ring + 8 Sculpted Double-Wedge Crown Prongs + Crest Plume
		addCylinder(head, "CrownBand", 0.68, 6.24, 6.24, CFrame.new(0, 21.36, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_ACCENT, false, false)
		for i = 0, 7 do
			local angDeg = i * 45
			local a = math.rad(angDeg)
			local prongH = if i == 0 then 1.65 elseif i % 2 == 0 then 1.38 else 1.02
			local r = 2.92
			local px = math.sin(a) * r
			local pz = -math.cos(a) * r
			local prongCF = CFrame.new(px, 21.68, pz) * CFrame.Angles(0, -a, 0)
			addPointedSpike(head, "CrownProng_" .. i, 0.86, prongH, 0.44, prongCF, COL_ACCENT, false)
		end
		-- Front Crown Diamond Solar Gem
		addBlock(head, "CrownFrontGem", Vector3.new(0.82, 0.82, 0.48), CFrame.new(0, 21.55, -3.08) * CFrame.Angles(0, 0, math.rad(45)), COL_NEON, true, false)

		-- Sculpted Royal Crest Plume arching atop Crown (Ref #3 Style!)
		addCylinder(head, "PlumeMount", 1.1, 1.25, 1.25, CFrame.new(0, 22.35, -0.15) * CFrame.Angles(0, 0, math.rad(90)), COL_ACCENT, false, false)
		addWedge(head, "PlumeRise", Vector3.new(1.05, 1.65, 1.85), CFrame.new(0, 23.35, 0.15) * CFrame.Angles(math.rad(14), 0, 0), COL_ACCENT, false, false)
		addBlock(head, "PlumeArch", Vector3.new(1.02, 1.25, 2.55), CFrame.new(0, 23.85, 1.35) * CFrame.Angles(math.rad(-18), 0, 0), COL_ACCENT, false, false)
		addWedge(head, "PlumeTail", Vector3.new(0.96, 1.35, 2.15), CFrame.new(0, 23.05, 2.75) * CFrame.Angles(math.rad(-118), 0, 0), COL_ACCENT, false, false)
	end

	-- ========================================================================
	-- 3. SHOULDER PAULDRONS (Left & Right): 3-LAYER CSG HALF-DOMES + GOLD RIMS
	-- ========================================================================
	local function buildShoulderAndGauntlet(arm: BasePart, side: number) -- side: -1 = Left, +1 = Right
		local tag = if side < 0 then "L" else "R"
		-- Counter-pitch Right Pauldron by -26° so when Right Arm pitches +32° forward, the pauldron dome stays heroically level!
		local counterPitch = if side > 0 then math.rad(-26) else math.rad(4)
		local shoulderCenter = CFrame.new(side * 6.35, 14.22, 0)
			* CFrame.Angles(counterPitch, 0, math.rad(-side * 15))

		-- 3 Broad Heroic Concentric Half-Dome Layers (Ivory -> Dark -> Ivory), EACH with its own CSG Curved Gold Trim Rim!
		local tiers = {
			{ Size = Vector3.new(8.0, 5.4, 7.8), TopCut = nil,   BotY = -0.22, TrimTopY = 0.02,  TrimBotY = -0.40, Col = COL_BASE },
			{ Size = Vector3.new(8.6, 6.0, 8.4), TopCut = -0.02, BotY = -1.26, TrimTopY = -1.02, TrimBotY = -1.44, Col = COL_DARK },
			{ Size = Vector3.new(9.2, 6.6, 9.0), TopCut = -1.02, BotY = -2.30, TrimTopY = -2.06, TrimBotY = -2.48, Col = COL_BASE },
		}

		for idx, t in ipairs(tiers) do
			-- Armor Dome Layer
			local domeBall = Instance.new("Part")
			domeBall.Shape = Enum.PartType.Ball
			domeBall.Size = t.Size
			domeBall.CFrame = shoulderCenter

			local cutters: { BasePart } = {}
			local botCut = Instance.new("Part")
			botCut.Size = Vector3.new(12, 8, 12)
			botCut.CFrame = shoulderCenter * CFrame.new(0, t.BotY - 4.0, 0)
			table.insert(cutters, botCut)

			if t.TopCut then
				local topCut = Instance.new("Part")
				topCut.Size = Vector3.new(12, 8, 12)
				topCut.CFrame = shoulderCenter * CFrame.new(0, t.TopCut + 4.0, 0)
				table.insert(cutters, topCut)
			end
			csgSubtract(arm, string.format("PauldronDome_%s_T%d", tag, idx), domeBall, cutters, t.Col, false, true)

			-- Curved Gold Trim Rim following the exact bottom perimeter of this Dome Tier!
			local rimBall = Instance.new("Part")
			rimBall.Shape = Enum.PartType.Ball
			rimBall.Size = t.Size + Vector3.new(0.28, 0.24, 0.28)
			rimBall.CFrame = shoulderCenter

			local rimBot = Instance.new("Part")
			rimBot.Size = Vector3.new(12, 8, 12)
			rimBot.CFrame = shoulderCenter * CFrame.new(0, t.TrimBotY - 4.0, 0)

			local rimTop = Instance.new("Part")
			rimTop.Size = Vector3.new(12, 8, 12)
			rimTop.CFrame = shoulderCenter * CFrame.new(0, t.TrimTopY + 4.0, 0)

			csgSubtract(arm, string.format("PauldronGoldRim_%s_T%d", tag, idx), rimBall, { rimBot, rimTop }, COL_ACCENT, false, false)
		end

		-- Bevelled Inner Pauldron Collar Lip + Twin Sculpted Golden Shoulder Spikes (Ref #3 Style!)
		addWedge(
			arm,
			"PauldronCollarWedge_" .. tag,
			Vector3.new(3.6, 1.1, 1.4),
			shoulderCenter * CFrame.new(-side * 2.1, 2.25, 0) * CFrame.Angles(0, math.rad(side * 90), 0),
			COL_ACCENT,
			false,
			false
		)
		addPointedSpike(
			arm,
			"PauldronSpikeInner_" .. tag,
			0.95,
			2.65,
			0.85,
			shoulderCenter * CFrame.new(-side * 1.15, 2.25, -0.35) * CFrame.Angles(math.rad(-6), 0, math.rad(side * 12)),
			COL_ACCENT,
			false
		)
		addPointedSpike(
			arm,
			"PauldronSpikeOuter_" .. tag,
			0.88,
			2.25,
			0.80,
			shoulderCenter * CFrame.new(side * 0.35, 2.18, 0.25) * CFrame.Angles(math.rad(6), 0, math.rad(-side * 8)),
			COL_ACCENT,
			false
		)

		-- Sculpted Forearm Vambrace & Articulated Gauntlet (Y = 7.9 .. 11.4)
		local ax = side * 6.3
		addCylinder(arm, "VambraceCuff_" .. tag, 2.55, 4.45, 4.45, CFrame.new(ax, 10.25, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_BASE, false, true)
		addCylinder(arm, "VambraceGoldBand_" .. tag, 0.36, 4.62, 4.62, CFrame.new(ax, 11.42, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_ACCENT, false, false)
		addCylinder(arm, "WristGoldBand_" .. tag, 0.34, 4.58, 4.58, CFrame.new(ax, 9.02, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_ACCENT, false, false)
		addWedge(
			arm,
			"GauntletFlare_" .. tag,
			Vector3.new(2.8, 1.35, 0.85),
			CFrame.new(ax + side * 2.18, 10.35, 0) * CFrame.Angles(0, math.rad(-side * 90), 0),
			COL_BASE,
			false,
			false
		)
		-- Armored Hand & Knuckle Plates
		addBlock(arm, "GauntletHand_" .. tag, Vector3.new(3.95, 1.45, 3.95), CFrame.new(ax, 8.22, 0), COL_BASE, false, false)
		addWedge(arm, "KnuckleGuard_" .. tag, Vector3.new(3.6, 0.65, 1.25), CFrame.new(ax, 7.72, -1.55), COL_ACCENT, false, false)
		addBlock(arm, "GauntletFingers_" .. tag, Vector3.new(3.4, 0.85, 1.35), CFrame.new(ax, 7.65, -0.45), COL_DARK, false, false)
	end

	buildShoulderAndGauntlet(leftArm, -1)
	buildShoulderAndGauntlet(rightArm, 1)

	-- ========================================================================
	-- 4. DADA: LAYERED PROTRUDING CHEST PLATES + 3D SUNBURST EMBLEM
	-- ========================================================================
	do
		-- Armored Gorget Collar
		addCylinder(torso, "GorgetCollar", 0.95, 5.55, 5.0, CFrame.new(0, 15.95, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_DARK, false, false)
		addCylinder(torso, "GorgetGoldRim", 0.34, 5.82, 5.25, CFrame.new(0, 16.25, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_ACCENT, false, false)
		for _, s in ipairs({ -1, 1 }) do
			addWedge(torso, "CollarSlope_" .. s, Vector3.new(3.8, 0.95, 2.2), CFrame.new(s * 2.9, 16.05, 0) * CFrame.Angles(0, math.rad(-s * 90), 0), COL_BASE, false, false)
		end

		-- Base Cuirass Layer 1 (Protruding Ivory Pectoral Plate + Wedge Side/Bottom Bevels)
		addBlock(torso, "ChestCuirassBase", Vector3.new(7.5, 4.9, 0.95), CFrame.new(0, 13.35, -2.15), COL_BASE, false, true)
		for _, s in ipairs({ -1, 1 }) do
			addWedge(
				torso,
				"ChestSideBevel_" .. s,
				Vector3.new(4.9, 0.95, 0.65),
				CFrame.new(s * 4.05, 13.35, -2.15) * CFrame.Angles(math.rad(90), 0, math.rad(-s * 90)),
				COL_BASE,
				false,
				false
			)
		end
		-- Stepped Abdominal Lames (2 articulated plates with Wedge bevels)
		addBlock(torso, "AbLame1", Vector3.new(6.8, 1.05, 0.80), CFrame.new(0, 10.45, -2.08), COL_BASE, false, false)
		addBlock(torso, "AbLame1Gold", Vector3.new(6.95, 0.24, 0.86), CFrame.new(0, 9.95, -2.10), COL_ACCENT, false, false)
		addBlock(torso, "AbLame2", Vector3.new(6.2, 0.95, 0.70), CFrame.new(0, 9.42, -2.02), COL_DARK, false, false)

		-- Protruding Upper Plastron Layer 2 (Dark Obsidian Field Framed in Gold so 3D Gold Sunburst Pops!)
		addBlock(torso, "ChestPlastronDark", Vector3.new(5.6, 3.6, 0.62), CFrame.new(0, 13.35, -2.62), COL_DARK, false, false)
		addBlock(torso, "PlastronGoldTop", Vector3.new(5.9, 0.32, 0.70), CFrame.new(0, 15.15, -2.65), COL_ACCENT, false, false)
		addBlock(torso, "PlastronGoldBot", Vector3.new(5.9, 0.32, 0.70), CFrame.new(0, 11.55, -2.65), COL_ACCENT, false, false)
		for _, s in ipairs({ -1, 1 }) do
			addBlock(torso, "PlastronGoldSide_" .. s, Vector3.new(0.32, 3.8, 0.70), CFrame.new(s * 2.82, 13.35, -2.65), COL_ACCENT, false, false)
		end

		-- 3D SUNBURST EMBLEM (Center Chest @ (0, 13.35, -3.02)): Bezel Ring + 4-CornerWedge Pyramid + Neon Core + 12 Tapered Wedge Rays!
		local sunCenter = CFrame.new(0, 13.35, -3.02)
		addCylinder(torso, "SunBezelRing", 0.42, 2.25, 2.25, sunCenter * CFrame.Angles(0, math.rad(90), 0), COL_ACCENT, false, false)
		addCylinder(torso, "SunNeonCore", 0.54, 1.35, 1.35, sunCenter * CFrame.Angles(0, math.rad(90), 0), COL_NEON, true, false)
		-- 4 CornerWedge 3D Solar Diamond Facets protruding forward (-Z)
		for q = 0, 3 do
			addCornerWedge(
				torso,
				"SunCoreFacet_" .. q,
				Vector3.new(0.62, 0.52, 0.62),
				sunCenter * CFrame.new(0, 0, -0.28) * CFrame.Angles(math.rad(-90), 0, math.rad(q * 90)) * CFrame.new(0.31, 0, 0.31),
				COL_ACCENT,
				false,
				false
			)
		end
		-- 12 Radiating 3D Tapered Sun-Rays (alternating primary & secondary spikes!)
		for r = 0, 11 do
			local deg = r * 30
			local rad = math.rad(deg)
			local isLong = (r % 2 == 0)
			local rayLen = if isLong then 1.55 else 1.05
			local rayW = if isLong then 0.52 else 0.38
			local rayBase = sunCenter * CFrame.Angles(0, 0, rad) * CFrame.new(0, 1.02, 0)
			addPointedSpike(torso, "SunRay_" .. r, rayW, rayLen, 0.36, rayBase, COL_ACCENT, false)
		end

		-- Layered Armored Backplate
		addBlock(torso, "BackCuirass", Vector3.new(7.4, 5.6, 0.85), CFrame.new(0, 13.0, 2.12), COL_BASE, false, true)
		addBlock(torso, "BackSpinePlate", Vector3.new(2.4, 5.8, 0.55), CFrame.new(0, 13.0, 2.55), COL_DARK, false, false)
		addBlock(torso, "BackGoldTrim", Vector3.new(7.6, 0.34, 0.92), CFrame.new(0, 10.2, 2.15), COL_ACCENT, false, false)
	end

	-- ========================================================================
	-- 5. PINGGANG & KAKI: BELT, GOLD-FRAMED TABARD, KNEE GUARDS, STEPPED BOOTS
	-- ========================================================================
	do
		-- Armored Belt & Faceted Buckle
		addBlock(torso, "WaistBeltMain", Vector3.new(8.5, 1.15, 4.7), CFrame.new(0, 8.55, 0), COL_DARK, false, false)
		addBlock(torso, "WaistBeltGoldTop", Vector3.new(8.65, 0.24, 4.82), CFrame.new(0, 9.12, 0), COL_ACCENT, false, false)
		addBlock(torso, "WaistBeltGoldBot", Vector3.new(8.65, 0.24, 4.82), CFrame.new(0, 7.98, 0), COL_ACCENT, false, false)
		addBlock(torso, "BeltBuckleFrame", Vector3.new(1.85, 1.45, 0.55), CFrame.new(0, 8.55, -2.48), COL_ACCENT, false, false)
		addBlock(torso, "BeltBuckleNeon", Vector3.new(0.85, 0.85, 0.62), CFrame.new(0, 8.55, -2.52) * CFrame.Angles(0, 0, math.rad(45)), COL_NEON, true, false)

		-- Left & Right 2-Tier Hip Tassets (Angled Wedge Skirt Plates)
		for _, s in ipairs({ -1, 1 }) do
			local tx = s * 4.35
			local tilt = CFrame.Angles(0, 0, math.rad(-s * 12))
			addBlock(torso, "TassetTop_" .. s, Vector3.new(0.75, 2.1, 4.2), CFrame.new(tx, 7.25, 0) * tilt, COL_BASE, false, false)
			addBlock(torso, "TassetTopGold_" .. s, Vector3.new(0.84, 0.28, 4.3), CFrame.new(tx + s * 0.12, 6.22, 0) * tilt, COL_ACCENT, false, false)
			addWedge(
				torso,
				"TassetBotFlare_" .. s,
				Vector3.new(3.8, 1.85, 0.72),
				CFrame.new(tx + s * 0.32, 5.25, 0) * tilt * CFrame.Angles(0, math.rad(-s * 90), 0),
				COL_DARK,
				false,
				false
			)
			addBlock(torso, "TassetBotGold_" .. s, Vector3.new(0.82, 0.28, 3.9), CFrame.new(tx + s * 0.52, 4.32, 0) * tilt, COL_ACCENT, false, false)
		end

		-- Gold-Framed Pointed Front & Back Tabards (Tabard Berbingkai!)
		local function buildFramedTabard(zPos: number, zSign: number, prefix: string, bodyH: number)
			local topY = 7.95
			local midY = topY - bodyH * 0.5
			local botRectY = topY - bodyH
			local tabW = 3.85
			local tipH = 1.45

			-- Dark Tabard Cloth Body + Downward Pointed Chevron Wedge Tip
			addBlock(torso, prefix .. "_Cloth", Vector3.new(tabW, bodyH, 0.42), CFrame.new(0, midY, zPos), COL_DARK, false, true)
			addPointedSpike(
				torso,
				prefix .. "_ChevronTip",
				tabW,
				tipH,
				0.42,
				CFrame.new(0, botRectY, zPos) * CFrame.Angles(0, 0, math.rad(180)),
				COL_DARK,
				false
			)

			-- 3D Raised Gold Frame (Left, Right, & Bottom V-Chevron Borders!)
			local sideFrameW = 0.34
			for _, s in ipairs({ -1, 1 }) do
				addBlock(
					torso,
					prefix .. "_GoldSide_" .. s,
					Vector3.new(sideFrameW, bodyH + 0.15, 0.54),
					CFrame.new(s * (tabW * 0.5 + sideFrameW * 0.35), midY, zPos - zSign * 0.04),
					COL_ACCENT,
					false,
					false
				)
				-- Angled bottom V-frame bar meeting at chevron tip
				local dx = tabW * 0.5 + sideFrameW * 0.35
				local dy = tipH + 0.18
				local barLen = math.sqrt(dx * dx + dy * dy)
				local barAng = math.atan2(dy, dx)
				addBlock(
					torso,
					prefix .. "_GoldV_" .. s,
					Vector3.new(barLen + 0.22, 0.34, 0.56),
					CFrame.new(s * dx * 0.5, botRectY - dy * 0.5, zPos - zSign * 0.05) * CFrame.Angles(0, 0, s * barAng),
					COL_ACCENT,
					false,
					false
				)
			end

			-- 3D Embossed Golden Triangle/Sun Emblem on Front Tabard (Ref #3 Style!)
			if zSign > 0 then
				addPointedSpike(torso, prefix .. "_CrestTri", 1.15, 1.05, 0.28, CFrame.new(0, midY + 0.25, zPos - 0.26), COL_ACCENT, false)
				addCylinder(torso, prefix .. "_CrestBase", 0.30, 0.95, 0.95, CFrame.new(0, midY + 0.15, zPos - 0.24) * CFrame.Angles(0, math.rad(90), 0), COL_ACCENT, false, false)
			end
		end

		buildFramedTabard(-2.42, 1, "FrontTabard", 4.15)
		buildFramedTabard(2.38, -1, "BackTabard", 3.65)
	end

	-- Legs: Thigh Cuisses + 3D Faceted Knee Poleyns + 3-Tier Stepped Wedge Sabaton Boots
	local function buildArmoredLeg(leg: BasePart, side: number)
		local tag = if side < 0 then "L" else "R"
		local lx = side * 2.05

		-- Thigh Cuisse Plates
		addBlock(leg, "ThighPlate_" .. tag, Vector3.new(3.95, 2.35, 4.05), CFrame.new(lx, 6.25, -0.05), COL_BASE, false, true)
		addBlock(leg, "ThighGoldBand_" .. tag, Vector3.new(4.08, 0.28, 4.18), CFrame.new(lx, 5.05, -0.05), COL_ACCENT, false, false)

		-- Pelindung Lutut (Poleyn Knee Guard @ Y = 4.25): Cylinder Hinge + 4-CornerWedge Diamond Cap + Outer Wing Flare
		addCylinder(leg, "KneeHinge_" .. tag, 4.25, 1.05, 1.05, CFrame.new(lx, 4.28, -1.65), COL_DARK, false, false)
		local kneeCF = CFrame.new(lx, 4.28, -2.18)
		addBlock(leg, "KneeBackPlate_" .. tag, Vector3.new(2.55, 1.65, 0.45), kneeCF, COL_ACCENT, false, false)
		for q = 0, 3 do
			addCornerWedge(
				leg,
				string.format("KneeFacet_%s_%d", tag, q),
				Vector3.new(0.85, 0.58, 0.85),
				kneeCF * CFrame.new(0, 0, -0.22) * CFrame.Angles(math.rad(-90), 0, math.rad(q * 90)) * CFrame.new(0.425, 0, 0.425),
				COL_BASE,
				false,
				false
			)
		end
		addWedge(
			leg,
			"KneeSideWing_" .. tag,
			Vector3.new(0.55, 1.55, 1.15),
			CFrame.new(lx + side * 2.12, 4.35, -1.35) * CFrame.Angles(0, math.rad(-side * 25), 0),
			COL_ACCENT,
			false,
			false
		)

		-- Shin Greave + Vertical Golden Shin Ridge
		addBlock(leg, "ShinGreave_" .. tag, Vector3.new(4.02, 2.25, 4.12), CFrame.new(lx, 2.72, -0.08), COL_BASE, false, true)
		addBlock(leg, "ShinGoldRidge_" .. tag, Vector3.new(0.46, 2.30, 0.36), CFrame.new(lx, 2.72, -2.20), COL_ACCENT, false, false)
		addBlock(leg, "AnkleGoldTrim_" .. tag, Vector3.new(4.18, 0.28, 4.28), CFrame.new(lx, 1.58, -0.10), COL_ACCENT, false, false)

		-- Sepatu Bertingkat (3-Step Articulated Sabaton Boot + Wedge & CornerWedge Pointed Toe-Cap!)
		-- Heavy Dark Sole sitting flush on Y = 0.0
		addBlock(leg, "BootSole_" .. tag, Vector3.new(4.25, 0.44, 5.55), CFrame.new(lx, 0.22, -0.68), COL_DARK, false, true)
		-- Step 1: Upper Ankle Lame (Ivory)
		addBlock(leg, "BootStep1_" .. tag, Vector3.new(4.12, 1.12, 3.85), CFrame.new(lx, 1.00, 0.05), COL_BASE, false, true)
		-- Step 2: Mid-Instep Lame (Dark Contrast + Gold Lip)
		addBlock(leg, "BootStep2_" .. tag, Vector3.new(3.92, 0.88, 1.25), CFrame.new(lx, 0.88, -2.05), COL_DARK, false, false)
		addBlock(leg, "BootStep2Gold_" .. tag, Vector3.new(4.02, 0.22, 1.30), CFrame.new(lx, 1.32, -2.05), COL_ACCENT, false, false)
		-- Step 3: Fore-Foot Lame (Ivory)
		addBlock(leg, "BootStep3_" .. tag, Vector3.new(3.72, 0.66, 0.95), CFrame.new(lx, 0.77, -2.65), COL_BASE, false, false)
		-- Pointed 3-Facet Armored Toe-Cap (Center WedgePart + Left/Right CornerWedgeParts!)
		addWedge(leg, "BootToeCenter_" .. tag, Vector3.new(1.92, 0.68, 1.05), CFrame.new(lx, 0.78, -3.18), COL_BASE, false, false)
		addCornerWedge(
			leg,
			"BootToeCornerL_" .. tag,
			Vector3.new(0.90, 0.68, 1.05),
			CFrame.new(lx - 1.41, 0.78, -3.18) * CFrame.Angles(0, math.rad(90), 0),
			COL_ACCENT,
			false,
			false
		)
		addCornerWedge(
			leg,
			"BootToeCornerR_" .. tag,
			Vector3.new(1.05, 0.68, 0.90),
			CFrame.new(lx + 1.41, 0.78, -3.18) * CFrame.Angles(0, math.rad(180), 0),
			COL_ACCENT,
			false,
			false
		)
	end

	buildArmoredLeg(leftLeg, -1)
	buildArmoredLeg(rightLeg, 1)

	-- ========================================================================
	-- 6. PUNGGUNG: CSG HOLLOW SOLAR HALO + TWIN RADIANT SUNBURST WINGS
	-- ========================================================================
	do
		local haloCenter = CFrame.new(0, 18.6, 3.35)
		-- Outer Golden Studded Halo Ring (Cylinder minus Cylinder via CSG!)
		local haloOuter = Instance.new("Part")
		haloOuter.Shape = Enum.PartType.Cylinder
		haloOuter.Size = Vector3.new(0.56, 11.8, 11.8)
		haloOuter.CFrame = haloCenter * CFrame.Angles(0, math.rad(90), 0)

		local haloCut = Instance.new("Part")
		haloCut.Shape = Enum.PartType.Cylinder
		haloCut.Size = Vector3.new(1.5, 10.0, 10.0)
		haloCut.CFrame = haloCenter * CFrame.Angles(0, math.rad(90), 0)

		csgSubtract(torso, "BackSolarHaloCSG", haloOuter, { haloCut }, COL_ACCENT, false, false)

		-- Inner Concentric Glowing Neon Halo Ring
		local neonOuter = Instance.new("Part")
		neonOuter.Shape = Enum.PartType.Cylinder
		neonOuter.Size = Vector3.new(0.36, 10.02, 10.02)
		neonOuter.CFrame = haloCenter * CFrame.Angles(0, math.rad(90), 0)

		local neonCut = Instance.new("Part")
		neonCut.Shape = Enum.PartType.Cylinder
		neonCut.Size = Vector3.new(1.5, 9.42, 9.42)
		neonCut.CFrame = haloCenter * CFrame.Angles(0, math.rad(90), 0)

		csgSubtract(torso, "BackSolarHaloNeonCSG", neonOuter, { neonCut }, COL_NEON, true, false)

		-- 7 Tapered Wedge Crown Spikes along the Upper Halo Arc (Ref #1 Style!)
		for i = -3, 3 do
			local ang = math.rad(i * 25)
			local r = 5.85
			local spLen = if i == 0 then 3.15 elseif math.abs(i) == 1 then 2.55 elseif math.abs(i) == 2 then 2.15 else 1.75
			local spCF = haloCenter * CFrame.Angles(0, 0, -ang) * CFrame.new(0, r, 0)
			addPointedSpike(torso, "HaloSpike_" .. (i + 4), 1.05, spLen, 0.44, spCF, COL_ACCENT, false)
		end

		-- Twin Articulated Divine Sunburst Wings (Left & Right, 4 bold sculpted pinion blades each!)
		addCylinder(torso, "WingSpineHub", 0.85, 2.6, 2.6, CFrame.new(0, 14.2, 2.85) * CFrame.Angles(0, math.rad(90), 0), COL_ACCENT, false, false)
		local wingSpecs = {
			{ Deg = 24, Len = 10.6, W = 1.55 },
			{ Deg = 46, Len = 12.2, W = 1.65 },
			{ Deg = 68, Len = 10.4, W = 1.48 },
			{ Deg = 90, Len = 8.0,  W = 1.30 },
		}
		for _, side in ipairs({ -1, 1 }) do
			local wTag = if side < 0 then "L" else "R"
			local wingRoot = CFrame.new(side * 1.65, 14.1, 2.95) * CFrame.Angles(0, math.rad(-side * 16), 0)
			for bIdx, ws in ipairs(wingSpecs) do
				local bladeBase = wingRoot * CFrame.Angles(0, 0, math.rad(-side * ws.Deg))
				local bodyLen = ws.Len * 0.62
				local tipLen = ws.Len * 0.38
				-- Studded Ivory Main Pinion Spine
				addBlock(
					torso,
					string.format("WingPinion_%s_%d", wTag, bIdx),
					Vector3.new(ws.W, bodyLen, 0.46),
					bladeBase * CFrame.new(0, bodyLen * 0.5 + 0.6, 0),
					COL_BASE,
					false,
					false
				)
				-- Glowing Golden Neon Feather Vein
				addBlock(
					torso,
					string.format("WingNeonVein_%s_%d", wTag, bIdx),
					Vector3.new(ws.W * 0.34, bodyLen * 0.88, 0.54),
					bladeBase * CFrame.new(0, bodyLen * 0.5 + 0.6, 0),
					COL_NEON,
					true,
					false
				)
				-- Tapered Double-Wedge Golden Feather Point
				addPointedSpike(
					torso,
					string.format("WingTip_%s_%d", wTag, bIdx),
					ws.W,
					tipLen,
					0.44,
					bladeBase * CFrame.new(0, bodyLen + 0.6, 0),
					COL_ACCENT,
					false
				)
			end
		end
	end

	-- ========================================================================
	-- 7. SENJATA: DIVINE SUNBLADE GREATSWORD + POMMEL + WRAPPED GRIP + VFX
	-- ========================================================================
	local bladeLightPart: BasePart
	local beam1: Beam
	local beam2: Beam
	local sparksEmitter: ParticleEmitter
	do
		-- Sword origin positioned cleanly inside Right Gauntlet grip, rotated 90° around Y so the SHARP CUTTING EDGE faces forward (-Z)!
		local swordOrigin = CFrame.new(6.35, 7.75, -1.15) * CFrame.Angles(math.rad(-44), 0, math.rad(-4)) * CFrame.Angles(0, math.rad(90), 0)
		-- Local axes of `swordOrigin`: +Y points UP along the blade! -Z faces forward!

		-- A) POMMEL (Faceted Diamond Cap + Neon Jewel @ local Y = -3.15)
		addCylinder(rightArm, "SwordPommelCollar", 0.48, 1.42, 1.42, swordOrigin * CFrame.new(0, -2.35, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_ACCENT, false, false)
		addBlock(rightArm, "SwordPommelBody", Vector3.new(1.65, 1.15, 1.25), swordOrigin * CFrame.new(0, -2.95, 0), COL_ACCENT, false, false)
		addPointedSpike(
			rightArm,
			"SwordPommelCap",
			1.65,
			0.85,
			1.20,
			swordOrigin * CFrame.new(0, -3.52, 0) * CFrame.Angles(0, 0, math.rad(180)),
			COL_ACCENT,
			false
		)
		addBlock(rightArm, "SwordPommelNeon", Vector3.new(0.72, 0.72, 1.34), swordOrigin * CFrame.new(0, -2.95, 0) * CFrame.Angles(0, 0, math.rad(45)), COL_NEON, true, false)

		-- B) GAGANG BERBALUT (Cylindrical Core Shaft + 6 Angled Spiral Leather/Gold Wrap Rings!)
		addCylinder(rightArm, "SwordGripCore", 4.2, 0.96, 0.96, swordOrigin * CFrame.new(0, -0.15, 0) * CFrame.Angles(0, 0, math.rad(90)), COL_DARK, false, false)
		for w = 0, 5 do
			local wy = -1.85 + w * 0.66
			local ringCol = if w % 2 == 0 then COL_ACCENT else COL_DARK
			addCylinder(
				rightArm,
				"SwordGripWrap_" .. w,
				0.28,
				1.18,
				1.18,
				swordOrigin * CFrame.new(0, wy, 0) * CFrame.Angles(0, 0, math.rad(90 + (if w % 2 == 0 then 12 else -12))),
				ringCol,
				false,
				false
			)
		end

		-- C) CROSSGUARD (Central Sun Block + Studded Quillons + Flared Wedge Tips + Blade Langets)
		local guardY = 2.35
		addBlock(rightArm, "CrossguardCenter", Vector3.new(2.35, 1.55, 1.45), swordOrigin * CFrame.new(0, guardY, 0), COL_ACCENT, false, true)
		addBlock(rightArm, "CrossguardGem", Vector3.new(0.95, 0.95, 1.58), swordOrigin * CFrame.new(0, guardY, 0) * CFrame.Angles(0, 0, math.rad(45)), COL_NEON, true, false)
		addBlock(rightArm, "CrossguardArms", Vector3.new(6.8, 1.08, 1.12), swordOrigin * CFrame.new(0, guardY, 0), COL_ACCENT, false, true)
		for _, s in ipairs({ -1, 1 }) do
			-- Flared triangular diamond quillon ends (Ref #3 Style!)
			addPointedSpike(
				rightArm,
				"QuillonTip_" .. s,
				1.55,
				1.35,
				1.16,
				swordOrigin * CFrame.new(s * 3.35, guardY, 0) * CFrame.Angles(0, 0, math.rad(-s * 90)),
				COL_ACCENT,
				false
			)
		end
		-- Ricasso Blade Collar & Langet Wedges gripping base of blade
		addBlock(rightArm, "BladeRicassoCollar", Vector3.new(3.05, 0.95, 1.18), swordOrigin * CFrame.new(0, guardY + 1.15, 0), COL_DARK, false, false)
		addPointedSpike(rightArm, "BladeLanget", 1.55, 1.85, 1.24, swordOrigin * CFrame.new(0, guardY + 1.55, 0), COL_ACCENT, false)

		-- D) BILAH BERLAPIS + GARIS TENGAH MENYALA (NEON FULLER) + BEVELLED EDGES + UJUNG RUNCING
		local bladeStart = guardY + 1.55
		local bladeBodyLen = 13.6
		local bladeMidY = bladeStart + bladeBodyLen * 0.5
		local bladeTopY = bladeStart + bladeBodyLen

		-- Layer 1: Dark inner structural core spine
		bladeLightPart = addBlock(rightArm, "BladeInnerSpine", Vector3.new(1.85, bladeBodyLen, 0.52), swordOrigin * CFrame.new(0, bladeMidY, 0), COL_DARK, false, true)

		-- Layer 2: Left & Right Stepped Studded Ivory Blade Flats + Stepped Bevelled Razor Cutting Edges!
		for _, s in ipairs({ -1, 1 }) do
			addBlock(
				rightArm,
				"BladeStudFlat_" .. s,
				Vector3.new(0.92, bladeBodyLen, 0.80),
				swordOrigin * CFrame.new(s * 0.74, bladeMidY, 0),
				COL_BASE,
				false,
				true
			)
			-- Stepped thinner outer bevel plate + gold fuller border trim for a clean layered blade cross-section!
			addBlock(
				rightArm,
				"BladeOuterRazor_" .. s,
				Vector3.new(0.46, bladeBodyLen, 0.42),
				swordOrigin * CFrame.new(s * 1.40, bladeMidY, 0),
				COL_BASE,
				false,
				false
			)
			addBlock(
				rightArm,
				"BladeFullerTrim_" .. s,
				Vector3.new(0.14, bladeBodyLen, 0.84),
				swordOrigin * CFrame.new(s * 0.31, bladeMidY, 0),
				COL_ACCENT,
				false,
				false
			)
		end

		-- Layer 4: Glowing Neon Solar-Gold Center Fuller Line + Tapered Neon Tip!
		addBlock(rightArm, "BladeNeonFuller", Vector3.new(0.50, bladeBodyLen + 0.2, 0.88), swordOrigin * CFrame.new(0, bladeMidY, 0), COL_NEON, true, false)
		addPointedSpike(rightArm, "BladeNeonTip", 0.50, 2.35, 0.88, swordOrigin * CFrame.new(0, bladeTopY, 0), COL_NEON, true)

		-- Layer 5: Razor-Sharp Multi-Wedge Pointed Tip (Ujung Runcing!)
		addPointedSpike(rightArm, "BladePointTipOuter", 3.26, 3.55, 0.42, swordOrigin * CFrame.new(0, bladeTopY, 0), COL_BASE, false)
		addPointedSpike(rightArm, "BladePointTipInner", 2.40, 3.15, 0.78, swordOrigin * CFrame.new(0, bladeTopY, 0), COL_BASE, false)

		-- E) MYTHIC+ / DIVINE WEAPON VFX: PointLight + Helical Energy Beams + Solar Spark ParticleEmitter
		local ptLight = Instance.new("PointLight")
		ptLight.Name = "DivineBladeLight"
		ptLight.Color = Color3.fromRGB(255, 216, 112)
		ptLight.Brightness = 1.25
		ptLight.Range = 26.0 -- scales via 0.25 -> 6.5 studs warm local glow!
		ptLight.Shadows = false
		ptLight.Parent = bladeLightPart

		local attBase = Instance.new("Attachment")
		attBase.Name = "BladeBeamBase"
		attBase.Position = Vector3.new(-0.9, -bladeBodyLen * 0.46, 0.45)
		attBase.Orientation = Vector3.new(0, 35, 52)
		attBase.Parent = bladeLightPart

		local attMid = Instance.new("Attachment")
		attMid.Name = "BladeBeamMid"
		attMid.Position = Vector3.new(0.9, bladeBodyLen * 0.04, -0.45)
		attMid.Orientation = Vector3.new(0, -35, -52)
		attMid.Parent = bladeLightPart

		local attTip = Instance.new("Attachment")
		attTip.Name = "BladeBeamTip"
		attTip.Position = Vector3.new(0, bladeBodyLen * 0.5 + 2.9, 0)
		attTip.Orientation = Vector3.new(0, 25, 48)
		attTip.Parent = bladeLightPart

		local attBase2 = Instance.new("Attachment")
		attBase2.Name = "BladeBeamBase2"
		attBase2.Position = Vector3.new(0.9, -bladeBodyLen * 0.46, -0.45)
		attBase2.Orientation = Vector3.new(0, -35, -52)
		attBase2.Parent = bladeLightPart

		local attMid2 = Instance.new("Attachment")
		attMid2.Name = "BladeBeamMid2"
		attMid2.Position = Vector3.new(-0.9, bladeBodyLen * 0.04, 0.45)
		attMid2.Orientation = Vector3.new(0, 35, 52)
		attMid2.Parent = bladeLightPart

		local function makeHelixBeam(name: string, a0: Attachment, a1: Attachment, curve0: number, curve1: number, w0: number, w1: number): Beam
			local b = Instance.new("Beam")
			b.Name = name
			b.Attachment0 = a0
			b.Attachment1 = a1
			b.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, COL_ACCENT),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 246, 184)),
				ColorSequenceKeypoint.new(1, COL_NEON),
			})
			b.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.72),
				NumberSequenceKeypoint.new(0.25, 0.18),
				NumberSequenceKeypoint.new(0.75, 0.18),
				NumberSequenceKeypoint.new(1, 0.85),
			})
			b.LightEmission = 1
			b.LightInfluence = 0
			b.FaceCamera = true
			b.Segments = 24
			b.Width0 = w0
			b.Width1 = w1
			b.CurveSize0 = curve0
			b.CurveSize1 = curve1
			b.Parent = bladeLightPart
			return b
		end

		-- True S-Helix Double Spiral wrapping tightly around the Sunblade!
		beam1 = makeHelixBeam("DivineAuraBeamA1", attBase, attMid, 2.4, -2.4, 0.95, 0.85)
		makeHelixBeam("DivineAuraBeamA2", attMid, attTip, -2.4, 2.0, 0.85, 0.25)
		beam2 = makeHelixBeam("DivineAuraBeamB1", attBase2, attMid2, -2.4, 2.4, 0.95, 0.85)
		makeHelixBeam("DivineAuraBeamB2", attMid2, attTip, 2.4, -2.0, 0.85, 0.25)

		sparksEmitter = Instance.new("ParticleEmitter")
		sparksEmitter.Name = "DivineSolarSparks"
		sparksEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		sparksEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 244, 178), COL_ACCENT)
		sparksEmitter.LightEmission = 1
		sparksEmitter.LightInfluence = 0
		sparksEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.35, 0.42), -- scales via 0.25 -> ~0.105 stud crisp sparks
			NumberSequenceKeypoint.new(1, 0),
		})
		sparksEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.7, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
		sparksEmitter.Lifetime = NumberRange.new(0.7, 1.25)
		sparksEmitter.Rate = 14
		sparksEmitter.Speed = NumberRange.new(1.2, 2.8)
		sparksEmitter.SpreadAngle = Vector2.new(35, 35)
		sparksEmitter.EmissionDirection = Enum.NormalId.Top
		sparksEmitter.Parent = bladeLightPart
	end

	-- ========================================================================
	-- 8. WELD ALL ARMOR/WEAPON PARTS TO R6 RIG + CREATE R6 MOTOR6D JOINTS!
	-- ========================================================================
	for limb, parts in pairs(limbBuckets) do
		for _, p in ipairs(parts) do
			local wc = Instance.new("WeldConstraint")
			wc.Name = "Weld_" .. p.Name
			wc.Part0 = limb
			wc.Part1 = p
			wc.Parent = p
			p.Anchored = false
			p.Massless = true
			p.CanCollide = false
		end
	end

	local function makeMotor6D(name: string, part0: BasePart, part1: BasePart, pivotWorld: Vector3, poseAngles: CFrame?): Motor6D
		local m = Instance.new("Motor6D")
		m.Name = name
		m.Part0 = part0
		m.Part1 = part1
		local jointCF = CFrame.new(pivotWorld)
		m.C0 = part0.CFrame:ToObjectSpace(jointCF) * (poseAngles or CFrame.identity)
		m.C1 = part1.CFrame:ToObjectSpace(jointCF)
		m.Parent = part0
		return m
	end

	-- Standard R6 Joint Hierarchy (HumanoidRootPart -> Torso -> Head / Arms / Legs)
	makeMotor6D("RootJoint", hrp, torso, Vector3.new(0, 12.0, 0))
	makeMotor6D("Neck", torso, head, Vector3.new(0, 16.0, 0))
	-- Heroic ready stance: Right Arm pitched +32° forward to present the upright Sunblade Greatsword (Ref #3 Style!)
	makeMotor6D("Right Shoulder", torso, rightArm, Vector3.new(6.3, 14.4, 0), CFrame.Angles(math.rad(32), math.rad(-4), math.rad(5)))
	makeMotor6D("Left Shoulder", torso, leftArm, Vector3.new(-6.3, 14.4, 0), CFrame.Angles(math.rad(-4), math.rad(4), math.rad(-5)))
	makeMotor6D("Right Hip", torso, rightLeg, Vector3.new(2.05, 8.0, 0), CFrame.Angles(math.rad(-3), 0, math.rad(2)))
	makeMotor6D("Left Hip", torso, leftLeg, Vector3.new(-2.05, 8.0, 0), CFrame.Angles(math.rad(3), 0, math.rad(-2)))

	-- Unanchor all R6 limbs except HumanoidRootPart so Motor6Ds + WeldConstraints drive the posed rig!
	torso.Anchored = false
	head.Anchored = false
	rightArm.Anchored = false
	leftArm.Anchored = false
	rightLeg.Anchored = false
	leftLeg.Anchored = false

	-- Apply posed CFrames immediately so Edit-mode view shows exact heroic Motor6D pose even without physics stepping!
	for _, m in ipairs(model:GetDescendants()) do
		if m:IsA("Motor6D") and m.Part0 and m.Part1 then
			local p0 = m.Part0
			local p1 = m.Part1
			local oldLimbCF = p1.CFrame
			local newLimbCF = p0.CFrame * m.C0 * m.C1:Inverse()
			p1.CFrame = newLimbCF
			local bucket = limbBuckets[p1]
			if bucket then
				for _, childPart in ipairs(bucket) do
					local rel = oldLimbCF:ToObjectSpace(childPart.CFrame)
					childPart.CFrame = newLimbCF * rel
				end
			end
		end
	end

	-- ========================================================================
	-- 9. SCALE DOWN FROM 4x MASTER -> 0.25x & KEEP STUD DENSITY 100% CONSISTENT!
	-- ========================================================================
	if doScale then
		model:ScaleTo(0.25)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d.Material == Enum.Material.Plastic and d.MaterialVariant ~= "" then
				d.MaterialVariant = MV_NAME_025X
			end
		end
		-- Ensure ParticleEmitter speed scales proportionally to 0.25x world units
		if sparksEmitter then
			sparksEmitter.Speed = NumberRange.new(0.35, 0.75)
		end
	end

	-- Place feet flush on target BasePosition (HumanoidRootPart center is at Y = 12.0 * scale above floor!)
	local scaleFactor = if doScale then 0.25 else 1.0
	local targetFloor = if opts and opts.BasePosition then opts.BasePosition else Vector3.zero
	local yawRad = math.rad(if opts and opts.FacingYawDeg then opts.FacingYawDeg else 0)
	model:PivotTo(CFrame.new(targetFloor + Vector3.new(0, 12.0 * scaleFactor, 0)) * CFrame.Angles(0, yawRad, 0))

	-- Re-assert Massless = true & CanCollide = false across ALL parts (and enforce on AncestryChanged when parented!)
	local function enforceNoCollide()
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Massless = true
				d.CanCollide = false
			end
		end
	end
	enforceNoCollide()
	model.AncestryChanged:Connect(function()
		task.defer(enforceNoCollide)
	end)
	humanoid.StateChanged:Connect(enforceNoCollide)

	return model
end

return DivineKnightGenerator
