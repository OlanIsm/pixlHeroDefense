--!strict
-- HeroKit/Rig.luau
-- Core 4x Master R6 Rig, Classic PBR Stud MaterialVariant Manager, CSG & Non-Block Primitives,
-- WeldConstraint + Motor6D Posing, and Model:ScaleTo(0.25) with 100% consistent 0.25-stud density.

local GeometryService = game:GetService("GeometryService")
local MaterialService = game:GetService("MaterialService")

local Rig = {}

local STUD_COLOR_MAP = "rbxassetid://78561505969133"
local STUD_NORMAL_MAP = "rbxassetid://118017137625525"
local STUD_ROUGHNESS_MAP = "rbxassetid://137789665252639"

Rig.MV_4X = "HeroStuds_4x"
Rig.MV_025X = "HeroStuds_025x"

export type PoseConfig = {
	RootJoint: CFrame?,
	Neck: CFrame?,
	RightShoulder: CFrame?,
	LeftShoulder: CFrame?,
	RightHip: CFrame?,
	LeftHip: CFrame?,
}

export type ContextOptions = {
	ApplyScale025: boolean?,
	WidthScale: number?, -- 1.0 = standard Knight, 1.2 = Tank juggernaut, 0.88 = slim Archer/Witch
	DepthScale: number?, -- 1.0 = standard, 1.15 = Tank
	ArmX: number?,       -- override arm center X (default 6.3 * WidthScale)
	LegX: number?,       -- override leg center X (default 2.05 * WidthScale)
}

export type RigContext = {
	Model: Model,
	Humanoid: Humanoid,
	HRP: Part,
	Torso: Part,
	Head: Part,
	RightArm: Part,
	LeftArm: Part,
	RightLeg: Part,
	LeftLeg: Part,
	WidthScale: number,
	DepthScale: number,
	ArmX: number,
	LegX: number,
	ApplyScale025: boolean,
	ActiveMV: string,
	LimbBuckets: { [BasePart]: { BasePart } },
	ParticleEmitters: { ParticleEmitter },
	PostScaleCallbacks: { () -> () },
	Register: (self: RigContext, limb: BasePart, part: BasePart) -> (),
	Block: (self: RigContext, limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?) -> Part,
	Cylinder: (self: RigContext, limb: BasePart, name: string, heightAxis: number, diamY: number, diamZ: number, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?) -> Part,
	Wedge: (self: RigContext, limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?) -> WedgePart,
	CornerWedge: (self: RigContext, limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?) -> CornerWedgePart,
	PointedSpike: (self: RigContext, limb: BasePart, name: string, widthX: number, heightY: number, thickZ: number, baseCF: CFrame, col: Color3, isNeon: boolean?) -> (),
	CSGSubtract: (self: RigContext, limb: BasePart, name: string, mainPart: BasePart, cutters: { BasePart }, col: Color3, isNeon: boolean?, shadow: boolean?) -> BasePart,
	OnPostScale: (self: RigContext, fn: () -> ()) -> (),
	Finalize: (self: RigContext, poses: PoseConfig?, basePosition: Vector3?, facingYawDeg: number?) -> Model,
}

function Rig.EnsureStudMaterials()
	local function ensureOne(name: string, studsPerTile: number)
		local existing = MaterialService:FindFirstChild(name)
		if existing and existing:IsA("MaterialVariant") then
			-- Already baked in MaterialService: NEVER write BaseMaterial/ColorMap at runtime (Plugin-only capability!)
			return
		end
		-- Only runs in Studio Edit / Plugin context when baking fresh materials
		pcall(function()
			if existing then
				existing:Destroy()
			end
			local mv = Instance.new("MaterialVariant")
			mv.Name = name
			mv.BaseMaterial = Enum.Material.Plastic
			mv.ColorMap = STUD_COLOR_MAP
			mv.NormalMap = STUD_NORMAL_MAP
			mv.RoughnessMap = STUD_ROUGHNESS_MAP
			mv.MaterialPattern = Enum.MaterialPattern.Regular
			mv.StudsPerTile = studsPerTile
			mv.Parent = MaterialService
		end)
	end
	ensureOne(Rig.MV_4X, 1.0)
	ensureOne(Rig.MV_025X, 0.25)
end

