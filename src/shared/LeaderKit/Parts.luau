--!strict
-- Shared/LeaderKit/Parts.luau
-- High-craft modular Leader 3D showcase primitives:
--   • True rounded Robloxian Heads (Gorgeous Feminine Queen/Empress + Heroic King/Beard/Skull styles!)
--   • Sculpted Royal Queen Gowns, Layered King Breastplates, Orbs, Medallions & Gems
--   • Articulated Motor6D Moving Back Ornaments:
--       - Counter-Rotating 3D Runic/Snowflake/Crescent/Gear/Cosmic Magic Circles
--       - 360° Swirling Dual-Beam Elemental Auras + Sparkles
--       - Articulated Flapping Wings (Feathered, Crystal, Flame, Shadow, Dragon, Mechanical)
--       - Orbiting Elemental Orbs / Ghosts / Planets / Shards / Clouds + Flowing Capes!

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeroKit = require(Shared:WaitForChild("HeroKit"))
local Rig = HeroKit.Rig

export type RigContext = HeroKit.RigContext

local Parts = {}

Parts.SKIN_YELLOW = Color3.fromRGB(255, 208, 56)
Parts.SKIN_SKULL  = Color3.fromRGB(236, 212, 134)
Parts.SKIN_PALE   = Color3.fromRGB(244, 232, 198)

-- Create an articulated Motor6D sub-hub welded to parentLimb (driven at 60 FPS by LeaderPodiumAnimator!)
function Parts.CreateAnimatedHub(
	ctx: RigContext,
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

-- Faceted 3D diamond gem with metallic bezel
function Parts.AddDiamondGem(
	ctx: RigContext,
	limb: BasePart,
	name: string,
	cf: CFrame,
	size: number,
	depth: number,
	frameCol: Color3,
	gemCol: Color3
)
	ctx:Block(limb, name .. "_Bezel", Vector3.new(size * 1.2, size * 1.2, depth * 0.72), cf * CFrame.Angles(0, 0, math.rad(45)), frameCol, false, false)
	ctx:Block(limb, name .. "_Core", Vector3.new(size * 0.84, size * 0.84, depth), cf * CFrame.new(0, 0, -depth * 0.18) * CFrame.Angles(0, 0, math.rad(45)), gemCol, true, false)
end

-- Sculpted 3D Sun / Emblem Medallion
function Parts.AddSunMedallion(
	ctx: RigContext,
	limb: BasePart,
	name: string,
	cf: CFrame,
	radius: number,
	rimCol: Color3,
	glowCol: Color3,
	coreCol: Color3,
	rayCount: number
)
	ctx:Cylinder(limb, name .. "_Base", 0.45, radius * 2.0, radius * 2.0, cf * CFrame.Angles(0, math.rad(90), 0), rimCol, false, false)
	ctx:Cylinder(limb, name .. "_Orb", 0.65, radius * 1.15, radius * 1.15, cf * CFrame.new(0, 0, -0.14) * CFrame.Angles(0, math.rad(90), 0), glowCol, true, false)
	ctx:Cylinder(limb, name .. "_Hot", 0.72, radius * 0.62, radius * 0.62, cf * CFrame.new(0, 0, -0.18) * CFrame.Angles(0, math.rad(90), 0), coreCol, true, false)
	for i = 1, rayCount do
		local ang = (i - 1) * (math.pi * 2 / rayCount)
		local rayCF = cf * CFrame.Angles(0, 0, ang) * CFrame.new(0, radius * 1.04, 0.05)
		ctx:PointedSpike(limb, name .. "_Ray" .. i, radius * 0.46, radius * 0.66, 0.28, rayCF, rimCol, false)
	end
end

-- Sculpted 3D Skull Medallion (for Necromancer / Malakor / Plague / Shadow leaders!)
function Parts.AddSkullMedallion(
	ctx: RigContext,
	limb: BasePart,
	name: string,
	cf: CFrame,
	scale: number,
	boneCol: Color3,
	eyeGlowCol: Color3
)
	ctx:Cylinder(limb, name .. "_Cranium", 0.7 * scale, 1.75 * scale, 1.65 * scale, cf * CFrame.new(0, 0.22 * scale, 0) * CFrame.Angles(0, math.rad(90), 0), boneCol, false, false)
	ctx:Block(limb, name .. "_Jaw", Vector3.new(1.15 * scale, 0.75 * scale, 0.65 * scale), cf * CFrame.new(0, -0.58 * scale, -0.05 * scale), boneCol, false, false)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(limb, name .. "_EyeBg" .. s, Vector3.new(0.45 * scale, 0.42 * scale, 0.22 * scale), cf * CFrame.new(s * 0.36 * scale, 0.16 * scale, -0.34 * scale), Color3.fromRGB(16, 14, 22), false, false)
		ctx:Block(limb, name .. "_EyeGlow" .. s, Vector3.new(0.28 * scale, 0.26 * scale, 0.26 * scale), cf * CFrame.new(s * 0.36 * scale, 0.16 * scale, -0.38 * scale), eyeGlowCol, true, false)
	end
	ctx:Block(limb, name .. "_Nose", Vector3.new(0.24 * scale, 0.28 * scale, 0.22 * scale), cf * CFrame.new(0, -0.18 * scale, -0.36 * scale), Color3.fromRGB(16, 14, 22), false, false)
end

-- ============================================================
-- REAL ROUNDED ROBLOXIAN HEADS (GORGEOUS QUEENS & HEROIC KINGS!)
-- ============================================================
export type HeadStyleOpts = {
	SkinColor: Color3?,
	Mode: "Queen" | "King" | "BeardKing" | "Skull" | "Jackal" | "Dragon",
	EyeColor: Color3,
	EyeGlow: boolean?,
	LipColor: Color3?,
	HairColor: Color3?,
	HairAccent: Color3?,
	BeardColor: Color3?,
	BrowColor: Color3?,
	HasEarrings: boolean?,
	EarringColor: Color3?,
	HasNecklace: boolean?,
	NecklaceColor: Color3?,
	FaceY: number?,
}

function Parts.AddRobloxianHead(ctx: RigContext, opts: HeadStyleOpts): Part
	local head = ctx.Head
	local hy = opts.FaceY or 18.4
	local skin = opts.SkinColor or Parts.SKIN_YELLOW

	local rHead = Instance.new("Part")
	rHead.Name = "RobloxianHead"
	rHead.Size = Vector3.new(4.5, 4.5, 4.5)
	rHead.CFrame = CFrame.new(0, hy, 0)
	rHead.Color = skin
	rHead.Material = Enum.Material.SmoothPlastic
	rHead.Anchored = true
	rHead.CanCollide = false
	rHead.CanTouch = false
	rHead.Massless = true
	local sm = Instance.new("SpecialMesh")
	sm.MeshType = Enum.MeshType.Head
	sm.Scale = if opts.Mode == "Queen" then Vector3.new(1.10, 1.08, 1.10) else Vector3.new(1.12, 1.08, 1.12)
	sm.Parent = rHead
	rHead.Parent = ctx.Model
	ctx:Register(head, rHead)

	local eyeGlow = if opts.EyeGlow ~= nil then opts.EyeGlow else true
	local zFace = -2.48

	if opts.Mode == "Queen" then
		-- GORGEOUS ROYAL QUEEN / EMPRESS FACE: winged lashes, luminous eyes, arched brows, sweet royal smile, soft blush, flowing hair!
		local lashCol = Color3.fromRGB(18, 16, 26)
		local hairCol = opts.HairColor or Color3.fromRGB(32, 36, 56)
		local lipCol = opts.LipColor or Color3.fromRGB(198, 72, 108)
		for _, s in ipairs({ -1, 1 }) do
			-- Expressive almond eye + bright white sparkle + curved winged eyelash!
			ctx:Block(head, "QEyeFrame_" .. s, Vector3.new(0.92, 0.82, 0.22), CFrame.new(s * 0.90, hy + 0.14, zFace), lashCol, false, false)
			ctx:Block(head, "QEyeIris_" .. s, Vector3.new(0.70, 0.64, 0.26), CFrame.new(s * 0.88, hy + 0.12, zFace - 0.04), opts.EyeColor, eyeGlow, false)
			ctx:Block(head, "QEyeShine_" .. s, Vector3.new(0.24, 0.24, 0.28), CFrame.new(s * 0.76, hy + 0.26, zFace - 0.08), Color3.fromRGB(255, 255, 255), true, false)
			-- Winged upper eyelash flick
			ctx:Block(head, "QLashTop_" .. s, Vector3.new(1.16, 0.20, 0.26), CFrame.new(s * 0.96, hy + 0.56, zFace - 0.05) * CFrame.Angles(0, 0, s * math.rad(12)), lashCol, false, false)
			ctx:PointedSpike(head, "QLashWing_" .. s, 0.26, 0.55, 0.22, CFrame.new(s * 1.48, hy + 0.56, zFace - 0.02) * CFrame.Angles(0, 0, s * math.rad(-58)), lashCol, false)
			-- Graceful arched royal eyebrows
			ctx:Block(head, "QBrow_" .. s, Vector3.new(1.14, 0.19, 0.24), CFrame.new(s * 0.92, hy + 0.92, zFace - 0.04) * CFrame.Angles(0, 0, s * math.rad(-7)), opts.BrowColor or hairCol, false, false)
			-- Subtle rosy cheek blush
			ctx:Block(head, "QBlush_" .. s, Vector3.new(0.55, 0.26, 0.18), CFrame.new(s * 1.38, hy - 0.42, zFace + 0.08), Color3.fromRGB(246, 146, 156), false, false)
		end
		-- Graceful royal lips / smile
		ctx:Block(head, "QLipsMain", Vector3.new(1.18, 0.30, 0.24), CFrame.new(0, hy - 0.88, zFace - 0.04), lipCol, false, false)
		ctx:Block(head, "QLipsCornerL", Vector3.new(0.28, 0.20, 0.22), CFrame.new(-0.62, hy - 0.80, zFace - 0.02) * CFrame.Angles(0, 0, math.rad(-18)), lipCol, false, false)
		ctx:Block(head, "QLipsCornerR", Vector3.new(0.28, 0.20, 0.22), CFrame.new(0.62, hy - 0.80, zFace - 0.02) * CFrame.Angles(0, 0, math.rad(18)), lipCol, false, false)

		-- Lush Flowing Sculpted Hair (Parted bangs framing face + wavy cheek locks + cascading back waves!)
		ctx:Block(head, "HairTopCrown", Vector3.new(5.1, 1.3, 4.9), CFrame.new(0, hy + 2.0, 0.25), hairCol)
		for _, s in ipairs({ -1, 1 }) do
			-- Swept parted bangs framing forehead
			ctx:Block(head, "HairBang_" .. s, Vector3.new(2.55, 1.05, 1.15), CFrame.new(s * 1.28, hy + 1.62, -1.95) * CFrame.Angles(0, s * math.rad(-16), s * math.rad(-18)), hairCol)
			-- Sculpted wavy side locks cascading down cheeks & shoulders!
			ctx:Block(head, "HairSideUpper_" .. s, Vector3.new(1.15, 3.6, 2.35), CFrame.new(s * 2.45, hy + 0.1, -0.35) * CFrame.Angles(0, 0, s * math.rad(-5)), hairCol)
			ctx:Block(head, "HairSideMid_" .. s, Vector3.new(1.25, 3.2, 1.75), CFrame.new(s * 2.72, hy - 2.4, -0.65) * CFrame.Angles(math.rad(-8), 0, s * math.rad(-12)), hairCol)
			ctx:PointedSpike(head, "HairSideTip_" .. s, 1.25, 2.3, 1.35, CFrame.new(s * 2.95, hy - 4.1, -0.95) * CFrame.Angles(math.rad(180 - 10), 0, s * math.rad(-14)), opts.HairAccent or hairCol)
			-- Jeweled Royal Earrings
			if opts.HasEarrings then
				Parts.AddDiamondGem(ctx, head, "Earring_" .. s, CFrame.new(s * 2.32, hy - 1.15, -1.55) * CFrame.Angles(0, s * math.rad(-25), 0), 0.65, 0.35, Color3.fromRGB(246, 206, 78), opts.EarringColor or opts.EyeColor)
			end
		end
		-- Rich layered cascading hair at the back of head
		ctx:Block(head, "HairBackTop", Vector3.new(5.5, 4.8, 1.75), CFrame.new(0, hy - 0.1, 2.05), hairCol)
		ctx:Block(head, "HairBackFlow", Vector3.new(6.1, 4.6, 1.45), CFrame.new(0, hy - 3.6, 2.35) * CFrame.Angles(math.rad(10), 0, 0), hairCol)
		for f = -2, 2 do
			ctx:PointedSpike(head, "HairBackTip_" .. f, 1.45, 2.4, 1.1, CFrame.new(f * 1.18, hy - 5.9, 2.65) * CFrame.Angles(math.rad(180 + 12), 0, 0), opts.HairAccent or hairCol)
		end

	elseif opts.Mode == "Skull" then
		-- DREAD SKULL KING FACE (Overlord Malakor / Necromancer King!)
		local dark = Color3.fromRGB(18, 14, 24)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "SkullSocket_" .. s, Vector3.new(1.22, 0.95, 0.28), CFrame.new(s * 0.92, hy + 0.18, zFace) * CFrame.Angles(0, 0, s * math.rad(-10)), dark, false, false)
			ctx:Block(head, "SkullEyeGlow_" .. s, Vector3.new(0.62, 0.56, 0.32), CFrame.new(s * 0.88, hy + 0.18, zFace - 0.05), opts.EyeColor, true, false)
		end
		-- Triangular skull nose cavity
		ctx:PointedSpike(head, "SkullNose", 0.62, 0.72, 0.28, CFrame.new(0, hy - 0.45, zFace - 0.02), dark, false)
		-- Stitched skeletal teeth grin
		ctx:Block(head, "SkullJawLine", Vector3.new(2.35, 0.24, 0.24), CFrame.new(0, hy - 1.18, zFace - 0.02), dark, false, false)
		for t = -3, 3 do
			ctx:Block(head, "SkullToothGap_" .. t, Vector3.new(0.14, 0.72, 0.26), CFrame.new(t * 0.34, hy - 1.18, zFace - 0.04), dark, false, false)
		end

	elseif opts.Mode == "Jackal" then
		-- ANUBIS PHARAOH SCULPTED BLACK-GOLD JACKAL HEAD!
		rHead.Color = Color3.fromRGB(28, 26, 36)
		-- Elongated sculpted jackal snout with gold nose bridge
		ctx:Block(head, "JackalSnout", Vector3.new(2.2, 1.85, 2.85), CFrame.new(0, hy - 0.55, -2.75), Color3.fromRGB(28, 26, 36))
		ctx:Wedge(head, "JackalSnoutTop", Vector3.new(2.1, 1.0, 2.6), CFrame.new(0, hy + 0.72, -2.65), Color3.fromRGB(36, 34, 48))
		ctx:Block(head, "JackalNoseGold", Vector3.new(0.65, 0.48, 0.48), CFrame.new(0, hy - 0.15, -4.18), Color3.fromRGB(246, 198, 52))
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "JackalEye_" .. s, Vector3.new(0.95, 0.48, 0.28), CFrame.new(s * 0.92, hy + 0.42, -2.42) * CFrame.Angles(0, 0, s * math.rad(-14)), opts.EyeColor, true, false)
			-- Tall regal pointed jackal ears with gold inner lining!
			ctx:PointedSpike(head, "JackalEar_" .. s, 1.35, 5.2, 1.05, CFrame.new(s * 1.45, hy + 2.25, 0.15) * CFrame.Angles(math.rad(-8), 0, s * math.rad(-12)), Color3.fromRGB(28, 26, 36))
			ctx:PointedSpike(head, "JackalEarGold_" .. s, 0.75, 4.2, 0.55, CFrame.new(s * 1.42, hy + 2.35, -0.25) * CFrame.Angles(math.rad(-8), 0, s * math.rad(-12)), Color3.fromRGB(246, 198, 52))
		end

	else
		-- HEROIC KING / BEARD KING FACE!
		local dark = Color3.fromRGB(20, 18, 24)
		local browCol = opts.BrowColor or opts.BeardColor or Color3.fromRGB(110, 68, 24)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(head, "KEyeBg_" .. s, Vector3.new(1.08, 0.72, 0.24), CFrame.new(s * 0.86, hy + 0.18, zFace), dark, false, false)
			ctx:Block(head, "KEyeGlow_" .. s, Vector3.new(0.84, 0.52, 0.28), CFrame.new(s * 0.86, hy + 0.18, zFace - 0.05), opts.EyeColor, eyeGlow, false)
			ctx:Block(head, "KBrow_" .. s, Vector3.new(1.36, 0.34, 0.30), CFrame.new(s * 0.86, hy + 0.72, zFace - 0.06) * CFrame.Angles(0, 0, s * math.rad(-14)), browCol, false, false)
		end
		ctx:Block(head, "KMouthBg", Vector3.new(1.68, 0.62, 0.24), CFrame.new(0, hy - 0.86, zFace), dark, false, false)
		ctx:Block(head, "KMouthTeeth", Vector3.new(1.40, 0.40, 0.26), CFrame.new(0, hy - 0.86, zFace - 0.05), Color3.fromRGB(255, 250, 238), false, false)

		if opts.Mode == "BeardKing" then
			local bCol = opts.BeardColor or Color3.fromRGB(240, 244, 252)
			-- Flowing regal layered beard + mustache + hair mane!
			ctx:Block(head, "Mustache", Vector3.new(3.6, 0.68, 0.72), CFrame.new(0, hy - 0.52, zFace - 0.12), bCol)
			ctx:Block(head, "BeardUpper", Vector3.new(4.1, 2.2, 1.35), CFrame.new(0, hy - 1.95, zFace + 0.25), bCol)
			ctx:Block(head, "BeardMid", Vector3.new(3.4, 2.0, 1.25), CFrame.new(0, hy - 3.65, zFace + 0.18), bCol)
			ctx:PointedSpike(head, "BeardTip", 3.1, 2.2, 1.15, CFrame.new(0, hy - 4.7, zFace + 0.15) * CFrame.Angles(math.rad(180), 0, 0), bCol)
			for _, s in ipairs({ -1, 1 }) do
				ctx:Block(head, "KingMane_" .. s, Vector3.new(1.25, 4.2, 2.4), CFrame.new(s * 2.48, hy - 0.35, 0.15), bCol)
			end
			ctx:Block(head, "KingManeBack", Vector3.new(5.4, 4.6, 1.65), CFrame.new(0, hy - 0.4, 2.05), bCol)
		end
	end

	return rHead
