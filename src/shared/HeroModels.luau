--!strict

local Units = require(script.Parent:WaitForChild("Units"))

local HeroModels = {}

local function studPart(size: Vector3, color: Color3, mat: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.Plastic
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	return p
end

-- Builds a detailed Classic Old-Roblox Stud R6 Minifigure Hero (usable in Workspace & ViewportFrame!)
function HeroModels.BuildCharacter(unitId: string, basePos: Vector3): Model
	local def = Units.ById[unitId] or Units.List[1]
	local model = Instance.new("Model")
	model.Name = "Hero_" .. def.Id

	local root = studPart(Vector3.new(3.8, 0.45, 3.8), Color3.fromRGB(154, 160, 172))
	root.Name = "Root"
	root.CFrame = CFrame.new(basePos + Vector3.new(0, 0.225, 0))
	root.Parent = model
	model.PrimaryPart = root

	local function part(name: string, size: Vector3, offset: Vector3, color: Color3, mat: Enum.Material?, rotDeg: Vector3?)
		local p = studPart(size, color, mat)
		p.Name = name
		local cf = root.CFrame * CFrame.new(offset)
		if rotDeg then
			cf *= CFrame.Angles(math.rad(rotDeg.X), math.rad(rotDeg.Y), math.rad(rotDeg.Z))
		end
		p.CFrame = cf
		p.Parent = model
		return p
	end

	local isDarkEntity = (def.Style == "Reaper" or def.Style == "Glitch")
	local skinColor = if isDarkEntity then Color3.fromRGB(28, 30, 42) else Color3.fromRGB(255, 224, 62)
	local armorPrimary = def.PrimaryColor
	local armorAccent = def.AccentColor
	local bootColor = if isDarkEntity then Color3.fromRGB(22, 20, 34) else Color3.fromRGB(110, 62, 34)
	local beltColor = Color3.fromRGB(84, 52, 32)

	-- Legs + Boots
	part("LeftLeg", Vector3.new(0.95, 1.7, 1.0), Vector3.new(-0.52, 1.1, 0), bootColor)
	part("RightLeg", Vector3.new(0.95, 1.7, 1.0), Vector3.new(0.52, 1.1, 0), bootColor)
	-- Torso + Belt + Emblem
	part("Torso", Vector3.new(2.05, 2.0, 1.1), Vector3.new(0, 2.95, 0), armorPrimary)
	part("Belt", Vector3.new(2.15, 0.35, 1.18), Vector3.new(0, 2.15, 0), beltColor)
	part("Buckle", Vector3.new(0.55, 0.4, 0.2), Vector3.new(0, 2.15, -0.6), Color3.fromRGB(255, 206, 52), Enum.Material.Metal)
	part("Emblem", Vector3.new(0.75, 0.75, 0.16), Vector3.new(0, 3.15, -0.58), armorAccent, nil, Vector3.new(0, 0, 45))

	-- Arms + Classic Stud Pauldrons
	part("LeftArm", Vector3.new(0.88, 1.9, 0.92), Vector3.new(-1.5, 2.9, -0.15), skinColor, nil, Vector3.new(18, 0, 0))
	part("RightArm", Vector3.new(0.88, 1.9, 0.92), Vector3.new(1.5, 2.9, -0.25), skinColor, nil, Vector3.new(28, 0, 0))
	part("LeftPauldron", Vector3.new(1.15, 0.95, 1.15), Vector3.new(-1.55, 3.65, 0), armorAccent)
	part("RightPauldron", Vector3.new(1.15, 0.95, 1.15), Vector3.new(1.55, 3.65, 0), armorAccent)

	-- Classic Roblox Head + Face
	local head = part("Head", Vector3.new(1.35, 1.35, 1.35), Vector3.new(0, 4.65, 0), skinColor)
	head.FrontSurface = Enum.SurfaceType.Smooth
	local eyeCol = if isDarkEntity then armorAccent else Color3.fromRGB(20, 20, 24)
	local eyeMat = if isDarkEntity then Enum.Material.Neon else Enum.Material.Plastic
	part("EyeL", Vector3.new(0.24, 0.24, 0.08), Vector3.new(-0.28, 4.72, -0.68), eyeCol, eyeMat)
	part("EyeR", Vector3.new(0.24, 0.24, 0.08), Vector3.new(0.28, 4.72, -0.68), eyeCol, eyeMat)
	if not isDarkEntity then
		part("BrowL", Vector3.new(0.36, 0.12, 0.1), Vector3.new(-0.28, 4.92, -0.69), Color3.fromRGB(24, 20, 18), nil, Vector3.new(0, 0, -16))
		part("BrowR", Vector3.new(0.36, 0.12, 0.1), Vector3.new(0.28, 4.92, -0.69), Color3.fromRGB(24, 20, 18), nil, Vector3.new(0, 0, 16))
		part("Mouth", Vector3.new(0.42, 0.1, 0.08), Vector3.new(0, 4.35, -0.68), Color3.fromRGB(32, 24, 24))
	end

	-- Class-Specific Headgear, Weapons & Accessories!
	if def.Style == "Ballista" then
		part("HoodTop", Vector3.new(1.55, 0.45, 1.55), Vector3.new(0, 5.45, 0.05), Color3.fromRGB(58, 148, 62))
		part("HoodBack", Vector3.new(1.55, 1.3, 0.4), Vector3.new(0, 4.75, 0.65), Color3.fromRGB(58, 148, 62))
		part("Quiver", Vector3.new(0.65, 1.8, 0.55), Vector3.new(0.4, 3.2, 0.8), Color3.fromRGB(132, 78, 38), nil, Vector3.new(0, 0, -18))
		part("BowLimbTop", Vector3.new(0.26, 1.5, 0.35), Vector3.new(1.55, 3.3, -1.2), Color3.fromRGB(154, 96, 46), nil, Vector3.new(18, 0, 0))
		part("BowLimbBot", Vector3.new(0.26, 1.5, 0.35), Vector3.new(1.55, 2.0, -1.2), Color3.fromRGB(154, 96, 46), nil, Vector3.new(-18, 0, 0))
		part("Arrow", Vector3.new(0.18, 0.18, 2.2), Vector3.new(1.55, 2.65, -1.5), Color3.fromRGB(238, 242, 250))

	elseif def.Style == "Knight" then
		part("HelmetDome", Vector3.new(1.6, 0.72, 1.6), Vector3.new(0, 5.38, 0), Color3.fromRGB(186, 194, 208), Enum.Material.Metal)
		part("HelmetCrest", Vector3.new(0.38, 0.55, 1.5), Vector3.new(0, 5.85, 0), Color3.fromRGB(224, 232, 245))
		part("Shield", Vector3.new(0.38, 2.1, 2.1), Vector3.new(-1.85, 2.65, -0.7), Color3.fromRGB(172, 180, 194), Enum.Material.Metal)
		part("ShieldBoss", Vector3.new(0.48, 0.75, 0.75), Vector3.new(-1.92, 2.65, -0.7), Color3.fromRGB(246, 200, 54), Enum.Material.Metal)
		part("SwordHilt", Vector3.new(0.95, 0.28, 0.32), Vector3.new(1.55, 2.55, -1.05), Color3.fromRGB(246, 198, 52), Enum.Material.Metal)
		part("SwordBlade", Vector3.new(0.26, 2.7, 0.58), Vector3.new(1.55, 3.85, -1.2), Color3.fromRGB(232, 240, 252), Enum.Material.Metal, Vector3.new(-10, 0, 0))

	elseif def.Style == "Scout" then
		part("ScoutCap", Vector3.new(1.62, 0.45, 1.62), Vector3.new(0, 5.42, -0.05), Color3.fromRGB(40, 152, 68))
		part("CapFeather", Vector3.new(0.22, 0.95, 0.32), Vector3.new(0.75, 5.9, 0.2), Color3.fromRGB(255, 224, 72), nil, Vector3.new(-14, 0, -18))
		part("Scarf", Vector3.new(1.9, 0.45, 1.4), Vector3.new(0, 3.92, 0.1), Color3.fromRGB(152, 246, 148))
		part("DaggerL", Vector3.new(0.22, 1.5, 0.42), Vector3.new(-1.55, 3.1, -1.05), Color3.fromRGB(218, 238, 248), Enum.Material.Metal, Vector3.new(-28, 0, 0))
		part("DaggerR", Vector3.new(0.22, 1.5, 0.42), Vector3.new(1.55, 3.1, -1.05), Color3.fromRGB(218, 238, 248), Enum.Material.Metal, Vector3.new(-28, 0, 0))

	elseif def.Style == "Spearman" then
		part("GuardHelm", Vector3.new(1.64, 0.85, 1.64), Vector3.new(0, 5.35, 0), Color3.fromRGB(134, 146, 166), Enum.Material.Metal)
		part("Plume", Vector3.new(0.4, 0.7, 1.5), Vector3.new(0, 6.0, 0.1), Color3.fromRGB(224, 172, 74))
		part("SpearShaft", Vector3.new(0.3, 5.0, 0.3), Vector3.new(1.62, 3.4, -0.95), Color3.fromRGB(122, 78, 38))
		part("HalberdBlade", Vector3.new(0.24, 1.3, 1.15), Vector3.new(1.62, 5.95, -1.15), Color3.fromRGB(226, 234, 246), Enum.Material.Metal)
		part("TowerShield", Vector3.new(0.4, 2.3, 1.6), Vector3.new(-1.82, 2.55, -0.68), Color3.fromRGB(118, 134, 158), Enum.Material.Metal)

	elseif def.Style == "Wizard" then
		part("HatBrim", Vector3.new(2.7, 0.28, 2.7), Vector3.new(0, 5.38, 0), Color3.fromRGB(44, 118, 224))
		part("HatMid", Vector3.new(1.6, 1.1, 1.6), Vector3.new(0, 6.0, 0.08), Color3.fromRGB(52, 134, 242))
		part("HatTip", Vector3.new(0.9, 1.0, 0.9), Vector3.new(0, 6.9, 0.25), Color3.fromRGB(68, 158, 255), nil, Vector3.new(15, 0, 0))
		part("Cape", Vector3.new(2.0, 2.6, 0.3), Vector3.new(0, 2.4, 0.72), Color3.fromRGB(40, 96, 192))
		part("StaffShaft", Vector3.new(0.32, 4.4, 0.32), Vector3.new(1.65, 3.0, -0.95), Color3.fromRGB(136, 84, 42))
		part("IceOrb", Vector3.new(1.15, 1.15, 1.15), Vector3.new(1.65, 5.5, -0.95), Color3.fromRGB(128, 236, 255), Enum.Material.Neon)

	elseif def.Style == "Cannon" then
		part("Helm", Vector3.new(1.68, 1.48, 1.68), Vector3.new(0, 4.75, 0), Color3.fromRGB(84, 92, 108), Enum.Material.Metal)
		part("VisorGlow", Vector3.new(1.1, 0.24, 0.16), Vector3.new(0, 4.82, -0.84), Color3.fromRGB(255, 154, 48), Enum.Material.Neon)
		part("HammerShaft", Vector3.new(0.38, 4.2, 0.38), Vector3.new(1.65, 3.2, -1.0), Color3.fromRGB(108, 72, 44), nil, Vector3.new(-12, 0, 0))
		part("HammerHead", Vector3.new(1.7, 1.5, 2.5), Vector3.new(1.65, 5.1, -1.3), Color3.fromRGB(72, 78, 92), Enum.Material.Metal, Vector3.new(-12, 0, 0))
		part("HammerTrim", Vector3.new(1.82, 0.45, 2.62), Vector3.new(1.65, 5.1, -1.3), Color3.fromRGB(255, 186, 52), Enum.Material.Metal, Vector3.new(-12, 0, 0))

	elseif def.Style == "Brazier" then
		part("FlameHelm", Vector3.new(1.65, 1.42, 1.65), Vector3.new(0, 4.78, 0), Color3.fromRGB(186, 44, 40))
		part("HornL", Vector3.new(0.36, 1.0, 0.36), Vector3.new(-0.95, 5.65, 0), Color3.fromRGB(255, 212, 68), nil, Vector3.new(0, 0, 26))
		part("HornR", Vector3.new(0.36, 1.0, 0.36), Vector3.new(0.95, 5.65, 0), Color3.fromRGB(255, 212, 68), nil, Vector3.new(0, 0, -26))
		part("AxeShaft", Vector3.new(0.35, 4.4, 0.35), Vector3.new(1.65, 3.1, -1.0), Color3.fromRGB(64, 46, 38))
		local blade = part("FlameBlade", Vector3.new(0.3, 1.8, 1.6), Vector3.new(1.65, 4.8, -1.2), Color3.fromRGB(255, 114, 34), Enum.Material.Neon)
		part("TowerShield", Vector3.new(0.4, 2.5, 1.8), Vector3.new(-1.8, 2.5, -0.7), Color3.fromRGB(204, 48, 44))
		local fire = Instance.new("Fire")
		fire.Heat = 4
		fire.Size = 2.4
		fire.Color = Color3.fromRGB(255, 120, 36)
		fire.SecondaryColor = Color3.fromRGB(255, 224, 68)
		fire.Parent = blade

	elseif def.Style == "Storm" then
		part("VoltHelm", Vector3.new(1.62, 0.9, 1.62), Vector3.new(0, 5.2, 0), Color3.fromRGB(64, 46, 146))
		part("VoltVisor", Vector3.new(1.4, 0.32, 0.25), Vector3.new(0, 4.8, -0.75), Color3.fromRGB(112, 232, 255), Enum.Material.Neon)
		part("CrossbowBody", Vector3.new(0.45, 0.45, 2.6), Vector3.new(1.55, 2.8, -1.5), Color3.fromRGB(58, 42, 128))
		part("CrossbowArc", Vector3.new(2.4, 0.32, 0.38), Vector3.new(1.55, 2.85, -2.3), Color3.fromRGB(112, 232, 255), Enum.Material.Neon)
		part("StormCape", Vector3.new(2.1, 2.7, 0.3), Vector3.new(0, 2.5, 0.72), Color3.fromRGB(84, 58, 178))

	elseif def.Style == "Paladin" then
		part("SunHelm", Vector3.new(1.65, 0.95, 1.65), Vector3.new(0, 5.3, 0), Color3.fromRGB(255, 212, 62), Enum.Material.Metal)
		part("WingL", Vector3.new(1.6, 0.7, 0.35), Vector3.new(-1.85, 3.8, 0.85), Color3.fromRGB(255, 236, 132), Enum.Material.Neon, Vector3.new(0, 18, 22))
		part("WingR", Vector3.new(1.6, 0.7, 0.35), Vector3.new(1.85, 3.8, 0.85), Color3.fromRGB(255, 236, 132), Enum.Material.Neon, Vector3.new(0, -18, -22))
		part("SunHammerShaft", Vector3.new(0.36, 4.4, 0.36), Vector3.new(1.65, 3.2, -1.0), Color3.fromRGB(255, 206, 52), Enum.Material.Metal)
		part("SunHammerHead", Vector3.new(1.6, 1.4, 2.2), Vector3.new(1.65, 5.3, -1.1), Color3.fromRGB(255, 152, 42), Enum.Material.Neon)

	elseif def.Style == "Reaper" then
		part("ReaperHood", Vector3.new(1.85, 1.75, 1.85), Vector3.new(0, 4.95, 0.1), Color3.fromRGB(38, 18, 68))
		part("VoidCape", Vector3.new(2.4, 3.3, 0.35), Vector3.new(0, 2.5, 0.78), Color3.fromRGB(48, 22, 86))
		part("ScytheShaft", Vector3.new(0.34, 5.4, 0.34), Vector3.new(1.68, 3.4, -0.95), Color3.fromRGB(32, 24, 48))
		part("ScytheBlade", Vector3.new(0.28, 0.9, 2.6), Vector3.new(1.68, 6.0, -1.8), Color3.fromRGB(255, 58, 168), Enum.Material.Neon, Vector3.new(18, 0, 0))
		part("VoidAura", Vector3.new(2.5, 0.28, 2.5), Vector3.new(0, 6.5, 0.15), Color3.fromRGB(216, 74, 255), Enum.Material.Neon, Vector3.new(-10, 0, 0))

	elseif def.Style == "Dragon" then
		part("DragonHelm", Vector3.new(1.75, 1.45, 1.75), Vector3.new(0, 4.85, 0), Color3.fromRGB(168, 22, 42))
		part("DragHornL", Vector3.new(0.42, 1.5, 0.42), Vector3.new(-1.05, 5.95, 0.25), Color3.fromRGB(255, 178, 42), Enum.Material.Neon, Vector3.new(-22, 0, 28))
		part("DragHornR", Vector3.new(0.42, 1.5, 0.42), Vector3.new(1.05, 5.95, 0.25), Color3.fromRGB(255, 178, 42), Enum.Material.Neon, Vector3.new(-22, 0, -28))
		part("DragWingL", Vector3.new(2.2, 1.8, 0.35), Vector3.new(-2.1, 3.7, 0.95), Color3.fromRGB(196, 36, 48), nil, Vector3.new(0, 24, 18))
		part("DragWingR", Vector3.new(2.2, 1.8, 0.35), Vector3.new(2.1, 3.7, 0.95), Color3.fromRGB(196, 36, 48), nil, Vector3.new(0, -24, -18))
		part("MagmaSword", Vector3.new(0.36, 3.8, 0.95), Vector3.new(1.68, 4.4, -1.2), Color3.fromRGB(255, 134, 34), Enum.Material.Neon, Vector3.new(-10, 0, 0))

	elseif def.Style == "Celestial" then
		part("StarCrown", Vector3.new(1.75, 0.72, 1.75), Vector3.new(0, 5.55, 0), Color3.fromRGB(255, 226, 92), Enum.Material.Neon)
		part("AstralHalo", Vector3.new(3.1, 0.32, 3.1), Vector3.new(0, 6.85, 0.2), Color3.fromRGB(64, 248, 236), Enum.Material.Neon, Vector3.new(16, 0, 0))
		part("PrismWingL", Vector3.new(2.4, 2.1, 0.32), Vector3.new(-2.25, 3.85, 0.95), Color3.fromRGB(82, 238, 255), Enum.Material.Neon, Vector3.new(0, 22, 20))
		part("PrismWingR", Vector3.new(2.4, 2.1, 0.32), Vector3.new(2.25, 3.85, 0.95), Color3.fromRGB(82, 238, 255), Enum.Material.Neon, Vector3.new(0, -22, -20))
		part("StarBlade", Vector3.new(0.35, 4.2, 0.95), Vector3.new(1.7, 4.5, -1.25), Color3.fromRGB(168, 255, 252), Enum.Material.Neon, Vector3.new(-12, 0, 0))

	elseif def.Style == "Glitch" then
		part("MatrixCrown", Vector3.new(1.8, 0.8, 1.8), Vector3.new(0, 5.55, 0), Color3.fromRGB(48, 255, 214), Enum.Material.Neon)
		part("GlitchCube1", Vector3.new(0.75, 0.75, 0.75), Vector3.new(-2.1, 5.1, 0.6), Color3.fromRGB(48, 255, 214), Enum.Material.Neon, Vector3.new(25, 30, 15))
		part("GlitchCube2", Vector3.new(0.75, 0.75, 0.75), Vector3.new(2.1, 5.4, 0.4), Color3.fromRGB(255, 62, 168), Enum.Material.Neon, Vector3.new(-20, 45, 20))
		part("GlitchCube3", Vector3.new(0.65, 0.65, 0.65), Vector3.new(0, 6.7, 0.3), Color3.fromRGB(48, 255, 214), Enum.Material.Neon, Vector3.new(35, 20, 45))
		part("CyberScytheShaft", Vector3.new(0.35, 5.4, 0.35), Vector3.new(1.7, 3.4, -0.95), Color3.fromRGB(24, 28, 40))
		part("CyberScytheBlade", Vector3.new(0.3, 1.0, 2.8), Vector3.new(1.7, 6.1, -1.85), Color3.fromRGB(48, 255, 214), Enum.Material.Neon, Vector3.new(16, 0, 0))

	elseif def.Style == "Divine" then
		part("SeraphHelm", Vector3.new(1.68, 0.96, 1.68), Vector3.new(0, 5.32, 0), Color3.fromRGB(248, 252, 255), Enum.Material.Metal)
		part("SeraphCrown", Vector3.new(1.82, 0.48, 1.82), Vector3.new(0, 5.76, 0), Color3.fromRGB(255, 216, 68), Enum.Material.Metal)
		part("DivineHalo", Vector3.new(2.85, 0.24, 2.85), Vector3.new(0, 6.75, 0.15), Color3.fromRGB(255, 232, 118), Enum.Material.Neon, Vector3.new(14, 0, 0))
		part("SeraphCape", Vector3.new(2.35, 3.2, 0.32), Vector3.new(0, 2.55, 0.78), Color3.fromRGB(248, 250, 255))
		part("SeraphWingL", Vector3.new(2.55, 1.9, 0.32), Vector3.new(-2.25, 4.0, 0.95), Color3.fromRGB(255, 246, 212), nil, Vector3.new(0, 22, 24))
		part("SeraphWingR", Vector3.new(2.55, 1.9, 0.32), Vector3.new(2.25, 4.0, 0.95), Color3.fromRGB(255, 246, 212), nil, Vector3.new(0, -22, -24))
		part("SunbladeHilt", Vector3.new(1.25, 0.34, 0.36), Vector3.new(1.68, 2.65, -1.1), Color3.fromRGB(255, 206, 52), Enum.Material.Metal)
		part("SunbladeEdge", Vector3.new(0.32, 4.2, 0.92), Vector3.new(1.68, 4.75, -1.25), Color3.fromRGB(255, 236, 128), Enum.Material.Neon, Vector3.new(-10, 0, 0))

	else -- Arcane King (Legendary)
		part("RoyalCape", Vector3.new(2.3, 3.1, 0.35), Vector3.new(0, 2.55, 0.78), Color3.fromRGB(204, 42, 92))
		part("CrownBase", Vector3.new(1.62, 0.65, 1.62), Vector3.new(0, 5.5, 0), Color3.fromRGB(255, 206, 48), Enum.Material.Neon)
		part("CrownGem", Vector3.new(0.45, 0.55, 0.25), Vector3.new(0, 5.55, -0.82), Color3.fromRGB(112, 232, 255), Enum.Material.Neon)
		part("Halo", Vector3.new(2.4, 0.28, 2.4), Vector3.new(0, 6.55, 0.15), Color3.fromRGB(224, 120, 255), Enum.Material.Neon, Vector3.new(12, 0, 0))
		part("GreatswordHilt", Vector3.new(1.3, 0.35, 0.35), Vector3.new(1.65, 2.55, -1.1), Color3.fromRGB(255, 206, 48), Enum.Material.Metal)
		part("GreatswordBlade", Vector3.new(0.32, 3.6, 0.85), Vector3.new(1.65, 4.35, -1.25), Color3.fromRGB(132, 234, 255), Enum.Material.Neon, Vector3.new(-10, 0, 0))
	end

	return model
end

return HeroModels
