--!strict

-- Dramatic Movie-Grade Roll Cinematics for FIRST-TIME (NEW) Mythic, Secret, and Divine Pulls!
--  * MYTHIC : Colossal Sky-Shattering Crimson-Gold Light Beam slamming from the heavens onto the plot!
--  * SECRET : Abyssal Midnight Eclipse + Plot-Wide Swirling Shadow Smoke Vortex parting on reveal!
--  * DIVINE : Towering Classic-Stud Gates of Heaven physically swinging wide open as the hero steps out!

local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))
local FxController = require(script.Parent:WaitForChild("FxController"))

local RollCinematicController = {}

local localPlayer = Players.LocalPlayer
local isPlayingCinematic = false

local STUD_SURFACE = Enum.SurfaceType.Studs

local function formatShortChance(oneIn: number): string
	if oneIn >= 1000000000 then
		local v = oneIn / 1000000000
		return "1/" .. (if v == math.floor(v) then string.format("%dB", v) else string.format("%.1fB", v))
	elseif oneIn >= 1000000 then
		local v = oneIn / 1000000
		return "1/" .. (if v == math.floor(v) then string.format("%dM", v) else string.format("%.1fM", v))
	elseif oneIn >= 1000 then
		local v = oneIn / 1000
		return "1/" .. (if v == math.floor(v) then string.format("%dK", v) else string.format("%.1fK", v))
	end
	return "1/" .. tostring(math.max(1, math.floor(oneIn)))
end

local function easeOutCubic(a: number): number
	local inv = 1 - a
	return 1 - inv * inv * inv
end

local function easeInOutCubic(a: number): number
	if a < 0.5 then
		return 4 * a * a * a
	end
	local f = -2 * a + 2
	return 1 - (f * f * f) * 0.5
end

local function makePart(props: {
	Name: string?,
	Size: Vector3,
	CFrame: CFrame,
	Color: Color3,
	Material: Enum.Material?,
	Transparency: number?,
	Shape: Enum.PartType?,
	Studs: boolean?,
	Parent: Instance,
}): Part
	local p = Instance.new("Part")
	p.Name = props.Name or "FxPart"
	p.Size = props.Size
	p.CFrame = props.CFrame
	p.Color = props.Color
	p.Material = props.Material or Enum.Material.Neon
	p.Transparency = props.Transparency or 0
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	if props.Shape then
		p.Shape = props.Shape
	end
	if props.Studs then
		p.TopSurface = STUD_SURFACE
		p.BottomSurface = STUD_SURFACE
		p.FrontSurface = STUD_SURFACE
		p.BackSurface = STUD_SURFACE
		p.LeftSurface = STUD_SURFACE
		p.RightSurface = STUD_SURFACE
	else
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
	end
	p.Parent = props.Parent
	return p
end

local function makeRing(parent: Instance, centerCF: CFrame, radius: number, thickness: number, color: Color3, segments: number?): Model
	local segs = segments or 24
	local m = Instance.new("Model")
	m.Name = "EnergyRing"
	local segLen = (2 * math.pi * radius) / segs + thickness * 0.45
	local pivot = makePart({
		Name = "Pivot",
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = centerCF,
		Color = color,
		Transparency = 1,
		Parent = m,
	})
	m.PrimaryPart = pivot
	for i = 0, segs - 1 do
		local ang = (i / segs) * math.pi * 2
		local offset = CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -radius)
		makePart({
			Name = "Seg",
			Size = Vector3.new(segLen, thickness, thickness),
			CFrame = centerCF * offset,
			Color = color,
			Material = Enum.Material.Neon,
			Parent = m,
		})
	end
	m.Parent = parent
	return m
end

local function expandShockwaveRing(parent: Instance, centerCF: CFrame, startR: number, endR: number, color: Color3, duration: number, thickness: number?)
	local ring = makeRing(parent, centerCF, 1, thickness or 0.9, color, 26)
	local baseParts: { { Part: Part, Ang: number } } = {}
	for i, ch in ipairs(ring:GetChildren()) do
		if ch:IsA("Part") and ch.Name == "Seg" then
			table.insert(baseParts, { Part = ch, Ang = ((i - 1) / 26) * math.pi * 2 })
		end
	end
	task.spawn(function()
		local t0 = os.clock()
		while ring.Parent do
			local a = math.clamp((os.clock() - t0) / duration, 0, 1)
			local e = easeOutCubic(a)
			local r = startR + (endR - startR) * e
			local segLen = (2 * math.pi * r) / 26 + 0.6
			local th = (thickness or 0.9) * (1 - a * 0.65)
			for _, bp in ipairs(baseParts) do
				bp.Part.Size = Vector3.new(segLen, math.max(0.12, th), math.max(0.12, th))
				bp.Part.CFrame = centerCF * CFrame.Angles(0, bp.Ang, 0) * CFrame.new(0, 0, -r)
				bp.Part.Transparency = math.clamp(a ^ 1.35, 0, 1)
			end
			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end
		if ring.Parent then ring:Destroy() end
	end)
end

