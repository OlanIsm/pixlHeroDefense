--!strict
-- Client/LeaderPodiumAnimator.luau
-- Silky-smooth 60 FPS procedural idle animation & moving back ornaments for all giant Podium Leaders!
-- Drives Motor6D.Transform purely on the client (zero server CPU / zero network replication lag!):
--   • Heroic breathing torso rise/swell + regal head gaze
--   • Proud weapon-arm & elemental off-hand gentle breathing sway
--   • Counter-rotating 3D Runic Magic Circles / Halos behind the back
--   • Graceful articulated Wingbeats + swaying royal Cape + orbiting floating elemental crystals!

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LeaderPodiumAnimator = {}

type TrackedLeader = {
	Model: Model,
	Phase: number,
	RootJoint: Motor6D?,
	Neck: Motor6D?,
	RightShoulder: Motor6D?,
	LeftShoulder: Motor6D?,
	CapeMotor: Motor6D?,
	BackRingOuterMotor: Motor6D?,
	BackRingInnerMotor: Motor6D?,
	LeftWingMotor: Motor6D?,
	RightWingMotor: Motor6D?,
	OrbitMotor: Motor6D?,
	FloatOrbMotor: Motor6D?,
}

local tracked: { [Model]: TrackedLeader } = {}

local function findMotor(model: Model, name: string): Motor6D?
	local inst = model:FindFirstChild(name, true)
	if inst and inst:IsA("Motor6D") then
		return inst
	end
	return nil
end

local function registerLeaderModel(model: Model)
	if tracked[model] then return end
	if model:GetAttribute("IsAnimatedLeader") ~= true then return end

	-- Ensure ONLY HumanoidRootPart is anchored so Motor6D.Transform smoothly moves every limb & back ornament!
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
		RootJoint = findMotor(model, "RootJoint"),
		Neck = findMotor(model, "Neck"),
		RightShoulder = findMotor(model, "Right Shoulder"),
		LeftShoulder = findMotor(model, "Left Shoulder"),
		CapeMotor = findMotor(model, "CapeMotor"),
		BackRingOuterMotor = findMotor(model, "BackRingOuterMotor"),
		BackRingInnerMotor = findMotor(model, "BackRingInnerMotor"),
		LeftWingMotor = findMotor(model, "LeftWingMotor"),
		RightWingMotor = findMotor(model, "RightWingMotor"),
		OrbitMotor = findMotor(model, "OrbitMotor"),
		FloatOrbMotor = findMotor(model, "FloatOrbMotor"),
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
			local breathSlow = math.sin(t * 1.15)
			local sway = math.sin(t * 1.65)

			-- 1. Heroic Torso Breathing (subtle rise & confident chest tilt)
			if tr.RootJoint then
				tr.RootJoint.Transform = CFrame.new(0, breath * 0.09, 0) * CFrame.Angles(math.rad(breath * 1.8), 0, 0)
			end

			-- 2. Regal Slow Head Scan & Subtle Nod
			if tr.Neck then
				tr.Neck.Transform = CFrame.Angles(math.rad(-breath * 2.2), math.rad(breathSlow * 6.5), math.rad(sway * 1.4))
			end

			-- 3. Weapon Arm & Elemental Off-Hand Breathing Motion
			if tr.RightShoulder then
				tr.RightShoulder.Transform = CFrame.Angles(math.rad(breath * 3.6), 0, math.rad(-breath * 2.2))
			end
			if tr.LeftShoulder then
				tr.LeftShoulder.Transform = CFrame.Angles(math.rad(math.sin(t * 2.15 + 0.55) * 4.8), 0, math.rad(breath * 2.4))
			end

			-- 4. Flowing Cape Gentle Wind Sway
			if tr.CapeMotor then
				tr.CapeMotor.Transform = CFrame.Angles(math.rad(3.2 + math.sin(t * 2.6) * 4.5), 0, math.rad(math.sin(t * 1.8) * 1.8))
			end

			-- 5. Counter-Rotating 3D Runic Magic Circles Behind Back!
			if tr.BackRingOuterMotor then
				tr.BackRingOuterMotor.Transform = CFrame.new(0, math.sin(t * 1.9) * 0.14, 0) * CFrame.Angles(0, 0, t * 0.52)
			end
			if tr.BackRingInnerMotor then
				tr.BackRingInnerMotor.Transform = CFrame.new(0, math.sin(t * 1.9) * 0.14, 0) * CFrame.Angles(0, 0, -t * 0.92)
			end

			-- 6. Majestic Articulated Back Wingbeats!
			local wingFlap = math.sin(t * 2.25) * 10.5
			if tr.LeftWingMotor then
				tr.LeftWingMotor.Transform = CFrame.Angles(0, math.rad(wingFlap), math.rad(-wingFlap * 0.25))
			end
			if tr.RightWingMotor then
				tr.RightWingMotor.Transform = CFrame.Angles(0, math.rad(-wingFlap), math.rad(wingFlap * 0.25))
			end

			-- 7. Orbiting Floating Elemental Crystals / Embers!
			if tr.OrbitMotor then
				tr.OrbitMotor.Transform = CFrame.new(0, math.sin(t * 2.4) * 0.22, 0) * CFrame.Angles(0, t * 0.85, 0)
			end

			-- 8. Floating Hand Elemental Orb / Fireball Hover & Spin!
			if tr.FloatOrbMotor then
				tr.FloatOrbMotor.Transform = CFrame.new(0, math.sin(t * 3.8) * 0.18, 0) * CFrame.Angles(0, t * 1.8, 0)
			end
		end
	end)
end

return LeaderPodiumAnimator
