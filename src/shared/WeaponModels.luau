--!strict

-- Gold-Standard 4x -> ScaleTo(0.25) Classic Old-Stud 3D Weapon Model Engine!
-- Built with the exact same high-craft modular technique as HeroKit & LeaderModels:
--  * Built at 4x scale (Grip at origin, weapon pointing +Y, cutting edge facing -Z) then mdl:ScaleTo(0.25)
--  * Crisp 0.25-stud Classic Old Roblox Stud PBR MaterialVariant (HeroStud025 / HeroStudMetal025) on all main surfaces
--  * Rich multi-layered geometry (WedgePart, CornerWedge, Cylinder, Ball, runes, dragon skulls, wings, gears, hourglasses, chains)
--  * Swirling Elemental Aura VFX (ParticleEmitters + Glowing Blade Trail + PointLight) tailored to each weapon!
--  * Zero-lag runtime equipping via pre-baked ReplicatedStorage.WeaponTemplates (fallback BuildFresh + cache)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(script.Parent:WaitForChild("Constants"))
local HeroKit = require(script.Parent:WaitForChild("HeroKit"))

local WeaponModels = {}

local STUD_MV = HeroKit.Rig.MV_025X

-- Reusable soft glow texture for weapon aura embers & wisps
local GLOW_TEX = "rbxassetid://243660364"
local SPARK_TEX = "rbxassetid://241650934"

-- =========================================================================
-- 4x BUILDER PRIMITIVES (Scaled to 0.25x on Finalize!)
-- =========================================================================
local function applyStudSurface(p: BasePart, mat: Enum.Material)
	if mat == Enum.Material.Neon or mat == Enum.Material.Glass then
		p.Material = mat
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.MaterialVariant = ""
	else
		-- HeroStuds_025x MaterialVariant is bound to Enum.Material.Plastic -> crisp Classic Old Roblox Studs on all 6 faces!
		p.Material = Enum.Material.Plastic
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Inlet
		p.MaterialVariant = STUD_MV
	end
end

local function part(
	mdl: Model,
	name: string,
	size: Vector3,
	cf: CFrame,
	col: Color3,
	mat: Enum.Material?,
	shape: Enum.PartType?,
	transp: number?
): Part
	local p = Instance.new("Part")
	p.Name = name
	if shape then p.Shape = shape end
	p.Size = size
	p.CFrame = cf
	p.Color = col
	if transp then p.Transparency = transp end
	applyStudSurface(p, mat or Enum.Material.Plastic)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.Parent = mdl
	return p
end

local function wedge(
	mdl: Model,
	name: string,
	size: Vector3,
	cf: CFrame,
	col: Color3,
	mat: Enum.Material?
): WedgePart
	local p = Instance.new("WedgePart")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = col
	applyStudSurface(p, mat or Enum.Material.Plastic)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.Parent = mdl
	return p
end

local function cylY(mdl: Model, name: string, len: number, diam: number, cf: CFrame, col: Color3, mat: Enum.Material?): Part
	return part(mdl, name, Vector3.new(len, diam, diam), cf * CFrame.Angles(0, 0, math.rad(90)), col, mat, Enum.PartType.Cylinder)
end

local function cylX(mdl: Model, name: string, len: number, diam: number, cf: CFrame, col: Color3, mat: Enum.Material?): Part
	return part(mdl, name, Vector3.new(len, diam, diam), cf, col, mat, Enum.PartType.Cylinder)
end

local function cylZ(mdl: Model, name: string, len: number, diam: number, cf: CFrame, col: Color3, mat: Enum.Material?): Part
	return part(mdl, name, Vector3.new(len, diam, diam), cf * CFrame.Angles(0, math.rad(90), 0), col, mat, Enum.PartType.Cylinder)
end

local function ball(mdl: Model, name: string, diam: number, cf: CFrame, col: Color3, mat: Enum.Material?, transp: number?): Part
	return part(mdl, name, Vector3.new(diam, diam, diam), cf, col, mat, Enum.PartType.Ball, transp)
end

-- Symmetry helper along Z (front/back edge of blade, since blade edges face -Z and +Z and flat faces face +/-X!)
local function mirZ(mdl: Model, fn: (sign: number, tag: string) -> ())
	fn(-1, "F")
	fn(1, "B")
end

-- Symmetry helper along X (left/right faces of blade/hammer!)
local function mirX(mdl: Model, fn: (sign: number, tag: string) -> ())
	fn(-1, "L")
	fn(1, "R")
end

-- Rivet / stud boss helper on both +/-X faces
local function addFaceRivets(mdl: Model, prefix: string, xOff: number, yPos: number, zPos: number, diam: number, col: Color3, mat: Enum.Material?)
	mirX(mdl, function(sx, tx)
		ball(mdl, prefix .. tx, diam, CFrame.new(sx * xOff, yPos, zPos), col, mat or Enum.Material.Metal)
	end)
end

-- Leather-wrapped grip with diagonal straps & studs (4x scale)
local function addWrappedGrip(mdl: Model, yBot: number, yTop: number, diam: number, baseCol: Color3, wrapCol: Color3, bandCount: number, rivetCol: Color3?)
	local h = yTop - yBot
	local mid = (yBot + yTop) * 0.5
	cylY(mdl, "GripCore", h, diam, CFrame.new(0, mid, 0), baseCol, Enum.Material.Plastic)
	for i = 1, bandCount do
		local t = (i - 0.5) / bandCount
		local y = yBot + t * h
		local tilt = if i % 2 == 0 then math.rad(14) else math.rad(-14)
		cylY(mdl, "Wrap_" .. i, (h / bandCount) * 0.42, diam * 1.14, CFrame.new(0, y, 0) * CFrame.Angles(tilt, 0, 0), wrapCol, Enum.Material.Plastic)
		if rivetCol then
			addFaceRivets(mdl, "GripRiv_" .. i, diam * 0.56, y, 0, diam * 0.24, rivetCol)
		end
	end
end

-- Faceted diamond jewel on both +/-X faces
local function addFaceGem(mdl: Model, prefix: string, xOff: number, yPos: number, zPos: number, sz: number, frameCol: Color3, gemCol: Color3)
	mirX(mdl, function(sx, tx)
		part(mdl, prefix .. "Bezel_" .. tx, Vector3.new(sz * 0.38, sz * 1.18, sz * 1.18), CFrame.new(sx * xOff, yPos, zPos) * CFrame.Angles(math.rad(45), 0, 0), frameCol, Enum.Material.Metal)
		part(mdl, prefix .. "Gem_" .. tx, Vector3.new(sz * 0.48, sz * 0.82, sz * 0.82), CFrame.new(sx * (xOff + 0.14), yPos, zPos) * CFrame.Angles(math.rad(45), 0, 0), gemCol, Enum.Material.Neon)
	end)
end

-- Sculpted multi-feather wing extending along +/-Z from origin (yBase, zBase)
local function addWing(mdl: Model, prefix: string, zDir: number, yBase: number, zBase: number, scale: number, featherCol: Color3, trimCol: Color3, tipGlowCol: Color3?, featherCount: number)
	-- Wing spar / shoulder bone
	part(mdl, prefix .. "Spar", Vector3.new(0.42 * scale, 0.72 * scale, 2.2 * scale),
		CFrame.new(0, yBase + 0.85 * scale, zBase + zDir * 1.15 * scale) * CFrame.Angles(zDir * math.rad(-26), 0, 0),
		trimCol, Enum.Material.Metal)
	for i = 1, featherCount do
		local frac = (i - 1) / math.max(1, featherCount - 1)
		local fLen = (3.4 - frac * 1.55) * scale
		local fThick = (0.28 + (1 - frac) * 0.12) * scale
		local fW = (0.78 - frac * 0.16) * scale
		local pitch = zDir * math.rad(-48 + frac * 54)
		local fy = yBase + (1.55 - frac * 1.95) * scale
		local fz = zBase + zDir * (1.55 + (1 - frac) * 1.25 + math.sin(frac * math.pi) * 0.55) * scale
		local useCol = if tipGlowCol and i == 1 then tipGlowCol else featherCol
		local useMat = if tipGlowCol and i == 1 then Enum.Material.Neon else Enum.Material.Plastic
		part(mdl, prefix .. "F_" .. i, Vector3.new(fThick, fW, fLen),
			CFrame.new(0, fy, fz) * CFrame.Angles(pitch, 0, 0), useCol, useMat)
		wedge(mdl, prefix .. "FTip_" .. i, Vector3.new(fThick * 0.92, fW * 0.88, fLen * 0.42),
			CFrame.new(0, fy, fz) * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, 0, zDir * (fLen * 0.68)) * (if zDir < 0 then CFrame.Angles(0, math.rad(180), 0) else CFrame.identity),
			trimCol, Enum.Material.Metal)
	end
end

-- Sculpted 3D Neon Norse/Arcane Rune Glyph embedded on both +/-X faces of a blade or hammer
local function addRuneGlyph(mdl: Model, prefix: string, xOff: number, yPos: number, zPos: number, sz: number, kind: number, glowCol: Color3)
	mirX(mdl, function(sx, tx)
		local base = CFrame.new(sx * xOff, yPos, zPos)
		local thick = 0.18
		if kind % 4 == 0 then
			-- Diamond rune <>
			part(mdl, prefix .. "R_" .. tx, Vector3.new(thick, sz * 0.82, sz * 0.82), base * CFrame.Angles(math.rad(45), 0, 0), glowCol, Enum.Material.Neon)
		elseif kind % 4 == 1 then
			-- Cross / Star rune +
			part(mdl, prefix .. "RV_" .. tx, Vector3.new(thick, sz * 1.15, sz * 0.24), base, glowCol, Enum.Material.Neon)
			part(mdl, prefix .. "RH_" .. tx, Vector3.new(thick, sz * 0.24, sz * 0.92), base, glowCol, Enum.Material.Neon)
		elseif kind % 4 == 2 then
			-- Hourglass / Dagaz rune X
			part(mdl, prefix .. "RA_" .. tx, Vector3.new(thick, sz * 1.15, sz * 0.22), base * CFrame.Angles(math.rad(36), 0, 0), glowCol, Enum.Material.Neon)
			part(mdl, prefix .. "RB_" .. tx, Vector3.new(thick, sz * 1.15, sz * 0.22), base * CFrame.Angles(math.rad(-36), 0, 0), glowCol, Enum.Material.Neon)
		else
			-- Trident / Algiz rune E
			part(mdl, prefix .. "RS_" .. tx, Vector3.new(thick, sz * 1.15, sz * 0.22), base, glowCol, Enum.Material.Neon)
			part(mdl, prefix .. "R1_" .. tx, Vector3.new(thick, sz * 0.55, sz * 0.20), base * CFrame.new(0, sz * 0.25, -sz * 0.24) * CFrame.Angles(math.rad(-32), 0, 0), glowCol, Enum.Material.Neon)
			part(mdl, prefix .. "R2_" .. tx, Vector3.new(thick, sz * 0.55, sz * 0.20), base * CFrame.new(0, sz * 0.25, sz * 0.24) * CFrame.Angles(math.rad(32), 0, 0), glowCol, Enum.Material.Neon)
		end
	end)
end

-- Razor-sharp diamond blade/spear point (^): tall faces meet at Z=0, sloping outward to -Z and +Z!
local function addBladeTip(mdl: Model, prefix: string, thickX: number, heightY: number, halfWidthZ: number, baseY: number, col: Color3, mat: Enum.Material?)
	local midY = baseY + heightY * 0.5
	-- -Z side: WedgePart's tall face is +Z (at Z=0), sloping down toward -Z -> CFrame.identity!
	wedge(mdl, prefix .. "_F", Vector3.new(thickX, heightY, halfWidthZ), CFrame.new(0, midY, -halfWidthZ * 0.5), col, mat)
	-- +Z side: rotate 180 deg Y so tall face is -Z (at Z=0), sloping down toward +Z!
	wedge(mdl, prefix .. "_B", Vector3.new(thickX, heightY, halfWidthZ), CFrame.new(0, midY, halfWidthZ * 0.5) * CFrame.Angles(0, math.rad(180), 0), col, mat)
end

-- Razor-sharp 4-sided tapered pyramid spike pointing strictly along dirUnit from basePos!
local function addSharpSpike(mdl: Model, prefix: string, basePos: Vector3, dirUnit: Vector3, length: number, baseW: number, col: Color3, mat: Enum.Material?)
	local u = dirUnit.Unit
	local upRef = if math.abs(u.Y) > 0.92 then Vector3.new(1, 0, 0) else Vector3.new(0, 1, 0)
	local right = u:Cross(upRef).Unit
	local fwd = right:Cross(u).Unit
	-- Local +Y points along u (spike tip!), local X = right, local Z = fwd
	local basis = CFrame.fromMatrix(basePos, right, u, fwd)
	local hw = baseW * 0.5
	-- Two mirrored wedges forming a sharp pyramid along local +Y!
	wedge(mdl, prefix .. "A", Vector3.new(baseW, length, hw), basis * CFrame.new(0, length * 0.5, -hw * 0.5), col, mat)
	wedge(mdl, prefix .. "B", Vector3.new(baseW, length, hw), basis * CFrame.new(0, length * 0.5, hw * 0.5) * CFrame.Angles(0, math.rad(180), 0), col, mat)