end

-- ============================================================
-- 360° SWIRLING DUAL-BEAM CIRCULAR AURA + SPARKLES (Moves with Rotating Back Ring!)
-- ============================================================
function Parts.AddCircularBeamAura(
	ctx: RigContext,
	ringHub: Part,
	radius: number,
	col1: Color3,
	col2: Color3,
	col3: Color3,
	speed: number?
)
	local auraR = radius + 0.25
	local auraAtts: { Attachment } = {}
	for q = 0, 3 do
		local ang = q * (math.pi * 0.5)
		local att = Instance.new("Attachment")
		att.Name = "RingAuraAtt_" .. q
		att.CFrame = CFrame.new(math.cos(ang) * auraR, math.sin(ang) * auraR, 0.22) * CFrame.Angles(0, 0, ang + math.pi * 0.5)
		att.Parent = ringHub
		table.insert(auraAtts, att)
	end
	local curveK = auraR * 0.552
	local spd = speed or 2.2
	for q = 1, 4 do
		local a0 = auraAtts[q]
		local a1 = auraAtts[(q % 4) + 1]

		local beam = Instance.new("Beam")
		beam.Name = "CircularAura_" .. q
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
		beam.TextureSpeed = spd
		beam.Width0 = 3.5
		beam.Width1 = 3.5
		beam.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, col1),
			ColorSequenceKeypoint.new(0.5, col2),
			ColorSequenceKeypoint.new(1, col3),
		})
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.22),
			NumberSequenceKeypoint.new(0.5, 0.05),
			NumberSequenceKeypoint.new(1, 0.22),
		})
		beam.Parent = ringHub

		local beam2 = beam:Clone()
		beam2.Name = "CircularHalo_" .. q
		beam2.Width0 = 1.8
		beam2.Width1 = 1.8
		beam2.TextureSpeed = -spd * 1.4
		beam2.Brightness = 3.1
		beam2.Color = ColorSequence.new(col1, col2)
		beam2.Parent = ringHub

		local spk = Instance.new("ParticleEmitter")
		spk.Name = "RingAuraSparkles_" .. q
		spk.Texture = "rbxassetid://243660364"
		spk.Color = ColorSequence.new(col1, col2)
		spk.LightEmission = 1
		spk.LightInfluence = 0
		spk.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.4, 0.85),
			NumberSequenceKeypoint.new(1, 0),
		})
		spk.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
		spk.Lifetime = NumberRange.new(0.7, 1.3)
		spk.Rate = 8
		spk.Speed = NumberRange.new(1.2, 3.0)
		spk.SpreadAngle = Vector2.new(45, 45)
		spk.RotSpeed = NumberRange.new(-90, 90)
		spk.Parent = a0
		table.insert(ctx.ParticleEmitters, spk)
	end

	local pl = Instance.new("PointLight")
	pl.Color = col2
	pl.Brightness = 2.0
	pl.Range = 22
	pl.Parent = ringHub
