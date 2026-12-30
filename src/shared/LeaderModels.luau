--!strict
-- Shared/LeaderModels.luau
-- Museum-grade 4x-built -> scaled Leader Showcase Models with Rich Articulated Motor6D Rigs,
-- Moving Back Ornaments (Rotating Runic Magic Circles, Articulated Wings, Orbiting Orbs, Swaying Capes),
-- and 1:1 visual fidelity to each Leader's 2D Profile Portrait!

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeroKit = require(Shared:WaitForChild("HeroKit"))
local HeroModels = require(Shared:WaitForChild("HeroModels"))
local Leaders = require(Shared:WaitForChild("Leaders"))
local LeaderKit = Shared:WaitForChild("LeaderKit")
local Cart1 = require(LeaderKit:WaitForChild("Cart1"))
local Cart2 = require(LeaderKit:WaitForChild("Cart2"))
local Cart3 = require(LeaderKit:WaitForChild("Cart3"))
local Cart4 = require(LeaderKit:WaitForChild("Cart4"))
local Cart5 = require(LeaderKit:WaitForChild("Cart5"))

local Rig = HeroKit.Rig

local LeaderModels = {}

-- Helper to attach a Motor6D-driven articulated sub-hub onto any parent limb (Torso / HRP / LeftArm)
-- All parts registered to the hub move together smoothly when LeaderPodiumAnimator updates Motor6D.Transform!
local function createAnimatedHub(
	ctx: HeroKit.RigContext,
	parentLimb: BasePart,
	hubName: string,
	motorName: string,
	worldPivotPos: Vector3
): Part
	local hub = Instance.new("Part")
	hub.Name = hubName
	hub.Size = Vector3.new(0.8, 0.8, 0.8)
	hub.CFrame = CFrame.new(worldPivotPos)
	hub.Transparency = 1
	hub.Anchored = false
	hub.CanCollide = false
	hub.CanTouch = false
	hub.CanQuery = false
	hub.Massless = true
	hub.CastShadow = false
	hub.Parent = ctx.Model

	ctx.LimbBuckets[hub] = {}

	-- Connect Motor6D right after Finalize creates welds & scales!
	local m = Instance.new("Motor6D")
	m.Name = motorName
	m.Part0 = parentLimb
	m.Part1 = hub
	local jointCF = CFrame.new(worldPivotPos)
	m.C0 = parentLimb.CFrame:ToObjectSpace(jointCF)
	m.C1 = hub.CFrame:ToObjectSpace(jointCF)
	m.Parent = parentLimb

	return hub
end

-- Helper to build a faceted 3D diamond gem (rotated beveled blocks)
local function addDiamondGem(
	ctx: HeroKit.RigContext,
	limb: BasePart,
	name: string,
	cf: CFrame,
	size: number,
	depth: number,
	frameCol: Color3,
	gemCol: Color3
)
	ctx:Block(limb, name .. "_Bezel", Vector3.new(size * 1.18, size * 1.18, depth * 0.7), cf * CFrame.Angles(0, 0, math.rad(45)), frameCol, false, false)
	ctx:Block(limb, name .. "_Core", Vector3.new(size * 0.82, size * 0.82, depth), cf * CFrame.new(0, 0, -depth * 0.18) * CFrame.Angles(0, 0, math.rad(45)), gemCol, true, false)
end