-- ============================================================
-- WIDE AERIAL CAMERA HELPER (Shows nearly the whole map + upper sky vortex -> looking at the player's plot!)
-- ============================================================
local function computeWideMapCamera(anchorCF: CFrame): (CFrame, CFrame)
	local plotPos = anchorCF.Position
	-- Direction from plot toward island center (0, 42, 0), so the camera sits high over the island looking toward the plot!
	local toCenter = Vector3.new(-plotPos.X, 0, -plotPos.Z)
	if toCenter.Magnitude < 5 then
		toCenter = anchorCF.LookVector
	else
		toCenter = toCenter.Unit
	end
	local side = toCenter:Cross(Vector3.yAxis).Unit

	-- Wide cinematic angle showing the map, sky vortex above the plot, AND the plot pedestal below!
	local startPos = plotPos + toCenter * 182 + side * 52 + Vector3.new(0, 92, 0)
	local endPos = plotPos + toCenter * 142 + side * 26 + Vector3.new(0, 66, 0)
	local lookTarget = plotPos + Vector3.new(0, 34, 0)

	return CFrame.lookAt(startPos, lookTarget), CFrame.lookAt(endPos, lookTarget)
end

-- Top-down 3/4 dramatic angle right in front of the hero on the pedestal!
local function computeTopDown34Camera(anchorCF: CFrame, angleOffsetDeg: number?, dist: number?, height: number?): CFrame
	local yaw = math.rad(angleOffsetDeg or 24)
	local d = dist or 10.6
	local h = height or 7.2
	local heroMid = anchorCF.Position + Vector3.new(0, 2.8, 0)
	-- Remember: in Roblox CFrame local space, -Z is LookVector (FRONT of the hero!)
	local rotated = anchorCF * CFrame.Angles(0, yaw, 0)
	local camPos = (rotated * CFrame.new(0, h, -d)).Position
	return CFrame.lookAt(camPos, heroMid)
end

-- Crisp Head-to-Body Hero Close-Up framing FULL character (helmet/crown + raised sword + full body!) inside widescreen bars!
local function computeHeadToBodyCloseUp(anchorCF: CFrame, angleOffsetDeg: number?, dist: number?, height: number?): CFrame
	local yaw = math.rad(angleOffsetDeg or 0)
	local d = dist or 12.6
	local h = height or 4.1
	local heroCenter = anchorCF.Position + Vector3.new(0, 3.55, 0)
	local rotated = anchorCF * CFrame.Angles(0, yaw, 0)
	local camPos = (rotated * CFrame.new(0, h, -d)).Position
	return CFrame.lookAt(camPos, heroCenter)
end

-- ============================================================
-- 3D SPECTACLE BUILDERS (Shared by Full Cinematic AND World-Only FX for spectators!)
-- ============================================================

-- 1) MYTHIC: Colossal Thor Bifrost Sky Light Beam physically shooting down from a sky vortex onto the plot!
local function spawnMythicSkyBeamFx(fxFolder: Folder, anchorCF: CFrame, onImpact: (() -> ())?)
	local groundPos = anchorCF.Position
	local skyPortalY = groundPos.Y + 118
	local skyTopY = groundPos.Y + 280

	-- Massive Crimson-Gold Sky Vortex visibly spinning right in the upper frame!
	local skySealCF = CFrame.new(groundPos.X, skyPortalY, groundPos.Z)
	local outerSkyRing = makeRing(fxFolder, skySealCF, 38, 2.8, Color3.fromRGB(255, 58, 96), 32)
	local innerSkyRing = makeRing(fxFolder, skySealCF * CFrame.new(0, -4, 0), 23, 2.0, Color3.fromRGB(255, 214, 78), 26)
	local skyCoreDisc = makePart({
		Name = "SkyPortalCore",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(2.2, 42, 42),
		CFrame = skySealCF * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(255, 118, 98),
		Material = Enum.Material.Neon,
		Transparency = 0.25,
		Parent = fxFolder,
	})

	-- Blazing Sky Charge Orb
	local skyOrb = makePart({
		Name = "SkyChargeOrb",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(8, 8, 8),
		CFrame = skySealCF,
		Color = Color3.fromRGB(255, 250, 224),
		Material = Enum.Material.Neon,
		Parent = fxFolder,
	})
	TweenService:Create(skyOrb, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(28, 28, 28),
	}):Play()

	-- Ground Target Magic Rune Ring spinning on the plot below!
	local groundSeal = makeRing(fxFolder, CFrame.new(groundPos + Vector3.new(0, 0.55, 0)), 18, 1.0, Color3.fromRGB(255, 68, 104), 28)

	-- Continuous spin for sky & ground seals
	task.spawn(function()
		local t0 = os.clock()
		while fxFolder.Parent do
			local el = os.clock() - t0
			if outerSkyRing.Parent then
				outerSkyRing:PivotTo(skySealCF * CFrame.Angles(0, el * 2.8, 0))
			end
			if innerSkyRing.Parent then
				innerSkyRing:PivotTo(skySealCF * CFrame.new(0, -4, 0) * CFrame.Angles(0, -el * 4.4, 0))
			end
			if groundSeal.Parent then
				groundSeal:PivotTo(CFrame.new(groundPos + Vector3.new(0, 0.55, 0)) * CFrame.Angles(0, el * 3.6, 0))
			end
			RunService.RenderStepped:Wait()
		end
	end)

	-- At 0.55s: UNMISTAKABLE THOR BIFROST SKY BEAM PHYSICALLY DESCENDS FROM THE SKY VORTEX TO THE PLOT!
	task.delay(0.55, function()
		if not fxFolder.Parent then return end

		local beamStartBottomY = skyPortalY
		local coreBeam = makePart({
			Name = "MythicCoreBeam",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(10, 11, 11),
			CFrame = CFrame.new(groundPos.X, skyPortalY, groundPos.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(255, 252, 240),
			Material = Enum.Material.Neon,
			Transparency = 0,
			Parent = fxFolder,
		})
		local outerBeam = makePart({
			Name = "MythicOuterBeam",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(10, 23, 23),
			CFrame = CFrame.new(groundPos.X, skyPortalY, groundPos.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(255, 52, 92),
			Material = Enum.Material.Neon,
			Transparency = 0.20,
			Parent = fxFolder,
		})
		local auraBeam = makePart({
			Name = "MythicAuraBeam",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(10, 36, 36),
			CFrame = CFrame.new(groundPos.X, skyPortalY, groundPos.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(255, 198, 56),
			Material = Enum.Material.Neon,
			Transparency = 0.48,
			Parent = fxFolder,
		})
		-- Blazing Meteor Energy Head leading the descending beam tip straight down to the plot!
		local meteorTip = makePart({
			Name = "BifrostMeteorTip",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(26, 26, 26),
			CFrame = CFrame.new(groundPos.X, skyPortalY, groundPos.Z),
			Color = Color3.fromRGB(255, 236, 178),
			Material = Enum.Material.Neon,
			Parent = fxFolder,
		})

		-- 4 Spiraling Bifrost Energy Rings chasing down the beam!
		local pulseRings: { Model } = {}
		for i = 1, 4 do
			local pr = makeRing(fxFolder, CFrame.new(groundPos.X, skyPortalY, groundPos.Z), 20 + (i % 2) * 5, 1.8, if i % 2 == 0 then Color3.fromRGB(255, 224, 92) else Color3.fromRGB(255, 72, 108), 22)
			table.insert(pulseRings, pr)
		end

		-- Smooth 0.78s visible descent from Sky Portal -> Ground Plot (like Thor's Bifrost!)
		local descDur = 0.78
		local t0 = os.clock()
		while fxFolder.Parent do
			local a = math.clamp((os.clock() - t0) / descDur, 0, 1)
			-- Clear visible progression (smooth acceleration without instant teleport!)
			local e = a * (0.45 + 0.55 * a)
			local curBottomY = beamStartBottomY + (groundPos.Y - beamStartBottomY) * e
			local len = math.max(8, skyTopY - curBottomY)
			local midY = curBottomY + len * 0.5
			local cf = CFrame.new(groundPos.X, midY, groundPos.Z) * CFrame.Angles(0, 0, math.rad(90))

			coreBeam.Size = Vector3.new(len, 11, 11)
			coreBeam.CFrame = cf
			outerBeam.Size = Vector3.new(len, 23, 23)
			outerBeam.CFrame = cf
			auraBeam.Size = Vector3.new(len, 36, 36)
			auraBeam.CFrame = cf

			meteorTip.CFrame = CFrame.new(groundPos.X, curBottomY + 2, groundPos.Z)

			for idx, pr in ipairs(pulseRings) do
				if pr.Parent then
					local ringY = curBottomY + (idx - 1) * 22
					pr:PivotTo(CFrame.new(groundPos.X, math.min(skyPortalY, ringY), groundPos.Z) * CFrame.Angles(0, a * 10 + idx, 0))
				end
			end

			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end

		if not fxFolder.Parent then return end
		if meteorTip.Parent then meteorTip:Destroy() end

		-- MASSIVE BIFROST IMPACT ON THE PLOT!
		if onImpact then onImpact() end

		-- Expanding Crimson-Gold Energy Dome!
		local dome = makePart({
			Name = "ImpactDome",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(10, 10, 10),
			CFrame = CFrame.new(groundPos),
			Color = Color3.fromRGB(255, 72, 112),
			Material = Enum.Material.Neon,
			Transparency = 0.22,
			Parent = fxFolder,
		})
		TweenService:Create(dome, TweenInfo.new(0.95, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = Vector3.new(126, 126, 126),
			Transparency = 1,
		}):Play()

		-- Triple expanding ground shockwave rings!
		expandShockwaveRing(fxFolder, CFrame.new(groundPos + Vector3.new(0, 1.4, 0)), 6, 95, Color3.fromRGB(255, 240, 180), 1.0, 2.6)
		task.delay(0.12, function()
			if fxFolder.Parent then
				expandShockwaveRing(fxFolder, CFrame.new(groundPos + Vector3.new(0, 2.2, 0)), 6, 125, Color3.fromRGB(255, 58, 102), 1.2, 3.2)
			end
		end)

		-- Massive upward ember & spark eruption!
		local emitterPart = makePart({
			Name = "MythicImpactEmitter",
			Size = Vector3.new(14, 1, 14),
			CFrame = CFrame.new(groundPos + Vector3.new(0, 1.0, 0)),
			Color = Color3.fromRGB(255, 80, 110),
			Transparency = 1,
			Parent = fxFolder,
		})
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 92, 118)
		light.Brightness = 7
		light.Range = 65
		light.Parent = emitterPart

		local embers = Instance.new("ParticleEmitter")
		embers.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 250, 210)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 86, 116)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 198, 62)),
		})
		embers.LightEmission = 1
		embers.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.1), NumberSequenceKeypoint.new(1, 0) })
		embers.Lifetime = NumberRange.new(1.0, 2.4)
		embers.Speed = NumberRange.new(28, 72)
		embers.SpreadAngle = Vector2.new(65, 65)
		embers.Drag = 2.2
		embers.Rate = 95
		embers.Parent = emitterPart
		embers:Emit(110)

		-- Keep pulsing rings rushing DOWN the blazing Bifrost sky pillar while it burns on the plot!
		task.spawn(function()
			local tBurn = os.clock()
			while fxFolder.Parent do
				local el = os.clock() - tBurn
				local pulse = 1 + math.sin(el * 18) * 0.12
				if coreBeam.Parent and el < 1.55 then
					local len = skyTopY - groundPos.Y
					coreBeam.Size = Vector3.new(len, 11 * pulse, 11 * pulse)
					outerBeam.Size = Vector3.new(len, 24 * pulse, 24 * pulse)
					auraBeam.Size = Vector3.new(len, 38 * pulse, 38 * pulse)
				end
				for idx, pr in ipairs(pulseRings) do
					if pr.Parent then
						local frac = ((el * 1.65 + (idx - 1) * 0.25) % 1)
						local y = skyPortalY + (groundPos.Y - skyPortalY) * frac
						pr:PivotTo(CFrame.new(groundPos.X, y, groundPos.Z) * CFrame.Angles(0, el * 6 + idx, 0))
					end
				end
				RunService.RenderStepped:Wait()
			end
		end)

		-- After 1.55s of full blazing glory in the wide shot, gracefully thin the beam so the close-up stays crisp!
		task.delay(1.55, function()
			local fullLen = skyTopY - groundPos.Y
			if skyCoreDisc.Parent then
				TweenService:Create(skyCoreDisc, TweenInfo.new(0.65), { Transparency = 1 }):Play()
			end
			if coreBeam.Parent then
				TweenService:Create(coreBeam, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = Vector3.new(fullLen, 2.2, 2.2),
					Transparency = 0.65,
				}):Play()
			end
			if outerBeam.Parent then
				TweenService:Create(outerBeam, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = Vector3.new(fullLen, 6.0, 6.0),
					Transparency = 0.80,
				}):Play()
			end
			if auraBeam.Parent then
				TweenService:Create(auraBeam, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = Vector3.new(fullLen, 10.0, 10.0),
					Transparency = 0.90,
				}):Play()
			end
			for _, pr in ipairs(pulseRings) do
				if pr.Parent then pr:Destroy() end
			end
		end)
	end)