end

-- ============================================================
-- COUNTER-ROTATING 3D MAGIC CIRCLE (Sun / Snowflake / Crescent / Necro / Gear / Cosmic!)
-- ============================================================
export type MagicCircleOpts = {
	Center: Vector3?,
	OuterRadius: number?,
	InnerRadius: number?,
	Style: "Sun" | "Snowflake" | "Crescent" | "Necro" | "Gear" | "Cosmic" | "Leaf",
	FrameCol: Color3,
	TrimCol: Color3,
	GlowCol: Color3,
	CoreCol: Color3,
}

function Parts.AddRotatingMagicCircle(ctx: RigContext, opts: MagicCircleOpts)
	local rc = opts.Center or Vector3.new(0, 15.2, 4.65)
	local outerR = opts.OuterRadius or 8.4
	local innerR = opts.InnerRadius or 5.3

	local outerHub = Parts.CreateAnimatedHub(ctx, ctx.Torso, "BackRingOuterHub", "BackRingOuterMotor", rc)
	local innerHub = Parts.CreateAnimatedHub(ctx, ctx.Torso, "BackRingInnerHub", "BackRingInnerMotor", rc)

	-- Outer sculpted ring (16 segments + style-specific radial motifs)
	local segs = 16
	for i = 1, segs do
		local ang = (i - 1) * (math.pi * 2 / segs)
		local px = math.cos(ang) * outerR
		local py = math.sin(ang) * outerR
		local segCF = CFrame.new(rc.X + px, rc.Y + py, rc.Z) * CFrame.Angles(0, 0, ang + math.pi * 0.5)
		ctx:Block(outerHub, "OuterArc_" .. i, Vector3.new(outerR * 0.42, 0.72, 0.50), segCF, if i % 2 == 0 then opts.TrimCol else opts.FrameCol, false, false)
		ctx:Block(outerHub, "OuterGlow_" .. i, Vector3.new(outerR * 0.41, 0.24, 0.60), segCF, opts.GlowCol, true, false)

		if opts.Style == "Gear" then
			-- Clockwork / Steampunk gear teeth!
			if i % 2 == 1 then
				local toothCF = CFrame.new(rc.X + math.cos(ang) * (outerR + 0.85), rc.Y + math.sin(ang) * (outerR + 0.85), rc.Z) * CFrame.Angles(0, 0, ang - math.pi * 0.5)
				ctx:Block(outerHub, "GearTooth_" .. i, Vector3.new(1.55, 1.65, 0.56), toothCF, opts.TrimCol)
				ctx:Block(outerHub, "GearGlow_" .. i, Vector3.new(0.65, 1.15, 0.66), toothCF, opts.GlowCol, true, false)
			end
		elseif opts.Style == "Snowflake" then
			-- 6-point delicate crystalline snowflake branches!
			if i % 2 == 1 then
				local rayCF = CFrame.new(rc.X + math.cos(ang) * (outerR + 0.35), rc.Y + math.sin(ang) * (outerR + 0.35), rc.Z) * CFrame.Angles(0, 0, ang - math.pi * 0.5)
				ctx:PointedSpike(outerHub, "FlakeTip_" .. i, 1.15, 2.85, 0.42, rayCF, opts.CoreCol, true)
				ctx:PointedSpike(outerHub, "FlakeSideL_" .. i, 0.62, 1.55, 0.38, rayCF * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.rad(42)), opts.GlowCol, true)
				ctx:PointedSpike(outerHub, "FlakeSideR_" .. i, 0.62, 1.55, 0.38, rayCF * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.rad(-42)), opts.GlowCol, true)
			end
		elseif opts.Style == "Crescent" then
			-- Glowing celestial star points & diamond moons around ring!
			if i % 4 == 1 then
				Parts.AddDiamondGem(ctx, outerHub, "MoonStar_" .. i, CFrame.new(rc.X + math.cos(ang) * (outerR + 0.9), rc.Y + math.sin(ang) * (outerR + 0.9), rc.Z), 1.45, 0.48, opts.TrimCol, opts.CoreCol)
			elseif i % 2 == 1 then
				local rayCF = CFrame.new(rc.X + math.cos(ang) * (outerR + 0.25), rc.Y + math.sin(ang) * (outerR + 0.25), rc.Z) * CFrame.Angles(0, 0, ang - math.pi * 0.5)
				ctx:PointedSpike(outerHub, "CresSpike_" .. i, 0.95, 1.95, 0.42, rayCF, opts.GlowCol, true)
			end
		elseif opts.Style == "Necro" then
			-- Jagged gothic bone spikes + glowing rune gems!
			if i % 2 == 1 then
				local rayCF = CFrame.new(rc.X + math.cos(ang) * (outerR + 0.3), rc.Y + math.sin(ang) * (outerR + 0.3), rc.Z) * CFrame.Angles(0, 0, ang - math.pi * 0.5)
				ctx:PointedSpike(outerHub, "NecroSpike_" .. i, 1.25, 2.75, 0.48, rayCF, opts.FrameCol)
				ctx:PointedSpike(outerHub, "NecroGlow_" .. i, 0.55, 2.05, 0.58, rayCF, opts.GlowCol, true)
			end
		elseif opts.Style == "Cosmic" then
			-- Celestial astrolabe rings & glowing star planets!
			if i % 4 == 1 then
				local orb = Instance.new("Part")
				orb.Name = "CosmicStar_" .. i
				orb.Shape = Enum.PartType.Ball
				orb.Size = Vector3.new(1.55, 1.55, 1.55)
				orb.CFrame = CFrame.new(rc.X + math.cos(ang) * (outerR + 0.65), rc.Y + math.sin(ang) * (outerR + 0.65), rc.Z)
				Rig.StylePart(orb, opts.CoreCol, true, false, ctx.ActiveMV)
				orb.Parent = ctx.Model
				ctx:Register(outerHub, orb)
			end
		else
			-- Sun / Leaf royal rays!
			if i % 2 == 1 then
				local rayCF = CFrame.new(rc.X + math.cos(ang) * (outerR + 0.35), rc.Y + math.sin(ang) * (outerR + 0.35), rc.Z) * CFrame.Angles(0, 0, ang - math.pi * 0.5)
				ctx:PointedSpike(outerHub, "SunRay_" .. i, 1.32, 2.55, 0.46, rayCF, opts.TrimCol)
				ctx:PointedSpike(outerHub, "SunRayGlow_" .. i, 0.60, 1.85, 0.58, rayCF, opts.CoreCol, true)
			end
		end
	end

	-- Inner counter-rotating Neon Runic Ring + 6 Faceted Gems!
	for i = 1, 12 do
		local ang = (i - 1) * (math.pi * 2 / 12)
		local px = math.cos(ang) * innerR
		local py = math.sin(ang) * innerR
		local segCF = CFrame.new(rc.X + px, rc.Y + py, rc.Z + 0.35) * CFrame.Angles(0, 0, ang + math.pi * 0.5)
		ctx:Block(innerHub, "InnerGlow_" .. i, Vector3.new(innerR * 0.54, 0.38, 0.34), segCF, opts.CoreCol, true, false)
		if i % 2 == 0 then
			Parts.AddDiamondGem(ctx, innerHub, "InnerRune_" .. i, CFrame.new(rc.X + px, rc.Y + py, rc.Z + 0.35) * CFrame.Angles(0, 0, ang), 1.05, 0.44, opts.TrimCol, opts.GlowCol)
		end
	end

	-- Add 360° swirling dual-Beam circular aura!
	Parts.AddCircularBeamAura(ctx, outerHub, outerR, opts.CoreCol, opts.GlowCol, opts.TrimCol, 2.2)
end

