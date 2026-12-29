--!strict

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local FxController = {}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "ClientFX"
fxFolder.Parent = Workspace

-- Translucent white range ring (matches the reference image!)
local rangeDisc = Instance.new("Part")
rangeDisc.Name = "RangeIndicator"
rangeDisc.Shape = Enum.PartType.Cylinder
rangeDisc.Anchored = true
rangeDisc.CanCollide = false
rangeDisc.CanQuery = false
rangeDisc.Material = Enum.Material.Neon
rangeDisc.Color = Color3.fromRGB(255, 255, 255)
rangeDisc.Transparency = 0.82
rangeDisc.Size = Vector3.new(0.2, 20, 20)
rangeDisc.Parent = nil

local rangeOutline = Instance.new("SelectionBox")
rangeOutline.Adornee = nil
rangeOutline.Color3 = Color3.fromRGB(255, 255, 255)
rangeOutline.LineThickness = 0.08
rangeOutline.Parent = fxFolder

function FxController.ShowRange(centerPos: Vector3, radius: number)
	rangeDisc.Size = Vector3.new(0.18, radius * 2, radius * 2)
	rangeDisc.CFrame = CFrame.new(centerPos + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.rad(90))
	rangeDisc.Parent = fxFolder
end

function FxController.HideRange()
	rangeDisc.Parent = nil
end

function FxController.HighlightPad(padModel: Model?)
	if padModel and padModel.PrimaryPart then
		rangeOutline.Adornee = padModel.PrimaryPart
		rangeOutline.Color3 = Color3.fromRGB(115, 255, 145)
	else
		rangeOutline.Adornee = nil
	end
end

function FxController.PlayProjectile(fromPos: Vector3, toPos: Vector3, color: Color3, splashRadius: number)
	local proj = Instance.new("Part")
	proj.Name = "Projectile"
	proj.Shape = Enum.PartType.Ball
	proj.Anchored = true
	proj.CanCollide = false
	proj.CanQuery = false
	proj.Material = Enum.Material.Neon
	proj.Color = color
	proj.Size = Vector3.new(1.1, 1.1, 1.1)
	proj.Position = fromPos
	proj.Parent = fxFolder

	local travelTime = math.clamp((toPos - fromPos).Magnitude / 95, 0.08, 0.28)
	local tw = TweenService:Create(proj, TweenInfo.new(travelTime, Enum.EasingStyle.Linear), { Position = toPos })
	tw:Play()
	tw.Completed:Connect(function()
		proj:Destroy()
		if splashRadius and splashRadius > 0 then
			local ring = Instance.new("Part")
			ring.Name = "SplashRing"
			ring.Shape = Enum.PartType.Cylinder
			ring.Anchored = true
			ring.CanCollide = false
			ring.CanQuery = false
			ring.Material = Enum.Material.Neon
			ring.Color = color
			ring.Transparency = 0.45
			ring.Size = Vector3.new(0.25, 2, 2)
			ring.CFrame = CFrame.new(toPos) * CFrame.Angles(0, 0, math.rad(90))
			ring.Parent = fxFolder

			local expand = TweenService:Create(
				ring,
				TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					Size = Vector3.new(0.25, splashRadius * 1.7, splashRadius * 1.7),
					Transparency = 1,
				}
			)
			expand:Play()
			Debris:AddItem(ring, 0.28)
		end
	end)
end

function FxController.SpawnDamagePopup(worldPos: Vector3, dmg: number)
	local anchor = Instance.new("Part")
	anchor.Name = "DmgAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Position = worldPos + Vector3.new((math.random() - 0.5) * 1.5, 0, (math.random() - 0.5) * 1.5)
	anchor.Parent = fxFolder

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(72, 28)
	bb.AlwaysOnTop = true
	bb.Adornee = anchor
	bb.Parent = anchor

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.FontFace = Font.new("rbxasset://fonts/families/ComicNeueAngular.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	lbl.Text = "-" .. tostring(dmg)
	lbl.TextColor3 = Color3.fromRGB(255, 232, 92)
	lbl.TextStrokeColor3 = Color3.fromRGB(30, 20, 12)
	lbl.TextStrokeTransparency = 0
	lbl.TextScaled = true
	lbl.Parent = bb

	local tw = TweenService:Create(
		anchor,
		TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Position = anchor.Position + Vector3.new(0, 3.2, 0) }
	)
	tw:Play()
	TweenService:Create(lbl, TweenInfo.new(0.55), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(anchor, 0.6)
end

return FxController
