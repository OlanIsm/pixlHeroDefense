--!strict

-- Bespoke Classic-Stud 3D Monster Model Engine for all 10 Biomes!
-- 10 Biomes x 3 Tiers (Minion, MiniBoss, Boss) = 30 unique, handcrafted classic-stud 3D monsters!
--  * Built using Cylinders, Wedges, CornerWedges, Spheres, glowing Neon cores/eyes, weapons, horns, wings & crowns.
--  * Pre-baked into ReplicatedStorage.EnemyTemplates for <0.3ms zero-lag server spawning!
--  * Every model has PrimaryPart = Root (centered at Y = halfH) and attribute "HalfHeight" + "HeadHeight" for exact path grounding & HP bars!

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Biomes = require(script.Parent.Biomes)

local EnemyModels = {}

export type EnemyArchetype = "Normal" | "Swift" | "Tank" | "Elite" | "MiniBoss" | "Boss"

-- Helper to apply classic Roblox stud top/bottom surfaces cleanly
local function applyClassicStuds(p: BasePart, isStud: boolean)
	if isStud then
		p.Material = Enum.Material.Plastic
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Inlet
	else
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
	end
end

-- Local builder context: builds around local floor origin (0, 0, 0), facing -Z, scaled by `scale`!
type BuilderCtx = {
	Model: Model,
	Scale: number,
	Root: Part,
	MaxY: number,
	Add: (self: BuilderCtx, name: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?, shape: Enum.PartType?, transp: number?) -> Part,
	Wedge: (self: BuilderCtx, name: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?) -> WedgePart,
	Cyl: (self: BuilderCtx, name: string, len: number, diaY: number, diaZ: number, cf: CFrame, col: Color3, mat: Enum.Material?) -> Part,
	Ball: (self: BuilderCtx, name: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?, transp: number?) -> Part,
}

local function createCtx(name: string, scale: number, rootY: number): BuilderCtx
	local mdl = Instance.new("Model")
	mdl.Name = name

	-- Invisible collision-free Root at exact center height so PivotTo & LookAt work cleanly!
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(2.0, 2.0, 2.0) * scale
	root.CFrame = CFrame.new(0, rootY * scale, 0)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CastShadow = false
	root.Parent = mdl
	mdl.PrimaryPart = root

	local ctx = {
		Model = mdl,
		Scale = scale,
		Root = root,
		MaxY = rootY + 1.0,
	} :: any

	local function registerPart(p: BasePart, localYTop: number)
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = mdl
		if localYTop > ctx.MaxY then
			ctx.MaxY = localYTop
		end
	end

	function ctx:Add(pName: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?, shape: Enum.PartType?, transp: number?): Part
		local p = Instance.new("Part")
		p.Name = pName
		if shape then p.Shape = shape end
		p.Size = size * scale
		local pos = cf.Position * scale
		p.CFrame = CFrame.new(pos) * (cf - cf.Position)
		p.Color = col
		p.Transparency = transp or 0
		if mat then
			p.Material = mat
			applyClassicStuds(p, mat == Enum.Material.Plastic)
		else
			applyClassicStuds(p, true)
		end
		registerPart(p, cf.Position.Y + size.Y * 0.5)
		return p
	end

	function ctx:Wedge(pName: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?): WedgePart
		local p = Instance.new("WedgePart")
		p.Name = pName
		p.Size = size * scale
		local pos = cf.Position * scale
		p.CFrame = CFrame.new(pos) * (cf - cf.Position)
		p.Color = col
		if mat then
			p.Material = mat
			applyClassicStuds(p, mat == Enum.Material.Plastic)
		else
			applyClassicStuds(p, true)
		end
		registerPart(p, cf.Position.Y + size.Y * 0.5)
		return p
	end

	function ctx:Cyl(pName: string, len: number, diaY: number, diaZ: number, cf: CFrame, col: Color3, mat: Enum.Material?): Part
		return ctx:Add(pName, Vector3.new(len, diaY, diaZ), cf, col, mat, Enum.PartType.Cylinder)
	end

	function ctx:Ball(pName: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?, transp: number?): Part
		return ctx:Add(pName, size, cf, col, mat, Enum.PartType.Ball, transp)
	end

	return ctx :: BuilderCtx
end

-- Shared ornament helpers for rich visual silhouettes!
local function addRoyalCrown(ctx: BuilderCtx, y: number, radius: number, goldCol: Color3, gemCol: Color3)
	ctx:Cyl("CrownBand", 0.42, radius * 2, radius * 2, CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)), goldCol, Enum.Material.Neon)
	for i = 0, 4 do
		local a = (i / 5) * math.pi * 2
		local px = math.sin(a) * (radius * 0.85)
		local pz = -math.cos(a) * (radius * 0.85)
		ctx:Wedge("CrownProng_" .. i, Vector3.new(0.32, 0.72, 0.32), CFrame.new(px, y + 0.45, pz) * CFrame.Angles(0, a, 0), goldCol, Enum.Material.Neon)
	end
	ctx:Add("CrownGem", Vector3.new(0.45, 0.45, 0.25), CFrame.new(0, y + 0.08, -radius * 0.96) * CFrame.Angles(0, 0, math.rad(45)), gemCol, Enum.Material.Neon)
end

local function addCurvedHorns(ctx: BuilderCtx, y: number, spreadX: number, hornCol: Color3, tipCol: Color3, sizeMult: number?)
	local m = sizeMult or 1.0
	for _, s in ipairs({ -1, 1 }) do
		ctx:Cyl("HornBase_" .. s, 0.9 * m, 0.38 * m, 0.38 * m, CFrame.new(s * spreadX, y, -0.1) * CFrame.Angles(0, 0, math.rad(s * 24)), hornCol)
		ctx:Wedge("HornTip_" .. s, Vector3.new(0.34 * m, 1.05 * m, 0.34 * m), CFrame.new(s * (spreadX + 0.52 * m), y + 0.55 * m, -0.25 * m) * CFrame.Angles(math.rad(-14), 0, math.rad(-s * 22)), tipCol, Enum.Material.Neon)
	end
end

local function addBackWings(ctx: BuilderCtx, y: number, z: number, colMain: Color3, colTrim: Color3, span: number, count: number, isNeonTrim: boolean)
	local trimMat = if isNeonTrim then Enum.Material.Neon else Enum.Material.Plastic
	for _, s in ipairs({ -1, 1 }) do
		for i = 1, count do
			local frac = (i - 1) / math.max(1, count - 1)
			local angZ = s * (16 + frac * 34)
			local len = span * (1.0 - frac * 0.26)
			local wy = y + (1 - frac) * 0.85 - frac * 0.55
			local wx = s * (1.1 + len * 0.42)
			ctx:Add("WingFeather_" .. s .. "_" .. i, Vector3.new(len, 0.46, 0.22), CFrame.new(wx, wy, z + 0.35) * CFrame.Angles(math.rad(12), math.rad(-s * 22), math.rad(angZ)), colMain)
			ctx:Add("WingTrim_" .. s .. "_" .. i, Vector3.new(len * 0.92, 0.16, 0.26), CFrame.new(wx, wy + 0.18, z + 0.32) * CFrame.Angles(math.rad(12), math.rad(-s * 22), math.rad(angZ)), colTrim, trimMat)
		end
	end