end

-- Spiked pommel cap
local function addSpikedPommel(mdl: Model, yPos: number, diam: number, col: Color3, gemCol: Color3?)
	cylY(mdl, "PommelCap", diam * 0.72, diam, CFrame.new(0, yPos, 0), col, Enum.Material.Metal)
	addSharpSpike(mdl, "PomBot", Vector3.new(0, yPos - diam * 0.34, 0), Vector3.new(0, -1, 0), diam * 0.92, diam * 0.56, col, Enum.Material.Metal)
	addSharpSpike(mdl, "PomSideF", Vector3.new(0, yPos, -diam * 0.45), Vector3.new(0, 0, -1), diam * 0.68, diam * 0.46, col, Enum.Material.Metal)
	addSharpSpike(mdl, "PomSideB", Vector3.new(0, yPos, diam * 0.45), Vector3.new(0, 0, 1), diam * 0.68, diam * 0.46, col, Enum.Material.Metal)
	if gemCol then
		addFaceGem(mdl, "PomGem", diam * 0.50, yPos, 0, diam * 0.45, col, gemCol)
	end
end

-- =========================================================================
-- ELEMENTAL WEAPON AURA VFX (Attached AFTER ScaleTo(0.25) so particle sizes stay exact!)
-- =========================================================================
local function attachWeaponAuraVFX(mdl: Model, grip: BasePart, wDef: any, botY4x: number, topY4x: number, intensity: number)
	local botY = botY4x * 0.25
	local topY = topY4x * 0.25
	local midY = (botY + topY) * 0.5
	local span = math.max(0.8, topY - botY)

	local auraCol: Color3 = wDef.AuraColor or wDef.Accent or Color3.fromRGB(255, 200, 80)
	local secCol: Color3 = wDef.Accent or Color3.fromRGB(255, 255, 255)

	-- Invisible Aura Emitter Bar spanning the blade / weapon head!
	local fxBar = Instance.new("Part")
	fxBar.Name = "AuraFxCore"
	fxBar.Size = Vector3.new(0.26, span, 0.34)
	fxBar.CFrame = CFrame.new(0, midY, 0)
	fxBar.Transparency = 1
	fxBar.Anchored = true
	fxBar.CanCollide = false
	fxBar.CanQuery = false
	fxBar.CanTouch = false
	fxBar.Massless = true
	fxBar.CastShadow = false
	fxBar.Parent = mdl

	-- 1) Swirling Elemental Flame / Energy Wisps (just like Reference Image 1 & 2!)
	local wisps = Instance.new("ParticleEmitter")
	wisps.Name = "WeaponAuraWisps"
	wisps.Texture = GLOW_TEX
	wisps.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255):Lerp(secCol, 0.45)),
		ColorSequenceKeypoint.new(0.45, auraCol),
		ColorSequenceKeypoint.new(1, auraCol:Lerp(Color3.fromRGB(20, 12, 32), 0.55)),
	})
	wisps.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.28 + intensity * 0.14),
		NumberSequenceKeypoint.new(0.4, 0.58 + intensity * 0.26),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	wisps.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.42),
		NumberSequenceKeypoint.new(0.35, 0.28),
		NumberSequenceKeypoint.new(1, 1.0),
	})
	wisps.LightEmission = 0.88
	wisps.LightInfluence = 0
	wisps.Lifetime = NumberRange.new(0.38, 0.72)
	wisps.Rate = math.floor(14 + intensity * 20)
	wisps.Speed = NumberRange.new(0.8, 2.2 + intensity * 1.1)
	wisps.SpreadAngle = Vector2.new(38, 38)
	wisps.Rotation = NumberRange.new(0, 360)
	wisps.RotSpeed = NumberRange.new(-140, 140)
	wisps.Drag = 2.4
	wisps.EmissionDirection = Enum.NormalId.Top
	wisps.Parent = fxBar

	-- 2) Crisp Rising Elemental Sparks / Embers!
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "WeaponAuraSparks"
	sparks.Texture = SPARK_TEX
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), auraCol)
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.14 + intensity * 0.07),
		NumberSequenceKeypoint.new(0.6, 0.08 + intensity * 0.04),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.8, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Lifetime = NumberRange.new(0.45, 0.95)
	sparks.Rate = math.floor(10 + intensity * 16)
	sparks.Speed = NumberRange.new(1.5, 3.6 + intensity * 1.2)
	sparks.SpreadAngle = Vector2.new(55, 55)
	sparks.Rotation = NumberRange.new(0, 360)
	sparks.RotSpeed = NumberRange.new(-220, 220)
	sparks.Drag = 1.6
	sparks.Parent = fxBar

	-- 3) Glowing Swing Trail Ribbon along the weapon blade!
	local attBot = Instance.new("Attachment")
	attBot.Name = "TrailBot"
	attBot.Position = Vector3.new(0, botY, 0)
	attBot.Parent = grip

	local attTop = Instance.new("Attachment")
	attTop.Name = "TrailTop"
	attTop.Position = Vector3.new(0, topY, 0)
	attTop.Parent = grip

	local trail = Instance.new("Trail")
	trail.Name = "WeaponSwingTrail"
	trail.Attachment0 = attBot
	trail.Attachment1 = attTop
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255):Lerp(secCol, 0.35), auraCol)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
		NumberSequenceKeypoint.new(0.55, 0.55),
		NumberSequenceKeypoint.new(1, 1.0),
	})
	trail.LightEmission = 0.85
	trail.Lifetime = 0.22 + intensity * 0.08
	trail.MinLength = 0.08
	trail.FaceCamera = false
	trail.Parent = grip

	-- 4) Soft Elemental PointLight casting warm glow onto player & nearby studs!
	local light = Instance.new("PointLight")
	light.Name = "WeaponAuraLight"
	light.Color = auraCol
	light.Brightness = 0.65 + intensity * 0.95
	light.Range = 5.5 + intensity * 5.0
	light.Shadows = false
	light.Parent = fxBar
end

-- =========================================================================
-- 19 BESPOKE 4x CLASSIC-STUD WEAPON SCULPTS (MATCHING EVERY UPLOADED ARTWORK!)
-- =========================================================================
local BUILDERS: { [string]: (mdl: Model) -> (number, number, number) } = {}

-- #2 KNIGHT'S SWORD (sword.webp): Blue studded grip, sapphire gold pommel, 5-rivet gold crossguard, polished bevel steel blade!
BUILDERS.IronSword = function(mdl)
	local steel = Color3.fromRGB(198, 210, 226)
	local darkSteel = Color3.fromRGB(122, 136, 156)
	local gold = Color3.fromRGB(242, 186, 54)
	local blueGrip = Color3.fromRGB(48, 88, 156)
	local blueDark = Color3.fromRGB(32, 62, 118)
	local sapph = Color3.fromRGB(58, 178, 255)

	-- Pommel ring with sapphire jewel
	cylX(mdl, "PomRing", 1.15, 2.55, CFrame.new(0, -3.55, 0), gold, Enum.Material.Metal)
	cylX(mdl, "PomSapph", 1.32, 1.48, CFrame.new(0, -3.55, 0), sapph, Enum.Material.Neon)
	-- Blue segmented studded leather hilt
	addWrappedGrip(mdl, -2.5, 2.1, 1.42, blueDark, blueGrip, 4, Color3.fromRGB(116, 162, 232))
	cylY(mdl, "GuardNeck", 0.72, 1.85, CFrame.new(0, 2.45, 0), gold, Enum.Material.Metal)
	-- Flared golden crossguard with 5 raised golden rivets!
	part(mdl, "GuardMain", Vector3.new(1.38, 1.35, 6.2), CFrame.new(0, 3.25, 0), gold, Enum.Material.Metal)
	mirZ(mdl, function(sz, tz)
		part(mdl, "GuardFlare_" .. tz, Vector3.new(1.26, 1.85, 1.15), CFrame.new(0, 3.25, sz * 3.15), gold, Enum.Material.Metal)
		wedge(mdl, "GuardTip_" .. tz, Vector3.new(1.22, 0.78, 0.95), CFrame.new(0, 3.25, sz * 3.95) * (if sz < 0 then CFrame.Angles(0, math.rad(180), 0) else CFrame.identity), gold, Enum.Material.Metal)
	end)
	for _, zp in ipairs({ -2.9, -1.45, 0, 1.45, 2.9 }) do
		addFaceRivets(mdl, "GuardRiv_" .. tostring(zp), 0.74, 3.25, zp, if zp == 0 then 0.78 else 0.56, Color3.fromRGB(255, 214, 96))
	end
	-- Multi-layered beveled broadblade with dark center fuller & crisp faceted point
	part(mdl, "BladeCore", Vector3.new(0.86, 13.8, 3.15), CFrame.new(0, 10.75, 0), steel, Enum.Material.Metal)
	part(mdl, "BladeFuller", Vector3.new(1.04, 12.6, 0.92), CFrame.new(0, 10.45, 0), darkSteel, Enum.Material.Metal)
	mirZ(mdl, function(sz, tz)
		part(mdl, "BladeEdge_" .. tz, Vector3.new(0.46, 13.8, 0.72), CFrame.new(0, 10.75, sz * 1.78), Color3.fromRGB(234, 242, 255), Enum.Material.Metal)
	end)
	addBladeTip(mdl, "Tip", 0.76, 3.85, 2.12, 17.65, steel, Enum.Material.Metal)
	addBladeTip(mdl, "TipSpine", 0.98, 2.55, 0.52, 17.65, darkSteel, Enum.Material.Metal)
	return 4.0, 21.5, 0.35
end

-- #3 BATTLE AXE (axe.webp): Timber shaft, brass collars, riveted iron socket, asymmetric notched double battle-axe blades!
BUILDERS.BattleAxe = function(mdl)
	local wood = Color3.fromRGB(116, 72, 38)
	local brass = Color3.fromRGB(198, 168, 86)
	local iron = Color3.fromRGB(92, 98, 110)
	local edgeCol = Color3.fromRGB(194, 202, 214)

	cylY(mdl, "Shaft", 20.5, 1.32, CFrame.new(0, 5.8, 0), wood, Enum.Material.Plastic)
	cylY(mdl, "PomBrass", 1.85, 1.95, CFrame.new(0, -3.3, 0), brass, Enum.Material.Metal)
	addFaceRivets(mdl, "PomRiv", 1.0, -3.3, 0, 0.56, Color3.fromRGB(228, 198, 108))
	cylY(mdl, "NeckBrass", 1.65, 1.92, CFrame.new(0, 10.6, 0), brass, Enum.Material.Metal)
	addFaceRivets(mdl, "NeckRiv", 0.98, 10.6, 0, 0.54, Color3.fromRGB(228, 198, 108))

	-- Heavy riveted dark-iron axe socket
	part(mdl, "AxeSocket", Vector3.new(1.85, 4.6, 2.15), CFrame.new(0, 13.5, 0), Color3.fromRGB(64, 68, 78), Enum.Material.Metal)
	addFaceRivets(mdl, "SockRiv1", 0.96, 12.6, 0, 0.55, brass)
	addFaceRivets(mdl, "SockRiv2", 0.96, 14.5, 0, 0.55, brass)

	-- BIG FRONT CRESCENT BLADE (-Z) with notched weathered steel + bright beveled edge
	part(mdl, "FrontBladeBody", Vector3.new(0.72, 5.8, 4.4), CFrame.new(0, 13.4, -3.05), iron, Enum.Material.Metal)
	wedge(mdl, "FrontHornTop", Vector3.new(0.66, 3.1, 4.2), CFrame.new(0, 16.9, -4.4) * CFrame.Angles(math.rad(-22), math.rad(180), 0), iron, Enum.Material.Metal)
	wedge(mdl, "FrontHornBot", Vector3.new(0.66, 3.2, 4.5), CFrame.new(0, 9.6, -4.2) * CFrame.Angles(math.rad(152), 0, 0), iron, Enum.Material.Metal)
	part(mdl, "FrontEdgeMid", Vector3.new(0.36, 4.2, 1.05), CFrame.new(0, 13.6, -5.55), edgeCol, Enum.Material.Metal)
	part(mdl, "FrontEdgeTop", Vector3.new(0.36, 2.6, 1.05), CFrame.new(0, 16.6, -6.2) * CFrame.Angles(math.rad(22), 0, 0), edgeCol, Enum.Material.Metal)
	part(mdl, "FrontEdgeBot", Vector3.new(0.36, 2.8, 1.05), CFrame.new(0, 10.4, -5.75) * CFrame.Angles(math.rad(-28), 0, 0), edgeCol, Enum.Material.Metal)

	-- SMALLER BACK COUNTER-BLADE (+Z)
	part(mdl, "BackBladeBody", Vector3.new(0.68, 4.0, 2.8), CFrame.new(0, 13.8, 2.25), iron, Enum.Material.Metal)
	wedge(mdl, "BackEdgeTop", Vector3.new(0.38, 2.2, 2.0), CFrame.new(0, 15.8, 3.65) * CFrame.Angles(math.rad(-22), 0, 0), edgeCol, Enum.Material.Metal)
	wedge(mdl, "BackEdgeBot", Vector3.new(0.38, 2.1, 1.9), CFrame.new(0, 11.9, 3.45) * CFrame.Angles(math.rad(155), math.rad(180), 0), edgeCol, Enum.Material.Metal)
	return 9.5, 18.2, 0.40
