--!strict

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local HeroModels = require(Shared:WaitForChild("HeroModels"))
local Traits = require(Shared:WaitForChild("Traits"))
local Units = require(Shared:WaitForChild("Units"))
local WeaponModels = require(Shared:WaitForChild("WeaponModels"))

local FxController = require(script.Parent:WaitForChild("FxController"))
local SoundController = require(script.Parent:WaitForChild("SoundController"))

local HotbarController = {}

local localPlayer = Players.LocalPlayer
local mouse = localPlayer:GetMouse()

local currentProfile: any = nil
local activeSlot: number? = nil -- nil = none, 1 = Weapon (Fist), 2..6 = Hotbar Unit Instance
local lastPunchTime = 0
local swingComboIdx = 0
local isMouse1Held = false

local heldModel: Model? = nil
local heldAnimTrack: AnimationTrack? = nil
local swingAnimTrack: AnimationTrack? = nil
local selectedPlacedId: string? = nil

local R15_TOOL_HOLD_ANIM = "rbxassetid://507768375"
local R6_TOOL_HOLD_ANIM  = "rbxassetid://182393478"
local R15_SWING_ANIMS = { "rbxassetid://522635514", "rbxassetid://522638767" }
local R6_SWING_ANIMS  = { "rbxassetid://129967390", "rbxassetid://129967478" }

local onActiveSlotChanged: ((number?) -> ())? = nil
local onPlaceOnPlateCallback: ((instanceId: string, plateIndex: number) -> ())? = nil
local onMeleeAttackCallback: (() -> ())? = nil
local onSelectPlacedTroopCallback: ((placedId: string?) -> ())? = nil
local onToggleBackpackCallback: (() -> ())? = nil
local isHotbarAllowedCallback: (() -> boolean)? = nil
local isBackpackAllowedCallback: (() -> boolean)? = nil
local getAllowedPlateIndexCallback: (() -> number?)? = nil

-- ============================================================
-- GORGEOUS DASHED-PERIMETER ATTACK RADIUS RING (1:1 Reference!)
-- Translucent blue-grey filled circle + crisp bright white dashed border + inner foot ring!
-- ============================================================
type RadiusRingRig = {
	Folder: Folder,
	FillDisc: Part,
	InnerRingParts: { Part },
	DashParts: { Part },
	ConeLeftRay: Part,
	ConeRightRay: Part,
	ConeCenterRay: Part,
	ConeArcParts: { Part },
	ConeFillWedges: { WedgePart },
	Visible: boolean,
	ConeVisible: boolean,
	Radius: number,
	Center: Vector3,
}

local DASH_COUNT = 20
local INNER_SEG_COUNT = 16
local CONE_ARC_SEGS = 6
local CONE_FILL_SECTORS = 4 -- 4 sectors x 2 mirrored WedgeParts = 8 smooth wedge triangles forming a crisp pizza-slice cone!

local function createRadiusRingRig(): RadiusRingRig
	local folder = Instance.new("Folder")
	folder.Name = "TroopRadiusRingFX"
	folder.Parent = Workspace

	local fill = Instance.new("Part")
	fill.Name = "RadiusFill"
	fill.Shape = Enum.PartType.Cylinder
	fill.Anchored = true
	fill.CanCollide = false
	fill.CanQuery = false
	fill.CanTouch = false
	fill.CastShadow = false
	fill.Material = Enum.Material.SmoothPlastic
	fill.Color = Color3.fromRGB(168, 206, 232)
	fill.Transparency = 0.62
	fill.Size = Vector3.new(0.08, 20, 20)
	fill.CFrame = CFrame.new(0, -500, 0) * CFrame.Angles(0, 0, math.rad(90))
	fill.Parent = folder

	local dashes: { Part } = {}
	for i = 1, DASH_COUNT do
		local d = Instance.new("Part")
		d.Name = "Dash_" .. tostring(i)
		d.Anchored = true
		d.CanCollide = false
		d.CanQuery = false
		d.CanTouch = false
		d.CastShadow = false
		d.Material = Enum.Material.Neon
		d.Color = Color3.fromRGB(92, 246, 128)
		d.Transparency = 0.08
		d.Size = Vector3.new(2.2, 0.14, 0.42)
		d.CFrame = CFrame.new(0, -500, 0)
		d.Parent = folder
		table.insert(dashes, d)
	end

	local inner: { Part } = {}
	for i = 1, INNER_SEG_COUNT do
		local seg = Instance.new("Part")
		seg.Name = "InnerSeg_" .. tostring(i)
		seg.Anchored = true
		seg.CanCollide = false
		seg.CanQuery = false
		seg.CanTouch = false
		seg.CastShadow = false
		seg.Material = Enum.Material.Neon
		seg.Color = Color3.fromRGB(168, 255, 186)
		seg.Transparency = 0.18
		seg.Size = Vector3.new(1.0, 0.12, 0.22)
		seg.CFrame = CFrame.new(0, -500, 0)
		seg.Parent = folder
		table.insert(inner, seg)
	end

	-- Cone AoE Triangle Sector Parts (for Knight 52° & Wizard/Witch 84° AoE — hidden for Single-Target Archer/Crossbow!)
	local function makeConeBar(name: string, col: Color3, transp: number): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = col
		p.Transparency = transp
		p.Size = Vector3.new(0.28, 0.14, 10)
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = folder
		return p
	end

	local coneLeft = makeConeBar("ConeLeftRay", Color3.fromRGB(78, 255, 118), 0.04)
	local coneRight = makeConeBar("ConeRightRay", Color3.fromRGB(78, 255, 118), 0.04)
	local coneCenter = makeConeBar("ConeCenterRay", Color3.fromRGB(142, 255, 168), 0.26)

	local coneArcs: { Part } = {}
	for i = 1, CONE_ARC_SEGS do
		table.insert(coneArcs, makeConeBar("ConeArc_" .. tostring(i), Color3.fromRGB(78, 255, 118), 0.06))
	end

	local coneWedges: { WedgePart } = {}
	for i = 1, CONE_FILL_SECTORS * 2 do
		local w = Instance.new("WedgePart")
		w.Name = "ConeWedge_" .. tostring(i)
		w.Anchored = true
		w.CanCollide = false
		w.CanQuery = false
		w.CanTouch = false
		w.CastShadow = false
		w.Material = Enum.Material.Neon
		w.Color = Color3.fromRGB(68, 238, 112)
		w.Transparency = 0.66
		w.Size = Vector3.new(0.06, 2, 10)
		w.CFrame = CFrame.new(0, -500, 0)
		w.Parent = folder
		table.insert(coneWedges, w)
	end

	return {
		Folder = folder,
		FillDisc = fill,
		InnerRingParts = inner,
		DashParts = dashes,
		ConeLeftRay = coneLeft,
		ConeRightRay = coneRight,
		ConeCenterRay = coneCenter,
		ConeArcParts = coneArcs,
		ConeFillWedges = coneWedges,
		Visible = false,
		ConeVisible = false,
		Radius = 0,
		Center = Vector3.new(0, -500, 0),
	}