end

local function addFloatingHalo(ctx: BuilderCtx, y: number, z: number, radius: number, col: Color3, segs: number?)
	local n = segs or 10
	for i = 1, n do
		local a = (i / n) * math.pi * 2
		local px = math.cos(a) * radius
		local py = y + math.sin(a) * radius
		ctx:Add("HaloSeg_" .. i, Vector3.new(0.28, (2 * math.pi * radius / n) * 0.88, 0.28), CFrame.new(px, py, z) * CFrame.Angles(0, 0, a), col, Enum.Material.Neon)
	end
end

-- Shared Humanoid Warrior Base (legs, boots, torso armor, belt, arms, pauldrons, head) for armored/humanoid monsters!
local function addWarriorFrame(ctx: BuilderCtx, c: {
	Skin: Color3,
	Armor: Color3,
	Dark: Color3,
	Accent: Color3,
	Eye: Color3,
	Broad: number?,
	HasPauldrons: boolean?,
	HasCape: boolean?,
	CapeCol: Color3?,
})
	local b = c.Broad or 1.0
	-- Boots & Legs
	for _, s in ipairs({ -1, 1 }) do
		ctx:Add("Boot_" .. s, Vector3.new(0.95 * b, 0.52, 1.25), CFrame.new(s * 0.56 * b, 0.26, -0.08), c.Dark)
		ctx:Add("Leg_" .. s, Vector3.new(0.84 * b, 1.35, 0.92), CFrame.new(s * 0.56 * b, 1.15, 0), c.Armor)
		ctx:Add("Knee_" .. s, Vector3.new(0.90 * b, 0.36, 0.32), CFrame.new(s * 0.56 * b, 1.25, -0.45), c.Accent)
	end
	-- Belt + Tabard
	ctx:Add("Belt", Vector3.new(2.15 * b, 0.42, 1.25), CFrame.new(0, 1.95, 0), c.Dark)
	ctx:Add("Buckle", Vector3.new(0.55, 0.48, 0.26), CFrame.new(0, 1.95, -0.62), c.Accent, Enum.Material.Neon)
	ctx:Add("Tabard", Vector3.new(1.05 * b, 1.15, 0.16), CFrame.new(0, 1.22, -0.58), c.Dark)
	-- Chestplate + Layered Plastron
	ctx:Add("Torso", Vector3.new(2.10 * b, 2.05, 1.20), CFrame.new(0, 3.05, 0), c.Armor)
	ctx:Add("ChestPlate", Vector3.new(1.65 * b, 1.35, 0.36), CFrame.new(0, 3.22, -0.58), c.Dark)
	ctx:Add("ChestEmblem", Vector3.new(0.58, 0.58, 0.22), CFrame.new(0, 3.28, -0.74) * CFrame.Angles(0, 0, math.rad(45)), c.Accent, Enum.Material.Neon)
	-- Arms + Optional Layered Pauldrons
	for _, s in ipairs({ -1, 1 }) do
		local ax = s * (1.46 * b)
		ctx:Add("Arm_" .. s, Vector3.new(0.78 * b, 1.95, 0.84), CFrame.new(ax, 2.95, -0.15) * CFrame.Angles(math.rad(16), 0, math.rad(-s * 6)), c.Skin)
		ctx:Add("Gauntlet_" .. s, Vector3.new(0.88 * b, 0.62, 0.94), CFrame.new(ax + s * 0.06, 2.20, -0.35) * CFrame.Angles(math.rad(16), 0, 0), c.Armor)
		if c.HasPauldrons then
			ctx:Ball("Pauldron_" .. s, Vector3.new(1.25 * b, 1.05, 1.25), CFrame.new(ax + s * 0.08, 3.85, 0), c.Armor)
			ctx:Cyl("PauldronTrim_" .. s, 0.22, 1.32 * b, 1.32, CFrame.new(ax + s * 0.08, 3.60, 0) * CFrame.Angles(0, 0, math.rad(90)), c.Accent)
		end
	end
	-- Optional Cape
	if c.HasCape then
		ctx:Add("Cape", Vector3.new(2.05 * b, 2.95, 0.16), CFrame.new(0, 2.45, 0.86) * CFrame.Angles(math.rad(12), 0, 0), c.CapeCol or c.Dark)
		ctx:Add("CapeTrim", Vector3.new(2.12 * b, 0.22, 0.20), CFrame.new(0, 1.02, 1.16) * CFrame.Angles(math.rad(12), 0, 0), c.Accent)
	end
	-- Head + Angry Glowing Eyes
	ctx:Add("Head", Vector3.new(1.38, 1.38, 1.38), CFrame.new(0, 4.78, 0), c.Skin)
	ctx:Add("EyeL", Vector3.new(0.30, 0.22, 0.18), CFrame.new(-0.32, 4.86, -0.68) * CFrame.Angles(0, 0, math.rad(-14)), c.Eye, Enum.Material.Neon)
	ctx:Add("EyeR", Vector3.new(0.30, 0.22, 0.18), CFrame.new(0.32, 4.86, -0.68) * CFrame.Angles(0, 0, math.rad(14)), c.Eye, Enum.Material.Neon)
end

