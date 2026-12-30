--!strict

-- Silent Opening Movie Cutscene for First-Time Players (ZERO Text!)
-- Waits for LoadingScreenDone (whether player waited 100% OR clicked SKIP!) so the movie ALWAYS plays from Frame 1!
-- Full Multi-Joint Procedural Rigging (R15 & R6, Animator stripped so 100% expressive, zero stiffness!):
--   Act 1 (0.0s -> 2.1s): Establishing shot of player's Plot Gate + Bridge + Sacred Tree (slow dolly push-in!)
--   Act 2 (2.1s -> 2.9s): Avatar tumbles & flails out of the sky -> THUD + bounce + "Ketiplek" ragdoll splat flat on ground!
--   Act 3A (2.9s -> 4.6s): Lies sprawled & splayed in pain, groans/twitches, pulls arms inward to brace!
--   Act 3B (4.6s -> 7.2s): Pushes up into crouched hands-on-ground kneel pose -> strains -> slowly rises upright!
--   Act 4 (7.2s -> 10.9s): Camera glides smoothly into First-Person Avatar POV -> looks Left & Right across empty plot -> centers forward!
--   Exit  (10.9s -> 11.4s): Letterbox bars slide smoothly away & hands off cleanly into the Strict Tutorial!

local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local IntroCutsceneController = {}

local WIND_GAG_IMAGE = "rbxassetid://104526030911937" -- assets/icons/mustveBeenTheWind.png

local localPlayer = Players.LocalPlayer
local isPlaying = false
local hasPlayedThisSession = false

local function easeInOutCubic(t: number): number
	if t < 0.5 then
		return 4 * t * t * t
	end
	local f = -2 * t + 2
	return 1 - (f * f * f) / 2
end

local function easeOutCubic(t: number): number
	local f = 1 - t
	return 1 - f * f * f
end

local function easeInQuad(t: number): number
	return t * t
end

-- C2-continuous quintic smootherstep (zero velocity AND zero acceleration jumps between camera keyframes!)
local function smootherstep(t: number): number
	local x = math.clamp(t, 0, 1)
	return x * x * x * (x * (x * 6 - 15) + 10)
end

local function lerpNum(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function getMyPlot(): Folder?
	local pid = localPlayer:GetAttribute("AssignedPlotId")
	if type(pid) ~= "number" then return nil end
	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local pf = if plots then plots:FindFirstChild("Plot_" .. tostring(pid)) else nil
	return if pf and pf:IsA("Folder") then pf else nil
end

-- Spawn crisp stud-themed ground dust burst + expanding impact ring when avatar slams into courtyard!
local function spawnLandingImpactFx(fxFolder: Folder, floorPos: Vector3)
	local ring = Instance.new("Part")
	ring.Name = "LandingImpactRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring.Material = Enum.Material.SmoothPlastic
	ring.Color = Color3.fromRGB(232, 236, 245)
	ring.Transparency = 0.22
	ring.Size = Vector3.new(0.24, 2.4, 2.4)
	ring.CFrame = CFrame.new(floorPos + Vector3.new(0, 0.16, 0)) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = fxFolder

	TweenService:Create(ring, TweenInfo.new(0.58, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.08, 15.0, 15.0),
		Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.68)

	for i = 1, 12 do
		local ang = (i / 12) * math.pi * 2 + (math.random() - 0.5) * 0.32
		local puff = Instance.new("Part")
		puff.Name = "DustPuff_" .. tostring(i)
		puff.Anchored = true
		puff.CanCollide = false
		puff.CanQuery = false
		puff.CanTouch = false
		puff.CastShadow = false
		puff.Material = Enum.Material.SmoothPlastic
		puff.Color = if i % 2 == 0 then Color3.fromRGB(228, 232, 242) else Color3.fromRGB(186, 192, 206)
		puff.Transparency = 0.16
		local s0 = 0.8 + math.random() * 0.5
		puff.Size = Vector3.new(s0, s0, s0)
		puff.CFrame = CFrame.new(floorPos + Vector3.new(math.cos(ang) * 0.9, 0.45, math.sin(ang) * 0.9))
			* CFrame.Angles(math.random() * 3, math.random() * 3, math.random() * 3)
		puff.Parent = fxFolder

		local dist = 3.5 + math.random() * 3.2
		local dest = floorPos + Vector3.new(math.cos(ang) * dist, 1.0 + math.random() * 1.5, math.sin(ang) * dist)
		TweenService:Create(puff, TweenInfo.new(0.58 + math.random() * 0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(dest) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6),
			Size = Vector3.new(0.15, 0.15, 0.15),
			Transparency = 1,
		}):Play()
		Debris:AddItem(puff, 1.0)
	end
end

-- Full-body Procedural Rig Pose (all angles in degrees for crystal-clear choreography!)
type RigPose = {
	WaistPitch: number,   -- + bends chest forward, - arches back
	WaistYaw: number,     -- + twists chest left
	WaistRoll: number,    -- + leans chest left
	HeadPitch: number,    -- + looks up, - looks down
	HeadYaw: number,      -- + turns head left, - turns right
	HeadRoll: number,     -- + tilts head left
	RArmPitch: number,    -- + swings right arm forward/up
	RArmYaw: number,      -- + twists right upper arm
	RArmRoll: number,     -- + splays right arm OUTWARD right
	RElbow: number,       -- + bends right elbow forward
	LArmPitch: number,    -- + swings left arm forward/up
	LArmYaw: number,      -- + twists left upper arm
	LArmRoll: number,     -- + splays left arm OUTWARD left
	LElbow: number,       -- + bends left elbow forward
	RLegPitch: number,    -- + swings right thigh forward (crouch/sit)
	RLegRoll: number,     -- + splays right thigh OUTWARD right
	RKnee: number,        -- + bends right knee backward (natural knee bend!)
	LLegPitch: number,    -- + swings left thigh forward (crouch/sit)
	LLegRoll: number,     -- + splays left thigh OUTWARD left
	LKnee: number,        -- + bends left knee backward (natural knee bend!)
}

