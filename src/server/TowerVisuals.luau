--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Units = require(Shared:WaitForChild("Units"))
local Waves = require(Shared:WaitForChild("Waves"))
local HeroModels = require(Shared:WaitForChild("HeroModels"))

local TowerVisuals = {}

local function studPart(size: Vector3, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.Plastic
	p.MaterialVariant = ""
	if p.Material == Enum.Material.Plastic then
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Studs
		p.FrontSurface = Enum.SurfaceType.Studs
		p.BackSurface = Enum.SurfaceType.Studs
		p.LeftSurface = Enum.SurfaceType.Studs
		p.RightSurface = Enum.SurfaceType.Studs
	end
	return p
end

local function updateAuraTier(model: Model, unitId: string, level: number)
	local root = model:FindFirstChild("Root")
	if not root or not root:IsA("BasePart") then return end

	local oldAura = model:FindFirstChild("LevelAura")
	if oldAura then oldAura:Destroy() end

	if level >= 2 then
		local def = Units.ById[unitId]
		local aura = Instance.new("Part")
		aura.Name = "LevelAura"
		aura.Anchored = true
		aura.CanCollide = false
		aura.Material = Enum.Material.Neon
		aura.Color = if level >= 4 then Color3.fromRGB(255, 214, 64) else Units.RarityColors[def.Rarity]
		aura.Transparency = if level >= 4 then 0.25 else 0.45
		local padW = 4.2 + (level - 2) * 0.45
		aura.Size = Vector3.new(padW, 0.24, padW)
		aura.CFrame = root.CFrame * CFrame.new(0, -0.18, 0)
		aura.Parent = model
	end
end

function TowerVisuals.CreateTowerModel(unitId: string, basePos: Vector3, level: number, padId: number): Model
	local def = Units.ById[unitId]
	local model = HeroModels.BuildCharacter(unitId, basePos)
	model.Name = string.format("Tower_%d_%s", padId, unitId)
	model:SetAttribute("PadId", padId)
	model:SetAttribute("UnitId", unitId)
	model:SetAttribute("Level", level)

	local root = model.PrimaryPart :: BasePart
	updateAuraTier(model, unitId, level)

	-- Crisp overhead level & star badge
	local bb = Instance.new("BillboardGui")
	bb.Name = "TowerTag"
	bb.Size = UDim2.fromOffset(136, 36)
	bb.StudsOffset = Vector3.new(0, 7.6, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 120
	bb.Adornee = root
	bb.Parent = root

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
	bg.BackgroundTransparency = 0.16
	bg.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = bg

	local stroke = Instance.new("UIStroke")
	stroke.Color = Units.RarityColors[def.Rarity]
	stroke.Thickness = 2.5
	stroke.Parent = bg

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Label"
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.FontFace = Font.new("rbxasset://fonts/families/ComicNeueAngular.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	lbl.Text = string.format("%s Lv.%d", def.Name, level)
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextScaled = true
	lbl.Parent = bg

	return model
end

function TowerVisuals.UpdateTowerBadge(model: Model, unitId: string, level: number)
	model:SetAttribute("Level", level)
	updateAuraTier(model, unitId, level)
	local root = model:FindFirstChild("Root")
	if not root then return end
	local tag = root:FindFirstChild("TowerTag")
	if not tag then return end
	local lbl = tag:FindFirstChild("Label", true)
	if lbl and lbl:IsA("TextLabel") then
		local def = Units.ById[unitId]
		local stars = string.rep("★", level - 1)
		lbl.Text = if level >= 4 then string.format("%s MAX", def.Name) else string.format("%s Lv.%d %s", def.Name, level, stars)
		lbl.TextColor3 = if level >= 4 then Color3.fromRGB(255, 224, 86) else Color3.fromRGB(255, 255, 255)
	end
end

-- Detailed Classic 6-Sided Stud Voxel Enemy Models (Slime, Goblin, Orc, IronKnight, SkyGolemBoss!)
function TowerVisuals.CreateEnemyModel(enemyId: string, spawnPos: Vector3): Model
	local def = Waves.Enemies[enemyId]
	local model = Instance.new("Model")
	model.Name = "Enemy_" .. enemyId

	local body = studPart(def.Size, def.Color)
	body.Name = "Body"
	body.CFrame = CFrame.new(spawnPos + Vector3.new(0, def.Size.Y / 2, 0))
	body.Parent = model
	model.PrimaryPart = body

	local function addPart(name: string, size: Vector3, offset: Vector3, color: Color3, mat: Enum.Material?, rotDeg: Vector3?)
		local p = studPart(size, color, mat)
		p.Name = name
		local cf = body.CFrame * CFrame.new(offset)
		if rotDeg then
			cf *= CFrame.Angles(math.rad(rotDeg.X), math.rad(rotDeg.Y), math.rad(rotDeg.Z))
		end
		p.CFrame = cf
		p.Parent = model
		return p
	end

	-- Eyes on front (-Z)
	local ez = -def.Size.Z / 2 - 0.1
	local ey = def.Size.Y * 0.22
	local eyeCol = if enemyId == "SkyGolemBoss" or enemyId == "IronKnight" then Color3.fromRGB(255, 76, 134) else Color3.fromRGB(22, 22, 28)
	local eyeMat = if enemyId == "SkyGolemBoss" or enemyId == "IronKnight" then Enum.Material.Neon else Enum.Material.Plastic
	addPart("EyeL", Vector3.new(0.45, 0.45, 0.16), Vector3.new(-def.Size.X * 0.22, ey, ez), eyeCol, eyeMat)
	addPart("EyeR", Vector3.new(0.45, 0.45, 0.16), Vector3.new(def.Size.X * 0.22, ey, ez), eyeCol, eyeMat)

	-- Unique Voxel Silhouette per Enemy Class!
	if enemyId == "Slime" then
		body.Transparency = 0.18
		addPart("Core", def.Size * 0.52, Vector3.new(0, 0, 0), def.AccentColor, Enum.Material.Neon)
		addPart("CrownDrop", Vector3.new(1.4, 0.65, 1.4), Vector3.new(0, def.Size.Y / 2 + 0.3, 0), def.Color)
	elseif enemyId == "Goblin" then
		-- Pointy ears + wooden club!
		addPart("EarL", Vector3.new(0.9, 0.45, 0.4), Vector3.new(-def.Size.X / 2 - 0.35, ey + 0.2, 0), def.Color, nil, Vector3.new(0, 0, -18))
		addPart("EarR", Vector3.new(0.9, 0.45, 0.4), Vector3.new(def.Size.X / 2 + 0.35, ey + 0.2, 0), def.Color, nil, Vector3.new(0, 0, 18))
		addPart("Club", Vector3.new(0.6, 2.2, 0.6), Vector3.new(def.Size.X / 2 + 0.45, 0.3, -0.4), Color3.fromRGB(134, 86, 44), nil, Vector3.new(25, 0, 0))
	elseif enemyId == "Orc" then
		-- Tusks + heavy red pauldrons!
		addPart("TuskL", Vector3.new(0.32, 0.65, 0.32), Vector3.new(-0.55, -0.2, ez - 0.05), Color3.fromRGB(242, 236, 214))
		addPart("TuskR", Vector3.new(0.32, 0.65, 0.32), Vector3.new(0.55, -0.2, ez - 0.05), Color3.fromRGB(242, 236, 214))
		addPart("PauldronL", Vector3.new(1.3, 1.3, 1.5), Vector3.new(-def.Size.X / 2 - 0.5, 0.9, 0), def.AccentColor)
		addPart("PauldronR", Vector3.new(1.3, 1.3, 1.5), Vector3.new(def.Size.X / 2 + 0.5, 0.9, 0), def.AccentColor)
	elseif enemyId == "IronKnight" then
		-- Plumed dark helmet + crimson cape + broadsword!
		addPart("HelmCrest", Vector3.new(0.7, 1.2, 2.2), Vector3.new(0, def.Size.Y / 2 + 0.55, 0), def.AccentColor)
		addPart("Cape", Vector3.new(def.Size.X * 0.9, def.Size.Y * 0.85, 0.4), Vector3.new(0, -0.1, def.Size.Z / 2 + 0.25), Color3.fromRGB(142, 34, 58))
		addPart("Sword", Vector3.new(0.4, 3.6, 0.8), Vector3.new(def.Size.X / 2 + 0.55, 0.4, -0.6), Color3.fromRGB(218, 226, 240))
	else -- SkyGolemBoss!
		-- Towering horned shoulder crags + glowing arcane core + floating stone crown!
		addPart("RuneCore", Vector3.new(2.2, 2.2, 0.5), Vector3.new(0, 0.2, ez - 0.15), def.AccentColor, Enum.Material.Neon)
		addPart("ShoulderL", Vector3.new(2.6, 2.8, 2.8), Vector3.new(-def.Size.X / 2 - 1.1, 1.6, 0), Color3.fromRGB(92, 62, 138))
		addPart("ShoulderR", Vector3.new(2.6, 2.8, 2.8), Vector3.new(def.Size.X / 2 + 1.1, 1.6, 0), Color3.fromRGB(92, 62, 138))
		addPart("HornL", Vector3.new(1.0, 2.4, 1.0), Vector3.new(-2.0, def.Size.Y / 2 + 1.0, 0), def.AccentColor, Enum.Material.Neon, Vector3.new(0, 0, 22))
		addPart("HornR", Vector3.new(1.0, 2.4, 1.0), Vector3.new(2.0, def.Size.Y / 2 + 1.0, 0), def.AccentColor, Enum.Material.Neon, Vector3.new(0, 0, -22))
	end

	-- Crisp overhead HP bar
	local bb = Instance.new("BillboardGui")
	bb.Name = "HPBar"
	bb.Size = if enemyId == "SkyGolemBoss" then UDim2.fromOffset(120, 18) else UDim2.fromOffset(74, 14)
	bb.StudsOffset = Vector3.new(0, def.Size.Y / 2 + 2.2, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 140
	bb.Adornee = body
	bb.Parent = body

	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
	back.BorderSizePixel = 0
	back.Parent = bb
	local c1 = Instance.new("UICorner") c1.CornerRadius = UDim.new(0, 4) c1.Parent = back
	local s1 = Instance.new("UIStroke") s1.Color = Color3.fromRGB(16, 16, 22) s1.Thickness = 2 s1.Parent = back

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(82, 232, 92)
	fill.BorderSizePixel = 0
	fill.Parent = back
	local c2 = Instance.new("UICorner") c2.CornerRadius = UDim.new(0, 4) c2.Parent = fill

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
