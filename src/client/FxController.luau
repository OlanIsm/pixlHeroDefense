--!strict

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local FxController = {}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "ClientFX"
fxFolder.Parent = Workspace

-- Weak-keyed rest-pose cache per deployed Hero Model so arm swings NEVER drift even when turning!
type ArmPartCache = { Part: BasePart, BaseOffset: CFrame }
type HeroAnimCache = {
	RightParts: { ArmPartCache },
	LeftParts: { ArmPartCache },
	RightShoulder: Vector3,
	LeftShoulder: Vector3,
	AnimToken: number,
}
local heroCaches: { [Model]: HeroAnimCache } = setmetatable({}, { __mode = "k" }) :: any

local DEFAULT_RIGHT_SHOULDER = Vector3.new(1.48, 3.44, 0)
local DEFAULT_LEFT_SHOULDER  = Vector3.new(-1.48, 3.44, 0)

local function getOrCacheHeroArms(heroModel: Model): HeroAnimCache?
	local root = heroModel.PrimaryPart
	if not root then return nil end

	local cached = heroCaches[heroModel]
	if cached then
		return cached
	end

	local rParts: { ArmPartCache } = {}
	local lParts: { ArmPartCache } = {}
	local rootCF = root.CFrame

	-- Support BOTH our new R6 Master HeroModels (ArmGroup="Right"/"Left" attribute!) AND legacy RightArmGroup/LeftArmGroup folders!
	local rGroup = heroModel:FindFirstChild("RightArmGroup")
	if rGroup then
		for _, d in ipairs(rGroup:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(rParts, { Part = d, BaseOffset = rootCF:ToObjectSpace(d.CFrame) })
			end
		end
	end

	local lGroup = heroModel:FindFirstChild("LeftArmGroup")
	if lGroup then
		for _, d in ipairs(lGroup:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(lParts, { Part = d, BaseOffset = rootCF:ToObjectSpace(d.CFrame) })
			end
		end
	end

	if #rParts == 0 and #lParts == 0 then
		for _, d in ipairs(heroModel:GetDescendants()) do
			if d:IsA("BasePart") then
				local ag = d:GetAttribute("ArmGroup")
				if ag == "Right" then
					table.insert(rParts, { Part = d, BaseOffset = rootCF:ToObjectSpace(d.CFrame) })
				elseif ag == "Left" then
					table.insert(lParts, { Part = d, BaseOffset = rootCF:ToObjectSpace(d.CFrame) })
				end
			end
		end
	end

	if #rParts == 0 and #lParts == 0 then
		return nil
	end

	local rSh = heroModel:GetAttribute("RightShoulderLocal")
	local lSh = heroModel:GetAttribute("LeftShoulderLocal")
	local entry: HeroAnimCache = {
		RightParts = rParts,
		LeftParts = lParts,
		RightShoulder = if typeof(rSh) == "Vector3" then rSh else DEFAULT_RIGHT_SHOULDER,
		LeftShoulder = if typeof(lSh) == "Vector3" then lSh else DEFAULT_LEFT_SHOULDER,
		AnimToken = 0,
	}
	heroCaches[heroModel] = entry
	return entry
end

local function applyArmPose(root: BasePart, cache: HeroAnimCache, rPitchDeg: number, rYawDeg: number, lPitchDeg: number, lYawDeg: number)
	local rootCF = root.CFrame
	local parts: { BasePart } = {}
	local cfs: { CFrame } = {}

	local rPivot = rootCF * CFrame.new(cache.RightShoulder)
	local rRot = CFrame.Angles(math.rad(rPitchDeg), math.rad(rYawDeg), 0)
	local rInvLocal = CFrame.new(-cache.RightShoulder)
	for _, item in ipairs(cache.RightParts) do
		if item.Part.Parent then
			table.insert(parts, item.Part)
			table.insert(cfs, rPivot * rRot * rInvLocal * item.BaseOffset)
		end
	end

	local lPivot = rootCF * CFrame.new(cache.LeftShoulder)
	local lRot = CFrame.Angles(math.rad(lPitchDeg), math.rad(lYawDeg), 0)
	local lInvLocal = CFrame.new(-cache.LeftShoulder)
	for _, item in ipairs(cache.LeftParts) do
		if item.Part.Parent then
			table.insert(parts, item.Part)
			table.insert(cfs, lPivot * lRot * lInvLocal * item.BaseOffset)
		end
	end

	if #parts > 0 then
		Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function spawnSlashArcFx(rootCF: CFrame, _color: Color3?)
	-- Crisp pure-white physical blade slash arc sweeping right in front of the Knight/Tank!
	local arc = Instance.new("Part")
	arc.Name = "MeleeSlashArc"
	arc.Anchored = true
	arc.CanCollide = false
	arc.CanQuery = false
	arc.CanTouch = false
	arc.CastShadow = false
	arc.Material = Enum.Material.Neon
	arc.Color = Color3.fromRGB(255, 255, 255)
	arc.Transparency = 0.14
	arc.Size = Vector3.new(3.8, 0.16, 0.95)
	arc.CFrame = rootCF * CFrame.new(0.5, 2.5, -2.4) * CFrame.Angles(math.rad(14), math.rad(-32), math.rad(-26))
	arc.Parent = fxFolder

	TweenService:Create(arc, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = rootCF * CFrame.new(-0.4, 1.5, -3.3) * CFrame.Angles(math.rad(14), math.rad(34), math.rad(24)),
		Size = Vector3.new(5.2, 0.08, 1.35),
		Transparency = 1,
	}):Play()
	Debris:AddItem(arc, 0.20)
end

local function spawnCastRingFx(rootCF: CFrame, color: Color3)
	-- Expanding arcane spell ring right at the raised staff/wand tip!
	local ring = Instance.new("Part")
	ring.Name = "MagicCastRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.25
	ring.Size = Vector3.new(0.16, 1.2, 1.2)
	ring.CFrame = rootCF * CFrame.new(1.1, 3.6, -2.2) * CFrame.Angles(0, math.rad(90), 0)
	ring.Parent = fxFolder

	TweenService:Create(ring, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.12, 3.8, 3.8),
		Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.25)