local POSE_NEUTRAL: RigPose = {
	WaistPitch = 0, WaistYaw = 0, WaistRoll = 0,
	HeadPitch = 0, HeadYaw = 0, HeadRoll = 0,
	RArmPitch = 0, RArmYaw = 0, RArmRoll = 4, RElbow = 6,
	LArmPitch = 0, LArmYaw = 0, LArmRoll = 4, LElbow = 6,
	RLegPitch = 0, RLegRoll = 2, RKnee = 0,
	LLegPitch = 0, LLegRoll = 2, LKnee = 0,
}

-- POSE 1: "KETIPLEK" SPLAT POSE (EXACT Image 3: splayed flat, right forearm bent UP, left forearm bent DOWN, left leg kicked way out!)
local POSE_KETIPLEK: RigPose = {
	WaistPitch = -4, WaistYaw = 8, WaistRoll = 6,
	HeadPitch = -14, HeadYaw = 62, HeadRoll = 16,
	-- Right arm splayed outward right & forearm bent UPWARD beside head!
	RArmPitch = 0, RArmYaw = -90, RArmRoll = 88, RElbow = 95,
	-- Left arm splayed outward left & forearm bent DOWNWARD!
	LArmPitch = 0, LArmYaw = -90, LArmRoll = 88, LElbow = 95,
	-- Right leg splayed diagonally back-right
	RLegPitch = -10, RLegRoll = 38, RKnee = 32,
	-- Left leg kicked way out to the side!
	LLegPitch = 16, LLegRoll = 72, LKnee = 42,
}

-- POSE 2: WINCING IN PAIN (curls slightly, right arm pulls inward toward head/shoulder, head grimaces!)
local POSE_WINCE: RigPose = {
	WaistPitch = 16, WaistYaw = -8, WaistRoll = -10,
	HeadPitch = -24, HeadYaw = 34, HeadRoll = -18,
	RArmPitch = 96, RArmYaw = -24, RArmRoll = 24, RElbow = 108,
	LArmPitch = 50, LArmYaw = 24, LArmRoll = 58, LElbow = 68,
	RLegPitch = 30, RLegRoll = 24, RKnee = 60,
	LLegPitch = 46, LLegRoll = 36, LKnee = 78,
}

-- POSE 3: CROUCHED HANDS-ON-GROUND PUSH-UP (EXACT Image 4: hands planted flush on floor outside bent knees, torso hunched low!)
local POSE_CROUCH_PUSHUP: RigPose = {
	WaistPitch = 42, WaistYaw = 0, WaistRoll = 0,
	HeadPitch = -28, HeadYaw = 4, HeadRoll = 0,
	-- Both arms angled downward & slightly outward bracing squarely on the floor beside the feet!
	RArmPitch = 34, RArmYaw = 0, RArmRoll = 28, RElbow = 10,
	LArmPitch = 34, LArmYaw = 0, LArmRoll = 28, LElbow = 10,
	-- Both legs deeply crouched underneath torso!
	RLegPitch = 106, RLegRoll = 14, RKnee = 118,
	LLegPitch = 98, LLegRoll = 14, LKnee = 110,
}

-- POSE 4: MID-RISE STRAIN (lifting off hands, knees half-straightening, torso still hunched slightly!)
local POSE_MID_RISE: RigPose = {
	WaistPitch = 22, WaistYaw = -4, WaistRoll = 3,
	HeadPitch = -14, HeadYaw = -6, HeadRoll = 0,
	RArmPitch = 32, RArmYaw = 0, RArmRoll = 16, RElbow = 28,
	LArmPitch = 28, LArmYaw = 0, LArmRoll = 14, LElbow = 24,
	RLegPitch = 48, RLegRoll = 8, RKnee = 58,
	LLegPitch = 38, LLegRoll = 8, LKnee = 46,
}

local function lerpPose(a: RigPose, b: RigPose, t: number): RigPose
	return {
		WaistPitch = lerpNum(a.WaistPitch, b.WaistPitch, t),
		WaistYaw = lerpNum(a.WaistYaw, b.WaistYaw, t),
		WaistRoll = lerpNum(a.WaistRoll, b.WaistRoll, t),
		HeadPitch = lerpNum(a.HeadPitch, b.HeadPitch, t),
		HeadYaw = lerpNum(a.HeadYaw, b.HeadYaw, t),
		HeadRoll = lerpNum(a.HeadRoll, b.HeadRoll, t),
		RArmPitch = lerpNum(a.RArmPitch, b.RArmPitch, t),
		RArmYaw = lerpNum(a.RArmYaw, b.RArmYaw, t),
		RArmRoll = lerpNum(a.RArmRoll, b.RArmRoll, t),
		RElbow = lerpNum(a.RElbow, b.RElbow, t),
		LArmPitch = lerpNum(a.LArmPitch, b.LArmPitch, t),
		LArmYaw = lerpNum(a.LArmYaw, b.LArmYaw, t),
		LArmRoll = lerpNum(a.LArmRoll, b.LArmRoll, t),
		LElbow = lerpNum(a.LElbow, b.LElbow, t),
		RLegPitch = lerpNum(a.RLegPitch, b.RLegPitch, t),
		RLegRoll = lerpNum(a.RLegRoll, b.RLegRoll, t),
		RKnee = lerpNum(a.RKnee, b.RKnee, t),
		LLegPitch = lerpNum(a.LLegPitch, b.LLegPitch, t),
		LLegRoll = lerpNum(a.LLegRoll, b.LLegRoll, t),
		LKnee = lerpNum(a.LKnee, b.LKnee, t),
	}
end

