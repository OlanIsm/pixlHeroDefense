--!strict
-- Client/LeaderPodiumAnimator.luau
-- Silky-smooth 60 FPS procedural idle animation & moving back ornaments for all giant Podium Leaders!
-- Drives cached-base Motor6D.C0 purely on the client (guaranteed never overwritten by Humanoid/Animator,
-- zero server CPU cost, zero network replication lag!):
--   • Heroic breathing torso rise/swell + regal head looking left/right & subtle nod
--   • Proud weapon-arm & elemental off-hand gentle breathing sway
--   • Counter-rotating 3D Runic Magic Circles / Golden Aura behind the back
--   • Graceful articulated Wingbeats + swaying royal Cape + orbiting floating elemental crystals!

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LeaderPodiumAnimator = {}

type JointRef = {
	Motor: Motor6D,
	BaseC0: CFrame,
}

type TrackedLeader = {
	Model: Model,
	Phase: number,
	RootJoint: JointRef?,
	Neck: JointRef?,
	RightShoulder: JointRef?,
	LeftShoulder: JointRef?,
	CapeMotor: JointRef?,
	BackRingOuterMotor: JointRef?,
	BackRingInnerMotor: JointRef?,
	LeftWingMotor: JointRef?,
	RightWingMotor: JointRef?,
	OrbitMotor: JointRef?,
	FloatOrbMotor: JointRef?,
}

local tracked: { [Model]: TrackedLeader } = {}

local function findJoint(model: Model, name: string): JointRef?
	local inst = model:FindFirstChild(name, true)
	if inst and inst:IsA("Motor6D") then
		return {
			Motor = inst,
			BaseC0 = inst.C0,
		}
	end
	return nil
end

local function registerLeaderModel(model: Model)
	if tracked[model] then return end
	if model:GetAttribute("IsAnimatedLeader") ~= true then return end

	-- Ensure ONLY HumanoidRootPart is anchored so Motor6D.C0 moves every limb & back ornament at 60 FPS!
	local hrp = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			if d == hrp then
				d.Anchored = true
			else
				d.Anchored = false
				d.CanCollide = false
				d.Massless = true
			end
		end
	end

	tracked[model] = {
		Model = model,
		Phase = (math.random() * math.pi * 2),
		RootJoint = findJoint(model, "RootJoint"),
		Neck = findJoint(model, "Neck"),
		RightShoulder = findJoint(model, "Right Shoulder"),
		LeftShoulder = findJoint(model, "Left Shoulder"),
		CapeMotor = findJoint(model, "CapeMotor"),
		BackRingOuterMotor = findJoint(model, "BackRingOuterMotor"),
		BackRingInnerMotor = findJoint(model, "BackRingInnerMotor"),
		LeftWingMotor = findJoint(model, "LeftWingMotor"),
		RightWingMotor = findJoint(model, "RightWingMotor"),
		OrbitMotor = findJoint(model, "OrbitMotor"),
		FloatOrbMotor = findJoint(model, "FloatOrbMotor"),
	}
end

local function scanExisting()
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("Model") and desc:GetAttribute("IsAnimatedLeader") == true then
			registerLeaderModel(desc)
		end
	end
end

function LeaderPodiumAnimator.Start()
	scanExisting()

	Workspace.DescendantAdded:Connect(function(inst)
		if inst:IsA("Model") then
			task.defer(function()
				if inst.Parent and inst:GetAttribute("IsAnimatedLeader") == true then
					registerLeaderModel(inst)
				end
			end)
		end
	end)

	Workspace.DescendantRemoving:Connect(function(inst)
		if inst:IsA("Model") and tracked[inst] then
			tracked[inst] = nil
		end
	end)

	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		for mdl, tr in pairs(tracked) do
			if not mdl.Parent then
				tracked[mdl] = nil
				continue
			end

			local t = now + tr.Phase
			local breath = math.sin(t * 2.15)
			local lookYaw = math.sin(t * 0.85)
			local sway = math.sin(t * 1.55)

			-- 1. Heroic Torso Breathing (subtle rise & confident chest tilt)
			if tr.RootJoint then
				tr.RootJoint.Motor.C0 = tr.RootJoint.BaseC0 * CFrame.new(0, breath * 0.14, 0) * CFrame.Angles(math.rad(breath * 1.8), 0, 0)
			end

			-- 2. Regal Slow Head Look Left/Right & Subtle Nod!
			if tr.Neck then
				tr.Neck.Motor.C0 = tr.Neck.BaseC0 * CFrame.Angles(math.rad(-breath * 2.5), math.rad(lookYaw * 11.5), math.rad(sway * 1.6))
			end

			-- 3. Weapon Arm & Elemental Off-Hand Breathing Motion
			if tr.RightShoulder then
				tr.RightShoulder.Motor.C0 = tr.RightShoulder.BaseC0 * CFrame.Angles(math.rad(breath * 3.8), 0, math.rad(-breath * 2.2))
			end
			if tr.LeftShoulder then
				tr.LeftShoulder.Motor.C0 = tr.LeftShoulder.BaseC0 * CFrame.Angles(math.rad(math.sin(t * 2.15 + 0.55) * 5.0), 0, math.rad(breath * 2.4))
			end

			-- 4. Flowing Cape Gentle Wind Sway
			if tr.CapeMotor then
				tr.CapeMotor.Motor.C0 = tr.CapeMotor.BaseC0 * CFrame.Angles(math.rad(3.2 + math.sin(t * 2.6) * 4.8), 0, math.rad(math.sin(t * 1.8) * 2.0))
			end

			-- 5. Counter-Rotating 3D Runic Magic Circles + Swirling Golden Aura Behind Back!
			if tr.BackRingOuterMotor then
				tr.BackRingOuterMotor.Motor.C0 = tr.BackRingOuterMotor.BaseC0 * CFrame.new(0, math.sin(t * 1.9) * 0.18, 0) * CFrame.Angles(0, 0, t * 0.65)
			end
			if tr.BackRingInnerMotor then
				tr.BackRingInnerMotor.Motor.C0 = tr.BackRingInnerMotor.BaseC0 * CFrame.new(0, math.sin(t * 1.9) * 0.18, 0) * CFrame.Angles(0, 0, -t * 1.15)
			end

			-- 6. Majestic Articulated Back Wingbeats!
			local wingFlap = math.sin(t * 2.25) * 11.0
			if tr.LeftWingMotor then
				tr.LeftWingMotor.Motor.C0 = tr.LeftWingMotor.BaseC0 * CFrame.Angles(0, math.rad(wingFlap), math.rad(-wingFlap * 0.25))
			end
			if tr.RightWingMotor then
				tr.RightWingMotor.Motor.C0 = tr.RightWingMotor.BaseC0 * CFrame.Angles(0, math.rad(-wingFlap), math.rad(wingFlap * 0.25))
			end

			-- 7. Orbiting Floating Elemental Crystals / Embers!
			if tr.OrbitMotor then
				tr.OrbitMotor.Motor.C0 = tr.OrbitMotor.BaseC0 * CFrame.new(0, math.sin(t * 2.4) * 0.25, 0) * CFrame.Angles(0, t * 0.90, 0)
			end

			-- 8. Floating Hand Elemental Orb / Fireball Hover & Spin!
			if tr.FloatOrbMotor then
				tr.FloatOrbMotor.Motor.C0 = tr.FloatOrbMotor.BaseC0 * CFrame.new(0, math.sin(t * 3.8) * 0.22, 0) * CFrame.Angles(0, t * 2.0, 0)
			end
		end
	end)
end

return LeaderPodiumAnimator
