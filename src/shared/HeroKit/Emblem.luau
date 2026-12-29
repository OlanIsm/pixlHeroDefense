--!strict
-- HeroKit/Emblem.luau
-- Modul EMBLEM & PUNGGUNG: 3D Sunburst Relief Emblem (for Chest, Shield, or Banner),
-- CSG Hollow Circular Solar Halo + Crown Spikes, and Twin Articulated Sunburst Wings.

local Palettes = require(script.Parent.Palettes)
local Rig = require(script.Parent.Rig)

type RigContext = Rig.RigContext
type RarityPalette = Palettes.RarityPalette

local Emblem = {}

-- Builds a 3D Sunburst Relief centered at `centerCF` (where local -Z protrudes outward from the armor/shield face!)
function Emblem.BuildSunburst3D(ctx: RigContext, limb: BasePart, pal: RarityPalette, centerCF: CFrame, scale: number?, prefix: string?, rayCount: number?)
	local s = scale or 1.0
	local tag = prefix or "Sun"
	local nRays = rayCount or 12

	ctx:Cylinder(limb, tag .. "_BezelRing", 0.42 * s, 2.25 * s, 2.25 * s, centerCF * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, false)
	ctx:Cylinder(limb, tag .. "_NeonCore", 0.54 * s, 1.35 * s, 1.35 * s, centerCF * CFrame.Angles(0, math.rad(90), 0), pal.Neon, pal.Tier >= 4, false)

	for q = 0, 3 do
		local fw = 0.62 * s
		local fh = 0.52 * s
		ctx:CornerWedge(
			limb,
			string.format("%s_CoreFacet_%d", tag, q),
			Vector3.new(fw, fh, fw),
			centerCF * CFrame.new(0, 0, -0.28 * s) * CFrame.Angles(math.rad(-90), 0, math.rad(q * 90)) * CFrame.new(fw * 0.5, 0, fw * 0.5),
			pal.Accent,
			false,
			false
		)
	end

	local stepDeg = 360 / nRays
	for r = 0, nRays - 1 do
		local rad = math.rad(r * stepDeg)
		local isLong = (r % 2 == 0)
		local rayLen = (if isLong then 1.55 else 1.05) * s
		local rayW = (if isLong then 0.52 else 0.38) * s
		local rayBase = centerCF * CFrame.Angles(0, 0, rad) * CFrame.new(0, 1.02 * s, 0)
		ctx:PointedSpike(limb, string.format("%s_Ray_%d", tag, r), rayW, rayLen, 0.36 * s, rayBase, pal.Accent, false)
	end
end

function Emblem.BuildBackSolarHalo(ctx: RigContext, pal: RarityPalette, numCrownSpikes: number?)
	local torso = ctx.Torso
	local haloCenter = CFrame.new(0, 18.6, 3.35)

	local haloOuter = Instance.new("Part")
	haloOuter.Shape = Enum.PartType.Cylinder
	haloOuter.Size = Vector3.new(0.56, 11.8, 11.8)
	haloOuter.CFrame = haloCenter * CFrame.Angles(0, math.rad(90), 0)

	local haloCut = Instance.new("Part")
	haloCut.Shape = Enum.PartType.Cylinder
	haloCut.Size = Vector3.new(1.5, 10.0, 10.0)
	haloCut.CFrame = haloCenter * CFrame.Angles(0, math.rad(90), 0)

	ctx:CSGSubtract(torso, "BackSolarHaloCSG", haloOuter, { haloCut }, pal.Accent, false, false)

	local neonOuter = Instance.new("Part")
	neonOuter.Shape = Enum.PartType.Cylinder
	neonOuter.Size = Vector3.new(0.36, 10.02, 10.02)
	neonOuter.CFrame = haloCenter * CFrame.Angles(0, math.rad(90), 0)

	local neonCut = Instance.new("Part")
	neonCut.Shape = Enum.PartType.Cylinder
	neonCut.Size = Vector3.new(1.5, 9.42, 9.42)
	neonCut.CFrame = haloCenter * CFrame.Angles(0, math.rad(90), 0)

	ctx:CSGSubtract(torso, "BackSolarHaloNeonCSG", neonOuter, { neonCut }, pal.Neon, pal.Tier >= 5, false)

	local halfCount = if numCrownSpikes then math.floor(numCrownSpikes / 2) else 3
	for i = -halfCount, halfCount do
		local ang = math.rad(i * 25)
		local r = 5.85
		local spLen = if i == 0 then 3.15 elseif math.abs(i) == 1 then 2.55 elseif math.abs(i) == 2 then 2.15 else 1.75
		local spCF = haloCenter * CFrame.Angles(0, 0, -ang) * CFrame.new(0, r, 0)
		ctx:PointedSpike(torso, "HaloSpike_" .. (i + halfCount + 1), 1.05, spLen, 0.44, spCF, pal.Accent, false)
	end