end

-- #4 SPIKED MACE (mace.webp): Steel shaft, 3 copper grip rings, copper collar, heavy iron morningstar ball with 14 spikes!
BUILDERS.SpikedMace = function(mdl)
	local steel = Color3.fromRGB(98, 106, 118)
	local copper = Color3.fromRGB(198, 122, 74)
	local darkIron = Color3.fromRGB(78, 82, 92)
	local spikeCol = Color3.fromRGB(168, 176, 188)

	cylY(mdl, "Shaft", 17.5, 1.52, CFrame.new(0, 4.8, 0), steel, Enum.Material.Metal)
	cylY(mdl, "PomCopper", 1.85, 2.25, CFrame.new(0, -3.4, 0), copper, Enum.Material.Metal)
	ball(mdl, "PomCap", 1.65, CFrame.new(0, -4.35, 0), darkIron, Enum.Material.Metal)
	for i, yp in ipairs({ -1.2, 0.3, 1.8 }) do
		cylY(mdl, "GripRing_" .. i, 0.72, 2.02, CFrame.new(0, yp, 0), copper, Enum.Material.Metal)
		addFaceRivets(mdl, "GRiv_" .. i, 1.02, yp, 0, 0.38, Color3.fromRGB(238, 168, 114))
	end
	for i, yp in ipairs({ 4.2, 6.2, 8.2 }) do
		addFaceRivets(mdl, "ShaftRiv_" .. i, 0.80, yp, 0, 0.42, spikeCol)
	end
	cylY(mdl, "NeckCopper", 1.55, 2.18, CFrame.new(0, 10.6, 0), copper, Enum.Material.Metal)
	addFaceRivets(mdl, "NeckRiv", 1.12, 10.6, 0, 0.48, Color3.fromRGB(242, 174, 118))

	-- Heavy iron sphere head + 14 sharp radial spikes!
	local headCenter = Vector3.new(0, 14.4, 0)
	ball(mdl, "MaceHead", 6.2, CFrame.new(headCenter), darkIron, Enum.Material.Metal)
	local dirs = {
		Vector3.new(0, 1, 0),
		Vector3.new(0, 0, -1), Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0),
		Vector3.new(0, 0.72, -0.72), Vector3.new(0, 0.72, 0.72), Vector3.new(0.72, 0.72, 0), Vector3.new(-0.72, 0.72, 0),
		Vector3.new(0, -0.58, -0.82), Vector3.new(0, -0.58, 0.82),
		Vector3.new(0.68, 0.15, -0.68), Vector3.new(-0.68, 0.15, -0.68), Vector3.new(0.68, 0.15, 0.68), Vector3.new(-0.68, 0.15, 0.68),
	}
	for i, d in ipairs(dirs) do
		local u = d.Unit
		addSharpSpike(mdl, "Spike_" .. i, headCenter + u * 2.85, u, 2.85, 1.38, spikeCol, Enum.Material.Metal)
	end
	return 10.8, 19.8, 0.45
end

-- #5 COPPER WARHAMMER (stoneHammer.webp): Leather grip, riveted copper-banded iron head, diamond steel boss, back piercing beak & top spike!
BUILDERS.StoneHammer = function(mdl)
	local wood = Color3.fromRGB(118, 72, 40)
	local leather = Color3.fromRGB(88, 48, 28)
	local copper = Color3.fromRGB(214, 132, 76)
	local stoneIron = Color3.fromRGB(108, 114, 126)
	local brightIron = Color3.fromRGB(174, 182, 196)

	addWrappedGrip(mdl, -3.2, 3.2, 1.52, leather, Color3.fromRGB(116, 66, 38), 5)
	cylY(mdl, "PomCopper", 1.75, 2.25, CFrame.new(0, -3.9, 0), copper, Enum.Material.Metal)
	ball(mdl, "PomEnd", 1.55, CFrame.new(0, -4.8, 0), stoneIron, Enum.Material.Metal)
	cylY(mdl, "MidIronRing", 1.15, 1.98, CFrame.new(0, 3.6, 0), stoneIron, Enum.Material.Metal)
	cylY(mdl, "UpperWood", 6.2, 1.44, CFrame.new(0, 7.1, 0), wood, Enum.Material.Plastic)
	cylY(mdl, "NeckIron", 1.65, 2.15, CFrame.new(0, 10.5, 0), stoneIron, Enum.Material.Metal)

	-- Massive Hammerhead along Z (striking face -Z, back beak +Z)
	local hy = 14.2
	part(mdl, "HammerCore", Vector3.new(4.35, 5.1, 8.8), CFrame.new(0, hy, 0), stoneIron, Enum.Material.Metal)
	-- Center riveted copper wrap + central diamond steel boss on both faces!
	part(mdl, "CenterCopper", Vector3.new(4.78, 5.45, 3.15), CFrame.new(0, hy, 0), copper, Enum.Material.Metal)
	mirX(mdl, function(sx, tx)
		part(mdl, "DiamondBoss_" .. tx, Vector3.new(0.68, 2.15, 2.15), CFrame.new(sx * 2.52, hy, 0) * CFrame.Angles(math.rad(45), 0, 0), brightIron, Enum.Material.Metal)
		for _, off in ipairs({ {-1.45, -0.95}, {-1.45, 0.95}, {1.45, -0.95}, {1.45, 0.95} }) do
			ball(mdl, "CRiv_" .. tx .. "_" .. off[1] .. "_" .. off[2], 0.56, CFrame.new(sx * 2.48, hy + off[1], off[2]), Color3.fromRGB(246, 174, 114), Enum.Material.Metal)
		end
	end)
	-- Two outer riveted copper bands
	mirZ(mdl, function(sz, tz)
		part(mdl, "OuterCopper_" .. tz, Vector3.new(4.85, 5.55, 1.55), CFrame.new(0, hy, sz * 3.15), copper, Enum.Material.Metal)
		for _, yOff in ipairs({ -1.65, 0, 1.65 }) do
			addFaceRivets(mdl, "ORiv_" .. tz .. "_" .. yOff, 2.50, hy + yOff, sz * 3.15, 0.58, Color3.fromRGB(246, 176, 116))
		end
	end)
	-- Beveled heavy striking block (-Z)
	part(mdl, "StrikeBlock", Vector3.new(3.95, 4.65, 1.45), CFrame.new(0, hy, -4.65), brightIron, Enum.Material.Metal)
	-- Curved steel piercing back-beak (+Z)
	wedge(mdl, "BackBeakTop", Vector3.new(1.25, 2.35, 3.85), CFrame.new(0, hy + 0.65, 5.95) * CFrame.Angles(math.rad(-14), 0, 0), brightIron, Enum.Material.Metal)
	wedge(mdl, "BackBeakBot", Vector3.new(1.25, 1.45, 3.45), CFrame.new(0, hy - 0.85, 5.65) * CFrame.Angles(math.rad(164), math.rad(180), 0), stoneIron, Enum.Material.Metal)
	-- Top copper collar + piercing iron spike
	cylY(mdl, "TopCollar", 0.95, 2.45, CFrame.new(0, hy + 2.95, 0), copper, Enum.Material.Metal)
	addBladeTip(mdl, "TopSpike", 1.15, 2.85, 0.85, hy + 3.35, brightIron, Enum.Material.Metal)
	return 11.2, 19.6, 0.50
end

-- #6 STEEL FLAIL (steelMace.webp): Riveted wood/iron/copper baton, 4 interlocking forged steel chain links, huge spiked morningstar sphere!
BUILDERS.SteelFlail = function(mdl)
	local wood = Color3.fromRGB(118, 76, 46)
	local steel = Color3.fromRGB(122, 134, 148)
	local darkSteel = Color3.fromRGB(76, 86, 98)
	local copper = Color3.fromRGB(204, 128, 76)

	cylY(mdl, "GripWood", 8.8, 1.75, CFrame.new(0, 0.4, 0), wood, Enum.Material.Plastic)
	cylY(mdl, "PomIron", 1.55, 2.25, CFrame.new(0, -3.7, 0), steel, Enum.Material.Metal)
	cylY(mdl, "MidIron", 1.25, 2.15, CFrame.new(0, 0.4, 0), steel, Enum.Material.Metal)
	cylY(mdl, "TopCopper", 1.75, 2.35, CFrame.new(0, 4.6, 0), copper, Enum.Material.Metal)
	for _, yp in ipairs({ -3.7, 0.4, 4.6 }) do
		addFaceRivets(mdl, "FlailRiv_" .. yp, 1.15, yp, 0, 0.44, Color3.fromRGB(218, 226, 238))
	end

	-- 4 interlocking 3D steel chain links extending up (+Y) with gentle battle sway!
	for i = 1, 4 do
		local ly = 6.2 + (i - 1) * 1.95
		local lz = -(i - 1) * 0.25
		local rotY = if i % 2 == 0 then math.rad(90) else 0
		local base = CFrame.new(0, ly, lz) * CFrame.Angles(0, rotY, 0)
		part(mdl, "ChainL_" .. i, Vector3.new(0.42, 2.25, 0.42), base * CFrame.new(0, 0, -0.68), steel, Enum.Material.Metal)
		part(mdl, "ChainR_" .. i, Vector3.new(0.42, 2.25, 0.42), base * CFrame.new(0, 0, 0.68), steel, Enum.Material.Metal)
		part(mdl, "ChainT_" .. i, Vector3.new(0.42, 0.42, 1.72), base * CFrame.new(0, 0.96, 0), darkSteel, Enum.Material.Metal)
		part(mdl, "ChainB_" .. i, Vector3.new(0.42, 0.42, 1.72), base * CFrame.new(0, -0.96, 0), darkSteel, Enum.Material.Metal)
	end

	-- Massive spiked steel morningstar sphere at top of chain!
	local headC = Vector3.new(0, 15.6, -0.95)
	ball(mdl, "FlailBall", 6.4, CFrame.new(headC), steel, Enum.Material.Metal)
	local spikeDirs = {
		Vector3.new(0, 1, 0), Vector3.new(0, 0, -1), Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0),
		Vector3.new(0, 0.72, -0.72), Vector3.new(0, 0.72, 0.72), Vector3.new(0.72, 0.72, 0), Vector3.new(-0.72, 0.72, 0),
		Vector3.new(0, -0.72, -0.72), Vector3.new(0, -0.72, 0.72),
	}
	for i, d in ipairs(spikeDirs) do
		local u = d.Unit
		addSharpSpike(mdl, "FSpike_" .. i, headC + u * 2.95, u, 2.85, 1.44, Color3.fromRGB(204, 214, 228), Enum.Material.Metal)
	end
	for _, off in ipairs({ Vector3.new(0.65, 0.45, -0.55), Vector3.new(-0.65, 0.45, -0.55), Vector3.new(0.65, -0.45, -0.55), Vector3.new(-0.65, -0.45, -0.55) }) do
		ball(mdl, "BossStud_" .. off.X .. "_" .. off.Y, 1.05, CFrame.new(headC + off.Unit * 3.1), darkSteel, Enum.Material.Metal)
	end
	return 11.8, 20.6, 0.55
end

