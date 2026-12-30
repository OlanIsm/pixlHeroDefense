--!strict

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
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
local SHIFT_LOCK_OFFSET = Vector3.new(1.75, 0, 0)

local player = Players.LocalPlayer
local isHoldingShift = false
local isToggledOn = false
local isSprinting = false
local dustEmitter: ParticleEmitter? = nil
local onStateChanged: ((boolean) -> ())? = nil

-- Custom Ctrl-only Shift Lock state (100% replaces Roblox's built-in Shift binding so Shift NEVER triggers Shift Lock!)
local ctrlShiftLockOn = false
local modalPausedShiftLock = false
local crosshairGui: ScreenGui? = nil
local crosshairRing: Frame? = nil

local function ensureCrosshair()
	if crosshairGui and crosshairGui.Parent then return end
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not pg then return end

	local sg = Instance.new("ScreenGui")
	sg.Name = "CtrlShiftLockCrosshair"
	sg.IgnoreGuiInset = true
	sg.ResetOnSpawn = false
	sg.DisplayOrder = 15
	sg.Parent = pg

	-- Crisp Roblox-style circular Shift Lock crosshair reticle at exact screen center
	local ring = Instance.new("Frame")
	ring.Name = "Reticle"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Size = UDim2.fromOffset(22, 22)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.BackgroundTransparency = 1
	ring.Visible = false
	ring.Parent = sg

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = ring

	local outerStroke = Instance.new("UIStroke")
	outerStroke.Color = Color3.fromRGB(255, 255, 255)
	outerStroke.Thickness = 2.2
	outerStroke.Transparency = 0.08
	outerStroke.Parent = ring

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Size = UDim2.fromOffset(5, 5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	dot.BorderSizePixel = 0
	dot.Parent = ring
	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(1, 0)
	dc.Parent = dot
	local ds = Instance.new("UIStroke")
	ds.Color = Color3.fromRGB(16, 18, 24)
	ds.Thickness = 1.4
	ds.Parent = dot

	crosshairGui = sg
	crosshairRing = ring
end

local function isShiftLockEffective(): boolean
	return ctrlShiftLockOn and not modalPausedShiftLock
end

local function applyShiftLockState()
	ensureCrosshair()
	local active = isShiftLockEffective()
	if crosshairRing then
		crosshairRing.Visible = active
	end

	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if hum then
		hum.AutoRotate = not active
		TweenService:Create(hum, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CameraOffset = if active then SHIFT_LOCK_OFFSET else Vector3.zero,
		}):Play()
	end

	if active then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		UserInputService.MouseIconEnabled = false
	else
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	end
end

function SprintController.SetModalOpen(isOpen: boolean)
	if modalPausedShiftLock == isOpen then return end
	modalPausedShiftLock = isOpen
	if ctrlShiftLockOn then
		applyShiftLockState()
	end
end

function SprintController.IsShiftLockActive(): boolean
	return isShiftLockEffective()
end

local function disableBuiltinRobloxShiftLock()
	-- Belt-and-suspenders guard in addition to StarterPlayer.EnableMouseLockOption = false:
	-- unbind Roblox's native MouseLockSwitchAction if PlayerModule ever registered it!
	task.spawn(function()
		for _ = 1, 6 do
			pcall(function()
				ContextActionService:UnbindAction("MouseLockSwitchAction")
			end)
			task.wait(0.5)
		end
	end)
end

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

function SprintController.Start(callback: ((boolean) -> ())?)
	onStateChanged = callback
	disableBuiltinRobloxShiftLock()

	local function onChar(char: Model)
		attachDust(char)
		local hum = char:WaitForChild("Humanoid", 5)
		if hum and hum:IsA("Humanoid") then
			hum.WalkSpeed = if (isToggledOn or isHoldingShift) then SPRINT_SPEED else WALK_SPEED
			if isShiftLockEffective() then
				hum.AutoRotate = false
				hum.CameraOffset = SHIFT_LOCK_OFFSET
			end
		end
	end

	if player.Character then
		task.spawn(onChar, player.Character)
	end
	player.CharacterAdded:Connect(onChar)

	UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			-- SHIFT = SPRINT ONLY! (Never triggers Shift Lock!)
			isHoldingShift = true
			applySprintState(true)
		elseif input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
			-- CTRL = SHIFT LOCK TOGGLE!
			if not modalPausedShiftLock then
				ctrlShiftLockOn = not ctrlShiftLockOn
				applyShiftLockState()
			end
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

	-- Smooth character yaw alignment & cursor lock while Ctrl Shift Lock is active
	RunService:BindToRenderStep("CtrlShiftLockStep", Enum.RenderPriority.Camera.Value + 1, function()
		if not isShiftLockEffective() or GuiService.MenuIsOpen then return end
		local cam = Workspace.CurrentCamera
		if not cam or cam.CameraType ~= Enum.CameraType.Custom then return end

		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		end

		local char = player.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 and not hum.Sit then
			local look = cam.CFrame.LookVector
			local flatLook = Vector3.new(look.X, 0, look.Z)
			if flatLook.Magnitude > 0.001 then
				local targetCF = CFrame.lookAt(hrp.Position, hrp.Position + flatLook.Unit)
				hrp.CFrame = hrp.CFrame:Lerp(targetCF, 0.45)
			end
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