end

function Emblem.BuildSunburstWings(ctx: RigContext, pal: RarityPalette, bladesPerSide: number?)
	local torso = ctx.Torso
	ctx:Cylinder(torso, "WingSpineHub", 0.85, 2.6, 2.6, CFrame.new(0, 14.2, 2.85) * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, false)

	local count = math.clamp(bladesPerSide or 4, 3, 4)
	local specs4 = {
		{ Deg = 24, Len = 10.6, W = 1.55 },
		{ Deg = 46, Len = 12.2, W = 1.65 },
		{ Deg = 68, Len = 10.4, W = 1.48 },
		{ Deg = 90, Len = 8.0,  W = 1.30 },
	}
	local specs3 = {
		{ Deg = 28, Len = 11.2, W = 1.60 },
		{ Deg = 54, Len = 12.0, W = 1.65 },
		{ Deg = 80, Len = 9.2,  W = 1.42 },
	}
	local wingSpecs = if count == 3 then specs3 else specs4

	for _, side in ipairs({ -1, 1 }) do
		local wTag = if side < 0 then "L" else "R"
		local wingRoot = CFrame.new(side * 1.65, 14.1, 2.95) * CFrame.Angles(0, math.rad(-side * 16), 0)
		for bIdx, ws in ipairs(wingSpecs) do
			local bladeBase = wingRoot * CFrame.Angles(0, 0, math.rad(-side * ws.Deg))
			local bodyLen = ws.Len * 0.62
			local tipLen = ws.Len * 0.38
			ctx:Block(
				torso,
				string.format("WingPinion_%s_%d", wTag, bIdx),
				Vector3.new(ws.W, bodyLen, 0.46),
				bladeBase * CFrame.new(0, bodyLen * 0.5 + 0.6, 0),
				pal.Base,
				false,
				false
			)
			ctx:Block(
				torso,
				string.format("WingNeonVein_%s_%d", wTag, bIdx),
				Vector3.new(ws.W * 0.34, bodyLen * 0.88, 0.54),
				bladeBase * CFrame.new(0, bodyLen * 0.5 + 0.6, 0),
				pal.Neon,
				pal.Tier >= 6,
				false
			)
			ctx:PointedSpike(
				torso,
				string.format("WingTip_%s_%d", wTag, bIdx),
				ws.W,
				tipLen,
				0.44,
				bladeBase * CFrame.new(0, bodyLen + 0.6, 0),
				pal.Accent,
				false
			)
		end
	end
end