-- ============================================================
-- ARTICULATED FLAPPING BACK WINGS (Feather / Crystal / Flame / Dragon / Mechanical!)
-- ============================================================
function Parts.AddArticulatedWings(
	ctx: RigContext,
	boneCol: Color3,
	trimCol: Color3,
	featherCol1: Color3,
	featherCol2: Color3,
	glowFeathers: boolean,
	scaleMult: number?
)
	local sm = scaleMult or 1.0
	for _, wInfo in ipairs({
		{ s = -1, hubName = "LeftWingHub",  motorName = "LeftWingMotor",  tag = "L" },
		{ s = 1,  hubName = "RightWingHub", motorName = "RightWingMotor", tag = "R" },
	}) do
		local s = wInfo.s
		local rootPos = Vector3.new(s * 2.7, 14.8, 2.85)
		local wingHub = Parts.CreateAnimatedHub(ctx, ctx.Torso, wInfo.hubName, wInfo.motorName, rootPos)

		ctx:Block(wingHub, "WingBone1_" .. wInfo.tag, Vector3.new(6.8 * sm, 0.92, 0.68), CFrame.new(rootPos.X + s * 3.1 * sm, rootPos.Y + 2.2 * sm, rootPos.Z + 1.1) * CFrame.Angles(math.rad(14), s * math.rad(-18), s * math.rad(34)), boneCol)
		ctx:Block(wingHub, "WingBoneTrim_" .. wInfo.tag, Vector3.new(7.0 * sm, 0.36, 0.80), CFrame.new(rootPos.X + s * 3.1 * sm, rootPos.Y + 2.6 * sm, rootPos.Z + 1.1) * CFrame.Angles(math.rad(14), s * math.rad(-18), s * math.rad(34)), trimCol)

		local feathers = {
			{ dx = 6.2, dy = 4.8, dz = 2.2, w = 1.65, h = 7.4, rz = -54, neon = glowFeathers, col = featherCol1 },
			{ dx = 6.8, dy = 2.6, dz = 2.3, w = 1.55, h = 6.8, rz = -72, neon = glowFeathers, col = featherCol2 },
			{ dx = 6.4, dy = 0.4, dz = 2.2, w = 1.45, h = 6.0, rz = -92, neon = glowFeathers, col = featherCol1 },
			{ dx = 5.5, dy = -1.7, dz = 2.0, w = 1.30, h = 5.0, rz = -114, neon = false, col = featherCol2 },
			{ dx = 4.2, dy = -3.4, dz = 1.8, w = 1.15, h = 4.0, rz = -134, neon = false, col = boneCol },
		}
		for fi, fe in ipairs(feathers) do
			local fCF = CFrame.new(rootPos.X + s * fe.dx * sm, rootPos.Y + fe.dy * sm, rootPos.Z + fe.dz) * CFrame.Angles(math.rad(12), s * math.rad(-20), s * math.rad(fe.rz))
			ctx:PointedSpike(wingHub, "WingFeather_" .. wInfo.tag .. "_" .. fi, fe.w * sm, fe.h * sm, 0.46, fCF, fe.col, fe.neon)
			ctx:Block(wingHub, "WingSpine_" .. wInfo.tag .. "_" .. fi, Vector3.new(0.26, fe.h * 0.55 * sm, 0.56), fCF * CFrame.new(0, fe.h * 0.28 * sm, 0), trimCol, false, false)
		end
	end
end

-- ============================================================
-- FLOWING SWAYING ROYAL CAPE (CapeMotor!)
-- ============================================================
function Parts.AddRoyalCape(
	ctx: RigContext,
	capeCol: Color3,
	capeDarkCol: Color3,
	trimCol: Color3,
	hemGlowCol: Color3?,
	tattered: boolean?
)
	local capeHub = Parts.CreateAnimatedHub(ctx, ctx.Torso, "CapeHub", "CapeMotor", Vector3.new(0, 15.4, 2.35))
	ctx:Block(capeHub, "CapeUpper", Vector3.new(9.0, 4.4, 0.52), CFrame.new(0, 13.1, 2.95) * CFrame.Angles(math.rad(10), 0, 0), capeCol)
	ctx:Block(capeHub, "CapeMid", Vector3.new(10.8, 4.8, 0.52), CFrame.new(0, 9.0, 4.00) * CFrame.Angles(math.rad(16), 0, 0), capeCol)
	ctx:Block(capeHub, "CapeLower", Vector3.new(12.4, 3.8, 0.52), CFrame.new(0, 5.2, 5.30) * CFrame.Angles(math.rad(22), 0, 0), capeDarkCol)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(capeHub, "CapeTrim_" .. s, Vector3.new(0.46, 12.8, 0.64), CFrame.new(s * 5.35, 9.2, 4.10) * CFrame.Angles(math.rad(16), 0, s * math.rad(-9)), trimCol)
	end
	if hemGlowCol or tattered then
		for f = -3, 3 do
			local fx = f * 1.85
			local fh = 2.2 + (math.abs(f) % 2) * 1.05
			ctx:PointedSpike(
				capeHub,
				"CapeHem_" .. f,
				1.68,
				fh,
				0.50,
				CFrame.new(fx, 3.35, 6.10) * CFrame.Angles(math.rad(180 + 24), 0, math.rad(f * -5)),
				hemGlowCol or capeDarkCol,
				hemGlowCol ~= nil
			)
		end
	end
end

-- ============================================================
-- ORBITING ELEMENTAL CRYSTALS / GHOSTS / CLOUDS / PLANETS (OrbitMotor!)
-- ============================================================
function Parts.AddOrbitingCrystals(
	ctx: RigContext,
	col1: Color3,
	col2: Color3,
	trimCol: Color3,
	radius: number?,
	mode: ("Crystal" | "Ghost" | "Planet" | "Cloud")?
)
	local orbitHub = Parts.CreateAnimatedHub(ctx, ctx.Torso, "OrbitHub", "OrbitMotor", Vector3.new(0, 14.8, 0))
	local r = radius or 9.6
	local m = mode or "Crystal"
	for oi = 1, 4 do
		local ang = (oi - 1) * (math.pi * 0.5) + math.pi * 0.25 -- Diagonal start so face stays 100% clear!
		local ox = math.cos(ang) * r
		local oz = math.sin(ang) * r
		local oy = 14.8 + ((oi % 2 == 0) and 2.5 or -1.2)
		local oCF = CFrame.new(ox, oy, oz) * CFrame.Angles(0, -ang, 0)

		if m == "Ghost" then
			-- Cute glowing floating spectral soul wisp (Overlord Malakor / Necromancer!)
			local headBall = Instance.new("Part")
			headBall.Name = "SoulOrb_" .. oi
			headBall.Shape = Enum.PartType.Ball
			headBall.Size = Vector3.new(1.75, 2.05, 1.75)
			headBall.CFrame = oCF
			Rig.StylePart(headBall, col1, true, false, ctx.ActiveMV)
			headBall.Transparency = 0.15
			headBall.Parent = ctx.Model
			ctx:Register(orbitHub, headBall)
			ctx:PointedSpike(orbitHub, "SoulTail_" .. oi, 1.35, 2.1, 1.35, oCF * CFrame.new(0, -0.8, 0) * CFrame.Angles(math.rad(180), 0, 0), col2, true)
		elseif m == "Planet" then
			local orb = Instance.new("Part")
			orb.Name = "OrbitPlanet_" .. oi
			orb.Shape = Enum.PartType.Ball
			orb.Size = Vector3.new(1.85, 1.85, 1.85)
			orb.CFrame = oCF
			Rig.StylePart(orb, oi % 2 == 1 and col1 or col2, true, false, ctx.ActiveMV)
			orb.Parent = ctx.Model
			ctx:Register(orbitHub, orb)
			ctx:Cylinder(orbitHub, "PlanetRing_" .. oi, 0.18, 3.1, 3.1, oCF * CFrame.Angles(math.rad(25), 0, math.rad(72)), trimCol, true, false)
		elseif m == "Cloud" then
			-- Puffy storm cloud + glowing lightning bolt!
			for cIdx, cOff in ipairs({ Vector3.new(-0.8, 0, 0), Vector3.new(0, 0.45, 0), Vector3.new(0.85, 0, 0) }) do
				local puff = Instance.new("Part")
				puff.Name = "StormCloud_" .. oi .. "_" .. cIdx
				puff.Shape = Enum.PartType.Ball
				puff.Size = Vector3.new(1.65, 1.25, 1.45)
				puff.CFrame = oCF * CFrame.new(cOff)
				Rig.StylePart(puff, trimCol, false, false, ctx.ActiveMV)
				puff.Parent = ctx.Model
				ctx:Register(orbitHub, puff)
			end
			ctx:PointedSpike(orbitHub, "CloudBolt_" .. oi, 0.62, 1.85, 0.35, oCF * CFrame.new(0, -0.8, 0) * CFrame.Angles(math.rad(180), 0, math.rad(14)), col1, true)
		else
			ctx:PointedSpike(orbitHub, "OrbitCryTop_" .. oi, 1.12, 1.85, 1.12, oCF, oi % 2 == 1 and col1 or col2, true)
			ctx:PointedSpike(orbitHub, "OrbitCryBot_" .. oi, 1.12, 1.42, 1.12, oCF * CFrame.Angles(math.rad(180), 0, 0), trimCol, false)
		end
	end
end