end

local radiusRig: RadiusRingRig? = nil
local ringBulkParts: { BasePart } = {}
local ringBulkCFrames: { CFrame } = {}
local lastSizedRadius = -1
local lastSizedConeDeg = -1
local hoverRayParams = RaycastParams.new()
hoverRayParams.FilterType = Enum.RaycastFilterType.Include

local function hideRadiusRing()
	if not radiusRig or not radiusRig.Visible then return end
	radiusRig.Visible = false
	radiusRig.ConeVisible = false
	local off = CFrame.new(0, -500, 0)
	table.clear(ringBulkParts)
	table.clear(ringBulkCFrames)
	table.insert(ringBulkParts, radiusRig.FillDisc)
	table.insert(ringBulkCFrames, off * CFrame.Angles(0, 0, math.rad(90)))
	for _, d in ipairs(radiusRig.DashParts) do
		table.insert(ringBulkParts, d)
		table.insert(ringBulkCFrames, off)
	end
	for _, s in ipairs(radiusRig.InnerRingParts) do
		table.insert(ringBulkParts, s)
		table.insert(ringBulkCFrames, off)
	end
	table.insert(ringBulkParts, radiusRig.ConeLeftRay); table.insert(ringBulkCFrames, off)
	table.insert(ringBulkParts, radiusRig.ConeRightRay); table.insert(ringBulkCFrames, off)
	table.insert(ringBulkParts, radiusRig.ConeCenterRay); table.insert(ringBulkCFrames, off)
	for _, a in ipairs(radiusRig.ConeArcParts) do
		table.insert(ringBulkParts, a); table.insert(ringBulkCFrames, off)
	end
	for _, w in ipairs(radiusRig.ConeFillWedges) do
		table.insert(ringBulkParts, w); table.insert(ringBulkCFrames, off)
	end
	Workspace:BulkMoveTo(ringBulkParts, ringBulkCFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function updateRadiusRing(center: Vector3, radius: number, spinRad: number, coneDeg: number?, facingDir: Vector3?)
	if not radiusRig then
		radiusRig = createRadiusRingRig()
		lastSizedRadius = -1
		lastSizedConeDeg = -1
	end
	local rig = radiusRig :: RadiusRingRig
	rig.Visible = true
	rig.Radius = radius
	rig.Center = center

	local cDeg = coneDeg or 0
	local showCone = cDeg > 1
	local y = center.Y + 0.10
	local radiusChanged = (math.abs(radius - lastSizedRadius) > 0.01)
	local coneChanged = (math.abs(cDeg - lastSizedConeDeg) > 0.1)

	if radiusChanged or (showCone and coneChanged) then
		lastSizedRadius = radius
		if showCone then
			lastSizedConeDeg = cDeg
		end
		local diam = radius * 2
		rig.FillDisc.Size = Vector3.new(0.08, diam, diam)
		local circumference = 2 * math.pi * radius
		local dashLen = math.clamp((circumference / DASH_COUNT) * 0.56, 1.4, 5.2)
		local dashThick = math.clamp(radius * 0.024, 0.34, 0.65)
		local dashSize = Vector3.new(dashLen, 0.14, dashThick)
		for _, d in ipairs(rig.DashParts) do
			d.Size = dashSize
		end
		local innerR = 2.4
		local innerSegLen = (2 * math.pi * innerR) / INNER_SEG_COUNT + 0.06
		local innerSize = Vector3.new(innerSegLen, 0.12, 0.22)
		for _, s in ipairs(rig.InnerRingParts) do
			s.Size = innerSize
		end

		if showCone then
			local halfRad = math.rad(cDeg * 0.5)
			local rayThick = math.clamp(radius * 0.014, 0.24, 0.44)
			rig.ConeLeftRay.Size = Vector3.new(rayThick, 0.15, radius)
			rig.ConeRightRay.Size = Vector3.new(rayThick, 0.15, radius)
			rig.ConeCenterRay.Size = Vector3.new(rayThick * 0.72, 0.13, radius)

			local arcChord = 2 * radius * math.sin(halfRad / CONE_ARC_SEGS) + 0.14
			local arcSize = Vector3.new(arcChord, 0.15, rayThick)
			for _, a in ipairs(rig.ConeArcParts) do
				a.Size = arcSize
			end

			local sectorHalfRad = halfRad / CONE_FILL_SECTORS
			local halfW = radius * math.sin(sectorHalfRad)
			local legLen = radius * math.cos(sectorHalfRad)
			local wedgeSize = Vector3.new(0.06, math.max(0.2, halfW), math.max(0.5, legLen))
			for _, w in ipairs(rig.ConeFillWedges) do
				w.Size = wedgeSize
			end
		end
	end

	-- Batch ALL ring + cone parts into a SINGLE BulkMoveTo call!
	table.clear(ringBulkParts)
	table.clear(ringBulkCFrames)
	local idx = 1
	ringBulkParts[idx] = rig.FillDisc
	ringBulkCFrames[idx] = CFrame.new(center.X, y, center.Z) * CFrame.Angles(0, 0, math.rad(90))

	for i, d in ipairs(rig.DashParts) do
		local ang = spinRad + ((i - 1) / DASH_COUNT) * math.pi * 2
		local px = center.X + math.cos(ang) * radius
		local pz = center.Z + math.sin(ang) * radius
		idx += 1
		ringBulkParts[idx] = d
		ringBulkCFrames[idx] = CFrame.new(px, y + 0.05, pz) * CFrame.Angles(0, -ang + math.pi * 0.5, 0)
	end

	local innerR = 2.4
	for i, s in ipairs(rig.InnerRingParts) do
		local ang = ((i - 1) / INNER_SEG_COUNT) * math.pi * 2
		local px = center.X + math.cos(ang) * innerR
		local pz = center.Z + math.sin(ang) * innerR
		idx += 1
		ringBulkParts[idx] = s
		ringBulkCFrames[idx] = CFrame.new(px, y + 0.06, pz) * CFrame.Angles(0, -ang + math.pi * 0.5, 0)
	end

	if showCone then
		rig.ConeVisible = true
		local flatDir = if facingDir then Vector3.new(facingDir.X, 0, facingDir.Z) else Vector3.new(0, 0, -1)
		if flatDir.Magnitude < 0.01 then flatDir = Vector3.new(0, 0, -1) else flatDir = flatDir.Unit end
		local origin = Vector3.new(center.X, y + 0.12, center.Z)
		local baseCF = CFrame.lookAt(origin, origin + flatDir)
		local halfRad = math.rad(cDeg * 0.5)

		-- Sharp V border rays & center energy line pointing straight to the hero's feet!
		idx += 1; ringBulkParts[idx] = rig.ConeLeftRay
		ringBulkCFrames[idx] = baseCF * CFrame.Angles(0, halfRad, 0) * CFrame.new(0, 0, -radius * 0.5)
		idx += 1; ringBulkParts[idx] = rig.ConeRightRay
		ringBulkCFrames[idx] = baseCF * CFrame.Angles(0, -halfRad, 0) * CFrame.new(0, 0, -radius * 0.5)
		idx += 1; ringBulkParts[idx] = rig.ConeCenterRay
		ringBulkCFrames[idx] = baseCF * CFrame.new(0, -0.01, -radius * 0.5)

		-- Outer curved arc border connecting the V rays!
		for i, arcPart in ipairs(rig.ConeArcParts) do
			local a = -halfRad + ((i - 0.5) / CONE_ARC_SEGS) * (halfRad * 2)
			idx += 1
			ringBulkParts[idx] = arcPart
			ringBulkCFrames[idx] = baseCF * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -radius)
		end

		-- Smooth translucent glowing green wedge fill slices narrowing straight into the character!
		local sectorHalfRad = halfRad / CONE_FILL_SECTORS
		local halfW = radius * math.sin(sectorHalfRad)
		local legLen = radius * math.cos(sectorHalfRad)
		local wIdx = 0
		for s = 1, CONE_FILL_SECTORS do
			local midAng = -halfRad + ((s - 0.5) / CONE_FILL_SECTORS) * (halfRad * 2)
			local sectorCF = baseCF * CFrame.Angles(0, midAng, 0) * CFrame.new(0, -0.03, -legLen * 0.5)

			wIdx += 1
			idx += 1
			ringBulkParts[idx] = rig.ConeFillWedges[wIdx]
			ringBulkCFrames[idx] = sectorCF * CFrame.new(halfW * 0.5, 0, 0) * CFrame.Angles(0, math.rad(180), math.rad(90))

			wIdx += 1
			idx += 1
			ringBulkParts[idx] = rig.ConeFillWedges[wIdx]
			ringBulkCFrames[idx] = sectorCF * CFrame.new(-halfW * 0.5, 0, 0) * CFrame.Angles(0, math.rad(180), math.rad(-90))
		end
	elseif rig.ConeVisible then
		rig.ConeVisible = false
		local off = CFrame.new(0, -500, 0)
		idx += 1; ringBulkParts[idx] = rig.ConeLeftRay; ringBulkCFrames[idx] = off
		idx += 1; ringBulkParts[idx] = rig.ConeRightRay; ringBulkCFrames[idx] = off
		idx += 1; ringBulkParts[idx] = rig.ConeCenterRay; ringBulkCFrames[idx] = off
		for _, a in ipairs(rig.ConeArcParts) do
			idx += 1; ringBulkParts[idx] = a; ringBulkCFrames[idx] = off
		end
		for _, w in ipairs(rig.ConeFillWedges) do
			idx += 1; ringBulkParts[idx] = w; ringBulkCFrames[idx] = off
		end
	end

	Workspace:BulkMoveTo(ringBulkParts, ringBulkCFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- ============================================================
-- HELPERS
-- ============================================================
local function getMyPlot(): Folder?
	local pid = localPlayer:GetAttribute("AssignedPlotId")
	if type(pid) ~= "number" then return nil end
	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local pf = if plots then plots:FindFirstChild("Plot_" .. tostring(pid)) else nil
	return if pf and pf:IsA("Folder") then pf else nil
end

local function lookupInventoryInstance(instanceId: string): { InstanceId: string, UnitId: string, Level: number }?
	if not currentProfile or type(currentProfile.InventoryUnits) ~= "table" then return nil end
	for _, inst in ipairs(currentProfile.InventoryUnits) do
		if inst.InstanceId == instanceId then
			return inst
		end
	end
	return nil
end

local function lookupPlacedEntry(placedId: string): any?
	if not currentProfile or type(currentProfile.PlacedUnits) ~= "table" then return nil end
	for _, pe in ipairs(currentProfile.PlacedUnits) do
		if pe.Id == placedId then
			return pe
		end
	end
	return nil
end

function HotbarController.GetSelectedInstance(): { InstanceId: string, UnitId: string, Level: number }?
	if not activeSlot or activeSlot <= 1 or not currentProfile then return nil end
	local hbIds = currentProfile.HotbarIds or {}
	local iid = hbIds[activeSlot - 1]
	if type(iid) ~= "string" then return nil end
	return lookupInventoryInstance(iid)
end

function HotbarController.ClearSelectedPlacedTroop()
	selectedPlacedId = nil
end

local function getOccupiedPlateSet(): { [number]: boolean }
	local set: { [number]: boolean } = {}
	if currentProfile and type(currentProfile.PlacedUnits) == "table" then
		for _, pe in ipairs(currentProfile.PlacedUnits) do
			if type(pe.PlateIndex) == "number" then
				set[pe.PlateIndex] = true
			end
		end
	end
	return set
end

local function clearHeldVisual()
	if heldAnimTrack then
		pcall(function()
			heldAnimTrack:Stop(0.12)
			heldAnimTrack:Destroy()
		end)
		heldAnimTrack = nil
	end
	if heldModel then
		heldModel:Destroy()
		heldModel = nil
	end
end

-- Update all bright-green plate [E] prompts on the player's own plot!
local function refreshPlatePrompts()
	local plot = getMyPlot()
	if not plot then return end
	local tdArena = plot:FindFirstChild("TDArena")
	local pads = if tdArena then tdArena:FindFirstChild("TowerPads") else nil
	if not pads then return end

	local heldInst = HotbarController.GetSelectedInstance()
	local heldDef = if heldInst then Units.ById[heldInst.UnitId] else nil
	local occupied = getOccupiedPlateSet()
	local forcedPlateIdx = if getAllowedPlateIndexCallback then getAllowedPlateIndexCallback() else nil

	for _, pad in ipairs(pads:GetChildren()) do
		local core = pad:FindFirstChild("PadCore")
		local prompt = if core then core:FindFirstChild("PlacePlatePrompt") else nil
		if prompt and prompt:IsA("ProximityPrompt") then
			local pIdx = pad:GetAttribute("PlateIndex")
			local isOccupied = type(pIdx) == "number" and occupied[pIdx] == true
			local plateAllowed = (forcedPlateIdx == nil) or (pIdx == forcedPlateIdx)
			if heldDef and not isOccupied and plateAllowed then
				prompt.Enabled = true
				prompt.ActionText = "Place " .. heldDef.Name
				prompt.ObjectText = string.format("Lv.%d [%s]", heldInst.Level, heldDef.Rarity)
			else
				prompt.Enabled = false
			end
		end
	end
end

-- Avatar holds the 3D miniature classic-stud hero cleanly out in front with native ToolNone right-arm raise!
local function attachHeldUnitToAvatar(unitId: string, instanceId: string)
	clearHeldVisual()
	local char = localPlayer.Character
	if not char then return end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or char:FindFirstChild("HumanoidRootPart")
	if not hand or not hand:IsA("BasePart") then return end

	local isR15 = (hand.Name == "RightHand")
	local isR6 = (hand.Name == "Right Arm")

	-- Play native Roblox ToolNone animation (Action priority) so the right arm stays cleanly raised during Idle, Walk & Sprint!
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = if hum then hum:FindFirstChildOfClass("Animator") else nil
	if hum and not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end
	if animator then
		local anim = Instance.new("Animation")
		anim.AnimationId = if isR15 then R15_TOOL_HOLD_ANIM else R6_TOOL_HOLD_ANIM
		local ok, track = pcall(function()
			return (animator :: Animator):LoadAnimation(anim)
		end)
		anim:Destroy()
		if ok and track then
			track.Priority = Enum.AnimationPriority.Action
			track.Looped = true
			track:Play(0.10)
			heldAnimTrack = track
		end
	end

	local hero = HeroModels.BuildCharacter(unitId, Vector3.zero)
	hero.Name = "AvatarHeldUnit"
	hero:SetAttribute("InstanceId", instanceId)
	-- Strip nested Humanoid & Motor6Ds before attaching miniature hero inside the player's Character!
	for _, d in ipairs(hero:GetDescendants()) do
		if d:IsA("Humanoid") or d:IsA("Motor6D") or d:IsA("WeldConstraint") then
			d:Destroy()
		end
	end
	pcall(function()
		-- Scale RELATIVE to current model scale (our 4x-baked HeroTemplates have GetScale() == 0.25!)
		hero:ScaleTo(hero:GetScale() * 0.42)
	end)

	local root = hero.PrimaryPart
	if not root then
		hero:Destroy()
		return
	end
	root.Transparency = 1

	-- Compute exact pivot-to-feet height so the miniature hero stands upright cleanly ON TOP of the avatar's hand!
	local bbCF, bbSize = hero:GetBoundingBox()
	local bottomY = bbCF.Position.Y - bbSize.Y * 0.5
	local pivotToFeet = math.clamp(hero:GetPivot().Position.Y - bottomY, 0.2, 2.2)

	local holdC0: CFrame
	if isR15 then
		holdC0 = CFrame.new(0, -0.35, -0.52) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, pivotToFeet, 0)
	elseif isR6 then
		holdC0 = CFrame.new(0, -1.05, -0.52) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, pivotToFeet, 0)
	else
		holdC0 = CFrame.new(1.3, 0.2 + pivotToFeet, -2.0)
	end

	-- 1) Pivot ENTIRE hero directly onto the hand BEFORE unanchoring or creating welds (never spawns at origin!)
	hero:PivotTo(hand.CFrame * holdC0)

	-- 2) Rigidly weld all child parts to root while anchored at exact pose
	local parts: { BasePart } = {}
	for _, d in ipairs(hero:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			d.CastShadow = false
			table.insert(parts, d)
			if d ~= root then
				local w = Instance.new("WeldConstraint")
				w.Part0 = root
				w.Part1 = d
				w.Parent = d
			end
		end
	end

	-- 3) Connect hand -> root with Motor6D (exact C0 frame stays upright as ToolNone lifts the arm!)
	local handJoint = Instance.new("Motor6D")
	handJoint.Name = "HeroHandJoint"
	handJoint.Part0 = hand
	handJoint.Part1 = root
	handJoint.C0 = holdC0
	handJoint.C1 = CFrame.identity
	handJoint.Parent = root

	-- 4) Parent to character FIRST, then unanchor all parts cleanly!
	hero.Parent = char
	for _, p in ipairs(parts) do
		p.Anchored = false
	end
	heldModel = hero
