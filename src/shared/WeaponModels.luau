--!strict

-- Shared Classic-Stud 3D Weapon Model Builder (used for Avatar Right-Hand holding, Weapon Shop 3D Viewports, & Hotbar Slot 1!)
-- Every weapon has a distinct, unmistakable 3D silhouette (Wood Sword, Iron Blade, Knight Broadsword, Frost Battleaxe, Magma Greatsword, Void Scythe, Divine Sunblade)!

local Constants = require(script.Parent:WaitForChild("Constants"))

local WeaponModels = {}

local function makePart(
	parent: Model,
	name: string,
	size: Vector3,
	localCF: CFrame,
	col: Color3,
	mat: Enum.Material?,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = name
	if shape then p.Shape = shape end
	p.Size = size
	p.CFrame = localCF
	p.Color = col
	p.Material = mat or Enum.Material.Plastic
	if p.Material == Enum.Material.Plastic then
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Inlet
	else
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function makeWedge(parent: Model, name: string, size: Vector3, localCF: CFrame, col: Color3, mat: Enum.Material?): WedgePart
	local p = Instance.new("WedgePart")
	p.Name = name
	p.Size = size
	p.CFrame = localCF
	p.Color = col
	p.Material = mat or Enum.Material.Plastic
	if p.Material == Enum.Material.Plastic then
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Inlet
	else
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.Parent = parent
	return p
end

-- Builds a crisp 3D classic-stud weapon centered around Grip at local (0, 0, 0), blade pointing +Y, cutting edge facing -Z!
function WeaponModels.Build(weaponId: string): Model?
	local w = Constants.WEAPONS[weaponId]
	if not w or w.Shape == "Fist" then
		return nil
	end

	local mdl = Instance.new("Model")
	mdl.Name = "Weapon3D_" .. weaponId
	mdl:SetAttribute("WeaponId", weaponId)

	local gripCol = Color3.fromRGB(78, 48, 28)
	local darkSteel = Color3.fromRGB(48, 54, 68)
	local grip = makePart(mdl, "Grip", Vector3.new(0.28, 1.15, 0.28), CFrame.new(0, 0, 0), gripCol)
	mdl.PrimaryPart = grip

	if weaponId == "WoodenSword" then
		-- Classic carved oak training sword with leather wrap & beveled tip!
		makePart(mdl, "Pommel", Vector3.new(0.42, 0.32, 0.42), CFrame.new(0, -0.68, 0), Color3.fromRGB(122, 78, 42))
		makePart(mdl, "Wrap1", Vector3.new(0.32, 0.22, 0.32), CFrame.new(0, -0.22, 0), Color3.fromRGB(56, 36, 22))
		makePart(mdl, "Wrap2", Vector3.new(0.32, 0.22, 0.32), CFrame.new(0, 0.22, 0), Color3.fromRGB(56, 36, 22))
		makePart(mdl, "Guard", Vector3.new(0.42, 0.32, 1.45), CFrame.new(0, 0.65, 0), Color3.fromRGB(132, 86, 44))
		makePart(mdl, "Blade", Vector3.new(0.22, 2.85, 0.62), CFrame.new(0, 2.22, 0), w.Color)
		makePart(mdl, "BladeRidge", Vector3.new(0.28, 2.55, 0.22), CFrame.new(0, 2.15, 0), w.Accent)
		makeWedge(mdl, "TipF", Vector3.new(0.22, 0.68, 0.31), CFrame.new(0, 3.98, -0.155) * CFrame.Angles(0, math.rad(180), 0), w.Color)
		makeWedge(mdl, "TipB", Vector3.new(0.22, 0.68, 0.31), CFrame.new(0, 3.98, 0.155), w.Color)

	elseif weaponId == "IronBlade" then
		-- Sleek emerald-pommel tempered steel knight blade!
		makePart(mdl, "Pommel", Vector3.new(0.44, 0.44, 0.44), CFrame.new(0, -0.72, 0), w.Accent, Enum.Material.Neon, Enum.PartType.Ball)
		makePart(mdl, "Guard", Vector3.new(0.40, 0.30, 1.65), CFrame.new(0, 0.65, 0), darkSteel)
		makePart(mdl, "GuardGem", Vector3.new(0.46, 0.36, 0.36), CFrame.new(0, 0.65, 0) * CFrame.Angles(math.rad(45), 0, 0), w.Accent, Enum.Material.Neon)
		makePart(mdl, "Blade", Vector3.new(0.20, 3.25, 0.66), CFrame.new(0, 2.42, 0), w.Color)
		makePart(mdl, "EdgeGlow", Vector3.new(0.24, 3.05, 0.16), CFrame.new(0, 2.40, -0.26), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "TipF", Vector3.new(0.20, 0.85, 0.33), CFrame.new(0, 4.46, -0.165) * CFrame.Angles(0, math.rad(180), 0), w.Color)
		makeWedge(mdl, "TipB", Vector3.new(0.20, 0.85, 0.33), CFrame.new(0, 4.46, 0.165), w.Color)

	elseif weaponId == "KnightBroadsword" then
		-- Royal Sapphire Broadsword with winged gold crossguard & glowing azure fuller!
		makePart(mdl, "Pommel", Vector3.new(0.50, 0.50, 0.50), CFrame.new(0, -0.76, 0), Color3.fromRGB(255, 212, 62), nil, Enum.PartType.Ball)
		makePart(mdl, "Guard", Vector3.new(0.46, 0.36, 2.15), CFrame.new(0, 0.68, 0), Color3.fromRGB(246, 198, 56))
		makeWedge(mdl, "GuardWingF", Vector3.new(0.38, 0.65, 0.45), CFrame.new(0, 1.05, -0.98) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(246, 198, 56))
		makeWedge(mdl, "GuardWingB", Vector3.new(0.38, 0.65, 0.45), CFrame.new(0, 1.05, 0.98), Color3.fromRGB(246, 198, 56))
		makePart(mdl, "Blade", Vector3.new(0.24, 3.65, 0.88), CFrame.new(0, 2.68, 0), w.Color)
		makePart(mdl, "BladeCore", Vector3.new(0.30, 3.35, 0.28), CFrame.new(0, 2.65, 0), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "TipF", Vector3.new(0.24, 0.98, 0.44), CFrame.new(0, 4.98, -0.22) * CFrame.Angles(0, math.rad(180), 0), w.Color)
		makeWedge(mdl, "TipB", Vector3.new(0.24, 0.98, 0.44), CFrame.new(0, 4.98, 0.22), w.Color)

	elseif weaponId == "FrostBattleaxe" then
		-- Twin-bladed Amethyst Frost Battleaxe with glowing cyan crystal edges!
		makePart(mdl, "Pommel", Vector3.new(0.46, 0.46, 0.46), CFrame.new(0, -0.82, 0), w.Accent, Enum.Material.Neon, Enum.PartType.Ball)
		makePart(mdl, "Shaft", Vector3.new(0.26, 3.95, 0.26), CFrame.new(0, 1.65, 0), Color3.fromRGB(62, 46, 98))
		makePart(mdl, "AxeHub", Vector3.new(0.56, 1.25, 0.85), CFrame.new(0, 3.15, 0), darkSteel)
		makePart(mdl, "HubGem", Vector3.new(0.64, 0.56, 0.56), CFrame.new(0, 3.15, 0) * CFrame.Angles(math.rad(45), 0, 0), w.Accent, Enum.Material.Neon)
		-- Front & Back curved axe blades
		makePart(mdl, "BladeF", Vector3.new(0.24, 1.85, 1.15), CFrame.new(0, 3.15, -0.92), w.Color)
		makeWedge(mdl, "BladeEdgeFT", Vector3.new(0.18, 0.95, 0.52), CFrame.new(0, 3.72, -1.62) * CFrame.Angles(0, math.rad(180), 0), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "BladeEdgeFB", Vector3.new(0.18, 0.95, 0.52), CFrame.new(0, 2.58, -1.62) * CFrame.Angles(math.rad(180), 0, 0), w.Accent, Enum.Material.Neon)
		makePart(mdl, "BladeB", Vector3.new(0.22, 1.35, 0.78), CFrame.new(0, 3.15, 0.78), w.Color)
		makePart(mdl, "BladeEdgeB", Vector3.new(0.16, 1.45, 0.24), CFrame.new(0, 3.15, 1.22), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "TopSpike", Vector3.new(0.32, 0.95, 0.32), CFrame.new(0, 4.18, 0), w.Accent, Enum.Material.Neon)

	elseif weaponId == "MagmaGreatsword" then
		-- Colossal Volcanic Obsidian & Blazing Magma Greatsword!
		makePart(mdl, "Pommel", Vector3.new(0.56, 0.56, 0.56), CFrame.new(0, -0.82, 0), w.Accent, Enum.Material.Neon, Enum.PartType.Ball)
		makePart(mdl, "Guard", Vector3.new(0.54, 0.48, 2.45), CFrame.new(0, 0.72, 0), Color3.fromRGB(32, 26, 30))
		makePart(mdl, "GuardLava", Vector3.new(0.58, 0.22, 2.25), CFrame.new(0, 0.72, 0), w.Accent, Enum.Material.Neon)
		makePart(mdl, "Blade", Vector3.new(0.28, 4.15, 1.08), CFrame.new(0, 2.95, 0), Color3.fromRGB(38, 28, 30))
		makePart(mdl, "LavaCore", Vector3.new(0.34, 3.85, 0.42), CFrame.new(0, 2.92, 0), w.Accent, Enum.Material.Neon)
		makePart(mdl, "LavaEdgeF", Vector3.new(0.20, 3.95, 0.18), CFrame.new(0, 2.92, -0.58), w.Color, Enum.Material.Neon)
		makeWedge(mdl, "TipF", Vector3.new(0.28, 1.15, 0.54), CFrame.new(0, 5.58, -0.27) * CFrame.Angles(0, math.rad(180), 0), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "TipB", Vector3.new(0.28, 1.15, 0.54), CFrame.new(0, 5.58, 0.27), w.Color, Enum.Material.Neon)

	elseif weaponId == "VoidScythe" then
		-- Massive Abyssal Reaper Crescent Scythe with glowing crimson-magenta energy edge!
		makePart(mdl, "Pommel", Vector3.new(0.45, 0.75, 0.45), CFrame.new(0, -0.95, 0), w.Accent, Enum.Material.Neon)
		makePart(mdl, "Shaft", Vector3.new(0.24, 4.85, 0.24), CFrame.new(0, 2.05, 0), w.Color)
		makePart(mdl, "ScytheHead", Vector3.new(0.48, 0.85, 0.85), CFrame.new(0, 4.35, -0.15), Color3.fromRGB(22, 16, 38))
		makePart(mdl, "HeadOrb", Vector3.new(0.62, 0.62, 0.62), CFrame.new(0, 4.35, -0.15), w.Accent, Enum.Material.Neon, Enum.PartType.Ball)
		-- Sweeping curved 3-segment scythe crescent!
		makePart(mdl, "BladeA", Vector3.new(0.20, 0.92, 2.15), CFrame.new(0, 4.55, -1.25) * CFrame.Angles(math.rad(-8), 0, 0), w.Color)
		makePart(mdl, "BladeAGlow", Vector3.new(0.14, 0.34, 2.25), CFrame.new(0, 4.18, -1.28) * CFrame.Angles(math.rad(-8), 0, 0), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "BladeTip", Vector3.new(0.18, 0.82, 1.85), CFrame.new(0, 3.85, -2.85) * CFrame.Angles(math.rad(-34), 0, 0), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "BackSpike", Vector3.new(0.24, 0.55, 0.95), CFrame.new(0, 4.45, 0.72), w.Accent, Enum.Material.Neon)

	else
		-- Divine Sunblade: Radiant White-Marble & Glowing Golden Solar Relic Claymore with Sunburst Guard!
		makePart(mdl, "Pommel", Vector3.new(0.58, 0.58, 0.58), CFrame.new(0, -0.84, 0), w.Accent, Enum.Material.Neon, Enum.PartType.Ball)
		makePart(mdl, "Guard", Vector3.new(0.52, 0.44, 2.65), CFrame.new(0, 0.74, 0), w.Accent, Enum.Material.Neon)
		makePart(mdl, "SunHub", Vector3.new(0.68, 0.85, 0.85), CFrame.new(0, 0.82, 0) * CFrame.Angles(math.rad(45), 0, 0), Color3.fromRGB(255, 244, 152), Enum.Material.Neon)
		makeWedge(mdl, "WingF", Vector3.new(0.36, 0.95, 0.65), CFrame.new(0, 1.25, -1.25) * CFrame.Angles(0, math.rad(180), 0), w.Color)
		makeWedge(mdl, "WingB", Vector3.new(0.36, 0.95, 0.65), CFrame.new(0, 1.25, 1.25), w.Color)
		makePart(mdl, "Blade", Vector3.new(0.26, 4.35, 1.05), CFrame.new(0, 3.05, 0), w.Color)
		makePart(mdl, "SolarBeam", Vector3.new(0.34, 4.10, 0.36), CFrame.new(0, 3.05, 0), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "TipF", Vector3.new(0.26, 1.25, 0.52), CFrame.new(0, 5.82, -0.26) * CFrame.Angles(0, math.rad(180), 0), w.Accent, Enum.Material.Neon)
		makeWedge(mdl, "TipB", Vector3.new(0.26, 1.25, 0.52), CFrame.new(0, 5.82, 0.26), w.Color)
	end

	return mdl
end

-- Mounts a live crisp 3D ViewportFrame preview of any weapon (tilted heroically like Sketch 1 & 2!)
function WeaponModels.MountViewport(parent: Instance, weaponId: string, zIndex: number?): ViewportFrame?
	local mdl = WeaponModels.Build(weaponId)
	if not mdl then return nil end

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

	-- Center & tilt weapon cleanly at a dramatic diagonal showcase angle (blade facing camera cleanly!)
	local bbCF, bbSize = mdl:GetBoundingBox()
	local center = bbCF.Position
	mdl:PivotTo(CFrame.Angles(math.rad(-24), math.rad(18), 0) * CFrame.new(-center))
	local maxDim = math.max(bbSize.X, bbSize.Y, bbSize.Z)

	local cam = Instance.new("Camera")
	cam.FieldOfView = 36
	cam.CFrame = CFrame.lookAt(Vector3.new(maxDim * 1.38, maxDim * 0.14, maxDim * 0.45), Vector3.new(0, 0, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam
	return vp
end

return WeaponModels
