--!strict
-- HeroKit/Shoulder.luau
-- Modul SHOULDER & GAUNTLET: 3-Layer Concentric CSG Half-Dome Pauldrons with Curved CSG Gold Trim Rims,
-- Top Ornaments (TwinSpikes / WingFins / RidgePlates), Cylindrical Vambrace & Articulated Gauntlet.

local Palettes = require(script.Parent.Palettes)
local Rig = require(script.Parent.Rig)

type RigContext = Rig.RigContext
type RarityPalette = Palettes.RarityPalette

export type ShoulderOptions = {
	CounterPitchDeg: number?,                       -- counter-rotation so posed arms keep level pauldrons!
	Layers: number?,                                -- 2 or 3 concentric dome tiers (default 3)
	ThicknessScale: number?,                        -- default 1.0 (e.g. 1.22 for massive Tank juggernaut pauldrons & gauntlets!)
	Ornament: ("TwinSpikes" | "WingFins" | "HeavyRidge" | "None")?,
}

local Shoulder = {}

function Shoulder.BuildPauldronAndGauntlet(ctx: RigContext, pal: RarityPalette, side: number, opts: ShoulderOptions?)
	local arm = if side < 0 then ctx.LeftArm else ctx.RightArm
	local tag = if side < 0 then "L" else "R"
	local counterPitch = math.rad(if opts and opts.CounterPitchDeg ~= nil then opts.CounterPitchDeg else 0)
	local numLayers = if opts and opts.Layers then math.clamp(opts.Layers, 2, 3) else 3
	local sc = if opts and opts.ThicknessScale then opts.ThicknessScale else 1.0
	local ornament = if opts and opts.Ornament then opts.Ornament else "TwinSpikes"

	local ax = side * ctx.ArmX
	local shoulderCenter = CFrame.new(ax + side * 0.25 * sc, 14.32, 0) * CFrame.Angles(counterPitch, 0, math.rad(-side * 15))

	local allTiers = {
		{ Size = Vector3.new(8.0 * sc, 5.4 * sc, 7.8 * sc), TopCut = nil,          BotY = -0.22 * sc, TrimTopY = 0.04 * sc,  TrimBotY = -0.42 * sc, Col = pal.Base },
		{ Size = Vector3.new(8.6 * sc, 6.0 * sc, 8.4 * sc), TopCut = -0.02 * sc,   BotY = -1.26 * sc, TrimTopY = -1.00 * sc, TrimBotY = -1.46 * sc, Col = pal.Dark },
		{ Size = Vector3.new(9.2 * sc, 6.6 * sc, 9.0 * sc), TopCut = -1.02 * sc,   BotY = -2.30 * sc, TrimTopY = -2.04 * sc, TrimBotY = -2.50 * sc, Col = pal.Base },
	}

	for idx = 1, numLayers do
		local t = allTiers[idx]
		local domeBall = Instance.new("Part")
		domeBall.Shape = Enum.PartType.Ball
		domeBall.Size = t.Size
		domeBall.CFrame = shoulderCenter

		local cutters: { BasePart } = {}
		local botCut = Instance.new("Part")
		botCut.Size = Vector3.new(16, 10, 16)
		botCut.CFrame = shoulderCenter * CFrame.new(0, t.BotY - 5.0, 0)
		table.insert(cutters, botCut)

		if t.TopCut then
			local topCut = Instance.new("Part")
			topCut.Size = Vector3.new(16, 10, 16)
			topCut.CFrame = shoulderCenter * CFrame.new(0, t.TopCut + 5.0, 0)
			table.insert(cutters, topCut)
		end
		ctx:CSGSubtract(arm, string.format("PauldronDome_%s_T%d", tag, idx), domeBall, cutters, t.Col, false, true)

		-- Curved CSG Gold Trim Rim following this tier's bottom perimeter
		local rimBall = Instance.new("Part")
		rimBall.Shape = Enum.PartType.Ball
		rimBall.Size = t.Size + Vector3.new(0.32 * sc, 0.28 * sc, 0.32 * sc)
		rimBall.CFrame = shoulderCenter

		local rimBot = Instance.new("Part")
		rimBot.Size = Vector3.new(16, 10, 16)
		rimBot.CFrame = shoulderCenter * CFrame.new(0, t.TrimBotY - 5.0, 0)

		local rimTop = Instance.new("Part")
		rimTop.Size = Vector3.new(16, 10, 16)
		rimTop.CFrame = shoulderCenter * CFrame.new(0, t.TrimTopY + 5.0, 0)

		ctx:CSGSubtract(arm, string.format("PauldronTrimRim_%s_T%d", tag, idx), rimBall, { rimBot, rimTop }, pal.Accent, false, false)
	end

	-- Inner Collar Guard Wedge (thicker fortress lip on Tank!)
	ctx:Wedge(
		arm,
		"PauldronCollarWedge_" .. tag,
		Vector3.new(3.8 * sc, 1.25 * sc, 1.55 * sc),
		shoulderCenter * CFrame.new(-side * 2.15 * sc, 2.25 * sc, 0) * CFrame.Angles(0, math.rad(side * 90), 0),
		pal.Accent,
		false,
		false
	)

	-- Modular Top Pauldron Ornaments
	if ornament == "TwinSpikes" then
		ctx:PointedSpike(
			arm,
			"PauldronSpikeInner_" .. tag,
			0.95 * sc,
			2.65 * sc,
			0.85 * sc,
			shoulderCenter * CFrame.new(-side * 1.15 * sc, 2.25 * sc, -0.35) * CFrame.Angles(math.rad(-6), 0, math.rad(side * 12)),
			pal.Accent,
			false
		)
		ctx:PointedSpike(
			arm,
			"PauldronSpikeOuter_" .. tag,
			0.88 * sc,
			2.25 * sc,
			0.80 * sc,
			shoulderCenter * CFrame.new(side * 0.35 * sc, 2.18 * sc, 0.25) * CFrame.Angles(math.rad(6), 0, math.rad(-side * 8)),
			pal.Accent,
			false
		)
	elseif ornament == "WingFins" then
		ctx:Block(
			arm,
			"PauldronCrestPlate1_" .. tag,
			Vector3.new(2.8 * sc, 0.70, 4.4 * sc),
			shoulderCenter * CFrame.new(-side * 0.85 * sc, 2.55 * sc, 0.1) * CFrame.Angles(0, 0, math.rad(side * 18)),
			pal.Base,
			false,
			false
		)
		ctx:Block(
			arm,
			"PauldronCrestTrim1_" .. tag,
			Vector3.new(2.95 * sc, 0.28, 4.55 * sc),
			shoulderCenter * CFrame.new(-side * 0.85 * sc, 2.90 * sc, 0.1) * CFrame.Angles(0, 0, math.rad(side * 18)),
			pal.Accent,
			false,
			false
		)
		ctx:PointedSpike(
			arm,
			"PauldronWingFin_" .. tag,
			1.15 * sc,
			2.45 * sc,
			0.65 * sc,
			shoulderCenter * CFrame.new(-side * 0.35 * sc, 2.65 * sc, 0.35) * CFrame.Angles(math.rad(-14), 0, math.rad(-side * 16)),
			pal.Accent,
			false
		)
	elseif ornament == "HeavyRidge" then
		-- Fortress Juggernaut Stacked Shoulder Plates (Ref #4/#5 Heavy Tank Style!)
		ctx:Block(
			arm,
			"TankShoulderSlab1_" .. tag,
			Vector3.new(3.4 * sc, 0.92, 5.0 * sc),
			shoulderCenter * CFrame.new(-side * 0.80 * sc, 2.45 * sc, 0) * CFrame.Angles(0, 0, math.rad(side * 22)),
			pal.Base,
			false,
			true
		)
		ctx:Block(
			arm,
			"TankShoulderSlabTrim1_" .. tag,
			Vector3.new(3.55 * sc, 0.30, 5.15 * sc),
			shoulderCenter * CFrame.new(-side * 0.80 * sc, 2.92 * sc, 0) * CFrame.Angles(0, 0, math.rad(side * 22)),
			pal.Accent,
			false,
			false
		)
		ctx:Block(
			arm,
			"TankShoulderSlab2_" .. tag,
			Vector3.new(2.6 * sc, 0.78, 4.2 * sc),
			shoulderCenter * CFrame.new(-side * 1.15 * sc, 3.30 * sc, 0) * CFrame.Angles(0, 0, math.rad(side * 28)),
			pal.Dark,
			false,
			false
		)
		ctx:Wedge(
			arm,
			"TankShoulderRidgeCap_" .. tag,
			Vector3.new(4.2 * sc, 0.85, 1.55 * sc),
			shoulderCenter * CFrame.new(-side * 1.30 * sc, 3.82 * sc, 0) * CFrame.Angles(0, math.rad(side * 90), math.rad(side * 16)),
			pal.Accent,
			false,
			false
		)
	end

	-- Forearm Vambrace & Articulated Gauntlet (heavier & thicker on Tank!)
	local gScale = math.max(1.0, sc * 0.94)
	ctx:Cylinder(arm, "VambraceCuff_" .. tag, 2.65, 4.55 * gScale, 4.55 * gScale, CFrame.new(ax, 10.25, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Base, false, true)
	ctx:Cylinder(arm, "VambraceBandTop_" .. tag, 0.40, 4.74 * gScale, 4.74 * gScale, CFrame.new(ax, 11.45, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Cylinder(arm, "WristBandBot_" .. tag, 0.38, 4.70 * gScale, 4.70 * gScale, CFrame.new(ax, 9.00, 0) * CFrame.Angles(0, 0, math.rad(90)), pal.Accent, false, false)
	ctx:Wedge(
		arm,
		"GauntletFlare_" .. tag,
		Vector3.new(2.9 * gScale, 1.45, 0.95 * gScale),
		CFrame.new(ax + side * 2.25 * gScale, 10.35, 0) * CFrame.Angles(0, math.rad(-side * 90), 0),
		pal.Base,
		false,
		false
	)
	ctx:Block(arm, "GauntletHand_" .. tag, Vector3.new(4.05 * gScale, 1.50, 4.05 * gScale), CFrame.new(ax, 8.22, 0), pal.Base, false, false)
	ctx:Wedge(arm, "KnuckleGuard_" .. tag, Vector3.new(3.7 * gScale, 0.72, 1.30 * gScale), CFrame.new(ax, 7.72, -1.60 * gScale), pal.Accent, false, false)
	ctx:Block(arm, "GauntletFingers_" .. tag, Vector3.new(3.5 * gScale, 0.88, 1.40 * gScale), CFrame.new(ax, 7.65, -0.45 * gScale), pal.Dark, false, false)
end

return Shoulder