-- ============================================================
-- ELEGANT QUEEN / EMPRESS SCULPTED GOWN, BODICE & JEWELED TIARA!
-- ============================================================
function Parts.AddQueenBody(
	ctx: RigContext,
	dressMain: Color3,
	dressLight: Color3,
	dressDark: Color3,
	trimCol: Color3,
	gemCol: Color3,
	skinCol: Color3
)
	local torso = ctx.Torso
	local ty = 12.0

	-- Delicate royal neckline & jeweled necklace on skin collar!
	ctx:Block(torso, "QueenNeckSkin", Vector3.new(4.4, 1.65, 3.8), CFrame.new(0, ty + 3.15, -0.25), skinCol)
	ctx:Block(torso, "QueenNecklaceBand", Vector3.new(3.8, 0.32, 0.36), CFrame.new(0, ty + 3.05, -2.18), trimCol, false, false)
	Parts.AddDiamondGem(ctx, torso, "QueenNecklaceGem", CFrame.new(0, ty + 2.75, -2.26), 0.72, 0.35, trimCol, gemCol)

	-- Sculpted regal corset bodice with V-trim & luminous center brooch
	ctx:Block(torso, "QueenBodiceUpper", Vector3.new(6.8, 3.3, 4.4), CFrame.new(0, ty + 1.05, -0.20), dressMain)
	ctx:Block(torso, "QueenBodiceCenter", Vector3.new(4.6, 3.1, 0.85), CFrame.new(0, ty + 0.95, -2.25), dressLight)
	ctx:Block(torso, "QueenBodiceWaist", Vector3.new(5.6, 2.2, 4.1), CFrame.new(0, ty - 1.45, -0.15), dressMain)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "QueenVTrim_" .. s, Vector3.new(3.4, 0.32, 0.42), CFrame.new(s * 1.45, ty + 2.35, -2.42) * CFrame.Angles(0, 0, s * math.rad(22)), trimCol)
		ctx:Block(torso, "QueenCorsetLine_" .. s, Vector3.new(0.28, 3.8, 0.35), CFrame.new(s * 1.75, ty - 0.3, -2.38) * CFrame.Angles(0, 0, s * math.rad(-8)), trimCol)
	end
	Parts.AddDiamondGem(ctx, torso, "QueenChestGem", CFrame.new(0, ty + 1.65, -2.65), 1.05, 0.44, trimCol, gemCol)

	-- Ornate Jeweled Royal Belt
	ctx:Block(torso, "QueenBelt", Vector3.new(6.6, 1.05, 4.55), CFrame.new(0, ty - 2.95, -0.12), dressDark)
	ctx:Block(torso, "QueenBeltTrimT", Vector3.new(6.8, 0.26, 4.70), CFrame.new(0, ty - 2.42, -0.12), trimCol)
	ctx:Block(torso, "QueenBeltTrimB", Vector3.new(6.8, 0.26, 4.70), CFrame.new(0, ty - 3.48, -0.12), trimCol)
	Parts.AddDiamondGem(ctx, torso, "QueenBeltGem", CFrame.new(0, ty - 2.95, -2.55), 1.15, 0.48, trimCol, gemCol)

	-- Graceful Flared Multi-Layered Royal Ballgown Skirt + Center Brocade Tabard!
	-- Center patterned royal front panel
	ctx:Block(torso, "GownTabard", Vector3.new(3.4, 6.2, 0.50), CFrame.new(0, ty - 6.55, -2.55) * CFrame.Angles(math.rad(-10), 0, 0), dressLight, false, false)
	ctx:Block(torso, "GownTabardTrimL", Vector3.new(0.32, 6.2, 0.56), CFrame.new(-1.68, ty - 6.55, -2.55) * CFrame.Angles(math.rad(-10), 0, 0), trimCol, false, false)
	ctx:Block(torso, "GownTabardTrimR", Vector3.new(0.32, 6.2, 0.56), CFrame.new(1.68, ty - 6.55, -2.55) * CFrame.Angles(math.rad(-10), 0, 0), trimCol, false, false)
	ctx:PointedSpike(torso, "GownTabardTip", 3.35, 1.85, 0.52, CFrame.new(0, ty - 9.65, -3.12) * CFrame.Angles(math.rad(180 - 10), 0, 0), trimCol, false)
	Parts.AddDiamondGem(ctx, torso, "GownTabardEmblem", CFrame.new(0, ty - 6.8, -2.86) * CFrame.Angles(math.rad(-10), 0, 0), 1.25, 0.36, trimCol, gemCol)

	-- Side Flared Royal Skirt Panels & Jeweled Hip Tassets
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "GownHipTasset_" .. s, Vector3.new(2.9, 2.35, 4.4), CFrame.new(s * 3.15, ty - 4.55, -0.15) * CFrame.Angles(0, 0, s * math.rad(-16)), dressLight, false, false)
		ctx:Block(torso, "GownHipTrim_" .. s, Vector3.new(3.05, 0.32, 4.55), CFrame.new(s * 3.35, ty - 5.65, -0.15) * CFrame.Angles(0, 0, s * math.rad(-16)), trimCol, false, false)
		ctx:Block(torso, "GownFlank_" .. s, Vector3.new(3.3, 5.4, 4.8), CFrame.new(s * 3.65, ty - 7.35, 0.15) * CFrame.Angles(0, 0, s * math.rad(-18)), dressMain, false, false)
		ctx:Block(torso, "GownFlankTrim_" .. s, Vector3.new(3.48, 0.38, 4.95), CFrame.new(s * 4.25, ty - 9.85, 0.15) * CFrame.Angles(0, 0, s * math.rad(-18)), trimCol, false, false)
	end
	ctx:Block(torso, "GownBackSkirt", Vector3.new(7.4, 6.8, 1.85), CFrame.new(0, ty - 6.85, 2.05) * CFrame.Angles(math.rad(14), 0, 0), dressDark, false, false)
	ctx:Block(torso, "GownBackTrim", Vector3.new(8.2, 0.42, 1.95), CFrame.new(0, ty - 9.95, 2.85) * CFrame.Angles(math.rad(14), 0, 0), trimCol, false, false)
end

-- Ornate Multi-Spire Royal Crown / Tiara (for Queens & Kings!)
function Parts.AddRoyalCrown(
	ctx: RigContext,
	crownY: number,
	bandCol: Color3,
	spireCol: Color3,
	gemCol: Color3,
	glowSpires: boolean?,
	tallQueenTiara: boolean?
)
	local head = ctx.Head
	ctx:Cylinder(head, "CrownRingBase", 1.05, 5.2, 5.2, CFrame.new(0, crownY, 0.05) * CFrame.Angles(0, 0, math.rad(90)), bandCol)
	ctx:Cylinder(head, "CrownRingTrim", 0.34, 5.55, 5.55, CFrame.new(0, crownY - 0.42, 0.05) * CFrame.Angles(0, 0, math.rad(90)), spireCol)
	Parts.AddDiamondGem(ctx, head, "CrownCenterGem", CFrame.new(0, crownY, -2.68), 0.95, 0.42, bandCol, gemCol)

	local angles = { 0, 36, -36, 76, -76, 125, -125 }
	for idx, deg in ipairs(angles) do
		local rad = math.rad(deg)
		local isCenter = (deg == 0)
		local isMid = (math.abs(deg) == 36)
		local hBoost = if tallQueenTiara then 1.22 else 1.0
		local sH = (if isCenter then 3.25 elseif isMid then 2.45 else 1.75) * hBoost
		local sW = if isCenter then 1.28 else 0.96
		local sx = math.sin(rad) * 2.45
		local sz = -math.cos(rad) * 2.45 + 0.05
		local spCF = CFrame.new(sx, crownY + 0.45, sz) * CFrame.Angles(0, -rad, 0) * CFrame.Angles(math.rad(-10), 0, 0)
		ctx:PointedSpike(head, "CrownSpire_" .. idx, sW, sH, 0.48, spCF, spireCol, glowSpires == true)
		if isCenter or isMid then
			Parts.AddDiamondGem(ctx, head, "CrownSpireGem_" .. idx, spCF * CFrame.new(0, sH * 0.40, -0.22), isCenter and 0.65 or 0.46, 0.32, bandCol, gemCol)
		end
	end
end