end

local function spawnShootSparkFx(rootCF: CFrame, color: Color3)
	local spark = Instance.new("Part")
	spark.Name = "ShootSpark"
	spark.Shape = Enum.PartType.Ball
	spark.Anchored = true
	spark.CanCollide = false
	spark.CanQuery = false
	spark.CanTouch = false
	spark.CastShadow = false
	spark.Material = Enum.Material.Neon
	spark.Color = color
	spark.Transparency = 0.18
	spark.Size = Vector3.new(0.55, 0.55, 0.55)
	spark.CFrame = rootCF * CFrame.new(1.2, 2.35, -2.35)
	spark.Parent = fxFolder

	TweenService:Create(spark, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(1.5, 1.5, 1.5),
		Transparency = 1,
	}):Play()
	Debris:AddItem(spark, 0.15)
end

-- Plays smooth per-class Attack Animation on the deployed Hero Model!
-- "Swing" (Knights, Tanks, Swordsmen, Warlords, Hammer) | "Shoot" (Archers, Crossbowmen, Rangers) | "Cast" (Mages, Witches, Sages)
function FxController.PlayHeroAttackAnim(heroModel: Model?, animType: string?, color: Color3?)
	if not heroModel or not heroModel:IsA("Model") or not heroModel.Parent then return end
	local root = heroModel.PrimaryPart
	if not root then return end

	-- Skip off-screen / far-away animations for mobile performance!
	local cam = Workspace.CurrentCamera
	if cam and (cam.CFrame.Position - root.Position).Magnitude > 140 then
		return
	end

	local cache = getOrCacheHeroArms(heroModel)
	if not cache then return end

	local kind = animType or (heroModel:GetAttribute("AttackAnim") :: string?) or "Swing"
	local fxCol = color or Color3.fromRGB(255, 224, 92)

	cache.AnimToken += 1
	local myToken = cache.AnimToken

	task.spawn(function()
		local t0 = os.clock()
		local dur = if kind == "Shoot" then 0.22 else 0.28
		local spawnedVfx = false

		while heroModel.Parent and root.Parent and cache.AnimToken == myToken do
			local elapsed = os.clock() - t0
			local a = math.clamp(elapsed / dur, 0, 1)

			if kind == "Swing" then
				-- Wind-up back (+52°) -> heavy downward cleave (-95°) -> smooth recover (0°)
				local rPitch, rYaw, lPitch = 0, 0, 0
				if a < 0.22 then
					local k = a / 0.22
					rPitch = 52 * k
					rYaw = -12 * k
					lPitch = -14 * k
				elseif a < 0.48 then
					local k = (a - 0.22) / 0.26
					local ease = k * k
					rPitch = 52 - 147 * ease -- sweeps down to -95°!
					rYaw = -12 + 30 * ease
					lPitch = -14 + 28 * ease
					-- Melee slash VFX renders boldly directly ON the enemy (in PlayProjectile), not on the sword!
				else
					local k = (a - 0.48) / 0.52
					local ease = 1 - (1 - k) * (1 - k)
					rPitch = -95 * (1 - ease)
					rYaw = 18 * (1 - ease)
					lPitch = 14 * (1 - ease)
				end
				applyArmPose(root, cache, rPitch, rYaw, lPitch, 0)

			elseif kind == "Shoot" then
				-- Crisp bow/crossbow aim lift -> snap recoil kickback -> steady settle!
				local rPitch, lPitch = 0, 0
				if a < 0.25 then
					local k = a / 0.25
					rPitch = 36 * k -- lift bow/xbow into aim
					lPitch = 30 * k
					if not spawnedVfx and k >= 0.75 then
						spawnedVfx = true
						spawnShootSparkFx(root.CFrame, fxCol)
					end
				elseif a < 0.52 then
					local k = (a - 0.25) / 0.27
					rPitch = 36 + 22 * k -- crisp upward recoil kick!
					lPitch = 30 - 18 * k
				else
					local k = (a - 0.52) / 0.48
					rPitch = 58 * (1 - k)
					lPitch = 12 * (1 - k)
				end
				applyArmPose(root, cache, rPitch, 0, lPitch, 0)

			else -- "Cast" (Wizard / Witch / Archmage / Sage / Enchantress!)
				-- Raise staff & offhand flask/orb high -> thrust forward casting magic -> lower cleanly!
				local rPitch, lPitch = 0, 0
				if a < 0.30 then
					local k = a / 0.30
					rPitch = 56 * k
					lPitch = 42 * k
				elseif a < 0.56 then
					local k = (a - 0.30) / 0.26
					rPitch = 56 - 24 * k -- brisk forward thrust!
					lPitch = 42 + 16 * k
					if not spawnedVfx and k >= 0.40 then
						spawnedVfx = true
						spawnCastRingFx(root.CFrame, fxCol)
					end
				else
					local k = (a - 0.56) / 0.44
					local ease = 1 - (1 - k) * (1 - k)
					rPitch = 32 * (1 - ease)
					lPitch = 58 * (1 - ease)
				end
				applyArmPose(root, cache, rPitch, 0, lPitch, 0)
			end

			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end

		if heroModel.Parent and root.Parent and cache.AnimToken == myToken then
			applyArmPose(root, cache, 0, 0, 0, 0)
		end
	end)