end

-- 2) SECRET: Plot-Wide Abyssal Smoke Eclipse + Swirling Void Mist + Piercing Glowing Eyes!
local function spawnSecretSmokeFx(fxFolder: Folder, anchorCF: CFrame, onSurge: (() -> ())?): (() -> ())
	local groundPos = anchorCF.Position
	local smokeEmitters: { ParticleEmitter } = {}
	local vortexParts: { Part } = {}

	-- Ring of 14 giant Abyssal Smoke Geysers surrounding the ENTIRE plot!
	local ringRadii = { 46, 28, 12 }
	for rIdx, rad in ipairs(ringRadii) do
		local count = if rIdx == 1 then 12 elseif rIdx == 2 then 8 else 6
		for i = 1, count do
			local ang = (i / count) * math.pi * 2 + rIdx * 0.4
			local pos = groundPos + Vector3.new(math.cos(ang) * rad, 1.5, math.sin(ang) * rad)
			local node = makePart({
				Name = "SmokeGeyser",
				Size = Vector3.new(8, 2, 8),
				CFrame = CFrame.new(pos),
				Color = Color3.fromRGB(24, 16, 42),
				Transparency = 1,
				Parent = fxFolder,
			})

			local darkSmoke = Instance.new("ParticleEmitter")
			darkSmoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
			darkSmoke.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 10, 22)),
				ColorSequenceKeypoint.new(0.55, Color3.fromRGB(48, 24, 88)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 8, 20)),
			})
			darkSmoke.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.22, 0.12),
				NumberSequenceKeypoint.new(0.78, 0.25),
				NumberSequenceKeypoint.new(1, 1),
			})
			darkSmoke.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, if rIdx == 1 then 14 else 9),
				NumberSequenceKeypoint.new(0.5, if rIdx == 1 then 28 else 18),
				NumberSequenceKeypoint.new(1, if rIdx == 1 then 36 else 24),
			})
			darkSmoke.Lifetime = NumberRange.new(2.2, 3.6)
			darkSmoke.Speed = NumberRange.new(6, 16)
			darkSmoke.SpreadAngle = Vector2.new(38, 38)
			darkSmoke.RotSpeed = NumberRange.new(-45, 45)
			darkSmoke.Rotation = NumberRange.new(0, 360)
			darkSmoke.Rate = if rIdx == 1 then 18 else 14
			darkSmoke.Parent = node
			darkSmoke:Emit(if rIdx == 1 then 14 else 10)
			table.insert(smokeEmitters, darkSmoke)

			if rIdx >= 2 then
				local sparks = Instance.new("ParticleEmitter")
				sparks.Color = ColorSequence.new(Color3.fromRGB(186, 112, 255), Color3.fromRGB(92, 44, 196))
				sparks.LightEmission = 1
				sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.1), NumberSequenceKeypoint.new(1, 0) })
				sparks.Lifetime = NumberRange.new(0.8, 1.7)
				sparks.Speed = NumberRange.new(10, 26)
				sparks.SpreadAngle = Vector2.new(50, 50)
				sparks.Rate = 18
				sparks.Parent = node
				table.insert(smokeEmitters, sparks)
			end
		end
	end

	-- Swirling dark arcane rune rings rising around the plot & hero!
	local bigVoidRing = makeRing(fxFolder, CFrame.new(groundPos + Vector3.new(0, 1.2, 0)), 36, 1.4, Color3.fromRGB(154, 78, 255), 32)
	local heroVoidRing = makeRing(fxFolder, CFrame.new(groundPos + Vector3.new(0, 0.45, 0)), 7.5, 0.45, Color3.fromRGB(196, 128, 255), 24)

	-- 6 Tall Swirling Shadow Tendrils orbiting the pedestal
	for i = 1, 6 do
		local tendril = makePart({
			Name = "VoidTendril",
			Size = Vector3.new(1.4, 24, 1.4),
			CFrame = CFrame.new(groundPos),
			Color = if i % 2 == 0 then Color3.fromRGB(146, 68, 255) else Color3.fromRGB(34, 18, 56),
			Material = Enum.Material.Neon,
			Transparency = 0.28,
			Parent = fxFolder,
		})
		table.insert(vortexParts, tendril)
	end

	task.spawn(function()
		local t0 = os.clock()
		while fxFolder.Parent do
			local el = os.clock() - t0
			if bigVoidRing.Parent then
				bigVoidRing:PivotTo(CFrame.new(groundPos + Vector3.new(0, 1.2 + math.sin(el * 2) * 0.6, 0)) * CFrame.Angles(0, el * 1.4, 0))
			end
			if heroVoidRing.Parent then
				heroVoidRing:PivotTo(CFrame.new(groundPos + Vector3.new(0, 0.45, 0)) * CFrame.Angles(0, -el * 3.4, 0))
			end
			for i, tPart in ipairs(vortexParts) do
				if tPart.Parent then
					local ang = el * 2.6 + (i / #vortexParts) * math.pi * 2
					local r = 16 + math.sin(el * 3 + i) * 3
					tPart.CFrame = CFrame.new(groundPos + Vector3.new(math.cos(ang) * r, 12, math.sin(ang) * r))
						* CFrame.Angles(math.rad(14), -ang, math.rad(10))
				end
			end
			RunService.RenderStepped:Wait()
		end
	end)

	-- Surge shockwave after 0.85s
	task.delay(0.85, function()
		if not fxFolder.Parent then return end
		if onSurge then onSurge() end
		expandShockwaveRing(fxFolder, CFrame.new(groundPos + Vector3.new(0, 2.0, 0)), 8, 92, Color3.fromRGB(158, 86, 255), 1.15, 2.4)
	end)

	-- Return a "Part the Smoke!" function called right at the Reveal Flash!
	return function()
		if not fxFolder.Parent then return end
		for _, em in ipairs(smokeEmitters) do
			if em.Parent then
				em.Rate = 0
			end
		end
		for _, tp in ipairs(vortexParts) do
			if tp.Parent then
				TweenService:Create(tp, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Transparency = 1,
					Size = Vector3.new(0.2, 40, 0.2),
				}):Play()
			end
		end
		-- Violent outward purple-white shockwave clearing the smoke!
		expandShockwaveRing(fxFolder, CFrame.new(groundPos + Vector3.new(0, 2.4, 0)), 3, 76, Color3.fromRGB(235, 196, 255), 0.78, 2.6)
		expandShockwaveRing(fxFolder, CFrame.new(groundPos + Vector3.new(0, 1.0, 0)), 3, 52, Color3.fromRGB(132, 58, 255), 0.95, 2.0)

		local burstNode = makePart({
			Name = "SecretRevealBurst",
			Size = Vector3.new(2, 2, 2),
			CFrame = CFrame.new(groundPos + Vector3.new(0, 2.5, 0)),
			Color = Color3.fromRGB(186, 112, 255),
			Transparency = 1,
			Parent = fxFolder,
		})
		local em = Instance.new("ParticleEmitter")
		em.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(146, 72, 255))
		em.LightEmission = 1
		em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 0) })
		em.Lifetime = NumberRange.new(0.6, 1.4)
		em.Speed = NumberRange.new(22, 52)
		em.SpreadAngle = Vector2.new(180, 180)
		em.Drag = 3.2
		em.Rate = 0
		em.Parent = burstNode
		em:Emit(95)
	end
end

