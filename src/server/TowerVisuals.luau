--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Units = require(Shared:WaitForChild("Units"))
local Waves = require(Shared:WaitForChild("Waves"))

local TowerVisuals = {}

local function studPart(size: Vector3, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.Plastic
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.FrontSurface = Enum.SurfaceType.Smooth
	p.BackSurface = Enum.SurfaceType.Smooth
	p.LeftSurface = Enum.SurfaceType.Smooth
	p.RightSurface = Enum.SurfaceType.Smooth
	return p
end

function TowerVisuals.CreateTowerModel(unitId: string, basePos: Vector3, level: number, padId: number): Model
	local def = Units.ById[unitId]
	local model = Instance.new("Model")
	model.Name = string.format("Tower_%d_%s", padId, unitId)
	model:SetAttribute("PadId", padId)
	model:SetAttribute("UnitId", unitId)
	model:SetAttribute("Level", level)

	-- Root pivot part (invisible anchor at base of tower on top of stone pad)
	local root = studPart(Vector3.new(3.6, 0.5, 3.6), def.PrimaryColor)
	root.Name = "Root"
	root.CFrame = CFrame.new(basePos + Vector3.new(0, 0.25, 0))
	root.Parent = model
	model.PrimaryPart = root

	local function addPart(name: string, size: Vector3, offset: Vector3, color: Color3, mat: Enum.Material?, rotDeg: Vector3?)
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

	if def.Style == "Ballista" then
		addPart("Stand", Vector3.new(1.8, 1.8, 1.8), Vector3.new(0, 1.15, 0), Color3.fromRGB(132, 84, 44))
		addPart("Crossbar", Vector3.new(4.2, 0.6, 0.7), Vector3.new(0, 2.3, -0.5), Color3.fromRGB(168, 108, 56))
		addPart("Rail", Vector3.new(0.8, 0.6, 3.6), Vector3.new(0, 2.3, 0), Color3.fromRGB(145, 92, 48))
		addPart("BoltTip", Vector3.new(0.5, 0.5, 1.4), Vector3.new(0, 2.55, -1.6), Color3.fromRGB(220, 230, 240), Enum.Material.Metal)
	elseif def.Style == "Knight" then
		addPart("Torso", Vector3.new(2.2, 2.2, 1.4), Vector3.new(0, 1.5, 0), def.PrimaryColor)
		addPart("Head", Vector3.new(1.6, 1.6, 1.6), Vector3.new(0, 3.4, 0), Color3.fromRGB(200, 210, 224))
		addPart("Plume", Vector3.new(0.6, 0.9, 1.4), Vector3.new(0, 4.5, 0.1), Color3.fromRGB(235, 68, 68))
		addPart("Sword", Vector3.new(0.45, 3.4, 0.7), Vector3.new(1.6, 2.6, -0.6), Color3.fromRGB(235, 242, 255), Enum.Material.Neon)
		addPart("Shield", Vector3.new(0.4, 2.0, 1.8), Vector3.new(-1.4, 1.8, -0.4), def.AccentColor)
	elseif def.Style == "Wizard" then
		addPart("Robe", Vector3.new(2.2, 2.4, 2.2), Vector3.new(0, 1.45, 0), def.PrimaryColor)
		addPart("Head", Vector3.new(1.4, 1.4, 1.4), Vector3.new(0, 3.3, 0), Color3.fromRGB(255, 214, 170))
		addPart("HatBrim", Vector3.new(3.0, 0.35, 3.0), Vector3.new(0, 4.15, 0), Color3.fromRGB(48, 128, 228))
		addPart("HatCone", Vector3.new(1.6, 1.6, 1.6), Vector3.new(0, 5.1, 0), Color3.fromRGB(48, 128, 228))
		addPart("Staff", Vector3.new(0.4, 4.2, 0.4), Vector3.new(1.5, 2.4, -0.5), Color3.fromRGB(145, 92, 48))
		addPart("Orb", Vector3.new(1.2, 1.2, 1.2), Vector3.new(1.5, 4.9, -0.5), def.AccentColor, Enum.Material.Neon)
	elseif def.Style == "Cannon" then
		addPart("BrickBase", Vector3.new(3.2, 1.6, 3.2), Vector3.new(0, 1.05, 0), Color3.fromRGB(168, 92, 62))
		addPart("Barrel", Vector3.new(1.6, 1.6, 3.8), Vector3.new(0, 2.5, -0.4), Color3.fromRGB(58, 64, 74), Enum.Material.Metal, Vector3.new(12, 0, 0))
		addPart("MuzzleRing", Vector3.new(1.9, 1.9, 0.5), Vector3.new(0, 2.85, -2.1), def.AccentColor, Enum.Material.Metal)
		addPart("Ball1", Vector3.new(0.9, 0.9, 0.9), Vector3.new(1.2, 0.8, 1.1), Color3.fromRGB(40, 44, 52))
	elseif def.Style == "Brazier" then
		addPart("Pedestal", Vector3.new(2.8, 1.6, 2.8), Vector3.new(0, 1.05, 0), Color3.fromRGB(110, 114, 126))
		addPart("Bowl", Vector3.new(3.2, 0.9, 3.2), Vector3.new(0, 2.2, 0), Color3.fromRGB(178, 120, 48))
		local flame = addPart("FlameCore", Vector3.new(2.0, 2.6, 2.0), Vector3.new(0, 3.8, 0), def.PrimaryColor, Enum.Material.Neon)
		addPart("FlameTip", Vector3.new(1.2, 1.5, 1.2), Vector3.new(0, 5.2, 0), def.AccentColor, Enum.Material.Neon)
		local fire = Instance.new("Fire")
		fire.Heat = 6
		fire.Size = 4
		fire.Color = def.PrimaryColor
		fire.SecondaryColor = def.AccentColor
		fire.Parent = flame
	else -- Arcane King
		addPart("Robe", Vector3.new(2.6, 2.8, 2.6), Vector3.new(0, 1.65, 0), Color3.fromRGB(84, 48, 152))
		addPart("Cape", Vector3.new(2.4, 2.6, 0.6), Vector3.new(0, 1.6, 1.4), Color3.fromRGB(224, 54, 118))
		addPart("Head", Vector3.new(1.6, 1.6, 1.6), Vector3.new(0, 3.8, 0), Color3.fromRGB(255, 224, 180))
		addPart("Crown", Vector3.new(1.9, 0.9, 1.9), Vector3.new(0, 4.95, 0), def.PrimaryColor, Enum.Material.Neon)
		addPart("Crystal", Vector3.new(1.4, 2.2, 1.4), Vector3.new(0, 6.7, 0), def.AccentColor, Enum.Material.Neon, Vector3.new(0, 45, 0))
	end

	-- Crisp overhead level & name badge
	local bb = Instance.new("BillboardGui")
	bb.Name = "TowerTag"
	bb.Size = UDim2.fromOffset(120, 34)
	bb.StudsOffset = Vector3.new(0, 6.2, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 130
	bb.Adornee = root
	bb.Parent = root

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
	bg.BackgroundTransparency = 0.2
	bg.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = bg

	local stroke = Instance.new("UIStroke")
	stroke.Color = Units.RarityColors[def.Rarity]
	stroke.Thickness = 2
	stroke.Parent = bg

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Label"
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = string.format("%s Lv.%d", def.Name, level)
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextScaled = true
	lbl.Parent = bg

	return model
end

function TowerVisuals.UpdateTowerBadge(model: Model, unitId: string, level: number)
	model:SetAttribute("Level", level)
	local root = model:FindFirstChild("Root")
	if not root then return end
	local tag = root:FindFirstChild("TowerTag")
	if not tag then return end
	local lbl = tag:FindFirstChild("Label", true)
	if lbl and lbl:IsA("TextLabel") then
		local def = Units.ById[unitId]
		lbl.Text = string.format("%s Lv.%d", def.Name, level)
	end
end

function TowerVisuals.CreateEnemyModel(enemyId: string, spawnPos: Vector3): Model
	local def = Waves.Enemies[enemyId]
	local model = Instance.new("Model")
	model.Name = "Enemy_" .. enemyId

	local body = studPart(def.Size, def.Color)
	body.Name = "Body"
	body.CFrame = CFrame.new(spawnPos + Vector3.new(0, def.Size.Y / 2, 0))
	body.Parent = model
	model.PrimaryPart = body

	-- Cute pixel eyes on the front face
	local eyeOffsetZ = -def.Size.Z / 2 - 0.08
	local eyeY = def.Size.Y * 0.22
	for _, xSign in ipairs({ -1, 1 }) do
		local eye = studPart(Vector3.new(0.45, 0.45, 0.15), Color3.fromRGB(24, 24, 30))
		eye.Name = "Eye"
		eye.CFrame = body.CFrame * CFrame.new(xSign * def.Size.X * 0.22, eyeY, eyeOffsetZ)
		eye.Parent = model
	end

	-- Crown/helmet accent on top
	local topCap = studPart(Vector3.new(def.Size.X * 0.72, 0.55, def.Size.Z * 0.72), def.AccentColor)
	topCap.Name = "Cap"
	topCap.CFrame = body.CFrame * CFrame.new(0, def.Size.Y / 2 + 0.25, 0)
	topCap.Parent = model

	-- Crisp overhead HP bar
	local bb = Instance.new("BillboardGui")
	bb.Name = "HPBar"
	bb.Size = UDim2.fromOffset(74, 14)
	bb.StudsOffset = Vector3.new(0, def.Size.Y / 2 + 1.8, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 140
	bb.Adornee = body
	bb.Parent = body

	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
	back.BorderSizePixel = 0
	back.Parent = bb

	local c1 = Instance.new("UICorner")
	c1.CornerRadius = UDim.new(0, 4)
	c1.Parent = back

	local s1 = Instance.new("UIStroke")
	s1.Color = Color3.fromRGB(16, 16, 22)
	s1.Thickness = 2
	s1.Parent = back

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(82, 232, 92)
	fill.BorderSizePixel = 0
	fill.Parent = back

	local c2 = Instance.new("UICorner")
	c2.CornerRadius = UDim.new(0, 4)
	c2.Parent = fill

	return model
end

function TowerVisuals.UpdateEnemyHP(model: Model, hp: number, maxHp: number)
	local body = model.PrimaryPart
	if not body then return end
	local fill = body:FindFirstChild("Fill", true)
	if fill and fill:IsA("Frame") then
		local ratio = math.clamp(hp / math.max(1, maxHp), 0, 1)
		fill.Size = UDim2.fromScale(ratio, 1)
		if ratio > 0.5 then
			fill.BackgroundColor3 = Color3.fromRGB(82, 232, 92)
		elseif ratio > 0.25 then
			fill.BackgroundColor3 = Color3.fromRGB(255, 204, 52)
		else
			fill.BackgroundColor3 = Color3.fromRGB(242, 68, 68)
		end
	end
end

return TowerVisuals
