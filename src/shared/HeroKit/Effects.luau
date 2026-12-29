--!strict
-- HeroKit/Effects.luau
-- Modul EFEK: Creator Store VFX Auras (ZERO 3D-block aura!) + Mythic+ Weapon VFX (PointLight, S-Helix Beams, Sparks).
-- Clones curated Creator Store ParticleEmitter & Beam templates from ReplicatedStorage.VFXAuras (Particles Angel 2 / MythicGoldAuraBeam).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Palettes = require(script.Parent.Palettes)
local Rig = require(script.Parent.Rig)

type RigContext = Rig.RigContext
type RarityPalette = Palettes.RarityPalette

export type WeaponVFXOptions = {
	BottomY: number,      -- local Y on hostPart where spiral starts (4x coords)
	TopY: number,         -- local Y on hostPart where spiral ends (4x coords)
	SpiralRadius: number?, -- default 0.9
	CurveSize: number?,    -- default 2.4
	LightRange4x: number?, -- default 26.0 (-> 6.5 studs after 0.25x!)
}

export type AuraOptions = {
	IncludeHeadHaloBeam: boolean?, -- floating textured Creator Store Beam Halo (0 3D blocks!)
	ScaleMult: number?,            -- default 1.0 (tuned for 1x / 0.25x scaled R6 character!)
}

local Effects = {}

-- Scale NumberSequence helper so Creator Store VFX templates match 1x R6 hero proportions cleanly
local function scaleNumberSequence(ns: NumberSequence, factor: number): NumberSequence
	local kps = {}
	for _, kp in ipairs(ns.Keypoints) do
		table.insert(kps, NumberSequenceKeypoint.new(kp.Time, kp.Value * factor, kp.Envelope * factor))
	end
	return NumberSequence.new(kps)
end