-- 3) DIVINE: Towering Classic-Stud Gates of Heaven + Swinging Golden Double Doors + Blinding Celestial Portal!
local function spawnDivineHeavenGateFx(fxFolder: Folder, anchorCF: CFrame): { OpenDoors: () -> (), BurstAscension: () -> (), Dissolve: () -> () }
	-- Place the monumental Heaven Gate right behind the pedestal, facing forward (+LookVector = -Z local)!
	local gateBaseCF = anchorCF * CFrame.new(0, -0.35, 3.8)
	local gateModel = Instance.new("Model")
	gateModel.Name = "HeavenGatePortal"
	gateModel.Parent = fxFolder

	local MARBLE = Color3.fromRGB(246, 249, 255)
	local GOLD = Color3.fromRGB(255, 214, 72)
	local BRIGHT_GOLD = Color3.fromRGB(255, 244, 168)
	local SKY_BLUE = Color3.fromRGB(190, 232, 255)

	-- Wide Celestial Marble Steps
	makePart({ Name = "Step1", Size = Vector3.new(22, 1.1, 8.5), CFrame = gateBaseCF * CFrame.new(0, 0.55, 0), Color = MARBLE, Material = Enum.Material.Plastic, Studs = true, Parent = gateModel })
	makePart({ Name = "StepTrim", Size = Vector3.new(22.4, 0.35, 8.9), CFrame = gateBaseCF * CFrame.new(0, 1.15, 0), Color = GOLD, Material = Enum.Material.Neon, Parent = gateModel })

	-- Twin Grand Marble & Gold Stud Pillars
	for _, side in ipairs({ -1, 1 }) do
		local px = side * 6.8
		makePart({ Name = "PillarBase", Size = Vector3.new(3.4, 2.2, 3.4), CFrame = gateBaseCF * CFrame.new(px, 2.2, 0), Color = MARBLE, Material = Enum.Material.Plastic, Studs = true, Parent = gateModel })
		makePart({ Name = "PillarShaft", Size = Vector3.new(2.4, 16.5, 2.4), CFrame = gateBaseCF * CFrame.new(px, 11.4, 0), Color = MARBLE, Material = Enum.Material.Plastic, Studs = true, Parent = gateModel })
		makePart({ Name = "PillarGoldStripe", Size = Vector3.new(0.55, 16.4, 2.65), CFrame = gateBaseCF * CFrame.new(px, 11.4, 0), Color = GOLD, Material = Enum.Material.Neon, Parent = gateModel })
		makePart({ Name = "PillarCap", Size = Vector3.new(3.6, 1.6, 3.6), CFrame = gateBaseCF * CFrame.new(px, 20.2, 0), Color = GOLD, Material = Enum.Material.Plastic, Studs = true, Parent = gateModel })
		makePart({ Name = "PillarOrb", Shape = Enum.PartType.Ball, Size = Vector3.new(2.4, 2.4, 2.4), CFrame = gateBaseCF * CFrame.new(px, 22.3, 0), Color = BRIGHT_GOLD, Material = Enum.Material.Neon, Parent = gateModel })
	end

	-- Grand Semicircular Heavenly Arch + Sunburst Crown!
	local archCenter = gateBaseCF * CFrame.new(0, 19.6, 0)
	local archSegs = 14
	for i = 0, archSegs do
		local a = (i / archSegs) * math.pi
		local ax = math.cos(a) * 6.8
		local ay = math.sin(a) * 6.6
		local rotZ = a - math.pi * 0.5
		makePart({
			Name = "ArchStone",
			Size = Vector3.new(2.4, 1.9, 2.6),
			CFrame = archCenter * CFrame.new(ax, ay, 0) * CFrame.Angles(0, 0, rotZ),
			Color = MARBLE,
			Material = Enum.Material.Plastic,
			Studs = true,
			Parent = gateModel,
		})
		makePart({
			Name = "ArchGold",
			Size = Vector3.new(2.5, 0.45, 2.85),
			CFrame = archCenter * CFrame.new(ax, ay + 0.95, 0) * CFrame.Angles(0, 0, rotZ),
			Color = GOLD,
			Material = Enum.Material.Neon,
			Parent = gateModel,
		})
	end

	-- Sunburst Rays radiating from the top of the Arch!
	for i = -4, 4 do
		local rayAng = math.rad(i * 15)
		local len = if i == 0 then 9.5 elseif math.abs(i) == 1 then 7.5 else 5.5
		makePart({
			Name = "SunRay",
			Size = Vector3.new(0.65, len, 0.65),
			CFrame = archCenter * CFrame.new(0, 6.8, 0.2) * CFrame.Angles(0, 0, rayAng) * CFrame.new(0, len * 0.5, 0),
			Color = if i % 2 == 0 then BRIGHT_GOLD else GOLD,
			Material = Enum.Material.Neon,
			Parent = gateModel,
		})
	end

	-- Spinning Floating Giant Halo above the Heaven Gate!
	local gateHaloCF = archCenter * CFrame.new(0, 12.2, 0)
	local gateHalo = makeRing(fxFolder, gateHaloCF, 9.5, 0.85, BRIGHT_GOLD, 28)

	-- Blinding Swirling Portal Core inside the Archway (warm soft glow so hero stays 100% crisp & visible!)
	local portalCore = makePart({
		Name = "HeavenPortalCore",
		Size = Vector3.new(11.4, 21.5, 0.8),
		CFrame = gateBaseCF * CFrame.new(0, 11.8, 0.85),
		Color = Color3.fromRGB(255, 244, 206),
		Material = Enum.Material.Neon,
		Transparency = 0.22,
		Parent = gateModel,
	})
	local portalLight = Instance.new("PointLight")
	portalLight.Color = Color3.fromRGB(255, 232, 168)
	portalLight.Brightness = 2.4
	portalLight.Range = 42
	portalLight.Parent = portalCore

	-- Swirling golden sparkle + white cloud particles around the Heaven Gate!
	local cloudPart = makePart({
		Name = "HeavenClouds",
		Size = Vector3.new(28, 2, 12),
		CFrame = gateBaseCF * CFrame.new(0, 1.2, 1.2),
		Color = MARBLE,
		Transparency = 1,
		Parent = gateModel,
	})
	local clouds = Instance.new("ParticleEmitter")
	clouds.Texture = "rbxasset://textures/particles/smoke_main.dds"
	clouds.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 240, 192))
	clouds.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.48),
		NumberSequenceKeypoint.new(0.8, 0.68),
		NumberSequenceKeypoint.new(1, 1),
	})
	clouds.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 5), NumberSequenceKeypoint.new(1, 12) })
	clouds.Lifetime = NumberRange.new(1.8, 3.0)
	clouds.Speed = NumberRange.new(2, 5)
	clouds.SpreadAngle = Vector2.new(60, 20)
	clouds.Rate = 18
	clouds.Parent = cloudPart
	clouds:Emit(18)

	local feathers = Instance.new("ParticleEmitter")
	feathers.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 224, 118))
	feathers.LightEmission = 0.85
	feathers.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(1, 0) })
	feathers.Lifetime = NumberRange.new(1.5, 2.8)
	feathers.Speed = NumberRange.new(6, 15)
	feathers.SpreadAngle = Vector2.new(75, 75)
	feathers.Rate = 34
	feathers.Parent = portalCore

	-- High Celestial God-Ray Pillars framing the OUTER perimeter around the Heaven Gate (NEVER blocking the hero!)
	local skyShafts: { Part } = {}
	for i = 1, 6 do
		local ang = (i / 6) * math.pi * 2 + 0.35
		local off = Vector3.new(math.cos(ang) * 20, 0, math.sin(ang) * 20)
		local shaft = makePart({
			Name = "GodRayShaft",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(290, 7.5, 7.5),
			CFrame = CFrame.new(anchorCF.Position + off + Vector3.new(0, 145, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Color = if i % 2 == 0 then SKY_BLUE else BRIGHT_GOLD,
			Material = Enum.Material.Neon,
			Transparency = 0.76,
			Parent = fxFolder,
		})
		table.insert(skyShafts, shaft)
	end

	-- TWIN ORNATE GOLDEN-WHITE HEAVEN DOORS (hinged at outer pillars X = ±5.5 so they swing outward toward the camera!)
	local function buildDoorLeaf(side: number): (Model, CFrame)
		local hingeCF = gateBaseCF * CFrame.new(side * 5.5, 10.6, -0.35)
		local leaf = Instance.new("Model")
		leaf.Name = if side < 0 then "LeftHeavenDoor" else "RightHeavenDoor"
		local pivot = makePart({ Name = "Hinge", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = hingeCF, Color = GOLD, Transparency = 1, Parent = leaf })
		leaf.PrimaryPart = pivot

		local centerOffX = -side * 2.7
		-- Main marble slab
		makePart({ Name = "Slab", Size = Vector3.new(5.3, 18.8, 0.75), CFrame = hingeCF * CFrame.new(centerOffX, 0, 0), Color = MARBLE, Material = Enum.Material.Plastic, Studs = true, Parent = leaf })
		-- Ornate Gold Frame Borders
		makePart({ Name = "GoldTop", Size = Vector3.new(5.4, 0.7, 0.95), CFrame = hingeCF * CFrame.new(centerOffX, 9.1, 0), Color = GOLD, Material = Enum.Material.Neon, Parent = leaf })
		makePart({ Name = "GoldBot", Size = Vector3.new(5.4, 0.7, 0.95), CFrame = hingeCF * CFrame.new(centerOffX, -9.1, 0), Color = GOLD, Material = Enum.Material.Neon, Parent = leaf })
		makePart({ Name = "GoldEdge", Size = Vector3.new(0.55, 18.8, 0.95), CFrame = hingeCF * CFrame.new(-side * 5.2, 0, 0), Color = GOLD, Material = Enum.Material.Neon, Parent = leaf })
		-- Golden Sacred Cross Emblem on each door!
		makePart({ Name = "CrossV", Size = Vector3.new(0.65, 10.5, 1.05), CFrame = hingeCF * CFrame.new(centerOffX, 0.8, 0), Color = BRIGHT_GOLD, Material = Enum.Material.Neon, Parent = leaf })
		makePart({ Name = "CrossH", Size = Vector3.new(3.4, 0.65, 1.05), CFrame = hingeCF * CFrame.new(centerOffX, 2.8, 0), Color = BRIGHT_GOLD, Material = Enum.Material.Neon, Parent = leaf })

		leaf.Parent = gateModel
		return leaf, hingeCF
	end

	local leftDoor, leftHinge = buildDoorLeaf(-1)
	local rightDoor, rightHinge = buildDoorLeaf(1)

	-- Spin overhead golden halo smoothly
	task.spawn(function()
		local t0 = os.clock()
		while fxFolder.Parent and gateHalo.Parent do
			local el = os.clock() - t0
			gateHalo:PivotTo(gateHaloCF * CFrame.Angles(math.rad(16), el * 1.8, 0))
			RunService.RenderStepped:Wait()
		end
	end)

	return {
		OpenDoors = function()
			if not gateModel.Parent then return end
			-- Gentle warm glow boost as doors open (never washes out the hero!)
			TweenService:Create(portalLight, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Brightness = 3.8,
				Range = 54,
			}):Play()

			-- Brief golden light burst as doors crack open, then fades completely clear before hero walks out!
			local lightSpill = makePart({
				Name = "PortalLightSpill",
				Size = Vector3.new(2, 16, 1.2),
				CFrame = gateBaseCF * CFrame.new(0, 10.2, -0.6),
				Color = BRIGHT_GOLD,
				Material = Enum.Material.Neon,
				Transparency = 0.55,
				Parent = gateModel,
			})
			TweenService:Create(lightSpill, TweenInfo.new(0.95, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Size = Vector3.new(11, 18, 10),
				CFrame = gateBaseCF * CFrame.new(0, 10.2, -5.0),
				Transparency = 1,
			}):Play()
			Debris:AddItem(lightSpill, 1.1)

			-- Physically swing BOTH giant doors wide open outward (0° -> 114°)!
			task.spawn(function()
				local t0 = os.clock()
				local openDur = 1.45
				while gateModel.Parent do
					local a = math.clamp((os.clock() - t0) / openDur, 0, 1)
					local e = easeInOutCubic(a)
					local angle = math.rad(114 * e)
					if leftDoor.Parent then
						leftDoor:PivotTo(leftHinge * CFrame.Angles(0, angle, 0))
					end
					if rightDoor.Parent then
						rightDoor:PivotTo(rightHinge * CFrame.Angles(0, -angle, 0))
					end
					if a >= 1 then break end
					RunService.RenderStepped:Wait()
				end
			end)
		end,

		BurstAscension = function()
			if not fxFolder.Parent then return end
			-- Soften portal backdrop right at reveal so the Divine Hero pops crisply in full color!
			if portalCore.Parent then
				TweenService:Create(portalCore, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Transparency = 0.58,
				}):Play()
			end
			if portalLight.Parent then
				TweenService:Create(portalLight, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Brightness = 2.0,
				}):Play()
			end
			expandShockwaveRing(fxFolder, CFrame.new(anchorCF.Position + Vector3.new(0, 1.8, 0)), 3, 98, BRIGHT_GOLD, 1.0, 2.5)
			task.delay(0.12, function()
				if fxFolder.Parent then
					expandShockwaveRing(fxFolder, CFrame.new(anchorCF.Position + Vector3.new(0, 3.0, 0)), 3, 128, Color3.fromRGB(255, 255, 255), 1.25, 2.2)
				end
			end)
			feathers:Emit(80)
			for _, shaft in ipairs(skyShafts) do
				if shaft.Parent then
					TweenService:Create(shaft, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Transparency = 0.58,
					}):Play()
				end
			end
		end,

		Dissolve = function()
			if not gateModel.Parent then return end
			for _, desc in ipairs(gateModel:GetDescendants()) do
				if desc:IsA("BasePart") then
					TweenService:Create(desc, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						Transparency = 1,
					}):Play()
				elseif desc:IsA("ParticleEmitter") then
					desc.Rate = 0
				end
			end
			for _, shaft in ipairs(skyShafts) do
				if shaft.Parent then
					TweenService:Create(shaft, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						Transparency = 1,
					}):Play()
				end
			end
		end,
	}
