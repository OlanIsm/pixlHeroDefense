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
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	return p
end

function TowerVisuals.CreateTowerModel(unitId: string, basePos: Vector3, level: number, padId: number): Model
	local def = Units.ById[unitId]
	local model = HeroModels.BuildCharacter(unitId, basePos)
	model.Name = string.format("Tower_%d_%s", padId, unitId)
	model:SetAttribute("PadId", padId)
	model:SetAttribute("UnitId", unitId)
	model:SetAttribute("Level", level)

	local root = model.PrimaryPart :: BasePart

	-- Crisp overhead level & name badge
	local bb = Instance.new("BillboardGui")
	bb.Name = "TowerTag"
	bb.Size = UDim2.fromOffset(132, 36)
	bb.StudsOffset = Vector3.new(0, 7.6, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 140
	bb.Adornee = root
	bb.Parent = root

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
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

	local eyeOffsetZ = -def.Size.Z / 2 - 0.08
	local eyeY = def.Size.Y * 0.22
	for _, xSign in ipairs({ -1, 1 }) do
		local eye = studPart(Vector3.new(0.45, 0.45, 0.15), Color3.fromRGB(24, 24, 30))
		eye.Name = "Eye"
		eye.CFrame = body.CFrame * CFrame.new(xSign * def.Size.X * 0.22, eyeY, eyeOffsetZ)
		eye.Parent = model
	end

	local topCap = studPart(Vector3.new(def.Size.X * 0.72, 0.55, def.Size.Z * 0.72), def.AccentColor)
	topCap.Name = "Cap"
	topCap.CFrame = body.CFrame * CFrame.new(0, def.Size.Y / 2 + 0.25, 0)
	topCap.Parent = model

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