-- #7 GIANT WARAXE (giantAxe.webp): Leather-wrapped haft, ornate riveted golden mounting plates, massive notched double crescent blades!
BUILDERS.GiantAxe = function(mdl)
	local wood = Color3.fromRGB(118, 72, 38)
	local leather = Color3.fromRGB(78, 42, 24)
	local gold = Color3.fromRGB(234, 184, 68)
	local iron = Color3.fromRGB(102, 108, 120)
	local edgeCol = Color3.fromRGB(206, 214, 226)

	addWrappedGrip(mdl, -3.2, 3.6, 1.56, leather, Color3.fromRGB(108, 60, 34), 6)
	cylY(mdl, "PomGold", 2.0, 2.35, CFrame.new(0, -4.1, 0), gold, Enum.Material.Metal)
	addFaceRivets(mdl, "PomRiv", 1.2, -4.1, 0, 0.58, Color3.fromRGB(255, 222, 112))
	cylY(mdl, "MidRing", 1.15, 2.05, CFrame.new(0, 4.1, 0), gold, Enum.Material.Metal)
	cylY(mdl, "UpperShaft", 7.8, 1.48, CFrame.new(0, 8.2, 0), wood, Enum.Material.Plastic)
	cylY(mdl, "NeckGold", 1.75, 2.25, CFrame.new(0, 11.4, 0), gold, Enum.Material.Metal)

	-- Ornate golden central socket plate + wing flanges!
	local hy = 15.2
	part(mdl, "GoldSocket", Vector3.new(2.25, 5.4, 2.45), CFrame.new(0, hy, 0), gold, Enum.Material.Metal)
	addFaceRivets(mdl, "SockR1", 1.18, hy - 1.2, 0, 0.65, Color3.fromRGB(255, 226, 118))
	addFaceRivets(mdl, "SockR2", 1.18, hy + 1.2, 0, 0.65, Color3.fromRGB(255, 226, 118))
	mirZ(mdl, function(sz, tz)
		-- Golden mounting bracket plate onto blade
		part(mdl, "GoldBracket_" .. tz, Vector3.new(1.38, 3.25, 2.35), CFrame.new(0, hy, sz * 1.95), gold, Enum.Material.Metal)
		addFaceRivets(mdl, "BrRiv_" .. tz, 0.74, hy, sz * 2.55, 0.52, Color3.fromRGB(255, 226, 118))
		-- Colossal notched double crescent blade!
		part(mdl, "BladeBody_" .. tz, Vector3.new(0.82, 6.8, 4.8), CFrame.new(0, hy, sz * 3.8), iron, Enum.Material.Metal)
		wedge(mdl, "HornTop_" .. tz, Vector3.new(0.74, 3.6, 4.6),
			CFrame.new(0, hy + 4.1, sz * 5.2) * CFrame.Angles(sz * math.rad(22), if sz < 0 then math.rad(180) else 0, 0), iron, Enum.Material.Metal)
		wedge(mdl, "HornBot_" .. tz, Vector3.new(0.74, 3.8, 4.8),
			CFrame.new(0, hy - 4.2, sz * 5.0) * CFrame.Angles(sz * math.rad(-22) + math.rad(180), if sz < 0 then 0 else math.rad(180), 0), iron, Enum.Material.Metal)
		part(mdl, "EdgeMid_" .. tz, Vector3.new(0.42, 4.8, 1.15), CFrame.new(0, hy, sz * 6.55), edgeCol, Enum.Material.Metal)
		part(mdl, "EdgeTop_" .. tz, Vector3.new(0.42, 3.2, 1.12), CFrame.new(0, hy + 3.4, sz * 6.95) * CFrame.Angles(sz * math.rad(-22), 0, 0), edgeCol, Enum.Material.Metal)
		part(mdl, "EdgeBot_" .. tz, Vector3.new(0.42, 3.2, 1.12), CFrame.new(0, hy - 3.4, sz * 6.85) * CFrame.Angles(sz * math.rad(24), 0, 0), edgeCol, Enum.Material.Metal)
	end)
	cylY(mdl, "TopTimberCap", 1.25, 1.65, CFrame.new(0, hy + 3.15, 0), wood, Enum.Material.Plastic)
	return 10.6, 20.6, 0.60
end

-- #8 WINGED HALBERD (wingedAxe.webp): Navy studded polearm, spiked gold pommel, icy crystal spear tip, golden feathered back-wing, sky-blue axe blade!
BUILDERS.WingedHalberd = function(mdl)
	local navy = Color3.fromRGB(44, 68, 102)
	local gold = Color3.fromRGB(248, 196, 58)
	local skyBlue = Color3.fromRGB(92, 168, 232)
	local iceGlow = Color3.fromRGB(168, 234, 255)

	addSpikedPommel(mdl, -4.4, 2.35, gold)
	cylY(mdl, "Shaft", 20.8, 1.38, CFrame.new(0, 6.2, 0), navy, Enum.Material.Metal)
	for i, yp in ipairs({ -2.0, 5.2, 11.4 }) do
		cylY(mdl, "ShaftRing_" .. i, 0.92, 1.92, CFrame.new(0, yp, 0), gold, Enum.Material.Metal)
	end
	for i, yp in ipairs({ -0.4, 1.2, 2.8, 4.0, 7.0, 9.2 }) do
		addFaceRivets(mdl, "PoleRiv_" .. i, 0.74, yp, 0, 0.44, gold)
	end

	-- Ornate golden halberd socket
	local hy = 14.4
	part(mdl, "GoldHead", Vector3.new(2.05, 4.8, 2.25), CFrame.new(0, hy, 0), gold, Enum.Material.Metal)
	for i, yp in ipairs({ hy - 1.4, hy, hy + 1.4 }) do
		addFaceRivets(mdl, "HRiv_" .. i, 1.08, yp, 0, 0.56, Color3.fromRGB(255, 228, 122))
	end

	-- Icy Blue Faceted Crystal Spear Tip on top!
	part(mdl, "SpearNeck", Vector3.new(1.12, 1.85, 2.85), CFrame.new(0, hy + 3.15, 0), skyBlue, Enum.Material.Metal)
	addBladeTip(mdl, "SpearTip", 1.05, 5.8, 1.55, hy + 4.05, iceGlow, Enum.Material.Neon)

	-- Front Sky-Blue & Gold Crescent Halberd Axe Blade (-Z)
	part(mdl, "AxeBlue", Vector3.new(0.76, 5.2, 4.4), CFrame.new(0, hy - 0.35, -3.15), skyBlue, Enum.Material.Metal)
	part(mdl, "AxeGoldInlay", Vector3.new(0.96, 2.1, 2.1), CFrame.new(0, hy - 0.25, -2.55) * CFrame.Angles(math.rad(45), 0, 0), gold, Enum.Material.Metal)
	part(mdl, "AxeEdgeMid", Vector3.new(0.42, 4.4, 1.15), CFrame.new(0, hy - 0.35, -5.65), iceGlow, Enum.Material.Neon)
	wedge(mdl, "AxeHornTop", Vector3.new(0.68, 2.8, 3.6), CFrame.new(0, hy + 2.8, -4.35) * CFrame.Angles(math.rad(-18), math.rad(180), 0), iceGlow, Enum.Material.Metal)
	wedge(mdl, "AxeHornBot", Vector3.new(0.68, 3.1, 3.9), CFrame.new(0, hy - 3.6, -4.15) * CFrame.Angles(math.rad(154), 0, 0), iceGlow, Enum.Material.Metal)

	-- Sculpted Layered Golden Wing on back (+Z)!
	addWing(mdl, "HalbWing", 1, hy + 0.65, 1.05, 1.28, gold, Color3.fromRGB(255, 224, 108), Color3.fromRGB(255, 242, 168), 5)
	return 11.2, 24.4, 0.72
end

-- #9 RUNE HAMMER (runeHammer.webp): Spiked gold pommel, riveted dark steel head, golden studded end-caps, TWO bands of glowing cyan Norse runes!
BUILDERS.RuneHammer = function(mdl)
	local leather = Color3.fromRGB(92, 54, 34)
	local iron = Color3.fromRGB(102, 108, 122)
	local darkIron = Color3.fromRGB(64, 70, 84)
	local gold = Color3.fromRGB(246, 194, 62)
	local cyanGlow = Color3.fromRGB(82, 238, 255)

	addSpikedPommel(mdl, -4.2, 2.65, gold)
	addWrappedGrip(mdl, -2.8, 3.4, 1.65, leather, Color3.fromRGB(122, 74, 46), 5)
	cylY(mdl, "ShaftUpper", 7.2, 1.56, CFrame.new(0, 6.8, 0), iron, Enum.Material.Metal)
	for i, yp in ipairs({ 3.8, 7.6, 10.6 }) do
		cylY(mdl, "GoldBand_" .. i, 1.22, 2.25, CFrame.new(0, yp, 0), gold, Enum.Material.Metal)
		addFaceRivets(mdl, "GBRiv_" .. i, 1.15, yp, 0, 0.44, Color3.fromRGB(255, 228, 124))
	end

	-- Massive Dwarven Warhammer Head (wide Z = 12.2!)
	local hy = 14.8
	part(mdl, "HeadCore", Vector3.new(5.15, 5.85, 11.4), CFrame.new(0, hy, 0), darkIron, Enum.Material.Metal)
	-- Center riveted iron plate + golden diamond frame + raised steel diamond boss
	part(mdl, "CenterIron", Vector3.new(5.45, 6.15, 3.65), CFrame.new(0, hy, 0), iron, Enum.Material.Metal)
	part(mdl, "CenterGoldBand", Vector3.new(5.65, 6.32, 0.95), CFrame.new(0, hy, 0), gold, Enum.Material.Metal)
	mirX(mdl, function(sx, tx)
		part(mdl, "DiaFrame_" .. tx, Vector3.new(0.68, 2.55, 2.55), CFrame.new(sx * 2.86, hy, 0) * CFrame.Angles(math.rad(45), 0, 0), gold, Enum.Material.Metal)
		part(mdl, "DiaBoss_" .. tx, Vector3.new(0.84, 1.78, 1.78), CFrame.new(sx * 2.98, hy, 0) * CFrame.Angles(math.rad(45), 0, 0), Color3.fromRGB(196, 208, 224), Enum.Material.Metal)
	end)

	-- TWO WRAP-AROUND GLOWING CYAN RUNE BANDS (front & back of center!)
	mirZ(mdl, function(sz, tz)
		-- Glowing Cyan Runes etched into recessed dark channel!
		for rIdx, yOff in ipairs({ -1.75, 0, 1.75 }) do
			addRuneGlyph(mdl, "Rune_" .. tz .. "_" .. rIdx, 2.66, hy + yOff, sz * 2.72, 1.28, rIdx, cyanGlow)
		end
		-- Top glowing rune strip
		part(mdl, "TopRuneGlow_" .. tz, Vector3.new(3.4, 0.22, 1.15), CFrame.new(0, hy + 2.96, sz * 2.72), cyanGlow, Enum.Material.Neon)
		-- Golden studded outer collar + beveled stone-steel strike face!
		part(mdl, "GoldCollar_" .. tz, Vector3.new(5.72, 6.42, 1.75), CFrame.new(0, hy, sz * 4.55), gold, Enum.Material.Metal)
		for _, yOff in ipairs({ -1.95, 0, 1.95 }) do
			addFaceRivets(mdl, "CapRiv_" .. tz .. "_" .. yOff, 2.92, hy + yOff, sz * 4.55, 0.64, Color3.fromRGB(255, 232, 128))
		end
		part(mdl, "StrikeCap_" .. tz, Vector3.new(4.45, 5.15, 1.35), CFrame.new(0, hy, sz * 5.95), Color3.fromRGB(148, 162, 178), Enum.Material.Metal)
	end)

	-- Top Golden Collar + Piercing Steel Crown Spike
	cylY(mdl, "TopCollar", 1.15, 2.85, CFrame.new(0, hy + 3.45, 0), gold, Enum.Material.Metal)
	addBladeTip(mdl, "TopSpike", 1.35, 3.6, 0.95, hy + 3.95, Color3.fromRGB(204, 214, 228), Enum.Material.Metal)
	return 11.2, 22.4, 0.85
end

-- #10 BLOOD GREATSWORD (bloodSword.webp): Horned gunmetal crossguard, glowing crimson Blood Ruby core, jagged obsidian-crimson blade!
BUILDERS.BloodSword = function(mdl)
	local darkSteel = Color3.fromRGB(72, 74, 86)
	local edgeSteel = Color3.fromRGB(178, 168, 176)
	local bloodDark = Color3.fromRGB(132, 18, 34)
	local bloodNeon = Color3.fromRGB(255, 42, 68)
	local crimsonGrip = Color3.fromRGB(118, 28, 42)

	-- Diamond iron pommel with glowing ruby orb
	part(mdl, "PomDia", Vector3.new(1.45, 2.45, 2.45), CFrame.new(0, -3.55, 0) * CFrame.Angles(math.rad(45), 0, 0), darkSteel, Enum.Material.Metal)
	addFaceGem(mdl, "PomRuby", 0.78, -3.55, 0, 0.95, darkSteel, bloodNeon)
	addWrappedGrip(mdl, -2.2, 2.4, 1.52, Color3.fromRGB(64, 18, 26), crimsonGrip, 4)

	-- Flared horned gunmetal crossguard + huge glowing Blood Ruby diamond at center!
	part(mdl, "GuardCore", Vector3.new(1.55, 1.65, 6.8), CFrame.new(0, 3.45, 0), darkSteel, Enum.Material.Metal)
	mirZ(mdl, function(sz, tz)
		part(mdl, "GuardWing_" .. tz, Vector3.new(1.38, 2.45, 1.35), CFrame.new(0, 3.65, sz * 3.55) * CFrame.Angles(sz * math.rad(-14), 0, 0), darkSteel, Enum.Material.Metal)
		wedge(mdl, "GuardSpike_" .. tz, Vector3.new(1.18, 1.35, 1.45), CFrame.new(0, 4.45, sz * 4.45) * (if sz < 0 then CFrame.Angles(0, math.rad(180), 0) else CFrame.identity), edgeSteel, Enum.Material.Metal)
		addFaceRivets(mdl, "GRiv_" .. tz, 0.82, 3.45, sz * 2.25, 0.56, edgeSteel)
	end)
	addFaceGem(mdl, "CenterRuby", 0.86, 3.65, 0, 2.05, darkSteel, bloodNeon)
	-- Central steel fang rising from guard onto blade
	addBladeTip(mdl, "GuardFang", 1.24, 3.25, 0.95, 4.35, edgeSteel, Enum.Material.Metal)

	-- Massive jagged obsidian & glowing crimson greatsword blade!
	part(mdl, "BladeBase", Vector3.new(0.95, 14.5, 4.15), CFrame.new(0, 11.8, 0), darkSteel, Enum.Material.Metal)
	part(mdl, "BloodHeart", Vector3.new(1.12, 13.4, 2.15), CFrame.new(0, 12.1, 0), bloodDark, Enum.Material.Plastic)
	part(mdl, "BloodVein", Vector3.new(1.22, 11.8, 0.72), CFrame.new(0, 12.3, 0), bloodNeon, Enum.Material.Neon)
	mirZ(mdl, function(sz, tz)
		part(mdl, "EdgeLow_" .. tz, Vector3.new(0.48, 6.2, 0.82), CFrame.new(0, 8.8, sz * 2.32), edgeSteel, Enum.Material.Metal)
		part(mdl, "EdgeHigh_" .. tz, Vector3.new(0.48, 6.4, 0.92), CFrame.new(0, 15.6, sz * 2.42), edgeSteel, Enum.Material.Metal)
		wedge(mdl, "NotchTooth_" .. tz, Vector3.new(0.56, 1.35, 1.15), CFrame.new(0, 12.1, sz * 2.45) * (if sz > 0 then CFrame.Angles(0, math.rad(180), 0) else CFrame.identity), bloodNeon, Enum.Material.Neon)
	end)
	addBladeTip(mdl, "Tip", 0.86, 4.8, 2.65, 19.0, edgeSteel, Enum.Material.Metal)
	addBladeTip(mdl, "TipCore", 1.08, 3.6, 1.35, 19.0, bloodNeon, Enum.Material.Neon)
	return 4.5, 23.8, 0.90