-- Build a clean visual-only clone of the local player's avatar (Animator stripped -> 100% responsive R15 & R6 joints!)
local function createActorClone(realChar: Model, parent: Instance): (Model?, BasePart?, { [string]: { Motor: Motor6D, BaseC0: CFrame } }, boolean)
	local prevArch = realChar.Archivable
	realChar.Archivable = true
	local ok, cloned = pcall(function()
		return realChar:Clone()
	end)
	realChar.Archivable = prevArch
	if not ok or not cloned or not cloned:IsA("Model") then
		return nil, nil, {}, false
	end

	cloned.Name = "IntroCutsceneActor"
	-- Strip scripts, Animators, BallSocketConstraints & disable Humanoid state machine so NOTHING overrides our poses!
	for _, d in ipairs(cloned:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Animator") or d:IsA("ForceField") or d:IsA("Sound") or d:IsA("BallSocketConstraint") then
			d:Destroy()
		elseif d:IsA("Humanoid") then
			d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			d.PlatformStand = true
			d.AutoRotate = false
			pcall(function()
				(d :: any).EvaluateStateMachine = false
			end)
		elseif d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
		end
	end

	local hrp = cloned:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		cloned:Destroy()
		return nil, nil, {}, false
	end
	hrp.Anchored = true
	hrp.Transparency = 1

	-- Support BOTH modern Roblox R15 AnimationConstraints (Avatar Joint Upgrade) AND classic Motor6D R15/R6 rigs!
	local motors: { [string]: { Motor: Motor6D, BaseC0: CFrame } } = {}
	for _, d in ipairs(cloned:GetDescendants()) do
		if d:IsA("AnimationConstraint") then
			local a0 = d.Attachment0
			local a1 = d.Attachment1
			if a0 and a1 and a0.Parent and a1.Parent and a0.Parent:IsA("BasePart") and a1.Parent:IsA("BasePart") then
				local m = Instance.new("Motor6D")
				m.Name = d.Name
				m.Part0 = a0.Parent
				m.Part1 = a1.Parent
				m.C0 = a0.CFrame
				m.C1 = a1.CFrame
				m.Parent = d.Parent
				motors[m.Name] = { Motor = m, BaseC0 = m.C0 }
			end
			d:Destroy()
		elseif d:IsA("Motor6D") then
			d.Transform = CFrame.identity
			motors[d.Name] = { Motor = d, BaseC0 = d.C0 }
		end
	end

	local isR15 = motors["Waist"] ~= nil or motors["RightShoulder"] ~= nil
	cloned.Parent = parent
	return cloned, hrp, motors, isR15
end

local function setJoint(motors: { [string]: { Motor: Motor6D, BaseC0: CFrame } }, name: string, rotCF: CFrame)
	local entry = motors[name]
	if entry and entry.Motor.Parent then
		entry.Motor.Transform = CFrame.identity
		entry.Motor.C0 = entry.BaseC0 * rotCF
	end
end

-- Exact Verified Joint Axes for BOTH R15 and R6!
local function applyActorPose(motors: { [string]: { Motor: Motor6D, BaseC0: CFrame } }, isR15: boolean, p: RigPose)
	if isR15 then
		-- R15 local axes: Splay (Z) first, then Pitch (X) & Twist (Y) so splayed arms bend forearms cleanly in floor plane!
		setJoint(motors, "Waist", CFrame.Angles(math.rad(-p.WaistPitch), math.rad(p.WaistYaw), math.rad(p.WaistRoll)))
		setJoint(motors, "Neck", CFrame.Angles(math.rad(p.HeadPitch), math.rad(p.HeadYaw), math.rad(p.HeadRoll)))
		setJoint(motors, "RightShoulder", CFrame.Angles(0, 0, math.rad(p.RArmRoll)) * CFrame.Angles(math.rad(p.RArmPitch), math.rad(p.RArmYaw), 0))
		setJoint(motors, "RightElbow", CFrame.Angles(math.rad(p.RElbow), 0, 0))
		setJoint(motors, "LeftShoulder", CFrame.Angles(0, 0, math.rad(-p.LArmRoll)) * CFrame.Angles(math.rad(p.LArmPitch), math.rad(p.LArmYaw), 0))
		setJoint(motors, "LeftElbow", CFrame.Angles(math.rad(p.LElbow), 0, 0))
		setJoint(motors, "RightHip", CFrame.Angles(0, 0, math.rad(p.RLegRoll)) * CFrame.Angles(math.rad(p.RLegPitch), 0, 0))
		setJoint(motors, "RightKnee", CFrame.Angles(math.rad(-p.RKnee), 0, 0))
		setJoint(motors, "LeftHip", CFrame.Angles(0, 0, math.rad(-p.LLegRoll)) * CFrame.Angles(math.rad(p.LLegPitch), 0, 0))
		setJoint(motors, "LeftKnee", CFrame.Angles(math.rad(-p.LKnee), 0, 0))
	else
		-- R6 Motor6D exact axes:
		--  RootJoint BaseC0 = (-90, 180, 0) -> local +X tilts chest forward, +Z twists yaw, +Y leans side
		--  Right Shoulder/Hip BaseC0 = (0, +90, 0) -> local +Z swings forward, -X splays outward right!
		--  Left  Shoulder/Hip BaseC0 = (0, -90, 0) -> local -Z swings forward, -X splays outward left!
		setJoint(motors, "RootJoint", CFrame.Angles(math.rad(p.WaistPitch), math.rad(p.WaistRoll), math.rad(p.WaistYaw)))
		setJoint(motors, "Neck", CFrame.Angles(math.rad(-p.HeadPitch), math.rad(p.HeadRoll), math.rad(p.HeadYaw)))
		setJoint(motors, "Right Shoulder", CFrame.Angles(math.rad(-p.RArmRoll), math.rad(p.RArmYaw * 0.4), math.rad(p.RArmPitch)))
		setJoint(motors, "Left Shoulder", CFrame.Angles(math.rad(-p.LArmRoll), math.rad(p.LArmYaw * 0.4), math.rad(-p.LArmPitch)))
		setJoint(motors, "Right Hip", CFrame.Angles(math.rad(-p.RLegRoll), 0, math.rad(p.RLegPitch)))
		setJoint(motors, "Left Hip", CFrame.Angles(math.rad(-p.LLegRoll), 0, math.rad(-p.LLegPitch)))
	end
end

-- Exact Anti-Floor-Clipping Clamp: inspects EVERY limb & accessory of the posed avatar and lifts Root cleanly
-- if any corner dips below `floorY + 0.05` so the character NEVER sinks/clips into the stud floor!
local function clampActorAboveFloor(actorClone: Model, actorRoot: BasePart, floorY: number)
	local minY = math.huge
	for _, d in ipairs(actorClone:GetDescendants()) do
		if d:IsA("BasePart") and d ~= actorRoot and d.Transparency < 0.95 then
			local cf = d.CFrame
			local sz = d.Size * 0.5
			-- Exact world-space vertical half-extent of an oriented bounding box!
			local halfY = math.abs(cf.RightVector.Y) * sz.X
				+ math.abs(cf.UpVector.Y) * sz.Y
				+ math.abs(cf.LookVector.Y) * sz.Z
			local bottomY = cf.Position.Y - halfY
			if bottomY < minY then
				minY = bottomY
			end
		end
	end
	local targetFloor = floorY + 0.05
	if minY < targetFloor then
		local lift = targetFloor - minY
		actorRoot.CFrame = actorRoot.CFrame + Vector3.new(0, lift, 0)
	end
end

function IntroCutsceneController.IsPlaying(): boolean
	return isPlaying
end

function IntroCutsceneController.HasPlayed(): boolean
	return hasPlayedThisSession
end

function IntroCutsceneController.Play(onComplete: () -> ())
	if isPlaying or hasPlayedThisSession then
		onComplete()
		return
	end
	isPlaying = true
	hasPlayedThisSession = true

	task.spawn(function()
		local playerGui = localPlayer:WaitForChild("PlayerGui")

		-- 1. WAIT FOR LOADING SCREEN TO FINISH OR BE SKIPPED!
		-- Guarantees that even if the user clicks SKIP on the asset loading screen, the intro movie ALWAYS plays from Frame 1!
		local tLoad0 = os.clock()
		while os.clock() - tLoad0 < 25.0 do
			local doneAttr = localPlayer:GetAttribute("LoadingScreenDone") == true
			local lsGui = playerGui:FindFirstChild("RollHeroesLoadingScreen")
			if doneAttr and not lsGui then
				break
			end
			-- If no LoadingScreen exists at all (e.g. Studio without ReplicatedFirst), proceed after 0.6s grace check!
			if not lsGui and (os.clock() - tLoad0) > 0.6 then
				break
			end
			task.wait(0.05)
		end

		-- 2. Wait cleanly for player's plot & character to be ready (up to 6s max so never hangs!)
		local plot: Folder? = nil
		local char: Model? = nil
		local tWait0 = os.clock()
		while os.clock() - tWait0 < 6.0 do
			plot = getMyPlot()
			char = localPlayer.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			if plot and char and hrp then
				break
			end
			task.wait(0.08)
		end

		local gateArch = if plot then plot:FindFirstChild("GateArchMain", true) else nil
		local cam = Workspace.CurrentCamera
		if not plot or not gateArch or not gateArch:IsA("BasePart") or not char or not cam then
			isPlaying = false
			onComplete()
			return
		end

		-- Resolve exact floor height & courtyard geometry directly from the player's own Plot Gate!
		local inward = Vector3.new(gateArch.CFrame.LookVector.X, 0, gateArch.CFrame.LookVector.Z)
		if inward.Magnitude < 0.01 then inward = Vector3.new(0, 0, -1) else inward = inward.Unit end
		local towardGate = -inward
		local rightVec = Vector3.new(gateArch.CFrame.RightVector.X, 0, gateArch.CFrame.RightVector.Z)
		if rightVec.Magnitude < 0.01 then rightVec = Vector3.new(1, 0, 0) else rightVec = rightVec.Unit end

		local gateXZ = Vector3.new(gateArch.Position.X, 40.0, gateArch.Position.Z)
		local landingXZ = gateXZ + inward * 22.0
		local floorY = 40.0
		local rcParams = RaycastParams.new()
		rcParams.FilterType = Enum.RaycastFilterType.Exclude
		rcParams.FilterDescendantsInstances = { char }
		local ray = Workspace:Raycast(landingXZ + Vector3.new(0, 14, 0), Vector3.new(0, -30, 0), rcParams)
		if ray then
			floorY = ray.Position.Y
		end
		local landingFloor = Vector3.new(landingXZ.X, floorY, landingXZ.Z)
		local gateGround = Vector3.new(gateArch.Position.X, floorY, gateArch.Position.Z)

		-- Hide all regular HUD GUIs while the silent movie plays (never touch LoadingScreen!)
		local hiddenGuis: { { Gui: ScreenGui, Prev: boolean } } = {}
		for _, ch in ipairs(playerGui:GetChildren()) do
			if ch:IsA("ScreenGui") and ch.Name ~= "IntroCutsceneGui" and ch.Name ~= "RollHeroesLoadingScreen" then
				table.insert(hiddenGuis, { Gui = ch, Prev = ch.Enabled })
				ch.Enabled = false
			end
		end

		-- Build pure silent Anamorphic Movie Letterbox (ZERO text, ZERO buttons!)
		local cineGui = Instance.new("ScreenGui")
		cineGui.Name = "IntroCutsceneGui"
		cineGui.IgnoreGuiInset = true
		cineGui.ResetOnSpawn = false
		cineGui.DisplayOrder = 95
		cineGui.Parent = playerGui

		local topBar = Instance.new("Frame")
		topBar.Name = "TopBar"
		topBar.Size = UDim2.fromScale(1, 0.13)
		topBar.Position = UDim2.fromScale(0, -0.14)
		topBar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		topBar.BorderSizePixel = 0
		topBar.ZIndex = 10
		topBar.Parent = cineGui

		local botBar = Instance.new("Frame")
		botBar.Name = "BottomBar"
		botBar.Size = UDim2.fromScale(1, 0.13)
		botBar.Position = UDim2.fromScale(0, 1.01)
		botBar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		botBar.BorderSizePixel = 0
		botBar.ZIndex = 10
		botBar.Parent = cineGui

		local fadeCurtain = Instance.new("Frame")
		fadeCurtain.Size = UDim2.fromScale(1, 1)
		fadeCurtain.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		fadeCurtain.BackgroundTransparency = 0
		fadeCurtain.BorderSizePixel = 0
		fadeCurtain.ZIndex = 20
		fadeCurtain.Parent = cineGui

		TweenService:Create(topBar, TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0, 0),
		}):Play()
		TweenService:Create(botBar, TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0, 0.87),
		}):Play()
		TweenService:Create(fadeCurtain, TweenInfo.new(0.50, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()

		-- Freeze real character cleanly & hide it while our fully rigged Actor Clone performs the fall/ketiplek/push-up!
		local realHrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local realHum = char:FindFirstChildOfClass("Humanoid")
		local savedWS = if realHum then realHum.WalkSpeed else 16
		local savedJP = if realHum then realHum.JumpPower else 50
		local savedJH = if realHum then realHum.JumpHeight else 7.2
		local savedAR = if realHum then realHum.AutoRotate else true

		if realHum then
			realHum.WalkSpeed = 0
			realHum.JumpPower = 0
			realHum.JumpHeight = 0
			realHum.AutoRotate = false
		end

		local fxFolder = Instance.new("Folder")
		fxFolder.Name = "IntroCutsceneFX"
		fxFolder.Parent = Workspace

		local actorClone, actorRoot, actorMotors, isR15 = createActorClone(char, fxFolder)

		local savedRealTransp: { { Part: BasePart, Transp: number } } = {}
		local savedRealDecals: { { Decal: Decal, Transp: number } } = {}
		if realHrp then
			realHrp.Anchored = true
		end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") and d ~= realHrp then
				table.insert(savedRealTransp, { Part = d, Transp = d.Transparency })
				d.Transparency = 1
			elseif d:IsA("Decal") then
				table.insert(savedRealDecals, { Decal = d, Transp = d.Transparency })
				d.Transparency = 1
			end
		end

		-- Exact keyframe Root CFrames!
		-- Note: Camera views from inside plot looking toward Gate (-inward), so facing `inward` means avatar faces TOWARD the camera while falling/pushing up,
		-- OR facing slightly angled (`inward` + slight yaw) so both arms, legs & face look dramatic and readable!
		local hipHeight = if realHum then realHum.HipHeight else 2.0
		local standCenterY = floorY + hipHeight + (if actorRoot then actorRoot.Size.Y * 0.5 else 1.0)
		local standCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, standCenterY, landingFloor.Z),
			Vector3.new(landingFloor.X, standCenterY, landingFloor.Z) + inward
		)
		-- Sprawled FLAT face-down ON TOP of the stud floor (Ketiplek — zero clipping!)
		local flatY = floorY + 1.15
		local flatCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, flatY, landingFloor.Z),
			Vector3.new(landingFloor.X, flatY, landingFloor.Z) + inward
		) * CFrame.Angles(math.rad(-89), math.rad(16), math.rad(-8))

		-- Crouched Hands-on-Ground Push-Up CF (matches Image 4: torso low & leaning forward over bent legs, hands touching floor!)
		local crouchY = floorY + 2.05
		local crouchCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, crouchY, landingFloor.Z),
			Vector3.new(landingFloor.X, crouchY, landingFloor.Z) + inward
		) * CFrame.Angles(math.rad(-22), math.rad(4), 0)

		-- Mid-rise CF (halfway standing up)
		local midRiseY = floorY + (standCenterY - floorY) * 0.78
		local midRiseCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, midRiseY, landingFloor.Z),
			Vector3.new(landingFloor.X, midRiseY, landingFloor.Z) + inward
		) * CFrame.Angles(math.rad(-8), 0, 0)

		if actorRoot then
			actorRoot.CFrame = standCF * CFrame.new(0, 75, 0)
		end

		-- Drive Camera at 60 FPS with impact shake!
		local savedCamType = cam.CameraType
		local savedCamFov = cam.FieldOfView
		cam.CameraType = Enum.CameraType.Scriptable

		local activeCamCF = CFrame.lookAt(
			gateGround + inward * 45.0 + Vector3.new(0, 6.6, 0),
			gateGround + Vector3.new(0, 7.8, 0)
		)
		local activeCamFov = 68
		local shakeTrauma = 0

		local camConn = RunService.RenderStepped:Connect(function(dt)
			shakeTrauma = math.max(0, shakeTrauma - dt * 2.2)
			local mag = shakeTrauma * shakeTrauma
			local t = os.clock() * 46
			local sh = CFrame.new(
				math.sin(t * 1.1) * mag * 0.90,
				math.cos(t * 1.5) * mag * 0.80,
				0
			) * CFrame.Angles(
				math.sin(t * 0.9) * mag * 0.022,
				math.cos(t * 1.3) * mag * 0.022,
				math.sin(t * 1.7) * mag * 0.028
			)
			cam.CFrame = activeCamCF * sh
			cam.FieldOfView = activeCamFov
		end)

		local function runSegment(duration: number, stepFn: (alpha: number, elapsed: number) -> ())
			local t0 = os.clock()
			while true do
				local el = os.clock() - t0
				local a = math.clamp(el / duration, 0, 1)
				stepFn(a, el)
				if a >= 1 then break end
				RunService.RenderStepped:Wait()
			end
		end

		-- ============================================================
		-- ACT 1 (0.0s -> 2.1s): IMAGE 1 ESTABLISHING SLOW PUSH-IN!
		-- ============================================================
		local camAct1Start = CFrame.lookAt(
			gateGround + inward * 45.0 + Vector3.new(0, 6.6, 0),
			gateGround + Vector3.new(0, 7.8, 0)
		)
		local camAct1End = CFrame.lookAt(
			gateGround + inward * 33.5 + Vector3.new(0, 5.2, 0),
			gateGround + Vector3.new(0, 5.6, 0)
		)

		-- Start iconic Cartoon Falling whistle midway through push-in so it crescendos right into the skyfall splat!
		local stopFallingSfx: (() -> ())? = nil
		task.delay(0.55, function()
			if isPlaying then
				stopFallingSfx = SoundController.StartCartoonFalling(0.8, 1.55, 0.44)
			end
		end)

		runSegment(2.1, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = camAct1Start:Lerp(camAct1End, e)
			activeCamFov = 68 - 3 * e
		end)

		-- ============================================================
		-- ACT 2 (2.1s -> 2.75s): AVATAR TUMBLES & FLAILS OUT OF THE SKY -> KETIPLEK SPLAT!
		-- ============================================================
		local fallStartCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, floorY + 52, landingFloor.Z),
			Vector3.new(landingFloor.X, floorY + 52, landingFloor.Z) + inward
		) * CFrame.Angles(math.rad(-25), math.rad(16), math.rad(28))

		local camAct2End = CFrame.lookAt(
			landingFloor + inward * 10.5 + rightVec * 2.4 + Vector3.new(0, 5.4, 0),
			landingFloor + Vector3.new(0, 1.1, 0)
		)

		runSegment(0.62, function(a, el)
			local g = easeInQuad(a)
			activeCamCF = camAct1End:Lerp(camAct2End, easeOutCubic(a))
			activeCamFov = 65 - 2 * a
			if actorRoot and actorClone then
				actorRoot.CFrame = fallStartCF:Lerp(flatCF, g)
				-- Frantic mid-air flailing blending directly into the splayed Ketiplek impact pose!
				local flail = math.sin(el * 26)
				local airPose: RigPose = {
					WaistPitch = -18, WaistYaw = flail * 16, WaistRoll = flail * 14,
					HeadPitch = 22, HeadYaw = -flail * 20, HeadRoll = flail * 12,
					RArmPitch = 135 + flail * 28, RArmYaw = -30, RArmRoll = 62, RElbow = 35,
					LArmPitch = 135 - flail * 28, LArmYaw = 30, LArmRoll = 62, LElbow = 35,
					RLegPitch = 25 - flail * 38, RLegRoll = 26, RKnee = 48 + flail * 22,
					LLegPitch = 25 + flail * 38, LLegRoll = 26, LKnee = 48 - flail * 22,
				}
				local blend = math.clamp((a - 0.72) / 0.28, 0, 1)
				applyActorPose(actorMotors, isR15, lerpPose(airPose, POSE_KETIPLEK, blend))
				clampActorAboveFloor(actorClone, actorRoot, floorY)
			end
		end)

		-- IMPACT!! Cut Cartoon Falling whistle DEAD on impact -> Play Fall Damage SFX + dust ring + camera shake!
		if stopFallingSfx then
			stopFallingSfx()
			stopFallingSfx = nil
		end
		SoundController.PlayFallDamage()
		shakeTrauma = 1.25
		spawnLandingImpactFx(fxFolder, landingFloor)

		-- Crisp 0.24s physical bounce rebound & lifeless splat settle ("ketiplek on the ground" — NEVER clips floor!)
		runSegment(0.24, function(a)
			local bounceY = math.sin(a * math.pi) * 0.60 * (1 - a * 0.35)
			local jolt = math.sin(a * math.pi)
			if actorRoot and actorClone then
				actorRoot.CFrame = (flatCF + Vector3.new(0, bounceY, 0)) * CFrame.Angles(math.rad(jolt * 8), 0, math.rad(jolt * 6))
				local reboundPose = lerpPose(POSE_KETIPLEK, {
					WaistPitch = -12, WaistYaw = 14, WaistRoll = 12,
					HeadPitch = -4, HeadYaw = 68, HeadRoll = 22,
					RArmPitch = 28, RArmYaw = -84, RArmRoll = 98, RElbow = 104,
					LArmPitch = 32, LArmYaw = 88, LArmRoll = 102, LElbow = 108,
					RLegPitch = -16, RLegRoll = 44, RKnee = 40,
					LLegPitch = 28, LLegRoll = 74, LKnee = 60,
				}, jolt * 0.65)
				applyActorPose(actorMotors, isR15, reboundPose)
				clampActorAboveFloor(actorClone, actorRoot, floorY)
			end
		end)

		-- ============================================================
		-- ACT 3A (2.99s -> 4.65s): SPRAWLED KETIPLEK -> WINCING IN PAIN!
		-- ============================================================
		local camWinceEnd = CFrame.lookAt(
			landingFloor + inward * 8.4 + rightVec * 2.8 + Vector3.new(0, 3.8, 0),
			landingFloor + Vector3.new(0, 1.3, 0)
		)

		task.delay(0.55, function()
			if isPlaying then
				SoundController.PlayCinematicPulse(0.50, 0.16)
			end
		end)

		runSegment(1.66, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = camAct2End:Lerp(camWinceEnd, e)
			activeCamFov = 63 - 3 * e

			if actorRoot and actorClone then
				if a < 0.34 then
					-- Beat 1: Completely knocked out flat in full Ketiplek splat (Image 3!)
					actorRoot.CFrame = flatCF
					applyActorPose(actorMotors, isR15, POSE_KETIPLEK)
				else
					-- Beat 2: Groans, twitches & winces in pain!
					local u = easeInOutCubic((a - 0.34) / 0.66)
					local shudder = math.sin(u * math.pi * 3) * math.sin(u * math.pi)
					actorRoot.CFrame = (flatCF + Vector3.new(0, 0.15 * u, 0))
						* CFrame.Angles(math.rad(10 * u + 4 * shudder), math.rad(-6 * u + 5 * shudder), math.rad(6 * shudder))
					local cur = lerpPose(POSE_KETIPLEK, POSE_WINCE, u)
					cur.HeadYaw += shudder * 14
					cur.WaistRoll += shudder * 6
					applyActorPose(actorMotors, isR15, cur)
				end
				clampActorAboveFloor(actorClone, actorRoot, floorY)
			end
		end)

		-- ============================================================
		-- ACT 3B (4.65s -> 7.25s): PUSH UP INTO CROUCHED HANDS-ON-GROUND (IMAGE 4!) -> SLOWLY STAND UP!
		-- ============================================================
		local camStandEnd = CFrame.lookAt(
			landingFloor + inward * 7.2 + rightVec * 1.4 + Vector3.new(0, 4.3, 0),
			landingFloor + Vector3.new(0, 3.5, 0)
		)

		runSegment(2.60, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = camWinceEnd:Lerp(camStandEnd, e)
			activeCamFov = 60 + 2 * e

			if actorRoot and actorClone then
				if a < 0.38 then
					-- Stage 1: Plant both hands on the ground & pull legs into deep crouch (EXACTLY Image 4!)
					local u = easeInOutCubic(a / 0.38)
					actorRoot.CFrame = flatCF:Lerp(crouchCF, u)
					applyActorPose(actorMotors, isR15, lerpPose(POSE_WINCE, POSE_CROUCH_PUSHUP, u))
				elseif a < 0.54 then
					-- Stage 2: Brief shaky weight-shift beat in the Image 4 crouched hands-on-ground pose!
					local u = (a - 0.38) / 0.16
					local heave = math.sin(u * math.pi)
					actorRoot.CFrame = (crouchCF + Vector3.new(0, 0.16 * heave, 0)) * CFrame.Angles(math.rad(4 * heave), 0, math.rad(3 * math.sin(u * math.pi * 2)))
					local pCrouch = lerpPose(POSE_CROUCH_PUSHUP, POSE_MID_RISE, heave * 0.22)
					applyActorPose(actorMotors, isR15, pCrouch)
				elseif a < 0.80 then
					-- Stage 3: Push off the floor & rise half-upright with effort!
					local u = easeInOutCubic((a - 0.54) / 0.26)
					actorRoot.CFrame = crouchCF:Lerp(midRiseCF, u)
					applyActorPose(actorMotors, isR15, lerpPose(POSE_CROUCH_PUSHUP, POSE_MID_RISE, u))
				else
					-- Stage 4: Straighten fully upright into natural standing posture & subtle head shake!
					local u = easeInOutCubic((a - 0.80) / 0.20)
					actorRoot.CFrame = midRiseCF:Lerp(standCF, u)
					local finalPose = lerpPose(POSE_MID_RISE, POSE_NEUTRAL, u)
					finalPose.HeadYaw += math.sin(u * math.pi * 2) * 10 * (1 - u)
					applyActorPose(actorMotors, isR15, finalPose)
				end
				clampActorAboveFloor(actorClone, actorRoot, floorY)
			end
		end)

		-- ============================================================
		-- ACT 4A (7.25s -> 8.15s): SEAMLESS GLIDE INTO FIRST-PERSON AVATAR POV!
		-- ============================================================
		local eyePos = Vector3.new(landingFloor.X, floorY + 4.7, landingFloor.Z)
		local povCenterCF = CFrame.lookAt(eyePos, eyePos + inward)
		local hidClone = false

		runSegment(0.90, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = camStandEnd:Lerp(povCenterCF, e)
			activeCamFov = 62 + 8 * e
			if a >= 0.72 and not hidClone and actorClone then
				hidClone = true
				for _, d in ipairs(actorClone:GetDescendants()) do
					if d:IsA("BasePart") or d:IsA("Decal") then
						d.Transparency = 1
					end
				end
			end
		end)

		-- ============================================================
		-- ACT 4B: ULTRA-SMOOTH CONTINUOUS C2 FIRST-PERSON POV
		--  Left -> Far Right (path end by Blue Upgrade Board: "Must've Been The Wind"!) -> Center -> Whip-Pan Double-Take -> Gone!
		-- ============================================================
		local povFinalCF = povCenterCF * CFrame.Angles(math.rad(-6), 0, 0)

		-- Place "Must've Been The Wind" right at the far-right path end where the Upgrade Board sits!
		local blueStation = plot:FindFirstChild("UpgradeStation_Blue")
		local windPos: Vector3
		if blueStation and blueStation:IsA("Model") then
			local bPos = blueStation:GetPivot().Position
			local toEye = Vector3.new(eyePos.X - bPos.X, 0, eyePos.Z - bPos.Z)
			local stepIn = if toEye.Magnitude > 0.01 then toEye.Unit * 5.5 else Vector3.zero
			windPos = Vector3.new(bPos.X + stepIn.X, floorY + 5.6, bPos.Z + stepIn.Z)
		else
			windPos = Vector3.new(eyePos.X, floorY + 5.6, eyePos.Z) + rightVec * 54.0 + inward * 10.0
		end

		-- Compute exact right-look yaw angle straight toward the far-right board path end!
		local dWind = Vector3.new(windPos.X - eyePos.X, 0, windPos.Z - eyePos.Z)
		local rightLookYaw = math.deg(math.atan2(-dWind:Dot(rightVec), dWind:Dot(inward)))

		local windAnchor = Instance.new("Part")
		windAnchor.Name = "MustveBeenTheWindAnchor"
		windAnchor.Anchored = true
		windAnchor.CanCollide = false
		windAnchor.CanQuery = false
		windAnchor.CanTouch = false
		windAnchor.CastShadow = false
		windAnchor.Transparency = 1
		windAnchor.Size = Vector3.new(1, 1, 1)
		windAnchor.Position = windPos
		windAnchor.Parent = fxFolder

		local windBB = Instance.new("BillboardGui")
		windBB.Name = "MustveBeenTheWindBB"
		windBB.Adornee = windAnchor
		windBB.Size = UDim2.fromScale(12.2, 16.4)
		windBB.AlwaysOnTop = false
		windBB.LightInfluence = 0
		windBB.MaxDistance = 160
		windBB.Parent = windAnchor

		local windImg = Instance.new("ImageLabel")
		windImg.Size = UDim2.fromScale(1, 1)
		windImg.BackgroundTransparency = 1
		windImg.Image = WIND_GAG_IMAGE
		windImg.ScaleType = Enum.ScaleType.Fit
		windImg.Parent = windBB

		-- Preload immediately so it's 100% crisp before camera pans right!
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync({ windImg })
			end)
		end)

		-- Single continuous keyframe timeline (Zero segment cuts, zero angle snaps, butter-smooth C2 head movement!)
		local povKeys = {
			{ T = 0.00, Yaw = 0.0,               Pitch =  0.0, Roll =  0.0, Fov = 70.0 }, -- Entered POV facing center
			{ T = 1.15, Yaw = 62.0,              Pitch = -3.0, Roll =  1.8, Fov = 70.0 }, -- Silky turn left
			{ T = 1.48, Yaw = 64.0,              Pitch = -3.0, Roll =  2.0, Fov = 70.0 }, -- Soft natural settle on left
			{ T = 2.85, Yaw = rightLookYaw,      Pitch = -2.5, Roll = -1.6, Fov = 70.0 }, -- Continuous sweep far right -> spots face!
			{ T = 3.32, Yaw = rightLookYaw - 1,  Pitch = -2.5, Roll = -1.9, Fov = 68.5 }, -- Casual glance beat
			{ T = 4.02, Yaw = -4.0,              Pitch = -5.0, Roll =  0.0, Fov = 70.0 }, -- Turns calmly back to center (face vanishes!)
			{ T = 4.18, Yaw = -4.0,              Pitch = -5.0, Roll =  0.0, Fov = 70.0 }, -- Micro realization beat ("wait a sec...")
			{ T = 4.38, Yaw = rightLookYaw,      Pitch = -2.0, Roll = -3.0, Fov = 56.0 }, -- Crisp smooth WHIP-PAN back far right + zoom!
			{ T = 4.98, Yaw = rightLookYaw + 2,  Pitch = -2.0, Roll =  2.4, Fov = 58.0 }, -- Confused head tilt staring at empty path!
			{ T = 5.42, Yaw = rightLookYaw - 1,  Pitch = -3.0, Roll = -1.0, Fov = 63.0 }, -- "...must've been the wind..."
			{ T = 6.18, Yaw = 0.0,               Pitch = -6.0, Roll =  0.0, Fov = 70.0 }, -- Smooth calm return to center
		}
		local totalPovDur = povKeys[#povKeys].T
		local windVanished = false

		runSegment(totalPovDur, function(_a, el)
			-- Vanish the face cleanly as soon as camera turns back past center-right (out of frame!)
			if el >= 3.68 and not windVanished then
				windVanished = true
				if windAnchor.Parent then
					windAnchor:Destroy()
				end
			end

			-- Find active keyframe span & interpolate with C2-continuous smootherstep!
			local k0 = povKeys[1]
			local k1 = povKeys[#povKeys]
			for i = 1, #povKeys - 1 do
				if el >= povKeys[i].T and el <= povKeys[i + 1].T then
					k0 = povKeys[i]
					k1 = povKeys[i + 1]
					break
				end
			end
			local span = math.max(0.0001, k1.T - k0.T)
			local s = smootherstep((el - k0.T) / span)

			local yaw = lerpNum(k0.Yaw, k1.Yaw, s)
			local pitch = lerpNum(k0.Pitch, k1.Pitch, s)
			local roll = lerpNum(k0.Roll, k1.Roll, s)
			local fov = lerpNum(k0.Fov, k1.Fov, s)
			local breathY = math.sin(el * 1.9) * 0.045

			activeCamCF = povCenterCF
				* CFrame.new(0, breathY, 0)
				* CFrame.Angles(0, math.rad(yaw), 0)
				* CFrame.Angles(math.rad(pitch), 0, math.rad(roll))
			activeCamFov = fov
		end)

		-- ============================================================
		-- CLEAN EXIT: SNAP REAL AVATAR TO STANDING SPOT + SLIDE BARS OUT + START STRICT TUTORIAL!
		-- ============================================================
		if actorClone and actorClone.Parent then
			actorClone:Destroy()
		end
		if fxFolder.Parent then
			fxFolder:Destroy()
		end

		for _, entry in ipairs(savedRealTransp) do
			if entry.Part and entry.Part.Parent then
				entry.Part.Transparency = entry.Transp
			end
		end
		for _, entry in ipairs(savedRealDecals) do
			if entry.Decal and entry.Decal.Parent then
				entry.Decal.Transparency = entry.Transp
			end
		end
		if realHrp and realHrp.Parent then
			realHrp.CFrame = standCF
			realHrp.AssemblyLinearVelocity = Vector3.zero
			realHrp.AssemblyAngularVelocity = Vector3.zero
			realHrp.Anchored = false
		end
		if realHum and realHum.Parent then
			realHum.WalkSpeed = savedWS
			realHum.JumpPower = savedJP
			realHum.JumpHeight = savedJH
			realHum.AutoRotate = savedAR
		end

		local thirdPersonCF = CFrame.lookAt(
			eyePos + towardGate * 12.0 + Vector3.new(0, 3.6, 0),
			eyePos + inward * 6.0
		)
		TweenService:Create(topBar, TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
			Position = UDim2.fromScale(0, -0.14),
		}):Play()
		TweenService:Create(botBar, TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
			Position = UDim2.fromScale(0, 1.01),
		}):Play()

		runSegment(0.48, function(a)
			local e = easeOutCubic(a)
			activeCamCF = povFinalCF:Lerp(thirdPersonCF, e)
			activeCamFov = 70
		end)

		camConn:Disconnect()
		cam.FieldOfView = savedCamFov
		cam.CameraType = savedCamType
		cam.CFrame = thirdPersonCF

		for _, entry in ipairs(hiddenGuis) do
			if entry.Gui and entry.Gui.Parent then
				entry.Gui.Enabled = entry.Prev
			end
		end

		if cineGui.Parent then
			cineGui:Destroy()
		end

		isPlaying = false
		onComplete()
	end)
end

return IntroCutsceneController