end

-- Translucent white range ring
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

function FxController.PlayProjectile(fromPos: Vector3, toPos: Vector3, color: Color3, splashRadius: number, animType: string?)
	local cam = Workspace.CurrentCamera
	if cam and (cam.CFrame.Position - fromPos).Magnitude > 160 then
		return -- Distance-cull far plot projectiles on mobile!
	end

	local kind = animType or "Cast"
	local dirCF = if (toPos - fromPos).Magnitude > 0.1 then CFrame.lookAt(fromPos, toPos) else CFrame.new(fromPos)

	-- Close-range Melee (Knight & Tank): Thick, bold anime-style pure-WHITE blade slash directly ON the enemy!
	if kind == "Swing" then
		local hitCF = CFrame.new(toPos) * (dirCF - dirCF.Position)
		local rollSign = if math.random() < 0.5 then 1 else -1

		-- 1) THICK Outer Glowing White-Silver Diagonal Blade Tear directly across the enemy!
		local mainAura = Instance.new("Part")
		mainAura.Name = "MeleeSlashAura"
		mainAura.Anchored = true
		mainAura.CanCollide = false
		mainAura.CanQuery = false
		mainAura.CanTouch = false
		mainAura.CastShadow = false
		mainAura.Material = Enum.Material.Neon
		mainAura.Color = Color3.fromRGB(224, 240, 255)
		mainAura.Transparency = 0.22
		mainAura.Size = Vector3.new(2.4, 0.88, 0.62)
		mainAura.CFrame = hitCF * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, 0, math.rad(36 * rollSign))
		mainAura.Parent = fxFolder

		TweenService:Create(mainAura, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = Vector3.new(9.4, 0.32, 0.34),
			CFrame = hitCF * CFrame.new(0, -0.15, -0.4) * CFrame.Angles(0, 0, math.rad(36 * rollSign)),
			Transparency = 1,
		}):Play()
		Debris:AddItem(mainAura, 0.26)

		-- 2) Ultra-bright Solid White Razor Core inside the slash!
		local mainCore = Instance.new("Part")
		mainCore.Name = "MeleeSlashCore"
		mainCore.Anchored = true
		mainCore.CanCollide = false
		mainCore.CanQuery = false
		mainCore.CanTouch = false
		mainCore.CastShadow = false
		mainCore.Material = Enum.Material.Neon
		mainCore.Color = Color3.fromRGB(255, 255, 255)
		mainCore.Transparency = 0.02
		mainCore.Size = Vector3.new(2.2, 0.46, 0.36)
		mainCore.CFrame = hitCF * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, 0, math.rad(36 * rollSign))
		mainCore.Parent = fxFolder

		TweenService:Create(mainCore, TweenInfo.new(0.19, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = Vector3.new(8.8, 0.14, 0.18),
			CFrame = hitCF * CFrame.new(0, -0.15, -0.4) * CFrame.Angles(0, 0, math.rad(36 * rollSign)),
			Transparency = 1,
		}):Play()
		Debris:AddItem(mainCore, 0.24)

		-- 3) Staggered Cross-Slash Counter-Cut (creates a bold anime X-slash impact on the enemy!)
		task.delay(0.035, function()
			if not fxFolder.Parent then return end
			local cross = Instance.new("Part")
			cross.Name = "MeleeCrossSlash"
			cross.Anchored = true
			cross.CanCollide = false
			cross.CanQuery = false
			cross.CanTouch = false
			cross.CastShadow = false
			cross.Material = Enum.Material.Neon
			cross.Color = Color3.fromRGB(255, 255, 255)
			cross.Transparency = 0.06
			cross.Size = Vector3.new(1.8, 0.56, 0.44)
			cross.CFrame = hitCF * CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.rad(-32 * rollSign))
			cross.Parent = fxFolder

			TweenService:Create(cross, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = Vector3.new(7.4, 0.18, 0.22),
				Transparency = 1,
			}):Play()
			Debris:AddItem(cross, 0.22)
		end)

		-- 4) Bold Sweeping White Cleave Crescent tearing across the enemy impact zone!
		local cleave = Instance.new("Part")
		cleave.Name = "MeleeWhiteCleave"
		cleave.Anchored = true
		cleave.CanCollide = false
		cleave.CanQuery = false
		cleave.CanTouch = false
		cleave.CastShadow = false
		cleave.Material = Enum.Material.Neon
		cleave.Color = Color3.fromRGB(246, 250, 255)
		cleave.Transparency = 0.14
		cleave.Size = Vector3.new(4.4, 0.44, 1.45)
		cleave.CFrame = hitCF * CFrame.new(0, 0.1, 1.1) * CFrame.Angles(0, math.rad(-22 * rollSign), math.rad(-14 * rollSign))
		cleave.Parent = fxFolder

		TweenService:Create(cleave, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = hitCF * CFrame.new(0, 0.1, -1.6) * CFrame.Angles(0, math.rad(22 * rollSign), math.rad(12 * rollSign)),
			Size = Vector3.new(9.6, 0.14, 0.52),
			Transparency = 1,
		}):Play()
		Debris:AddItem(cleave, 0.26)

		-- 5) Crisp White Hit Flash Burst + 5 Flying Blade Sparks right on the enemy!
		local flash = Instance.new("Part")
		flash.Name = "MeleeHitFlash"
		flash.Shape = Enum.PartType.Ball
		flash.Anchored = true
		flash.CanCollide = false
		flash.CanQuery = false
		flash.CanTouch = false
		flash.CastShadow = false
		flash.Material = Enum.Material.Neon
		flash.Color = Color3.fromRGB(255, 255, 255)
		flash.Transparency = 0.15
		flash.Size = Vector3.new(1.1, 1.1, 1.1)
		flash.CFrame = CFrame.new(toPos)
		flash.Parent = fxFolder

		TweenService:Create(flash, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = Vector3.new(4.2, 4.2, 4.2),
			Transparency = 1,
		}):Play()
		Debris:AddItem(flash, 0.18)

		for i = 1, 5 do
			local ang = ((i - 1) / 5) * math.pi * 2 + math.random() * 0.6
			local spDir = Vector3.new(math.cos(ang), 0.25 + math.random() * 0.55, math.sin(ang)).Unit
			local sp = Instance.new("Part")
			sp.Name = "SlashSpark"
			sp.Anchored = true
			sp.CanCollide = false
			sp.CanQuery = false
			sp.CanTouch = false
			sp.CastShadow = false
			sp.Material = Enum.Material.Neon
			sp.Color = Color3.fromRGB(255, 255, 255)
			sp.Transparency = 0.05
			sp.Size = Vector3.new(0.22, 0.22, 1.35)
			sp.CFrame = CFrame.lookAt(toPos, toPos + spDir)
			sp.Parent = fxFolder

			local endPos = toPos + spDir * (3.2 + math.random() * 2.2)
			TweenService:Create(sp, TweenInfo.new(0.18 + math.random() * 0.06, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				CFrame = CFrame.lookAt(endPos, endPos + spDir),
				Size = Vector3.new(0.08, 0.08, 0.35),
				Transparency = 1,
			}):Play()
			Debris:AddItem(sp, 0.28)
		end
		return
	end

	local proj = Instance.new("Part")
	proj.Name = "Projectile"
	proj.Anchored = true
	proj.CanCollide = false
	proj.CanQuery = false
	proj.CanTouch = false
	proj.CastShadow = false
	proj.Material = Enum.Material.Neon
	proj.Color = color

	if kind == "Shoot" then
		-- Sleek glowing Arrow / Bolt!
		proj.Size = Vector3.new(0.22, 0.22, 2.3)
		proj.CFrame = dirCF
	else
		-- Radiant glowing Magic Orb (Wizard / Witch)!
		proj.Shape = Enum.PartType.Ball
		proj.Size = Vector3.new(1.1, 1.1, 1.1)
		proj.CFrame = CFrame.new(fromPos)
	end
	proj.Parent = fxFolder

	local speed = if kind == "Shoot" then 125 else 95
	local travelTime = math.clamp((toPos - fromPos).Magnitude / speed, 0.06, 0.26)
	local endCF = if (toPos - fromPos).Magnitude > 0.1 then CFrame.lookAt(toPos, toPos + (toPos - fromPos).Unit) else CFrame.new(toPos)
	local tw = TweenService:Create(proj, TweenInfo.new(travelTime, Enum.EasingStyle.Linear), { CFrame = endCF })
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
			ring.CanTouch = false
			ring.CastShadow = false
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
	anchor.CanTouch = false
	anchor.CastShadow = false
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