end

-- #11 AMETHYST SCYTHE (amethystScythe.webp): Hooked obsidian pommel, violet banded grip, 3-rivet socket, sweeping crystalline amethyst crescent!
BUILDERS.AmethystScythe = function(mdl)
	local obsidian = Color3.fromRGB(48, 46, 58)
	local gunmetal = Color3.fromRGB(92, 92, 112)
	local violet = Color3.fromRGB(156, 58, 242)
	local glowViolet = Color3.fromRGB(224, 146, 255)

	-- Hooked obsidian pommel
	part(mdl, "PomHookBase", Vector3.new(1.25, 2.35, 2.15), CFrame.new(0, -4.4, -0.35), obsidian, Enum.Material.Metal)
	wedge(mdl, "PomHookTip", Vector3.new(1.05, 1.85, 2.25), CFrame.new(0, -4.95, -2.05) * CFrame.Angles(math.rad(-25), math.rad(180), 0), gunmetal, Enum.Material.Metal)

	-- Shaft with 4 violet grip rings & mid steel collar
	cylY(mdl, "Shaft", 21.2, 1.38, CFrame.new(0, 6.4, 0), obsidian, Enum.Material.Metal)
	for i, yp in ipairs({ -2.4, -1.2, 0.0, 1.2 }) do
		cylY(mdl, "VioRing_" .. i, 0.72, 1.88, CFrame.new(0, yp, 0), violet, Enum.Material.Metal)
		addFaceRivets(mdl, "VRiv_" .. i, 0.96, yp, 0, 0.34, glowViolet)
	end
	cylY(mdl, "MidSteel", 1.25, 1.82, CFrame.new(0, 6.4, 0), gunmetal, Enum.Material.Metal)

	-- Heavy 3-rivet gunmetal scythe socket
	part(mdl, "ScytheSocket", Vector3.new(2.05, 5.4, 2.35), CFrame.new(0, 15.2, 0), gunmetal, Enum.Material.Metal)
	for i, yp in ipairs({ 13.6, 15.2, 16.8 }) do
		addFaceRivets(mdl, "SocRiv_" .. i, 1.08, yp, 0, 0.56, Color3.fromRGB(162, 164, 186))
	end
	cylY(mdl, "TopCap", 1.1, 1.65, CFrame.new(0, 18.2, 0), obsidian, Enum.Material.Metal)

	-- Sweeping Continuous Crystalline Amethyst Crescent Blade (-Z, curving gracefully downward into a razor point!)
	local segs = {
		{ y = 16.5, z = -2.4,  pitch = 10,  len = 4.6, h = 2.85 },
		{ y = 16.7, z = -5.7,  pitch = -12, len = 4.7, h = 2.55 },
		{ y = 15.5, z = -8.7,  pitch = -34, len = 4.6, h = 2.05 },
		{ y = 13.3, z = -11.0, pitch = -56, len = 4.2, h = 1.48 },
	}
	for i, s in ipairs(segs) do
		local cf = CFrame.new(0, s.y, s.z) * CFrame.Angles(math.rad(s.pitch), 0, 0)
		part(mdl, "CresBody_" .. i, Vector3.new(0.72, s.h, s.len), cf, violet, Enum.Material.Plastic)
		part(mdl, "CresGlow_" .. i, Vector3.new(0.42, s.h * 0.42, s.len * 1.02), cf * CFrame.new(0, s.h * 0.40, 0), glowViolet, Enum.Material.Neon)
	end
	addSharpSpike(mdl, "CresPoint", Vector3.new(0, 12.0, -11.9), Vector3.new(0, -0.82, -0.57), 4.2, 1.35, glowViolet, Enum.Material.Neon)
	addSharpSpike(mdl, "BackHook", Vector3.new(0, 15.6, 1.15), Vector3.new(0, -0.52, 0.85), 4.2, 1.55, violet, Enum.Material.Neon)
	return 12.2, 19.2, 0.95
end

-- #12 POSEIDON'S SPEAR (poseidonSpear.webp): Anchor pommel, teal scale grip, studded navy shaft, golden sea-fin guard with turquoise pearls, barbed aqua wave spearhead!
BUILDERS.PoseidonSpear = function(mdl)
	local navy = Color3.fromRGB(48, 68, 92)
	local gold = Color3.fromRGB(232, 184, 78)
	local teal = Color3.fromRGB(38, 128, 138)
	local aqua = Color3.fromRGB(68, 212, 242)
	local deepSea = Color3.fromRGB(32, 82, 118)

	-- Forged Steel Anchor Pommel!
	cylX(mdl, "AnchorRing", 0.92, 2.45, CFrame.new(0, -4.85, 0), navy, Enum.Material.Metal)
	part(mdl, "AnchorCross", Vector3.new(0.82, 1.15, 4.4), CFrame.new(0, -5.55, 0), navy, Enum.Material.Metal)
	mirZ(mdl, function(sz, tz)
		wedge(mdl, "AnchorFluke_" .. tz, Vector3.new(0.76, 1.65, 2.25),
			CFrame.new(0, -4.55, sz * 2.55) * CFrame.Angles(sz * math.rad(28), if sz < 0 then math.rad(180) else 0, 0), Color3.fromRGB(132, 152, 174), Enum.Material.Metal)
	end)
	wedge(mdl, "AnchorBottom", Vector3.new(0.78, 1.75, 1.15), CFrame.new(0, -6.85, 0) * CFrame.Angles(math.rad(180), 0, 0), Color3.fromRGB(132, 152, 174), Enum.Material.Metal)

	-- Teal scale grip + gold-ringed studded navy polearm shaft
	addWrappedGrip(mdl, -3.2, 1.6, 1.48, Color3.fromRGB(22, 82, 92), teal, 4)
	cylY(mdl, "PomGold", 1.15, 1.98, CFrame.new(0, -3.6, 0), gold, Enum.Material.Metal)
	cylY(mdl, "Shaft", 14.5, 1.38, CFrame.new(0, 8.6, 0), navy, Enum.Material.Metal)
	for i, yp in ipairs({ 2.8, 4.6, 6.4, 10.6, 12.6 }) do
		addFaceRivets(mdl, "SeaRiv_" .. i, 0.74, yp, 0, 0.44, Color3.fromRGB(134, 168, 198))
	end
	cylY(mdl, "MidGold", 1.45, 2.02, CFrame.new(0, 8.4, 0), gold, Enum.Material.Metal)
	cylY(mdl, "NeckGold", 1.65, 2.22, CFrame.new(0, 14.8, 0), gold, Enum.Material.Metal)

	-- Ornate Golden Winged Sea-Fin Crossguard with Turquoise Pearls & Aqua Diamond!
	local gy = 16.5
	part(mdl, "GuardHub", Vector3.new(1.85, 2.45, 3.15), CFrame.new(0, gy, 0), gold, Enum.Material.Metal)
	addFaceGem(mdl, "SeaDiamond", 0.98, gy, 0, 1.65, gold, aqua)
	mirZ(mdl, function(sz, tz)
		part(mdl, "FinMain_" .. tz, Vector3.new(0.88, 2.85, 3.35), CFrame.new(0, gy + 0.25, sz * 2.95) * CFrame.Angles(sz * math.rad(-16), 0, 0), gold, Enum.Material.Metal)
		wedge(mdl, "FinHornT_" .. tz, Vector3.new(0.76, 2.15, 2.45), CFrame.new(0, gy + 2.05, sz * 4.45) * (if sz < 0 then CFrame.Angles(0, math.rad(180), 0) else CFrame.identity), gold, Enum.Material.Metal)
		wedge(mdl, "FinHornB_" .. tz, Vector3.new(0.76, 1.85, 2.15), CFrame.new(0, gy - 1.35, sz * 4.25) * CFrame.Angles(math.rad(180), if sz < 0 then 0 else math.rad(180), 0), gold, Enum.Material.Metal)
		addFaceRivets(mdl, "Pearl_" .. tz, 0.56, gy + 0.25, sz * 2.55, 0.78, aqua, Enum.Material.Neon)
	end)

	-- Barbed Aqua Wave-Etched Spearhead!
	part(mdl, "SpearCore", Vector3.new(0.84, 6.2, 3.65), CFrame.new(0, gy + 4.4, 0), deepSea, Enum.Material.Metal)
	addBladeTip(mdl, "GoldCrown", 1.08, 3.4, 1.12, gy + 1.25, gold, Enum.Material.Metal)
	addRuneGlyph(mdl, "WaveRune1", 0.52, gy + 4.6, 0, 1.45, 3, aqua)
	addRuneGlyph(mdl, "WaveRune2", 0.52, gy + 6.4, 0, 1.25, 0, aqua)
	mirZ(mdl, function(sz, tz)
		wedge(mdl, "Barb_" .. tz, Vector3.new(0.54, 2.8, 1.55), CFrame.new(0, gy + 3.6, sz * 2.25) * CFrame.Angles(math.rad(180), if sz > 0 then math.rad(180) else 0, 0), aqua, Enum.Material.Neon)
	end)
	addBladeTip(mdl, "SpearTip", 0.78, 5.8, 2.25, gy + 7.4, aqua, Enum.Material.Neon)
	addBladeTip(mdl, "SpearTipCore", 0.96, 4.2, 1.15, gy + 7.4, deepSea, Enum.Material.Metal)
	return 14.5, 29.5, 1.00
end

-- #13 VALKYRIE SPEAR (valkyrieSpear.webp): Triple-tiered angelic white & gold feathered wings, cyan diamonds, silver heavenly spearhead!
BUILDERS.ValkyrieSpear = function(mdl)
	local navy = Color3.fromRGB(36, 56, 86)
	local gold = Color3.fromRGB(248, 198, 64)
	local feather = Color3.fromRGB(244, 248, 255)
	local silver = Color3.fromRGB(218, 232, 248)
	local cyan = Color3.fromRGB(96, 232, 255)

	addSpikedPommel(mdl, -4.6, 2.15, gold, cyan)
	-- Tier 1 Pommel Mini Golden Wings!
	mirZ(mdl, function(sz, tz)
		addWing(mdl, "PomWing_" .. tz, sz, -4.4, sz * 0.9, 0.58, gold, Color3.fromRGB(255, 228, 118), nil, 3)
	end)

	cylY(mdl, "Shaft", 21.8, 1.32, CFrame.new(0, 6.2, 0), navy, Enum.Material.Metal)
	for i, yp in ipairs({ -2.4, -0.6, 1.2, 3.0, 4.8, 6.6 }) do
		addFaceRivets(mdl, "VRiv_" .. i, 0.72, yp, 0, 0.44, gold)
	end

	-- Tier 2 Mid-Shaft Golden Collar + Cyan Gem + Medium Golden Wings!
	cylY(mdl, "MidCollar", 2.85, 1.98, CFrame.new(0, 10.2, 0), gold, Enum.Material.Metal)
	addFaceGem(mdl, "MidGem", 1.05, 10.2, 0, 1.35, gold, cyan)
	mirZ(mdl, function(sz, tz)
		addWing(mdl, "MidWing_" .. tz, sz, 10.2, sz * 0.95, 0.72, gold, Color3.fromRGB(255, 228, 118), nil, 3)
	end)

	-- Tier 3 Guardian Angelic Collar + Cyan Diamond + MASSIVE TWIN WHITE & GOLD FEATHERED WINGS!
	local gy = 15.6
	part(mdl, "TopHub", Vector3.new(2.15, 3.85, 2.35), CFrame.new(0, gy, 0), gold, Enum.Material.Metal)
	addFaceGem(mdl, "TopGem", 1.15, gy, 0, 1.85, gold, cyan)
	mirZ(mdl, function(sz, tz)
		addWing(mdl, "AngelWing_" .. tz, sz, gy + 0.65, sz * 1.1, 1.52, feather, gold, cyan, 6)
	end)

	-- Radiant Silver-White Angelic Spearhead with Cyan Crystal Core!
	part(mdl, "SpearBase", Vector3.new(0.95, 2.8, 2.95), CFrame.new(0, gy + 3.2, 0), silver, Enum.Material.Metal)
	addFaceGem(mdl, "BladeGem", 0.56, gy + 3.2, 0, 1.55, gold, cyan)
	addBladeTip(mdl, "SpearBlade", 0.78, 8.6, 1.55, gy + 4.55, silver, Enum.Material.Metal)
	addBladeTip(mdl, "SpearGlow", 0.96, 6.4, 0.55, gy + 4.55, Color3.fromRGB(255, 255, 255), Enum.Material.Neon)
	return 10.2, 28.8, 1.12