end

-- Attach a crisp 3D Classic-Stud Weapon (Sword / Greatsword / Battleaxe / Scythe) directly into the player's Right Hand!
-- Positioned cleanly at hand.CFrame * holdC0 BEFORE welding with WeldConstraints (100% bulletproof on modern R15 AnimationConstraint & R6!)
local function attachHeldWeaponToAvatar(weaponId: string)
	clearHeldVisual()
	local wDef = Constants.WEAPONS[weaponId]
	if not wDef or wDef.Shape == "Fist" then return end
	local char = localPlayer.Character
	if not char then return end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	if not hand or not hand:IsA("BasePart") then return end

	local isR15 = (hand.Name == "RightHand")
	local mdl = WeaponModels.Build(weaponId)
	if not mdl or not mdl.PrimaryPart then return end
	mdl.Name = "AvatarHeldWeapon"

	-- Play native ToolNone hold animation so right arm stays naturally raised holding the blade out in front!
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = if hum then hum:FindFirstChildOfClass("Animator") else nil
	if hum and not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end
	if animator then
		local anim = Instance.new("Animation")
		anim.AnimationId = if isR15 then R15_TOOL_HOLD_ANIM else R6_TOOL_HOLD_ANIM
		local ok, track = pcall(function()
			return (animator :: Animator):LoadAnimation(anim)
		end)
		anim:Destroy()
		if ok and track then
			track.Priority = Enum.AnimationPriority.Action
			track.Looped = true
			track:Play(0.08)
			heldAnimTrack = track
		end
	end

	-- Position the ENTIRE weapon cleanly at the player's hand BEFORE welding so zero offset or void fall can ever happen!
	local grip = mdl.PrimaryPart
	local holdC0 = if isR15
		then CFrame.new(0, -0.18, -0.12) * CFrame.Angles(math.rad(-82), 0, 0)
		else CFrame.new(0, -0.95, -0.18) * CFrame.Angles(math.rad(-82), 0, 0)
	local targetGripCF = hand.CFrame * holdC0
	mdl:PivotTo(targetGripCF)

	local parts: { BasePart } = {}
	for _, d in ipairs(mdl:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			d.CastShadow = false
			table.insert(parts, d)
			if d ~= grip then
				local w = Instance.new("WeldConstraint")
				w.Part0 = grip
				w.Part1 = d
				w.Parent = d
			end
		end
	end

	local handWeld = Instance.new("WeldConstraint")
	handWeld.Name = "WeaponHandWeld"
	handWeld.Part0 = hand
	handWeld.Part1 = grip
	handWeld.Parent = grip

	mdl.Parent = char
	for _, p in ipairs(parts) do
		p.Anchored = false
	end
	heldModel = mdl
end

local function playFistPunch()
	local wId = if currentProfile then (currentProfile.WeaponId or Constants.STARTER_WEAPON) else Constants.STARTER_WEAPON
	local wDef = Constants.WEAPONS[wId] or Constants.WEAPONS.Fist
	local now = os.clock()
	if now - lastPunchTime < (wDef.Cooldown or 0.36) then return end
	lastPunchTime = now
	swingComboIdx = (swingComboIdx % 2) + 1

	SoundController.PlayPunch()
	if onMeleeAttackCallback then
		onMeleeAttackCallback()
	end

	local char = localPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not char or not hrp or not hrp:IsA("BasePart") then return end

	-- Play crisp alternating 2-hit R15 / R6 Weapon Swing Animation on Avatar!
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = if hum then hum:FindFirstChildOfClass("Animator") else nil
	if hum and not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end
	if animator then
		local isR15 = (char:FindFirstChild("RightHand") ~= nil)
		local animList = if isR15 then R15_SWING_ANIMS else R6_SWING_ANIMS
		local anim = Instance.new("Animation")
		anim.AnimationId = animList[swingComboIdx]
		local ok, track = pcall(function()
			return (animator :: Animator):LoadAnimation(anim)
		end)
		anim:Destroy()
		if ok and track then
			if swingAnimTrack then
				pcall(function() swingAnimTrack:Stop(0.04) end)
			end
			track.Priority = Enum.AnimationPriority.Action2
			track.Looped = false
			track:Play(0.04, 1, 1.45)
			swingAnimTrack = track
		end
	end

	if wDef.Shape ~= "Fist" then
		-- Burst weapon's elemental aura sparks right on swing!
		if heldModel and heldModel.Parent then
			for _, d in ipairs(heldModel:GetDescendants()) do
				if d:IsA("ParticleEmitter") then
					d:Emit(if d.Name == "WeaponAuraSparks" then 10 else 6)
				end
			end
		end

		-- Launch instant 0ms-latency 3D Anime Crescent Slash right in front of the player!
		local fromPos = hrp.Position + Vector3.new(0, 1.15, 0) + hrp.CFrame.LookVector * 1.4
		local slashDist = math.clamp((wDef.Range or 18) * 0.72, 10, 22)
		local toPos = fromPos + hrp.CFrame.LookVector * slashDist
		local slashCol = (wDef :: any).AuraColor or wDef.Accent or Color3.fromRGB(255, 255, 255)
		FxController.PlayProjectile(fromPos, toPos, slashCol, 0, nil, "Swing")
		return
	end

	local hitPos = hrp.Position + hrp.CFrame.LookVector * 3.8 + Vector3.new(0, 0.5, 0)
	local burst = Instance.new("Part")
	burst.Name = "PunchImpactFX"
	burst.Anchored = true; burst.CanCollide = false; burst.CanQuery = false; burst.CastShadow = false
	burst.Shape = Enum.PartType.Ball
	burst.Material = Enum.Material.SmoothPlastic
	burst.Color = Color3.fromRGB(255, 242, 168)
	burst.Transparency = 0.25
	burst.Size = Vector3.new(0.8, 0.8, 0.8)
	burst.Position = hitPos
	burst.Parent = Workspace

	TweenService:Create(burst, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(3.2, 3.2, 3.2),
		Transparency = 1,
	}):Play()
	Debris:AddItem(burst, 0.22)