function Rig.StylePart(p: BasePart, color: Color3, isNeon: boolean?, castShadow: boolean?, activeMV: string)
	p.Color = color
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.Massless = true
	p.CastShadow = if castShadow == nil then true else castShadow
	if p:IsA("UnionOperation") then
		p.UsePartColor = true
	end
	if isNeon then
		p.Material = Enum.Material.Neon
		p.MaterialVariant = ""
		p.CastShadow = false
	else
		p.Material = Enum.Material.Plastic
		p.MaterialVariant = activeMV
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Inlet
		p.FrontSurface = Enum.SurfaceType.Studs
		p.BackSurface = Enum.SurfaceType.Studs
		p.LeftSurface = Enum.SurfaceType.Studs
		p.RightSurface = Enum.SurfaceType.Studs
	end
end

function Rig.CreateContext(modelName: string, darkColor: Color3, optsOrScale: (boolean | ContextOptions)?): RigContext
	Rig.EnsureStudMaterials()
	local opts: ContextOptions = if typeof(optsOrScale) == "table"
		then optsOrScale
		else { ApplyScale025 = if optsOrScale ~= nil then optsOrScale :: boolean else true }

	local doScale = if opts.ApplyScale025 ~= nil then opts.ApplyScale025 else true
	local wScale = opts.WidthScale or 1.0
	local dScale = opts.DepthScale or 1.0
	local armX = opts.ArmX or (6.3 * wScale)
	local legX = opts.LegX or (2.05 * wScale)
	local activeMV = Rig.MV_4X

	local model = Instance.new("Model")
	model.Name = modelName

	local humanoid = Instance.new("Humanoid")
	humanoid.Name = "Humanoid"
	humanoid.RigType = Enum.HumanoidRigType.R6
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false
	humanoid.Parent = model

	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = Vector3.new(8.0 * wScale, 8.0, 4.0 * dScale)
	hrp.CFrame = CFrame.new(0, 12.0, 0)
	hrp.Transparency = 1
	hrp.Anchored = true
	hrp.CanCollide = false
	hrp.CanTouch = false
	hrp.CanQuery = false
	hrp.Massless = true
	hrp.Parent = model
	model.PrimaryPart = hrp

	local torso = Instance.new("Part")
	torso.Name = "Torso"
	torso.Size = Vector3.new(8.0 * wScale, 8.0, 4.0 * dScale)
	torso.CFrame = CFrame.new(0, 12.0, 0)
	Rig.StylePart(torso, darkColor, false, true, activeMV)
	torso.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Cylinder
	head.Size = Vector3.new(4.8, 4.8, 4.8)
	head.CFrame = CFrame.new(0, 18.6, 0) * CFrame.Angles(0, 0, math.rad(90))
	Rig.StylePart(head, darkColor, false, false, activeMV)
	head.Transparency = 1
	head.Parent = model

	local rightArm = Instance.new("Part")
	rightArm.Name = "Right Arm"
	rightArm.Size = Vector3.new(3.1 * math.max(1.0, wScale * 0.96), 7.2, 3.1 * math.max(1.0, dScale * 0.96))
	rightArm.CFrame = CFrame.new(armX, 11.6, 0)
	Rig.StylePart(rightArm, darkColor, false, true, activeMV)
	rightArm.Parent = model

	local leftArm = Instance.new("Part")
	leftArm.Name = "Left Arm"
	leftArm.Size = Vector3.new(3.1 * math.max(1.0, wScale * 0.96), 7.2, 3.1 * math.max(1.0, dScale * 0.96))
	leftArm.CFrame = CFrame.new(-armX, 11.6, 0)
	Rig.StylePart(leftArm, darkColor, false, true, activeMV)
	leftArm.Parent = model

	local rightLeg = Instance.new("Part")
	rightLeg.Name = "Right Leg"
	rightLeg.Size = Vector3.new(3.8 * wScale, 8.0, 3.8 * dScale)
	rightLeg.CFrame = CFrame.new(legX, 4.0, 0)
	Rig.StylePart(rightLeg, darkColor, false, true, activeMV)
	rightLeg.Parent = model

	local leftLeg = Instance.new("Part")
	leftLeg.Name = "Left Leg"
	leftLeg.Size = Vector3.new(3.8 * wScale, 8.0, 3.8 * dScale)
	leftLeg.CFrame = CFrame.new(-legX, 4.0, 0)
	Rig.StylePart(leftLeg, darkColor, false, true, activeMV)
	leftLeg.Parent = model

	local ctx = {} :: any
	ctx.Model = model
	ctx.Humanoid = humanoid
	ctx.HRP = hrp
	ctx.Torso = torso
	ctx.Head = head
	ctx.RightArm = rightArm
	ctx.LeftArm = leftArm
	ctx.RightLeg = rightLeg
	ctx.LeftLeg = leftLeg
	ctx.WidthScale = wScale
	ctx.DepthScale = dScale
	ctx.ArmX = armX
	ctx.LegX = legX
	ctx.ApplyScale025 = doScale
	ctx.ActiveMV = activeMV
	ctx.LimbBuckets = {}
	ctx.ParticleEmitters = {}
	ctx.PostScaleCallbacks = {}

	function ctx:OnPostScale(fn: () -> ())
		table.insert(self.PostScaleCallbacks, fn)
	end

	function ctx:Register(limb: BasePart, part: BasePart)
		if not self.LimbBuckets[limb] then
			self.LimbBuckets[limb] = {}
		end
		table.insert(self.LimbBuckets[limb], part)
	end

	function ctx:Block(limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		Rig.StylePart(p, col, isNeon, shadow, self.ActiveMV)
		p.Parent = self.Model
		self:Register(limb, p)
		return p
	end

	function ctx:Cylinder(limb: BasePart, name: string, heightAxis: number, diamY: number, diamZ: number, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(heightAxis, diamY, diamZ)
		p.CFrame = cf
		Rig.StylePart(p, col, isNeon, shadow, self.ActiveMV)
		p.Parent = self.Model
		self:Register(limb, p)
		return p
	end

	function ctx:Wedge(limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?): WedgePart
		local p = Instance.new("WedgePart")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		Rig.StylePart(p, col, isNeon, shadow, self.ActiveMV)
		p.Parent = self.Model
		self:Register(limb, p)
		return p
	end

	function ctx:CornerWedge(limb: BasePart, name: string, size: Vector3, cf: CFrame, col: Color3, isNeon: boolean?, shadow: boolean?): CornerWedgePart
		local p = Instance.new("CornerWedgePart")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		Rig.StylePart(p, col, isNeon, shadow, self.ActiveMV)
		p.Parent = self.Model
		self:Register(limb, p)
		return p
	end

	function ctx:PointedSpike(limb: BasePart, name: string, widthX: number, heightY: number, thickZ: number, baseCF: CFrame, col: Color3, isNeon: boolean?)
		local hw = widthX * 0.5
		self:Wedge(
			limb,
			name .. "_L",
			Vector3.new(thickZ, heightY, hw),
			baseCF * CFrame.new(-hw * 0.5, heightY * 0.5, 0) * CFrame.Angles(0, math.rad(90), 0),
			col,
			isNeon,
			false
		)
		self:Wedge(
			limb,
			name .. "_R",
			Vector3.new(thickZ, heightY, hw),
			baseCF * CFrame.new(hw * 0.5, heightY * 0.5, 0) * CFrame.Angles(0, math.rad(-90), 0),
			col,
			isNeon,
			false
		)
	end

	function ctx:CSGSubtract(limb: BasePart, name: string, mainPart: BasePart, cutters: { BasePart }, col: Color3, isNeon: boolean?, shadow: boolean?): BasePart
		local ok, results = pcall(function()
			return GeometryService:SubtractAsync(mainPart, cutters)
		end)
		for _, c in ipairs(cutters) do
			c:Destroy()
		end
		if ok and results and results[1] then
			mainPart:Destroy()
			local u = results[1]
			u.Name = name
			Rig.StylePart(u, col, isNeon, shadow, self.ActiveMV)
			u.Parent = self.Model
			self:Register(limb, u)
			return u
		else
			mainPart.Name = name
			Rig.StylePart(mainPart, col, isNeon, shadow, self.ActiveMV)
			mainPart.Parent = self.Model
			self:Register(limb, mainPart)
			return mainPart
		end
	end

	function ctx:Finalize(poses: PoseConfig?, basePosition: Vector3?, facingYawDeg: number?, attackAnim: string?): Model
		self.Model:SetAttribute("AttackAnim", attackAnim or "Swing")
		-- Tag RightArm & LeftArm parts with ArmGroup attribute so FxController animates anchored heroes smoothly!
		self.RightArm:SetAttribute("ArmGroup", "Right")
		self.LeftArm:SetAttribute("ArmGroup", "Left")
		for limb, parts in pairs(self.LimbBuckets) do
			local armTag = if limb == self.RightArm then "Right" elseif limb == self.LeftArm then "Left" else nil
			for _, p in ipairs(parts) do
				if armTag then
					p:SetAttribute("ArmGroup", armTag)
				end
				local wc = Instance.new("WeldConstraint")
				wc.Name = "Weld_" .. p.Name
				wc.Part0 = limb
				wc.Part1 = p
				wc.Parent = p
				p.Anchored = false
				p.Massless = true
				p.CanCollide = false
			end
		end

		local function makeMotor6D(name: string, part0: BasePart, part1: BasePart, pivotWorld: Vector3, poseAngles: CFrame?): Motor6D
			local m = Instance.new("Motor6D")
			m.Name = name
			m.Part0 = part0
			m.Part1 = part1
			local jointCF = CFrame.new(pivotWorld)
			m.C0 = part0.CFrame:ToObjectSpace(jointCF) * (poseAngles or CFrame.identity)
			m.C1 = part1.CFrame:ToObjectSpace(jointCF)
			m.Parent = part0
			return m
		end

		local pCfg = poses or {}
		makeMotor6D("RootJoint", self.HRP, self.Torso, Vector3.new(0, 12.0, 0), pCfg.RootJoint)
		makeMotor6D("Neck", self.Torso, self.Head, Vector3.new(0, 16.0, 0), pCfg.Neck)
		makeMotor6D("Right Shoulder", self.Torso, self.RightArm, Vector3.new(self.ArmX, 14.4, 0), pCfg.RightShoulder)
		makeMotor6D("Left Shoulder", self.Torso, self.LeftArm, Vector3.new(-self.ArmX, 14.4, 0), pCfg.LeftShoulder)
		makeMotor6D("Right Hip", self.Torso, self.RightLeg, Vector3.new(self.LegX, 8.0, 0), pCfg.RightHip)
		makeMotor6D("Left Hip", self.Torso, self.LeftLeg, Vector3.new(-self.LegX, 8.0, 0), pCfg.LeftHip)

		self.Torso.Anchored = false
		self.Head.Anchored = false
		self.RightArm.Anchored = false
		self.LeftArm.Anchored = false
		self.RightLeg.Anchored = false
		self.LeftLeg.Anchored = false

		for _, m in ipairs(self.Model:GetDescendants()) do
			if m:IsA("Motor6D") and m.Part0 and m.Part1 then
				local p0 = m.Part0
				local p1 = m.Part1
				local oldLimbCF = p1.CFrame
				local newLimbCF = p0.CFrame * m.C0 * m.C1:Inverse()
				p1.CFrame = newLimbCF
				local bucket = self.LimbBuckets[p1]
				if bucket then
					for _, childPart in ipairs(bucket) do
						local rel = oldLimbCF:ToObjectSpace(childPart.CFrame)
						childPart.CFrame = newLimbCF * rel
					end
				end
			end
		end

		if self.ApplyScale025 then
			self.Model:ScaleTo(0.25)
			for _, d in ipairs(self.Model:GetDescendants()) do
				if d:IsA("BasePart") and d.Material == Enum.Material.Plastic and d.MaterialVariant ~= "" then
					d.MaterialVariant = Rig.MV_025X
				end
			end
			for _, pe in ipairs(self.ParticleEmitters) do
				pe.Speed = NumberRange.new(pe.Speed.Min * 0.25, pe.Speed.Max * 0.25)
			end
		end

		local scaleFactor = if self.ApplyScale025 then 0.25 else 1.0
		-- Store exact shoulder pivot offsets relative to HumanoidRootPart (HRP center is at Y=12.0, shoulders at Y=14.4 -> +2.4 * scale!)
		self.Model:SetAttribute("RightShoulderLocal", Vector3.new(self.ArmX, 2.4, 0) * scaleFactor)
		self.Model:SetAttribute("LeftShoulderLocal", Vector3.new(-self.ArmX, 2.4, 0) * scaleFactor)

		local targetFloor = basePosition or Vector3.zero
		local yawRad = math.rad(facingYawDeg or 0)
		self.Model:PivotTo(CFrame.new(targetFloor + Vector3.new(0, 12.0 * scaleFactor, 0)) * CFrame.Angles(0, yawRad, 0))

		-- Execute any post-scale callbacks (e.g. attaching Creator Store VFX Auras at true 1x world scale!)
		for _, fn in ipairs(self.PostScaleCallbacks) do
			fn()
		end

		local function enforceNoCollide()
			for _, d in ipairs(self.Model:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Massless = true
					d.CanCollide = false
				end
			end
		end
		enforceNoCollide()
		self.Model.AncestryChanged:Connect(function()
			task.defer(enforceNoCollide)
		end)
		self.Humanoid.StateChanged:Connect(enforceNoCollide)

		return self.Model
	end

	return ctx :: RigContext
end

return Rig