-- Helper to build a sculpted 3D Sun Medallion (matching Fire King's chest, collar & belt emblems!)
local function addSunMedallion(
	ctx: HeroKit.RigContext,
	limb: BasePart,
	name: string,
	cf: CFrame,
	radius: number,
	goldCol: Color3,
	glowCol: Color3,
	coreCol: Color3,
	rayCount: number
)
	-- Base circular gold plate (facing -Z front)
	ctx:Cylinder(limb, name .. "_Base", 0.45, radius * 2.0, radius * 2.0, cf * CFrame.Angles(0, math.rad(90), 0), goldCol, false, false)
	ctx:Cylinder(limb, name .. "_Rim", 0.55, radius * 1.55, radius * 1.55, cf * CFrame.new(0, 0, -0.06) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(164, 96, 18), false, false)
	ctx:Cylinder(limb, name .. "_Orb", 0.65, radius * 1.15, radius * 1.15, cf * CFrame.new(0, 0, -0.14) * CFrame.Angles(0, math.rad(90), 0), glowCol, true, false)
	ctx:Cylinder(limb, name .. "_Hot", 0.72, radius * 0.65, radius * 0.65, cf * CFrame.new(0, 0, -0.18) * CFrame.Angles(0, math.rad(90), 0), coreCol, true, false)

	-- Sunburst triangular rays around perimeter
	for i = 1, rayCount do
		local ang = (i - 1) * (math.pi * 2 / rayCount)
		local rayCF = cf * CFrame.Angles(0, 0, ang) * CFrame.new(0, radius * 1.05, 0.05)
		ctx:PointedSpike(limb, name .. "_Ray" .. i, radius * 0.48, radius * 0.68, 0.30, rayCF, goldCol, false)
	end
end

-- ============================================================
-- LEADER #1 (CART 1): FIRE KING — GOLD-STANDARD SHOWCASE MASTERPIECE!
-- Matches assets/profiles/leader/cart1/fireKing.png 1:1!
-- ============================================================
local function buildFireKing(): Model
	local C_OBSIDIAN  = Color3.fromRGB(48, 38, 36)   -- Main volcanic charcoal-bronze armor
	local C_DARK      = Color3.fromRGB(28, 22, 22)   -- Deep charcoal under-suit / joints
	local C_IRON_MID  = Color3.fromRGB(70, 56, 52)   -- Beveled plate highlights
	local C_GOLD      = Color3.fromRGB(232, 166, 38) -- Burnished royal gold trim
	local C_GOLD_HI   = Color3.fromRGB(255, 214, 72) -- Bright crown & sun highlights
	local C_MAGMA     = Color3.fromRGB(255, 112, 18) -- Molten orange lava veins & flame outer
	local C_FLAME_HI  = Color3.fromRGB(255, 218, 72) -- Hot golden-yellow fire core
	local C_CRIMSON   = Color3.fromRGB(168, 24, 24)  -- Royal crimson cape & tabard
	local C_CRIM_DARK = Color3.fromRGB(116, 16, 18)  -- Deep cape fold shadow
	local C_LEATHER   = Color3.fromRGB(96, 48, 26)   -- Sword grip & belt leather
	local C_SKIN      = Color3.fromRGB(255, 208, 56) -- Classic Robloxian yellow face

	local ctx = Rig.CreateContext("Leader_FireKing", C_DARK, {
		ApplyScale025 = true,
		WidthScale = 1.16,
		DepthScale = 1.12,
		ArmX = 7.45,
		LegX = 2.45,
	})

	local torso = ctx.Torso
	local head = ctx.Head
	local rArm = ctx.RightArm
	local lArm = ctx.LeftArm
	local rLeg = ctx.RightLeg
	local lLeg = ctx.LeftLeg

	-- Base limb colors
	torso.Color = C_DARK
	head.Color = C_SKIN
	rArm.Color = C_DARK
	lArm.Color = C_DARK
	rLeg.Color = C_DARK
	lLeg.Color = C_DARK

	-- ============================================================
	-- 1. CLASSIC ROBLOXIAN YELLOW HEAD, FIERCE GLOWING FACE, VOLCANIC HELM & 5-SPIRE FLAMING CROWN!
	-- ============================================================
	local hy = 18.2

	-- Real Classic Rounded Robloxian Head (SmoothPlastic yellow SpecialMesh Head inside open-faced helmet!)
	local robloxHead = Instance.new("Part")
	robloxHead.Name = "RobloxianHead"
	robloxHead.Size = Vector3.new(4.35, 4.35, 4.35)
	robloxHead.CFrame = CFrame.new(0, hy - 0.12, 0.0)
	robloxHead.Color = C_SKIN
	robloxHead.Material = Enum.Material.SmoothPlastic
	robloxHead.Anchored = true
	robloxHead.CanCollide = false
	robloxHead.CanTouch = false
	robloxHead.Massless = true
	local headMesh = Instance.new("SpecialMesh")
	headMesh.MeshType = Enum.MeshType.Head
	headMesh.Scale = Vector3.new(1.08, 1.06, 1.08)
	headMesh.Parent = robloxHead
	robloxHead.Parent = ctx.Model
	ctx:Register(head, robloxHead)

	-- Fierce glowing fiery eyes + angry furrowed brows + clenched determined grin sitting cleanly on the yellow face!
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(head, "EyeSocket_" .. s, Vector3.new(1.12, 0.74, 0.24), CFrame.new(s * 0.82, hy + 0.12, -2.38), C_DARK, false, false)
		ctx:Block(head, "EyeEdge_" .. s, Vector3.new(1.00, 0.60, 0.26), CFrame.new(s * 0.82, hy + 0.12, -2.42), C_MAGMA, true, false)
		ctx:Block(head, "EyeGlow_" .. s, Vector3.new(0.84, 0.48, 0.28), CFrame.new(s * 0.82, hy + 0.12, -2.46), C_FLAME_HI, true, false)
		ctx:Block(head, "Brow_" .. s, Vector3.new(1.34, 0.32, 0.30), CFrame.new(s * 0.82, hy + 0.64, -2.48) * CFrame.Angles(0, 0, s * math.rad(-14)), Color3.fromRGB(166, 92, 16), false, false)
	end
	ctx:Block(head, "MouthFrame", Vector3.new(1.70, 0.64, 0.24), CFrame.new(0, hy - 0.94, -2.38), C_DARK, false, false)
	ctx:Block(head, "MouthTeeth", Vector3.new(1.42, 0.42, 0.26), CFrame.new(0, hy - 0.94, -2.44), Color3.fromRGB(255, 250, 236), false, false)

	-- Open-Faced Volcanic Obsidian-Gold Helmet Framing the Yellow Robloxian Face!
	ctx:Block(head, "HelmBack", Vector3.new(5.1, 4.7, 2.3), CFrame.new(0, hy + 0.1, 1.45), C_OBSIDIAN)
	ctx:Block(head, "HelmBackGold", Vector3.new(5.3, 0.55, 2.45), CFrame.new(0, hy - 1.9, 1.45), C_GOLD)
	ctx:Block(head, "HelmBrow", Vector3.new(5.35, 0.85, 5.1), CFrame.new(0, hy + 1.45, 0.10), C_OBSIDIAN)
	ctx:Block(head, "HelmBrowGold", Vector3.new(5.50, 0.35, 5.35), CFrame.new(0, hy + 1.05, 0.00), C_GOLD)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(head, "HelmCheek_" .. s, Vector3.new(0.85, 3.35, 2.85), CFrame.new(s * 2.42, hy - 0.45, -0.70), C_OBSIDIAN)
		ctx:Block(head, "HelmCheekFront_" .. s, Vector3.new(0.74, 2.45, 0.72), CFrame.new(s * 2.10, hy - 0.92, -2.08), C_OBSIDIAN)
		ctx:Block(head, "HelmCheekTrim_" .. s, Vector3.new(0.24, 2.55, 0.82), CFrame.new(s * 1.74, hy - 0.92, -2.14), C_GOLD)
		ctx:Block(head, "HelmMagmaVein_" .. s, Vector3.new(0.22, 1.35, 0.22), CFrame.new(s * 2.12, hy - 0.85, -2.46) * CFrame.Angles(0, 0, s * math.rad(16)), C_MAGMA, true, false)
	end
	ctx:Block(head, "HelmChin", Vector3.new(4.8, 0.52, 4.6), CFrame.new(0, hy - 2.18, 0.15), C_DARK)

	-- ORNATE 5-SPIRE ROYAL GOLDEN FLAME CROWN + BLAZING FIRE PLUMES!
	local crownY = hy + 2.35
	ctx:Cylinder(head, "CrownRingBase", 1.15, 5.4, 5.4, CFrame.new(0, crownY, 0.05) * CFrame.Angles(0, 0, math.rad(90)), C_GOLD)
	ctx:Cylinder(head, "CrownRingLower", 0.38, 5.75, 5.75, CFrame.new(0, crownY - 0.48, 0.05) * CFrame.Angles(0, 0, math.rad(90)), C_GOLD_HI)
	ctx:Cylinder(head, "CrownRingUpper", 0.34, 5.65, 5.65, CFrame.new(0, crownY + 0.48, 0.05) * CFrame.Angles(0, 0, math.rad(90)), C_GOLD_HI)
	-- Molten volcanic dome inside crown
	ctx:Cylinder(head, "CrownLavaDome", 0.9, 4.6, 4.6, CFrame.new(0, crownY + 0.55, 0.05) * CFrame.Angles(0, 0, math.rad(90)), C_OBSIDIAN)
	ctx:Cylinder(head, "CrownLavaGlow", 0.45, 4.1, 4.1, CFrame.new(0, crownY + 0.92, 0.05) * CFrame.Angles(0, 0, math.rad(90)), C_MAGMA, true, false)

	-- Front-center large ruby diamond on crown brow
	addDiamondGem(ctx, head, "CrownFrontRuby", CFrame.new(0, crownY - 0.02, -2.78), 0.95, 0.42, C_GOLD_HI, C_MAGMA)

	-- 7 Crown Spires encircling the crown (tallest majestic spire in front center!)
	local spireAngles = { 0, 42, -42, 92, -92, 145, -145 }
	for idx, deg in ipairs(spireAngles) do
		local rad = math.rad(deg)
		local isCenter = (deg == 0)
		local isFrontSide = (math.abs(deg) == 42)
		local sH = if isCenter then 3.15 elseif isFrontSide then 2.35 else 1.85
		local sW = if isCenter then 1.35 else 1.05
		local sx = math.sin(rad) * 2.55
		local sz = -math.cos(rad) * 2.55 + 0.05
		local spireCF = CFrame.new(sx, crownY + 0.55, sz) * CFrame.Angles(0, -rad, 0) * CFrame.Angles(math.rad(-8), 0, 0)
		ctx:PointedSpike(head, "CrownSpire_" .. idx, sW, sH, 0.52, spireCF, C_GOLD_HI)
		if isCenter or isFrontSide then
			addDiamondGem(ctx, head, "SpireGem_" .. idx, spireCF * CFrame.new(0, sH * 0.42, -0.22), isCenter and 0.65 or 0.48, 0.32, C_GOLD, C_MAGMA)
		end
	end

	-- 3D Layered Blazing Neon Crown Flames erupting from inside the crown!
	local crownFlames = {
		{ x = 0,     z = 0.05,  w = 1.4, h = 3.6, rx = 4,  rz = 0,   col = C_FLAME_HI },
		{ x = -0.95, z = -0.25, w = 1.1, h = 2.7, rx = -6, rz = 16,  col = C_MAGMA },
		{ x = 0.95,  z = -0.25, w = 1.1, h = 2.8, rx = -5, rz = -15, col = C_MAGMA },
		{ x = -1.45, z = 0.55,  w = 0.95, h = 2.2, rx = 10, rz = 22, col = C_MAGMA },
		{ x = 1.45,  z = 0.55,  w = 0.95, h = 2.3, rx = 10, rz = -22, col = C_MAGMA },
		{ x = 0,     z = 0.95,  w = 1.25, h = 3.0, rx = 14, rz = 0,  col = C_MAGMA },
	}
	for i, fl in ipairs(crownFlames) do
		local fCF = CFrame.new(fl.x, crownY + 0.85, fl.z) * CFrame.Angles(math.rad(fl.rx), 0, math.rad(fl.rz))
		ctx:PointedSpike(head, "CrownFlame_" .. i, fl.w, fl.h, fl.w * 0.65, fCF, fl.col, true)
	end

	-- Warm subtle fire particle rising from the crown
	local crownEm = Instance.new("ParticleEmitter")
	crownEm.Name = "CrownEmbers"
	crownEm.Color = ColorSequence.new(C_FLAME_HI, C_MAGMA)
	crownEm.LightEmission = 1
	crownEm.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) })
	crownEm.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
	crownEm.Lifetime = NumberRange.new(0.8, 1.5)
	crownEm.Rate = 10
	crownEm.Speed = NumberRange.new(2.5, 5.5)
	crownEm.SpreadAngle = Vector2.new(25, 25)
	crownEm.Parent = head
	table.insert(ctx.ParticleEmitters, crownEm)

	-- ============================================================
	-- 2. VOLCANIC LAYERED BREASTPLATE, MOLTEN VEINS, SUN MEDALLIONS, BELT & TASSETS!
	-- ============================================================
	local ty = 12.0
	-- High sculpted gorget collar + crimson inner cape cowl
	ctx:Block(torso, "CollarBase", Vector3.new(6.8, 1.2, 4.9), CFrame.new(0, ty + 3.7, 0.1), C_OBSIDIAN)
	ctx:Block(torso, "CollarTrim", Vector3.new(7.1, 0.36, 5.1), CFrame.new(0, ty + 4.15, 0.1), C_GOLD)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "CapeCowl_" .. s, Vector3.new(2.1, 1.4, 2.2), CFrame.new(s * 3.1, ty + 3.55, -0.3) * CFrame.Angles(0, 0, s * math.rad(-14)), C_CRIMSON)
	end

	-- Multi-tiered protruding obsidian breastplate (real 3D sculpted depth!)
	ctx:Block(torso, "ChestPlateUpper", Vector3.new(8.6, 3.8, 5.15), CFrame.new(0, ty + 1.55, -0.25), C_OBSIDIAN)
	ctx:Block(torso, "ChestPlateCenterV", Vector3.new(6.8, 3.2, 1.0), CFrame.new(0, ty + 1.45, -2.65), C_IRON_MID)
	ctx:Wedge(torso, "ChestBevelL", Vector3.new(0.85, 2.6, 1.4), CFrame.new(-3.65, ty + 1.5, -2.55) * CFrame.Angles(0, math.rad(-90), 0), C_OBSIDIAN)
	ctx:Wedge(torso, "ChestBevelR", Vector3.new(0.85, 2.6, 1.4), CFrame.new(3.65, ty + 1.5, -2.55) * CFrame.Angles(0, math.rad(90), 0), C_OBSIDIAN)

	-- Gold V-trim framing breastplate + layered abdominal plates
	ctx:Block(torso, "ChestGoldTop", Vector3.new(8.8, 0.42, 5.4), CFrame.new(0, ty + 3.35, -0.28), C_GOLD)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "ChestVGold_" .. s, Vector3.new(4.3, 0.42, 0.45), CFrame.new(s * 1.85, ty - 0.12, -2.95) * CFrame.Angles(0, 0, s * math.rad(20)), C_GOLD)
		ctx:Block(torso, "AbVGold_" .. s, Vector3.new(3.6, 0.36, 0.42), CFrame.new(s * 1.55, ty - 1.35, -2.85) * CFrame.Angles(0, 0, s * math.rad(16)), C_GOLD)
		-- Glowing Molten Lava Crack Veins branching diagonally across chest!
		ctx:Block(torso, "ChestLava1_" .. s, Vector3.new(2.3, 0.24, 0.22), CFrame.new(s * 2.15, ty + 1.65, -3.15) * CFrame.Angles(0, 0, s * math.rad(24)), C_MAGMA, true, false)
		ctx:Block(torso, "ChestLava2_" .. s, Vector3.new(1.8, 0.20, 0.22), CFrame.new(s * 2.55, ty + 0.72, -3.10) * CFrame.Angles(0, 0, s * math.rad(-32)), C_MAGMA, true, false)
		ctx:Block(torso, "ChestLava3_" .. s, Vector3.new(1.5, 0.18, 0.20), CFrame.new(s * 2.05, ty - 0.95, -2.96) * CFrame.Angles(0, 0, s * math.rad(18)), C_MAGMA, true, false)
	end
	ctx:Block(torso, "AbPlate1", Vector3.new(7.6, 1.55, 4.9), CFrame.new(0, ty - 0.78, -0.20), C_OBSIDIAN)
	ctx:Block(torso, "AbPlate2", Vector3.new(7.2, 1.35, 4.7), CFrame.new(0, ty - 2.05, -0.15), C_OBSIDIAN)

	-- Center 3D Golden Sun Medallion + Twin Shoulder Clasp Sun Medallions!
	addSunMedallion(ctx, torso, "ChestSun", CFrame.new(0, ty + 1.45, -3.22), 1.05, C_GOLD_HI, C_MAGMA, C_FLAME_HI, 8)
	for _, s in ipairs({ -1, 1 }) do
		addSunMedallion(ctx, torso, "ClaspSun_" .. s, CFrame.new(s * 3.85, ty + 2.65, -2.75) * CFrame.Angles(0, s * math.rad(-14), 0), 0.78, C_GOLD_HI, C_MAGMA, C_FLAME_HI, 8)
	end

	-- Studded Royal Leather Belt + 3D Sun Buckle + Crimson Flame Tabard + Hip Tassets!
	ctx:Block(torso, "BeltMain", Vector3.new(8.8, 1.35, 5.25), CFrame.new(0, ty - 3.35, -0.10), C_LEATHER)
	ctx:Block(torso, "BeltGoldTop", Vector3.new(9.0, 0.28, 5.40), CFrame.new(0, ty - 2.68, -0.10), C_GOLD)
	ctx:Block(torso, "BeltGoldBot", Vector3.new(9.0, 0.28, 5.40), CFrame.new(0, ty - 4.02, -0.10), C_GOLD)
	for _, bx in ipairs({ -3.2, -2.1, 2.1, 3.2 }) do
		ctx:Cylinder(torso, "BeltStud_" .. bx, 0.35, 0.42, 0.42, CFrame.new(bx, ty - 3.35, -2.80) * CFrame.Angles(0, math.rad(90), 0), C_GOLD_HI, false, false)
	end
	ctx:Block(torso, "BuckleFrame", Vector3.new(2.25, 1.95, 0.65), CFrame.new(0, ty - 3.35, -2.85), C_GOLD)
	addSunMedallion(ctx, torso, "BeltSun", CFrame.new(0, ty - 3.35, -3.22), 0.66, C_GOLD_HI, C_MAGMA, C_FLAME_HI, 8)

	-- Center Crimson Royal Tabard with Gold Border & Flame Tip
	ctx:Block(torso, "TabardBody", Vector3.new(3.0, 4.4, 0.42), CFrame.new(0, ty - 5.95, -2.45) * CFrame.Angles(math.rad(-7), 0, 0), C_CRIMSON, false, false)
	ctx:Block(torso, "TabardGoldL", Vector3.new(0.32, 4.4, 0.48), CFrame.new(-1.45, ty - 5.95, -2.45) * CFrame.Angles(math.rad(-7), 0, 0), C_GOLD, false, false)
	ctx:Block(torso, "TabardGoldR", Vector3.new(0.32, 4.4, 0.48), CFrame.new(1.45, ty - 5.95, -2.45) * CFrame.Angles(math.rad(-7), 0, 0), C_GOLD, false, false)
	ctx:PointedSpike(torso, "TabardFlameTip", 2.9, 1.65, 0.44, CFrame.new(0, ty - 8.15, -2.72) * CFrame.Angles(math.rad(180 - 7), 0, 0), C_MAGMA, true)

	-- Layered Volcanic Hip Tassets (both sides)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "TassetTop_" .. s, Vector3.new(2.8, 1.85, 4.6), CFrame.new(s * 3.55, ty - 4.75, -0.15) * CFrame.Angles(0, 0, s * math.rad(-12)), C_OBSIDIAN, false, false)
		ctx:Block(torso, "TassetTopGold_" .. s, Vector3.new(2.95, 0.30, 4.75), CFrame.new(s * 3.68, ty - 5.60, -0.15) * CFrame.Angles(0, 0, s * math.rad(-12)), C_GOLD, false, false)
		ctx:Block(torso, "TassetBot_" .. s, Vector3.new(2.6, 1.75, 4.3), CFrame.new(s * 3.95, ty - 6.35, -0.15) * CFrame.Angles(0, 0, s * math.rad(-16)), C_IRON_MID, false, false)
		ctx:Block(torso, "TassetBotGold_" .. s, Vector3.new(2.75, 0.30, 4.45), CFrame.new(s * 4.15, ty - 7.15, -0.15) * CFrame.Angles(0, 0, s * math.rad(-16)), C_GOLD, false, false)
	end

	-- ============================================================
	-- 3. HUGE SPIKED FLAMING VOLCANIC PAULDRONS + ARMS + GAUNTLETS!
	-- ============================================================
	for _, sideInfo in ipairs({ { limb = rArm, s = 1, ax = ctx.ArmX, tag = "R" }, { limb = lArm, s = -1, ax = -ctx.ArmX, tag = "L" } }) do
		local limb, s, ax, tag = sideInfo.limb, sideInfo.s, sideInfo.ax, sideInfo.tag
		local ay = 12.0

		-- 3-Tier Sculpted Domed Volcanic Pauldron with Gold Trim & Rivets!
		local pBaseCF = CFrame.new(ax + s * 0.45, ay + 2.85, 0) * CFrame.Angles(0, 0, s * math.rad(-14))
		ctx:Cylinder(limb, "PauldronDome_" .. tag, 4.9, 5.2, 5.2, pBaseCF * CFrame.Angles(0, math.rad(90), 0), C_OBSIDIAN)
		ctx:Block(limb, "PauldronMid_" .. tag, Vector3.new(5.2, 2.6, 5.4), CFrame.new(ax + s * 0.55, ay + 2.25, 0) * CFrame.Angles(0, 0, s * math.rad(-14)), C_OBSIDIAN)
		ctx:Block(limb, "PauldronTrim1_" .. tag, Vector3.new(5.55, 0.48, 5.75), CFrame.new(ax + s * 0.85, ay + 0.95, 0) * CFrame.Angles(0, 0, s * math.rad(-14)), C_GOLD)
		ctx:Block(limb, "PauldronLower_" .. tag, Vector3.new(4.8, 1.35, 5.0), CFrame.new(ax + s * 0.95, ay + 0.25, 0) * CFrame.Angles(0, 0, s * math.rad(-18)), C_IRON_MID)
		ctx:Block(limb, "PauldronTrim2_" .. tag, Vector3.new(5.0, 0.36, 5.2), CFrame.new(ax + s * 1.08, ay - 0.40, 0) * CFrame.Angles(0, 0, s * math.rad(-18)), C_GOLD_HI)

		-- 3 Jagged Volcanic Horn Spikes + Glowing Lava Flames erupting from each Pauldron!
		local spikeSpecs = {
			{ dx = 0.2, dy = 4.6, dz = 0.0,  w = 1.45, h = 3.8, rz = -22, col = C_OBSIDIAN },
			{ dx = 1.6, dy = 3.8, dz = -0.8, w = 1.15, h = 2.7, rz = -38, col = C_OBSIDIAN },
			{ dx = 1.5, dy = 3.7, dz = 0.9,  w = 1.10, h = 2.6, rz = -36, col = C_OBSIDIAN },
		}
		for idx, sp in ipairs(spikeSpecs) do
			local spCF = CFrame.new(ax + s * sp.dx, ay + sp.dy, sp.dz) * CFrame.Angles(0, 0, s * math.rad(sp.rz))
			ctx:PointedSpike(limb, "PauldronSpike_" .. tag .. "_" .. idx, sp.w, sp.h, sp.w * 0.72, spCF, sp.col)
			-- Glowing lava fire crest nestled at the base of the horns!
			ctx:PointedSpike(limb, "PauldronFire_" .. tag .. "_" .. idx, sp.w * 0.88, sp.h * 0.65, sp.w * 0.68, spCF * CFrame.new(s * -0.25, 0.1, -0.22), idx == 1 and C_FLAME_HI or C_MAGMA, true)
		end

		-- Layered Volcanic Gauntlet + Gold Band + Inset Ruby Diamond + Armored Fist!
		ctx:Block(limb, "GauntletMain_" .. tag, Vector3.new(4.3, 3.6, 4.3), CFrame.new(ax, ay - 1.85, 0), C_OBSIDIAN)
		ctx:Block(limb, "GauntletCuffTop_" .. tag, Vector3.new(4.65, 0.48, 4.65), CFrame.new(ax, ay - 0.15, 0), C_GOLD)
		ctx:Block(limb, "GauntletCuffBot_" .. tag, Vector3.new(4.55, 0.45, 4.55), CFrame.new(ax, ay - 3.55, 0), C_GOLD)
		addDiamondGem(ctx, limb, "GauntletGem_" .. tag, CFrame.new(ax + s * 2.18, ay - 1.85, 0) * CFrame.Angles(0, s * math.rad(90), 0), 1.05, 0.42, C_GOLD_HI, C_MAGMA)
		ctx:Block(limb, "Fist_" .. tag, Vector3.new(3.6, 1.5, 3.6), CFrame.new(ax, ay - 4.35, 0), C_IRON_MID)
		ctx:Block(limb, "FistKnuckle_" .. tag, Vector3.new(3.8, 0.55, 0.55), CFrame.new(ax, ay - 4.4, -1.78), C_GOLD)
	end

	-- ============================================================
	-- 4. RIGHT HAND: MASSIVE FLAMING MOLTEN GREATSWORD (1:1 fireKing.png!)
	-- ============================================================
	local gripCF = CFrame.new(ctx.ArmX, 8.2, -1.6) * CFrame.Angles(math.rad(-62), math.rad(10), math.rad(8))
	-- Wrapped leather grip & diamond ruby pommel
	ctx:Cylinder(rArm, "SwordGrip", 4.6, 0.85, 0.85, gripCF * CFrame.new(0, -1.2, 0) * CFrame.Angles(0, 0, math.rad(90)), C_LEATHER)
	for g = -2, 1 do
		ctx:Cylinder(rArm, "SwordWrap_" .. g, 0.25, 0.96, 0.96, gripCF * CFrame.new(0, g * 0.9 - 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), C_GOLD, false, false)
	end
	addDiamondGem(ctx, rArm, "SwordPommel", gripCF * CFrame.new(0, -3.75, 0) * CFrame.Angles(0, math.rad(90), 0), 1.25, 0.95, C_GOLD_HI, C_MAGMA)

	-- Ornate Volcanic Swept Crossguard + Central Ruby Diamond
	ctx:Block(rArm, "SwordGuardCore", Vector3.new(1.5, 1.45, 5.8), gripCF * CFrame.new(0, 1.25, 0), C_OBSIDIAN)
	ctx:Block(rArm, "SwordGuardGold", Vector3.new(1.68, 0.42, 6.2), gripCF * CFrame.new(0, 1.85, 0), C_GOLD_HI)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(rArm, "SwordGuardWing_" .. s, 1.25, 2.35, 1.15, gripCF * CFrame.new(0, 1.45, s * 2.75) * CFrame.Angles(s * math.rad(58), 0, 0), C_GOLD)
	end
	addDiamondGem(ctx, rArm, "SwordGuardGem", gripCF * CFrame.new(0.82, 1.25, 0) * CFrame.Angles(0, math.rad(-90), 0), 1.05, 0.45, C_GOLD_HI, C_MAGMA)
	addDiamondGem(ctx, rArm, "SwordGuardGemB", gripCF * CFrame.new(-0.82, 1.25, 0) * CFrame.Angles(0, math.rad(90), 0), 1.05, 0.45, C_GOLD_HI, C_MAGMA)

	-- Wide Layered Volcanic-Gold Blade with Blazing Molten Core & Flame Edge!
	ctx:Block(rArm, "SwordBladeSpine", Vector3.new(0.95, 13.8, 2.95), gripCF * CFrame.new(0, 8.8, 0), C_OBSIDIAN)
	ctx:Block(rArm, "SwordBladeGoldEdge", Vector3.new(0.55, 14.2, 3.65), gripCF * CFrame.new(0, 8.95, 0), C_GOLD_HI)
	ctx:Block(rArm, "SwordBladeLavaEdge", Vector3.new(0.32, 14.5, 4.10), gripCF * CFrame.new(0, 9.05, 0), C_MAGMA, true, false)
	ctx:Block(rArm, "SwordBladeCore", Vector3.new(1.12, 12.6, 1.05), gripCF * CFrame.new(0, 8.4, 0), C_FLAME_HI, true, false)
	-- Jagged flame teeth along both sides of the blazing greatsword!
	for k = 1, 5 do
		local by = 3.2 + k * 2.35
		for _, s in ipairs({ -1, 1 }) do
			ctx:PointedSpike(rArm, "SwordFlameTooth_" .. k .. "_" .. s, 0.35, 1.65, 1.2, gripCF * CFrame.new(0, by, s * 1.95) * CFrame.Angles(s * math.rad(34), 0, 0), k % 2 == 0 and C_FLAME_HI or C_MAGMA, true)
		end
	end
	-- Razor-pointed glowing blade tip!
	ctx:PointedSpike(rArm, "SwordTipCore", 0.95, 4.2, 3.5, gripCF * CFrame.new(0, 15.85, 0), C_GOLD_HI)
	ctx:PointedSpike(rArm, "SwordTipFlame", 0.45, 4.8, 4.1, gripCF * CFrame.new(0, 16.05, 0), C_FLAME_HI, true)

	local swordLight = Instance.new("PointLight")
	swordLight.Color = C_MAGMA
	swordLight.Brightness = 1.6
	swordLight.Range = 14
	swordLight.Parent = rArm

	-- ============================================================
	-- 5. LEFT HAND: FLOATING BLAZING FIREBALL (Articulated FloatOrbHub!)
	-- ============================================================
	local fireballHub = createAnimatedHub(ctx, lArm, "FloatOrbHub", "FloatOrbMotor", Vector3.new(-ctx.ArmX, 6.2, -1.8))
	local fbCF = CFrame.new(-ctx.ArmX, 6.2, -1.8)
	ctx:Cylinder(fireballHub, "FireballCore", 2.1, 2.1, 2.1, fbCF, C_FLAME_HI, true, false)
	local fbBall = Instance.new("Part")
	fbBall.Name = "FireballSphere"
	fbBall.Shape = Enum.PartType.Ball
	fbBall.Size = Vector3.new(2.8, 2.8, 2.8)
	fbBall.CFrame = fbCF
	Rig.StylePart(fbBall, C_MAGMA, true, false, ctx.ActiveMV)
	fbBall.Parent = ctx.Model
	ctx:Register(fireballHub, fbBall)

	-- Sculpted flame licks spiraling up from the fireball!
	for f = 1, 5 do
		local ang = (f - 1) * (math.pi * 2 / 5)
		local tongueCF = fbCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0.85, -0.85) * CFrame.Angles(math.rad(-22), 0, 0)
		ctx:PointedSpike(fireballHub, "FireballTongue_" .. f, 1.05, 2.8, 0.85, tongueCF, f % 2 == 1 and C_FLAME_HI or C_MAGMA, true)
	end
	local fbLight = Instance.new("PointLight")
	fbLight.Color = C_FLAME_HI
	fbLight.Brightness = 2.0
	fbLight.Range = 12
	fbLight.Parent = fireballHub

	-- ============================================================
	-- 6. VOLCANIC ARMORED LEGS, KNEE GUARDS & STUDDED WAR-BOOTS!
	-- ============================================================
	for _, legInfo in ipairs({ { limb = rLeg, s = 1, lx = ctx.LegX, tag = "R" }, { limb = lLeg, s = -1, lx = -ctx.LegX, tag = "L" } }) do
		local limb, s, lx, tag = legInfo.limb, legInfo.s, legInfo.lx, legInfo.tag
		-- Thigh & shin volcanic plate with magma cracks
		ctx:Block(limb, "ShinPlate_" .. tag, Vector3.new(4.35, 4.4, 4.45), CFrame.new(lx, 3.6, -0.15), C_OBSIDIAN)
		ctx:Block(limb, "ShinGoldTop_" .. tag, Vector3.new(4.55, 0.42, 4.65), CFrame.new(lx, 5.75, -0.15), C_GOLD)
		ctx:Block(limb, "ShinLava_" .. tag, Vector3.new(0.24, 2.4, 0.24), CFrame.new(lx + s * 0.65, 3.55, -2.42) * CFrame.Angles(0, 0, s * math.rad(-14)), C_MAGMA, true, false)
		-- Angular sculpted Knee Guard
		ctx:Block(limb, "KneeGuard_" .. tag, Vector3.new(2.6, 2.2, 1.25), CFrame.new(lx, 5.85, -2.25) * CFrame.Angles(0, 0, math.rad(45)), C_GOLD)
		ctx:Block(limb, "KneeCore_" .. tag, Vector3.new(1.85, 1.55, 1.38), CFrame.new(lx, 5.85, -2.35) * CFrame.Angles(0, 0, math.rad(45)), C_OBSIDIAN)
		ctx:Block(limb, "KneeGlow_" .. tag, Vector3.new(0.65, 0.65, 1.45), CFrame.new(lx, 5.85, -2.42) * CFrame.Angles(0, 0, math.rad(45)), C_MAGMA, true, false)
		-- Heavy Tiered War-Boot with Gold Toe Rim!
		ctx:Block(limb, "BootBase_" .. tag, Vector3.new(4.65, 1.75, 5.85), CFrame.new(lx, 0.88, -0.75), C_OBSIDIAN)
		ctx:Block(limb, "BootGoldBand_" .. tag, Vector3.new(4.82, 0.36, 5.98), CFrame.new(lx, 1.72, -0.72), C_GOLD)
		ctx:Wedge(limb, "BootToe_" .. tag, Vector3.new(4.45, 1.45, 1.85), CFrame.new(lx, 0.82, -3.55), C_IRON_MID)
		ctx:Block(limb, "BootSole_" .. tag, Vector3.new(4.85, 0.42, 6.45), CFrame.new(lx, 0.21, -0.95), C_DARK)
	end

	-- ============================================================
	-- 7. MOVING BACK ORNAMENTS (ARTICULATED MOTOR6D HUBS — 60 FPS LIVE MOTION!)
	-- ============================================================

	-- 7A. FLOWING CRIMSON-FLAME ROYAL CAPE (Sways gently via CapeMotor!)
	local capeHub = createAnimatedHub(ctx, torso, "CapeHub", "CapeMotor", Vector3.new(0, 15.4, 2.35))
	ctx:Block(capeHub, "CapeUpper", Vector3.new(9.2, 4.4, 0.55), CFrame.new(0, 13.1, 2.95) * CFrame.Angles(math.rad(10), 0, 0), C_CRIMSON)
	ctx:Block(capeHub, "CapeMid", Vector3.new(10.8, 4.8, 0.55), CFrame.new(0, 9.0, 4.00) * CFrame.Angles(math.rad(16), 0, 0), C_CRIMSON)
	ctx:Block(capeHub, "CapeLower", Vector3.new(12.6, 3.8, 0.55), CFrame.new(0, 5.2, 5.30) * CFrame.Angles(math.rad(22), 0, 0), C_CRIM_DARK)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(capeHub, "CapeGoldTrim_" .. s, Vector3.new(0.48, 12.8, 0.68), CFrame.new(s * 5.4, 9.2, 4.10) * CFrame.Angles(math.rad(16), 0, s * math.rad(-9)), C_GOLD)
	end
	-- Blazing jagged flame hem flaring cleanly above podium floor!
	for f = -3, 3 do
		local fx = f * 1.85
		local fh = 2.4 + (math.abs(f) % 2) * 0.95
		ctx:PointedSpike(capeHub, "CapeFlameHem_" .. f, 1.75, fh, 0.52, CFrame.new(fx, 3.35, 6.10) * CFrame.Angles(math.rad(180 + 24), 0, math.rad(f * -5)), math.abs(f) % 2 == 0 and C_MAGMA or C_FLAME_HI, true)
	end

	-- 7B. COUNTER-ROTATING 3D SOLAR RUNIC MAGIC CIRCLE BEHIND HIS BACK!
	local ringCenter = Vector3.new(0, 15.2, 4.65)
	local outerRingHub = createAnimatedHub(ctx, torso, "BackRingOuterHub", "BackRingOuterMotor", ringCenter)
	local innerRingHub = createAnimatedHub(ctx, torso, "BackRingInnerHub", "BackRingInnerMotor", ringCenter)

	-- Outer Sculpted Obsidian-Gold Solar Wheel (16 segments + 8 blazing sun-blade teeth — spins clockwise!)
	local outerR = 8.4
	for i = 1, 16 do
		local ang = (i - 1) * (math.pi * 2 / 16)
		local px = math.cos(ang) * outerR
		local py = math.sin(ang) * outerR
		local segCF = CFrame.new(ringCenter.X + px, ringCenter.Y + py, ringCenter.Z) * CFrame.Angles(0, 0, ang + math.pi * 0.5)
		ctx:Block(outerRingHub, "OuterArc_" .. i, Vector3.new(3.55, 0.72, 0.52), segCF, i % 2 == 0 and C_GOLD or C_OBSIDIAN, false, false)
		ctx:Block(outerRingHub, "OuterGlow_" .. i, Vector3.new(3.45, 0.24, 0.62), segCF, C_MAGMA, true, false)
		if i % 2 == 1 then
			-- Pointed Golden Sun-Ray Spike radiating outward!
			local rayCF = CFrame.new(ringCenter.X + math.cos(ang) * (outerR + 0.35), ringCenter.Y + math.sin(ang) * (outerR + 0.35), ringCenter.Z) * CFrame.Angles(0, 0, ang - math.pi * 0.5)
			ctx:PointedSpike(outerRingHub, "OuterRay_" .. i, 1.35, 2.55, 0.46, rayCF, C_GOLD_HI)
			ctx:PointedSpike(outerRingHub, "OuterRayGlow_" .. i, 0.62, 1.85, 0.58, rayCF, C_FLAME_HI, true)
		end
	end

	-- Inner Neon Runic Ring + 6 Pointed Flame Sigils (spins counter-clockwise!)
	local innerR = 5.4
	for i = 1, 12 do
		local ang = (i - 1) * (math.pi * 2 / 12)
		local px = math.cos(ang) * innerR
		local py = math.sin(ang) * innerR
		local segCF = CFrame.new(ringCenter.X + px, ringCenter.Y + py, ringCenter.Z + 0.35) * CFrame.Angles(0, 0, ang + math.pi * 0.5)
		ctx:Block(innerRingHub, "InnerGlow_" .. i, Vector3.new(2.95, 0.38, 0.36), segCF, C_FLAME_HI, true, false)
		if i % 2 == 0 then
			addDiamondGem(ctx, innerRingHub, "InnerRune_" .. i, CFrame.new(ringCenter.X + px, ringCenter.Y + py, ringCenter.Z + 0.35) * CFrame.Angles(0, 0, ang), 1.05, 0.45, C_GOLD, C_MAGMA)
		end
	end

	-- SWIRLING GOLDEN CIRCULAR AURA RIBBONS + SHIMMERING GOLD SPARKLES AROUND THE BACK MAGIC CIRCLE!
	-- Note: Beam uses Attachment.Axis (+X) as its tangent direction!
	-- At angle `ang`, circle point is (cos(ang), sin(ang)) and CCW tangent is (-sin(ang), cos(ang)) = Z-rotation (ang + 90°)!
	local auraR = outerR + 0.25
	local auraAtts: { Attachment } = {}
	for q = 0, 3 do
		local ang = q * (math.pi * 0.5)
		local att = Instance.new("Attachment")
		att.Name = "GoldAuraAtt_" .. q
		att.CFrame = CFrame.new(math.cos(ang) * auraR, math.sin(ang) * auraR, 0.22) * CFrame.Angles(0, 0, ang + math.pi * 0.5)
		att.Parent = outerRingHub
		table.insert(auraAtts, att)
	end
	local curveK = auraR * 0.552 -- Exact cubic Bezier circle constant along +X tangent!
	for q = 1, 4 do
		local a0 = auraAtts[q]
		local a1 = auraAtts[(q % 4) + 1]
		-- Primary flowing golden energy ribbon hugging the full 360° circle
		local beam = Instance.new("Beam")
		beam.Name = "GoldCircularAura_" .. q
		beam.Attachment0 = a0
		beam.Attachment1 = a1
		beam.CurveSize0 = curveK
		beam.CurveSize1 = -curveK
		beam.Segments = 16
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = 2.6
		beam.Texture = "rbxassetid://446111271"
		beam.TextureMode = Enum.TextureMode.Wrap
		beam.TextureLength = 7
		beam.TextureSpeed = 2.2
		beam.Width0 = 3.6
		beam.Width1 = 3.6
		beam.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 128)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 198, 42)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 146, 24)),
		})
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.20),
			NumberSequenceKeypoint.new(0.5, 0.05),
			NumberSequenceKeypoint.new(1, 0.20),
		})
		beam.Parent = outerRingHub

		-- Inner counter-flowing bright gold-white halo shimmer
		local beam2 = beam:Clone()
		beam2.Name = "GoldCircularHalo_" .. q
		beam2.Width0 = 1.9
		beam2.Width1 = 1.9
		beam2.TextureSpeed = -3.2
		beam2.Brightness = 3.2
		beam2.Color = ColorSequence.new(Color3.fromRGB(255, 250, 188), Color3.fromRGB(255, 214, 72))
		beam2.Parent = outerRingHub

		-- Soft swirling golden dust/sparkle emitter riding each quadrant of the rotating ring!
		local ringSpk = Instance.new("ParticleEmitter")
		ringSpk.Name = "GoldRingAuraSparkles_" .. q
		ringSpk.Texture = "rbxassetid://243660364"
		ringSpk.Color = ColorSequence.new(Color3.fromRGB(255, 246, 152), Color3.fromRGB(255, 178, 34))
		ringSpk.LightEmission = 1
		ringSpk.LightInfluence = 0
		ringSpk.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.4, 0.85),
			NumberSequenceKeypoint.new(1, 0),
		})
		ringSpk.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
		ringSpk.Lifetime = NumberRange.new(0.7, 1.3)
		ringSpk.Rate = 9
		ringSpk.Speed = NumberRange.new(1.2, 3.2)
		ringSpk.SpreadAngle = Vector2.new(45, 45)
		ringSpk.RotSpeed = NumberRange.new(-90, 90)
		ringSpk.Parent = a0
		table.insert(ctx.ParticleEmitters, ringSpk)
	end

	-- Warm golden backlight glow emanating from the center of the rotating ring!
	local ringLight = Instance.new("PointLight")
	ringLight.Color = Color3.fromRGB(255, 212, 68)
	ringLight.Brightness = 2.2
	ringLight.Range = 22
	ringLight.Parent = outerRingHub

	-- 7C. ARTICULATED BLAZING PHOENIX FLAME WINGS (Flap gracefully via LeftWingMotor & RightWingMotor!)
	for _, wInfo in ipairs({
		{ s = -1, hubName = "LeftWingHub",  motorName = "LeftWingMotor",  tag = "L" },
		{ s = 1,  hubName = "RightWingHub", motorName = "RightWingMotor", tag = "R" },
	}) do
		local s = wInfo.s
		local rootPos = Vector3.new(s * 2.8, 14.8, 2.85)
		local wingHub = createAnimatedHub(ctx, torso, wInfo.hubName, wInfo.motorName, rootPos)

		-- Swept Obsidian-Gold Wing Arm Bone
		ctx:Block(wingHub, "WingBone1_" .. wInfo.tag, Vector3.new(6.8, 0.95, 0.72), CFrame.new(rootPos.X + s * 3.1, rootPos.Y + 2.2, rootPos.Z + 1.1) * CFrame.Angles(math.rad(14), s * math.rad(-18), s * math.rad(34)), C_OBSIDIAN)
		ctx:Block(wingHub, "WingBoneGold_" .. wInfo.tag, Vector3.new(7.0, 0.36, 0.84), CFrame.new(rootPos.X + s * 3.1, rootPos.Y + 2.6, rootPos.Z + 1.1) * CFrame.Angles(math.rad(14), s * math.rad(-18), s * math.rad(34)), C_GOLD_HI)

		-- 5 Layered Sculpted Blazing Flame Feathers fanning out majestically!
		local feathers = {
			{ dx = 6.2, dy = 4.8, dz = 2.2, w = 1.65, h = 7.4, rz = -54, col = C_FLAME_HI },
			{ dx = 6.8, dy = 2.6, dz = 2.3, w = 1.55, h = 6.8, rz = -72, col = C_MAGMA },
			{ dx = 6.4, dy = 0.4, dz = 2.2, w = 1.45, h = 6.0, rz = -92, col = C_FLAME_HI },
			{ dx = 5.5, dy = -1.7, dz = 2.0, w = 1.30, h = 5.0, rz = -114, col = C_MAGMA },
			{ dx = 4.2, dy = -3.4, dz = 1.8, w = 1.15, h = 4.0, rz = -134, col = C_CRIMSON },
		}
		for fi, fe in ipairs(feathers) do
			local fCF = CFrame.new(rootPos.X + s * fe.dx, rootPos.Y + fe.dy, rootPos.Z + fe.dz) * CFrame.Angles(math.rad(12), s * math.rad(-20), s * math.rad(fe.rz))
			ctx:PointedSpike(wingHub, "WingFeather_" .. wInfo.tag .. "_" .. fi, fe.w, fe.h, 0.48, fCF, fe.col, fe.col ~= C_CRIMSON)
			-- Gold feather spine rib for rich depth!
			ctx:Block(wingHub, "WingSpine_" .. wInfo.tag .. "_" .. fi, Vector3.new(0.28, fe.h * 0.55, 0.58), fCF * CFrame.new(0, fe.h * 0.28, 0), C_GOLD, false, false)
		end
	end

	-- 7D. ORBITING FLOATING MOLTEN EMBER CRYSTALS (Start at 45° diagonals so face is 100% clear!)
	local orbitHub = createAnimatedHub(ctx, torso, "OrbitHub", "OrbitMotor", Vector3.new(0, 14.5, 0))
	for oi = 1, 4 do
		local ang = (oi - 1) * (math.pi * 0.5) + math.pi * 0.25
		local r = 9.4
		local ox = math.cos(ang) * r
		local oz = math.sin(ang) * r
		local oy = 14.5 + ((oi % 2 == 0) and 2.4 or -1.4)
		local crystalCF = CFrame.new(ox, oy, oz) * CFrame.Angles(0, -ang, 0)
		ctx:PointedSpike(orbitHub, "OrbitCrystalTop_" .. oi, 1.15, 1.85, 1.15, crystalCF, oi % 2 == 1 and C_FLAME_HI or C_MAGMA, true)
		ctx:PointedSpike(orbitHub, "OrbitCrystalBot_" .. oi, 1.15, 1.45, 1.15, crystalCF * CFrame.Angles(math.rad(180), 0, 0), C_GOLD_HI, false)
	end

	-- Heroic Regal Stance (Right arm holds Flaming Greatsword across/ready, Left arm lifted presenting the Fireball!)
	local model = ctx:Finalize({
		RootJoint = CFrame.Angles(0, math.rad(-6), 0),
		Neck = CFrame.Angles(math.rad(2), math.rad(6), 0),
		RightShoulder = CFrame.Angles(math.rad(16), math.rad(10), math.rad(-14)),
		LeftShoulder = CFrame.Angles(math.rad(46), math.rad(-14), math.rad(18)),
		RightHip = CFrame.Angles(math.rad(-4), math.rad(-8), math.rad(-6)),
		LeftHip = CFrame.Angles(math.rad(4), math.rad(8), math.rad(6)),
	}, Vector3.zero, 0, "Swing")

	model:SetAttribute("IsAnimatedLeader", true)
	model:SetAttribute("LeaderStyle", "FireKing")
	return model