-- ============================================================
-- 10 BIOME MONSTER BUILDERS (Minion / MiniBoss / Boss)
-- ============================================================
local function buildBiome1Meadow(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	if tier == "Minion" then
		-- Meadow Slime: plump layered classic-stud jelly blob + glowing core + sprout leaf!
		ctx:Add("BaseGel", Vector3.new(2.9, 1.05, 2.9), CFrame.new(0, 0.52, 0), mainCol)
		ctx:Add("MidGel", Vector3.new(2.55, 1.05, 2.55), CFrame.new(0, 1.45, 0), mainCol)
		ctx:Add("TopCap", Vector3.new(1.95, 0.55, 1.95), CFrame.new(0, 2.15, 0), accCol)
		ctx:Ball("InnerCore", Vector3.new(1.35, 1.15, 1.35), CFrame.new(0, 1.15, 0), accCol, Enum.Material.Neon, 0.18)
		ctx:Add("EyeL", Vector3.new(0.38, 0.44, 0.22), CFrame.new(-0.56, 1.48, -1.28), Color3.fromRGB(16, 18, 24), Enum.Material.SmoothPlastic)
		ctx:Add("EyeR", Vector3.new(0.38, 0.44, 0.22), CFrame.new(0.56, 1.48, -1.28), Color3.fromRGB(16, 18, 24), Enum.Material.SmoothPlastic)
		ctx:Add("BrowL", Vector3.new(0.52, 0.14, 0.24), CFrame.new(-0.56, 1.78, -1.30) * CFrame.Angles(0, 0, math.rad(-16)), Color3.fromRGB(24, 62, 26))
		ctx:Add("BrowR", Vector3.new(0.52, 0.14, 0.24), CFrame.new(0.56, 1.78, -1.30) * CFrame.Angles(0, 0, math.rad(16)), Color3.fromRGB(24, 62, 26))
		-- Cute leaf sprout on top!
		ctx:Add("Stem", Vector3.new(0.18, 0.55, 0.18), CFrame.new(0, 2.62, 0), Color3.fromRGB(54, 128, 42))
		ctx:Wedge("Leaf", Vector3.new(0.24, 0.35, 0.72), CFrame.new(0.26, 2.92, 0) * CFrame.Angles(0, math.rad(90), math.rad(-25)), Color3.fromRGB(122, 246, 92))
	elseif tier == "MiniBoss" then
		-- Armored Slime Knight: huge slime in iron knight helm + spiked club + buckler!
		ctx:Add("BaseGel", Vector3.new(3.2, 1.35, 3.2), CFrame.new(0, 0.68, 0), mainCol)
		ctx:Add("UpperGel", Vector3.new(2.75, 1.45, 2.75), CFrame.new(0, 1.95, 0), mainCol)
		ctx:Ball("Core", Vector3.new(1.6, 1.3, 1.6), CFrame.new(0, 1.55, 0), Color3.fromRGB(204, 118, 255), Enum.Material.Neon, 0.15)
		ctx:Add("Helm", Vector3.new(2.85, 0.95, 2.85), CFrame.new(0, 2.95, 0), Color3.fromRGB(98, 108, 124))
		ctx:Add("HelmCrest", Vector3.new(0.38, 0.72, 2.4), CFrame.new(0, 3.68, 0), Color3.fromRGB(204, 102, 255), Enum.Material.Neon)
		ctx:Add("Visor", Vector3.new(2.1, 0.34, 0.30), CFrame.new(0, 2.75, -1.42), Color3.fromRGB(18, 20, 28))
		ctx:Add("EyeL", Vector3.new(0.36, 0.22, 0.32), CFrame.new(-0.48, 2.75, -1.44), Color3.fromRGB(224, 132, 255), Enum.Material.Neon)
		ctx:Add("EyeR", Vector3.new(0.36, 0.22, 0.32), CFrame.new(0.48, 2.75, -1.44), Color3.fromRGB(224, 132, 255), Enum.Material.Neon)
		-- Buckler & Spiked Club
		ctx:Cyl("Shield", 0.36, 1.95, 1.95, CFrame.new(-1.82, 1.65, -0.45) * CFrame.Angles(0, math.rad(20), 0), Color3.fromRGB(122, 86, 52))
		ctx:Cyl("ClubShaft", 2.4, 0.32, 0.32, CFrame.new(1.88, 1.95, -0.65) * CFrame.Angles(math.rad(-28), 0, math.rad(90)), Color3.fromRGB(96, 66, 42))
		ctx:Ball("ClubHead", Vector3.new(1.05, 1.05, 1.05), CFrame.new(1.92, 2.85, -1.15), Color3.fromRGB(84, 92, 108))
	else
		-- BOSS: Giant Slime King (tiered royal emerald sovereign + golden crown + red cape + royal scepter!)
		ctx:Add("BaseGel", Vector3.new(3.6, 1.35, 3.6), CFrame.new(0, 0.68, 0), mainCol)
		ctx:Add("MidGel", Vector3.new(3.15, 1.45, 3.15), CFrame.new(0, 1.98, 0), mainCol)
		ctx:Add("TopGel", Vector3.new(2.55, 0.92, 2.55), CFrame.new(0, 3.05, 0), Color3.fromRGB(96, 224, 98))
		ctx:Ball("RoyalCore", Vector3.new(1.75, 1.55, 1.75), CFrame.new(0, 1.85, 0), accCol, Enum.Material.Neon, 0.14)
		ctx:Add("EyeL", Vector3.new(0.46, 0.42, 0.25), CFrame.new(-0.72, 2.15, -1.58) * CFrame.Angles(0, 0, math.rad(-14)), Color3.fromRGB(255, 62, 72), Enum.Material.Neon)
		ctx:Add("EyeR", Vector3.new(0.46, 0.42, 0.25), CFrame.new(0.72, 2.15, -1.58) * CFrame.Angles(0, 0, math.rad(14)), Color3.fromRGB(255, 62, 72), Enum.Material.Neon)
		ctx:Add("RoyalCape", Vector3.new(2.9, 2.7, 0.22), CFrame.new(0, 1.65, 1.82) * CFrame.Angles(math.rad(14), 0, 0), Color3.fromRGB(196, 36, 48))
		ctx:Add("CapeFur", Vector3.new(3.1, 0.42, 0.42), CFrame.new(0, 2.95, 1.55), Color3.fromRGB(246, 246, 252))
		-- Royal Scepter
		ctx:Cyl("Scepter", 3.6, 0.28, 0.28, CFrame.new(2.15, 2.15, -0.45) * CFrame.Angles(math.rad(-16), 0, math.rad(90)), accCol)
		ctx:Ball("ScepterOrb", Vector3.new(0.95, 0.95, 0.95), CFrame.new(2.15, 3.85, -0.95), Color3.fromRGB(122, 255, 132), Enum.Material.Neon)
		addRoyalCrown(ctx, 3.68, 1.15, accCol, Color3.fromRGB(255, 58, 92))
	end
end

local function buildBiome2Desert(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	if tier == "Minion" then
		addWarriorFrame(ctx, { Skin = Color3.fromRGB(178, 128, 72), Armor = mainCol, Dark = Color3.fromRGB(118, 76, 38), Accent = accCol, Eye = Color3.fromRGB(255, 232, 92), HasCape = true, CapeCol = Color3.fromRGB(196, 58, 48) })
		-- Desert Turban + Curved Scimitar
		ctx:Cyl("Turban", 0.72, 1.68, 1.68, CFrame.new(0, 5.45, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(238, 224, 186))
		ctx:Add("TurbanGem", Vector3.new(0.36, 0.36, 0.22), CFrame.new(0, 5.48, -0.84) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(64, 218, 255), Enum.Material.Neon)
		ctx:Add("Scimitar", Vector3.new(0.22, 2.35, 0.56), CFrame.new(1.52, 3.25, -1.15) * CFrame.Angles(math.rad(-32), 0, 0), accCol)
	elseif tier == "MiniBoss" then
		-- Anubis Jackal Guard
		addWarriorFrame(ctx, { Skin = Color3.fromRGB(36, 34, 42), Armor = Color3.fromRGB(218, 168, 54), Dark = Color3.fromRGB(48, 42, 62), Accent = Color3.fromRGB(64, 224, 255), Eye = Color3.fromRGB(92, 240, 255), Broad = 1.15, HasPauldrons = true, HasCape = true, CapeCol = Color3.fromRGB(36, 98, 148) })
		-- Tall Jackal Ears + Snout + Khopesh
		ctx:Add("Snout", Vector3.new(0.72, 0.55, 0.95), CFrame.new(0, 4.62, -0.92), Color3.fromRGB(36, 34, 42))
		for _, s in ipairs({ -1, 1 }) do
			ctx:Wedge("JackalEar_" .. s, Vector3.new(0.34, 1.45, 0.42), CFrame.new(s * 0.48, 6.15, 0.1) * CFrame.Angles(0, 0, math.rad(-s * 8)), Color3.fromRGB(36, 34, 42))
			ctx:Wedge("EarGold_" .. s, Vector3.new(0.20, 1.15, 0.28), CFrame.new(s * 0.48, 6.08, -0.02) * CFrame.Angles(0, 0, math.rad(-s * 8)), Color3.fromRGB(246, 198, 56))
		end
		ctx:Add("Khopesh", Vector3.new(0.26, 2.95, 0.72), CFrame.new(1.75, 3.35, -1.25) * CFrame.Angles(math.rad(-28), 0, 0), Color3.fromRGB(255, 212, 62), Enum.Material.Neon)
	else
		-- BOSS: Pharaoh Colossus (Golden Nemes Headdress + Turquoise Sun Halo + Giant Ankh Staff!)
		addWarriorFrame(ctx, { Skin = Color3.fromRGB(168, 118, 48), Armor = mainCol, Dark = Color3.fromRGB(38, 34, 52), Accent = accCol, Eye = accCol, Broad = 1.28, HasPauldrons = true, HasCape = true, CapeCol = Color3.fromRGB(28, 78, 128) })
		-- Nemes Pharoah Headdress Flaps
		ctx:Add("NemesTop", Vector3.new(1.85, 0.78, 1.65), CFrame.new(0, 5.55, 0.08), Color3.fromRGB(248, 202, 54))
		for _, s in ipairs({ -1, 1 }) do
			ctx:Wedge("NemesFlap_" .. s, Vector3.new(0.55, 2.15, 1.15), CFrame.new(s * 1.05, 4.65, -0.05) * CFrame.Angles(0, math.rad(-s * 90), 0), Color3.fromRGB(248, 202, 54))
			ctx:Add("NemesStripe_" .. s, Vector3.new(0.62, 0.22, 1.12), CFrame.new(s * 1.05, 4.85, -0.05), Color3.fromRGB(32, 92, 158))
		end
		addRoyalCrown(ctx, 6.12, 0.82, Color3.fromRGB(255, 214, 62), accCol)
		addFloatingHalo(ctx, 4.85, 1.25, 2.45, accCol, 12)
		-- Giant Ankh Staff
		ctx:Cyl("Staff", 5.2, 0.30, 0.30, CFrame.new(2.05, 2.85, -0.75) * CFrame.Angles(math.rad(-14), 0, math.rad(90)), Color3.fromRGB(255, 212, 58))
		ctx:Cyl("AnkhLoop", 0.32, 1.25, 1.25, CFrame.new(2.05, 5.65, -1.35) * CFrame.Angles(0, math.rad(90), 0), accCol, Enum.Material.Neon)
		ctx:Add("AnkhCross", Vector3.new(1.45, 0.30, 0.30), CFrame.new(2.05, 4.85, -1.15), Color3.fromRGB(255, 212, 58), Enum.Material.Neon)
	end
end

local function buildBiome3Autumn(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	local barkDark = Color3.fromRGB(72, 42, 24)
	if tier == "Minion" then
		-- Bark Stalker (wooden tree sprite + autumn leaf tufts + glowing amber eyes)
		addWarriorFrame(ctx, { Skin = mainCol, Armor = mainCol, Dark = barkDark, Accent = accCol, Eye = Color3.fromRGB(255, 198, 54), Broad = 1.05 })
		for _, s in ipairs({ -1, 1 }) do
			ctx:Add("AntlerA_" .. s, Vector3.new(0.24, 1.25, 0.24), CFrame.new(s * 0.62, 5.95, 0) * CFrame.Angles(0, 0, math.rad(-s * 24)), barkDark)
			ctx:Ball("LeafTuft_" .. s, Vector3.new(0.95, 0.78, 0.95), CFrame.new(s * 0.92, 6.45, 0), accCol)
		end
	elseif tier == "MiniBoss" then
		-- Bramble Brute (hulking bark juggernaut + glowing amber chest + thorny log club!)
		addWarriorFrame(ctx, { Skin = mainCol, Armor = barkDark, Dark = Color3.fromRGB(52, 30, 18), Accent = accCol, Eye = Color3.fromRGB(255, 206, 62), Broad = 1.25, HasPauldrons = true })
		ctx:Ball("AutumnMane", Vector3.new(2.45, 1.25, 2.25), CFrame.new(0, 5.55, 0.15), accCol)
		ctx:Ball("AutumnLeaf2", Vector3.new(1.85, 1.05, 1.85), CFrame.new(0, 6.15, 0.15), Color3.fromRGB(218, 86, 36))
		ctx:Cyl("LogClub", 3.4, 0.85, 0.85, CFrame.new(1.98, 3.05, -0.95) * CFrame.Angles(math.rad(-32), 0, math.rad(90)), barkDark)
	else
		-- BOSS: Elder Treant (colossal ancient canopy titan + glowing amber heart + massive antlers!)
		addWarriorFrame(ctx, { Skin = mainCol, Armor = mainCol, Dark = barkDark, Accent = accCol, Eye = Color3.fromRGB(255, 224, 72), Broad = 1.38, HasPauldrons = true })
		ctx:Ball("HollowHeart", Vector3.new(1.25, 1.25, 0.65), CFrame.new(0, 3.25, -0.78), accCol, Enum.Material.Neon)
		-- Towering Autumn Canopy Crown!
		ctx:Ball("CanopyC", Vector3.new(3.2, 1.9, 2.8), CFrame.new(0, 6.45, 0.1), accCol)
		ctx:Ball("CanopyL", Vector3.new(2.2, 1.5, 2.2), CFrame.new(-1.85, 5.95, 0.2), Color3.fromRGB(216, 78, 32))
		ctx:Ball("CanopyR", Vector3.new(2.2, 1.5, 2.2), CFrame.new(1.85, 5.95, 0.2), Color3.fromRGB(246, 184, 42))
		addCurvedHorns(ctx, 5.35, 0.95, barkDark, accCol, 1.45)
	end
end

local function buildBiome4Tundra(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	local iceDark = Color3.fromRGB(48, 96, 152)
	if tier == "Minion" then
		-- Frost Imp (icy horned frost warrior + icicle spikes)
		addWarriorFrame(ctx, { Skin = accCol, Armor = mainCol, Dark = iceDark, Accent = Color3.fromRGB(168, 246, 255), Eye = Color3.fromRGB(132, 244, 255), Broad = 0.96 })
		addCurvedHorns(ctx, 5.35, 0.58, mainCol, accCol, 0.85)
		ctx:Wedge("IceDagger", Vector3.new(0.28, 1.95, 0.45), CFrame.new(1.42, 3.15, -1.05) * CFrame.Angles(math.rad(-34), 0, 0), accCol, Enum.Material.Neon)
	elseif tier == "MiniBoss" then
		-- Yeti Frostguard (broad snow-furred brute + crystal axe!)
		addWarriorFrame(ctx, { Skin = Color3.fromRGB(224, 242, 255), Armor = mainCol, Dark = iceDark, Accent = accCol, Eye = Color3.fromRGB(118, 246, 255), Broad = 1.24, HasPauldrons = true })
		addCurvedHorns(ctx, 5.45, 0.72, Color3.fromRGB(186, 224, 248), Color3.fromRGB(118, 244, 255), 1.15)
		ctx:Cyl("AxeShaft", 3.6, 0.28, 0.28, CFrame.new(1.88, 2.85, -0.85) * CFrame.Angles(math.rad(-26), 0, math.rad(90)), iceDark)
		ctx:Wedge("AxeBlade", Vector3.new(0.32, 1.65, 1.25), CFrame.new(1.88, 4.15, -1.45) * CFrame.Angles(math.rad(-26), 0, 0), accCol, Enum.Material.Neon)
	else
		-- BOSS: Glacier Titan (jagged ice crown + blizzard chest reactor + ice shard wings + glacier claymore!)
		addWarriorFrame(ctx, { Skin = mainCol, Armor = mainCol, Dark = iceDark, Accent = accCol, Eye = Color3.fromRGB(218, 252, 255), Broad = 1.36, HasPauldrons = true })
		for i = -2, 2 do
			ctx:Wedge("IceCrown_" .. i, Vector3.new(0.36, 1.45 - math.abs(i) * 0.22, 0.36), CFrame.new(i * 0.38, 6.05 - math.abs(i) * 0.12, -0.1) * CFrame.Angles(0, 0, math.rad(-i * 12)), accCol, Enum.Material.Neon)
		end
		addBackWings(ctx, 3.65, 0.85, mainCol, accCol, 3.2, 4, true)
		ctx:Add("GlacierBlade", Vector3.new(0.38, 4.6, 0.95), CFrame.new(2.05, 4.05, -1.45) * CFrame.Angles(math.rad(-32), 0, 0), accCol, Enum.Material.Neon)
	end
end

local function buildBiome5Swamp(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	local bogDark = Color3.fromRGB(36, 62, 34)
	if tier == "Minion" then
		-- Bog Crawler (hunched toxic swamp monster + glowing acid pustules!)
		ctx:Add("Carapace", Vector3.new(2.6, 1.75, 2.4), CFrame.new(0, 1.35, 0.15) * CFrame.Angles(math.rad(12), 0, 0), bogDark)
		ctx:Add("Body", Vector3.new(2.2, 1.45, 2.1), CFrame.new(0, 0.95, 0), mainCol)
		for _, off in ipairs({ Vector3.new(-0.75, 2.25, 0.1), Vector3.new(0.65, 2.18, 0.35), Vector3.new(0, 2.38, -0.2) }) do
			ctx:Ball("AcidSac", Vector3.new(0.68, 0.56, 0.68), CFrame.new(off), accCol, Enum.Material.Neon)
		end
		ctx:Add("Head", Vector3.new(1.55, 1.15, 1.35), CFrame.new(0, 1.55, -1.25), mainCol)
		ctx:Add("EyeL", Vector3.new(0.34, 0.28, 0.20), CFrame.new(-0.38, 1.75, -1.92), accCol, Enum.Material.Neon)
		ctx:Add("EyeR", Vector3.new(0.34, 0.28, 0.20), CFrame.new(0.38, 1.75, -1.92), accCol, Enum.Material.Neon)
	elseif tier == "MiniBoss" then
		-- Venom Toad Brute
		addWarriorFrame(ctx, { Skin = mainCol, Armor = bogDark, Dark = Color3.fromRGB(28, 44, 24), Accent = accCol, Eye = accCol, Broad = 1.26, HasPauldrons = true })
		for _, s in ipairs({ -1, 1 }) do
			ctx:Ball("VenomBulb_" .. s, Vector3.new(0.88, 0.88, 0.88), CFrame.new(s * 1.55, 4.35, 0.1), accCol, Enum.Material.Neon)
		end
		ctx:Ball("ToxicMace", Vector3.new(1.35, 1.35, 1.35), CFrame.new(1.92, 3.65, -1.15), accCol, Enum.Material.Neon)
	else
		-- BOSS: Swamp Hydra Lord (3-HEADED TOXIC DRAGON LORD + SWAMP WINGS!)
		addWarriorFrame(ctx, { Skin = mainCol, Armor = bogDark, Dark = Color3.fromRGB(22, 38, 22), Accent = accCol, Eye = accCol, Broad = 1.35, HasPauldrons = true })
		-- 2 Extra Hydra Serpent Heads flanking the main head!
		for _, s in ipairs({ -1, 1 }) do
			ctx:Cyl("HydraNeck_" .. s, 1.75, 0.58, 0.58, CFrame.new(s * 1.25, 4.65, -0.25) * CFrame.Angles(math.rad(-18), 0, math.rad(90 - s * 32)), mainCol)
			ctx:Add("HydraHead_" .. s, Vector3.new(1.15, 0.98, 1.45), CFrame.new(s * 1.78, 5.45, -0.58) * CFrame.Angles(0, math.rad(-s * 18), 0), mainCol)
			ctx:Add("HydraEye_" .. s, Vector3.new(0.32, 0.22, 0.22), CFrame.new(s * 1.78, 5.62, -1.32), accCol, Enum.Material.Neon)
		end
		addRoyalCrown(ctx, 5.75, 0.85, accCol, Color3.fromRGB(255, 232, 82))
		addBackWings(ctx, 3.65, 0.95, bogDark, accCol, 3.4, 4, true)
	end
end

local function buildBiome6Crystal(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	local darkCrys = Color3.fromRGB(58, 28, 118)
	if tier == "Minion" then
		-- Shard Golem (amethyst faceted construct + floating cyan crystal shards!)
		addWarriorFrame(ctx, { Skin = mainCol, Armor = darkCrys, Dark = Color3.fromRGB(38, 22, 78), Accent = accCol, Eye = accCol, Broad = 1.12, HasPauldrons = true })
		ctx:Wedge("HeadShard", Vector3.new(0.58, 1.25, 0.58), CFrame.new(0, 6.05, 0), accCol, Enum.Material.Neon)
	elseif tier == "MiniBoss" then
		-- Amethyst Warden (twin crystal gauntlets + prism spire crest!)
		addWarriorFrame(ctx, { Skin = mainCol, Armor = mainCol, Dark = darkCrys, Accent = accCol, Eye = accCol, Broad = 1.25, HasPauldrons = true })
		for _, s in ipairs({ -1, 1 }) do
			ctx:Wedge("ShoulderShard_" .. s, Vector3.new(0.55, 1.55, 0.55), CFrame.new(s * 1.95, 4.65, 0) * CFrame.Angles(0, 0, math.rad(-s * 26)), accCol, Enum.Material.Neon)
		end
		ctx:Wedge("CrestCenter", Vector3.new(0.65, 1.65, 0.65), CFrame.new(0, 6.18, 0), accCol, Enum.Material.Neon)
	else
		-- BOSS: Prism Overlord (orbiting ring of 6 crystal prisms + diamond core + crystal halberd!)
		addWarriorFrame(ctx, { Skin = darkCrys, Armor = mainCol, Dark = Color3.fromRGB(36, 18, 82), Accent = accCol, Eye = accCol, Broad = 1.35, HasPauldrons = true, HasCape = true, CapeCol = darkCrys })
		for i = 1, 6 do
			local a = (i / 6) * math.pi * 2
			local rx = math.cos(a) * 2.95
			local ry = 4.55 + math.sin(a) * 2.55
			ctx:Wedge("PrismOrbit_" .. i, Vector3.new(0.52, 1.45, 0.52), CFrame.new(rx, ry, 1.15) * CFrame.Angles(0, 0, a - math.rad(90)), if i % 2 == 0 then accCol else Color3.fromRGB(218, 128, 255), Enum.Material.Neon)
		end
		ctx:Cyl("HalberdShaft", 5.2, 0.28, 0.28, CFrame.new(2.05, 3.05, -0.85) * CFrame.Angles(math.rad(-20), 0, math.rad(90)), darkCrys)
		ctx:Wedge("HalberdBlade", Vector3.new(0.36, 2.25, 1.35), CFrame.new(2.05, 5.15, -1.65) * CFrame.Angles(math.rad(-20), 0, 0), accCol, Enum.Material.Neon)
	end
end

local function buildBiome7Volcano(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	local obs = Color3.fromRGB(28, 24, 28)
	if tier == "Minion" then
		-- Magma Knight (charred obsidian + lava cracks + horned helm + molten blade!)
		addWarriorFrame(ctx, { Skin = obs, Armor = obs, Dark = mainCol, Accent = accCol, Eye = accCol, Broad = 1.04, HasPauldrons = true })
		addCurvedHorns(ctx, 5.35, 0.62, mainCol, accCol, 0.95)
		ctx:Add("MagmaBlade", Vector3.new(0.26, 2.65, 0.58), CFrame.new(1.52, 3.35, -1.15) * CFrame.Angles(math.rad(-32), 0, 0), accCol, Enum.Material.Neon)
	elseif tier == "MiniBoss" then
		-- Obsidian Berserker (giant molten warhammer + blazing shoulder vents!)
		addWarriorFrame(ctx, { Skin = obs, Armor = mainCol, Dark = obs, Accent = accCol, Eye = Color3.fromRGB(255, 224, 68), Broad = 1.26, HasPauldrons = true })
		addCurvedHorns(ctx, 5.45, 0.78, obs, accCol, 1.30)
		ctx:Cyl("HammerShaft", 3.8, 0.30, 0.30, CFrame.new(1.95, 2.95, -0.85) * CFrame.Angles(math.rad(-24), 0, math.rad(90)), obs)
		ctx:Add("HammerHead", Vector3.new(1.65, 1.15, 1.15), CFrame.new(1.95, 4.45, -1.45) * CFrame.Angles(math.rad(-24), 0, 0), mainCol)
		ctx:Add("HammerCore", Vector3.new(1.72, 0.42, 0.42), CFrame.new(1.95, 4.45, -1.45) * CFrame.Angles(math.rad(-24), 0, 0), accCol, Enum.Material.Neon)
	else
		-- BOSS: Inferno Behemoth (colossal demon lord + blazing lava wings + furnace chest + giant flame claymore!)
		addWarriorFrame(ctx, { Skin = obs, Armor = mainCol, Dark = obs, Accent = accCol, Eye = Color3.fromRGB(255, 232, 82), Broad = 1.40, HasPauldrons = true })
		addCurvedHorns(ctx, 5.55, 0.92, obs, Color3.fromRGB(255, 118, 32), 1.65)
		addBackWings(ctx, 3.85, 0.95, obs, accCol, 3.8, 5, true)
		ctx:Add("FlameClaymore", Vector3.new(0.42, 4.8, 1.05), CFrame.new(2.15, 4.25, -1.55) * CFrame.Angles(math.rad(-32), 0, 0), accCol, Enum.Material.Neon)
	end
end

local function buildBiome8Storm(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	local stormDark = Color3.fromRGB(26, 38, 72)
	if tier == "Minion" then
		addWarriorFrame(ctx, { Skin = stormDark, Armor = mainCol, Dark = stormDark, Accent = accCol, Eye = accCol, Broad = 1.05, HasPauldrons = true })
		for _, s in ipairs({ -1, 1 }) do
			ctx:Wedge("HelmWing_" .. s, Vector3.new(0.24, 1.15, 0.55), CFrame.new(s * 0.82, 5.25, 0.15) * CFrame.Angles(math.rad(-18), 0, math.rad(-s * 18)), accCol, Enum.Material.Neon)
		end
		ctx:Cyl("ThunderSpear", 3.8, 0.24, 0.24, CFrame.new(1.58, 3.25, -1.15) * CFrame.Angles(math.rad(-34), 0, math.rad(90)), accCol, Enum.Material.Neon)
	elseif tier == "MiniBoss" then
		addWarriorFrame(ctx, { Skin = stormDark, Armor = mainCol, Dark = stormDark, Accent = accCol, Eye = Color3.fromRGB(218, 252, 255), Broad = 1.24, HasPauldrons = true, HasCape = true, CapeCol = mainCol })
		addBackWings(ctx, 3.65, 0.88, mainCol, accCol, 2.6, 3, true)
		ctx:Add("StormLance", Vector3.new(0.32, 4.2, 0.65), CFrame.new(1.92, 3.85, -1.35) * CFrame.Angles(math.rad(-30), 0, 0), accCol, Enum.Material.Neon)
	else
		-- BOSS: Thunder Monarch (giant lightning wings + electric ring halo + twin thunderbolt blades!)
		addWarriorFrame(ctx, { Skin = stormDark, Armor = mainCol, Dark = Color3.fromRGB(18, 28, 56), Accent = accCol, Eye = Color3.fromRGB(224, 255, 255), Broad = 1.36, HasPauldrons = true, HasCape = true, CapeCol = stormDark })
		addRoyalCrown(ctx, 5.65, 0.82, accCol, Color3.fromRGB(255, 255, 255))
		addFloatingHalo(ctx, 4.85, 1.25, 2.65, accCol, 12)
		addBackWings(ctx, 3.85, 0.95, stormDark, accCol, 4.0, 5, true)
		for _, s in ipairs({ -1, 1 }) do
			ctx:Add("ThunderBlade_" .. s, Vector3.new(0.36, 4.2, 0.85), CFrame.new(s * 2.15, 3.95, -1.45) * CFrame.Angles(math.rad(-32), 0, 0), accCol, Enum.Material.Neon)
		end
	end
end

local function buildBiome9Abyss(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	local voidBlack = Color3.fromRGB(14, 10, 24)
	if tier == "Minion" then
		-- Floating Void Wraith (tattered cloak + dark hood + piercing magenta eyes + void ring!)
		ctx:Add("CloakUpper", Vector3.new(2.1, 2.2, 1.4), CFrame.new(0, 2.95, 0), mainCol)
		ctx:Wedge("CloakTailL", Vector3.new(0.85, 1.45, 1.2), CFrame.new(-0.62, 1.25, 0.15) * CFrame.Angles(math.rad(180), 0, 0), voidBlack)
		ctx:Wedge("CloakTailR", Vector3.new(0.85, 1.45, 1.2), CFrame.new(0.62, 1.25, 0.15) * CFrame.Angles(math.rad(180), 0, 0), voidBlack)
		ctx:Add("Hood", Vector3.new(1.65, 1.65, 1.65), CFrame.new(0, 4.75, 0), voidBlack)
		ctx:Add("EyeL", Vector3.new(0.34, 0.24, 0.20), CFrame.new(-0.34, 4.82, -0.82), accCol, Enum.Material.Neon)
		ctx:Add("EyeR", Vector3.new(0.34, 0.24, 0.20), CFrame.new(0.34, 4.82, -0.82), accCol, Enum.Material.Neon)
		ctx:Cyl("VoidRing", 0.22, 2.65, 2.65, CFrame.new(0, 0.65, 0) * CFrame.Angles(0, 0, math.rad(90)), accCol, Enum.Material.Neon)
	elseif tier == "MiniBoss" then
		-- Abyssal Executioner (cursed horned hood + giant void greataxe!)
		addWarriorFrame(ctx, { Skin = voidBlack, Armor = mainCol, Dark = voidBlack, Accent = accCol, Eye = accCol, Broad = 1.25, HasPauldrons = true, HasCape = true, CapeCol = voidBlack })
		addCurvedHorns(ctx, 5.45, 0.78, voidBlack, accCol, 1.35)
		ctx:Cyl("AxeShaft", 4.2, 0.28, 0.28, CFrame.new(1.95, 3.15, -0.95) * CFrame.Angles(math.rad(-26), 0, math.rad(90)), voidBlack)
		ctx:Wedge("VoidAxeL", Vector3.new(0.30, 1.85, 1.35), CFrame.new(1.95, 4.65, -1.65) * CFrame.Angles(math.rad(-26), 0, 0), accCol, Enum.Material.Neon)
	else
		-- BOSS: Abyssal Reaper (towering Death Lord + giant crimson-magenta crescent Scythe + dark tattered wings + shadow halo!)
		addWarriorFrame(ctx, { Skin = voidBlack, Armor = voidBlack, Dark = mainCol, Accent = accCol, Eye = accCol, Broad = 1.38, HasPauldrons = true, HasCape = true, CapeCol = voidBlack })
		addCurvedHorns(ctx, 5.65, 0.92, voidBlack, accCol, 1.65)
		addFloatingHalo(ctx, 5.05, 1.28, 2.75, accCol, 12)
		addBackWings(ctx, 3.95, 0.98, voidBlack, accCol, 4.2, 5, true)
		-- Giant Reaper Scythe!
		ctx:Cyl("ScytheShaft", 6.0, 0.28, 0.28, CFrame.new(2.15, 3.25, -0.85) * CFrame.Angles(math.rad(-18), 0, math.rad(90)), voidBlack)
		ctx:Wedge("ScytheBlade1", Vector3.new(0.34, 1.45, 3.25), CFrame.new(1.05, 5.85, -1.75) * CFrame.Angles(0, math.rad(90), math.rad(16)), accCol, Enum.Material.Neon)
		ctx:Wedge("ScytheBlade2", Vector3.new(0.28, 0.95, 2.15), CFrame.new(-0.65, 5.35, -1.75) * CFrame.Angles(0, math.rad(90), math.rad(42)), Color3.fromRGB(255, 168, 224), Enum.Material.Neon)
	end
end

local function buildBiome10Celestial(ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3)
	local gold = Color3.fromRGB(255, 212, 62)
	local royalDark = Color3.fromRGB(36, 44, 72)
	if tier == "Minion" then
		-- Seraph Sentinel (radiant white-gold angelic guardian + halo + mini wings + golden spear!)
		addWarriorFrame(ctx, { Skin = royalDark, Armor = mainCol, Dark = royalDark, Accent = gold, Eye = gold, Broad = 1.05, HasPauldrons = true })
		ctx:Cyl("Halo", 0.20, 1.65, 1.65, CFrame.new(0, 5.95, 0) * CFrame.Angles(0, 0, math.rad(90)), gold, Enum.Material.Neon)
		addBackWings(ctx, 3.55, 0.82, mainCol, gold, 2.1, 3, true)
		ctx:Cyl("SolarSpear", 3.8, 0.24, 0.24, CFrame.new(1.58, 3.25, -1.15) * CFrame.Angles(math.rad(-32), 0, math.rad(90)), gold, Enum.Material.Neon)
	elseif tier == "MiniBoss" then
		-- Archangel Vanguard (grand feathered wings + crested greathelm + radiant halberd!)
		addWarriorFrame(ctx, { Skin = royalDark, Armor = mainCol, Dark = royalDark, Accent = gold, Eye = Color3.fromRGB(255, 242, 138), Broad = 1.25, HasPauldrons = true, HasCape = true, CapeCol = Color3.fromRGB(224, 178, 48) })
		addRoyalCrown(ctx, 5.65, 0.78, gold, Color3.fromRGB(132, 236, 255))
		addBackWings(ctx, 3.75, 0.88, mainCol, gold, 3.2, 4, true)
		ctx:Add("RadiantHalberd", Vector3.new(0.34, 4.4, 0.92), CFrame.new(1.98, 3.95, -1.45) * CFrame.Angles(math.rad(-30), 0, 0), gold, Enum.Material.Neon)
	else
		-- FINAL BOSS: Astral Sovereign (6 SERAPHIM WINGS + DOUBLE ASTRAL HALO + DIVINE CLAYMORE!)
		addWarriorFrame(ctx, { Skin = royalDark, Armor = mainCol, Dark = Color3.fromRGB(24, 30, 56), Accent = gold, Eye = Color3.fromRGB(255, 248, 178), Broad = 1.42, HasPauldrons = true, HasCape = true, CapeCol = gold })
		addRoyalCrown(ctx, 5.75, 0.92, gold, Color3.fromRGB(118, 242, 255))
		addFloatingHalo(ctx, 5.15, 1.35, 3.15, gold, 14)
		addFloatingHalo(ctx, 5.15, 1.45, 2.25, Color3.fromRGB(142, 236, 255), 10)
		addBackWings(ctx, 4.15, 0.95, mainCol, gold, 4.6, 6, true)
		ctx:Add("DivineClaymore", Vector3.new(0.46, 5.4, 1.15), CFrame.new(2.22, 4.45, -1.65) * CFrame.Angles(math.rad(-32), 0, 0), gold, Enum.Material.Neon)
	end
end

local BIOME_BUILDERS: { [number]: (ctx: BuilderCtx, tier: string, mainCol: Color3, accCol: Color3) -> () } = {
	[1] = buildBiome1Meadow,
	[2] = buildBiome2Desert,
	[3] = buildBiome3Autumn,
	[4] = buildBiome4Tundra,
	[5] = buildBiome5Swamp,
	[6] = buildBiome6Crystal,
	[7] = buildBiome7Volcano,
	[8] = buildBiome8Storm,
	[9] = buildBiome9Abyss,
	[10] = buildBiome10Celestial,
}

function EnemyModels.GetTemplateKey(biomeLevel: number, tier: "Minion" | "MiniBoss" | "Boss"): string
	return string.format("B%d_%s", math.clamp(math.floor(biomeLevel), 1, 10), tier)
end

-- Build a fresh unscaled-base (or exact scale) Monster Model for baking/runtime!
function EnemyModels.BuildFresh(biomeLevel: number, tier: "Minion" | "MiniBoss" | "Boss"): Model
	local biome = Biomes.Get(biomeLevel)
	local baseScale = if tier == "Boss" then 1.95 elseif tier == "MiniBoss" then 1.42 else 1.0
	local isSlime = (biome.Level == 1)
	local rootY = if isSlime then (if tier == "Boss" then 1.8 else 1.2) else 2.5

	local key = EnemyModels.GetTemplateKey(biome.Level, tier)
	local ctx = createCtx(key, baseScale, rootY)

	local mainCol = if tier == "Boss" then biome.BossColor else biome.MinionColor
	local accCol = if tier == "Boss" then biome.BossAccent else biome.MinionAccent

	local builder = BIOME_BUILDERS[biome.Level] or buildBiome1Meadow
	builder(ctx, tier, mainCol, accCol)

	ctx.Model:SetAttribute("HalfHeight", rootY * baseScale)
	ctx.Model:SetAttribute("HeadHeight", ctx.MaxY * baseScale)
	ctx.Model:SetAttribute("BiomeLevel", biome.Level)
	ctx.Model:SetAttribute("EnemyTier", tier)
	return ctx.Model
end

local runtimeCache: { [string]: Model } = {}

-- Zero-Lag Spawner: Clones pre-baked ReplicatedStorage.EnemyTemplates (<0.3ms!) & applies archetype accents (Swift/Tank/Elite)!
function EnemyModels.Spawn(
	biomeLevel: number,
	archetype: EnemyArchetype,
	spawnPos: Vector3
): (Model, BasePart, number, number)
	local tier: "Minion" | "MiniBoss" | "Boss" =
		if archetype == "Boss" then "Boss"
		elseif archetype == "MiniBoss" then "MiniBoss"
		else "Minion"

	local key = EnemyModels.GetTemplateKey(biomeLevel, tier)
	local tplFolder = ReplicatedStorage:FindFirstChild("EnemyTemplates")
	local sourceTpl: Model? = nil
	if tplFolder then
		local found = tplFolder:FindFirstChild(key)
		if found and found:IsA("Model") then
			sourceTpl = found
		end
	end
	if not sourceTpl then
		sourceTpl = runtimeCache[key]
		if not sourceTpl then
			sourceTpl = EnemyModels.BuildFresh(biomeLevel, tier)
			runtimeCache[key] = sourceTpl
		end
	end

	local clone = (sourceTpl :: Model):Clone()
	local extraScale =
		if archetype == "Elite" then 1.28
		elseif archetype == "Tank" then 1.18
		elseif archetype == "Swift" then 0.86
		else 1.0

	if extraScale ~= 1.0 then
		pcall(function()
			clone:ScaleTo(clone:GetScale() * extraScale)
		end)
	end

	local halfH = ((clone:GetAttribute("HalfHeight") :: number?) or 2.5) * extraScale
	local headH = ((clone:GetAttribute("HeadHeight") :: number?) or 5.2) * extraScale
	local root = clone.PrimaryPart or (clone:FindFirstChild("Root") :: BasePart)

	-- Add crisp archetype accents for Swift / Tank / Elite so players instantly read enemy roles!
	if root then
		local topLocalY = (headH - halfH)
		if archetype == "Elite" then
			for _, s in ipairs({ -1, 1 }) do
				local h = Instance.new("WedgePart")
				h.Name = "EliteHorn_" .. s
				h.Anchored = true; h.CanCollide = false; h.CanQuery = false; h.CanTouch = false; h.CastShadow = false
				h.Material = Enum.Material.Neon
				h.Color = Color3.fromRGB(255, 118, 42)
				h.Size = Vector3.new(0.36, 1.15, 0.36)
				h.CFrame = root.CFrame * CFrame.new(s * 0.85, topLocalY + 0.35, 0) * CFrame.Angles(0, 0, math.rad(-s * 18))
				h.Parent = clone
			end
			headH += 1.0
		elseif archetype == "Swift" then
			local fin = Instance.new("WedgePart")
			fin.Name = "SwiftBoltFin"
			fin.Anchored = true; fin.CanCollide = false; fin.CanQuery = false; fin.CanTouch = false; fin.CastShadow = false
			fin.Material = Enum.Material.Neon
			fin.Color = Color3.fromRGB(72, 232, 255)
			fin.Size = Vector3.new(0.24, 0.85, 1.55)
			fin.CFrame = root.CFrame * CFrame.new(0, topLocalY + 0.25, 0.25)
			fin.Parent = clone
		elseif archetype == "Tank" then
			for _, s in ipairs({ -1, 1 }) do
				local sh = Instance.new("Part")
				sh.Name = "TankShieldPlate_" .. s
				sh.Anchored = true; sh.CanCollide = false; sh.CanQuery = false; sh.CanTouch = false; sh.CastShadow = false
				sh.Material = Enum.Material.Plastic
				sh.TopSurface = Enum.SurfaceType.Studs
				sh.Color = Color3.fromRGB(134, 146, 168)
				sh.Size = Vector3.new(0.45, 1.65, 1.45)
				sh.CFrame = root.CFrame * CFrame.new(s * 1.95, 0.2, 0)
				sh.Parent = clone
			end
		end
	end

	clone:PivotTo(CFrame.new(spawnPos + Vector3.new(0, halfH, 0)))
	return clone, root, halfH, headH
end

return EnemyModels