end

-- Raycast mouse against player's PlacedUnits to detect hover / click on deployed troops!
local function findPlacedTroopAtScreenPos(screenPos: Vector2, isTouchTap: boolean?): (Model?, string?)
	local plot = getMyPlot()
	if not plot then return nil, nil end
	local placedFolder = plot:FindFirstChild("PlacedUnits")
	if not placedFolder or #placedFolder:GetChildren() == 0 then return nil, nil end
	local cam = Workspace.CurrentCamera
	if not cam then return nil, nil end

	local unitRay = cam:ScreenPointToRay(screenPos.X, screenPos.Y)
	hoverRayParams.FilterDescendantsInstances = { placedFolder }

	local hit = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 240, hoverRayParams)
	if hit and hit.Instance then
		local cur: Instance? = hit.Instance
		while cur and cur.Parent ~= placedFolder do
			cur = cur.Parent
		end
		if cur and cur:IsA("Model") then
			return cur, cur.Name
		end
	end

	-- Mobile touch forgiveness: if a finger tap lands right beside a thin hero model, snap to the nearest troop within 48px!
	if isTouchTap then
		local bestModel: Model? = nil
		local bestDist = 48
		for _, child in ipairs(placedFolder:GetChildren()) do
			if child:IsA("Model") then
				local worldCenter = child:GetPivot().Position + Vector3.new(0, 2.2, 0)
				local screenPt, onScreen = cam:WorldToScreenPoint(worldCenter)
				if onScreen and screenPt.Z > 0 and screenPt.Z < 240 then
					local d = (Vector2.new(screenPt.X, screenPt.Y) - screenPos).Magnitude
					if d < bestDist then
						bestDist = d
						bestModel = child
					end
				end
			end
		end
		if bestModel then
			return bestModel, bestModel.Name
		end
	end

	return nil, nil