-- ============================================================
-- SHARED HEROIC KING ARMOR BASE (Layered Breastplate + Belt + Boots + Gauntlets!)
-- ============================================================
function Parts.AddKingArmor(
	ctx: RigContext,
	mainCol: Color3,
	midCol: Color3,
	darkCol: Color3,
	trimCol: Color3,
	glowCol: Color3,
	tabardCol: Color3,
	emblemMode: ("Sun" | "Skull" | "Gem")?
)
	local torso = ctx.Torso
	local rLeg, lLeg = ctx.RightLeg, ctx.LeftLeg
	local ty = 12.0

	-- High gorget collar
	ctx:Block(torso, "CollarBase", Vector3.new(6.8, 1.2, 4.9), CFrame.new(0, ty + 3.7, 0.1), mainCol)
	ctx:Block(torso, "CollarTrim", Vector3.new(7.1, 0.36, 5.1), CFrame.new(0, ty + 4.15, 0.1), trimCol)

	-- Multi-tiered beveled chestplate + glowing accent veins
	ctx:Block(torso, "ChestUpper", Vector3.new(8.6, 3.8, 5.15), CFrame.new(0, ty + 1.55, -0.25), mainCol)
	ctx:Block(torso, "ChestCenterV", Vector3.new(6.8, 3.2, 1.0), CFrame.new(0, ty + 1.45, -2.65), midCol)
	ctx:Block(torso, "ChestTopTrim", Vector3.new(8.8, 0.42, 5.4), CFrame.new(0, ty + 3.35, -0.28), trimCol)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "ChestVTrim_" .. s, Vector3.new(4.3, 0.42, 0.45), CFrame.new(s * 1.85, ty - 0.12, -2.95) * CFrame.Angles(0, 0, s * math.rad(20)), trimCol)
		ctx:Block(torso, "AbVTrim_" .. s, Vector3.new(3.6, 0.36, 0.42), CFrame.new(s * 1.55, ty - 1.35, -2.85) * CFrame.Angles(0, 0, s * math.rad(16)), trimCol)
		ctx:Block(torso, "ChestVein_" .. s, Vector3.new(2.2, 0.22, 0.22), CFrame.new(s * 2.15, ty + 1.55, -3.15) * CFrame.Angles(0, 0, s * math.rad(24)), glowCol, true, false)
	end
	ctx:Block(torso, "AbPlate1", Vector3.new(7.6, 1.55, 4.9), CFrame.new(0, ty - 0.78, -0.20), mainCol)
	ctx:Block(torso, "AbPlate2", Vector3.new(7.2, 1.35, 4.7), CFrame.new(0, ty - 2.05, -0.15), mainCol)

	local em = emblemMode or "Gem"
	if em == "Sun" then
		Parts.AddSunMedallion(ctx, torso, "ChestSun", CFrame.new(0, ty + 1.45, -3.22), 1.05, trimCol, glowCol, Color3.fromRGB(255, 250, 210), 8)
	elseif em == "Skull" then
		Parts.AddSkullMedallion(ctx, torso, "ChestSkull", CFrame.new(0, ty + 1.45, -3.28), 1.05, Color3.fromRGB(228, 216, 186), glowCol)
		for _, s in ipairs({ -1, 1 }) do
			Parts.AddSkullMedallion(ctx, torso, "ClaspSkull_" .. s, CFrame.new(s * 3.85, ty + 2.65, -2.75), 0.72, Color3.fromRGB(228, 216, 186), glowCol)
		end
	else
		Parts.AddDiamondGem(ctx, torso, "ChestEmblem", CFrame.new(0, ty + 1.45, -3.22), 1.45, 0.52, trimCol, glowCol)
		for _, s in ipairs({ -1, 1 }) do
			Parts.AddDiamondGem(ctx, torso, "ClaspGem_" .. s, CFrame.new(s * 3.85, ty + 2.65, -2.75), 0.92, 0.42, trimCol, glowCol)
		end
	end

	-- Royal Belt, Buckle, Tabard & Layered Hip Tassets
	ctx:Block(torso, "BeltMain", Vector3.new(8.8, 1.35, 5.25), CFrame.new(0, ty - 3.35, -0.10), darkCol)
	ctx:Block(torso, "BeltTrimT", Vector3.new(9.0, 0.28, 5.40), CFrame.new(0, ty - 2.68, -0.10), trimCol)
	ctx:Block(torso, "BeltTrimB", Vector3.new(9.0, 0.28, 5.40), CFrame.new(0, ty - 4.02, -0.10), trimCol)
	ctx:Block(torso, "BuckleFrame", Vector3.new(2.25, 1.95, 0.65), CFrame.new(0, ty - 3.35, -2.85), trimCol)
	if em == "Skull" then
		Parts.AddSkullMedallion(ctx, torso, "BeltSkull", CFrame.new(0, ty - 3.35, -3.26), 0.88, Color3.fromRGB(228, 216, 186), glowCol)
	else
		Parts.AddDiamondGem(ctx, torso, "BeltGem", CFrame.new(0, ty - 3.35, -3.22), 1.05, 0.42, trimCol, glowCol)
	end

	ctx:Block(torso, "TabardBody", Vector3.new(3.0, 4.4, 0.42), CFrame.new(0, ty - 5.95, -2.45) * CFrame.Angles(math.rad(-7), 0, 0), tabardCol, false, false)
	ctx:Block(torso, "TabardTrimL", Vector3.new(0.32, 4.4, 0.48), CFrame.new(-1.45, ty - 5.95, -2.45) * CFrame.Angles(math.rad(-7), 0, 0), trimCol, false, false)
	ctx:Block(torso, "TabardTrimR", Vector3.new(0.32, 4.4, 0.48), CFrame.new(1.45, ty - 5.95, -2.45) * CFrame.Angles(math.rad(-7), 0, 0), trimCol, false, false)
	ctx:PointedSpike(torso, "TabardTip", 2.9, 1.65, 0.44, CFrame.new(0, ty - 8.15, -2.72) * CFrame.Angles(math.rad(180 - 7), 0, 0), glowCol, true)

	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(torso, "TassetTop_" .. s, Vector3.new(2.8, 1.85, 4.6), CFrame.new(s * 3.55, ty - 4.75, -0.15) * CFrame.Angles(0, 0, s * math.rad(-12)), mainCol, false, false)
		ctx:Block(torso, "TassetTopTrim_" .. s, Vector3.new(2.95, 0.30, 4.75), CFrame.new(s * 3.68, ty - 5.60, -0.15) * CFrame.Angles(0, 0, s * math.rad(-12)), trimCol, false, false)
		ctx:Block(torso, "TassetBot_" .. s, Vector3.new(2.6, 1.75, 4.3), CFrame.new(s * 3.95, ty - 6.35, -0.15) * CFrame.Angles(0, 0, s * math.rad(-16)), midCol, false, false)
		ctx:Block(torso, "TassetBotTrim_" .. s, Vector3.new(2.75, 0.30, 4.45), CFrame.new(s * 4.15, ty - 7.15, -0.15) * CFrame.Angles(0, 0, s * math.rad(-16)), trimCol, false, false)
	end

	-- Armored Greaves, Angular Knee Guards & Studded War-Boots!
	for _, legInfo in ipairs({ { limb = rLeg, s = 1, lx = ctx.LegX, tag = "R" }, { limb = lLeg, s = -1, lx = -ctx.LegX, tag = "L" } }) do
		local limb, s, lx, tag = legInfo.limb, legInfo.s, legInfo.lx, legInfo.tag
		ctx:Block(limb, "ShinPlate_" .. tag, Vector3.new(4.35, 4.4, 4.45), CFrame.new(lx, 3.6, -0.15), mainCol)
		ctx:Block(limb, "ShinTopTrim_" .. tag, Vector3.new(4.55, 0.42, 4.65), CFrame.new(lx, 5.75, -0.15), trimCol)
		ctx:Block(limb, "ShinGlow_" .. tag, Vector3.new(0.24, 2.4, 0.24), CFrame.new(lx + s * 0.65, 3.55, -2.42) * CFrame.Angles(0, 0, s * math.rad(-14)), glowCol, true, false)
		ctx:Block(limb, "KneeGuard_" .. tag, Vector3.new(2.6, 2.2, 1.25), CFrame.new(lx, 5.85, -2.25) * CFrame.Angles(0, 0, math.rad(45)), trimCol)
		ctx:Block(limb, "KneeCore_" .. tag, Vector3.new(1.85, 1.55, 1.38), CFrame.new(lx, 5.85, -2.35) * CFrame.Angles(0, 0, math.rad(45)), mainCol)
		ctx:Block(limb, "KneeGlow_" .. tag, Vector3.new(0.65, 0.65, 1.45), CFrame.new(lx, 5.85, -2.42) * CFrame.Angles(0, 0, math.rad(45)), glowCol, true, false)
		ctx:Block(limb, "BootBase_" .. tag, Vector3.new(4.65, 1.75, 5.85), CFrame.new(lx, 0.88, -0.75), mainCol)
		ctx:Block(limb, "BootTrim_" .. tag, Vector3.new(4.82, 0.36, 5.98), CFrame.new(lx, 1.72, -0.72), trimCol)
		ctx:Wedge(limb, "BootToe_" .. tag, Vector3.new(4.45, 1.45, 1.85), CFrame.new(lx, 0.82, -3.55), midCol)
		ctx:Block(limb, "BootSole_" .. tag, Vector3.new(4.85, 0.42, 6.45), CFrame.new(lx, 0.21, -0.95), darkCol)
	end
end

-- Shared Royal Queen Boots (sleek heeled/armored princess boots!)
function Parts.AddQueenBoots(ctx: RigContext, bootMain: Color3, bootLight: Color3, trimCol: Color3, darkCol: Color3)
	for _, legInfo in ipairs({ { limb = ctx.RightLeg, lx = ctx.LegX, tag = "R" }, { limb = ctx.LeftLeg, lx = -ctx.LegX, tag = "L" } }) do
		local limb, lx, tag = legInfo.limb, legInfo.lx, legInfo.tag
		ctx:Block(limb, "QShin_" .. tag, Vector3.new(3.7, 4.2, 3.8), CFrame.new(lx, 3.5, -0.15), bootMain)
		ctx:Block(limb, "QShinTrim_" .. tag, Vector3.new(3.9, 0.36, 4.0), CFrame.new(lx, 5.4, -0.15), trimCol)
		ctx:Block(limb, "BootBase_" .. tag, Vector3.new(3.9, 1.65, 5.1), CFrame.new(lx, 0.85, -0.65), bootLight)
		ctx:Wedge(limb, "BootToe_" .. tag, Vector3.new(3.75, 1.35, 1.65), CFrame.new(lx, 0.78, -3.15), bootLight)
		ctx:Block(limb, "BootSole_" .. tag, Vector3.new(4.1, 0.40, 5.65), CFrame.new(lx, 0.20, -0.82), darkCol)
	end
end