end

-- #14 HELLFIRE BLADE (hellsSword.webp): Horned bronze demonic guard, burning SLIT DEMON EYE core, jagged blackened-crimson hell-rune greatsword!
BUILDERS.HellsSword = function(mdl)
	local hellIron = Color3.fromRGB(82, 42, 42)
	local bronze = Color3.fromRGB(148, 66, 52)
	local obsidian = Color3.fromRGB(46, 26, 28)
	local crimson = Color3.fromRGB(186, 36, 32)
	local magmaNeon = Color3.fromRGB(255, 132, 24)
	local eyeYellow = Color3.fromRGB(255, 224, 52)

	addSpikedPommel(mdl, -4.1, 2.55, bronze)
	addWrappedGrip(mdl, -2.5, 2.4, 1.58, obsidian, Color3.fromRGB(122, 42, 38), 5)
	cylY(mdl, "NeckCollar", 1.25, 2.15, CFrame.new(0, 2.9, 0), bronze, Enum.Material.Metal)

	-- Sweeping Horned Demonic Crossguard!
	local gy = 4.4
	part(mdl, "GuardHub", Vector3.new(2.05, 2.75, 3.25), CFrame.new(0, gy, 0), bronze, Enum.Material.Metal)
	-- Glowing Fiery Slit Demon Eye on BOTH faces!
	mirX(mdl, function(sx, tx)
		ball(mdl, "EyeRim_" .. tx, 2.35, CFrame.new(sx * 1.05, gy, 0), hellIron, Enum.Material.Metal)
		ball(mdl, "EyeGlow_" .. tx, 1.72, CFrame.new(sx * 1.25, gy, 0), magmaNeon, Enum.Material.Neon)
		part(mdl, "EyeIris_" .. tx, Vector3.new(0.45, 1.35, 0.92), CFrame.new(sx * 1.88, gy, 0), eyeYellow, Enum.Material.Neon)
		part(mdl, "EyeSlit_" .. tx, Vector3.new(0.48, 1.25, 0.24), CFrame.new(sx * 1.98, gy, 0), Color3.fromRGB(12, 8, 10), Enum.Material.Plastic)
	end)
	-- Curved Demon Horns extending outward & upward!
	mirZ(mdl, function(sz, tz)
		part(mdl, "HornA_" .. tz, Vector3.new(1.38, 1.55, 2.65), CFrame.new(0, gy + 0.35, sz * 2.55) * CFrame.Angles(sz * math.rad(-22), 0, 0), bronze, Enum.Material.Metal)
		wedge(mdl, "HornTip_" .. tz, Vector3.new(1.08, 1.45, 3.25), CFrame.new(0, gy + 2.35, sz * 4.25) * CFrame.Angles(sz * math.rad(-58), if sz < 0 then math.rad(180) else 0, 0), hellIron, Enum.Material.Metal)
		wedge(mdl, "HornSub_" .. tz, Vector3.new(0.88, 1.05, 2.15), CFrame.new(0, gy - 1.15, sz * 3.15) * CFrame.Angles(sz * math.rad(32), if sz < 0 then math.rad(180) else 0, 0), obsidian, Enum.Material.Metal)
	end)

	-- Massive Jagged Serrated Obsidian-Crimson Blade with Glowing Molten Hell-Runes!
	part(mdl, "BladeBody", Vector3.new(1.05, 14.8, 4.45), CFrame.new(0, 12.6, 0), obsidian, Enum.Material.Metal)
	part(mdl, "BladeCenter", Vector3.new(1.18, 13.8, 2.25), CFrame.new(0, 12.8, 0), crimson, Enum.Material.Plastic)
	for i, yp in ipairs({ 8.8, 11.4, 14.0, 16.6, 19.0 }) do
		addRuneGlyph(mdl, "HellRune_" .. i, 0.66, yp, 0, 1.45, i, magmaNeon)
	end
	mirZ(mdl, function(sz, tz)
		for k = 1, 4 do
			local sy = 7.4 + (k - 1) * 3.2
			wedge(mdl, "Serr_" .. tz .. "_" .. k, Vector3.new(0.62, 2.55, 1.45),
				CFrame.new(0, sy, sz * 2.55) * (if sz > 0 then CFrame.Angles(0, math.rad(180), 0) else CFrame.identity), crimson, Enum.Material.Metal)
		end
	end)
	addBladeTip(mdl, "HellTip", 0.86, 5.2, 2.65, 20.0, crimson, Enum.Material.Metal)
	addBladeTip(mdl, "HellTipCore", 1.06, 3.8, 1.25, 20.0, magmaNeon, Enum.Material.Neon)
	return 5.0, 25.2, 1.25
end

-- #15 BONE DRAGONBLADE (dragonSword.webp): Clawed bone pommel + amber gem, 3D roaring bone dragon skull guard, overlapping bone dragon-scale greatsword!
BUILDERS.DragonSword = function(mdl)
	local bone = Color3.fromRGB(224, 204, 162)
	local boneDark = Color3.fromRGB(168, 144, 106)
	local steel = Color3.fromRGB(78, 80, 88)
	local redGrip = Color3.fromRGB(122, 46, 44)
	local amber = Color3.fromRGB(255, 184, 42)

	-- 3-Clawed Bone Pommel clutching Glowing Amber Gem!
	part(mdl, "PomHub", Vector3.new(1.75, 1.85, 1.95), CFrame.new(0, -3.7, 0), bone, Enum.Material.Plastic)
	addFaceGem(mdl, "PomAmber", 0.96, -3.7, 0, 1.15, boneDark, amber)
	for _, zOff in ipairs({ -1.25, 0, 1.25 }) do
		wedge(mdl, "Claw_" .. zOff, Vector3.new(0.68, 1.85, 0.78), CFrame.new(0, -5.2, zOff) * CFrame.Angles(math.rad(180), 0, 0), bone, Enum.Material.Plastic)
	end

	addWrappedGrip(mdl, -2.5, 2.5, 1.55, Color3.fromRGB(74, 28, 28), redGrip, 5, Color3.fromRGB(186, 174, 152))

	-- Swept Bone Wing Crossguard + 3D SCULPTED ROARING BONE DRAGON SKULL!
	local gy = 4.6
	mirZ(mdl, function(sz, tz)
		part(mdl, "BoneGuard_" .. tz, Vector3.new(1.25, 1.45, 2.95), CFrame.new(0, gy - 0.35, sz * 2.55) * CFrame.Angles(sz * math.rad(-18), 0, 0), bone, Enum.Material.Plastic)
		wedge(mdl, "BoneHorn_" .. tz, Vector3.new(0.95, 1.85, 2.45), CFrame.new(0, gy + 1.35, sz * 4.05) * CFrame.Angles(sz * math.rad(-42), if sz < 0 then math.rad(180) else 0, 0), bone, Enum.Material.Plastic)
	end)
	-- Sculpted 3D Dragon Skull biting the blade!
	part(mdl, "DragCranium", Vector3.new(2.55, 2.85, 2.85), CFrame.new(0, gy + 0.55, 0.25), bone, Enum.Material.Plastic)
	part(mdl, "DragSnout", Vector3.new(1.95, 1.95, 2.45), CFrame.new(0, gy + 2.35, -0.55) * CFrame.Angles(math.rad(22), 0, 0), bone, Enum.Material.Plastic)
	part(mdl, "DragJaw", Vector3.new(1.75, 1.15, 2.35), CFrame.new(0, gy + 1.55, 1.25) * CFrame.Angles(math.rad(-26), 0, 0), boneDark, Enum.Material.Plastic)
	-- Glowing Amber Dragon Eyes + Swept Back Cheek Horns!
	mirX(mdl, function(sx, tx)
		ball(mdl, "DragEye_" .. tx, 0.72, CFrame.new(sx * 1.28, gy + 1.15, -0.35), amber, Enum.Material.Neon)
		wedge(mdl, "SkullHorn_" .. tx, Vector3.new(0.55, 2.45, 0.72), CFrame.new(sx * 1.15, gy - 0.85, 1.65) * CFrame.Angles(math.rad(145), 0, sx * math.rad(-18)), boneDark, Enum.Material.Plastic)
	end)

	-- Dark Steel Broadblade clad in Layered Overlapping 3D Bone Dragon Scales & Dorsal Spikes!
	part(mdl, "BladeSteel", Vector3.new(0.95, 14.8, 4.15), CFrame.new(0, 13.4, 0), steel, Enum.Material.Metal)
	for i = 1, 7 do
		local sy = 7.4 + (i - 1) * 1.95
		local sw = 2.65 - (i - 1) * 0.14
		part(mdl, "ScaleRow_" .. i, Vector3.new(1.42, 1.65, sw), CFrame.new(0, sy, 0) * CFrame.Angles(math.rad(8), 0, 0), if i % 2 == 0 then bone else boneDark, Enum.Material.Plastic)
		-- Serrated bone dorsal teeth along both edges!
		mirZ(mdl, function(sz, tz)
			wedge(mdl, "Tooth_" .. tz .. "_" .. i, Vector3.new(0.52, 1.15, 0.95),
				CFrame.new(0, sy, sz * (2.25 - (i - 1) * 0.05)) * (if sz > 0 then CFrame.Angles(0, math.rad(180), 0) else CFrame.identity), bone, Enum.Material.Plastic)
		end)
	end
	addBladeTip(mdl, "BoneTip", 0.88, 5.2, 2.35, 20.8, bone, Enum.Material.Plastic)
	addBladeTip(mdl, "SteelTip", 1.08, 3.6, 1.25, 20.8, steel, Enum.Material.Metal)
	return 5.5, 26.0, 1.30
end

-- #16 PHOENIX GREATAXE (phoenixAxe.webp): Golden claw pommel, crimson wrap, ruby housing, twin blazing crimson-gold blades crowned by sweeping fiery Phoenix wings!
BUILDERS.PhoenixAxe = function(mdl)
	local gold = Color3.fromRGB(248, 194, 52)
	local crimson = Color3.fromRGB(204, 38, 32)
	local flameOrange = Color3.fromRGB(255, 124, 24)
	local flameYellow = Color3.fromRGB(255, 224, 72)
	local ruby = Color3.fromRGB(255, 42, 72)

	-- Golden Phoenix Talon Claw Pommel!
	cylY(mdl, "PomBand", 1.45, 2.15, CFrame.new(0, -3.5, 0), gold, Enum.Material.Metal)
	for _, zOff in ipairs({ -1.15, 0, 1.15 }) do
		wedge(mdl, "Talon_" .. zOff, Vector3.new(0.68, 2.25, 0.85), CFrame.new(0, -5.25, zOff) * CFrame.Angles(math.rad(180), 0, 0), gold, Enum.Material.Metal)
	end

	addWrappedGrip(mdl, -2.5, 4.4, 1.56, Color3.fromRGB(96, 22, 22), Color3.fromRGB(142, 34, 32), 6)
	cylY(mdl, "UpperShaft", 6.8, 1.65, CFrame.new(0, 8.2, 0), gold, Enum.Material.Metal)
	cylY(mdl, "MidRing", 1.25, 2.25, CFrame.new(0, 4.8, 0), gold, Enum.Material.Metal)
	cylY(mdl, "NeckRing", 1.55, 2.45, CFrame.new(0, 11.4, 0), gold, Enum.Material.Metal)

	-- Ruby-Studded Golden Axe Housing + Golden Spear Finial
	local hy = 15.2
	part(mdl, "GoldHouse", Vector3.new(2.35, 5.2, 2.75), CFrame.new(0, hy, 0), gold, Enum.Material.Metal)
	addFaceGem(mdl, "PhoenixRuby", 1.24, hy, 0, 1.95, gold, ruby)
	addBladeTip(mdl, "Finial", 1.18, 3.8, 1.25, hy + 2.55, gold, Enum.Material.Metal)

	-- Twin Blazing Crimson-Gold Crescent Axe Blades + Sweeping Fiery Phoenix Wings!
	mirZ(mdl, function(sz, tz)
		-- Lower Crimson-Gold Axe Blade
		part(mdl, "AxeBody_" .. tz, Vector3.new(0.84, 5.2, 4.6), CFrame.new(0, hy - 1.35, sz * 3.85), crimson, Enum.Material.Metal)
		addRuneGlyph(mdl, "FireRune_" .. tz, 0.52, hy - 1.35, sz * 3.85, 1.35, 2, flameYellow)
		part(mdl, "AxeGoldEdge_" .. tz, Vector3.new(0.46, 5.4, 1.15), CFrame.new(0, hy - 1.45, sz * 6.55) * CFrame.Angles(sz * math.rad(12), 0, 0), flameYellow, Enum.Material.Neon)
		wedge(mdl, "AxeBotHorn_" .. tz, Vector3.new(0.68, 3.1, 3.6), CFrame.new(0, hy - 4.45, sz * 4.85) * CFrame.Angles(math.rad(180), if sz < 0 then 0 else math.rad(180), 0), gold, Enum.Material.Metal)
		-- Sweeping Fiery Multi-Layered Phoenix Feathered Wings crowning BOTH sides!
		addWing(mdl, "PhoeWing_" .. tz, sz, hy + 1.85, sz * 1.45, 1.55, flameOrange, gold, flameYellow, 6)
	end)
	return 11.2, 22.8, 1.40