end

local function findHoveredPlacedTroop(): (Model?, string?)
	return findPlacedTroopAtScreenPos(Vector2.new(mouse.X, mouse.Y), false)
end

function HotbarController.SelectSlot(slotIndex: number?)
	if slotIndex ~= nil and isHotbarAllowedCallback and not isHotbarAllowedCallback() then
		return
	end
	if slotIndex ~= nil and slotIndex == activeSlot then
		slotIndex = nil
	end

	if slotIndex and slotIndex > 1 then
		local hbIds = if currentProfile then (currentProfile.HotbarIds or {}) else {}
		local iid = hbIds[slotIndex - 1]
		if type(iid) ~= "string" or not lookupInventoryInstance(iid) then
			slotIndex = nil
		end
	end

	activeSlot = slotIndex
	clearHeldVisual()

	if activeSlot == 1 then
		local wId = if currentProfile then (currentProfile.WeaponId or Constants.STARTER_WEAPON) else Constants.STARTER_WEAPON
		attachHeldWeaponToAvatar(wId)
	elseif activeSlot and activeSlot > 1 then
		-- Close troop inspector when switching to hold a hero
		if selectedPlacedId then
			selectedPlacedId = nil
			if onSelectPlacedTroopCallback then onSelectPlacedTroopCallback(nil) end
		end
		local inst = HotbarController.GetSelectedInstance()
		if inst then
			attachHeldUnitToAvatar(inst.UnitId, inst.InstanceId)
		end
	end

	refreshPlatePrompts()
	if onActiveSlotChanged then
		onActiveSlotChanged(activeSlot)
	end
