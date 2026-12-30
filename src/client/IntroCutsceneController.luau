--!strict

-- Silent Opening Movie Cutscene for First-Time Players (ZERO Text!)
-- Choreography:
--   Act 1 (0.0s -> 2.3s): Establishing shot of player's Plot Gate + Bridge + Sacred Tree (slow dolly push-in!)
--   Act 2 (2.3s -> 3.3s): Player's Avatar drops from the sky out-of-frame onto the stud courtyard -> THUD impact + dust -> sprawled flat on ground!
--   Act 3 (3.3s -> 6.6s): Avatar lies in pain, winces/twitches slightly, then slowly pushes up and stands upright!
--   Act 4 (6.6s -> 10.4s): Camera glides smoothly into First-Person Avatar POV -> looks Left, then Right across the empty plot -> centers forward!
--   Exit  (10.4s -> 11.0s): Movie letterbox bars slide smoothly away & hands off straight into the Strict Tutorial!

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local IntroCutsceneController = {}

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
	ring.Transparency = 0.25
	ring.Size = Vector3.new(0.24, 2.2, 2.2)
	ring.CFrame = CFrame.new(floorPos + Vector3.new(0, 0.16, 0)) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = fxFolder

	TweenService:Create(ring, TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.08, 13.5, 13.5),
		Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.65)

	-- 10 classic blocky dust puffs flying outward from the crash!
	for i = 1, 10 do
		local ang = (i / 10) * math.pi * 2 + (math.random() - 0.5) * 0.35
		local puff = Instance.new("Part")
		puff.Name = "DustPuff_" .. tostring(i)
		puff.Anchored = true
		puff.CanCollide = false
		puff.CanQuery = false
		puff.CanTouch = false
		puff.CastShadow = false
		puff.Material = Enum.Material.SmoothPlastic
		puff.Color = if i % 2 == 0 then Color3.fromRGB(224, 228, 236) else Color3.fromRGB(186, 192, 204)
		puff.Transparency = 0.18
		local s0 = 0.75 + math.random() * 0.45
		puff.Size = Vector3.new(s0, s0, s0)
		puff.CFrame = CFrame.new(floorPos + Vector3.new(math.cos(ang) * 0.8, 0.45, math.sin(ang) * 0.8))
			* CFrame.Angles(math.random() * 3, math.random() * 3, math.random() * 3)
		puff.Parent = fxFolder

		local dist = 3.2 + math.random() * 2.8
		local dest = floorPos + Vector3.new(math.cos(ang) * dist, 0.9 + math.random() * 1.4, math.sin(ang) * dist)
		TweenService:Create(puff, TweenInfo.new(0.55 + math.random() * 0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(dest) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6),
			Size = Vector3.new(0.15, 0.15, 0.15),
			Transparency = 1,
		}):Play()
		Debris:AddItem(puff, 0.95)
	end
end