end

-- #17 SUNFORGED HAMMER (goldenHammer.webp): Silver-gold ringed shaft, massive solid-gold beveled warhammer head with embossed 3D Sunburst Emblems!
BUILDERS.GoldenHammer = function(mdl)
	local silver = Color3.fromRGB(184, 194, 210)
	local gold = Color3.fromRGB(252, 198, 44)
	local goldBright = Color3.fromRGB(255, 234, 108)
	local leather = Color3.fromRGB(128, 74, 34)

	addSpikedPommel(mdl, -4.4, 2.75, gold)
	cylY(mdl, "SilverShaft", 16.5, 1.68, CFrame.new(0, 4.2, 0), silver, Enum.Material.Metal)
	cylY(mdl, "LeatherPatch", 2.4, 1.78, CFrame.new(0, 0.2, 0), leather, Enum.Material.Plastic)
	for i, yp in ipairs({ -1.2, 1.6, 5.2, 8.6, 11.4 }) do
		cylY(mdl, "GoldRing_" .. i, 1.15, 2.38, CFrame.new(0, yp, 0), gold, Enum.Material.Metal)
		addFaceRivets(mdl, "GRingRiv_" .. i, 1.22, yp, 0, 0.46, goldBright)
	end

	-- Colossal Solid-Gold Beveled Warhammer Head!
	local hy = 15.6
	part(mdl, "GoldHead", Vector3.new(5.45, 6.25, 11.8), CFrame.new(0, hy, 0), gold, Enum.Material.Metal)
	mirZ(mdl, function(sz, tz)
		part(mdl, "EndBand_" .. tz, Vector3.new(5.85, 6.65, 1.85), CFrame.new(0, hy, sz * 4.45), gold, Enum.Material.Metal)
		for _, yOff in ipairs({ -2.0, 0, 2.0 }) do
			addFaceRivets(mdl, "EndRiv_" .. tz .. "_" .. yOff, 3.0, hy + yOff, sz * 4.45, 0.68, goldBright)
		end
		part(mdl, "EndFace_" .. tz, Vector3.new(4.75, 5.45, 1.35), CFrame.new(0, hy, sz * 5.95), goldBright, Enum.Material.Metal)
	end)

	-- EMBOSSED 3D RADIANT 8-POINT SUNBURST EMBLEM ON BOTH FACES!
	mirX(mdl, function(sx, tx)
		cylX(mdl, "SunDisc_" .. tx, 0.65, 2.75, CFrame.new(sx * 2.86, hy, 0), goldBright, Enum.Material.Neon)
		for r = 0, 7 do
			local ang = r * (math.pi / 4)
			local ry = math.cos(ang) * 1.95
			local rz = math.sin(ang) * 1.95
			wedge(mdl, "SunRay_" .. tx .. "_" .. r, Vector3.new(0.48, 1.35, 0.72),
				CFrame.new(sx * 2.82, hy + ry, rz) * CFrame.Angles(-ang, 0, 0), goldBright, Enum.Material.Neon)
		end
		-- 4 corner gold studs
		for _, off in ipairs({ {-2.0, -2.5}, {-2.0, 2.5}, {2.0, -2.5}, {2.0, 2.5} }) do
			ball(mdl, "FaceRiv_" .. tx .. "_" .. off[1] .. "_" .. off[2], 0.74, CFrame.new(sx * 2.82, hy + off[1], off[2]), goldBright, Enum.Material.Metal)
		end
	end)

	-- Top Golden Crown Spike
	cylY(mdl, "TopCollar", 1.25, 2.95, CFrame.new(0, hy + 3.55, 0), gold, Enum.Material.Metal)
	addBladeTip(mdl, "TopSpike", 1.45, 3.8, 1.05, hy + 4.05, goldBright, Enum.Material.Neon)
	return 11.4, 23.4, 1.55
end

-- #18 GOLD DRAGONBLADE (goldDragonSword.webp): Spiked diamond gold pommel, 3D golden horned dragon head + spread dragon-bat wings, ruby gems, void-steel rune broadblade!
BUILDERS.GoldDragonSword = function(mdl)
	local gold = Color3.fromRGB(248, 192, 48)
	local goldBright = Color3.fromRGB(255, 232, 112)
	local voidSteel = Color3.fromRGB(38, 34, 58)
	local crimson = Color3.fromRGB(132, 34, 42)
	local ruby = Color3.fromRGB(255, 48, 82)

	addSpikedPommel(mdl, -4.2, 2.65, gold, Color3.fromRGB(218, 242, 255))
	addWrappedGrip(mdl, -2.5, 2.6, 1.58, Color3.fromRGB(78, 22, 26), crimson, 4, gold)

	-- 3D GOLDEN HORNED DRAGON HEAD + HUGE SPREAD DRAGON-BAT WINGS CROSSGUARD!
	local gy = 4.6
	part(mdl, "DragHead", Vector3.new(2.75, 3.15, 3.05), CFrame.new(0, gy + 0.35, 0), gold, Enum.Material.Metal)
	part(mdl, "DragSnout", Vector3.new(2.05, 1.85, 2.25), CFrame.new(0, gy + 1.85, 0), gold, Enum.Material.Metal)
	mirX(mdl, function(sx, tx)
		ball(mdl, "DragEye_" .. tx, 0.72, CFrame.new(sx * 1.42, gy + 0.75, -0.55), goldBright, Enum.Material.Neon)
		ball(mdl, "DragEyeB_" .. tx, 0.72, CFrame.new(sx * 1.42, gy + 0.75, 0.55), goldBright, Enum.Material.Neon)
		wedge(mdl, "DragHorn_" .. tx, Vector3.new(0.58, 2.75, 0.72), CFrame.new(sx * 1.25, gy + 2.45, 0) * CFrame.Angles(0, 0, sx * math.rad(-24)), goldBright, Enum.Material.Metal)
	end)
	-- Spread Bat/Dragon Wings on BOTH sides (-Z and +Z)!
	mirZ(mdl, function(sz, tz)
		part(mdl, "WingArm_" .. tz, Vector3.new(0.95, 1.05, 4.85), CFrame.new(0, gy + 1.65, sz * 3.55) * CFrame.Angles(sz * math.rad(-22), 0, 0), gold, Enum.Material.Metal)
		wedge(mdl, "WingClaw_" .. tz, Vector3.new(0.75, 1.45, 1.25), CFrame.new(0, gy + 3.15, sz * 5.65) * (if sz < 0 then CFrame.Angles(0, math.rad(180), 0) else CFrame.identity), goldBright, Enum.Material.Metal)
		part(mdl, "WingWebA_" .. tz, Vector3.new(0.45, 3.65, 3.85), CFrame.new(0, gy - 0.15, sz * 3.75) * CFrame.Angles(sz * math.rad(-14), 0, 0), Color3.fromRGB(224, 162, 42), Enum.Material.Plastic)
		wedge(mdl, "WingTip_" .. tz, Vector3.new(0.45, 2.85, 2.85), CFrame.new(0, gy - 2.45, sz * 5.25) * CFrame.Angles(math.rad(180), if sz < 0 then 0 else math.rad(180), 0), gold, Enum.Material.Metal)
	end)

	-- Royal Void-Steel Broadblade framed in Gold + Central Golden Dragon Spine + Twin Rubies + Glowing Golden Runes!
	part(mdl, "BladeVoid", Vector3.new(0.98, 16.2, 4.85), CFrame.new(0, 13.8, 0), voidSteel, Enum.Material.Metal)
	part(mdl, "GoldSpine", Vector3.new(1.24, 13.2, 0.92), CFrame.new(0, 13.2, 0), gold, Enum.Material.Metal)
	addFaceGem(mdl, "BaseRuby", 0.72, 7.6, 0, 1.85, gold, ruby)
	addFaceGem(mdl, "TopRuby", 0.72, 19.6, 0, 1.85, gold, ruby)
	-- Dual rows of glowing golden draconic runes!
	for i, yp in ipairs({ 10.2, 12.6, 15.0, 17.4 }) do
		addRuneGlyph(mdl, "DRuneF_" .. i, 0.56, yp, -1.45, 1.12, i, goldBright)
		addRuneGlyph(mdl, "DRuneB_" .. i, 0.56, yp, 1.45, 1.12, i + 2, goldBright)
	end
	mirZ(mdl, function(sz, tz)
		part(mdl, "GoldEdge_" .. tz, Vector3.new(0.68, 16.4, 0.98), CFrame.new(0, 13.8, sz * 2.75), gold, Enum.Material.Metal)
	end)
	addBladeTip(mdl, "TipGold", 0.86, 5.6, 3.24, 21.9, gold, Enum.Material.Metal)
	addBladeTip(mdl, "TipVoid", 1.06, 4.0, 1.85, 21.9, voidSteel, Enum.Material.Metal)
	return 5.5, 27.6, 1.70
end

-- #19 NEBULA SCYTHE (nebulaScythe.webp): Hooked void pommel with glowing amethyst gem, spiral shaft with 4 gold-studded rings, starry cosmic crescent!
BUILDERS.NebulaScythe = function(mdl)
	local voidDark = Color3.fromRGB(36, 32, 52)
	local iron = Color3.fromRGB(82, 78, 108)
	local gold = Color3.fromRGB(228, 172, 72)
	local nebulaDeep = Color3.fromRGB(84, 34, 168)
	local nebulaBright = Color3.fromRGB(196, 84, 255)
	local starCyan = Color3.fromRGB(142, 236, 255)

	-- Hooked void pommel with glowing purple jewel
	part(mdl, "PomHook", Vector3.new(1.35, 2.65, 2.45), CFrame.new(0, -4.6, -0.45), voidDark, Enum.Material.Metal)
	wedge(mdl, "PomTip", Vector3.new(1.12, 2.15, 2.45), CFrame.new(0, -5.15, -2.25) * CFrame.Angles(math.rad(-26), math.rad(180), 0), iron, Enum.Material.Metal)
	addFaceGem(mdl, "PomNebGem", 0.74, -4.6, -0.35, 1.05, iron, nebulaBright)

	-- Spiral-wrapped obsidian shaft with 4 gold-studded rings!
	cylY(mdl, "Shaft", 22.8, 1.48, CFrame.new(0, 7.2, 0), voidDark, Enum.Material.Metal)
	addWrappedGrip(mdl, -3.0, 2.2, 1.62, voidDark, Color3.fromRGB(64, 48, 92), 5)
	addWrappedGrip(mdl, 7.2, 12.6, 1.62, voidDark, Color3.fromRGB(64, 48, 92), 5)
	for i, yp in ipairs({ -3.1, 2.4, 7.1, 12.8 }) do
		cylY(mdl, "GoldBand_" .. i, 1.05, 2.12, CFrame.new(0, yp, 0), gold, Enum.Material.Metal)
		addFaceRivets(mdl, "NRiv_" .. i, 1.08, yp, 0, 0.42, Color3.fromRGB(255, 224, 122))
	end

	-- Heavy 3-rivet void-iron scythe socket
	part(mdl, "Socket", Vector3.new(2.25, 5.8, 2.55), CFrame.new(0, 16.4, 0), iron, Enum.Material.Metal)
	for i, yp in ipairs({ 14.6, 16.4, 18.2 }) do
		addFaceRivets(mdl, "SRiv_" .. i, 1.18, yp, 0, 0.62, Color3.fromRGB(162, 158, 198))
	end
	cylY(mdl, "TopCap", 1.25, 1.78, CFrame.new(0, 19.6, 0), voidDark, Enum.Material.Metal)

	-- Huge Sweeping Continuous Cosmic Nebula Starry Crescent Blade (-Z)!
	local segs = {
		{ y = 17.8, z = -2.6,  pitch = 10,  len = 5.0, h = 3.15 },
		{ y = 18.0, z = -6.3,  pitch = -12, len = 5.2, h = 2.85 },
		{ y = 16.7, z = -9.6,  pitch = -34, len = 5.0, h = 2.30 },
		{ y = 14.3, z = -12.1, pitch = -56, len = 4.5, h = 1.65 },
	}
	for i, s in ipairs(segs) do
		local cf = CFrame.new(0, s.y, s.z) * CFrame.Angles(math.rad(s.pitch), 0, 0)
		part(mdl, "NebBody_" .. i, Vector3.new(0.78, s.h, s.len), cf, nebulaDeep, Enum.Material.Plastic)
		part(mdl, "NebCore_" .. i, Vector3.new(0.92, s.h * 0.42, s.len * 0.90), cf, nebulaBright, Enum.Material.Neon)
		part(mdl, "NebEdge_" .. i, Vector3.new(0.38, s.h * 0.36, s.len * 1.02), cf * CFrame.new(0, s.h * 0.42, 0), Color3.fromRGB(246, 206, 255), Enum.Material.Neon)
		-- Sparkling cyan cosmic stars embedded along the nebula!
		mirX(mdl, function(sx, tx)
			ball(mdl, "Star_" .. i .. "_" .. tx, 0.46, cf * CFrame.new(sx * 0.52, (if i % 2 == 0 then 0.35 else -0.35), 0.4), starCyan, Enum.Material.Neon)
		end)
	end
	addSharpSpike(mdl, "NebPoint", Vector3.new(0, 12.8, -13.1), Vector3.new(0, -0.82, -0.57), 4.8, 1.55, nebulaBright, Enum.Material.Neon)
	addSharpSpike(mdl, "NebBackHook", Vector3.new(0, 16.8, 1.25), Vector3.new(0, -0.52, 0.85), 4.8, 1.75, nebulaBright, Enum.Material.Neon)
	return 12.8, 20.6, 1.85