end

function HotbarController.Render(profile: any)
	currentProfile = profile
	if activeSlot == 1 then
		local wId = profile.WeaponId or Constants.STARTER_WEAPON
		if wId == "Fist" then
			if heldModel and heldModel.Name == "AvatarHeldWeapon" then
				clearHeldVisual()
			end
		elseif not heldModel or heldModel:GetAttribute("WeaponId") ~= wId then
			attachHeldWeaponToAvatar(wId)
		end
	elseif activeSlot and activeSlot > 1 then
		local inst = HotbarController.GetSelectedInstance()
		if not inst then
			HotbarController.SelectSlot(nil)
		elseif not heldModel or heldModel:GetAttribute("InstanceId") ~= inst.InstanceId then
			attachHeldUnitToAvatar(inst.UnitId, inst.InstanceId)
		end
	end
	if selectedPlacedId and not lookupPlacedEntry(selectedPlacedId) then
		selectedPlacedId = nil
		if onSelectPlacedTroopCallback then onSelectPlacedTroopCallback(nil) end
	end
	refreshPlatePrompts()
end

function HotbarController.Start(callbacks: {
	OnActiveSlotChanged: ((number?) -> ())?,
	OnPlaceOnPlate: ((instanceId: string, plateIndex: number) -> ())?,
	OnMeleeAttack: (() -> ())?,
	OnSelectPlacedTroop: ((placedId: string?) -> ())?,
	OnToggleBackpack: (() -> ())?,
	IsHotbarAllowed: (() -> boolean)?,
	IsBackpackAllowed: (() -> boolean)?,
	GetAllowedPlateIndex: (() -> number?)?,
})
	onActiveSlotChanged = callbacks.OnActiveSlotChanged
	onPlaceOnPlateCallback = callbacks.OnPlaceOnPlate
	onMeleeAttackCallback = callbacks.OnMeleeAttack
	onSelectPlacedTroopCallback = callbacks.OnSelectPlacedTroop
	onToggleBackpackCallback = callbacks.OnToggleBackpack
	isHotbarAllowedCallback = callbacks.IsHotbarAllowed
	isBackpackAllowedCallback = callbacks.IsBackpackAllowed
	getAllowedPlateIndexCallback = callbacks.GetAllowedPlateIndex

	localPlayer.CharacterAdded:Connect(function()
		task.wait(0.25)
		local inst = HotbarController.GetSelectedInstance()
		if inst then
			attachHeldUnitToAvatar(inst.UnitId, inst.InstanceId)
		end
	end)

	-- Override arm Transform during Slot 1 Weapon swing (Fist punch OR Sword/Axe/Scythe slash!)
	RunService.Stepped:Connect(function()
		local isSwinging = (activeSlot == 1 and (os.clock() - lastPunchTime) < 0.24)
		if not isSwinging then return end

		local char = localPlayer.Character
		if not char then return end

		-- Crisp forward punch animation on Fist click!
		local a = (os.clock() - lastPunchTime) / 0.22
		local pitch = math.sin(a * math.pi) * 98
		local rUpper = char:FindFirstChild("RightUpperArm")
		local rShoulder = if rUpper then rUpper:FindFirstChild("RightShoulder") else nil
		if rShoulder and rShoulder:IsA("Motor6D") then
			rShoulder.Transform = CFrame.Angles(math.rad(pitch), 0, 0)
		else
			local torso = char:FindFirstChild("Torso")
			local r6Shoulder = if torso then torso:FindFirstChild("Right Shoulder") else nil
			if r6Shoulder and r6Shoulder:IsA("Motor6D") then
				r6Shoulder.Transform = CFrame.Angles(0, 0, math.rad(pitch))
			end
		end
	end)

	-- Press [E] on any empty Bright-Green Plate while holding a Hero -> Instant Deploy!
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, triggerPlayer: Player)
		if triggerPlayer ~= localPlayer then return end
		if prompt.Name ~= "PlacePlatePrompt" then return end
		local myPid = localPlayer:GetAttribute("AssignedPlotId")
		local promptPid = prompt:GetAttribute("PlotId")
		local plateIdx = prompt:GetAttribute("PlateIndex")
		if myPid ~= promptPid or type(plateIdx) ~= "number" then return end

		local inst = HotbarController.GetSelectedInstance()
		if inst and onPlaceOnPlateCallback then
			SoundController.PlayBuy()
			onPlaceOnPlateCallback(inst.InstanceId, plateIdx)
			HotbarController.SelectSlot(nil)
		end
	end)

	local KEY_TO_SLOT: { [Enum.KeyCode]: number } = {
		[Enum.KeyCode.One] = 1,
		[Enum.KeyCode.Two] = 2,
		[Enum.KeyCode.Three] = 3,
		[Enum.KeyCode.Four] = 4,
		[Enum.KeyCode.Five] = 5,
		[Enum.KeyCode.Six] = 6,
	}

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local slotIdx = KEY_TO_SLOT[input.KeyCode]
			if slotIdx then
				if isHotbarAllowedCallback and not isHotbarAllowedCallback() then
					return
				end
				SoundController.PlayClick()
				HotbarController.SelectSlot(slotIdx)
			elseif input.KeyCode == Enum.KeyCode.G then
				if isBackpackAllowedCallback and not isBackpackAllowedCallback() then
					return
				end
				SoundController.PlayClick()
				if onToggleBackpackCallback then
					onToggleBackpackCallback()
				end
			elseif input.KeyCode == Enum.KeyCode.Q and activeSlot ~= nil then
				SoundController.PlayClose()
				HotbarController.SelectSlot(nil)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			isMouse1Held = true
			if activeSlot == 1 then
				playFistPunch()
			elseif activeSlot == nil then
				-- Click any deployed troop to open Right-Side Stats & Upgrade Inspector!
				local _, hoveredId = findHoveredPlacedTroop()
				if hoveredId then
					SoundController.PlayClick()
					selectedPlacedId = hoveredId
					if onSelectPlacedTroopCallback then
						onSelectPlacedTroopCallback(hoveredId)
					end
				elseif selectedPlacedId then
					selectedPlacedId = nil
					if onSelectPlacedTroopCallback then
						onSelectPlacedTroopCallback(nil)
					end
				end
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			isMouse1Held = false
		end
	end)

	-- Mobile / Touch support: clean tap in world (ignores camera drags & UI taps!) opens Right-Side Troop Upgrade Inspector!
	UserInputService.TouchTapInWorld:Connect(function(touchPositions: { Vector2 }, processedByUI: boolean)
		if processedByUI then return end
		if activeSlot == 1 then
			playFistPunch()
			return
		end
		if activeSlot ~= nil then return end

		local tapPos = touchPositions[1]
		if not tapPos then return end

		local _, tappedId = findPlacedTroopAtScreenPos(tapPos, true)
		if tappedId then
			SoundController.PlayClick()
			selectedPlacedId = tappedId
			if onSelectPlacedTroopCallback then
				onSelectPlacedTroopCallback(tappedId)
			end
		elseif selectedPlacedId then
			selectedPlacedId = nil
			if onSelectPlacedTroopCallback then
				onSelectPlacedTroopCallback(nil)
			end
		end
	end)

	-- RenderStepped: Drive the gorgeous Dashed-Perimeter Attack Radius Ring for:
	-- 1) Nearest empty Green Plate while holding a Hero
	-- 2) Hovered deployed Troop under mouse cursor
	-- 3) Currently clicked/selected deployed Troop
	local lastPromptScan = 0
	local lastHoverScan = 0
	local cachedHoverMdl: Model? = nil
	local cachedHoverId: string? = nil

	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		-- Hold Left-Click auto-swing while Weapon (Slot 1) is equipped!
		if isMouse1Held and activeSlot == 1 then
			playFistPunch()
		end
		if now - lastPromptScan > 0.35 then
			lastPromptScan = now
			refreshPlatePrompts()
		end

		local spinRad = now * 0.28

		-- Priority 1: Holding a Hero -> show THAT Hero's exact Attack Range!
		-- Snaps onto an empty Green Plate when standing right next to it (<= 12 studs); otherwise centers around the held Hero!
		local heldInst = HotbarController.GetSelectedInstance()
		if heldInst then
			local stats = Traits.ApplyToStats(Units.GetStatsAtLevel(heldInst.UnitId, heldInst.Level or 1), heldInst.TraitId)
			local char = localPlayer.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			if hrp and hrp:IsA("BasePart") then
				local ringCenter = Vector3.new(hrp.Position.X, hrp.Position.Y - 2.95, hrp.Position.Z)
				local plot = getMyPlot()
				local tdArena = if plot then plot:FindFirstChild("TDArena") else nil
				local pads = if tdArena then tdArena:FindFirstChild("TowerPads") else nil
				if pads then
					local occupied = getOccupiedPlateSet()
					local bestDist = 12.0
					for _, pad in ipairs(pads:GetChildren()) do
						local pIdx = pad:GetAttribute("PlateIndex")
						if type(pIdx) == "number" and not occupied[pIdx] then
							local core = pad:FindFirstChild("PadCore")
							if core and core:IsA("BasePart") then
								local d = (core.Position - hrp.Position).Magnitude
								if d < bestDist then
									bestDist = d
									ringCenter = Vector3.new(core.Position.X, core.Position.Y + core.Size.Y * 0.5, core.Position.Z)
								end
							end
						end
					end
				end
				local coneDeg = HeroModels.GetAttackConeDeg(heldInst.UnitId)
				updateRadiusRing(ringCenter, stats.Range, spinRad, coneDeg, hrp.CFrame.LookVector)
				return
			end
			hideRadiusRing()
			return
		end

		-- Priority 2: Hovering mouse over any deployed Troop on your plot (throttled to 20Hz!)
		if now - lastHoverScan >= 0.05 then
			lastHoverScan = now
			cachedHoverMdl, cachedHoverId = findHoveredPlacedTroop()
		end
		local targetMdl: Model? = if cachedHoverMdl and cachedHoverMdl.Parent then cachedHoverMdl else nil
		local targetId: string? = if targetMdl then cachedHoverId else nil

		-- Priority 3: Currently clicked/selected deployed Troop!
		if not targetMdl and selectedPlacedId then
			local plot = getMyPlot()
			local pf = if plot then plot:FindFirstChild("PlacedUnits") else nil
			local found = if pf then pf:FindFirstChild(selectedPlacedId) else nil
			if found and found:IsA("Model") then
				targetMdl = found
				targetId = selectedPlacedId
			end
		end

		if targetMdl and targetId then
			local entry = lookupPlacedEntry(targetId)
			local uId = (if entry then entry.UnitId else targetMdl:GetAttribute("UnitId")) :: string?
			local uLvl = (if entry then entry.Level else targetMdl:GetAttribute("Level")) :: number?
			if type(uId) == "string" then
				local stats = Traits.ApplyToStats(Units.GetStatsAtLevel(uId, uLvl or 1), if entry then entry.TraitId else nil)
				local bbCF, bbSize = targetMdl:GetBoundingBox()
				local groundPos = Vector3.new(bbCF.Position.X, bbCF.Position.Y - bbSize.Y * 0.5, bbCF.Position.Z)
				local coneDeg = HeroModels.GetAttackConeDeg(uId)
				updateRadiusRing(groundPos, stats.Range, spinRad, coneDeg, targetMdl:GetPivot().LookVector)
				return
			end
		end

		hideRadiusRing()
	end)
end

return HotbarController