end

-- ============================================================
-- WORLD-ONLY FX FOR SPECTATORS (Other players see the sky beam / smoke / heaven gate!)
-- ============================================================
function RollCinematicController.PlayWorldOnlyFx(_plotId: number, slotModel: Model, rarity: string)
	local anchor = slotModel:FindFirstChild("HeroAnchor")
	if not anchor or not anchor:IsA("BasePart") then return end
	local fxFolder = Instance.new("Folder")
	fxFolder.Name = "RollCinematicWorldFx_" .. rarity
	fxFolder.Parent = Workspace

	if rarity == "Mythic" or rarity == "Galactic" then
		spawnMythicSkyBeamFx(fxFolder, anchor.CFrame, nil)
		Debris:AddItem(fxFolder, 6.2)
	elseif rarity == "Secret" or rarity == "Brainrot" then
		local partSmoke = spawnSecretSmokeFx(fxFolder, anchor.CFrame, nil)
		task.delay(3.8, partSmoke)
		Debris:AddItem(fxFolder, 6.6)
	elseif rarity == "Divine" or rarity == "Anime" then
		local gate = spawnDivineHeavenGateFx(fxFolder, anchor.CFrame)
		task.delay(1.8, gate.OpenDoors)
		task.delay(4.2, gate.BurstAscension)
		task.delay(6.5, gate.Dissolve)
		Debris:AddItem(fxFolder, 7.6)
	else
		fxFolder:Destroy()
	end
end

-- ============================================================
-- FULL MOVIE CINEMATIC FOR THE LOCAL ROLLER!
-- ============================================================
function RollCinematicController.IsPlaying(): boolean
	return isPlayingCinematic
end