-- Attaches genuine Creator Store VFX Aura (ParticleEmitters + textured Halo Beams, ZERO 3D blocks!)
-- Must be registered via ctx:OnPostScale so attachments sit at exact post-ScaleTo(0.25) world coordinates!
function Effects.AttachCreatorStoreAura(ctx: RigContext, pal: RarityPalette, opts: AuraOptions?)
	if pal.Tier < 6 then
		return
	end

	local includeHalo = if opts and opts.IncludeHeadHaloBeam ~= nil then opts.IncludeHeadHaloBeam else true
	local mult = if opts and opts.ScaleMult then opts.ScaleMult else 1.0

	ctx:OnPostScale(function()
		local vfxRoot = ReplicatedStorage:FindFirstChild("VFXAuras")
		local divinePack = vfxRoot and vfxRoot:FindFirstChild("DivineAura")
		if not divinePack then
			return
		end

		local auraColorSeq = ColorSequence.new({
			ColorSequenceKeypoint.new(0, pal.Neon:Lerp(Color3.new(1, 1, 1), 0.35)),
			ColorSequenceKeypoint.new(0.55, pal.Accent),
			ColorSequenceKeypoint.new(1, pal.Neon),
		})

		-- 1. Ground / Body Swirling VFX Aura (from Creator Store 'Particles Angel 2')
		local srcRootAtt = divinePack:FindFirstChild("RootAuraAttachment")
		if srcRootAtt and srcRootAtt:IsA("Attachment") then
			local att = srcRootAtt:Clone()
			att.Name = "CreatorStoreRootAura"
			-- HumanoidRootPart is centered at Y = 3.0 above feet (at 0.25x scale) -> -2.75 sits right above floor!
			local sFactor = if ctx.ApplyScale025 then 1.0 else 4.0
			att.Position = Vector3.new(0, -2.72 * sFactor, 0)
			for _, c in ipairs(att:GetChildren()) do
				if c:IsA("ParticleEmitter") then
					c.Color = auraColorSeq
					c.Size = scaleNumberSequence(c.Size, 0.55 * mult * sFactor)
					c.Speed = NumberRange.new(c.Speed.Min * 0.45 * sFactor, c.Speed.Max * 0.45 * sFactor)
					c.LightEmission = 1
					c.LightInfluence = 0
					c.Enabled = true
				end
			end
			att.Parent = ctx.HRP
		end

		-- 2. Floating Horizontal Textured Beam Halo centered dead-on above the Head (attached to unrotated Torso!)
		if includeHalo then
			local srcHalo = divinePack:FindFirstChild("HeadHaloVFX")
			if srcHalo then
				local sFactor = if ctx.ApplyScale025 then 1.0 else 4.0
				-- Torso center is at Y=3.0 (at 0.25x); top of closed helm is ~Y=5.7 -> local Y = +3.15 floats cleanly above helm!
				local haloY = 3.15 * sFactor
				local haloR = 1.05 * sFactor
				local curveMag = 1.40 * sFactor

				local aFront = Instance.new("Attachment")
				aFront.Name = "CreatorHaloFront"
				aFront.Position = Vector3.new(0, haloY, -haloR)
				aFront.Orientation = Vector3.new(0, 0, 0) -- Axis = +X, SecondaryAxis = +Y -> horizontal ring in XZ plane!
				aFront.Parent = ctx.Torso

				local aBack = Instance.new("Attachment")
				aBack.Name = "CreatorHaloBack"
				aBack.Position = Vector3.new(0, haloY, haloR)
				aBack.Orientation = Vector3.new(0, 0, 0)
				aBack.Parent = ctx.Torso

				-- Copy the two Creator Store textured Halo Beams (right semicircle + left semicircle = perfect floating halo ring!)
				local beamIdx = 0
				for _, b in ipairs(srcHalo:GetDescendants()) do
					if b:IsA("Beam") and beamIdx < 2 then
						beamIdx += 1
						local bc = b:Clone()
						bc.Name = "CreatorHaloBeam_" .. beamIdx
						bc.Attachment0 = aFront
						bc.Attachment1 = aBack
						bc.Color = auraColorSeq
						bc.Width0 = 0.42 * sFactor * mult
						bc.Width1 = 0.42 * sFactor * mult
						-- Right arc (+X): CurveSize0 = +c, CurveSize1 = -c; Left arc (-X): CurveSize0 = -c, CurveSize1 = +c
						bc.CurveSize0 = if beamIdx == 1 then curveMag else -curveMag
						bc.CurveSize1 = if beamIdx == 1 then -curveMag else curveMag
						bc.LightEmission = 1
						bc.LightInfluence = 0
						bc.FaceCamera = true
						bc.Segments = 24
						bc.Parent = aFront
					end
				end

				-- Subtle Creator Store crown sparkle motes centered inside the floating halo
				local sparkAtt = Instance.new("Attachment")
				sparkAtt.Name = "CreatorHaloSparks"
				sparkAtt.Position = Vector3.new(0, haloY, 0)
				sparkAtt.Parent = ctx.Torso

				local srcSpark = srcHalo:FindFirstChild("2", true)
				if srcSpark and srcSpark:IsA("ParticleEmitter") then
					local sc = srcSpark:Clone()
					sc.Color = auraColorSeq
					sc.Rate = 6
					sc.Size = scaleNumberSequence(sc.Size, 0.38 * sFactor * mult)
					sc.Speed = NumberRange.new(0.35 * sFactor, 0.85 * sFactor)
					sc.LightEmission = 1
					sc.LightInfluence = 0
					sc.Parent = sparkAtt
				end
			end
		end

		-- Subtle ambient aura PointLight on Torso (zero shadows for mobile performance)
		local auraLight = Instance.new("PointLight")
		auraLight.Name = "CreatorAuraGlow"
		auraLight.Color = pal.Neon
		auraLight.Brightness = 0.95
		auraLight.Range = if ctx.ApplyScale025 then 7.5 else 30.0
		auraLight.Shadows = false
		auraLight.Parent = ctx.Torso
	end)
end

