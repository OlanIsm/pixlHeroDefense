--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local SprintController = {}

local WALK_SPEED = 18
local SPRINT_SPEED = 35
local BASE_FOV = 70
local SPRINT_FOV = 78

local player = Players.LocalPlayer
local isHoldingShift = false
local isToggledOn = false
local isSprinting = false
local dustEmitter: ParticleEmitter? = nil
local onStateChanged: ((boolean) -> ())? = nil

local function attachDust(character: Model)
	local hrp = character:WaitForChild("HumanoidRootPart", 5)
	if not hrp or not hrp:IsA("BasePart") then return end

	local old = hrp:FindFirstChild("SprintDust")
	if old then old:Destroy() end

	local att = Instance.new("Attachment")
	att.Name = "SprintDustAtt"
	att.Position = Vector3.new(0, -2.6, 0.8)
	att.Parent = hrp

	local pe = Instance.new("ParticleEmitter")
	pe.Name = "SprintDust"
	pe.Color = ColorSequence.new(Color3.fromRGB(240, 248, 255), Color3.fromRGB(185, 224, 255))
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
	pe.Lifetime = NumberRange.new(0.25, 0.45)
	pe.Rate = 24
	pe.Speed = NumberRange.new(2, 5)
	pe.SpreadAngle = Vector2.new(35, 35)
	pe.Enabled = false
	pe.Parent = att

	dustEmitter = pe
end

local function applySprintState(active: boolean)
	if isSprinting == active then return end
	isSprinting = active

	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if hum then
		hum.WalkSpeed = if active then SPRINT_SPEED else WALK_SPEED
	end

	local cam = Workspace.CurrentCamera
	if cam and cam.CameraType == Enum.CameraType.Custom then
		TweenService:Create(cam, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FieldOfView = if active then SPRINT_FOV else BASE_FOV,
		}):Play()
	end

	if onStateChanged then
		onStateChanged(active)
	end
end

function SprintController.Toggle(): boolean
	isToggledOn = not isToggledOn
	applySprintState(isToggledOn or isHoldingShift)
	return isSprinting
end

local function rebindShiftLockToCtrl()
	task.spawn(function()
		local playerScripts = player:WaitForChild("PlayerScripts", 10)
		if not playerScripts then return end
		local playerModule = playerScripts:WaitForChild("PlayerModule", 10)
		local cameraModule = if playerModule then playerModule:WaitForChild("CameraModule", 10) else nil
		local mouseLock = if cameraModule then cameraModule:WaitForChild("MouseLockController", 10) else nil
		if not mouseLock then return end

		local boundKeys = mouseLock:WaitForChild("BoundKeys", 5)
		if boundKeys and boundKeys:IsA("StringValue") then
			boundKeys.Value = "LeftControl,RightControl"
		else
			local sv = Instance.new("StringValue")
			sv.Name = "BoundKeys"
			sv.Value = "LeftControl,RightControl"
			sv.Parent = mouseLock
		end
	end)
end

function SprintController.Start(callback: ((boolean) -> ())?)
	onStateChanged = callback
	rebindShiftLockToCtrl()

	local function onChar(char: Model)
		attachDust(char)
		local hum = char:WaitForChild("Humanoid", 5)
		if hum and hum:IsA("Humanoid") then
			hum.WalkSpeed = if (isToggledOn or isHoldingShift) then SPRINT_SPEED else WALK_SPEED
		end
	end

	if player.Character then
		task.spawn(onChar, player.Character)
	end
	player.CharacterAdded:Connect(onChar)

	UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			isHoldingShift = true
			applySprintState(true)
		elseif input.KeyCode == Enum.KeyCode.R then
			SprintController.Toggle()
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			isHoldingShift = false
			applySprintState(isToggledOn)
		end
	end)

	RunService.Heartbeat:Connect(function()
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if dustEmitter and hum then
			local moving = hum.MoveDirection.Magnitude > 0.1
			dustEmitter.Enabled = isSprinting and moving
		end
	end)
end

return SprintController