function RollCinematicController.Play(
	_plotId: number,
	slotModel: Model,
	offer: { SlotIndex: number, UnitId: string, Level: number, Price: number, IsNew: boolean? },
	onRevealMoment: () -> Model?
)
	if isPlayingCinematic then
		onRevealMoment()
		return
	end

	local anchor = slotModel:FindFirstChild("HeroAnchor")
	if not anchor or not anchor:IsA("BasePart") then
		onRevealMoment()
		return
	end

	local def = Units.ById[offer.UnitId]
	if not def then
		onRevealMoment()
		return
	end

	local rarity = def.Rarity
	local rank = Units.RarityRank[rarity] or 1
	if rank < 6 then
		onRevealMoment()
		return
	end

	isPlayingCinematic = true
	SoundController.SetCinematicDuck(true)

	local anchorCF = anchor.CFrame
	local cam = Workspace.CurrentCamera
	local playerGui = localPlayer:WaitForChild("PlayerGui")

	-- Hide regular HUD ScreenGuis cleanly so the cinema movie fills 100% of the viewport!
	local hiddenGuis: { { Gui: ScreenGui, Prev: boolean } } = {}
	for _, ch in ipairs(playerGui:GetChildren()) do
		if ch:IsA("ScreenGui") and ch.Name ~= "RollCinematicGui" then
			table.insert(hiddenGuis, { Gui = ch, Prev = ch.Enabled })
			ch.Enabled = false
		end
	end

	-- Save Lighting state for clean restoration!
	local savedClock = Lighting.ClockTime
	local savedBrightness = Lighting.Brightness
	local savedAmbient = Lighting.Ambient
	local savedCamType = if cam then cam.CameraType else Enum.CameraType.Custom
	local savedCamFov = if cam then cam.FieldOfView else 70

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "CinematicColorCorrection"
	cc.Parent = Lighting

	local cineBloom = Instance.new("BloomEffect")
	cineBloom.Name = "CinematicBloom"
	cineBloom.Intensity = 0.6
	cineBloom.Size = 28
	cineBloom.Threshold = 0.85
	cineBloom.Parent = Lighting

	local fxFolder = Instance.new("Folder")
	fxFolder.Name = "RollCinematicLocalFx"
	fxFolder.Parent = Workspace

	-- ============================================================
	-- BUILD ANAMORPHIC MOVIE LETTERBOX & TYPOGRAPHY OVERLAY GUI!
	-- ============================================================
	local theme = if rarity == "Anime" then {
		Primary = Color3.fromRGB(92, 234, 255),
		Secondary = Color3.fromRGB(255, 112, 168),
		Glow = Color3.fromRGB(255, 224, 96),
		Flash = Color3.fromRGB(230, 252, 255),
		Suspense = "AN ANIME LEGEND ENTERS THE ARENA...",
		Badge = "NEW ANIME HERO",
	} elseif rarity == "Brainrot" then {
		Primary = Color3.fromRGB(255, 226, 68),
		Secondary = Color3.fromRGB(122, 255, 132),
		Glow = Color3.fromRGB(255, 76, 178),
		Flash = Color3.fromRGB(255, 248, 198),
		Suspense = "MAXIMUM BRAINROT DETECTED...",
		Badge = "NEW BRAINROT HERO",
	} elseif rarity == "Galactic" then {
		Primary = Color3.fromRGB(142, 236, 255),
		Secondary = Color3.fromRGB(196, 132, 255),
		Glow = Color3.fromRGB(92, 132, 255),
		Flash = Color3.fromRGB(214, 238, 255),
		Suspense = "THE GALAXY BENDS TO YOUR CALL...",
		Badge = "NEW GALACTIC HERO",
	} elseif rarity == "Divine" then {
		Primary = Color3.fromRGB(255, 238, 138),
		Secondary = Color3.fromRGB(255, 255, 255),
		Glow = Color3.fromRGB(255, 212, 74),
		Flash = Color3.fromRGB(255, 252, 230),
		Suspense = "THE GATES OF HEAVEN OPEN...",
		Badge = "NEW DIVINE HERO",
	} elseif rarity == "Secret" then {
		Primary = Color3.fromRGB(196, 132, 255),
		Secondary = Color3.fromRGB(112, 62, 214),
		Glow = Color3.fromRGB(142, 68, 255),
		Flash = Color3.fromRGB(192, 136, 255),
		Suspense = "THE SHADOWS SURROUND YOUR PLOT...",
		Badge = "NEW SECRET HERO",
	} else {
		Primary = Color3.fromRGB(255, 92, 122),
		Secondary = Color3.fromRGB(255, 212, 86),
		Glow = Color3.fromRGB(255, 68, 102),
		Flash = Color3.fromRGB(255, 214, 198),
		Suspense = "A MYTHIC FORCE DESCENDS FROM THE SKY...",
		Badge = "NEW MYTHIC HERO",
	}

	local cineGui = Instance.new("ScreenGui")
	cineGui.Name = "RollCinematicGui"
	cineGui.IgnoreGuiInset = true
	cineGui.ResetOnSpawn = false
	cineGui.DisplayOrder = 85
	cineGui.Parent = playerGui

	-- Screen Flash layer
	local flashFrame = Instance.new("Frame")
	flashFrame.Name = "Flash"
	flashFrame.Size = UDim2.fromScale(1, 1)
	flashFrame.BackgroundColor3 = theme.Flash
	flashFrame.BackgroundTransparency = 1
	flashFrame.BorderSizePixel = 0
	flashFrame.ZIndex = 20
	flashFrame.Parent = cineGui

	-- Top Black Movie Letterbox Bar
	local topBar = Instance.new("Frame")
	topBar.Name = "TopLetterbox"
	topBar.Size = UDim2.fromScale(1, 0.145)
	topBar.Position = UDim2.fromScale(0, -0.15)
	topBar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 10
	topBar.Parent = cineGui

	local topTrim = Instance.new("Frame")
	topTrim.Size = UDim2.new(1, 0, 0, 3)
	topTrim.Position = UDim2.new(0, 0, 1, -3)
	topTrim.BackgroundColor3 = theme.Primary
	topTrim.BackgroundTransparency = 0.25
	topTrim.BorderSizePixel = 0
	topTrim.ZIndex = 11
	topTrim.Parent = topBar

	-- Bottom Black Movie Letterbox Bar (slightly taller to house the epic Rarity + 1/X typography!)
	local botBar = Instance.new("Frame")
	botBar.Name = "BottomLetterbox"
	botBar.Size = UDim2.fromScale(1, 0.21)
	botBar.Position = UDim2.fromScale(0, 1.02)
	botBar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	botBar.BorderSizePixel = 0
	botBar.ZIndex = 10
	botBar.Parent = cineGui

	local botTrim = Instance.new("Frame")
	botTrim.Size = UDim2.new(1, 0, 0, 3)
	botTrim.Position = UDim2.new(0, 0, 0, 0)
	botTrim.BackgroundColor3 = theme.Primary
	botTrim.BackgroundTransparency = 0.25
	botTrim.BorderSizePixel = 0
	botTrim.ZIndex = 11
	botTrim.Parent = botBar

	-- Suspense Subtitle inside the Bottom Bar (typed out like a movie caption!)
	local suspenseLbl = Instance.new("TextLabel")
	suspenseLbl.Name = "SuspenseText"
	suspenseLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	suspenseLbl.Size = UDim2.new(0.84, 0, 0.42, 0)
	suspenseLbl.Position = UDim2.fromScale(0.5, 0.5)
	suspenseLbl.BackgroundTransparency = 1
	suspenseLbl.FontFace = Constants.GAME_FONT
	suspenseLbl.Text = theme.Suspense
	suspenseLbl.MaxVisibleGraphemes = 0
	suspenseLbl.TextColor3 = theme.Primary
	suspenseLbl.TextTransparency = 0
	suspenseLbl.TextScaled = true
	suspenseLbl.ZIndex = 12
	suspenseLbl.Parent = botBar

	local suspenseStroke = Instance.new("UIStroke")
	suspenseStroke.Color = Color3.fromRGB(0, 0, 0)
	suspenseStroke.Thickness = 3
	suspenseStroke.Parent = suspenseLbl

	-- REVEAL CONTAINER inside Bottom Black Bar: [NEW • HERO NAME] / [HUGE RARITY] / [1/X CHANCE]
	local revealBox = Instance.new("Frame")
	revealBox.Name = "RevealBanner"
	revealBox.AnchorPoint = Vector2.new(0.5, 0.5)
	revealBox.Size = UDim2.new(0.88, 0, 0.92, 0)
	revealBox.Position = UDim2.fromScale(0.5, 0.50)
	revealBox.BackgroundTransparency = 1
	revealBox.Visible = false
	revealBox.ZIndex = 13
	revealBox.Parent = botBar

	local revealScale = Instance.new("UIScale")
	revealScale.Scale = 1
	revealScale.Parent = revealBox

	-- Top small line: "NEW MYTHIC HERO  -  GODSLAYER"
	local heroLineLbl = Instance.new("TextLabel")
	heroLineLbl.Size = UDim2.new(1, 0, 0.22, 0)
	heroLineLbl.Position = UDim2.fromScale(0, 0.02)
	heroLineLbl.BackgroundTransparency = 1
	heroLineLbl.FontFace = Constants.GAME_FONT
	heroLineLbl.Text = string.format("%s  -  %s", theme.Badge, string.upper(def.Name))
	heroLineLbl.MaxVisibleGraphemes = 0
	heroLineLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	heroLineLbl.TextScaled = true
	heroLineLbl.ZIndex = 14
	heroLineLbl.Parent = revealBox
	local hlStroke = Instance.new("UIStroke")
	hlStroke.Color = Color3.fromRGB(0, 0, 0)
	hlStroke.Thickness = 2.6
	hlStroke.Parent = heroLineLbl

	-- MASSIVE Center Rarity Title: "MYTHIC" / "SECRET" / "DIVINE"
	local rarityTitleLbl = Instance.new("TextLabel")
	rarityTitleLbl.Size = UDim2.new(1, 0, 0.52, 0)
	rarityTitleLbl.Position = UDim2.fromScale(0, 0.22)
	rarityTitleLbl.BackgroundTransparency = 1
	rarityTitleLbl.FontFace = Constants.GAME_FONT
	rarityTitleLbl.Text = string.upper(rarity)
	rarityTitleLbl.MaxVisibleGraphemes = 0
	rarityTitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	rarityTitleLbl.TextScaled = true
	rarityTitleLbl.ZIndex = 15
	rarityTitleLbl.Parent = revealBox

	local rarGrad = Instance.new("UIGradient")
	rarGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.Secondary),
		ColorSequenceKeypoint.new(0.5, theme.Primary),
		ColorSequenceKeypoint.new(1, theme.Glow),
	})
	rarGrad.Rotation = 90
	rarGrad.Parent = rarityTitleLbl

	local rarStroke = Instance.new("UIStroke")
	rarStroke.Color = Color3.fromRGB(10, 10, 16)
	rarStroke.Thickness = 4.5
	rarStroke.Parent = rarityTitleLbl

	-- Chance Text directly below the Rarity Title: e.g. "1/4M", "1/18M", "1/35M"
	local chanceLbl = Instance.new("TextLabel")
	chanceLbl.Size = UDim2.new(1, 0, 0.25, 0)
	chanceLbl.Position = UDim2.fromScale(0, 0.74)
	chanceLbl.BackgroundTransparency = 1
	chanceLbl.FontFace = Constants.GAME_FONT
	chanceLbl.Text = formatShortChance(def.OneIn)
	chanceLbl.MaxVisibleGraphemes = 0
	chanceLbl.TextColor3 = theme.Secondary
	chanceLbl.TextScaled = true
	chanceLbl.ZIndex = 15
	chanceLbl.Parent = revealBox

	local chStroke = Instance.new("UIStroke")
	chStroke.Color = Color3.fromRGB(0, 0, 0)
	chStroke.Thickness = 2.8
	chStroke.Parent = chanceLbl

	-- Crisp Movie Typewriter helper (reveals letter-by-letter with subtle mechanical ticks!)
	local function runTypewriter(lbl: TextLabel, charDelay: number, withTick: boolean?)
		task.spawn(function()
			local total = utf8.len(lbl.Text) or #lbl.Text
			lbl.MaxVisibleGraphemes = 0
			for i = 1, total do
				if not lbl.Parent or not isPlayingCinematic then break end
				lbl.MaxVisibleGraphemes = i
				if withTick and i % 2 == 1 then
					SoundController.PlayCinematicPulse(1.42 + (i % 4) * 0.05, 0.09)
				end
				task.wait(charDelay)
			end
			if lbl.Parent then
				lbl.MaxVisibleGraphemes = -1
			end
		end)
	end

	-- Slide Movie Letterbox Bars IN smoothly & type out suspense movie caption!
	TweenService:Create(topBar, TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0, 0),
	}):Play()
	TweenService:Create(botBar, TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0, 0.79),
	}):Play()
	task.delay(0.28, function()
		if suspenseLbl.Parent and suspenseLbl.Visible then
			runTypewriter(suspenseLbl, 0.042, true)
		end
	end)

	-- Helper: Screen Flash + Camera Trauma Shake!
	local shakeTrauma = 0
	local function addShake(amount: number)
		shakeTrauma = math.min(1.8, shakeTrauma + amount)
	end

	local function triggerFlash(color: Color3?, peakTransp: number?, fadeOutSec: number?)
		flashFrame.BackgroundColor3 = color or theme.Flash
		flashFrame.BackgroundTransparency = peakTransp or 0.04
		TweenService:Create(flashFrame, TweenInfo.new(fadeOutSec or 0.65, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
	end

	local function slamRevealBanner()
		suspenseLbl.Visible = false
		revealBox.Visible = true
		revealScale.Scale = 1.35
		TweenService:Create(revealScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		}):Play()
		-- Typewriter reveal: Hero Name -> Huge Rarity Title -> 1/X Chance!
		runTypewriter(rarityTitleLbl, 0.055, true)
		task.delay(0.18, function()
			if heroLineLbl.Parent then
				runTypewriter(heroLineLbl, 0.028, false)
			end
		end)
		task.delay(0.42, function()
			if chanceLbl.Parent then
				runTypewriter(chanceLbl, 0.055, true)
			end
		end)
	end

	-- Camera state driven smoothly at 60 FPS!
	local activeCamCF = if cam then cam.CFrame else anchorCF
	local activeCamFov = savedCamFov
	local camDriverConn: RBXScriptConnection? = nil

	if cam then
		cam.CameraType = Enum.CameraType.Scriptable
		camDriverConn = RunService.RenderStepped:Connect(function(dt)
			if not cam then return end
			shakeTrauma = math.max(0, shakeTrauma - dt * 1.65)
			local mag = shakeTrauma * shakeTrauma
			local t = os.clock() * 48
			local shakeOffset = CFrame.new(
				math.sin(t * 1.13) * mag * 1.1,
				math.cos(t * 1.47) * mag * 0.9,
				0
			) * CFrame.Angles(
				math.sin(t * 0.92) * mag * 0.025,
				math.cos(t * 1.21) * mag * 0.025,
				math.sin(t * 1.65) * mag * 0.032
			)
			cam.CFrame = activeCamCF * shakeOffset
			cam.FieldOfView = activeCamFov
		end)
	end

	-- Helper to wait with frame-accurate camera lerp!
	local function runCameraSegment(duration: number, updateFn: (alpha: number, elapsed: number) -> ())
		local t0 = os.clock()
		while true do
			local el = os.clock() - t0
			local a = math.clamp(el / duration, 0, 1)
			updateFn(a, el)
			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end
	end

	-- Track whether hero has been revealed & return the revealed 3D Hero model!
	local didReveal = false
	local revealedHeroModel: Model? = nil
	local function ensureReveal(): Model?
		if didReveal then return revealedHeroModel end
		didReveal = true
		revealedHeroModel = onRevealMoment()
		return revealedHeroModel
	end

	-- Enhance existing silhouette's rim highlight color to match rarity!
	local displayFolder = slotModel.Parent and slotModel.Parent.Parent and slotModel.Parent.Parent:FindFirstChild("RollDisplay")
	local existingSilhouette = if displayFolder then displayFolder:FindFirstChild("SlotHero_" .. tostring(offer.SlotIndex)) else nil
	if existingSilhouette and existingSilhouette:IsA("Model") then
		local hl = existingSilhouette:FindFirstChild("SilhouetteRim")
		if hl and hl:IsA("Highlight") then
			hl.OutlineColor = theme.Primary
			hl.OutlineTransparency = 0.08
		end
	end

	local wideStartCF, wideEndCF = computeWideMapCamera(anchorCF)
	local tdStartCF = computeTopDown34Camera(anchorCF, 28, 11.4, 7.6)
	local tdEndCF = computeTopDown34Camera(anchorCF, -12, 8.8, 5.8)
	local closeStartCF = computeHeadToBodyCloseUp(anchorCF, -14, 13.6, 4.4)
	local closeEndCF = computeHeadToBodyCloseUp(anchorCF, 14, 11.8, 3.8)

	-- ============================================================
	-- PLAY RARITY-SPECIFIC BLOCKBUSTER SEQUENCE!
	-- ============================================================
	if rarity == "Mythic" or rarity == "Galactic" then
		-- Darken sky into dramatic Crimson-Indigo Storm!
		TweenService:Create(Lighting, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ClockTime = 19.6,
			Brightness = 1.45,
		}):Play()
		TweenService:Create(cc, TweenInfo.new(0.85), {
			TintColor = Color3.fromRGB(255, 206, 214),
			Contrast = 0.22,
			Saturation = 0.25,
		}):Play()
		TweenService:Create(cineBloom, TweenInfo.new(0.9), { Intensity = 0.95, Size = 34, Threshold = 0.94 }):Play()

		-- ACT 1 (0.0s -> 2.95s): Wide Aerial Map Shot + Thor Bifrost Light Beam visibly shooting down from the sky onto the plot!
		SoundController.PlayCinematicPulse(0.62, 0.34)
		spawnMythicSkyBeamFx(fxFolder, anchorCF, function()
			SoundController.PlayCinematicBoom(0.40, true)
			addShake(1.45)
			triggerFlash(Color3.fromRGB(255, 210, 198), 0.36, 0.55)
		end)

		runCameraSegment(2.95, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = wideStartCF:Lerp(wideEndCF, e)
			activeCamFov = 78 - 6 * e
		end)

		-- ACT 2 (2.95s -> 4.95s): Cut to Top-Down 3/4 Silhouette Shot! Rising heartbeat & orbit!
		task.spawn(function()
			local beats = { 0.0, 0.55, 1.02, 1.40, 1.70 }
			for i, delayT in ipairs(beats) do
				task.delay(delayT, function()
					if isPlayingCinematic and not didReveal then
						SoundController.PlayCinematicPulse(0.82 + i * 0.13, 0.30)
						addShake(0.18 + i * 0.06)
					end
				end)
			end
		end)

		runCameraSegment(2.00, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = tdStartCF:Lerp(tdEndCF, e)
			activeCamFov = 54 - 7 * e
		end)

		-- ACT 3 (4.95s -> 8.05s): EXPLOSIVE REVEAL + FULL HEAD-TO-BODY CLOSE-UP + RAISE SWORD POSE!
		TweenService:Create(cineBloom, TweenInfo.new(0.45), { Intensity = 0.42 }):Play()
		local heroModel = ensureReveal()
		FxController.PlayHeroVictoryRaise(heroModel, 2.3, theme.Primary)
		SoundController.PlayCinematicReveal("Mythic")
		triggerFlash(Color3.fromRGB(255, 244, 232), 0.08, 0.50)
		addShake(1.30)
		slamRevealBanner()
		expandShockwaveRing(fxFolder, CFrame.new(anchorCF.Position + Vector3.new(0, 1.2, 0)), 1.5, 42, Color3.fromRGB(255, 84, 114), 0.9, 1.4)

		runCameraSegment(3.10, function(a)
			local e = easeOutCubic(a)
			activeCamCF = closeStartCF:Lerp(closeEndCF, e)
			activeCamFov = 54 - 4 * e
		end)

	elseif rarity == "Secret" or rarity == "Brainrot" then
		-- Eclipse the entire world into eerie Midnight Violet!
		TweenService:Create(Lighting, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ClockTime = 0.5,
			Brightness = 0.95,
			Ambient = Color3.fromRGB(58, 38, 86),
		}):Play()
		TweenService:Create(cc, TweenInfo.new(0.85), {
			TintColor = Color3.fromRGB(196, 168, 255),
			Contrast = 0.30,
			Saturation = -0.14,
		}):Play()
		TweenService:Create(cineBloom, TweenInfo.new(0.9), { Intensity = 1.05, Size = 38, Threshold = 0.92 }):Play()

		-- ACT 1 (0.0s -> 2.65s): Wide Aerial Map Shot as Abyssal Smoke engulfs the ENTIRE plot!
		SoundController.PlayCinematicBoom(0.32, false)
		local partTheSmoke = spawnSecretSmokeFx(fxFolder, anchorCF, function()
			SoundController.PlayCinematicBoom(0.36, true)
			addShake(1.15)
			triggerFlash(Color3.fromRGB(120, 52, 225), 0.42, 0.55)
		end)

		runCameraSegment(2.65, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = wideStartCF:Lerp(wideEndCF, e)
			activeCamFov = 78 - 6 * e
		end)

		-- ACT 2 (2.65s -> 4.85s): Cut into Top-Down 3/4 inside the swirling smoke + glowing piercing eyes!
		local glintEyes: { Part } = {}
		local eyeBase = anchorCF * CFrame.new(0, 4.15, -0.55)
		for _, side in ipairs({ -0.28, 0.28 }) do
			local eye = makePart({
				Name = "SecretGlintEye",
				Shape = Enum.PartType.Ball,
				Size = Vector3.new(0.24, 0.14, 0.14),
				CFrame = eyeBase * CFrame.new(side, 0, 0),
				Color = Color3.fromRGB(236, 186, 255),
				Material = Enum.Material.Neon,
				Parent = fxFolder,
			})
			table.insert(glintEyes, eye)
		end

		task.spawn(function()
			local beats = { 0.0, 0.62, 1.15, 1.56, 1.88 }
			for i, delayT in ipairs(beats) do
				task.delay(delayT, function()
					if isPlayingCinematic and not didReveal then
						SoundController.PlayCinematicPulse(0.60 + i * 0.12, 0.34)
						addShake(0.22 + i * 0.08)
					end
				end)
			end
		end)

		runCameraSegment(2.20, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = tdStartCF:Lerp(tdEndCF, e)
			activeCamFov = 54 - 8 * e
		end)

		for _, eye in ipairs(glintEyes) do
			if eye.Parent then eye:Destroy() end
		end

		-- ACT 3 (4.85s -> 8.05s): SMOKE SHATTER REVEAL + HEAD-TO-BODY CLOSE-UP + RAISE SWORD POSE!
		-- Brighten slightly on reveal so the Secret Hero's dark armor & face are 100% crisp!
		TweenService:Create(Lighting, TweenInfo.new(0.45), { Brightness = 1.85, Ambient = Color3.fromRGB(110, 92, 140) }):Play()
		partTheSmoke()
		local heroModel = ensureReveal()
		FxController.PlayHeroVictoryRaise(heroModel, 2.4, theme.Primary)
		SoundController.PlayCinematicReveal("Secret")
		triggerFlash(Color3.fromRGB(224, 178, 255), 0.08, 0.55)
		addShake(1.38)
		slamRevealBanner()

		runCameraSegment(3.20, function(a)
			local e = easeOutCubic(a)
			activeCamCF = closeStartCF:Lerp(closeEndCF, e)
			activeCamFov = 54 - 4 * e
		end)

	else
		-- ============================================================
		-- DIVINE: THE OPENING GATES OF HEAVEN! (Warm Golden Dawn — Zero Whiteout!)
		-- ============================================================
		TweenService:Create(Lighting, TweenInfo.new(0.95, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ClockTime = 14.5,
			Brightness = 2.55,
			Ambient = Color3.fromRGB(178, 168, 150),
		}):Play()
		TweenService:Create(cc, TweenInfo.new(0.95), {
			TintColor = Color3.fromRGB(255, 246, 224),
			Contrast = 0.14,
			Saturation = 0.18,
			Brightness = 0.02,
		}):Play()
		TweenService:Create(cineBloom, TweenInfo.new(0.95), { Intensity = 0.78, Size = 30, Threshold = 0.96 }):Play()

		local heavenGate = spawnDivineHeavenGateFx(fxFolder, anchorCF)

		-- Hide/tuck the existing silhouette BEHIND the closed Heaven Doors so it dramatically steps OUT once the doors open!
		local silRestCF: CFrame? = nil
		if existingSilhouette and existingSilhouette:IsA("Model") then
			silRestCF = existingSilhouette:GetPivot()
			existingSilhouette:PivotTo(silRestCF * CFrame.new(0, 0.8, 4.6))
		end

		-- ACT 1 (0.0s -> 2.35s): Wide Aerial Map Shot bathed in Golden God-Rays!
		SoundController.PlayCinematicBoom(0.58, false)
		addShake(0.65)
		triggerFlash(Color3.fromRGB(255, 248, 214), 0.35, 0.55)

		runCameraSegment(2.35, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = wideStartCF:Lerp(wideEndCF, e)
			activeCamFov = 78 - 6 * e
		end)

		-- ACT 2 (2.35s -> 5.45s): Monumental Top-Down 3/4 View of the Heaven Gate -> DOORS SWING OPEN -> Divine Silhouette emerges!
		local gateCamStart = computeTopDown34Camera(anchorCF, 18, 18.5, 8.2)
		local gateCamMid = computeTopDown34Camera(anchorCF, -8, 13.8, 6.2)
		local gateCamClose = computeTopDown34Camera(anchorCF, -14, 9.6, 4.8)

		task.delay(0.35, function()
			if not isPlayingCinematic then return end
			SoundController.PlayCinematicBoom(0.46, true)
			addShake(1.10)
			triggerFlash(Color3.fromRGB(255, 248, 216), 0.32, 0.55)
			heavenGate.OpenDoors()
		end)

		runCameraSegment(1.65, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = gateCamStart:Lerp(gateCamMid, e)
			activeCamFov = 58 - 4 * e
		end)

		-- Divine Silhouette floats/emerges gloriously OUT through the open Heaven Doors onto the pedestal!
		SoundController.PlayCinematicPulse(1.12, 0.34)
		runCameraSegment(1.45, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = gateCamMid:Lerp(gateCamClose, e)
			activeCamFov = 54 - 4 * e
			if existingSilhouette and existingSilhouette.Parent and silRestCF then
				local backOffset = (1 - e) * 4.6
				local floatY = math.sin(e * math.pi) * 1.15 + (1 - e) * 0.8
				existingSilhouette:PivotTo(silRestCF * CFrame.new(0, floatY, backOffset))
			end
		end)

		-- ACT 3 (5.45s -> 8.85s): CRYSTAL-CLEAR DIVINE REVEAL + FULL HEAD-TO-BODY CLOSE-UP + RAISE SWORD POSE!
		TweenService:Create(cineBloom, TweenInfo.new(0.40), { Intensity = 0.34, Threshold = 1.05 }):Play()
		if existingSilhouette and existingSilhouette.Parent and silRestCF then
			existingSilhouette:PivotTo(silRestCF)
		end
		heavenGate.BurstAscension()
		local heroModel = ensureReveal()
		FxController.PlayHeroVictoryRaise(heroModel, 2.5, theme.Primary)
		SoundController.PlayCinematicReveal("Divine")
		triggerFlash(Color3.fromRGB(255, 252, 232), 0.22, 0.45)
		addShake(1.40)
		slamRevealBanner()

		runCameraSegment(3.40, function(a)
			local e = easeOutCubic(a)
			activeCamCF = closeStartCF:Lerp(closeEndCF, e)
			activeCamFov = 54 - 4 * e
		end)

		heavenGate.Dissolve()
	end

	-- Guarantee hero is revealed even if skipped early!
	ensureReveal()

	-- ============================================================
	-- CLEAN GRACEFUL RESTORATION (Letterbox slides out, Lighting & Camera restored!)
	-- ============================================================
	TweenService:Create(topBar, TweenInfo.new(0.40, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
		Position = UDim2.fromScale(0, -0.16),
	}):Play()
	TweenService:Create(botBar, TweenInfo.new(0.40, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
		Position = UDim2.fromScale(0, 1.04),
	}):Play()

	TweenService:Create(Lighting, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		ClockTime = savedClock,
		Brightness = savedBrightness,
		Ambient = savedAmbient,
	}):Play()
	TweenService:Create(cc, TweenInfo.new(0.55), {
		TintColor = Color3.fromRGB(255, 255, 255),
		Contrast = 0,
		Saturation = 0,
		Brightness = 0,
	}):Play()
	TweenService:Create(cineBloom, TweenInfo.new(0.55), { Intensity = 0 }):Play()

	if camDriverConn then
		camDriverConn:Disconnect()
		camDriverConn = nil
	end
	if cam then
		cam.FieldOfView = savedCamFov
		cam.CameraType = savedCamType
	end

	SoundController.SetCinematicDuck(false)

	for _, entry in ipairs(hiddenGuis) do
		if entry.Gui and entry.Gui.Parent then
			entry.Gui.Enabled = entry.Prev
		end
	end

	task.delay(0.55, function()
		if cineGui.Parent then cineGui:Destroy() end
		if cc.Parent then cc:Destroy() end
		if cineBloom.Parent then cineBloom:Destroy() end
		if fxFolder.Parent then fxFolder:Destroy() end
	end)

	isPlayingCinematic = false
end

return RollCinematicController