function Effects.AttachMythicWeaponVFX(ctx: RigContext, hostPart: BasePart, pal: RarityPalette, opts: WeaponVFXOptions)
	if pal.Tier < 6 then
		return
	end

	local radOff = opts.SpiralRadius or 0.9
	local curve = opts.CurveSize or 2.4
	local midY = (opts.BottomY + opts.TopY) * 0.5

	-- 1. Small Warm Local PointLight
	local ptLight = Instance.new("PointLight")
	ptLight.Name = "MythicWeaponLight"
	ptLight.Color = pal.Neon
	ptLight.Brightness = 1.25
	ptLight.Range = opts.LightRange4x or 26.0
	ptLight.Shadows = false
	ptLight.Parent = hostPart

	-- 2. Double S-Helix Swirling Energy Beams (textured with Creator Store aura beam texture!)
	local attBaseA = Instance.new("Attachment")
	attBaseA.Name = "AuraBeamBaseA"
	attBaseA.Position = Vector3.new(-radOff, opts.BottomY, radOff * 0.5)
	attBaseA.Orientation = Vector3.new(0, 35, 52)
	attBaseA.Parent = hostPart

	local attMidA = Instance.new("Attachment")
	attMidA.Name = "AuraBeamMidA"
	attMidA.Position = Vector3.new(radOff, midY, -radOff * 0.5)
	attMidA.Orientation = Vector3.new(0, -35, -52)
	attMidA.Parent = hostPart

	local attTip = Instance.new("Attachment")
	attTip.Name = "AuraBeamTip"
	attTip.Position = Vector3.new(0, opts.TopY, 0)
	attTip.Orientation = Vector3.new(0, 25, 48)
	attTip.Parent = hostPart

	local attBaseB = Instance.new("Attachment")
	attBaseB.Name = "AuraBeamBaseB"
	attBaseB.Position = Vector3.new(radOff, opts.BottomY, -radOff * 0.5)
	attBaseB.Orientation = Vector3.new(0, -35, -52)
	attBaseB.Parent = hostPart

	local attMidB = Instance.new("Attachment")
	attMidB.Name = "AuraBeamMidB"
	attMidB.Position = Vector3.new(-radOff, midY, radOff * 0.5)
	attMidB.Orientation = Vector3.new(0, 35, 52)
	attMidB.Parent = hostPart

	local function makeBeam(name: string, a0: Attachment, a1: Attachment, c0: number, c1: number, w0: number, w1: number)
		local b = Instance.new("Beam")
		b.Name = name
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.Texture = "rbxassetid://5830549480" -- Creator Store energy beam texture
		b.TextureMode = Enum.TextureMode.Stretch
		b.TextureSpeed = 1.6
		b.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, pal.Accent),
			ColorSequenceKeypoint.new(0.5, pal.Neon:Lerp(Color3.new(1, 1, 1), 0.45)),
			ColorSequenceKeypoint.new(1, pal.Neon),
		})
		b.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.25, 0.18),
			NumberSequenceKeypoint.new(0.75, 0.18),
			NumberSequenceKeypoint.new(1, 0.85),
		})
		b.LightEmission = 1
		b.LightInfluence = 0
		b.FaceCamera = true
		b.Segments = 24
		b.Width0 = w0
		b.Width1 = w1
		b.CurveSize0 = c0
		b.CurveSize1 = c1
		b.Parent = hostPart
	end

	makeBeam("AuraHelixA1", attBaseA, attMidA, curve, -curve, 0.95, 0.85)
	makeBeam("AuraHelixA2", attMidA, attTip, -curve, curve * 0.82, 0.85, 0.25)
	makeBeam("AuraHelixB1", attBaseB, attMidB, -curve, curve, 0.95, 0.85)
	makeBeam("AuraHelixB2", attMidB, attTip, curve, -curve * 0.82, 0.85, 0.25)

	-- 3. Rising Creator Store Sparkle ParticleEmitter
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "MythicWeaponSparks"
	pe.Texture = "rbxassetid://139843022964858" -- Creator Store 8x8 wavy glowing star shine flipbook!
	pe.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8
	pe.FlipbookFramerate = NumberRange.new(20, 30)
	pe.Color = ColorSequence.new(pal.Neon:Lerp(Color3.new(1, 1, 1), 0.4), pal.Accent)
	pe.LightEmission = 1
	pe.LightInfluence = 0
	pe.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.10),
		NumberSequenceKeypoint.new(0.35, 0.65),
		NumberSequenceKeypoint.new(1, 0),
	})
	pe.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(0.7, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	pe.Lifetime = NumberRange.new(0.65, 1.15)
	pe.Rate = 10
	pe.Speed = NumberRange.new(1.4, 3.0)
	pe.SpreadAngle = Vector2.new(35, 35)
	pe.EmissionDirection = Enum.NormalId.Top
	pe.Parent = hostPart
	table.insert(ctx.ParticleEmitters, pe)
end

export type StaffStreamOptions = {
	BottomY: number,      -- local Y at bottom of staff (4x coords)
	CrownY: number,       -- local Y at top crystal/orb crown (4x coords)
	StreamRadius: number?, -- default 1.05
	RingRadius: number?,   -- orbiting crown ring radius (default 3.8 at 4x -> 0.95 at 0.25x!)
}

-- Full-Length Flowing Magic Energy Stream along the entire Staff + Dual Orbiting Crown Energy Rings (Refs #1 & #2!)
function Effects.AttachStaffEnergyStream(ctx: RigContext, hostPart: BasePart, pal: RarityPalette, opts: StaffStreamOptions)
	if pal.Tier < 5 then
		return
	end

	local r = opts.StreamRadius or 1.05
	local ringR = opts.RingRadius or 3.8
	local y0 = opts.BottomY
	local y3 = opts.CrownY
	local y1 = y0 + (y3 - y0) * 0.35
	local y2 = y0 + (y3 - y0) * 0.72

	local brightCore = pal.Neon:Lerp(Color3.new(1, 1, 1), 0.45)
	local streamColor = ColorSequence.new({
		ColorSequenceKeypoint.new(0, pal.Accent),
		ColorSequenceKeypoint.new(0.45, brightCore),
		ColorSequenceKeypoint.new(1, pal.Neon),
	})

	-- 1. Warm Crown PointLight
	local ptLight = Instance.new("PointLight")
	ptLight.Name = "StaffCrownLight"
	ptLight.Color = pal.Neon
	ptLight.Brightness = 1.65
	ptLight.Range = 28.0 -- scales via 0.25 -> 7.0 studs
	ptLight.Shadows = false
	ptLight.Parent = hostPart

	-- 2. Two Intertwining Full-Shaft Flowing Magic Energy Streams (Bottom -> Mid1 -> Mid2 -> Crown!)
	local function makeStreamStrand(strandTag: string, phaseSign: number)
		local a0 = Instance.new("Attachment"); a0.Name = strandTag .. "_0"; a0.Position = Vector3.new(phaseSign * r * 0.7, y0, 0); a0.Orientation = Vector3.new(0, 0, phaseSign * 55); a0.Parent = hostPart
		local a1 = Instance.new("Attachment"); a1.Name = strandTag .. "_1"; a1.Position = Vector3.new(-phaseSign * r, y1, phaseSign * r * 0.6); a1.Orientation = Vector3.new(0, 0, -phaseSign * 55); a1.Parent = hostPart
		local a2 = Instance.new("Attachment"); a2.Name = strandTag .. "_2"; a2.Position = Vector3.new(phaseSign * r, y2, -phaseSign * r * 0.6); a2.Orientation = Vector3.new(0, 0, phaseSign * 55); a2.Parent = hostPart
		local a3 = Instance.new("Attachment"); a3.Name = strandTag .. "_3"; a3.Position = Vector3.new(0, y3, 0); a3.Orientation = Vector3.new(0, 0, -phaseSign * 40); a3.Parent = hostPart

		local segs = { { a0, a1, 2.4, -2.4, 0.85, 1.35 }, { a1, a2, -2.6, 2.6, 1.35, 1.45 }, { a2, a3, 2.4, -2.0, 1.45, 0.75 } }
		for idx, sg in ipairs(segs) do
			local b = Instance.new("Beam")
			b.Name = strandTag .. "_Beam" .. idx
			b.Attachment0 = sg[1] :: Attachment
			b.Attachment1 = sg[2] :: Attachment
			b.Texture = "rbxassetid://5830549480"
			b.TextureMode = Enum.TextureMode.Wrap
			b.TextureLength = 5.0
			b.TextureSpeed = 2.8 -- flows upward continuously along the staff!
			b.Color = streamColor
			b.Brightness = 4.5 -- HDR glow visible even in bright daylight (Refs #1 & #2!)
			b.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, if idx == 1 then 0.55 else 0.05),
				NumberSequenceKeypoint.new(0.5, 0.0),
				NumberSequenceKeypoint.new(1, if idx == 3 then 0.35 else 0.05),
			})
			b.LightEmission = 1
			b.LightInfluence = 0
			b.FaceCamera = true
			b.Segments = 20
			b.Width0 = sg[5] :: number
			b.Width1 = sg[6] :: number
			b.CurveSize0 = (sg[3] :: number) * phaseSign
			b.CurveSize1 = (sg[4] :: number) * phaseSign
			b.Parent = hostPart
		end
	end

	makeStreamStrand("StaffFlowA", 1)
	makeStreamStrand("StaffFlowB", -1)

	-- Central Blazing Core Energy Column running from grip all the way into the Crown Orb/Crystal!
	local cBot = Instance.new("Attachment"); cBot.Name = "StaffCoreBot"; cBot.Position = Vector3.new(0, y0 + 1.0, 0); cBot.Parent = hostPart
	local cTop = Instance.new("Attachment"); cTop.Name = "StaffCoreTop"; cTop.Position = Vector3.new(0, y3, 0); cTop.Parent = hostPart
	local coreBeam = Instance.new("Beam")
	coreBeam.Name = "StaffCoreFlowBeam"
	coreBeam.Attachment0 = cBot
	coreBeam.Attachment1 = cTop
	coreBeam.Color = streamColor
	coreBeam.Brightness = 3.2
	coreBeam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.82),
		NumberSequenceKeypoint.new(0.30, 0.35),
		NumberSequenceKeypoint.new(0.85, 0.22),
		NumberSequenceKeypoint.new(1, 0.45),
	})
	coreBeam.LightEmission = 1
	coreBeam.LightInfluence = 0
	coreBeam.FaceCamera = true
	coreBeam.Width0 = 0.75
	coreBeam.Width1 = 1.65
	coreBeam.Parent = hostPart

	-- 3. Dual Tilted Glowing Energy Rings Orbiting the Staff Crown (just like both reference images!)
	local function makeCrownOrbitRing(tag: string, yOff: number, tiltDeg: number, rad: number)
		local tilt = CFrame.Angles(math.rad(tiltDeg), 0, math.rad(tiltDeg * 0.5))
		local pF = (CFrame.new(0, y3 + yOff, 0) * tilt * CFrame.new(0, 0, -rad)).Position
		local pB = (CFrame.new(0, y3 + yOff, 0) * tilt * CFrame.new(0, 0, rad)).Position
		local oF = Instance.new("Attachment"); oF.Name = tag .. "_F"; oF.Position = pF; oF.CFrame = CFrame.new(pF) * tilt; oF.Parent = hostPart
		local oB = Instance.new("Attachment"); oB.Name = tag .. "_B"; oB.Position = pB; oB.CFrame = CFrame.new(pB) * tilt; oB.Parent = hostPart
		local cMag = rad * 1.35
		for sideIdx = 1, 2 do
			local rb = Instance.new("Beam")
			rb.Name = tag .. "_Arc" .. sideIdx
			rb.Attachment0 = oF
			rb.Attachment1 = oB
			rb.Color = streamColor
			rb.Brightness = 4.5
			rb.Transparency = NumberSequence.new(0.12)
			rb.LightEmission = 1
			rb.LightInfluence = 0
			rb.FaceCamera = true
			rb.Segments = 24
			rb.Width0 = 0.55
			rb.Width1 = 0.55
			rb.CurveSize0 = if sideIdx == 1 then cMag else -cMag
			rb.CurveSize1 = if sideIdx == 1 then -cMag else cMag
			rb.Parent = hostPart
		end
	end

	makeCrownOrbitRing("StaffCrownRingTop", 1.85, 16, ringR * 0.92)
	makeCrownOrbitRing("StaffCrownRingMid", -0.15, -24, ringR)

	-- 4. Rising Magical Energy Sparks flowing up the shaft!
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "StaffFlowSparks"
	pe.Texture = "rbxassetid://139843022964858"
	pe.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8
	pe.FlipbookFramerate = NumberRange.new(22, 32)
	pe.Color = streamColor
	pe.Brightness = 3.0
	pe.LightEmission = 1
	pe.LightInfluence = 0
	pe.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.16),
		NumberSequenceKeypoint.new(0.4, 0.95),
		NumberSequenceKeypoint.new(1, 0),
	})
	pe.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.7, 0.05),
		NumberSequenceKeypoint.new(1, 1),
	})
	pe.Lifetime = NumberRange.new(0.7, 1.2)
	pe.Rate = 14
	pe.Speed = NumberRange.new(2.2, 4.5)
	pe.SpreadAngle = Vector2.new(25, 25)
	pe.EmissionDirection = Enum.NormalId.Top
	pe.Parent = hostPart
	table.insert(ctx.ParticleEmitters, pe)
end

return Effects