-- Shared King/Queen Pauldrons & Gauntlets
function Parts.AddArmArmor(
	ctx: RigContext,
	mainCol: Color3,
	midCol: Color3,
	trimCol: Color3,
	glowCol: Color3,
	handCol: Color3,
	pauldronStyle: "Spiked" | "Crystal" | "Cloud" | "Winged" | "Royal"
)
	for _, sideInfo in ipairs({ { limb = ctx.RightArm, s = 1, ax = ctx.ArmX, tag = "R" }, { limb = ctx.LeftArm, s = -1, ax = -ctx.ArmX, tag = "L" } }) do
		local limb, s, ax, tag = sideInfo.limb, sideInfo.s, sideInfo.ax, sideInfo.tag
		local ay = 12.0
		local pCF = CFrame.new(ax + s * 0.45, ay + 2.85, 0) * CFrame.Angles(0, 0, s * math.rad(-14))
		ctx:Cylinder(limb, "PauldronDome_" .. tag, 4.5, 4.8, 4.8, pCF * CFrame.Angles(0, math.rad(90), 0), mainCol)
		ctx:Block(limb, "PauldronMid_" .. tag, Vector3.new(4.8, 2.4, 5.0), CFrame.new(ax + s * 0.55, ay + 2.25, 0) * CFrame.Angles(0, 0, s * math.rad(-14)), mainCol)
		ctx:Block(limb, "PauldronTrim_" .. tag, Vector3.new(5.15, 0.44, 5.35), CFrame.new(ax + s * 0.85, ay + 1.0, 0) * CFrame.Angles(0, 0, s * math.rad(-14)), trimCol)

		if pauldronStyle == "Crystal" then
			-- Jagged glowing ice/crystal spikes rising gracefully from Queen shoulders!
			local specs = {
				{ dx = 0.2, dy = 4.4, dz = 0.0,  w = 1.35, h = 4.2, rz = -22, col = glowCol, neon = true },
				{ dx = 1.5, dy = 3.8, dz = -0.8, w = 1.15, h = 3.2, rz = -38, col = midCol,  neon = false },
				{ dx = 1.4, dy = 3.6, dz = 0.9,  w = 1.05, h = 2.9, rz = -35, col = glowCol, neon = true },
			}
			for i, sp in ipairs(specs) do
				ctx:PointedSpike(limb, "CryPauld_" .. tag .. "_" .. i, sp.w, sp.h, sp.w * 0.72, CFrame.new(ax + s * sp.dx, ay + sp.dy, sp.dz) * CFrame.Angles(0, 0, s * math.rad(sp.rz)), sp.col, sp.neon)
			end
		elseif pauldronStyle == "Winged" then
			-- Elegant sculpted feathered/winged shoulder flares (Nightshade / Valkyrie / Shadow Queen!)
			for i = 1, 3 do
				local fCF = CFrame.new(ax + s * (0.4 + i * 0.75), ay + (4.5 - i * 0.65), 0.2) * CFrame.Angles(0, 0, s * math.rad(-18 - i * 16))
				ctx:PointedSpike(limb, "WingPauld_" .. tag .. "_" .. i, 1.15, 3.6 - i * 0.4, 0.55, fCF, i == 1 and trimCol or midCol)
			end
		elseif pauldronStyle == "Cloud" then
			-- Sculpted storm clouds crowning each pauldron (Tempest Overlord / Zephyr Rex!)
			for ci, coff in ipairs({ Vector3.new(0, 4.2, 0), Vector3.new(s * 1.1, 3.8, -0.7), Vector3.new(s * 1.1, 3.8, 0.7) }) do
				local puff = Instance.new("Part")
				puff.Name = "PauldCloud_" .. tag .. "_" .. ci
				puff.Shape = Enum.PartType.Ball
				puff.Size = Vector3.new(2.2, 1.75, 2.1)
				puff.CFrame = CFrame.new(ax + coff.X, ay + coff.Y, coff.Z)
				Rig.StylePart(puff, midCol, false, false, ctx.ActiveMV)
				puff.Parent = ctx.Model
				ctx:Register(limb, puff)
			end
		elseif pauldronStyle == "Spiked" then
			local specs = {
				{ dx = 0.2, dy = 4.6, dz = 0.0,  w = 1.4, h = 3.8, rz = -22 },
				{ dx = 1.6, dy = 3.8, dz = -0.8, w = 1.1, h = 2.7, rz = -38 },
				{ dx = 1.5, dy = 3.7, dz = 0.9,  w = 1.1, h = 2.6, rz = -36 },
			}
			for i, sp in ipairs(specs) do
				ctx:PointedSpike(limb, "SpkPauld_" .. tag .. "_" .. i, sp.w, sp.h, sp.w * 0.72, CFrame.new(ax + s * sp.dx, ay + sp.dy, sp.dz) * CFrame.Angles(0, 0, s * math.rad(sp.rz)), trimCol)
			end
		else
			-- Royal sleek layered pauldron with glowing gem crest
			Parts.AddDiamondGem(ctx, limb, "PauldGem_" .. tag, CFrame.new(ax + s * 2.45, ay + 2.3, 0) * CFrame.Angles(0, s * math.rad(90), 0), 1.15, 0.45, trimCol, glowCol)
		end

		-- Gauntlets / Bracers + Hands
		ctx:Block(limb, "Gauntlet_" .. tag, Vector3.new(3.9, 3.4, 3.9), CFrame.new(ax, ay - 1.8, 0), mainCol)
		ctx:Block(limb, "GauntCuffT_" .. tag, Vector3.new(4.2, 0.42, 4.2), CFrame.new(ax, ay - 0.15, 0), trimCol)
		ctx:Block(limb, "GauntCuffB_" .. tag, Vector3.new(4.1, 0.40, 4.1), CFrame.new(ax, ay - 3.4, 0), trimCol)
		Parts.AddDiamondGem(ctx, limb, "GauntGem_" .. tag, CFrame.new(ax + s * 2.02, ay - 1.8, 0) * CFrame.Angles(0, s * math.rad(90), 0), 0.92, 0.38, trimCol, glowCol)
		ctx:Block(limb, "Hand_" .. tag, Vector3.new(3.2, 1.45, 3.2), CFrame.new(ax, ay - 4.25, 0), handCol)
	end
end

-- ============================================================
-- ORNATE LEADER WEAPONS (Staff, Greatsword, Scythe, Trident, Warhammer, Spear!)
-- ============================================================
function Parts.AddMagicStaff(
	ctx: RigContext,
	limb: BasePart,
	gripCF: CFrame,
	shaftCol: Color3,
	trimCol: Color3,
	glowCol: Color3,
	coreCol: Color3,
	headStyle: "IceCrystal" | "CrescentMoon" | "SolarSun" | "SkullOrb" | "NatureGem" | "StarWand"
)
	-- Tall ornate fluted staff shaft + bottom gem finial
	ctx:Cylinder(limb, "StaffShaft", 19.5, 0.82, 0.82, gripCF * CFrame.new(0, 4.5, 0) * CFrame.Angles(0, 0, math.rad(90)), shaftCol)
	for _, gy in ipairs({ -4.8, -1.2, 1.8, 12.2, 13.8 }) do
		ctx:Cylinder(limb, "StaffRing_" .. gy, 0.45, 1.18, 1.18, gripCF * CFrame.new(0, gy, 0) * CFrame.Angles(0, 0, math.rad(90)), trimCol)
	end
	ctx:PointedSpike(limb, "StaffPommel", 1.15, 2.2, 1.15, gripCF * CFrame.new(0, -5.2, 0) * CFrame.Angles(math.rad(180), 0, 0), glowCol, true)

	local topCF = gripCF * CFrame.new(0, 15.8, 0)
	if headStyle == "IceCrystal" then
		-- Frost Empress crystalline pronged crown holding huge glowing ice gem + floating top diamond!
		for _, s in ipairs({ -1, 1 }) do
			ctx:Block(limb, "IceProngL_" .. s, Vector3.new(0.55, 3.6, 0.85), topCF * CFrame.new(0, 0.4, s * 1.95) * CFrame.Angles(s * math.rad(24), 0, 0), trimCol)
			ctx:PointedSpike(limb, "IceProngTip_" .. s, 0.72, 2.6, 0.72, topCF * CFrame.new(0, 2.1, s * 2.55) * CFrame.Angles(s * math.rad(-14), 0, 0), coreCol, true)
		end
		local orb = Instance.new("Part")
		orb.Name = "StaffIceGem"
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(3.1, 3.1, 3.1)
		orb.CFrame = topCF * CFrame.new(0, 1.15, 0)
		Rig.StylePart(orb, glowCol, true, false, ctx.ActiveMV)
		orb.Parent = ctx.Model
		ctx:Register(limb, orb)
		ctx:PointedSpike(limb, "StaffFloatTop", 1.45, 2.8, 1.45, topCF * CFrame.new(0, 4.35, 0), coreCol, true)
		ctx:PointedSpike(limb, "StaffFloatBot", 1.45, 1.8, 1.45, topCF * CFrame.new(0, 4.35, 0) * CFrame.Angles(math.rad(180), 0, 0), glowCol, true)

	elseif headStyle == "CrescentMoon" then
		-- Nightshade / Lunar Empress / Shadow Queen sculpted Crescent Moon cradling an inner glowing moon + stars!
		for i = 0, 8 do
			local ang = math.rad(-125 + i * 31)
			local r = 2.85
			local mCF = topCF * CFrame.new(0, 1.4 + math.sin(ang) * r, math.cos(ang) * r) * CFrame.Angles(ang, 0, 0)
			ctx:Block(limb, "MoonArc_" .. i, Vector3.new(0.75, 1.35, 1.15), mCF, shaftCol)
			ctx:Block(limb, "MoonArcGlow_" .. i, Vector3.new(0.86, 1.25, 0.35), mCF * CFrame.new(0, 0, -0.45), glowCol, true, false)
		end
		local orb = Instance.new("Part")
		orb.Name = "InnerMoonOrb"
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(2.2, 2.2, 2.2)
		orb.CFrame = topCF * CFrame.new(0, 1.55, -0.35)
		Rig.StylePart(orb, coreCol, true, false, ctx.ActiveMV)
		orb.Parent = ctx.Model
		ctx:Register(limb, orb)
		Parts.AddDiamondGem(ctx, limb, "MoonNeckGem", topCF * CFrame.new(0.55, -1.25, 0) * CFrame.Angles(0, math.rad(-90), 0), 1.15, 0.55, trimCol, glowCol)

	elseif headStyle == "SkullOrb" then
		-- Necromancer / Plague staff with sculpted glowing skull & twin curved horns!
		Parts.AddSkullMedallion(ctx, limb, "StaffSkull", topCF * CFrame.new(0, 0.85, 0) * CFrame.Angles(0, math.rad(90), 0), 1.75, Color3.fromRGB(228, 218, 192), coreCol)
		for _, s in ipairs({ -1, 1 }) do
			ctx:PointedSpike(limb, "StaffHorn_" .. s, 0.95, 3.8, 0.95, topCF * CFrame.new(0, 1.8, s * 1.9) * CFrame.Angles(s * math.rad(34), 0, 0), shaftCol)
			ctx:PointedSpike(limb, "StaffFlame_" .. s, 0.65, 2.6, 0.65, topCF * CFrame.new(0, 2.5, s * 1.2) * CFrame.Angles(s * math.rad(16), 0, 0), glowCol, true)
		end

	else
		-- SolarSun / NatureGem / StarWand glowing celestial orb + radiant ring!
		local orb = Instance.new("Part")
		orb.Name = "StaffOrb"
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(3.0, 3.0, 3.0)
		orb.CFrame = topCF * CFrame.new(0, 1.2, 0)
		Rig.StylePart(orb, coreCol, true, false, ctx.ActiveMV)
		orb.Parent = ctx.Model
		ctx:Register(limb, orb)
		for r = 1, 6 do
			local ang = (r - 1) * (math.pi * 2 / 6)
			ctx:PointedSpike(limb, "StaffRay_" .. r, 0.85, 2.25, 0.45, topCF * CFrame.new(0, 1.2, 0) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 2.0, 0), trimCol, r % 2 == 0)
		end
	end

	local sl = Instance.new("PointLight")
	sl.Color = glowCol
	sl.Brightness = 1.8
	sl.Range = 14
	sl.Parent = limb
end