end

-- Complete Registry of ALL 25/25 Custom Museum-Grade Animated Leader Builders (Cart 1 through Cart 5!)
local CUSTOM_BUILDERS: { [string]: () -> Model } = {
	-- CART 1: VANGUARD CART
	ldr_iron_cmdr      = buildFireKing,                    -- Fire King (Approved Gold Standard!)
	ldr_guild_treas    = Cart1.BuildFrostEmpress,          -- Frost Empress
	ldr_swift_capt     = Cart1.BuildTempestOverlord,       -- Tempest Overlord
	ldr_bounty_ward    = Cart1.BuildNightshadeEmpress,     -- Nightshade Empress
	ldr_silver_warlord = Cart1.BuildOverlordMalakor,       -- Overlord Malakor (0.5% Chase!)

	-- CART 2: EMERALD CART
	ldr_emerald_champ  = Cart2.BuildPoseidonRex,           -- Poseidon Rex
	ldr_merchant_baron = Cart2.BuildSylvanusRex,           -- Sylvanus Rex
	ldr_gale_marshal   = Cart2.BuildEmpressVespera,        -- Empress Vespera
	ldr_relic_hunter   = Cart2.BuildSolarisImperator,      -- Solaris Imperator (1% Chase!)
	ldr_verdant_sov    = Cart2.BuildCosmosImperator,       -- Cosmos Imperator (0.5% Chase!)

	-- CART 3: ARCANE CART
	ldr_frost_gen      = Cart3.BuildAnubisPharaoh,         -- Anubis Pharaoh
	ldr_royal_chanc    = Cart3.BuildPlagueLordMorbus,      -- Plague Lord Morbus
	ldr_tempest_adm    = Cart3.BuildValkyrieRegina,        -- Valkyrie Regina
	ldr_treasure_arch  = Cart3.BuildLunarEmpressSelene,    -- Lunar Empress Selene (1% Chase!)
	ldr_storm_emp      = Cart3.BuildDracoRexAurelius,      -- Draco Rex Aurelius (0.5% Chase!)

	-- CART 4: ECLIPSE CART
	ldr_inferno_over   = Cart4.BuildTectonicImperatorAtlas,-- Tectonic Imperator Atlas
	ldr_blood_tycoon   = Cart4.BuildBloodLord,             -- Blood Lord
	ldr_valkyrie_prime = Cart4.BuildZephyrRex,             -- Zephyr Rex
	ldr_abyss_coll     = Cart4.BuildAuroraFreya,           -- Aurora Freya (1% Chase!)
	ldr_demon_monarch  = Cart4.BuildTimeKing,              -- Time King (0.5% Chase!)

	-- CART 5: CELESTIAL CART
	ldr_solar_grand    = Cart5.BuildSteamKing,             -- Steam King
	ldr_gold_augustus  = Cart5.BuildNecromancerKing,       -- Necromancer King
	ldr_chrono_seraph  = Cart5.BuildShadowQueen,           -- Shadow Queen
	ldr_astral_oracle  = Cart5.BuildNecromancerQueen,      -- Necromancer Queen (1% Chase!)
	ldr_divine_imp     = Cart5.BuildArchonDemigod,         -- Archon Demigod (0.5% Final Chase!)
}

function LeaderModels.HasCustomModel(leaderId: string): boolean
	return CUSTOM_BUILDERS[leaderId] ~= nil
end

function LeaderModels.BuildLeader(leaderId: string): Model
	local customFn = CUSTOM_BUILDERS[leaderId]
	if customFn then
		return customFn()
	end
	-- Fallback for remaining leaders until each custom sculpt is approved & added
	local def = Leaders.ById[leaderId]
	local fallbackUnitId = if def then def.ModelUnitId else "sunblade_paladin"
	local m = HeroModels.BuildCharacter(fallbackUnitId, Vector3.zero)
	m:SetAttribute("IsAnimatedLeader", true)
	m:SetAttribute("LeaderStyle", "Generic")
	return m
end

return LeaderModels