-- Heroic Victory Weapon-Raise Pose used at the end of Mythic/Secret/Divine Roll Cinematics!
-- Smoothly raises the hero's right arm + sword/weapon high into the sky, holds heroically, then lowers cleanly!
function FxController.PlayHeroVictoryRaise(heroModel: Model?, holdSec: number?, accentColor: Color3?)
	if not heroModel or not heroModel:IsA("Model") or not heroModel.Parent then return end
	local root = heroModel.PrimaryPart
	if not root then return end

	local cache = getOrCacheHeroArms(heroModel)
	if not cache then return end

	local fxCol = accentColor or Color3.fromRGB(255, 234, 128)
	cache.AnimToken += 1
	local myToken = cache.AnimToken
	local hold = holdSec or 2.4

	-- Bow Archers hold their Recurve Bow in LeftArm (more welded parts on Left than Right);
	-- Swords, Hammers, Crossbows, Staves & Wands are all in RightArm!
	local kind = (heroModel:GetAttribute("AttackAnim") :: string?) or "Swing"
	local leftMain = (kind == "Shoot") and (#cache.LeftParts > #cache.RightParts)

	local targetRPitch = if leftMain then 36 else 138
	local targetRYaw   = if leftMain then 10 else -12
	local targetLPitch = if leftMain then 132 else 24
	local targetLYaw   = if leftMain then 12 else 8

	task.spawn(function()
		-- Brief beat for pedestal pop-in to finish landing
		task.wait(0.28)
		if not heroModel.Parent or not root.Parent or cache.AnimToken ~= myToken then return end

		-- Stage 1: Dramatic Weapon Raise (0° -> high salute with Back overshoot!)
		local raiseDur = 0.56
		local t0 = os.clock()
		local gleamFired = false
		while heroModel.Parent and root.Parent and cache.AnimToken == myToken do
			local a = math.clamp((os.clock() - t0) / raiseDur, 0, 1)
			local inv = 1 - a
			-- Crisp ease-out with subtle heroic overshoot at peak
			local overshoot = 1 - inv * inv * inv + math.sin(a * math.pi) * 0.08
			applyArmPose(
				root,
				cache,
				targetRPitch * overshoot,
				targetRYaw * overshoot,
				targetLPitch * overshoot,
				targetLYaw * overshoot
			)

			if not gleamFired and a >= 0.72 then
				gleamFired = true
				-- Heroic gleam starburst at the raised weapon tip (right or left hand)!
				local gleamAnchor = Instance.new("Part")
				gleamAnchor.Size = Vector3.new(0.2, 0.2, 0.2)
				gleamAnchor.CFrame = root.CFrame * CFrame.new(if leftMain then -1.5 else 1.5, 5.2, -0.6)
				gleamAnchor.Transparency = 1
				gleamAnchor.Anchored = true
				gleamAnchor.CanCollide = false
				gleamAnchor.CanQuery = false
				gleamAnchor.Parent = Workspace

				local em = Instance.new("ParticleEmitter")
				em.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), fxCol)
				em.LightEmission = 1
				em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.05), NumberSequenceKeypoint.new(1, 0) })
				em.Lifetime = NumberRange.new(0.35, 0.75)
				em.Speed = NumberRange.new(6, 16)
				em.SpreadAngle = Vector2.new(180, 180)
				em.Drag = 4
				em.Rate = 0
				em.Parent = gleamAnchor
				em:Emit(28)
				Debris:AddItem(gleamAnchor, 1.2)
			end

			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end

		-- Stage 2: Proud Victory Hold with subtle breathing sway!
		local tHold = os.clock()
		while heroModel.Parent and root.Parent and cache.AnimToken == myToken do
			local el = os.clock() - tHold
			if el >= hold then break end
			local sway = math.sin(el * 3.2) * 3.5
			applyArmPose(
				root,
				cache,
				targetRPitch + (if leftMain then sway * 0.4 else sway),
				targetRYaw,
				targetLPitch + (if leftMain then sway else sway * 0.4),
				targetLYaw
			)
			RunService.RenderStepped:Wait()
		end

		-- Stage 3: Smooth lower back to rest stance!
		local lowerDur = 0.42
		local tLow = os.clock()
		while heroModel.Parent and root.Parent and cache.AnimToken == myToken do
			local a = math.clamp((os.clock() - tLow) / lowerDur, 0, 1)
			local e = 1 - (1 - a) * (1 - a)
			local k = 1 - e
			applyArmPose(root, cache, targetRPitch * k, targetRYaw * k, targetLPitch * k, targetLYaw * k)
			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end

		if heroModel.Parent and root.Parent and cache.AnimToken == myToken then
			applyArmPose(root, cache, 0, 0, 0, 0)
		end
	end)