end

-- #20 CHRONO TIMEBLADE (timeSword.webp): Golden cage HOURGLASS pommel, giant interlocking GOLDEN CLOCKWORK GEAR crossguard with second glowing HOURGLASS, azure clockwork astral blade!
BUILDERS.TimeSword = function(mdl)
	local gold = Color3.fromRGB(252, 202, 58)
	local goldDark = Color3.fromRGB(204, 148, 32)
	local navy = Color3.fromRGB(48, 78, 134)
	local astralBlue = Color3.fromRGB(58, 136, 212)
	local chronoCyan = Color3.fromRGB(118, 238, 255)
	local sandGold = Color3.fromRGB(255, 224, 108)

	-- 1) GOLDEN CAGE POMMEL ENCLOSING A GLOWING HOURGLASS!
	cylY(mdl, "PomBotCap", 0.95, 2.55, CFrame.new(0, -6.2, 0), gold, Enum.Material.Metal)
	cylY(mdl, "PomTopCap", 1.05, 2.45, CFrame.new(0, -2.6, 0), gold, Enum.Material.Metal)
	-- 4 golden cage bars
	for _, off in ipairs({ {0.95, 0}, {-0.95, 0}, {0, 0.95}, {0, -0.95} }) do
		cylY(mdl, "CageBar_" .. off[1] .. "_" .. off[2], 3.4, 0.34, CFrame.new(off[1], -4.4, off[2]), gold, Enum.Material.Metal)
	end
	-- Hourglass glass & glowing golden sand cones inside pommel!
	cylY(mdl, "PomGlass", 3.1, 1.55, CFrame.new(0, -4.4, 0), chronoCyan, Enum.Material.Glass, 0.55)
	wedge(mdl, "SandTopA", Vector3.new(1.05, 1.25, 0.52), CFrame.new(0, -3.65, -0.26) * CFrame.Angles(math.rad(180), 0, 0), sandGold, Enum.Material.Neon)
	wedge(mdl, "SandTopB", Vector3.new(1.05, 1.25, 0.52), CFrame.new(0, -3.65, 0.26) * CFrame.Angles(math.rad(180), math.rad(180), 0), sandGold, Enum.Material.Neon)
	wedge(mdl, "SandBotA", Vector3.new(1.15, 1.25, 0.58), CFrame.new(0, -5.15, -0.29) * CFrame.Angles(0, math.rad(180), 0), sandGold, Enum.Material.Neon)
	wedge(mdl, "SandBotB", Vector3.new(1.15, 1.25, 0.58), CFrame.new(0, -5.15, 0.29), sandGold, Enum.Material.Neon)

	-- Blue wrapped hilt
	addWrappedGrip(mdl, -2.0, 2.2, 1.62, Color3.fromRGB(32, 54, 98), navy, 4)

	-- 2) GIANT INTERLOCKING GOLDEN CLOCKWORK GEAR CROSSGUARD + CENTRAL HOURGLASS BEZEL!
	local gy = 4.6
	-- Main large golden clockwork gear wheel (12 gear teeth!)
	cylX(mdl, "MainGearRim", 0.72, 6.8, CFrame.new(0, gy, 0), goldDark, Enum.Material.Metal)
	cylX(mdl, "MainGearHub", 1.35, 3.85, CFrame.new(0, gy, 0), gold, Enum.Material.Metal)
	for t = 0, 11 do
		local ang = t * (math.pi / 6)
		local ty = math.cos(ang) * 3.65
		local tz = math.sin(ang) * 3.65
		part(mdl, "GearTooth_" .. t, Vector3.new(0.76, 0.92, 0.82), CFrame.new(0, gy + ty, tz) * CFrame.Angles(-ang, 0, 0), gold, Enum.Material.Metal)
	end
	-- Secondary smaller offset gear wheel!
	cylX(mdl, "SubGear", 0.55, 3.25, CFrame.new(0, gy + 2.4, -1.85), goldDark, Enum.Material.Metal)
	-- Crossguard golden bars extending through gear
	part(mdl, "GuardBar", Vector3.new(1.42, 1.35, 8.8), CFrame.new(0, gy, 0), gold, Enum.Material.Metal)
	mirZ(mdl, function(sz, tz)
		part(mdl, "GuardTipDia_" .. tz, Vector3.new(1.48, 1.75, 1.75), CFrame.new(0, gy, sz * 4.55) * CFrame.Angles(math.rad(45), 0, 0), gold, Enum.Material.Metal)
		addFaceRivets(mdl, "GTRiv_" .. tz, 0.78, gy, sz * 4.55, 0.52, sandGold)
	end)
	-- Central Glowing Aqua Glass Dial + Miniature Hourglass on BOTH faces!
	mirX(mdl, function(sx, tx)
		cylX(mdl, "DialGlow_" .. tx, 0.35, 2.75, CFrame.new(sx * 0.78, gy, 0), chronoCyan, Enum.Material.Neon)
		wedge(mdl, "HGTop_" .. tx, Vector3.new(0.28, 1.05, 0.92), CFrame.new(sx * 0.98, gy + 0.55, 0) * CFrame.Angles(math.rad(180), 0, 0), sandGold, Enum.Material.Neon)
		wedge(mdl, "HGBot_" .. tx, Vector3.new(0.28, 1.05, 0.92), CFrame.new(sx * 0.98, gy - 0.55, 0), sandGold, Enum.Material.Neon)
	end)

	-- 3) AZURE CELESTIAL CLOCKWORK BLADE FRAMED IN BEVELED GOLD!
	part(mdl, "BladeAstral", Vector3.new(0.92, 16.5, 4.15), CFrame.new(0, 14.5, 0), astralBlue, Enum.Material.Metal)
	addFaceGem(mdl, "BladeChronoDia", 0.58, 8.6, 0, 2.05, gold, chronoCyan)
	-- Embedded 3D Golden Clockwork Gears & Celestial Arcs inside the Azure Blade!
	for i, cfg in ipairs({ { y = 12.2, z = -0.85, d = 2.45 }, { y = 15.8, z = 0.72, d = 2.75 }, { y = 19.2, z = -0.55, d = 2.05 } }) do
		cylX(mdl, "BladeGear_" .. i, 1.14, cfg.d, CFrame.new(0, cfg.y, cfg.z), gold, Enum.Material.Metal)
		cylX(mdl, "BladeGearCore_" .. i, 1.24, cfg.d * 0.48, CFrame.new(0, cfg.y, cfg.z), chronoCyan, Enum.Material.Neon)
	end
	part(mdl, "ChronoStreak", Vector3.new(1.12, 13.8, 0.36), CFrame.new(0, 15.2, 0), chronoCyan, Enum.Material.Neon)
	mirZ(mdl, function(sz, tz)
		part(mdl, "GoldFrame_" .. tz, Vector3.new(0.76, 16.8, 0.88), CFrame.new(0, 14.5, sz * 2.38), gold, Enum.Material.Metal)
	end)
	addBladeTip(mdl, "TipGold", 0.84, 5.6, 2.82, 22.8, gold, Enum.Material.Metal)
	addBladeTip(mdl, "TipAstral", 1.04, 4.0, 1.55, 22.8, chronoCyan, Enum.Material.Neon)
	return 5.0, 28.4, 2.00
end

-- =========================================================================
-- PUBLIC API: BuildFresh (4x -> 0.25x + Aura VFX) & Zero-Lag Template Build()
-- =========================================================================
local runtimeCache: { [string]: Model } = {}

function WeaponModels.BuildFresh(weaponId: string): Model?
	local w = Constants.WEAPONS[weaponId]
	if not w or w.Shape == "Fist" then
		return nil
	end
	HeroKit.Rig.EnsureStudMaterials()

	local builder = BUILDERS[weaponId] or BUILDERS.IronSword
	local mdl = Instance.new("Model")
	mdl.Name = "Weapon3D_" .. weaponId
	mdl:SetAttribute("WeaponId", weaponId)

	-- Invisible PrimaryPart Grip centered at origin (0,0,0) at 4x scale!
	local grip = Instance.new("Part")
	grip.Name = "Grip"
	grip.Size = Vector3.new(1.2, 4.0, 1.2)
	grip.CFrame = CFrame.identity
	grip.Transparency = 1
	grip.Anchored = true
	grip.CanCollide = false
	grip.CanQuery = false
	grip.CanTouch = false
	grip.Massless = true
	grip.CastShadow = false
	grip.Parent = mdl
	mdl.PrimaryPart = grip

	-- Build intricate 4x geometry!
	local fxBot4x, fxTop4x, intensity = builder(mdl)

	-- Scale entire model cleanly to 0.25x while keeping 0.25-stud MaterialVariant crisp & uniform!
	mdl:ScaleTo(0.25)
	mdl:PivotTo(CFrame.identity)

	-- Attach swirling elemental aura VFX (wisps + rising embers + swing trail + PointLight)!
	attachWeaponAuraVFX(mdl, grip, w, fxBot4x, fxTop4x, intensity)

	return mdl
end

function WeaponModels.Build(weaponId: string): Model?
	local w = Constants.WEAPONS[weaponId]
	if not w or w.Shape == "Fist" then
		return nil
	end
	HeroKit.Rig.EnsureStudMaterials()

	local tplFolder = ReplicatedStorage:FindFirstChild("WeaponTemplates")
	local sourceTpl: Model? = nil
	if tplFolder then
		local found = tplFolder:FindFirstChild(weaponId)
		if found and found:IsA("Model") then
			sourceTpl = found
		end
	end

	if not sourceTpl then
		sourceTpl = runtimeCache[weaponId]
		if not sourceTpl then
			sourceTpl = WeaponModels.BuildFresh(weaponId)
			if sourceTpl then
				runtimeCache[weaponId] = sourceTpl
			end
		end
	end

	if not sourceTpl then return nil end
	local clone = sourceTpl:Clone()
	clone.Name = "Weapon3D_" .. weaponId
	clone:PivotTo(CFrame.identity)
	return clone
end

function WeaponModels.MountViewport(parent: Instance, weaponId: string, zIndex: number?): ViewportFrame?
	local mdl = WeaponModels.Build(weaponId)
	if not mdl then return nil end
	-- Strip heavy ParticleEmitters / Trails inside 2D ViewportFrames (they don't render in Viewports)
	for _, d in ipairs(mdl:GetDescendants()) do
		if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("PointLight") then
			d:Destroy()
		end
	end

	local vp = Instance.new("ViewportFrame")
	vp.Name = "WeaponViewport_" .. weaponId
	vp.Size = UDim2.fromScale(1, 1)
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(205, 215, 232)
	vp.LightColor = Color3.fromRGB(255, 252, 240)
	vp.LightDirection = Vector3.new(-0.6, -1.0, -0.7)
	vp.ZIndex = zIndex or 10
	vp.Parent = parent

	local wm = Instance.new("WorldModel")
	wm.Parent = vp
	mdl.Parent = wm

	local bbCF, bbSize = mdl:GetBoundingBox()
	local center = bbCF.Position
	mdl:PivotTo(CFrame.Angles(math.rad(-24), math.rad(18), 0) * CFrame.new(-center))
	local maxDim = math.max(bbSize.X, bbSize.Y, bbSize.Z)

	local cam = Instance.new("Camera")
	cam.FieldOfView = 36
	cam.CFrame = CFrame.lookAt(Vector3.new(maxDim * 1.42, maxDim * 0.14, maxDim * 0.45), Vector3.new(0, 0, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam
	return vp
end

return WeaponModels