function Parts.AddGreatsword(
	ctx: RigContext,
	limb: BasePart,
	gripCF: CFrame,
	bladeMain: Color3,
	trimCol: Color3,
	glowCol: Color3,
	coreCol: Color3
)
	ctx:Cylinder(limb, "SwGrip", 4.6, 0.85, 0.85, gripCF * CFrame.new(0, -1.2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(82, 46, 26))
	Parts.AddDiamondGem(ctx, limb, "SwPommel", gripCF * CFrame.new(0, -3.7, 0) * CFrame.Angles(0, math.rad(90), 0), 1.25, 0.92, trimCol, glowCol)
	ctx:Block(limb, "SwGuard", Vector3.new(1.45, 1.45, 5.8), gripCF * CFrame.new(0, 1.25, 0), bladeMain)
	ctx:Block(limb, "SwGuardTrim", Vector3.new(1.65, 0.42, 6.2), gripCF * CFrame.new(0, 1.85, 0), trimCol)
	for _, s in ipairs({ -1, 1 }) do
		ctx:PointedSpike(limb, "SwGuardWing_" .. s, 1.2, 2.35, 1.1, gripCF * CFrame.new(0, 1.45, s * 2.75) * CFrame.Angles(s * math.rad(56), 0, 0), trimCol)
	end
	Parts.AddDiamondGem(ctx, limb, "SwGuardGem", gripCF * CFrame.new(0.82, 1.25, 0) * CFrame.Angles(0, math.rad(-90), 0), 1.05, 0.45, trimCol, coreCol)

	ctx:Block(limb, "SwSpine", Vector3.new(0.92, 13.6, 2.95), gripCF * CFrame.new(0, 8.7, 0), bladeMain)
	ctx:Block(limb, "SwEdge", Vector3.new(0.54, 14.0, 3.65), gripCF * CFrame.new(0, 8.85, 0), trimCol)
	ctx:Block(limb, "SwGlowEdge", Vector3.new(0.32, 14.3, 4.05), gripCF * CFrame.new(0, 8.95, 0), glowCol, true, false)
	ctx:Block(limb, "SwCore", Vector3.new(1.10, 12.4, 1.05), gripCF * CFrame.new(0, 8.3, 0), coreCol, true, false)
	ctx:PointedSpike(limb, "SwTipMain", 0.92, 4.2, 3.5, gripCF * CFrame.new(0, 15.7, 0), trimCol)
	ctx:PointedSpike(limb, "SwTipGlow", 0.45, 4.8, 4.1, gripCF * CFrame.new(0, 15.9, 0), coreCol, true)

	local sl = Instance.new("PointLight")
	sl.Color = glowCol
	sl.Brightness = 1.6
	sl.Range = 14
	sl.Parent = limb
end

function Parts.AddDeathScythe(
	ctx: RigContext,
	limb: BasePart,
	gripCF: CFrame,
	shaftCol: Color3,
	bladeCol: Color3,
	trimCol: Color3,
	glowCol: Color3,
	coreCol: Color3
)
	ctx:Cylinder(limb, "ScytheShaft", 21.5, 0.85, 0.85, gripCF * CFrame.new(0, 5.2, 0) * CFrame.Angles(0, 0, math.rad(90)), shaftCol)
	ctx:PointedSpike(limb, "ScytheSpikeBot", 1.2, 2.2, 1.2, gripCF * CFrame.new(0, -5.8, 0) * CFrame.Angles(math.rad(180), 0, 0), trimCol)
	for _, gy in ipairs({ -4.5, 11.8, 13.4 }) do
		ctx:Cylinder(limb, "ScytheCollar_" .. gy, 0.65, 1.35, 1.35, gripCF * CFrame.new(0, gy, 0) * CFrame.Angles(0, 0, math.rad(90)), trimCol)
	end

	local headCF = gripCF * CFrame.new(0, 15.6, 0)
	-- Glowing Skull centerpiece on the Scythe Head (exact Overlord Malakor!)
	Parts.AddSkullMedallion(ctx, limb, "ScytheSkull", headCF * CFrame.new(0.85, 0.2, 0) * CFrame.Angles(0, math.rad(-90), 0), 1.65, Color3.fromRGB(224, 236, 224), coreCol)
	-- Sweeping Curved Crescent Reaper Blade + Neon Ethereal Flame Edge!
	local bladeSegs = {
		{ dy = 1.6, dz = 1.8,  len = 3.8, h = 2.6, rx = -14 },
		{ dy = 2.6, dz = 5.2,  len = 4.2, h = 2.2, rx = -28 },
		{ dy = 2.2, dz = 8.6,  len = 4.0, h = 1.7, rx = -46 },
	}
	for i, bs in ipairs(bladeSegs) do
		local bCF = headCF * CFrame.new(0, bs.dy, bs.dz) * CFrame.Angles(math.rad(bs.rx), 0, 0)
		ctx:Block(limb, "ScytheBlade_" .. i, Vector3.new(0.68, bs.h, bs.len), bCF, bladeCol)
		ctx:Block(limb, "ScytheBladeTrim_" .. i, Vector3.new(0.82, 0.42, bs.len + 0.1), bCF * CFrame.new(0, bs.h * 0.48, 0), trimCol)
		ctx:Block(limb, "ScytheBladeEdge_" .. i, Vector3.new(0.36, 0.58, bs.len + 0.25), bCF * CFrame.new(0, -bs.h * 0.52, 0), i % 2 == 0 and coreCol or glowCol, true, false)
	end
	-- Razor scythe curved tip
	ctx:PointedSpike(limb, "ScytheTip", 0.55, 4.4, 1.55, headCF * CFrame.new(0, 0.5, 11.4) * CFrame.Angles(math.rad(132), 0, 0), coreCol, true)
	-- Back counterweight crescent hook
	ctx:PointedSpike(limb, "ScytheBackHook", 0.65, 3.6, 1.65, headCF * CFrame.new(0, 0.4, -2.4) * CFrame.Angles(math.rad(-68), 0, 0), bladeCol)

	local sl = Instance.new("PointLight")
	sl.Color = coreCol
	sl.Brightness = 2.0
	sl.Range = 16
	sl.Parent = limb
end

function Parts.AddTrident(ctx: RigContext, limb: BasePart, gripCF: CFrame, shaftCol: Color3, trimCol: Color3, glowCol: Color3)
	ctx:Cylinder(limb, "TridShaft", 21.0, 0.85, 0.85, gripCF * CFrame.new(0, 5.2, 0) * CFrame.Angles(0, 0, math.rad(90)), shaftCol)
	local topCF = gripCF * CFrame.new(0, 15.6, 0)
	ctx:Block(limb, "TridBar", Vector3.new(0.95, 1.15, 5.8), topCF, trimCol)
	ctx:PointedSpike(limb, "TridCenter", 1.05, 5.6, 1.15, topCF * CFrame.new(0, 0.6, 0), glowCol, true)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(limb, "TridSideArm_" .. s, Vector3.new(0.75, 2.8, 0.85), topCF * CFrame.new(0, 1.4, s * 2.55) * CFrame.Angles(s * math.rad(-14), 0, 0), trimCol)
		ctx:PointedSpike(limb, "TridSideTip_" .. s, 0.85, 3.6, 0.95, topCF * CFrame.new(0, 2.7, s * 2.85), glowCol, true)
	end
	local sl = Instance.new("PointLight")
	sl.Color = glowCol
	sl.Brightness = 1.8
	sl.Range = 15
	sl.Parent = limb
end

function Parts.AddWarhammer(ctx: RigContext, limb: BasePart, gripCF: CFrame, shaftCol: Color3, headCol: Color3, trimCol: Color3, glowCol: Color3)
	ctx:Cylinder(limb, "HamShaft", 18.5, 0.95, 0.95, gripCF * CFrame.new(0, 4.5, 0) * CFrame.Angles(0, 0, math.rad(90)), shaftCol)
	local topCF = gripCF * CFrame.new(0, 13.8, 0)
	ctx:Block(limb, "HamHead", Vector3.new(3.8, 4.4, 7.6), topCF, headCol)
	ctx:Block(limb, "HamBandC", Vector3.new(4.1, 4.7, 1.6), topCF, trimCol)
	for _, s in ipairs({ -1, 1 }) do
		ctx:Block(limb, "HamFace_" .. s, Vector3.new(4.15, 4.75, 0.85), topCF * CFrame.new(0, 0, s * 3.75), trimCol)
		ctx:Block(limb, "HamGlow_" .. s, Vector3.new(2.2, 2.4, 0.35), topCF * CFrame.new(0, 0, s * 4.18), glowCol, true, false)
	end
	ctx:PointedSpike(limb, "HamTopSpike", 1.8, 2.8, 1.8, topCF * CFrame.new(0, 2.2, 0), trimCol)
	local sl = Instance.new("PointLight")
	sl.Color = glowCol
	sl.Brightness = 1.8
	sl.Range = 15
	sl.Parent = limb
end

-- Floating Hand Elemental Orb (Fireball, Shadow Mist, Necro Flame, Ice Orb, Star Orb!)
function Parts.AddHandOrb(ctx: RigContext, limb: BasePart, pos: Vector3, coreCol: Color3, flameCol: Color3)
	local orbHub = Parts.CreateAnimatedHub(ctx, limb, "FloatOrbHub", "FloatOrbMotor", pos)
	local fbCF = CFrame.new(pos)
	local ball = Instance.new("Part")
	ball.Name = "HandOrbSphere"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(2.6, 2.6, 2.6)
	ball.CFrame = fbCF
	Rig.StylePart(ball, flameCol, true, false, ctx.ActiveMV)
	ball.Parent = ctx.Model
	ctx:Register(orbHub, ball)
	for f = 1, 5 do
		local ang = (f - 1) * (math.pi * 2 / 5)
		local tCF = fbCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0.75, -0.78) * CFrame.Angles(math.rad(-22), 0, 0)
		ctx:PointedSpike(orbHub, "OrbFlame_" .. f, 0.95, 2.5, 0.80, tCF, f % 2 == 1 and coreCol or flameCol, true)
	end
	local pl = Instance.new("PointLight")
	pl.Color = coreCol
	pl.Brightness = 1.8
	pl.Range = 12
	pl.Parent = orbHub
end

return Parts