-- Sculpted Demon / Bat Wings (for Mythic Godslayer, Eclipse Matriarch!)
function Emblem.BuildDemonWings(ctx: RigContext, pal: RarityPalette)
	local torso = ctx.Torso
	ctx:Cylinder(torso, "DemonWingHub", 0.85, 2.5, 2.5, CFrame.new(0, 14.2, 2.95) * CFrame.Angles(0, math.rad(90), 0), pal.Accent, false, false)
	for _, side in ipairs({ -1, 1 }) do
		local wTag = if side < 0 then "L" else "R"
		local rootCF = CFrame.new(side * 1.65, 14.4, 3.05) * CFrame.Angles(0, math.rad(-side * 18), 0)
		-- Upper sweeping wing-arm bone + horned claw spur
		ctx:Block(torso, "DemonBoneUp_" .. wTag, Vector3.new(1.05, 8.2, 0.72), rootCF * CFrame.Angles(0, 0, math.rad(-side * 38)) * CFrame.new(0, 4.1, 0), pal.Dark, false, true)
		ctx:PointedSpike(torso, "DemonSpur_" .. wTag, 0.95, 2.65, 0.65, rootCF * CFrame.Angles(0, 0, math.rad(-side * 32)) * CFrame.new(0, 8.1, 0), pal.Accent, false)
		-- 3 Sweeping Demon Membrane Fingers with Blazing Neon Magma Edges!
		local ribs = {
			{ Deg = 52, Len = 10.6 },
			{ Deg = 74, Len = 9.2 },
			{ Deg = 96, Len = 7.4 },
		}
		for idx, rb in ipairs(ribs) do
			local rCF = rootCF * CFrame.Angles(0, 0, math.rad(-side * rb.Deg))
			ctx:Block(torso, string.format("DemonWeb_%s_%d", wTag, idx), Vector3.new(2.25, rb.Len * 0.68, 0.36), rCF * CFrame.new(0, rb.Len * 0.36, 0.12), pal.Base, false, false)
			ctx:Block(torso, string.format("DemonRibNeon_%s_%d", wTag, idx), Vector3.new(0.45, rb.Len * 0.74, 0.50), rCF * CFrame.new(0, rb.Len * 0.38, 0), pal.Neon, true, false)
			ctx:PointedSpike(torso, string.format("DemonClaw_%s_%d", wTag, idx), 1.45, rb.Len * 0.34, 0.44, rCF * CFrame.new(0, rb.Len * 0.70, 0), pal.Accent, false)
		end
	end
end

-- Sculpted Celestial Dharma Wheel Halo (for Asian Elder Wizard / Secret Yin-Yang Sage!)
function Emblem.BuildDharmaWheel(ctx: RigContext, pal: RarityPalette, yCenter: number?)
	local torso = ctx.Torso
	local wheelCenter = CFrame.new(0, yCenter or 17.6, 3.55)
	local wOuter = Instance.new("Part")
	wOuter.Shape = Enum.PartType.Cylinder
	wOuter.Size = Vector3.new(0.62, 13.8, 13.8)
	wOuter.CFrame = wheelCenter * CFrame.Angles(0, math.rad(90), 0)
	local wCut = Instance.new("Part")
	wCut.Shape = Enum.PartType.Cylinder
	wCut.Size = Vector3.new(1.5, 11.6, 11.6)
	wCut.CFrame = wheelCenter * CFrame.Angles(0, math.rad(90), 0)
	ctx:CSGSubtract(torso, "DharmaWheelCSG", wOuter, { wCut }, pal.Accent, false, false)

	local wnOuter = Instance.new("Part")
	wnOuter.Shape = Enum.PartType.Cylinder
	wnOuter.Size = Vector3.new(0.38, 11.65, 11.65)
	wnOuter.CFrame = wheelCenter * CFrame.Angles(0, math.rad(90), 0)
	local wnCut = Instance.new("Part")
	wnCut.Shape = Enum.PartType.Cylinder
	wnCut.Size = Vector3.new(1.5, 10.95, 10.95)
	wnCut.CFrame = wheelCenter * CFrame.Angles(0, math.rad(90), 0)
	ctx:CSGSubtract(torso, "DharmaNeonCSG", wnOuter, { wnCut }, pal.Neon, pal.Tier >= 5, false)

	for i = -4, 4 do
		local ang = math.rad(i * 22)
		local pCF = wheelCenter * CFrame.Angles(0, 0, -ang) * CFrame.new(0, 6.85, 0)
		ctx:Block(torso, "DharmaCog_" .. (i + 5), Vector3.new(1.15, 1.45, 0.58), pCF * CFrame.new(0, 0.65, 0), pal.Accent, false, false)
		if i % 2 == 0 then
			ctx:PointedSpike(torso, "DharmaPetal_" .. (i + 5), 1.05, 1.45, 0.50, pCF * CFrame.new(0, 1.35, 0), pal.Accent, false)
		end
	end
end

return Emblem