end

-- Juicy Enemy Hit Feedback (Client-side 60 FPS, zero server lag!):
--  1. Brief bright-red Highlight flash on the struck enemy model
--  2. Crisp damped shake on the enemy's overhead HP bar
--  3. White trailing ghost damage bar (holds briefly so deleted HP pops white, then smoothly catches up!)
local enemyHitTokens: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any

function FxController.PlayEnemyHitJuice(enemyModel: Instance?, newHpRatio: number?)
	if not enemyModel or not enemyModel:IsA("Model") or not enemyModel.Parent then return end

	local token = (enemyHitTokens[enemyModel] or 0) + 1
	enemyHitTokens[enemyModel] = token

	-- 1. Brief Red Flash on the entire Enemy Model via Highlight (never mutates stud colors!)
	local hl = enemyModel:FindFirstChild("HitRedFlash") :: Highlight?
	if not hl or not hl:IsA("Highlight") then
		hl = Instance.new("Highlight")
		hl.Name = "HitRedFlash"
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Parent = enemyModel
	end
	if hl then
		hl.FillColor = Color3.fromRGB(255, 36, 36)
		hl.FillTransparency = 0.22
		hl.OutlineColor = Color3.fromRGB(255, 118, 118)
		hl.OutlineTransparency = 0.12
		TweenService:Create(hl, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FillTransparency = 1,
			OutlineTransparency = 1,
		}):Play()
	end

	-- 2. Overhead HP Bar Micro-Shake + White Trailing Damage Catch-Up Bar!
	local hpGui = enemyModel:FindFirstChild("EnemyHpGui", true)
	local barBg = if hpGui then hpGui:FindFirstChild("HpBarBg") else nil
	if barBg and barBg:IsA("Frame") then
		local ratio = math.clamp(newHpRatio or 0, 0, 1)
		local hpFill = barBg:FindFirstChild("HpFill")
		if hpFill and hpFill:IsA("Frame") then
			hpFill.Size = UDim2.fromScale(ratio, 1)
		end

		local whiteTrail = barBg:FindFirstChild("WhiteTrailFill")
		if whiteTrail and whiteTrail:IsA("Frame") then
			-- Hold the white ghost chunk briefly (0.14s) so the hit feels super juicy, then slide down to current HP!
			task.delay(0.14, function()
				if enemyHitTokens[enemyModel] == token and whiteTrail.Parent then
					TweenService:Create(whiteTrail, TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
						Size = UDim2.fromScale(ratio, 1),
					}):Play()
				end
			end)
		end

		-- Store original bar rest position once, then run snappy 0.16s damped jolt!
		local restYOff = barBg:GetAttribute("RestYOff")
		if type(restYOff) ~= "number" then
			restYOff = barBg.Position.Y.Offset
			barBg:SetAttribute("RestYOff", restYOff)
		end
		local baseY = restYOff :: number

		task.spawn(function()
			local t0 = os.clock()
			local dur = 0.16
			while barBg.Parent and enemyHitTokens[enemyModel] == token do
				local el = os.clock() - t0
				if el >= dur then break end
				local decay = 1 - (el / dur)
				local dx = math.round(math.sin(el * 115) * 4.5 * decay)
				local dy = math.round(math.cos(el * 145) * 2.5 * decay)
				barBg.Position = UDim2.new(0, 2 + dx, 1, baseY + dy)
				RunService.RenderStepped:Wait()
			end
			if barBg.Parent and enemyHitTokens[enemyModel] == token then
				barBg.Position = UDim2.new(0, 2, 1, baseY)
			end
		end)
	end
end

return FxController