-- Build a clean visual-only clone of the local player's avatar (works for BOTH R15 & R6, zero physics glitches!)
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
	-- Remove scripts, sounds, forcefields & disable Humanoid physics so Motor6D poses are 100% silky!
	for _, d in ipairs(cloned:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("ForceField") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("Humanoid") then
			d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			d.PlatformStand = true
			d.AutoRotate = false
		elseif d:IsA("BasePart") then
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

	local motors: { [string]: { Motor: Motor6D, BaseC0: CFrame } } = {}
	for _, d in ipairs(cloned:GetDescendants()) do
		if d:IsA("Motor6D") then
			motors[d.Name] = { Motor = d, BaseC0 = d.C0 }
		end
	end

	local isR15 = motors["Waist"] ~= nil or motors["RightShoulder"] ~= nil
	cloned.Parent = parent
	return cloned, hrp, motors, isR15
end

-- Set additive joint rotation cleanly on either R15 or R6 motor map
local function setJoint(motors: { [string]: { Motor: Motor6D, BaseC0: CFrame } }, name: string, rotCF: CFrame)
	local entry = motors[name]
	if entry and entry.Motor.Parent then
		entry.Motor.C0 = entry.BaseC0 * rotCF
	end
end

-- Pose helper supporting both R15 and R6 rigs seamlessly!
--  * waistPitch: bend torso forward (+) / back (-)
--  * headPitch/headYaw/headRoll: head look / wince
--  * rArmPitch/lArmPitch/rArmRoll/lArmRoll: shoulder lift/splay
--  * rLegPitch/lLegPitch/kneeBend: leg kneel/sprawl
local function applyActorPose(
	motors: { [string]: { Motor: Motor6D, BaseC0: CFrame } },
	isR15: boolean,
	p: {
		WaistPitch: number?,
		WaistRoll: number?,
		HeadPitch: number?,
		HeadYaw: number?,
		HeadRoll: number?,
		RArmPitch: number?,
		LArmPitch: number?,
		RArmRoll: number?,
		LArmRoll: number?,
		RElbow: number?,
		LElbow: number?,
		RLegPitch: number?,
		LLegPitch: number?,
		RKnee: number?,
		LKnee: number?,
	}
)
	local wp = math.rad(p.WaistPitch or 0)
	local wr = math.rad(p.WaistRoll or 0)
	local hp = math.rad(p.HeadPitch or 0)
	local hy = math.rad(p.HeadYaw or 0)
	local hr = math.rad(p.HeadRoll or 0)
	local rap = math.rad(p.RArmPitch or 0)
	local lap = math.rad(p.LArmPitch or 0)
	local rar = math.rad(p.RArmRoll or 0)
	local lar = math.rad(p.LArmRoll or 0)
	local relb = math.rad(p.RElbow or 0)
	local lelb = math.rad(p.LElbow or 0)
	local rlp = math.rad(p.RLegPitch or 0)
	local llp = math.rad(p.LLegPitch or 0)
	local rkn = math.rad(p.RKnee or 0)
	local lkn = math.rad(p.LKnee or 0)

	if isR15 then
		setJoint(motors, "Waist", CFrame.Angles(wp, 0, wr))
		setJoint(motors, "Neck", CFrame.Angles(hp, hy, hr))
		setJoint(motors, "RightShoulder", CFrame.Angles(rap, 0, rar))
		setJoint(motors, "LeftShoulder", CFrame.Angles(lap, 0, lar))
		setJoint(motors, "RightElbow", CFrame.Angles(relb, 0, 0))
		setJoint(motors, "LeftElbow", CFrame.Angles(lelb, 0, 0))
		setJoint(motors, "RightHip", CFrame.Angles(rlp, 0, 0))
		setJoint(motors, "LeftHip", CFrame.Angles(llp, 0, 0))
		setJoint(motors, "RightKnee", CFrame.Angles(rkn, 0, 0))
		setJoint(motors, "LeftKnee", CFrame.Angles(lkn, 0, 0))
	else
		setJoint(motors, "Neck", CFrame.Angles(hp, hr, hy))
		setJoint(motors, "Right Shoulder", CFrame.Angles(0, 0, rap) * CFrame.Angles(rar, 0, 0))
		setJoint(motors, "Left Shoulder", CFrame.Angles(0, 0, -lap) * CFrame.Angles(lar, 0, 0))
		setJoint(motors, "Right Hip", CFrame.Angles(0, 0, rlp))
		setJoint(motors, "Left Hip", CFrame.Angles(0, 0, -llp))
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
		-- Wait cleanly for player's plot & character to be ready (up to 6s max so never hangs!)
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

		local gateXZ = Vector3.new(gateArch.Position.X, 40.0, gateArch.Position.Z)
		local landingXZ = gateXZ + inward * 22.0
		-- Raycast straight down to get exact stud tile top Y!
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

		-- Hide all regular HUD GUIs while the silent movie plays!
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local hiddenGuis: { { Gui: ScreenGui, Prev: boolean } } = {}
		for _, ch in ipairs(playerGui:GetChildren()) do
			if ch:IsA("ScreenGui") and ch.Name ~= "IntroCutsceneGui" then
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

		-- Smooth black fade-in curtain at frame 0 (0.35s fade-from-black so it opens like a movie!)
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
		TweenService:Create(fadeCurtain, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()

		-- Freeze real character cleanly & hide it while the smooth Actor Clone performs the fall/wince/stand-up!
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

		-- Park real character temporarily out of sight while clone acts (restored cleanly at landingFloor on exit!)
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

		-- Standing root CFrame facing INWARD into the player's plot (so standing up & turning into POV flows naturally!)
		-- Wait: during the fall, avatar faces slightly angled toward gate/plot so it looks super natural!
		local hipHeight = if realHum then realHum.HipHeight else 2.0
		local standCenterY = floorY + hipHeight + (if actorRoot then actorRoot.Size.Y * 0.5 else 1.0)
		local standCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, standCenterY, landingFloor.Z),
			Vector3.new(landingFloor.X, standCenterY, landingFloor.Z) + inward
		)
		-- Sprawled face-down on the stud floor (pitch -88° forward so face/belly touches floor!)
		local flatY = floorY + 0.78
		local flatCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, flatY, landingFloor.Z),
			Vector3.new(landingFloor.X, flatY, landingFloor.Z) + inward
		) * CFrame.Angles(math.rad(-88), math.rad(14), math.rad(6))

		-- Hide actor high above out-of-frame at start!
		if actorRoot then
			actorRoot.CFrame = standCF * CFrame.new(0, 75, 0)
		end

		-- Drive Camera at 60 FPS with subtle impact shake!
		local savedCamType = cam.CameraType
		local savedCamFov = cam.FieldOfView
		cam.CameraType = Enum.CameraType.Scriptable

		local activeCamCF = CFrame.lookAt(
			gateGround + inward * 44 + Vector3.new(0, 6.4, 0),
			gateGround + Vector3.new(0, 7.6, 0)
		)
		local activeCamFov = 66
		local shakeTrauma = 0

		local camConn = RunService.RenderStepped:Connect(function(dt)
			shakeTrauma = math.max(0, shakeTrauma - dt * 2.2)
			local mag = shakeTrauma * shakeTrauma
			local t = os.clock() * 44
			local sh = CFrame.new(
				math.sin(t * 1.1) * mag * 0.85,
				math.cos(t * 1.5) * mag * 0.75,
				0
			) * CFrame.Angles(
				math.sin(t * 0.9) * mag * 0.02,
				math.cos(t * 1.3) * mag * 0.02,
				math.sin(t * 1.7) * mag * 0.026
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
		-- ACT 1 (0.0s -> 2.2s): IMAGE 1 ESTABLISHING SLOW PUSH-IN!
		-- Framing the player's Plot Gate ("Olan's Plot"), Bridge & Sacred Tree!
		-- ============================================================
		local camAct1Start = CFrame.lookAt(
			gateGround + inward * 45.0 + Vector3.new(0, 6.6, 0),
			gateGround + Vector3.new(0, 7.8, 0)
		)
		local camAct1End = CFrame.lookAt(
			gateGround + inward * 33.5 + Vector3.new(0, 5.2, 0),
			gateGround + Vector3.new(0, 5.6, 0)
		)

		runSegment(2.2, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = camAct1Start:Lerp(camAct1End, e)
			activeCamFov = 68 - 3 * e
		end)

		-- ============================================================
		-- ACT 2 (2.2s -> 2.85s): AVATAR DROPS FROM THE SKY OUT OF FRAME -> SLAMS FLAT ON GROUND!
		-- ============================================================
		local fallStartCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, floorY + 52, landingFloor.Z),
			Vector3.new(landingFloor.X, floorY + 52, landingFloor.Z) + inward
		) * CFrame.Angles(math.rad(-58), math.rad(14), math.rad(18))

		local camAct2End = CFrame.lookAt(
			gateGround + inward * 30.8 + Vector3.new(0, 4.2, 0),
			landingFloor + Vector3.new(0, 1.4, 0)
		)

		runSegment(0.62, function(a)
			local g = easeInQuad(a) -- Gravity acceleration!
			activeCamCF = camAct1End:Lerp(camAct2End, easeOutCubic(a))
			activeCamFov = 65 - 2 * a
			if actorRoot then
				actorRoot.CFrame = fallStartCF:Lerp(flatCF, g)
				applyActorPose(actorMotors, isR15, {
					WaistPitch = -14 * (1 - g),
					RArmPitch = 128 - 42 * g,
					LArmPitch = 115 - 38 * g,
					RArmRoll = 36,
					LArmRoll = -36,
					RLegPitch = -18 * (1 - g),
					LLegPitch = 22 * (1 - g),
					RKnee = -35 * (1 - g),
					LKnee = -22 * (1 - g),
				})
			end
		end)

		-- IMPACT!! Dust ring, heavy cinematic boom, camera shake!
		SoundController.PlayCinematicBoom(0.46, true)
		shakeTrauma = 1.15
		spawnLandingImpactFx(fxFolder, landingFloor)

		-- ============================================================
		-- ACT 3A (2.85s -> 4.35s): SPRAWLED ON GROUND -> WINCING IN PAIN (Kesakitan Dikit!)
		-- ============================================================
		local camWinceEnd = CFrame.lookAt(
			landingFloor + inward * 7.8 + Vector3.new(2.2, 2.8, 0),
			landingFloor + Vector3.new(0, 1.1, 0)
		)

		-- Subtle groan/bump beat mid-wince
		task.delay(0.55, function()
			if isPlaying then
				SoundController.PlayCinematicPulse(0.52, 0.16)
			end
		end)

		runSegment(1.50, function(a, el)
			local e = easeInOutCubic(a)
			activeCamCF = camAct2End:Lerp(camWinceEnd, e)
			activeCamFov = 63 - 3 * e

			if actorRoot then
				-- 0.0 -> 0.35: stunned flat on ground; 0.35 -> 1.0: subtle painful twitch/wince!
				local winceEnv = math.clamp((a - 0.32) / 0.68, 0, 1)
				local winceWave = math.sin(winceEnv * math.pi * 2.5) * math.sin(winceEnv * math.pi)
				local curl = easeInOutCubic(winceEnv)

				actorRoot.CFrame = flatCF
					* CFrame.new(0, 0.08 * curl, 0)
					* CFrame.Angles(math.rad(6 * curl + 3.5 * winceWave), math.rad(4 * winceWave), math.rad(5 * winceWave))

				applyActorPose(actorMotors, isR15, {
					WaistPitch = 14 * curl + 5 * winceWave,
					WaistRoll = 7 * winceWave,
					HeadPitch = -18 * curl - 8 * winceWave,
					HeadYaw = 14 * winceWave,
					HeadRoll = 10 * winceWave,
					RArmPitch = 78 + 18 * curl,
					LArmPitch = 72 + 12 * curl,
					RArmRoll = 26 - 16 * curl,
					LArmRoll = -26 + 12 * curl,
					RElbow = 42 * curl,
					LElbow = 36 * curl,
					RLegPitch = 12 * curl,
					LLegPitch = -10 * curl,
					RKnee = -28 * curl,
					LKnee = -16 * curl,
				})
			end
		end)

		-- ============================================================
		-- ACT 3B (4.35s -> 6.55s): SLOWLY PUSHES OFF GROUND & STANDS UP (Bangkit Perlahan!)
		-- ============================================================
		-- Intermediate kneeling/push-up CF
		local kneelCF = CFrame.lookAt(
			Vector3.new(landingFloor.X, floorY + 1.85, landingFloor.Z),
			Vector3.new(landingFloor.X, floorY + 1.85, landingFloor.Z) + inward
		) * CFrame.Angles(math.rad(-34), math.rad(6), 0)

		local camStandEnd = CFrame.lookAt(
			landingFloor + inward * 6.8 + Vector3.new(1.4, 4.4, 0),
			landingFloor + Vector3.new(0, 3.6, 0)
		)

		runSegment(2.20, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = camWinceEnd:Lerp(camStandEnd, e)
			activeCamFov = 60 + 2 * e

			if actorRoot then
				if a < 0.48 then
					-- Stage 1: Push up from flat floor onto hands & knees!
					local u = easeInOutCubic(a / 0.48)
					actorRoot.CFrame = flatCF:Lerp(kneelCF, u)
					applyActorPose(actorMotors, isR15, {
						WaistPitch = 28 * u + 14 * (1 - u),
						HeadPitch = -22 + 8 * u,
						RArmPitch = 96 - 16 * u,
						LArmPitch = 84 - 14 * u,
						RArmRoll = 12,
						LArmRoll = -12,
						RElbow = 42 - 18 * u,
						LElbow = 36 - 14 * u,
						RLegPitch = 12 + 48 * u,
						LLegPitch = -10 + 46 * u,
						RKnee = -28 - 62 * u,
						LKnee = -16 - 58 * u,
					})
				else
					-- Stage 2: Slowly lift torso upright into full standing posture, slight breath settle!
					local u = easeInOutCubic((a - 0.48) / 0.52)
					local inv = 1 - u
					actorRoot.CFrame = kneelCF:Lerp(standCF, u)
					applyActorPose(actorMotors, isR15, {
						WaistPitch = 28 * inv,
						HeadPitch = -14 * inv,
						RArmPitch = 80 * inv,
						LArmPitch = 70 * inv,
						RArmRoll = 12 * inv,
						LArmRoll = -12 * inv,
						RElbow = 24 * inv,
						LElbow = 22 * inv,
						RLegPitch = 60 * inv,
						LLegPitch = 36 * inv,
						RKnee = -90 * inv,
						LKnee = -74 * inv,
					})
				end
			end
		end)

		-- ============================================================
		-- ACT 4A (6.55s -> 7.45s): SEAMLESS GLIDE INTO FIRST-PERSON AVATAR POV!
		-- ============================================================
		local eyePos = Vector3.new(landingFloor.X, floorY + 4.7, landingFloor.Z)
		local povCenterCF = CFrame.lookAt(eyePos, eyePos + inward)
		local hidClone = false

		runSegment(0.90, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = camStandEnd:Lerp(povCenterCF, e)
			activeCamFov = 62 + 8 * e
			-- Hide actor clone right as camera enters avatar's eyes so zero head clipping!
			if a >= 0.72 and not hidClone and actorClone then
				hidClone = true
				for _, d in ipairs(actorClone:GetDescendants()) do
					if d:IsA("BasePart") then
						d.Transparency = 1
					elseif d:IsA("Decal") then
						d.Transparency = 1
					end
				end
			end
		end)

		-- ============================================================
		-- ACT 4B (7.45s -> 10.65s): FIRST-PERSON POV LOOKING LEFT -> RIGHT -> CENTER AT EMPTY PLOT!
		-- ============================================================
		local povLeftCF = povCenterCF * CFrame.Angles(math.rad(-4), math.rad(56), math.rad(2.5))
		local povRightCF = povCenterCF * CFrame.Angles(math.rad(-5), math.rad(-58), math.rad(-2.5))
		local povFinalCF = povCenterCF * CFrame.Angles(math.rad(-6), 0, 0)

		-- Look slowly Left (empty Roll Machine / left side of plot)
		runSegment(1.05, function(a)
			local e = easeInOutCubic(a)
			local breath = math.sin(a * math.pi) * 0.08
			activeCamCF = povCenterCF:Lerp(povLeftCF, e) * CFrame.new(0, breath, 0)
			activeCamFov = 70
		end)

		-- Hold brief beat taking in the left side
		runSegment(0.28, function(a)
			activeCamCF = povLeftCF * CFrame.Angles(0, math.rad(2 * math.sin(a * math.pi)), 0)
		end)

		-- Sweep smoothly across to the Right (empty Arena / empty U-turn path)
		runSegment(1.20, function(a)
			local e = easeInOutCubic(a)
			local breath = math.sin(a * math.pi) * 0.10
			activeCamCF = povLeftCF:Lerp(povRightCF, e) * CFrame.new(0, breath, 0)
		end)

		-- Hold brief beat taking in the right side
		runSegment(0.28, function(a)
			activeCamCF = povRightCF * CFrame.Angles(0, math.rad(-2 * math.sin(a * math.pi)), 0)
		end)

		-- Return eyes to center forward facing the plot!
		runSegment(0.75, function(a)
			local e = easeInOutCubic(a)
			activeCamCF = povRightCF:Lerp(povFinalCF, e)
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

		-- Restore real character visibility & position cleanly facing inward into plot!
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

		-- Smoothly pull back from First-Person POV into normal third-person behind avatar before handing off!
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

		-- Re-enable regular HUD ScreenGuis (TutorialController immediately applies its strict lock before showing!)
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
